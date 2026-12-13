"""Reaudit exact R10 evidence as a historical pre-cycle failure.

The historical runner and monotonic values are compared only with other
records from that same saved run. No environment variable, boot identifier,
or clock is replaced. Original fixed-source pure validators and the finite
selection evaluator are reused; no Native process or oracle is executed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast
import copy
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path, PurePosixPath
import statistics
import subprocess
import sys
import zipfile

EVIDENCE = "6ac21ae70171bc7963e7116a5c15eda44b068325"
EVIDENCE_TREE = "938d60b1b5902fa9545cb0e2d24ff49519e0b7d7"
EVIDENCE_SUBTREE = "0bea17d4358c428391161b8a68ed44d78ef9ff8d"
CANDIDATE = "2ba63937d6755c9133a8e97a38f70868f7537af8"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r10-acceptance-serialization-49041474538-1"
D = "research/minimal_core/integration/"
WORKFLOW = ".github/workflows/central-core-native-r66-r17-r10-acceptance-serialization.yml"
WORKFLOW_BLOB = "5f74df6c346ab4038be0fc0975faa102dfe35b68"
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
ROOT_TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "dac30d758687068bb4b3816d3847077323d26aa1"
RUN = "49041474538"
ARTIFACT = 16645930748
ZIP_BYTES = 3237650
ZIP_SHA = "7f2b6dffd8df0f12989941a927a1f399d2741d2f5c020ccde65f17ff69b281d9"
MEMBERS = 348
RECEIPT_SHA = "06a35a5b4777706a618c40ddd6323b3a2d4d0f205157f016b9ee6b0735b053c0"
RECEIPT_BLOB = "663b92370120cbdf8633170e36c624bfd8aad68c"
SAVED_BOOT = "906d9d3e-83fb-44c8-8646-01c0bb1fc85e"
SAVED_RUNNER = "GitHub Actions 1000449301"
SAVED_ROOT_PATH = "/home/runner/work/_temp/r65-formal-live/r64-fixed"
LOG_PATH = "r17-control-evidence/reexecution/replay/normal.log"
LOG_SHA = "e31928bacee05a4cea7c5c5149fa12e010e3edad6d4c38aa7fd34a72cbe408e6"
FROZEN = "r66-r17-r10-serializer-frozen.json"
PLAN = "r66-r17-r10-serializer-plan.json"
SOURCE_NAMES = tuple("r66_r17_r10_" + name + ".py" for name in (
    "acceptance_semantics", "acceptance_serialization", "cost_audit",
    "native_child_integration", "native_child_restoration", "native_cost_observer",
    "observer_faults", "parent", "parent_cost_checkpoints", "serializer_selection",
    "trial_audit", "trial_records"))
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    performance_certified=False, native_cycle_adoption=False,
    full_original_native_oracle_completed=False, headroom_135_certified=False,
    current_native_execution_eligibility="HOLD")


def need(value, reason):
    if not value:
        raise ValueError("r66r17r11_prior:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def exact_file(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and path.stat().st_size <= 32 * 1024 * 1024, "bounded_regular_file:" + str(path))
    return path.read_bytes()


def git(repo, *arguments):
    return subprocess.check_output(["git", "--no-optional-locks", "-C", str(repo), *arguments])


def rev(repo, reference):
    return git(repo, "rev-parse", "--verify", reference).decode().strip()


def read_member(members, name):
    need(name in members, "missing_member:" + name)
    result = json.loads(members[name])
    need(type(result) is dict, "object_member:" + name)
    return result


def archive_bytes(data, receipt, entries):
    need(len(data) == ZIP_BYTES and sha(data) == ZIP_SHA, "exact_archive_bytes")
    need(type(receipt["files"]) is dict and len(receipt["files"]) == MEMBERS
         and set(entries) == set(receipt["files"]) | {"receipt.json"}, "exact_Git_and_receipt_domain")
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == MEMBERS and set(names) == set(receipt["files"])
             and archive.testzip() is None, "archive_CRC_and_member_domain")
        members = {}
        for info in archive.infolist():
            path = PurePosixPath(info.filename)
            need(not path.is_absolute() and ".." not in path.parts and not info.is_dir()
                 and info.file_size <= 32 * 1024 * 1024, "regular_archive_member")
            content = archive.read(info)
            entry = entries[info.filename]
            need(len(content) == info.file_size and sha(content) == receipt["files"][info.filename]
                 and blob(content) == entry["sha"] and entry["mode"] == "100644"
                 and entry["type"] == "blob", "actual_member_bytes:" + info.filename)
            if "size" in entry:
                need(entry["size"] == len(content), "Git_member_size:" + info.filename)
            members[info.filename] = content
    return members


def source_module(source_dir, name, expected):
    path = Path(source_dir) / name
    need(blob(exact_file(path)) == expected, "pinned_module:" + name)
    spec = importlib.util.spec_from_file_location("r11_saved_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def saved_reports(members, selector, observer, phase, policies):
    """Validate saved rounds without calling R10's live runner/clock guard."""
    reports, arithmetic = {}, {}
    for mode in selector.MODES:
        name = "r66-r17-r10-" + phase + "-" + mode + ".json"
        row = read_member(members, name)
        need(row["schema"] == "r66-r17-r10-serializer-observation-v1"
             and row["phase"] == phase and row["mode"] == mode
             and row["optimize"] == (1 if mode == "optimized" else 0)
             and row["source_root"] == SAVED_ROOT_PATH and row["fixed_source_ref"] == ROOT
             and row["fixed_source_tree"] == ROOT_TREE and row["source_subset_bound"] is True
             and row["source_pins"] == selector.SOURCES
             and row["experiment_sources"] == selector._own_sources()
             and row["input_sha256"] == selector.INPUTS
             and row["R23_archive_sha256"] == selector.R23_ZIP_SHA256
             and row["policies"] == list(policies) and row["workload"] == selector.workload()
             and row["resource_contract"] == selector.CONTRACT
             and all(row[key] == value for key, value in selector.FLAGS.items()),
             "saved_observation_source_binding:" + name)
        need(row["boot"] == SAVED_BOOT and row["runner"] == SAVED_RUNNER,
             "saved_observation_runner_binding:" + name)
        times = [row[key] for key in ("started_monotonic_ns", "materialized_monotonic_ns", "finished_monotonic_ns")]
        need(all(type(value) is int and value > 0 for value in times) and times == sorted(times),
             "saved_same_boot_time_order:" + name)
        inputs = row["inputs"]
        expected_roots = {label + "/" + kind for label in selector.LABELS[phase]
                          for kind in ("basis", "journal", "memorial")}
        count = selector.EXPECTED_BOUNDARY_KEYS[phase]
        full, prior = set(inputs["full_acceptance_sha256"]), set(inputs["training_acceptance_sha256"])
        need(set(inputs["unpacked_roots"]) == expected_roots
             and inputs["labels"] == list(selector.LABELS[phase])
             and set(inputs["journal_sha256"]) == set(selector.LABELS[phase])
             and inputs["full_journal_rows"] == 24 and len(full) == len(inputs["full_acceptance_sha256"]) == 24
             and inputs["measured_acceptance_count"] == count
             and len(inputs["measured_acceptance_sha256"]) == len(set(inputs["measured_acceptance_sha256"])) == count
             and set(inputs["measured_acceptance_sha256"]) == full - prior
             and inputs["full_journal_acceptance_overlap_count"] == len(full & prior)
             and inputs["measured_acceptance_disjoint"] is inputs["original_signed_replay_exact"]
                 is inputs["only_phase_roots_unpacked"] is True,
             "saved_atomic_input_partition:" + name)
        need(set(row["observations"]) == set(selector.ORDERS), "saved_order_domain")
        for order in selector.ORDERS:
            observations = row["observations"][order]
            need(set(observations) == set(policies), "saved_finite_choice_domain")
            for choice, result in observations.items():
                need(len(result["trials"]) == selector.TRIALS == 5, "five_saved_rounds")
                for index, trial in enumerate(result["trials"]):
                    report = trial["observer_report"]
                    observer.validate_report(report, dict(pid=row["pid"], thread_id=row["owner_thread"]))
                    need(report["serializer_choice"] == choice
                         and report["serializer_context"] == dict(
                             experiment="r66-r17-r10-serializer-selection", phase=phase, mode=mode,
                             order=order, round=index, frozen_sha256=row["frozen_sha256"], source_root=SAVED_ROOT_PATH)
                         and report["diagnostic_measurement_filter"] is True
                         and report["diagnostic_measurement_key_count"] == count
                         and report["serializer"]["target_calls"] == selector.REPEATS * 24,
                         "saved_actual_dispatch_binding")
                    stats = selector._boundary_stats(report)
                    need(trial["exact_replays"] == selector.REPEATS * len(selector.LABELS[phase])
                         and trial["measured_acceptance_calls"] == stats["target_calls"] == selector.REPEATS * count
                         and trial["boundary_cpu_ns"] == stats["dispatch_cpu_ns"]
                         and 0 < trial["replay_cpu_ns"] <= trial["total_pilot_cpu_ns"]
                         and stats["fast_calls"] == (stats["target_calls"] if choice == selector.CANDIDATE else 0)
                         and stats["original_calls"] == (stats["target_calls"] if choice == selector.NO_CHANGE else 0),
                         "saved_round_path_and_CPU_accounting")
                medians = {}
                for field in ("boundary", "replay", "total_pilot"):
                    values = [trial[field + "_cpu_ns"] for trial in result["trials"]]
                    median = int(statistics.median(values))
                    need(all(type(value) is int and value > 0 for value in values)
                         and result["median_" + field + "_cpu_ns"] == median,
                         "raw_median_rederived:" + phase + ":" + mode + ":" + order + ":" + choice + ":" + field)
                    medians[field + "_cpu_ns"] = median
                arithmetic[mode + "-" + order + "-" + choice] = medians
        reports[mode] = row
    for field in ("inputs", "source_root", "boot", "runner", "selected", "frozen_sha256", "policies"):
        need(reports["normal"][field] == reports["optimized"][field], "saved_mode_agreement:" + field)
    return reports, arithmetic


def selection_audit(members, source_dir, fixed_source_root):
    selector_name = "r66_r17_r10_serializer_selection.py"
    observer_name = "r66_r17_r10_native_cost_observer.py"
    selector = source_module(source_dir, selector_name, "5a3a97b63a8ffd3507bc7ba27c031703c35c0be4")
    observer = source_module(source_dir, observer_name, "1c43a976e4d85345ad413e2d5a51a74b2df28413")
    train, train_medians = saved_reports(members, selector, observer, "train", selector.CHOICES)
    frozen = read_member(members, FROZEN)
    frozen_at = frozen["frozen_at_monotonic_ns"]
    need(type(frozen_at) is int and all(frozen_at > row["finished_monotonic_ns"] for row in train.values()),
         "saved_freeze_after_training")
    need(all(row["selected"] is row["frozen_sha256"] is None
             and row["frozen_validated_before_materialization"] is False
             and row["inputs"]["training_acceptance_sha256"] == [] for row in train.values()),
         "saved_unfrozen_training")
    cycle, types = selector._canonical(Path(fixed_source_root))
    decision = selector._selection(cycle, types, train)
    normal = train["normal"]
    expected_frozen = dict(schema="r66-r17-r10-serializer-frozen-v1", source_root=SAVED_ROOT_PATH,
        boot=SAVED_BOOT, runner=SAVED_RUNNER, fixed_source_ref=ROOT, fixed_source_tree=ROOT_TREE,
        source_pins=selector.SOURCES, experiment_sources=selector._own_sources(), input_sha256=selector.INPUTS,
        R23_archive_sha256=selector.R23_ZIP_SHA256, workload=selector.workload(),
        training_receipts={mode: sha(members["r66-r17-r10-train-" + mode + ".json"]) for mode in selector.MODES},
        training_acceptance_sha256=normal["inputs"]["measured_acceptance_sha256"],
        training_journal_sha256=normal["inputs"]["journal_sha256"],
        status="PROVISIONAL" if decision["selected"] else "NO_CHANGE", baseline_candidate=selector.NO_CHANGE,
        no_change_permitted=True, local_margin_percent=5, resource_contract=selector.CONTRACT,
        frozen_at_monotonic_ns=frozen_at, **decision, **selector.FLAGS)
    need(raw(expected_frozen) == members[FROZEN] and decision["selected"] is None,
         "exact_saved_finite_selection_rederived")
    heldout, heldout_medians = saved_reports(members, selector, observer, "heldout", (selector.NO_CHANGE,))
    frozen_sha = sha(members[FROZEN])
    comparisons = {}
    for mode, row in heldout.items():
        need(row["frozen_sha256"] == frozen_sha and row["selected"] is None
             and row["frozen_validated_before_materialization"] is True
             and row["started_monotonic_ns"] > frozen_at
             and row["inputs"]["training_acceptance_sha256"] == frozen["training_acceptance_sha256"]
             and not set(row["inputs"]["journal_sha256"].values()) & set(frozen["training_journal_sha256"].values()),
             "saved_heldout_frozen_and_time_binding")
        for order in selector.ORDERS:
            old = row["observations"][order][selector.NO_CHANGE]
            comparisons[mode + "-" + order] = dict(original_boundary_cpu_ns=old["median_boundary_cpu_ns"],
                candidate_boundary_cpu_ns=None, original_replay_cpu_ns=old["median_replay_cpu_ns"],
                candidate_replay_cpu_ns=None, boundary_five_percent=False, whole_replay_nonworsening=False)
    expected_plan = dict(schema="r66-r17-r10-serializer-plan-v1", source_root=SAVED_ROOT_PATH,
        fixed_source_ref=ROOT, fixed_source_tree=ROOT_TREE, boot=SAVED_BOOT, runner=SAVED_RUNNER,
        source_pins=selector.SOURCES, experiment_sources=selector._own_sources(), input_sha256=selector.INPUTS,
        R23_archive_sha256=selector.R23_ZIP_SHA256, frozen_sha256=frozen_sha,
        heldout_receipts={mode: sha(members["r66-r17-r10-heldout-" + mode + ".json"]) for mode in selector.MODES},
        training_acceptance_sha256=frozen["training_acceptance_sha256"],
        heldout_acceptance_sha256=heldout["normal"]["inputs"]["measured_acceptance_sha256"],
        measured_atomic_inputs_disjoint=True, whole_journal_inputs_disjoint=True,
        full_journal_acceptance_overlap_count=heldout["normal"]["inputs"]["full_journal_acceptance_overlap_count"],
        selected=None, provisional=None, status="NO_CHANGE", no_change_permitted=True, rollback_performed=False,
        comparisons=comparisons, baseline_candidate=selector.NO_CHANGE, workload=selector.workload(),
        local_boundary_only=True, whole_cycle_comparison_available=False,
        whole_cycle_margin_required_before_adoption=True, full_original_native_oracle_completed=False,
        resource_contract=selector.CONTRACT, **selector.FLAGS)
    need(raw(expected_plan) == members[PLAN], "exact_saved_heldout_plan_rederived")
    return dict(status="NO_CHANGE", selected=None, frozen_sha256=frozen_sha, plan_sha256=sha(members[PLAN]),
        guarded_boundary_ratios=decision["boundary_ratios"], whole_replay_ratios=decision["whole_replay_ratios"],
        training_medians=train_medians, heldout_medians=heldout_medians,
        five_round_raw_medians_rederived=True, exact_frozen_and_plan_bytes_rederived=True,
        original_pure_finite_evaluator_executed=True, saved_observer_reports_validated=60,
        training_atomic_keys=24, heldout_atomic_keys=17, full_journal_key_overlap=7,
        saved_boot=SAVED_BOOT, saved_runner=SAVED_RUNNER,
        saved_clock_order_only=True, current_clock_comparison_performed=False), selector, observer


def failure_scope(members, receipt, workflow_data):
    need(receipt["run_id"] == RUN and receipt["attempt"] == "1" and receipt["tested_head"] == CANDIDATE
         and receipt["runner"] == SAVED_RUNNER and receipt["status"] == "R66_R17_R10_NOT_COMPLETED"
         and receipt["verification_step_outcome"] == "skipped"
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and receipt["post_cycle_CPU_observation"] == dict(status="NO_DATA_NOT_EXECUTED")
         and receipt["fixed_execution_root"] == ROOT
         and all(receipt[key] is False for key in ("authority", "execution_permission", "production_activation",
             "current_main_certified", "independent_runner_certified", "canonical_scoped_live_reexecution_certified")),
         "saved_noncompletion_receipt")
    before = read_member(members, "r66-r17-r4-before-control-normal.json")
    outcome = read_member(members, "r66-r17-r4-cycle-control-normal.json")
    need(outcome["trial"] == before["trial"] == "control" and outcome["mode"] == before["mode"] == "normal"
         and outcome["exit_code"] == 1 and outcome["cycle_present"] is False and outcome["cycle_sha256"] is None
         and outcome["candidate_skipped_for_no_change"] is before["candidate_skipped_for_no_change"] is True
         and outcome["serializer_selected"] is before["serializer_selected"] is None
         and outcome["runner"] == before["runner"] == SAVED_RUNNER
         and outcome["boot"] == before["boot"] == SAVED_BOOT
         and outcome["verification_head"] == before["verification_head"] == CANDIDATE
         and outcome["serializer_plan_sha256"] == before["serializer_plan_sha256"] == sha(members[PLAN])
         and outcome["main_blob_before"] == outcome["main_blob_after"] == before["main_blob"]
         and outcome["helper_blobs_before"] == outcome["helper_blobs_after"] == before["helper_source_blobs"],
         "actual_precycle_failure_record")
    forbidden = {"r65-cycle-normal.json", "r65-cycle-optimized.json", "r66-r17-r4-trial-outcomes.json",
                 "r66-r17-result.json", "r66-r17-r10-post-cycle-cpu.json"}
    need(not any(PurePosixPath(name).name in forbidden for name in members), "real_cycle_or_final_result_must_be_absent")
    need(not any("/reexecution/replay/" in "/" + name and ("r66-r17-child-" in name or "r66-r17-r10-parent-cost-" in name)
                 for name in members), "Native_cost_streams_must_be_absent")
    log = members[LOG_PATH]
    need(sha(log) == LOG_SHA and log.decode().rstrip().endswith("ValueError: r66r17r10_selection:observation_runner_time")
         and "live_plan(out)" in log.decode() and 'row["runner"] == runner()' in log.decode(), "exact_early_failure_log")
    need(blob(workflow_data) == WORKFLOW_BLOB, "exact_candidate_workflow")
    launches = [line for line in workflow_data.decode().splitlines()
                if "sudo -n env -i" in line and "r66_r17_r10_native_child_restoration.py" in line]
    need(len(launches) == 1 and ' outer "$T" "$T" "$D" "$mode" ' in launches[0]
         and "RUNNER_NAME=" not in launches[0], "actual_sanitized_outer_launch")
    fault_limits = dict(cpu=dict(cpu_usec=400000, wall_ns=5000000000),
        wall=dict(cpu_usec=180000000, wall_ns=1000000000),
        nonzero=dict(cpu_usec=180000000, wall_ns=5000000000))
    fault_refusals = dict(cpu="CPU_BUDGET", wall="WALL_BUDGET", nonzero="WORKER_NONZERO")
    fault_rows = {}
    for mode in ("cpu", "wall", "nonzero"):
        name = "r65-cycle-" + mode + ".json"
        row = read_member(members, name)
        need(members[name] == members["r17-control-evidence/" + name]
             and row["mode"] == mode and row["boot"] == SAVED_BOOT
             and row["limits"] == fault_limits[mode] and row["refusal"] == fault_refusals[mode],
             "fault_test_distinct_from_Native_cycle:" + mode)
        fault_rows[mode] = dict(limits=row["limits"], refusal=row["refusal"], exit_code=row["exit_code"])
    need(read_member(members, PLAN)["status"] == "NO_CHANGE", "saved_serializer_NO_CHANGE")
    for prefix, trial in (("", "candidate"), ("r17-control-evidence/", "control")):
        marker = read_member(members, prefix + "r66-r17-trial.json")
        need(marker["trial"] == trial and marker["boot"] == SAVED_BOOT and marker["serializer_choice"] == "NO_CHANGE"
             and marker["serializer_plan_sha256"] == sha(members[PLAN])
             and members[prefix + PLAN] == members[PLAN], "paired_saved_plan_and_marker")
    return dict(status="CONTROL_NORMAL_PRE_CYCLE_RUNNER_BINDING_FAILURE", error="observation_runner_time",
        log_sha256=LOG_SHA, attempted_launch="control-normal", launch_exit_code=1,
        original_normal_cycle_records=0, original_optimized_cycle_records=0,
        candidate_admitted=False, candidate_Native_executed=False, control_Native_executed=False,
        original_Native_oracle_executed=False, CPU_budget_obstruction=False,
        sanitized_outer_environment_omits_RUNNER_NAME=True,
        cause_inference="saved runner differs from LOCAL_RUNNER fallback in sanitized outer process",
        preserved_fault_tests=fault_rows, fault_tests_are_Native_cycles=False,
        optimized_launch_attempted=False, post_cycle_CPU="NO_DATA_NOT_EXECUTED")


def prepare(repo, archive_path):
    repo = Path(repo).resolve()
    need(rev(repo, EVIDENCE + "^{tree}") == EVIDENCE_TREE and rev(repo, EVIDENCE + "^") == CANDIDATE
         and rev(repo, EVIDENCE + ":" + REL) == EVIDENCE_SUBTREE
         and rev(repo, "HEAD:" + REL) == EVIDENCE_SUBTREE, "exact_retained_R10_lineage")
    directory = repo / REL
    receipt_data = exact_file(directory / "receipt.json")
    need(sha(receipt_data) == RECEIPT_SHA and blob(receipt_data) == RECEIPT_BLOB, "exact_receipt_bytes")
    receipt = json.loads(receipt_data)
    entries = {}
    for line in git(repo, "ls-tree", "-rz", EVIDENCE + ":" + REL).split(b"\0"):
        if line:
            metadata, name = line.split(b"\t", 1)
            mode, kind, oid = metadata.decode().split()
            key = name.decode()
            need(key not in entries, "unique_Git_member")
            entries[key] = dict(mode=mode, type=kind, sha=oid)
    data = exact_file(Path(archive_path).resolve())
    members = archive_bytes(data, receipt, entries)
    for name, entry in entries.items():
        need(blob(exact_file(directory / name)) == entry["sha"], "current_saved_Git_bytes:" + name)
    source_dir = repo / D
    source_pins = {}
    for name in SOURCE_NAMES:
        current = exact_file(source_dir / name)
        expected = rev(repo, CANDIDATE + ":" + D + name)
        need(blob(current) == expected and members["r17-r10-sources/" + name] == current
             and members["r17-control-evidence/r17-r10-sources/" + name] == current,
             "exact_tested_R10_source:" + name)
        source_pins[name] = expected
    main_ast = ast.parse(exact_file(source_dir / "r66_r17_r10_native_child_restoration.py"))
    helper_pins = next(ast.literal_eval(node.value) for node in main_ast.body
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == "HELPER_PINS" for t in node.targets))
    outcome = read_member(members, "r66-r17-r4-cycle-control-normal.json")
    need(outcome["main_blob"] == source_pins["r66_r17_r10_native_child_restoration.py"]
         and outcome["helper_source_blobs"] == helper_pins, "actual_attempt_source_pins")
    for name, expected in helper_pins.items():
        need(blob(exact_file(source_dir / name)) == rev(repo, CANDIDATE + ":" + D + name) == expected,
             "retained_helper_pin:" + name)
    selector = source_module(source_dir, "r66_r17_r10_serializer_selection.py", source_pins["r66_r17_r10_serializer_selection.py"])
    for name, expected in selector.SOURCES.items():
        need(blob(exact_file(repo / name)) == rev(repo, ROOT + ":" + name) == expected, "fixed_original_source:" + name)
    workflow_data = exact_file(repo / WORKFLOW)
    need(blob(workflow_data) == rev(repo, CANDIDATE + ":" + WORKFLOW) == WORKFLOW_BLOB, "test_workflow_source")
    return repo, data, receipt, entries, members, source_pins, workflow_data


def audit(repo, archive_path, out):
    environment = dict(os.environ)
    current_boot = Path("/proc/sys/kernel/random/boot_id").read_text()
    repo, data, receipt, entries, members, sources, workflow_data = prepare(repo, archive_path)
    selection, _, _ = selection_audit(members, repo / D, repo)
    failure = failure_scope(members, receipt, workflow_data)
    need(dict(os.environ) == environment and Path("/proc/sys/kernel/random/boot_id").read_text() == current_boot,
         "current_environment_unchanged")
    report = dict(schema="r66-r17-r11-prior-r10-audit-v1", status="PASS",
        scope="historical_R10_artifact_bytes_selection_and_precycle_failure",
        tested_head=CANDIDATE, evidence_commit=EVIDENCE, evidence_tree=EVIDENCE_TREE,
        evidence_subtree=EVIDENCE_SUBTREE, run_id=RUN, artifact_id=ARTIFACT,
        artifact_bytes=len(data), artifact_sha256=sha(data), artifact_members=len(members), CRC="PASS",
        receipt_sha256=RECEIPT_SHA, receipt_git_blob=RECEIPT_BLOB,
        all_artifact_receipt_and_Git_bytes_match=True, Git_blobs_including_receipt=len(entries),
        candidate_source_pins=sources, fixed_native_root=ROOT, fixed_native_tree=ROOT_TREE,
        historical_observed_main=OBSERVED_MAIN, selection=selection, failure=failure,
        saved_noncompletion_preserved=True, CPU_censor_claimed=False,
        prior_evidence_is_current_execution=False, historical_environment_substituted=False,
        current_environment_unchanged=True, Native_execution_performed_here=False,
        original_Native_oracle_executed_here=False, **FLAGS)
    out = Path(out).resolve()
    need(out.is_dir() and not out.is_symlink(), "output_directory")
    destination = out / "r66-r17-r11-r10-prior-audit.json"
    with destination.open("xb") as stream:
        stream.write(raw(report))
        stream.flush()
        os.fsync(stream.fileno())
    return report


def negative_checks(data, receipt, entries, members, workflow_data, selector, observer):
    cases = []
    def rejected(label, call, expected):
        try:
            call()
        except ValueError as error:
            need(expected in str(error), "negative_wrong_failure:" + label)
            cases.append(label)
        else:
            need(False, "negative_accepted:" + label)
    damaged = data[:-1] + bytes([data[-1] ^ 1])
    rejected("changed_archive_byte", lambda: archive_bytes(damaged, receipt, entries), "exact_archive_bytes")
    altered = dict(members)
    name = "r66-r17-r10-train-normal.json"
    row = read_member(members, name)
    row["runner"] = "LOCAL_RUNNER"
    altered[name] = raw(row)
    rejected("forged_historical_runner", lambda: saved_reports(altered, selector, observer, "train", selector.CHOICES),
             "saved_observation_runner_binding")
    row = read_member(members, name)
    row["observations"]["observed"]["NO_CHANGE"]["median_boundary_cpu_ns"] += 1
    altered[name] = raw(row)
    rejected("forged_raw_median", lambda: saved_reports(altered, selector, observer, "train", selector.CHOICES),
             "raw_median_rederived")
    altered = dict(members)
    name = "r66-r17-r4-cycle-control-normal.json"
    row = read_member(members, name)
    row["cycle_present"] = True
    altered[name] = raw(row)
    rejected("claimed_Native_cycle", lambda: failure_scope(altered, receipt, workflow_data), "actual_precycle_failure_record")
    return cases


def selftest(repo, archive_path):
    environment = dict(os.environ)
    repo, data, receipt, entries, members, sources, workflow_data = prepare(repo, archive_path)
    selection, selector, observer = selection_audit(members, repo / D, repo)
    failure_scope(members, receipt, workflow_data)
    cases = negative_checks(data, receipt, entries, members, workflow_data, selector, observer)
    need(dict(os.environ) == environment, "selftest_environment_unchanged")
    return dict(schema="r66-r17-r11-prior-r10-selftest-v1", status="PASS", rejected_cases=cases,
        actual_archive_sha256=sha(data), historical_selection=selection["status"],
        actual_evidence_used=True, historical_environment_substituted=False,
        Native_execution_performed_here=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) in (4, 5), "usage:audit REPO R10_ZIP OUT | selftest REPO R10_ZIP")
    if sys.argv[1] == "audit":
        need(len(sys.argv) == 5, "audit_arguments")
        result = audit(*(Path(value).resolve() for value in sys.argv[2:]))
        print(json.dumps(dict(status=result["status"], scope=result["scope"], failure=result["failure"]["status"]), **KW))
    elif sys.argv[1] == "selftest":
        need(len(sys.argv) == 4, "selftest_arguments")
        print(json.dumps(selftest(*(Path(value).resolve() for value in sys.argv[2:])), **KW))
    else:
        need(False, "command")
