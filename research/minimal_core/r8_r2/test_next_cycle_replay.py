"""Dependency-free boundary regressions; pinned original execution is separate."""
import unittest
from dataclasses import FrozenInstanceError
from types import SimpleNamespace
from next_cycle_replay import NextWitness,route_guard,carry_for,audit_carry,audit_next,seal,digest,Conflict,Missing,NO_DATA,BLOCKED

class BoundaryTests(unittest.TestCase):
    def test_wrong_witness(self):
        x=audit_next(None)
        self.assertEqual(x['status'],BLOCKED)
        self.assertEqual(x['admission_status'],NO_DATA)
        self.assertFalse(x['execution_permission'])
        self.assertFalse(x['authority_granted'])

    def test_reinforcement_candidate(self):
        self.assertEqual(route_guard('strengthen',{'open_debts':['replan']}),'NEXT_PLAN_CANDIDATE')

    def test_continue_candidate(self):
        self.assertEqual(route_guard('continue',{'open_debts':['replan']}),'NEXT_PLAN_CANDIDATE')

    def test_repair_not_effect(self):
        self.assertEqual(route_guard('repair',{'open_debts':['correction','replan']}),'REPAIR_PLAN_CANDIDATE')

    def test_reobserve_not_effect(self):
        self.assertEqual(route_guard('reobserve',{'open_debts':['reobservation','replan']}),'REOBSERVATION_PLAN_CANDIDATE')

    def test_hold_keeps_correction(self):
        self.assertEqual(route_guard('hold',{'open_debts':['correction','replan']}),'HOLD')

    def test_no_strengthen_with_correction(self):
        with self.assertRaises(Conflict):
            route_guard('strengthen',{'open_debts':['correction','replan']})

    def test_no_continue_with_observation_debt(self):
        with self.assertRaises(Conflict):
            route_guard('continue',{'open_debts':['observation','replan']})

    def test_replan_debt_required(self):
        with self.assertRaises(Conflict):
            route_guard('hold',{'open_debts':[]})

    def test_unknown_kind(self):
        with self.assertRaises(Conflict):
            route_guard('execute',{'open_debts':['replan']})

    def inputs(self):
        d=dict(active_from_cycle=2,open_debts=['correction','replan'],source_counterevidence_digests=['counter'])
        loop=SimpleNamespace(debt=seal(d))
        rp=dict(active_from_cycle=2,active_now=False,replan_state_digest='rp',next_plan_basis_digest='basis')
        a=dict(next_plan_activation_receipt_digest='activation')
        m=dict(materialization_packet_digest='material')
        c=dict(next_cycle_compiler_receipt_digest='compiler')
        return loop,rp,a,m,c

    def test_carry_preserves_counterevidence(self):
        loop,rp,a,m,c=self.inputs()
        x=carry_for(loop,rp,a,m,c)
        self.assertEqual(x['source_debt_sha256'],digest(loop.debt))
        self.assertEqual(x['open_debts'],['correction','replan'])
        self.assertEqual(x['source_counterevidence_digests'],['counter'])
        self.assertFalse(x['debt_discharged_by_compilation'])

    def test_carry_no_authority_even_with_compiler(self):
        x=carry_for(*self.inputs())
        self.assertEqual(x['compiler_digest'],'compiler')
        self.assertFalse(x['execution_permission'])
        self.assertFalse(x['authority_granted'])

    def test_carry_without_compiler(self):
        loop,rp,a,m,c=self.inputs()
        x=carry_for(loop,rp,a,m,None)
        self.assertIsNone(x['compiler_digest'])
        self.assertEqual(x['open_debts'],['correction','replan'])

    def test_carry_rejects_activation(self):
        loop,rp,a,m,c=self.inputs();rp['active_now']=True
        with self.assertRaises(Conflict):
            carry_for(loop,rp,a,m,c)

    def test_frozen_witness(self):
        w=NextWitness(*([None]*13))
        with self.assertRaises(FrozenInstanceError):w.request=b'x'

    def test_unknown_compiler_not_absent(self):
        loop,rp,a,m,c=self.inputs()
        c['next_cycle_compiler_receipt_digest']='a'*64
        raw=seal(carry_for(loop,rp,a,m,c))
        with self.assertRaisesRegex(Missing,'carry_compiler_unresolved'):
            audit_carry(loop,rp,a,m,raw,None,None,None)

    def test_unknown_null_compiler_still_missing(self):
        loop,rp,a,m,c=self.inputs()
        raw=seal(carry_for(loop,rp,a,m,None))
        with self.assertRaisesRegex(Missing,'carry_compiler_unresolved'):
            audit_carry(loop,rp,a,m,raw,None,None,None)

    def test_known_obstruction_requires_null_digest(self):
        loop,rp,a,m,c=self.inputs()
        self.assertTrue(audit_carry(loop,rp,a,m,seal(carry_for(loop,rp,a,m,None)),None,None,'native-obstruction'))
        with self.assertRaisesRegex(Conflict,'carry_exact_debt_image'):
            audit_carry(loop,rp,a,m,seal(carry_for(loop,rp,a,m,c)),None,None,'native-obstruction')

    def test_unknown_compiler_does_not_hide_debt_erasure(self):
        loop,rp,a,m,c=self.inputs()
        x=carry_for(loop,rp,a,m,None);x['open_debts']=[]
        with self.assertRaisesRegex(Conflict,'carry_exact_debt_image'):
            audit_carry(loop,rp,a,m,seal(x),None,None,None)

if __name__=='__main__':unittest.main()
