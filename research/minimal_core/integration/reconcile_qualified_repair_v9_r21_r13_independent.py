"""R21 R13 independent qualification, Dual-Wa and native PlanStore replay.
Separate fixed-source decoder, semantic/ledger reconstruction and live regression.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from unittest.mock import patch
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core'; e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image
    from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
    from runtime.kuuos_plan_os_state_v0_1 import build_initial_plan_state,validate_plan_state
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    from runtime.kuuos_decision_os_wa_state_v0_3 import validate_wa_state
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import read_product
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    dg=lambda x:h(seal(x))
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    r10=e/'reassembly-v9-r21-derived-cycle-r10-independent'
    r11=e/'reassembly-v9-r21-historical-learning-r11-independent'
    r12=e/'reassembly-v9-r21-reobservation-feedback-r12-independent'
    r13=e/'reassembly-v9-r21-qualified-repair-r13'
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    rr10=receipt(r10,'e073b88a3641e4561a8b489ab72519ca22b7abff','SCOPED_REASSEMBLY_V9_R21_R10_INDEPENDENT_PASS',22)
    rr11=receipt(r11,'6a54ba8fa7e43b67a1382569f9ff92af21d0c916','SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',22)
    rr12=receipt(r12,'d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38)
    rr13=receipt(r13,'8ff745c12197f86e9766d41f2f895c413bdc2fc0','SCOPED_REASSEMBLY_V9_R21_R13_QUALIFIED_REPAIR_PASS',22)
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca','SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    need(rr13['run_id']=='48059428195' and rr13['tested_head']=='758136231c01501935ba8342edce0b7ae9df71fe' and rr13['R12_independent_saved_head']=='88411b8a5df179ec8fb45ecbf800649ddd9b7f08','R13_fixed_identity')
    need(rr12['run_id']=='48056843869' and rr10['run_id']=='48049933239' and rr9['run_id']=='48039902850' and rr11['run_id']=='48053022699','parent_runs')
    need(blob(Path(ck.__file__).read_bytes())=='298b51bd691ed29abec083d418f5844804f2ea7b','old_compiler_pin')
    domains=[{x['mode']:x for x in r['rows']} for r in (rr9,rr11,rr12,rr13)]
    modes={'sequential','batch','seed','direct'}
    need(all(set(x)==modes and len(x)==4 for x in domains),'mode_domain')
    for d,stem in ((r9,'r21-r9-independent'),(r11,'r21-r11-independent'),(r12,'r21-r12-independent'),(r13,'r21-r13')):
        need(inventory(d/(stem+'-normal'))==inventory(d/(stem+'-optimized')),'normal_optimized:'+stem)
    s11=r11/'r21-r11-independent-normal';s12=r12/'r21-r12-independent-normal';s13=r13/'r21-r13-normal'
    src=next(x for x in rr18['source_cases'] if x['name']=='inconclusive')
    docs,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),src['memory']['pins'])
    previous=json.loads(docs['PlanOS/snapshot.json']);oldwa=json.loads(docs['DecisionOSWa/snapshot.json']);verify=json.loads(docs['VerifyOS/snapshot.json'])
    source_bytes=raw([previous,oldwa,verify])
    out.mkdir(parents=True,exist_ok=False)
    audits=[];extra=[];objects=0;roots=0;commits=0;fixed={}
    def unpack(d,mode,pin):
        b=(d/mode/(pin+'.json')).read_bytes();v=json.loads(b)
        need(h(b)==pin and raw(v)==b and not v['authority'] and not v['execution_permission'],'record_bytes')
        rootpins={mp+'/'+k:q for mp,entry in v['entries'].items() for k,q in entry['roots'].items()}
        content,n=decode_image(expand_archive(v),rootpins)
        need(v['distillation']['objects']==n and v['distillation']['root_count']==len(content),'archive_counts')
        return v,b,content,n
    def inspect(parent,product):
        nonlocal commits
        w=json.loads(parent['witness']); learn=json.loads(parent['learn'])['snapshot'];feedback=json.loads(parent['feedback'])['projection']
        diagnostic=json.loads(parent['observation']);proposal=feedback['proposal']
        need(h(parent['witness'])=='ee3eb62cf8ceb6f02a5bd521d3c88281f146e517a3abf4b4ec50bca8f31efb87' and feedback['fresh_diagnostic']==diagnostic and feedback['fresh_diagnostic_sha256']==dg(diagnostic) and proposal['avoid_unmodified_retry'] is True and proposal['observed_obstruction_persists'] is True and proposal['prerequisite']=='new_compatible_compiler_candidate_and_separate_validation' and proposal['observation_request']=='recheck_only_after_compiler_compatibility_change' and learn['learning_delta']['after_candidate_digest']==dg(proposal) and learn['learning_delta']['change_rationale_digest']==dg(feedback) and learn['source_verify_state_digest']==verify['verify_state_digest'] and not proposal['active_now'] and not proposal['execution_permission'],'independent_learned_gate')
        rp=w['replan']['snapshot'];rec=w['phase_receipt'];wa=w['wa']['snapshot'];m=w['mission_snapshot'];event=w['mission_commits'][-1]['event']
        old=raw([previous,oldwa,w,learn])
        need(not validate_wa_state(wa) and wa['current_phase']=='commit' and wa['route']=='REOBSERVE' and rp['route']=='REOBSERVATION_PLAN_CANDIDATE' and wa['wa_state_digest']!=oldwa['wa_state_digest'] and wa['lineage_id']==previous['lineage_id']==rp['lineage_id'] and wa['mission_contract_digest']==previous['mission_contract_digest']==rp['mission_contract_digest'] and rp['source_learning_delta']==learn['learning_delta'] and rp['source_learn_state_digest']==learn['learn_state_digest'] and w['receipt']['previous_plan_state_digest']==previous['plan_state_digest'] and w['receipt']['previous_wa_state_digest']==oldwa['wa_state_digest'] and w['receipt']['new_wa_state_digest']==wa['wa_state_digest'] and m['current_phase']=='plan' and m['cycle_index']==rp['active_from_cycle']==2 and event['to_phase']=='plan' and event['artifact_digest']==rp['next_plan_basis_digest'] and not w['receipt']['authority_granted'] and not w['receipt']['execution_permission'],'independent_dual_source')
        constrained=w['constrained'];decision=w['decision']['snapshot'];plural=w['plural']['snapshot']
        candidates={q['candidate_id']:q for q in constrained['candidates']}
        admissible=set(constrained['admissible_candidate_ids'])
        need(constrained['current_phase']=='constrain' and not constrained['selected_candidate_id'] and len(candidates)==len(constrained['candidates']) and {q['option_id'] for q in decision['options']}==set(candidates) and len(decision['options'])==len(candidates) and all(q['description_digest']==candidates[q['option_id']]['candidate_digest'] for q in decision['options']) and set(decision['admissible_option_ids'])<=admissible and set(plural['source_option_ids'])==set(decision['admissible_option_ids'])==set(wa['source_option_ids']),'independent_selection_domain')
        viable=(admissible & set(wa['source_option_ids']) & set(wa['review_option_ids']))-set(plural['veto_excluded_option_ids'])
        eligible=[q for k,q in candidates.items() if k in viable and q['candidate_type']=='reobserve']
        need(len(eligible)==1,'independent_unique_selection');selected=eligible[0]
        need(selected['candidate_id']==rp['selected_candidate_id'] and selected['candidate_digest']==rp['selected_candidate_digest'] and w['decision_receipt']==rp['decision_receipt'],'independent_selection')
        val,obs,doc=(json.loads(product[k]) for k in ('validation','reobservation','compiler'))
        result=doc['result'];trace=result['plan_trace'];material=result['materialization'];sy=rp['synthesis_packet']
        need(result['schema']=='r13-dual-wa-compiler-candidate-v1' and result['selected_candidate_id']==selected['candidate_id'] and result['route_projection_compatible'] is True and result['previous_plan_digest']==previous['plan_state_digest'] and result['old_wa_digest']==oldwa['wa_state_digest'] and result['new_wa_digest']==wa['wa_state_digest'] and result['replan_digest']==rp['replan_state_digest'],'independent_compiler_roles')
        need(material==w['raw_materialized_steps'] and [q['template_digest'] for q in material]==sy['next_plan_step_template_digests'] and len(material)>0 and all(q['source_replan_candidate_id']==selected['candidate_id'] and not q['effectful'] and q['step_class'] in ('observe','verify') for q in material),'independent_materialization')
        need(set(sy['next_observation_point_digests'])<={q['expected_observation_digest'] for q in material} and set(sy['next_verification_criterion_digests'])<={q['verification_criterion_digest'] for q in material} and set(sy['next_stop_condition_digests'])<={x for q in material for x in q['stop_condition_digests']} and set(sy['next_rollback_point_digests'])<={q['rollback_point_digest'] for q in material} and sum(q['estimated_cost'] for q in material)<=selected['estimated_cost'] and max(q['estimated_risk'] for q in material)<=selected['estimated_risk'],'independent_resource_and_coverage')
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('independent_no_host')) as forbidden:
            ck.validate_adapter_sources(current_plan_state=previous,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec)
            a=ck.build_next_plan_activation_receipt(current_plan_state=previous,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec,mission_cycle_phase='plan',mission_cycle_cycle_index=m['cycle_index'],mission_cycle_state_digest=m['mission_cycle_state_digest'],mission_plan_phase_event_digest=event['mission_cycle_event_digest'],now_ms=340001)
            b=ck.build_legacy_compat_activation_receipt(source_wa_state=wa,replan_phase_receipt=rec,next_plan_activation_receipt=a,now_ms=340002)
            need(a==result['historical_activation'] and b==result['successor_wa_activation'] and a['source_wa_state_digest']==oldwa['wa_state_digest'] and b['wa_state_digest']==wa['wa_state_digest'] and a['next_plan_basis_digest']==b['next_plan_basis_digest']==rp['next_plan_basis_digest'],'independent_activations')
            g0=w['plan']['genesis'];g=trace['genesis']
            args=dict(plan_id=g0['plan_id']+'-dual-wa-r13',plan_budget=g0['plan_budget'],maximum_step_risk=g0['maximum_step_risk'],now_ms=g0['updated_at_ms'])
            expected=build_initial_plan_state(source_wa_state=wa,replan_activation_receipt=b,**args)
            need(expected==g==ck.build_next_cycle_initial_plan_state(source_wa_state=wa,legacy_compat_activation_receipt=b,replan_state=rp,next_plan_activation_receipt=a,**args) and ck.project_replan_route(rp['route'])==g['route']=='OBSERVATION_PLAN','independent_genesis')
            with tempfile.TemporaryDirectory(prefix='r13-independent-plan-') as tmp:
                store=PlanStore(Path(tmp));store.initialize(expected)
                need(len(trace['events'])==len(doc['ledger'])==7,'independent_commit_domain')
                for i,(ev,row) in enumerate(zip(trace['events'],doc['ledger'],strict=True),1):
                    need(row['event']==ev,'independent_event_identity')
                    v=store.apply(ev)
                    need(v['status']=='APPLIED' and store.ledger_commit_count()==i and store.ledger_path.read_bytes()==b''.join(raw(q) for q in doc['ledger'][:i]),'independent_commit:'+str(i))
                    commits+=1
                plan=store.recover(require_snapshot_match=True)
                gb=store.genesis_path.read_bytes();lb=store.ledger_path.read_bytes();sb=store.snapshot_path.read_bytes()
                need(plan==trace['snapshot'] and gb==raw(g) and sb==raw(plan) and lb==b''.join(raw(q) for q in doc['ledger']),'independent_native_bytes')
            forbidden.assert_not_called()
        need(not validate_plan_state(plan) and plan['current_phase']=='commit' and plan['route']=='OBSERVATION_PLAN' and plan['source_wa_state_digest']==wa['wa_state_digest'] and plan['replan_receipt_digest']==a['next_plan_activation_receipt_digest'] and plan['next_plan_basis_digest']==rp['next_plan_basis_digest'] and plan['steps']==w['plan']['snapshot']['steps'] and all(not q['effectful'] for q in plan['steps']) and raw([previous,oldwa,w,learn])==old,'independent_committed_scope')
        req=dict(candidate_blob='a5179e46cab616205121acb30b14a78bea63adf9',previous_compiler_blob='298b51bd691ed29abec083d418f5844804f2ea7b',parent_roots={k:h(q) for k,q in parent.items()},learned_request=dg(proposal),learned_delta=learn['learning_delta_digest'],original_diagnostic=h(parent['observation']))
        need(val['request']==obs['request']==req and val['result_sha256']==obs['candidate_result_sha256']==dg(result) and obs['validation_sha256']==dg(val) and val['genesis_sha256']==h(gb) and val['ledger_sha256']==h(lb) and val['snapshot_sha256']==h(sb) and val['native_plan_commits']==7 and val['source_roles_valid'] and val['route_compatible'] and obs['old_obstruction_retained'] and obs['classification']=='SCOPED_ROUTE_COMPATIBILITY_OBSERVED','independent_evidence_chain')
        need(not any(result[k] for k in ('canonical_compiler_receipt_issued','single_use_consumption_certified','plan_phase_activation_issued')) and not any(obs[k] for k in ('independent_runner_certified','canonical_compiler_repaired','native_new_mission_cycle_completed')) and not val['independent_runner_certified'] and all(not q['authority'] and not q['execution_permission'] for q in (result,val,obs)),'independent_nonpromotion')
        return dict(plan_digest=plan['plan_state_digest'],plan_basis=plan['plan_basis_digest'],replan_basis=plan['next_plan_basis_digest'],compiler_pin=h(product['compiler']),validation_pin=h(product['validation']),reobservation_pin=h(product['reobservation']),old_wa=oldwa['wa_state_digest'],new_wa=wa['wa_state_digest'],native_plan_commits=7,genesis_sha256=h(gb),ledger_sha256=h(lb),snapshot_sha256=h(sb))

    for mode in ('sequential','batch','seed','direct'):
        r0,r1,r2,r3=(d[mode] for d in domains)
        p11,p12,p13=(q['product_pin'] for q in (r1,r2,r3))
        a,ab,ad,_=unpack(s11,mode,p11);b,bb,bd,_=unpack(s12,mode,p12);z,zb,zd,n=unpack(s13,mode,p13)
        ids={r0['manifest_a'],r0['manifest_b']}
        need(len(ids)==2 and set(a['entries'])==set(b['entries'])==set(z['entries'])==ids and r2['parent_product']==p11 and r3['parent_product']==p12 and r3['ancestor_product']==p11,'independent_lineage_domain')
        need(z['schema']=='r21-r13-qualified-repair-v1' and len(zd)==6 and len(zb)==r3['record_bytes'] and len(raw(z['archive']))==r3['archive_bytes'] and sum(map(len,zd.values()))==z['source_bytes']==r3['source_bytes'] and (s13/(mode+'-recovered')/(p13+'.json')).read_bytes()==zb,'independent_storage')
        objects+=n;roots+=len(zd)
        for mp in sorted(ids):
            ae,be,ze=(q['entries'][mp] for q in (a,b,z))
            need(ae['binding']==be['binding']==ze['binding'] and be['parent_product']==p11 and be['parent_roots']==ae['roots'] and ze['parent_product']==p12 and ze['ancestor_product']==p11 and ze['parent_roots']==be['roots'] and set(ze['roots'])=={'validation','reobservation','compiler'},'independent_entry_lineage')
            parent={k:bd[mp+'/'+k] for k in be['roots']};product={k:zd[mp+'/'+k] for k in ze['roots']}
            report=inspect(parent,product);o=r3['observation']
            need(report['compiler_pin']==o['compiler_result_pin'] and report['validation_pin']==o['local_validation_pin'] and report['reobservation_pin']==o['actual_reobservation_pin'] and report['plan_digest']==o['new_plan_digest'] and report['plan_basis']==o['new_plan_basis'] and report['replan_basis']==o['replan_basis'] and report['old_wa']==o['historical_wa'] and report['new_wa']==o['successor_wa'],'independent_row_pins')
            audits.append(dict(mode=mode,manifest=mp,product_pin=p13,parent_product=p12,ancestor_product=p11,roots=ze['roots'],native=report))
        one,two=sorted(ids)
        need(z['entries'][one]['binding']!=z['entries'][two]['binding'] and all(zd[one+'/'+k]==zd[two+'/'+k] for k in z['entries'][one]['roots']),'independent_distinct_binding')
        fixed[mode]=(p13,zb)
    need(raw([previous,oldwa,verify])==source_bytes and len(audits)==8 and roots==24 and commits==56,'independent_audit_counts')
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:need(reason in str(ex),label+':'+str(ex));extra.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def extra_live(mode,a,b,x):
        p11=x['p11'];p12=x['p12'];pin=x['pin'];s11=x['s11'];s12=x['s12'];d=x['store'];expected=x['expected']
        old11=(s11/(p11+'.json')).read_bytes();old12=(s12/(p12+'.json')).read_bytes()
        need(fixed[mode]==(pin,(d/(pin+'.json')).read_bytes()),'live_fixed_bytes')
        for bridge in (a,b):
            with tempfile.TemporaryDirectory(prefix='r13-independent-denial-') as tmp:
                t=Path(tmp);bad11=t/'ancestor';bad12=t/'parent';bad=t/'product'
                for path in (bad11,bad12,bad):path.mkdir()
                def call(u=s11,v=s12,w=d,q=pin):return read_product(bridge,u,p11,v,p12,w,q,expected)
                label=mode+':'+bridge.pin+':'
                deny(lambda:call(u=bad11),'bridge_manifest_object',label+'missing_ancestor')
                (bad11/(p11+'.json')).write_bytes(old11+b' ')
                deny(lambda:call(u=bad11),'bridge_manifest_bytes',label+'corrupt_ancestor')
                deny(lambda:call(v=bad12),'bridge_manifest_object',label+'missing_parent')
                (bad12/(p12+'.json')).write_bytes(old12+b' ')
                deny(lambda:call(v=bad12),'bridge_manifest_bytes',label+'corrupt_parent')
                r=deepcopy(x['record']);r['entries'][bridge.pin]['parent_roots']['learn']='0'*64
                q=persist(bad,r)
                deny(lambda:call(w=bad,q=q),'r13_entry_binding',label+'wrong_parent_root')
                q=persist(bad,{**x['record'],'creation_sha256':'0'*64})
                deny(lambda:call(w=bad,q=q),'r13_creation_lineage',label+'wrong_creation_pin')
                need(call()==x['product'],'live_qualified_read_unchanged')
        need((s11/(p11+'.json')).read_bytes()==old11 and (s12/(p12+'.json')).read_bytes()==old12,'live_ancestor_immutable')

    # Replay real lifecycle, retry gate, actual R9 worker deaths and all four modes.
    # Separate semantic and native ledger audits above do not invoke this probe.
    src=c/'integration/probe_qualified_repair_v9_r21_r13.py';before=src.read_bytes()
    need(blob(before)=='4f49dd637b5dfe20f7454af1ac4bd0be58a4ea09','R13_probe_pin')
    anchor='            states[mode]=x'
    code=before.decode()
    need(code.count(anchor)==1,'independent_live_hook_anchor')
    scope=dict(__name__='r13_independent_live',__file__=str(src),extra_live=extra_live)
    exec(compile(code.replace(anchor,anchor+'\n            extra_live(mode,a,b,x)'),str(src),'exec'),scope)
    live=out/'live';scope['run'](repo,live)
    need(inventory(live)==inventory(s13) and src.read_bytes()==before and len(extra)==48,'live_exact_and_refusals')
    actual=json.loads((live/'result.json').read_bytes())
    need(actual['R9_oracle_exact'] and actual['actual_R9_worker_deaths']==4 and actual['cold_record_copies']==4 and actual['unmodified_retry_refusals']==actual['failed_validation_refusals']==4 and actual['lifecycle_decisions']==32 and len(actual['explicit_refusals'])==64,'live_scope')
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',
        sandbox_members=22,independent_decoded_roots=roots,independent_decoded_objects=objects,
        independent_binding_audits=len(audits),independent_plan_store_replays=len(audits),independent_plan_commits=commits,
        sandbox_product_bytes_exact=True,R9_oracle_exact=True,actual_R9_worker_deaths=4,cold_record_copies=4,
        lifecycle_decisions=32,qualified_reads=actual['qualified_reads'],lifecycle_refusals=actual['lifecycle_refusals'],
        unmodified_retry_refusals=4,failed_validation_refusals=4,original_refusals=actual['explicit_refusals'],
        additional_refusals=extra,rows=actual['rows'],audits=audits,independent_runner_certified=True,
        canonical_compiler_repaired=False,canonical_compiler_receipt_issued=False,single_use_consumption_certified=False,
        new_act_receipt_issued=False,new_verify_verdict_issued=False,native_new_mission_cycle_completed=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
