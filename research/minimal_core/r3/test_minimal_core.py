from concurrent.futures import ThreadPoolExecutor
from itertools import product
from dataclasses import replace
import unittest
from minimal_core import *

class Fixture:
    def __init__(self):
        self.scope=Scope('mission-1','context-1',1); self.records={}; self.now=10
        self.core=Core(self.scope,self.records.get,lambda:self.now)
    def packet(self,kind,body,*,scope=None,issuer=None,parent=None,register=True):
        r=Receipt(kind,issuer or ROLES[kind],scope or self.scope,parent or self.core.tip,canonical(body))
        if register: self.records[r.ref]=r
        return r
    def send(self,kind,body,**kw):
        r=self.packet(kind,body,**kw); return self.core.submit(r.parent,r.ref)
    def bodies(self,route='ENDORSE',obs='MATCHED',verdict='PASSED'):
        return {
          'decision':{'selected':'a','options':['a','b'],'counterevidence':['c1']},
          'plural':{'selected':'a','options':['a','b'],'retained_options':['b'],'stakeholder_digest':'s','veto_appeal_digest':'v','route':'CONSENSUS_CANDIDATE'},
          'wa':{'selected':'a','profiled_options':['a','b'],'retained_options':['b'],'stakeholder_digest':'s','veto_appeal_digest':'v','route':route,'upstream_route':'CONSENSUS_CANDIDATE','all_profiled':True,'retained':True,'identity':True,'stakeholders':True,'veto_appeal':True,'silent_substitution':False,'confirmed':False,'suspected':False,'minority':True,'dissent':True,'wa_lower':90,'weakest_lower':70,'wa_floor':60,'weakest_floor':50},
          'replan':{'phase':'replan','future_only':True,'memory_overwrite':False,'host_license_granted':False},
          'plan':{'selected':'a','route':ROUTES[route],'local_effect':True,'step':'s1','operation':'op1','input_digest':'input','criterion':'criterion','projection':'projection','host_license':'license'},
          'capability':{'step':'s1','operation':'op1','input_digest':'input','criterion':'criterion','projection':'projection','host_license':'license','single_use':True,'license_valid':True,'approval_valid':True,'nonce':'n1','invocation':'i1','issued_at':1,'expires_at':20},
          'host':{'invocation':'i1','operation':'op1','input_digest':'input','criterion':'criterion','outcome':'EFFECT_RECORDED','effect_digest':'effect'},
          'observe':{'invocation':'i1','effect_digest':'effect','criterion':'criterion','evidence_digest':'evidence','quality_digest':'quality','collector':'collector1','verdict':obs,'counterevidence':['c2']},
          'verify':{'criterion':'criterion','evidence_digest':'evidence','challenge_digest':'challenge','corroboration_digest':'corr','adjudication_digest':'adj','assessor':'assessor1','independent':True,'sufficient':True,'provenance_intact':True,'reproducible':True,'criterion_covered':True,'unresolved_conflict':False,'criterion_satisfied':True,'falsifier':False,'verdict':verdict},
          'learn':{'learning_kind':{'PASSED':'reinforcement','FAILED':'repair','INDETERMINATE':'reobservation'}[verdict], 'future_only':True,'active_now':False,'memory_overwrite':False,'scope_widening':False,'invariant_removal':False,'current_cycle_mutation':False,'past_record_mutation':False,'applicability':'apply','reversal':'undo','expiration':'expire','delta_digest':'delta'}}
    def bind(self,kind,body):
        key={'replan':'wa','plan':'wa','capability':'plan','host':'capability','observe':'host','verify':'observe','learn':'verify'}.get(kind)
        if key:
            body=dict(body); body[key+'_ref']=self.core._ref(key)
        return body
    def through(self,stop,*,route='ENDORSE',obs='MATCHED',verdict='PASSED',mods=None):
        for kind,body in self.bodies(route,obs,verdict).items():
            if mods and kind in mods: body.update(mods[kind])
            b=self.bind(kind,body)
            r=self.send(kind,b)
            assert r.status==PASS,(kind,r)
            if kind==stop: return

class Tests(unittest.TestCase):
    def test_full_matched(self):
        f=Fixture(); f.through('learn'); self.assertEqual(f.core.debts,{'replan'}); self.assertEqual(f.core.counterevidence,{'c1','c2'}); self.assertEqual(len(f.core.history),10)
    def test_divergent_repair(self):
        f=Fixture(); f.through('learn',obs='DIVERGENT',verdict='FAILED'); self.assertEqual(f.core.debts,{'correction','replan'})
    def test_conflict_holds_debt(self):
        f=Fixture(); f.through('learn',obs='CONFLICTED',verdict='INDETERMINATE'); self.assertEqual(f.core.debts,{'observation','verification','replan'})
    def test_forged_digest_absent(self):
        f=Fixture(); r=f.packet('decision',f.bodies()['decision'],register=False); self.assertEqual(f.core.submit(r.parent,r.ref).status,NO_DATA); self.assertFalse(f.core.history)
    def test_rehashed_body_wrong_store_key(self):
        f=Fixture(); r=f.packet('decision',f.bodies()['decision']); f.records[r.ref]=replace(r,body=canonical({'selected':'b','options':['a','b']})); self.assertEqual(f.core.submit(r.parent,r.ref).status,BLOCKED)
    def test_wrong_issuer(self):
        f=Fixture(); self.assertEqual(f.send('decision',f.bodies()['decision'],issuer='model').status,BLOCKED)
    def test_scope(self):
        f=Fixture(); self.assertEqual(f.send('decision',f.bodies()['decision'],scope=Scope('other','context-1',1)).status,BLOCKED)
    def test_bypass(self):
        f=Fixture(); f.through('decision'); self.assertEqual(f.send('plan',f.bodies()['plan']).status,BLOCKED)
    def test_missing(self):
        f=Fixture(); b=f.bodies()['decision']; del b['options']; self.assertEqual(f.send('decision',b).status,NO_DATA)
    def test_silent_substitution(self):
        f=Fixture(); f.through('plural'); b=f.bodies()['wa']; b['selected']='b'; self.assertEqual(f.send('wa',b).status,BLOCKED)
    def test_wa_lost_alternative(self):
        f=Fixture(); f.through('plural'); b=f.bodies()['wa']; b['profiled_options']=['a']; self.assertEqual(f.send('wa',b).status,BLOCKED)
    def test_wa_false_harmony(self):
        f=Fixture(); f.through('plural'); b=f.bodies()['wa']; b['minority']=False; self.assertEqual(f.send('wa',b).status,BLOCKED)
    def test_wa_weak_floor(self):
        f=Fixture(); f.through('plural'); b=f.bodies()['wa']; b['weakest_lower']=49; self.assertEqual(f.send('wa',b).status,BLOCKED)
    def test_restricted_effect(self):
        f=Fixture(); f.through('replan',route='REOBSERVE',mods={'wa':{'suspected':True}}); b=f.bind('plan',f.bodies('REOBSERVE')['plan']); self.assertEqual(f.send('plan',b).status,BLOCKED)
    def test_wrong_activation(self):
        f=Fixture(); f.through('wa'); b=f.bind('replan',f.bodies()['replan']); b['wa_ref']='old'; self.assertEqual(f.send('replan',b).status,BLOCKED)
    def test_stale_tip(self):
        f=Fixture(); parent=f.core.tip; f.through('decision'); self.assertEqual(f.send('plural',f.bodies()['plural'],parent=parent).status,BLOCKED)
    def test_expired_cap(self):
        f=Fixture(); f.through('plan'); f.now=20; b=f.bind('capability',f.bodies()['capability']); self.assertEqual(f.send('capability',b).status,BLOCKED); self.assertFalse(f.core.spent)
    def test_wrong_operation(self):
        f=Fixture(); f.through('plan'); b=f.bind('capability',f.bodies()['capability']); b['operation']='other'; self.assertEqual(f.send('capability',b).status,BLOCKED)
    def test_parallel_capability_reserve(self):
        f=Fixture(); f.through('plan'); b=f.bind('capability',f.bodies()['capability']); r=f.packet('capability',b); s=f.packet('capability',{**b,'invocation':'i2'}); before=f.core.history
        with ThreadPoolExecutor(max_workers=8) as pool:
            out=list(pool.map(lambda x:f.core.submit(x.parent,x.ref),[r,s]*20))
        self.assertEqual(sum(x.reason=='RESERVED_NO_DISPATCH' for x in out),1); self.assertEqual(len(f.core.history),len(before)+1); self.assertEqual(f.core.history[:len(before)],before); self.assertEqual(f.core.spent,{'n1'})
    def test_unknown_effect(self):
        f=Fixture(); f.through('capability'); b=f.bind('host',f.bodies()['host']); b['outcome']='UNKNOWN'; self.assertEqual(f.send('host',b).status,NO_DATA); self.assertEqual(f.core.debts,{'effect_resolution','observation','verification'})
    def test_wrong_invocation(self):
        f=Fixture(); f.through('capability'); b=f.bind('host',f.bodies()['host']); b['invocation']='other'; self.assertEqual(f.send('host',b).status,BLOCKED)
    def test_wrong_observation(self):
        f=Fixture(); f.through('host'); b=f.bind('observe',f.bodies()['observe']); b['effect_digest']='other'; self.assertEqual(f.send('observe',b).status,BLOCKED)
    def test_matched_not_verified(self):
        f=Fixture(); f.through('observe'); self.assertEqual(f.core.debts,{'verification'}); b=f.bind('verify',f.bodies()['verify']); b['independent']=False; self.assertEqual(f.send('verify',b).status,BLOCKED)
    def test_same_assessor(self):
        f=Fixture(); f.through('observe'); b=f.bind('verify',f.bodies()['verify']); b['assessor']='collector1'; self.assertEqual(f.send('verify',b).status,BLOCKED)
    def test_falsifier(self):
        f=Fixture(); f.through('observe'); b=f.bind('verify',f.bodies()['verify']); b['falsifier']=True; self.assertEqual(f.send('verify',b).status,BLOCKED)
    def test_failure_learning_kind(self):
        f=Fixture(); f.through('verify',obs='DIVERGENT',verdict='FAILED'); b=f.bind('learn',f.bodies()['learn']); self.assertEqual(f.send('learn',b).status,BLOCKED)
    def test_learning_tamper(self):
        for field in ('active_now','memory_overwrite','scope_widening','invariant_removal','current_cycle_mutation','past_record_mutation'):
            f=Fixture(); f.through('verify'); b=f.bind('learn',f.bodies()['learn']); b[field]=True; self.assertEqual(f.send('learn',b).status,BLOCKED)
    def test_replay_no_effect(self):
        f=Fixture(); f.through('capability'); cap=f.core.tip; parent=f.records[cap].parent; before=f.core.history
        self.assertEqual(f.core.submit(parent,cap).reason,'REPLAYED_NO_EFFECT'); self.assertEqual(f.core.history,before)
    def test_free_candidate_outside_gate(self):
        f=Fixture(); proposals=[{'hypothesis':i,'score':i/100} for i in range(100)]; self.assertEqual(len(proposals),100); self.assertFalse(f.core.history)
    def test_no_data_retry_preserves_attempt(self):
        f=Fixture(); r=f.packet('decision',f.bodies()['decision'],register=False); tip=f.core.tip
        self.assertEqual(f.core.submit(tip,r.ref).status,NO_DATA); first=f.core.attempts
        self.assertFalse(f.core.history); f.records[r.ref]=r
        self.assertEqual(f.core.submit(tip,r.ref).status,PASS); self.assertEqual(f.core.attempts[:1],first)
    def test_blocked_attempt_not_state_transition(self):
        f=Fixture(); f.through('decision'); before=f.core.history; attempts=f.core.attempts
        self.assertEqual(f.send('plan',f.bodies()['plan']).status,BLOCKED)
        self.assertEqual(f.core.history,before); self.assertEqual(f.core.attempts[:-1],attempts)
        self.assertEqual(f.core.attempts[-1].status,BLOCKED)
    def test_non_effectful_observation_plan(self):
        f=Fixture(); f.through('replan',route='REOBSERVE',mods={'wa':{'suspected':True}})
        body={'selected':'a','route':'OBSERVATION_PLAN','local_effect':False}
        self.assertEqual(f.send('plan',f.bind('plan',body)).status,PASS)
        self.assertEqual(f.send('capability',f.bind('capability',f.bodies()['capability'])).status,BLOCKED)
        self.assertFalse(f.core.spent)
    def test_original_source_fragment_witness(self):
        from source_probe import witness
        result=witness()
        self.assertEqual(result['act_validator_errors'],[])
        self.assertFalse(result['host_receipt_present'])
        self.assertEqual(result['observe_constructor_prefix_error'],'source_host_receipt_missing')
    def test_exhaustive_wa_boolean_grid(self):
        # 2^8 synthetic inputs; priority assertions independent of route implementation.
        for plurality,substitute,confirmed,suspected,minority,dissent,wa_ok,weak_ok in product([False,True],repeat=8):
            b=Fixture().bodies()['wa']; b.update(all_profiled=plurality,silent_substitution=substitute,confirmed=confirmed,suspected=suspected,minority=minority,dissent=dissent,wa_lower=60 if wa_ok else 59,weakest_lower=50 if weak_ok else 49)
            result=wa_gate(b)
            self.assertEqual(result=='ENDORSE',plurality and not substitute and not confirmed and not suspected and minority and dissent and wa_ok and weak_ok)
    def test_exhaustive_verify_grid(self):
        # 4 observation verdicts × 2^8 flags × 3 requested verification verdicts.
        count=0
        for obs in ('MATCHED','DIVERGENT','INCONCLUSIVE','CONFLICTED'):
            for flags in product([False,True],repeat=8):
                independent,sufficient,intact,reproducible,covered,conflict,satisfied,falsifier=flags
                admissible=all(flags[:5]) and not conflict and obs in ('MATCHED','DIVERGENT')
                for requested in ('PASSED','FAILED','INDETERMINATE'):
                    f=Fixture(); f.through('observe',obs=obs); b=f.bind('verify',f.bodies()['verify']); b.update(independent=independent,sufficient=sufficient,provenance_intact=intact,reproducible=reproducible,criterion_covered=covered,unresolved_conflict=conflict,criterion_satisfied=satisfied,falsifier=falsifier,verdict=requested)
                    before=f.core.history; r=f.send('verify',b); count+=1
                    correct=(requested=='INDETERMINATE' and not admissible) or (requested=='PASSED' and admissible and obs=='MATCHED' and satisfied and not falsifier) or (requested=='FAILED' and admissible and (obs=='DIVERGENT' or not satisfied or falsifier))
                    self.assertEqual(r.status==PASS,correct)
                    if not correct: self.assertEqual(f.core.history,before)
                    else:
                        self.assertIn('learning',f.core.debts); self.assertEqual('verification' in f.core.debts,not admissible)
        self.assertEqual(count,3072)

if __name__=='__main__': unittest.main(verbosity=2)
