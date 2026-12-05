import unittest
from copy import deepcopy
from dataclasses import replace
from typed_handoff_adapter import *
from source_fragment_backend import backend,load_observe
import source_probe as p

def act_state():
    s={k:'synthetic-'+k for k in ('act_id','lineage_id','source_plan_id','source_plan_state_digest','source_committed_plan_digest','source_plan_basis_digest','plan_activation_receipt_digest','source_wa_basis_digest','mission_contract_digest')}
    s.update(version=p.STATE_VERSION,current_phase='commit',route='EFFECT_RECORDED',event_index=6,act_version=6,committed_records=1,updated_at_ms=10,
      non_authority=dict(p.NON_AUTHORITY_FLAGS),boundary=dict(p.REQUIRED_BOUNDARY),processed_event_digests=[f'e{n}' for n in range(6)],event_history=[{'event':n} for n in range(6)],
      effect_recorded=True,observation_required=True,verification_required=True,automatic_truth_promotion=False,automatic_plan_completion=False,automatic_rollback=False,
      host_invocation_digest='invocation',selected_step_id='step',selected_step_digest='step-digest',operation_id='op',expected_observation_digest='obs',verification_criterion_digest='criterion')
    receipt={'version':'kuuos_cooperative_host_receipt_v0_17','status':'KUUOS_COOPERATIVE_HOST_ADAPTER_V0_17_READY','synthetic':True}
    receipt['host_receipt_digest']=p.digest_without(receipt,'host_receipt_digest');s['host_receipt']=receipt;s['host_receipt_digest']=receipt['host_receipt_digest'];s['act_state_digest']=p.state_digest(s)
    return s

def pair():
    b=backend();s=act_state();a={'observe_id':'test-observe','now_ms':11};t=b.builders['ObserveOS'](act_state=s,**a)
    return InitRequest('ActOS','ObserveOS',seal(s),seal(t),seal(a)),b

class FragmentTests(unittest.TestCase):
    def test_original_complete_observe_constructor_and_both_validators(self):
        q,b=pair();r=audit_initial(q,b);self.assertEqual(r.status,PASS,r);self.assertEqual(r.admission_status,NO_DATA);self.assertIn('full_initial_state_reconstruction',r.checked)
    def test_missing_nested_receipt_even_with_resealed_state_and_target(self):
        q,b=pair();s=json.loads(q.source);t=json.loads(q.target);del s['host_receipt'];s['act_state_digest']=p.state_digest(s);t['source_act_state_digest']=s['act_state_digest'];t['observe_state_digest']=load_observe()['state_digest'](t)
        self.assertEqual(b.validators['ActOS'](s),[]);self.assertEqual(b.validators['ObserveOS'](t),[])
        r=audit_initial(replace(q,source=seal(s),target=seal(t)),b);self.assertEqual(r.status,BLOCKED,r);self.assertIn('source_host_receipt_missing',r.issues)
    def test_receipt_reseal_not_bound(self):
        q,b=pair();s=json.loads(q.source);s['host_receipt']['extra']='modified';s['host_receipt']['host_receipt_digest']=p.digest_without(s['host_receipt'],'host_receipt_digest');s['act_state_digest']=p.state_digest(s)
        self.assertEqual(b.validators['ActOS'](s),[]);r=audit_initial(replace(q,source=seal(s)),b);self.assertEqual(r.status,BLOCKED);self.assertIn('source_host_receipt_binding_mismatch',r.issues)
    def test_resealed_target_changed_unchecked_initial_field(self):
        q,b=pair();t=json.loads(q.target);t['automatic_causal_attribution']=False;t['observation_scope']={'injected':'not constructor image'};t['observe_state_digest']=load_observe()['state_digest'](t)
        self.assertEqual(b.validators['ObserveOS'](t),[]);r=audit_initial(replace(q,target=seal(t)),b);self.assertEqual(r.status,BLOCKED);self.assertIn('target_not_constructor_image',r.issues)
    def test_resealed_target_debt_lost(self):
        q,b=pair();t=json.loads(q.target);t['verification_required']=False;t['observe_state_digest']=load_observe()['state_digest'](t);self.assertEqual(audit_initial(replace(q,target=seal(t)),b).status,BLOCKED)
    def test_synthetic_host_never_authenticates_external_effect(self):
        q,b=pair();r=audit_initial(q,b);self.assertEqual(r.status,PASS);self.assertEqual(r.admission_status,NO_DATA);self.assertFalse(r.authority_granted)

if __name__=='__main__':unittest.main()
