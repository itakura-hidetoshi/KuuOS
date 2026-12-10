"""R21 R17 research-only learned strict recovery gate.
Use the historical adapter's existing flock and ledger fold. No activation,
host authority, mutation of historical runtime, or production repair.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from copy import deepcopy
from hashlib import sha256
from pathlib import Path
import json

from runtime.kuuos_belief_os_types_v0_1 import canonical_json
from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (
    NextCycleAdapterStore, NextCycleAdapterStoreError, validate_adapter_store_state)
from runtime.kuuos_plan_os_next_cycle_types_v0_3 import adapter_store_state_digest
from runtime.kuuos_minimal_core_reassembly_v9_r21_r14 import (
    unique_eligible, organize_candidates)

MODES = ('native', 'digest', 'semantic', 'strict')
CHECKS = ['canonical_snapshot_bytes_equal_reconstructed_state',
          'snapshot_digest_recomputed']
SCHEMA = 'r21-r17-learned-strict-recovery-v1'


class RecoveryHold(NextCycleAdapterStoreError):
    pass


def need(condition, reason):
    if not condition:
        raise RecoveryHold(reason)


def h(b):
    return sha256(b).hexdigest()


def raw(value):
    return (canonical_json(value) + '\n').encode('utf-8')


def bind_learning(data, audit):
    """Bind the four restored roots to the fixed independent R16 audit.
    The audit is an input from a separately pinned receipt, not a new receipt.
    This function is not an authority or signature verification service.
    """
    need(set(data) == {'observation', 'verification', 'belief', 'learning'},
         'r17_learning_root_domain')
    pins = {k:h(v) for k,v in data.items()}
    need(pins == audit['roots'], 'r17_learning_root_mismatch')
    obs, ver, belief, learning = (json.loads(data[k]) for k in
                                 ('observation','verification','belief','learning'))
    need(obs['schema'] == 'r16-readonly-native-observation-v1' and
         obs['mode'] == audit['mode'] and obs['cycle_index'] == 2 and
         obs['act_constructor_obstruction'] == 'source_plan_not_effect_candidate' and
         all(obs[k] is False for k in ('authority','execution_permission','host_invoked','new_mission_event')),
         'r17_observation_scope')
    need(ver['schema'] == 'r16-readonly-verification-v1' and
         ver['observation_pin'] == pins['observation'] and
         ver['native_snapshot_byte_check_insufficient'] is True and
         ver['effect_route_obstruction_retained'] is True and
         all(ver[k] is False for k in ('authority','execution_permission','native_effect_verify_receipt')),
         'r17_verification_scope')
    need(learning['schema'] == 'r16-future-only-readonly-learning-v1' and
         learning['source_observation_pin'] == pins['observation'] and
         learning['source_verification_pin'] == pins['verification'] and
         learning['source_belief_pin'] == pins['belief'] and
         learning['active_from_cycle'] == 3 and learning['future_only'] is True and
         all(learning[k] is False for k in ('active_now','past_records_changed',
             'current_cycle_changed','execution_permission','authority','native_learn_receipt')),
         'r17_future_only_boundary')
    need(learning['proposal'] == dict(kind='repair', target_scope='observation_policy',
         condition='native_recovery_return_is_not_snapshot_byte_verification',
         required_checks=CHECKS, reject_on_mismatch=True, retain_counterevidence=True,
         retain_effect_route_obstruction=True), 'r17_learning_condition')
    need(belief['replay_exact'] is True and
         belief['snapshot']['claims']['clean']['status'] == 'observed_positive' and
         belief['snapshot']['claims']['changed']['status'] == 'observed_negative' and
         not any(belief['snapshot']['non_authority'].values()), 'r17_belief_scope')
    cases = {q['case']:q for q in ver['results']}
    need(set(cases) == {'clean','changed'}, 'r17_counterexample_domain')
    clean, changed = obs['clean'], obs['changed']
    before = tuple(clean[k].encode('utf-8') for k in
                   ('genesis_bytes','ledger_bytes','snapshot_bytes'))
    bad = changed['snapshot_bytes'].encode('utf-8')
    need(clean['native_recover_returned'] is True and changed['native_recover_returned'] is True and
         clean['native_recovered_bytes'].encode('utf-8') == before[2] and
         changed['native_recovered_bytes'].encode('utf-8') == before[2] and
         changed['genesis_bytes'].encode('utf-8') == before[0] and
         changed['ledger_bytes'].encode('utf-8') == before[1] and
         bad != before[2] and
         cases['clean']['raw_snapshot_sha256'] == h(before[2]) and
         cases['clean']['local_verdict'] == 'PASSED' and
         cases['changed']['raw_snapshot_sha256'] == h(bad) and
         cases['changed']['local_verdict'] == 'FAILED' and
         cases['changed']['counterexample'] is True and
         learning['counterevidence_sha256'] == [h(bad)] ==
             audit['report']['counterevidence'], 'r17_counterexample_binding')
    return dict(schema=SCHEMA, mode=audit['mode'], binding=audit['manifest'],
        parent_product=audit['product_pin'], learning_pin=pins['learning'],
        counterevidence_sha256=h(bad), genesis_sha256=h(before[0]),
        ledger_sha256=h(before[1]), expected_state_sha256=h(before[2]),
        required_checks=list(CHECKS), active_from_cycle=3, future_only=True,
        active_now=False, authority=False, execution_permission=False)


def generate(context):
    """Finite policy descriptions; not generated executable code."""
    items = []
    for mode in MODES:
        desc = dict(context_pin=h(raw(context)), mode=mode)
        items.append(dict(**desc, candidate_id=h(raw(desc))))
    return items


def _read_bytes(path):
    try:
        return path.read_bytes()
    except OSError as exc:
        raise RecoveryHold('r17_missing_or_unreadable:' + path.name) from exc


def _parse_snapshot(b):
    try:
        value = json.loads(b.decode('utf-8'))
    except (UnicodeError, ValueError) as exc:
        raise RecoveryHold('r17_snapshot_parse') from exc
    need(type(value) is dict, 'r17_snapshot_object')
    return value


def recover_candidate(store, context, mode):
    """The native control remains unchanged. Learned candidates read the
    reconstructed state and snapshot within ONE native exclusive lock.
    The fixed genesis/ledger pins prevent a coherent but stale replay in
    this research experiment. An uncooperative writer is outside flock's scope.
    """
    need(mode in MODES, 'r17_unknown_candidate')
    if mode == 'native':
        return store.recover(require_snapshot_match=True)
    need(context['schema'] == SCHEMA and context['future_only'] is True and
         context['active_from_cycle'] == 3 and context['active_now'] is False and
         context['authority'] is False and context['execution_permission'] is False and
         context['required_checks'] == CHECKS, 'r17_context_scope')
    with store._locked():
        need(h(_read_bytes(store.genesis_path)) == context['genesis_sha256'],
             'r17_genesis_anchor')
        need(h(_read_bytes(store.ledger_path)) == context['ledger_sha256'],
             'r17_ledger_anchor')
        state, _ = store._recover_unlocked()
        expected = raw(state)
        need(not validate_adapter_store_state(state) and
             h(expected) == context['expected_state_sha256'], 'r17_recovered_anchor')
        observed = _read_bytes(store.snapshot_path)
        snapshot = _parse_snapshot(observed)
        digest = snapshot.get('adapter_store_state_digest')
        need(digest == adapter_store_state_digest(snapshot) ==
             state['adapter_store_state_digest'], 'r17_snapshot_digest')
        if mode in ('semantic','strict'):
            need(raw(snapshot) == expected, 'r17_snapshot_content')
        if mode == 'strict':
            need(observed == expected, 'r17_snapshot_bytes')
        return deepcopy(state)


def qualify(context, assessments):
    """Reuse R14's unique-qualified selection and bounded organization.
    This produces a research candidate only, never runtime authority.
    """
    candidates = generate(context)
    need([q['candidate_id'] for q in assessments] ==
         [q['candidate_id'] for q in candidates], 'r17_assessment_domain')
    selected = unique_eligible(assessments)
    organization = organize_candidates(context, assessments)
    winner = next(q for q in candidates if q['candidate_id'] == selected)
    need(winner['mode'] == 'strict', 'r17_learning_not_satisfied')
    return dict(candidate=winner, organization=organization,
                research_only=True, active_now=False, authority=False,
                execution_permission=False)


def recover_strict(store, context, selection):
    need(selection['candidate'] in generate(context) and
         selection['candidate']['mode'] == 'strict' and
         selection['research_only'] is True and selection['active_now'] is False and
         selection['authority'] is False and selection['execution_permission'] is False,
         'r17_selected_context')
    return recover_candidate(store, context, 'strict')
