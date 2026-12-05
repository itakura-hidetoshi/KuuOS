"""R9 native synthetic fixture runner. R8 prefix makes a local fixture call;
the successor deliberation, plan construction and audit never invoke host.
"""
from __future__ import annotations
from dataclasses import replace
from pathlib import Path
from unittest.mock import patch
import argparse,json,sys,tempfile,subprocess,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from redeliberation import (Redeliberation,sources,stage_args,init_for,stage_event,
    native_wa_receipt,bridge_for,steps_for,proposal_for,audit_reentry,api,
    seal,unpack,digest,PASS,BLOCKED,NO_DATA,PIN)
from run_original_next_cycle import build_next,EXTRA_BLOBS as R8_BLOBS,R7_BLOBS,R5_BLOBS,R6_BLOBS
from run_original_integration import copy_runtime,ENTRY_BLOBS,TREE
from upper_replay import capture
from grave_registry import verify_repository,assert_active_imports

def insist(ok,label):
    if not ok:raise AssertionError(label)

def drive(root,c,stem,prior=None,activation=None,steps=None):
    from runtime.kuuos_decision_os_store_v0_1 import DecisionStore
    from runtime.kuuos_decision_os_plural_store_v0_2 import PluralDecisionStore
    from runtime.kuuos_decision_os_wa_store_v0_3 import WaDecisionStore
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    store={'decision':DecisionStore,'plural':PluralDecisionStore,'wa':WaDecisionStore,'plan':PlanStore}[stem](root/stem)
    a=api(stem);s=store.initialize(init_for(c,stem,prior,activation))
    for phase in a.phases[1:]:
        event=stage_event(c,stem,s,phase,prior,steps)
        res=store.apply(event)
        insist(res['status']=='APPLIED','native_'+stem+'_'+phase+':'+repr(res.get('errors')))
        s=res['state']
    q=capture(stem,store,stage_args(c,stem))
    insist(q.snapshot==seal(s)==seal(store.recover(require_snapshot_match=True)),'native_store_recovery:'+stem)
    return q,s

def build_reentry(root,name,observation,verification,learning,scope,kind):
    old,info=build_next(root/'r8',name,observation,verification,learning,scope,kind)
    before=(old.loop.upper[-1].snapshot,old.loop.upper[2].snapshot,old.replan.snapshot,
        old.loop.debt,old.mission_snapshot)
    c=sources(old)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r9_no_additional_host')) as f:
        d,ds=drive(root/'fresh',c,'decision')
        p,ps=drive(root/'fresh',c,'plural',ds)
        w,ws=drive(root/'fresh',c,'wa',ps)
        a=native_wa_receipt(c,ws)
        b=bridge_for(c,ds,ps,ws,a)
        plan,pl=drive(root/'fresh',c,'plan',ws,a,steps_for(c))
        prop=proposal_for(c,b,ws,pl)
        f.assert_not_called()
    insist(before==(old.loop.upper[-1].snapshot,old.loop.upper[2].snapshot,old.replan.snapshot,old.loop.debt,old.mission_snapshot),'old_prefix_mutation')
    result=Redeliberation(old,(d,p,w),seal(a),seal(b),plan,seal(prop))
    info.update(fresh_decision_route=ds['route'],fresh_plural_route=ps['route'],fresh_wa_route=ws['route'],
        fresh_plan_route=pl['route'],old_plan_unchanged=True,old_wa_unchanged=True,old_replan_unchanged=True,
        native_v03_compiler_receipt_issued=False,plan_phase_activation_issued=False)
    return result,info

def exercise(root):
    cases=[];loops={}
    def emit(row):
        cases.append(row);print(json.dumps(row,ensure_ascii=False,sort_keys=True),flush=True)
    def failure(name,exc):
        emit(dict(name=name,status=BLOCKED,ok=False,exception=type(exc).__name__,detail=str(exc),traceback=traceback.format_exc()))
    def check(name,w,expected,*,reason=(),debts=(),route=None,fixture=None):
        try:
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r9_no_host_audit')) as forbidden:
                z=audit_reentry(w);forbidden.assert_not_called()
            ok=z['status']==expected and z['authority_granted'] is False and z['execution_permission'] is False and z['admission_status']==NO_DATA
            ok=ok and all(any(v in x for x in z['errors']+z['missing']) for v in reason)
            ok=ok and set(debts)<=set(z['open_debts'])
            if expected==PASS:
                ok=ok and z['route']==route and z['details']['proposal_checked'] is True
                ok=ok and z['details']['r8_native_obstruction']=='legacy_compiler_route_projection_mismatch'
                ok=ok and z['details']['native_new_wa_substitution_obstruction']=='current_plan_source_wa_state_digest_mismatch'
                ok=ok and all(z['details'][stem]['status']==PASS and z['details'][stem]['checked_steps']==n for stem,n in
                    (('decision',9),('plural',8),('wa',6),('plan',7)))
            emit(dict(name=name,expected=expected,ok=ok,fixture=fixture,host_reinvoked=False,**z))
        except Exception as exc:failure(name,exc)
    variants=[
        ('matched-hold','MATCHED','PASSED','hold','no_change','hold','HOLD',('replan',)),
        ('divergent-repair','DIVERGENT','FAILED','repair','plan_assumption','repair','REPAIR',('correction','replan')),
        ('divergent-hold','DIVERGENT','FAILED','hold','no_change','hold','HOLD',('correction','replan')),
        ('inconclusive-reobserve','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy','reobserve','REOBSERVE',('observation','reobservation','replan')),
        ('inconclusive-hold','INCONCLUSIVE','INDETERMINATE','hold','no_change','hold','HOLD',('observation','reobservation','replan')),
        ('conflicted-reobserve','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve','REOBSERVE',('observation','reobservation','replan')),
        ('conflicted-hold','CONFLICTED','INDETERMINATE','hold','no_change','hold','HOLD',('observation','reobservation','replan'))]
    for name,o,v,learning,scope,kind,route,debt in variants:
        try:
            w,info=build_reentry(root/name,name,o,v,learning,scope,kind);loops[name]=w
            check(name,w,PASS,debts=debt,route=route,fixture=info)
        except Exception as exc:failure(name,exc)
    if not {'divergent-repair','conflicted-reobserve','conflicted-hold','matched-hold'}<=set(loops):
        emit(dict(name='negative_probes_unavailable',status=NO_DATA,ok=False))
    else:
        w=loops['divergent-repair'];other=loops['conflicted-reobserve'];h=loops['conflicted-hold']
        check('missing-fresh-stages',replace(w,stages=None),NO_DATA,reason=('fresh_stages_missing',))
        check('wrong-stage-order',replace(w,stages=tuple(reversed(w.stages))),BLOCKED,reason=('fresh_stage_order',))
        check('old-wa-reused',replace(w,stages=w.stages[:2]+(w.previous.loop.upper[2],)),BLOCKED,reason=('genesis_source_image',))
        check('other-decision',replace(w,stages=(other.stages[0],)+w.stages[1:]),BLOCKED,reason=('genesis_source_image',))
        check('other-plural',replace(w,stages=w.stages[:1]+(other.stages[1],w.stages[2])),BLOCKED,reason=('genesis_source_image',))
        check('other-wa',replace(w,stages=w.stages[:2]+(other.stages[2],)),BLOCKED,reason=('genesis_source_image',))
        check('missing-wa-commit',replace(w,stages=w.stages[:2]+(replace(w.stages[2],commits=w.stages[2].commits[:-1]),)),NO_DATA,reason=('commits_incomplete',))
        check('missing-new-wa-receipt',replace(w,wa_activation=None),NO_DATA,reason=('new_wa_receipt_missing',))
        check('old-wa-receipt',replace(w,wa_activation=w.previous.legacy),BLOCKED,reason=('new_wa_receipt_image',))
        check('other-wa-receipt',replace(w,wa_activation=other.wa_activation),BLOCKED,reason=('new_wa_receipt_image',))
        check('missing-bridge',replace(w,bridge=None),NO_DATA,reason=('bridge_missing',))
        check('other-bridge',replace(w,bridge=other.bridge),BLOCKED,reason=('bridge_exact_image',))
        bridge=unpack(w.bridge,'bridge');bridge['previous_wa_role']='current_authority'
        check('old-wa-authority-promotion',replace(w,bridge=seal(bridge)),BLOCKED,reason=('bridge_exact_image',))
        bridge=unpack(w.bridge,'bridge');bridge['option_candidate_map'][0]['candidate_digest']='other'
        check('candidate-map-substitution',replace(w,bridge=seal(bridge)),BLOCKED,reason=('bridge_exact_image',))
        bridge=unpack(w.bridge,'bridge');bridge['source_debt']['open_debts']=[]
        check('bridge-debt-erasure',replace(w,bridge=seal(bridge)),BLOCKED,reason=('bridge_exact_image',))
        check('missing-new-plan',replace(w,plan=None),NO_DATA,reason=('new_plan_trace_missing',))
        check('old-plan-reused',replace(w,plan=w.previous.loop.upper[-1]),BLOCKED,reason=('genesis_source_image',))
        check('other-plan',replace(w,plan=other.plan),BLOCKED,reason=('genesis_source_image',))
        check('missing-plan-commit',replace(w,plan=replace(w.plan,commits=w.plan.commits[:-1])),NO_DATA,reason=('commits_incomplete',))
        check('missing-proposal',replace(w,proposal=None),NO_DATA,reason=('proposal_missing',))
        proposal=unpack(w.proposal,'proposal');proposal['open_debts'].remove('correction')
        check('repair-debt-erasure',replace(w,proposal=seal(proposal)),BLOCKED,reason=('proposal_exact_debt_image',))
        proposal=unpack(h.proposal,'proposal');proposal['open_debts'].remove('reobservation')
        check('hold-debt-erasure',replace(h,proposal=seal(proposal)),BLOCKED,reason=('proposal_exact_debt_image',))
        proposal=unpack(w.proposal,'proposal');proposal['execution_permission']=True
        check('proposal-authority-escalation',replace(w,proposal=seal(proposal)),BLOCKED,reason=('proposal_exact_debt_image',))
        proposal=unpack(w.proposal,'proposal');proposal['native_v03_compiler_receipt_issued']=True
        check('counterfeit-canonical-compiler',replace(w,proposal=seal(proposal)),BLOCKED,reason=('proposal_exact_debt_image',))
        proposal=unpack(h.proposal,'proposal');proposal['plan_phase_activation_issued']=True
        check('hold-activation-escalation',replace(h,proposal=seal(proposal)),BLOCKED,reason=('proposal_exact_debt_image',))
        check('previous-prefix-missing-compiler-receipt',replace(w,previous=replace(w.previous,phase_receipt=None)),NO_DATA,reason=('exact_obstructed_r8_prefix_required',))
        check('previous-prefix-conflict',replace(w,previous=replace(w.previous,carry=other.previous.carry)),BLOCKED,reason=('carry_exact_debt_image',))
        # A same-Wa path already compiled in R8 cannot be silently re-entered
        # as a replacement/second consumption under the restricted R9 profile.
        try:
            done,_=build_next(root/'matched-strengthen','r9-already-compiled','MATCHED','PASSED','reinforcement','belief_candidate','strengthen')
            check('already-compiled-prefix',replace(w,previous=done),NO_DATA,reason=('exact_obstructed_r8_prefix_required',))
        except Exception as exc:failure('already-compiled-prefix',exc)
    positive=[x for x in cases if x.get('expected')==PASS and x.get('ok')]
    statuses={s:sum(x.get('status')==s for x in cases) for s in (PASS,BLOCKED,NO_DATA)}
    ok=len(cases)==35 and len({x['name'] for x in cases})==35 and len(positive)==7 and all(x['ok'] for x in cases)
    return dict(status=PASS if ok else BLOCKED,cases=len(cases),statuses=statuses,failed_cases=[x['name'] for x in cases if not x['ok']],
        fresh_native_paths=len(positive),fresh_upper_transitions=sum(sum(x['details'][k]['checked_steps'] for k in ('decision','plural','wa')) for x in positive),
        fresh_plan_transitions=sum(x['details']['plan']['checked_steps'] for x in positive),
        historical_native_obstructions_preserved=2*len(positive),
        scope='synthetic same-root restricted successor proposals, not v0.3 compiler receipts, plan activation, external execution, canonical receipt semantics or production admission')

def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');a=p.parse_args()
    if not a.run_original_fixtures:
        print(json.dumps(dict(status=NO_DATA,reason='fixture_execution_not_requested')));return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    profile=verify_repository(a.repo);insist(assert_active_imports(a.repo,profile['grave_paths']),'active_import_boundary')
    try:
        with tempfile.TemporaryDirectory(prefix='kuuos-r9-original-') as tmp:
            root=Path(tmp);n=copy_runtime(a.repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**R8_BLOBS})
            insist(n==2099,'runtime_blob_count')
            sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
            result=exercise(root/'fixtures')
            insist(assert_active_imports(a.repo,profile['grave_paths']),'grave_active_import')
            result.update(commit=PIN,tree=TREE,runtime_blobs_verified=n,grave_active_imports=0,grave_paths=len(profile['grave_paths']))
            print(json.dumps(result,ensure_ascii=False,sort_keys=True),flush=True)
            return 0 if result['status']==PASS else 1
    except (OSError,subprocess.CalledProcessError) as exc:
        print(json.dumps(dict(status=NO_DATA,reason='pinned_source_unavailable',detail=str(exc))));return 2

if __name__=='__main__':raise SystemExit(main())
