"""R4 bounded, read-only ObserveOS trace reconstruction.

Never executes ActOS/host, never issues a production receipt. The source and
trace are synthetic or independently supplied; semantic authenticity is not
established by reconstruction. Existing R3 files are used without modification.
"""
from __future__ import annotations
import ast
import sys
from dataclasses import dataclass
from hashlib import sha1, sha256
from pathlib import Path

ROOT = Path(__file__).resolve().parent
R3 = ROOT.parent / 'r3'
sys.path.insert(0, str(R3))
from typed_handoff_adapter import (  # noqa: E402
    Backend, InitRequest, audit_initial, seal, unpack, nat, nonempty, need,
    Missing, Conflict, PASS, BLOCKED, NO_DATA, PIN,
)
from source_fragment_backend import load_observe  # noqa: E402

OBSERVE_BLOB = '670b205f975149cacc3d6a82c3f27edcded8c4ca'
MODE = 'exact_observe_full_kernel_with_r3_dependency_shims'
OBLIGATIONS = (
    'authentic_source_and_event_issuer', 'authentic_host_and_raw_evidence',
    'trusted_request_and_scope_binding', 'original_v02_handoff_not_executed',
    'independent_original_checkout_replay', 'refinement_not_proved',
)


def load_full_observe():
    data = (ROOT / 'kuuos_observe_os_kernel_v0_1.py.source').read_bytes()
    if sha1(f'blob {len(data)}\0'.encode() + data).hexdigest() != OBSERVE_BLOB:
        raise RuntimeError('observe_kernel_blob_mismatch')
    env = load_observe()  # verifies original Observe types and original R3 fragment
    tree = ast.parse(data, filename=OBSERVE_BLOB)
    # Exact fixed source. All runtime imports have already been provided by R3's
    # verified Observe type module and disclosed shims. No module is patched on disk.
    imports = [n for n in tree.body if isinstance(n, ast.ImportFrom)
               and n.module and n.module.startswith('runtime.')]
    expected = {
        'runtime.kuuos_belief_os_types_v0_1',
        'runtime.kuuos_cooperative_host_adapter_types_v0_17',
        'runtime.kuuos_act_os_kernel_v0_1',
        'runtime.kuuos_observe_os_types_v0_1',
    }
    if len(imports) != 4 or {n.module for n in imports} != expected:
        raise RuntimeError('unexpected_observe_imports')
    for n in imports:
        for a in n.names:
            if (a.asname or a.name) not in env:
                raise RuntimeError('missing_observe_dependency:' + (a.asname or a.name))
    tree.body = [n for n in tree.body if n not in imports]
    exec(compile(tree, OBSERVE_BLOB, 'exec'), env)
    return env


def digest(raw):
    return sha256(raw).hexdigest() if type(raw) is bytes else None


@dataclass(frozen=True)
class TraceRequest:
    initial: InitRequest
    events: tuple[bytes | None, ...] | None
    results: tuple[bytes | None, ...] | None
    final: bytes | None


@dataclass(frozen=True)
class TraceAudit:
    status: str
    issues: tuple[str, ...]
    checked_steps: int
    total_steps: int | None
    checked: tuple[str, ...]
    request_sha256: str | None
    last_reconstructed_sha256: str | None
    mode: str = MODE
    source_commit: str = PIN
    kernel_blob: str = OBSERVE_BLOB
    admission_status: str = NO_DATA
    authority_granted: bool = False
    obligations: tuple[str, ...] = OBLIGATIONS


def trace_fingerprint(q):
    def hashes(xs):
        return [digest(x) for x in xs] if type(xs) is tuple else None
    i = q.initial
    return sha256(seal([i.source_os, i.target_os, digest(i.source), digest(i.target),
                        digest(i.arguments), digest(i.activation), hashes(q.events),
                        hashes(q.results), digest(q.final)])).hexdigest()


def audit_observe_trace(q: TraceRequest) -> TraceAudit:
    """Only the committed Observe trace, not a universal transition authority.

    Reject replayed or rejected events as members of the accepted path. Such
    attempts can be retained separately, but do not advance the accepted path.
    Missing event/result material produces NO_DATA. The checked prefix is
    reported; no certification is asserted for the unexecuted suffix.
    """
    checks = []; issues = []; checked = 0; total = None; last = None; fp = None
    def out(status):
        return TraceAudit(status, tuple(issues), checked, total, tuple(checks), fp, last)
    try:
        if (q.initial.source_os, q.initial.target_os) != ('ActOS', 'ObserveOS'):
            raise Missing('unsupported_trace_edge')
        if q.events is not None and type(q.events) is not tuple:
            raise Conflict('events_not_immutable_tuple')
        if q.results is not None and type(q.results) is not tuple:
            raise Conflict('results_not_immutable_tuple')
        fp = trace_fingerprint(q)
        e = load_full_observe()
        backend = Backend({'ActOS': e['validate_act_state'], 'ObserveOS': e['validate_observe_state']},
                          {'ObserveOS': e['build_initial_observe_state']}, MODE)
        first = audit_initial(q.initial, backend)
        if first.status != PASS:
            issues.extend(first.issues)
            return out(first.status)
        checks.append('R3_exact_initial_image')
        state = unpack(q.initial.target, 'initial_target')
        last = digest(seal(state))
        final = unpack(q.final, 'claimed_final')
        total = nat(final, 'event_index')
        if need(final, 'current_phase') != 'commit':
            raise Missing('claimed_final_not_committed')
        for field in ('observe_id', 'lineage_id', 'mission_contract_digest'):
            if need(final, field) != need(state, field):
                raise Conflict('final_identity_mismatch:' + field)
        # A commit of this fixed kernel has exactly the original six phase steps.
        if total != len(e['PHASES']) - 1:
            raise Conflict('final_event_count_not_canonical')
        final_errors = e['validate_observe_state'](final)
        if seal(final) != q.final or final_errors:
            raise Conflict('final_validator_failed:' + repr(final_errors))
        checks.append('final_validator')
        if q.events is None:
            raise Missing('original_event_packets_missing')
        if q.results is not None and len(q.results) > total:
            raise Conflict('extra_result_packets')
        if len(q.events) > total:
            raise Conflict('extra_event_packets')
        missing_results = []
        for idx, raw in enumerate(q.events):
            event = unpack(raw, f'event_{idx+1}')
            # Event payload bytes are needed; digest-only history is insufficient.
            payload = need(event, 'payload')
            if type(payload) is not dict:
                raise Conflict('event_payload_not_object')
            ts = nat(event, 'created_at_ms')
            if ts < nat(state, 'updated_at_ms'):
                raise Conflict('event_time_regression')
            if nat(event, 'event_index') != nat(state, 'event_index') + 1:
                raise Conflict('event_index_not_next')
            target_phase = nonempty(event, 'target_phase')
            if target_phase != e['next_phase'](state['current_phase']):
                raise Conflict('event_phase_not_next')
            if nonempty(event, 'expected_observe_state_digest') != state['observe_state_digest']:
                raise Conflict('event_predecessor_mismatch')
            before = seal(state)
            rebuilt = e['build_observe_event'](state=state, target_phase=target_phase,
                        artifact_digest=nonempty(event, 'artifact_digest'), payload=payload, now_ms=ts)
            if seal(state) != before or seal(event) != raw:
                raise Conflict('event_builder_mutated_input')
            if seal(rebuilt) != raw:
                raise Conflict('event_not_constructor_image')
            result = e['apply_observe_event'](state, event)
            if seal(state) != before or seal(event) != raw:
                raise Conflict('transition_mutated_input')
            if result['status'] != 'APPLIED':
                raise Conflict('original_transition_' + result['status'] + ':' + repr(result['errors']))
            after = result['state']
            if result['errors'] or e['validate_observe_state'](after):
                raise Conflict('invalid_original_transition_result')
            if (result['observe_apply_result_digest'] != e['apply_result_digest'](result)
                    or result['predecessor_observe_state_digest'] != state['observe_state_digest']
                    or result['result_observe_state_digest'] != after['observe_state_digest']
                    or after['predecessor_observe_state_digest'] != state['observe_state_digest']
                    or after['observe_state_digest'] != e['state_digest'](after)):
                raise Conflict('transition_digest_mismatch')
            if (after['event_history'][:-1] != state['event_history']
                    or len(after['event_history']) != len(state['event_history']) + 1
                    or after['processed_event_digests'] != state['processed_event_digests'] + [event['observe_event_digest']]
                    or after['event_history'][-1]['observe_event_digest'] != event['observe_event_digest']
                    or after['event_index'] != event['event_index']
                    or after['current_phase'] != target_phase
                    or after['updated_at_ms'] != ts):
                raise Conflict('transition_history_mismatch')
            for field in ('lineage_id','mission_contract_digest','source_act_state_digest',
                          'host_receipt_digest','host_invocation_digest','verification_criterion_digest'):
                if after[field] != state[field]:
                    raise Conflict('transition_source_binding_changed:' + field)
            if after['verification_required'] is not True:
                raise Conflict('verification_debt_lost')
            if q.results is None or idx >= len(q.results) or q.results[idx] is None:
                missing_results.append(idx+1)
            else:
                supplied = q.results[idx]
                unpack(supplied, f'result_{idx+1}')
                if seal(result) != supplied:
                    raise Conflict('result_not_transition_image:' + str(idx+1))
            state = after; checked += 1; last = digest(seal(state))
            checks.append('event_and_transition:' + str(idx+1))
            if (final['event_history'][:checked] != state['event_history']
                    or final['processed_event_digests'][:checked] != state['processed_event_digests']):
                raise Conflict('claimed_final_history_prefix_mismatch:' + str(checked))
        if checked != total:
            issues.append('original_event_packets_incomplete')
        if missing_results:
            issues.append('original_result_packets_missing:' + ','.join(map(str,missing_results)))
        if checked == total:
            if seal(state) != q.final:
                raise Conflict('final_not_trace_image')
            checks.append('full_final_state_image')
        return out(NO_DATA if issues else PASS)
    except Missing as exc:
        issues.append(str(exc)); return out(NO_DATA)
    except (Conflict, ValueError, TypeError, KeyError, UnicodeError, RecursionError) as exc:
        issues.append(str(exc)); return out(BLOCKED)
    except (ImportError, OSError, AttributeError, RuntimeError) as exc:
        issues.append('backend_unavailable_or_unverified:' + str(exc)); return out(NO_DATA)
