"""R13 native anchor integration using actual pinned original runtime fixtures.
Only build_loop invokes the local historical fixture.success operation.
All replay, issuance, admission and recovery execute with host invocation forbidden.
"""
from __future__ import annotations
from concurrent.futures import ThreadPoolExecutor
from contextlib import closing,contextmanager
from copy import deepcopy
from dataclasses import replace
from hashlib import sha256
from pathlib import Path
from unittest.mock import patch
import argparse,json,sqlite3,sys,tempfile,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from dependency_guard import install,assert_detached
install()
import durable_core_r16 as dc
import native_anchor_r16 as na
from dissent_r16 import r10,construct_successor,seal,unpack,digest
from fixture_support import assessment,prior_policy_hash
from fixture_support import (R8_BLOBS,R7_BLOBS,R5_BLOBS,R6_BLOBS,copy_runtime,
    ENTRY_BLOBS,TREE,PIN,verify_repository,assert_active_imports)
from run_original_closed_loop import build_loop
from test_minimal_core import Fixture

KEYS={role:sha256(('R13 fixture role '+role).encode()).digest() for role in set(dc.ROLES.values())}
NOW=400000
PASS,BLOCKED,NO_DATA=dc.PASS,dc.BLOCKED,dc.NO_DATA

def require(ok,label):
    if not ok:raise AssertionError(label)

def create_db(root,name,clock=lambda:NOW):
    return dc.DurableCore(root/(name+'.sqlite'),KEYS,clock)

def signed_for_test(p):
    # Deliberate hostile trusted-role test fixture; NOT an issuer API.
    b=seal(p);return na.NativeEnvelope(b,na.mac(KEYS['mission'],dc.POLICY_HASH,b))

def abstract_cycle(core,s,stop='learn',*,nonce='abstract-nonce',invocation='abstract-invocation',accept_stop=True):
    core.provision(s)
    f=Fixture();f.scope=s;f.core=dc.Core(s,f.records.get,lambda:NOW)
    for kind,b in f.bodies().items():
        if kind=='capability':b.update(nonce=nonce,invocation=invocation,issued_at=1,expires_at=1000000)
        if kind in ('host','observe'):b['invocation']=invocation
        r=f.packet(kind,f.bind(kind,b));core.register(dc.sign(r,KEYS[r.issuer]))
        if kind==stop and not accept_stop:return r
        q=core.submit(s,r.parent,r.ref)
        require(q.status==PASS,'abstract_fixture:'+repr(q))
        require(f.core.submit(r.parent,r.ref).status==PASS,'abstract_reference_fixture')
        if kind==stop:return r
    raise AssertionError(stop)

def abstract_claim(core,scope,basis,compiler):
    v=core.view(scope)
    n=dict(mission=scope.mission,source_context=scope.context,source_cycle=scope.cycle,
        target_cycle=scope.cycle+1,source_completion_ref=v.tip,source_completion_evidence='delta',
        replan_basis=basis,compiler_receipt_digest=compiler)
    for k in ('mission_plan_event_digest','dissent_history_digest','verification_witness_digest'):
        n[k]=dc.digest(['abstract-fixture',scope.mission,k])
    target=dc.Scope(scope.mission,dc.successor_context(scope.mission,scope.cycle+1,basis,n['mission_plan_event_digest']),scope.cycle+1)
    return dc.sign_transition(core.transition_claim(scope,target,n,1,1000000),KEYS['mission'])

def run(root,repo,profile,sources):
    rows=[];built={}
    def emit(name,status,expected,ok,**details):
        x=dict(name=name,status=status,expected=expected,ok=bool(ok),**details)
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def case(name,fn,expected=PASS):
        try:
            status,details=fn();emit(name,status,expected,status==expected,**details)
        except Exception as exc:emit(name,BLOCKED,expected,False,error=str(exc),traceback=traceback.format_exc())
    def reject(fn,typ,reason):
        try:fn()
        except typ as exc:
            require(reason in str(exc),'unexpected_rejection:'+str(exc))
            return BLOCKED,dict(reason=str(exc))
        raise AssertionError('expected_rejection_missing:'+reason)
    def result(q,status,reason=None):
        require(q['status']==status and q['authority_granted'] is False and q['execution_permission'] is False,
            'unexpected_native_result:'+repr(q))
        if reason is not None:require(reason in q['reason'],'unexpected_native_reason:'+repr(q))
        return dict(result=q)
    trusted={}
    for loop in sources.values():
        c=unpack(loop.first_cycle.contract,'contract')
        trusted[c['mission_id']]=na.source_checkpoint(loop)
    issuer=na.NativeIssuer(dc.POLICY_HASH,KEYS['mission'],trusted)
    historical_policy=prior_policy_hash(repo)
    require(historical_policy!=dc.POLICY_HASH,'policy_domain_not_changed')
    def prior_image(p):
        q=deepcopy(p);q['policy']=historical_policy
        return digest(seal(q))
    def setup(name,kind,veto,appeal,zero,route,projection):
        def f():
            loop=sources[name]
            spec=assessment(loop,kind,veto=veto,appeal=appeal)
            prior=r10.construct(loop,spec,root/('prior-'+name))
            a={k:deepcopy(spec[k]) for k in ('scores','weak_dialogue_ids','minimum_override')}
            a['wa_zero_profile']=zero
            if zero:a['weak_dialogue_ids']=[]
            w=construct_successor(loop,spec,seal(prior),a,root/('target-'+name))
            env=issuer.issue(loop,spec,seal(prior),a,seal(w))
            p=unpack(env.body,'anchor')
            require(p['target']['plan']['route']==route and p['old_r2_projection']['status']==projection,'native_route_or_projection')
            require(na.unwire(p['archive']['loop'])==loop,'source_wire_roundtrip')
            require(p['source']['scope'][0]==p['target']['scope'][0] and p['source']['scope'][2]==1 and p['target']['scope'][2]==2,'same_mission_cycle')
            require(len(p['source']['mission_event_digests'])==11 and p['source']['active'] is False,'learn_anchor')
            require(len(p['target']['current_veto_records'])==int(veto) and len(p['target']['current_appeal_history'])==int(appeal),'dissent_count')
            require((p['target']['mission_binding']['native_plan_activation'] is None)==(route=='HOLD'),'hold_activation')
            built[name]=(loop,spec,prior,a,w,env,p)
            return PASS,dict(route=route,projection=p['old_r2_projection'],source_scope=p['source']['scope'],
                target_scope=p['target']['scope'],source_checkpoint=p['source']['checkpoint'],native_transitions={k:len(w['generation'][k]['events']) for k in ('decision','plural','wa','replan','plan')},
                veto=len(p['target']['current_veto_records']),appeal=len(p['target']['current_appeal_history']),
                source_debts=p['source']['debt']['open_debts'],spent=p['source']['spent'],envelope_sha256=digest(env.body),
                prior_policy_envelope_sha256=prior_image(p))
        case(name+'-issuer',f)
    setup('repair-veto','repair',True,False,True,'REPAIR_PLAN','REPRESENTABLE_ONLY')
    setup('reobserve-veto-appeal','reobserve',True,True,False,'OBSERVATION_PLAN',NO_DATA)
    setup('hold-no-activation','hold',False,False,False,'HOLD',NO_DATA)
    if len(built)!=3:return dict(status=BLOCKED,cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],reason='fixture_dependency_unavailable')
    loop,spec,prior,a,w,env,p=built['repair-veto']
    ol,os,op,oa,ow,oe,opacket=built['reobserve-veto-appeal']
    hl,hs,hp,ha,hw,he,hpacket=built['hold-no-activation']
    mission=p['mission_id'];spent=p['source']['spent'];scope=dc.Scope(*p['source']['scope'])
    db=create_db(root,'combined')
    def commit_all():
        details=[]
        for name in ('repair-veto','reobserve-veto-appeal','hold-no-activation'):
            *_,e,packet=built[name];q=db.native_commit(e)
            result(q,'COMMITTED','NATIVE_SUCCESSOR_COMMITTED_NO_DISPATCH')
            z=db.native_view(packet['mission_id'])
            require(z['packet']==packet and z['abstract_receipts_issued']==0 and not z['authority_granted'],'native_exact_view')
            details.append(dict(mission=packet['mission_id'],route=packet['target']['plan']['route'],ref=q['ref'],
                old_r2_projection=packet['old_r2_projection'],inherited_debts=packet['target']['inherited_debts']))
        with db._connection() as c:
            require(c.execute('SELECT count(*) FROM native_commits').fetchone()[0]==3 and
                all(c.execute('SELECT count(*) FROM '+t).fetchone()[0]==0 for t in ('scopes','receipts','accepted','reservations','successions')),
                'invented_abstract_receipt')
        return PASS,dict(admitted=details,abstract_receipts=0)
    case('three-native-routes-admitted-without-projection',commit_all)
    def restart_replay():
        core=create_db(root,'combined');z=core.native_view(mission)
        require(z['packet']==p and na.unwire(z['packet']['archive']['loop'])==loop,'restart_archive')
        q=core.native_commit(env);return PASS,result(q,'REPLAYED','REPLAYED_NO_EFFECT')
    case('restart-exact-archive-and-replay',restart_replay)
    def alternative():
        aa=deepcopy(a);aa['scores']['r10-repair']=[.87,.95,.04,.10];aa['wa_zero_profile']=False;aa['weak_dialogue_ids']=['r10-repair']
        ww=construct_successor(loop,spec,seal(prior),aa,root/'alternative')
        ee=issuer.issue(loop,spec,seal(prior),aa,seal(ww))
        pp=unpack(ee.body,'alternative')
        require(pp['source']==p['source'] and pp['target']['mission_binding']['committed_replan_basis']!=p['target']['mission_binding']['committed_replan_basis'],'alternative_identity')
        require(pp['old_r2_projection']['status']==NO_DATA and 'percentage' in pp['old_r2_projection']['reason'],'fractional_projection_obstruction')
        built['alternative']=(loop,spec,prior,aa,ww,ee,pp)
        core=create_db(root,'fractional');q=core.native_commit(ee);result(q,'COMMITTED')
        require(core.native_view(mission)['packet']==pp,'fractional_native_loss')
        return PASS,dict(old_r2_projection=pp['old_r2_projection'],result=q,prior_policy_envelope_sha256=prior_image(pp))
    case('fractional-wa-native-admission-without-rounding',alternative)
    def alternate_rejected():
        q=db.native_commit(built['alternative'][-2]);return BLOCKED,result(q,BLOCKED,'native_already_consumed:mission')
    case('competing-native-successor-rejected',alternate_rejected,BLOCKED)
    def contenders():
        s=create_db(root,'contenders');ee=built['alternative'][-2]
        with ThreadPoolExecutor(max_workers=4) as pool:results=list(pool.map(s.native_commit,[env,ee]*4))
        counts={x:sum(q['status']==x for q in results) for x in ('COMMITTED','REPLAYED',BLOCKED)}
        require(counts=={'COMMITTED':1,'REPLAYED':3,BLOCKED:4},'native_contention')
        with s._connection() as c:require(c.execute('SELECT count(*) FROM native_commits').fetchone()[0]==1,'native_double_commit')
        return PASS,dict(counts=counts)
    case('eight-competing-native-transfers',contenders)
    case('native-to-abstract-alias-forbidden',lambda:reject(lambda:db.provision(scope),dc.Conflict,'native_mission_not_abstract_provisionable'),BLOCKED)
    def existing_abstract():
        s=create_db(root,'existing-abstract');s.provision(scope)
        q=s.native_commit(env);return BLOCKED,result(q,BLOCKED,'abstract_mission_anchor_required')
    case('existing-abstract-mission-requires-real-anchor',existing_abstract,BLOCKED)
    def abstract_collision(field,value):
        s=dc.Scope('abstract-collision-'+field,'context',1)
        r=abstract_cycle(db,s,'capability',nonce=value if field.startswith('authorization') else 'nonce-'+field,
            invocation=value if field.startswith('invocation') else 'invocation-'+field,accept_stop=False)
        q=db.submit(s,r.parent,r.ref);require(q.status==BLOCKED and q.reason=='native_reservation_identity_already_spent','native_spent_bypass')
        return BLOCKED,dict(reason=q.reason,field=field)
    for field in ('authorization_id','authorization_digest','invocation_id','invocation_digest'):
        case('native-spent-'+field+'-blocks-abstract',lambda field=field:abstract_collision(field,spent[field]),BLOCKED)
    def reverse_reservation():
        s=create_db(root,'reverse-reservation');sc=dc.Scope('existing-abstract-reserve','ctx',1)
        abstract_cycle(s,sc,'capability',nonce=spent['authorization_id'])
        q=s.native_commit(env);return BLOCKED,result(q,BLOCKED,'abstract_reservation_already_spent')
    case('abstract-reservation-blocks-native-import',reverse_reservation,BLOCKED)
    def abstract_basis(reverse=False):
        core=create_db(root,'basis-'+str(reverse));sc=dc.Scope('abstract-basis','ctx',1)
        b=p['target']['mission_binding']
        abstract_cycle(core,sc)
        e=abstract_claim(core,sc,b['committed_replan_basis'],b['compiler_receipt_sha256'])
        if reverse:
            require(core.advance(e).status==PASS,'abstract_basis_fixture')
            q=core.native_commit(env);return BLOCKED,result(q,BLOCKED,'abstract_basis_already_consumed')
        result(core.native_commit(env),'COMMITTED')
        q=core.advance(e);require(q.status==BLOCKED and q.reason=='native_successor_receipt_already_consumed','basis_cross_mode')
        return BLOCKED,dict(reason=q.reason)
    case('native-basis-blocks-abstract-succession',lambda:abstract_basis(False),BLOCKED)
    case('abstract-basis-blocks-native-succession',lambda:abstract_basis(True),BLOCKED)
    def disjoint():
        s=dc.Scope('other-abstract-mission','ctx',1)
        r=abstract_cycle(db,s,nonce='unrelated-nonce',invocation='unrelated-invocation')
        v=db.view(s);require(len(v.history)==10 and v.tip==r.ref and v.debts=={'replan'},'abstract_compatibility')
        return PASS,dict(history=len(v.history),debts=sorted(v.debts))
    case('unrelated-abstract-mission-still-operates',disjoint)
    def no_pin():
        other=na.NativeIssuer(dc.POLICY_HASH,KEYS['mission'],{})
        try:other.issue(loop,spec,seal(prior),a,seal(w))
        except dc.Missing as exc:
            require('trusted_source_checkpoint_missing' in str(exc),'pin_missing_reason')
            return NO_DATA,dict(reason=str(exc))
        raise AssertionError('missing_pin_accepted')
    case('missing-trusted-source-holds',no_pin,NO_DATA)
    case('wrong-trusted-source-rejected',lambda:reject(
        lambda:na.NativeIssuer(dc.POLICY_HASH,KEYS['mission'],{mission:'0'*64}).issue(loop,spec,seal(prior),a,seal(w)),
        dc.Conflict,'trusted_source_checkpoint_mismatch'),BLOCKED)
    def forged_witness():
        q=deepcopy(w);q['generation']['receipt']['open_debts']=[]
        return reject(lambda:issuer.issue(loop,spec,seal(prior),a,seal(q)),dc.Conflict,'native_replay_rejected')
    case('issuer-refuses-forged-native-witness',forged_witness,BLOCKED)
    def forged_signature():
        s=create_db(root,'forged-signature');q=s.native_commit(replace(env,tag='0'*64))
        return BLOCKED,result(q,BLOCKED,'native_signature')
    case('forged-signature',forged_signature,BLOCKED)
    def forged_body(name,change):
        z=deepcopy(p);change(z);s=create_db(root,name)
        q=s.native_commit(signed_for_test(z));return BLOCKED,result(q,BLOCKED,'native_anchor_replay_image')
    case('authenticated-debt-erasure-rejected',lambda:forged_body('debt',lambda z:z['target'].update(inherited_debts=[])),BLOCKED)
    case('authenticated-veto-erasure-rejected',lambda:forged_body('veto',lambda z:z['target'].update(current_veto_records=[])),BLOCKED)
    case('authenticated-cycle-substitution-rejected',lambda:forged_body('cycle',lambda z:z['target']['scope'].__setitem__(2,3)),BLOCKED)
    case('authenticated-spent-identity-substitution-rejected',lambda:forged_body('spent',lambda z:z['source']['spent'].update(invocation_id='forged')),BLOCKED)
    def expired():
        s=create_db(root,'expired',lambda:p['expires_at_ms'])
        return BLOCKED,result(s.native_commit(env),BLOCKED,'native_receipt_not_current')
    case('expired-new-admission',expired,BLOCKED)
    def revoke():
        s=create_db(root,'revoked');s.revoke_role('mission')
        return BLOCKED,result(s.native_commit(env),BLOCKED,'issuer_revoked')
    case('revoked-issuer-new-admission',revoke,BLOCKED)
    def retired_replay():
        now=[NOW];s=create_db(root,'retired-replay',lambda:now[0]);result(s.native_commit(env),'COMMITTED')
        now[0]=p['expires_at_ms'];s.revoke_role('mission')
        return PASS,result(s.native_commit(env),'REPLAYED','REPLAYED_NO_EFFECT')
    case('historical-replay-after-expiry-and-revocation',retired_replay)
    def failed_transaction():
        s=create_db(root,'rollback')
        @contextmanager
        def interrupted():
            with s._connection() as c:
                c.execute('BEGIN IMMEDIATE')
                yield c
                raise RuntimeError('injected-after-native-insert')
        with patch.object(s,'_tx',interrupted):
            try:s.native_commit(env)
            except RuntimeError as exc:require('injected-after-native-insert' in str(exc),'wrong_rollback_exception')
            else:raise AssertionError('rollback_probe_not_run')
        with s._connection() as c:
            require(c.execute('SELECT count(*) FROM native_commits').fetchone()[0]==0 and c.execute('SELECT count(*) FROM native_attempts').fetchone()[0]==0,'partial_native_import')
        return PASS,result(s.native_commit(env),'COMMITTED')
    case('native-commit-and-attempt-rollback-together',failed_transaction)
    def tamper():
        s=create_db(root,'tamper');result(s.native_commit(env),'COMMITTED')
        with closing(sqlite3.connect(s.path)) as c,c:
            try:c.execute('DELETE FROM native_commits')
            except sqlite3.IntegrityError:pass
            else:raise AssertionError('native_delete_allowed')
            c.execute('DROP TRIGGER no_update_native_commits');c.execute("UPDATE native_commits SET tag='bad'")
        return reject(lambda:s.native_view(mission),dc.IntegrityError,'stored_native_anchor_invalid')
    case('stored-native-tamper-fails-closed',tamper,BLOCKED)
    def missing_log():
        s=create_db(root,'missing-log');result(s.native_commit(env),'COMMITTED')
        with closing(sqlite3.connect(s.path)) as c,c:
            c.execute('DROP TRIGGER no_delete_native_attempts');c.execute('DELETE FROM native_attempts')
        return reject(lambda:s.native_view(mission),dc.IntegrityError,'native_unlogged_commit')
    case('missing-consumption-attempt-fails-closed',missing_log,BLOCKED)
    def old_policy():
        sys.path.insert(0,str(repo/'research/minimal_core/r11_scope'))
        import durable_core_successor as old
        s=create_db(root,'new-domain')
        return reject(lambda:old.DurableCore(s.path,KEYS,lambda:NOW),old.IntegrityError,'policy_mismatch')
    case('old-policy-cannot-open-native-store',old_policy,BLOCKED)
    def grave():
        boundary=assert_detached()
        require('r9' in profile['active_suites'] and len(profile['grave_paths'])==6,'grave_history_scope')
        return NO_DATA,dict(retirement='HOLD',r9_dependencies=[],new_retirements=0,legacy_migration_to_r13='not_certified',dependency_boundary=boundary)
    case('retirement-dependencies-retained',grave,NO_DATA)
    names=[x['name'] for x in rows];ok=len(rows)==34 and len(set(names))==len(names) and all(x['ok'] for x in rows)
    return dict(status=PASS if ok else BLOCKED,cases=len(rows),expected_cases=34,failed_cases=[x['name'] for x in rows if not x['ok']],
        statuses={k:sum(x['status']==k for x in rows) for k in (PASS,BLOCKED,NO_DATA)},
        native_paths=3 if any(x['name']=='three-native-routes-admitted-without-projection' and x['ok'] for x in rows) else 0,
        additional_fractional_path=any(x['name']=='fractional-wa-native-admission-without-rounding' and x['ok'] for x in rows),
        scope='synthetic pinned Learn-to-Plan source anchor, separate native and abstract missions in one SQLite policy domain; no native third cycle, existing abstract history equivalence, migration to R13, live trust or host authority')
def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');args=p.parse_args()
    if not args.run_original_fixtures:return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    repo=args.repo.resolve();profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    with tempfile.TemporaryDirectory(prefix='kuuos-r13-original-') as tmp:
        root=Path(tmp);n=copy_runtime(repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
        require(n==2099,'runtime_blob_count')
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        fixtures=root/'fixtures';fixtures.mkdir();sources={}
        for name,o,v,l,s in [('repair-veto','DIVERGENT','FAILED','repair','plan_assumption'),
            ('reobserve-veto-appeal','CONFLICTED','INDETERMINATE','reobservation','observation_policy'),
            ('hold-no-activation','MATCHED','PASSED','hold','no_change')]:
            try:sources[name]=build_loop(fixtures/('source-'+name),name,o,v,l,s)[0]
            except Exception as exc:print(json.dumps(dict(source=name,status=BLOCKED,error=str(exc),traceback=traceback.format_exc()),sort_keys=True),flush=True)
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r13_no_host')) as forbidden:
            out=run(fixtures,repo,profile,sources);forbidden.assert_not_called()
        assert_active_imports(repo,profile['grave_paths'])
        out.update(commit=PIN,tree=TREE,runtime_blobs_verified=n,grave_paths=len(profile['grave_paths']),grave_active_imports=0,dependency_boundary=assert_detached())
        print(json.dumps(out,sort_keys=True),flush=True)
        return 0 if out['status']==PASS else 1
if __name__=='__main__':raise SystemExit(main())
