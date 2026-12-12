"""Read-only R17 R8 saved timing/result scope audit; no Native execution.

Requires the separate full artifact byte audit. Historical identities and paths
remain saved labels; no environment, boot, live function, or worktree is spoofed.
Output is append-only, and missing early-stage evidence remains NO_DATA.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path, PurePosixPath
import sys

HERE = Path(__file__).resolve()
CANDIDATE = "16d5fd81d36e1b5f37ffd37a9955d3bec754c8e1"
CANDIDATE_TREE = "e6a8f62fb4650ffb21050a4d13460c16a7066c45"
RUN_ID = 49010524025
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
MAIN = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
MAIN_TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
D = "research/minimal_core/integration/"
TIMER = "r66_r17_r8_post_cycle_cpu.py"
ENTRY = "r66_r17_r8_native_child_restoration.py"
TRIAL = "r66_r17_r8_trial_audit.py"
COST = "r66_r17_r8_cost_audit.py"
TIMER_REPORT = "r66-r17-r8-post-cycle-cpu.json"
SOURCE_PINS = {
    TIMER: "3c124b22c3282af7f689dfe8085b02b6f360c7ed",
    ENTRY: "e71002bfab463ccffe6b6d3c6a96c6684d76ab59",
    TRIAL: "3c97e8377fd3a0b8f4b85e0f73e7195c7648be5a",
    COST: "50c2d16227f70f8f079ff3f7bd91a7cf36f2eee5",
}
LIMITS = dict(cpu_usec=180000000, wall_ns=240000000000)
HEADROOM = 135000000
MODES = ("normal", "optimized")
ORDER = ["control-normal", "candidate-normal", "candidate-optimized", "control-optimized"]
AUTHORITY_FALSE = ("authority", "execution_permission", "production_activation", "current_main_certified",
                   "independent_runner_certified", "canonical_scoped_live_reexecution_certified")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(value, reason):
    if not value:
        raise ValueError("R8_saved_scope:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def exact(path):
    need(path.is_file() and not path.is_symlink() and path.resolve() == path, "exact_file:" + str(path))
    return path.read_bytes()


def load(directory, name):
    path = directory / name
    need(blob(exact(path)) == SOURCE_PINS[name], "pinned_R8_source:" + name)
    spec = importlib.util.spec_from_file_location("R8_saved_audit_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def absolute_label(value):
    path = PurePosixPath(value)
    return type(value) is str and path.is_absolute() and ".." not in path.parts and path.as_posix() == value


class Evidence:
    def __init__(self, directory, receipt_path, byte_audit_path):
        self.directory = directory
        self.checked = {}
        self.receipt_bytes = exact(receipt_path)
        self.receipt = json.loads(self.receipt_bytes)
        self.byte_audit_bytes = exact(byte_audit_path)
        self.byte_audit = json.loads(self.byte_audit_bytes)
        audit, receipt = self.byte_audit, self.receipt
        pin = audit["pins"]
        need(audit["status"] == "PASS" and audit["CRC"] == "PASS"
             and audit["exact_domains_match"] is audit["receipt_exact_mcp_bytes_match"] is True
             and audit["all_observed_tree_objects_recomputed"] is True
             and audit["mcp_git_subtree_truncated"] is False
             and pin["tested_head"] == CANDIDATE and pin["tested_tree"] == CANDIDATE_TREE
             and int(pin["run_id"]) == RUN_ID and int(pin["attempt"]) == 1
             and pin["fixed_execution_root"] == ROOT
             and pin["receipt_sha256"] == sha(self.receipt_bytes)
             and pin["receipt_git_blob"] == blob(self.receipt_bytes), "bound_full_artifact_byte_audit")
        count = len(receipt["files"])
        need(count == audit["artifact_files"] == audit["sha256_matches"] == audit["git_blob_matches"]
             == audit["extracted_byte_matches"] == len(audit["members"])
             and audit["git_files_including_receipt"] == count + 1
             and set(audit["members"]) == set(receipt["files"]), "full_byte_audit_file_domain")
        need(receipt["tested_head"] == CANDIDATE and int(receipt["run_id"]) == RUN_ID
             and int(receipt["attempt"]) == 1 and receipt["r17_revision"] == 8
             and receipt["fixed_execution_root"] == ROOT
             and all(receipt[key] is False for key in AUTHORITY_FALSE)
             and receipt["canonical_scoped_qualification_observed"] is False
             and receipt["current_native_execution_eligibility"] == "HOLD"
             and receipt["observed_main_lease_matches"] is (receipt["observed_main_at_publication"] == MAIN)
             and receipt["current_base_matches"] is (receipt["observed_main_at_publication"] == ROOT),
             "receipt_context_and_authority_boundaries")

    def present(self, name):
        actual = self.directory / name
        need((name in self.receipt["files"]) is actual.is_file() and not actual.is_symlink(),
             "receipt_file_presence:" + name)
        return name in self.receipt["files"]

    def get(self, name):
        need(self.present(name), "required_saved_file:" + name)
        data = exact(self.directory / name)
        member = self.byte_audit["members"][name]
        need(sha(data) == self.receipt["files"][name] == member["sha256"]
             and blob(data) == member["git_blob"] and len(data) == member["bytes"], "still_exact_saved_file:" + name)
        self.checked[name] = dict(sha256=sha(data), git_blob=blob(data), bytes=len(data))
        value = json.loads(data)
        need(type(value) is dict, "saved_object:" + name)
        return value


def counters(row):
    need(type(row) is dict and set(row) == {"user_cpu_ns", "system_cpu_ns", "total_cpu_ns"}
         and all(type(value) is int and value >= 0 for value in row.values())
         and row["user_cpu_ns"] + row["system_cpu_ns"] == row["total_cpu_ns"], "CPU_user_system_sum")
    return row


def counter_delta(before, after, saved):
    counters(before); counters(after); counters(saved)
    need(all(after[key] - before[key] == saved[key] for key in before), "CPU_snapshot_delta")


def timer_audit(evidence, timer, main, context_boot):
    receipt = evidence.receipt
    if not evidence.present(TIMER_REPORT):
        need(receipt["post_cycle_CPU_observation"] == dict(status="NO_DATA_NOT_EXECUTED"),
             "missing_timer_not_reported_as_measured")
        return dict(status="NO_DATA_NOT_EXECUTED", post_cycle_waited_CPU_ns=None,
                    original_command_returncode=None, full_pipeline_CPU_ns=None)
    report = evidence.get(TIMER_REPORT)
    need(receipt["post_cycle_CPU_observation"] == dict(status=report["status"],
         sha256=evidence.checked[TIMER_REPORT]["sha256"]), "receipt_timer_binding")
    measurement, binding, command = report["measurement"], report["command_binding"], report["command"]
    need(report["schema"] == "r66-r17-r8-post-cycle-CPU-v1"
         and report["boot"] == context_boot and report["runner"] == receipt["runner"]
         and binding["verification_head"] == CANDIDATE and binding["verification_tree"] == CANDIDATE_TREE
         and binding["fixed_execution_root"] == ROOT and binding["fixed_execution_tree"] == TREE
         and binding["main_blob"] == SOURCE_PINS[ENTRY] and binding["timer_blob"] == SOURCE_PINS[TIMER]
         and binding["main_sha256"] == sha(exact(Path(main.__file__).resolve()))
         and binding["timer_sha256"] == sha(exact(Path(timer.__file__).resolve())), "timer_fixed_candidate_and_boot")
    names = ("repo", "ref", "historical_root", "native_root", "candidate_output", "control_output")
    arguments = binding["arguments"]
    need(set(arguments) == set(names) and all(absolute_label(arguments[name]) for name in names)
         and command == ["/usr/bin/python3", "-I", "-B", arguments["repo"] + "/" + D + ENTRY,
                         "finish"] + [arguments[name] for name in names]
         and binding["main_path"] == command[3]
         and binding["timer_path"] == arguments["repo"] + "/" + D + TIMER
         and PurePosixPath(arguments["candidate_output"]).parent == PurePosixPath(arguments["control_output"]).parent,
         "saved_exact_finish_command_identity")
    need(type(measurement["launcher_pid"]) is int and measurement["launcher_pid"] > 0
         and type(measurement["launcher_thread"]) is int and measurement["launcher_thread"] > 0
         and report["launcher_identity"]["pid"] == measurement["launcher_pid"]
         and type(report["launcher_identity"]["start_ticks"]) is int
         and report["launcher_identity"]["start_ticks"] > 0
         and type(report["launcher_identity"]["cgroup"]) is str, "launcher_incarnation")
    for key in ("start_monotonic_ns", "end_monotonic_ns", "elapsed_ns", "launcher_process_clock_delta_ns"):
        need(type(measurement[key]) is int and measurement[key] >= 0, "timer_counter_domain:" + key)
    need(measurement["end_monotonic_ns"] - measurement["start_monotonic_ns"] == measurement["elapsed_ns"],
         "elapsed_delta_only_not_CPU")
    counter_delta(measurement["launcher_self_before"], measurement["launcher_self_after"], measurement["launcher_self_delta"])
    counter_delta(measurement["children_before"], measurement["children_after"], measurement["waited_children_delta"])
    waited = measurement["direct_child_wait4_usage"]
    if waited is None:
        consistent, post_cpu = False, None
    else:
        counters(waited)
        consistent = all(abs(waited[key] - measurement["waited_children_delta"][key]) <= 2000 for key in waited)
        post_cpu = waited["total_cpu_ns"] + measurement["launcher_self_delta"]["total_cpu_ns"]
    need(measurement["wait4_CHILDREN_consistent"] is consistent
         and measurement["measured_post_cycle_waited_CPU_ns"] == post_cpu
         and measurement["wait4_and_CHILDREN_are_same_scope"] is True
         and measurement["wait4_CHILDREN_added_together"] is False
         and measurement["wall_time_converted_to_CPU"] is False
         and measurement["CPU_clock"] == "getrusage_USER_SYSTEM_and_wait4"
         and measurement["CPU_counter_precision_ns"] == 1000
         and measurement["wall_clock"] == "monotonic_ns"
         and measurement["detached_or_unwaited_descendant_coverage_proved"] is False
         and measurement["full_process_tree_CPU_upper_bound_certified"] is False,
         "one_waited_scope_plus_separate_SELF")
    rc = measurement["command_returncode"]
    need(type(rc) is int and -64 <= rc <= 255
         and measurement["propagated_shell_exit_code"] == (rc if rc >= 0 else 128 - rc), "original_exit_propagation")
    if measurement["raw_wait_status"] is not None:
        need(os.waitstatus_to_exitcode(measurement["raw_wait_status"]) == rc, "original_wait_status")
    if report["status"] == "POST_CYCLE_WAITED_CPU_OBSERVED":
        need(measurement["status"] == "POST_CYCLE_WAITED_CPU_OBSERVED" and consistent and post_cpu > 0
             and measurement["child_reaped"] is True and measurement["command_launch_error"] is None
             and report["source_and_environment_unchanged"] is True and report["obstructions"] == [],
             "observed_timer_scope")
    else:
        need(report["status"] in {"POST_CYCLE_CONTEXT_OBSTRUCTION", "POST_CYCLE_CPU_ACCOUNTING_OBSTRUCTION"},
             "known_timer_obstruction")
    identity = measurement["child_identity"]
    if identity is not None:
        need(type(identity["pid"]) is int and identity["pid"] > 0
             and identity["pid"] != measurement["launcher_pid"], "separate_finish_child")
        if identity.get("start_ticks") is not None:
            need(identity["parent_pid"] == measurement["launcher_pid"] and identity["start_ticks"] > 0,
                 "child_incarnation_parent_binding")
        else:
            need(identity.get("observation") == "NO_DATA_PROCESS_ALREADY_EXITED", "unobserved_short_child_identity")
    need(report["Native_cycle_limits"] == LIMITS and report["full_pipeline_CPU_ns"] is None
         and report["full_pipeline_CPU_status"] == "NO_DATA_UNMEASURED_SEGMENTS_AND_UNWAITED_DESCENDANT_SCOPE"
         and report["record_write_occurs_after_measurement"] is report["original_command_exit_preserved"] is True
         and all(report[key] is False for key in (
             "selected_segment_sum_is_full_pipeline_CPU", "Native_cycle_measurement_boundary_changed",
             "post_cycle_audit_added_to_original_cycle_limit", "Native_budget_relaxed",
             "post_cycle_command_changes_original_audit", "original_Native_success_inferred"))
         and all(report[key] == value for key, value in timer.FLAGS.items()), "timer_boundary_not_authority")
    for prefix in ("", "r17-control-evidence/"):
        for mode in MODES:
            name = prefix + "r65-cycle-" + mode + ".json"
            if evidence.present(name):
                evidence.get(name)
    saved_segments = report["saved_cycle_segments"]
    if saved_segments.get("status") == "NO_DATA_INVALID_CYCLE_METADATA":
        need(saved_segments["records"] == {} and saved_segments["all_four_observed_cycles_CPU_ns"] is None
             and saved_segments["all_four_observed_cycle_scopes_verified"] is False,
             "invalid_cycles_keep_NO_DATA")
        cycle_sum = None
    else:
        # The pinned reader consumes actual extracted bytes. Only its path
        # labels are mapped back to the unchanged historical command paths.
        actual_segments = timer.cycle_segments(evidence.directory,
            evidence.directory / "r17-control-evidence", context_boot, measurement["start_monotonic_ns"])
        for key, value in actual_segments["records"].items():
            if "path" in value:
                trial, mode = key.split("-", 1)
                value["path"] = arguments["candidate_output" if trial == "candidate" else "control_output"]
                value["path"] += "/r65-cycle-" + mode + ".json"
        need(actual_segments == saved_segments, "actual_saved_cycle_segments_rederived")
        cycle_sum = actual_segments["all_four_observed_cycles_CPU_ns"]
    expected_sum = (cycle_sum + post_cpu if cycle_sum is not None and consistent
                    and report["source_and_environment_unchanged"] else None)
    need(report["observed_cycles_plus_post_cycle_waited_CPU_ns"] == expected_sum,
         "selected_sequence_sum_not_per_mode_limit")
    return dict(status=report["status"], measurement_status=measurement["status"], boot=context_boot,
        finish_waited_CPU_ns=waited["total_cpu_ns"] if waited else None,
        launcher_SELF_CPU_ns=measurement["launcher_self_delta"]["total_cpu_ns"],
        post_cycle_waited_CPU_ns=post_cpu, post_cycle_elapsed_ns=measurement["elapsed_ns"],
        original_command_returncode=rc, original_shell_exit_code=measurement["propagated_shell_exit_code"],
        wait4_CHILDREN_consistent=consistent, same_scope_added_once=True,
        four_cycle_observed_CPU_sum_ns=cycle_sum, selected_observed_segment_sum_ns=expected_sum,
        selected_sum_is_per_mode_budget_value=False, full_pipeline_CPU_ns=None,
        record_sha256=evidence.checked[TIMER_REPORT]["sha256"], source_binding=binding,
        scope="Waited finish process tree plus separate launcher SELF; no whole-CI upper bound.")


def result_audit(evidence, main, native_source_root, context_boot):
    receipt = evidence.receipt
    if not evidence.present("r66-r17-result.json"):
        need(receipt["status"] == "R66_R17_R8_NOT_COMPLETED", "absent_result_scope")
        return dict(status="NO_DATA_NOT_COMPLETED", saved_result_status=receipt["status"],
            saved_candidate_oracle_completed=None, saved_control_oracle_completed=None,
            original_raw_oracle_reexecuted=False, full_adoption_gate_satisfied=False,
            reason="No completed R8 result document; early failure is not an invented CPU failure.")
    result = evidence.get("r66-r17-result.json")
    need(all(receipt[key] == value for key, value in result.items())
         and result["verification_head"] == CANDIDATE and result["boot"] == context_boot
         and result["runner"] == receipt["runner"] and result["main_blob"] == SOURCE_PINS[ENTRY]
         and result["source_pins"] == main.HELPER_PINS
         and result["fixed_execution_root"] == ROOT and result["fixed_execution_tree"] == TREE
         and result["observed_main"] == MAIN and result["observed_main_tree"] == MAIN_TREE
         and all(result[key] is False for key in AUTHORITY_FALSE)
         and result["performance_certified"] is False
         and result["independent_certification_started"] is False
         and result["diagnostic_completion_alone_authorizes_independent"] is False,
         "result_receipt_and_scope_binding")
    outcomes = evidence.get("r66-r17-r4-trial-outcomes.json")
    need(outcomes["verification_head"] == CANDIDATE and outcomes["boot"] == context_boot
         and outcomes["runner"] == receipt["runner"] and outcomes["main_blob"] == SOURCE_PINS[ENTRY]
         and outcomes["helper_source_blobs"] == main.HELPER_PINS
         and outcomes["fixed_execution_root"] == ROOT and outcomes["fixed_execution_tree"] == TREE
         and result["outcomes_sha256"] == evidence.checked["r66-r17-r4-trial-outcomes.json"]["sha256"],
         "attempt_outcome_binding")
    selected = result["local_candidate_selected"]
    need(type(selected) is bool and outcomes["candidate_skipped_for_no_change"] is (not selected)
         and outcomes["trial_order"] == result["measured_mode_order"]
             == (ORDER if selected else ["control-normal", "control-optimized"]), "NO_CHANGE_attempt_domain")
    cycles = {"candidate": {}, "control": {}}
    validator = main.helper(TRIAL)
    for trial, prefix in (("candidate", ""), ("control", "r17-control-evidence/")):
        expected_modes = MODES if trial == "control" or selected else ()
        need(set(outcomes["trials"][trial]) == set(expected_modes), "expected_trial_modes")
        for mode in expected_modes:
            name = "r66-r17-r4-cycle-" + trial + "-" + mode + ".json"
            attempt = evidence.get(name)
            need(attempt == outcomes["trials"][trial][mode]
                 and attempt["main_blob_before"] == attempt["main_blob_after"] == SOURCE_PINS[ENTRY]
                 and attempt["helper_blobs_before"] == attempt["helper_blobs_after"] == main.HELPER_PINS,
                 "unchanged_entry_source_through_cycle")
            cycle_name = prefix + "r65-cycle-" + mode + ".json"
            if attempt["cycle_present"]:
                cycle = evidence.get(cycle_name)
                need(attempt["cycle_sha256"] == evidence.checked[cycle_name]["sha256"], "attempt_actual_cycle_hash")
                summary = validator.inspect_cycle(cycle, mode, context_boot, attempt["exit_code"])
            else:
                need(not evidence.present(cycle_name) and attempt["cycle_sha256"] is None, "missing_cycle_NO_DATA")
                summary = dict(status="MISSING_CYCLE_RECORD", launch_exit_code=attempt["exit_code"],
                    original_native_oracle_completed=False, performance_comparison_certified=False)
            summary.update(cycle_sha256=attempt["cycle_sha256"], attempt_record_sha256=evidence.checked[name]["sha256"])
            cycles[trial][mode] = summary
    need(cycles == result["cycle_records"], "saved_cycles_rederived_by_original_R8_classifier")
    cost_output = main.helper(COST).OUTPUT
    need(type(cost_output) is str and PurePosixPath(cost_output).name == cost_output
         and not PurePosixPath(cost_output).is_absolute(), "pinned_cost_output_filename")
    cost = evidence.get(cost_output)
    need(result["cost_audit_sha256"] == evidence.checked[cost_output]["sha256"]
         and result["cost_observation_status"] == cost["status"]
         and cost["audit_source_blob"] == SOURCE_PINS[COST]
         and cost["original_native_oracle_completed"] is cost["full_original_native_oracle_completed"]
             is cost["performance_certified"] is False, "cost_record_is_separate_from_native_result")
    if cost["status"] == "PREFIX_COST_OBSERVATIONS_REDERIVED":
        need(cost["verification_head"] == CANDIDATE and cost["boot"] == context_boot
             and cost["runner"] == receipt["runner"] and cost["main_blob"] == SOURCE_PINS[ENTRY]
             and cost["helper_source_blobs"] == main.HELPER_PINS and cost["cycle_records"] == cycles
             and cost["prefix_only"] is True and cost["complete_lifetime_claimed"] is False,
             "saved_cost_prefix_scope")
    outcome_audit = evidence.get("r66-r17-r4-trial-outcome-audit.json")
    need(outcome_audit["trials"] == cycles and outcome_audit["original_native_oracle_called_here"] is False
         and result["outcome_audit_sha256"] == evidence.checked["r66-r17-r4-trial-outcome-audit.json"]["sha256"],
         "separate_cycle_and_oracle_records")
    full = {trial: set(rows) == set(MODES) and all(row["status"] == "FULL_CYCLE_RECORD" for row in rows.values())
            for trial, rows in cycles.items()}
    oracles = {}
    for trial, prefix, hash_key in (("candidate", "", "trial_audit_sha256"),
                                    ("control", "r17-control-evidence/", "control_audit_sha256")):
        completed = result[trial + "_original_native_oracle_completed"]
        need(type(completed) is bool, "oracle_completion_boolean")
        if not completed:
            oracles[trial] = dict(status="NO_COMPLETED_ORACLE_CLAIM", original_raw_oracle_reexecuted=False)
            continue
        name = prefix + "r66-r17-trial-audit.json"
        saved = evidence.get(name)
        need(full[trial] and saved["trial"] == trial and saved["boot"] == context_boot
             and saved["runner"] == receipt["runner"] and saved["original_native_oracle_completed"] is True
             and saved["fixed_execution_root"] == ROOT and saved["fixed_execution_tree"] == TREE
             and saved["source_pins"] == main.HELPER_PINS
             and result[hash_key] == evidence.checked[name]["sha256"], "completed_original_oracle_record")
        m = main.r15_at().r10_at()
        r = main.fixed(main.I_SOURCE, main.I_BLOB).audit(m, m.r9_at(), native_source_root,
                evidence.directory / prefix, context_boot, receipt["runner"])
        need(r == saved["raw_oracle"], "full_original_saved_raw_oracle_reexecuted:" + trial)
        cpu = {mode: cycles[trial][mode]["total_cpu_usec"] for mode in MODES}
        headroom = all(value <= HEADROOM for value in cpu.values())
        need(saved["whole_cycle_cpu_usec"] == cpu and saved["headroom_target_usec"] == HEADROOM
             and saved["headroom_observed"] is headroom, "whole_cycle_original_headroom")
        oracles[trial] = dict(status="SAVED_ORIGINAL_ORACLE_REDERIVED", original_raw_oracle_reexecuted=True,
            CPU_usec=cpu, headroom_observed=headroom, raw_oracle_sha256=sha(raw(r)),
            projection=r["oracle"]["raw"]["projection"],
            actual_IPC_rows=r["oracle"]["raw"]["raw_request_rows_audited"],
            offline_negative_refusals=r["oracle"]["raw"]["additional_negative_fixture_refusals"])
    comparisons = None
    need(result["full_original_native_oracle_completed"] is any(
         oracles[trial]["original_raw_oracle_reexecuted"] for trial in ("candidate", "control")),
         "full_original_oracle_flag_scope")
    if result["full_cycle_comparisons"] is not None:
        need(all(oracles[t]["original_raw_oracle_reexecuted"] for t in ("candidate", "control"))
             and oracles["candidate"]["projection"] == oracles["control"]["projection"],
             "complete_same_semantics_before_performance")
        comparisons = {mode: dict(control_cpu_usec=oracles["control"]["CPU_usec"][mode],
            candidate_cpu_usec=oracles["candidate"]["CPU_usec"][mode],
            retained_with_margin=oracles["candidate"]["CPU_usec"][mode] * 100
                <= oracles["control"]["CPU_usec"][mode] * 95) for mode in MODES}
        need(comparisons == result["full_cycle_comparisons"] and result["cross_trial_semantic_equality_certified"] is True,
             "actual_full_cycle_comparison")
    gain = comparisons is not None and all(row["retained_with_margin"] for row in comparisons.values())
    candidate_headroom = oracles["candidate"].get("headroom_observed", False)
    accepted = gain and candidate_headroom
    need(result["whole_cycle_improvement_observed"] is gain
         and result["headroom_observed"] is candidate_headroom
         and result["candidate_certified"] is result["full_adoption_gate_satisfied"] is accepted
         and result["headroom_target_usec"] == HEADROOM,
         "diagnostic_does_not_bypass_adoption_conditions")
    if result["status"] == "R66_R17_R8_CANDIDATE_DIAGNOSTIC_COMPLETE":
        need(oracles["candidate"]["original_raw_oracle_reexecuted"] and not accepted
             and result["diagnostic_completion_is_not_adoption"] is True,
             "candidate_diagnostic_scope")
    elif result["status"] == "R66_R17_R8_FIXED_ROOT_SANDBOX_PASS":
        need(accepted and result["diagnostic_completion_is_not_adoption"] is False, "fixed_root_adoption_gate")
    elif result["status"] == "R66_R17_R8_NO_CHANGE_DIAGNOSTIC_COMPLETE":
        need(not selected and oracles["control"]["original_raw_oracle_reexecuted"]
             and not oracles["candidate"]["original_raw_oracle_reexecuted"] and not accepted,
             "NO_CHANGE_control_only_scope")
    else:
        need(result["status"].startswith("R66_R17_R8_") and not accepted
             and result["obstructions"], "failed_result_remains_obstructed")
    return dict(status="SAVED_RESULT_SCOPE_REDERIVED", saved_result_status=result["status"],
        cycles=cycles, original_oracles=oracles, candidate_headroom_observed=candidate_headroom,
        full_cycle_comparisons=comparisons, full_adoption_gate_satisfied=accepted,
        fixed_root_local_candidate_certified=result["candidate_certified"],
        performance_certified=False, current_main_certified=False, independent_runner_certified=False,
        cost_prefix_record_path=cost_output, cost_prefix_record_sha256=result["cost_audit_sha256"],
        cost_prefix_status=cost["status"],
        cost_prefix_counter_validation_reexecuted_here=False,
        obstructions=result["obstructions"])


def audit(evidence_path, receipt_path, byte_audit_path, source_dir, native_source_root):
    before = dict(os.environ)
    evidence = Evidence(evidence_path, receipt_path, byte_audit_path)
    main, timer = load(source_dir, ENTRY), load(source_dir, TIMER)
    main.helper(TRIAL)._module(main)
    context_sources = {}
    if "boot" in evidence.receipt:
        context_sources["receipt.boot"] = evidence.receipt["boot"]
    for name, field in ((TIMER_REPORT, "boot"), ("r66-r17-r8-parent-audit.json", "current_boot"),
                        ("r66-r17-r4-trial-outcomes.json", "boot")):
        if evidence.present(name):
            context_sources[name + "." + field] = evidence.get(name)[field]
    need(len(set(context_sources.values())) <= 1, "saved_boot_contexts_agree")
    context_boot = next(iter(context_sources.values()), None)
    timer_result = timer_audit(evidence, timer, main, context_boot)
    result = result_audit(evidence, main, native_source_root, context_boot)
    if evidence.receipt["verification_step_outcome"] == "success":
        need(timer_result["status"] == "POST_CYCLE_WAITED_CPU_OBSERVED"
             and timer_result["original_command_returncode"] == 0
             and timer_result["wait4_CHILDREN_consistent"] is True
             and result["saved_result_status"] in {
                "R66_R17_R8_CANDIDATE_DIAGNOSTIC_COMPLETE", "R66_R17_R8_FIXED_ROOT_SANDBOX_PASS",
                "R66_R17_R8_NO_CHANGE_DIAGNOSTIC_COMPLETE"}, "successful_verify_step_has_both_original_and_timer_gates")
    need(dict(os.environ) == before, "audit_environment_unchanged")
    return dict(schema="r17-r8-saved-post-cycle-scope-audit-v1", status="PASS",
        candidate_commit=CANDIDATE, candidate_tree=CANDIDATE_TREE, run_id=RUN_ID,
        full_byte_audit_sha256=sha(evidence.byte_audit_bytes), receipt_sha256=sha(evidence.receipt_bytes),
        artifact_pins=evidence.byte_audit["pins"], source_pins=SOURCE_PINS,
        saved_boot=context_boot, saved_boot_sources=context_sources,
        receipt_absent_context_fields=[name for name in ("boot", "fixed_execution_tree", "verification_head")
                                       if name not in evidence.receipt],
        post_cycle=timer_result, Native_result=result, checked_documents=evidence.checked,
        scope="Pure saved-byte audit, joined to the full ZIP/Git/receipt byte audit; no live clock substitution.",
        Native_cycle_limits=LIMITS, headroom_target_usec=HEADROOM,
        post_cycle_CPU_added_to_per_mode_cap=False, observed_sequence_sum_is_per_mode_cap=False,
        missing_data_promoted_to_success=False, native_reexecution_performed=False,
        authority=False, execution_permission=False, performance_certified_by_this_audit=False,
        current_main_certified_by_this_audit=False, independent_runner_certified_by_this_audit=False,
        current_environment_unchanged=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--evidence", type=Path, required=True)
    parser.add_argument("--receipt", type=Path, required=True)
    parser.add_argument("--byte-audit", type=Path, required=True)
    parser.add_argument("--sources", type=Path, default=HERE.parent / "candidate" / D)
    parser.add_argument("--native-sources", type=Path, default=HERE.parent / "r8_audit_sources")
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    destination = args.output.resolve()
    need(not destination.exists(), "append_only_output")
    try:
        result = audit(args.evidence.resolve(), args.receipt.resolve(), args.byte_audit.resolve(),
                       args.sources.resolve(), args.native_sources.resolve())
    except Exception as error:
        result = dict(schema="r17-r8-saved-post-cycle-scope-audit-v1", status="FAIL",
            candidate_commit=CANDIDATE, run_id=RUN_ID, error_type=type(error).__name__, obstruction=str(error),
            native_reexecution_performed=False, authority=False, execution_permission=False,
            performance_certified_by_this_audit=False, current_main_certified_by_this_audit=False,
            independent_runner_certified_by_this_audit=False)
    result["auditor_sha256"] = sha(exact(HERE))
    result["auditor_git_blob"] = blob(exact(HERE))
    with destination.open("xb") as stream:
        stream.write(raw(result))
        stream.flush()
        os.fsync(stream.fileno())
    print(json.dumps({key: result[key] for key in ("status", "candidate_commit", "run_id")}))
    sys.exit(0 if result["status"] == "PASS" else 1)
