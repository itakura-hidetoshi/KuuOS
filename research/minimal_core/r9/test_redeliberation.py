"""Boundary checks for R9 and non-destructive retirement."""
from __future__ import annotations
import json,unittest
from copy import deepcopy
from pathlib import Path
from dataclasses import FrozenInstanceError
from redeliberation import Redeliberation,audit_reentry,steps_for,proposal_for,seal,digest,Conflict,BLOCKED,NO_DATA
from grave_registry import validate_manifest,validate_record,verify_case_coverage,RegistryError,ACTIVE

ROOT=Path(__file__).resolve().parents[3]
def read(path):return json.loads((ROOT/path).read_text(encoding='utf-8'))
def manifest():return read('research/minimal_core/lifecycle/active-r9.json')
def record(i=0):return read(manifest()['records'][i]['path'])

class RedeliberationTests(unittest.TestCase):
    def test_wrong_witness(self):
        z=audit_reentry(None)
        self.assertEqual(z['status'],BLOCKED)
        self.assertFalse(z['execution_permission'])
        self.assertFalse(z['authority_granted'])
        self.assertEqual(z['admission_status'],NO_DATA)

    def test_frozen(self):
        w=Redeliberation(None,None,None,None,None,None)
        with self.assertRaises(FrozenInstanceError):w.proposal=b'x'

    def test_hold_withheld(self):
        c={'rp':{'route':'HOLD'},'mat':{'v01_steps':[],'withheld_template_digests':['a'],'expected_template_digests':['a']}}
        self.assertEqual(steps_for(c),[])

    def test_hold_not_materialized(self):
        c={'rp':{'route':'HOLD'},'mat':{'v01_steps':[{}],'withheld_template_digests':['a'],'expected_template_digests':['a']}}
        with self.assertRaises(Conflict):steps_for(c)

    def test_source_mapping_preserves_step(self):
        c={'rp':{'route':'REPAIR_PLAN_CANDIDATE'},'selected':{'candidate_id':'new-option'},
            'mat':{'materialized_steps':[{'source_replan_candidate_id':'new-option'}],
                'v01_steps':[{'effectful':False,'step_class':'repair','source_option_id':'old','expected_observation_digest':'obs'}]}}
        self.assertEqual(steps_for(c),[{'effectful':False,'step_class':'repair','source_option_id':'new-option','expected_observation_digest':'obs'}])
        self.assertEqual(c['mat']['v01_steps'][0]['source_option_id'],'old')

    def test_restricted_effect_rejected(self):
        c={'rp':{'route':'REPAIR_PLAN_CANDIDATE'},'selected':{'candidate_id':'new-option'},
            'mat':{'materialized_steps':[{'source_replan_candidate_id':'new-option'}],
                'v01_steps':[{'effectful':True,'step_class':'act_candidate','source_option_id':'old'}]}}
        with self.assertRaises(Conflict):steps_for(c)

    def test_wrong_candidate_rejected(self):
        c={'rp':{'route':'REPAIR_PLAN_CANDIDATE'},'selected':{'candidate_id':'new-option'},
            'mat':{'materialized_steps':[{'source_replan_candidate_id':'wrong'}],
                'v01_steps':[{'effectful':False,'step_class':'repair','source_option_id':'old'}]}}
        with self.assertRaises(Conflict):steps_for(c)

class LifecycleTests(unittest.TestCase):
    def test_active_profile(self):
        self.assertEqual(validate_manifest(manifest()),ACTIVE)
        self.assertNotIn('r7',ACTIVE);self.assertNotIn('r8',ACTIVE)

    def test_grave_reentry_rejected(self):
        m=manifest();m['active_suites'].append('r8')
        with self.assertRaisesRegex(RegistryError,'active_profile'):validate_manifest(m)

    def test_deletion_not_permitted(self):
        r=record();r['delete_allowed']=True
        with self.assertRaisesRegex(RegistryError,'grave_boundary'):validate_record(r)

    def test_fade_precedes_grave(self):
        r=record();r['transitions'].reverse()
        with self.assertRaisesRegex(RegistryError,'lifecycle_order'):validate_record(r)

    def test_retained_shared_not_grave(self):
        r=record();r['retained_shared'].append({'path':r['files'][0]['path']})
        with self.assertRaisesRegex(RegistryError,'shared_dependency_retired'):validate_record(r)

    def test_replacement_must_resolve_failure(self):
        r=record();r['failed_cases'][0]['successor_ok']=False
        with self.assertRaisesRegex(RegistryError,'successor_failure_resolution'):validate_record(r)

    def test_r7_failure_evidence_retained(self):
        r=record()
        self.assertEqual(verify_case_coverage(r,read(r['former']['evidence_path']),read(r['successor']['evidence_path'])),(36,38))

    def test_r8_failure_evidence_retained(self):
        r=record(1)
        self.assertEqual(verify_case_coverage(r,read(r['former']['evidence_path']),read(r['successor']['evidence_path'])),(39,43))

    def test_missing_old_case_rejected(self):
        r=record(1);old=read(r['former']['evidence_path']);new=read(r['successor']['evidence_path'])
        new['cases']=[x for x in new['cases'] if x['name']!='missing-compiler']
        with self.assertRaisesRegex(RegistryError,'historical_case_coverage'):verify_case_coverage(r,old,new)

    def test_retirement_scope(self):
        for i in (0,1):
            r=record(i);paths=validate_record(r)
            self.assertEqual(len(paths),3)
            self.assertTrue(r['history_replay_allowed'])
            self.assertFalse(r['active_selection_allowed'])

if __name__=='__main__':unittest.main()
