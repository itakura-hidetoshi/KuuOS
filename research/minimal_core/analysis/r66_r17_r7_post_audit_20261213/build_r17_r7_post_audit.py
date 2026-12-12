"""Append-only post-audit construction from R7 saved, byte-audited evidence."""
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

BASE = Path(__file__).resolve().parent
EVIDENCE = BASE / "r17-r7-result"
DEST = BASE / "candidate/research/minimal_core/analysis"
DATE = "20261213"
REPO = "https://github.com/itakura-hidetoshi/KuuOS"
CANDIDATE = "4a23e6c96bf8f21b2b25533032a7eb1d185839b0"
SAVED = "1e40a98406db0f775e34c2e0cb3cd6df111600c2"
PREFIX = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r7-main-bound-cost-observation-49004925079-1"


def read(path):
    return json.loads(path.read_bytes())


def binding(path):
    data = path.read_bytes()
    return dict(path=str(path.relative_to(BASE)), bytes=len(data),
                sha256=hashlib.sha256(data).hexdigest(),
                git_blob=hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest())


def put(path, data):
    with path.open("xb") as stream:
        stream.write(data)


def compact_json(path, data):
    put(path, (json.dumps(data, ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode())


def main():
    audit = read(BASE / "r17_r7_artifact_byte_audit.json")
    scope = read(BASE / "r17_r7_diagnostic_scope_crosscheck.json")
    receipt = read(BASE / "r17_r7_receipt.json")
    result = read(EVIDENCE / "r66-r17-result.json")
    cost = read(EVIDENCE / "r66-r17-r6-cost-audit.json")
    native = read(EVIDENCE / "r66-r17-trial-audit.json")
    child_plan = read(EVIDENCE / "r66-r17-child-live-plan.json")
    parse_plan = read(EVIDENCE / "r66-r17-r5-parse-choice-admission.json")
    if not (audit["status"] == "PASS" and audit["CRC"] == "PASS"
            and audit["sha256_matches"] == audit["git_blob_matches"]
            == audit["extracted_byte_matches"] == audit["artifact_files"] == 1576
            and audit["git_files_including_receipt"] == 1577
            and audit["pins"]["evidence_commit"] == SAVED
            and audit["CI_conclusion"] == "success"
            and receipt["status"] == result["status"] == "R66_R17_R7_CANDIDATE_DIAGNOSTIC_COMPLETE"
            and result["candidate_cpu_usec"] == dict(normal=171225084, optimized=175632088)
            and result["control_observed_cpu_usec"] == dict(normal=176373822, optimized=180035184)
            and result["candidate_original_native_oracle_completed"] is True
            and native["original_native_oracle_completed"] is True
            and result["full_adoption_gate_satisfied"] is False
            and result["performance_certified"] is False
            and result["full_cycle_comparisons"] is None
            and result["control_censored_modes"] == ["optimized"]
            and cost["status"] == "PREFIX_COST_OBSERVATIONS_REDERIVED"
            and cost["pairs"] == 8):
        raise ValueError("R7 exact audited scope mismatch")

    rows = []
    for trial in ("control", "candidate"):
        for mode in ("normal", "optimized"):
            c = result["cycle_records"][trial][mode]
            rows.append(dict(trial=trial, mode=mode, cpu_usec=c["total_cpu_usec"],
                             elapsed_ns=c["elapsed_ns"], status=c["status"],
                             cpu_limit_usec=c["cpu_limit_usec"], wall_limit_ns=c["wall_limit_ns"],
                             inner_exit_code=c["inner_exit_code"], refusal=c["refusal"],
                             completed_workload_cpu=c["completed_workload_cpu"],
                             censored_workload_cpu=c["censored_workload_cpu"],
                             candidate_original_oracle_complete=(trial == "candidate"),
                             control_full_two_mode_oracle_complete=False,
                             native_qualification_certified=False,
                             performance_comparison_certified=False))

    cost_rows = {}
    for key, p in cost["parent_child_pairs"].items():
        w = p["wrapper_cost_latest"]
        n = p["native_cost_latest"]
        a = p["archive_latest"]
        cost_rows[key] = dict(
            trial=p["trial"], mode=p["mode"], kind=p["kind"],
            parent_pid=p["parent_context"]["pid"], child_pid=p["child_identity"]["pid"],
            parent_process_cpu_prefix_ns=p["parent_process_cpu_ns"]["last"],
            child_process_cpu_prefix_ns=p["child_process_cpu_ns"]["last"],
            parent_terminal_observed=p["parent_terminal_observed"],
            child_terminal_observed=p["child_terminal_observed"],
            wrapper_metrics=w["metrics"],
            wrapper_shared_cache_stats=w["original_shared_stats"],
            wrapper_site_costs=w["sites"],
            wrapper_shared_cap_bytes=w["shared_cap_bytes"],
            wrapper_shared_entry_limit=w["shared_entry_limit"],
            native_boundaries={name: target["counters"] for name, target in n["targets"].items()},
            native_clock=n["cpu_clock"], native_self_definition=n["self_cpu_definition"],
            archive=a, budget=p["budget"],
            prefix_only=True, complete_lifetime_claimed=False,
            nested_or_cross_process_cpu_added=False,
            unmeasured_parser_or_copy_cost="NO_DATA",
            measured_costs_are_optimization_savings=False)

    raw = native["raw_oracle"]["oracle"]
    report = dict(
        schema="r66-r17-r7-native-cost-post-audit-v1",
        written_at_UTC=datetime.now(timezone.utc).isoformat(), user_facing_date_JST="2026-12-13",
        status="SANDBOX_GREEN_DIAGNOSTIC_ONLY_BYTES_AUDITED",
        repository="itakura-hidetoshi/KuuOS", research_branch="research/minimal-core-v9-r17-native-cycle-20261208",
        pins=audit["pins"], source_root=receipt["fixed_execution_root"],
        source_tree=receipt["fixed_execution_tree"], observed_main=receipt["observed_main_at_publication"],
        observed_main_tree=receipt["observed_main_tree"], fixed_root_differs_from_main=True,
        run_id=49004925079, job_id=150730138636, runner=receipt["runner"], boot=receipt["boot"],
        run_last_updated_UTC="2026-12-12T17:56:58Z", run_last_updated_JST="2026-12-13T02:56:58+09:00",
        evidence_commit=SAVED, evidence_commit_is_not_formal_integration=True,
        byte_audit={k: v for k, v in audit.items() if k not in ("members", "pins")},
        scope_crosscheck_file=binding(BASE / "r17_r7_diagnostic_scope_crosscheck.json"),
        byte_audit_file=binding(BASE / "r17_r7_artifact_byte_audit.json"),
        source_record_files=[binding(EVIDENCE / p) for p in (
            "r66-r17-result.json", "r66-r17-r6-cost-audit.json", "r66-r17-trial-audit.json",
            "r66-r17-child-live-plan.json", "r66-r17-r5-parse-choice-admission.json")],
        cycles=rows,
        measurement_boundary=dict(
            measured="R65 outer whole-cycle CPU envelope, including in-cycle workers, observers, checkpoints and outer monitor",
            post_cycle_cost_prefix_and_original_oracle_audit_is_in_cycle_cpu=False,
            post_cycle_audit_CPU_ns=None,
            post_cycle_audit_CPU_status="NO_DATA_NOT_TIMED_SEPARATELY",
            training_heldout_boundary_scripts_and_publication_in_cycle_cpu=False,
            R16_R2_external_observer_launcher_upper_bound_is_identical_measurement=False,
            CI_step_wall_time_is_CPU=False),
        candidate_headroom=dict(target_usec=135000000,
            still_required_reduction_usec={k: v - 135000000 for k, v in result["candidate_cpu_usec"].items()},
            remaining_to_180_limit_usec={k: 180000000 - v for k, v in result["candidate_cpu_usec"].items()}),
        original_native=dict(candidate_two_mode_oracle_completed=True,
            oracle_scope=result["oracle_scope"], raw_request_rows_audited=raw["raw"]["raw_request_rows_audited"],
            additional_negative_fixture_refusals=raw["raw"]["additional_negative_fixture_refusals"],
            raw_projection=raw["raw"]["projection"], faults=raw["faults"],
            original_resource_limits_retained=True, current_reads_retained=True),
        self_organization=dict(canonical_evaluator="runtime/kuuos_self_organization_cycle_v0_78.py",
            canonical_evaluator_blob="143209ae860586c251a05681093d23886ae9a005",
            current_runner_train_freeze_and_heldout=True, selected=child_plan["selected"],
            selected_config=child_plan["selected_config"], finite_candidates=child_plan["configuration_matrix"],
            no_change_permitted=child_plan["no_change_permitted"], input_disjoint=child_plan["input_disjoint"],
            train_keys=child_plan["train_keys"], heldout_keys=child_plan["heldout_keys"],
            heldout_comparisons=child_plan["comparisons"], workload=child_plan["workload"],
            budget=child_plan["budget"], resource_contract=child_plan["resource_contract"],
            parse_selected=parse_plan["selected"], parse_enabled=parse_plan["parse_enabled_for_future_trial"],
            selection_is_not_adoption=True, active_now=False, future_only=True),
        cost_observations=dict(parent_child_pairs=cost["pairs"], parent_records=cost["parent_records"],
            child_records=cost["child_records"], pairs=cost_rows,
            exact_input_repetition_for_new_seal_candidate="NO_DATA",
            replay_rows_inner_pure_seal_cpu="NO_DATA",
            whole_wrapper_outside_shared_attribution="NO_DATA",
            bare_and_qualified_codec_contexts_kept_distinct=True),
        obstructions=result["obstructions"],
        prior_failures_retained=dict(R17_R6="Main lease changed before the first real cycle; no cycle CPU observed.",
            R17_R5="All four observed cycles reached CPU_BUDGET; censored values are not completed-workload comparisons."),
        next_research=dict(status="DESIGN_ONLY_NOT_IMPLEMENTED_OR_CERTIFIED",
            native_priority="Observe the pure serialization calls inside replay_rows, without caching replay_rows or authentication results.",
            native_missing_conditions=["Exact real input sequence and typed-byte duplicates", "Nested pure-function CPU and guard/key overhead", "Shared Wrapper/child budget evaluation", "Both-mode unused-input reobservation", "Completed original whole-cycle comparisons and headroom"],
            wrapper_priority="Reevaluate finite joint byte/entry allocations using canonical self-organization; observe parser/copy costs before attributing the large unmeasured remainder.",
            retain_no_change=True, retain_current_reads_authentication_sqlite_locks_gate_and_real_effects=True,
            same_180_cpu_240_wall_limit=True, target_135_cpu=True,
            sandbox_required_before_independent=True),
        independent_certification_started=False, independent_runner_certified=False,
        full_adoption_gate_satisfied=False, performance_certified=False,
        current_main_certified=False, native_qualification_certified=False,
        authority=False, execution_permission=False, production_activation=False,
        protected_PR_1558=dict(state="open", draft=True, changed_by_this_work=False),
        benchmark_or_native_reexecution_performed_by_this_post_audit=False)
    DEST.mkdir(parents=True, exist_ok=True)
    target = DEST / ("r66_r17_r7_native_cost_post_audit_" + DATE + ".json")
    compact_json(target, report)
    print(json.dumps(binding(target), ensure_ascii=False))


if __name__ == "__main__":
    main()
