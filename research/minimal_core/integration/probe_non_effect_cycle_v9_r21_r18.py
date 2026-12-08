"""R21 R18 sandbox, exact parent archive decode and non-effect ledger exercise.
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
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,raw,receipt,expand_archive,decode_image
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import (
        make_genesis,observation_payload,verify_observations,learning_payload,
        NonEffectCycleStore,make_event,pin,FLAGS)
    from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore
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
        dirs[name]=e/d;rr=receipt(e/d,p,status,n);need(rr['run_id']==rid,'r18_parent_run:'+name);parents[name]=rr
    r17=parents['R17']
    need(r17['tested_head']=='9ca89e7df8d2b048e7bf7f932db5ea5c8f82ddd5' and r17['independent_runner_certified'] is True and
        r17['independent_real_lock_contentions']==16 and r17['independent_selected_gate_invocations']==112 and
        r17['active_from_cycle']==3 and r17['active_now'] is False,'r18_R17_parent_scope')
    sb=e/'reassembly-v9-r21-learned-strict-recovery-r17'
    receipt(sb,'dc99ef4b1e815b40485a899dbacd87617f828a39','SCOPED_REASSEMBLY_V9_R21_R17_STRICT_RECOVERY_SANDBOX_PASS',6)
    def identical(path,normal,optimized):
        a=(path/normal).read_bytes();need(a==(path/optimized).read_bytes(),'r18_fixed_normal_optimized');return a
    independent=json.loads(identical(dirs['R17'],'r21-r17-independent-normal/result.json','r21-r17-independent-optimized/result.json'))
    sandbox=json.loads(identical(sb,'r21-r17-normal/result.json','r21-r17-optimized/result.json'))
    ins={(q['mode'],q['manifest']):q for q in independent['bindings']}
    sbs={(q['mode'],q['manifest']):q for q in sandbox['bindings']}
    aud={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    need(set(ins)==set(sbs)==set(aud) and len(aud)==8,'r18_binding_domain')
    src=next(q for q in parents['R18']['source_cases'] if q['name']=='inconclusive')
    old=identical(dirs['R18'],'normal/source-inconclusive.json','optimized/source-inconclusive.json')
    source,_=decode_image(json.loads(old),src['memory']['pins'])
    contract=json.loads(source['mission/contract.json']);mission=json.loads(source['mission/state.json'])
    rows={name:{q['mode']:q for q in parents[name]['rows']} for name in ('R12','R13','R15','R16')}
    modes=('batch','direct','seed','sequential')
    need(all(set(x)==set(modes) for x in rows.values()),'r18_mode_domain')

    def decode(name,mode):
        version=int(name[1:]);r=rows[name][mode];p=r['product_pin']
        prefix=f'r21-r{version}-independent-'
        tail=('/live' if name!='R12' else '')+'/'+mode+'/'+p+'.json'
        b=identical(dirs[name],prefix+'normal'+tail,prefix+'optimized'+tail)
        need(h(b)==p,'r18_archive_product_pin')
        obj=json.loads(b);need(raw(obj)==b and obj['authority'] is False and obj['execution_permission'] is False,'r18_archive_scope')
        pins={m+'/'+k:v for m,en in obj['entries'].items() for k,v in en['roots'].items()}
        docs,n=decode_image(expand_archive(obj),pins)
        return obj,docs,n
    def data_for(obj,docs,m):
        return {k:docs[m+'/'+k] for k in obj['entries'][m]['roots']}
    def actual_store(path,parts):
        path.mkdir(parents=True,exist_ok=False);st=NextCycleAdapterStore(path)
        for p,b in zip((st.genesis_path,st.ledger_path,st.snapshot_path),parts,strict=True):p.write_bytes(b)
        return st
    def denied(fn,reason):
        try:fn()
        except ValueError as ex:need(reason in str(ex),'r18_wrong_refusal:'+str(ex))
        else:raise ValueError('r18_missing_refusal:'+reason)
        return reason
    def reseal(ev):
        return dict(**{k:v for k,v in ev.items() if k!='event_pin'},event_pin=pin({k:v for k,v in ev.items() if k!='event_pin'}))
    out.mkdir(parents=True,exist_ok=False)
    output=[];decoded_objects=decoded_roots=0
    with TemporaryDirectory(prefix='r18-research-') as temp:
        root=Path(temp)
        for mode in modes:
            parsed={name:decode(name,mode) for name in ('R12','R13','R15','R16')}
            for obj,docs,n in parsed.values():
                decoded_objects+=n;decoded_roots+=len(docs)
            manifests=sorted(m for md,m in aud if md==mode)
            need(len(manifests)==2 and all(set(obj['entries'])==set(manifests) for obj,_,_ in parsed.values()),'r18_manifest_domain')
            for m in manifests:
                data={name:data_for(parsed[name][0],parsed[name][1],m) for name in parsed}
                r12,r13,r15,r16=(data[name] for name in ('R12','R13','R15','R16'))
                entry=parsed['R16'][0]['entries'][m]
                need(entry['parent_product']==rows['R15'][mode]['product_pin'] and
                     entry['parent_roots']=={k:h(b) for k,b in r15.items()} and
                     parsed['R13'][0]['entries'][m]['parent_product']==rows['R12'][mode]['product_pin'] and
                     entry['roots']==aud[(mode,m)]['roots'],'r18_parent_chain')
                g=make_genesis(r12,r13,r15,contract,mission,r16,aud[(mode,m)],ins[(mode,m)],sbs[(mode,m)])
                inputs=dict(r16,contract=source['mission/contract.json'],mission=source['mission/state.json'])
                work=root/mode/m;store=NonEffectCycleStore(work/'cycle',g,inputs);store.initialize()
                start=store.recover();need(start['cycle_index']==2 and start['active_learning_pin'] is None,'r18_learning_not_yet_active')
                obs=json.loads(r16['observation']);events=[];refusals=[]
                def step(payload):
                    state=store.recover();ev=make_event(g,state,payload);status,new=store.append(ev)
                    need(status=='COMMITTED','r18_commit');events.append(ev);return new
                for cycle in (2,3):
                    state=store.recover();need(state['cycle_index']==cycle and state['phase']=='plan','r18_phase_plan')
                    samples=[]
                    for name in ('clean','changed'):
                        parts=tuple(obs[name][k].encode() for k in ('genesis_bytes','ledger_bytes','snapshot_bytes'))
                        st=actual_store(work/f'{cycle}-{name}',parts)
                        samples.append(observation_payload(st,g,state,name))
                    if cycle==2:
                        ev=make_event(g,state,dict(samples=samples))
                        for bad,reason in ((dict(ev,to_phase='act'),'r18_event_binding'),
                                           (dict(ev,cycle_index=3),'r18_event_binding'),
                                           (dict(ev,genesis_pin='0'*64),'r18_event_binding')):
                            before=store.l.read_bytes()
                            refusals.append(denied(lambda:store.append(reseal(bad)),reason))
                            need(store.l.read_bytes()==before,'r18_refusal_immutable')
                        # Actual concurrent submission of one exact event.
                        with ThreadPoolExecutor(max_workers=2) as pool:
                            replies=list(pool.map(lambda _:store.append(ev),range(2)))
                        need(sorted(x[0] for x in replies)==['COMMITTED','REPLAYED'] and store.recover()['event_count']==1,'r18_concurrent_single_use')
                        events.append(ev)
                    else:step(dict(samples=samples))
                    verification=verify_observations(g,cycle,samples)
                    step(verification)
                    lp=learning_payload(g,cycle,verification,inputs)
                    state=step(lp)
                    step(dict(active_from_cycle=cycle+1,learning_event_pin=state['last_event'],
                              learning_pin=g['context']['learning_pin'] if cycle==2 else pin(lp),
                              selected_candidate=g['selection']['candidate']['candidate_id'],
                              route='OBSERVATION_PLAN',**FLAGS))
                    if cycle==2:
                        old_state=store.recover()
                        need(old_state['active_learning_pin'] is None,'r18_no_early_activation')
                        step(dict(replan_pin=pin(old_state['artifacts']['replan']),cycle_index=3,route='OBSERVATION_PLAN',**FLAGS))
                        need(store.recover()['active_learning_pin']==g['context']['learning_pin'],'r18_cycle3_active')
                final=store.recover()
                need(final['cycle_index']==3 and final['phase']=='replan' and final['event_count']==9 and
                     final['artifacts']['verify']['verdict']=='passed' and
                     final['artifacts']['learn']['active_from_cycle']==4 and
                     final['artifacts']['learn']['epistemic']['replay_exact'] is True,'r18_cycle_final')
                before=store.l.read_bytes()
                status,again=store.append(events[0])
                need(status=='REPLAYED' and again==final and store.l.read_bytes()==before,'r18_cold_replay')
                cold=NonEffectCycleStore(work/'cold',g,inputs);cold.initialize();cold.l.write_bytes(before)
                need(cold.recover()==final,'r18_cold_restore')
                # A correctly rehashed but altered verify verdict must fail replay.
                altered=deepcopy(events[1]);altered['payload']['verdict']='passed';altered=reseal(altered)
                bad=NonEffectCycleStore(work/'tampered',g,inputs);bad.initialize()
                bad.l.write_bytes(raw(events[0])+raw(altered))
                refusals.append(denied(bad.recover,'r18_verify_payload'))
                # Cycle four is not authorized by this scoped candidate.
                ev=make_event(g,final,dict(replan_pin=pin(final['artifacts']['replan']),cycle_index=4,route='OBSERVATION_PLAN',**FLAGS))
                refusals.append(denied(lambda:store.append(ev),'r18_successor_plan_scope'))
                need(store.l.read_bytes()==before,'r18_final_refusal_immutable')
                d=out/mode/m;d.mkdir(parents=True)
                (d/'genesis.json').write_bytes(raw(g));(d/'events.jsonl').write_bytes(before);(d/'state.json').write_bytes(raw(final))
                output.append(dict(mode=mode,manifest=m,genesis_pin=pin(g),ledger_sha256=h(before),
                    state_sha256=pin(final),events=len(events),native_obstruction=g['source_native_obstruction'],
                    cycle2_verdict=events[1]['payload']['verdict'],cycle3_verdict=final['artifacts']['verify']['verdict'],
                    learning_activated_only_in_research_cycle3=True,next_learning_cycle=4,
                    epistemic_updates=len(final['artifacts']['learn']['epistemic']['events']),
                    explicit_refusals=refusals,cold_restore_exact=True,concurrent_single_use=True,**FLAGS))
    need(len(output)==8 and all(q['events']==9 for q in output),'r18_total')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R18_NON_EFFECT_CYCLE_SANDBOX_PASS',
        parent_files_rehashed=sum(n for _,_,_,n,_ in specs)+6,
        bindings=output,binding_count=8,decoded_objects=decoded_objects,decoded_roots=decoded_roots,
        research_events=72,actual_recoveries=32,native_effect_boundary_refusals=8,
        new_native_epistemic_updates=16,explicit_refusals=40,concurrent_single_use=8,cold_recoveries=8,
        research_cycle3_verified=8,research_future_cycle4_activated=False,
        parent_regressions_reexecuted=False,canonical_mission_kernel_repaired=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,source_retirement=False,**FLAGS)
    (out/'result.json').write_bytes(raw(result))
    print('R18 non-effect research events:',72,'actual recoveries:',32,'bindings:',8)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
