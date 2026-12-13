"""R18: bind actual R10/R14 Native observer prefixes separately for each arm.

Each timer stays in its original process/thread domain. Missing final reports
remain NO_DATA; a CPU-censored cycle can have valid observed cost prefixes.
Those prefixes do not establish completed Native semantics or performance.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve()
MAIN_NAME = "r66_r17_r32_native_child_restoration.py"
TRIAL_AUDIT = "r66_r17_r32_trial_audit.py"
CHECKPOINTS = "r66_r17_r10_parent_cost_checkpoints.py"
WRAPPER = "r66_r17_r6_wrapper_cost_observer.py"
AUXILIARY = "r66_r17_r8_wrapper_aux_cost_observer.py"
NATIVE = "r66_r17_r10_native_cost_observer.py"
INTEGRATION = "r66_r17_r32_native_child_integration.py"
CACHE = "r66_r17_child_exact_restore_cache.py"
OUTPUT = "r66-r17-r10-cost-audit.json"
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    candidate_certified=False, original_native_oracle_completed=False,
    full_original_native_oracle_completed=False, performance_certified=False,
    completed_workload_equality_certified=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r10_cost_audit:" + reason)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def file_bytes(path, limit=16 * 1024 * 1024):
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and path.stat().st_size <= limit, "bounded_exact_file:" + str(path))
    return path.read_bytes()


def read(path):
    result = json.loads(file_bytes(path))
    need(type(result) is dict, "document_object:" + path.name)
    return result


def stream(path, policy):
    data = file_bytes(path, policy["limit_bytes"])
    need(data.endswith(b"\n"), "complete_prefix_lines:" + path.name)
    rows = [json.loads(line) for line in data.splitlines()]
    need(1 <= len(rows) <= policy["limit_records"] and all(type(row) is dict for row in rows),
         "prefix_record_bound:" + path.name)
    return rows, dict(path=path.name, bytes=len(data), sha256=h(data), git_blob=blob(data), records=len(rows))


def identity_join(identity, parent_context, native_scope):
    """Join observed identities; do not compare separate process CPU clocks."""
    worker, parent = native_scope["worker_identity"], native_scope["root_identity"]
    need(all(type(identity[key]) is int and identity[key] > 0
             for key in ("pid", "parent_pid", "start_ticks", "thread_id"))
         and type(parent_context["pid"]) is int and parent_context["pid"] > 0
         and type(parent_context["start_ticks"]) is int and parent_context["start_ticks"] > 0
         and identity["pid"] != identity["parent_pid"]
         and identity["parent_pid"] == parent_context["pid"] == parent["pid"]
         and parent_context["start_ticks"] == parent["start_ticks"]
         and identity["pid"] == worker["pid"]
         and identity["start_ticks"] == worker["start_ticks"]
         and identity["cgroup"] == worker["cgroup"] == parent["cgroup"] == parent_context["cgroup"]
         and identity["boot_id"] == parent_context["boot"] == parent_context["boot_id"] == native_scope["boot_id"],
         "observed_parent_child_identity_join")


def partial_native_scope(directory, mode, kind):
    context_dir = directory / ("r53-" + mode)
    paths = sorted(context_dir.glob("context-*.json"))
    need(1 <= len(paths) <= (2 if kind == "old" else 3)
         and [path.name for path in paths] == ["context-" + str(i) + ".json" for i in range(len(paths))],
         "available_original_context_prefix:" + kind + ":" + mode)
    documents = [read(path) for path in paths]
    need(all(row["scope"] == documents[0]["scope"] for row in documents), "same_available_native_scope")
    return documents[0]["scope"], [dict(path=str(path.relative_to(directory)), sha256=h(file_bytes(path)))
                                   for path in paths]


def archive_prefix(row, previous, configuration, identity):
    """Retain bounded exact-cache accounting, without a completed-call claim."""
    a = row["archive"]
    counters = ("calls", "hits", "misses", "bypasses", "original_calls", "recheck_calls",
        "exceptions", "entries", "accounted_cache_bytes", "peak_accounted_cache_bytes",
        "original_cpu_ns", "recheck_cpu_ns", "guard_cpu_ns", "total_cpu_ns")
    need(all(type(a[key]) is int and a[key] >= 0 for key in counters)
         and a["owner_pid"] == identity["pid"] and a["owner_thread"] == identity["thread_id"]
         and a["entries"] <= configuration["max_entries"]
         and a["accounted_cache_bytes"] <= a["peak_accounted_cache_bytes"] <= configuration["cap_bytes"]
         and a["recheck_cpu_ns"] <= a["original_cpu_ns"] <= a["total_cpu_ns"],
         "archive_owner_budget_counters")
    if configuration["cap_bytes"] == 0:
        need(a["calls"] == a["bypasses"] == a["original_calls"]
             and a["hits"] == a["misses"] == a["recheck_calls"] == a["entries"]
             == a["accounted_cache_bytes"] == a["peak_accounted_cache_bytes"] == 0
             and a["no_change_original_only"] is True and a["results_cached"] is False,
             "original_child_NO_CHANGE")
    else:
        early = a["calls"] - a["hits"] - a["misses"] - a["bypasses"]
        need(type(a["overflows"]) is int and 0 <= early <= a["overflows"] <= a["calls"]
             and a["original_calls"] == a["calls"] - a["hits"] + a["recheck_calls"]
             and a["recheck_calls"] == (1 + a["hits"] // configuration["audit_every"] if a["hits"] else 0)
             and a["key_uses_exact_bytes"] is a["output_immutable_bytes"] is True
             and a["key_uses_digest_equality"] is a["inherited_cache_reuse"]
             is a["current_reads_skipped"] is a["qualification_results_cached"] is False,
             "exact_child_cache_accounting")
    if previous is not None:
        monotonic = tuple(key for key in counters if key not in ("entries", "accounted_cache_bytes"))
        need(all(a[key] >= previous["archive"][key] for key in monotonic), "archive_timer_counter_monotonicity")
    return {key: a[key] for key in counters}


def pair(main, directory, trial, mode, kind, configuration, budget, plan_sha, parse_sha,
         cycle, modules, main_blob):
    checkpoints, wrapper, auxiliary, native, integration = modules
    observer_trial = main.observer_live(directory.parents[2])
    observer_trial, observer_marker_sha = integration.observer_marker(
        directory.parents[2], trial, observer_trial)
    native_name = observer_trial["observer_file"]
    need(main.HELPER_PINS[native_name] == observer_trial["observer_blob"], "observer_helper_pin")
    parent_paths = sorted(directory.glob("r66-r17-r10-parent-cost-" + mode + "-*.jsonl"))
    child_paths = sorted(directory.glob("r66-r17-child-" + mode + "-*.jsonl"))
    need(len(parent_paths) == len(child_paths) == 1, "one_parent_and_child_stream:" + trial + ":" + mode + ":" + kind)
    parent_rows, parent_binding = stream(parent_paths[0], checkpoints.POLICY)
    child_rows, child_binding = stream(child_paths[0], integration.CHECKPOINT_POLICY)
    context = parent_rows[0]["context"]
    expected = dict(boot=main.boot(), kind=kind, mode=mode, trial=trial,
        root_head=main.MAIN, root_tree=main.TREE, main_blob=main_blob,
        helper_source_blobs=main.HELPER_PINS, parse_plan_sha256=parse_sha, child_plan_sha256=plan_sha,
        observer_trial=observer_trial)
    serializer_plan, serializer_sha = main.serializer_live(directory.parents[2])
    serializer_choice = "NO_CHANGE"
    need(main.serializer_context(directory.parents[2], trial) == (serializer_choice, serializer_sha),
         "observer_experiment_serializer_context")
    expected.update(serializer_choice=serializer_choice, serializer_plan_sha256=serializer_sha)
    need(all(context[key] == value for key, value in expected.items())
         and type(context["pid"]) is int and context["pid"] > 0
         and type(context["thread_id"]) is int and context["thread_id"] > 0
         and parent_paths[0].name == "r66-r17-r10-parent-cost-" + mode + "-" + str(context["pid"]) + ".jsonl",
         "current_parent_context_binding")
    parent_validation = checkpoints.validate_rows(parent_rows, context)
    current_parse_plan, current_parse_sha = main.parse_live(directory.parents[2])
    need(current_parse_sha == parse_sha, "auxiliary_parse_plan_binding")
    parse_enabled = current_parse_plan["selected"] is not None
    previous = previous_auxiliary = None
    for row in parent_rows:
        cost = row["wrapper_cost"]
        need(cost["mode"] == mode and cost["shared_cap_bytes"] == budget["shared_bytes"]
             and cost["shared_entry_limit"] == budget["shared_entries"], "wrapper_selected_budget_and_mode")
        wrapper.validate_report(cost, context["pid"], expected_thread=context["thread_id"],
            previous=previous, expected_observer_blob=main.HELPER_PINS[WRAPPER])
        need(cycle["start_ns"] <= row["monotonic_ns"] <= cycle["end_ns"], "parent_within_saved_cycle")
        auxiliary_cost = row["wrapper_aux_cost"]
        auxiliary.validate_report(auxiliary_cost, context["pid"], expected_thread=context["thread_id"],
            previous=previous_auxiliary, expected_observer_blob=main.HELPER_PINS[AUXILIARY])
        need(auxiliary_cost["mode"] == mode and auxiliary_cost["closed"] is False
             and auxiliary_cost["parse_enabled"] is parse_enabled
             and (not row["terminal"] or auxiliary_cost["pending_calls"] == 0),
             "auxiliary_current_parse_plan_and_terminal_completion")
        previous, previous_auxiliary = cost, auxiliary_cost
    integration._validate_checkpoint_schedule(child_rows)
    identity = child_rows[0]["identity"]
    context_paths = list((directory / ("r53-" + mode)).glob("context-*.json"))
    if context_paths:
        scope, context_files = partial_native_scope(directory, mode, kind)
        identity_join(identity, context, scope)
        context_status = "ORIGINAL_CONTEXT_IDENTITY_JOINED"
    else:
        need(cycle["status"] == "CENSORED_CPU_BUDGET", "missing_context_requires_observed_CPU_censor")
        scope, context_files = None, []
        context_status = "NO_DATA_QUALIFICATION_CONTEXT"
    # Prefix-to-prefix relationships are observed even when the original
    # qualification context was never produced. They do not replace that join.
    need(all(type(identity[key]) is int and identity[key] > 0
             for key in ("pid", "parent_pid", "start_ticks", "thread_id"))
         and identity["pid"] != identity["parent_pid"] == context["pid"]
         and identity["cgroup"] == context["cgroup"]
         and identity["boot_id"] == context["boot"] == context["boot_id"],
         "observed_parent_child_prefix_relation")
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
             and row["native_cost_observer_blob"] == main.HELPER_PINS[native_name]
             and row["native_cost"]["observer_blob"] == main.HELPER_PINS[native_name]
             and raw(row["observer_trial"]) == raw(observer_trial)
             and row["observer_trial_marker_sha256"] == observer_marker_sha,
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
        need(row["serializer_choice"] == serializer_choice
             and row["serializer_plan_sha256"] == serializer_sha
             and row["parse_plan_sha256"] == parse_sha
             and row["native_cost"]["serializer_choice"] == serializer_choice
             and row["native_cost"]["serializer_context"] == dict(trial=trial, kind=kind, mode=mode,
                 serializer_plan_sha256=serializer_sha, child_plan_sha256=plan_sha, parse_plan_sha256=parse_sha)
             and row["native_cost"]["diagnostic_measurement_filter"] is False
             and row["native_cost"]["input_or_output_retained"] is False,
             "native_live_serializer_exact_plan_and_no_filter")
        previous_native, previous = row["native_cost"], row
    if trial == "candidate":
        nested = child_rows[-1]["native_cost"]["retained_observer_report"]
        walk = nested["type_walk_contract"]
        need(walk["calls"] >= nested["targets"]["seal"]["counters"]["calls"] > 0
             and walk["source_contract_ok"] is True, "actual_guarded_type_walk_in_Native")
    final_path = directory / ("r66-r17-parent-" + mode + ".json")
    final_report = "NO_DATA"
    if final_path.exists():
        final = read(final_path)
        need(final["pid"] == context["pid"] and final["boot"] == context["boot"]
             and final["kind"] == kind and final["mode"] == mode and final["trial"] == trial
             and final["root_head"] == main.MAIN and final["root_tree"] == main.TREE
             and final["parse_plan_sha256"] == parse_sha and final["child_plan_sha256"] == plan_sha
             and final["child_config"] == configuration and final["helper_source_blobs"] == main.HELPER_PINS
             and raw(final["observer_trial"]) == raw(observer_trial)
             and final["parent_cost_prefix_file"] == parent_paths[0].name
             and final["parent_cost_prefix_only"] is final["cost_observer_cpu_in_original_cycle"] is True,
             "optional_final_parent_binding")
        wrapper.validate_report(final["wrapper_cost_observation"], context["pid"],
            expected_thread=context["thread_id"], previous=parent_rows[-1]["wrapper_cost"],
            expected_observer_blob=main.HELPER_PINS[WRAPPER])
        auxiliary.validate_report(final["wrapper_aux_cost_observation"], context["pid"],
            expected_thread=context["thread_id"], previous=parent_rows[-1]["wrapper_aux_cost"],
            expected_observer_blob=main.HELPER_PINS[AUXILIARY])
        need(final["wrapper_aux_cost_observation"]["mode"] == mode
             and final["wrapper_aux_cost_observation"]["closed"] is False
             and final["wrapper_aux_cost_observation"]["parse_enabled"] is parse_enabled
             and final["wrapper_aux_cost_observation"]["pending_calls"] == 0,
             "auxiliary_final_completion")
        final_report = dict(path=final_path.name, sha256=h(file_bytes(final_path)),
            worker_exception=final["worker_exception"], worker_cpu_ns=final["worker_cpu_ns"],
            terminal_parent_observed=parent_rows[-1]["terminal"], original_native_oracle_completed=False)
    return dict(schema="r66-r17-r10-joined-prefix-cost-v1", trial=trial, mode=mode, kind=kind,
        parent_stream=parent_binding, child_stream=child_binding, parent_context=context,
        child_identity=identity, original_context_files=context_files,
        original_context_scope=scope, original_context_status=context_status,
        identity_joined=scope is not None, observed_prefix_identity_related=True,
        observer_trial=observer_trial, observer_trial_marker_sha256=observer_marker_sha,
        configuration=configuration, budget=budget,
        parent_prefix_validation=parent_validation, native_cost_validation=native_validation,
        wrapper_cost_latest=parent_rows[-1]["wrapper_cost"],
        wrapper_aux_cost_latest=parent_rows[-1]["wrapper_aux_cost"],
        native_cost_latest=child_rows[-1]["native_cost"],
        archive_latest=archive_latest, parent_final_report=final_report,
        parent_terminal_observed=parent_rows[-1]["terminal"], child_terminal_observed=child_rows[-1]["terminal"],
        parent_process_cpu_ns=dict(first=parent_rows[0]["process_cpu_ns"], last=parent_rows[-1]["process_cpu_ns"]),
        child_process_cpu_ns=dict(first=child_rows[0]["process_cpu_ns"], last=child_rows[-1]["process_cpu_ns"]),
        parent_checkpoint_cpu_ns_before=parent_rows[-1]["checkpoint_cpu_ns_before"],
        child_checkpoint_cpu_ns_before=child_rows[-1]["checkpoint_cpu_ns_before"],
        ipc_forwarded=child_rows[-1]["ipc_forwarded"], ipc_attempted=child_rows[-1]["ipc_attempted"],
        prefix_only=True, complete_lifetime_claimed=False, timers_added_across_domains=False,
        original_context_count_is_complete_oracle=False, **FLAGS)


def _audit(main, root, out, control):
    need(main.HERE.name == MAIN_NAME and main.HERE.resolve() == main.HERE
         and root.resolve() == root and out.resolve() == out and control.resolve() == control
         and out != control and out.parent == control.parent, "audit_paths_and_main")
    trial_audit = main.helper(TRIAL_AUDIT)
    main_blob = trial_audit._module(main)
    for ref, expected in (("HEAD", main.MAIN), ("HEAD^{tree}", main.TREE)):
        need(subprocess.check_output(["git", "-C", str(root), "rev-parse", ref]).decode().strip() == expected,
             "fixed_native_root:" + ref)
    outcomes, cycles, plan, _, outcomes_sha = trial_audit._outcomes(
        main, root, out, control, out / "r66-r17-r4-trial-outcomes.json", main_blob)
    serializer_plan, serializer_sha = main.serializer_live(out)
    control_serializer_plan, control_serializer_sha = main.serializer_live(control)
    need(serializer_plan == control_serializer_plan and serializer_sha == control_serializer_sha,
         "paired_frozen_serializer_plan")
    need(outcomes["candidate_skipped_for_no_change"] is False, "both_observer_arms_attempted")
    common = tuple(main.helper(name) for name in (CHECKPOINTS, WRAPPER, AUXILIARY))
    integration = main.helper(INTEGRATION)
    rows, failures, identities, arm_status, observer_trials = {}, {}, set(), {}, {}
    for trial, directory in (("control", control), ("candidate", out)):
        current_plan, plan_sha, intended_trial, configuration = main.live_plan(directory)
        _, parse_sha = main.parse_live(directory)
        need(intended_trial == trial and current_plan == plan, "trial_local_plan_binding")
        observer_trial = main.observer_live(directory)
        integration.validate_observer_trial(observer_trial, trial)
        observer_trials[trial] = observer_trial
        native = main.helper(observer_trial["observer_file"])
        modules = common + (native, integration)
        budget = main.group_budget(configuration, trial)
        arm_keys = []
        for mode in ("normal", "optimized"):
            cycle = cycles[trial][mode]
            for kind, sub in (("old", "crash"), ("fresh", "fresh")):
                key = trial + "-" + mode + "-" + kind
                arm_keys.append(key)
                try:
                    need(cycle["status"] != "MISSING_CYCLE_RECORD", "bounded_cycle_record_required_for_prefix")
                    row = pair(main, directory / "reexecution/replay" / sub, trial, mode, kind,
                               configuration, budget, plan_sha, parse_sha, cycle, modules, main_blob)
                    identity = row["child_identity"]
                    key_identity = (identity["boot_id"], identity["pid"], identity["start_ticks"])
                    need(key_identity not in identities, "distinct_child_incarnations")
                    identities.add(key_identity)
                    rows[key] = row
                except Exception as error:
                    failures[key] = dict(status="PREFIX_COST_OBSERVATION_AUDIT_FAILURE",
                        error_type=type(error).__name__, obstruction=str(error)[:4096],
                        trial=trial, mode=mode, kind=kind, missing_context_not_fabricated=True)
        if any(key in failures for key in arm_keys):
            arm_status[trial] = "PREFIX_COST_OBSERVATION_AUDIT_FAILURE"
        elif any(rows[key]["identity_joined"] is not True for key in arm_keys):
            arm_status[trial] = "NO_DATA_QUALIFICATION_CONTEXT"
        else:
            arm_status[trial] = "PREFIX_COST_OBSERVATIONS_REDERIVED"
    need(len(rows) + len(failures) == 8, "all_eight_observer_pairs_accounted")
    passed = all(value == "PREFIX_COST_OBSERVATIONS_REDERIVED" for value in arm_status.values())
    return dict(schema="r66-r17-r20-cost-audit-v1",
        status="PREFIX_COST_OBSERVATIONS_REDERIVED" if passed else "PREFIX_COST_OBSERVATIONS_PARTIAL",
        arm_status=arm_status, pair_failures=failures, observer_trials=observer_trials,
        verification_head=os.environ["GITHUB_SHA"], boot=main.boot(), runner=os.environ["RUNNER_NAME"],
        fixed_execution_root=main.MAIN, fixed_execution_tree=main.TREE,
        main_blob=main_blob, helper_source_blobs=main.HELPER_PINS,
        outcomes_sha256=outcomes_sha, cycle_records=cycles,
        serializer_plan_sha256=serializer_sha, actual_serializer_choice="NO_CHANGE",
        candidate_skipped_for_no_change=False, skipped_trials={}, parent_child_pairs=rows, pairs=len(rows),
        expected_pairs=8, parent_records=sum(row["parent_stream"]["records"] for row in rows.values()),
        child_records=sum(row["child_stream"]["records"] for row in rows.values()),
        partial_observation_scope=True, prefix_only=True, complete_lifetime_claimed=False,
        nested_CPU_added=False, Shared_and_auxiliary_CPU_added=False,
        auxiliary_inflight_intervals_claimed_complete=False,
        process_CPU_compared_across_identities=False,
        CPU_budget_stopping_values_are_completed_workload_savings=False,
        missing_final_reports_preserved_as_NO_DATA=True,
        native_NO_DATA_targets_preserved=True, synthetic_native_measurement_created=False,
        original_validators_run_on_original_report_schema=True,
        missing_qualification_contexts_retained_as_NO_DATA=True,
        candidate_oracle_requires_own_cost_arm_PASS=True,
        new_native_execution_performed=False, **FLAGS)


def audit(main, root, out, control):
    """Append success/failure metadata; leave final Native judgement to its oracle."""
    out = Path(out)
    need(out.is_dir() and out.resolve() == out and not (out / OUTPUT).exists(), "fresh_audit_destination")
    before = dict(os.environ)
    try:
        result = _audit(main, Path(root), out, Path(control))
        need(dict(os.environ) == before, "environment_unchanged")
    except Exception as error:
        result = dict(schema="r66-r17-r20-cost-audit-v1", status="PREFIX_COST_OBSERVATION_AUDIT_FAILURE",
            arm_status={trial: "PREFIX_COST_OBSERVATION_AUDIT_FAILURE" for trial in ("candidate", "control")},
            error_type=type(error).__name__, obstruction=str(error)[:4096],
            partial_observation_scope=True, prefix_only=True, complete_lifetime_claimed=False,
            current_environment_unchanged=dict(os.environ) == before,
            original_Native_success_inferred=False, new_native_execution_performed=False, **FLAGS)
    result["audit_source_blob"] = blob(file_bytes(HERE))
    with (out / OUTPUT).open("xb") as target:
        target.write(raw(result))
        target.flush()
        os.fsync(target.fileno())
    return result


def selftest(saved_r5):
    """Actual R5 identity joins only; no fabricated R6 cost observations."""
    checked, rejected = [], []
    for trial in ("control", "candidate"):
        base = saved_r5 / "r17-control-evidence" if trial == "control" else saved_r5
        for mode in ("normal", "optimized"):
            directory = base / "reexecution/replay/crash"
            parent = read(directory / ("r66-r17-parent-" + mode + ".json"))
            paths = list(directory.glob("r66-r17-child-" + mode + "-*.jsonl"))
            need(len(paths) == 1, "actual_R5_identity_fixture")
            rows, binding = stream(paths[0], dict(limit_records=128, limit_bytes=2*1024*1024))
            identity = rows[-1]["identity"]
            scope, context_files = partial_native_scope(directory, mode, "old")
            # R5 lacked a parent-cost stream. Its original native context
            # records the actual Wrapper incarnation; use those observed
            # fields only for this identity-join test, never as R6 evidence.
            parent_context = dict(parent, start_ticks=scope["root_identity"]["start_ticks"],
                cgroup=scope["root_identity"]["cgroup"], boot_id=scope["boot_id"])
            identity_join(identity, parent_context, scope)
            checked.append(dict(trial=trial, mode=mode, stream=binding, contexts=context_files,
                                actual_identity_join=True))
            for key, value in (("pid", identity["pid"]+1), ("parent_pid", identity["parent_pid"]+1),
                               ("start_ticks", identity["start_ticks"]+1), ("cgroup", "different-cgroup"),
                               ("boot_id", "different-boot")):
                altered = copy.deepcopy(identity)
                altered[key] = value
                try:
                    identity_join(altered, parent_context, scope)
                except ValueError:
                    rejected.append(trial + "-" + mode + ":" + key)
                else:
                    need(False, "altered_identity_accepted:" + key)
            for key, value in (("start_ticks", parent_context["start_ticks"] + 1),
                               ("cgroup", "different-parent-cgroup")):
                altered = copy.deepcopy(parent_context)
                altered[key] = value
                try:
                    identity_join(identity, altered, scope)
                except ValueError:
                    rejected.append(trial + "-" + mode + ":parent_" + key)
                else:
                    need(False, "altered_parent_incarnation_accepted:" + key)
    return dict(schema="r66-r17-r6-cost-audit-identity-selftest-v1", status="PASS",
        actual_saved_R5_identity_cases=checked, negative_cases_rejected=rejected,
        identity_join_only=True, R6_cost_reports_available=False,
        current_main_or_full_audit_executed=False, native_execution_performed=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) == 3 and sys.argv[1] == "selftest", "usage:selftest_actual_R5_directory")
    sys.stdout.buffer.write(raw(selftest(Path(sys.argv[2]).resolve())))

