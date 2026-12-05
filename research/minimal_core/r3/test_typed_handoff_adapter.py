"""R3 adapter logic tests with synthetic backend; separate exact source tests below."""
import unittest
from dataclasses import replace
from types import SimpleNamespace
from copy import deepcopy
from typed_handoff_adapter import *

def fixture(edge=('ActOS','ObserveOS')):
    spec=EDGES[edge]; s={'mission_contract_digest':'mission','lineage_id':'lineage','current_phase':'commit','updated_at_ms':10,'route':'EFFECT_RECORDED'}
    a={spec.target_id:'target','now_ms':20}
    for k in spec.extra_args:a[k]={'thresholds':{'x':.123},'weights':{'x':.456},'lineage_id':'plural-independent-lineage','plan_budget':2.0,'maximum_step_risk':.4}[k]
    def builder(**kw):
        src=kw.pop(spec.source_arg)
        return {'mission_contract_digest':src['mission_contract_digest'],'lineage_id':kw.get('lineage_id',src['lineage_id']),
          'current_phase':spec.initial_phase,'event_index':0,'updated_at_ms':kw['now_ms'],'initial_args':kw}
    def activation(**kw):
        st=kw.pop('state');ts=kw.pop('now_ms')
        return dict(kw,created_at_ms=ts,source=st['lineage_id'],future_only=True,host_license_granted=False)
    act=None
    if edge==('WaOS','PlanOS'):
        act=activation(state=s,mission_cycle_phase='replan',mission_cycle_state_digest='m',replan_receipt_digest='r',next_plan_basis_digest='b',now_ms=15)
    target=builder(**{spec.source_arg:s},**a,**({'replan_activation_receipt':act} if act else {}))
    b=Backend({edge[0]:lambda x:[],edge[1]:lambda x:[]},{edge[1]:builder},'synthetic_adapter_test',activation,
              lambda *args:SimpleNamespace(status=PASS,issues=()))
    req=InitRequest(*edge,seal(s),seal(target),seal(a),seal(act) if act else None)
    return req,b

class AdapterTests(unittest.TestCase):
    def test_six_edges(self):
        for edge in EDGES:
            with self.subTest(edge=edge):
                q,b=fixture(edge);r=audit_initial(q,b);self.assertEqual(r.status,PASS,r);self.assertEqual(r.admission_status,NO_DATA);self.assertFalse(r.authority_granted)
    def test_direct_wa_bypass(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,source_os='DecisionOS',target_os='PlanOS'),b).status,NO_DATA)
    def test_unknown_edge(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,target_os='Unknown'),b).status,NO_DATA)
    def test_missing_source(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,source=None),b).status,NO_DATA)
    def test_missing_args(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=seal({'now_ms':20})),b).status,NO_DATA)
    def test_extra_args(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=seal(dict(json.loads(q.arguments),host_license=True))),b).status,BLOCKED)
    def test_bool_is_not_time(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=seal(dict(json.loads(q.arguments),now_ms=True))),b).status,BLOCKED)
    def test_duplicate_json_key(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=b'{"now_ms":20,"now_ms":20,"observe_id":"target"}'),b).status,BLOCKED)
    def test_noncanonical_json(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=b'{ "now_ms":20,"observe_id":"target"}'),b).status,BLOCKED)
    def test_nan_json(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=b'{"now_ms":NaN,"observe_id":"target"}'),b).status,BLOCKED)
    def test_substituted_mission(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,target=seal(dict(json.loads(q.target),mission_contract_digest='other'))),b).status,BLOCKED)
    def test_substituted_lineage(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,target=seal(dict(json.loads(q.target),lineage_id='other'))),b).status,BLOCKED)
    def test_plural_lineage_is_explicit_not_silent_equality(self):
        q,b=fixture(('DecisionOS','PluralDecisionOS'));self.assertNotEqual(json.loads(q.source)['lineage_id'],json.loads(q.target)['lineage_id']);self.assertEqual(audit_initial(q,b).status,PASS)
    def test_time_regression(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=seal(dict(json.loads(q.arguments),now_ms=9))),b).status,BLOCKED)
    def test_advanced_target_holds(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,target=seal(dict(json.loads(q.target),current_phase='commit',event_index=6))),b).status,NO_DATA)
    def test_uncommitted_source(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,source=seal(dict(json.loads(q.source),current_phase='bind'))),b).status,BLOCKED)
    def test_validators_both_required(self):
        q,b=fixture();self.assertEqual(audit_initial(q,replace(b,validators={'ActOS':lambda _:[]})).status,NO_DATA)
    def test_target_validator_failure(self):
        q,b=fixture();v=dict(b.validators);v['ObserveOS']=lambda _:['bad'];self.assertEqual(audit_initial(q,replace(b,validators=v)).status,BLOCKED)
    def test_validator_mutation(self):
        q,b=fixture();v=dict(b.validators);v['ActOS']=lambda x:(x.update({'tampered':True}) or []);self.assertEqual(audit_initial(q,replace(b,validators=v)).status,BLOCKED)
    def test_builder_mutation(self):
        q,b=fixture();f=b.builders['ObserveOS']
        def mutate(**kw):kw['act_state']['tampered']=True;return f(**kw)
        self.assertEqual(audit_initial(q,replace(b,builders={'ObserveOS':mutate})).status,BLOCKED)
    def test_target_changed_but_validator_passes(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,target=seal(dict(json.loads(q.target),new_flag=True))),b).status,BLOCKED)
    def test_requested_id_bound(self):
        q,b=fixture();self.assertEqual(audit_initial(replace(q,arguments=seal(dict(json.loads(q.arguments),observe_id='another'))),b).status,BLOCKED)
    def test_wa_activation_missing(self):
        q,b=fixture(('WaOS','PlanOS'));self.assertEqual(audit_initial(replace(q,activation=None),b).status,NO_DATA)
    def test_wa_activation_resealed_wrong_route(self):
        q,b=fixture(('WaOS','PlanOS'));act=dict(json.loads(q.activation),route='different');self.assertEqual(audit_initial(replace(q,activation=seal(act)),b).status,BLOCKED)
    def test_wa_activation_time(self):
        q,b=fixture(('WaOS','PlanOS'));act=dict(json.loads(q.activation),created_at_ms=21);self.assertEqual(audit_initial(replace(q,activation=seal(act)),b).status,BLOCKED)
    def test_wa_requires_real_replan_external(self):
        q,b=fixture(('WaOS','PlanOS'));r=audit_initial(q,b);self.assertEqual(r.status,PASS);self.assertIn('actual_mission_replan_and_scope',r.obligations);self.assertEqual(r.admission_status,NO_DATA)
    def test_bridge_block(self):
        q,b=fixture();self.assertEqual(audit_initial(q,replace(b,handoff=lambda *_:SimpleNamespace(status=BLOCKED,issues=('bad',)))).status,BLOCKED)
    def test_bridge_hold(self):
        q,b=fixture();self.assertEqual(audit_initial(q,replace(b,handoff=lambda *_:SimpleNamespace(status=NO_DATA,issues=('unknown',)))).status,NO_DATA)
    def test_missing_bridge_scope_visible(self):
        q,b=fixture();r=audit_initial(q,replace(b,handoff=None));self.assertEqual(r.status,PASS);self.assertIn('original_v02_handoff_not_executed',r.obligations)
    def test_snapshot_mutation_after_seal(self):
        q,b=fixture();s=json.loads(q.source);s['mission_contract_digest']='new';self.assertEqual(audit_initial(q,b).status,PASS);self.assertEqual(audit_initial(replace(q,source=seal(s)),b).status,BLOCKED)
    def test_request_hash_binds_payload(self):
        q,b=fixture();r=audit_initial(q,b);other=audit_initial(replace(q,arguments=seal(dict(json.loads(q.arguments),observe_id='different'))),b);self.assertNotEqual(r.request_sha256,other.request_sha256)

if __name__=='__main__':unittest.main()
