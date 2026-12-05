"""R2 successor research: actual SQLite transactions, synthetic issuer claims.
Native source verification and production migration are NOT established here.
"""
from concurrent.futures import ProcessPoolExecutor
from contextlib import closing,contextmanager
from dataclasses import replace
from hashlib import sha256
from pathlib import Path
import json,multiprocessing as mp,os,sqlite3,tempfile,unittest
from durable_core_successor import *
from test_minimal_core import Fixture
import durable_core as legacy

KEYS={role:sha256(('synthetic-successor-key:'+role).encode()).digest() for role in ROLES.values()}

def worker(path,env):
    return DurableCore(path,KEYS,lambda:10).advance(env).reason

def crash_worker(path,env,before):
    d=DurableCore(path,KEYS,lambda:10)
    if before:
        @contextmanager
        def interrupted():
            with d._connection() as c:
                c.execute('BEGIN IMMEDIATE')
                yield c
                os._exit(19)
        d._tx=interrupted
    d.advance(env)
    os._exit(17)

class SuccessorTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup)
        self.path=str(Path(self.tmp.name)/'core.db');self.now=10
        self.d=DurableCore(self.path,KEYS,lambda:self.now)
        self.s=Scope('mission-1','context-1',1);self.d.provision(self.s)
    def fixture(self,scope,stop='learn',*,obs='MATCHED',verdict='PASSED',nonce='n1',invocation='i1',local_effect=True,accept_stop=True):
        f=Fixture();f.scope=scope;f.core=Core(scope,f.records.get,lambda:self.now);rows={}
        for k,b in f.bodies(obs=obs,verdict=verdict).items():
            if k=='plan':b['local_effect']=local_effect
            if k=='capability':b.update(nonce=nonce,invocation=invocation)
            if k in ('host','observe'):b['invocation']=invocation
            r=f.packet(k,f.bind(k,b));e=sign(r,KEYS[r.issuer]);rows[k]=(r,e)
            self.d.register(e)
            if k==stop and not accept_stop:return rows
            q=self.d.submit(scope,r.parent,r.ref);self.assertEqual(q.status,PASS,(k,q))
            self.assertEqual(f.core.submit(r.parent,r.ref).status,PASS)
            if k==stop:return rows
        raise AssertionError(stop)
    def claim(self,source,tag='A',*,evidence='delta',expires=100):
        n=dict(mission=source.mission,source_context=source.context,source_cycle=source.cycle,target_cycle=source.cycle+1,
            source_completion_ref=self.d.view(source).tip,source_completion_evidence=evidence)
        for k in ('replan_basis','mission_plan_event_digest','compiler_receipt_digest','dissent_history_digest','verification_witness_digest'):
            n[k]=digest([tag,k])
        target=Scope(source.mission,successor_context(source.mission,source.cycle+1,n['replan_basis'],n['mission_plan_event_digest']),source.cycle+1)
        b=self.d.transition_claim(source,target,n,1,expires)
        return target,sign_transition(b,KEYS['mission'])
    def move(self,source,tag='A',**kw):
        target,e=self.claim(source,tag,**kw);q=self.d.advance(e)
        self.assertEqual(q.reason,'SUCCESSOR_COMMITTED_NO_DISPATCH',q);return target,e
    def test_three_generations_keep_mission_and_history(self):
        self.fixture(self.s);before=self.d.view(self.s);t,e=self.move(self.s)
        self.assertFalse(self.d.view(self.s).active);self.assertTrue(self.d.view(t).active)
        self.assertEqual(self.d.view(self.s).history,before.history);self.assertEqual(t.mission,self.s.mission)
        self.fixture(t,nonce='n2',invocation='i2');u,_=self.move(t,'B')
        v=self.d.view(u);self.assertTrue(v.active);self.assertFalse(self.d.view(t).active)
        self.assertEqual(u.cycle,3);self.assertEqual(len(v.succession_refs),2)
        self.assertEqual(v.debts,{'replan'});self.assertEqual(len(v.inherited_debts),2);self.assertEqual(v.local_debts,frozenset())
        self.assertEqual(v.counterevidence,{'c1','c2'})
        self.assertEqual(DurableCore(self.path,KEYS,lambda:10).view(u),v)
    def test_exact_replay_does_not_create_generation(self):
        self.fixture(self.s);t,e=self.move(self.s)
        v=self.d.view(t);self.assertEqual(self.d.advance(e).reason,'REPLAYED_NO_EFFECT')
        self.assertEqual(self.d.view(t),v)
        with closing(sqlite3.connect(self.path)) as c:self.assertEqual(c.execute('SELECT count(*) FROM successions').fetchone()[0],1)
    def test_competing_successor_rejected(self):
        self.fixture(self.s);t,e=self.claim(self.s);other,a=self.claim(self.s,'B')
        self.assertEqual(self.d.advance(e).status,PASS);self.assertEqual(self.d.advance(a).reason,'historical_scope_no_successor')
        self.assertTrue(self.d.view(t).active)
        with self.assertRaises(Missing):self.d.view(other)
    def test_direct_provision_not_a_replan(self):
        self.fixture(self.s);t,_=self.claim(self.s)
        with self.assertRaisesRegex(Conflict,'mission_successor_requires_authenticated_transition'):self.d.provision(t)
    def test_same_cycle_and_skipped_cycle_rejected(self):
        self.fixture(self.s);t,e=self.claim(self.s);p=json.loads(e.body)
        for cycle in (1,3):
            q={**p,'target':[t.mission,t.context,cycle]}
            with self.assertRaisesRegex(Conflict,'same_mission_adjacent_cycle_required'):sign_transition(canonical(q),KEYS['mission'])
    def test_cross_mission_rejected(self):
        self.fixture(self.s);t,e=self.claim(self.s);p=json.loads(e.body);p['target'][0]='different'
        with self.assertRaisesRegex(Conflict,'same_mission_adjacent_cycle_required'):sign_transition(canonical(p),KEYS['mission'])
    def test_wrong_target_context_rejected(self):
        self.fixture(self.s);t,e=self.claim(self.s);p=json.loads(e.body);p['target'][1]='arbitrary'
        with self.assertRaisesRegex(Conflict,'target_context_binding'):sign_transition(canonical(p),KEYS['mission'])
    def test_unclosed_effect_debt_cannot_transfer(self):
        self.fixture(self.s,'capability')
        with self.assertRaisesRegex(Conflict,'source_cycle_not_closed'):self.claim(self.s)
        self.assertIn('effect_resolution',self.d.view(self.s).debts)
    def test_authenticated_source_image_cannot_be_changed(self):
        self.fixture(self.s);t,e=self.claim(self.s);p=json.loads(e.body);p['source_image']['counterevidence']=[]
        q=self.d.advance(sign_transition(canonical(p),KEYS['mission']))
        self.assertEqual(q.reason,'source_image_changed');self.assertTrue(self.d.view(self.s).active)
    def test_wrong_signature_and_revocation(self):
        self.fixture(self.s);t,e=self.claim(self.s)
        self.assertEqual(self.d.advance(replace(e,tag='bad')).reason,'transition_authentication_failed')
        self.d.revoke_role('mission');self.assertEqual(self.d.advance(e).reason,'issuer_revoked')
    def test_expired_signed_transition(self):
        self.fixture(self.s);t,e=self.claim(self.s,expires=11);self.now=11
        self.assertEqual(self.d.advance(e).reason,'transition_not_current')
    def test_source_completion_binding(self):
        self.fixture(self.s);t,e=self.claim(self.s);p=json.loads(e.body);p['native']['source_completion_ref']='other'
        with self.assertRaises(Conflict):sign_transition(canonical(p),KEYS['mission'])
    def test_historical_replay_but_no_new_admission(self):
        rows=self.fixture(self.s);t,e=self.move(self.s);r,_=rows['learn']
        self.assertEqual(self.d.submit(self.s,r.parent,r.ref).reason,'REPLAYED_NO_EFFECT')
        alt=replace(r,parent=r.ref);self.d.register(sign(alt,KEYS[alt.issuer]))
        self.assertEqual(self.d.submit(self.s,alt.parent,alt.ref).reason,'historical_scope_no_new_admission')
    def test_correction_is_carried_not_discharged_by_replan(self):
        self.fixture(self.s,obs='DIVERGENT',verdict='FAILED');t,_=self.move(self.s)
        v=self.d.view(t);self.assertEqual(v.debts,{'replan','correction'});self.assertEqual(v.local_debts,frozenset())
        self.assertIn('correction',{k for _,k in v.inherited_debts})
        rows=self.fixture(t,'capability',nonce='new',invocation='new',accept_stop=False);r,_=rows['capability']
        self.assertEqual(self.d.submit(t,r.parent,r.ref).reason,'inherited_obligations_unresolved')
        self.assertEqual(self.d.view(t).debts,{'correction','replan'})
    def test_global_reservation_survives_successor(self):
        self.fixture(self.s);t,_=self.move(self.s)
        rows=self.fixture(t,'capability',accept_stop=False);r,_=rows['capability']
        self.assertEqual(self.d.submit(t,r.parent,r.ref).reason,'global_reservation_already_spent')
    def test_late_ancestor_contradiction_propagates(self):
        rows=self.fixture(self.s);t,_=self.move(self.s)
        h,_=rows['host'];b=json.loads(h.body);b.update(outcome='NO_EFFECT_CONFIRMED',conclusive=True,reconciliation_evidence_digest='late-proof')
        q=replace(h,body=canonical(b));self.d.register(sign(q,KEYS['host']))
        self.assertEqual(self.d.submit(self.s,q.parent,q.ref).reason,'host_reconciliation_conflict')
        v=self.d.view(t);self.assertIn(q.ref,v.conflicting_host_refs);self.assertIn(q.ref,v.counterevidence)
        self.assertTrue({'effect_resolution','observation','verification'}<=v.debts)
        r=Receipt('decision','decision',t,v.tip,canonical({'selected':'a','options':['a']}))
        self.d.register(sign(r,KEYS['decision']))
        self.assertEqual(self.d.submit(t,r.parent,r.ref).reason,'unresolved_host_reconciliation_conflict')
    def test_reconciled_no_effect_can_succeed(self):
        rows=self.fixture(self.s,'host',accept_stop=False);h,_=rows['host'];b=json.loads(h.body)
        b.update(outcome='NO_EFFECT_CONFIRMED',conclusive=True,reconciliation_evidence_digest='proof')
        r=replace(h,body=canonical(b));self.d.register(sign(r,KEYS['host']))
        self.assertEqual(self.d.submit(self.s,r.parent,r.ref).reason,'RECONCILED_NO_EFFECT')
        t,_=self.move(self.s,evidence='proof');self.assertEqual(self.d.view(t).debts,{'replan'})
        self.assertTrue(self.d.view(self.s).terminal_no_effect)
    def test_ancestor_obligations_cannot_be_erased_in_signed_claim(self):
        self.fixture(self.s);t,_=self.move(self.s);self.fixture(t,nonce='n2',invocation='i2');u,e=self.claim(t,'B')
        p=json.loads(e.body);p['inherited_debts']=[];p['inherited_counterevidence']=[]
        self.assertEqual(self.d.advance(sign_transition(canonical(p),KEYS['mission'])).reason,'ancestral_obligations_changed')
        self.assertTrue(self.d.view(t).active)
    def test_multiprocess_competing_successors(self):
        self.fixture(self.s);t,e=self.claim(self.s);u,a=self.claim(self.s,'B')
        with ProcessPoolExecutor(max_workers=4,mp_context=mp.get_context('spawn')) as p:
            results=list(p.map(worker,[self.path]*16,[e,a]*8))
        self.assertEqual(results.count('SUCCESSOR_COMMITTED_NO_DISPATCH'),1)
        self.assertEqual(results.count('REPLAYED_NO_EFFECT'),7);self.assertEqual(results.count('historical_scope_no_successor'),8)
        with closing(sqlite3.connect(self.path)) as c:self.assertEqual(c.execute('SELECT count(*) FROM successions').fetchone()[0],1)
    def test_crash_before_commit_then_retry(self):
        self.fixture(self.s);t,e=self.claim(self.s)
        p=mp.get_context('spawn').Process(target=crash_worker,args=(self.path,e,True));p.start();p.join(20)
        self.assertEqual(p.exitcode,19);self.assertTrue(self.d.view(self.s).active)
        self.assertEqual(self.d.advance(e).reason,'SUCCESSOR_COMMITTED_NO_DISPATCH')
    def test_crash_after_commit_then_replay(self):
        self.fixture(self.s);t,e=self.claim(self.s)
        p=mp.get_context('spawn').Process(target=crash_worker,args=(self.path,e,False));p.start();p.join(20)
        self.assertEqual(p.exitcode,17);self.assertTrue(self.d.view(t).active)
        self.assertEqual(self.d.advance(e).reason,'REPLAYED_NO_EFFECT')
    def test_corrupt_transition_fails_closed(self):
        self.fixture(self.s);t,e=self.move(self.s)
        with closing(sqlite3.connect(self.path)) as c,c:
            c.execute('DROP TRIGGER no_update_successions');c.execute("UPDATE successions SET tag='bad'")
        with self.assertRaises(IntegrityError):self.d.view(t)
        with self.assertRaises(IntegrityError):self.d.advance(e)
    def test_corrupt_source_history_fails_closed_on_replay(self):
        self.fixture(self.s);t,e=self.move(self.s)
        with closing(sqlite3.connect(self.path)) as c,c:
            c.execute('DROP TRIGGER no_update_receipts');c.execute("UPDATE receipts SET tag='bad' WHERE kind='learn'")
        with self.assertRaises(IntegrityError):self.d.advance(e)
    def test_missing_succession_attempt_detected(self):
        self.fixture(self.s);t,e=self.move(self.s)
        with closing(sqlite3.connect(self.path)) as c,c:
            c.execute('DROP TRIGGER no_delete_succession_attempts');c.execute('DELETE FROM succession_attempts')
        with self.assertRaisesRegex(IntegrityError,'unlogged_succession'):self.d.view(t)
    def test_legacy_database_not_silently_migrated(self):
        p=str(Path(self.tmp.name)/'legacy.db');d=legacy.DurableCore(p,KEYS,lambda:10);d.provision(self.s)
        with closing(sqlite3.connect(p)) as c:before=c.execute('SELECT name,sql FROM sqlite_master ORDER BY name').fetchall()
        with self.assertRaisesRegex(IntegrityError,'policy_mismatch'):DurableCore(p,KEYS,lambda:10)
        with closing(sqlite3.connect(p)) as c:after=c.execute('SELECT name,sql FROM sqlite_master ORDER BY name').fetchall()
        self.assertEqual(before,after);self.assertEqual(d.view(self.s).history,())
    def test_old_policy_signature_not_accepted_in_new_domain(self):
        r=Receipt('decision','decision',self.s,self.d.view(self.s).tip,canonical({'selected':'a','options':['a']}))
        with self.assertRaisesRegex(Conflict,'authentication_failed'):self.d.register(legacy.sign(r,KEYS['decision']))
if __name__=='__main__':unittest.main(verbosity=2)
