"""R21 R12 independent replay of read-only compiler reobservation.
Reconstruct the native diagnostic from fixed R18/R11 sources, independently
decode all retained roots, replay native LearnStore and regenerate R12 products.
No new mission cycle, execution authority or compiler repair is certified.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
import json,sys,tempfile
from copy import deepcopy
from unittest.mock import patch

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import (
        need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import (
        build,read_product,feedback,organization,R11_WITNESS,OB,WA_OB)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import read_product as read_r11,inputs
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    from run_generation import build_loop,PASS
    from closed_loop_replay import audit_loop
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',
                'SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    r11=e/'reassembly-v9-r21-historical-learning-r11-independent'
    rr11=receipt(r11,'6a54ba8fa7e43b67a1382569f9ff92af21d0c916',
                 'SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',22)
    need(rr11['run_id']=='48053022699' and rr11['tested_head']=='8e2b6ce06ce0a1d586fe5d399aa05f5d31bacf49',
         'fixed_R11_identity')
    sd=r11/'r21-r11-independent-normal'
    need(inventory(sd)==inventory(r11/'r21-r11-independent-optimized'),'R11_exact')
    parents={r['mode']:r for r in rr11['rows']}
    need(set(parents)=={'sequential','batch','seed','direct'},'parent_modes')
    saved=e/'reassembly-v9-r21-reobservation-feedback-r12'
    rr12=receipt(saved,'07016ca0f6747060c213dbf4f3c67bf23d33a4b6',
        'SCOPED_REASSEMBLY_V9_R21_R12_REOBSERVATION_FEEDBACK_PASS',38)
    need(rr12['run_id']=='48054989305' and rr12['tested_head']=='39ce62e3c4668a02ba841aeb3997235ba4e3040d',
         'R12_fixed_identity')
    sd12=saved/'r21-r12-normal'
    need(inventory(sd12)==inventory(saved/'r21-r12-optimized'),'R12_saved_normal_optimized')
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca',
                'SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    source=next(q for q in rr18['source_cases'] if q['name']=='inconclusive')
    srcdocs,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),source['memory']['pins'])
    p0=json.loads(srcdocs['PlanOS/snapshot.json'])
    wa0=json.loads(srcdocs['DecisionOSWa/snapshot.json'])
    verify0=json.loads(srcdocs['VerifyOS/snapshot.json'])
    from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
    from runtime.kuuos_learn_os_kernel_v0_1 import build_initial_learn_state
    from runtime.kuuos_learn_os_store_v0_1 import LearnStore
    dg=lambda v:h(seal(v))
    out.mkdir(parents=True,exist_ok=False)
    states={};rows=[];neg=[];fixed={};audits=[]
    object_count=0;native_commits=0;diagnostic_checks=0;parent_roots=0
    fixedrows={x['mode']:x for x in rr12['rows']}
    r9rows={x['mode']:x for x in rr9['rows']}
    need(set(fixedrows)==set(parents)==set(r9rows),'independent_mode_domain')

    def independent_diagnostic(parent):
        nonlocal diagnostic_checks
        sem,learn,w=(json.loads(parent[k]) for k in ('semantic','learn','witness'))
        p=deepcopy(p0);oldwa=deepcopy(wa0);newwa=w['wa']['snapshot']
        rp=w['replan']['snapshot'];rec=w['phase_receipt'];m=w['mission_snapshot'];g=w['plan']['genesis']
        proposal=sem['projection']['proposal']
        need(proposal['observation_request']=='recheck_native_compiler_route_compatibility' and
             proposal['expected_check']==OB and h(parent['witness'])==R11_WITNESS and
             learn['snapshot']['learning_delta']['after_candidate_digest']==dg(proposal) and
             rec['source_learn_state_digest']==learn['snapshot']['learn_state_digest'] and
             learn['snapshot']['source_verify_state_digest']==verify0['verify_state_digest'] and
             rp['source_learning_delta']==learn['snapshot']['learning_delta'] and
             m['cycle_index']==rp['active_from_cycle']==2 and m['current_phase']=='plan' and
             not w['receipt']['execution_permission'],'independent_request_scope')
        old=raw([p,oldwa,newwa,rp,rec,m,g,w])
        kwargs=dict(current_plan_state=p,replan_state=rp,replan_phase_receipt=rec)
        observed=[]
        def actual(name,fn):
            nonlocal diagnostic_checks
            diagnostic_checks+=1
            try:v=fn()
            except ValueError as ex:observed.append(dict(check=name,outcome='REJECTED',reason=str(ex)))
            else:observed.append(dict(check=name,outcome='RETURNED',result_digest=dg(v)))
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('independent_no_host')) as forbidden:
            actual('old_wa_adapter',lambda:ck.validate_adapter_sources(source_wa_state=oldwa,**kwargs))
            actual('new_wa_adapter',lambda:ck.validate_adapter_sources(source_wa_state=newwa,**kwargs))
            act=ck.build_next_plan_activation_receipt(source_wa_state=oldwa,**kwargs,
                mission_cycle_phase='plan',mission_cycle_cycle_index=m['cycle_index'],
                mission_cycle_state_digest=m['mission_cycle_state_digest'],
                mission_plan_phase_event_digest=w['mission_commits'][-1]['event']['mission_cycle_event_digest'],now_ms=340001)
            legacy=ck.build_legacy_compat_activation_receipt(source_wa_state=oldwa,
                replan_phase_receipt=rec,next_plan_activation_receipt=act,now_ms=340002)
            actual('legacy_initial_plan',lambda:ck.build_next_cycle_initial_plan_state(
                source_wa_state=oldwa,legacy_compat_activation_receipt=legacy,replan_state=rp,
                next_plan_activation_receipt=act,plan_id=g['plan_id'],plan_budget=g['plan_budget'],
                maximum_step_risk=g['maximum_step_risk'],now_ms=g['updated_at_ms']))
            forbidden.assert_not_called()
        need(raw([p,oldwa,newwa,rp,rec,m,g,w])==old,'independent_compiler_input_immutable')
        need(observed==[dict(check='old_wa_adapter',outcome='RETURNED',result_digest=dg(None)),
            dict(check='new_wa_adapter',outcome='REJECTED',reason=WA_OB),
            dict(check='legacy_initial_plan',outcome='REJECTED',reason=OB)],'independent_actual_diagnostic')
        return dict(schema='r12-native-read-only-reobservation-v1',
            source_witness_sha256=h(parent['witness']),source_learn_sha256=h(parent['learn']),
            source_semantic_sha256=h(parent['semantic']),request_digest=dg(proposal),
            source_verify_digest=verify0['verify_state_digest'],source_plan_digest=p['plan_state_digest'],
            old_wa_digest=oldwa['wa_state_digest'],new_wa_digest=newwa['wa_state_digest'],
            source_replan_digest=rp['replan_state_digest'],
            compiler_activation_digest=act['next_plan_activation_receipt_digest'],
            observations=observed,classification='REPRODUCED_SCOPED_OBSTRUCTION',
            current_verify_verdict_unchanged=True,execution_permission=False,authority=False,
            native_mission_cycle_completed=False)

    def verify_feedback(parent,product,observation):
        nonlocal native_commits
        prior=json.loads(parent['learn'])['snapshot'];pw=json.loads(parent['witness'])
        old=json.loads(parent['semantic'])
        pp=deepcopy(old['projection'])
        pp.update(schema='r21-r12-reobservation-feedback-v1',prior_projection_sha256=dg(old['projection']),
                  fresh_diagnostic=observation,fresh_diagnostic_sha256=dg(observation))
        pp['proposal']=dict(kind='reobservation',target_scope='observation_policy',
            observation_request='recheck_only_after_compiler_compatibility_change',
            expected_check=OB,observed_obstruction_persists=True,
            prerequisite='new_compatible_compiler_candidate_and_separate_validation',
            avoid_unmodified_retry=True,retain_missing_evidence=True,retain_counterevidence=True,
            active_from_cycle=2,future_only=True,active_now=False,execution_permission=False)
        need(product['feedback']==raw(dict(old_document=old['old_document'],projection=pp)),
             'independent_feedback_bytes')
        ld=json.loads(product['learn']);l=ld['snapshot'];delta=l['learning_delta'];w=json.loads(product['witness'])
        with tempfile.TemporaryDirectory(prefix='r12-independent-learn-') as tmp:
            store=LearnStore(Path(tmp))
            g=build_initial_learn_state(learn_id=l['learn_id'],verify_state=verify0,now_ms=200000)
            need(g==ld['genesis'],'independent_learn_genesis')
            store.initialize(g)
            need([q['event']['target_phase'] for q in ld['ledger']]==
                 ['abstract','challenge','delta','middle_way_gate','commit'],'native_learn_phases')
            for i,q in enumerate(ld['ledger'],1):
                z=store.apply(q['event'])
                need(z['status']=='APPLIED' and z['state']['learn_state_digest']==q['result_learn_state_digest'] and
                     store.ledger_commit_count()==i,'native_commit:'+str(i))
                native_commits+=1
            need(store.genesis_path.read_bytes()==raw(g) and
                 store.ledger_path.read_bytes()==b''.join(raw(q) for q in ld['ledger']) and
                 store.snapshot_path.read_bytes()==raw(l) and store.recover()==l,'native_store_bytes')
        need(delta['after_candidate_digest']==dg(pp['proposal']) and delta['change_rationale_digest']==dg(pp) and
             delta['learning_delta_digest']!=prior['learning_delta_digest'] and
             delta['learning_kind']=='reobservation' and delta['target_scope']=='observation_policy' and
             delta['future_only'] and delta['activation_requires_replan'] and not any(delta[k] for k in
             ('active_now','memory_overwrite','scope_widening','invariant_removal','current_cycle_mutation','past_record_mutation')),
             'independent_native_delta')
        need(l['source_verify_state_digest']==prior['source_verify_state_digest']==verify0['verify_state_digest'] and
             l['source_counterevidence_digests']==prior['source_counterevidence_digests'] and
             set(old['projection']['historical_row_digests'])<=set(l['abstraction_packet']['unresolved_pattern_digests']) and
             l['route']=='LEARNING_REOBSERVATION_CANDIDATE' and l['learning_recorded'] and l['replan_required'] and
             l['current_cycle_unchanged'] and l['past_records_unchanged'],'independent_learning_boundary')
        rec=w['receipt'];rp=w['replan']['genesis']
        need(rp['source_learning_delta']==delta and rp['source_learn_state_digest']==l['learn_state_digest'] and
             rec['replan_basis_digest']!=pw['receipt']['replan_basis_digest'] and
             rec['old_native_obstructions']==pw['receipt']['old_native_obstructions'] and
             rec['route']=='OBSERVATION_PLAN' and rec['active_from_cycle']==2 and
             not any(rec[k] for k in ('authority_granted','execution_permission','debt_discharged',
             'canonical_compiler_receipt_issued','plan_phase_activation_issued','single_use_consumption_certified')) and
             all(not q['effectful'] for q in w['plan']['snapshot']['steps']),'independent_successor')
        return dict(learn_delta=delta['learning_delta_digest'],basis=rec['replan_basis_digest'],
                    diagnostic=h(product['observation']),learn_commits=5)

    for mode,row in fixedrows.items():
        pp=parents[mode]['product_pin'];pin=row['product_pin']
        pbytes=(sd/mode/(pp+'.json')).read_bytes();vbytes=(sd12/mode/(pin+'.json')).read_bytes()
        pv=json.loads(pbytes);v=json.loads(vbytes)
        need(h(pbytes)==pp and h(vbytes)==pin and raw(pv)==pbytes and raw(v)==vbytes and
             v['schema']=='r21-r12-reobservation-feedback-v1' and not v['authority'] and
             not v['execution_permission'] and row['parent_product']==pp,'fixed_products')
        need((sd12/(mode+'-recovered')/(pin+'.json')).read_bytes()==vbytes,'fixed_cold_copy')
        ids=[r9rows[mode]['manifest_a'],r9rows[mode]['manifest_b']]
        need(set(v['entries'])==set(pv['entries'])==set(ids),'independent_binding_domain')
        def unpack_record(rec):
            return decode_image(expand_archive(rec),{mp+'/'+n:p for mp,x in rec['entries'].items() for n,p in x['roots'].items()})
        pdocs,_=unpack_record(pv);docs,count=unpack_record(v);object_count+=count;parent_roots+=len(pdocs)
        need(len(pdocs)==6 and len(docs)==8 and v['source_bytes']==sum(map(len,docs.values()))==row['source_bytes'] and
             len(raw(v['archive']))==row['archive_bytes'] and len(vbytes)==row['record_bytes'] and
             v['distillation']['objects']==count and v['distillation']['root_count']==8,'storage')
        for i,mp in enumerate(ids):
            pe=pv['entries'][mp];ce=v['entries'][mp]
            need(ce['binding']==pe['binding'] and ce['parent_product']==pp and ce['parent_roots']==pe['roots'] and
                 set(ce['roots'])=={'observation','feedback','learn','witness'},'parent_lineage')
            parent={n:pdocs[mp+'/'+n] for n in pe['roots']}
            product={n:docs[mp+'/'+n] for n in ce['roots']}
            obs=independent_diagnostic(parent)
            need(product['observation']==raw(obs)==(sd12/mode/'observations'/(str(i)+'.json')).read_bytes(),
                 'independent_observation_bytes')
            report=verify_feedback(parent,product,obs)
            need(report['learn_delta']==row['learning']['new_delta'] and report['basis']==row['learning']['new_basis'] and
                 h(product['witness'])==row['witness_pin'],'fixed_feedback_receipt')
            audits.append(dict(mode=mode,manifest=mp,parent_product=pp,product_pin=pin,root_pins=ce['roots'],native=report))
        need(v['entries'][ids[0]]['binding']!=v['entries'][ids[1]]['binding'] and
             all(docs[ids[0]+'/'+k]==docs[ids[1]+'/'+k] for k in ('observation','feedback','learn','witness')),
             'same_bytes_distinct_binding')
        fixed[mode]=dict(pin=pin,bytes=vbytes,record=v,expected=row['witness_pin'],
                         product={k:docs[ids[0]+'/'+k] for k in ('observation','feedback','learn','witness')},row=row)

    def deny(fn,reason,label):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),label+':'+str(ex));neg.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def call(b,d,x):return read_product(b,x['parent_store'],x['parent_pin'],d,x['pin'],x['expected'])
    def hook(phase,mode,a,b,reference,oracle):
        if phase=='initial':
            d=out/mode;d.mkdir()
            pp=parents[mode]['product_pin'];parent_store=sd/mode
            old=(parent_store/(pp+'.json')).read_bytes()
            need(h(old)==pp,'fixed_parent_product')
            parent=read_r11(a,parent_store,pp,R11_WITNESS)
            need(parent==read_r11(b,parent_store,pp,R11_WITNESS),'R11_content')
            _,_,verify,l=inputs(a)
            need(raw(verify)==reference['source-inconclusive/VerifyOS/snapshot.json'] and
                 raw(l)==reference['source-inconclusive/LearnOS/snapshot.json'],'R18_source_bytes')
            with tempfile.TemporaryDirectory(prefix='r12-native-') as tmp:
                t=Path(tmp)
                loop,_=build_loop(t/'original','inconclusive','INCONCLUSIVE','INDETERMINATE',
                                  'reobservation','observation_policy')
                need(audit_loop(loop)['status']==PASS,'actual_baseline')
                pin,r=build((a,b),loop,parent_store,pp,d,t/'products')
            f0=fixed[mode]
            need(pin==f0['pin'] and raw(r)==f0['bytes'] and (d/(pin+'.json')).read_bytes()==f0['bytes'],
                 'independent_regeneration_exact')
            expected=f0['expected']
            x=dict(store=d,pin=pin,record=r,expected=expected,parent_store=parent_store,
                   parent_pin=pp,org=None,stages=[])
            p=call(a,d,x);need(call(b,d,x)==p==f0['product'],'same_content_distinct_binding')
            observation=json.loads(p['observation']);f=json.loads(p['feedback'])['projection']
            s=json.loads(p['learn'])['snapshot'];w=json.loads(p['witness'])
            prior=json.loads(parent['learn'])['snapshot'];pw=json.loads(parent['witness'])
            need(observation['observations']==[
                dict(check='old_wa_adapter',outcome='RETURNED',result_digest=h(seal(None))),
                dict(check='new_wa_adapter',outcome='REJECTED',reason=WA_OB),
                dict(check='legacy_initial_plan',outcome='REJECTED',reason=OB)] and
                observation['classification']=='REPRODUCED_SCOPED_OBSTRUCTION','actual_diagnostic')
            need(f['fresh_diagnostic']==observation and f['fresh_diagnostic_sha256']==h(seal(observation)) and
                 f['proposal']['avoid_unmodified_retry'] is True and
                 s['learning_delta']['after_candidate_digest']==h(seal(f['proposal'])) and
                 s['learning_delta']['change_rationale_digest']==h(seal(f)) and
                 s['learning_delta_digest']!=prior['learning_delta_digest'] and
                 w['replan']['genesis']['source_learning_delta']==s['learning_delta'] and
                 w['receipt']['replan_basis_digest']!=pw['receipt']['replan_basis_digest'] and
                 s['source_verify_state_digest']==prior['source_verify_state_digest'] and
                 not w['receipt']['execution_permission'] and
                 all(not q['effectful'] for q in w['plan']['snapshot']['steps']),'actual_feedback_delta')
            need((d/'observations/0.json').read_bytes()==p['observation']==(d/'observations/1.json').read_bytes(),
                 'raw_diagnostics_retained')
            deny(lambda:feedback(parent,{**observation,'classification':'HOLD:changed_diagnostic'},verify),
                 'HOLD:changed_diagnostic',mode+':changed_diagnostic')
            deny(lambda:feedback(parent,{**observation,'source_witness_sha256':'0'*64},verify),
                 'r12_feedback_binding',mode+':wrong_diagnostic_source')
            altered=deepcopy(observation);altered['observations'][0]['outcome']='REJECTED'
            deny(lambda:feedback(parent,altered,verify),'r12_feedback_binding',mode+':wrong_diagnostic_result')
            deny(lambda:read_product(a,parent_store,pp,d,pin,'0'*64),'r12_entry_binding',mode+':wrong_witness')
            deny(lambda:feedback(parent,{**observation,'request_digest':'0'*64},verify),
                 'r12_observation_request_binding',mode+':wrong_request')
            deny(lambda:feedback(parent,{**observation,'authority':True},verify),
                 'r12_feedback_binding',mode+':authority_promotion')
            with tempfile.TemporaryDirectory(prefix='r12-independent-parent-') as tmp:
                badparent=Path(tmp)
                deny(lambda:read_product(a,badparent,pp,d,pin,expected),'bridge_manifest_object',mode+':missing_parent')
                (badparent/(pp+'.json')).write_bytes(old+b' ')
                deny(lambda:read_product(a,badparent,pp,d,pin,expected),'bridge_manifest_bytes',mode+':corrupt_parent')
            with tempfile.TemporaryDirectory(prefix='r12-negative-') as tmp:
                bad=Path(tmp)
                deny(lambda:call(a,bad,x),'bridge_manifest_object',mode+':missing')
                (bad/(pin+'.json')).write_bytes(raw(r)+b' ')
                deny(lambda:call(a,bad,x),'bridge_manifest_bytes',mode+':corrupt')
                wrong={**r['entries'],a.pin:r['entries'][b.pin]}
                q=persist(bad,{**r,'entries':wrong})
                deny(lambda:read_product(a,parent_store,pp,bad,q,expected),'r12_entry_binding',mode+':swapped')
                wrong=deepcopy(r['entries']);wrong[a.pin]['parent_product']='0'*64
                q=persist(bad,{**r,'entries':wrong})
                deny(lambda:read_product(a,parent_store,pp,bad,q,expected),'r12_entry_binding',mode+':wrong_parent')
                wrong=deepcopy(r['entries']);wrong[a.pin]['parent_roots']['learn']='0'*64
                for label,reason,mut in [
                    ('wrong_parent_root','r12_entry_binding',dict(entries=wrong)),
                    ('wrong_creation','r12_creation_lineage',dict(creation_sha256='0'*64)),
                    ('wrong_archive','capsule_hash',dict(archive_sha256='0'*64))]:
                    q=persist(bad,{**r,**mut})
                    deny(lambda:read_product(a,parent_store,pp,bad,q,expected),reason,mode+':'+label)
            need((parent_store/(pp+'.json')).read_bytes()==old,'parent_immutable')
            x.update(product=p,learning=dict(old_delta=prior['learning_delta_digest'],new_delta=s['learning_delta_digest'],
                old_basis=pw['receipt']['replan_basis_digest'],new_basis=w['receipt']['replan_basis_digest'],
                diagnostic_sha256=h(p['observation']),diagnostic=observation,feedback_proposal=f['proposal'],
                current_verify_digest=s['source_verify_state_digest']))
            states[mode]=x
        x=states[mode];d=x['store'];pin=x['pin']
        if phase=='recovered':
            d=out/(mode+'-recovered');d.mkdir()
            need(persist(d,json.loads((x['store']/(pin+'.json')).read_bytes()))==pin,'cold_copy')
        decisions=[];eligible={}
        for bridge,o in zip((a,b),oracle,strict=True):
            view='view/cycle-combined'
            if view in o['allowed']:
                need(call(bridge,d,x)==x['product'],'R12_live_feedback_exact')
                decision='OBSERVED_R12_FEEDBACK';eligible[bridge.pin]=True
            else:
                decision=dict(o['denied'])[view]
                try:call(bridge,d,x)
                except ValueError as ex:need(str(ex)==decision,'R12_live_refusal_reason')
                else:raise ValueError('unexpected_read')
                eligible[bridge.pin]=False
            decisions.append([bridge.pin,decision])
        org,ev=organization(x['org'],eligible,'r21-r12/'+mode+'/'+phase)
        need(org.values==dict(archive_retained=1,authority_granted=0,root_count=8,
                **{'binding/'+k:int(v) for k,v in eligible.items()}),'R12_organization')
        f=fixed[mode]['row']['stages'][len(x['stages'])]
        need(f['phase']==phase and f['decisions']==decisions and
             raw(ev)==raw(f['organization']),'independent_organization_and_oracle')
        x['org']=org;x['stages'].append(dict(phase=phase,decisions=decisions,organization=ev))
        need((d/(pin+'.json')).read_bytes()==raw(x['record']),'R12_immutable')
        if phase=='recovered':
            r=x['record']
            rows.append(dict(mode=mode,product_pin=pin,parent_product=x['parent_pin'],witness_pin=x['expected'],
                 learning=x['learning'],source_bytes=r['source_bytes'],archive_bytes=len(raw(r['archive'])),
                 record_bytes=len(raw(r)),stages=x['stages'],cold_copy_exact=True))
        print('PASS independent R21 R12 '+mode+' '+phase,flush=True)
    def fenced(mode,label,a,b):
        x=states[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x),'live_policy_frozen',mode+':frozen:'+label+':'+bridge.pin)
    def dead(mode,a,b):
        x=states[mode]
        for bridge in (a,b):
            deny(lambda:call(bridge,x['store'],x),'inactive_generation',mode+':dead:'+bridge.pin)
    src=c/'integration/reconcile_derived_bridge_v9_r21_r9_independent.py';before=src.read_bytes()
    need(blob(before)=='e3af891938b5f6ca35809cba5e5a05dfd5327cc0','R9_oracle_pin')
    code=before.decode()
    for anchor,hook_code in [
        ("                deny(mode+':cross_manifest_ticket'","                r12_hook('initial',mode,ba,bb,ref,(a0,b0))"),
        ("                deny(mode+':a_stale'","                r12_hook('shrunk',mode,ba,bb,ref,(a1,b1))"),
        ("                deny(mode+':revoked_generation'","                r12_hook('revoked',mode,ba,bb,ref,(a2,b2))"),
        ("                need(a3==a2 and b3==b2","                r12_hook('recovered',mode,ba,bb,ref,(a3,b3))"),
        ("                fenced(label,port,w,same_a,oldkey)","                r12_fenced(mode,label,ba,bb)"),
        ("                deny(mode+':dead_a'","                r12_dead(mode,ba,bb)")]:
        need(code.count(anchor)==1,'oracle_hook_anchor');code=code.replace(anchor,hook_code+'\n'+anchor)
    scope=dict(__name__='r12_oracle',__file__=str(src),r12_hook=hook,r12_fenced=fenced,r12_dead=dead)
    exec(compile(code,str(src),'exec'),scope)
    with tempfile.TemporaryDirectory(prefix='r12-r9-') as tmp:
        d=Path(tmp)/'r9';scope['run'](repo,d)
        need(inventory(d)==inventory(r9/'r21-r9-independent-normal'),'R9_actual_exact')
    need(src.read_bytes()==before and len(rows)==4,'scope')
    decisions=[z for row in rows for s in row['stages'] for z in s['decisions']]
    reads=sum(z[1]=='OBSERVED_R12_FEEDBACK' for z in decisions)
    need((len(decisions),reads,len(neg),len(audits),native_commits,diagnostic_checks,object_count,parent_roots)==
         (32,12,84,8,40,24,880,24),'R12_independent_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',
        sandbox_members=38,R18_members=29,independent_decoded_roots=32,
        independent_decoded_objects=object_count,independent_parent_roots=parent_roots,
        independent_compiler_checks=diagnostic_checks,independent_native_learn_commits=native_commits,
        independent_native_learn_replays=len(audits),independent_checks=audits,
        sandbox_product_bytes_exact=True,raw_diagnostic_bytes_exact=True,
        R9_fixed_members=52,R11_independent_members=22,actual_read_only_diagnostics=8,
        actual_native_compiler_checks=24,native_learning_forks=8,native_successors=8,
        distinct_bound_products=8,retained_root_addresses=32,lifecycle_decisions=32,
        qualified_reads=12,lifecycle_refusals=20,explicit_refusals=neg,actual_R9_worker_deaths=4,
        cold_record_copies=4,rows=rows,R9_oracle_exact=True,
        finite_read_only_feedback_connected=True,compiler_repaired=False,new_act_receipt_issued=False,
        new_verify_verdict_issued=False,native_new_mission_cycle_completed=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
