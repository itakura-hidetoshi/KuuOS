"""Pure boundary tests; original-runtime validation lives in run_generation."""
import unittest
from copy import deepcopy
from generation import select_candidate,validate_assessment,Conflict,Missing

def fields():
    rp=dict(current_phase='constrain',selected_candidate_id='',candidates=[
        dict(candidate_id='repair',candidate_type='repair',candidate_digest='r'),
        dict(candidate_id='hold',candidate_type='hold',candidate_digest='h')],admissible_candidate_ids=['repair','hold'])
    d=dict(options=[dict(option_id='repair',description_digest='r'),dict(option_id='hold',description_digest='h')],admissible_option_ids=['repair','hold'])
    pl=dict(source_option_ids=['repair','hold'],veto_excluded_option_ids=[],selected_option_id='repair',retained_alternative_ids=['repair','hold'])
    wa=dict(source_option_ids=['repair','hold'],review_option_ids=['repair'],route='REPAIR')
    return rp,d,pl,wa

class SelectionTests(unittest.TestCase):
    def test_repair(self):
        self.assertEqual(select_candidate(*fields())['candidate_id'],'repair')
    def test_same_field_hold(self):
        r,d,p,w=fields();w['route']='HOLD'
        self.assertEqual(select_candidate(r,d,p,w)['candidate_id'],'hold')
    def test_prior_selection(self):
        r,d,p,w=fields();r['selected_candidate_id']='hold'
        with self.assertRaises(Conflict):select_candidate(r,d,p,w)
    def test_veto(self):
        r,d,p,w=fields();p['veto_excluded_option_ids']=['repair']
        with self.assertRaises(Missing):select_candidate(r,d,p,w)
    def test_constraint(self):
        r,d,p,w=fields();r['admissible_candidate_ids']=['hold']
        with self.assertRaises(Conflict):select_candidate(r,d,p,w)
    def test_identity(self):
        r,d,p,w=fields();d['options'][0]['description_digest']='forged'
        with self.assertRaises(Conflict):select_candidate(r,d,p,w)
    def test_quarantine(self):
        r,d,p,w=fields();w['route']='QUARANTINE'
        with self.assertRaises(Conflict):select_candidate(r,d,p,w)
    def test_escalate(self):
        r,d,p,w=fields();w['route']='ESCALATE'
        with self.assertRaises(Missing):select_candidate(r,d,p,w)
    def test_missing_review(self):
        r,d,p,w=fields();w['review_option_ids']=[]
        with self.assertRaises(Missing):select_candidate(r,d,p,w)
    def test_ambiguous_reobserve(self):
        r,d,p,w=fields();r['candidates'][0]['candidate_type']='reobserve';r['candidates'][1]['candidate_type']='reobserve'
        w.update(route='REOBSERVE',review_option_ids=['repair','hold'])
        with self.assertRaises(Missing):select_candidate(r,d,p,w)
    def test_assessment_cannot_select(self):
        with self.assertRaises(Conflict):validate_assessment({'selected_candidate_id':'repair'},['repair'])
if __name__=='__main__':unittest.main()
