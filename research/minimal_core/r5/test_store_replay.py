"""Synthetic unit tests of R5 policy; original kernel tests are a separate runner."""
from copy import deepcopy
from dataclasses import replace
from types import SimpleNamespace
from hashlib import sha256
import json
import unittest
from store_replay import (StoreTrace, audit_store, STEMS, debts, seal, InitRequest,
                          PASS, BLOCKED, NO_DATA)
from typed_handoff_adapter import Backend


def fixture(stem='verify', correction=False, reobservation=False):
    edge=next(k for k,v in STEMS.items() if v==stem)
    sd,ed,cd,rd=(stem+'_state_digest',stem+'_event_digest',stem+'_store_commit_digest',stem+'_apply_result_digest')
    pred,dest='predecessor_'+sd,'result_'+sd
    def hash_without(p,k):return sha256(seal({a:v for a,v in p.items() if a!=k})).hexdigest()
    sdg=lambda p:hash_without(p,sd)
    edg=lambda p:hash_without(p,ed)
    cdg=lambda p:hash_without(p,cd)
    rdg=lambda p:hash_without(p,rd)
    phases={'observe':('bind','scope','collect','trace','assess','compare','commit'),
            'verify':('bind','criterion','challenge','corroborate','adjudicate','commit'),
            'learn':('bind','abstract','challenge','delta','middle_way_gate','commit')}[stem]
    source={'current_phase':'commit','updated_at_ms':10,'lineage_id':'L','mission_contract_digest':'M',
            'corrective_action_required':correction,'reobservation_required':reobservation}
    source_arg={'observe':'act_state','verify':'observe_state','learn':'verify_state'}[stem]
    def genesis(**a):
        s=a[source_arg]
        x={'version':'fixture-state',stem+'_id':a[stem+'_id'],'lineage_id':s['lineage_id'],
           'mission_contract_digest':s['mission_contract_digest'],'current_phase':'bind','event_index':0,
           'updated_at_ms':a['now_ms'],'event_history':[],'processed_event_digests':[],pred:'',
           'source_fixture_digest':'source','non_authority':{'authority_granted':False},'boundary':{},
           'verification_criterion_digest':'criterion','route':'PENDING','fixture_payload':{},
           'source_corrective_action_required':correction,'source_reobservation_required':reobservation,
           'corrective_action_required':False,'reobservation_required':reobservation,
           'learning_debt_discharged':False,'replan_required':False,'active_now':False}
        if stem=='observe':x['verification_required']=True
        x[sd]=sdg(x);return x
    def validate(s):
        return [] if s[sd]==sdg(s) and s['current_phase'] in phases and s['active_now'] is False else ['invalid_fixture_state']
    def build(*,state,target_phase,artifact_digest,payload,now_ms):
        e={'version':'fixture-event',stem+'_id':state[stem+'_id'],'lineage_id':state['lineage_id'],
           'expected_'+sd:state[sd],'source_phase':state['current_phase'],'target_phase':target_phase,
           'event_index':state['event_index']+1,'artifact_digest':artifact_digest,'payload':deepcopy(payload),
           'created_at_ms':now_ms,'non_authority':deepcopy(state['non_authority'])}
        e[ed]=edg(e);return e
    def apply(s,e):
        a=deepcopy(s);a[pred]=s[sd];a['current_phase']=e['target_phase'];a['event_index']=e['event_index'];a['updated_at_ms']=e['created_at_ms']
        a['fixture_payload']=deepcopy(e['payload']);a['event_history'].append({k:e[k] for k in ('event_index','source_phase','target_phase','artifact_digest',ed,'created_at_ms')});a['processed_event_digests'].append(e[ed])
        if a['current_phase']=='commit':
            a['route']='LEARNING_HOLD' if stem=='learn' else 'FIXTURE_COMMITTED'
            if stem=='learn':a.update(learning_debt_discharged=True,replan_required=True)
        a[sd]=sdg(a)
        r={'version':'fixture-result','status':'APPLIED',ed:e[ed],pred:s[sd],dest:a[sd],'state':a,'errors':[]};r[rd]=rdg(r);return r
    args={stem+'_id':'fixture','now_ms':11};s=genesis(**args,**{source_arg:source});initial=s
    cs=[];previous=''
    for j,p in enumerate(phases[1:],1):
        e=build(state=s,target_phase=p,artifact_digest='fixture-'+p,payload={'value':j},now_ms=11+j)
        a=apply(s,e)['state'];c={'version':'fixture-store','commit_index':j,'predecessor_commit_digest':previous,pred:s[sd],dest:a[sd],'event':e};c[cd]=cdg(c);cs.append(seal(c));previous=c[cd];s=a
    b=Backend({edge[0]:lambda x:[],edge[1]:validate},{edge[1]:genesis},'synthetic_only',handoff=lambda *x:SimpleNamespace(status=PASS,issues=()))
    api=SimpleNamespace(phases=phases,version='fixture-store',state_version='fixture-state',event_version='fixture-event',result_version='fixture-result',build=build,apply=apply,validate=validate,state_digest=sdg,event_digest=edg,result_digest=rdg,commit_digest=cdg)
    q=StoreTrace(InitRequest(*edge,seal(source),seal(initial),seal(args)),tuple(cs),seal(s));return q,b,api


def change_record(q,api,stem,index,change,rehash=True):
    rows=list(q.commits);c=json.loads(rows[index]);change(c)
    if rehash:c[stem+'_store_commit_digest']=api.commit_digest(c)
    rows[index]=seal(c);return replace(q,commits=tuple(rows))


class StoreTests(unittest.TestCase):
    def test_all_three(self):
        for stem in STEMS.values():
            with self.subTest(stem=stem):
                q,b,a=fixture(stem);r=audit_store(q,b,a);self.assertEqual(r.status,PASS,r);self.assertEqual(r.checked_steps,len(a.phases)-1);self.assertEqual(r.admission_status,NO_DATA);self.assertFalse(r.authority_granted)
    def test_determinism(self):
        q,b,a=fixture();self.assertEqual(audit_store(q,b,a),audit_store(q,b,a))
    def test_missing_ledger(self):
        q,b,a=fixture();r=audit_store(replace(q,commits=None),b,a);self.assertEqual((r.status,r.checked_steps),(NO_DATA,0))
    def test_missing_snapshot(self):
        q,b,a=fixture();r=audit_store(replace(q,snapshot=None),b,a);self.assertEqual((r.status,r.checked_steps),(NO_DATA,5))
    def test_missing_middle(self):
        q,b,a=fixture();r=audit_store(replace(q,commits=(q.commits[0],None,*q.commits[2:])),b,a);self.assertEqual((r.status,r.checked_steps),(NO_DATA,1))
    def test_missing_suffix(self):
        q,b,a=fixture();r=audit_store(replace(q,commits=q.commits[:2]),b,a);self.assertEqual((r.status,r.checked_steps),(NO_DATA,2))
    def test_invalid_snapshot_even_with_missing_ledger(self):
        q,b,a=fixture();f=json.loads(q.snapshot);f['fixture_payload']={'changed':True};r=audit_store(replace(q,snapshot=seal(f),commits=None),b,a);self.assertEqual(r.status,BLOCKED)
    def test_resealed_snapshot(self):
        q,b,a=fixture();f=json.loads(q.snapshot);f['fixture_payload']={'changed':True};f['verify_state_digest']=a.state_digest(f);self.assertEqual(a.validate(f),[]);r=audit_store(replace(q,snapshot=seal(f)),b,a);self.assertIn('snapshot_not_full_replay_image',r.errors)
    def test_source_substitution(self):
        q,b,a=fixture();f=json.loads(q.snapshot);f['verification_criterion_digest']='other';f['verify_state_digest']=a.state_digest(f);r=audit_store(replace(q,snapshot=seal(f)),b,a);self.assertIn('snapshot_source_binding',r.errors)
    def test_resealed_wrong_commit_index(self):
        q,b,a=fixture();r=audit_store(change_record(q,a,'verify',0,lambda c:c.update(commit_index=7)),b,a);self.assertIn('commit_index:1',r.errors)
    def test_boolean_commit_index(self):
        q,b,a=fixture();r=audit_store(change_record(q,a,'verify',0,lambda c:c.update(commit_index=True)),b,a);self.assertEqual(r.status,BLOCKED)
    def test_digest_corruption(self):
        q,b,a=fixture();r=audit_store(change_record(q,a,'verify',0,lambda c:c.update(result_verify_state_digest='wrong'),False),b,a);self.assertIn('commit_digest:1',r.errors)
    def test_resealed_bad_result(self):
        q,b,a=fixture();r=audit_store(change_record(q,a,'verify',0,lambda c:c.update(result_verify_state_digest='wrong')),b,a);self.assertIn('result_or_state_binding:1',r.errors)
    def test_known_suffix_error_after_gap(self):
        q,b,a=fixture();q=change_record(q,a,'verify',3,lambda c:c.update(commit_index=99));r=audit_store(replace(q,commits=(q.commits[0],None,*q.commits[2:])),b,a);self.assertEqual(r.status,BLOCKED);self.assertIn('commit_index:4',r.errors)
    def test_bad_nested_digest_after_gap(self):
        q,b,a=fixture();q=change_record(q,a,'verify',3,lambda c:c['event'].update(artifact_digest='tampered'))
        r=audit_store(replace(q,commits=(q.commits[0],None,*q.commits[2:])),b,a)
        self.assertEqual(r.status,BLOCKED);self.assertIn('event_digest:4',r.errors)
    def test_event_version_drift_after_gap(self):
        q,b,a=fixture()
        def change(c):
            c['event']['version']='old';c['event']['verify_event_digest']=a.event_digest(c['event'])
        q=change_record(q,a,'verify',3,change);r=audit_store(replace(q,commits=(q.commits[0],None,*q.commits[2:])),b,a)
        self.assertEqual(r.status,BLOCKED);self.assertIn('event_version:4',r.errors)
    def test_extra_commit(self):
        q,b,a=fixture();r=audit_store(replace(q,commits=q.commits+(q.commits[-1],)),b,a);self.assertIn('extra_commit_packets',r.errors)
    def test_reordered_commits(self):
        q,b,a=fixture();r=audit_store(replace(q,commits=(q.commits[1],q.commits[0],*q.commits[2:])),b,a);self.assertEqual(r.status,BLOCKED)
    def test_missing_event_payload(self):
        q,b,a=fixture();q=change_record(q,a,'verify',0,lambda c:c['event'].pop('payload'));r=audit_store(replace(q,commits=q.commits[:1]),b,a);self.assertEqual(r.status,NO_DATA);self.assertIn('event_fields_missing:payload',r.missing)
    def test_resealed_event_extra_field(self):
        q,b,a=fixture();defect=lambda e:e.update(extra=True)
        def change(c):defect(c['event']);c['event']['verify_event_digest']=a.event_digest(c['event'])
        r=audit_store(change_record(q,a,'verify',0,change),b,a);self.assertIn('event_schema:1',r.errors)
    def test_history_prefix_disagrees(self):
        q,b,a=fixture();f=json.loads(q.snapshot);f['event_history'][0]['artifact_digest']='other';f['verify_state_digest']=a.state_digest(f);r=audit_store(replace(q,snapshot=seal(f),commits=q.commits[:1]),b,a);self.assertIn('snapshot_history_prefix:1',r.errors)
    def test_noncanonical_json(self):
        q,b,a=fixture();r=audit_store(replace(q,commits=(b' '+q.commits[0],*q.commits[1:])),b,a);self.assertEqual(r.status,BLOCKED)
    def test_mutating_backend(self):
        q,b,a=fixture();orig=a.build
        def mutate(**kw):r=orig(**kw);kw['state']['fixture_payload']['changed']=True;return r
        a.build=mutate;r=audit_store(q,b,a);self.assertIn('builder_mutated_input',r.errors)
    def test_missing_original_bridge(self):
        q,b,a=fixture();r=audit_store(q,replace(b,handoff=None),a);self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,5)
    def test_hold_preserves_source_correction(self):
        q,b,a=fixture('learn',correction=True);r=audit_store(q,b,a);self.assertEqual(r.status,PASS);self.assertIn('correction',r.open_debts);self.assertIn('replan',r.open_debts)
    def test_hold_preserves_source_reobservation(self):
        q,b,a=fixture('learn',reobservation=True);r=audit_store(q,b,a);self.assertEqual(r.status,PASS);self.assertIn('reobservation',r.open_debts)
    def test_no_effectful_edge(self):
        q,b,a=fixture();r=audit_store(replace(q,initial=replace(q.initial,target_os='ActOS')),b,a);self.assertEqual(r.status,NO_DATA);self.assertEqual(r.checked_steps,0)
    def test_partial_debts_not_closed(self):
        q,b,a=fixture('learn',correction=True);r=audit_store(replace(q,commits=q.commits[:1]),b,a);self.assertIn('correction',r.open_debts);self.assertIn('learning',r.open_debts);self.assertIn('trace_unresolved',r.open_debts)

if __name__=='__main__':unittest.main(verbosity=2)
