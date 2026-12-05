"""Pure boundary tests; no runtime is imported and no host executes."""
import unittest,tempfile
from pathlib import Path
from copy import deepcopy
from dissent_transport import transport,Missing,Conflict
from authenticated_admission import percent_exact,ConsumeStore,Envelope,slot_of

class BoundaryTests(unittest.TestCase):
    def test_exact_numeric_domain(self):
        self.assertEqual([percent_exact(x) for x in (0,.4,.55,1)],[0,40,55,100])
        for x in (.123,.5500000000000001,True,-.1,1.01,float('nan')):
            with self.assertRaises(Missing):percent_exact(x)
    def test_slot_independent_of_basis(self):
        a=dict(mission_id='m',lineage_id='l',cycle=2,committed_replan_basis='a')
        b=dict(a,committed_replan_basis='b')
        self.assertEqual(slot_of(a),slot_of(b))
        self.assertNotEqual(slot_of(a),slot_of(dict(a,cycle=3)))
    def test_forged_envelope(self):
        with tempfile.TemporaryDirectory() as tmp:
            s=ConsumeStore(Path(tmp)/'store.sqlite',b'k'*32,lambda:100)
            self.assertEqual(s.consume(Envelope(b'{}','bad'))['status'],'BLOCKED')
            self.assertEqual(s.view()['consumed'],0)
    def test_store_keyring_not_replaceable(self):
        with tempfile.TemporaryDirectory() as tmp:
            p=Path(tmp)/'store.sqlite';ConsumeStore(p,b'k'*32,lambda:100)
            with self.assertRaises(Conflict):ConsumeStore(p,b'z'*32,lambda:100)
    def test_unmatched_dissent_retained(self):
        v=dict(stakeholder_id='patient',option_id='a',constraint_digest='c',evidence_digest='e',reason_digest='r',validated=True)
        p=dict(plural=dict(snapshot=dict(plural_state_digest='p',veto_records=[v],appeal_history=[],utility_records=[])),
            constrained=dict(candidates=[dict(candidate_id='a',candidate_digest='old')],candidate_field_digest='f',constraint_field_digest='c'),
            receipt=dict(dissent_evidence_digests=['e'],minority_stakeholder_digests=['minority']))
        t=transport(p,[dict(candidate_id='a',candidate_digest='new')])
        self.assertEqual(t['unresolved_count'],1)
        self.assertEqual(t['historical_veto_records'],[v])
        self.assertEqual(t['vetoes'],[])
        self.assertEqual(t['source_rows'][0]['source_record'],v)
    def test_identity_requires_revalidation(self):
        v=dict(stakeholder_id='patient',option_id='a',constraint_digest='c',evidence_digest='e',reason_digest='r',validated=True)
        p=dict(plural=dict(snapshot=dict(plural_state_digest='p',veto_records=[v],appeal_history=[],utility_records=[])),
            constrained=dict(candidates=[dict(candidate_id='a',candidate_digest='old')],candidate_field_digest='f',constraint_field_digest='c'),
            receipt=dict(dissent_evidence_digests=['e'],minority_stakeholder_digests=['minority']))
        t=transport(p,deepcopy(p['constrained']['candidates']))
        self.assertEqual(t['unresolved_count'],0)
        self.assertNotIn('validated',t['vetoes'][0]['claim'])
        self.assertFalse(t['source_rows'][0]['authority_transferred'])
