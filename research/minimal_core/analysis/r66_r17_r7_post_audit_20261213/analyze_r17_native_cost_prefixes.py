#!/usr/bin/env python3
"""Read saved R17 R7 Native cost prefixes; never execute Native or its benchmarks.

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
MAIN_NAME = "r66_r17_r7_native_child_restoration.py"
MAIN_BLOB = "6acac033dc47a5d92281daf451ad7ee4723a5136"
RUN_ID = "49004925079"
JOB_ID = "150730138636"
HEAD = "4a23e6c96bf8f21b2b25533032a7eb1d185839b0"
HEAD_TREE = "b92ca187337e39e4a94b0696ce4e54edfbb898a6"
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
CURRENT_MAIN = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
CURRENT_MAIN_TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
HYPOTHESES_SHA = "925f5898e49be9a26d371f2f462ccf56d095a70e34a51c10f429f4106b7fbe2e"
TRIAL = "r66_r17_r7_trial_audit.py"
COST = "r66_r17_r7_cost_audit.py"
INTEGRATION = "r66_r17_r7_native_child_integration.py"
NATIVE = "r66_r17_r6_native_cost_observer.py"
WRAPPER = "r66_r17_r6_wrapper_cost_observer.py"
PARENT = "r66_r17_r6_parent_cost_checkpoints.py"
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


def document(data):
    value = json.loads(data)
    need(type(value) is dict, "JSON_document_object")
    return value


def source_modules(directory):
    """Load source-pinned validators only; do not call any live workload API."""
    directory = Path(directory).absolute()
    path = directory / MAIN_NAME
    data = safe_bytes(path)
    need(blob(data) == MAIN_BLOB, "published_R7_main_blob")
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
                 and receipt["r17_revision"] == 7 and receipt["fixed_execution_root"] == ROOT
                 and type(receipt["files"]) is dict, "R7_receipt_identity")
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


def pair_record(evidence, main, modules, common, plan, trial, mode, kind, cycle):
    """Reproduce source/identity joins using saved clocks, never main.boot()."""
    directory = base(trial) / "reexecution/replay" / ("crash" if kind == "old" else "fresh")
    paths_parent = evidence.glob(directory, "r66-r17-r6-parent-cost-" + mode + "-*.jsonl")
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
         and Path(paths_parent[0]).name == "r66-r17-r6-parent-cost-" + mode + "-" + str(context["pid"]) + ".jsonl",
         "saved_parent_context")
    config = plan["selected_config"] if trial == "candidate" and plan["selected"] else dict(
        cap_bytes=0, max_entries=0, audit_every=16)
    budget = modules[SELECTOR].budget(config)
    parent_validation = modules[PARENT].validate_rows(parent_rows, context)
    previous = None
    for row in parent_rows:
        cost = row["wrapper_cost"]
        need(cost["mode"] == mode and cost["shared_cap_bytes"] == budget["shared_bytes"]
             and cost["shared_entry_limit"] == budget["shared_entries"], "saved_wrapper_budget")
        modules[WRAPPER].validate_report(cost, context["pid"], expected_thread=context["thread_id"],
            previous=previous, expected_observer_blob=main.HELPER_PINS[WRAPPER])
        need(cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "saved_parent_cycle_interval")
        previous = cost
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
    targets = {}
    for label, target in native["targets"].items():
        counters = target["counters"]
        targets[label] = dict(target, cpu_seconds=None if counters is None else {
            key.removesuffix("_ns"): counters[key] / 1e9 for key in
            ("inclusive_cpu_ns", "self_cpu_ns", "nested_measured_cpu_ns")},
            self_is_exclusive_only_of_other_instrumented_boundaries=True,
            actual_repeated_input_count=None, cache_hit_prediction=None)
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
    path = HERE.parent / "r17-r6-next-native-hypotheses.json"
    payload = safe_bytes(path)
    need(sha(payload) == HYPOTHESES_SHA, "previous_hypotheses_bytes")
    labels = {
        "H_AFFECTED_EXACT_CLOSURE": ("bare_affected", "qualified_affected"),
        "H_QUALIFIED_TEMPLATE_RESIDENCY": ("qualified_unpack",),
        "H_REPLAY_SUBORDINATE_IMMUTABLE_SERIALIZATION": ("replay_rows",),
    }
    cautions = {
        "H_AFFECTED_EXACT_CLOSURE": "Calls and measured CPU do not establish equal graph/revocation inputs or safe reuse.",
        "H_QUALIFIED_TEMPLATE_RESIDENCY": "Aggregate unpack CPU does not identify template decoding cost; every original integrity check and active lazy Table effect remains required.",
        "H_REPLAY_SUBORDINATE_IMMUTABLE_SERIALIZATION": "Replay aggregate does not locate seal, signature, SQL, or state-copy cost; whole replay remains an inadmissible reuse boundary.",
    }
    per_child = {}
    for key, pair in pairs.items():
        rows = {}
        for hypothesis_id, functions in labels.items():
            ready = pair["status"] == "SAVED_PREFIX_VALIDATED"
            missing = [] if ready else list(functions)
            values = []
            if ready:
                for name in functions:
                    item = pair["targets"][name]
                    if item["counters"] is None:
                        missing.append(name)
                    else:
                        values.append(item["counters"]["self_cpu_ns"])
            complete = ready and not missing
            value = sum(values) if complete else None
            rows[hypothesis_id] = dict(functions=list(functions),
                status="NO_DATA" if not complete else "UNUSED_OR_ZERO_MEASURED_COST" if value == 0 else "OBSERVED_PREFIX_COST",
                missing_targets=missing, measured_self_cpu_ns=value,
                measured_self_cpu_seconds=None if value is None else value / 1e9,
                cost_observation_priority=None, priority_scope="within this same child prefix only",
                actual_repeated_input_count=None, cache_gain_prediction=None,
                candidate_admissible=False, candidate_selected=False, qualification=cautions[hypothesis_id])
        if receipt_bound and pair["status"] == "SAVED_PREFIX_VALIDATED":
            positive = sorted((row["measured_self_cpu_ns"], key) for key, row in rows.items()
                              if row["measured_self_cpu_ns"] is not None and row["measured_self_cpu_ns"] > 0)
            ranks = {value: rank + 1 for rank, value in enumerate(sorted({x[0] for x in positive}, reverse=True))}
            for value, hypothesis_id in positive:
                rows[hypothesis_id]["cost_observation_priority"] = ranks[value]
        per_child[key] = dict(child_identity=pair.get("child_identity"), hypotheses=rows,
            cross_process_or_cross_trial_priority_comparison_performed=False)
    return dict(source=dict(path=path.name, bytes=len(payload), sha256=sha(payload), git_blob=blob(payload)),
        prior_hypotheses_modified=False, per_child=per_child,
        priority_requires_receipt_bound_valid_observations=True,
        priority_means_next_measurement_only=True, selforg_selection_performed=False,
        finite_candidates_and_NO_CHANGE_retained=True, combined_cache_bytes=64 * 1024 * 1024,
        combined_cache_entries=512, original_CPU_limit_seconds=180, original_wall_limit_seconds=240,
        headroom_target_CPU_seconds=135, **FLAGS)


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
                pair = pair_record(evidence, main, modules, common, plan, trial, mode, kind, cycle)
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
        saved_audit = evidence.read("r66-r17-r6-cost-audit.json", required=False)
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
            need(common is not None and final["verification_head"] == HEAD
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
        original_oracle_rerun_here=False, certification_issued_here=False)
    validated = sum(pair["status"] == "SAVED_PREFIX_VALIDATED" for pair in pairs.values())
    result = dict(schema="r66-r17-r7-offline-native-cost-analysis-v1",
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
        hypothesis_observation_priorities=hypotheses(pairs, evidence.receipt is not None),
        consumed_files=evidence.files, missing_files=sorted(evidence.missing), obstructions=obstructions,
        evidence_scope=dict(saved_boot_used_explicitly=True, host_boot_read=False, current_clock_substituted=False,
            all_counters_are_saved_prefix_counters=True, old_and_fresh_children_separated=True,
            inclusive_CPU_added=False, different_clock_domains_added=False,
            process_CPU_is_not_function_CPU=True, zero_is_only_reported_for_bound_unused_counters=True,
            prefix_validity_is_not_complete_Native_oracle=True, stopping_values_are_not_completed_cycle_costs=True,
            receipt_manifest_scope="consumed members only; external artifact/Git audit remains separate"), **FLAGS)
    return result


def cli():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("artifact", nargs="?", help="completed R7 artifact directory; read only")
    parser.add_argument("--receipt", help="saved R7 receipt.json with member SHA256 map")
    parser.add_argument("--receipt-sha256", help="independently obtained exact receipt SHA256")
    parser.add_argument("--sources", default=str(DEFAULT_SOURCES), help="published pinned R7 helper directory")
    parser.add_argument("--out", help="new JSON file; existing output is never overwritten")
    parser.add_argument("--check-sources", action="store_true", help="source imports and pure identity checks only; no evidence read")
    args = parser.parse_args()
    main, modules, sources = source_modules(args.sources)
    if args.check_sources:
        need(args.artifact is None and args.receipt is None, "source_check_has_no_artifact")
        result = dict(schema="r66-r17-r7-analysis-source-check-v1", status="PASS", source_bindings=sources,
            artifact_consumed=False, saved_validator_interfaces_present=all(callable(function) for function in (
                modules[TRIAL].inspect_cycle, modules[PARENT].validate_rows,
                modules[WRAPPER].validate_report, modules[NATIVE].validate_report,
                modules[INTEGRATION]._validate_checkpoint_schedule, modules[COST].archive_prefix,
                modules[COST].identity_join)), **FLAGS)
    else:
        need(args.artifact is not None, "artifact_argument_required")
        need(args.receipt_sha256 is None or args.receipt is not None, "receipt_pin_requires_receipt_path")
        try:
            result = analyze(args.artifact, args.receipt, args.receipt_sha256, main, modules, sources)
        except Exception as error:
            result = dict(schema="r66-r17-r7-offline-native-cost-analysis-v1",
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
