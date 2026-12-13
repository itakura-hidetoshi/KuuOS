"""R66 R17 R12: retained R7 diagnostic, exact artifacts, separate live context.

The retained original R10/R65/R64 audits consume saved bytes and explicit old
boot/runner identities. No historical parent, Native worker, environment or
clock is replayed as current. R7 control censoring and the unmet headroom
target remain obstructions; diagnostic completion grants no authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path, PurePosixPath
import subprocess
import sys
import zipfile

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
R18_R1_EVIDENCE = "ad2c1cf3f81a7b55db5f11c50ea61caf89022347"
PARENT = "b1882b5ed7c9157ffac04ec9d59356ea57854562"
PARENT_TREE = "4c1704b0d896fa69f2b082588b1d358faf2bb297"
R18_DESIGN_MAIN = "cd2ca129fc5e04f20a0a07985815fc2d37d85eac"
R18_DESIGN_TREE = "570bffe83c05edc808d2a5218937a11bde50f044"
R18_R2_MAIN = "e36c1ecb07fea51107cb4eeb7d1476aa445cc47f"
R18_R2_TREE = "066d0c86e6f54ee046e9eed844d64664b7b8c599"
R18_FAILED_HEAD = "328ebe647dd2a592e720d2e8904d87069b29f933"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
OBSERVED_MAIN_TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
AUTHORIZATION_MAIN = "b02718461035da0ce216a69e4986744f53129e45"
LIVE_OBSERVED_MAIN = "dac30d758687068bb4b3816d3847077323d26aa1"
LIVE_OBSERVED_MAIN_TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
R7_CANDIDATE = "4a23e6c96bf8f21b2b25533032a7eb1d185839b0"
R7_TREE = "b92ca187337e39e4a94b0696ce4e54edfbb898a6"
EVIDENCE = "1e40a98406db0f775e34c2e0cb3cd6df111600c2"
EVIDENCE_TREE = "84b80e6ec1e2f47a8460ab2e47c20fdacea51c39"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1/"
SUBTREE = "73bc055ae52323f862e0aae760e237894b4baa91"
RECEIPT_BLOB = "7b58a0095b67065cc2ea046aed89cdc97cd90f38"
RECEIPT_SHA = "206377e522d1ccf23b8385039403f8c704dea06e3d663a1aa6b83659005f63cf"
ZIP_SHA = "df6f073b3873720ef90ad4763d6c36d8687b482eccdad549b72607d6d5544bf3"
ZIP_BYTES, MEMBERS, ARTIFACT = 7352528, 1576, 16630816161
OLD_BOOT = "add7c362-5e88-411a-842e-26afd7a43eb9"
OLD_RUNNER = "GitHub Actions 1000449281"
R7_PARENT = "r66_r17_r7_parent.py"
R7_PARENT_BLOB = "48938870d56eab21ecd982bb3a630c6dc76f2063"
R7_MAIN = "r66_r17_r7_native_child_restoration.py"
R7_MAIN_BLOB = "6acac033dc47a5d92281daf451ad7ee4723a5136"
R10_MAIN = "r66_r17_r32_native_child_restoration.py"
R32_MAIN = "393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
R32_MAIN_TREE = "fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
R7_WORKFLOW = ".github/workflows/central-core-native-r66-r17-r7-main-bound-cost-observation.yml"
R7_WORKFLOW_BLOB = "4302158562dc416d0e677fb5fd2b787bc5fdd435"
TRIAL_AUDIT = "r66_r17_r7_trial_audit.py"
COST_AUDIT = "r66_r17_r7_cost_audit.py"
CHECKPOINTS = "r66_r17_r6_parent_cost_checkpoints.py"
WRAPPER = "r66_r17_r6_wrapper_cost_observer.py"
NATIVE = "r66_r17_r6_native_cost_observer.py"
INTEGRATION = "r66_r17_r7_native_child_integration.py"
CACHE = "r66_r17_child_exact_restore_cache.py"
MODES = ("normal", "optimized")
ORDER = ["control-normal", "candidate-normal", "candidate-optimized", "control-optimized"]
LIMITS = dict(cpu_usec=180000000, wall_ns=240000000000)
HEADROOM = 135000000
CHILD_CONFIG = dict(cap_bytes=4194304, max_entries=32, audit_every=16)
ZERO_CONFIG = dict(cap_bytes=0, max_entries=0, audit_every=16)
EXPECTED_CPU = dict(candidate=dict(normal=171225084, optimized=175632088),
                    control=dict(normal=176373822, optimized=180035184))
R7_PRIOR_SHA = "f28c6e13f1b662ac36b0ad593826692088d9a88177dece5b0d9b5cea3b5130e1"
RESULT_BLOB = "e8b7fc0e00e872e3b4b765afe2233c1f6315aa2b"
RESULT_SHA = "9c52b86f83cec6eb925eec493d7cc1fe6ef917ee56678920848465230ddc3724"
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    candidate_certified=False, full_original_native_oracle_completed=False,
    performance_certified=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r8_parent:" + reason)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def exact_file(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "exact_regular_file:" + str(path))
    return path.read_bytes()


def read(path):
    result = json.loads(exact_file(path))
    need(type(result) is dict, "document_object:" + path.name)
    return result


def put(path, value):
    with path.open("xb") as stream:
        stream.write(value if type(value) is bytes else raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def rev(repo, reference):
    return subprocess.check_output(["git", "-C", str(repo), "rev-parse", reference]).decode().strip()


def fixed(directory, name, expected):
    path = directory / name
    need(blob(exact_file(path)) == expected, "fixed_source:" + name)
    spec = importlib.util.spec_from_file_location("r17r8_parent_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def retained(source_dir=None):
    return fixed(HERE.parent if source_dir is None else source_dir, R7_PARENT, R7_PARENT_BLOB)


def inspect_result(result, main):
    need(result["status"] == "R66_R17_R7_CANDIDATE_DIAGNOSTIC_COMPLETE"
         and result["verification_head"] == R7_CANDIDATE
         and result["boot"] == OLD_BOOT and result["runner"] == OLD_RUNNER
         and result["fixed_execution_root"] == MAIN and result["fixed_execution_tree"] == TREE
         and result["observed_main"] == OBSERVED_MAIN and result["observed_main_tree"] == OBSERVED_MAIN_TREE
         and result["main_blob"] == R7_MAIN_BLOB and result["source_pins"] == main.HELPER_PINS
         and result["candidate_config"] == CHILD_CONFIG
         and result["candidate_cpu_usec"] == EXPECTED_CPU["candidate"]
         and result["control_observed_cpu_usec"] == EXPECTED_CPU["control"]
         and result["measured_mode_order"] == ORDER and result["control_censored_modes"] == ["optimized"],
         "R7_fixed_saved_result_binding")
    need(result["candidate_live_executed"] is result["candidate_original_native_oracle_completed"]
         is result["full_original_native_oracle_completed"] is True
         and result["oracle_scope"] == "candidate_against_original_fixed_root_oracle"
         and result["headroom_target_usec"] == HEADROOM
         and result["full_cycle_comparisons"] is None
         and result["diagnostic_completion_is_not_adoption"] is True
         and result["control_censor_is_not_completed_performance"] is True
         and result["obstructions"] == ["control_CPU_BUDGET_failure_censors_whole_trial_comparison",
              "135_CPU_second_headroom_not_established_in_both_modes"]
         and all(result[key] is False for key in (
             "authority", "execution_permission", "production_activation", "candidate_certified",
             "current_main_certified", "independent_runner_certified", "performance_certified",
             "full_adoption_gate_satisfied", "headroom_observed", "whole_cycle_improvement_observed",
             "completed_control_performance_available", "control_original_native_oracle_completed",
             "cross_trial_semantic_equality_certified", "diagnostic_completion_alone_authorizes_independent",
             "independent_certification_started", "canonical_scoped_live_reexecution_certified"))
         and result["current_native_execution_eligibility"] == "HOLD", "R7_scoped_diagnostic_not_authority")


def inspect_receipt(receipt, main):
    inspect_result(receipt, main)
    need(receipt["tested_head"] == R7_CANDIDATE and str(receipt["run_id"]) == "49004925079"
         and str(receipt["attempt"]) == "1" and receipt["r17_revision"] == 7
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and receipt["observed_main_lease_matches"] is True
         and receipt["current_base_matches"] is receipt["canonical_scoped_qualification_observed"] is False
         and receipt["verification_step_outcome"] == "success"
         and len(receipt["files"]) == MEMBERS, "R7_receipt_diagnostic_scope")
    return receipt


def receipt_from_bytes(data, main):
    need(h(data) == RECEIPT_SHA and blob(data) == RECEIPT_BLOB, "exact_R7_receipt")
    return inspect_receipt(json.loads(data), main)


def archive(repo, native_root, archive_path, old, main):
    data = exact_file(archive_path)
    need(len(data) == ZIP_BYTES and h(data) == ZIP_SHA, "exact_R7_archive")
    prior = repo / REL
    receipt_bytes = exact_file(prior / "receipt.json")
    receipt = receipt_from_bytes(receipt_bytes, main)
    need(rev(repo, EVIDENCE + "^{tree}") == EVIDENCE_TREE
         and rev(repo, EVIDENCE + "^") == R7_CANDIDATE, "R7_evidence_lineage")
    for ref in (EVIDENCE, PARENT, "HEAD"):
        need(rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE, "R7_subtree_retained:" + ref)
    rows = subprocess.check_output(["git", "-C", str(repo), "ls-tree", "-rz", EVIDENCE + ":" + REL.rstrip("/")])
    entries = {}
    for row in rows.split(b"\0"):
        if row:
            metadata, name = row.split(b"\t", 1)
            mode, kind, oid = metadata.decode().split()
            need(mode == "100644" and kind == "blob" and name.decode() not in entries, "R7_regular_Git_domain")
            entries[name.decode()] = oid
    need(set(entries) == set(receipt["files"]) | {"receipt.json"}
         and len(entries) == MEMBERS + 1 and entries["receipt.json"] == RECEIPT_BLOB,
         "R7_Git_receipt_domain")
    need(all(not path.is_symlink() for path in prior.rglob("*"))
         and {path.relative_to(prior).as_posix() for path in prior.rglob("*") if path.is_file()} == set(entries),
         "R7_checkout_exact_domain")
    original = old.fixed(native_root / D, old.R62, old.R62_BLOB)
    need(original.archive(repo, archive_path, REL, EVIDENCE, RECEIPT_BLOB, ZIP_SHA, MEMBERS) == receipt,
         "R7_original_R62_archive_audit")
    for name, oid in entries.items():
        need(blob(exact_file(prior / name)) == oid, "R7_actual_Git_blob:" + name)
    return receipt_bytes


def saved_plan(main, native_root, prior):
    selector = main.selection()
    frozen, plan = read(prior / "r66-r17-child-frozen.json"), read(prior / "r66-r17-child-live-plan.json")
    derived = saved_frozen(selector, native_root, prior)
    need(raw(derived) == raw(frozen) and frozen["boot"] == plan["boot"] == OLD_BOOT
         and frozen["runner"] == plan["runner"] == OLD_RUNNER
         and plan["frozen_sha256"] == h(exact_file(prior / "r66-r17-child-frozen.json")),
         "historical_frozen_selection_rederived")
    chosen = frozen["selected"]
    reports = selector._reports(prior, "heldout", ("original", chosen))
    comparisons = {}
    for mode, report in reports.items():
        need(report["boot"] == OLD_BOOT and report["runner"] == OLD_RUNNER
             and report["frozen_sha256"] == plan["frozen_sha256"] and report["selected"] == chosen
             and report["source_root"] == frozen["source_root"]
             and report["train_keys"] == frozen["train_keys"] and report["heldout_keys"] == frozen["heldout_keys"]
             and plan["heldout_receipts"][mode] == h(exact_file(prior / ("r66-r17-heldout-" + mode + ".json"))),
             "historical_heldout_binding")
        for order in selector.ORDERS:
            old_cpu = report["observations"][order]["original"]["median_cpu_ns"]
            candidate_cpu = report["observations"][order][chosen]["median_cpu_ns"]
            comparisons[mode + "-" + order] = dict(original_cpu_ns=old_cpu, candidate_cpu_ns=candidate_cpu,
                retained_with_margin=candidate_cpu * 100 <= old_cpu * 95)
    need(chosen == plan["selected"] == plan["provisional"] == "child_4mib_32entries"
         and plan["selected_config"] == CHILD_CONFIG and plan["budget"] == selector.budget(CHILD_CONFIG)
         and all(row["retained_with_margin"] for row in comparisons.values())
         and comparisons == plan["comparisons"] and plan["root"] == MAIN and plan["tree"] == TREE
         and plan["source_pins"] == selector.SOURCES and plan["resource_contract"] == selector.CONTRACT
         and plan["experiment_sources"] == selector._own_sources()
         and plan["input_disjoint"] is plan["local_boundary_gain_only"] is True
         and plan["whole_cycle_comparison_performed"] is plan["joint_native_speedup_certified"] is False
         and plan["workload"] == selector.workload()
         and all(plan[key] == value for key, value in selector.FLAGS.items()), "historical_child_plan_contract")
    parse = main.helper("r66_r17_r5_parse_choice.py").audit_saved(
        prior, expected_boot=OLD_BOOT, expected_runner=OLD_RUNNER)
    need(parse["selected"] == "capacity16_min4096"
         and parse["selected_config"] == dict(max_entries=16, min_input_bytes=4096), "R7_parse_choice_retained")
    return plan, h(exact_file(prior / "r66-r17-child-live-plan.json")), parse


def saved_cycles(prior, main, plan_sha, parse_sha):
    outcomes = read(prior / "r66-r17-r4-trial-outcomes.json")
    need(outcomes["schema"] == "r66-r17-r4-trial-outcomes-v1"
         and outcomes["verification_head"] == R7_CANDIDATE
         and outcomes["boot"] == OLD_BOOT and outcomes["runner"] == OLD_RUNNER
         and outcomes["fixed_execution_root"] == MAIN and outcomes["fixed_execution_tree"] == TREE
         and outcomes["plan_sha256"] == plan_sha and outcomes["parse_plan_sha256"] == parse_sha
         and outcomes["main_blob"] == R7_MAIN_BLOB and outcomes["helper_source_blobs"] == main.HELPER_PINS
         and outcomes["trial_order"] == ORDER and outcomes["candidate_skipped_for_no_change"] is False
         and set(outcomes["trials"]) == {"candidate", "control"}, "saved_outcome_context")
    audit = main.helper(TRIAL_AUDIT)
    reports = {}
    for trial, directory in (("candidate", prior), ("control", prior / "r17-control-evidence")):
        marker = read(directory / "r66-r17-trial.json")
        need(marker["trial"] == trial and marker["boot"] == OLD_BOOT
             and marker["plan_sha256"] == plan_sha and marker["source_root"] == MAIN
             and marker["source_tree"] == TREE
             and h(exact_file(directory / "r66-r17-child-live-plan.json")) == plan_sha
             and h(exact_file(directory / "r66-r15-live-plan.json")) == parse_sha,
             "historical_trial_namespace")
        need(set(outcomes["trials"][trial]) == set(MODES), "all_attempts_retained")
        reports[trial] = {}
        for mode in MODES:
            path = prior / ("r66-r17-r4-cycle-" + trial + "-" + mode + ".json")
            row = read(path)
            cycle_path = directory / ("r65-cycle-" + mode + ".json")
            need(row == outcomes["trials"][trial][mode] and row["cycle_present"] is True
                 and row["main_blob_before"] == row["main_blob_after"] == R7_MAIN_BLOB
                 and row["helper_blobs_before"] == row["helper_blobs_after"] == main.HELPER_PINS
                 and row["cycle_sha256"] == h(exact_file(cycle_path)), "historical_attempt_bytes")
            summary = audit.inspect_cycle(read(cycle_path), mode, OLD_BOOT, row["exit_code"])
            summary.update(cycle_sha256=row["cycle_sha256"], attempt_record_sha256=h(exact_file(path)))
            expected = "CENSORED_CPU_BUDGET" if (trial, mode) == ("control", "optimized") else "FULL_CYCLE_RECORD"
            need(summary["status"] == expected and summary["total_cpu_usec"] == EXPECTED_CPU[trial][mode],
                 "R7_actual_cycle_classification")
            reports[trial][mode] = summary
    previous_end, groups = None, set()
    for key in ORDER:
        trial, mode = key.split("-", 1)
        row = reports[trial][mode]
        need(row["outer_cgroup"] not in groups and (previous_end is None or previous_end <= row["start_ns"]),
             "same_boot_disjoint_saved_cycles")
        previous_end = row["end_ns"]
        groups.add(row["outer_cgroup"])
    return outcomes, reports


# The two historical adapters below retain the original mathematical/stream
# validators. Only their explicit context boundary changes: source_root is a
# saved path label, and expected_boot is an argument, never the current boot.

def saved_frozen(selector, native_root, out):
    root = native_root
    _canonical, _reports, _profile = selector._canonical, selector._reports, selector._profile
    CONFIGS, MODES, ORDERS = selector.CONFIGS, selector.MODES, selector.ORDERS
    _own_sources, workload, budget = selector._own_sources, selector.workload, selector.budget
    SOURCES, INPUTS, CONTRACT, FLAGS = selector.SOURCES, selector.INPUTS, selector.CONTRACT, selector.FLAGS
    cycle, types = _canonical(root)
    reports = _reports(out, "train", ("original",) + tuple(CONFIGS))
    normal = reports["normal"]
    profile, profile_sha = _profile(out)
    need(Path(normal["source_root"]).is_absolute()
         and normal["selected"] is normal["frozen_sha256"] is None, "training_scope")
    coordinates = tuple(mode + "-" + order for mode in MODES for order in ORDERS)
    protected = ("cpu_limit", "wall_limit", "exact_bytes", "source_contract", "current_observation",
                 "combined_cache_bytes", "combined_cache_entries", "process_thread_local")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)), tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(
        coordinate, tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == coordinate or name in protected else 0.0) for name in names)))
        for coordinate in coordinates)
    policy = types.SelfOrganizationPolicy(max_candidates=len(CONFIGS), max_changed_coordinates=len(coordinates),
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True)
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    candidates, reasons, ratios = [], {}, {}
    for name in CONFIGS:
        ratios[name] = {mode + "-" + order: row["observations"][order][name]["median_cpu_ns"] /
                        row["observations"][order]["original"]["median_cpu_ns"]
                        for mode, row in reports.items() for order in ORDERS}
        eligible = all(row["observations"][order][name]["median_cpu_ns"] * 100 <=
                       row["observations"][order]["original"]["median_cpu_ns"] * 95
                       for row in reports.values() for order in ORDERS)
        if eligible:
            candidates.append(types.FiniteStructureCandidate(name, state.digest,
                tuple(sorted((key, value - 1.0) for key, value in ratios[name].items())), diagnosis.digest))
        else:
            reasons[name] = "NO_COMMON_FIVE_PERCENT_BOUNDARY_MARGIN"
    evaluated = cycle.evaluate_finite_candidates(state, tuple(candidates), contexts, policy)
    selected = cycle.select_internal_candidate(evaluated)
    chosen = selected[1].candidate_id if selected else None
    return dict(schema="r66-r17-r4-child-frozen-selection-v1", source_root=normal["source_root"],
        boot=normal["boot"], runner=normal["runner"], root=MAIN, tree=TREE, source_pins=SOURCES,
        experiment_sources=_own_sources(), input_sha256=INPUTS, configuration_matrix=CONFIGS,
        workload=workload(), profile_basis=profile, profile_binding_sha256=profile_sha,
        train_keys=normal["train_keys"], heldout_keys=normal["heldout_keys"], input_disjoint=True,
        training_receipts={mode: h((Path(out) / ("r66-r17-train-" + mode + ".json")).read_bytes()) for mode in MODES},
        selected=chosen, selected_config=CONFIGS[chosen] if chosen else None,
        status="PROVISIONAL" if chosen else "NO_CHANGE", no_change_permitted=True,
        baseline_candidate="NO_CHANGE", baseline_policy="original", local_margin_percent=5,
        source_state=state.to_dict(), contexts=[context.to_dict() for context in contexts],
        policy=policy.to_dict(), diagnosis=diagnosis.to_dict(), ratios=ratios, reasons=reasons,
        evaluated=[dict(state=s.to_dict(), candidate=c.to_dict(), assessment=a.to_dict()) for s,c,a in evaluated],
        resource_contract=CONTRACT, budget=budget(CONFIGS[chosen] if chosen else None), **FLAGS)


def historical_pair(cost, main, directory, trial, mode, kind, configuration, budget, plan_sha, parse_sha,
                    cycle, modules, main_blob, expected_boot):
    stream, partial_native_scope = cost.stream, cost.partial_native_scope
    identity_join, archive_prefix = cost.identity_join, cost.archive_prefix
    file_bytes, FLAGS = cost.file_bytes, cost.FLAGS
    checkpoints, wrapper, native, integration = modules
    parent_paths = sorted(directory.glob("r66-r17-r6-parent-cost-" + mode + "-*.jsonl"))
    child_paths = sorted(directory.glob("r66-r17-child-" + mode + "-*.jsonl"))
    need(len(parent_paths) == len(child_paths) == 1, "one_parent_and_child_stream:" + trial + ":" + mode + ":" + kind)
    parent_rows, parent_binding = stream(parent_paths[0], checkpoints.POLICY)
    child_rows, child_binding = stream(child_paths[0], integration.CHECKPOINT_POLICY)
    context = parent_rows[0]["context"]
    expected = dict(boot=expected_boot, kind=kind, mode=mode, trial=trial,
        root_head=main.MAIN, root_tree=main.TREE, main_blob=main_blob,
        helper_source_blobs=main.HELPER_PINS, parse_plan_sha256=parse_sha, child_plan_sha256=plan_sha)
    need(all(context[key] == value for key, value in expected.items())
         and type(context["pid"]) is int and context["pid"] > 0
         and type(context["thread_id"]) is int and context["thread_id"] > 0
         and parent_paths[0].name == "r66-r17-r6-parent-cost-" + mode + "-" + str(context["pid"]) + ".jsonl",
         "current_parent_context_binding")
    parent_validation = checkpoints.validate_rows(parent_rows, context)
    previous = None
    for row in parent_rows:
        cost = row["wrapper_cost"]
        need(cost["mode"] == mode and cost["shared_cap_bytes"] == budget["shared_bytes"]
             and cost["shared_entry_limit"] == budget["shared_entries"], "wrapper_selected_budget_and_mode")
        wrapper.validate_report(cost, context["pid"], expected_thread=context["thread_id"],
            previous=previous, expected_observer_blob=main.HELPER_PINS[WRAPPER])
        need(cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "parent_within_saved_cycle")
        previous = cost
    integration._validate_checkpoint_schedule(child_rows)
    identity = child_rows[0]["identity"]
    scope, context_files = partial_native_scope(directory, mode, kind)
    identity_join(identity, context, scope)
    need(child_paths[0].name == "r66-r17-child-" + mode + "-" + str(identity["pid"]) + ".jsonl",
         "child_filename_identity")
    previous = previous_native = None
    archive_latest = native_validation = None
    for row in child_rows:
        need(row["schema"] == "r66-r17-r3-child-prefix-v1"
             and row["identity"] == identity and row["kind"] == kind and row["mode"] == mode
             and row["trial"] == trial and row["plan_sha256"] == plan_sha
             and row["configuration"] == configuration and row["source_pins"] == integration.SOURCE_PINS
             and row["fixed_execution_root"] == main.MAIN and row["fixed_execution_tree"] == main.TREE
             and row["candidate_main_blob"] == main_blob
             and row["candidate_helper_blob"] == main.HELPER_PINS[INTEGRATION]
             and row["candidate_cache_blob"] == main.HELPER_PINS[CACHE]
             and row["native_cost_observer_blob"] == main.HELPER_PINS[NATIVE]
             and row["native_cost"]["observer_blob"] == main.HELPER_PINS[NATIVE],
             "current_child_source_plan_identity")
        need(row["prefix_only"] is True and row["complete_lifetime_claimed"] is False
             and row["cache_owner_is_native_child"] is row["original_current_reads_retained"] is True
             and row["parent_cache_inherited"] is row["restored_results_transferred"]
             is row["qualification_results_cached"] is False
             and all(row[key] is False for key in ("authority", "execution_permission", "production_activation",
                 "current_main_certified", "independent_runner_certified")), "child_prefix_only_scope")
        for key in ("monotonic_ns", "process_cpu_ns", "checkpoint_cpu_ns_before"):
            need(type(row[key]) is int and row[key] >= 0
                 and (previous is None or row[key] >= previous[key]), "child_timer_monotonic:" + key)
        need(cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "child_within_saved_cycle")
        archive_latest = archive_prefix(row, previous, configuration, identity)
        need(row["distill"]["calls"] == row["distill"]["original_calls"]
             and row["distill"]["results_cached"] is False, "distill_remains_observation_only")
        native_validation = native.validate_report(row["native_cost"], identity, previous=previous_native)
        previous_native, previous = row["native_cost"], row
    final_path = directory / ("r66-r17-parent-" + mode + ".json")
    final_report = "NO_DATA"
    if final_path.exists():
        final = read(final_path)
        need(final["pid"] == context["pid"] and final["boot"] == context["boot"]
             and final["kind"] == kind and final["mode"] == mode and final["trial"] == trial
             and final["root_head"] == main.MAIN and final["root_tree"] == main.TREE
             and final["parse_plan_sha256"] == parse_sha and final["child_plan_sha256"] == plan_sha
             and final["child_config"] == configuration and final["helper_source_blobs"] == main.HELPER_PINS
             and final["parent_cost_prefix_file"] == parent_paths[0].name
             and final["parent_cost_prefix_only"] is final["cost_observer_cpu_in_original_cycle"] is True,
             "optional_final_parent_binding")
        wrapper.validate_report(final["wrapper_cost_observation"], context["pid"],
            expected_thread=context["thread_id"], previous=parent_rows[-1]["wrapper_cost"],
            expected_observer_blob=main.HELPER_PINS[WRAPPER])
        final_report = dict(path=final_path.name, sha256=h(file_bytes(final_path)),
            worker_exception=final["worker_exception"], worker_cpu_ns=final["worker_cpu_ns"],
            terminal_parent_observed=parent_rows[-1]["terminal"], original_native_oracle_completed=False)
    return dict(schema="r66-r17-r6-joined-prefix-cost-v1", trial=trial, mode=mode, kind=kind,
        parent_stream=parent_binding, child_stream=child_binding, parent_context=context,
        child_identity=identity, original_context_files=context_files,
        original_context_scope=scope, identity_joined=True, configuration=configuration, budget=budget,
        parent_prefix_validation=parent_validation, native_cost_validation=native_validation,
        wrapper_cost_latest=parent_rows[-1]["wrapper_cost"], native_cost_latest=child_rows[-1]["native_cost"],
        archive_latest=archive_latest, parent_final_report=final_report,
        parent_terminal_observed=parent_rows[-1]["terminal"], child_terminal_observed=child_rows[-1]["terminal"],
        parent_process_cpu_ns=dict(first=parent_rows[0]["process_cpu_ns"], last=parent_rows[-1]["process_cpu_ns"]),
        child_process_cpu_ns=dict(first=child_rows[0]["process_cpu_ns"], last=child_rows[-1]["process_cpu_ns"]),
        parent_checkpoint_cpu_ns_before=parent_rows[-1]["checkpoint_cpu_ns_before"],
        child_checkpoint_cpu_ns_before=child_rows[-1]["checkpoint_cpu_ns_before"],
        ipc_forwarded=child_rows[-1]["ipc_forwarded"], ipc_attempted=child_rows[-1]["ipc_attempted"],
        prefix_only=True, complete_lifetime_claimed=False, timers_added_across_domains=False,
        original_context_count_is_complete_oracle=False, **FLAGS)


def diagnostic_audit(prior, receipt_bytes, native_root, source_dir=None):
    """Pure saved R7 re-audit; never execute a Native workload or live guard."""
    before = dict(os.environ)
    source_dir = HERE.parent if source_dir is None else source_dir
    main = fixed(source_dir, R7_MAIN, R7_MAIN_BLOB)
    old7 = retained(source_dir)
    receipt = receipt_from_bytes(receipt_bytes, main)
    main.helper(TRIAL_AUDIT)._module(main)
    checked = {}

    def get(name):
        data = exact_file(prior / name)
        need(name in receipt["files"] and h(data) == receipt["files"][name], "saved_R7_document:" + name)
        checked[name] = h(data)
        return json.loads(data)

    result = get("r66-r17-result.json")
    need(checked["r66-r17-result.json"] == RESULT_SHA
         and blob(exact_file(prior / "r66-r17-result.json")) == RESULT_BLOB
         and all(receipt[key] == value for key, value in result.items()), "R7_result_receipt_exact")
    inspect_result(result, main)
    historical = get("r66-r17-r7-parent-audit.json")
    need(historical["verification_head"] == R7_CANDIDATE
         and historical["current_boot"] == OLD_BOOT and historical["current_runner"] == OLD_RUNNER
         and historical["fixed_execution_root"] == MAIN and historical["fixed_execution_tree"] == TREE
         and historical["observed_main"] == OBSERVED_MAIN and historical["observed_main_tree"] == OBSERVED_MAIN_TREE
         and historical["live_source_blob"] == R7_MAIN_BLOB
         and historical["parent_source_blob"] == R7_PARENT_BLOB
         and historical["prior_failure_audit_sha256"] == R7_PRIOR_SHA
         and historical["historical_parent_called"] is historical["historical_GITHUB_SHA_substituted"] is False
         and historical["historical_and_current_clocks_compared"] is False
         and historical["all_R5_artifact_bytes_checked"] is historical["all_R6_artifact_bytes_checked"] is True
         and all(historical[key] == value for key, value in FLAGS.items()), "R7_historical_parent_binding")
    get("r66-r17-r7-prior-failure-audit.json")
    need(checked["r66-r17-r7-prior-failure-audit.json"] == R7_PRIOR_SHA, "R7_retained_failures_unchanged")
    plan, plan_sha, parse = saved_plan(main, native_root, prior)
    need(plan_sha == result["child_plan_sha256"] and parse["original_plan_sha256"] == result["parse_plan_sha256"],
         "R7_local_plans_bound_to_result")
    outcomes, cycles = saved_cycles(prior, main, plan_sha, parse["original_plan_sha256"])
    need(cycles == result["cycle_records"]
         and h(exact_file(prior / "r66-r17-r4-trial-outcomes.json")) == result["outcomes_sha256"],
         "R7_actual_cycles_rederived")
    outcome_audit = get("r66-r17-r4-trial-outcome-audit.json")
    need(checked["r66-r17-r4-trial-outcome-audit.json"] == result["outcome_audit_sha256"]
         and outcome_audit["trials"] == cycles and outcome_audit["candidate_full_cycle_records"] is True
         and outcome_audit["control_full_cycle_records"] is False
         and outcome_audit["original_native_oracle_called_here"] is False,
         "R7_outcome_audit_keeps_oracle_separate")
    trial = get("r66-r17-trial-audit.json")
    need(checked["r66-r17-trial-audit.json"] == result["trial_audit_sha256"]
         and trial["boot"] == OLD_BOOT and trial["runner"] == OLD_RUNNER and trial["trial"] == "candidate"
         and trial["original_native_oracle_completed"] is True
         and trial["whole_cycle_cpu_usec"] == EXPECTED_CPU["candidate"]
         and trial["child_plan_sha256"] == plan_sha and trial["child_config"] == CHILD_CONFIG
         and trial["source_pins"] == main.HELPER_PINS
         and trial["headroom_target_usec"] == HEADROOM and trial["headroom_observed"] is False
         and all(trial[key] == value for key, value in main.FLAGS.items()), "R7_candidate_oracle_scope")
    retained_r10 = main.r15_at().r10_at()
    r9 = retained_r10.r9_at()
    original = fixed(source_dir, main.I_SOURCE, main.I_BLOB)
    reconstructed = original.audit(retained_r10, r9, native_root, prior, OLD_BOOT, OLD_RUNNER)
    need(reconstructed == trial["raw_oracle"], "R7_full_saved_original_oracle_rederived")
    prior_oracle = get("r66-r10-independent-prior-audit.json")["prior"]
    need(reconstructed["oracle"]["raw"]["projection"] == prior_oracle["oracle"]["raw"]["projection"]
         and reconstructed["oracle"]["history"] == prior_oracle["oracle"]["history"]
         and reconstructed["restored"] == prior_oracle["restored"], "R7_retained_original_semantics")
    integration = main.integration()
    worker = main.helper("r66_r17_r5_parent_worker_binding.py")
    for mode in MODES:
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            directory = prior / "reexecution/replay" / sub
            path = directory / ("r66-r17-parent-" + mode + ".json")
            parent = read(path)
            shared = read(directory / ("r66-r9-shared-" + mode + ".json"))
            restored = read(directory / ("r66-r10-restore-" + mode + ".json"))
            child = integration.audit_prefixes(directory, mode, kind, plan_sha, CHILD_CONFIG, "candidate")
            worker_binding = worker.audit_parent_worker(directory, kind, mode, OLD_BOOT, parent["pid"])
            need(parent["boot"] == OLD_BOOT and parent["kind"] == kind and parent["mode"] == mode
                 and parent["trial"] == "candidate" and parent["root_head"] == MAIN and parent["root_tree"] == TREE
                 and parent["child_config"] == CHILD_CONFIG and parent["child_plan_sha256"] == plan_sha
                 and parent["parse_plan_sha256"] == parse["original_plan_sha256"]
                 and parent["helper_source_blobs"] == main.HELPER_PINS and parent["audit_error"] is None
                 and child["latest"]["identity"]["parent_pid"] == parent["pid"]
                 and parent["parse_cache_enabled"] is parent["parse_dispatch_installed"] is True
                 and parent["parse_reservation_only"] is False
                 and parent["selected_parse_config"] == parse["selected_config"], "R7_parent_child_saved_contract")
            budget = plan["budget"]
            for prefix, stats in (("parse", parent["stats"]), ("shared", shared["stats"]), ("restore", restored["stats"])):
                need(parent[prefix + "_bytes"] == budget[prefix + "_bytes"]
                     and parent[prefix + "_entries"] == budget[prefix + "_entries"]
                     and stats["peak_accounted_cache_bytes"] <= budget[prefix + "_bytes"]
                     and stats["entries"] <= budget[prefix + "_entries"], "R7_parent_allocation")
            need(sum(row["peak_accounted_cache_bytes"] for row in (parent["stats"], shared["stats"], restored["stats"]))
                 + child["peak_accounted_cache_bytes"] <= 67108864
                 and sum(row["entries"] for row in (parent["stats"], shared["stats"], restored["stats"]))
                 + child["entries"] <= 512, "R7_simultaneous_cache_budget")
            expected = dict(report_sha256=h(exact_file(path)), parent_stats=parent["stats"], shared_stats=shared["stats"],
                restoration_stats=restored["stats"], child=child, original_worker_binding=worker_binding)
            need(trial["parent_child_reports"][kind + "-" + mode] == expected,
                 "R7_candidate_saved_worker_audit_rederived")
    cost = main.helper(COST_AUDIT)
    saved_cost = get("r66-r17-r6-cost-audit.json")
    need(checked["r66-r17-r6-cost-audit.json"] == result["cost_audit_sha256"]
         and saved_cost["status"] == "PREFIX_COST_OBSERVATIONS_REDERIVED"
         and saved_cost["audit_source_blob"] == main.HELPER_PINS[COST_AUDIT]
         and saved_cost["boot"] == OLD_BOOT and saved_cost["runner"] == OLD_RUNNER
         and saved_cost["verification_head"] == R7_CANDIDATE
         and saved_cost["main_blob"] == R7_MAIN_BLOB and saved_cost["helper_source_blobs"] == main.HELPER_PINS
         and saved_cost["cycle_records"] == cycles
         and saved_cost["prefix_only"] is saved_cost["partial_observation_scope"] is True
         and saved_cost["complete_lifetime_claimed"] is saved_cost["nested_CPU_added"] is False
         and all(saved_cost[key] == value for key, value in cost.FLAGS.items()), "R7_cost_prefix_scope")
    modules = tuple(main.helper(name) for name in (CHECKPOINTS, WRAPPER, NATIVE, INTEGRATION))
    pairs, identities = {}, set()
    for trial_name, directory in (("control", prior / "r17-control-evidence"), ("candidate", prior)):
        config = ZERO_CONFIG if trial_name == "control" else CHILD_CONFIG
        for mode in MODES:
            for kind, sub in (("old", "crash"), ("fresh", "fresh")):
                key = trial_name + "-" + mode + "-" + kind
                pair = historical_pair(cost, main, directory / "reexecution/replay" / sub, trial_name, mode, kind,
                    config, main.selection().budget(config), plan_sha, parse["original_plan_sha256"],
                    cycles[trial_name][mode], modules, R7_MAIN_BLOB, OLD_BOOT)
                identity = pair["child_identity"]
                incarnation = (identity["boot_id"], identity["pid"], identity["start_ticks"])
                need(incarnation not in identities, "R7_distinct_child_incarnations")
                identities.add(incarnation)
                pairs[key] = pair
    need(pairs == saved_cost["parent_child_pairs"] and len(pairs) == saved_cost["pairs"] == 8
         and sum(row["parent_stream"]["records"] for row in pairs.values()) == saved_cost["parent_records"] == 234
         and sum(row["child_stream"]["records"] for row in pairs.values()) == saved_cost["child_records"] == 242
         and pairs["control-optimized-fresh"]["parent_final_report"] == "NO_DATA"
         and all(not row["child_terminal_observed"] for key, row in pairs.items() if key.endswith("-old")),
         "R7_cost_prefixes_exact_and_partial")
    need(dict(os.environ) == before, "saved_R7_environment_unchanged")
    return dict(schema="r66-r17-r10-R7-prior-diagnostic-audit-v1", saved_status=result["status"],
        historical_run_id=49004925079, historical_target=R7_CANDIDATE, historical_tree=R7_TREE,
        historical_boot=OLD_BOOT, historical_runner=OLD_RUNNER,
        saved_candidate_cycles_completed=True, saved_candidate_original_oracle_completed=True,
        saved_original_oracle_rederived_from_raw_bytes=True, saved_control_optimized_CPU_failure_preserved=True,
        saved_control_full_oracle_completed=False, cycle_records=cycles,
        candidate_cpu_usec=EXPECTED_CPU["candidate"], control_observed_cpu_usec=EXPECTED_CPU["control"],
        original_resource_limits=LIMITS, headroom_target_usec=HEADROOM, headroom_observed=False,
        additional_cpu_reduction_to_target_usec={mode: EXPECTED_CPU["candidate"][mode] - HEADROOM for mode in MODES},
        full_cycle_comparisons=None, control_censor_is_completed_performance=False,
        diagnostic_completion_is_adoption=False, saved_result_blob=RESULT_BLOB, saved_result_sha256=RESULT_SHA,
        original_raw_auditor_blob=main.I_BLOB, original_raw_oracle_sha256=h(raw(reconstructed)),
        raw_request_rows_reaudited=reconstructed["oracle"]["raw"]["raw_request_rows_audited"],
        additional_offline_negative_fixture_refusals=reconstructed["oracle"]["raw"]["additional_negative_fixture_refusals"],
        local_child_config=CHILD_CONFIG, local_child_plan_sha256=plan_sha,
        local_parse_raw_audit=parse, local_selection_is_full_performance_certification=False,
        shared_budget=plan["budget"], saved_cost_audit_sha256=result["cost_audit_sha256"],
        parent_child_pairs_reaudited=len(pairs), parent_prefix_records=234, child_prefix_records=242,
        cost_observations_are_prefixes=True, missing_final_reports_preserved=True,
        old_intentional_crash_child_terminal_absence_preserved=True,
        post_cycle_original_oracle_and_cost_audit_CPU_ns=None,
        post_cycle_CPU_status="NO_DATA_NOT_TIMED_SEPARATELY",
        saved_cycle_CPU_includes_in_cycle_observers=True,
        saved_cycle_CPU_includes_post_cycle_finish_audit=False,
        external_CI_wall_time_is_CPU=False, pipeline_total_CPU_ns=None,
        R16_R2_external_launcher_upper_bound_has_identical_measurement_boundary=False,
        artifact_id=ARTIFACT, artifact_bytes=ZIP_BYTES, artifact_members=MEMBERS, archive_sha256=ZIP_SHA,
        receipt_blob=RECEIPT_BLOB, receipt_sha256=RECEIPT_SHA,
        evidence_commit=EVIDENCE, evidence_subtree=SUBTREE, saved_documents=checked,
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        historical_and_current_clocks_compared=False, new_Native_execution_performed=False,
        current_environment_unchanged=True, margin_or_resource_limits_relaxed=False, **FLAGS)



def current_main_compatibility(repo, old7):
    historical = old7.main_compatibility(repo)
    rows = subprocess.check_output(["git", "-C", str(repo), "diff", "--name-status", "--no-renames",
                                    OBSERVED_MAIN, LIVE_OBSERVED_MAIN]).decode().splitlines()
    need(rows == ["M\tAGENTS.md"], "current_main_only_AGENTS_change")
    need(rev(repo, LIVE_OBSERVED_MAIN + "^") == AUTHORIZATION_MAIN
         and rev(repo, AUTHORIZATION_MAIN + "^") == OBSERVED_MAIN
         and rev(repo, LIVE_OBSERVED_MAIN + ":AGENTS.md") == "ebd3c63700bf9c1ba0dd05116e71a94b3371c0bb"
         and rev(repo, LIVE_OBSERVED_MAIN + "^{tree}") == LIVE_OBSERVED_MAIN_TREE,
         "current_main_exact_lineage")
    for name, expected in old7.COMMON_TREES.items():
        need(rev(repo, LIVE_OBSERVED_MAIN + ":" + name) == expected,
             "unchanged_live_Native_source_subtree:" + name)
    return dict(historical_compatibility=historical, observed_main=LIVE_OBSERVED_MAIN,
        observed_main_tree=LIVE_OBSERVED_MAIN_TREE, previous_observed_main=OBSERVED_MAIN,
        exact_current_delta=rows, unchanged_Native_subtrees=old7.COMMON_TREES,
        Native_source_compatibility_verified=True, current_Native_qualification_constructed=False,
        same_source_is_same_root=False, original_resource_limits_relaxed=False)


def later_prior_audit(repo, r8zip, r9zip):
    """Read actual saved archive bytes and rederive failures/finite medians.

    No historical process environment is substituted and no saved completion
    label is used as a new execution receipt. R8 costs are retained as exact
    historical bytes; its four CPU censor records are independently inspected.
    """
    r8ref = "4ab017693add2117133e29dbfe50fa5fa1cf2d38"
    r8head = "16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1"
    r8rel = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r8-inner-cost-observation-49010524025-1"
    r8dir = repo / r8rel
    receipt_bytes = exact_file(r8dir / "receipt.json")
    need(h(receipt_bytes) == "1c0260016549f19b7cd910778cdbfd2607fa963e18e53a750159d505b89c5c9e"
         and blob(receipt_bytes) == "4f77a369b7f9504446ecffd2bd750e2528ba02f9", "exact_R8_receipt")
    receipt = json.loads(receipt_bytes)
    r8data = exact_file(r8zip)
    need(len(r8data) == 7042103
         and h(r8data) == "fad85f71f642f04e1f7ad2df3266abf145c4718aa496505f1ad1b103c9478d96",
         "exact_R8_zip")
    tree = subprocess.check_output(["git", "-C", str(repo), "ls-tree", "-rz", r8ref + ":" + r8rel])
    entries = {}
    for row in tree.split(b"\0"):
        if row:
            metadata, name = row.split(b"\t", 1)
            mode, kind, oid = metadata.decode().split()
            need(mode == "100644" and kind == "blob" and name.decode() not in entries, "R8_Git_domain")
            entries[name.decode()] = oid
    need(set(entries) == set(receipt["files"]) | {"receipt.json"}
         and len(receipt["files"]) == 1406, "R8_exact_member_domain")
    for name, oid in entries.items():
        need(blob(exact_file(r8dir / name)) == oid, "R8_committed_member:" + name)
    with zipfile.ZipFile(r8zip) as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == 1406 and set(names) == set(receipt["files"])
             and archive.testzip() is None, "R8_zip_CRC_and_domain")
        for name in names:
            path = PurePosixPath(name)
            need(not path.is_absolute() and ".." not in path.parts, "R8_member_path")
            content = archive.read(name)
            need(h(content) == receipt["files"][name] and content == exact_file(r8dir / name),
                 "R8_actual_archive_bytes:" + name)
    need(rev(repo, r8ref + "^") == r8head
         and rev(repo, "HEAD:" + r8rel) == rev(repo, r8ref + ":" + r8rel), "R8_retained_evidence_tree")
    oldmain = fixed(HERE.parent, "r66_r17_r8_native_child_restoration.py", "e71002bfab463ccffe6b6d3c6a96c6684d76ab59")
    for name, expected in oldmain.HELPER_PINS.items():
        need(blob(exact_file(HERE.parent / name)) == rev(repo, r8head + ":" + D + name) == expected,
             "R8_saved_source:" + name)
    oldaudit = fixed(HERE.parent, "r66_r17_r8_trial_audit.py", "3c97e8377fd3a0b8f4b85e0f73e7195c7648be5a")
    outcomes = read(r8dir / "r66-r17-r4-trial-outcomes.json")
    result = read(r8dir / "r66-r17-result.json")
    need(receipt["tested_head"] == receipt["verification_head"] == outcomes["verification_head"] == r8head
         and receipt["run_id"] == "49010524025" and receipt["verification_step_outcome"] == "failure"
         and result["status"] == receipt["status"] == "R66_R17_R8_CANDIDATE_NATIVE_FAILURE"
         and outcomes["trial_order"] == ORDER and outcomes["main_blob"] == "e71002bfab463ccffe6b6d3c6a96c6684d76ab59"
         and outcomes["helper_source_blobs"] == oldmain.HELPER_PINS
         and receipt["full_adoption_gate_satisfied"] is receipt["candidate_certified"]
             is receipt["full_original_native_oracle_completed"] is False,
         "R8_failure_scope")
    cycles = {}
    previous_end = None
    groups = set()
    for pair in ORDER:
        trial, mode = pair.split("-", 1)
        directory = r8dir / "r17-control-evidence" if trial == "control" else r8dir
        row = outcomes["trials"][trial][mode]
        raw_cycle = exact_file(directory / ("r65-cycle-" + mode + ".json"))
        attempt_path = r8dir / ("r66-r17-r4-cycle-" + trial + "-" + mode + ".json")
        need(read(attempt_path) == row and row["cycle_sha256"] == h(raw_cycle), "R8_actual_trial_bytes")
        checked = oldaudit.inspect_cycle(json.loads(raw_cycle), mode, outcomes["boot"], row["exit_code"])
        checked.update(cycle_sha256=h(raw_cycle), attempt_record_sha256=h(exact_file(attempt_path)))
        need(checked == result["cycle_records"][trial][mode] == receipt["cycle_records"][trial][mode]
             and checked["status"] == "CENSORED_CPU_BUDGET"
             and checked["outer_cgroup"] not in groups
             and (previous_end is None or previous_end <= checked["start_ns"]), "R8_four_original_CPU_censors")
        groups.add(checked["outer_cgroup"])
        previous_end = checked["end_ns"]
        cycles[pair] = checked

    r9ref = "366803c2d14c39f3c2f172dc3780b4992fd09e93"
    r9head = "8f83cfe519776f185f32958b9c365d43a5b8fb28"
    r9rel = "research/minimal_core/analysis/r66_r17_r9_recovery_acceptance_serialization_20261213"
    r9dir = repo / r9rel
    manifest_bytes = exact_file(r9dir / "evidence/post-audit.json")
    need(h(manifest_bytes) == "e6bb7c99a6fd8f22fb543bc82093b4b4018c1e8f73e858b1b06c5a2ee4568129"
         and blob(manifest_bytes) == "8d0e601469ffc30037d5db60a9e66be4baf3dbc2", "R9_manifest_bytes")
    manifest = json.loads(manifest_bytes)
    r9data = exact_file(r9zip)
    need(len(r9data) == 19156 and h(r9data) == "1fdeb1e9a1da2a60ca710f03d5498a24f3591dd1ba20477a53e0df804a6634cd",
         "exact_R9_zip")
    sources = {
        "ci_driver.py": (r9head, r9rel + "/ci_driver.py"),
        "probe.py": (r9head, r9rel + "/probe.py"),
        "typed_handoff_adapter.py": (MAIN, "research/minimal_core/r3/typed_handoff_adapter.py"),
        "lifecycle_common.py": (MAIN, "research/minimal_core/r22/lifecycle_common.py"),
        "memory_image.py": (MAIN, "research/minimal_core/r23/memory_image.py"),
    }
    actual = {}
    with zipfile.ZipFile(r9zip) as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == 12 and set(names) == set(manifest["files"])
             and archive.testzip() is None, "R9_zip_CRC_and_domain")
        for name in names:
            need(PurePosixPath(name).name == name, "R9_flat_member")
            content, expected = archive.read(name), manifest["files"][name]
            need(len(content) == expected["bytes"] and h(content) == expected["sha256"]
                 and blob(content) == expected["git_blob"], "R9_actual_member_digest:" + name)
            ref, relative = sources.get(name, (r9ref, r9rel + "/evidence/" + name))
            need(rev(repo, ref + ":" + relative) == expected["git_blob"]
                 and exact_file(repo / relative) == content, "R9_source_or_result_binding:" + name)
            actual[name] = content
    reports = {name: json.loads(content) for name, content in actual.items() if name.endswith(".json")}
    plan = reports["ci-frozen-plan.json"]
    medians = {}
    for stage in ("train", "heldout"):
        for mode, suffix in ((0, "normal"), (1, "opt")):
            name = "ci-" + stage + "-" + suffix + ".json"
            report = reports[name]
            need(report["stage"] == stage and report["optimize"] == mode
                 and report["native_cycle_executed"] is report["authority"] is report["current_main_certified"] is False,
                 "R9_historical_diagnostic_scope")
            original = sorted(report["results"]["NO_CHANGE"]["rounds_ns"])[2]
            medians[name] = {}
            for choice, row in report["results"].items():
                values = row["rounds_ns"]
                need(len(values) == 5 and all(type(v) is int and v > 0 for v in values), "R9_five_CPU_rounds")
                value = sorted(values)[2]
                need(row["median_ns"] == value and row["ratio"] == round(value / original, 6), "R9_raw_median_arithmetic")
                medians[name][choice] = value
    train_names = ("ci-train-normal.json", "ci-train-opt.json")
    eligible = [choice for choice in ("FLAT_CHECKED", "PREBOUND_ENCODER")
                if all(reports[name]["results"][choice]["ratio"] <= .95 for name in train_names)]
    choice = min(eligible, key=lambda c: max(reports[n]["results"][c]["ratio"] for n in train_names)) if eligible else "NO_CHANGE"
    need(choice == plan["choice"] == "FLAT_CHECKED" and plan["threshold"] == .95
         and plan["train_sha256"] == {name: h(actual[name]) for name in train_names}
         and plan["driver_sha256"] == h(actual["ci_driver.py"])
         and plan["probe_sha256"] == h(actual["probe.py"]), "R9_frozen_finite_choice")
    for suffix in ("normal", "opt"):
        row = reports["ci-heldout-" + suffix + ".json"]
        passing = choice != "NO_CHANGE" and row["results"][choice]["ratio"] <= .95
        need(row["plan_sha256"] == h(actual["ci-frozen-plan.json"]) and row["choice"] == choice
             and row["selected_pass_5_percent"] is passing and row["local_preference_only"] is True,
             "R9_heldout_frozen_binding")
    verdict = reports["ci-verdict.json"]
    need(verdict == dict(authority=False, headroom_135_certified=False, independent_native_certification=False,
                         native_cycle_adoption=False, status="LOCAL_PREFERENCE_ONLY"), "R9_local_only_verdict")
    return dict(schema="r66-r17-r10-later-prior-audit-v1", status="ACTUAL_ARCHIVE_BYTES_AND_LIMITED_CLAIMS_REDERIVED",
        R8=dict(artifact=16632962847, bytes=len(r8data), sha256=h(r8data), members=1406,
            receipt_sha256=h(receipt_bytes), cycles=cycles, saved_status=result["status"],
            actual_members_verified=True, original_CPU_censors_rederived=4,
            saved_cost_report_sha256=h(exact_file(r8dir / "r66-r17-r8-cost-audit.json")),
            cost_measurements_recomputed_here=False, original_native_oracle_completed=False),
        R9=dict(artifact=16643546394, bytes=len(r9data), sha256=h(r9data), members=12,
            manifest_sha256=h(manifest_bytes), actual_members_verified=True, medians=medians,
            frozen_choice=choice, verdict=verdict, Native_execution_performed=False),
        prior_evidence_is_current_execution=False, historical_environment_substituted=False,
        current_environment_unchanged=True, **FLAGS)


def audit_r18_failure(repo, archive_path, out):
    """Retain actual R18 R1 pre-Native failure, not current execution."""
    relative = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r18-observer-comparison-49069617537-1"
    directory = repo / relative
    data = exact_file(archive_path)
    need(len(data) == 668213 and h(data) == "3cba596489141191f835a9110bdf69999908dd189297c172eb20fe489d5768b0", "R18_R1_archive")
    receipt_bytes = exact_file(directory / "receipt.json")
    need(blob(receipt_bytes) == "69b59c8b9cfcbdda9b081755e346fb8a3effff9e", "R18_R1_receipt")
    receipt = json.loads(receipt_bytes)
    need(receipt["tested_head"] == R18_FAILED_HEAD and receipt["run_id"] == "49069617537"
         and receipt["status"] == "R66_R17_R18_NOT_COMPLETED"
         and receipt["verification_step_outcome"] == "skipped"
         and receipt["workflow_required_steps"] == dict(ACTIVE_OUTCOME="failure", LIVE_OUTCOME="skipped", PRIOR_OUTCOME="skipped", VERIFY_OUTCOME="skipped")
         and receipt["observed_main_at_publication"] == R18_R2_MAIN
         and receipt["observed_main_lease_matches"] is False
         and receipt["post_cycle_CPU_observation"]["status"] == "NO_DATA_NOT_EXECUTED"
         and all(receipt[k] is False for k in ("authority","execution_permission","production_activation","current_main_certified","independent_runner_certified","r18_workflow_complete")), "R18_R1_failure_scope")
    files = receipt["files"]
    need(len(files) == 51 and rev(repo, "HEAD:" + relative) == rev(repo, R18_R1_EVIDENCE + ":" + relative), "R18_R1_tree_retained")
    tree = subprocess.check_output(["git","-C",str(repo),"ls-tree","-rz",R18_R1_EVIDENCE + ":" + relative])
    entries = {}
    for row in tree.split(b"\0"):
        if row:
            meta, name = row.split(b"\t", 1)
            mode, kind, oid = meta.decode().split()
            name = name.decode()
            need(mode == "100644" and kind == "blob" and name not in entries, "R18_R1_Git_domain")
            entries[name] = oid
    need(set(entries) == set(files) | {"receipt.json"} and entries["receipt.json"] == blob(receipt_bytes), "R18_R1_exact_Git_inventory")
    with zipfile.ZipFile(archive_path) as z:
        names = [i.filename for i in z.infolist() if not i.is_dir()]
        need(z.testzip() is None and len(names) == len(set(names)) == 51 and set(names) == set(files), "R18_R1_CRC_members")
        for name in names:
            path = PurePosixPath(name)
            need(not path.is_absolute() and ".." not in path.parts and path.as_posix() == name, "R18_R1_member_path")
            value = z.read(name)
            need(h(value) == files[name] and blob(value) == entries[name] and value == exact_file(directory / name), "R18_R1_exact_bytes:" + name)
    active = read(directory / "r66-r17-r16-active-audit.json")
    summary = read(directory / "r66-r17-summary.json")
    need(active["findings"] == active["actual_optional_observation_modes"] == []
         and active["status"] == "NO_DATA_OR_INCOMPLETE_LIVE_PREFIX"
         and summary["result_present"] is summary["control_evidence_saved"] is False
         and not any("r65-cycle-" in name for name in files), "R18_R1_Native_not_started")
    report = dict(status="R18_R1_PRE_NATIVE_FAILURE_RETAINED", artifact_id=16657264914,
        archive_sha256=h(data), archive_members=51, Git_files=52,
        evidence_commit=R18_R1_EVIDENCE, failed_head=R18_FAILED_HEAD, receipt_blob=blob(receipt_bytes),
        native_cycles_observed=0, historical_failure_preserved=True, main_lease_mismatch_retained=True,
        current_Native_execution_performed=False, authority=False, independent_runner_certified=False)
    put(out, report)
    return report


def parent(repo, r5fixed, r6fixed, r7fixed, native_root, out, r5zip, r6zip, r7zip, r8zip, r9zip):
    environment = dict(os.environ)
    current_boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    current_sha, current_runner = environment["GITHUB_SHA"], environment["RUNNER_NAME"]
    old7 = retained(r7fixed / D)
    old6 = old7.retained(r6fixed / D)
    main = fixed(r7fixed / D, R7_MAIN, R7_MAIN_BLOB)
    need(rev(repo, "HEAD") == current_sha and rev(repo, "HEAD^") == PARENT
         and rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and rev(r5fixed, "HEAD") == old6.R5_CANDIDATE and rev(r5fixed, "HEAD^{tree}") == old6.R5_TREE
         and rev(r6fixed, "HEAD") == old7.R6_CANDIDATE and rev(r6fixed, "HEAD^{tree}") == old7.R6_TREE
         and rev(r7fixed, "HEAD") == R7_CANDIDATE and rev(r7fixed, "HEAD^{tree}") == R7_TREE
         and rev(native_root, "HEAD") == MAIN and rev(native_root, "HEAD^{tree}") == TREE
         and rev(repo, "refs/remotes/origin/main") == R32_MAIN
         and rev(repo, R32_MAIN + "^{tree}") == R32_MAIN_TREE
         and rev(repo, R18_R2_MAIN + "^{tree}") == R18_R2_TREE
         and rev(repo, R18_R1_EVIDENCE + "^") == R18_FAILED_HEAD
         and rev(repo, PARENT + "^") == "4d432611dc02b027281393b2b76e2fec49288ac5"
         and rev(repo, "d5c19ad5c65abfc5a5885184097874e9fced8179^{tree}") == "0c68ed7bc7b2fd600a38c634cdc7f419fdb1d25e"
         and rev(repo, "d5c19ad5c65abfc5a5885184097874e9fced8179^") == "d93231048db6852725d667e8ca2c29e683aa06b9"
         and current_sha != R18_FAILED_HEAD
         and rev(repo, LIVE_OBSERVED_MAIN + "^{tree}") == LIVE_OBSERVED_MAIN_TREE
         and current_boot not in (old6.OLD_BOOT, old7.OLD_BOOT, OLD_BOOT)
         and current_runner not in (old6.OLD_RUNNER, old7.OLD_RUNNER, OLD_RUNNER)
         and current_sha not in (old6.R5_CANDIDATE, old7.R6_CANDIDATE, R7_CANDIDATE),
         "current_and_historical_exact_roots")
    r5pins = dict(old6.SOURCE_PINS, **{old6.R5_MAIN: old6.R5_MAIN_BLOB,
        old6.R5_PARENT: old6.R5_PARENT_BLOB, old6.R9: old6.R9_BLOB})
    r6pins = dict(old6.SOURCE_PINS, **old7.OBSERVERS, **{old7.R6_PARENT: old7.R6_PARENT_BLOB,
        old7.R6_MAIN: old7.R6_MAIN_BLOB})
    r7pins = dict(main.HELPER_PINS, **{R7_PARENT: R7_PARENT_BLOB, R7_MAIN: R7_MAIN_BLOB,
        main.R15_SOURCE: main.R15_BLOB, main.I_SOURCE: main.I_BLOB, old6.R9: old6.R9_BLOB})
    for label, checkout, pins in (("R5", r5fixed, r5pins), ("R6", r6fixed, r6pins), ("R7", r7fixed, r7pins)):
        for name, expected in pins.items():
            need(rev(checkout, "HEAD:" + D + name) == blob(exact_file(checkout / D / name)) == expected,
                 label + "_fixed_source:" + name)
    need(rev(r7fixed, "HEAD:" + R7_WORKFLOW) == blob(exact_file(r7fixed / R7_WORKFLOW)) == R7_WORKFLOW_BLOB,
         "R7_fixed_workflow")
    need(rev(r6fixed, "HEAD:" + old7.R6_WORKFLOW)
         == blob(exact_file(r6fixed / old7.R6_WORKFLOW)) == old7.R6_WORKFLOW_BLOB,
         "R6_retained_pretrial_guard_workflow")
    main_blob = blob(exact_file(repo / D / R10_MAIN))
    need(blob(exact_file(repo / D / "r66_r17_r20_native_child_restoration.py")) == "6d07389624382a15d30c61fa60e4e69708ed094d", "retained_R20_source")
    need(main_blob == "79fc0f88ba577efb569c67669b45b9dad41b9ffd", "exact_R32_live_source")
    need(HERE == repo / D / HERE.name and rev(repo, "HEAD:" + D + HERE.name) == blob(exact_file(HERE))
         and rev(repo, "HEAD:" + D + R10_MAIN) == main_blob, "current_committed_R10_sources")
    compatibility = current_main_compatibility(repo, old7)
    r16_main = "4ba78915642c981052e4d092a2bbe0eb5f08cad0"
    need(rev(repo, r16_main + "^{tree}") == "1e1b27a4f8c9247da373980b7b47c6919230492b", "R16_current_main_tree")
    delta = subprocess.check_output(["git", "-C", str(repo), "diff", "--name-status",
                                     "--no-renames", LIVE_OBSERVED_MAIN, r16_main]).decode().splitlines()
    need(delta == ["A\tformal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityObstructionV6_78.lean"],
         "R16_current_main_exact_delta")
    for name, expected in old7.COMMON_TREES.items():
        need(rev(repo, r16_main + ":" + name) == expected, "R16_unchanged_native_subtrees")
    compatibility["R16_current_main"] = r16_main
    compatibility["R16_current_main_tree"] = "1e1b27a4f8c9247da373980b7b47c6919230492b"
    compatibility["R16_delta"] = delta
    for before, after, expected_tree, agents_blob in (
            (r16_main, R18_DESIGN_MAIN, R18_DESIGN_TREE, "509da9d3e53587c8277901615863a3e9896534fa"),
            (R18_DESIGN_MAIN, R18_R2_MAIN, R18_R2_TREE, "0a4a117e2792eaaaf97268654f123617aba18da6")):
        need(rev(repo, after + "^") == before and rev(repo, after + "^{tree}") == expected_tree
             and rev(repo, after + ":AGENTS.md") == agents_blob, "R18_exact_AGENTS_lineage")
        actual = subprocess.check_output(["git", "-C", str(repo), "diff", "--name-status", "--no-renames", before, after]).decode().splitlines()
        need(actual == ["M\tAGENTS.md"], "R18_only_AGENTS_change")
        for name, expected in old7.COMMON_TREES.items():
            need(rev(repo, after + ":" + name) == expected, "R18_unchanged_native_subtrees")
    delta32 = subprocess.check_output(["git","-C",str(repo),"diff","--name-status","--no-renames",
                                      R18_R2_MAIN,R32_MAIN]).decode().splitlines()
    need(delta32 == ["A\tformal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityClassificationV6_79.lean"],
         "R32_main_delta")
    for name, expected in old7.COMMON_TREES.items():
        need(rev(repo, R32_MAIN + ":" + name) == expected, "R32_unchanged_native_subtrees")
    compatibility.update(R32_observed_main=R32_MAIN,R32_observed_main_tree=R32_MAIN_TREE,R32_delta=delta32)
    compatibility.update(R18_design_main=R18_DESIGN_MAIN, R18_design_tree=R18_DESIGN_TREE,
        R18_R2_observed_main=R18_R2_MAIN, R18_R2_observed_main_tree=R18_R2_TREE,
        R18_main_deltas=["M\tAGENTS.md", "M\tAGENTS.md"],
        current_native_qualification_constructed=False)
    r9 = old6.fixed(r5fixed / D, old6.R9, old6.R9_BLOB)
    r9.candidate_check(native_root)
    r9.fixture_check(native_root, out / "reexecution")
    r5receipt = old6.archive(repo, native_root, r5zip)
    r5audit = old6.failure_audit(repo / old6.REL, r5receipt, r5fixed / D)
    need(h(old6.raw(r5audit)) == old7.R5_AUDIT_SHA, "R5_actual_failure_rederived")
    r6receipt = old7.archive(repo, native_root, r6zip, old6)
    r6audit = old7.failure_audit(repo / old7.REL, r6receipt, r6fixed / D)
    need(exact_file(repo / old7.REL / "r66-r17-r6-prior-failure-audit.json") == old6.raw(r5audit),
         "R6_saved_R5_failure_matches_reaudit")
    prior7 = dict(schema="r66-r17-r7-prior-failure-audit-v1", R5=r5audit, R6=r6audit,
        R5_actual_CPU_failures_preserved=True, R6_unstarted_scope_preserved=True,
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        current_environment_unchanged=True, **old7.FLAGS)
    need(h(old7.raw(prior7)) == R7_PRIOR_SHA
         and exact_file(repo / REL / "r66-r17-r7-prior-failure-audit.json") == old7.raw(prior7),
         "R7_retained_failure_chain_rederived")
    r7receipt = archive(repo, native_root, r7zip, old6, main)
    r7audit = diagnostic_audit(repo / REL, r7receipt, native_root, r7fixed / D)
    profile = exact_file(repo / old6.REL / old6.PROFILE)
    need(h(profile) == old6.PROFILE_SHA
         and profile == exact_file(repo / old7.REL / old6.PROFILE) == exact_file(repo / REL / old6.PROFILE),
         "same_actual_fixed_profile_bytes")
    need(dict(os.environ) == environment
         and Path("/proc/sys/kernel/random/boot_id").read_text().strip() == current_boot,
         "current_environment_unchanged")
    later = later_prior_audit(repo, r8zip, r9zip)
    put(out / "r66-r17-r12-later-prior-audit.json", later)
    put(out / old6.PROFILE, profile)
    prior = dict(schema="r66-r17-r10-prior-audit-v1", R5=r5audit, R6=r6audit, R7=r7audit,
        R5_actual_CPU_failures_preserved=True, R6_unstarted_scope_preserved=True,
        R7_scoped_diagnostic_and_control_censor_preserved=True,
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        current_environment_unchanged=True, **FLAGS)
    put(out / "r66-r17-r12-prior-audit.json", prior)
    report = dict(schema="r66-r17-r12-parent-audit-v1", verification_head=current_sha,
        current_boot=current_boot, current_runner=current_runner,
        fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=LIVE_OBSERVED_MAIN, observed_main_tree=LIVE_OBSERVED_MAIN_TREE,
        historical_R5_target=old6.R5_CANDIDATE, historical_R6_target=old7.R6_CANDIDATE,
        historical_R7_target=R7_CANDIDATE, historical_R7_boot=OLD_BOOT, historical_R7_runner=OLD_RUNNER,
        all_R5_artifact_bytes_checked=True, R5_artifact_members=old6.MEMBERS,
        all_R6_artifact_bytes_checked=True, R6_artifact_members=old7.MEMBERS,
        all_R7_artifact_bytes_checked=True, R7_artifact_members=MEMBERS,
        R7_evidence_commit=EVIDENCE, R7_evidence_subtree=SUBTREE, R7_receipt_blob=RECEIPT_BLOB,
        R7_archive_sha256=ZIP_SHA, R7_source_pins=r7pins, R6_source_pins=r6pins, R5_source_pins=r5pins,
        reused_pure_parent_blobs=[R7_PARENT_BLOB, old7.R6_PARENT_BLOB], pure_archive_auditor_blob=old6.R62_BLOB,
        current_main_source_compatibility=compatibility, live_source_blob=main_blob,
        parent_source_blob=blob(exact_file(HERE)),
        prior_audit_sha256=h(exact_file(out / "r66-r17-r12-prior-audit.json")),
        later_prior_audit_sha256=h(exact_file(out / "r66-r17-r12-later-prior-audit.json")),
        restored_profile=dict(path=old6.PROFILE, sha256=old6.PROFILE_SHA, historical_scope_only=True),
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        historical_and_current_clocks_compared=False, current_environment_unchanged=True,
        earlier_current_preflights_required=True, fresh_admission_required=True,
        new_Native_execution_performed=False, margin_or_resource_limits_relaxed=False, **FLAGS)
    put(out / "r66-r17-r12-parent-audit.json", report)
    return report


def selftest(prior, receipt_path, archive_path, native_root):
    before = dict(os.environ)
    main = fixed(HERE.parent, R7_MAIN, R7_MAIN_BLOB)
    receipt_bytes = exact_file(receipt_path)
    receipt = receipt_from_bytes(receipt_bytes, main)
    data = exact_file(archive_path)
    need(len(data) == ZIP_BYTES and h(data) == ZIP_SHA, "selftest_exact_R7_archive")
    with zipfile.ZipFile(archive_path) as saved:
        names = [row.filename for row in saved.infolist() if not row.is_dir()]
        need(len(names) == len(set(names)) == MEMBERS and set(names) == set(receipt["files"])
             and saved.testzip() is None, "selftest_R7_exact_archive_domain")
        for name in names:
            part = PurePosixPath(name)
            need(not part.is_absolute() and ".." not in part.parts and part.as_posix() == name,
                 "selftest_safe_member")
            actual = saved.read(name)
            need(h(actual) == receipt["files"][name] and actual == exact_file(prior / name),
                 "selftest_R7_exact_member:" + name)
    result = diagnostic_audit(prior, receipt_bytes, native_root)
    rejected = []

    def negative(name, function):
        try:
            function()
        except (ValueError, KeyError, TypeError):
            rejected.append(name)
        else:
            need(False, "negative_accepted:" + name)

    for key, value in (("current_main_certified", True), ("independent_runner_certified", True),
                       ("performance_certified", True), ("candidate_certified", True),
                       ("headroom_observed", True), ("control_original_native_oracle_completed", True),
                       ("full_cycle_comparisons", {}), ("oracle_scope", "all_current_main_execution"),
                       ("boot", "current-boot-substitution"), ("runner", "current-runner-substitution"),
                       ("observed_main_at_publication", MAIN), ("verification_step_outcome", "skipped")):
        changed = copy.deepcopy(receipt)
        changed[key] = value
        negative("receipt_" + key, lambda changed=changed: inspect_receipt(changed, main))
    cycle = read(prior / "r17-control-evidence/r65-cycle-optimized.json")
    validator = main.helper(TRIAL_AUDIT)
    for key, value in (("boot", "different-boot"), ("limits", dict(cpu_usec=190000000, wall_ns=240000000000)),
                       ("total_cpu_usec", 170000000), ("scope", "wall_seconds_as_CPU")):
        changed = copy.deepcopy(cycle)
        changed[key] = value
        negative("cycle_" + key, lambda changed=changed: validator.inspect_cycle(changed, "optimized", OLD_BOOT, 1))
    negative("receipt_bytes_changed", lambda: receipt_from_bytes(receipt_bytes + b" ", main))
    need(dict(os.environ) == before, "selftest_environment_unchanged")
    return dict(schema="r66-r17-r12-parent-selftest-v1", status="PASS",
        mode="optimized" if sys.flags.optimize else "normal", actual_R7_members_verified=MEMBERS,
        archive_sha256=ZIP_SHA, receipt_blob=RECEIPT_BLOB, saved_boot_used=OLD_BOOT,
        saved_candidate_diagnostic_complete=True, saved_control_optimized_failure_preserved=True,
        saved_original_raw_oracle_reexecuted=True, pure_diagnostic_audit_sha256=h(raw(result)),
        parent_prefix_records=234, child_prefix_records=242, raw_IPC_rows=20, offline_negative_refusals=14,
        negative_cases_rejected=rejected, current_environment_unchanged=True,
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        native_execution_performed=False, Git_archive_binding_executed_here=False,
        current_main_compatibility_executed_here=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) > 1, "command_required")
    if sys.argv[1] == "r18-failure":
        need(len(sys.argv) == 5, "R18_failure_arguments")
        audit_r18_failure(*(Path(value).resolve() for value in sys.argv[2:]))
    elif sys.argv[1] == "parent":
        need(len(sys.argv) == 13, "parent_arguments")
        parent(*(Path(value).resolve() for value in sys.argv[2:]))
    elif sys.argv[1] == "selftest":
        need(len(sys.argv) == 6, "selftest_arguments")
        sys.stdout.buffer.write(raw(selftest(*(Path(value).resolve() for value in sys.argv[2:]))))
    else:
        need(False, "unknown_command")

