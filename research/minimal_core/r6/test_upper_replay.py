"""Dependency-free R6 boundary tests. Native behavior is tested separately."""
import unittest
from dataclasses import FrozenInstanceError
from unittest.mock import patch
from upper_replay import (Stage, ReplanWitness, binding, audit_upper, digest,
                          seal, PASS, BLOCKED, NO_DATA, PIN)

class BoundaryTests(unittest.TestCase):
    def test_plural_receipt_introduced_by_original_transition(self):
        a={'source_binding_receipt_digest':'','source_decision_state_digest':'source','lineage_id':'x'}
        b=dict(a,source_binding_receipt_digest='new-receipt')
        self.assertEqual(binding(a,'plural'),binding(b,'plural'))
        self.assertNotEqual(seal(a),seal(b))

    def test_source_identity_never_removed(self):
        a={'source_binding_receipt_digest':'','source_decision_state_digest':'source','lineage_id':'x'}
        self.assertNotEqual(binding(a,'plural'),binding(dict(a,source_decision_state_digest='other'),'plural'))

    def test_receipt_exception_only_plural(self):
        a={'source_binding_receipt_digest':''}
        self.assertNotEqual(binding(a,'wa'),binding({'source_binding_receipt_digest':'new'},'wa'))

    def test_lineage_binding(self):
        self.assertNotEqual(binding({'lineage_id':'one'},'plural'),binding({'lineage_id':'two'},'plural'))

    def test_non_authority_binding(self):
        a={'non_authority':{'host_license_granted':False}}
        self.assertNotEqual(binding(a,'plan'),binding({'non_authority':{'host_license_granted':True}},'plan'))

    def test_stage_immutable(self):
        q=Stage('decision',None,None,None,None)
        with self.assertRaises(FrozenInstanceError):
            q.snapshot=b'{}'

    def test_mission_ledger_not_implicit(self):
        q=ReplanWitness(b'{}',b'{}',b'{}',0,(),b'{}',b'{}')
        self.assertIsNone(q.store_genesis)
        self.assertIsNone(q.commits)

    def assert_boundary(self,a,status):
        self.assertEqual(a['status'],status)
        self.assertEqual(a['admission_status'],NO_DATA)
        self.assertIs(a['authority_granted'],False)
        self.assertEqual(a['source_commit'],PIN)

    def test_invalid_type(self):
        self.assert_boundary(audit_upper([1,2,3]),BLOCKED)

    def test_invalid_tuple_members(self):
        self.assert_boundary(audit_upper((1,2,3)),BLOCKED)

    def test_missing_stages_not_valid_order(self):
        self.assert_boundary(audit_upper(()),BLOCKED)

    def test_direct_decision_plan_not_supported(self):
        self.assert_boundary(audit_upper(tuple(Stage(s,None,None,None,None) for s in ('decision','plan'))),BLOCKED)

    def test_backend_unavailable_is_no_data(self):
        q=tuple(Stage(s,None,None,None,None) for s in ('decision','plural','wa'))
        with patch('upper_replay.original_backend',side_effect=ImportError('isolated-test')), \
             patch('upper_replay.api',side_effect=ImportError('isolated-test')):
            a=audit_upper(q)
        self.assert_boundary(a,NO_DATA)
        self.assertTrue(any('backend' in x for x in a['missing']))

    def test_digest_requires_bytes(self):
        self.assertIsNone(digest('{}'))
        self.assertEqual(len(digest(b'{}')),64)

if __name__=='__main__':unittest.main()
