#!/usr/bin/env python3
"""Read saved R17 R8 inner Native cost prefixes; never execute Native or its benchmarks.

This is an offline diagnostic reader, not an admission/oracle implementation.
It uses the published pure saved-record validators with the saved boot identity.
No current boot, clock, environment, or live-plan API is substituted. Missing
records remain NO_DATA, invalid records remain obstructions, and all authority
and performance certification flags remain false.

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import sys


HERE = Path(__file__).resolve()
DEFAULT_SOURCES = HERE.parent.parent / "candidate/research/minimal_core/integration"
MAIN_NAME = "r66_r17_r8_native_child_restoration.py"
MAIN_BLOB = "e71002bfab463ccffe6b6d3c6a96c6684d76ab59"
RUN_ID = "49010524025"
JOB_ID = None
HEAD = "16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1"
HEAD_TREE = "e6a8f62fb4650ffb21050a4d13460c16a7066c45"
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
CURRENT_MAIN = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
CURRENT_MAIN_TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
PRIOR_DESIGN = "r17-r7-native-cost-findings-and-next-design.json"
PRIOR_DESIGN_SHA = "a74050a28992d235def65fa67a51c6a52aaa797f8996bfd8ff8f88da6a08f76f"
TRIAL = "r66_r17_r8_trial_audit.py"
COST = "r66_r17_r8_cost_audit.py"
INTEGRATION = "r66_r17_r8_native_child_integration.py"
NATIVE = "r66_r17_r8_native_cost_observer.py"
WRAPPER = "r66_r17_r6_wrapper_cost_observer.py"
AUXILIARY = "r66_r17_r8_wrapper_aux_cost_observer.py"
PARENT = "r66_r17_r8_parent_cost_checkpoints.py"
POST_CYCLE = "r66_r17_r8_post_cycle_cpu.py"
POST_CYCLE_BLOB = "3c124b22c3282af7f689dfe8085b02b6f360c7ed"
POST_CYCLE_OUTPUT = "r66-r17-r8-post-cycle-cpu.json"
SELECTOR = "r66_r17_r4_child_selection.py"
PARSE = "r66_r17_r5_parse_choice.py"
CACHE = "r66_r17_child_exact_restore_cache.py"
MODES = ("normal", "optimized")
ORDER = ("control-normal", "candidate-normal", "candidate-optimized", "control-optimized")
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    candidate_certified=False, performance_certified=False, current_main_certified=False,
    independent_runner_certified=False, original_native_oracle_executed=False,
    completed_workload_equality_certified=False, candidate_selected_here=False,
    new_native_execution_performed=False, benchmark_executed=False,
    completed_cycle_gain=None, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, ensure_ascii=False, allow_nan=False)


def need(condition, message):
    if not condition:
        raise ValueError("r17_saved_native_analysis:" + message)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def safe_bytes(path, limit=16 * 1024 * 1024):
    path = Path(path)
    need(path.is_absolute() and path.resolve() == path and path.is_file()
         and not path.is_symlink() and path.stat().st_size <= limit,
         "bounded_regular_file:" + str(path))
    return path.read_bytes()


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        need(key not in result, "duplicate_JSON_key:" + key)
        result[key] = value
    return result


def document(data):
    def no_constant(value):
        raise ValueError("r17_saved_native_analysis:nonfinite_JSON:" + value)
    value = json.loads(data, object_pairs_hook=unique_object, parse_constant=no_constant)
    need(type(value) is dict, "JSON_document_object")
    return value


def source_modules(directory):
    """Load source-pinned validators only; do not call any live workload API."""
    directory = Path(directory).absolute()
    path = directory / MAIN_NAME
    data = safe_bytes(path)
    need(blob(data) == MAIN_BLOB, "published_R8_main_blob")
    spec = importlib.util.spec_from_file_location("r17_offline_native_analysis_main", path)
    main = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = main
    spec.loader.exec_module(main)
    need(main.MAIN == ROOT and main.TREE == TREE and main.OBSERVED_MAIN == CURRENT_MAIN
         and main.OBSERVED_MAIN_TREE == CURRENT_MAIN_TREE, "fixed_and_current_source_roots")
    modules = {name: main.helper(name) for name in main.HELPER_PINS}
    need(modules[TRIAL]._module(main) == MAIN_BLOB, "pure_source_identity_check")
    bindings = {MAIN_NAME: dict(bytes=len(data), sha256=sha(data), git_blob=blob(data))}
    for name, expected in main.HELPER_PINS.items():
        payload = safe_bytes(directory / name)
        need(blob(payload) == expected, "published_helper_blob:" + name)
        bindings[name] = dict(bytes=len(payload), sha256=sha(payload), git_blob=blob(payload))
    parse = modules[PARSE]
    payload = safe_bytes(directory / parse.R15_SOURCE)
    need(blob(payload) == parse.R15_BLOB, "original_R15_validator_source")
    bindings[parse.R15_SOURCE] = dict(bytes=len(payload), sha256=sha(payload), git_blob=blob(payload))
    payload = safe_bytes(directory / POST_CYCLE)
    need(blob(payload) == POST_CYCLE_BLOB, "published_post_cycle_timer_blob")
    bindings[POST_CYCLE] = dict(bytes=len(payload), sha256=sha(payload), git_blob=blob(payload))
    spec = importlib.util.spec_from_file_location("r17_r8_offline_post_cycle_source", directory / POST_CYCLE)
    timer = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = timer
    spec.loader.exec_module(timer)
    modules[POST_CYCLE] = timer
    need(set(modules[NATIVE].TARGETS) == {"replay_rows", "qualified_unpack", "bare_affected",
         "qualified_affected", "step", "authenticate", "seal"}
         and tuple(modules[NATIVE].SEAL_CONTEXTS) == (
             "outside_replay", "replay_direct", "replay_step", "replay_authenticate"),
         "R8_seven_targets_and_four_seal_contexts")
    return main, modules, bindings


class Evidence:
    """Bounded file access plus exact manifest checks for every consumed member."""
    def __init__(self, directory, receipt_path=None, expected_receipt_sha=None):
        self.root = Path(directory).absolute()
        need(self.root.is_dir() and self.root.resolve() == self.root
             and not self.root.is_symlink(), "artifact_directory")
        self.files = {}
        self.missing = []
        self.receipt = None
        self.receipt_binding = dict(status="NO_DATA", reason="receipt_not_supplied")
        if receipt_path is None and (self.root / "receipt.json").exists():
            receipt_path = self.root / "receipt.json"
        if receipt_path is not None:
            path = Path(receipt_path).absolute()
            data = safe_bytes(path, 32 * 1024 * 1024)
            if expected_receipt_sha is not None:
                need(sha(data) == expected_receipt_sha, "externally_pinned_receipt_SHA256")
            receipt = document(data)
            need(str(receipt["run_id"]) == RUN_ID and receipt["tested_head"] == HEAD
                 and receipt["r17_revision"] == 8 and receipt["fixed_execution_root"] == ROOT
                 and type(receipt["files"]) is dict, "R8_receipt_identity")
            for key, value in receipt["files"].items():
                member = Path(key)
                need(type(key) is str and not member.is_absolute() and ".." not in member.parts
                     and key == member.as_posix() and type(value) is str and len(value) == 64,
                     "manifest_member_shape")
            self.receipt = receipt
            self.receipt_binding = dict(status="SUPPLIED_RECEIPT_BYTES_BOUND", path=str(path),
                bytes=len(data), sha256=sha(data), git_blob=blob(data),
                external_SHA256_pin_checked=expected_receipt_sha is not None,
                run_id=RUN_ID, tested_head=HEAD, file_entries=len(receipt["files"]),
                receipt_authority_inferred=False, full_artifact_audit_performed_here=False)

    def path(self, relative):
        relative = Path(relative)
        need(not relative.is_absolute() and ".." not in relative.parts, "artifact_member_path")
        path = self.root / relative
        need(path.resolve() == path, "artifact_member_no_symlink:" + str(relative))
        return path

    def exists(self, relative):
        return self.path(relative).exists()

    def bytes(self, relative, *, required=True, limit=16 * 1024 * 1024):
        path = self.path(relative)
        name = path.relative_to(self.root).as_posix()
        if not path.exists():
            if name not in self.missing:
                self.missing.append(name)
            if required:
                raise FileNotFoundError("NO_DATA:" + name)
            return None
        data = safe_bytes(path, limit)
        if self.receipt is not None:
            need(name in self.receipt["files"] and self.receipt["files"][name] == sha(data),
                 "receipt_member_SHA256:" + name)
        self.files[name] = dict(path=name, bytes=len(data), sha256=sha(data), git_blob=blob(data),
            receipt_SHA256_matched=self.receipt is not None)
        return data

    def read(self, relative, *, required=True):
        data = self.bytes(relative, required=required)
        return None if data is None else document(data)

    def lines(self, relative, policy):
        data = self.bytes(relative, limit=policy["limit_bytes"])
        need(data.endswith(b"\n"), "complete_JSONL_prefix_lines")
        rows = [document(line) for line in data.splitlines()]
        need(1 <= len(rows) <= policy["limit_records"], "bounded_JSONL_records")
        self.files[Path(relative).as_posix()]["records"] = len(rows)
        return rows

    def glob(self, directory, pattern):
        return [p.relative_to(self.root).as_posix() for p in sorted(self.path(directory).glob(pattern))]


def base(trial):
    return Path("r17-control-evidence") if trial == "control" else Path(".")


def saved_plan(evidence, main, modules):
    """Check saved admission receipts; no current-runner validator or remeasurement."""
    plan = evidence.read("r66-r17-child-live-plan.json")
    plan_sha = evidence.files["r66-r17-child-live-plan.json"]["sha256"]
    selector = modules[SELECTOR]
    frozen = evidence.read("r66-r17-child-frozen.json")
    need(plan["root"] == ROOT and plan["tree"] == TREE
         and type(plan["boot"]) is str and type(plan["runner"]) is str
         and plan["boot"] == frozen["boot"] and plan["runner"] == frozen["runner"]
         and plan["frozen_sha256"] == evidence.files["r66-r17-child-frozen.json"]["sha256"]
         and plan["source_pins"] == selector.SOURCES
         and plan["configuration_matrix"] == selector.CONFIGS
         and plan["resource_contract"] == selector.CONTRACT
         and plan["experiment_sources"] == selector._own_sources()
         and all(plan[k] == v for k, v in selector.FLAGS.items()), "saved_child_plan_source_context")
    chosen = frozen["selected"]
    need(chosen is None or chosen in selector.CONFIGS, "finite_provisional_choice")
    comparisons = {}
    for mode in MODES:
        name = "r66-r17-heldout-" + mode + ".json"
        report = evidence.read(name)
        need(plan["heldout_receipts"][mode] == evidence.files[name]["sha256"]
             and report["frozen_sha256"] == plan["frozen_sha256"]
             and report["selected"] == chosen and report["boot"] == plan["boot"]
             and report["runner"] == plan["runner"]
             and report["train_keys"] == frozen["train_keys"]
             and report["heldout_keys"] == frozen["heldout_keys"], "saved_child_heldout_binding")
        for order in selector.ORDERS:
            old = report["observations"][order]["original"]["median_cpu_ns"]
            new = report["observations"][order][chosen]["median_cpu_ns"] if chosen else None
            need(type(old) is int and old > 0 and (new is None or type(new) is int and new > 0),
                 "saved_heldout_counter_type")
            comparisons[mode + "-" + order] = dict(original_cpu_ns=old, candidate_cpu_ns=new,
                retained_with_margin=new is not None and new * 100 <= old * 95)
    admitted = chosen is not None and all(row["retained_with_margin"] for row in comparisons.values())
    selected = chosen if admitted else None
    need(plan["selected"] == selected and plan["provisional"] == chosen
         and plan["selected_config"] == (selector.CONFIGS[selected] if selected else None)
         and plan["budget"] == selector.budget(plan["selected_config"])
         and plan["comparisons"] == comparisons and plan["input_disjoint"] is True
         and set(plan["train_keys"]).isdisjoint(plan["heldout_keys"])
         and plan["status"] == ("ADMITTED_FOR_BOUNDED_NATIVE_TRIAL" if admitted else
              "NO_CHANGE" if chosen is None else "ROLLED_BACK"), "saved_child_admission_and_five_percent_gate")
    parse = modules[PARSE]
    payloads = {name: evidence.bytes(name) for name in parse.FILES}
    documents = {name: document(data) for name, data in payloads.items()}
    parse_plan = parse._audit_saved_documents(parse.r15_at(), documents, payloads, plan["boot"], plan["runner"])
    parse_sha = sha(payloads["r66-r15-live-plan.json"])
    for trial in ("control", "candidate"):
        marker = evidence.read(base(trial) / "r66-r17-trial.json")
        need(marker["trial"] == trial and marker["boot"] == plan["boot"]
             and marker["plan_sha256"] == plan_sha, "saved_trial_marker")
        if trial == "control":
            need(evidence.bytes(base(trial) / "r66-r17-child-live-plan.json")
                 == evidence.bytes("r66-r17-child-live-plan.json")
                 and evidence.bytes(base(trial) / "r66-r15-live-plan.json")
                 == payloads["r66-r15-live-plan.json"], "same_saved_control_candidate_plans")
    common = dict(verification_head=HEAD, boot=plan["boot"], runner=plan["runner"],
        fixed_execution_root=ROOT, fixed_execution_tree=TREE, plan_sha256=plan_sha,
        parse_plan_sha256=parse_sha, main_blob=MAIN_BLOB, helper_source_blobs=main.HELPER_PINS,
        candidate_skipped_for_no_change=selected is None)
    if evidence.receipt is not None:
        need(evidence.receipt["runner"] == common["runner"], "receipt_runner_binding")
    return plan, parse_plan, common


def cycle_record(evidence, modules, common, trial, mode, outcomes):
    """Allow a partial set of completed attempts; never invent a missing exit."""
    row_path = "r66-r17-r4-cycle-" + trial + "-" + mode + ".json"
    row = evidence.read(row_path)
    before = evidence.read("r66-r17-r4-before-" + trial + "-" + mode + ".json")
    need(row["schema"] == "r66-r17-r4-cycle-outcome-v1"
         and row["trial"] == before["trial"] == trial and row["mode"] == before["mode"] == mode
         and all(row[k] == before[k] == v for k, v in common.items())
         and row["main_blob_before"] == row["main_blob_after"] == MAIN_BLOB
         and row["helper_blobs_before"] == row["helper_blobs_after"] == common["helper_source_blobs"]
         and row["authority"] is row["execution_permission"] is False,
         "saved_attempt_source_and_context")
    if outcomes is not None:
        need(outcomes["trials"][trial][mode] == row, "consolidated_attempt_exact_bytes")
    path = base(trial) / ("r65-cycle-" + mode + ".json")
    need(type(row["cycle_present"]) is bool and row["cycle_present"] is evidence.exists(path),
         "saved_cycle_presence")
    if not row["cycle_present"]:
        need(row["cycle_sha256"] is None, "absent_cycle_hash")
        raise FileNotFoundError("NO_DATA:" + path.as_posix())
    cycle = evidence.read(path)
    need(row["cycle_sha256"] == evidence.files[path.as_posix()]["sha256"], "saved_cycle_SHA256")
    result = modules[TRIAL].inspect_cycle(cycle, mode, common["boot"], row["exit_code"])
    result.update(cycle_file=path.as_posix(), attempt_file=row_path,
        cycle_sha256=row["cycle_sha256"], original_native_oracle_executed=False,
        completed_cycle_gain=None, measurement_is_stopping_value=result["censored_workload_cpu"])
    return result


def native_decomposition(native, validation):
    """Only disjoint self intervals from one owner; seal contexts are a partition."""
    total = validation["summed_self_cpu_ns"]
    targets = {}
    for label, target in native["targets"].items():
        counters = target["counters"]
        targets[label] = dict(target, cpu_seconds=None if counters is None else {
            key.removesuffix("_ns"): counters[key] / 1e9 for key in
            ("inclusive_cpu_ns", "self_cpu_ns", "nested_measured_cpu_ns")},
            mean_cpu_ns_per_measured_call=None if counters is None or not counters["measured_calls"] else {
                name: counters[name] / counters["measured_calls"] for name in
                ("inclusive_cpu_ns", "self_cpu_ns", "nested_measured_cpu_ns")},
            share_of_same_owner_observed_self_percent=None if counters is None or not total
                else 100 * counters["self_cpu_ns"] / total,
            share_denominator="same PID/thread seven instrumented boundaries; not complete Native process",
            self_is_exclusive_only_of_other_instrumented_boundaries=True,
            actual_repeated_input_count=None, cache_hit_prediction=None)
    contexts = None
    if native["seal_contexts"] is not None:
        contexts = {name: dict(observed_state="OBSERVED" if counters["calls"] else "UNUSED",
            counters=dict(counters), cpu_seconds={key.removesuffix("_ns"): counters[key] / 1e9 for key in
                ("inclusive_cpu_ns", "self_cpu_ns", "nested_measured_cpu_ns")},
            actual_repeated_input_count=None, serialized_input_volume_bytes=None,
            snapshot_or_key_construction_CPU_ns=None, cache_gain_prediction=None)
            for name, counters in native["seal_contexts"].items()}
    order = sorted((name for name, row in targets.items() if row["counters"] is not None),
        key=lambda name: (-targets[name]["counters"]["self_cpu_ns"], name))
    return dict(targets=targets, seal_contexts=contexts, seal_contexts_are_additional_targets=False,
        seal_contexts_partition=validation["seal_context_partition_validated"],
        seal_bound_aliases=native["seal_bound_aliases"], seal_observation_scope=native["seal_observation_scope"],
        observed_target_order_by_self_CPU=order, order_scope="same owner, same saved prefix only",
        summed_self_cpu_ns=total, summed_self_cpu_seconds=total / 1e9,
        root_inclusive_cpu_ns=validation["root_inclusive_cpu_ns"],
        native_inclusive_totals_added=False, seal_contexts_added_again=False,
        self_definition="inclusive minus other nested instrumented intervals; uninstrumented callees remain included",
        step_and_authenticate_are_aggregate_targets=True,
        all_step_or_authenticate_calls_proved_inside_replay=False,
        original_functions_called_on_every_observed_call=True,
        exact_input_equality_observed=False, seal_candidate_cache_present=False,
        seal_hit_count=None, hypothetical_speedup=None,
        observer_cost_accounting=dict(clock="thread_time_ns",
            install_cpu_ns=native["install_cpu_ns"], report_cpu_ns=native["report_cpu_ns"],
            uninstall_cpu_ns=native["uninstall_cpu_ns"], report_calls=native["report_calls"],
            per_call_reporting_bookkeeping_timed=False, all_overhead_identified=False,
            all_in_cycle_observer_overhead_in_original_cycle_CPU=True),
        missing_targets=validation["no_data_targets"],
        all_seven_targets_bound=not validation["no_data_targets"],
        whole_Native_function_coverage_proved=False)


def auxiliary_decomposition(report):
    """Keep Wrapper process CPU separate from Native thread CPU and Shared."""
    metrics = {}
    for name, row in report["metrics"].items():
        metrics[name] = dict(row, cpu_seconds={key.removesuffix("_ns"):
            None if row[key] is None else row[key] / 1e9 for key in
            ("inclusive_cpu_ns", "self_cpu_ns", "nested_cpu_ns")})
    return dict(metrics=metrics, owner_pid=report["pid"], owner_thread=report["thread"],
        clock="process_time_ns", parse_enabled=report["parse_enabled"],
        pending_calls=report["pending_calls"], pending_CPU_status=report["pending_CPU_status"],
        pending_intervals_included=False, completed_outer_cpu_ns=report["completed_outer_cpu_ns"],
        pending_nested_completed_cpu_ns=report["pending_nested_completed_cpu_ns"],
        completed_self_union_cpu_ns=report["completed_self_union_cpu_ns"],
        completed_self_union_cpu_seconds=report["completed_self_union_cpu_ns"] / 1e9,
        source_guard_passed=report["guard_checks_passed"],
        original_parse_scalars=report["original_parse_scalars"],
        original_restore_scalars=report["original_restore_scalars"],
        Shared_overlap_status=report["Shared_overlap_status"],
        Shared_or_Native_CPU_added=False, Wrapper_residual_CPU_attributed=False,
        observer_setup_cpu_ns=report["setup_cpu_ns"], observer_report_cpu_ns=report["report_cpu_ns"],
        observer_CPU_added_to_function_totals=False)


def pair_record(evidence, main, modules, common, plan, parse_plan, trial, mode, kind, cycle):
    """Reproduce source/identity joins using saved clocks, never main.boot()."""
    directory = base(trial) / "reexecution/replay" / ("crash" if kind == "old" else "fresh")
    paths_parent = evidence.glob(directory, "r66-r17-r8-parent-cost-" + mode + "-*.jsonl")
    paths_child = evidence.glob(directory, "r66-r17-child-" + mode + "-*.jsonl")
    if not paths_parent or not paths_child:
        raise FileNotFoundError("NO_DATA:parent_or_child_prefix:" + directory.as_posix() + ":" + mode)
    need(len(paths_parent) == len(paths_child) == 1, "unique_parent_child_prefix")
    parent_rows = evidence.lines(paths_parent[0], modules[PARENT].POLICY)
    child_rows = evidence.lines(paths_child[0], modules[INTEGRATION].CHECKPOINT_POLICY)
    context = parent_rows[0]["context"]
    expected = dict(boot=common["boot"], kind=kind, mode=mode, trial=trial, root_head=ROOT, root_tree=TREE,
        main_blob=MAIN_BLOB, helper_source_blobs=main.HELPER_PINS,
        parse_plan_sha256=common["parse_plan_sha256"], child_plan_sha256=common["plan_sha256"])
    need(all(context[k] == v for k, v in expected.items())
         and type(context["pid"]) is int and context["pid"] > 0
         and type(context["thread_id"]) is int and context["thread_id"] > 0
         and Path(paths_parent[0]).name == "r66-r17-r8-parent-cost-" + mode + "-" + str(context["pid"]) + ".jsonl",
         "saved_parent_context")
    config = plan["selected_config"] if trial == "candidate" and plan["selected"] else dict(
        cap_bytes=0, max_entries=0, audit_every=16)
    budget = modules[SELECTOR].budget(config)
    parent_validation = modules[PARENT].validate_rows(parent_rows, context)
    parse_enabled = parse_plan["selected"] is not None
    previous = previous_auxiliary = None
    for row in parent_rows:
        cost = row["wrapper_cost"]
        need(cost["mode"] == mode and cost["shared_cap_bytes"] == budget["shared_bytes"]
             and cost["shared_entry_limit"] == budget["shared_entries"], "saved_wrapper_budget")
        modules[WRAPPER].validate_report(cost, context["pid"], expected_thread=context["thread_id"],
            previous=previous, expected_observer_blob=main.HELPER_PINS[WRAPPER])
        auxiliary_cost = row["wrapper_aux_cost"]
        modules[AUXILIARY].validate_report(auxiliary_cost, context["pid"],
            expected_thread=context["thread_id"], previous=previous_auxiliary,
            expected_observer_blob=main.HELPER_PINS[AUXILIARY])
        need(auxiliary_cost["mode"] == mode and auxiliary_cost["closed"] is False
             and auxiliary_cost["parse_enabled"] is parse_enabled
             and (not row["terminal"] or auxiliary_cost["pending_calls"] == 0),
             "saved_auxiliary_parse_choice_and_completed_terminal")
        need(cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "saved_parent_cycle_interval")
        previous, previous_auxiliary = cost, auxiliary_cost
    modules[INTEGRATION]._validate_checkpoint_schedule(child_rows)
    identity = child_rows[0]["identity"]
    need(Path(paths_child[0]).name == "r66-r17-child-" + mode + "-" + str(identity["pid"]) + ".jsonl",
         "saved_child_filename")
    context_files = evidence.glob(directory / ("r53-" + mode), "context-*.json")
    if not context_files:
        raise FileNotFoundError("NO_DATA:original_Native_context:" + directory.as_posix() + ":" + mode)
    need(1 <= len(context_files) <= (2 if kind == "old" else 3)
         and [Path(p).name for p in context_files] == ["context-" + str(i) + ".json" for i in range(len(context_files))],
         "saved_original_context_prefix")
    scopes = [evidence.read(p)["scope"] for p in context_files]
    need(all(s == scopes[0] for s in scopes), "saved_original_scope_equality")
    modules[COST].identity_join(identity, context, scopes[0])
    previous = previous_native = None
    validation = archive = None
    for row in child_rows:
        need(row["schema"] == "r66-r17-r3-child-prefix-v1" and row["identity"] == identity
             and row["kind"] == kind and row["mode"] == mode and row["trial"] == trial
             and row["configuration"] == config and row["plan_sha256"] == common["plan_sha256"]
             and row["source_pins"] == modules[INTEGRATION].SOURCE_PINS
             and row["fixed_execution_root"] == ROOT and row["fixed_execution_tree"] == TREE
             and row["candidate_main_blob"] == MAIN_BLOB
             and row["candidate_helper_blob"] == main.HELPER_PINS[INTEGRATION]
             and row["candidate_cache_blob"] == main.HELPER_PINS[CACHE]
             and row["native_cost_observer_blob"] == main.HELPER_PINS[NATIVE], "saved_child_source_plan")
        need(row["prefix_only"] is True and row["complete_lifetime_claimed"] is False
             and row["cache_owner_is_native_child"] is row["original_current_reads_retained"] is True
             and row["parent_cache_inherited"] is row["restored_results_transferred"]
             is row["qualification_results_cached"] is False
             and all(row[k] is False for k in ("authority", "execution_permission", "production_activation",
                 "current_main_certified", "independent_runner_certified")), "saved_child_scope")
        for key in ("monotonic_ns", "process_cpu_ns", "checkpoint_cpu_ns_before"):
            need(type(row[key]) is int and row[key] >= 0 and (previous is None or row[key] >= previous[key]),
                 "saved_child_monotonic:" + key)
        need(cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "saved_child_cycle_interval")
        archive = modules[COST].archive_prefix(row, previous, config, identity)
        distill = row["distill"]
        need(all(type(distill[k]) is int and distill[k] >= 0 for k in
                 ("calls", "original_calls", "original_cpu_ns", "total_cpu_ns", "exceptions"))
             and distill["calls"] == distill["original_calls"] and distill["results_cached"] is False,
             "distill_original_every_call")
        need(distill["original_cpu_ns"] <= distill["total_cpu_ns"]
             and (previous is None or all(distill[k] >= previous["distill"][k] for k in
                 ("calls", "original_calls", "original_cpu_ns", "total_cpu_ns", "exceptions"))),
             "distill_saved_counter_monotonicity")
        validation = modules[NATIVE].validate_report(row["native_cost"], identity, previous=previous_native)
        previous_native, previous = row["native_cost"], row
    last = child_rows[-1]
    native = last["native_cost"]
    decomposition = native_decomposition(native, validation)
    targets = decomposition["targets"]
    final_path = directory / ("r66-r17-parent-" + mode + ".json")
    final = evidence.read(final_path, required=False)
    final_summary = dict(status="NO_DATA", reason="parent_final_report_absent")
    if final is not None:
        need(final["pid"] == context["pid"] and final["boot"] == context["boot"]
             and final["kind"] == kind and final["mode"] == mode and final["trial"] == trial
             and final["root_head"] == ROOT and final["root_tree"] == TREE
             and final["parse_plan_sha256"] == common["parse_plan_sha256"]
             and final["child_plan_sha256"] == common["plan_sha256"] and final["child_config"] == config
             and final["helper_source_blobs"] == main.HELPER_PINS
             and final["parent_cost_prefix_file"] == Path(paths_parent[0]).name
             and final["parent_cost_prefix_only"] is final["cost_observer_cpu_in_original_cycle"] is True,
             "saved_final_parent_binding")
        modules[WRAPPER].validate_report(final["wrapper_cost_observation"], context["pid"],
            expected_thread=context["thread_id"], previous=parent_rows[-1]["wrapper_cost"],
            expected_observer_blob=main.HELPER_PINS[WRAPPER])
        modules[AUXILIARY].validate_report(final["wrapper_aux_cost_observation"], context["pid"],
            expected_thread=context["thread_id"], previous=parent_rows[-1]["wrapper_aux_cost"],
            expected_observer_blob=main.HELPER_PINS[AUXILIARY])
        need(final["wrapper_aux_cost_observation"]["mode"] == mode
             and final["wrapper_aux_cost_observation"]["closed"] is False
             and final["wrapper_aux_cost_observation"]["parse_enabled"] is parse_enabled
             and final["wrapper_aux_cost_observation"]["pending_calls"] == 0,
             "saved_auxiliary_final_completion")
        final_summary = dict(status="SAVED_FINAL_REPORT_BOUND", file=final_path.as_posix(),
            worker_exception=final["worker_exception"], worker_cpu_ns=final["worker_cpu_ns"],
            complete_native_oracle_inferred=False)
    return dict(status="SAVED_PREFIX_VALIDATED", trial=trial, mode=mode, kind=kind,
        parent_context=context, child_identity=identity, identity_joined=True,
        parent_stream=paths_parent[0], child_stream=paths_child[0],
        parent_records=len(parent_rows), child_records=len(child_rows),
        original_context_files=context_files, original_context_scope=scopes[0],
        configuration=config, budget=budget, parent_prefix_validation=parent_validation,
        native_cost_validation=validation, native_cost_latest=native,
        wrapper_cost_latest=parent_rows[-1]["wrapper_cost"], targets=targets,
        wrapper_aux_cost_latest=parent_rows[-1]["wrapper_aux_cost"],
        wrapper_auxiliary=auxiliary_decomposition(parent_rows[-1]["wrapper_aux_cost"]),
        native_inner_costs=decomposition,
        clock="thread_time_ns", source_scope_complete=native["scope_complete"],
        native_self_cpu_ns_sum=validation["summed_self_cpu_ns"],
        native_self_cpu_seconds_sum=validation["summed_self_cpu_ns"] / 1e9,
        native_self_sum_scope="same PID/thread, observed instrumented boundaries only",
        native_inclusive_CPU_addition_permitted=False,
        self_definition="inclusive minus nested measured boundaries; unobserved callees remain included",
        archive_latest=last["archive"], archive_validated_counters=archive,
        archive_cpu_seconds={k.removesuffix("_ns"): archive[k] / 1e9 for k in
            ("original_cpu_ns", "recheck_cpu_ns", "guard_cpu_ns", "total_cpu_ns")},
        archive_timing_relationship="recheck is within original; original is within total; never add them",
        distill_latest=last["distill"],
        distill_state="UNUSED" if last["distill"]["calls"] == 0 else "OBSERVED",
        parent_final_report=final_summary,
        parent_terminal_observed=parent_rows[-1]["terminal"], child_terminal_observed=last["terminal"],
        first_checkpoint=dict(event=child_rows[0]["event"], sequence=child_rows[0]["sequence"],
            monotonic_ns=child_rows[0]["monotonic_ns"], process_cpu_ns=child_rows[0]["process_cpu_ns"]),
        last_checkpoint=dict(event=last["event"], sequence=last["sequence"],
            monotonic_ns=last["monotonic_ns"], process_cpu_ns=last["process_cpu_ns"]),
        parent_process_envelope=dict(first_cpu_ns=parent_rows[0]["process_cpu_ns"],
            last_cpu_ns=parent_rows[-1]["process_cpu_ns"], clock="process_time_ns",
            first_monotonic_ns=parent_rows[0]["monotonic_ns"],
            last_monotonic_ns=parent_rows[-1]["monotonic_ns"],
            function_totals_added=False, unassigned_function_CPU_ns=None),
        child_process_envelope=dict(first_cpu_ns=child_rows[0]["process_cpu_ns"],
            last_cpu_ns=last["process_cpu_ns"], clock="process_time_ns",
            first_monotonic_ns=child_rows[0]["monotonic_ns"], last_monotonic_ns=last["monotonic_ns"],
            function_totals_added=False, function_cost_subtracted=False, unassigned_function_CPU_ns=None),
        ipc_attempted=last["ipc_attempted"], ipc_forwarded=last["ipc_forwarded"],
        ipc_failed=last["ipc_failed"], ipc_in_flight=last["ipc_in_flight"],
        sampling_skipped_records=last["sampling_skipped_records"],
        child_checkpoint_cpu_ns_before=last["checkpoint_cpu_ns_before"],
        cycle_status=cycle["status"], cycle_censored=cycle["censored_workload_cpu"],
        prefix_only=True, complete_lifetime_claimed=False,
        clocks_added_across_domains=False, native_self_added_to_archive_or_process_or_cycle=False,
        **FLAGS)


def failure(error):
    return dict(status="NO_DATA" if isinstance(error, FileNotFoundError) else "INVALID_OBSERVATION",
        error_type=type(error).__name__, reason=str(error)[:4096],
        measured_CPU=None, priority=None, complete_lifetime_claimed=False, **FLAGS)


def hypotheses(pairs, receipt_bound):
    """Map costs to future measured obligations, never to a selected cache."""
    path = HERE.parent / PRIOR_DESIGN
    payload = safe_bytes(path)
    need(sha(payload) == PRIOR_DESIGN_SHA, "previous_R7_design_bytes")
    specifications = {
        "H_SEAL_EXACT_CURRENT_SNAPSHOT": (("seal",),
            "Potentially pure serialization only after a complete bounded typed snapshot of current mutable input; identity or digest equality is insufficient."),
        "H_REPLAY_REMAINING_SELF_OBSERVATION": (("replay_rows",),
            "Measured self still contains uninstrumented work. Replay decisions, current SQL reads, chain checks and mutable output may not be memoized."),
        "H_STEP_SELF_OBSERVATION": (("step",),
            "State transition self cost is not reusable mutable state. Preserve fresh results and every original state transition."),
        "H_AUTHENTICATE_SELF_OBSERVATION": (("authenticate",),
            "Signature and authorization decisions remain executed. Cost does not grant permission to cache a verification result."),
        "H_QUALIFIED_TEMPLATE_RESIDENCY": (("qualified_unpack",),
            "Aggregate unpack cost does not identify template decoding; preserve integrity checks and current lazy Table effects."),
        "H_AFFECTED_EXACT_CLOSURE": (("bare_affected", "qualified_affected"),
            "Costs do not prove equal current graph and revocation inputs; a later exact-input candidate must return a fresh set."),
    }
    per_child = {}
    for key, pair in pairs.items():
        rows = {}
        for hypothesis_id, (functions, caution) in specifications.items():
            ready = pair["status"] == "SAVED_PREFIX_VALIDATED"
            missing = [] if ready else list(functions)
            values, calls = [], []
            if ready:
                for name in functions:
                    counters = pair["targets"][name]["counters"]
                    if counters is None:
                        missing.append(name)
                    else:
                        values.append(counters["self_cpu_ns"])
                        calls.append(counters["calls"])
            observed = ready and not missing
            value = sum(values) if observed else None
            rows[hypothesis_id] = dict(functions=list(functions),
                status="NO_DATA" if not observed else "UNUSED" if sum(calls) == 0 else "OBSERVED_PREFIX_COST",
                missing_targets=missing, measured_self_cpu_ns=value,
                measured_self_cpu_seconds=None if value is None else value / 1e9,
                calls=sum(calls) if observed else None,
                cost_observation_priority=None, priority_scope="within this same child prefix only",
                actual_repeated_input_count=None, input_size_distribution=None,
                exact_input_snapshot_or_key_cost_ns=None, cache_gain_prediction=None,
                candidate_admissible=False, candidate_selected=False, qualification=caution)
        if receipt_bound and pair["status"] == "SAVED_PREFIX_VALIDATED":
            positive = [(row["measured_self_cpu_ns"], name) for name, row in rows.items()
                        if row["measured_self_cpu_ns"] is not None and row["measured_self_cpu_ns"] > 0]
            ranks = {value: rank + 1 for rank, value in enumerate(sorted({x[0] for x in positive}, reverse=True))}
            for value, name in positive:
                rows[name]["cost_observation_priority"] = ranks[value]
        per_child[key] = dict(child_identity=pair.get("child_identity"), hypotheses=rows,
            cross_process_or_cross_trial_priority_comparison_performed=False)
    return dict(source=dict(path=path.name, bytes=len(payload), sha256=sha(payload), git_blob=blob(payload)),
        prior_hypotheses_modified=False, per_child=per_child,
        priority_requires_receipt_bound_valid_observations=True,
        priority_means_next_measurement_only=True, selforg_selection_performed=False,
        future_seal_required_conditions=[
            "Observe exact current inputs and repetition with an explicitly reserved bounded budget; no unbudgeted observation cache.",
            "Retain original type/codec/source checks and freeze full typed input bytes; never use object identity, equality coercion or hash-only matching.",
            "Bind PID and thread; parent inheritance, cross-process transfer and cached authorization decisions remain prohibited.",
            "Every miss and unsupported or excessive input executes the original function; preserve exceptions and fresh mutable caller state.",
            "Count snapshot, guard, audit recheck, lookup, eviction and observer costs in finite candidate evaluation.",
            "Retain NO_CHANGE, unused heldout contexts, both normal and optimized modes, future-only activation and rollback.",
            "Allocate from existing shared 64 MiB and 512 entries, including resident keys, outputs, metadata and overlapping Wrapper/child occupancy.",
            "Require complete original Native oracle and the original whole-cycle adoption gates before any adoption or independent certification."],
        finite_candidates_and_NO_CHANGE_retained=True, combined_cache_bytes=64 * 1024 * 1024,
        combined_cache_entries=512, original_CPU_limit_seconds=180, original_wall_limit_seconds=240,
        headroom_target_CPU_seconds=135, exact_repetition_status="NO_DATA_NOT_OBSERVED_BY_R8",
        measured_function_cost_is_cache_benefit=False, **FLAGS)


def post_cycle_record(evidence, common, modules, sources, cycles):
    """Validate saved scalar accounting without executing the timer or finish."""
    report = evidence.read(POST_CYCLE_OUTPUT, required=False)
    if report is None:
        return dict(status="NO_DATA", reason="post_cycle_timer_record_absent", measured_CPU_ns=None)
    if common is None:
        raise FileNotFoundError("NO_DATA:bound_saved_context_for_post_cycle_record")
    timer = modules[POST_CYCLE]
    binding, measurement, command = report["command_binding"], report["measurement"], report["command"]
    need(report["schema"] == "r66-r17-r8-post-cycle-CPU-v1" and report["boot"] == common["boot"]
         and report["runner"] == common["runner"] and report["Native_cycle_limits"] == timer.LIMITS
         and all(report[key] == value for key, value in timer.FLAGS.items()), "saved_post_cycle_context")
    need(binding["verification_head"] == HEAD and binding["verification_tree"] == HEAD_TREE
         and binding["main_blob"] == MAIN_BLOB and binding["main_sha256"] == sources[MAIN_NAME]["sha256"]
         and binding["timer_blob"] == POST_CYCLE_BLOB and binding["timer_sha256"] == sources[POST_CYCLE]["sha256"]
         and binding["fixed_execution_root"] == ROOT and binding["fixed_execution_tree"] == TREE,
         "saved_post_cycle_source")
    args = binding["arguments"]
    expected_paths = [args[name] for name in
        ("repo", "ref", "historical_root", "native_root", "candidate_output", "control_output")]
    need(type(command) is list and len(command) == 11 and command[:3] == ["/usr/bin/python3", "-I", "-B"]
         and command[3] == binding["main_path"] and command[4] == "finish" and command[5:] == expected_paths
         and all(type(path) is str and Path(path).is_absolute() for path in expected_paths)
         and Path(binding["main_path"]) == Path(args["repo"]) / "research/minimal_core/integration" / MAIN_NAME
         and Path(binding["timer_path"]) == Path(args["repo"]) / "research/minimal_core/integration" / POST_CYCLE,
         "saved_post_cycle_exact_command")
    need(type(measurement["start_monotonic_ns"]) is int and type(measurement["end_monotonic_ns"]) is int
         and measurement["end_monotonic_ns"] - measurement["start_monotonic_ns"] == measurement["elapsed_ns"] >= 0
         and report["launcher_identity"]["pid"] == measurement["launcher_pid"]
         and type(measurement["launcher_thread"]) is int and measurement["launcher_thread"] > 0,
         "saved_post_cycle_owner_and_clock")
    fields = {"user_cpu_ns", "system_cpu_ns", "total_cpu_ns"}
    for name in ("launcher_self_before", "launcher_self_after", "launcher_self_delta", "children_before",
                 "children_after", "waited_children_delta", "direct_child_wait4_usage"):
        row = measurement[name]
        if row is None:
            need(name == "direct_child_wait4_usage", "only_missing_wait4_may_be_null")
            continue
        need(type(row) is dict and set(row) == fields
             and all(type(value) is int and value >= 0 for value in row.values())
             and row["total_cpu_ns"] == row["user_cpu_ns"] + row["system_cpu_ns"],
             "saved_post_cycle_CPU_counter:" + name)
    for prefix, delta_name in (("launcher_self", "launcher_self_delta"), ("children", "waited_children_delta")):
        need(measurement[delta_name] == timer.delta(measurement[prefix + "_after"], measurement[prefix + "_before"]),
             "saved_post_cycle_CPU_delta:" + prefix)
    waited = measurement["direct_child_wait4_usage"]
    matched = waited is not None and all(abs(waited[key] - measurement["waited_children_delta"][key]) <= 2000
                                        for key in fields)
    value = None if waited is None else waited["total_cpu_ns"] + measurement["launcher_self_delta"]["total_cpu_ns"]
    need(measurement["wait4_CHILDREN_consistent"] is matched
         and measurement["wait4_and_CHILDREN_are_same_scope"] is True
         and measurement["wait4_CHILDREN_added_together"] is measurement["wall_time_converted_to_CPU"] is False
         and measurement["measured_post_cycle_waited_CPU_ns"] == value
         and measurement["CPU_clock"] == "getrusage_USER_SYSTEM_and_wait4"
         and measurement["full_process_tree_CPU_upper_bound_certified"] is False,
         "saved_post_cycle_nonoverlapping_CPU_scope")
    rc = measurement["command_returncode"]
    need(type(rc) is int and measurement["propagated_shell_exit_code"] == (rc if rc >= 0 else 128 - rc)
         and report["original_command_exit_preserved"] is True
         and report["selected_segment_sum_is_full_pipeline_CPU"] is False
         and report["full_pipeline_CPU_ns"] is None
         and report["Native_cycle_measurement_boundary_changed"] is report["Native_budget_relaxed"]
             is report["post_cycle_audit_added_to_original_cycle_limit"] is False,
         "saved_post_cycle_failure_and_boundary_preserved")
    for cycle in cycles.values():
        if "end_ns" in cycle:
            need(cycle["end_ns"] <= measurement["start_monotonic_ns"], "post_cycle_occurs_after_saved_cycles")
    return dict(status="SAVED_POST_CYCLE_SCALAR_ACCOUNTING_VALIDATED" if matched
                    and report["source_and_environment_unchanged"] and not report["obstructions"]
                    else "SAVED_POST_CYCLE_OBSTRUCTION",
        source_file=POST_CYCLE_OUTPUT, saved_status=report["status"],
        command_binding=binding, saved_boot=report["boot"], launcher_identity=report["launcher_identity"],
        measurement=measurement, measured_CPU_ns=value, measured_CPU_seconds=None if value is None else value / 1e9,
        saved_obstructions=report["obstructions"], saved_cycle_segments=report["saved_cycle_segments"],
        cycle_segment_sum_rederived_here=False, Native_cycle_CPU_added=False,
        whole_pipeline_CPU_ns=None, original_finish_executed_here=False,
        boundary_exclusions=report["measured_interval_excludes"],
        elapsed_time_converted_to_CPU=False, success_or_performance_inferred=False)


def analyze(directory, receipt_path, expected_receipt_sha, main, modules, source_bindings):
    evidence = Evidence(directory, receipt_path, expected_receipt_sha)
    pairs, cycles, obstructions = {}, {}, []
    plan = parse_plan = common = None
    plan_status = None
    try:
        plan, parse_plan, common = saved_plan(evidence, main, modules)
        plan_status = dict(status="SAVED_ADMISSION_RECEIPTS_BOUND", common=common,
            child_selected=plan["selected"], child_configuration=plan["selected_config"],
            parse_selected=parse_plan["selected"], parse_status=parse_plan["status"],
            current_live_plan_issued=False, training_selection_rerun=False,
            original_saved_heldout_margin_percent=5)
    except Exception as error:
        plan_status = failure(error)
        obstructions.append(dict(scope="saved_plan", **plan_status))
    try:
        outcomes = evidence.read("r66-r17-r4-trial-outcomes.json", required=False)
    except Exception as error:
        outcomes = None
        common = None
        obstructions.append(dict(scope="outcomes", **failure(error)))
    if outcomes is not None and common is not None:
        try:
            need(outcomes["schema"] == "r66-r17-r4-trial-outcomes-v1"
                 and all(outcomes[k] == v for k, v in common.items())
                 and outcomes["trial_order"] == [x for x in ORDER if x.startswith("control-") or plan["selected"]]
                 and set(outcomes["trials"]) == {"control", "candidate"}, "saved_outcomes_context")
        except Exception as error:
            obstructions.append(dict(scope="outcomes", **failure(error)))
            common = None
    previous_end, groups, identities = None, set(), set()
    for coordinate in ORDER:
        trial, mode = coordinate.split("-", 1)
        cycle = None
        skipped = common is not None and trial == "candidate" and plan["selected"] is None
        if skipped:
            if (evidence.exists(base(trial) / ("r65-cycle-" + mode + ".json"))
                    or evidence.glob(base(trial) / "reexecution/replay", "**/r66-r17-child-" + mode + "-*.jsonl")):
                cycles[coordinate] = failure(ValueError("NO_CHANGE_has_candidate_execution_evidence"))
                obstructions.append(dict(scope=coordinate, **cycles[coordinate]))
            else:
                cycles[coordinate] = dict(status="NO_DATA_SKIPPED", reason="frozen_child_NO_CHANGE", **FLAGS)
        elif common is None:
            cycles[coordinate] = dict(status="NO_DATA", reason="saved_plan_or_context_unavailable_or_invalid", **FLAGS)
        else:
            try:
                cycle = cycle_record(evidence, modules, common, trial, mode, outcomes)
                need(type(cycle["outer_cgroup"]) is str and cycle["outer_cgroup"] not in groups
                     and (previous_end is None or cycle["start_ns"] >= previous_end), "saved_attempt_order_and_cgroup")
                previous_end = cycle["end_ns"]
                groups.add(cycle["outer_cgroup"])
                cycles[coordinate] = cycle
            except Exception as error:
                cycle = None
                cycles[coordinate] = failure(error)
                if cycles[coordinate]["status"] == "INVALID_OBSERVATION":
                    obstructions.append(dict(scope=coordinate, **cycles[coordinate]))
        for kind in ("old", "fresh"):
            key = coordinate + "-" + kind
            if cycle is None:
                pairs[key] = dict(status="NO_DATA_SKIPPED" if skipped else "NO_DATA",
                    reason="frozen_child_NO_CHANGE" if skipped else "no_valid_bound_cycle_and_plan",
                    trial=trial, mode=mode, kind=kind, measured_CPU=None, **FLAGS)
                continue
            try:
                pair = pair_record(evidence, main, modules, common, plan, parse_plan, trial, mode, kind, cycle)
                identity = pair["child_identity"]
                incarnation = (identity["boot_id"], identity["pid"], identity["start_ticks"])
                need(incarnation not in identities, "distinct_observed_child_incarnations")
                identities.add(incarnation)
                pairs[key] = pair
            except Exception as error:
                pairs[key] = dict(trial=trial, mode=mode, kind=kind, **failure(error))
                if pairs[key]["status"] == "INVALID_OBSERVATION":
                    obstructions.append(dict(scope=key, **pairs[key]))
    try:
        saved_audit = evidence.read("r66-r17-r8-cost-audit.json", required=False)
    except Exception as error:
        saved_audit = None
        obstructions.append(dict(scope="saved_cost_audit", **failure(error)))
    saved_audit_summary = dict(status="NO_DATA")
    if saved_audit is not None:
        try:
            need(saved_audit["audit_source_blob"] == main.HELPER_PINS[COST], "saved_cost_audit_source")
            if saved_audit["status"] == "PREFIX_COST_OBSERVATIONS_REDERIVED":
                need(common is not None and all(saved_audit[k] == common[k] for k in
                     ("verification_head", "boot", "runner", "fixed_execution_root", "fixed_execution_tree",
                      "main_blob", "helper_source_blobs", "candidate_skipped_for_no_change"))
                     and outcomes is not None and saved_audit["outcomes_sha256"] == evidence.files[
                         "r66-r17-r4-trial-outcomes.json"]["sha256"], "saved_cost_audit_context")
                need(set(saved_audit["parent_child_pairs"]) == {key for key, pair in pairs.items()
                     if pair["status"] == "SAVED_PREFIX_VALIDATED"}, "saved_cost_audit_pair_domain")
                for key, row in saved_audit["parent_child_pairs"].items():
                    actual = pairs[key]
                    need(actual["status"] == "SAVED_PREFIX_VALIDATED"
                         and row["child_identity"] == actual["child_identity"]
                         and row["native_cost_latest"] == actual["native_cost_latest"]
                         and row["wrapper_aux_cost_latest"] == actual["wrapper_aux_cost_latest"]
                         and row["archive_latest"] == actual["archive_validated_counters"]
                         and row["parent_stream"]["sha256"] == evidence.files[actual["parent_stream"]]["sha256"]
                         and row["child_stream"]["sha256"] == evidence.files[actual["child_stream"]]["sha256"],
                         "saved_cost_audit_matches_raw_prefix:" + key)
            saved_audit_summary = dict(status=saved_audit["status"], raw_prefix_comparison_performed=
                saved_audit["status"] == "PREFIX_COST_OBSERVATIONS_REDERIVED",
                obstruction=saved_audit.get("obstruction"), original_native_success_inferred=False)
        except Exception as error:
            saved_audit_summary = failure(error)
            obstructions.append(dict(scope="saved_cost_audit", **saved_audit_summary))
    try:
        final = evidence.read("r66-r17-result.json", required=False)
        if final is not None:
            if common is None:
                raise FileNotFoundError("NO_DATA:bound_saved_context_for_final_result")
            need(final["verification_head"] == HEAD
                 and final["boot"] == common["boot"] and final["runner"] == common["runner"]
                 and final["fixed_execution_root"] == ROOT and final["fixed_execution_tree"] == TREE
                 and final["main_blob"] == MAIN_BLOB and final["source_pins"] == main.HELPER_PINS,
                 "saved_final_source_binding")
    except Exception as error:
        final = None
        obstructions.append(dict(scope="saved_final_result", **failure(error)))
    final_summary = dict(status="NO_DATA") if final is None else dict(status="SAVED_RESULT_ONLY",
        saved_status=final.get("status"), saved_candidate_certified=final.get("candidate_certified"),
        saved_performance_certified=final.get("performance_certified"),
        saved_full_original_native_oracle_completed=final.get("full_original_native_oracle_completed"),
        saved_control_original_native_oracle_completed=final.get("control_original_native_oracle_completed"),
        saved_oracle_scope=final.get("oracle_scope"),
        original_oracle_rerun_here=False, certification_issued_here=False)
    try:
        post_cycle = post_cycle_record(evidence, common, modules, source_bindings, cycles)
    except Exception as error:
        post_cycle = failure(error)
        obstructions.append(dict(scope="post_cycle_timer", **post_cycle))
    try:
        priorities = hypotheses(pairs, evidence.receipt is not None)
    except Exception as error:
        priorities = failure(error)
        obstructions.append(dict(scope="prior_design_mapping", **priorities))
    validated = sum(pair["status"] == "SAVED_PREFIX_VALIDATED" for pair in pairs.values())
    function_table = []
    seal_context_table = []
    for key, pair in pairs.items():
        if pair["status"] != "SAVED_PREFIX_VALIDATED":
            continue
        identity = pair["child_identity"]
        coordinate = dict(coordinate=key, trial=pair["trial"], mode=pair["mode"], kind=pair["kind"],
            pid=identity["pid"], thread_id=identity["thread_id"], boot_id=identity["boot_id"],
            prefix_only=True, child_terminal_observed=pair["child_terminal_observed"],
            cycle_censored=pair["cycle_censored"])
        for name, row in pair["targets"].items():
            function_table.append(dict(coordinate, target=name, observed_state=row["observed_state"],
                counters=row["counters"], cpu_seconds=row["cpu_seconds"],
                share_of_same_owner_observed_self_percent=row["share_of_same_owner_observed_self_percent"]))
        contexts = pair["native_inner_costs"]["seal_contexts"]
        if contexts is not None:
            for name, row in contexts.items():
                seal_context_table.append(dict(coordinate, seal_context=name,
                    observed_state=row["observed_state"], counters=row["counters"], cpu_seconds=row["cpu_seconds"],
                    already_included_in_seal_target=True, additional_CPU=False))
    result = dict(schema="r66-r17-r8-offline-native-cost-analysis-v1",
        status="INVALID_OBSERVATIONS_RETAINED" if obstructions and any(
            row["status"] == "INVALID_OBSERVATION" for row in obstructions) else
            "VALIDATED_SAVED_COST_PREFIXES" if validated else "NO_DATA_NATIVE_COST_PREFIXES",
        expected_run=dict(run_id=RUN_ID, job_id=JOB_ID, candidate_head=HEAD, candidate_tree=HEAD_TREE,
            fixed_execution_root=ROOT, fixed_execution_tree=TREE, observed_main=CURRENT_MAIN,
            observed_main_tree=CURRENT_MAIN_TREE, current_main_reobserved_here=False),
        analyzer=dict(path=HERE.name, sha256=sha(safe_bytes(HERE)), git_blob=blob(safe_bytes(HERE))),
        source_bindings=source_bindings, receipt_binding=evidence.receipt_binding,
        plan_binding=plan_status, cycles=cycles, native_children=pairs, validated_prefix_pairs=validated,
        saved_cost_audit=saved_audit_summary, saved_final_result=final_summary,
        native_function_cost_table=function_table, seal_context_cost_table=seal_context_table,
        post_cycle_audit_CPU=post_cycle, hypothesis_observation_priorities=priorities,
        consumed_files=evidence.files, missing_files=sorted(evidence.missing), obstructions=obstructions,
        evidence_scope=dict(saved_boot_used_explicitly=True, host_boot_read=False, current_clock_substituted=False,
            all_counters_are_saved_prefix_counters=True, old_and_fresh_children_separated=True,
            inclusive_CPU_added=False, different_clock_domains_added=False,
            seal_contexts_partition_seal_totals=True, seal_contexts_added_to_target_totals=False,
            cycle_CPU_includes_in_cycle_observers_and_outer_monitor=True,
            cycle_CPU_includes_post_cycle_finish_audit=False,
            post_cycle_finish_measured_only_when_separately_saved=True,
            training_heldout_boundary_publication_CPU_in_cycle=False,
            elapsed_CI_time_converted_to_CPU=False, full_pipeline_CPU=None,
            R16_R2_launcher_upper_and_R8_cycle_have_identical_scope=False,
            process_CPU_is_not_function_CPU=True, zero_is_only_reported_for_bound_unused_counters=True,
            prefix_validity_is_not_complete_Native_oracle=True, stopping_values_are_not_completed_cycle_costs=True,
            receipt_manifest_scope="consumed members only; external artifact/Git audit remains separate"), **FLAGS)
    return result


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact", nargs="?", help="completed R8 artifact directory; read only")
    parser.add_argument("--receipt", help="saved R8 receipt.json with member SHA256 map")
    parser.add_argument("--receipt-sha256", help="independently obtained exact receipt SHA256")
    parser.add_argument("--sources", default=str(DEFAULT_SOURCES), help="published pinned R8 helper directory")
    parser.add_argument("--out", help="new JSON file; existing output is never overwritten")
    parser.add_argument("--check-sources", action="store_true", help="source imports and pure identity checks only; no evidence read")
    args = parser.parse_args()
    main, modules, sources = source_modules(args.sources)
    if args.check_sources:
        need(args.artifact is None and args.receipt is None, "source_check_has_no_artifact")
        result = dict(schema="r66-r17-r8-analysis-source-check-v1", status="PASS", source_bindings=sources,
            artifact_consumed=False, saved_validator_interfaces_present=all(callable(function) for function in (
                modules[TRIAL].inspect_cycle, modules[PARENT].validate_rows,
                modules[WRAPPER].validate_report, modules[NATIVE].validate_report,
                modules[AUXILIARY].validate_report,
                modules[INTEGRATION]._validate_checkpoint_schedule, modules[COST].archive_prefix,
                modules[COST].identity_join)), **FLAGS)
    else:
        need(args.artifact is not None, "artifact_argument_required")
        need(args.receipt_sha256 is None or args.receipt is not None, "receipt_pin_requires_receipt_path")
        try:
            result = analyze(args.artifact, args.receipt, args.receipt_sha256, main, modules, sources)
        except Exception as error:
            result = dict(schema="r66-r17-r8-offline-native-cost-analysis-v1",
                artifact_analysis_incomplete=True, source_bindings=sources,
                measured_costs_promoted=False, **failure(error))
    payload = (json.dumps(result, indent=2, **KW) + "\n").encode()
    if args.out:
        path = Path(args.out).absolute()
        need(path.parent.resolve() == path.parent and path.parent.is_dir(), "output_parent")
        with path.open("xb") as stream:
            stream.write(payload)
            stream.flush()
            os.fsync(stream.fileno())
        print(json.dumps(dict(status=result["status"], output=str(path), bytes=len(payload), sha256=sha(payload)), **KW))
    else:
        sys.stdout.buffer.write(payload)


if __name__ == "__main__":
    cli()
