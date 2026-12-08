"""R15 independent reconstruction of scoped native compiler consumption.
Use the certified eager archive decoder and native kernels, not R15's prepare,
consume or activation wrappers for the separate reconstruction. Replay the
actual R15 entry afterwards with additional qualified-lineage negatives.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier
from unittest.mock import patch
import json,sys,tempfile

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo));sys.path.insert(0,str(c/'r52'));sys.path.insert(0,str(c/'r10'));sys.path.insert(0,str(c/'integration'))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,blob,seal,raw,inventory,receipt,expand_archive,decode_image
    from runtime import kuuos_plan_os_next_cycle_kernel_v0_3 as ck
    from runtime.kuuos_plan_os_state_v0_1 import build_initial_plan_state,validate_plan_state
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
    from runtime.kuuos_plan_os_types_v0_1 import plan_activation_receipt_digest
    from runtime.kuuos_plan_os_next_cycle_types_v0_3 import (
        NON_AUTHORITY_FLAGS,materialization_packet_digest,next_cycle_compiler_receipt_digest,
        adapter_store_state_digest,adapter_store_commit_digest,STORE_COMMIT_VERSION)
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (
        NextCycleAdapterStore,NextCycleAdapterStoreError,build_initial_adapter_store_state)
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r15 import read_product
    from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
    dg=lambda x:h(seal(x))
    roots_of=lambda x:{k:h(v) for k,v in x.items()}
    r9=e/'reassembly-v9-r21-derived-bridge-r9-independent'
    r12=e/'reassembly-v9-r21-reobservation-feedback-r12-independent'
    r13=e/'reassembly-v9-r21-qualified-repair-r13-independent'
    r14=e/'reassembly-v9-r21-generated-repair-r14-independent'
    r15=e/'reassembly-v9-r21-native-consumption-r15'
    r18=e/'reassembly-v9-r18-learn-next-cycle-independent'
    rr9=receipt(r9,'69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52)
    rr12=receipt(r12,'d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38)
    rr13=receipt(r13,'cea68fd7acb9792339ecb574d6f736a4620fca44','SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',24)
    rr14=receipt(r14,'dca84e6405ea8ca2a66a197cbf76cb4007900ebf','SCOPED_REASSEMBLY_V9_R21_R14_INDEPENDENT_PASS',26)
    rr15=receipt(r15,'b3ab067e31971826e209e0746db7dacee6cadc8b','SCOPED_REASSEMBLY_V9_R21_R15_NATIVE_CONSUMPTION_PASS',22)
    rr18=receipt(r18,'0c05f3d562713f1ec0df6a431592dc7a495557ca','SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29)
    need(rr15['run_id']=='48077703844' and rr15['tested_head']=='543a98724584977e2c03f56af169588b7c08613b' and rr15['R14_independent_saved_head']=='7086fa166f84ee83a3c2fae80791c8140f5d5ac4','R15_fixed_identity')
    need(rr14['run_id']=='48071526704' and rr14['independent_shadow_checks']==32 and rr14['independent_organization_cycles']==24 and len(rr14['additional_refusals'])==48 and rr14['sandbox_product_bytes_exact'],'R14_fixed_scope')
    need(rr13['run_id']=='48063582101' and rr13['independent_plan_commits']==56 and rr13['sandbox_product_bytes_exact'],'R13_fixed_scope')
    maps=[{q['mode']:q for q in r['rows']} for r in (rr9,rr12,rr13,rr14,rr15)]
    modes=('sequential','batch','seed','direct')
    need(all(set(m)==set(modes) for m in maps),'mode_domain')
    s12=r12/'r21-r12-independent-normal';s13=r13/'r21-r13-independent-normal/live'
    s14=r14/'r21-r14-independent-normal/live';s15=r15/'r21-r15-normal'
    for a,b in ((s12,r12/'r21-r12-independent-optimized'),(s13,r13/'r21-r13-independent-optimized/live'),
        (s14,r14/'r21-r14-independent-optimized/live'),(s15,r15/'r21-r15-optimized')):
        need(inventory(a)==inventory(b),'fixed_normal_optimized:'+a.name)
    src=next(q for q in rr18['source_cases'] if q['name']=='inconclusive')
    docs,_=decode_image(json.loads((r18/'normal/source-inconclusive.json').read_bytes()),src['memory']['pins'])
    previous=json.loads(docs['PlanOS/snapshot.json']);oldwa=json.loads(docs['DecisionOSWa/snapshot.json'])
    verify=json.loads(docs['VerifyOS/snapshot.json']);source_bytes=raw([previous,oldwa,verify])
    out.mkdir(parents=True,exist_ok=False)
    audits=[];adapter_audits=[];extra=[];fixed={};objects=0;roots=0;plan_commits=0;transports=0
    def unpack(store,mode,pin):
        b=(store/mode/(pin+'.json')).read_bytes();z=json.loads(b)
        need(h(b)==pin and raw(z)==b and not z['authority'] and not z['execution_permission'],'record_integrity')
        pins={mp+'/'+k:v for mp,en in z['entries'].items() for k,v in en['roots'].items()}
        data,n=decode_image(expand_archive(z),pins)
        need(z['distillation']['objects']==n and z['distillation']['root_count']==len(data),'archive_counts')
        return z,b,data,n
    def check(mode,parent,prior,search,product):
        nonlocal plan_commits,transports
        w=json.loads(parent['witness']);rp=w['replan']['snapshot'];wa=w['wa']['snapshot']
        m=w['mission_snapshot'];event=w['mission_commits'][-1]['event']
        ld=json.loads(parent['learn'])['snapshot'];f=json.loads(parent['feedback'])['projection']
        need(h(parent['witness'])=='ee3eb62cf8ceb6f02a5bd521d3c88281f146e517a3abf4b4ec50bca8f31efb87' and ld['source_verify_state_digest']==verify['verify_state_digest'] and ld['learning_delta']['after_candidate_digest']==dg(f['proposal']) and rp['source_learning_delta']==ld['learning_delta'],'independent_learning_binding')
        sc=json.loads(search['search']);sel=json.loads(search['selection'])
        chosen=[q for q in sc['candidates'] if q['candidate_id']==sel['selected_candidate']]
        eligible=[q['candidate_id'] for q in sc['assessments'] if q['eligible']]
        need(len(chosen)==1 and eligible==[sel['selected_candidate']] and chosen[0]['historical_wa']==oldwa['wa_state_digest'] and chosen[0]['successor_wa']==wa['wa_state_digest'] and sel['parent_roots']==sel['reobserved_roots']==roots_of(prior) and sel['search_pin']==dg(sc) and sel['organization_pin']==dg(json.loads(search['organization'])) and not sel['authority'] and not sel['execution_permission'],'independent_qualified_selection')
        doc=json.loads(prior['compiler']);z=doc['result'];trace=z['plan_trace'];plan=trace['snapshot']
        tr,rc,ad,act=(json.loads(product[k]) for k in ('transport','compiler_receipt','adapter_image','activation'))
        before=raw([previous,oldwa,w,z])
        need(previous['plan_state_digest']==z['previous_plan_digest']==w['receipt']['previous_plan_state_digest'] and oldwa['wa_state_digest']==z['old_wa_digest'] and wa['wa_state_digest']==z['new_wa_digest'] and rp['replan_state_digest']==z['replan_digest'] and m['current_phase']=='plan' and m['cycle_index']==rp['active_from_cycle']==2 and event['to_phase']=='plan' and event['artifact_digest']==rp['next_plan_basis_digest'],'independent_source_roles')
        a=ck.build_next_plan_activation_receipt(current_plan_state=previous,source_wa_state=oldwa,
            replan_state=rp,replan_phase_receipt=w['phase_receipt'],mission_cycle_phase='plan',
            mission_cycle_cycle_index=m['cycle_index'],mission_cycle_state_digest=m['mission_cycle_state_digest'],
            mission_plan_phase_event_digest=event['mission_cycle_event_digest'],now_ms=340001)
        b=ck.build_legacy_compat_activation_receipt(source_wa_state=wa,replan_phase_receipt=w['phase_receipt'],next_plan_activation_receipt=a,now_ms=340002)
        need(a==z['historical_activation'] and b==z['successor_wa_activation'],'independent_native_activations')
        selected=[q for q in w['constrained']['candidates'] if q['candidate_id']==rp['selected_candidate_id']]
        need(len(selected)==1 and selected[0]['candidate_digest']==rp['selected_candidate_digest'] and selected[0]['candidate_type']=='reobserve' and rp['selected_candidate_id'] in wa['review_option_ids'],'independent_replan_candidate')
        sid=rp['selected_candidate_id'];scopes=selected[0]['stakeholder_scope_digests']
        hist=ck.build_materialization_packet(current_plan_state=previous,replan_state=rp,next_plan_activation_receipt=a,steps=w['raw_materialized_steps'])
        need(z['materialization']==w['raw_materialized_steps'] and hist==tr['historical_packet'],'independent_historical_packet')
        # Build the transported steps from the independently retained plan,
        # then prove only the two provenance fields differ from the old packet.
        fields={'source_option_id','stakeholder_scope_digests'}
        committed=[{k:v for k,v in q.items() if k!='step_digest'} for q in plan['steps']]
        newsteps=[];changes=[]
        for i,(old,oldv,new) in enumerate(zip(hist['materialized_steps'],hist['v01_steps'],committed,strict=True)):
            need(old['source_replan_candidate_id']==sid and oldv['source_option_id']!=sid and new['source_option_id']==sid and new['stakeholder_scope_digests']==scopes and not new['effectful'] and new['step_class'] in ('observe','verify') and {k:v for k,v in oldv.items() if k not in fields}=={k:v for k,v in new.items() if k not in fields},'independent_step_transport')
            newsteps.append(dict(old,source_option_id=sid,stakeholder_scope_digests=scopes))
            changes.append(dict(index=i,template_digest=old['template_digest'],historical_option=old['source_option_id'],
                historical_scopes=old['stakeholder_scope_digests'],successor_option=sid,successor_scopes=scopes))
            transports+=1
        packet=dict(hist,materialized_steps=newsteps,v01_steps=committed)
        packet['materialization_packet_digest']=materialization_packet_digest(packet)
        need(len(changes)==2 and hist['v01_steps']!=committed and packet==tr['successor_packet'] and changes==tr['changes'] and sum(q['estimated_cost'] for q in committed)<=selected[0]['estimated_cost'] and max(q['estimated_risk'] for q in committed)<=selected[0]['estimated_risk'],'independent_successor_packet')
        inverse=dict(packet,materialized_steps=[dict(q,source_option_id=ch['historical_option'],stakeholder_scope_digests=ch['historical_scopes']) for q,ch in zip(newsteps,changes,strict=True)],v01_steps=[dict(q,source_option_id=ch['historical_option'],stakeholder_scope_digests=ch['historical_scopes']) for q,ch in zip(committed,changes,strict=True)])
        inverse['materialization_packet_digest']=materialization_packet_digest(inverse)
        expected_transport=dict(schema='r15-dual-wa-materialization-transport-v1',historical_packet=hist,
            successor_packet=packet,changes=changes,historical_wa=oldwa['wa_state_digest'],successor_wa=wa['wa_state_digest'],
            qualified_selection_pin=h(search['selection']),previous_plan_digest=previous['plan_state_digest'],
            inverse_exact=True,authority=False,execution_permission=False)
        need(inverse==hist and raw(expected_transport)==product['transport'],'independent_transport_bytes')
        g0=w['plan']['genesis'];g=build_initial_plan_state(plan_id=g0['plan_id']+'-dual-wa-r13',
            source_wa_state=wa,replan_activation_receipt=b,plan_budget=g0['plan_budget'],maximum_step_risk=g0['maximum_step_risk'],now_ms=g0['updated_at_ms'])
        need(g==trace['genesis'] and len(trace['events'])==len(doc['ledger'])==7,'independent_plan_genesis')
        with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('independent_no_host')) as forbidden:
            with tempfile.TemporaryDirectory(prefix='r15-independent-plan-') as tmp:
                store=PlanStore(Path(tmp));store.initialize(g)
                for i,(ev,row) in enumerate(zip(trace['events'],doc['ledger'],strict=True),1):
                    need(ev==row['event'] and store.apply(ev)['status']=='APPLIED' and store.ledger_commit_count()==i and store.ledger_path.read_bytes()==b''.join(raw(q) for q in doc['ledger'][:i]),'independent_native_plan_commit')
                    plan_commits+=1
                need(store.recover(require_snapshot_match=True)==plan and store.genesis_path.read_bytes()==raw(g) and store.snapshot_path.read_bytes()==raw(plan),'independent_native_plan_bytes')
            receipt0=ck.build_next_cycle_compiler_receipt(previous_plan_state=previous,replan_state=rp,next_plan_activation_receipt=a,materialization_packet=packet,compiled_plan_state=plan,now_ms=370000)
            forbidden.assert_not_called()
        need(raw(receipt0)==product['compiler_receipt'] and rc['next_cycle_compiler_receipt_digest']==next_cycle_compiler_receipt_digest(rc) and rc['non_authority']==NON_AUTHORITY_FLAGS and rc['plan_not_execution'] and rc['single_use_activation'] and not rc['host_license_granted'] and not rc['memory_overwrite'] and not validate_plan_state(plan) and plan['pending_plan_phase_activation'] and plan['route']=='OBSERVATION_PLAN','independent_native_compiler_receipt')
        # Independently construct the expected state and commit record, without
        # consulting the store's private transition functions.
        genesis=build_initial_adapter_store_state(adapter_id='r21-r15/'+mode,now_ms=300000)
        rcd=rc['next_cycle_compiler_receipt_digest'];rd=rc['replan_phase_receipt_digest'];basis=rc['next_plan_basis_digest']
        keys=('replan_phase_receipt_digest','next_plan_activation_receipt_digest','next_plan_basis_digest',
              'compiled_plan_state_digest','compiled_plan_basis_digest','next_cycle_compiler_receipt_digest')
        state=dict(genesis,committed_records=1,updated_at_ms=rc['issued_at_ms'],
            consumed_replan_receipt_digests=[rd],consumed_next_plan_basis_digests=[basis],
            compiler_receipt_digests=[rcd],records=[{k:rc[k] for k in keys}])
        state['adapter_store_state_digest']=adapter_store_state_digest(state)
        commit=dict(version=STORE_COMMIT_VERSION,commit_index=1,predecessor_commit_digest='',
            predecessor_state_digest=genesis['adapter_store_state_digest'],result_state_digest=state['adapter_store_state_digest'],
            compiler_receipt=rc,adapter_store_commit_digest='')
        commit['adapter_store_commit_digest']=adapter_store_commit_digest(commit)
        need(raw(dict(genesis=genesis,ledger=[commit],snapshot=state))==product['adapter_image'],'independent_adapter_transition')
        phase=dict(schema='r15-scoped-plan-phase-binding-v1',mission_state_digest=m['mission_cycle_state_digest'],
            mission_event_digest=event['mission_cycle_event_digest'],mission_cycle=m['cycle_index'],
            compiler_receipt_digest=rcd,adapter_state_digest=state['adapter_store_state_digest'],compiled_plan_digest=plan['plan_state_digest'],
            authority=False,execution_permission=False,new_mission_event=False)
        activation=build_plan_phase_activation_receipt(state=plan,mission_cycle_phase='plan',
            mission_cycle_state_digest=m['mission_cycle_state_digest'],plan_phase_receipt_digest=dg(phase),now_ms=370001)
        expected_activation=dict(binding=phase,receipt=activation,production_activation=False,new_mission_cycle_completed=False,authority=False,execution_permission=False)
        need(raw(expected_activation)==product['activation'] and activation['plan_activation_receipt_digest']==plan_activation_receipt_digest(activation) and activation['future_only'] and activation['plan_not_execution'] and not activation['host_license_granted'] and not any(activation['non_authority'].values()) and raw([previous,oldwa,w,z])==before,'independent_scoped_activation_bytes')
        return dict(compiler_receipt_pin=h(product['compiler_receipt']),compiler_receipt_digest=rcd,
            historical_packet_digest=hist['materialization_packet_digest'],successor_packet_digest=packet['materialization_packet_digest'],
            activation_pin=h(product['activation']),activation_digest=activation['plan_activation_receipt_digest'],
            adapter_image_pin=h(product['adapter_image']),adapter_state_digest=state['adapter_store_state_digest'],
            transported_steps=2,native_plan_commits=7)
    def deny(fn,reason,label):
        try:fn()
        except (ValueError,NextCycleAdapterStoreError) as ex:need(reason in str(ex),label+':'+str(ex));extra.append([label,reason])
        else:raise ValueError(label+':unexpected_success')
    def independent_adapter(mode,product):
        rc=json.loads(product['compiler_receipt']);ad=json.loads(product['adapter_image'])
        with tempfile.TemporaryDirectory(prefix='r15-independent-adapter-') as tmp:
            path=Path(tmp)/'adapter';store=NextCycleAdapterStore(path);store.initialize(ad['genesis'])
            start=Barrier(2)
            def issue(_):
                start.wait(timeout=30)
                result=NextCycleAdapterStore(path).commit(deepcopy(rc))
                need(result['state']==ad['snapshot'],'concurrent_return_state')
                return result['status']
            with ThreadPoolExecutor(max_workers=2) as pool:
                statuses=sorted(pool.map(issue,range(2)))
            need(statuses==['COMMITTED','REPLAYED'] and store.ledger_commit_count()==1 and store.recover()==ad['snapshot'],'independent_concurrent_single_use')
            gb=store.genesis_path.read_bytes();lb=store.ledger_path.read_bytes();sb=store.snapshot_path.read_bytes()
            need(gb==raw(ad['genesis']) and lb==b''.join(raw(q) for q in ad['ledger']) and sb==raw(ad['snapshot']),'independent_adapter_bytes')
            other=deepcopy(rc);other['compiled_plan_state_digest']='0'*64;other['next_cycle_compiler_receipt_digest']=next_cycle_compiler_receipt_digest(other)
            deny(lambda:store.commit(other),'adapter_replan_receipt_already_consumed',mode+':concurrent_store_duplicate_replan')
            other=deepcopy(rc);other['replan_phase_receipt_digest']='0'*64;other['next_cycle_compiler_receipt_digest']=next_cycle_compiler_receipt_digest(other)
            deny(lambda:store.commit(other),'adapter_next_plan_basis_already_consumed',mode+':concurrent_store_duplicate_basis')
            need(store.ledger_path.read_bytes()==lb and store.snapshot_path.read_bytes()==sb,'independent_denials_immutable')
            coldpath=Path(tmp)/'cold';coldpath.mkdir();cold=NextCycleAdapterStore(coldpath)
            cold.genesis_path.write_bytes(gb);cold.ledger_path.write_bytes(lb);cold.snapshot_path.write_bytes(sb)
            need(cold.recover()==ad['snapshot'] and cold.commit(rc)['status']=='REPLAYED' and cold.ledger_commit_count()==1 and cold.ledger_path.read_bytes()==lb,'independent_cold_replay')
            cold.snapshot_path.write_bytes(b'{"corrupt":true}\n')
            deny(lambda:cold.recover(),'adapter_snapshot_ledger_mismatch',mode+':independent_corrupt_snapshot')
            need(cold.repair_snapshot()==ad['snapshot'] and cold.snapshot_path.read_bytes()==sb,'independent_snapshot_repair')
            return dict(mode=mode,concurrent_statuses=statuses,native_commits=1,cold_replay=True,
                snapshot_repair=True,genesis_sha256=h(gb),ledger_sha256=h(lb),snapshot_sha256=h(sb))

    for mode in modes:
        r0,r2,r3,r4,r5=(x[mode] for x in maps);p12,p13,p14,p15=(q['product_pin'] for q in (r2,r3,r4,r5))
        a,_,ad,_=unpack(s12,mode,p12);b,_,bd,_=unpack(s13,mode,p13);v,_,vd,_=unpack(s14,mode,p14);z,zb,zd,n=unpack(s15,mode,p15)
        ids={r0['manifest_a'],r0['manifest_b']}
        need(len(ids)==2 and all(set(q['entries'])==ids for q in (a,b,v,z)) and r3['parent_product']==p12 and r4['parent_product']==p13 and r5['parent_product']==p14 and r5['ancestor_product']==p13,'independent_lineage_domain')
        need(z['schema']=='r21-r15-native-consumption-v1' and len(zd)==8 and len(zb)==r5['record_bytes'] and len(raw(z['archive']))==r5['archive_bytes'] and sum(map(len,zd.values()))==z['source_bytes']==r5['source_bytes'] and (s15/(mode+'-recovered')/(p15+'.json')).read_bytes()==zb,'independent_storage')
        objects+=n;roots+=len(zd)
        for mp in sorted(ids):
            ae,be,ve,ze=(q['entries'][mp] for q in (a,b,v,z))
            need(ae['binding']==be['binding']==ve['binding']==ze['binding'] and be['parent_product']==p12 and be['parent_roots']==ae['roots'] and ve['parent_product']==p13 and ve['parent_roots']==be['roots'] and ze['parent_product']==p14 and ze['ancestor_product']==p13 and ze['parent_roots']==ve['roots'] and set(ze['roots'])=={'transport','compiler_receipt','adapter_image','activation'},'independent_entry_lineage')
            parent={k:ad[mp+'/'+k] for k in ae['roots']};prior={k:bd[mp+'/'+k] for k in be['roots']}
            search={k:vd[mp+'/'+k] for k in ve['roots']};product={k:zd[mp+'/'+k] for k in ze['roots']}
            report=check(mode,parent,prior,search,product)
            need(all(report[k]==r5['summary'][k] for k in report if k!='native_plan_commits') and report['native_plan_commits']==7,'independent_summary')
            audits.append(dict(mode=mode,manifest=mp,product_pin=p15,parent_product=p14,ancestor_product=p13,roots=ze['roots'],report=report))
        one,two=sorted(ids)
        need(z['entries'][one]['binding']!=z['entries'][two]['binding'] and all(zd[one+'/'+k]==zd[two+'/'+k] for k in z['entries'][one]['roots']),'independent_distinct_binding')
        adapter_audits.append(independent_adapter(mode,product))
        fixed[mode]=(p15,zb)
    need(raw([previous,oldwa,verify])==source_bytes and (len(audits),roots,objects,plan_commits,transports,len(adapter_audits),len(extra))==(8,32,108,56,16,4,12),'independent_counts')
    (out/'prelive-audit.json').write_bytes(raw(dict(audits=audits,adapter_audits=adapter_audits,independent_refusals=extra)))
    def extra_live(mode,a,b,x):
        chain=x['chain'];pin=x['pin'];d=x['store'];p13=chain[5];p14=chain[8]
        old13=(chain[4]/(p13+'.json')).read_bytes();old14=(chain[7]/(p14+'.json')).read_bytes()
        need(fixed[mode]==(pin,(d/(pin+'.json')).read_bytes()),'live_fixed_product')
        for bridge in (a,b):
            with tempfile.TemporaryDirectory(prefix='r15-independent-negative-') as tmp:
                t=Path(tmp);bad13=t/'ancestor';bad14=t/'parent';bad=t/'product'
                for q in (bad13,bad14,bad):q.mkdir()
                def call(u=chain[4],v=chain[7],w=d,q=pin):
                    ch=list(chain);ch[4]=u;ch[7]=v
                    return read_product(bridge,tuple(ch),w,q,x['expected'])
                label=mode+':'+bridge.pin+':'
                deny(lambda:call(v=bad14),'bridge_manifest_object',label+'missing_parent')
                (bad14/(p14+'.json')).write_bytes(old14+b' ')
                deny(lambda:call(v=bad14),'bridge_manifest_bytes',label+'corrupt_parent')
                deny(lambda:call(u=bad13),'bridge_manifest_object',label+'missing_ancestor')
                (bad13/(p13+'.json')).write_bytes(old13+b' ')
                deny(lambda:call(u=bad13),'bridge_manifest_bytes',label+'corrupt_ancestor')
                altered=deepcopy(x['record']);altered['entries'][bridge.pin]['parent_roots']['selection']='0'*64
                q=persist(bad,altered);deny(lambda:call(w=bad,q=q),'r15_entry_binding',label+'wrong_parent_root')
                altered=deepcopy(x['record']);altered['entries'][bridge.pin]['roots']['compiler_receipt']='0'*64
                q=persist(bad,altered);deny(lambda:call(w=bad,q=q),'r15_entry_binding',label+'wrong_compiler_root')
                need(call()==x['data'],'qualified_read_after_denials')
        need((chain[4]/(p13+'.json')).read_bytes()==old13 and (chain[7]/(p14+'.json')).read_bytes()==old14,'live_parent_immutable')
    src=c/'integration/probe_native_consumption_v9_r21_r15.py';before=src.read_bytes()
    need(blob(before)=='4be6eb91baf7d0032496e9b0924437b734e032a0','R15_probe_pin')
    code=before.decode();anchor='\n        states[mode]=x\n'
    need(code.count(anchor)==1,'R15_exact_live_anchor')
    scope=dict(__name__='r15_independent_live',__file__=str(src),extra_live=extra_live)
    exec(compile(code.replace(anchor,'\n        states[mode]=x\n        extra_live(mode,a,b,x)\n'),str(src),'exec'),scope)
    live=out/'live';scope['run'](repo,live)
    need(inventory(live)==inventory(s15) and src.read_bytes()==before and len(extra)==60,'live_exact_and_denials')
    actual=json.loads((live/'result.json').read_bytes())
    need(actual['R14_regression_exact'] and actual['R13_regression_exact'] and actual['R9_oracle_exact'] and actual['native_adapter_commits']==4 and actual['cold_adapter_replays']==8 and actual['actual_R9_worker_deaths']==4 and len(actual['explicit_refusals'])==72,'live_scope')
    report=dict(status='SCOPED_REASSEMBLY_V9_R21_R15_INDEPENDENT_PASS',
        sandbox_members=22,R14_independent_members=26,independent_decoded_objects=objects,independent_decoded_roots=roots,
        independent_binding_audits=len(audits),independent_native_plan_commits=plan_commits,independent_step_transports=transports,
        independent_compiler_receipts=8,independent_scoped_activations=8,independent_concurrent_stores=len(adapter_audits),
        independent_concurrent_requests=8,independent_adapter_commits=4,independent_adapter_replays=4,
        independent_cold_replays=4,independent_snapshot_repairs=4,
        sandbox_product_bytes_exact=True,R14_regression_exact=True,R13_regression_exact=True,R9_oracle_exact=True,
        actual_R9_worker_deaths=4,cold_record_copies=4,binding_decisions=32,qualified_reads=12,lifecycle_refusals=20,
        original_refusals=actual['explicit_refusals'],additional_refusals=extra,rows=actual['rows'],audits=audits,adapter_audits=adapter_audits,
        scoped_native_compiler_receipt=True,scoped_native_single_use=True,scoped_native_activation=True,
        independent_runner_certified=True,canonical_compiler_repaired=False,production_activation=False,
        new_mission_cycle_completed=False,new_act_receipt_issued=False,new_verify_verdict_issued=False,
        external_supervisor_loss_recovered=False,execution_permission=False,production_authority=False,
        formal_descent=False,full_integration=False,source_retirement=False)
    (out/'result.json').write_bytes(raw(report));print(report['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
