"""Source-fragment probe (not a complete repository run).
Pinned MCP revision: 20bff292bf132a629ebcb754409552e14dbb9aa6.
The original validate_act_state body and the constructor's precondition prefix
are transcribed verbatim from the two kernel files; type helpers and constants
are transcribed from their type module. The remaining constructor body and the
full v0.2 bridge are intentionally not imported or executed.
"""
from typing import Any, Mapping
import json, hashlib

STATE_VERSION = "kuuos_act_os_state_v0_1"
PHASES = ("bind", "select", "authorize", "project", "invoke", "verify", "commit")
ROUTES = frozenset({"PENDING", "EFFECT_RECORDED", "BLOCKED", "REPLAYED"})
NON_AUTHORITY_FLAGS = {
    "truth_authority_granted": False,
    "final_commitment_authority_granted": False,
    "memory_overwrite_authority_granted": False,
    "clinical_authority_granted": False,
    "legal_authority_granted": False,
    "institutional_authority_granted": False,
    "theorem_authority_granted": False,
    "unrestricted_tool_authority_granted": False,
    "unrestricted_shell_authority_granted": False,
    "unrestricted_network_authority_granted": False,
}
REQUIRED_BOUNDARY = {
    "plan_activation_is_not_execution_authority": True,
    "explicit_act_phase_receipt_required": True,
    "exact_act_candidate_step_required": True,
    "explicit_step_authorization_required": True,
    "valid_v017_host_license_required": True,
    "exact_v017_projection_required": True,
    "one_host_invocation_at_most": True,
    "one_job_per_invocation": True,
    "one_bounded_slice_per_invocation": True,
    "lower_host_receipt_is_canonical": True,
    "duplicate_invocation_idempotent": True,
    "observation_debt_preserved": True,
    "verification_debt_preserved": True,
    "lower_authority_preserved": True,
}

def canonical_json(value: Any) -> str:
    return json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def sha(value: Any) -> str:
    return hashlib.sha256(canonical_json(value).encode("utf-8")).hexdigest()


def without(value: Mapping[str, Any], field: str) -> dict[str, Any]:
    packet = dict(value)
    packet.pop(field, None)
    return packet


def digest_without(value: Mapping[str, Any], field: str) -> str:
    return sha(without(value, field))


def state_digest(value: Mapping[str, Any]) -> str:
    return digest_without(value, "act_state_digest")


def require_string(value: Any, name: str) -> str:
    if not isinstance(value, str) or not value.strip():
        raise ValueError(f"{name}_required")
    return value


def require_int(value: Any, name: str) -> int:
    if isinstance(value, bool) or not isinstance(value, int) or value < 0:
        raise ValueError(f"{name}_nonnegative_int_required")
    return value


# runtime/kuuos_act_os_kernel_v0_1.py lines 156–205 (original function body).
def validate_act_state(state: Mapping[str, Any]) -> list[str]:
    errors: list[str] = []
    try:
        if state.get("version") != STATE_VERSION:
            errors.append("act_state_version_invalid")
        for field in (
            "act_id",
            "lineage_id",
            "source_plan_id",
            "source_plan_state_digest",
            "source_committed_plan_digest",
            "source_plan_basis_digest",
            "plan_activation_receipt_digest",
            "source_wa_basis_digest",
            "mission_contract_digest",
        ):
            require_string(state.get(field), field)
        if state.get("current_phase") not in PHASES:
            errors.append("act_state_phase_invalid")
        if state.get("route") not in ROUTES:
            errors.append("act_state_route_invalid")
        for field in ("event_index", "act_version", "committed_records", "updated_at_ms"):
            require_int(state.get(field), field)
        if dict(state.get("non_authority", {})) != NON_AUTHORITY_FLAGS:
            errors.append("act_state_authority_escalation")
        if dict(state.get("boundary", {})) != REQUIRED_BOUNDARY:
            errors.append("act_state_boundary_invalid")
        if state.get("act_state_digest") != state_digest(state):
            errors.append("act_state_digest_invalid")
        processed = list(state.get("processed_event_digests", []))
        if len(processed) != len(set(processed)):
            errors.append("act_processed_event_duplicate")
        if len(list(state.get("event_history", []))) != int(state.get("event_index", -1)):
            errors.append("act_event_history_count_mismatch")
        if state.get("effect_recorded") is True:
            if state.get("route") != "EFFECT_RECORDED":
                errors.append("act_effect_route_mismatch")
            if state.get("observation_required") is not True:
                errors.append("act_observation_debt_missing")
            if state.get("verification_required") is not True:
                errors.append("act_verification_debt_missing")
        if state.get("automatic_truth_promotion") is not False:
            errors.append("act_truth_promotion_forbidden")
        if state.get("automatic_plan_completion") is not False:
            errors.append("act_plan_completion_forbidden")
        if state.get("automatic_rollback") is not False:
            errors.append("act_automatic_rollback_forbidden")
    except (TypeError, ValueError) as exc:
        errors.append(str(exc))
    return errors


# runtime/kuuos_observe_os_kernel_v0_1.py lines 164–182, prefix only.
def observe_constructor_prefix(
    *, observe_id: str, act_state: Mapping[str, Any], now_ms: int
) -> None:
    errors = validate_act_state(act_state)
    if errors:
        raise ValueError("invalid_source_act_state:" + ";".join(errors))
    if act_state.get("current_phase") != "commit":
        raise ValueError("source_act_not_committed")
    if act_state.get("route") != "EFFECT_RECORDED":
        raise ValueError("source_act_effect_not_recorded")
    if act_state.get("effect_recorded") is not True:
        raise ValueError("source_act_effect_flag_missing")
    if act_state.get("observation_required") is not True:
        raise ValueError("source_act_observation_debt_missing")
    if act_state.get("verification_required") is not True:
        raise ValueError("source_act_verification_debt_missing")
    receipt = act_state.get("host_receipt")
    if not isinstance(receipt, Mapping):
        raise ValueError("source_host_receipt_missing")


def witness():
    s = {k:'synthetic-'+k for k in ('act_id','lineage_id','source_plan_id',
         'source_plan_state_digest','source_committed_plan_digest','source_plan_basis_digest',
         'plan_activation_receipt_digest','source_wa_basis_digest','mission_contract_digest')}
    s.update(version=STATE_VERSION,current_phase='commit',route='EFFECT_RECORDED',
             event_index=6,act_version=6,committed_records=1,updated_at_ms=10,
             non_authority=dict(NON_AUTHORITY_FLAGS),boundary=dict(REQUIRED_BOUNDARY),
             processed_event_digests=[f'synthetic-event-{n}' for n in range(6)],
             event_history=[{'synthetic_event':n} for n in range(6)],effect_recorded=True,
             observation_required=True,verification_required=True,
             automatic_truth_promotion=False,automatic_plan_completion=False,automatic_rollback=False,
             host_receipt_digest='synthetic-receipt-digest',host_invocation_digest='synthetic-invocation',
             selected_step_id='synthetic-step',selected_step_digest='synthetic-step-digest',
             operation_id='synthetic-operation',expected_observation_digest='synthetic-expected',
             verification_criterion_digest='synthetic-criterion')
    s['act_state_digest']=state_digest(s)
    errors=validate_act_state(s)
    assert errors==[],errors
    try:
        observe_constructor_prefix(observe_id='synthetic-observe',act_state=s,now_ms=11)
    except ValueError as e:
        assert str(e)=='source_host_receipt_missing',str(e)
        result={'act_validator_errors':errors,'outer_digest_matches':s['act_state_digest']==state_digest(s),
                'host_receipt_present':'host_receipt' in s,'observe_constructor_prefix_error':str(e)}
    else:
        raise AssertionError('expected missing receipt')
    return result

if __name__=='__main__': print(json.dumps(witness(),indent=2))
