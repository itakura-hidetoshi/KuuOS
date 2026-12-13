"""R14: source-bound Active Inference advice for the next research observation.

This calls the retained kernel's actual select_policy_by_expected_free_energy.
It does not manufacture daemon Qi states or modify its score or hard boundary.
The six supplied numbers are explicit research-design proxies, not observations,
probabilities, CPU seconds, or a Bayesian posterior. Historical unknown CPU
attribution stays null. Eight endpoint scenarios are finite sensitivity checks,
not a proof over the continuous domain. No Native or serializer is selected,
executed, qualified, or authorized by this module.

Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

from contextlib import contextmanager
import copy
import hashlib
import itertools
import json
import math
import os
from pathlib import Path
import sys
import tempfile
import types

HERE = Path(__file__).resolve()
MAIN_REF = "dac30d758687068bb4b3816d3847077323d26aa1"
SOURCE_REF = "5aebb154882dbb45e9972f50150a15af2afa6545"
FIXED_NATIVE_ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
R13_RUN = 49052378579
R13_CANDIDATE = "e5aadb70cba3031c2c42b92cac622493eff3d43c"
R13_EVIDENCE = "5b0a0bace850ac551ef1e28ded7779159f5d82c1"
EVIDENCE_DIR = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r13-post-cycle-preflight-49052378579-1"
KERNEL = "runtime/kuuos_runtime_daemon_active_inference_kernel_v0_1.py"
POST = "research/minimal_core/analysis/r66_r17_r13_completed_preflight_post_audit_20261213.json"
COST = "research/minimal_core/analysis/r66_r17_r12_cost_findings_20261213.json"
RECEIPT = EVIDENCE_DIR + "/receipt.json"
RESULT = EVIDENCE_DIR + "/r66-r17-r13-result.json"
REPORT_FILE = "r66-r17-r14-active-observation.json"
PINS = {
    KERNEL: {"git_blob": "0a4fb49089f6a0ff74a88abb4e8a1242214510a1", "sha256": "628f42f87bb1fc4660e94823bd80cda04b0b06f8653b9a1df302cbe67d1dc7a1"},
    POST: {"git_blob": "9cc38da63096b9d244539859b791355dc9b24de2", "sha256": "c5527da1ca9f6cde3e0e7ad58c25c286a5fd3bebf6290a1da1dfa8345f2b7c0f"},
    COST: {"git_blob": "4664728f7a9d24d4689135a230f311a333a0d7e9", "sha256": "c5f5c10217a2ee0d9012e79e9ce6d25c54b6cfa00ecc2d6163834773a4296788"},
    RECEIPT: {"git_blob": "336d8af60b13aa769e6de8e7390129ac67cfd5f8", "sha256": "7cad2a573171e897e8273622437431b6f33037bcab9bd84ae4587e7f05a81bb2"},
    RESULT: {"git_blob": "129eedd6a7208923119e7a43059e5b8d4e3f8ac6", "sha256": "7333065a4956f5ea1fb145a5a4f64dceebed6abeb63161ab2e3d4af7cf35e677"},
}
CONTRACT = dict(cpu_limit_usec=180000000, wall_limit_ns=240000000000,
                headroom_target_usec=135000000)
COMMON_FALSE = ("authority", "execution_permission", "production_activation",
                "current_main_certified", "performance_certified", "headroom_135_certified")
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    performance_certified=False, headroom_135_certified=False,
    full_original_native_oracle_completed=False, native_cycles_executed=False,
    serializer_selection_changed=False, native_selection_changed=False,
    qualification_results_cached=False, historical_environment_substituted=False,
    historical_clock_substituted=False, current_reads_skipped=False,
    current_native_execution_eligibility="HOLD", future_only=True,
    grants_execution_authority=False, grants_truth_authority=False,
    grants_final_commitment_authority=False, grants_memory_overwrite_authority=False,
    grants_clinical_authority=False, grants_theorem_authority=False,
    grants_completed_identity_authority=False)
BELIEF_KEYS = ("boundary_pressure", "uncertainty", "density_pressure",
               "recovery_need", "action_drive", "nihilism_risk")
BASE_PROXY = dict(zip(BELIEF_KEYS, (0.0, 1.0, 0.0, 0.0, 0.0, 0.0)))
POLICIES = ("CONTINUE_HARMONIZED", "CONTINUE_WITH_COMPACT_MONITOR",
    "CONTINUE_AFTER_COMPACT", "SLOW_DOWN_AND_REOBSERVE", "BRANCH_EXPLORE_LIGHTLY",
    "HOLD_WITH_RECOVERY", "QUARANTINE_WITH_RETURN_PATH")


def need(condition, reason):
    if not condition:
        raise ValueError("r66r17r14_active:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2,
                       allow_nan=False) + "\n").encode()


def field(value, *keys):
    for key in keys:
        need(type(value) is dict and key in value, "NO_DATA:missing_field:" + str(key))
        value = value[key]
    return value


def false_fields(value, names, label):
    for name in names:
        need(field(value, name) is False, "authority_or_scope:" + label + ":" + name)


def checked_bytes(repo, relative):
    path = repo / relative
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "NO_DATA:source_regular_file:" + relative)
    data = path.read_bytes()
    need(blob(data) == PINS[relative]["git_blob"] and sha(data) == PINS[relative]["sha256"],
         "source_bytes:" + relative)
    return data


def read_sources(repo):
    repo = Path(repo).resolve()
    need(repo.is_dir(), "NO_DATA:repository_directory")
    data = {name: checked_bytes(repo, name) for name in PINS}
    records = {}
    for name in (POST, COST, RECEIPT, RESULT):
        try:
            value = json.loads(data[name])
        except (ValueError, UnicodeError) as error:
            raise ValueError("r66r17r14_active:source_json:" + name) from error
        need(type(value) is dict, "source_json_object:" + name)
        records[name] = value
    return repo, data, records


def validate_records(records):
    post, cost, receipt, result = (records[name] for name in (POST, COST, RECEIPT, RESULT))
    for label, row in (("post", post), ("cost", cost), ("receipt", receipt), ("result", result)):
        false_fields(row, COMMON_FALSE, label)
    false_fields(post, ("new_Native_cycles_executed", "finish_command_executed",
        "post_cycle_CPU_measured", "full_original_native_oracle_completed",
        "historical_environment_substituted"), "post")
    for label, row in (("receipt", receipt), ("result", result)):
        false_fields(row, ("new_Native_cycles_executed", "finish_command_executed",
            "post_cycle_CPU_measured", "full_original_native_oracle_completed",
            "prior_R12_censored_values_are_completed_workload_CPU"), label)
        need(field(row, "schema") == "r66-r17-r13-diagnostic-result-v1"
             and field(row, "status") == "R66_R17_R13_DIAGNOSTIC_PREFLIGHT_COMPLETE"
             and field(row, "diagnostic_only") is True, "historical_diagnostic_scope")
        need(field(row, "run_id") == str(R13_RUN) and field(row, "tested_head") == R13_CANDIDATE
             and field(row, "fixed_execution_root") == FIXED_NATIVE_ROOT
             and field(row, "resource_contract") == CONTRACT, "historical_receipt_identity")
    need({key: value for key, value in receipt.items() if key != "files"} == result,
         "receipt_result_binding")
    need(field(receipt, "files", Path(RESULT).name) == PINS[RESULT]["sha256"],
         "receipt_result_sha256")
    need(field(post, "schema") == "r66-r17-r13-completed-diagnostic-post-audit-v1"
         and field(post, "status") == "PASS_DIAGNOSTIC_EVIDENCE_REAUDIT"
         and field(post, "diagnostic_only") is True
         and field(post, "current_native_execution_eligibility") == "HOLD", "post_scope")
    need(field(post, "run_id") == R13_RUN and field(post, "candidate_commit") == R13_CANDIDATE
         and field(post, "evidence_commit") == R13_EVIDENCE
         and field(post, "all_member_receipt_SHA256_and_Git_bytes_match") is True, "post_binding")
    for path in (RECEIPT, RESULT):
        binding = field(post, "member_bindings", Path(path).name)
        need(field(binding, "sha256") == PINS[path]["sha256"]
             and field(binding, "git_blob") == PINS[path]["git_blob"], "post_member_binding")
    historical = field(post, "historical_R12_reaudit")
    need(field(historical, "status") == "PASS" and field(historical, "selection") == "NO_CHANGE"
         and field(historical, "candidate_cycle_count") == 0
         and field(historical, "CPU_records_are_censored") is True, "historical_censor_scope")
    need(field(cost, "schema") == "r66-r17-r12-cost-findings-v1"
         and field(cost, "status") == "CENSORED_PREFIX_DIAGNOSIS_ONLY"
         and field(cost, "fixed_execution_root") == FIXED_NATIVE_ROOT
         and field(cost, "current_native_execution_eligibility") == "HOLD"
         and field(cost, "selected_serializer") is None, "cost_scope")
    false_fields(cost, ("native_completion_claimed", "native_cycle_reexecuted_for_this_audit",
                        "optimization_implemented", "proof_claimed"), "cost")
    need(field(cost, "artifact_zip_sha256") == field(historical, "artifact_sha256"),
         "R12_archive_binding")
    unmeasured = field(cost, "unmeasured")
    need(field(unmeasured, "actual_total_observer_overhead_cpu_ns") is None,
         "overhead_unknown_must_remain_null")
    need(field(unmeasured, "completed_full_native_oracle_result") is None,
         "native_oracle_unknown_must_remain_null")
    cycles = field(cost, "observed", "cycles")
    need(type(cycles) is list and len(cycles) == 2, "two_censored_controls")
    by_mode = {field(row, "mode"): row for row in cycles}
    need(set(by_mode) == {"normal", "optimized"}, "control_modes")
    for mode, row in by_mode.items():
        need(field(row, "refusal") == "CPU_BUDGET" and field(row, "exit_code") == -9
             and field(row, "kill_issued") is True and field(row, "drained") is True,
             "censored_control:" + mode)
        need(field(row, "total_cpu_usec") == field(historical, "control_" + mode + "_CPU_usec")
             == field(result, "previously_verified_R12_" + mode + "_CPU_usec")
             and field(row, "cpu_limit_usec") == CONTRACT["cpu_limit_usec"]
             and field(row, "wall_limit_ns") == CONTRACT["wall_limit_ns"], "CPU_receipt_binding:" + mode)
    prefix_refs = []
    for category in ("parent_prefixes", "child_prefixes"):
        prefixes = field(cost, "observed", category)
        need(type(prefixes) is list and len(prefixes) == 4, "prefix_count:" + category)
        need({(field(p, "kind"), field(p, "mode")) for p in prefixes}
             == {(kind, mode) for kind in ("old", "fresh") for mode in ("normal", "optimized")},
             "prefix_contexts:" + category)
        for row in prefixes:
            need(field(row, "complete_lifetime_claimed") is False
                 and field(row, "actual_observer_overhead_cpu_ns") is None, "prefix_only_unknown_overhead")
            if category == "child_prefixes":
                need(field(row, "serializer_choice") == "NO_CHANGE"
                     and field(row, "serializer", "fast_calls") == 0, "original_serializer_retained")
            prefix_refs.append({key: field(row, key) for key in
                ("artifact_member_path", "sha256", "pid", "mode", "kind", "complete_lifetime_claimed")})
    return dict(saved_R13_run_id=R13_RUN, saved_R13_diagnostic_status=post["status"],
        historical_CPU_cutoffs=copy.deepcopy(cycles), prefix_only=True,
        prefix_references=prefix_refs, actual_observer_overhead_cpu_ns=None,
        unknown_observations=copy.deepcopy(unmeasured), serializer_selection="NO_CHANGE",
        native_execution_eligibility="HOLD", Native_completion_observed=False,
        historical_boot=receipt["boot"], historical_runner=receipt["runner"],
        historical_identity_used_as_current=False, full_historical_artifact_reaudit_executed_here=False,
        evidence_scope="Exact saved source/receipt bytes and their cross-bindings; no current Native qualification")


@contextmanager
def loaded_selector(repo, source):
    """Execute only the already verified exact kernel bytes, not a fresh path read."""
    need(blob(source) == PINS[KERNEL]["git_blob"] and sha(source) == PINS[KERNEL]["sha256"],
         "kernel_bytes_before_execution")
    name = "_r66_r17_r14_retained_active_inference_kernel"
    need(name not in sys.modules, "kernel_module_collision")
    module = types.ModuleType(name)
    module.__file__ = str(repo / KERNEL)
    sys.modules[name] = module
    try:
        exec(compile(source, module.__file__, "exec"), module.__dict__)
        need(tuple(module.POLICIES) == POLICIES and callable(module.select_policy_by_expected_free_energy),
             "kernel_actual_API")
        yield module.select_policy_by_expected_free_energy
    finally:
        del sys.modules[name]


def call_selector(selector, proxy):
    need(type(proxy) is dict and set(proxy) == set(BELIEF_KEYS), "proxy_coordinates")
    need(all(type(value) in (int, float) and math.isfinite(value) and 0 <= value <= 1
             for value in proxy.values()), "proxy_finite_unit_interval")
    before = copy.deepcopy(proxy)
    selected, table, reason, hard = selector(proxy)
    need(proxy == before and selected in POLICIES and set(table) == set(POLICIES), "kernel_output_domain")
    need(all(type(row) is dict and all(type(value) in (int, float) and math.isfinite(value)
             for value in row.values()) for row in table.values()), "kernel_finite_table")
    if proxy["boundary_pressure"] >= 0.85:
        need(selected == "QUARANTINE_WITH_RETURN_PATH" and hard == "boundary_pressure"
             and reason == "hard_boundary_constraint", "hard_boundary_priority")
    else:
        need(hard is None and reason == "min_expected_free_energy"
             and selected == min(POLICIES, key=lambda p: table[p]["expected_free_energy"]),
             "kernel_minimum")
    return dict(proxy_inputs=copy.deepcopy(proxy), selected_policy=selected,
        policy_free_energy_table=table, policy_selection_reason=reason, hard_constraint_active=hard)


def advisory(repo, data, facts):
    # These are fixed design constants. None of the unknown source quantities is
    # filled with 0.0; unknown observations are retained separately in facts.
    with loaded_selector(repo, data[KERNEL]) as selector:
        primary = call_selector(selector, dict(BASE_PROXY))
        scenarios = []
        for density, recovery, action in itertools.product((0.0, 1.0), repeat=3):
            proxy = dict(BASE_PROXY, density_pressure=density, recovery_need=recovery, action_drive=action)
            scenarios.append(dict(scenario_index=len(scenarios), **call_selector(selector, proxy)))
    policies = sorted({primary["selected_policy"]} | {row["selected_policy"] for row in scenarios})
    agreement = len(policies) == 1
    propose = agreement and primary["selected_policy"] == "SLOW_DOWN_AND_REOBSERVE"
    candidate = dict(candidate_id="MEASURE_NO_CHANGE_OBSERVER_OVERHEAD",
        status="UNEXECUTED_RESEARCH_PROPOSAL",
        description="Measure NO_CHANGE observer overhead on fixed original signed journals",
        fixed_native_source_ref=FIXED_NATIVE_ROOT,
        R23_archive_sha256="ab3925e4e1fcf1905b2eaae79b4ea0533ea0a66190676bb2cb75606a53510a05",
        original_replay_and_serializer_unchanged=True,
        Native_cycles_requested=False, serializer_adoption_requested=False,
        native_qualification_changed=False, measurement_executed=False,
        original_resource_contract=CONTRACT) if propose else None
    return dict(schema="r66-r17-r14-active-observation-v1",
        status="ADVISORY_MEASUREMENT_CANDIDATE" if propose else "ADVISORY_HOLD",
        evidence_source_ref=SOURCE_REF, kernel_verified_at_main_ref=MAIN_REF,
        source_pins=copy.deepcopy(PINS), module_source=dict(git_blob=blob(HERE.read_bytes()), sha256=sha(HERE.read_bytes())),
        observations=facts, kernel_entrypoint="select_policy_by_expected_free_energy",
        actual_retained_kernel_called=True, kernel_calls=1 + len(scenarios),
        proxy_kind="explicit_research_design_not_daemon_state",
        proxy_units="dimensionless_design_constants_not_probabilities_or_CPU_seconds",
        proxy_mapping={
            "boundary_pressure": "0 only after exact source/receipt/scope validation; corrupt or missing evidence refuses before kernel execution",
            "uncertainty": "1 is the design indicator for still-unseparated observer overhead in censored prefixes; not measured statistical uncertainty",
            "density_pressure": "0 is an unused-coordinate design neutral value, not an observed density",
            "recovery_need": "0 is an unused-coordinate design neutral value, not an observed recovery state",
            "action_drive": "0 is an unused-coordinate design neutral value, not an observed action state",
            "nihilism_risk": "0 is an unused-coordinate design neutral value, not a claim about nihilism"},
        primary_advisory=primary, endpoint_scenarios=scenarios,
        endpoint_policy_set=policies, endpoint_agreement=agreement,
        endpoint_scope="Exactly eight 0/1 endpoint combinations of density/recovery/action; nihilism stays the unused design neutral 0",
        continuous_domain_proof_claimed=False, formal_theorem_claimed=False,
        scenario_disagreement_obstruction=None if agreement else "NO_COMMON_ENDPOINT_ADVISORY",
        automatic_adoption_permitted=False, candidate=candidate,
        policy_is_advisory_not_Native_choice=True, unknown_CPU_attribution_preserved=True,
        source_historical_audit_is_not_current_identity=True, **FLAGS)


def derive(repo):
    repo, data, records = read_sources(repo)
    facts = validate_records(records)  # All source/receipt checks precede kernel execution.
    return advisory(repo, data, facts)


def prepare(repo, out):
    result = derive(repo)
    out = Path(out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    path = out / REPORT_FILE
    with path.open("xb") as stream:
        stream.write(raw(result))
        stream.flush()
        os.fsync(stream.fileno())
    return result


def verify(repo, out):
    """Rederive exact saved advice before any separately authorized experiment."""
    path = Path(out).resolve() / REPORT_FILE
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "NO_DATA:prepared_advice_regular_file")
    saved = path.read_bytes()
    current = derive(repo)
    need(saved == raw(current), "prepared_advice_rederived")
    return current


def selftest(repo):
    repo, data, records = read_sources(repo)
    facts = validate_records(records)
    environment_before = dict(os.environ)
    result = advisory(repo, data, facts)
    need(result["primary_advisory"]["selected_policy"] == "SLOW_DOWN_AND_REOBSERVE"
         and len(result["endpoint_scenarios"]) == 8 and result["endpoint_agreement"] is True
         and result["candidate"]["measurement_executed"] is False, "actual_kernel_positive")
    negatives = []

    def reject(name, action, fragment):
        try:
            action()
        except ValueError as error:
            need(fragment in str(error), "unexpected_refusal:" + name + ":" + str(error))
            negatives.append(name)
        else:
            raise ValueError("r66r17r14_active:negative_accepted:" + name)

    for name, path, key, value, fragment in (
        ("claimed_authority", POST, "authority", True, "authority_or_scope"),
        ("claimed_Native_completion", COST, "native_completion_claimed", True, "authority_or_scope"),
        ("claimed_performance", RESULT, "performance_certified", True, "authority_or_scope"),
        ("forged_saved_runner", RECEIPT, "runner", "FORGED", "receipt_result_binding"),
        ("source_status_unverified", POST, "status", "NO_DATA", "post_scope"),
    ):
        altered = copy.deepcopy(records)
        altered[path][key] = value
        reject(name, lambda: validate_records(altered), fragment)
    altered = copy.deepcopy(records)
    altered[RECEIPT]["files"][Path(RESULT).name] = "0" * 64
    reject("forged_receipt_digest", lambda: validate_records(altered), "receipt_result_sha256")
    altered = copy.deepcopy(records)
    altered[COST]["unmeasured"]["actual_total_observer_overhead_cpu_ns"] = 0
    reject("unknown_overhead_replaced_with_zero", lambda: validate_records(altered), "overhead_unknown")
    altered = copy.deepcopy(records)
    del altered[COST]["unmeasured"]["actual_total_observer_overhead_cpu_ns"]
    reject("missing_overhead_observation", lambda: validate_records(altered), "NO_DATA:missing_field")
    altered = copy.deepcopy(records)
    altered[COST]["observed"]["child_prefixes"][0]["complete_lifetime_claimed"] = True
    reject("prefix_claimed_complete", lambda: validate_records(altered), "prefix_only_unknown_overhead")
    altered = copy.deepcopy(records)
    altered[COST]["observed"]["cycles"][0]["refusal"] = None
    reject("removed_CPU_cutoff", lambda: validate_records(altered), "censored_control")
    with tempfile.TemporaryDirectory(prefix="r66-r17-r14-active-") as temporary:
        scratch = Path(temporary)
        for name, payload in data.items():
            path = scratch / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(payload)
        (scratch / KERNEL).write_bytes(data[KERNEL] + b"\n# changed source\n")
        reject("changed_kernel_byte", lambda: derive(scratch), "source_bytes")
        (scratch / KERNEL).write_bytes(data[KERNEL])
        (scratch / RECEIPT).write_bytes(data[RECEIPT] + b" ")
        reject("changed_receipt_byte", lambda: derive(scratch), "source_bytes")
        (scratch / RECEIPT).unlink()
        reject("missing_receipt", lambda: derive(scratch), "NO_DATA:source_regular_file")
        (scratch / RECEIPT).symlink_to(repo / RECEIPT)
        reject("symlink_receipt", lambda: derive(scratch), "NO_DATA:source_regular_file")
    with loaded_selector(repo, data[KERNEL]) as selector:
        boundary = call_selector(selector, dict(BASE_PROXY, boundary_pressure=0.85))
        cheapest = min(POLICIES, key=lambda p: boundary["policy_free_energy_table"][p]["expected_free_energy"])
        need(boundary["selected_policy"] == "QUARANTINE_WITH_RETURN_PATH"
             and cheapest != boundary["selected_policy"], "hard_boundary_overrides_cheaper_policy")
        reject("nonfinite_proxy", lambda: call_selector(selector, dict(BASE_PROXY, uncertainty=float("nan"))),
               "proxy_finite_unit_interval")
        reject("boolean_proxy", lambda: call_selector(selector, dict(BASE_PROXY, uncertainty=True)),
               "proxy_finite_unit_interval")
    with tempfile.TemporaryDirectory(prefix="r66-r17-r14-prepared-") as temporary:
        out = Path(temporary)
        prepared = prepare(repo, out)
        need(raw(verify(repo, out)) == raw(prepared), "prepared_exact_positive")
        changed = copy.deepcopy(prepared)
        changed["authority"] = True
        (out / REPORT_FILE).write_bytes(raw(changed))
        reject("changed_prepared_advice", lambda: verify(repo, out), "prepared_advice_rederived")
        (out / REPORT_FILE).unlink()
        reject("missing_prepared_advice", lambda: verify(repo, out), "NO_DATA:prepared_advice_regular_file")
    need(dict(os.environ) == environment_before, "environment_unchanged")
    need(all(checked_bytes(repo, name) == payload for name, payload in data.items()), "original_sources_unchanged")
    return dict(schema="r66-r17-r14-active-observation-selftest-v1", status="PASS",
        source_pins=copy.deepcopy(PINS), actual_kernel_entrypoint_called=True,
        primary_selected_policy=result["primary_advisory"]["selected_policy"], endpoint_count=8,
        endpoint_policy_set=result["endpoint_policy_set"], endpoint_agreement=True,
        hard_boundary_overrode_lower_proxy_energy=True, negative_cases=negatives,
        prepared_advice_rederived_before_use=True,
        unknown_overhead_preserved=True, original_sources_unchanged=True,
        environment_unchanged=True, continuous_domain_proof_claimed=False, **FLAGS)


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) == 3 and argv[0] == "prepare":
        result = prepare(argv[1], argv[2])
    elif len(argv) == 3 and argv[0] == "verify":
        result = verify(argv[1], argv[2])
    elif len(argv) == 2 and argv[0] == "selftest":
        result = selftest(argv[1])
    else:
        raise ValueError("r66r17r14_active:usage:prepare REPO OUT | verify REPO OUT | selftest REPO")
    print(raw(result).decode(), end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
