"""R21 R20 sandbox: evidence-bound admission and actual reobservation.
Retain R19's independently observed interface counterexample; test failure
before the new learning entry calls the recovery or epistemic kernels.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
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
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as r20
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import FLAGS,pin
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
    parents={};dirs={}
    for key,d,b,status,n,rid in specs:
        dirs[key]=e/d;rec=receipt(e/d,b,status,n);need(rec['run_id']==rid,'r20_parent_run:'+key);parents[key]=rec
    i19=parents['I19'];rbytes=(dirs['I19']/'receipt.json').read_bytes()
    need(h(rbytes)==r20.RECEIPT_SHA256 and i19['independent_runner_certified'] is True and
         i19['observation_input_metadata_counterexamples']==8 and
         i19['independent_actual_worker_deaths']==24 and i19['independent_selection_canonical_bytes_exact']==8,
         'r20_R19_independent_scope')
    failed1=e/'reassembly-v9-r21-r19-sandbox-failure-48171420106-1'/'r21-r19-normal.log'
    failed2=e/'reassembly-v9-r21-r19-r2-independent-failure-48177984672-1'/'r21-r19-r2-independent-normal.log'
    need(blob(failed1.read_bytes())=='8d8ae792b7348555ad592635865e6fac4cd435db' and
         blob(failed2.read_bytes())=='c96a4ffa7ba0eb90b1fcc302b3efb7476844b32a','r20_prior_failure_evidence')
    def identical(d,a,b):
        x=(d/a).read_bytes();need(x==(d/b).read_bytes(),'r20_parent_normal_optimized:'+a);return x
    sb=json.loads(identical(dirs['S19'],'r21-r19-normal/result.json','r21-r19-optimized/result.json'))
    saved={(q['mode'],q['manifest']):q for q in sb['bindings']}
    ib={(q['mode'],q['manifest']):q for q in i19['bindings']}
    need(set(saved)==set(ib) and len(saved)==8,'r20_binding_domain')
    src=next(q for q in parents['R18']['source_cases'] if q['name']=='inconclusive')
    source,_=decode_image(json.loads(identical(dirs['R18'],'normal/source-inconclusive.json','optimized/source-inconclusive.json')),src['memory']['pins'])
    need(h(source['mission/contract.json'])==r19.CONTRACT_PIN and h(source['mission/state.json'])==r19.MISSION_PIN,
         'r20_contract_mission_pins')
    rows={q['mode']:q for q in parents['R16']['rows']}
    audits={(q['mode'],q['manifest']):q for q in parents['R16']['audits']}
    need(set(audits)==set(ib) and set(rows)=={'batch','direct','seed','sequential'},'r20_parent_binding')
    def member(which,stem,mode,m,name):
        p=f'/{mode}/{m}/{name}'
        return identical(dirs[which],stem+'normal'+p,stem+'optimized'+p)
    def denied(fn,reason):
        try:fn()
        except r20.EvidenceHold as ex:need(str(ex)==reason,'r20_wrong_denial:'+str(ex))
        else:raise ValueError('r20_fail_open:'+reason)
        return reason

    out.mkdir(parents=True,exist_ok=False)
    results=[];objects=roots=0
    for mode,row in sorted(rows.items()):
        product=row['product_pin'];tail='/live/'+mode+'/'+product+'.json'
        b=identical(dirs['R16'],'r21-r16-independent-normal'+tail,'r21-r16-independent-optimized'+tail)
        rec=json.loads(b);need(h(b)==product and raw(rec)==b and rec['authority'] is False and rec['execution_permission'] is False,'r20_R16_record')
        manifests=sorted(m for md,m in ib if md==mode)
        need(len(manifests)==2 and set(rec['entries'])==set(manifests),'r20_mode_domain')
        pins={m+'/'+k:v for m,en in rec['entries'].items() for k,v in en['roots'].items()}
        docs,n=decode_image(expand_archive(rec),pins);objects+=n;roots+=len(docs)
        need(n==21 and len(docs)==8,'r20_R16_decode')
        for m in manifests:
            key=(mode,m);entry=rec['entries'][m]
            need(entry['roots']==audits[key]['roots'] and audits[key]['product_pin']==product,'r20_R16_roots')
            inputs={k:docs[m+'/'+k] for k in entry['roots']}
            inputs.update(contract=source['mission/contract.json'],mission=source['mission/state.json'])
            gb,lb,sbstate=(member('I18','r21-r18-independent-',mode,m,k) for k in ('genesis.json','events.jsonl','state.json'))
            ep=r19.load_endpoint((dirs['I18']/'receipt.json').read_bytes(),mode,m,gb,lb,sbstate)
            need(json.loads(gb)['context']['parent_product']==product,'r20_R18_R16_parent')
            ctx,obs,belief,learning,ce,challenged=(member('I19','r21-r19-r2-independent-',mode,m,k) for k in r20.MEMBERS)
            source_bundle=r20.load_source(ep,rbytes,raw(saved[key]['selection']),ctx,obs,belief,learning,ce,challenged)
            baseline=tuple(getattr(source_bundle,k) for k in ('receipt','selection','context','observations','belief','learning','counterexample','challenged'))
            result=r20.learn(source_bundle,inputs,obs)
            need(raw(result['admission'])==raw(r20.admit(source_bundle,obs)) and
                 result['verification']['actual_recovery_observations']==3 and
                 result['verification']['actual_reobservation_pin']==h(obs) and
                 result['verification']['new_gate_refused'] is True and
                 result['verification']['legacy_interface_acceptance_reproduced'] is True and
                 result['belief']['snapshot']['revision']==json.loads(belief)['snapshot']['revision']+3 and
                 len(result['belief']['events'])==3 and result['belief']['replay_exact'] is True and
                 result['learning']['active_from_cycle']==4 and result['learning']['active_now'] is False,
                 'r20_actual_reobservation_learning')
            original=json.loads(obs);other=next(mm for mm in manifests if mm!=m)
            foreign=member('I19','r21-r19-r2-independent-',mode,other,'observations.json')
            mutated=deepcopy(original);mutated[0]['event_count']=6
            reason=deepcopy(original);reason[1]['reason']='caller-edited'
            flag=deepcopy(original);flag[2]['raw_files_unchanged']=False
            state=deepcopy(original);state[2]['state_sha256']='0'*64
            numeric=deepcopy(original);numeric[0]['accepted']=1
            extra=deepcopy(original);extra[0]['caller_receipt']=h(obs)
            duplicate=obs.replace(b'"accepted":true',b'"accepted":true,"accepted":true',1)
            need(duplicate!=obs and json.loads(duplicate)==original,'r20_duplicate_key_challenge')
            cases={'retained_challenge':challenged,'wrong_event_count':raw(mutated),
                   'wrong_reason':raw(reason),'wrong_immutability':raw(flag),'wrong_state':raw(state),
                   'bool_as_integer':raw(numeric),'extra_field':raw(extra),'reordered':raw(list(reversed(original))),
                   'missing_row':raw(original[:2]),'cross_binding':foreign,
                   'noncanonical_whitespace':obs+b' ','duplicate_key':duplicate}
            need(len(cases)==12 and all(x!=obs for x in cases.values()),'r20_challenge_domain')
            refusals=[]
            # A denial must occur before actual reobservation or any native learning.
            with patch.object(r20,'reobserve',side_effect=AssertionError('r20_unadmitted_reobservation')) as ro, \
                 patch.object(r19,'new_learning',side_effect=AssertionError('r20_unadmitted_learning')) as ln, \
                 patch.object(r20,'build_observation',side_effect=AssertionError('r20_unadmitted_epistemic')) as epcall:
                for name,offered in cases.items():
                    why=denied(lambda:r20.learn(source_bundle,inputs,offered),'r20_offered_observation_bytes')
                    refusals.append(dict(case=name,input_sha256=h(offered),reason=why,
                        reobservation_called=False,native_learning_called=False))
                for field,why in [('receipt','r20_independent_receipt_pin'),('selection','r20_selection_pin'),
                     ('context','r20_member:context.json'),('observations','r20_member:observations.json'),
                     ('belief','r20_member:belief.json'),('learning','r20_member:learning.json'),
                     ('counterexample','r20_member:observation-interface-counterexample.json'),('challenged','r20_member:challenged-input.json')]:
                    bad=replace(source_bundle,**{field:getattr(source_bundle,field)+b' '})
                    refusals.append(dict(case='tamper_'+field,input_sha256=h(getattr(bad,field)),
                        reason=denied(lambda:r20.learn(bad,inputs,obs),why),reobservation_called=False,native_learning_called=False))
                for field in ('belief','contract','mission'):
                    bad=dict(inputs);bad[field]+=b' '
                    refusals.append(dict(case='wrong_root_'+field,input_sha256=h(bad[field]),
                        reason=denied(lambda:r20.learn(source_bundle,bad,obs),'r20_source_roots'),
                        reobservation_called=False,native_learning_called=False))
                ro.assert_not_called();ln.assert_not_called();epcall.assert_not_called()
            need(len(refusals)==23,'r20_total_refusals')
            need(baseline==tuple(getattr(source_bundle,k) for k in ('receipt','selection','context','observations','belief','learning','counterexample','challenged')),
                 'r20_historical_source_immutable')
            # Re-execute from the same independent inputs, not an earlier return object.
            again=r20.learn(source_bundle,dict(inputs),bytes(obs))
            need(raw(result)==raw(again),'r20_reexecution_exact')
            d=out/mode/m;d.mkdir(parents=True)
            for k,v in result.items():(d/(k+'.json')).write_bytes(raw(v))
            (d/'refusals.json').write_bytes(raw(refusals))
            (d/'retained-counterexample.json').write_bytes(ce)
            (d/'actual-observations.json').write_bytes(obs)
            results.append(dict(mode=mode,manifest=m,source_receipt_pin=h(rbytes),
                historical_observation_pin=h(obs),historical_belief_pin=h(belief),historical_learning_pin=h(learning),
                admission_pin=pin(result['admission']),verification_pin=pin(result['verification']),
                belief_pin=pin(result['belief']),learning_pin=pin(result['learning']),
                retained_counterexample_pin=h(ce),refusals=refusals,reexecution_exact=True,
                actual_recovery_observations=3,new_native_epistemic_updates=3,**FLAGS))
    need(len(results)==8 and objects==84 and roots==32,'r20_total')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R20_EVIDENCE_BOUND_LEARNING_SANDBOX_PASS',
        parent_files_rehashed=sum(x[4] for x in specs),binding_count=8,decoded_objects=objects,decoded_roots=roots,
        actual_recovery_observations=24,append_and_cold_recoveries=8,historical_learning_replays=8,
        retained_counterexamples_reproduced=8,new_native_epistemic_updates=24,
        refused_observation_inputs=96,refused_fixed_evidence_inputs=64,refused_source_roots=24,
        total_refusals=sum(len(q['refusals']) for q in results),no_kernel_calls_on_refusal=True,
        reexecutions_exact=8,future_learning_candidates=8,active_from_cycle=4,future_only=True,active_now=False,
        arbitrary_live_observation_authenticity_proven=False,global_latest_endpoint_proven=False,
        parent_regressions_reexecuted=False,canonical_mission_kernel_repaired=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,source_retirement=False,bindings=results,**FLAGS)
    (out/'result.json').write_bytes(raw(result))
    print('R20 actual recovery observations:',24,'refusals before kernel calls:',184,'bindings:',8)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
