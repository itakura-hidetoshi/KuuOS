"""Offline native runtime and durable issuer fixture runner; never calls a host."""
from __future__ import annotations
from copy import deepcopy
from pathlib import Path
from unittest.mock import patch
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import argparse,json,sqlite3,sys,tempfile,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from dissent_transport import (r10,transport,construct_successor,audit_successor,seal,unpack,digest,require,Missing,Conflict,PASS,BLOCKED,NO_DATA)
from authenticated_admission import (FixtureIssuer,ConsumeStore,Envelope,mission_receipt,connect_r2,project_r2,percent_exact,slot_of,m,d)
from run_generation import assessment
from run_original_redeliberation import (R8_BLOBS,R7_BLOBS,R5_BLOBS,R6_BLOBS,copy_runtime,ENTRY_BLOBS,TREE,PIN,verify_repository,assert_active_imports)
from run_original_closed_loop import build_loop

def run(root,repo,profile,sources):
    rows=[];built={}
    key=sha256(b'R11 synthetic fixture compiler issuer only').digest()
    keys={role:sha256(('R11 synthetic fixture R2 role '+role).encode()).digest() for role in set(m.ROLES.values())}
    issuer=FixtureIssuer(key);clock=lambda:400000
    def emit(name,status,expected,ok,**details):
        x=dict(name=name,status=status,expected=expected,ok=bool(ok),**details)
        rows.append(x);print(json.dumps(x,sort_keys=True),flush=True)
    def case(name,fn,expected=PASS):
        try:
            status,details=fn()
            emit(name,status,expected,status==expected,**details)
        except Exception as e:emit(name,BLOCKED,expected,False,error=str(e),traceback=traceback.format_exc())
    def expect_error(fn,cls,reason):
        try:fn()
        except cls as e:
            require(reason in str(e),'wrong_expected_error:'+str(e))
            return BLOCKED,dict(reason=str(e))
        raise AssertionError('expected_rejection_missing:'+reason)
    def setup(name,obs,verify,learn,scope,kind,veto,appeal,zero,route):
        def f():
            loop=sources[name]
            spec=assessment(loop,kind,veto=veto,appeal=appeal)
            prior=r10.construct(loop,spec,root/('prior-'+name))
            a={k:deepcopy(spec[k]) for k in ('scores','weak_dialogue_ids','minimum_override')}
            a['wa_zero_profile']=zero
            if zero:a['weak_dialogue_ids']=[]
            w=construct_successor(loop,spec,seal(prior),a,root/('successor-'+name))
            z=audit_successor(loop,spec,seal(prior),a,seal(w))
            require(z['status']==PASS,'successor_audit:'+repr(z['errors']+z['missing']))
            g=w['generation'];t=w['transport'];b=mission_receipt(loop,w)
            require(g['receipt']['route']==route,'unexpected_route')
            require(len(t['historical_veto_records'])==int(veto) and len(t['historical_appeal_history'])==int(appeal),'unexpected_dissent_count')
            require(t['unresolved_count']==0 and b['cycle']==2 and (b['native_plan_activation'] is None)==(route=='HOLD'),'native_activation_boundary')
            env=issuer.issue(loop,spec,seal(prior),a,seal(w))
            built[name]=(loop,spec,prior,a,w,env)
            return PASS,dict(route=route,transport_rows=t['source_rows'],historical_minority_count=len(t['historical_minority_utility_records']),
                previous_witness_sha256=digest(seal(prior)),successor_witness_sha256=digest(seal(w)),mission_binding=b,
                native_transitions={k:len(g[k]['events']) for k in ('decision','plural','wa','replan','plan')},
                new_wa_state_digest=g['receipt']['new_wa_state_digest'],old_native_obstructions=g['receipt']['old_native_obstructions'])
        case(name,f)
    setup('repair-veto','DIVERGENT','FAILED','repair','plan_assumption','repair',True,False,True,'REPAIR_PLAN')
    setup('reobserve-veto-appeal','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve',True,True,False,'OBSERVATION_PLAN')
    setup('hold-no-activation','MATCHED','PASSED','hold','no_change','hold',False,False,False,'HOLD')
    if set(built)!={'repair-veto','reobserve-veto-appeal','hold-no-activation'}:
        return dict(status=BLOCKED,cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],reason='fixture_dependency_unavailable')
    loop,spec,prior,a,w,env=built['repair-veto']
    ol,os,op,oa,ow,oe=built['reobserve-veto-appeal']
    hl,hs,hp,ha,hw,he=built['hold-no-activation']
    def unresolved():
        changed=deepcopy(op['constrained']['candidates'])
        for x in changed:x['candidate_digest']='changed-'+x['candidate_digest']
        t=transport(op,changed)
        require(t['unresolved_count']==2 and len(t['source_rows'])==2 and not t['vetoes'] and not t['appeals'],'unresolved_transport_lost')
        return NO_DATA,dict(transport=t)
    case('changed-candidate-retains-unresolved-obstruction',unresolved,NO_DATA)
    def negative(name,context,path,value):
        l,s,p,aa,ww,_=context
        def f():
            z=deepcopy(ww);q=z
            for k in path[:-1]:q=q[k]
            q[path[-1]]=value
            out=audit_successor(l,s,seal(p),aa,seal(z))
            require(out['status']==BLOCKED and any('successor_exact_native_image' in x for x in out['errors']),'tamper_not_blocked')
            return BLOCKED,dict(errors=out['errors'],missing=out['missing'])
        case(name,f,BLOCKED)
    negative('veto-history-erasure',built['repair-veto'],('transport','historical_veto_records'),[])
    negative('appeal-history-erasure',built['reobserve-veto-appeal'],('generation','receipt','appeal_history'),[])
    negative('minority-history-erasure',built['repair-veto'],('transport','historical_minority_utility_records'),[])
    negative('generation-parent-forgery',built['repair-veto'],('generation','receipt','generation_parent_sha256'),'forged')
    negative('mission-event-substitution',built['repair-veto'],('generation','receipt','mission_plan_event_digest'),'forged')
    negative('debt-erasure',built['repair-veto'],('generation','receipt','open_debts'),[])
    negative('authority-escalation',built['repair-veto'],('authority_granted',),True)
    def missing_prior():
        z=audit_successor(loop,spec,None,a,seal(w))
        require(z['status']==NO_DATA,'missing_prior_not_held')
        return NO_DATA,dict(missing=z['missing'])
    case('missing-prior-witness',missing_prior,NO_DATA)
    def missing_successor():
        z=audit_successor(loop,spec,seal(prior),a,None)
        return z['status'],dict(missing=z['missing'])
    case('missing-successor-witness',missing_successor,NO_DATA)
    def forged_source():
        z=deepcopy(prior);z['receipt']['veto_records']=[]
        return expect_error(lambda:issuer.issue(loop,spec,seal(z),a,seal(w)),Conflict,'issuer_evidence_rejected')
    case('issuer-rejects-forged-prior',forged_source,BLOCKED)
    path=root/'consumption.sqlite';store=ConsumeStore(path,key,clock)
    def consume_once():
        q=store.consume(env);require(q['status']=='COMMITTED' and store.view()['consumed']==1,'first_consumption')
        return PASS,dict(result=q)
    case('first-consumption',consume_once)
    def replay():
        q=ConsumeStore(path,key,clock).consume(env)
        require(q['status']=='REPLAYED' and store.view()['consumed']==1,'replay_or_restart')
        return PASS,dict(result=q)
    case('restart-idempotent-replay',replay)
    def forgery():
        q=store.consume(Envelope(env.body,'0'*64))
        require(q['status']==BLOCKED and q['reason']=='issuer_authentication_failed' and store.view()['consumed']==1,'signature_forgery')
        return BLOCKED,dict(result=q)
    case('forged-signature',forgery,BLOCKED)
    def expired():
        b=unpack(env.body,'signed');s=ConsumeStore(root/'expired.sqlite',key,lambda:b['mission']['expires_at_ms'])
        q=s.consume(env);require(q['status']==BLOCKED and q['reason']=='receipt_not_current' and s.view()['consumed']==0,'expiry_bypass')
        return BLOCKED,dict(result=q)
    case('expired-new-consumption',expired,BLOCKED)
    def alternative():
        aa=deepcopy(a);aa['scores']['r10-repair']=[.87,.95,.04,.10];aa['wa_zero_profile']=False;aa['weak_dialogue_ids']=['r10-repair']
        ww=construct_successor(loop,spec,seal(prior),aa,root/'alternative-repair')
        ee=issuer.issue(loop,spec,seal(prior),aa,seal(ww))
        require(ee.body!=env.body,'alternative_not_distinct')
        p=unpack(env.body,'first');q=unpack(ee.body,'alternative')
        require(slot_of(p['mission'])==slot_of(q['mission']) and p['mission']['committed_replan_basis']!=q['mission']['committed_replan_basis'],'alternative_slot_identity')
        built['alternative']=(loop,spec,prior,aa,ww,ee)
        z=store.consume(ee);require(z['status']==BLOCKED and z['reason']=='already_consumed:slot' and store.view()['consumed']==1,'same_cycle_double_consumption')
        return BLOCKED,dict(result=z,first_basis=p['mission']['committed_replan_basis'],second_basis=q['mission']['committed_replan_basis'])
    case('different-basis-same-cycle-rejected',alternative,BLOCKED)
    def concurrency():
        require('alternative' in built,'alternative_unavailable')
        ee=built['alternative'][-1]
        s=ConsumeStore(root/'concurrent.sqlite',key,clock)
        with ThreadPoolExecutor(max_workers=8) as pool:rr=list(pool.map(s.consume,[env,ee]*8))
        counts={k:sum(x['status']==k for x in rr) for k in ('COMMITTED','REPLAYED',BLOCKED)}
        require(counts=={'COMMITTED':1,'REPLAYED':7,BLOCKED:8} and s.view()['consumed']==1,'concurrent_consumption')
        return PASS,dict(counts=counts,consumed=s.view()['consumed'])
    case('sixteen-contending-consumptions',concurrency)
    def distinct():
        q=store.consume(oe);r=store.consume(he)
        require(q['status']==r['status']=='COMMITTED' and store.view()['consumed']==3,'different_missions_conflict')
        return PASS,dict(results=[q,r],consumed=3)
    case('independent-missions-consume',distinct)
    def append_only():
        try:
            with store.tx() as c:c.execute('DELETE FROM consumed')
        except sqlite3.IntegrityError as e:
            require('append_only' in str(e) and store.view()['consumed']==3,'append_only_not_preserved')
            return BLOCKED,dict(reason=str(e))
        raise AssertionError('delete_allowed')
    case('consumption-ledger-delete-rejected',append_only,BLOCKED)
    packet=unpack(env.body,'signed');b=packet['mission'];scope=m.Scope(b['mission_id'],b['learn_prefix_digest'],b['cycle'])
    core=d.DurableCore(root/'r2.sqlite',keys,clock)
    def r2_missing_scope():
        try:connect_r2(core,keys,issuer,loop,spec,seal(prior),a,seal(w),env,store)
        except m.Missing as e:
            require('unprovisioned_scope' in str(e),'wrong_r2_missing')
            return NO_DATA,dict(reason=str(e))
        raise AssertionError('r2_auto_provisioned')
    case('r2-unprovisioned-scope-holds',r2_missing_scope,NO_DATA)
    def r2_success():
        core.provision(scope)
        q=connect_r2(core,keys,issuer,loop,spec,seal(prior),a,seal(w),env,store)
        require(q['status']==PASS and q['signed_receipts']==5 and len(q['history'])==5 and not q['authority_granted'],'r2_admission_failed:'+repr(q))
        require(set(w['generation']['receipt']['source_counterevidence_digests'])<=set(q['retained_counterevidence']),'r2_counterevidence_erasure')
        return PASS,dict(result=q)
    case('r2-five-authenticated-native-receipts',r2_success)
    def r2_replay():
        c=d.DurableCore(root/'r2.sqlite',keys,clock)
        q=connect_r2(c,keys,issuer,loop,spec,seal(prior),a,seal(w),env,store)
        require(q['status']==PASS and len(q['history'])==5 and all(x['reason']=='REPLAYED_NO_EFFECT' for x in q['results']),'r2_replay_failed')
        return PASS,dict(result=q)
    case('r2-restart-idempotent-admission',r2_replay)
    case('r2-existing-mission-next-cycle-refused',lambda:expect_error(lambda:core.provision(m.Scope(scope.mission,scope.context,scope.cycle+1)),m.Conflict,'mission_replan_not_implemented'),BLOCKED)
    def r2_unsupported(context,reason):
        l,s,p,aa,ww,ee=context
        q=connect_r2(core,keys,issuer,l,s,seal(p),aa,seal(ww),ee,store)
        require(q['status']==NO_DATA and reason in q['reason'] and q['signed_receipts']==0,'r2_projection_not_held:'+repr(q))
        return NO_DATA,dict(result=q)
    case('r2-appeal-selection-domain-held',lambda:r2_unsupported(built['reobserve-veto-appeal'],'r2_selected_identity_or_route_not_representable'),NO_DATA)
    case('r2-hold-selection-domain-held',lambda:r2_unsupported(built['hold-no-activation'],'r2_selected_identity_or_route_not_representable'),NO_DATA)
    def fractional():
        require('alternative' in built,'alternative_unavailable')
        _,_,_,_,ww,ee=built['alternative']
        try:project_r2(ww,unpack(ee.body,'signed')['mission'])
        except Missing as e:
            require('r2_nonrepresentable_wa_percentage' in str(e),'wrong_r2_fractional')
            return NO_DATA,dict(reason=str(e))
        raise AssertionError('r2_rounding_not_forbidden')
    case('r2-fractional-profile-not-rounded',fractional,NO_DATA)
    def grave():
        modules=sorted({str(Path(q.__file__).resolve().relative_to(repo)) for q in tuple(sys.modules.values())
            if getattr(q,'__file__',None) and Path(q.__file__).resolve().is_relative_to(repo/'research/minimal_core/r9')})
        require(modules and 'r9' in profile['active_suites'] and len(profile['grave_paths'])==6,'grave_profile_changed')
        return NO_DATA,dict(retirement='HOLD',active_r9_dependencies=modules,historical_r9_case_coverage='not_certified',newly_retired_files=0,existing_grave_paths=profile['grave_paths'])
    case('r9-retirement-dependency-obstruction-retained',grave,NO_DATA)
    names=[x['name'] for x in rows]
    ok=len(rows)==30 and len(set(names))==len(names) and all(x['ok'] for x in rows)
    return dict(status=PASS if ok else BLOCKED,cases=len(rows),failed_cases=[x['name'] for x in rows if not x['ok']],
        native_paths=sum('native_transitions' in x and x['ok'] for x in rows),status_counts={k:sum(x['status']==k for x in rows) for k in (PASS,BLOCKED,NO_DATA)},
        scope='two native deliberation generations at one unconsumed Learn prefix; identity revalidation; original PlanOS activation; one protected local SQLite consumption store; synthetic role-signed R2 exact-domain admission in separately provisioned scope; no production issuance, operational cycle transfer, cross-DB atomicity, canonical mission/compiler semantics, retirement or Lean refinement')

def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');a=p.parse_args()
    if not a.run_original_fixtures:return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    repo=a.repo.resolve();profile=verify_repository(repo);assert_active_imports(repo,profile['grave_paths'])
    with tempfile.TemporaryDirectory(prefix='kuuos-r11-original-') as tmp:
        root=Path(tmp);n=copy_runtime(repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
        require(n==2099,'runtime_blob_count')
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        fixtures=root/'fixtures';fixtures.mkdir()
        # Original isolated fixture.success builds the historical Learn source.
        # Only after the fixture source is built, forbid all host re-invocations.
        sources={}
        for name,obs,verify,learn,scope in [('repair-veto','DIVERGENT','FAILED','repair','plan_assumption'),
            ('reobserve-veto-appeal','CONFLICTED','INDETERMINATE','reobservation','observation_policy'),
            ('hold-no-activation','MATCHED','PASSED','hold','no_change')]:
            try:sources[name]=build_loop(fixtures/('source-'+name),name,obs,verify,learn,scope)[0]
            except Exception as e:
                print(json.dumps(dict(source=name,status=BLOCKED,detail=str(e),traceback=traceback.format_exc()),sort_keys=True),flush=True)
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r11_no_host')) as forbidden:
            z=run(fixtures,repo,profile,sources);forbidden.assert_not_called()
        assert_active_imports(repo,profile['grave_paths'])
        z.update(commit=PIN,tree=TREE,runtime_blobs_verified=n,grave_active_imports=0,grave_paths=len(profile['grave_paths']))
        print(json.dumps(z,sort_keys=True),flush=True)
        return 0 if z['status']==PASS else 1
if __name__=='__main__':raise SystemExit(main())
