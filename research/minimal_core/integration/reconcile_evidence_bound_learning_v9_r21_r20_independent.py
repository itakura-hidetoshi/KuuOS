"""R21 R20 independent evidence-bound learning reconciliation.
The R20 sandbox probe is not imported or executed. Parent receipt inventory
is shared fixed input; expected observation, verification, belief and learning
are reconstructed separately using actual historical stores and native kernel.
Fault injection is explicitly test-only. No production activation or authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
from dataclasses import replace
from unittest.mock import patch
import json,sys

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from reconcile_derived_cycle_v9_r21_r10_independent_r2 import need,h,raw,receipt,blob,expand_archive,decode_image
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as candidate
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import NonEffectCycleStore
    from runtime.kuuos_observation_belief_state_kernel_v0_21 import build_observation,apply_observation,validate_belief_state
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
      ('I18','reassembly-v9-r21-non-effect-cycle-r18-independent','8a44731d5164e8fbf101ba59cf64e499d13a2f6e','SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',86,'48169184587'),
      ('S19','reassembly-v9-r21-endpoint-recovery-r19-r2','2a189ed99ca86f05ec1834a4d3da0ac715347442','SCOPED_REASSEMBLY_V9_R21_R19_ENDPOINT_SANDBOX_PASS',102,'48175517182'),
      ('I19','reassembly-v9-r21-endpoint-recovery-r19-r2-independent-r2','9caa017eb2c0506e05b50c32895e58060bdcd139','SCOPED_REASSEMBLY_V9_R21_R19_R2_INDEPENDENT_PASS',118,'48183757042')]
    dirs={};parents={}
    for name,d,b,status,n,rid in specs:
        dirs[name]=e/d;r=receipt(e/d,b,status,n)
        need(r['run_id']==rid,'independent_parent_run:'+name);parents[name]=r
    sb=e/'reassembly-v9-r21-evidence-bound-learning-r20'
    sr=receipt(sb,'d8e1794b206da34ab482d0597c16d183c3cd1d63',
        'SCOPED_REASSEMBLY_V9_R21_R20_EVIDENCE_BOUND_LEARNING_SANDBOX_PASS',118)
    need(sr['tested_head']=='fabd5a921abfe2879ae3b17ae9f3c6cb1af9ae69' and sr['run_id']=='48185025604' and
         sr['R19_independent_saved_head']=='45444e1b7f6857183ce6bf06f546c84b9b2478b1' and
         sr['total_refusals']==184 and sr['no_kernel_calls_on_refusal'] is True and sr['independent_runner_certified'] is False,
         'independent_sandbox_scope')
    def identical(d,a,b):
        x=(d/a).read_bytes();need(x==(d/b).read_bytes(),'independent_normal_optimized:'+a);return x
    sbbytes=identical(sb,'r21-r20-normal/result.json','r21-r20-optimized/result.json')
    need(h(sbbytes)=='977e490e3035a4d43c4ce29c43c0c3f32bdd4e45b4702745e02b91099840bf2a','independent_sandbox_result_pin')
    s20={(q['mode'],q['manifest']):q for q in json.loads(sbbytes)['bindings']}
    need(s20=={(q['mode'],q['manifest']):q for q in sr['bindings']},'independent_sandbox_receipt_rows')
    i19=parents['I19'];rbytes=(dirs['I19']/'receipt.json').read_bytes()
    need(h(rbytes)=='ceafb284a9d8d9909bf4bf92efb0c4492ca511d85725d7d748c50615e03b7b08' and
         i19['independent_runner_certified'] is True and i19['observation_input_metadata_counterexamples']==8 and
         i19['observation_input_authenticity_enforced_by_candidate'] is False and
         i19['independent_actual_worker_deaths']==24,'independent_R19_scope')
    for p,b,reason in (
        (e/'reassembly-v9-r21-r19-sandbox-failure-48171420106-1/r21-r19-normal.log','8d8ae792b7348555ad592635865e6fac4cd435db',b'ValueError: r19_source_pins'),
        (e/'reassembly-v9-r21-r19-r2-independent-failure-48177984672-1/r21-r19-r2-independent-normal.log','c96a4ffa7ba0eb90b1fcc302b3efb7476844b32a',b'ValueError: independent_selected_gate')):
        actual=p.read_bytes();need(blob(actual)==b and reason in actual,'independent_retained_failure')
    s19={(q['mode'],q['manifest']):q for q in json.loads(identical(dirs['S19'],'r21-r19-normal/result.json','r21-r19-optimized/result.json'))['bindings']}
    i19rows={(q['mode'],q['manifest']):q for q in i19['bindings']}
    oldrows={(q['mode'],q['manifest']):q for q in parents['I18']['bindings']}
    audits={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    rows={q['mode']:q for q in parents['R16']['rows']}
    need(set(s20)==set(s19)==set(i19rows)==set(oldrows)==set(audits) and len(s20)==8 and
         set(rows)=={'batch','direct','seed','sequential'},'independent_binding_domain')
    src=next(q for q in parents['R18']['source_cases'] if q['name']=='inconclusive')
    source,_=decode_image(json.loads(identical(dirs['R18'],'normal/source-inconclusive.json','optimized/source-inconclusive.json')),src['memory']['pins'])
    need(h(source['mission/contract.json'])==r19.CONTRACT_PIN and h(source['mission/state.json'])==r19.MISSION_PIN,
         'independent_mission_contract')
    contract=json.loads(source['mission/contract.json']);mission=json.loads(source['mission/state.json'])
    def member(d,stem,mode,m,name):
        p=f'/{mode}/{m}/{name}'
        return identical(d,stem+'normal'+p,stem+'optimized'+p)
    def old_member(mode,m,name):return member(dirs['I18'],'r21-r18-independent-',mode,m,name)
    def parent_member(mode,m,name):return member(dirs['I19'],'r21-r19-r2-independent-',mode,m,name)
    def sandbox_member(mode,m,name):return member(sb,'r21-r20-',mode,m,name)
    def deny(fn,typ,reason):
        try:fn()
        except typ as exc:need(str(exc)==reason,'independent_wrong_refusal:'+str(exc))
        else:raise ValueError('independent_fail_open:'+reason)
        return reason
    def store(path,g,inputs,ledger):
        s=NonEffectCycleStore(path,g,inputs);s.initialize();s.l.write_bytes(ledger)
        return s
    def snapshot(st,call):
        gb=st.g.read_bytes();lb=st.l.read_bytes()
        try:s=call()
        except r19.EndpointHold as ex:
            result=dict(accepted=False,reason=str(ex),state_sha256=None,event_count=None)
        else:
            result=dict(accepted=True,reason='',state_sha256=pin(s),event_count=s['event_count'])
        need(st.g.read_bytes()==gb and st.l.read_bytes()==lb,'independent_observation_mutation')
        return dict(**result,genesis_sha256=h(gb),ledger_sha256=h(lb),raw_files_unchanged=True)
    def observe_oracle(path,ep,ctx,selection,inputs):
        g=json.loads(ep.genesis_bytes);lines=ep.ledger_bytes.splitlines(keepends=True)
        need(len(lines)==9,'independent_endpoint_length')
        prefix=b''.join(lines[:5]);suffix=b''.join(lines[5:])
        need(h(prefix)==ctx['counterexample_pin'] and prefix+suffix==ep.ledger_bytes,'independent_prefix_binding')
        s=store(path,g,inputs,prefix)
        first=snapshot(s,s.recover)
        second=snapshot(s,lambda:r19.recover_strict(s,ep,selection))
        need(first['accepted'] is True and first['event_count']==5 and second['accepted'] is False and
             second['reason']=='r19_local_endpoint' and second['event_count'] is None,'independent_prefix_outcomes')
        result=r19.append_missing_suffix(s,ep,selection)
        need(result['status']=='APPENDED' and result['before_sha256']==h(prefix) and
             result['appended_bytes']==len(suffix) and result['appended_sha256']==h(suffix) and
             s.g.read_bytes()==ep.genesis_bytes and s.l.read_bytes()==ep.ledger_bytes and
             raw(result['state'])==ep.state_bytes,'independent_append_oracle')
        # New store object must fold the actual durable files again.
        cold=NonEffectCycleStore(path,g,inputs)
        third=snapshot(cold,lambda:r19.recover_strict(cold,ep,selection))
        need(third['accepted'] is True and third['event_count']==9 and third['state_sha256']==h(ep.state_bytes),'independent_cold_terminal')
        observations=[dict(case='legacy_prefix',**first),dict(case='strict_prefix',**second),dict(case='restored_endpoint',**third)]
        repair=dict(before_prefix_sha256=h(prefix),after_ledger_sha256=h(prefix+suffix),appended_bytes=len(suffix),
            appended_sha256=h(suffix),terminal_state_sha256=h(ep.state_bytes),cold_recovered=True,**flags)
        return observations,repair
    def belief_oracle(mode,m,old,ctx,admission,verification,live,challenge,old_learning):
        original=json.loads(old)['snapshot'];state=deepcopy(original)
        need(not validate_belief_state(state,contract,mission),'independent_original_belief')
        chart=state['chart_id'];events=[]
        claims=[
            ('reobservation','The internally reobserved recovery record equals the fixed independent record','supports',h(live)),
            ('interface_counterexample','The old learning interface excludes caller-edited observation metadata','opposes',h(challenge)),
            ('admission_gate','The new gate refuses the retained modified observation bytes','supports',h(challenge))]
        for i,(name,proposition,relation,artifact) in enumerate(claims,1):
            ob=build_observation(contract=contract,mission_state=mission,chart_id=chart,
                observation_id=chart+'/r20/'+m+'/'+name,claim_id='r20-'+name,proposition=proposition,
                relation=relation,source_id=chart+'/r20-isolated-interface-test',source_kind='isolated_runtime',
                raw_artifact_digest=artifact,provenance_digests=[h(rbytes),pin(verification),h(old_learning)],
                observed_at_ms=440000+i,valid_until_ms=450000,confidence=1.0,inference_rule_digest=pin(admission))
            result=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=ob)
            need(result['status']=='APPLIED','independent_native_apply')
            events.append(dict(observation=ob,result=result));state=result['result_state']
        for item in events:
            replay=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=item['observation'])
            need(replay['status']=='REPLAYED' and replay['result_state']==state,'independent_all_native_replays')
        need(not validate_belief_state(state,contract,mission) and state['revision']==original['revision']+3 and
             state['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
             not any(state['non_authority'].values()),'independent_belief_history')
        belief=dict(source_belief_pin=pin(original),events=events,snapshot=state,replay_exact=True,**flags)
        learning=dict(schema='r20-future-only-evidence-bound-learning-v1',source_endpoint=ctx,
            source_parent_learning_pin=h(old_learning),source_admission_pin=pin(admission),
            source_verification_pin=pin(verification),source_belief_pin=pin(belief),
            condition='caller_metadata_is_not_authenticated_observation',
            required_checks=['fixed_independent_receipt','exact_observation_bytes','source_roots','actual_isolated_reobservation',
                             'native_learning_replay','counterexample_retention'],
            active_from_cycle=4,future_only=True,active_now=False,past_records_changed=False,
            arbitrary_live_observation_authenticity_proven=False,global_latest_endpoint_proven=False,native_learn_receipt=False,**flags)
        return belief,learning
    out.mkdir(parents=True,exist_ok=False);reports=[];objects=roots=0
    with TemporaryDirectory(prefix='r20-independent-') as tmp:
        root=Path(tmp)
        for mode,row in sorted(rows.items()):
            product=row['product_pin'];tail='/live/'+mode+'/'+product+'.json'
            b=identical(dirs['R16'],'r21-r16-independent-normal'+tail,'r21-r16-independent-optimized'+tail)
            rec=json.loads(b);need(h(b)==product and raw(rec)==b and rec['authority'] is False and rec['execution_permission'] is False,'independent_R16_product')
            manifests=sorted(m for md,m in i19rows if md==mode)
            need(len(manifests)==2 and set(rec['entries'])==set(manifests),'independent_manifest_domain')
            pins={m+'/'+k:v for m,en in rec['entries'].items() for k,v in en['roots'].items()}
            docs,n=decode_image(expand_archive(rec),pins);objects+=n;roots+=len(docs)
            need(n==21 and len(docs)==8,'independent_root_count')
            for m in manifests:
                key=(mode,m);fixed=i19rows[key];saved=s20[key];old=oldrows[key];entry=rec['entries'][m]
                need(entry['roots']==audits[key]['roots'] and audits[key]['product_pin']==product,'independent_R16_binding')
                inputs={k:docs[m+'/'+k] for k in entry['roots']}
                inputs.update(contract=source['mission/contract.json'],mission=source['mission/state.json'])
                gb,lb,sbstate=(old_member(mode,m,k) for k in ('genesis.json','events.jsonl','state.json'))
                g=json.loads(gb);terminal=json.loads(sbstate)
                need(g['context']['parent_product']==product and g['source_roots']==entry['roots'] and
                     h(gb)==old['genesis_pin'] and h(lb)==old['ledger_sha256'] and h(sbstate)==old['state_sha256'],
                     'independent_endpoint_binding')
                ep=r19.load_endpoint((dirs['I18']/'receipt.json').read_bytes(),mode,m,gb,lb,sbstate)
                ctx=dict(schema='r21-r19-fixed-endpoint-recovery-v1',receipt_blob=blob(ep.receipt_bytes),receipt_sha256=h(ep.receipt_bytes),
                    receipt_head='580312c511142d68cbecc543adbfc786d86b6d8f',mode=mode,binding=m,
                    genesis_sha256=h(gb),ledger_sha256=h(lb),state_sha256=h(sbstate),event_count=9,last_event=terminal['last_event'],
                    active_learning_pin=terminal['active_learning_pin'],pending_learning_pin=pin(terminal['artifacts']['learn']),
                    counterexample_pin=old['rollback_counterexample']['prefix_sha256'],future_only=True,authority=False,execution_permission=False)
                selection=s19[key]['selection'];selbytes=raw(selection)
                need(pin(ctx)==fixed['context_pin'] and pin(selection)==fixed['selection_pin'] and
                     raw(ctx)==parent_member(mode,m,'context.json'),'independent_context_selection')
                names=('observations.json','belief.json','learning.json','observation-interface-counterexample.json','challenged-input.json')
                obs,old_belief,old_learning,ce,challenge=(parent_member(mode,m,k) for k in names)
                residue=json.loads(ce)
                need(h(obs)==fixed['actual_observations_pin'] and h(old_belief)==fixed['belief_pin'] and h(old_learning)==fixed['learning_pin'] and
                     residue==fixed['interface_counterexample'] and residue['test_only'] is True and residue['fabricated_metadata_not_observed'] is True and
                     residue['source_metadata_verified_by_candidate'] is False and h(challenge)==residue['challenged_input_pin'],'independent_old_evidence')
                altered=deepcopy(json.loads(obs));altered[0].update(event_count=999,raw_files_unchanged=False)
                need(raw(altered)==challenge and challenge!=obs,'independent_counterexample_bytes')
                bundle=candidate.load_source(ep,rbytes,selbytes,raw(ctx),obs,old_belief,old_learning,ce,challenge)
                before=deepcopy(inputs);work=root/mode/m;work.mkdir(parents=True)
                observations,repair=observe_oracle(work/'oracle',ep,ctx,selection,inputs)
                live=raw(observations)
                need(live==obs==sandbox_member(mode,m,'actual-observations.json'),'independent_actual_observations')
                rb,rl=r19.new_learning(ep,contract,mission,observations)
                need(raw(rb)==old_belief and raw(rl)==old_learning,'independent_old_replay')
                fb,fl=r19.new_learning(ep,contract,mission,altered)
                need(pin(fb)==residue['challenged_belief_pin'] and pin(fl)==residue['challenged_learning_pin'] and fl['active_now'] is False and
                     all(fl[k] is False for k in flags),'independent_old_challenge_reproduced')
                deny(lambda:candidate.admit(bundle,challenge),candidate.EvidenceHold,'r20_offered_observation_bytes')
                admission=dict(schema='r20-historical-observation-admission-v1',context_pin=pin(ctx),
                    receipt_blob=blob(rbytes),receipt_sha256=h(rbytes),receipt_head='45444e1b7f6857183ce6bf06f546c84b9b2478b1',
                    historical_observation_pin=h(obs),counterexample_pin=h(ce),exact_bytes=True,live_reobservation_required=True,**flags)
                verification=dict(schema='r20-scoped-reobservation-verification-v1',
                    admission_pin=pin(admission),historical_observation_pin=h(obs),actual_reobservation_pin=h(live),
                    actual_recovery_observations=len(observations),repair=repair,retained_interface_counterexample_pin=h(ce),
                    challenged_input_pin=h(challenge),legacy_interface_acceptance_reproduced=True,new_gate_refused=True,
                    challenged_metadata_not_observed=True,exact_historical_replay=True,
                    scope='fixed independent R19 binding and internally isolated R18 stores',**flags)
                belief,learning=belief_oracle(mode,m,old_belief,ctx,admission,verification,live,challenge,old_learning)
                expected=dict(admission=admission,verification=verification,belief=belief,learning=learning)
                # Observe the real entry's native call boundary on the positive path.
                with patch.object(candidate,'reobserve',wraps=candidate.reobserve) as ro, \
                     patch.object(r19,'new_learning',wraps=r19.new_learning) as ln, \
                     patch.object(candidate,'build_observation',wraps=candidate.build_observation) as bo, \
                     patch.object(candidate,'apply_observation',wraps=candidate.apply_observation) as ao:
                    result=candidate.learn(bundle,inputs,obs)
                    need(ro.call_count==1 and ln.call_count==2 and bo.call_count==3 and ao.call_count==4 and
                         raw(ln.call_args_list[0].args[3])==obs and raw(ln.call_args_list[1].args[3])==challenge,
                         'independent_actual_kernel_calls')
                need(raw(result)==raw(expected) and inputs==before,'independent_candidate_oracle_exact')
                for k,v in expected.items():
                    need(raw(v)==sandbox_member(mode,m,k+'.json') and pin(v)==saved[k+'_pin'],'independent_saved_output:'+k)
                need(candidate.learn(bundle,dict(inputs),bytes(obs))==result,'independent_repeat_exact')
                # Reconstruct the retained denial inputs without importing the probe.
                actual=json.loads(obs);other=next(x for x in manifests if x!=m)
                def edited(index,field,value):
                    x=deepcopy(actual);x[index][field]=value;return raw(x)
                duplicate=obs.replace(b'"accepted":true',b'"accepted":true,"accepted":true',1)
                need(duplicate!=obs and json.loads(duplicate)==actual,'independent_duplicate_key')
                offered_cases=[
                    ('retained_challenge',challenge),('wrong_event_count',edited(0,'event_count',6)),
                    ('wrong_reason',edited(1,'reason','caller-edited')),('wrong_immutability',edited(2,'raw_files_unchanged',False)),
                    ('wrong_state',edited(2,'state_sha256','0'*64)),('bool_as_integer',edited(0,'accepted',1)),
                    ('extra_field',edited(0,'caller_receipt',h(obs))),('reordered',raw(list(reversed(actual)))),
                    ('missing_row',raw(actual[:2])),('cross_binding',parent_member(mode,other,'observations.json')),
                    ('noncanonical_whitespace',obs+b' '),('duplicate_key',duplicate)]
                source_cases=[('receipt','r20_independent_receipt_pin'),('selection','r20_selection_pin'),
                    ('context','r20_member:context.json'),('observations','r20_member:observations.json'),
                    ('belief','r20_member:belief.json'),('learning','r20_member:learning.json'),
                    ('counterexample','r20_member:observation-interface-counterexample.json'),('challenged','r20_member:challenged-input.json')]
                denials=[];additional=[]
                with patch.object(candidate,'reobserve',side_effect=AssertionError('independent_unadmitted_reobservation')) as ro, \
                     patch.object(r19,'new_learning',side_effect=AssertionError('independent_unadmitted_learning')) as ln, \
                     patch.object(candidate,'build_observation',side_effect=AssertionError('independent_unadmitted_native')) as bo:
                    for name,value in offered_cases:
                        why=deny(lambda:candidate.learn(bundle,inputs,value),candidate.EvidenceHold,'r20_offered_observation_bytes')
                        denials.append(dict(case=name,input_sha256=h(value),reason=why,reobservation_called=False,native_learning_called=False))
                    for field,why in source_cases:
                        bad=replace(bundle,**{field:getattr(bundle,field)+b' '})
                        denials.append(dict(case='tamper_'+field,input_sha256=h(getattr(bad,field)),
                            reason=deny(lambda:candidate.learn(bad,inputs,obs),candidate.EvidenceHold,why),
                            reobservation_called=False,native_learning_called=False))
                    for field in ('belief','contract','mission'):
                        bad=dict(inputs);bad[field]+=b' '
                        denials.append(dict(case='wrong_root_'+field,input_sha256=h(bad[field]),
                            reason=deny(lambda:candidate.learn(bundle,bad,obs),candidate.EvidenceHold,'r20_source_roots'),
                            reobservation_called=False,native_learning_called=False))
                    for label,value in (('none',None),('bytearray',bytearray(obs)),('parsed_list',actual),('text',obs.decode()),('empty',b'')):
                        why=deny(lambda:candidate.learn(bundle,inputs,value),candidate.EvidenceHold,'r20_offered_observation_bytes')
                        additional.append(dict(case='offered_'+label,reason=why))
                    root_cases=[]
                    for field in ('observation','verification','learning'):
                        bad=dict(inputs);bad[field]+=b' ';root_cases.append(('wrong_'+field,bad))
                    missing=dict(inputs);missing.pop('observation')
                    root_cases.extend([('missing_root',missing),('extra_root',dict(inputs,extra=b'x')),
                                       ('wrong_root_type',dict(inputs,contract=bytearray(inputs['contract'])))])
                    for label,bad in root_cases:
                        why=deny(lambda:candidate.learn(bundle,bad,obs),candidate.EvidenceHold,'r20_source_roots')
                        additional.append(dict(case=label,reason=why))
                    for field,why in (('receipt_bytes','r19_external_receipt_pin'),
                                      ('genesis_bytes','r19_external_member:genesis.json'),
                                      ('state_bytes','r19_external_member:state.json')):
                        altered_endpoint=replace(ep,**{field:getattr(ep,field)+b' '})
                        bad=replace(bundle,endpoint=altered_endpoint)
                        additional.append(dict(case='wrong_endpoint_'+field,
                            reason=deny(lambda:candidate.learn(bad,inputs,obs),r19.EndpointHold,why)))
                    ro.assert_not_called();ln.assert_not_called();bo.assert_not_called()
                need(len(denials)==23 and denials==saved['refusals'] and raw(denials)==sandbox_member(mode,m,'refusals.json') and
                     len(additional)==14 and ce==sandbox_member(mode,m,'retained-counterexample.json'),'independent_denial_reconciliation')
                # Test-only injected faults AFTER a valid admission. They are not
                # evidence of spontaneous runtime failure or claims about the world.
                failures=[]
                real_strict=r19.recover_strict;calls=[]
                def wrong_first(st,endpoint,sel):
                    calls.append(True)
                    return st.recover() if len(calls)==1 else real_strict(st,endpoint,sel)
                with patch.object(r19,'new_learning',side_effect=AssertionError('learning_after_failed_reobservation')) as ln, \
                     patch.object(candidate,'build_observation',side_effect=AssertionError('epistemic_after_failed_reobservation')) as bo:
                    with patch.object(r19,'recover_strict',side_effect=wrong_first):
                        why=deny(lambda:candidate.learn(bundle,inputs,obs),candidate.EvidenceHold,'r20_actual_reobservation_mismatch')
                    need(len(calls)==2,'independent_injected_gate_exercised')
                    failures.append(dict(case='injected_wrong_strict_return',reason=why,test_only=True,native_learning_called=False))
                    with patch.object(r19,'append_missing_suffix',side_effect=r19.EndpointHold('independent_injected_append_failure')):
                        why=deny(lambda:candidate.learn(bundle,inputs,obs),r19.EndpointHold,'independent_injected_append_failure')
                    failures.append(dict(case='injected_append_failure',reason=why,test_only=True,native_learning_called=False))
                    ln.assert_not_called();bo.assert_not_called()
                need(inputs==before and raw(expected)==raw(result),'independent_sources_unchanged')
                d=out/mode/m;d.mkdir(parents=True)
                for k,v in expected.items():(d/(k+'.json')).write_bytes(raw(v))
                (d/'actual-observations.json').write_bytes(live)
                (d/'refusals.json').write_bytes(raw(denials))
                (d/'additional-refusals.json').write_bytes(raw(additional))
                (d/'post-admission-fault-tests.json').write_bytes(raw(failures))
                (d/'retained-counterexample.json').write_bytes(ce)
                reports.append(dict(mode=mode,manifest=m,source_receipt_pin=h(rbytes),
                    historical_observation_pin=h(obs),admission_pin=pin(admission),verification_pin=pin(verification),
                    belief_pin=pin(belief),learning_pin=pin(learning),actual_recovery_observations=len(observations),
                    native_updates=len(belief['events']),all_native_replays=3,retained_refusals=denials,
                    additional_refusals=additional,post_admission_fault_tests=failures,
                    sandbox_outputs_exact=True,repeat_exact=True,source_immutable=True,**flags))
    need(len(reports)==8 and objects==84 and roots==32,'independent_total')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R20_INDEPENDENT_PASS',
        parent_files_rehashed=sum(x[4] for x in specs),sandbox_members_rehashed=118,sandbox_result_sha256=h(sbbytes),
        independent_binding_audits=8,independent_decoded_objects=objects,independent_decoded_roots=roots,
        independent_actual_recovery_observations=sum(q['actual_recovery_observations'] for q in reports),
        independent_native_updates=sum(q['native_updates'] for q in reports),
        independent_native_replays=sum(q['all_native_replays'] for q in reports),
        independent_retained_refusals=sum(len(q['retained_refusals']) for q in reports),
        independent_additional_refusals=sum(len(q['additional_refusals']) for q in reports),
        independent_post_admission_fault_tests=sum(len(q['post_admission_fault_tests']) for q in reports),
        independent_retained_counterexamples=8,independent_future_learning_candidates=8,
        sandbox_outputs_exact=True,no_learning_on_refusal=True,post_admission_faults_test_only=True,
        independent_runner_certified=True,active_from_cycle=4,future_only=True,active_now=False,
        arbitrary_live_observation_authenticity_proven=False,global_latest_endpoint_proven=False,
        parent_regressions_reexecuted=False,canonical_mission_kernel_repaired=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,source_retirement=False,bindings=reports,**flags)
    (out/'result.json').write_bytes(raw(result))
    print('R20 independent observations:',24,'native updates:',24,'pre-admission denials:',296,'post-admission fault tests:',16)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
