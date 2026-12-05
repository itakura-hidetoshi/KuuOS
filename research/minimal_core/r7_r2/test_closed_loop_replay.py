"""Pure R7 boundary regressions; native integration is exercised separately."""
import unittest
from dataclasses import FrozenInstanceError
from closed_loop_replay import LoopWitness,MissionTail,make_debt,audit_loop,outcome,seal,digest,PASS,BLOCKED,NO_DATA,append_check,Conflict,Missing

def source():
    common=dict(lineage_id='lineage',mission_contract_digest='mission')
    p=dict(common,plan_state_digest='p')
    a=dict(common,act_state_digest='a',host_receipt_digest='h')
    o=dict(common,observe_state_digest='o',observation_debt_discharged=True,reobservation_required=False)
    v=dict(common,verify_state_digest='v',corrective_action_required=False,reobservation_required=False)
    l=dict(common,learn_state_digest='l',route='LEARNING_HOLD',learning_delta_digest='delta',
        middle_way_report_digest='gate',source_counterevidence_digests=['counterevidence'],
        source_counterevidence_digest='counter-digest',replan_required=True,learning_debt_discharged=True)
    return p,a,o,v,l

class BoundaryTests(unittest.TestCase):
    def test_invalid_witness(self):
        result=audit_loop(None)
        self.assertEqual(result['status'],BLOCKED)
        self.assertFalse(result['authority_granted'])
        self.assertEqual(result['admission_status'],NO_DATA)

    def test_precedence(self):
        self.assertEqual(outcome([],[]),PASS)
        self.assertEqual(outcome([],['missing']),NO_DATA)
        self.assertEqual(outcome(['contradiction'],['missing']),BLOCKED)

    def test_immutable_tail(self):
        t=MissionTail(None,None)
        with self.assertRaises(FrozenInstanceError):t.snapshot=b'{}'

    def test_future_only(self):
        d=make_debt(*source(),1)
        self.assertEqual(d['current_cycle_index'],1)
        self.assertEqual(d['active_from_cycle'],2)
        self.assertTrue(d['future_only'])
        for k in ('active_now','execution_permission','authority_granted'):self.assertFalse(d[k])

    def test_correction_not_erased_by_hold(self):
        p,a,o,v,l=source();v['corrective_action_required']=True
        self.assertIn('correction',make_debt(p,a,o,v,l,1)['open_debts'])

    def test_reobservation_not_erased_by_hold(self):
        p,a,o,v,l=source();o['reobservation_required']=True
        self.assertIn('reobservation',make_debt(p,a,o,v,l,1)['open_debts'])

    def test_observation_debt_not_erased(self):
        p,a,o,v,l=source();o['observation_debt_discharged']=False
        self.assertIn('observation',make_debt(p,a,o,v,l,1)['open_debts'])

    def test_counterevidence(self):
        d=make_debt(*source(),1)
        self.assertEqual(d['source_counterevidence_digests'],['counterevidence'])
        self.assertNotEqual(digest(seal(d)),digest(seal(dict(d,source_counterevidence_digests=[]))))

    def test_cross_lineage_rejected(self):
        p,a,o,v,l=source();l['lineage_id']='other'
        with self.assertRaises(Exception):make_debt(p,a,o,v,l,1)

    def test_missing_replan_debt_rejected(self):
        p,a,o,v,l=source();l['replan_required']=False
        with self.assertRaises(Exception):make_debt(p,a,o,v,l,1)

    def test_append_check_retains_independent_conflicts(self):
        r=dict(status=BLOCKED,errors=['genesis_constructor_image'],missing=[],checked_steps=0)
        def fail():raise Conflict('replan_future_boundary')
        q=append_check(r,fail,'boundary')
        self.assertEqual(q['errors'],['genesis_constructor_image','boundary:replan_future_boundary'])
        self.assertEqual(q['status'],BLOCKED)

    def test_append_check_missing_does_not_erase_conflict(self):
        r=dict(status=BLOCKED,errors=['genesis_constructor_image'],missing=[])
        def absent():raise Missing('snapshot_missing')
        q=append_check(r,absent,'boundary')
        self.assertEqual(q['errors'],['genesis_constructor_image'])
        self.assertEqual(q['missing'],['boundary:snapshot_missing'])
        self.assertEqual(q['status'],BLOCKED)

if __name__=='__main__':unittest.main()
