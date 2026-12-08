"""R21 R19 R2 independent endpoint reconciliation and process-loss oracle.
No import or execution of the sandbox probe. Rebuild terminal/prefix state,
candidate acceptance, suffix bytes and native epistemic output separately.
The fixed R18 independent receipt is the external anchor in this experiment.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from tempfile import TemporaryDirectory
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
import json,os,select,signal,sys

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,raw,receipt,blob,expand_archive,decode_image
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as candidate
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import NonEffectCycleStore
    from runtime.kuuos_observation_belief_state_kernel_v0_21 import build_observation,apply_observation,validate_belief_state
    from bound_archive import Held

    flags=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,production_activation=False)
    pin=lambda x:h(raw(x))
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
    parents={};dirs={}
    for key,d,b,status,n,rid in specs:
        dirs[key]=e/d;p=receipt(e/d,b,status,n);need(p['run_id']==rid,'independent_parent_run:'+key);parents[key]=p
    sb=e/'reassembly-v9-r21-endpoint-recovery-r19-r2'
    sr=receipt(sb,'2a189ed99ca86f05ec1834a4d3da0ac715347442',
        'SCOPED_REASSEMBLY_V9_R21_R19_ENDPOINT_SANDBOX_PASS',102)
    need(sr['tested_head']=='c0aa59e75cd4decc0685a6b5064c6b352ca184f2' and sr['run_id']=='48175517182' and
         sr['R1_failed_source_gate_reproduced'] is True and sr['R18_independent_saved_head']=='580312c511142d68cbecc543adbfc786d86b6d8f' and
         sr['actual_worker_deaths']==16 and sr['candidate_recoveries']==288 and sr['append_attempts']==96 and
         sr['independent_runner_certified'] is False,'independent_R19_sandbox_scope')
    def identical(d,p,q):
        a=(d/p).read_bytes();need(a==(d/q).read_bytes(),'independent_normal_optimized:'+str(p));return a
    sbbytes=identical(sb,'r21-r19-normal/result.json','r21-r19-optimized/result.json')
    need(h(sbbytes)=='76efedac6553f97d68b78a2ccc6028d55682c544c238e62cde413933f824702e','independent_sandbox_result_pin')
    base=json.loads(sbbytes);sbrows={(q['mode'],q['manifest']):q for q in base['bindings']}
    need(sbrows=={(q['mode'],q['manifest']):q for q in sr['bindings']},'independent_sandbox_receipt_rows')
    src=next(q for q in parents['R18']['source_cases'] if q['name']=='inconclusive')
    source,_=decode_image(json.loads(identical(dirs['R18'],'normal/source-inconclusive.json','optimized/source-inconclusive.json')),src['memory']['pins'])
    contract=json.loads(source['mission/contract.json']);mission=json.loads(source['mission/state.json'])
    contract_pin=h(source['mission/contract.json']);mission_pin=h(source['mission/state.json'])
    failed=e/'reassembly-v9-r21-r19-sandbox-failure-48171420106-1'
    failed_log=(failed/'r21-r19-normal.log').read_bytes()
    old_src=(repo/'runtime/kuuos_minimal_core_reassembly_v9_r21_r19.py').read_bytes()
    new_src=(repo/'runtime/kuuos_minimal_core_reassembly_v9_r21_r19_r2.py').read_bytes()
    bad=sr['R1_mission_pin'];good=mission_pin
    need(blob(failed_log)=='8d8ae792b7348555ad592635865e6fac4cd435db' and b'ValueError: r19_source_pins' in failed_log and
         (failed/'tested-head.txt').read_text().strip()=='02d07cf7f39b89d6c723e4d0a076d3b0eadf7c64' and
         len(bad)==62 and len(good)==64 and bad!=good and
         contract_pin==src['memory']['pins']['mission/contract.json']==candidate.CONTRACT_PIN and
         good==src['memory']['pins']['mission/state.json']==candidate.MISSION_PIN==sr['R2_mission_pin'] and
         old_src.count(("MISSION_PIN='"+bad+"'").encode())==1 and
         old_src.replace(("MISSION_PIN='"+bad+"'").encode(),("MISSION_PIN='"+good+"'").encode())==new_src,
         'independent_R1_pin_failure_and_only_repair')
    failed_ind=e/'reassembly-v9-r21-r19-r2-independent-failure-48177984672-1'
    failed_ind_log=(failed_ind/'r21-r19-r2-independent-normal.log').read_bytes()
    need(blob(failed_ind_log)=='c96a4ffa7ba0eb90b1fcc302b3efb7476844b32a' and
         b'ValueError: independent_selected_gate' in failed_ind_log and
         (failed_ind/'tested-head.txt').read_text().strip()=='84fb9e30ef74176ee6d8b01ea7c6748d15c96f5d',
         'independent_R1_representation_failure_pin')
    rc=parents['I18'];rbytes=(dirs['I18']/'receipt.json').read_bytes()
    need(h(rbytes)=='e3a0e33a7b5d410c6d705add7e05512cf750dbb56c4ca604a097cf16bc94fcb3' and
         rc['independent_runner_certified'] is True and rc['valid_prefix_rollback_counterexamples']==8 and
         rc['durable_latest_endpoint_enforced_by_candidate'] is False,'independent_external_root')
    anchors={(q['mode'],q['manifest']):q for q in rc['bindings']}
    audit={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    rows={q['mode']:q for q in parents['R16']['rows']}
    need(set(anchors)==set(audit)==set(sbrows) and len(anchors)==8,'independent_binding_domain')
    def parent_member(mode,m,name):
        p=f'/{mode}/{m}/{name}'
        return identical(dirs['I18'],'r21-r18-independent-normal'+p,'r21-r18-independent-optimized'+p)
    def sandbox_member(mode,m,name):
        p=f'/{mode}/{m}/{name}'
        return identical(sb,'r21-r19-normal'+p,'r21-r19-optimized'+p)
    def fold_oracle(g,ledger):
        """Separate finite state reconstruction of the retained R18 history.
        Native store performs the additional historical payload validation.
        """
        st=dict(genesis_pin=pin(g),cycle_index=2,phase='plan',event_count=0,
                active_learning_pin=None,active_candidate=None,last_event=None,artifacts={},**flags)
        for line in ledger.splitlines(keepends=True):
            ev=json.loads(line);p=ev['payload'];cycle=st['cycle_index']
            target={'plan':'observe','observe':'verify','verify':'learn','learn':'replan','replan':'plan'}[st['phase']]
            need(raw(ev)==line and ev['event_pin']==pin({k:v for k,v in ev.items() if k!='event_pin'}) and
                 ev['schema']==g['schema'] and ev['genesis_pin']==pin(g) and ev['previous']==st['last_event'] and
                 ev['cycle_index']==cycle and ev['from_phase']==st['phase'] and ev['to_phase']==target,'independent_event_chain')
            if target=='plan':
                prior=st['artifacts']['replan']
                need(cycle==2 and p['replan_pin']==pin(prior) and p['cycle_index']==3,'independent_plan_activation')
                st['cycle_index']=3;st['active_learning_pin']=prior['learning_pin'];st['active_candidate']=prior['selected_candidate'];st['artifacts']={}
            st['artifacts'][target]=deepcopy(p);st['event_count']+=1;st['phase']=target;st['last_event']=ev['event_pin']
        return st
    def create(path,g,data,gb,lb):
        st=NonEffectCycleStore(path,g,data);st.initialize()
        for p,b in ((st.g,gb),(st.l,lb)):
            if b is None:p.unlink()
            else:p.write_bytes(b)
        return st
    def files(st):return tuple(p.read_bytes() if p.exists() else None for p in (st.g,st.l))
    def observe(st,fn):
        a=files(st)
        try:s=fn()
        except (ValueError,OSError) as ex:
            q=dict(accepted=False,reason=type(ex).__name__ if isinstance(ex,OSError) else str(ex),state_sha256=None,event_count=None)
        else:q=dict(accepted=True,reason='',state_sha256=pin(s),event_count=s['event_count'])
        need(files(st)==a,'independent_recovery_immutable')
        return dict(**q,genesis_sha256=h(a[0]) if a[0] is not None else None,ledger_sha256=h(a[1]) if a[1] is not None else None,raw_files_unchanged=True)
    def refuse(fn,cls,reason):
        try:fn()
        except cls as ex:need(reason in str(ex),'independent_wrong_refusal:'+str(ex))
        else:raise ValueError('independent_fail_open:'+reason)
        return reason
    def stop_worker(st,ep,selection,offset):
        """Parent kills real child after a durable partial/full boundary.
        A pipe coordinates the boundary, not the saved verdict.
        """
        rd,wr=os.pipe();pid=os.fork()
        if pid==0:
            os.close(rd);original_write=os.write
            def paused():
                original_write(wr,b'R')
                while True:signal.pause()
            try:
                if offset is None:
                    def stop_after_fsync(*args,**kwargs):paused()
                    with patch.object(candidate,'_complete',stop_after_fsync):
                        candidate.append_missing_suffix(st,ep,selection)
                else:
                    def short_write(fd,buf):
                        n=original_write(fd,buf[:offset])
                        if n!=offset:os._exit(96)
                        os.fsync(fd);paused()
                    with patch.object(candidate.os,'write',short_write):
                        candidate.append_missing_suffix(st,ep,selection)
            except BaseException:os._exit(97)
            os._exit(98)
        os.close(wr);killed=False
        try:
            ready,_,_=select.select([rd],[],[],30)
            need(bool(ready) and os.read(rd,1)==b'R','independent_worker_boundary_missing')
            os.kill(pid,signal.SIGKILL);killed=True
        finally:
            os.close(rd)
            if not killed:
                try:os.kill(pid,signal.SIGKILL)
                except ProcessLookupError:pass
            _,status=os.waitpid(pid,0)
        need(os.WIFSIGNALED(status) and os.WTERMSIG(status)==signal.SIGKILL,'independent_actual_worker_death')
        return 'SIGKILL'
    def epistemic_oracle(original,ctx,observations):
        s=deepcopy(original);chart=s['chart_id'];events=[]
        for i,q in enumerate(observations,1):
            case=q['case'];ob=build_observation(contract=contract,mission_state=mission,chart_id=chart,
                observation_id=chart+'/r19/'+case,claim_id='r19-'+case,
                proposition='A valid prefix proves the fixed certified endpoint' if case=='legacy_prefix' else
                    'The endpoint-bound policy distinguishes the tested prefix and certified terminal ledger',
                relation='opposes' if case=='legacy_prefix' else 'supports',
                source_id=chart+'/r19-isolated-recovery',source_kind='isolated_runtime',
                raw_artifact_digest=q['ledger_sha256'],provenance_digests=[h(rbytes),pin(q),ctx['pending_learning_pin']],
                observed_at_ms=420000+i,valid_until_ms=430000,confidence=1.0,inference_rule_digest=pin(ctx))
            result=apply_observation(contract=contract,mission_state=mission,belief_state=s,observation=ob)
            need(result['status']=='APPLIED','independent_native_epistemic_update')
            s=result['result_state'];events.append(dict(observation=ob,result=result))
        replay=apply_observation(contract=contract,mission_state=mission,belief_state=s,observation=events[-1]['observation'])
        need(not validate_belief_state(s,contract,mission) and s['revision']==original['revision']+3 and
             s['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
             replay['status']=='REPLAYED' and replay['result_state']==s and not any(s['non_authority'].values()),
             'independent_epistemic_history')
        belief=dict(source_belief_pin=pin(original),events=events,snapshot=s,replay_exact=True,**flags)
        learning=dict(schema='r19-future-only-endpoint-learning-v1',source_endpoint=ctx,
            source_observations_pin=pin(observations),source_belief_pin=pin(belief),
            condition='valid_prefix_does_not_establish_certified_endpoint',
            required_checks=['external_receipt_pin','genesis_and_source_roots','full_ledger_bytes','terminal_state_bytes'],
            repair_requires_exact_byte_prefix=True,active_from_cycle=4,future_only=True,active_now=False,
            past_records_changed=False,global_latest_endpoint_proven=False,native_learn_receipt=False,**flags)
        return belief,learning

    out.mkdir(parents=True,exist_ok=False);reports=[];objects=roots=0
    with TemporaryDirectory(prefix='r19-independent-') as tmp:
        root=Path(tmp)
        for mode,row in sorted(rows.items()):
            p=row['product_pin'];tail='/live/'+mode+'/'+p+'.json'
            product=identical(dirs['R16'],'r21-r16-independent-normal'+tail,'r21-r16-independent-optimized'+tail)
            rec=json.loads(product);need(h(product)==p and raw(rec)==product and rec['authority'] is False and rec['execution_permission'] is False,'independent_R16_product')
            manifests=sorted(m for md,m in anchors if md==mode)
            need(len(manifests)==2 and set(rec['entries'])==set(manifests),'independent_mode_bindings')
            pins={m+'/'+k:v for m,en in rec['entries'].items() for k,v in en['roots'].items()}
            docs,n=decode_image(expand_archive(rec),pins);objects+=n;roots+=len(docs)
            need(n==21 and len(docs)==8,'independent_decode_scope')
            for m in manifests:
                key=(mode,m);old=anchors[key];saved=sbrows[key];entry=rec['entries'][m]
                need(entry['roots']==audit[key]['roots'] and audit[key]['product_pin']==p,'independent_parent_root')
                inputs={k:docs[m+'/'+k] for k in entry['roots']}
                inputs.update(contract=source['mission/contract.json'],mission=source['mission/state.json'])
                gb,lb,sbstate=(parent_member(mode,m,k) for k in ('genesis.json','events.jsonl','state.json'))
                g=json.loads(gb);s=json.loads(sbstate)
                need(g['source_roots']==entry['roots'] and g['context']['parent_product']==p and
                     h(gb)==old['genesis_pin'] and h(lb)==old['ledger_sha256'] and h(sbstate)==old['state_sha256'] and
                     raw(fold_oracle(g,lb))==sbstate,'independent_endpoint_fold')
                ep=candidate.load_endpoint(rbytes,mode,m,gb,lb,sbstate)
                prefix=parent_member(mode,m,'rollback-prefix.jsonl')
                old_counter=json.loads(parent_member(mode,m,'prefix-counterexample.json'))
                lines=lb.splitlines(keepends=True)
                need(len(lines)==9 and prefix==b''.join(lines[:5]) and old_counter==old['rollback_counterexample'] and
                     h(prefix)==old_counter['prefix_sha256'] and fold_oracle(g,prefix)['event_count']==5,
                     'independent_prefix_counterexample')
                ctx=dict(schema='r21-r19-fixed-endpoint-recovery-v1',receipt_blob=blob(rbytes),receipt_sha256=h(rbytes),
                    receipt_head='580312c511142d68cbecc543adbfc786d86b6d8f',mode=mode,binding=m,
                    genesis_sha256=h(gb),ledger_sha256=h(lb),state_sha256=h(sbstate),event_count=9,last_event=s['last_event'],
                    active_learning_pin=s['active_learning_pin'],pending_learning_pin=pin(s['artifacts']['learn']),
                    counterexample_pin=h(prefix),future_only=True,authority=False,execution_permission=False)
                need(ctx==candidate.context(ep)==saved['context'] and raw(ctx)==sandbox_member(mode,m,'context.json'),'independent_context')
                alt=sandbox_member(mode,m,'alternative.jsonl');altstate=fold_oracle(g,alt)
                altlines=alt.splitlines(keepends=True)
                need(len(altlines)==9 and alt!=lb and raw(altstate)!=sbstate and
                     h(alt)==saved['alternative_sha256'] and altstate['event_count']==9,'independent_equal_count_counterexample')
                orig0=json.loads(lines[0]);alt0=json.loads(altlines[0])
                orig0.pop('event_pin');alt0.pop('event_pin')
                orig0['payload']['samples'][0]['reason']='alternative-but-admissible-accepted-observation'
                need(orig0==alt0,'independent_alternative_source')
                other=next(mm for mm in manifests if mm!=m);foreign=parent_member(mode,other,'events.jsonl')
                torn=prefix+lines[5][:17]
                need(torn==sandbox_member(mode,m,'partial-crash-prefix.jsonl') and h(torn)==saved['crash_prefix_sha256'],'independent_crash_prefix')
                cases=dict(complete=(gb,lb),prefix5=(gb,prefix),empty=(gb,b''),prefix8=(gb,b''.join(lines[:8])),
                    torn=(gb,torn),alternative=(gb,alt),noncanonical=(gb,lb+b' '),cross_binding=(gb,foreign),
                    trailing_event=(gb,lb+lines[0]),missing_ledger=(gb,None),changed_genesis=(gb+b' ',lb),missing_genesis=(None,lb))
                work=root/mode/m
                modes=('legacy','count_only','certified_endpoint')
                cands=[]
                for kind in modes:
                    body=dict(context_pin=pin(ctx),mode=kind);cands.append(dict(**body,candidate_id=pin(body)))
                need(candidate.generate(ep)==cands,'independent_candidate_generation')
                allowed={'legacy':{'complete','prefix5','empty','prefix8','alternative'},
                         'count_only':{'complete','alternative'},'certified_endpoint':{'complete'}}
                assessments=[]
                for q in cands:
                    kind=q['mode'];verdicts={}
                    for case,(gg,ll) in cases.items():
                        st=create(work/kind/case,g,inputs,gg,ll)
                        v=observe(st,lambda:candidate.recover_candidate(st,ep,kind))
                        need(v['accepted']==(case in allowed[kind]),'independent_acceptance:'+kind+':'+case)
                        if v['accepted']:
                            expected=fold_oracle(g,ll)
                            need(v['state_sha256']==pin(expected) and v['event_count']==expected['event_count'],'independent_state_oracle')
                        verdicts[case]=v
                    eligible=all(v['accepted']==(k=='complete') for k,v in verdicts.items())
                    assessments.append(dict(candidate_id=q['candidate_id'],mode=kind,eligible=eligible,verdicts=verdicts,authority=False,execution_permission=False))
                need(assessments==saved['assessments'],'independent_sandbox_assessments_exact')
                selection=candidate.qualify(ep,assessments)
                # Retain the old failure: live tuples become JSON arrays on storage.
                live_targets=selection['organization']['context']['targets']
                saved_targets=saved['selection']['organization']['context']['targets']
                need(type(live_targets) is tuple and type(saved_targets) is list and
                     selection!=saved['selection'] and selection['candidate']==cands[-1],
                     'independent_old_representation_failure_reproduced')
                # Compare every byte of the canonical representation, not a weaker subset.
                need(raw(selection)==raw(saved['selection']) and
                     json.loads(raw(selection))==saved['selection'] and selection['candidate']==cands[-1],
                     'independent_selected_gate_exact_bytes')
                org=selection['organization'];final=dict(org['final']['coordinates'])
                need(final['authority_granted']==0 and final['archive_retained']==1 and final['candidate_count']==3 and
                     all(final['candidate/'+q['candidate_id']]==int(q['eligible']) for q in assessments) and
                     org['supervisor']['stop_reason']=='STOP_NO_CHANGE','independent_organization')
                denials=[
                    refuse(lambda:candidate.qualify(ep,[dict(q,eligible=False) for q in assessments]),Held,'HOLD:r14_no_unique_qualified_candidate'),
                    refuse(lambda:candidate.qualify(ep,[dict(q,eligible=True) for q in assessments]),Held,'HOLD:r14_no_unique_qualified_candidate'),
                    refuse(lambda:candidate.load_endpoint(rbytes+b' ',mode,m,gb,lb,sbstate),candidate.EndpointHold,'r19_external_receipt_pin'),
                    refuse(lambda:candidate.load_endpoint(rbytes,mode,other,gb,lb,sbstate),candidate.EndpointHold,'r19_external_member:genesis.json'),
                    refuse(lambda:candidate.load_endpoint(rbytes,mode,m,gb,alt,sbstate),candidate.EndpointHold,'r19_external_member:events.jsonl'),
                    refuse(lambda:candidate.load_endpoint(rbytes,mode,m,gb,lb,sbstate+b' '),candidate.EndpointHold,'r19_external_member:state.json')]
                need(denials==saved['explicit_refusals'],'independent_saved_denials')
                strict={};repairs={}
                for case,(gg,ll) in cases.items():
                    st=create(work/'selected'/case,g,inputs,gg,ll)
                    strict[case]=observe(st,lambda:candidate.recover_strict(st,ep,selection))
                    before=files(st);possible=gg==gb and ll is not None and lb.startswith(ll)
                    try:x=candidate.append_missing_suffix(st,ep,selection)
                    except (ValueError,OSError) as ex:
                        need(not possible and files(st)==before,'independent_repair_denial')
                        repairs[case]=dict(accepted=False,reason=type(ex).__name__ if isinstance(ex,OSError) else str(ex),raw_files_unchanged=True)
                    else:
                        need(possible and files(st)==(gb,lb) and raw(x['state'])==sbstate and
                             x['appended_bytes']==len(lb)-len(ll) and x['appended_sha256']==h(lb[len(ll):]) and
                             x['before_sha256']==h(ll) and x['status']==('REPLAYED' if ll==lb else 'APPENDED'),
                             'independent_suffix_oracle')
                        again=candidate.append_missing_suffix(st,ep,selection)
                        need(again['status']=='REPLAYED' and again['appended_bytes']==0 and files(st)==(gb,lb),'independent_repair_replay')
                        repairs[case]=dict(accepted=True,status=x['status'],before_sha256=h(ll),appended_bytes=x['appended_bytes'],
                            appended_sha256=x['appended_sha256'],after_sha256=h(lb),prefix_retained=True,replay_exact=True)
                need(strict==saved['selected_gate_results'] and repairs==saved['repair_results'],'independent_sandbox_repairs_exact')
                # An actual local evidence-root mismatch must stop both read and write.
                extra_denials=[]
                for field in ('belief','contract','mission'):
                    corrupt=dict(inputs);corrupt[field]+=b' '
                    st=create(work/'wrong_root'/field,g,corrupt,gb,prefix)
                    before=files(st)
                    for fn in (lambda:candidate.recover_strict(st,ep,selection),lambda:candidate.append_missing_suffix(st,ep,selection)):
                        extra_denials.append(refuse(fn,candidate.EndpointHold,'r19_local_source_roots'))
                        need(files(st)==before,'independent_wrong_root_immutable')
                # Parent-initiated real SIGKILL at two partial offsets and one full fsync.
                crash=[]
                for label,offset in (('partial17',17),('last_byte',len(lb)-len(prefix)-1),('full_fsync',None)):
                    st=create(work/'crash'/label,g,inputs,gb,prefix)
                    death=stop_worker(st,ep,selection,offset)
                    target=lb if offset is None else prefix+lb[len(prefix):len(prefix)+offset]
                    need(files(st)==(gb,target),'independent_crash_boundary_bytes')
                    before=observe(st,lambda:candidate.recover_strict(st,ep,selection))
                    need(before['accepted']==(offset is None),'independent_crash_gate')
                    x=candidate.append_missing_suffix(st,ep,selection)
                    need(x['status']==('REPLAYED' if offset is None else 'APPENDED') and
                         x['appended_bytes']==len(lb)-len(target) and raw(x['state'])==sbstate and files(st)==(gb,lb),
                         'independent_crash_resume')
                    again=candidate.append_missing_suffix(st,ep,selection)
                    need(again['status']=='REPLAYED' and again['appended_bytes']==0,'independent_crash_resume_replay')
                    crash.append(dict(stage=label,worker_death=death,durable_prefix_sha256=h(target),
                        durable_prefix_bytes=len(target),strict_before=before['accepted'],resumed_bytes=x['appended_bytes'],
                        final_ledger_sha256=h(lb),replayed_exact=True))
                    if label=='partial17':need(target==torn,'independent_sandbox_crash_bytes')
                concurrent=create(work/'concurrent',g,inputs,gb,prefix)
                with ThreadPoolExecutor(max_workers=2) as pool:
                    rr=list(pool.map(lambda _:candidate.append_missing_suffix(concurrent,ep,selection),range(2)))
                need(sorted(x['status'] for x in rr)==['APPENDED','REPLAYED'] and
                     sum(x['appended_bytes'] for x in rr)==len(lb)-len(prefix) and files(concurrent)==(gb,lb),'independent_concurrent_single_append')
                restored=observe(concurrent,lambda:candidate.recover_strict(concurrent,ep,selection))
                observations=[dict(case='legacy_prefix',**assessments[0]['verdicts']['prefix5']),
                    dict(case='strict_prefix',**strict['prefix5']),dict(case='restored_endpoint',**restored)]
                original=s['artifacts']['learn']['epistemic']['snapshot']
                belief,learning=epistemic_oracle(original,ctx,observations)
                nb,nl=candidate.new_learning(ep,contract,mission,observations)
                need(raw(observations)==sandbox_member(mode,m,'observations.json') and
                     raw(belief)==raw(nb)==sandbox_member(mode,m,'belief.json') and
                     raw(learning)==raw(nl)==sandbox_member(mode,m,'learning.json') and
                     pin(belief)==saved['belief_pin'] and pin(learning)==saved['learning_pin'],'independent_native_learning_exact')
                # Retain a negative result about the interface, not a real observation:
                # it can currently accept caller-edited metadata despite fixed hashes.
                forged=deepcopy(observations);forged[0]['event_count']=999;forged[0]['raw_files_unchanged']=False
                fb,fl=candidate.new_learning(ep,contract,mission,forged)
                need(fl['source_observations_pin']==pin(forged)!=pin(observations) and
                     fl['active_now'] is False and fl['authority'] is False and fl['execution_permission'] is False,
                     'independent_observation_binding_counterexample')
                residue=dict(schema='r19-observation-interface-counterexample-v1',test_only=True,
                    fabricated_metadata_not_observed=True,actual_observations_pin=pin(observations),
                    challenged_input_pin=pin(forged),candidate_returned=True,
                    source_metadata_verified_by_candidate=False,challenged_learning_pin=pin(fl),
                    challenged_belief_pin=pin(fb),active_now=False,**flags)
                d=out/mode/m;d.mkdir(parents=True)
                for name,content in (('context.json',raw(ctx)),('observations.json',raw(observations)),
                    ('belief.json',raw(belief)),('learning.json',raw(learning)),
                    ('crash-boundaries.json',raw(crash)),('observation-interface-counterexample.json',raw(residue)),
                    ('challenged-input.json',raw(forged))):(d/name).write_bytes(content)
                reports.append(dict(mode=mode,manifest=m,context_pin=pin(ctx),assessment_pin=pin(assessments),
                    repair_pin=pin(repairs),selection_pin=pin(selection),actual_observations_pin=pin(observations),
                    belief_pin=pin(belief),learning_pin=pin(learning),crash_boundaries=crash,
                    explicit_refusals=denials,source_root_refusals=extra_denials,
                    concurrent_repair_exact=True,sandbox_members_exact=True,old_counterexample_retained=True,
                    old_representation_failure_reproduced=True,selection_canonical_bytes_exact=True,
                    interface_counterexample=residue,**flags))
    need(len(reports)==8 and objects==84 and roots==32,'independent_total')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R19_R2_INDEPENDENT_PASS',
        parent_files_rehashed=sum(x[4] for x in specs),sandbox_members_rehashed=102,
        sandbox_result_sha256=h(sbbytes),R1_failure_reproduced=True,actual_mission_sha256=mission_pin,
        previous_independent_failure_log_blob=blob(failed_ind_log),
        independent_representation_failure_reproduced=sum(q['old_representation_failure_reproduced'] for q in reports),
        independent_selection_canonical_bytes_exact=sum(q['selection_canonical_bytes_exact'] for q in reports),
        independent_binding_audits=8,independent_decoded_objects=objects,independent_decoded_roots=roots,
        independent_candidate_recoveries=288,independent_selected_gate_recoveries=96,
        independent_append_attempts=96,independent_append_accepts=40,independent_append_refusals=56,
        independent_same_count_counterexamples=8,independent_actual_worker_deaths=24,
        independent_partial_resumes=16,independent_post_fsync_replays=8,independent_concurrent_repairs=8,
        independent_explicit_refusals=sum(len(q['explicit_refusals']) for q in reports),
        independent_source_root_refusals=sum(len(q['source_root_refusals']) for q in reports),
        independent_native_epistemic_updates=24,independent_future_learning_candidates=8,
        observation_input_metadata_counterexamples=8,observation_input_authenticity_enforced_by_candidate=False,
        sandbox_assessments_repairs_learning_exact=True,independent_runner_certified=True,
        active_from_cycle=4,future_only=True,active_now=False,global_latest_endpoint_proven=False,
        parent_regressions_reexecuted=False,canonical_mission_kernel_repaired=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,source_retirement=False,bindings=reports,**flags)
    (out/'result.json').write_bytes(raw(result))
    print('R19 independent recovery candidates:',288,'real parent-killed workers:',24,'observation interface counterexamples:',8)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
