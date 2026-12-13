"""R66 R17 R18: distinguish completed observer experiments from adoption.

The guarded type-walk candidate is predeclared separately from the retained serializer
selection. Both arms use NO_CHANGE serialization; the sealed observer choice
is rederived for every trial. No previous selection or failure is rewritten.

All attempted cycles retain the original 180 CPU-second/240 elapsed-second
limits. A control killed at the CPU limit is a censored failure, not a full
performance measurement. Only a candidate that completes both modes and the
original Native oracle can yield a completed candidate diagnostic. Adoption
still requires two fully verified trials, a five-percent gain in both modes,
and the original 135 CPU-second headroom target. No current-main authority
or independent-runner certification follows from this diagnostic.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
import os
from pathlib import Path
import sys
import types

MAIN_FILE = "r66_r17_r32_native_child_restoration.py"
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
MODES = ("normal", "optimized")
LIMITS = dict(cpu_usec=180000000, wall_ns=240000000000)
HEADROOM = 135000000
ORDER = ["control-normal", "candidate-normal", "candidate-optimized", "control-optimized"]
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    performance_certified=False, qualification_certified=False,
    canonical_scoped_live_reexecution_certified=False,
    current_native_execution_eligibility="HOLD")


def need(value, reason):
    if not value:
        raise ValueError("r66r17r20_trial:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def read(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and path.stat().st_size <= 16 * 1024 * 1024, "bounded_exact_document:" + path.name)
    document = json.loads(path.read_bytes())
    need(type(document) is dict, "document_object:" + path.name)
    return document


def _module(retained):
    need(type(retained) is types.ModuleType, "retained_module_type")
    path = Path(retained.__file__).resolve()
    need(path.name == MAIN_FILE and path == retained.HERE and path.is_file() and not path.is_symlink(),
         "current_R10_main_path")
    data = path.read_bytes()
    compiled = compile(data, str(path), "exec", dont_inherit=True, optimize=sys.flags.optimize)
    codes = {x.co_name: x for x in compiled.co_consts if type(x) is types.CodeType}
    for name in ("audit_trial", "live_plan", "parse_live", "serializer_live", "serializer_context", "observer_spec", "observer_live", "r15_at", "integration"):
        function = getattr(retained, name)
        need(type(function) is types.FunctionType and function.__globals__ is retained.__dict__
             and function.__code__ == codes[name], "exact_R10_function:" + name)
    need(retained.MAIN == ROOT and retained.TREE == TREE and retained.HEADROOM == HEADROOM
         and tuple(retained.MODES) == MODES, "unchanged_fixed_root_and_adoption_policy")
    for name, expected in retained.HELPER_PINS.items():
        helper = path.parent / name
        need(helper.is_file() and not helper.is_symlink() and helper.resolve() == helper
             and blob(helper.read_bytes()) == expected, "current_helper_source:" + name)
    return blob(data)


def inspect_cycle(cycle, mode, expected_boot, launch_exit):
    """Classify a recorded bounded attempt; this is not the Native oracle."""
    need(type(launch_exit) is int and 0 <= launch_exit <= 255, "shell_exit_domain")
    need(cycle["mode"] == mode and mode in MODES and cycle["boot"] == expected_boot
         and cycle["limits"] == LIMITS and cycle["poll_interval_ms"] == 20
         and cycle["scope"] == "inclusive_cycle_cgroup_plus_external_monitor"
         and cycle["hard_zero_overshoot_guarantee"] is False, "original_cycle_scope_and_limits")
    keys = ("start_ns", "end_ns", "elapsed_ns", "total_cpu_usec", "monitor_cpu_usec", "observer_pid", "inner_pid")
    need(all(type(cycle[key]) is int and cycle[key] >= 0 for key in keys)
         and cycle["end_ns"] - cycle["start_ns"] == cycle["elapsed_ns"] > 0
         and cycle["observer_pid"] > 0 and cycle["inner_pid"] > 0
         and cycle["observer_pid"] != cycle["inner_pid"], "cycle_clocks_and_identity")
    for key in ("usage_usec", "user_usec", "system_usec"):
        need(all(type(cycle[name][key]) is int and cycle[name][key] >= 0
                 for name in ("cpu_before", "cpu_after", "cgroup_cpu"))
             and cycle["cpu_after"][key] - cycle["cpu_before"][key] == cycle["cgroup_cpu"][key],
             "inclusive_cycle_cpu_difference:" + key)
    need(cycle["total_cpu_usec"] == cycle["cgroup_cpu"]["usage_usec"] + cycle["monitor_cpu_usec"]
         and cycle["total_cpu_usec"] > 0 and type(cycle["exit_code"]) is int
         and type(cycle["drained"]) is bool and type(cycle["kill_issued"]) is bool
         and type(cycle["remaining_child_groups"]) is dict
         and all(cycle[key] is False for key in ("authority", "execution_permission", "production_activation"))
         and cycle["current_native_execution_eligibility"] == "HOLD", "cycle_inclusive_counter_and_authority")
    groups = cycle["remaining_child_groups"]
    for name, row in groups.items():
        need(type(name) is str and type(row) is dict and type(row["populated"]) is int
             and row["populated"] in (0, 1) and type(row["inode"]) is int and row["inode"] > 0,
             "remaining_group_record_shape")
    drained = cycle["drained"] is True and all(row["populated"] == 0 for row in groups.values())
    full = (launch_exit == 0 and cycle["exit_code"] == 0 and cycle["refusal"] is None
        and cycle["kill_issued"] is False and drained and groups == {}
        and cycle["total_cpu_usec"] <= LIMITS["cpu_usec"] and cycle["elapsed_ns"] <= LIMITS["wall_ns"])
    cpu_censored = (launch_exit != 0 and cycle["exit_code"] == -9
        and cycle["refusal"] == "CPU_BUDGET" and cycle["kill_issued"] is True and drained
        and cycle["total_cpu_usec"] >= LIMITS["cpu_usec"])
    return dict(status="FULL_CYCLE_RECORD" if full else "CENSORED_CPU_BUDGET" if cpu_censored else "FAILED_CYCLE_RECORD",
        original_native_oracle_completed=False, launch_exit_code=launch_exit,
        inner_exit_code=cycle["exit_code"], refusal=cycle["refusal"],
        start_ns=cycle["start_ns"], end_ns=cycle["end_ns"], outer_cgroup=cycle["outer_cgroup"],
        total_cpu_usec=cycle["total_cpu_usec"], elapsed_ns=cycle["elapsed_ns"],
        kill_issued=cycle["kill_issued"], drained=drained,
        remaining_child_groups=groups, cpu_limit_usec=LIMITS["cpu_usec"], wall_limit_ns=LIMITS["wall_ns"],
        cpu_within_limit=cycle["total_cpu_usec"] <= LIMITS["cpu_usec"],
        wall_within_limit=cycle["elapsed_ns"] <= LIMITS["wall_ns"],
        completed_workload_cpu=full, censored_workload_cpu=cpu_censored,
        performance_comparison_certified=False, current_main_certified=False)


def _outcomes(retained, root, out, control, outcomes, main_blob):
    path = Path(outcomes).resolve()
    need(path == out / "r66-r17-r4-trial-outcomes.json", "outcomes_path")
    document = read(path)
    plan, plan_sha, trial, config = retained.live_plan(out)
    control_plan, control_sha, control_trial, control_config = retained.live_plan(control)
    serializer_plan, serializer_sha = retained.serializer_live(out)
    control_serializer, control_serializer_sha = retained.serializer_live(control)
    need(trial == "candidate" and control_trial == "control" and plan_sha == control_sha
         and plan == control_plan and Path(plan["source_root"]).resolve() == root
         and plan["root"] == ROOT and plan["tree"] == TREE
         and control_config == config
         and config == (plan["selected_config"] if plan["selected"] is not None
                        else dict(cap_bytes=0, max_entries=0, audit_every=16))
         and serializer_plan == control_serializer and serializer_sha == control_serializer_sha,
         "same_profile_and_intended_allocations")
    parse_plan, parse_sha = retained.parse_live(out)
    control_parse_plan, control_parse_sha = retained.parse_live(control)
    need(parse_plan == control_parse_plan and parse_sha == control_parse_sha,
         "same_wrapper_parse_selection")
    observer_trials = {"candidate":retained.observer_live(out),
                       "control":retained.observer_live(control)}
    need(all(value["trial"] == name and value["serializer_choice"] == "NO_CHANGE"
             and value["diagnostic_only"] is True and value["adoption_selected"] is False
             for name,value in observer_trials.items()), "separately_declared_observer_experiment")
    need(observer_trials["control"]["observer_blob"] == observer_trials["candidate"]["observer_blob"]
         and observer_trials["control"]["observer_file"] == observer_trials["candidate"]["observer_file"]
         and observer_trials["control"]["type_walk_choice"] == observer_trials["candidate"]["type_walk_choice"]
         == "EXACT_R19_GUARDED"
         and observer_trials["control"]["root_reuse_choice"] == "ORIGINAL"
         and observer_trials["candidate"]["root_reuse_choice"] == "EXACT_IMAGE_GROUP",
         "R32_matched_observer_root_reuse_only")
    expected_order = ORDER
    need(document["schema"] == "r66-r17-r20-observer-trial-outcomes-v1"
         and document["verification_head"] == os.environ["GITHUB_SHA"]
         and document["boot"] == plan["boot"] == retained.boot()
         and document["runner"] == plan["runner"] == os.environ["RUNNER_NAME"]
         and document["fixed_execution_root"] == ROOT and document["fixed_execution_tree"] == TREE
         and document["plan_sha256"] == plan_sha and document["parse_plan_sha256"] == parse_sha
         and document["serializer_plan_sha256"] == serializer_sha
         and document["serializer_selected"] == document["original_serializer_selected"] == serializer_plan["selected"]
         and document["actual_serializer_choice"] == "NO_CHANGE"
         and document["observer_trials"] == observer_trials
         and document["guarded_type_walk_experiment_bound"] is True
         and document["root_reuse_experiment_bound"] is document["matched_observer"] is True
         and document["main_blob"] == main_blob and document["helper_source_blobs"] == retained.HELPER_PINS
         and document["trial_order"] == expected_order
         and document["candidate_skipped_for_no_change"] is False
         and set(document["trials"]) == {"control", "candidate"}, "current_outcomes_profile_binding")
    reports = {}
    for name, directory in (("control", control), ("candidate", out)):
        expected_modes = set(MODES)
        need(type(document["trials"][name]) is dict and set(document["trials"][name]) == expected_modes,
             "all_required_attempts_recorded:" + name)
        reports[name] = {}
        for mode in MODES:
            row = document["trials"][name][mode]
            record_path = out / ("r66-r17-r4-cycle-" + name + "-" + mode + ".json")
            marker_path = directory / "r66-r17-trial.json"
            marker = read(marker_path)
            need(row == read(record_path)
                 and row["schema"] == "r66-r17-r20-observer-cycle-outcome-v1"
                 and row["trial"] == name and row["mode"] == mode
                 and row["observer_trial"] == observer_trials[name] == marker["observer_trial"]
                 and row["trial_receipt_sha256"] == sha(marker_path.read_bytes())
                 and row["actual_serializer_choice"] == "NO_CHANGE"
                 and row["serializer_selected"] == serializer_plan["selected"]
                 and row["original_serializer_selected"] == serializer_plan["selected"]
                 and row["observer_trials"] == observer_trials
                 and row["candidate_skipped_for_no_change"] is False,
                 "exact_attempt_record:" + name + ":" + mode)
            need(type(row["exit_code"]) is int and 0 <= row["exit_code"] <= 255
                 and type(row["cycle_present"]) is bool
                 and row["main_blob_before"] == row["main_blob_after"] == main_blob
                 and row["helper_blobs_before"] == row["helper_blobs_after"] == retained.HELPER_PINS,
                 "attempt_source_scope:" + name + ":" + mode)
            cycle_path = directory / ("r65-cycle-" + mode + ".json")
            need(row["cycle_present"] is cycle_path.is_file() and not cycle_path.is_symlink(),
                 "attempt_cycle_presence:" + name + ":" + mode)
            if row["cycle_present"]:
                need(row["cycle_sha256"] == sha(cycle_path.read_bytes()), "exact_attempt_cycle_bytes")
                report = inspect_cycle(read(cycle_path), mode, document["boot"], row["exit_code"])
            else:
                need(row["cycle_sha256"] is None, "absent_cycle_hash")
                report = dict(status="MISSING_CYCLE_RECORD", launch_exit_code=row["exit_code"],
                    original_native_oracle_completed=False, performance_comparison_certified=False)
            report.update(cycle_sha256=row["cycle_sha256"], attempt_record_sha256=sha(record_path.read_bytes()))
            reports[name][mode] = report
    previous_end, groups = None, set()
    for pair in expected_order:
        name, mode = pair.split("-", 1)
        report = reports[name][mode]
        if report["status"] == "MISSING_CYCLE_RECORD":
            continue
        need(type(report["outer_cgroup"]) is str and report["outer_cgroup"] not in groups
             and (previous_end is None or previous_end <= report["start_ns"]),
             "distinct_attempts_in_recorded_order")
        previous_end = report["end_ns"]
        groups.add(report["outer_cgroup"])
    return document, reports, plan, config, sha(path.read_bytes())


def _all_full(reports):
    return set(reports) == set(MODES) and all(reports[mode]["status"] == "FULL_CYCLE_RECORD" for mode in MODES)


def finish_r4(retained_module, repo, ref, hist, root, out, control, outcomes=None):
    """Finish an authorized prospective diagnostic without weakening adoption."""
    retained = retained_module
    repo, ref, hist, root, out, control = (Path(x).resolve() for x in (repo, ref, hist, root, out, control))
    main_blob = _module(retained)
    outcomes = out / "r66-r17-r4-trial-outcomes.json" if outcomes is None else outcomes
    document, reports, plan, config, outcome_sha = _outcomes(retained, root, out, control, outcomes, main_blob)
    cost_path = out / "r66-r17-r10-cost-audit.json"
    cost_audit = read(cost_path)
    cost_ok = cost_audit.get("status") == "PREFIX_COST_OBSERVATIONS_REDERIVED"
    serializer_plan, serializer_sha = retained.serializer_live(out)
    control_serializer, control_serializer_sha = retained.serializer_live(control)
    observer_trials = document["observer_trials"]
    cost_arm_status = cost_audit.get("arm_status", {})
    candidate_cost_ok = cost_arm_status.get("candidate") == "PREFIX_COST_OBSERVATIONS_REDERIVED"
    control_cost_ok = cost_arm_status.get("control") == "PREFIX_COST_OBSERVATIONS_REDERIVED"
    need(cost_ok is (candidate_cost_ok and control_cost_ok), "cost_arm_combination")
    control_full = _all_full(reports["control"])
    candidate_full = _all_full(reports["candidate"])
    outcome_audit = dict(schema="r66-r17-r20-observer-trial-outcome-audit-v1", status="ATTEMPT_RECORDS_REDERIVED",
        outcome_sha256=outcome_sha, verification_head=document["verification_head"],
        boot=document["boot"], runner=document["runner"], fixed_execution_root=ROOT, fixed_execution_tree=TREE,
        observed_main=retained.OBSERVED_MAIN, observed_main_tree=retained.OBSERVED_MAIN_TREE,
        main_blob=main_blob, helper_source_blobs=retained.HELPER_PINS,
        child_plan_sha256=document["plan_sha256"], parse_plan_sha256=document["parse_plan_sha256"],
        serializer_plan_sha256=serializer_sha, serializer_selected=serializer_plan["selected"],
        same_source_and_profile_bound=True, trial_order=document["trial_order"],
        candidate_selected=False, observer_candidate_predeclared=True, candidate_config=config,
        actual_serializer_choice="NO_CHANGE", observer_trials=observer_trials,
        candidate_full_cycle_records=candidate_full, control_full_cycle_records=control_full,
        trials=reports, original_native_oracle_called_here=False,
        control_censor_is_not_completed_performance=True, **FLAGS)
    retained.put(out / "r66-r17-r4-trial-outcome-audit.json", outcome_audit)
    result = dict(schema="r66-r17-r20-observer-result-v1", status="R66_R17_R32_UNFINISHED",
        fixed_execution_root=ROOT, fixed_execution_tree=TREE,
        observed_main=retained.OBSERVED_MAIN, observed_main_tree=retained.OBSERVED_MAIN_TREE,
        verification_head=document["verification_head"], boot=document["boot"], runner=document["runner"],
        outcome_audit_sha256=sha((out / "r66-r17-r4-trial-outcome-audit.json").read_bytes()),
        outcomes_sha256=outcome_sha, source_pins=retained.HELPER_PINS, main_blob=main_blob,
        child_plan_sha256=document["plan_sha256"], parse_plan_sha256=document["parse_plan_sha256"],
        serializer_plan_sha256=serializer_sha, serializer_selected=serializer_plan["selected"],
        candidate_config=config, control_config=config, same_source_and_profile_bound=True,
        same_parse_and_restoration_configuration=True, serializer_is_only_arm_difference=False,
        actual_serializer_choice="NO_CHANGE", guarded_type_walk_experiment_bound=True,
        observer_trials=observer_trials, observer_candidate_predeclared=True,
        root_reuse_experiment_bound=True, matched_observer=True,
        measured_mode_order=document["trial_order"],
        local_candidate_selected=False, candidate_live_executed=True,
        original_native_oracle_required=True, candidate_original_native_oracle_completed=False,
        control_original_native_oracle_completed=False, full_original_native_oracle_completed=False,
        cross_trial_semantic_equality_certified=False, completed_control_performance_available=False,
        full_cycle_comparisons=None, whole_cycle_improvement_observed=False,
        headroom_target_usec=HEADROOM, headroom_observed=False,
        candidate_certified=False, full_adoption_gate_satisfied=False,
        independent_certification_started=False, diagnostic_completion_alone_authorizes_independent=False,
        rollback_required=True, active_now=False, future_only=True,
        control_censor_is_not_completed_performance=True,
        cost_audit_sha256=sha(cost_path.read_bytes()), cost_observation_status=cost_audit.get("status"),
        cost_arm_status=cost_arm_status, candidate_cost_observation_rederived=candidate_cost_ok,
        control_cost_observation_rederived=control_cost_ok,
        measured_costs_do_not_certify_performance=True,
        cycle_records=reports, obstructions=[], **FLAGS)

    def failed(status, reason):
        result["status"] = status
        result["obstructions"].append(reason)
        retained.put(out / "r66-r17-result.json", result)
        raise ValueError("r66r17r20_trial:" + reason)

    if not candidate_full:
        failed("R66_R17_R32_CANDIDATE_NATIVE_FAILURE", "candidate_not_complete_under_original_limits")
    if not candidate_cost_ok:
        failed("R66_R17_R32_CANDIDATE_COST_OBSERVATION_FAILURE", "candidate_cost_observation_not_rederived")
    # Verify the candidate first. A censored control cannot prevent this
    # independent check of the candidate against the original fixed-root
    # Native oracle, and cannot supply missing comparison evidence either.
    try:
        candidate = retained.audit_trial(repo, ref, hist, root, out)
    except Exception as exc:
        failed("R66_R17_R32_CANDIDATE_ORACLE_FAILURE", "candidate_original_oracle:" + str(exc)[:2048])
    result.update(candidate_original_native_oracle_completed=True, full_original_native_oracle_completed=True,
        candidate_cpu_usec=candidate["whole_cycle_cpu_usec"], headroom_observed=candidate["headroom_observed"],
        trial_audit_sha256=sha((out / "r66-r17-trial-audit.json").read_bytes()),
        oracle_scope="candidate_against_original_fixed_root_oracle")
    need(candidate["headroom_target_usec"] == HEADROOM
         and candidate["headroom_observed"] is all(value <= HEADROOM for value in candidate["whole_cycle_cpu_usec"].values()),
         "candidate_original_headroom_gate")
    if control_full:
        if not control_cost_ok or not cost_ok:
            failed("R66_R17_R32_CONTROL_COST_OBSERVATION_FAILURE", "completed_control_cost_observation_not_rederived")
        try:
            baseline = retained.audit_trial(repo, ref, hist, root, control)
        except Exception as exc:
            failed("R66_R17_R32_CONTROL_ORACLE_FAILURE", "control_original_oracle:" + str(exc)[:2048])
        if candidate["raw_oracle"]["oracle"]["raw"]["projection"] != baseline["raw_oracle"]["oracle"]["raw"]["projection"]:
            failed("R66_R17_R32_MATCHED_SEMANTICS_FAILURE", "completed_trials_have_different_native_projection")
        if {k:v["group"]["demand"] for k,v in candidate["parent_child_reports"].items()} != {
                k:v["group"]["demand"] for k,v in baseline["parent_child_reports"].items()}:
            failed("R66_R17_R32_MATCHED_ROOT_DEMAND_FAILURE", "actual_root_demand_or_output_domain_changed")
        result["matched_root_demand_observed"] = True
        comparisons = {mode: dict(control_cpu_usec=baseline["whole_cycle_cpu_usec"][mode],
            candidate_cpu_usec=candidate["whole_cycle_cpu_usec"][mode],
            retained_with_margin=candidate["whole_cycle_cpu_usec"][mode] * 100
                <= baseline["whole_cycle_cpu_usec"][mode] * 95) for mode in MODES}
        improved = all(row["retained_with_margin"] for row in comparisons.values())
        accepted = improved and candidate["headroom_observed"]
        result.update(control_original_native_oracle_completed=True, completed_control_performance_available=True,
            cross_trial_semantic_equality_certified=True, full_cycle_comparisons=comparisons,
            whole_cycle_improvement_observed=improved, candidate_certified=accepted,
            full_adoption_gate_satisfied=accepted, rollback_required=not accepted,
            control_audit_sha256=sha((control / "r66-r17-trial-audit.json").read_bytes()),
            control_cpu_usec=baseline["whole_cycle_cpu_usec"],
            control_headroom_observed=baseline["headroom_observed"],
            oracle_scope="both_completed_trials_against_original_fixed_root_oracle")
        if not improved:
            result["obstructions"].append("five_percent_whole_cycle_gain_not_established_in_both_modes")
    else:
        allowed = {"FULL_CYCLE_RECORD", "CENSORED_CPU_BUDGET"}
        if not all(row["status"] in allowed for row in reports["control"].values()):
            failed("R66_R17_R32_CONTROL_NONBUDGET_FAILURE", "control_failure_is_not_exact_CPU_BUDGET_censor")
        result["obstructions"].append("control_CPU_BUDGET_failure_censors_whole_trial_comparison")
        result["control_observed_cpu_usec"] = {mode: reports["control"][mode]["total_cpu_usec"] for mode in MODES}
        result["control_censored_modes"] = [mode for mode in MODES if reports["control"][mode]["status"] == "CENSORED_CPU_BUDGET"]
    if not candidate["headroom_observed"]:
        result["obstructions"].append("135_CPU_second_headroom_not_established_in_both_modes")
    result["status"] = ("R66_R17_R32_FIXED_ROOT_SANDBOX_PASS" if result["full_adoption_gate_satisfied"]
                        else "R66_R17_R32_CANDIDATE_DIAGNOSTIC_COMPLETE")
    result["diagnostic_completion_is_not_adoption"] = not result["full_adoption_gate_satisfied"]
    retained.put(out / "r66-r17-result.json", result)
    return result


def cycle_selftest(actual_r3_evidence):
    """Recheck actual full/censored R3 cycles; never invent a Native oracle."""
    directory = Path(actual_r3_evidence).resolve() / "r17-control-evidence"
    normal = read(directory / "r65-cycle-normal.json")
    optimized = read(directory / "r65-cycle-optimized.json")
    need(normal["boot"] == optimized["boot"], "actual_R3_pair_boot")
    first = inspect_cycle(normal, "normal", normal["boot"], 0)
    second = inspect_cycle(optimized, "optimized", optimized["boot"], 1)
    need(first["status"] == "FULL_CYCLE_RECORD" and second["status"] == "CENSORED_CPU_BUDGET"
         and first["total_cpu_usec"] == 172437396 and second["total_cpu_usec"] == 180035550
         and second["remaining_child_groups"] != {} and second["drained"] is True,
         "actual_R3_failure_preserved")
    rejected = {}
    changes = (("relaxed_cpu", ("limits", "cpu_usec"), 181000000),
        ("relaxed_wall", ("limits", "wall_ns"), 241000000000),
        ("wrong_clock", ("elapsed_ns",), optimized["elapsed_ns"] + 1),
        ("removed_monitor_cpu", ("total_cpu_usec",), optimized["cgroup_cpu"]["usage_usec"]),
        ("invented_authority", ("authority",), True))
    for name, keys, value in changes:
        altered = json.loads(json.dumps(optimized))
        target = altered
        for key in keys[:-1]:
            target = target[key]
        target[keys[-1]] = value
        try:
            inspect_cycle(altered, "optimized", optimized["boot"], 1)
        except ValueError as exc:
            rejected[name] = str(exc)
        else:
            raise ValueError("r66r17r20_trial:mutation_accepted:" + name)
    altered = json.loads(json.dumps(optimized))
    altered["kill_issued"] = False
    need(inspect_cycle(altered, "optimized", optimized["boot"], 1)["status"] == "FAILED_CYCLE_RECORD",
         "kill_binding_required_for_CPU_censor")
    altered = json.loads(json.dumps(optimized))
    next(iter(altered["remaining_child_groups"].values()))["populated"] = 1
    need(inspect_cycle(altered, "optimized", optimized["boot"], 1)["status"] == "FAILED_CYCLE_RECORD",
         "drain_binding_required_for_CPU_censor")
    need(inspect_cycle(optimized, "optimized", optimized["boot"], 0)["status"] == "FAILED_CYCLE_RECORD",
         "outer_success_cannot_reclassify_original_kill")
    return dict(schema="r66-r17-r4-cycle-classification-selftest-v1", status="PASS",
        actual_R3_saved_cycles_used=True, normal_cpu_usec=172437396, optimized_cpu_usec=180035550,
        full_mode="normal", censored_mode="optimized", populated_zero_residual_group_retained=True,
        original_native_oracle_executed=False, generated_native_fixture_used=False,
        rejected_mutations=rejected, wrong_kill_drain_outer_exit_remain_failure=True, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) == 3 and sys.argv[1] == "cycle-selftest", "usage:cycle-selftest ACTUAL_R3_EVIDENCE")
    print(json.dumps(cycle_selftest(sys.argv[2]), **KW))
