"""R8 native synthetic next-cycle fixture runner.
The R7 prefix makes one local fixture.success call per constructed case.
R8 itself never performs an additional host invocation.
"""
from __future__ import annotations
from dataclasses import replace
from pathlib import Path
from unittest.mock import patch
import argparse,json,sys,tempfile,subprocess,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from next_cycle_replay import (NextWitness,PHASES,request_for,expected_payload,material_steps,
    compiler_kernel,phase_receipt,next_mission_event,activation_for,carry_for,audit_next,
    api,mission_api,seal,unpack,digest,PASS,BLOCKED,NO_DATA,PIN)
from run_original_closed_loop import build_loop,EXTRA_BLOBS as R7_BLOBS
from run_original_store_replay import EXTRA_BLOBS as R5_BLOBS
from run_original_upper_replay import EXTRA_BLOBS as R6_BLOBS
from upper_replay import capture as capture_stage
from run_original_integration import copy_runtime,ENTRY_BLOBS,TREE

EXTRA_BLOBS={
 'runtime/kuuos_plan_os_next_cycle_kernel_v0_3.py':'298b51bd691ed29abec083d418f5844804f2ea7b',
 'runtime/kuuos_plan_os_next_cycle_types_v0_3.py':'dd2baa516d2465136aa646a7d87e46c5a66a5d2a',
 'runtime/kuuos_plan_os_next_cycle_store_v0_3.py':'471977d4308688a9068b713450bd5abe0c2a8811',
 'runtime/kuuos_plan_os_replan_types_v0_2.py':'565931d46c8c4a17608fc6c95fef998f4b7884e2',
 'runtime/kuuos_plan_os_replan_store_v0_2.py':'643a05ca672b2deea3b5af494e3b1ea3b3d349ff',
 'runtime/kuuos_plan_os_replan_fixture_v0_2.py':'6ad60729f47196b6134d71264df1824c0b269c83',
 'runtime/v03_plan_os_next_cycle_basis_compiler_adapter.py':'6e930012693e28635c1ad2dbb95a1ad76a1f569c',
}

def insist(ok,label):
    if not ok:raise AssertionError(label)

def reject(fn,expected):
    try:fn()
    except (ValueError,RuntimeError) as e:
        insist(str(e)==expected,'unexpected_native_rejection:'+str(e))
        return str(e)
    raise AssertionError('native_rejection_missing:'+expected)

def build_next(root,label,observation,verification,learning_kind,scope,kind):
    from runtime.kuuos_plan_os_replan_store_v0_2 import ReplanStore
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    from runtime.v01_plan_os_replan_bound_synthesis import _complete_plan
    from runtime.kuuos_autonomous_mission_cycle_store_v0_21 import (
        apply_mission_cycle_event_persisted,recover_mission_cycle_store)
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore,build_initial_adapter_store_state
    from runtime.kuuos_plan_os_next_cycle_types_v0_3 import next_cycle_compiler_receipt_digest

    loop,info=build_loop(root,label,observation,verification,learning_kind,scope)
    # No additional host invocation is permitted during any extension or audit.
    p=unpack(loop.upper[-1].snapshot,'previous_plan');wa=unpack(loop.upper[2].snapshot,'wa')
    req=request_for(loop,kind)
    store=ReplanStore(root/'replan');rp=store.recover(require_snapshot_match=True)
    insist(seal(rp)==loop.replan.snapshot,'r7_replan_prefix_snapshot')
    k=api('replan').k
    for phase in PHASES[2:]:
        payload=expected_payload(rp,phase,req,loop)
        e=k.build_replan_event(state=rp,target_phase=phase,artifact_digest=digest(seal(payload)),
            payload=payload,now_ms=320_000+PHASES.index(phase)-1)
        res=store.apply(e);insist(res['status']=='APPLIED','native_replan_'+phase+':'+str(res.get('errors')))
        rp=res['state']
    trace=capture_stage('replan',store,unpack(loop.replan.arguments,'replan_args'))
    insist(trace.genesis==loop.replan.genesis and trace.commits[:1]==loop.replan.commits and
        trace.snapshot==seal(rp)==seal(store.recover(require_snapshot_match=True)),'r7_replan_append_only')
    receipt=phase_receipt(loop,rp)
    c=unpack(loop.first_cycle.contract,'contract');ms=unpack(loop.first_cycle.mission_state,'mission_state')
    mr=root/'upper'/'mission'
    e=next_mission_event(loop,rp)
    res=apply_mission_cycle_event_persisted(store_dir=mr,contract=c,mission_state=ms,event=e)
    insist(res['status']=='APPLIED','native_next_mission')
    m=res['result_state']
    raw=(mr/'cycle-ledger.jsonl').read_bytes();insist(raw.endswith(b'\n'),'mission_ledger_incomplete')
    rows=tuple(raw[:-1].split(b'\n'))
    insist(len(rows)==13 and rows[:12]==loop.first_cycle.commits+loop.mission.commits,'r7_mission_prefix_changed')
    insist(seal(m)==seal(recover_mission_cycle_store(store_dir=mr,contract=c)),'native_next_mission_recovery')
    ck=compiler_kernel()
    a=activation_for(p,wa,rp,receipt,m,e)
    steps,withheld=material_steps(rp)
    mat=ck.build_materialization_packet(current_plan_state=p,replan_state=rp,
        next_plan_activation_receipt=a,steps=steps,withheld_template_digests=withheld)
    legacy=ck.build_legacy_compat_activation_receipt(source_wa_state=wa,replan_phase_receipt=receipt,
        next_plan_activation_receipt=a,now_ms=350_000)
    args=dict(plan_id=p['plan_id']+'-next',plan_budget=2.0,maximum_step_risk=.4,now_ms=355_000)
    plan_trace=None;compiler=None;adapter=None;obstruction=None
    try:
        init=ck.build_next_cycle_initial_plan_state(source_wa_state=wa,legacy_compat_activation_receipt=legacy,
            replan_state=rp,next_plan_activation_receipt=a,**args)
    except ValueError as exc:
        if str(exc)!='legacy_compiler_route_projection_mismatch':raise
        obstruction=str(exc)
    else:
        ps=PlanStore(root/'compiled-plan');s=ps.initialize(init)
        s,_=_complete_plan(ps,s,mat['v01_steps'],300_000)
        plan_trace=capture_stage('plan',ps,args)
        insist(plan_trace.snapshot==seal(s)==seal(ps.recover(require_snapshot_match=True)),'native_compiled_plan_recovery')
        compiler=ck.build_next_cycle_compiler_receipt(previous_plan_state=p,replan_state=rp,
            next_plan_activation_receipt=a,materialization_packet=mat,compiled_plan_state=s,now_ms=380_000)
        ast=NextCycleAdapterStore(root/'compiler-store')
        aa=dict(adapter_id='r8-'+label,now_ms=375_000);ast.initialize(build_initial_adapter_store_state(**aa))
        commit=ast.commit(compiler);insist(commit['status']=='COMMITTED','native_compiler_commit')
        replay=ast.commit(compiler);insist(replay['status']=='REPLAYED' and ast.ledger_commit_count()==1,'native_single_use_replay')
        conflict=dict(compiler,compiled_plan_state_digest='different-plan')
        conflict['next_cycle_compiler_receipt_digest']=next_cycle_compiler_receipt_digest(conflict)
        reject(lambda:ast.commit(conflict),'adapter_replan_receipt_already_consumed')
        adapter=capture_stage('adapter',ast,aa)
        insist(adapter.snapshot==seal(commit['state'])==seal(ast.recover(require_snapshot_match=True)),'native_adapter_recovery')
    carry=carry_for(loop,rp,a,mat,compiler)
    w=NextWitness(loop,seal(req),trace,seal(receipt),rows[-1],seal(m),seal(a),seal(mat),seal(legacy),
        plan_trace,None if compiler is None else seal(compiler),adapter,seal(carry))
    info.update(kind=kind,native_obstruction=obstruction,
        compiled_plan_present=plan_trace is not None,
        original_r7_history_retained=True,mission_prefix_retained=True)
    return w,info

def exercise(root):
    cases=[];loops={}
    def emit(row):
        cases.append(row);print(json.dumps(row,ensure_ascii=False,sort_keys=True),flush=True)
    def failure(name,exc):
        emit(dict(name=name,status=BLOCKED,ok=False,exception=type(exc).__name__,detail=str(exc),traceback=traceback.format_exc()))
    def check(name,w,expected,*,reasons=(),required_debts=(),fixture=None,complete=False):
        try:
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',
                       side_effect=AssertionError('r8_audit_must_not_invoke_host')) as forbidden:
                z=audit_next(w);forbidden.assert_not_called()
            ok=z['status']==expected and z['admission_status']==NO_DATA and z['authority_granted'] is False and z['execution_permission'] is False
            ok=ok and all(any(reason in x for x in z['errors']+z['missing']) for reason in reasons)
            ok=ok and set(required_debts)<=set(z['open_debts'])
            if complete:
                q=z['details']
                ok=ok and q['replan']['status']==PASS and q['replan']['checked_steps']==7 and q['carry'] is True
                ok=ok and q['next_mission_checked'] is True and q['basis_eligible'] is True
                if expected==PASS:
                    ok=ok and q['plan']['status']==PASS and q['plan']['checked_steps']==7 and q['adapter'] is True
                    ok=ok and q['compiler_receipt_checked'] is True and z['native_obstruction'] is None
                else:
                    ok=ok and z['native_obstruction']=='legacy_compiler_route_projection_mismatch' and q['compiler_receipt_checked'] is False
                    ok=ok and z['errors']==['compiler:legacy_compiler_route_projection_mismatch'] and not z['missing']
            emit(dict(name=name,expected=expected,ok=ok,fixture=fixture,complete=complete,host_reinvoked=False,**z))
        except Exception as exc:failure(name,exc)
    variants=[
        ('matched-strengthen','MATCHED','PASSED','reinforcement','belief_candidate','strengthen',('replan',)),
        ('matched-continue','MATCHED','PASSED','reinforcement','belief_candidate','continue',('replan',)),
        ('matched-hold','MATCHED','PASSED','hold','no_change','hold',('replan',)),
        ('divergent-repair','DIVERGENT','FAILED','repair','plan_assumption','repair',('correction','replan')),
        ('divergent-hold','DIVERGENT','FAILED','hold','no_change','hold',('correction','replan')),
        ('inconclusive-reobserve','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy','reobserve',('observation','reobservation','replan')),
        ('inconclusive-hold','INCONCLUSIVE','INDETERMINATE','hold','no_change','hold',('observation','reobservation','replan')),
        ('conflicted-reobserve','CONFLICTED','INDETERMINATE','reobservation','observation_policy','reobserve',('observation','reobservation','replan')),
        ('conflicted-hold','CONFLICTED','INDETERMINATE','hold','no_change','hold',('observation','reobservation','replan')),
    ]
    for name,o,v,learning,scope,kind,debt in variants:
        try:
            # build_loop is the original R7 fixture; subsequent work must not re-invoke host.
            w,info=build_next(root/name,name,o,v,learning,scope,kind);loops[name]=w
            positive=kind in ('strengthen','continue')
            check(name,w,PASS if positive else BLOCKED,reasons=() if positive else ('legacy_compiler_route_projection_mismatch',),
                required_debts=debt,fixture=info,complete=True)
        except Exception as exc:failure(name,exc)
    if not {'matched-strengthen','matched-continue','divergent-repair','conflicted-hold'}<=set(loops):
        emit(dict(name='negative_probes_unavailable',status=NO_DATA,ok=False))
    else:
        w=loops['matched-strengthen'];other=loops['matched-continue'];d=loops['divergent-repair'];h=loops['conflicted-hold']
        check('missing-request',replace(w,request=None),NO_DATA,reasons=('request_missing',))
        check('other-request',replace(w,request=other.request),BLOCKED,reasons=('request_source_binding',))
        check('missing-replan',replace(w,replan=None),NO_DATA)
        check('missing-replan-commit',replace(w,replan=replace(w.replan,commits=w.replan.commits[:-1])),NO_DATA)
        check('other-replan',replace(w,replan=other.replan),BLOCKED,reasons=('genesis_constructor_image','replan_prefix_genesis_changed'))
        check('missing-replan-phase-receipt',replace(w,phase_receipt=None),NO_DATA)
        check('other-phase-receipt',replace(w,phase_receipt=other.phase_receipt),BLOCKED,reasons=('replan_phase_receipt_image',))
        check('missing-next-mission',replace(w,mission_commit=None),NO_DATA)
        check('other-mission',replace(w,mission_commit=other.mission_commit),BLOCKED,reasons=('next_mission_commit_image',))
        check('missing-next-activation',replace(w,activation=None),NO_DATA)
        check('other-activation',replace(w,activation=other.activation),BLOCKED,reasons=('next_activation_constructor_image',))
        from runtime.kuuos_plan_os_next_cycle_types_v0_3 import (
            next_plan_activation_receipt_digest,materialization_packet_digest,adapter_store_commit_digest)
        from runtime.kuuos_plan_os_replan_types_v0_2 import replan_state_digest,replan_event_digest,store_commit_digest
        from runtime.kuuos_plan_os_types_v0_1 import plan_store_commit_digest
        act=unpack(w.activation,'activation');act['mission_cycle_cycle_index']-=1
        act['next_plan_activation_receipt_digest']=next_plan_activation_receipt_digest(act)
        check('resealed-early-activation',replace(w,activation=seal(act)),BLOCKED,reasons=('next_activation_constructor_image',))
        # Native activation constructor itself, not just the R8 exact-image wrapper.
        rp=unpack(w.replan.snapshot,'replan');p=unpack(w.loop.upper[-1].snapshot,'plan')
        wa=unpack(w.loop.upper[2].snapshot,'wa');rec=unpack(w.phase_receipt,'receipt')
        m=unpack(w.mission_snapshot,'mission');e=unpack(w.mission_commit,'commit')['event']
        ck=compiler_kernel()
        def native_activation(phase,cycle):
            return ck.build_next_plan_activation_receipt(current_plan_state=p,source_wa_state=wa,replan_state=rp,
                replan_phase_receipt=rec,mission_cycle_phase=phase,mission_cycle_cycle_index=cycle,
                mission_cycle_state_digest=m['mission_cycle_state_digest'],mission_plan_phase_event_digest=e['mission_cycle_event_digest'],now_ms=340_001)
        for name,phase,cycle,reason in (
            ('native-early','plan',1,'next_cycle_activation_too_early'),
            ('native-late','plan',3,'next_cycle_activation_window_missed'),
            ('native-wrong-phase','replan',2,'next_cycle_plan_phase_required')):
            try:
                why=reject(lambda:native_activation(phase,cycle),reason)
                emit(dict(name=name,status=BLOCKED,expected=BLOCKED,ok=True,native_reason=why,host_reinvoked=False,authority_granted=False,admission_status=NO_DATA,execution_permission=False))
            except Exception as exc:failure(name,exc)
        mat=unpack(w.materialization,'mat');mat['materialized_steps'][0]['template_digest']='other'
        mat['materialization_packet_digest']=materialization_packet_digest(mat)
        check('resealed-materialization',replace(w,materialization=seal(mat)),BLOCKED,reasons=('materialization_constructor_image',))
        check('missing-legacy',replace(w,legacy=None),NO_DATA)
        check('other-legacy',replace(w,legacy=other.legacy),BLOCKED,reasons=('legacy_activation_constructor_image',))
        check('missing-plan',replace(w,plan=None),NO_DATA)
        check('other-plan',replace(w,plan=other.plan),BLOCKED,reasons=('compiled_plan_genesis_image',))
        check('missing-compiler',replace(w,compiler=None),NO_DATA,reasons=('carry_compiler_unresolved',))
        erased=unpack(w.carry,'carry');erased['open_debts']=[]
        check('missing-compiler-and-debt-erasure',replace(w,compiler=None,carry=seal(erased)),BLOCKED,reasons=('compiler_missing','carry_exact_debt_image'))
        wrong=unpack(w.carry,'carry');wrong['compiler_digest']='a'*64
        check('missing-plan-and-carry-digest-conflict',replace(w,plan=None,carry=seal(wrong)),BLOCKED,reasons=('compiled_plan_trace_missing','carry_compiler_digest_conflict'))
        unconfirmed=unpack(w.carry,'carry');unconfirmed['compiler_digest']=None
        check('missing-compiler-null-is-unresolved',replace(w,compiler=None,carry=seal(unconfirmed)),NO_DATA,reasons=('carry_compiler_unresolved',))
        malformed=unpack(w.compiler,'compiler');malformed['compiled_plan_state_digest']='other-state'
        check('missing-plan-and-malformed-compiler',replace(w,plan=None,compiler=seal(malformed)),BLOCKED,reasons=('compiled_plan_trace_missing','carry_unverified_compiler_local_digest'))
        check('other-compiler',replace(w,compiler=other.compiler),BLOCKED,reasons=('compiler_receipt_constructor_image',))
        check('missing-adapter',replace(w,adapter=None),NO_DATA)
        row=unpack(w.adapter.commits[0],'adapter_commit');row['commit_index']=9
        row['adapter_store_commit_digest']=adapter_store_commit_digest(row)
        check('resealed-adapter-index',replace(w,adapter=replace(w.adapter,commits=(seal(row),))),BLOCKED,reasons=('adapter_full_commit_image',))
        check('missing-carry',replace(w,carry=None),NO_DATA)
        debt=unpack(d.carry,'carry');debt['open_debts'].remove('correction')
        check('correction-debt-erasure',replace(d,carry=seal(debt)),BLOCKED,reasons=('legacy_compiler_route_projection_mismatch','carry_exact_debt_image'))
        debt=unpack(h.carry,'carry');debt['open_debts'].remove('reobservation')
        check('hold-reobservation-erasure',replace(h,carry=seal(debt)),BLOCKED,reasons=('carry_exact_debt_image',))
        check('obstructed-route-fake-compiler',replace(d,plan=w.plan,compiler=w.compiler,adapter=w.adapter),BLOCKED,reasons=('obstructed_route_cannot_have_compiler',))
        req=unpack(d.request,'request');req['kind']='strengthen'
        check('unresolved-debt-promoted-to-effect',replace(d,request=seal(req)),BLOCKED,reasons=('unresolved_debt_effect_candidate',))
        snap=unpack(w.replan.snapshot,'replan');snap['active_now']=True
        snap['replan_state_digest']=replan_state_digest(snap)
        check('resealed-immediate-replan-activation',replace(w,replan=replace(w.replan,snapshot=seal(snap))),BLOCKED,reasons=('replan_commit_future_boundary',))
    complete=[x for x in cases if x.get('complete') and x.get('ok')]
    positives=[x for x in complete if x['status']==PASS]
    statuses={s:sum(x.get('status')==s for x in cases) for s in (PASS,BLOCKED,NO_DATA)}
    ok=len(cases)==43 and len({x['name'] for x in cases})==43 and len(complete)==9 and len(positives)==2 and all(x['ok'] for x in cases)
    return dict(status=PASS if ok else BLOCKED,cases=len(cases),statuses=statuses,failed_cases=[x['name'] for x in cases if not x['ok']],
        complete_replan_routes=len(complete),compiler_paths=len(positives),retained_route_obstructions=len(complete)-len(positives),
        replan_transitions=sum(x['details']['replan']['checked_steps'] for x in complete),
        new_replan_transitions=6*len(complete),next_mission_transitions=len(complete),
        compiled_plan_transitions=sum(x['details']['plan']['checked_steps'] for x in positives),adapter_commits=len(positives),
        scope='native synthetic fixed mission-state R7 continuation, synthetic choice/qi, no new Wa decision or canonical receipt semantics, no external effect or execution authority')

def main():
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--run-original-fixtures',action='store_true');a=p.parse_args()
    if not a.run_original_fixtures:
        print(json.dumps(dict(status=NO_DATA,reason='fixture_execution_not_requested')));return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):raise RuntimeError('runtime_loaded_before_pin_verification')
    try:
        with tempfile.TemporaryDirectory(prefix='kuuos-r8-original-') as tmp:
            root=Path(tmp);n=copy_runtime(a.repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**R7_BLOBS,**EXTRA_BLOBS})
            insist(n==2099,'runtime_blob_count')
            sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
            result=exercise(root/'fixtures');result.update(commit=PIN,tree=TREE,runtime_blobs_verified=n)
            print(json.dumps(result,ensure_ascii=False,sort_keys=True),flush=True)
            return 0 if result['status']==PASS else 1
    except (OSError,subprocess.CalledProcessError) as exc:
        print(json.dumps(dict(status=NO_DATA,reason='pinned_source_unavailable',detail=str(exc))));return 2

if __name__=='__main__':raise SystemExit(main())
