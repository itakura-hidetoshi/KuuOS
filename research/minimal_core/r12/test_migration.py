"""R12: actual old R2 DB, exact archive and new-domain replay.
All keys, data, effect records and authority assumptions are synthetic fixtures.
"""
from __future__ import annotations
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing
from dataclasses import replace
from hashlib import sha256
from pathlib import Path
from unittest.mock import patch
import json,sqlite3,tempfile,unittest
import migration as a
from migration import old,new,Scope,Receipt,ROLES,canonical,digest,MigrationError
from test_minimal_core import Fixture

OLD_KEYS={r:sha256(('R12 old fixture '+r).encode()).digest() for r in ROLES.values()}
NEW_KEYS={r:sha256(('R12 new fixture '+r).encode()).digest() for r in ROLES.values()}
MIG_KEY=sha256(b'R12 migration fixture key').digest()

def setup_cycle(core,mod,keys,s,stop='learn',*,obs='MATCHED',verdict='PASSED',nonce='n1',invocation='i1',accept_stop=True):
    f=Fixture();f.scope=s;f.core=mod.Core(s,f.records.get,lambda:10);rows={}
    for kind,b in f.bodies(obs=obs,verdict=verdict).items():
        if kind=='capability':b.update(nonce=nonce,invocation=invocation)
        if kind in ('host','observe'):b['invocation']=invocation
        r=f.packet(kind,f.bind(kind,b));e=mod.sign(r,keys[r.issuer]);rows[kind]=(r,e)
        core.register(e)
        if kind==stop and not accept_stop:return rows
        q=core.submit(s,r.parent,r.ref)
        if q.status!=mod.PASS:raise AssertionError((kind,q))
        assert f.core.submit(r.parent,r.ref).status==mod.PASS
        if kind==stop:return rows
    raise AssertionError(stop)

class MigrationTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name);self.src=self.root/'old.sqlite';self.dst=self.root/'new.sqlite'
        self.now=10;self.clock=lambda:self.now
        self.legacy=old.DurableCore(self.src,OLD_KEYS,self.clock)
        self.s=Scope('mission-1','context-1',1);self.legacy.provision(self.s)
    def cycle(self,*args,**kw):return setup_cycle(self.legacy,old,OLD_KEYS,self.s,*args,**kw)
    def packet(self):
        img=a.source_image(self.src,OLD_KEYS);checkpoint=digest(img)
        env=a.prepare(self.src,OLD_KEYS,NEW_KEYS,MIG_KEY)
        self.assertEqual(json.loads(env.body)['checkpoint'],checkpoint)
        return img,checkpoint,env
    def destination(self):return new.DurableCore(self.dst,NEW_KEYS,self.clock)
    def import_(self,core,checkpoint,env):
        return a.import_checkpoint(core,env,checkpoint,OLD_KEYS,NEW_KEYS,MIG_KEY)
    def audit(self,core,checkpoint):return a.audit_migration(core,checkpoint,OLD_KEYS,NEW_KEYS,MIG_KEY)
    def migrate(self):
        img,ck,env=self.packet();core=self.destination();q=self.import_(core,ck,env)
        self.assertEqual(q['status'],'CHECKPOINT_IMPORTED_NO_DISPATCH')
        return img,ck,env,core,q
    def move(self,core,tag='one'):
        v=core.view(self.s)
        native=dict(mission=self.s.mission,source_context=self.s.context,source_cycle=1,target_cycle=2,
            source_completion_ref=v.tip,source_completion_evidence='delta')
        for k in ('replan_basis','mission_plan_event_digest','compiler_receipt_digest','dissent_history_digest','verification_witness_digest'):
            native[k]=digest([tag,k])
        t=Scope(self.s.mission,new.successor_context(self.s.mission,2,native['replan_basis'],native['mission_plan_event_digest']),2)
        raw=core.transition_claim(self.s,t,native,1,100)
        env=new.sign_transition(raw,NEW_KEYS['mission'])
        q=core.advance(env)
        self.assertEqual(q.reason,'SUCCESSOR_COMMITTED_NO_DISPATCH')
        return t,env
    def test_exact_history_archive_and_distinct_signatures(self):
        self.cycle();img,ck,env,core,q=self.migrate()
        self.assertEqual(q['accepted'],10);self.assertEqual(q['retained_receipts'],10)
        audit=self.audit(core,ck);self.assertEqual(audit['archived'],img)
        self.assertEqual(audit['views'],img['views'])
        self.assertFalse(audit['source_cutover_certified'])
        with core._connection() as c:
            for r in img['tables']['receipts']:
                e=core._load(c,r[0]);self.assertEqual(e.receipt.ref,r[0]);self.assertNotEqual(e.tag,r[6])
                self.assertEqual(e.receipt.body.hex(),r[5])
        self.assertEqual(a.source_image(self.src,OLD_KEYS),img)
    def test_pending_archived_not_resigned(self):
        self.cycle('capability',accept_stop=False)
        img,ck,env,core,q=self.migrate()
        self.assertEqual(q['archive_only_receipts'],1)
        ref=img['archived_only_refs'][0]
        self.assertEqual(core.submit(self.s,core.view(self.s).tip,ref).status,new.NO_DATA)
        self.assertEqual(self.audit(core,ck)['archived'],img)
    def test_old_domain_signature_not_accepted(self):
        rows=self.cycle('decision',accept_stop=False);img,ck,env,core,q=self.migrate()
        r,e=rows['decision']
        with self.assertRaisesRegex(new.Conflict,'authentication_failed'):
            core.register(new.Envelope(r,e.tag))
    def test_successor_after_migration_preserves_source(self):
        self.cycle();img,ck,env,core,q=self.migrate();t,e=self.move(core)
        self.assertFalse(core.view(self.s).active);self.assertEqual(core.view(t).debts,{'replan'})
        self.assertEqual(core.view(t).counterevidence,{'c1','c2'})
        self.assertEqual(core.advance(e).reason,'REPLAYED_NO_EFFECT')
        self.assertEqual(self.audit(core,ck)['archived'],img)
        # Separate source not frozen: do NOT infer exclusive live authority.
        self.assertFalse(json.loads(env.body)['source_frozen'])
        self.assertEqual(a.source_image(self.src,OLD_KEYS),img)
    def test_reservations_survive_migration_and_new_cycle(self):
        self.cycle();img,ck,env,core,q=self.migrate();t,_=self.move(core)
        rows=setup_cycle(core,new,NEW_KEYS,t,'capability',accept_stop=False)
        r,_=rows['capability']
        self.assertEqual(core.submit(t,r.parent,r.ref).reason,'global_reservation_already_spent')
        self.assertEqual(q['reservations'],1);self.audit(core,ck)
    def test_inherited_correction_blocks_new_effect(self):
        self.cycle(obs='DIVERGENT',verdict='FAILED');_,ck,_,core,_=self.migrate();t,_=self.move(core)
        self.assertEqual(core.view(t).debts,{'replan','correction'})
        rows=setup_cycle(core,new,NEW_KEYS,t,'capability',nonce='n2',invocation='i2',accept_stop=False)
        r,_=rows['capability']
        self.assertEqual(core.submit(t,r.parent,r.ref).reason,'inherited_obligations_unresolved');self.audit(core,ck)
    def late_host(self,rows,core,mod,keys):
        r,_=rows['host'];b=json.loads(r.body)
        b.update(outcome='NO_EFFECT_CONFIRMED',conclusive=True,reconciliation_evidence_digest='late-counterevidence')
        rr=replace(r,body=canonical(b));core.register(mod.sign(rr,keys['host']))
        self.assertEqual(core.submit(self.s,rr.parent,rr.ref).reason,'host_reconciliation_conflict')
        return rr.ref
    def test_existing_host_contradiction_kept(self):
        rows=self.cycle();late=self.late_host(rows,self.legacy,old,OLD_KEYS)
        img,ck,env,core,q=self.migrate();v=core.view(self.s)
        self.assertIn(late,v.conflicting_host_refs);self.assertIn(late,v.counterevidence)
        self.assertTrue({'effect_resolution','observation','verification'}<=v.debts)
        self.assertEqual(q['retained_receipts'],11)
        with self.assertRaisesRegex(new.Conflict,'unresolved_host_reconciliation_conflict'):self.move(core)
    def test_later_ancestor_contradiction_after_migration(self):
        rows=self.cycle();img,ck,env,core,q=self.migrate();t,_=self.move(core)
        late=self.late_host(rows,core,new,NEW_KEYS)
        self.assertIn(late,core.view(t).conflicting_host_refs)
        self.assertIn(late,core.view(t).counterevidence)
        self.assertIn('effect_resolution',core.view(t).debts)
        self.assertEqual(self.audit(core,ck)['archived'],img)
    def test_revoked_role_stays_revoked(self):
        self.cycle('decision');self.legacy.revoke_role('plural')
        _,ck,_,core,_=self.migrate()
        r=Receipt('plural','plural',self.s,core.view(self.s).tip,canonical({}))
        core.register(new.sign(r,NEW_KEYS['plural']))
        self.assertEqual(core.submit(self.s,r.parent,r.ref).reason,'issuer_revoked')
        self.audit(core,ck)
    def test_bad_signature_rejected(self):
        self.cycle();_,ck,env=self.packet();core=self.destination()
        with self.assertRaisesRegex(MigrationError,'migration_signature'):self.import_(core,ck,replace(env,tag='0'*64))
        self.assertEqual(self.import_(core,ck,env)['status'],'CHECKPOINT_IMPORTED_NO_DISPATCH')
    def test_wrong_pinned_checkpoint_rejected(self):
        self.cycle();_,ck,env=self.packet()
        with self.assertRaisesRegex(MigrationError,'migration_checkpoint_mismatch'):self.import_(self.destination(),'0'*64,env)
    def test_corrupt_original_signature_rejected_even_unaccepted(self):
        self.cycle('decision',accept_stop=False)
        with closing(sqlite3.connect(self.src)) as c,c:
            c.execute('DROP TRIGGER no_update_receipts');c.execute("UPDATE receipts SET tag='bad'")
        with self.assertRaises(old.IntegrityError):a.prepare(self.src,OLD_KEYS,NEW_KEYS,MIG_KEY)
    def test_resigned_tampered_archive_fails_native_replay(self):
        self.cycle();_,ck,env=self.packet()
        p=json.loads(env.body);p['archive']['views'][next(iter(p['archive']['views']))]['debts']=[]
        p['checkpoint']=digest(p['archive']);raw=canonical(p)
        with self.assertRaisesRegex(MigrationError,'archive_exact_replay_image'):
            self.import_(self.destination(),p['checkpoint'],a.MigrationEnvelope(raw,a.tag(MIG_KEY,raw)))
    def test_nonempty_target_no_partial_import(self):
        self.cycle();_,ck,env=self.packet();core=self.destination();s=Scope('other','ctx',1);core.provision(s)
        with self.assertRaisesRegex(MigrationError,'target_not_empty'):self.import_(core,ck,env)
        self.assertEqual(core.view(s).history,())
        with self.assertRaises(new.Missing):core.view(self.s)
    def test_injected_failure_rolls_back_import(self):
        self.cycle();_,ck,env=self.packet();core=self.destination()
        with patch.object(a,'_verify_target',side_effect=MigrationError('injected')):
            with self.assertRaisesRegex(MigrationError,'injected'):self.import_(core,ck,env)
        with core._connection() as c:
            self.assertTrue(all(c.execute('SELECT count(*) FROM '+t).fetchone()[0]==0 for t in a.ORDER[1:]))
        self.assertEqual(self.import_(core,ck,env)['status'],'CHECKPOINT_IMPORTED_NO_DISPATCH')
    def test_concurrent_identical_imports(self):
        self.cycle();_,ck,env=self.packet();core=self.destination()
        with ThreadPoolExecutor(max_workers=4) as pool:
            rows=list(pool.map(lambda _:self.import_(core,ck,env)['status'],range(8)))
        self.assertEqual(rows.count('CHECKPOINT_IMPORTED_NO_DISPATCH'),1)
        self.assertEqual(rows.count('REPLAYED_NO_EFFECT'),7)
        self.audit(core,ck)
    def test_different_checkpoint_not_reimported(self):
        self.cycle('decision');img,ck,env,core,q=self.migrate()
        self.legacy.revoke_role('host');_,ck2,e2=self.packet();self.assertNotEqual(ck,ck2)
        with self.assertRaisesRegex(MigrationError,'different_checkpoint_already_imported'):self.import_(core,ck2,e2)
        self.audit(core,ck)
    def test_archive_append_only_and_tamper_detected(self):
        self.cycle();_,ck,_,core,_=self.migrate()
        with core._connection() as c:
            with self.assertRaises(sqlite3.IntegrityError):c.execute('DELETE FROM migration_checkpoint')
        with closing(sqlite3.connect(self.dst)) as c,c:
            c.execute('DROP TRIGGER migration_no_update');c.execute("UPDATE migration_checkpoint SET tag='fake'")
        with self.assertRaisesRegex(MigrationError,'migration_signature'):self.audit(core,ck)
    def test_old_source_missing_never_created(self):
        p=self.root/'missing.sqlite'
        with self.assertRaises(FileNotFoundError):a.prepare(p,OLD_KEYS,NEW_KEYS,MIG_KEY)
        self.assertFalse(p.exists())
    def test_key_domains_are_separated(self):
        with self.assertRaisesRegex(MigrationError,'key_domains_not_distinct'):
            a.prepare(self.src,OLD_KEYS,OLD_KEYS,MIG_KEY)
        with self.assertRaisesRegex(MigrationError,'key_domains_not_distinct'):
            a.prepare(self.src,OLD_KEYS,NEW_KEYS,OLD_KEYS['mission'])
    def test_source_drift_is_visible_not_a_cutover(self):
        self.cycle('decision');img,ck,_,core,_=self.migrate()
        self.legacy.revoke_role('host')
        self.assertNotEqual(digest(a.source_image(self.src,OLD_KEYS)),ck)
        self.assertEqual(self.audit(core,ck)['archived'],img)
        self.assertFalse(self.audit(core,ck)['source_cutover_certified'])
if __name__=='__main__':unittest.main(verbosity=2)
