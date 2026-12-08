"""Independent R21 R18 non-effect cycle reconciliation and prefix challenge.
No import of the R18 probe. Rebuild observations, native epistemic updates,
event bytes and the terminal research state by an independent finite oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from tempfile import TemporaryDirectory
from concurrent.futures import ThreadPoolExecutor
import json,sys

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,raw,seal,receipt,expand_archive,decode_image
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import make_genesis,NonEffectCycleStore,observation_payload
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r17 import recover_strict
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore,NextCycleAdapterStoreError
    from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import validate_mission_cycle_state,build_mission_cycle_event
    from runtime.kuuos_plan_os_state_v0_1 import validate_plan_state
    from runtime.kuuos_observation_belief_state_kernel_v0_21 import build_observation,apply_observation,validate_belief_state

    schema='r21-r18-non-effect-research-cycle-v1'
    flags=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,production_activation=False)
    pin=lambda x:h(raw(x))
    specs=[
      ('R18','reassembly-v9-r18-learn-next-cycle-independent','0c05f3d562713f1ec0df6a431592dc7a495557ca',29,'47960422793'),
      ('R9','reassembly-v9-r21-derived-bridge-r9-independent','69b6ab6a8d50ad3d9c448065435a9a50af85ea0e',52,'48039902850'),
      ('R10','reassembly-v9-r21-derived-cycle-r10-independent','e073b88a3641e4561a8b489ab72519ca22b7abff',22,'48049933239'),
      ('R11','reassembly-v9-r21-historical-learning-r11-independent','6a54ba8fa7e43b67a1382569f9ff92af21d0c916',22,'48053022699'),
      ('R12','reassembly-v9-r21-reobservation-feedback-r12-independent','d2d344a0217d2545ae6537ad9ddb3aa252c0e992',38,'48056843869'),
      ('R13','reassembly-v9-r21-qualified-repair-r13-independent','cea68fd7acb9792339ecb574d6f736a4620fca44',24,'48063582101'),
      ('R14','reassembly-v9-r21-generated-repair-r14-independent','dca84e6405ea8ca2a66a197cbf76cb4007900ebf',26,'48071526704'),
      ('R15','reassembly-v9-r21-native-consumption-r15-independent','5eb7d169954041741b8566826c4e82cfa571dd95',26,'48082468763'),
      ('R16','reassembly-v9-r21-readonly-learning-r16-independent','56d20c8106a5f11c060d02ce070fb18333f9dcc5',26,'48155587163'),
      ('R17','reassembly-v9-r21-learned-strict-recovery-r17-independent','9dfff4dd17317c6e630402fc9fa9027cbad37117',6,'48165365539')]
    parents={};dirs={}
    for name,d,p,n,rid in specs:
        status='SCOPED_REASSEMBLY_V9_'+('' if name=='R18' else 'R21_')+name+'_INDEPENDENT_PASS'
        dirs[name]=e/d;rr=receipt(e/d,p,status,n);need(rr['run_id']==rid,'independent_parent_run:'+name);parents[name]=rr
    r17=parents['R17'];need(r17['tested_head']=='9ca89e7df8d2b048e7bf7f932db5ea5c8f82ddd5' and
        r17['independent_runner_certified'] is True and r17['independent_real_lock_contentions']==16 and
        r17['independent_selected_gate_invocations']==112,'independent_R17_scope')
    sb17=e/'reassembly-v9-r21-learned-strict-recovery-r17'
    receipt(sb17,'dc99ef4b1e815b40485a899dbacd87617f828a39','SCOPED_REASSEMBLY_V9_R21_R17_STRICT_RECOVERY_SANDBOX_PASS',6)
    sb18=e/'reassembly-v9-r21-non-effect-cycle-r18'
    sr=receipt(sb18,'5338b32df0c9dcfa551af75c799faacac8916077','SCOPED_REASSEMBLY_V9_R21_R18_NON_EFFECT_CYCLE_SANDBOX_PASS',54)
    need(sr['tested_head']=='dd4aceb5ce1afae17dfda0cde6f187f59b193525' and sr['run_id']=='48168029738' and
         sr['R17_independent_saved_head']=='d1bfcae77ea27e43102e1344439dc2f82648bf30' and
         sr['research_events']==72 and sr['new_native_epistemic_updates']==16 and
         sr['research_future_cycle4_activated'] is False and sr['independent_runner_certified'] is False,
         'independent_R18_sandbox_scope')
    def equal_bytes(root,a,b):
        x=(root/a).read_bytes();need(x==(root/b).read_bytes(),'independent_normal_optimized:'+str(a));return x
    sandbox_bytes=equal_bytes(sb18,'r21-r18-normal/result.json','r21-r18-optimized/result.json')
    need(h(sandbox_bytes)=='29c5756c2d2abbc69c021caf958e4f0e7e77820ee8b0a7ea86a218bebbff6f0b','independent_sandbox_pin')
    s17=json.loads(equal_bytes(sb17,'r21-r17-normal/result.json','r21-r17-optimized/result.json'))
    i17=json.loads(equal_bytes(dirs['R17'],'r21-r17-independent-normal/result.json','r21-r17-independent-optimized/result.json'))
    sb={ (q['mode'],q['manifest']):q for q in json.loads(sandbox_bytes)['bindings']}
    srbindings={(q['mode'],q['manifest']):q for q in sr['bindings']}
    s17b={(q['mode'],q['manifest']):q for q in s17['bindings']}
    i17b={(q['mode'],q['manifest']):q for q in i17['bindings']}
    audits={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    need(set(sb)==set(srbindings)==set(s17b)==set(i17b)==set(audits) and len(sb)==8,'independent_bindings')
    src=next(q for q in parents['R18']['source_cases'] if q['name']=='inconclusive')
    source,_=decode_image(json.loads(equal_bytes(dirs['R18'],'normal/source-inconclusive.json','optimized/source-inconclusive.json')),src['memory']['pins'])
    contract=json.loads(source['mission/contract.json']);mission=json.loads(source['mission/state.json'])
    names=('R12','R13','R15','R16')
    rows={name:{q['mode']:q for q in parents[name]['rows']} for name in names}
    modes=('batch','direct','seed','sequential')
    need(all(set(x)==set(modes) for x in rows.values()),'independent_modes')
    def decode(name,mode):
        p=rows[name][mode]['product_pin'];stem='r21-r'+name[1:]+'-independent-'
        tail=('/live' if name!='R12' else '')+'/'+mode+'/'+p+'.json'
        b=equal_bytes(dirs[name],stem+'normal'+tail,stem+'optimized'+tail)
        obj=json.loads(b)
        need(h(b)==p and raw(obj)==b and obj['authority'] is False and obj['execution_permission'] is False,'independent_product')
        roots={m+'/'+k:v for m,en in obj['entries'].items() for k,v in en['roots'].items()}
        docs,n=decode_image(expand_archive(obj),roots)
        return obj,docs,n
    def get_docs(obj,docs,m):
        return {k:docs[m+'/'+k] for k in obj['entries'][m]['roots']}
    def fold_adapter(gb,lb):
        g=json.loads(gb);rows=[json.loads(x) for x in lb.splitlines()]
        digest=lambda x,k:h(seal({a:b for a,b in x.items() if a!=k}))
        need(raw(g)==gb and len(rows)==1 and raw(rows[0])==lb and g['committed_records']==0 and
             g['adapter_store_state_digest']==digest(g,'adapter_store_state_digest'),'independent_adapter_genesis')
        row=rows[0];r=row['compiler_receipt']
        need(row['commit_index']==1 and row['predecessor_commit_digest']=='' and
             row['predecessor_state_digest']==g['adapter_store_state_digest'] and
             row['adapter_store_commit_digest']==digest(row,'adapter_store_commit_digest') and
             r['next_cycle_compiler_receipt_digest']==digest(r,'next_cycle_compiler_receipt_digest'),'independent_adapter_ledger')
        q=deepcopy(g)
        q.update(committed_records=1,updated_at_ms=r['issued_at_ms'],
          consumed_replan_receipt_digests=[r['replan_phase_receipt_digest']],
          consumed_next_plan_basis_digests=[r['next_plan_basis_digest']],
          compiler_receipt_digests=[r['next_cycle_compiler_receipt_digest']])
        fields=('replan_phase_receipt_digest','next_plan_activation_receipt_digest','next_plan_basis_digest',
          'compiled_plan_state_digest','compiled_plan_basis_digest','next_cycle_compiler_receipt_digest')
        q['records']=[{k:r[k] for k in fields}]
        q['adapter_store_state_digest']=digest(q,'adapter_store_state_digest')
        need(q['adapter_store_state_digest']==row['result_state_digest'] and not any(q['non_authority'].values()),'independent_adapter_result')
        return raw(q)
    def expected_genesis(mode,m,data,entry):
        r12,r13,r15,r16=(data[name] for name in names)
        w=json.loads(r12['witness']);native=w['mission_snapshot']
        plan=json.loads(r13['compiler'])['result']['plan_trace']['snapshot']
        rc=json.loads(r15['compiler_receipt']);act=json.loads(r15['activation'])
        ob=json.loads(r16['observation']);ver=json.loads(r16['verification'])
        belief=json.loads(r16['belief']);learning=json.loads(r16['learning'])
        a=audits[(mode,m)];fixed=i17b[(mode,m)];s=s17b[(mode,m)]
        pins={k:h(b) for k,b in r16.items()}
        need(pins==entry['roots']==a['roots'] and a['product_pin']==rows['R16'][mode]['product_pin'] and
             a['parent_product']==rows['R15'][mode]['product_pin'] and entry['parent_product']==a['parent_product'] and
             entry['parent_roots']=={k:h(b) for k,b in r15.items()},'independent_lineage_roots')
        need(native['cycle_index']==2 and native['current_phase']=='plan' and not validate_mission_cycle_state(native,contract,mission) and
             not validate_plan_state(plan) and plan['route']=='OBSERVATION_PLAN' and plan['current_phase']=='commit' and
             {x['step_class'] for x in plan['steps']}=={'observe','verify'} and all(not x['effectful'] for x in plan['steps']) and
             plan['plan_state_digest']==rc['compiled_plan_state_digest']==ob['plan_digest']==act['receipt']['plan_state_digest'] and
             native['mission_cycle_state_digest']==ob['mission_cycle_digest'] and
             rc['next_cycle_compiler_receipt_digest']==ob['compiler_receipt_digest'],'independent_native_plan')
        need(ob['cycle_index']==2 and ob['act_constructor_obstruction']=='source_plan_not_effect_candidate' and
             ver['observation_pin']==pins['observation'] and learning['source_verification_pin']==pins['verification'] and
             learning['source_belief_pin']==pins['belief'] and learning['source_observation_pin']==pins['observation'] and
             learning['active_from_cycle']==3 and learning['future_only'] is True and learning['active_now'] is False and
             learning['authority'] is False and learning['execution_permission'] is False and
             belief['snapshot']['claims']['changed']['status']=='observed_negative','independent_learning_scope')
        clean=ob['clean'];bad=ob['changed']
        gb,lb,snap=(clean[k].encode() for k in ('genesis_bytes','ledger_bytes','snapshot_bytes'))
        expected=fold_adapter(gb,lb);changed=bad['snapshot_bytes'].encode()
        need(expected==snap and h(changed)==a['report']['changed_snapshot_pin'] and
             learning['counterevidence_sha256']==[h(changed)]==a['report']['counterevidence'] and
             changed!=snap,'independent_counterexample')
        ctx=dict(schema='r21-r17-learned-strict-recovery-v1',mode=mode,binding=m,
          parent_product=a['product_pin'],learning_pin=pins['learning'],counterevidence_sha256=h(changed),
          genesis_sha256=h(gb),ledger_sha256=h(lb),expected_state_sha256=h(snap),
          required_checks=['canonical_snapshot_bytes_equal_reconstructed_state','snapshot_digest_recomputed'],
          active_from_cycle=3,future_only=True,active_now=False,authority=False,execution_permission=False)
        sel=s['selection'];d=dict(context_pin=pin(ctx),mode='strict');candidate=dict(**d,candidate_id=pin(d))
        need(ctx==fixed['context']==s['context'] and sel['candidate']==candidate==fixed['selected_candidate'] and
             pin(sel['organization'])==fixed['organization_sha256'] and sel['research_only'] is True and
             all(sel[k] is False for k in ('active_now','authority','execution_permission')),'independent_repair_selection')
        try:
            build_mission_cycle_event(contract=contract,mission_state=mission,cycle_state=native,
              artifact_digest=plan['plan_state_digest'],actor_id='independent-r18',actor_role='observer',
              issued_at_ms=native['updated_at_ms']+1,metadata={})
        except ValueError as ex:
            obstruction=str(ex);need('act_licensed_effect_receipt_required' in obstruction and
               'act_lower_authority_receipt_digest_missing' in obstruction,'independent_effect_boundary')
        else:raise ValueError('independent_effect_boundary_absent')
        targets=[dict(step_id=x['step_id'],step_digest=x['step_digest'],
          expected_observation_digest=x['expected_observation_digest'],verification_criterion_digest=x['verification_criterion_digest']) for x in plan['steps']]
        need(targets==ob['observation_targets'],'independent_plan_targets')
        g=dict(schema=schema,mode=mode,binding=m,source_mission_state_digest=mission['mission_state_digest'],
          source_contract_digest=contract['mission_contract_digest'],source_native_cycle_digest=native['mission_cycle_state_digest'],
          source_native_cycle_index=2,source_plan_digest=plan['plan_state_digest'],
          source_compiler_digest=rc['next_cycle_compiler_receipt_digest'],source_native_obstruction=obstruction,
          source_roots=pins,context=ctx,selection=sel,observation_targets=targets,route='OBSERVATION_PLAN',**flags)
        need(g==make_genesis(r12,r13,r15,contract,mission,r16,a,fixed,s),'independent_genesis_constructor')
        return g,ob,belief,expected
    def materialize(path,parts):
        path.mkdir(parents=True,exist_ok=False);st=NextCycleAdapterStore(path)
        for p,b in zip((st.genesis_path,st.ledger_path,st.snapshot_path),parts,strict=True):p.write_bytes(b)
        return st
    def sample(path,g,ob,cycle,case,expected):
        parts=tuple(ob[case][k].encode() for k in ('genesis_bytes','ledger_bytes','snapshot_bytes'))
        st=materialize(path,parts)
        try:
            recovered=st.recover(require_snapshot_match=True) if cycle==2 else recover_strict(st,g['context'],g['selection'])
        except NextCycleAdapterStoreError as ex:accepted=False;reason=str(ex);got=None
        else:accepted=True;reason='';got=raw(recovered).decode()
        exact=parts[2]==expected
        need(accepted==(cycle==2 or exact) and (got==expected.decode() if accepted else got is None and reason=='r17_snapshot_digest'),
             'independent_real_recovery')
        need(tuple(p.read_bytes() for p in (st.genesis_path,st.ledger_path,st.snapshot_path))==parts,'independent_observation_immutable')
        return dict(case=case,mode='native' if cycle==2 else 'strict',genesis_bytes=parts[0].decode(),
             ledger_bytes=parts[1].decode(),snapshot_bytes=parts[2].decode(),accepted=accepted,reason=reason,
             recovered_bytes=got,**flags)
    def independently_verify(cycle,samples,expected):
        results=[]
        for x in samples:
            exact=x['snapshot_bytes'].encode()==expected
            returned=x['recovered_bytes']==expected.decode() if x['accepted'] else False
            results.append(dict(case=x['case'],snapshot_sha256=h(x['snapshot_bytes'].encode()),snapshot_exact=exact,
               gate_accepted=x['accepted'],recovered_state_correct=returned,verification_passed=x['accepted']==exact))
        return dict(cycle_index=cycle,observation_pin=pin(samples),results=results,
             verdict='passed' if all(x['verification_passed'] for x in results) else 'failed',
             counterevidence_retained=True,**flags)
    def native_learning(g,belief,v):
        original=deepcopy(belief['snapshot']);state=deepcopy(original);events=[]
        chart=state['chart_id']
        for i,q in enumerate(v['results'],1):
            p=build_observation(contract=contract,mission_state=mission,chart_id=chart,
                observation_id=chart+'/r18-strict/'+q['case'],claim_id='r18-strict-'+q['case'],
                proposition='Strict recovery accepts this isolated snapshot exactly when it matches the fixed ledger',
                relation='supports' if q['verification_passed'] else 'opposes',
                source_id=chart+'/r18-actual-recovery',source_kind='isolated_runtime',
                raw_artifact_digest=q['snapshot_sha256'],provenance_digests=[pin(v),g['context']['learning_pin']],
                observed_at_ms=400000+i,valid_until_ms=410000,confidence=1.0,inference_rule_digest=pin(v))
            res=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=p)
            need(res['status']=='APPLIED','independent_native_belief_update')
            state=res['result_state'];events.append(dict(observation=p,result=res))
        replay=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
        need(not validate_belief_state(state,contract,mission) and replay['status']=='REPLAYED' and
             replay['result_state']==state and state['revision']==original['revision']+2 and
             state['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
             not any(state['non_authority'].values()),'independent_belief_replay')
        return dict(source_belief_pin=pin(belief),events=events,snapshot=state,replay_exact=True,**flags)
    def independent_event(g,prev,cycle,from_phase,to_phase,payload):
        doc=dict(schema=schema,genesis_pin=pin(g),previous=prev,cycle_index=cycle,
                 from_phase=from_phase,to_phase=to_phase,payload=deepcopy(payload))
        return dict(**doc,event_pin=pin(doc))
    def rehash(ev):
        x={k:v for k,v in ev.items() if k!='event_pin'};return dict(**x,event_pin=pin(x))
    def denied(fn,reason):
        try:fn()
        except ValueError as ex:need(reason in str(ex),'independent_unexpected_refusal:'+str(ex))
        else:raise ValueError('independent_fail_open:'+reason)
        return reason
    out.mkdir(parents=True,exist_ok=False)
    summaries=[];objects=roots=total_events=total_recoveries=0
    with TemporaryDirectory(prefix='r18-independent-') as temp:
        root=Path(temp)
        for mode in modes:
            parsed={name:decode(name,mode) for name in names}
            for obj,docs,n in parsed.values():objects+=n;roots+=len(docs)
            manifests=sorted(m for md,m in audits if md==mode)
            need(len(manifests)==2 and all(set(obj['entries'])==set(manifests) for obj,_,_ in parsed.values()),'independent_manifest_domain')
            for m in manifests:
                key=(mode,m);work=root/mode/m
                data={name:get_docs(parsed[name][0],parsed[name][1],m) for name in names}
                g,ob,belief,expected=expected_genesis(mode,m,data,parsed['R16'][0]['entries'][m])
                inputs=dict(data['R16'],contract=source['mission/contract.json'],mission=source['mission/state.json'])
                sdir=mode+'/'+m+'/'
                saved={n:equal_bytes(sb18,'r21-r18-normal/'+sdir+n,'r21-r18-optimized/'+sdir+n)
                       for n in ('genesis.json','events.jsonl','state.json')}
                need(raw(g)==saved['genesis.json'] and h(saved['genesis.json'])==sb[key]['genesis_pin']==srbindings[key]['genesis_pin'],
                     'independent_genesis_bytes')
                st=NonEffectCycleStore(work/'cycle',g,inputs);st.initialize()
                events=[];prefixes=[]
                state=dict(genesis_pin=pin(g),cycle_index=2,phase='plan',event_count=0,
                           active_learning_pin=None,active_candidate=None,last_event=None,artifacts={},**flags)
                need(st.recover()==state,'independent_initial_state')
                prefixes.append(deepcopy(state))
                for cycle in (2,3):
                    samples=[sample(work/f'{cycle}-{case}',g,ob,cycle,case,expected) for case in ('clean','changed')]
                    total_recoveries+=2
                    v=independently_verify(cycle,samples,expected)
                    need(v['verdict']==('failed' if cycle==2 else 'passed'),'independent_verification_result')
                    lp=dict(cycle_index=cycle,source_verification_pin=pin(v),source_learning_pin=g['context']['learning_pin'],
                        condition='strict_recovery_required' if cycle==2 else 'retain_strict_gate_with_fixed_ledger_anchors',
                        active_from_cycle=cycle+1,future_only=True,active_now=False,past_records_changed=False,
                        counterevidence_retained=True,**flags)
                    if cycle==3:lp['epistemic']=native_learning(g,belief,v)
                    for target,payload in (('observe',dict(samples=samples)),('verify',v),('learn',lp),('replan',None)):
                        if target=='replan':
                            payload=dict(active_from_cycle=cycle+1,learning_event_pin=state['last_event'],
                                learning_pin=g['context']['learning_pin'] if cycle==2 else pin(lp),
                                selected_candidate=g['selection']['candidate']['candidate_id'],route='OBSERVATION_PLAN',**flags)
                        ev=independent_event(g,state['last_event'],cycle,state['phase'],target,payload)
                        state['phase']=target;state['last_event']=ev['event_pin'];state['event_count']+=1
                        state['artifacts'][target]=deepcopy(payload)
                        if not events:
                            with ThreadPoolExecutor(max_workers=2) as pool:
                                rr=list(pool.map(lambda _:st.append(ev),range(2)))
                            need(sorted(q[0] for q in rr)==['COMMITTED','REPLAYED'] and all(q[1]==state for q in rr),
                                 'independent_concurrent_single_use')
                        else:
                            status,result=st.append(ev);need(status=='COMMITTED' and result==state,'independent_append_state')
                        events.append(ev);prefixes.append(deepcopy(state))
                    if cycle==2:
                        need(state['active_learning_pin'] is None,'independent_no_early_learning')
                        pp=dict(replan_pin=pin(state['artifacts']['replan']),cycle_index=3,route='OBSERVATION_PLAN',**flags)
                        ev=independent_event(g,state['last_event'],2,'replan','plan',pp)
                        state.update(phase='plan',cycle_index=3,last_event=ev['event_pin'],event_count=5,
                             active_learning_pin=g['context']['learning_pin'],active_candidate=g['selection']['candidate']['candidate_id'],
                             artifacts={'plan':deepcopy(pp)})
                        status,result=st.append(ev);need(status=='COMMITTED' and result==state,'independent_successor')
                        events.append(ev);prefixes.append(deepcopy(state))
                ledger=b''.join(raw(x) for x in events)
                need(len(events)==9 and state['cycle_index']==3 and state['phase']=='replan' and state['event_count']==9 and
                     ledger==saved['events.jsonl']==st.l.read_bytes() and raw(state)==saved['state.json'] and st.recover()==state and
                     h(ledger)==sb[key]['ledger_sha256']==srbindings[key]['ledger_sha256'] and
                     pin(state)==sb[key]['state_sha256']==srbindings[key]['state_sha256'],'independent_sandbox_exact')
                total_events+=len(events)
                cold=NonEffectCycleStore(work/'cold',g,inputs);cold.initialize();cold.l.write_bytes(ledger)
                need(cold.recover()==state,'independent_cold_restore')
                for ev in events:
                    status,replayed=cold.append(ev)
                    need(status=='REPLAYED' and replayed==state and cold.l.read_bytes()==ledger,'independent_all_event_replay')
                # The candidate and independent oracle must agree on malformed
                # or resealed inputs, not merely on the successful path.
                refusal=[]
                def reject_append(label,prefix,bad,reason):
                    x=NonEffectCycleStore(work/label,g,inputs);x.initialize()
                    prefix_bytes=b''.join(raw(q) for q in events[:prefix]);x.l.write_bytes(prefix_bytes)
                    denial=denied(lambda:x.append(rehash(bad)),reason)
                    need(x.l.read_bytes()==prefix_bytes,'independent_refusal_immutable')
                    refusal.append(dict(case=label,reason=denial))
                reject_append('effect_phase',0,dict(events[0],to_phase='act'),'r18_event_binding')
                reject_append('early_cycle',0,dict(events[0],cycle_index=3),'r18_event_binding')
                other=next(mm for mm in manifests if mm!=m)
                reject_append('cross_binding',0,dict(events[0],genesis_pin=sb[(mode,other)]['genesis_pin']),'r18_event_binding')
                forged=deepcopy(events[1]);forged['payload']['verdict']='passed'
                reject_append('false_verdict',1,forged,'r18_verify_payload')
                forged=deepcopy(events[2]);forged['payload']['active_now']=True
                reject_append('early_learning',2,forged,'r18_learn_payload')
                forged=deepcopy(events[3]);forged['payload']['authority']=True
                reject_append('authority_widening',3,forged,'r18_replan_payload')
                reject_append('stale_predecessor',5,dict(events[5],previous=events[0]['event_pin']),'r18_event_binding')
                fourth=independent_event(g,state['last_event'],3,'replan','plan',
                    dict(replan_pin=pin(state['artifacts']['replan']),cycle_index=4,route='OBSERVATION_PLAN',**flags))
                reject_append('unlicensed_cycle4',9,fourth,'r18_successor_plan_scope')
                malformed=NonEffectCycleStore(work/'torn',g,inputs);malformed.initialize()
                torn=ledger+raw(events[0])[:17];malformed.l.write_bytes(torn)
                try:malformed.recover()
                except ValueError:pass
                else:raise ValueError('independent_torn_accepted')
                need(malformed.l.read_bytes()==torn,'independent_torn_immutable')
                refusal.append(dict(case='torn_record',reason='parse_refused'))
                # Real structural limit: an internally valid prefix is not
                # necessarily the currently certified history.
                rollback=NonEffectCycleStore(work/'rollback',g,inputs);rollback.initialize()
                prefix=b''.join(raw(q) for q in events[:5]);rollback.l.write_bytes(prefix)
                rolled=rollback.recover()
                need(rolled==prefixes[5] and rolled['event_count']==5 and h(prefix)!=h(ledger) and
                     rollback.l.read_bytes()==prefix,'independent_prefix_counterexample')
                d=out/mode/m;d.mkdir(parents=True)
                (d/'genesis.json').write_bytes(raw(g));(d/'events.jsonl').write_bytes(ledger);(d/'state.json').write_bytes(raw(state))
                (d/'rollback-prefix.jsonl').write_bytes(prefix)
                challenge=dict(native_recovery_returned=True,accepted_event_count=5,certified_event_count=9,
                    prefix_sha256=h(prefix),certified_ledger_sha256=h(ledger),fixed_endpoint_match=False,
                    scope='isolated_valid_prefix',authority=False,execution_permission=False)
                (d/'prefix-counterexample.json').write_bytes(raw(challenge))
                summaries.append(dict(mode=mode,manifest=m,genesis_pin=pin(g),ledger_sha256=h(ledger),state_sha256=pin(state),
                    events=9,cycle2_verdict=events[1]['payload']['verdict'],cycle3_verdict=events[6]['payload']['verdict'],
                    epistemic_updates=2,all_event_replays=9,explicit_refusals=refusal,
                    rollback_counterexample=challenge,concurrent_single_use=True,cold_restore_exact=True,**flags))
    need(len(summaries)==8 and total_events==72 and total_recoveries==32 and objects==1224 and roots==120,'independent_total_scope')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',
        parent_files_rehashed=sum(n for _,_,_,n,_ in specs)+6,sandbox_members_rehashed=54,
        sandbox_result_sha256=h(sandbox_bytes),independent_binding_audits=8,independent_decoded_objects=objects,
        independent_decoded_roots=roots,independent_research_events=total_events,independent_actual_recoveries=total_recoveries,
        independent_native_epistemic_updates=16,independent_native_effect_boundary_refusals=8,
        independent_concurrent_single_use=8,independent_cold_recoveries=8,independent_event_replays=72,
        independent_explicit_refusals=sum(len(q['explicit_refusals']) for q in summaries),
        valid_prefix_rollback_counterexamples=8,sandbox_genesis_ledger_state_bytes_exact=True,
        independent_runner_certified=True,research_cycle3_verified=8,research_future_cycle4_activated=False,
        parent_regressions_reexecuted=False,canonical_mission_kernel_repaired=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        durable_latest_endpoint_enforced_by_candidate=False,formal_descent=False,full_integration=False,source_retirement=False,
        bindings=summaries,**flags)
    (out/'result.json').write_bytes(raw(result))
    print('R18 independent events:',total_events,'recoveries:',total_recoveries,'valid-prefix counterexamples:',8)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
