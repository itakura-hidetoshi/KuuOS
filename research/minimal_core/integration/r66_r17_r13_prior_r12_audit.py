"""Reaudit exact R12 evidence and preserve both CPU-censored control attempts.

This historical audit checks the retained R12 artifact, source pins, finite
selection, per-case boundary journal, and original cycle limits and cleanup.
It does not reexecute the R1-R11 chain, a Native worker, or the Native oracle.
Saved runner, boot and monotonic fields are compared only with saved fields.
No current environment variable or clock is replaced by historical context.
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

EVIDENCE = "31e5b1782b2ecbbc42b58d19221bd1bdcb2a1cb3"
EVIDENCE_TREE = "c0219d30e603d6f81190dcd115f67e7ff71164a9"
EVIDENCE_SUBTREE = "396dd73ede6be18de42f13126c0ada0b6a49abcb"
CANDIDATE = "da9fd70bcaf9bf1a1176990ed2fed9c29c6229a2"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r12-runner-context-refusal-49049662211-1"
D = "research/minimal_core/integration/"
WORKFLOW = ".github/workflows/central-core-native-r66-r17-r12-runner-context-refusal.yml"
WORKFLOW_BLOB = "20f46db9d61eb8c83cee25c2a7faaffdfa2036a2"
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
ROOT_TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "dac30d758687068bb4b3816d3847077323d26aa1"
RUN = "49049662211"
ARTIFACT = 16649367396
ZIP_BYTES = 6208179
ZIP_SHA = "f011621cb057bfd789c9d7540e117bcccec3c69e5509eb28d5137246c45476cf"
MEMBERS = 968
RECEIPT_SHA = "8fc148965746ea148f8963ac17d470d1dcc64cac0644a7c1cfd3fa703c17ecf5"
RECEIPT_BLOB = "8252187abc1ee0dfb7d9f78fae888b00fe3c198c"
SAVED_BOOT = "40e00638-e5f3-46de-908f-f12916df28cb"
SAVED_RUNNER = "GitHub Actions 1000449311"
SAVED_ROOT_PATH = "/home/runner/work/_temp/r65-formal-live/r64-fixed"
PROBE_RESULT = "r66-r17-r12-runner-boundary-selftest.json"
FROZEN = "r66-r17-r11-serializer-frozen.json"
PLAN = "r66-r17-r11-serializer-plan.json"
SOURCE_NAMES = tuple("r66_r17_r10_" + name + ".py" for name in (
    "acceptance_semantics", "acceptance_serialization", "cost_audit",
    "native_child_integration", "native_child_restoration", "native_cost_observer",
    "observer_faults", "parent", "parent_cost_checkpoints", "serializer_selection",
    "trial_audit", "trial_records")) + tuple("r66_r17_r11_" + name + ".py" for name in (
    "cost_audit", "native_child_integration", "native_child_restoration", "parent",
    "prior_r10_audit", "runner_boundary_probe", "serializer_selection", "trial_audit", "trial_records"))
SOURCE_NAMES += tuple("r66_r17_r12_" + name + ".py" for name in (
    "cost_audit", "native_child_integration", "native_child_restoration", "parent",
    "prior_r11_audit", "runner_boundary_probe", "trial_audit", "trial_records"))
MAIN_FILE = "r66_r17_r12_native_child_restoration.py"
MAIN_BLOB = "88ebf88d548aecd2bc55f85c2e24e94052ac57d6"
PROBE_BLOB = "a67d58c9587c930d29935e5d2dc7c1cba236ba21"
TRIAL_BLOB = "44e160190470f727ac7a8282de7039d9bf982bf7"
JOURNAL = "r66-r17-r12-runner-boundary-progress.jsonl"
JOURNAL_SHA = "c3a149b5d49992a4828f4ec86699789ec4bec5e32ebae60a6f635cbdb7bc3f7f"
CYCLES = {
    "normal": (180039945, 177460011603, "7141904d9c755bc1c301ef98847564163f79cfa1818330ee06cdcf8f9fc167b5"),
    "optimized": (180038426, 176146806113, "6b468bebdef4bc9ef86859a04d02367d3e33977b8b32c42ce754fd389cb94ab1"),
}
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    performance_certified=False, native_cycle_adoption=False,
    full_original_native_oracle_completed=False, headroom_135_certified=False,
    current_native_execution_eligibility="HOLD")


def need(value, reason):
    if not value:
        raise ValueError("r66r17r13_prior:" + reason)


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
    spec = importlib.util.spec_from_file_location("r13_saved_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def saved_reports(members, selector, observer, phase, policies):
    """Validate saved rounds without calling R11's live runner/clock guard."""
    reports, arithmetic = {}, {}
    for mode in selector.MODES:
        name = "r66-r17-r11-" + phase + "-" + mode + ".json"
        row = read_member(members, name)
        need(row["schema"] == "r66-r17-r11-serializer-observation-v1"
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
                             experiment="r66-r17-r11-serializer-selection", phase=phase, mode=mode,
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
    selector_name = "r66_r17_r11_serializer_selection.py"
    observer_name = "r66_r17_r10_native_cost_observer.py"
    selector = source_module(source_dir, selector_name, "3640ea8a551f888c4424d648c6cf9145dce1355f")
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
    expected_frozen = dict(schema="r66-r17-r11-serializer-frozen-v1", source_root=SAVED_ROOT_PATH,
        boot=SAVED_BOOT, runner=SAVED_RUNNER, fixed_source_ref=ROOT, fixed_source_tree=ROOT_TREE,
        source_pins=selector.SOURCES, experiment_sources=selector._own_sources(), input_sha256=selector.INPUTS,
        R23_archive_sha256=selector.R23_ZIP_SHA256, workload=selector.workload(),
        training_receipts={mode: sha(members["r66-r17-r11-train-" + mode + ".json"]) for mode in selector.MODES},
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
    expected_plan = dict(schema="r66-r17-r11-serializer-plan-v1", source_root=SAVED_ROOT_PATH,
        fixed_source_ref=ROOT, fixed_source_tree=ROOT_TREE, boot=SAVED_BOOT, runner=SAVED_RUNNER,
        source_pins=selector.SOURCES, experiment_sources=selector._own_sources(), input_sha256=selector.INPUTS,
        R23_archive_sha256=selector.R23_ZIP_SHA256, frozen_sha256=frozen_sha,
        heldout_receipts={mode: sha(members["r66-r17-r11-heldout-" + mode + ".json"]) for mode in selector.MODES},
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


def boundary_audit(members):
    result = read_member(members, PROBE_RESULT)
    data = members.get(JOURNAL, b"")
    need(data.endswith(b"\n") and sha(data) == JOURNAL_SHA
         and result["progress_sha256"] == sha(data), "exact_probe_journal_digest")
    rows = [json.loads(line) for line in data.splitlines()]
    need(len(rows) == 42 and [row["sequence"] for row in rows] == list(range(42))
         and rows[0]["event"] == "started" and rows[-1]["event"] == "all_cases_observed",
         "all_40_responses_with_journal_bookends")
    need(result["status"] == "PASS" and result["positive_count"] == rows[-1]["positive_count"] == 4
         and result["refusal_count"] == rows[-1]["refusal_count"] == 36
         and result["main_blob"] == MAIN_BLOB and result["probe_blob"] == PROBE_BLOB
         and result["raw_oracle_executed"] is result["native_cycles_executed"] is False,
         "probe_summary_scope")
    positive, negative = [], {}
    for row in rows:
        need(row["workflow_run_id"] == RUN and row["workflow_run_attempt"] == "1"
             and row["workflow_head"] == row["prepared_verification_head"] == CANDIDATE
             and row["main_blob"] == MAIN_BLOB and row["probe_blob"] == PROBE_BLOB,
             "probe_source_and_run_binding")
    for row in rows[1:-1]:
        need(row["event"] == "case_response" and row["protocol_error"] is None
             and row["stderr"] == "" and json.loads(row["stdout"]) == row["response"],
             "actual_case_response")
        response = row["response"]
        if row["case"] == "valid_context":
            observed = response["result"]
            need(row["code"] == 0 and row["environment_keys"] == ["LANG", "PATH"]
                 and response["status"] == "RETURNED" and observed["status"] == "PASS"
                 and observed["raw_oracle_executed"] is False
                 and observed["boot"] == SAVED_BOOT and observed["runner"] == SAVED_RUNNER
                 and observed["trial"] == row["trial"] and observed["mode"] == row["mode"],
                 "valid_sanitized_context_response")
            marker = read_member(members, ("" if row["trial"] == "candidate" else "r17-control-evidence/") + "r66-r17-trial.json")
            need(observed["trial_receipt_sha256"] == sha(members[
                ("" if row["trial"] == "candidate" else "r17-control-evidence/") + "r66-r17-trial.json"])
                 and observed["child_plan_sha256"] == marker["plan_sha256"]
                 and observed["parse_plan_sha256"] == marker["parse_plan_sha256"]
                 and observed["serializer_plan_sha256"] == sha(members[PLAN])
                 and observed["serializer_selected"] is None, "positive_plan_binding")
            positive.append((row["trial"], row["mode"]))
        else:
            need(row["code"] == 3 and response["status"] == "REFUSED"
                 and response["error_type"] == "ValueError", "explicit_refusal_response")
            key = (row["case"], row["mode"])
            need(key not in negative, "unique_refusal_case")
            negative[key] = response
    need(len(positive) == 4 and set(positive) == {
        (trial, mode) for trial in ("candidate", "control") for mode in ("normal", "optimized")},
        "four_positive_cases")
    need(len(negative) == 36 and set(negative) == {
        (row["case"], row["mode"]) for row in result["refused_cases"]}, "36_refusal_cases")
    for row in result["refused_cases"]:
        actual = negative[(row["case"], row["mode"])]
        need(row["status"] == "REFUSED" and actual["error_type"] == row["error_type"]
             and actual["error_message"] == row["error_message"], "refusal_summary_matches_response")
    return dict(status="RECORDED_BOUNDARY_RESPONSES_REAUDITED", positive_count=4,
        refusal_count=36, journal_records=42, journal_sha256=sha(data),
        raw_oracle_executed=False, Native_cycles_executed_by_probe=False)


def recorded_scope(members, receipt, workflow_data, trial_module):
    need(receipt["run_id"] == RUN and receipt["attempt"] == "1"
         and receipt["tested_head"] == CANDIDATE and receipt["runner"] == SAVED_RUNNER
         and receipt["r17_revision"] == 12 and receipt["status"] == "R66_R17_R12_NOT_COMPLETED"
         and receipt["verification_step_outcome"] == "failure"
         and receipt["post_cycle_CPU_observation"] == dict(status="NO_DATA_NOT_EXECUTED")
         and receipt["fixed_execution_root"] == ROOT
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and all(receipt[key] is False for key in (
             "authority", "execution_permission", "production_activation", "current_main_certified",
             "independent_runner_certified", "canonical_scoped_live_reexecution_certified")),
         "saved_noncompletion_receipt")
    need(blob(workflow_data) == WORKFLOW_BLOB, "exact_candidate_workflow")
    workflow = workflow_data.decode()
    need("r66_r17_r12_runner_boundary_probe.py' selftest" in workflow
         and "r66_r17_r8_post_cycle_cpu.py' run" in workflow
         and 'r66_r17_r12_native_child_restoration.py" finish' in workflow,
         "actual_R12_probe_and_post_timer_command")
    plan = read_member(members, PLAN)
    need(plan["status"] == "NO_CHANGE" and plan["selected"] is plan["provisional"] is None,
         "saved_serializer_NO_CHANGE")
    observations = read_member(members, "r65-r3-runner-observation.json")
    need(observations["runner"] == SAVED_RUNNER and observations["boot"] == SAVED_BOOT,
         "independent_saved_runner_observation")
    markers = {}
    for prefix, label in (("", "candidate"), ("r17-control-evidence/", "control")):
        marker = read_member(members, prefix + "r66-r17-trial.json")
        need(marker["schema"] == "r66-r17-r11-trial-context-v1"
             and marker["trial"] == label and marker["boot"] == SAVED_BOOT
             and marker["runner"] == SAVED_RUNNER and marker["serializer_choice"] == "NO_CHANGE"
             and marker["serializer_plan_sha256"] == sha(members[PLAN])
             and marker["verification_head"] == CANDIDATE and marker["main_blob"] == MAIN_BLOB
             and marker["source_root"] == ROOT and marker["source_tree"] == ROOT_TREE
             and marker["runner_observation_sha256"] == sha(members[prefix + "r65-r3-runner-observation.json"])
             and marker["authority"] is marker["execution_permission"] is marker["active_now"] is False
             and marker["future_only"] is marker["same_runner"] is True
             and members[prefix + PLAN] == members[PLAN], "paired_prepared_context_and_plan")
        markers[label] = marker
    need(markers["candidate"]["plan_sha256"] == markers["control"]["plan_sha256"]
         and markers["candidate"]["parse_plan_sha256"] == markers["control"]["parse_plan_sha256"]
         and markers["candidate"]["helper_source_blobs"] == markers["control"]["helper_source_blobs"],
         "same_parse_restoration_and_helpers")
    outcomes = read_member(members, "r66-r17-r4-trial-outcomes.json")
    need(outcomes["verification_head"] == CANDIDATE and outcomes["main_blob"] == MAIN_BLOB
         and outcomes["boot"] == SAVED_BOOT and outcomes["runner"] == SAVED_RUNNER
         and outcomes["helper_source_blobs"] == markers["control"]["helper_source_blobs"]
         and outcomes["serializer_plan_sha256"] == sha(members[PLAN])
         and outcomes["plan_sha256"] == markers["control"]["plan_sha256"]
         and outcomes["parse_plan_sha256"] == markers["control"]["parse_plan_sha256"]
         and outcomes["candidate_skipped_for_no_change"] is True
         and outcomes["serializer_selected"] is None
         and outcomes["trial_order"] == ["control-normal", "control-optimized"]
         and set(outcomes["trials"]) == {"control", "candidate"}
         and outcomes["trials"]["candidate"] == {}
         and set(outcomes["trials"]["control"]) == {"normal", "optimized"},
         "exact_NO_CHANGE_control_attempt_domain")
    need(not any(name in members for name in (
        "r65-cycle-normal.json", "r65-cycle-optimized.json",
        "r66-r17-r4-cycle-candidate-normal.json", "r66-r17-r4-cycle-candidate-optimized.json")),
        "candidate_cycle_absent")
    need(not any(name in members for name in (
        "r66-r17-r12-post-cycle-cpu.json", "r66-r17-r10-cost-audit.json", "r66-r17-result.json")),
        "post_timer_and_final_audit_absent")
    cycles, previous_end, groups = {}, None, set()
    for mode, (expected_cpu, expected_wall, expected_sha) in CYCLES.items():
        name = "r17-control-evidence/r65-cycle-" + mode + ".json"
        cycle = read_member(members, name)
        row = read_member(members, "r66-r17-r4-cycle-control-" + mode + ".json")
        need(row == outcomes["trials"]["control"][mode]
             and row["cycle_present"] is True and row["cycle_sha256"] == sha(members[name]) == expected_sha
             and row["main_blob_before"] == row["main_blob_after"] == MAIN_BLOB
             and row["helper_blobs_before"] == row["helper_blobs_after"] == markers["control"]["helper_source_blobs"],
             "exact_saved_cycle_and_source:" + mode)
        report = trial_module.inspect_cycle(cycle, mode, SAVED_BOOT, row["exit_code"])
        need(report["status"] == "CENSORED_CPU_BUDGET"
             and report["total_cpu_usec"] == expected_cpu and report["elapsed_ns"] == expected_wall
             and report["original_native_oracle_completed"] is report["completed_workload_cpu"] is False,
             "original_limits_censor_and_cleanup:" + mode)
        need(previous_end is None or previous_end <= cycle["start_ns"], "attempt_order")
        need(cycle["outer_cgroup"] not in groups, "distinct_attempt_groups")
        groups.add(cycle["outer_cgroup"]); previous_end = cycle["end_ns"]
        previous = None
        for sample in cycle["samples"]:
            need(cycle["start_ns"] <= sample["sample_ns"] <= cycle["end_ns"]
                 and sample["total_cpu_usec"] == sample["cgroup_cpu"]["usage_usec"] + sample["monitor_cpu_usec"],
                 "cycle_sample_arithmetic")
            if previous is not None:
                need(all(sample[key] >= previous[key] for key in (
                    "sample_ns", "total_cpu_usec", "monitor_cpu_usec")), "cycle_sample_monotonicity")
            previous = sample
        need(previous is not None and previous["total_cpu_usec"] <= cycle["total_cpu_usec"],
             "cycle_sample_final_counter")
        report.update(cycle_sha256=sha(members[name]), cgroup_cpu_usec=cycle["cgroup_cpu"]["usage_usec"],
            external_monitor_cpu_usec=cycle["monitor_cpu_usec"],
            cpu_limit_overshoot_usec=cycle["total_cpu_usec"] - 180000000,
            headroom_target_usec=135000000, sample_count=len(cycle["samples"]))
        cycles[mode] = report
    fault_modes = {}
    limits = dict(cpu=dict(cpu_usec=400000, wall_ns=5000000000),
        wall=dict(cpu_usec=180000000, wall_ns=1000000000),
        nonzero=dict(cpu_usec=180000000, wall_ns=5000000000))
    refusals = dict(cpu="CPU_BUDGET", wall="WALL_BUDGET", nonzero="WORKER_NONZERO")
    for mode in limits:
        name = "r65-cycle-" + mode + ".json"
        row = read_member(members, name)
        need(members[name] == members["r17-control-evidence/" + name]
             and row["mode"] == mode and row["boot"] == SAVED_BOOT
             and row["limits"] == limits[mode] and row["refusal"] == refusals[mode],
             "distinct_fault_test:" + mode)
        fault_modes[mode] = dict(limits=row["limits"], refusal=row["refusal"], exit_code=row["exit_code"])
    summary = read_member(members, "r66-r17-summary.json")
    need(summary["result_present"] is summary["qualification_certified"] is False
         and summary["current_native_execution_eligibility"] == "HOLD", "missing_final_result_preserved")
    return dict(status="CONTROL_CPU_CENSORED_AND_POST_CYCLE_TIMER_ABSENT",
        boundary_probe=boundary_audit(members), control_cycles=cycles,
        original_normal_cycle_records=1, original_optimized_cycle_records=1,
        candidate_skipped_for_NO_CHANGE=True, candidate_cycle_count=0,
        preserved_fault_tests=fault_modes, fault_tests_are_Native_cycles=False,
        post_cycle_timer_present=False, in_CI_post_cycle_cost_audit_present=False,
        full_original_Native_oracle_completed=False, completed_workload_CPU_available=False,
        specific_job_stderr_reaudited_here=False,
        exact_timer_error_from_artifact="NO_DATA_NOT_RECORDED",
        post_cycle_CPU="NO_DATA_NOT_EXECUTED", CPU_censor_preserved=True,
        timer_failure_and_CPU_censor_are_separate=True)


def prepare(repo, archive_path):
    repo = Path(repo).resolve()
    need(rev(repo, EVIDENCE + "^{tree}") == EVIDENCE_TREE and rev(repo, EVIDENCE + "^") == CANDIDATE
         and rev(repo, EVIDENCE + ":" + REL) == EVIDENCE_SUBTREE
         and rev(repo, "HEAD:" + REL) == EVIDENCE_SUBTREE, "exact_retained_R12_lineage")
    directory = repo / REL
    receipt_data = exact_file(directory / "receipt.json")
    need(sha(receipt_data) == RECEIPT_SHA and blob(receipt_data) == RECEIPT_BLOB, "exact_receipt_bytes")
    receipt = json.loads(receipt_data)
    entries = {}
    for line in git(repo, "ls-tree", "-rlz", EVIDENCE + ":" + REL).split(b"\0"):
        if line:
            metadata, name = line.split(b"\t", 1)
            mode, kind, oid, size = metadata.decode().split()
            key = name.decode()
            need(key not in entries, "unique_Git_member")
            entries[key] = dict(mode=mode, type=kind, sha=oid, size=int(size))
    data = exact_file(Path(archive_path).resolve())
    members = archive_bytes(data, receipt, entries)
    for name, entry in entries.items():
        need(blob(exact_file(directory / name)) == entry["sha"], "current_saved_Git_bytes:" + name)
    source_dir = repo / D
    source_pins = {}
    for name in SOURCE_NAMES:
        current = exact_file(source_dir / name)
        expected = rev(repo, CANDIDATE + ":" + D + name)
        need(blob(current) == expected and members["r17-r12-sources/" + name] == current
             and members["r17-control-evidence/r17-r12-sources/" + name] == current,
             "exact_tested_R12_source:" + name)
        source_pins[name] = expected
    main_ast = ast.parse(exact_file(source_dir / "r66_r17_r12_native_child_restoration.py"))
    helper_pins = next(ast.literal_eval(node.value) for node in main_ast.body
        if isinstance(node, ast.Assign) and any(isinstance(t, ast.Name) and t.id == "HELPER_PINS" for t in node.targets))
    marker = read_member(members, "r66-r17-trial.json")
    control_marker = read_member(members, "r17-control-evidence/r66-r17-trial.json")
    need(marker["main_blob"] == control_marker["main_blob"] == source_pins["r66_r17_r12_native_child_restoration.py"]
         and marker["helper_source_blobs"] == control_marker["helper_source_blobs"] == helper_pins,
         "prepared_context_source_pins")
    for name, expected in helper_pins.items():
        need(blob(exact_file(source_dir / name)) == rev(repo, CANDIDATE + ":" + D + name) == expected,
             "retained_helper_pin:" + name)
    selector = source_module(source_dir, "r66_r17_r11_serializer_selection.py", source_pins["r66_r17_r11_serializer_selection.py"])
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
    trial = source_module(repo / D, "r66_r17_r12_trial_audit.py", TRIAL_BLOB)
    observation = recorded_scope(members, receipt, workflow_data, trial)
    need(dict(os.environ) == environment and Path("/proc/sys/kernel/random/boot_id").read_text() == current_boot,
         "current_environment_unchanged")
    report = dict(schema="r66-r17-r13-prior-r12-audit-v1", status="PASS",
        scope="historical_R12_artifact_source_selection_boundary_and_censored_cycle_reaudit",
        tested_head=CANDIDATE, evidence_commit=EVIDENCE, evidence_tree=EVIDENCE_TREE,
        evidence_subtree=EVIDENCE_SUBTREE, run_id=RUN, artifact_id=ARTIFACT,
        artifact_bytes=len(data), artifact_sha256=sha(data), artifact_members=len(members), CRC="PASS",
        receipt_sha256=RECEIPT_SHA, receipt_git_blob=RECEIPT_BLOB,
        all_artifact_receipt_and_Git_bytes_match=True, Git_blobs_including_receipt=len(entries),
        candidate_source_pins=sources, candidate_workflow_blob=WORKFLOW_BLOB,
        fixed_native_root=ROOT, fixed_native_tree=ROOT_TREE, historical_observed_main=OBSERVED_MAIN,
        selection=selection, observation=observation,
        saved_noncompletion_preserved=True, actual_original_limits_CPU_censor_preserved=True,
        prior_evidence_is_current_execution=False, historical_environment_substituted=False,
        current_environment_unchanged=True, Native_execution_performed_here=False,
        original_Native_oracle_executed_here=False, prior_R1_R11_chain_reexecuted=False, **FLAGS)
    out = Path(out).resolve()
    need(out.is_dir() and not out.is_symlink(), "output_directory")
    destination = out / "r66-r17-r13-r12-prior-audit.json"
    with destination.open("xb") as stream:
        stream.write(raw(report))
        stream.flush()
        os.fsync(stream.fileno())
    return report


def negative_checks(data, receipt, entries, members, workflow_data, selector, observer, trial):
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
    name = "r66-r17-r11-train-normal.json"
    row = read_member(members, name)
    row["runner"] = "LOCAL_RUNNER"
    altered[name] = raw(row)
    rejected("forged_historical_runner",
        lambda: saved_reports(altered, selector, observer, "train", selector.CHOICES),
        "saved_observation_runner_binding")
    row = read_member(members, name)
    row["observations"]["observed"]["NO_CHANGE"]["median_boundary_cpu_ns"] += 1
    altered[name] = raw(row)
    rejected("forged_raw_median",
        lambda: saved_reports(altered, selector, observer, "train", selector.CHOICES), "raw_median_rederived")
    altered = dict(members)
    altered[JOURNAL] = b"\n".join(members[JOURNAL].splitlines()[:-1]) + b"\n"
    rejected("truncated_boundary_journal", lambda: boundary_audit(altered), "exact_probe_journal_digest")
    altered = dict(members)
    altered["r65-cycle-normal.json"] = members["r17-control-evidence/r65-cycle-normal.json"]
    rejected("claimed_candidate_cycle",
        lambda: recorded_scope(altered, receipt, workflow_data, trial), "candidate_cycle_absent")
    altered = dict(members)
    altered["r66-r17-r12-post-cycle-cpu.json"] = raw(dict(status="PASS"))
    rejected("invented_post_cycle_timer",
        lambda: recorded_scope(altered, receipt, workflow_data, trial), "post_timer_and_final_audit_absent")
    altered = dict(members)
    name = "r66-r17-r4-cycle-control-normal.json"
    row = read_member(members, name)
    row["exit_code"] = 0
    altered[name] = raw(row)
    outcomes = read_member(members, "r66-r17-r4-trial-outcomes.json")
    outcomes["trials"]["control"]["normal"] = row
    altered["r66-r17-r4-trial-outcomes.json"] = raw(outcomes)
    rejected("claimed_completed_control",
        lambda: recorded_scope(altered, receipt, workflow_data, trial), "original_limits_censor_and_cleanup")
    return cases


def selftest(repo, archive_path):
    environment = dict(os.environ)
    repo, data, receipt, entries, members, sources, workflow_data = prepare(repo, archive_path)
    selection, selector, observer = selection_audit(members, repo / D, repo)
    trial = source_module(repo / D, "r66_r17_r12_trial_audit.py", TRIAL_BLOB)
    recorded_scope(members, receipt, workflow_data, trial)
    cases = negative_checks(data, receipt, entries, members, workflow_data, selector, observer, trial)
    need(dict(os.environ) == environment, "selftest_environment_unchanged")
    return dict(schema="r66-r17-r13-prior-r12-selftest-v1", status="PASS", rejected_cases=cases,
        actual_archive_sha256=sha(data), historical_selection=selection["status"],
        actual_evidence_used=True, historical_environment_substituted=False,
        Native_execution_performed_here=False, prior_R1_R11_chain_reexecuted=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) in (4, 5), "usage:audit REPO R12_ZIP OUT | selftest REPO R12_ZIP")
    if sys.argv[1] == "audit":
        need(len(sys.argv) == 5, "audit_arguments")
        result = audit(*(Path(value).resolve() for value in sys.argv[2:]))
        print(json.dumps(dict(status=result["status"], scope=result["scope"],
            observation=result["observation"]["status"]), **KW))
    elif sys.argv[1] == "selftest":
        need(len(sys.argv) == 4, "selftest_arguments")
        print(json.dumps(selftest(*(Path(value).resolve() for value in sys.argv[2:])), **KW))
    else:
        need(False, "command")

