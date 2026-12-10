"""R7 original-runtime synthetic fixture runner.
One fixture.success execution per constructed case. Audits of the resulting
ledger never re-invoke the host. No connector, real registry, or external effect.
"""
from __future__ import annotations
from dataclasses import replace
from pathlib import Path
from unittest.mock import patch
import argparse,json,subprocess,sys,tempfile,traceback
sys.path.insert(0,str(Path(__file__).resolve().parent))
from closed_loop_replay import (LoopWitness,MissionTail,api,mission_api,make_debt,history_for,
    expected_mission_artifacts,audit_loop,seal,unpack,digest,PASS,BLOCKED,NO_DATA,PIN)
sys.path.append(str(Path(__file__).resolve().parent.parent/'r7'))
from upper_fixture import build_long_chain
from upper_replay import capture as capture_stage
from run_original_store_replay import capture as capture_lower, EXTRA_BLOBS as R5_BLOBS
from run_original_upper_replay import EXTRA_BLOBS as R6_BLOBS
from run_original_integration import copy_runtime,ENTRY_BLOBS,TREE

EXTRA_BLOBS={
    'runtime/kuuos_act_os_fixture_v0_1.py':'dbb1bc7426172f98d41ebc38186be16ef6199808',
    'runtime/kuuos_act_os_store_v0_1.py':'24ebc89667c493498926e8d03bb21f952f448cce',
    'runtime/kuuos_act_os_types_v0_1.py':'6894f380cfbeee008610cf93d5357daac38e93cc',
    'runtime/kuuos_plan_os_replan_kernel_v0_2.py':'bfdebd36e3c847034904faa6d1be0c1c93a72230',
    'runtime/v01_act_os_authority_bound_invocation.py':'971949dd22fae9f029b153ec6ebe68ab4d91c9f8',
    'runtime/kuuos_cooperative_host_adapter_idempotent_tick_v0_17.py':'d0b10d202c24d256aa893b5778fc844e71e3c8da',
    'runtime/kuuos_cooperative_host_adapter_projection_v0_17.py':'94ebae36cda5d0d4c4598a68fed0409e638b0288',
    'runtime/kuuos_cooperative_host_adapter_license_v0_17.py':'1701fc1a802ed1fa3c630e71f735ddbf3e343d33',
}

def insist(ok,label):
    if not ok:raise AssertionError(label)

def build_loop(root,label,observation,verification,kind,scope):
    from runtime.v017_host_adapter_fixtures import registry,success_executor
    from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
    from runtime.kuuos_act_os_fixture_v0_1 import host_inputs,prepared_project_state
    from runtime.v01_act_os_authority_bound_invocation import _finish as finish_act
    from runtime.kuuos_observe_os_fixture_v0_1 import prepared_assessed_state
    from runtime.v01_observe_os_effect_grounded_observation import _finish as finish_observe
    from runtime.kuuos_verify_os_fixture_v0_1 import prepared_corroborated_state
    from runtime.v01_verify_os_evidence_bound_verification import _finish as finish_verify
    from runtime.kuuos_learn_os_fixture_v0_1 import prepared_gated_state
    from runtime.v01_learn_os_future_only_evidence_learning import _finish as finish_learn
    from runtime.kuuos_autonomous_mission_cycle_store_v0_21 import (
        apply_mission_cycle_event_persisted,recover_mission_cycle_store)
    from runtime.kuuos_plan_os_replan_store_v0_2 import ReplanStore
    insist(registry()=={'fixture.success':success_executor},'non_fixture_registry')
    upper,wa_activation,first,_=build_long_chain(root/'upper',label,'CONSENSUS_CANDIDATE','ENDORSE')
    plan=unpack(upper[-1].snapshot,'plan')
    c=unpack(first.contract,'contract');ms=unpack(first.mission_state,'mission_state')
    mission_root=root/'upper'/'mission'
    mission_k,_=mission_api()
    mission=unpack(first.final,'first_final')
    def advance(phase,artifact,metadata,ts):
        nonlocal mission
        insist(c['valid_from_ms']<=ts<c['expires_at_ms'],'fixture_contract_window')
        event=mission_k.build_mission_cycle_event(contract=c,mission_state=ms,cycle_state=mission,
            artifact_digest=artifact,actor_id='r7-fixture-agent',actor_role='worker',
            issued_at_ms=ts,cost=1.0 if phase=='act' else 0.0,
            artifact_refs=['r7-'+label+'-'+phase],metadata=metadata)
        insist(event['to_phase']==phase and event['cycle_index']==1,'native_mission_phase')
        result=apply_mission_cycle_event_persisted(store_dir=mission_root,contract=c,mission_state=ms,event=event)
        insist(result['status']=='APPLIED','native_mission_apply:'+phase)
        mission=result['result_state']
        return event
    plan_event=advance('plan',plan['plan_state_digest'],{},80_000)
    pa=build_plan_phase_activation_receipt(state=plan,mission_cycle_phase='plan',
        mission_cycle_state_digest=mission['mission_cycle_state_digest'],
        plan_phase_receipt_digest=plan_event['mission_cycle_event_digest'],now_ms=80_001)
    job='r7-'+label+'-job';aid='r7-'+label+'-act'
    policy,bundle,license,projection=host_inputs(job_id=job)
    act_store,a=prepared_project_state(root=root/'act',act_id=aid,plan_state=plan,plan_activation=pa,
        job_id=job,host_license=license,projection=projection)
    a,_=finish_act(store=act_store,state=a,bundle=bundle,policy=policy,invoke_ms=90_004)
    insist(a['route']=='EFFECT_RECORDED' and a['effect_recorded'] is True,'fixture_act_effect')
    advance('act',a['host_receipt_digest'],{'action_receipt_digest':a['host_receipt_digest'],
        'lower_authority_receipt_digest':a['host_license_digest'],'licensed_effect_applied':True},95_000)
    act=capture_stage('act',act_store,dict(act_id=aid,now_ms=90_000))
    insist(act.snapshot==seal(a)==seal(act_store.recover(require_snapshot_match=True)),'act_native_recovery')
    oid='r7-'+label+'-observe'
    os,o=prepared_assessed_state(root=root/'observe',observe_id=oid,act_state=a,conflict=observation=='CONFLICTED')
    o,_=finish_observe(store=os,state=o,verdict=observation,tick=10)
    ot=capture_lower(os,('ActOS','ObserveOS'),a,{'observe_id':oid,'now_ms':98_000})
    insist(ot.snapshot==seal(o)==seal(os.recover(require_snapshot_match=True)),'observe_native_recovery')
    advance('observe',o['observe_state_digest'],{},105_000)
    vid='r7-'+label+'-verify'
    vs,v=prepared_corroborated_state(root=root/'verify',verify_id=vid,observe_state=o,
        admissible=verification!='INDETERMINATE',falsifier_triggered=verification=='FAILED')
    v,_=finish_verify(store=vs,state=v,verdict=verification,criterion_satisfied=verification=='PASSED',tick=10)
    vt=capture_lower(vs,('ObserveOS','VerifyOS'),o,{'verify_id':vid,'now_ms':110_000})
    insist(vt.snapshot==seal(v)==seal(vs.recover(require_snapshot_match=True)),'verify_native_recovery')
    advance('verify',v['verification_evidence_digest'],{'verdict':verification.lower(),
        'verification_evidence_digest':v['verification_evidence_digest']},130_000)
    lid='r7-'+label+'-learn'
    ls,l=prepared_gated_state(root=root/'learn',learn_id=lid,verify_state=v,learning_kind=kind,target_scope=scope)
    l,_=finish_learn(store=ls,state=l,tick=10)
    lt=capture_lower(ls,('VerifyOS','LearnOS'),v,{'learn_id':lid,'now_ms':200_000})
    insist(lt.snapshot==seal(l)==seal(ls.recover(require_snapshot_match=True)),'learn_native_recovery')
    advance('learn',l['learning_delta_digest'],{'future_only':True,'memory_overwrite':False},220_000)
    debt=make_debt(plan,a,o,v,l,1)
    advance('replan',digest(seal(debt)),{'next_plan_basis_digest':digest(seal(debt))},290_000)
    # The native mission store must recover the full 12-event prefix + extension.
    raw=(mission_root/'cycle-ledger.jsonl').read_bytes()
    insist(raw.endswith(b'\n'),'mission_ledger_incomplete')
    rows=tuple(raw[:-1].split(b'\n'))
    insist(len(rows)==12 and rows[:6]==first.commits,'mission_original_prefix_changed')
    snapshot_raw=(mission_root/'snapshot.json').read_bytes()
    insist(seal(json.loads(snapshot_raw))==seal(mission)==seal(recover_mission_cycle_store(
        store_dir=mission_root,contract=c)),'mission_native_recovery')
    tail=MissionTail(rows[6:],seal(mission))
    replan_k=api('replan').k
    args=dict(replan_id='r7-'+label+'-replan',current_cycle_index=1,plan_budget=2.0,
        maximum_candidate_risk=.5,base_switch_threshold=.1,now_ms=300_000)
    store=ReplanStore(root/'replan')
    rp=store.initialize(replan_k.build_initial_replan_state(current_plan_state=plan,learn_state=l,**args))
    history=history_for(rp,plan,a,o,v,l,mission,debt)
    event=replan_k.build_replan_event(state=rp,target_phase='history',artifact_digest=history['history_packet_digest'],
        payload={'history_packet':history},now_ms=310_001)
    result=store.apply(event)
    insist(result['status']=='APPLIED','native_replan_history')
    rp=result['state']
    replan=capture_stage('replan',store,args)
    insist(replan.snapshot==seal(rp)==seal(store.recover(require_snapshot_match=True)),'replan_native_recovery')
    w=LoopWitness(upper,wa_activation,first,seal(pa),act,seal(bundle),seal(license),
        (ot,vt,lt),tail,seal(debt),replan)
    return w,{'observation':observation,'verification':verification,'learning_kind':kind,
        'mission_raw_ledger_sha256':digest(raw),'mission_raw_snapshot_sha256':digest(snapshot_raw)}

def exercise(root):
    cases=[];loops={}
    def emit(row):
        cases.append(row);print(json.dumps(row,ensure_ascii=False,sort_keys=True),flush=True)
    def failure(name,exc):
        emit(dict(name=name,status=BLOCKED,ok=False,exception=type(exc).__name__,detail=str(exc),
            traceback=traceback.format_exc()))
    def check(name,w,expected,*,reason=None,required_debts=None,fixture=None):
        try:
            # The only original effect invocation is fixture construction, not audit.
            with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',
                       side_effect=AssertionError('audit_must_not_invoke_host')) as forbidden:
                result=audit_loop(w)
                forbidden.assert_not_called()
            ok=(result['status']==expected and result['authority_granted'] is False and
                result['admission_status']==NO_DATA)
            if reason:
                reasons=(reason,) if isinstance(reason,str) else reason
                ok=ok and all(any(r in x for x in result['errors']+result['missing']) for r in reasons)
            if required_debts is not None:ok=ok and set(required_debts)<=set(result['open_debts'])
            if expected==PASS:
                details=result['details']
                ok=ok and all(details[s]['status']==PASS for s in ('upper','mission','act','observe','verify','learn','replan'))
                ok=ok and details['mission_artifact_binding'] is True and details['act']['checked_steps']==6
                ok=ok and details['mission']['checked_steps']==6 and details['replan']['checked_steps']==1
            emit(dict(name=name,expected=expected,ok=ok,fixture=fixture,host_reinvoked=False,**result))
        except Exception as exc:failure(name,exc)
    variants=[
        ('matched','MATCHED','PASSED','reinforcement','belief_candidate',['replan']),
        ('divergent','DIVERGENT','FAILED','repair','plan_assumption',['correction','replan']),
        ('inconclusive','INCONCLUSIVE','INDETERMINATE','reobservation','observation_policy',['observation','reobservation','replan']),
        ('conflicted','CONFLICTED','INDETERMINATE','reobservation','observation_policy',['observation','reobservation','replan'])]
    for label,o,v,kind,scope,debt in variants:
        for suffix,k,s in (('candidate',kind,scope),('hold','hold','no_change')):
            name=label+'-'+suffix
            try:
                w,info=build_loop(root/name,name,o,v,k,s);loops[name]=w
                check(name,w,PASS,required_debts=debt,fixture=info)
            except Exception as exc:failure(name,exc)
    required={'matched-candidate','divergent-hold','inconclusive-hold','conflicted-hold'}
    if not required<=set(loops):
        emit(dict(name='negative_probes_unavailable',status=NO_DATA,ok=False))
    else:
        w=loops['matched-candidate'];d=loops['divergent-hold'];u=loops['inconclusive-hold']
        check('missing-plan-activation',replace(w,plan_activation=None),NO_DATA)
        check('missing-act',replace(w,act=None),NO_DATA)
        check('missing-act-commit',replace(w,act=replace(w.act,commits=w.act.commits[:-1])),NO_DATA)
        check('wrong-plan-activation',replace(w,plan_activation=d.plan_activation),BLOCKED,reason='plan_activation_constructor_image')
        check('wrong-host-license',replace(w,host_license=d.host_license),BLOCKED,reason='act_license_substitution')
        check('wrong-host-bundle',replace(w,host_bundle=d.host_bundle),BLOCKED,reason='act_bundle_substitution')
        act_api=api('act')
        bad=unpack(w.act.snapshot,'act_snapshot');bad['automatic_plan_completion']=True
        bad['act_state_digest']=act_api.sd(bad)
        check('resealed-act-snapshot',replace(w,act=replace(w.act,snapshot=seal(bad))),BLOCKED)
        later=unpack(w.act.commits[-1],'act_commit');later['commit_index']=999
        later['act_store_commit_digest']=act_api.cd(later)
        check('act-gap-and-later-conflict',replace(w,act=replace(w.act,commits=(None,)+w.act.commits[1:-1]+(seal(later),))),BLOCKED,reason='commit_identity')
        check('lower-missing-suffix',replace(w,lower=w.lower[:2]+(replace(w.lower[-1],commits=w.lower[-1].commits[:-1]),)),NO_DATA)
        check('lower-source-substitution',replace(w,lower=w.lower[:2]+d.lower[2:]),BLOCKED,reason='source_bytes_not_previous_snapshot')
        check('missing-mission',replace(w,mission=None),NO_DATA)
        check('missing-mission-commit',replace(w,mission=replace(w.mission,commits=w.mission.commits[:-1])),NO_DATA)
        check('missing-mission-snapshot',replace(w,mission=replace(w.mission,snapshot=None)),NO_DATA)
        check('other-mission-tail',replace(w,mission=d.mission),BLOCKED,reason='mission_commit_scope')
        _,t=mission_api()
        row=unpack(w.mission.commits[-1],'mission_commit');row['mission_usage_delta']['completed_cycles']=9
        row['mission_cycle_store_commit_digest']=t.store_commit_digest(row)
        check('resealed-mission-usage',replace(w,mission=replace(w.mission,commits=w.mission.commits[:-1]+(seal(row),))),BLOCKED,reason='mission_commit_full_image')
        row=unpack(w.mission.commits[-1],'mission_commit');row['event']['issued_at_ms']=1_000_001
        row['event']['mission_cycle_event_digest']=t.event_digest(row['event']);row['event_digest']=row['event']['mission_cycle_event_digest']
        row['mission_cycle_store_commit_digest']=t.store_commit_digest(row)
        check('mission-gap-and-later-expiry',replace(w,mission=replace(w.mission,commits=(None,)+w.mission.commits[1:-1]+(seal(row),))),BLOCKED,reason='mission_contract_expired')
        snap=unpack(w.mission.snapshot,'mission_snapshot');snap['cycle_summaries'][0]['verification_verdict']='passed'
        snap['mission_cycle_state_digest']=t.state_digest(snap)
        check('resealed-mission-history',replace(w,mission=replace(w.mission,snapshot=seal(snap))),BLOCKED,reason='mission_snapshot_full_image')
        check('missing-debt',replace(w,debt=None),NO_DATA)
        erased=unpack(d.debt,'debt');erased['open_debts'].remove('correction')
        check('hold-correction-erasure',replace(d,debt=seal(erased)),BLOCKED,reason='debt_not_exact_source_image')
        erased=unpack(u.debt,'debt');erased['open_debts'].remove('reobservation')
        check('hold-reobservation-erasure',replace(u,debt=seal(erased)),BLOCKED,reason='debt_not_exact_source_image')
        erased=unpack(d.debt,'debt');insist(bool(erased['source_counterevidence_digests']),'counterevidence_fixture_empty')
        erased['source_counterevidence_digests']=[]
        check('hold-counterevidence-erasure',replace(d,debt=seal(erased)),BLOCKED,reason='debt_not_exact_source_image')
        check('missing-replan',replace(w,replan=None),NO_DATA)
        args=unpack(w.replan.arguments,'replan_arguments');args['current_cycle_index']=2
        check('wrong-replan-cycle',replace(w,replan=replace(w.replan,arguments=seal(args))),BLOCKED,reason='replan_cycle_binding')
        rp_api=api('replan')
        snap=unpack(w.replan.snapshot,'replan_snapshot');snap['active_now']=True
        snap['replan_state_digest']=rp_api.sd(snap)
        check('resealed-immediate-activation',replace(w,replan=replace(w.replan,snapshot=seal(snap))),BLOCKED)
        check('other-replan',replace(w,replan=d.replan),BLOCKED,
            reason=('genesis_constructor_image','replan_future_boundary'))
        check('other-replan-missing-snapshot',replace(w,replan=replace(d.replan,snapshot=None)),BLOCKED,
            reason=('genesis_constructor_image','snapshot'))
        check('missing-replan-snapshot',replace(w,replan=replace(w.replan,snapshot=None)),NO_DATA,
            reason='snapshot')
        check('missing-history-commit',replace(w,replan=replace(w.replan,commits=())),NO_DATA)
        row=unpack(w.replan.commits[0],'replan_commit')
        hist=row['event']['payload']['history_packet'];hist['learning_history_digest']='substituted-learning-history'
        hist['history_packet_digest']=rp_api.t.history_packet_digest(hist)
        row['event']['artifact_digest']=hist['history_packet_digest']
        row['event']['replan_event_digest']=rp_api.ed(row['event'])
        row['replan_store_commit_digest']=rp_api.cd(row)
        check('resealed-replan-history',replace(w,replan=replace(w.replan,commits=(seal(row),))),BLOCKED,reason='replan_history_source_image')
        check('missing-upper-commit',replace(w,upper=(replace(w.upper[0],commits=w.upper[0].commits[:-1]),)+w.upper[1:]),NO_DATA)
    positive=[c for c in cases if c.get('expected')==PASS and c.get('ok')]
    statuses={k:sum(c.get('status')==k for c in cases) for k in (PASS,BLOCKED,NO_DATA)}
    ok=len(cases)==38 and len({c['name'] for c in cases})==38 and len(positive)==8 and all(c['ok'] for c in cases)
    return dict(status=PASS if ok else BLOCKED,cases=len(cases),statuses=statuses,
        failed_cases=[c['name'] for c in cases if not c['ok']],
        positive_upper_transitions=30*len(positive),positive_act_transitions=sum(c['details']['act']['checked_steps'] for c in positive),
        positive_lower_transitions=sum(c['details'][s]['checked_steps'] for c in positive for s in ('observe','verify','learn')),
        positive_mission_tail_transitions=sum(c['details']['mission']['checked_steps'] for c in positive),
        positive_replan_history_transitions=sum(c['details']['replan']['checked_steps'] for c in positive),
        scope='native synthetic stores, fixed mission-state two-cycle trace; no real host effect, canonical receipt semantics, compiler/next plan activation, R2 admission or Lean refinement')

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--repo',type=Path,required=True)
    p.add_argument('--run-original-fixtures',action='store_true')
    a=p.parse_args()
    if not a.run_original_fixtures:
        print(json.dumps({'status':NO_DATA,'reason':'fixture_execution_not_requested'}));return 2
    if any(k=='runtime' or k.startswith('runtime.') for k in sys.modules):
        raise RuntimeError('runtime_loaded_before_pin_verification')
    try:
        with tempfile.TemporaryDirectory(prefix='kuuos-r7-original-') as tmp:
            root=Path(tmp);n=copy_runtime(a.repo,root,entries={**ENTRY_BLOBS,**R5_BLOBS,**R6_BLOBS,**EXTRA_BLOBS})
            insist(n==2099,'runtime_blob_count')
            sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
            result=exercise(root/'fixtures');result.update(commit=PIN,tree=TREE,runtime_blobs_verified=n)
            print(json.dumps(result,ensure_ascii=False,sort_keys=True),flush=True)
            return 0 if result['status']==PASS else 1
    except (OSError,subprocess.CalledProcessError) as exc:
        print(json.dumps({'status':NO_DATA,'reason':'pinned_source_or_fixture_unavailable','detail':str(exc)}))
        return 2

if __name__=='__main__':raise SystemExit(main())
