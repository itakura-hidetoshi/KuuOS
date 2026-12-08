"""R14 independent reconstruction of finite role search and qualified adoption.
No candidate selection, assessment or organization wrapper from R14 is used
in the independent reconstruction. Live regression exercises the actual entry.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from unittest.mock import patch
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image
    from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
    from runtime.kuuos_plan_os_state_v0_1 import validate_plan_state,build_initial_plan_state
    from runtime.kuuos_self_organization_types_v0_78 import StructureState,ObservationContext,SelfOrganizationPolicy,NO_CHANGE
    from runtime.kuuos_self_organization_supervisor_v0_78 import run_bounded_self_organization
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r14 import read_product
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    dg=lambda x:h(seal(x))
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    r12=e/'reassembly-v9-r21-reobservation-feedback-r12-independent'
    r13=e/'reassembly-v9-r21-qualified-repair-r13-independent'
    r14=e/'reassembly-v9-r21-generated-repair-r14'
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    rr12=receipt(r12,'d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38)
    rr13=receipt(r13,'cea68fd7acb9792339ecb574d6f736a4620fca44','SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',24)
    rr14=receipt(r14,'7870dc0c690d846b076597f849cf3af7fdca7571','SCOPED_REASSEMBLY_V9_R21_R14_GENERATED_REPAIR_PASS',22)
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca','SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    need(rr14['run_id']=='48066140506' and rr14['tested_head']=='0526e011060215007315315a00be54a8a978e0b2' and rr14['R13_independent_saved_head']=='5302c19a8be86f5ceb26acf373acbe3ab214bbb1','R14_fixed_identity')
    need(rr13['run_id']=='48063582101' and rr13['independent_plan_commits']==56 and rr13['independent_decoded_objects']==152 and len(rr13['additional_refusals'])==48 and len(rr13['original_refusals'])==64,'R13_fixed_scope')
    need(blob(Path(ck.__file__).read_bytes())=='298b51bd691ed29abec083d418f5844804f2ea7b','compiler_pin')
    maps=[{x['mode']:x for x in q['rows']} for q in (rr9,rr12,rr13,rr14)]
    modes=('sequential','batch','seed','direct')
    need(all(set(m)==set(modes) for m in maps),'mode_domain')
    s12=r12/'r21-r12-independent-normal';s13=r13/'r21-r13-independent-normal/live';s14=r14/'r21-r14-normal'
    need(inventory(s14)==inventory(r14/'r21-r14-optimized') and inventory(s13)==inventory(r13/'r21-r13-independent-optimized/live'),'fixed_normal_optimized')
    src=next(q for q in rr18['source_cases'] if q['name']=='inconclusive')
    docs,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),src['memory']['pins'])
    previous=json.loads(docs['PlanOS/snapshot.json']);oldwa=json.loads(docs['DecisionOSWa/snapshot.json']);verify=json.loads(docs['VerifyOS/snapshot.json'])
    before_sources=raw([previous,oldwa,verify])
    out.mkdir(parents=True,exist_ok=False)
    fixed={};audits=[];extra=[];objects=0;roots=0
    adapter_checks=0;genesis_checks=0;shadow_checks=0;cycles_checked=0
    def unpack(store,mode,pin):
        b=(store/mode/(pin+'.json')).read_bytes();v=json.loads(b)
        need(h(b)==pin and raw(v)==b and not v['authority'] and not v['execution_permission'],'record_integrity')
        pins={mp+'/'+k:q for mp,entry in v['entries'].items() for k,q in entry['roots'].items()}
        content,n=decode_image(expand_archive(v),pins)
        need(v['distillation']['objects']==n and v['distillation']['root_count']==len(content),'archive_counts')
        return v,b,content,n
    def check(parent,prior,product):
        nonlocal adapter_checks,genesis_checks,shadow_checks,cycles_checked
        w=json.loads(parent['witness']);ld=json.loads(parent['learn'])['snapshot'];f=json.loads(parent['feedback'])['projection']
        p=f['proposal'];o=json.loads(parent['observation']);rp=w['replan']['snapshot'];rec=w['phase_receipt'];wa=w['wa']['snapshot']
        old=oldwa['wa_state_digest'];new=wa['wa_state_digest'];mission=w['mission_snapshot'];event=w['mission_commits'][-1]['event']
        need(h(parent['witness'])=='ee3eb62cf8ceb6f02a5bd521d3c88281f146e517a3abf4b4ec50bca8f31efb87' and old!=new and old==previous['source_wa_state_digest']==w['receipt']['previous_wa_state_digest'] and new==w['receipt']['new_wa_state_digest'] and previous['plan_state_digest']==w['receipt']['previous_plan_state_digest'],'fixed_role_source')
        need(p['avoid_unmodified_retry'] is True and p['observed_obstruction_persists'] is True and p['prerequisite']=='new_compatible_compiler_candidate_and_separate_validation' and p['observation_request']=='recheck_only_after_compiler_compatibility_change' and f['fresh_diagnostic']==o and f['fresh_diagnostic_sha256']==dg(o) and ld['learning_delta']['after_candidate_digest']==dg(p) and ld['learning_delta']['change_rationale_digest']==dg(f) and ld['source_verify_state_digest']==verify['verify_state_digest'] and w['replan']['genesis']['source_learning_delta']==ld['learning_delta'] and not p['active_now'] and not p['execution_permission'],'independent_learning_scope')
        request=dict(candidate_blob='a5179e46cab616205121acb30b14a78bea63adf9',previous_compiler_blob='298b51bd691ed29abec083d418f5844804f2ea7b',parent_roots={k:h(z) for k,z in parent.items()},learned_request=dg(p),learned_delta=ld['learning_delta_digest'],original_diagnostic=h(parent['observation']))
        prior_doc=json.loads(prior['compiler']);prior_result=prior_doc['result']
        prior_val=json.loads(prior['validation']);prior_obs=json.loads(prior['reobservation'])
        need(request==prior_val['request']==prior_obs['request'] and prior_val['result_sha256']==prior_obs['candidate_result_sha256']==dg(prior_result) and prior_obs['validation_sha256']==dg(prior_val) and prior_obs['old_obstruction_retained'],'independent_R13_connection')
        context=dict(request=request,historical_plan=previous['plan_state_digest'],wa_domain=sorted([old,new]),replan_digest=rp['replan_state_digest'],replan_basis=rp['next_plan_basis_digest'])
        candidates=[];assessments=[];state_map={old:oldwa,new:wa};selected=[]
        before=raw([previous,oldwa,w,ld])
        # Independently enumerate the complete ordered product of the two
        # retained source digests, then execute native read-only checks.
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r14_independent_no_host')) as forbidden:
            for i in sorted(state_map):
                for j in sorted(state_map):
                    payload=dict(context_digest=dg(context),historical_wa=i,successor_wa=j)
                    cid=dg(payload);candidates.append(dict(**payload,candidate_id=cid))
                    q=dict(candidate_id=cid,eligible=False,native_adapter_invoked=False,native_shadow_genesis_invoked=False,reason='',genesis_digest='',authority=False,execution_permission=False)
                    shadow_checks+=1
                    if i==j==old:
                        q['reason']='HOLD:unmodified_compiler_retry'
                    else:
                        q['native_adapter_invoked']=True;adapter_checks+=1
                        try:ck.validate_adapter_sources(current_plan_state=previous,source_wa_state=state_map[i],replan_state=rp,replan_phase_receipt=rec)
                        except ValueError as ex:
                            need(i==new and str(ex)=='current_plan_source_wa_state_digest_mismatch','independent_adapter_obstruction')
                            q['reason']='ADAPTER:'+str(ex)
                        else:
                            need((i,j)==(old,new),'independent_unique_native_roles')
                            a=ck.build_next_plan_activation_receipt(current_plan_state=previous,source_wa_state=oldwa,replan_state=rp,replan_phase_receipt=rec,mission_cycle_phase='plan',mission_cycle_cycle_index=mission['cycle_index'],mission_cycle_state_digest=mission['mission_cycle_state_digest'],mission_plan_phase_event_digest=event['mission_cycle_event_digest'],now_ms=340001)
                            b=ck.build_legacy_compat_activation_receipt(source_wa_state=wa,replan_phase_receipt=rec,next_plan_activation_receipt=a,now_ms=340002)
                            g0=w['plan']['genesis'];args=dict(plan_id=g0['plan_id']+'-dual-wa-r13',plan_budget=g0['plan_budget'],maximum_step_risk=g0['maximum_step_risk'],now_ms=g0['updated_at_ms'])
                            g=build_initial_plan_state(source_wa_state=wa,replan_activation_receipt=b,**args)
                            native=ck.build_next_cycle_initial_plan_state(source_wa_state=wa,legacy_compat_activation_receipt=b,replan_state=rp,next_plan_activation_receipt=a,**args)
                            genesis_checks+=1
                            need(g==native==prior_result['plan_trace']['genesis'] and a==prior_result['historical_activation'] and b==prior_result['successor_wa_activation'] and not validate_plan_state(g) and g['route']=='OBSERVATION_PLAN' and g['source_wa_state_digest']==new and g['next_plan_basis_digest']==rp['next_plan_basis_digest'],'independent_native_genesis')
                            q.update(eligible=True,native_shadow_genesis_invoked=True,reason='SHADOW_COMPATIBILITY_OBSERVED',genesis_digest=dg(g));selected.append(cid)
                    assessments.append(q)
            forbidden.assert_not_called()
        need(len(candidates)==4 and len({q['candidate_id'] for q in candidates})==4 and len(selected)==1 and raw([previous,oldwa,w,ld])==before,'independent_search_domain')
        search=dict(schema='r14-finite-role-search-v1',context=context,candidates=candidates,assessments=assessments,authority=False,execution_permission=False)
        need(raw(search)==product['search'],'independent_search_exact')
        # Construct the native organization input from the independently
        # calculated eligibility field, never from the saved final state.
        protected={'archive_retained':1.,'authority_granted':0.,'candidate_count':4.}
        start={**protected,**{'candidate/'+q['candidate_id']:1. for q in assessments}}
        target={**protected,**{'candidate/'+q['candidate_id']:float(q['candidate_id'] in selected) for q in assessments}}
        label='r21-r14/repair/'+dg(context)
        state=StructureState(0,tuple(sorted(start.items())),tuple(sorted(protected)))
        ctx=ObservationContext(label,tuple(sorted(target.items())),tuple((k,1.) for k in sorted(target)))
        final,cycles,sup=run_bounded_self_organization(label,state,ctx,(ctx,),ctx,SelfOrganizationPolicy(max_candidates=32,max_changed_coordinates=2,step_fractions=(1.,)),16)
        org=dict(context=ctx.to_dict(),source=state.to_dict(),final=final.to_dict(),cycles=[cy.to_dict() for cy in cycles],supervisor=sup.to_dict())
        need(raw(org)==product['organization'] and final.values==target and len(cycles)==3 and cycles[-1].status==NO_CHANGE and sup.stop_reason=='STOP_NO_CHANGE','independent_organization_exact')
        tip=dg(org['source'])
        for cy in org['cycles']:
            need(cy['receipt_digest']==dg({k:v for k,v in cy.items() if k!='receipt_digest'}) and cy['source_state_digest']==tip and not cy['authority_widening_performed'] and not cy['host_state_write_performed'] and not cy['external_approval_required'],'independent_cycle_chain')
            tip=cy['final_state_digest'];cycles_checked+=1
        su=org['supervisor']
        need(tip==dg(org['final']) and su['receipt_digest']==dg({k:v for k,v in su.items() if k!='receipt_digest'}) and su['initial_state_digest']==dg(org['source']) and su['final_state_digest']==tip and su['cycle_receipt_digests']==[q['receipt_digest'] for q in org['cycles']] and not su['unbounded_execution_allowed'] and not su['host_state_write_performed'] and not su['external_approval_required'],'independent_supervisor_chain')
        ps={k:h(z) for k,z in prior.items()}
        decision=dict(schema='r14-qualified-generated-selection-v1',search_pin=dg(search),organization_pin=dg(org),selected_candidate=selected[0],implementation_blob=request['candidate_blob'],parent_roots=ps,reobserved_roots=ps,old_obstruction_retained=True,canonical_compiler_repaired=False,canonical_compiler_receipt_issued=False,authority=False,execution_permission=False)
        need(raw(decision)==product['selection'],'independent_selection_exact')
        return dict(selected=selected[0],search_pin=h(product['search']),organization_pin=h(product['organization']),selection_pin=h(product['selection']),candidate_ids=[q['candidate_id'] for q in candidates],assessments=assessments,organization_cycles=len(cycles),reobserved_roots=ps)

    for mode in modes:
        r0,r2,r3,r4=(x[mode] for x in maps);p12,p13,p14=(q['product_pin'] for q in (r2,r3,r4))
        a,_,ad,_=unpack(s12,mode,p12);b,_,bd,_=unpack(s13,mode,p13);z,zb,zd,n=unpack(s14,mode,p14)
        ids={r0['manifest_a'],r0['manifest_b']}
        need(len(ids)==2 and set(a['entries'])==set(b['entries'])==set(z['entries'])==ids and r3['parent_product']==p12 and r4['parent_product']==p13 and r4['ancestor_product']==p12,'independent_lineage_domain')
        need(z['schema']=='r21-r14-generated-repair-v1' and len(zd)==6 and len(zb)==r4['record_bytes'] and len(raw(z['archive']))==r4['archive_bytes'] and sum(map(len,zd.values()))==z['source_bytes']==r4['source_bytes'] and (s14/(mode+'-recovered')/(p14+'.json')).read_bytes()==zb,'independent_storage')
        objects+=n;roots+=len(zd)
        for mp in sorted(ids):
            ae,be,ze=(q['entries'][mp] for q in (a,b,z))
            need(ae['binding']==be['binding']==ze['binding'] and be['parent_product']==p12 and be['parent_roots']==ae['roots'] and ze['parent_product']==p13 and ze['ancestor_product']==p12 and ze['parent_roots']==be['roots'] and set(ze['roots'])=={'search','organization','selection'},'independent_entry_lineage')
            parent={k:ad[mp+'/'+k] for k in ae['roots']};prior={k:bd[mp+'/'+k] for k in be['roots']};product={k:zd[mp+'/'+k] for k in ze['roots']}
            report=check(parent,prior,product)
            need(report=={k:v for k,v in r4['summary'].items() if k!='independent_objects'},'independent_summary')
            audits.append(dict(mode=mode,manifest=mp,product_pin=p14,parent_product=p13,ancestor_product=p12,roots=ze['roots'],report=report))
        one,two=sorted(ids)
        need(z['entries'][one]['binding']!=z['entries'][two]['binding'] and all(zd[one+'/'+k]==zd[two+'/'+k] for k in z['entries'][one]['roots']),'independent_distinct_binding')
        fixed[mode]=(p14,zb)
    need(raw([previous,oldwa,verify])==before_sources and (len(audits),roots,objects,shadow_checks,adapter_checks,genesis_checks,cycles_checked)==(8,24,60,32,24,8,24),'independent_counts')
    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:need(reason in str(ex),label+':'+str(ex));extra.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def extra_live(mode,a,b,x13,x):
        s11=x['s11'];s12=x['s12'];p11=x['p11'];p12=x['p12'];p13=x['p13'];pin=x['pin'];s13=x13['store'];d=x['store']
        old12=(s12/(p12+'.json')).read_bytes();old13=(s13/(p13+'.json')).read_bytes()
        need(fixed[mode]==(pin,(d/(pin+'.json')).read_bytes()),'live_fixed_product')
        for bridge in (a,b):
            with tempfile.TemporaryDirectory(prefix='r14-independent-negative-') as tmp:
                t=Path(tmp);bad12=t/'ancestor';bad13=t/'parent';bad=t/'product'
                for v in (bad12,bad13,bad):v.mkdir()
                def call(u=s12,v=s13,w=d,q=pin):
                    return read_product(bridge,s11,p11,u,p12,v,p13,x['expected13'],w,q,x['expected'])
                label=mode+':'+bridge.pin+':'
                deny(lambda:call(v=bad13),'bridge_manifest_object',label+'missing_parent')
                (bad13/(p13+'.json')).write_bytes(old13+b' ')
                deny(lambda:call(v=bad13),'bridge_manifest_bytes',label+'corrupt_parent')
                deny(lambda:call(u=bad12),'bridge_manifest_object',label+'missing_ancestor')
                (bad12/(p12+'.json')).write_bytes(old12+b' ')
                deny(lambda:call(u=bad12),'bridge_manifest_bytes',label+'corrupt_ancestor')
                altered=deepcopy(x['record']);altered['entries'][bridge.pin]['parent_roots']['compiler']='0'*64
                q=persist(bad,altered)
                deny(lambda:call(w=bad,q=q),'r14_entry_binding',label+'wrong_parent_root')
                altered=deepcopy(x['record']);altered['entries'][bridge.pin]['roots']['selection']='0'*64
                q=persist(bad,altered)
                deny(lambda:call(w=bad,q=q),'r14_entry_binding',label+'wrong_selection_root')
                need(call()==x['data'],'qualified_read_after_denials')
        need((s12/(p12+'.json')).read_bytes()==old12 and (s13/(p13+'.json')).read_bytes()==old13,'live_parent_immutable')
    # Separate reconstruction above is complete before invoking the actual
    # R14 regression with additional negative tests in its real live context.
    src=c/'integration/probe_generated_repair_v9_r21_r14.py';before=src.read_bytes()
    need(blob(before)=='ee1e42db4d8ff52378069afa36aded81b0cdfa31','R14_probe_pin')
    code=before.decode()
    old_anchor='        states[mode]=x'
    anchor='\n        states[mode]=x\n'
    need(code.count(old_anchor)==2 and code.count(anchor)==1,'live_hook_anchor_R1_reproduction')
    failure=e/'reassembly-v9-r21-r14-independent-failure-48071205939-1'
    fail_log=(failure/'r21-r14-independent-normal.log').read_bytes()
    need(blob(fail_log)=='b6432240af42df7f6173256a0f5d81db722c1266' and
         b'ValueError: live_hook_anchor' in fail_log and
         (failure/'tested-head.txt').read_text().strip()=='bcebbdb9006779556b639672ddfd117c07772724','R1_failure_binding')
    regression=dict(old_substring_matches=code.count(old_anchor),exact_line_matches=code.count(anchor),
        R1_failure_blob=blob(fail_log),R14_probe_blob=blob(before))
    (out/'prelive-audit.json').write_bytes(raw(dict(audits=audits,anchor_regression=regression,
        independent_decoded_roots=roots,independent_decoded_objects=objects,
        independent_shadow_checks=shadow_checks,independent_organization_cycles=cycles_checked)))
    scope=dict(__name__='r14_independent_live',__file__=str(src),extra_live=extra_live)
    exec(compile(code.replace(anchor,'\n        states[mode]=x\n        extra_live(mode,a,b,x13,x)\n'),str(src),'exec'),scope)
    live=out/'live';scope['run'](repo,live)
    need(inventory(live)==inventory(s14) and src.read_bytes()==before and len(extra)==48,'live_exact_and_denials')
    actual=json.loads((live/'result.json').read_bytes())
    need(actual['R13_regression_exact'] and actual['R9_oracle_exact'] and actual['actual_R9_worker_deaths']==4 and actual['binding_decisions']==32 and len(actual['explicit_refusals'])==64 and actual['qualified_candidate_reobservations']==8,'live_scope')
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R14_INDEPENDENT_PASS',
        sandbox_members=22,R13_independent_members=24,independent_decoded_objects=objects,independent_decoded_roots=roots,
        independent_binding_audits=len(audits),independent_shadow_checks=shadow_checks,independent_adapter_checks=adapter_checks,
        independent_shadow_genesis_checks=genesis_checks,independent_organization_cycles=cycles_checked,
        sandbox_product_bytes_exact=True,R13_regression_exact=True,R9_oracle_exact=True,
        actual_R9_worker_deaths=4,cold_record_copies=4,binding_decisions=32,qualified_reads=12,lifecycle_refusals=20,
        qualified_candidate_reobservations=8,original_refusals=actual['explicit_refusals'],additional_refusals=extra,
        rows=actual['rows'],audits=audits,anchor_regression=regression,independent_runner_certified=True,arbitrary_source_generation=False,
        canonical_compiler_repaired=False,canonical_compiler_receipt_issued=False,single_use_consumption_certified=False,
        new_act_receipt_issued=False,new_verify_verdict_issued=False,native_new_mission_cycle_completed=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
