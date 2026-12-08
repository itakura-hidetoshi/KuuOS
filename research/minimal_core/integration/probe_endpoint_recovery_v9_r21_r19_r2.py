"""R21 R19 sandbox: fixed independent endpoint and append-only repair.
Exercise actual R18 stores, conflicting valid histories, and SIGKILL within
the new repair function. Preserve the old counterexample and new evidence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from tempfile import TemporaryDirectory
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
from dataclasses import replace
import json,os,signal,sys

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,raw,receipt,expand_archive,decode_image
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import (
        NonEffectCycleStore,initial,transition,make_event,verify_observations,learning_payload,pin,FLAGS)
    from bound_archive import Held
    specs=[
      ('R18','reassembly-v9-r18-learn-next-cycle-independent','0c05f3d562713f1ec0df6a431592dc7a495557ca','SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS',29,'47960422793'),
      ('R9','reassembly-v9-r21-derived-bridge-r9-independent','69b6ab6a8d50ad3d9c448065435a9a50af85ea0e','SCOPED_REASSEMBLY_V9_R21_R9_INDEPENDENT_PASS',52,'48039902850'),
      ('R10','reassembly-v9-r21-derived-cycle-r10-independent','e073b88a3641e4561a8b489ab72519ca22b7abff','SCOPED_REASSEMBLY_V9_R21_R10_INDEPENDENT_PASS',22,'48049933239'),
      ('R11','reassembly-v9-r21-historical-learning-r11-independent','6a54ba8fa7e43b67a1382569f9ff92af21d0c916','SCOPED_REASSEMBLY_V9_R21_R11_INDEPENDENT_PASS',22,'48053022699'),
      ('R12','reassembly-v9-r21-reobservation-feedback-r12-independent','d2d344a0217d2545ae6537ad9ddb3aa252c0e992','SCOPED_REASSEMBLY_V9_R21_R12_INDEPENDENT_PASS',38,'48056843869'),
      ('R13','reassembly-v9-r21-qualified-repair-r13-independent','cea68fd7acb9792339ecb574d6f736a4620fca44','SCOPED_REASSEMBLY_V9_R21_R13_INDEPENDENT_PASS',24,'48063582101'),
      ('R14','reassembly-v9-r21-generated-repair-r14-independent','dca84e6405ea8ca2a66a197cbf76cb4007900ebf','SCOPED_REASSEMBLY_V9_R21_R14_INDEPENDENT_PASS',26,'48071526704'),
      ('R15','reassembly-v9-r21-native-consumption-r15-independent','5eb7d169954041741b8566826c4e82cfa571dd95','SCOPED_REASSEMBLY_V9_R21_R15_INDEPENDENT_PASS',26,'48082468763'),
      ('R16','reassembly-v9-r21-readonly-learning-r16-independent','56d20c8106a5f11c060d02ce070fb18333f9dcc5','SCOPED_REASSEMBLY_V9_R21_R16_INDEPENDENT_PASS',26,'48155587163'),
      ('R17','reassembly-v9-r21-learned-strict-recovery-r17-independent','9dfff4dd17317c6e630402fc9fa9027cbad37117','SCOPED_REASSEMBLY_V9_R21_R17_INDEPENDENT_PASS',6,'48165365539'),
      ('S17','reassembly-v9-r21-learned-strict-recovery-r17','dc99ef4b1e815b40485a899dbacd87617f828a39','SCOPED_REASSEMBLY_V9_R21_R17_STRICT_RECOVERY_SANDBOX_PASS',6,'48164435821'),
      ('S18','reassembly-v9-r21-non-effect-cycle-r18','5338b32df0c9dcfa551af75c799faacac8916077','SCOPED_REASSEMBLY_V9_R21_R18_NON_EFFECT_CYCLE_SANDBOX_PASS',54,'48168029738'),
      ('I18','reassembly-v9-r21-non-effect-cycle-r18-independent','8a44731d5164e8fbf101ba59cf64e499d13a2f6e','SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',86,'48169184587')]
    dirs={};parents={}
    for name,d,b,status,n,run_id in specs:
        dirs[name]=e/d;r=receipt(e/d,b,status,n);need(r['run_id']==run_id,'r19_parent_run:'+name);parents[name]=r
    rc=parents['I18'];receipt_bytes=(dirs['I18']/'receipt.json').read_bytes()
    need(h(receipt_bytes)==r19.RECEIPT_SHA256 and rc['independent_binding_audits']==8 and
         rc['valid_prefix_rollback_counterexamples']==8 and rc['independent_research_events']==72 and
         rc['durable_latest_endpoint_enforced_by_candidate'] is False,'r19_independent_parent_scope')
    def identical(d,p,q):
        b=(d/p).read_bytes();need(b==(d/q).read_bytes(),'r19_fixed_normal_optimized');return b
    src=next(q for q in parents['R18']['source_cases'] if q['name']=='inconclusive')
    source,_=decode_image(json.loads(identical(dirs['R18'],'normal/source-inconclusive.json','optimized/source-inconclusive.json')),src['memory']['pins'])
    contract=json.loads(source['mission/contract.json']);mission=json.loads(source['mission/state.json'])
    # Re-evaluate the exact retained R1 failure and source root before execution.
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r19 as r1
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import blob
    failed=e/'reassembly-v9-r21-r19-sandbox-failure-48171420106-1'
    failed_log=(failed/'r21-r19-normal.log').read_bytes()
    need(blob(failed_log)=='8d8ae792b7348555ad592635865e6fac4cd435db' and
         b'ValueError: r19_source_pins' in failed_log and
         (failed/'tested-head.txt').read_text().strip()=='02d07cf7f39b89d6c723e4d0a076d3b0eadf7c64',
         'r19_R1_failure_pin')
    actual_contract=h(source['mission/contract.json']);actual_mission=h(source['mission/state.json'])
    need(actual_contract==src['memory']['pins']['mission/contract.json']==r1.CONTRACT_PIN==r19.CONTRACT_PIN and
         actual_mission==src['memory']['pins']['mission/state.json']==r19.MISSION_PIN and
         len(r1.MISSION_PIN)==62 and len(actual_mission)==64 and r1.MISSION_PIN!=actual_mission,
         'r19_R2_source_pin_repair')
    need(not (actual_contract==r1.CONTRACT_PIN and actual_mission==r1.MISSION_PIN),'r19_R1_failure_reproduced')
    need(actual_contract==r19.CONTRACT_PIN and actual_mission==r19.MISSION_PIN,'r19_source_pins')
    rows={q['mode']:q for q in parents['R16']['rows']}
    audits={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    bindings={(q['mode'],q['manifest']):q for q in rc['bindings']}
    need(set(bindings)==set(audits) and len(bindings)==8 and set(rows)=={'batch','direct','seed','sequential'},'r19_binding_domain')

    def read_member(mode,m,name):
        base=f'/{mode}/{m}/{name}'
        return identical(dirs['I18'],'r21-r18-independent-normal'+base,'r21-r18-independent-optimized'+base)
    def make_store(path,g,data,gb,lb):
        st=NonEffectCycleStore(path,g,data);st.initialize()
        if gb is None:st.g.unlink()
        else:st.g.write_bytes(gb)
        if lb is None:st.l.unlink()
        else:st.l.write_bytes(lb)
        return st
    def parts(st):
        return tuple(p.read_bytes() if p.exists() else None for p in (st.g,st.l))
    def observe(st,fn):
        before=parts(st)
        try:q=fn()
        except (ValueError,OSError) as ex:
            verdict=dict(accepted=False,reason=type(ex).__name__ if isinstance(ex,OSError) else str(ex),
                         state_sha256=None,event_count=None)
        else:verdict=dict(accepted=True,reason='',state_sha256=pin(q),event_count=q['event_count'])
        need(parts(st)==before,'r19_recovery_mutation')
        return dict(**verdict,genesis_sha256=h(before[0]) if before[0] is not None else None,
            ledger_sha256=h(before[1]) if before[1] is not None else None,raw_files_unchanged=True)
    def alternative(g,data,events):
        """Same event count, distinct admissible R18 observation content.
        Recompute downstream chain and payloads, not just a broken digest.
        """
        state=initial(g);result=[]
        for i,ev in enumerate(events):
            target=ev['to_phase'];cycle=state['cycle_index'];a=state['artifacts']
            if target=='observe':
                payload=deepcopy(ev['payload'])
                if i==0:payload['samples'][0]['reason']='alternative-but-admissible-accepted-observation'
            elif target=='verify':payload=verify_observations(g,cycle,a['observe']['samples'])
            elif target=='learn':payload=learning_payload(g,cycle,a['verify'],data)
            elif target=='replan':
                payload=dict(active_from_cycle=cycle+1,learning_event_pin=state['last_event'],
                    learning_pin=g['context']['learning_pin'] if cycle==2 else pin(a['learn']),
                    selected_candidate=g['selection']['candidate']['candidate_id'],route='OBSERVATION_PLAN',**FLAGS)
            else:payload=dict(replan_pin=pin(a['replan']),cycle_index=cycle+1,route='OBSERVATION_PLAN',**FLAGS)
            x=make_event(g,state,payload);state=transition(g,state,x,data);result.append(x)
        return b''.join(raw(x) for x in result),state
    def denied(fn,cls,why):
        try:fn()
        except cls as ex:need(why in str(ex),'r19_wrong_denial:'+str(ex))
        else:raise ValueError('r19_missing_denial:'+why)
        return why
    def kill_during_repair(st,ep,selection,stage):
        pid=os.fork()
        if pid==0:
            try:
                if stage=='partial_write':
                    actual=os.write
                    def interrupted(fd,buf):
                        actual(fd,buf[:17]);os.fsync(fd);os.kill(os.getpid(),signal.SIGKILL)
                    with patch.object(r19.os,'write',interrupted):r19.append_missing_suffix(st,ep,selection)
                else:
                    def interrupted(*args):os.kill(os.getpid(),signal.SIGKILL)
                    with patch.object(r19,'_complete',interrupted):r19.append_missing_suffix(st,ep,selection)
            except BaseException:os._exit(97)
            os._exit(98)
        _,status=os.waitpid(pid,0)
        need(os.WIFSIGNALED(status) and os.WTERMSIG(status)==signal.SIGKILL,'r19_worker_not_killed:'+stage)
        return 'SIGKILL'

    out.mkdir(parents=True,exist_ok=False);summaries=[];objects=roots=0
    with TemporaryDirectory(prefix='r19-sandbox-') as temp:
        root=Path(temp)
        for mode,row in sorted(rows.items()):
            parent_pin=row['product_pin'];tail='/live/'+mode+'/'+parent_pin+'.json'
            b=identical(dirs['R16'],'r21-r16-independent-normal'+tail,'r21-r16-independent-optimized'+tail)
            need(h(b)==parent_pin,'r19_R16_product_pin')
            record=json.loads(b);need(raw(record)==b and record['authority'] is False and record['execution_permission'] is False,'r19_R16_record')
            manifests=sorted(m for md,m in bindings if md==mode)
            need(len(manifests)==2 and set(record['entries'])==set(manifests),'r19_mode_binding')
            pins={m+'/'+k:v for m,en in record['entries'].items() for k,v in en['roots'].items()}
            docs,n=decode_image(expand_archive(record),pins);objects+=n;roots+=len(docs)
            need(n==21 and len(docs)==8,'r19_R16_decode')
            for m in manifests:
                a=audits[(mode,m)];fixed=bindings[(mode,m)];entry=record['entries'][m]
                need(entry['roots']==a['roots'] and a['product_pin']==parent_pin,'r19_R16_entry')
                data={k:docs[m+'/'+k] for k in entry['roots']}
                inputs=dict(data,contract=source['mission/contract.json'],mission=source['mission/state.json'])
                gb,lb,sb=(read_member(mode,m,k) for k in ('genesis.json','events.jsonl','state.json'))
                ep=r19.load_endpoint(receipt_bytes,mode,m,gb,lb,sb);g=json.loads(gb)
                need(g['source_roots']==entry['roots'] and g['context']['parent_product']==parent_pin and
                     h(lb)==fixed['ledger_sha256'] and h(sb)==fixed['state_sha256'],'r19_R18_R16_binding')
                events=[json.loads(x) for x in lb.splitlines()]
                need(len(events)==9 and b''.join(raw(q) for q in events)==lb,'r19_fixed_events')
                prefix=read_member(mode,m,'rollback-prefix.jsonl')
                counter=json.loads(read_member(mode,m,'prefix-counterexample.json'))
                need(counter==fixed['rollback_counterexample'] and h(prefix)==counter['prefix_sha256'] and
                     prefix==b''.join(raw(q) for q in events[:5]),'r19_saved_counterexample')
                alt,alt_state=alternative(g,inputs,events)
                need(alt!=lb and alt_state['event_count']==9 and raw(alt_state)!=sb,'r19_same_count_alternative')
                other=next(mm for mm in manifests if mm!=m)
                foreign=read_member(mode,other,'events.jsonl')
                torn=prefix+raw(events[5])[:17]
                cases=dict(complete=(gb,lb),prefix5=(gb,prefix),empty=(gb,b''),
                    prefix8=(gb,b''.join(raw(q) for q in events[:8])),torn=(gb,torn),
                    alternative=(gb,alt),noncanonical=(gb,lb+b' '),cross_binding=(gb,foreign),
                    trailing_event=(gb,lb+raw(events[0])),missing_ledger=(gb,None),
                    changed_genesis=(gb+b' ',lb),missing_genesis=(None,lb))
                work=root/mode/m
                candidates=r19.generate(ep);assessments=[]
                for cand in candidates:
                    name=cand['mode'];verdicts={}
                    for case,(gg,ll) in cases.items():
                        st=make_store(work/name/case,g,inputs,gg,ll)
                        verdicts[case]=observe(st,lambda:r19.recover_candidate(st,ep,name))
                    eligible=all(q['accepted']==(k=='complete') and
                        (not q['accepted'] or q['state_sha256']==h(sb)) for k,q in verdicts.items())
                    assessments.append(dict(candidate_id=cand['candidate_id'],mode=name,eligible=eligible,verdicts=verdicts,authority=False,execution_permission=False))
                need([x['eligible'] for x in assessments]==[False,False,True],'r19_unique_qualified')
                need({k for k,v in assessments[0]['verdicts'].items() if v['accepted']}=={'complete','prefix5','empty','prefix8','alternative'} and
                     {k for k,v in assessments[1]['verdicts'].items() if v['accepted']}=={'complete','alternative'},
                     'r19_control_counterexamples')
                selection=r19.qualify(ep,assessments)
                negatives=[
                    denied(lambda:r19.qualify(ep,[dict(q,eligible=False) for q in assessments]),Held,'HOLD:r14_no_unique_qualified_candidate'),
                    denied(lambda:r19.qualify(ep,[dict(q,eligible=True) for q in assessments]),Held,'HOLD:r14_no_unique_qualified_candidate'),
                    denied(lambda:r19.load_endpoint(receipt_bytes+b' ',mode,m,gb,lb,sb),r19.EndpointHold,'r19_external_receipt_pin'),
                    denied(lambda:r19.load_endpoint(receipt_bytes,mode,other,gb,lb,sb),r19.EndpointHold,'r19_external_member:genesis.json'),
                    denied(lambda:r19.load_endpoint(receipt_bytes,mode,m,gb,alt,sb),r19.EndpointHold,'r19_external_member:events.jsonl'),
                    denied(lambda:r19.load_endpoint(receipt_bytes,mode,m,gb,lb,sb+b' '),r19.EndpointHold,'r19_external_member:state.json')]
                strict={};repair={}
                allowed={'complete','prefix5','empty','prefix8','torn'}
                for case,(gg,ll) in cases.items():
                    st=make_store(work/'selected'/case,g,inputs,gg,ll)
                    strict[case]=observe(st,lambda:r19.recover_strict(st,ep,selection))
                    need(strict[case]==assessments[-1]['verdicts'][case],'r19_selected_gate')
                    before=parts(st)
                    try:repaired=r19.append_missing_suffix(st,ep,selection)
                    except (ValueError,OSError) as ex:
                        need(case not in allowed and parts(st)==before,'r19_repair_refusal')
                        repair[case]=dict(accepted=False,reason=type(ex).__name__ if isinstance(ex,OSError) else str(ex),raw_files_unchanged=True)
                    else:
                        need(case in allowed and parts(st)==(gb,lb) and lb.startswith(ll) and
                             repaired['appended_bytes']==len(lb)-len(ll) and repaired['before_sha256']==h(ll) and
                             raw(repaired['state'])==sb,'r19_append_exact')
                        again=r19.append_missing_suffix(st,ep,selection)
                        need(again['status']=='REPLAYED' and again['appended_bytes']==0 and parts(st)==(gb,lb),'r19_repair_replay')
                        repair[case]=dict(accepted=True,status=repaired['status'],before_sha256=h(ll),appended_bytes=repaired['appended_bytes'],
                            appended_sha256=repaired['appended_sha256'],after_sha256=h(lb),prefix_retained=True,replay_exact=True)
                # Real death during the actual repair function, not an invented receipt.
                partial=make_store(work/'worker_partial',g,inputs,gb,prefix)
                killed1=kill_during_repair(partial,ep,selection,'partial_write')
                partial_bytes=partial.l.read_bytes()
                need(partial_bytes==torn and not observe(partial,lambda:r19.recover_strict(partial,ep,selection))['accepted'],'r19_partial_crash_boundary')
                resumed=r19.append_missing_suffix(partial,ep,selection)
                need(resumed['status']=='APPENDED' and parts(partial)==(gb,lb) and resumed['appended_bytes']==len(lb)-len(torn),'r19_partial_crash_resume')
                full=make_store(work/'worker_full',g,inputs,gb,prefix)
                killed2=kill_during_repair(full,ep,selection,'after_fsync')
                need(parts(full)==(gb,lb) and observe(full,lambda:r19.recover_strict(full,ep,selection))['accepted'],'r19_post_fsync_boundary')
                replay=r19.append_missing_suffix(full,ep,selection)
                need(replay['status']=='REPLAYED' and replay['appended_bytes']==0,'r19_post_fsync_replay')
                concurrent=make_store(work/'concurrent',g,inputs,gb,prefix)
                with ThreadPoolExecutor(max_workers=2) as pool:
                    replies=list(pool.map(lambda _:r19.append_missing_suffix(concurrent,ep,selection),range(2)))
                need(sorted(q['status'] for q in replies)==['APPENDED','REPLAYED'] and
                     sum(q['appended_bytes'] for q in replies)==len(lb)-len(prefix) and parts(concurrent)==(gb,lb),'r19_concurrent_repair')
                observations=[
                    dict(case='legacy_prefix',**assessments[0]['verdicts']['prefix5']),
                    dict(case='strict_prefix',**strict['prefix5']),
                    dict(case='restored_endpoint',**observe(partial,lambda:r19.recover_strict(partial,ep,selection)))]
                belief,learning=r19.new_learning(ep,contract,mission,observations)
                need(learning['active_from_cycle']==4 and learning['active_now'] is False and learning['future_only'] is True and
                     learning['source_observations_pin']==pin(observations) and len(belief['events'])==3 and belief['replay_exact'] is True,'r19_future_learning')
                d=out/mode/m;d.mkdir(parents=True)
                for name,bts in (('alternative.jsonl',alt),('partial-crash-prefix.jsonl',partial_bytes),
                    ('context.json',raw(r19.context(ep))),('observations.json',raw(observations)),
                    ('belief.json',raw(belief)),('learning.json',raw(learning))):(d/name).write_bytes(bts)
                summaries.append(dict(mode=mode,manifest=m,context=r19.context(ep),assessments=assessments,selection=selection,
                    selected_gate_results=strict,repair_results=repair,explicit_refusals=negatives,
                    original_prefix_sha256=h(prefix),alternative_sha256=h(alt),crash_prefix_sha256=h(partial_bytes),
                    killed_workers=[killed1,killed2],partial_resume_exact=True,post_fsync_replay_exact=True,
                    concurrent_repair_exact=True,observation_pin=pin(observations),belief_pin=pin(belief),
                    learning_pin=pin(learning),native_epistemic_updates=3,old_counterexample_retained=True,**FLAGS))
    need(len(summaries)==8 and objects==84 and roots==32,'r19_total')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R19_ENDPOINT_SANDBOX_PASS',
        parent_files_rehashed=sum(q[4] for q in specs),binding_count=8,decoded_objects=objects,decoded_roots=roots,
        R1_failed_source_gate_reproduced=True,R1_failed_log_blob=blob(failed_log),
        R1_mission_pin=r1.MISSION_PIN,R2_mission_pin=r19.MISSION_PIN,
        actual_contract_sha256=actual_contract,actual_mission_sha256=actual_mission,
        candidate_recoveries=288,selected_gate_recoveries=96,append_attempts=96,append_accepts=40,append_refusals=56,
        same_count_counterexamples=8,actual_worker_deaths=16,partial_resumes=8,post_fsync_replays=8,
        concurrent_repairs=8,explicit_refusals=48,native_epistemic_updates=24,future_learning_candidates=8,
        active_from_cycle=4,future_only=True,active_now=False,global_latest_endpoint_proven=False,
        parent_regressions_reexecuted=False,canonical_mission_kernel_repaired=False,new_native_mission_event_issued=False,
        new_native_learn_receipt_issued=False,formal_descent=False,full_integration=False,source_retirement=False,
        bindings=summaries,**FLAGS)
    (out/'result.json').write_bytes(raw(result))
    print('R19 endpoint trials:',288,'append attempts:',96,'actual worker deaths:',16,'bindings:',8)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
