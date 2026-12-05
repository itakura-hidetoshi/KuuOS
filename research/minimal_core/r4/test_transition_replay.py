import json
import unittest
from dataclasses import replace
from transition_replay import (TraceRequest, audit_observe_trace, load_full_observe,
                               InitRequest, seal, PASS, BLOCKED, NO_DATA)
from test_original_fragment import act_state


def fixture(verdict='MATCHED', quality=0.9):
    m = load_full_observe()
    source = act_state()
    args = {'observe_id': 'r4-observe', 'now_ms': 11}
    initial = m['build_initial_observe_state'](act_state=source, **args)
    state = initial
    events, results = [], []
    def step(phase, payload):
        nonlocal state
        event = m['build_observe_event'](state=state, target_phase=phase,
                 artifact_digest='fixture-artifact-' + phase, payload=payload,
                 now_ms=state['updated_at_ms']+1)
        result = m['apply_observe_event'](state, event)
        if result['status'] != 'APPLIED':
            raise AssertionError(result['errors'])
        events.append(seal(event)); results.append(seal(result)); state = result['state']
    step('scope', {'observation_target_digest': source['expected_observation_digest'],
        'observation_protocol_digest': 'protocol', 'window_start_ms': 10,
        'window_end_ms': 100, 'channels': ['fixture-channel'], 'minimum_evidence_items': 2,
        'independence_required': True, 'observer_context_digest': 'context', 'baseline_digest': 'baseline'})
    items=[]
    for i in (1,2):
        items.append(dict(evidence_id=f'e{i}',channel_id='fixture-channel',source_kind='system',
          collector_id=f'collector{i}',independent_source_id=f'source{i}',collected_at_ms=12,
          raw_artifact_digest=f'raw{i}',value_digest=f'value{i}',uncertainty_digest='u',
          calibration_digest='cal',context_digest='ctx',tamper_evidence_digest=f'tamper{i}',
          provenance_hop_digests=[f'hop{i}']))
    step('collect', {'evidence_items':items})
    step('trace', {'evidence_chain_complete':True,'source_identity_preserved':True,
         'raw_artifacts_immutable':True,'no_unbound_evidence':True,'provenance_receipt_digest':'fixture-provenance'})
    step('assess', {'quality_report':dict(coverage=quality,freshness=.9,provenance=.9,
          calibration=.9,completeness=.9,conflict=.1,assessment_method_digest='method')})
    cmp = m['build_comparison_receipt'](state=state, comparison_id='comparison',verdict=verdict,
                comparison_method_digest='method',rationale_digest='rationale',compared_at_ms=16)
    step('compare',{'comparison_receipt':cmp})
    step('commit',dict(observation_not_verification=True,verification_debt_preserved=True,
         source_effect_identity_preserved=True,memory_overwrite=False,automatic_truth_promotion=False,
         automatic_belief_update=False,automatic_plan_completion=False,automatic_causal_attribution=False,
         non_authority=m['copy_non_authority']()))
    q=TraceRequest(InitRequest('ActOS','ObserveOS',seal(source),seal(initial),seal(args)),tuple(events),tuple(results),seal(state))
    return q,m


def update_event(q,m,i,change,reseal=True):
    es=list(q.events);e=json.loads(es[i]);change(e)
    if reseal:e['observe_event_digest']=m['event_digest'](e)
    es[i]=seal(e);return replace(q,events=tuple(es))


class ReplayTests(unittest.TestCase):
    def test_all_four_original_verdicts(self):
        for verdict in ('MATCHED','DIVERGENT','INCONCLUSIVE','CONFLICTED'):
            with self.subTest(verdict=verdict):
                q,m=fixture(verdict);r=audit_observe_trace(q)
                self.assertEqual(r.status,PASS,r);self.assertEqual(r.checked_steps,6)
                final=json.loads(q.final);self.assertTrue(final['verification_required'])
                self.assertEqual(final['reobservation_required'],verdict in ('INCONCLUSIVE','CONFLICTED'))
                self.assertEqual(final['observation_debt_discharged'],verdict in ('MATCHED','DIVERGENT'))
                self.assertEqual(r.admission_status,NO_DATA);self.assertFalse(r.authority_granted)
    def test_determinism(self):
        q,_=fixture();self.assertEqual(audit_observe_trace(q),audit_observe_trace(q))
    def test_missing_packets(self):
        q,_=fixture();r=audit_observe_trace(replace(q,events=None));self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,0)
    def test_history_only(self):
        q,_=fixture();history=tuple(seal(x) for x in json.loads(q.final)['event_history']);r=audit_observe_trace(replace(q,events=history));self.assertEqual(r.status,NO_DATA);self.assertIn('payload_missing',r.issues)
    def test_missing_suffix(self):
        q,_=fixture();r=audit_observe_trace(replace(q,events=q.events[:4],results=q.results[:4]));self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,4)
    def test_missing_result(self):
        q,_=fixture();r=audit_observe_trace(replace(q,results=None));self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,6)
    def test_missing_intermediate_packet(self):
        q,_=fixture();rs=list(q.results);rs[3]=None;r=audit_observe_trace(replace(q,results=tuple(rs)));self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,6)
    def test_wrong_result_digest(self):
        q,_=fixture();rs=list(q.results);p=json.loads(rs[2]);p['observe_apply_result_digest']='false';rs[2]=seal(p);r=audit_observe_trace(replace(q,results=tuple(rs)));self.assertEqual(r.status,BLOCKED);self.assertEqual(r.checked_steps,2)
    def test_forged_final_valid_validator(self):
        q,m=fixture();final=json.loads(q.final);final['observation_scope']['baseline_digest']='forged';final['observe_state_digest']=m['state_digest'](final)
        self.assertEqual(m['validate_observe_state'](final),[]);r=audit_observe_trace(replace(q,final=seal(final)));self.assertEqual(r.status,BLOCKED);self.assertIn('final_not_trace_image',r.issues)
    def test_wrong_final_identity(self):
        q,m=fixture();final=json.loads(q.final);final['mission_contract_digest']='other';final['observe_state_digest']=m['state_digest'](final);self.assertEqual(audit_observe_trace(replace(q,final=seal(final))).status,BLOCKED)
    def test_event_digest_bad(self):
        q,m=fixture();r=audit_observe_trace(update_event(q,m,1,lambda e:e.update(artifact_digest='different'),False));self.assertEqual(r.status,BLOCKED);self.assertEqual(r.checked_steps,1)
    def test_event_resealed_extra_field(self):
        q,m=fixture();r=audit_observe_trace(update_event(q,m,0,lambda e:e.update(unexpected=True)));self.assertIn('event_not_constructor_image',r.issues)
    def test_valid_resealed_changed_payload_breaks_original_result(self):
        q,m=fixture();r=audit_observe_trace(update_event(q,m,0,lambda e:e['payload'].update(baseline_digest='other')));self.assertEqual(r.status,BLOCKED);self.assertIn('result_not_transition_image:1',r.issues)
    def test_low_quality_directional(self):
        q,m=fixture('INCONCLUSIVE',quality=.4);r=audit_observe_trace(update_event(q,m,4,lambda e:(e['payload']['comparison_receipt'].update(verdict='MATCHED'),e['payload']['comparison_receipt'].update(comparison_receipt_digest=m['comparison_receipt_digest'](e['payload']['comparison_receipt'])))));self.assertEqual(r.status,BLOCKED);self.assertIn('low_quality_directional_comparison_forbidden',str(r.issues))
    def test_reordered_events(self):
        q,_=fixture();r=audit_observe_trace(replace(q,events=(q.events[1],q.events[0],*q.events[2:])));self.assertEqual(r.status,BLOCKED);self.assertEqual(r.checked_steps,0)
    def test_duplicate_event(self):
        q,_=fixture();r=audit_observe_trace(replace(q,events=(q.events[0],q.events[0],*q.events[2:])));self.assertEqual(r.status,BLOCKED);self.assertEqual(r.checked_steps,1)
    def test_extra_event(self):
        q,_=fixture();self.assertEqual(audit_observe_trace(replace(q,events=q.events+(q.events[-1],))).status,BLOCKED)
    def test_stale_predecessor(self):
        q,m=fixture();r=audit_observe_trace(update_event(q,m,2,lambda e:e.update(expected_observe_state_digest='old')));self.assertEqual(r.status,BLOCKED);self.assertIn('event_predecessor_mismatch',r.issues)
    def test_time_regression(self):
        q,m=fixture();r=audit_observe_trace(update_event(q,m,0,lambda e:e.update(created_at_ms=0)));self.assertIn('event_time_regression',r.issues)
    def test_boolean_event_index(self):
        q,m=fixture();r=audit_observe_trace(update_event(q,m,0,lambda e:e.update(event_index=True)));self.assertEqual(r.status,BLOCKED)
    def test_missing_host_receipt(self):
        q,m=fixture();s=json.loads(q.initial.source);del s['host_receipt'];r=audit_observe_trace(replace(q,initial=replace(q.initial,source=seal(s))));self.assertEqual(r.status,BLOCKED)
    def test_other_edges_hold_without_execution(self):
        q,_=fixture();r=audit_observe_trace(replace(q,initial=replace(q.initial,target_os='ActOS')));self.assertEqual(r.status,NO_DATA);self.assertFalse(r.authority_granted);self.assertEqual(r.checked_steps,0)
    def test_bad_commit_count(self):
        q,m=fixture();f=json.loads(q.final);f['event_index']=5;f['observe_state_digest']=m['state_digest'](f);self.assertEqual(audit_observe_trace(replace(q,final=seal(f))).status,BLOCKED)
    def test_noncanonical_event(self):
        q,_=fixture();r=audit_observe_trace(replace(q,events=(b' '+q.events[0],*q.events[1:])));self.assertEqual(r.status,BLOCKED)
    def test_known_final_debt_conflict_without_events(self):
        q,m=fixture();f=json.loads(q.final);f['verification_required']=False;f['observe_state_digest']=m['state_digest'](f);r=audit_observe_trace(replace(q,final=seal(f),events=None));self.assertEqual(r.status,BLOCKED);self.assertIn('final_validator_failed',str(r.issues))
    def test_known_history_prefix_conflict_with_missing_suffix(self):
        q,m=fixture();f=json.loads(q.final);f['event_history'][0]['artifact_digest']='changed';f['observe_state_digest']=m['state_digest'](f);self.assertEqual(m['validate_observe_state'](f),[]);r=audit_observe_trace(replace(q,final=seal(f),events=q.events[:2]));self.assertEqual(r.status,BLOCKED);self.assertIn('claimed_final_history_prefix_mismatch:1',r.issues)
    def test_results_exist_but_event_suffix_missing(self):
        q,_=fixture();r=audit_observe_trace(replace(q,events=q.events[:3]));self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,3)
    def test_missing_final(self):
        q,_=fixture();self.assertEqual(audit_observe_trace(replace(q,final=None)).status,NO_DATA)
    def test_extra_result(self):
        q,_=fixture();self.assertEqual(audit_observe_trace(replace(q,results=q.results+(q.results[-1],))).status,BLOCKED)
    def test_no_fake_status_upgrade(self):
        q,_=fixture();r=audit_observe_trace(q);self.assertEqual(r.status,PASS);self.assertIn('authentic_host_and_raw_evidence',r.obligations);self.assertEqual(r.admission_status,NO_DATA)

if __name__=='__main__':unittest.main(verbosity=2)
