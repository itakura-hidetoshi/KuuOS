import multiprocessing as mp
from concurrent.futures import ProcessPoolExecutor
from dataclasses import replace
from contextlib import closing
from hashlib import sha256
from pathlib import Path
import os
import sqlite3
import tempfile
import unittest
from durable_core_successor import *
from test_minimal_core import Fixture

# Deterministic TEST ONLY keys; production keys must be secret and independently issued.
KEYS={role:sha256(('synthetic-test-key:'+role).encode()).digest() for role in ROLES.values()}

def worker(path,scope,parent,ref):
    return DurableCore(path,KEYS,lambda:10).submit(scope,parent,ref).reason

def crash_after_commit(path,scope,parent,ref):
    DurableCore(path,KEYS,lambda:10).submit(scope,parent,ref)
    os._exit(17)

def crash_uncommitted(path,scope,parent,ref):
    # Test fault injection at the transaction boundary (not a real host effect).
    d=DurableCore(path,KEYS,lambda:10)
    with d._tx() as c:
        sid=d._sid(c,scope)
        c.execute('INSERT INTO accepted(scope,ref,parent,at_ms,reason) VALUES (?,?,?,?,?)',(sid,ref,parent,10,'RESERVED_NO_DISPATCH'))
        c.execute('INSERT INTO reservations VALUES (?,?,?,?)',('n1','i1',sid,ref))
        os._exit(19)

class DurableTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory(); self.addCleanup(self.tmp.cleanup)
        self.path=str(Path(self.tmp.name)/'core.db'); self.now=10
        self.d=DurableCore(self.path,KEYS,lambda:self.now)
        self.s=Scope('mission-1','context-1',1); self.d.provision(self.s)
    def prepare(self,kind,stop=None,scope=None,mutate=None,route='ENDORSE',obs='MATCHED',verdict='PASSED'):
        # R1 fixture generates proposal only; R2 independently verifies every admission.
        s=scope or self.s; f=Fixture(); f.scope=s; f.core=Core(s,f.records.get,lambda:self.now)
        bodies=f.bodies(route,obs,verdict)
        for k,b in bodies.items():
            if mutate and k in mutate: b.update(mutate[k])
            b=f.bind(k,b)
            r=f.packet(k,b); e=sign(r,KEYS[r.issuer])
            if k==kind: return r,e,b
            self.d.register(e); out=self.d.submit(s,r.parent,r.ref)
            self.assertEqual(out.status,PASS,(k,out))
            self.assertEqual(f.core.submit(r.parent,r.ref).status,PASS)
        raise AssertionError(kind)
    def accept(self,r,e):
        self.d.register(e); return self.d.submit(r.scope,r.parent,r.ref)
    def packet(self,kind,b,parent=None,scope=None):
        s=scope or self.s; r=Receipt(kind,ROLES[kind],s,parent or self.d.view(s).tip,canonical(b)); return r,sign(r,KEYS[r.issuer])
    def cap(self,**kw): return self.prepare('capability',**kw)
    def test_valid_full_replay_after_restart(self):
        r,e,_=self.prepare('learn'); self.assertEqual(self.accept(r,e).status,PASS)
        view=self.d.view(self.s); self.assertEqual(len(view.history),10); self.assertEqual(view.debts,{'replan'}); self.assertEqual(view.counterevidence,{'c1','c2'})
        self.now=100; new=DurableCore(self.path,KEYS,lambda:self.now)
        self.assertEqual(new.view(self.s),view); self.assertEqual(new.submit(self.s,r.parent,r.ref).reason,'REPLAYED_NO_EFFECT')
        self.assertEqual(len(new.attempts()),11)
    def test_rehash_cannot_reuse_signature(self):
        r,e,b=self.prepare('decision'); forged=replace(r,body=canonical({**b,'selected':'b'}))
        with self.assertRaisesRegex(Conflict,'authentication_failed'): self.d.register(Envelope(forged,e.tag))
        self.assertEqual(self.d.submit(self.s,r.parent,forged.ref).status,NO_DATA)
    def test_role_key_mismatch(self):
        r,e,_=self.prepare('decision')
        with self.assertRaisesRegex(Conflict,'authentication_failed'): self.d.register(sign(r,KEYS['host']))
    def test_cross_scope_signature_mutation(self):
        r,e,_=self.prepare('decision'); s=Scope('another','context-1',1); self.d.provision(s)
        with self.assertRaisesRegex(Conflict,'authentication_failed'): self.d.register(Envelope(replace(r,scope=s),e.tag))
    def test_cross_scope_receipt(self):
        r,e,_=self.prepare('decision'); self.d.register(e); s=Scope('other','ctx',1); self.d.provision(s)
        self.assertEqual(self.d.submit(s,self.d.view(s).tip,r.ref).reason,'scope')
    def test_keyring_mismatch_on_reopen(self):
        with self.assertRaisesRegex(IntegrityError,'keyring_mismatch'): DurableCore(self.path,{**KEYS,'host':b'a'*32},lambda:10)
    def test_revocation_after_registration(self):
        r,e,_=self.cap(); self.d.register(e); self.d.revoke_role('authorization')
        self.assertEqual(self.d.submit(self.s,r.parent,r.ref).reason,'issuer_revoked'); self.assertFalse(self.d.view(self.s).debts)
    def test_revocation_does_not_erase_history(self):
        r,e,_=self.cap(); self.assertEqual(self.accept(r,e).status,PASS); before=self.d.view(self.s)
        self.d.revoke_role('authorization'); self.now=100
        self.assertEqual(self.d.view(self.s),before); self.assertEqual(self.d.submit(self.s,r.parent,r.ref).reason,'REPLAYED_NO_EFFECT')
    def test_expiration_after_registration(self):
        r,e,_=self.cap(); self.d.register(e); self.now=20
        self.assertEqual(self.d.submit(self.s,r.parent,r.ref).reason,'authorization_time')
    def test_clock_regression(self):
        r,e,_=self.prepare('decision'); self.accept(r,e); self.now=9
        with self.assertRaisesRegex(IntegrityError,'clock_regression'): self.d.submit(self.s,r.parent,r.ref)
    def test_no_data_then_success_attempt_prefix(self):
        r,e,_=self.prepare('decision'); self.assertEqual(self.d.submit(self.s,r.parent,r.ref).status,NO_DATA)
        before=self.d.attempts(); self.assertEqual(self.accept(r,e).status,PASS); self.assertEqual(self.d.attempts()[:1],before)
    def test_stale_tip_after_competing_admission(self):
        r,e,b=self.prepare('decision'); alt=replace(r,body=canonical({**b,'selected':'b'})); self.d.register(sign(alt,KEYS[alt.issuer])); self.accept(r,e)
        self.assertEqual(self.d.submit(self.s,r.parent,alt.ref).reason,'stale_tip')
    def test_multiprocess_reservation(self):
        r,e,b=self.cap(); self.d.register(e)
        alt=replace(r,body=canonical({**b,'invocation':'i2'})); self.d.register(sign(alt,KEYS[alt.issuer]))
        with ProcessPoolExecutor(max_workers=8,mp_context=mp.get_context('spawn')) as pool:
            futures=[pool.submit(worker,self.path,self.s,x.parent,x.ref) for x in [r,alt]*24]
            results=[f.result(timeout=30) for f in futures]
        self.assertEqual(results.count('RESERVED_NO_DISPATCH'),1)
        self.assertEqual(len(self.d.view(self.s).history),6)
        self.assertEqual(len(self.d.attempts()),53)
        with closing(sqlite3.connect(self.path)) as c, c: self.assertEqual(c.execute('SELECT count(*) FROM reservations').fetchone()[0],1)
    def test_nonce_and_invocation_shared_across_scopes(self):
        r,e,_=self.cap(); self.accept(r,e)
        for idx,changes in [(2,{'invocation':'i2'}),(3,{'nonce':'n3'})]:
            s=Scope(f'other-{idx}','context',idx); self.d.provision(s); x,y,_=self.cap(scope=s,mutate={'capability':changes})
            self.assertEqual(self.accept(x,y).reason,'global_reservation_already_spent')
    def test_crash_after_commit_then_replay(self):
        r,e,_=self.cap(); self.d.register(e); ctx=mp.get_context('spawn'); p=ctx.Process(target=crash_after_commit,args=(self.path,self.s,r.parent,r.ref)); p.start(); p.join(20)
        self.assertEqual(p.exitcode,17); new=DurableCore(self.path,KEYS,lambda:10)
        self.assertEqual(new.submit(self.s,r.parent,r.ref).reason,'REPLAYED_NO_EFFECT'); self.assertEqual(new.view(self.s).debts,{'effect_resolution','observation','verification'})
    def test_crash_before_commit_rolls_back_all(self):
        r,e,_=self.cap(); self.d.register(e); before=self.d.view(self.s); ctx=mp.get_context('spawn'); p=ctx.Process(target=crash_uncommitted,args=(self.path,self.s,r.parent,r.ref)); p.start(); p.join(20)
        self.assertEqual(p.exitcode,19); self.assertEqual(self.d.view(self.s),before); self.assertEqual(self.d.submit(self.s,r.parent,r.ref).reason,'RESERVED_NO_DISPATCH')
    def test_unknown_outcome_then_definitive_no_effect(self):
        r,e,b=self.prepare('host'); unknown=replace(r,body=canonical({**b,'outcome':'UNKNOWN'})); self.assertEqual(self.accept(unknown,sign(unknown,KEYS['host'])).status,NO_DATA)
        self.assertEqual(self.d.view(self.s).debts,{'effect_resolution','observation','verification'})
        no=replace(r,body=canonical({**b,'outcome':'NO_EFFECT_CONFIRMED','conclusive':True,'reconciliation_evidence_digest':'evidence-no-effect','counterevidence':['c3']})); self.assertEqual(self.accept(no,sign(no,KEYS['host'])).reason,'RECONCILED_NO_EFFECT')
        new=DurableCore(self.path,KEYS,lambda:10); view=new.view(self.s); self.assertTrue(view.terminal_no_effect); self.assertEqual(view.debts,{'replan'}); self.assertEqual(view.counterevidence,{'c1','c3'}); self.assertEqual(new.submit(self.s,no.parent,no.ref).reason,'REPLAYED_NO_EFFECT')
        # New receipt with terminal parent cannot create another effect in this cycle.
        alt=replace(r,parent=view.tip); self.d.register(sign(alt,KEYS['host'])); self.assertEqual(new.submit(self.s,view.tip,alt.ref).reason,'cycle_closed_no_effect')
    def test_late_recorded_effect_conflicts_with_no_effect(self):
        r,e,b=self.prepare('host'); no=replace(r,body=canonical({**b,'outcome':'NO_EFFECT_CONFIRMED','conclusive':True,'reconciliation_evidence_digest':'proof'}))
        self.assertEqual(self.accept(no,sign(no,KEYS['host'])).reason,'RECONCILED_NO_EFFECT')
        self.assertEqual(self.accept(r,e).reason,'host_reconciliation_conflict')
        view=DurableCore(self.path,KEYS,lambda:10).view(self.s)
        self.assertEqual(view.tip,no.ref); self.assertEqual(view.conflicting_host_refs,(r.ref,)); self.assertIn(r.ref,view.counterevidence)
        self.assertEqual(view.debts,{'replan','effect_resolution','observation','verification'})
    def test_late_no_effect_conflicts_with_recorded_effect(self):
        r,e,b=self.prepare('host'); self.assertEqual(self.accept(r,e).status,PASS)
        no=replace(r,body=canonical({**b,'outcome':'NO_EFFECT_CONFIRMED','conclusive':True,'reconciliation_evidence_digest':'proof'}))
        self.assertEqual(self.accept(no,sign(no,KEYS['host'])).reason,'host_reconciliation_conflict')
        f=Fixture(); f.through('observe'); o,e2=self.packet('observe',f.core._body('observe'))
        self.assertEqual(self.accept(o,e2).reason,'unresolved_host_reconciliation_conflict')
        self.assertEqual(self.d.view(self.s).tip,r.ref)
    def test_no_effect_requires_conclusive_binding(self):
        r,e,b=self.prepare('host')
        for change,expected in [({'conclusive':False},BLOCKED),({'invocation':'other'},BLOCKED),({'reconciliation_evidence_digest':None},NO_DATA)]:
            x=replace(r,body=canonical({**b,'outcome':'NO_EFFECT_CONFIRMED','conclusive':True,'reconciliation_evidence_digest':'proof',**change})); self.assertEqual(self.accept(x,sign(x,KEYS['host'])).status,expected)
        self.assertIn('effect_resolution',self.d.view(self.s).debts)
    def test_unknown_outcome_then_recorded_effect(self):
        r,e,b=self.prepare('host'); u=replace(r,body=canonical({**b,'outcome':'UNKNOWN'})); self.assertEqual(self.accept(u,sign(u,KEYS['host'])).status,NO_DATA)
        self.assertEqual(self.accept(r,e).status,PASS); self.assertEqual(self.d.view(self.s).debts,{'observation','verification'})
    def test_wa_routes_remain_admissible_without_effect(self):
        for i,(route,change) in enumerate([('REOBSERVE',{'suspected':True}),('REPAIR',{'weakest_lower':49}),('ESCALATE',{'minority':False})],2):
            s=Scope(f'other-{i}','context',i); self.d.provision(s)
            r,e,_=self.prepare('plan',scope=s,route=route,mutate={'wa':change,'plan':{'local_effect':False}})
            self.assertEqual(self.accept(r,e).status,PASS)
    def test_append_only(self):
        r,e,_=self.cap(); self.accept(r,e)
        with self.d._connection() as c:
            for sql in ('DELETE FROM accepted','UPDATE receipts SET tag=\'x\'','DELETE FROM reservations','DELETE FROM attempts','INSERT OR REPLACE INTO meta VALUES (\'policy\',\'fake\')'):
                with self.assertRaisesRegex(sqlite3.IntegrityError,'append_only'): c.execute(sql)
    def test_corrupt_receipt_fails_closed(self):
        r,e,_=self.prepare('decision'); self.accept(r,e)
        with closing(sqlite3.connect(self.path)) as c, c:
            c.execute('DROP TRIGGER no_update_receipts'); c.execute("UPDATE receipts SET tag='bad' WHERE ref=?",(r.ref,))
        with self.assertRaisesRegex(IntegrityError,'stored_receipt_invalid'): self.d.view(self.s)
    def test_corrupt_reservation_fails_closed(self):
        r,e,_=self.cap(); self.accept(r,e)
        with closing(sqlite3.connect(self.path)) as c, c:
            c.execute('DROP TRIGGER no_delete_reservations'); c.execute('DELETE FROM reservations')
        with self.assertRaisesRegex(IntegrityError,'reservation_missing_or_mismatch'): self.d.view(self.s)
    def test_same_mission_cannot_start_new_cycle_or_context(self):
        r,e,_=self.cap(); self.accept(r,e)
        for scope in (Scope(self.s.mission,self.s.context,2),Scope(self.s.mission,'other-context',1)):
            with self.assertRaisesRegex(Conflict,'mission_successor_requires_authenticated_transition'): self.d.provision(scope)
        self.assertIn('effect_resolution',self.d.view(self.s).debts)
    def test_missing_receipt_does_not_hide_stale_tip(self):
        r,e,_=self.prepare('decision'); self.accept(r,e)
        self.assertEqual(self.d.submit(self.s,r.parent,'missing-ref').reason,'stale_tip')
    def test_missing_admission_attempt_fails_closed(self):
        r,e,_=self.prepare('decision'); self.accept(r,e)
        with closing(sqlite3.connect(self.path)) as c, c:
            c.execute('DROP TRIGGER no_delete_attempts'); c.execute('DELETE FROM attempts')
        with self.assertRaisesRegex(IntegrityError,'admission_attempt_mismatch'): self.d.view(self.s)
    def test_corrupt_attempt_fails_closed_on_audit(self):
        r,e,_=self.prepare('decision'); self.accept(r,e)
        with closing(sqlite3.connect(self.path)) as c, c:
            c.execute('DROP TRIGGER no_update_attempts'); c.execute("UPDATE attempts SET reason='fake'")
        with self.assertRaisesRegex(IntegrityError,'attempt_chain_invalid'): self.d.attempts()
        with self.assertRaisesRegex(IntegrityError,'attempt_chain_invalid'): self.d.view(self.s)
        with self.assertRaisesRegex(IntegrityError,'attempt_chain_invalid'): self.d.submit(self.s,r.parent,r.ref)

if __name__=='__main__': unittest.main(verbosity=2)
