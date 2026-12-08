"""R16 scoped non-effect observation, evidence verification and future learning.
The observation plan cannot enter the historical effect-only ActOS. Retain that
obstruction, use actual native recovery on isolated copies, and use the existing
epistemic observation kernel. No fabricated effect receipt or mission advance.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from copy import deepcopy
from unittest.mock import patch
import json
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,manifest_bytes
from bound_archive import need,seal,sha
from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import inputs
from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import read_product as read_r12
from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import read_product as read_r13,R12_WITNESS
from runtime.kuuos_minimal_core_reassembly_v9_r21_r15 import read_product as read_r15
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime.kuuos_plan_os_state_v0_1 import validate_plan_state
from runtime.kuuos_plan_os_types_v0_1 import plan_activation_receipt_digest
from runtime.kuuos_plan_os_next_cycle_types_v0_3 import (next_cycle_compiler_receipt_digest,
    adapter_store_state_digest,adapter_store_commit_digest,STORE_COMMIT_VERSION,NON_AUTHORITY_FLAGS)
from runtime.kuuos_plan_os_next_cycle_store_v0_3 import (NextCycleAdapterStore,validate_adapter_store_state)
from runtime.kuuos_act_os_kernel_v0_1 import build_initial_act_state
from runtime import kuuos_observation_belief_state_kernel_v0_21 as epistemic
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r16-readonly-learning-v1'
def raw(x):return seal(x)+b'\n'
def dg(x):return sha(seal(x))
def roots(d):return {k:sha(v) for k,v in d.items()}

def sources(parent,prior,data,contract,mission):
    w=json.loads(parent['witness']);rp=w['replan']['snapshot'];m=w['mission_snapshot']
    plan=json.loads(prior['compiler'])['result']['plan_trace']['snapshot']
    rc=json.loads(data['compiler_receipt']);act=json.loads(data['activation'])
    ad=json.loads(data['adapter_image']);a=act['receipt'];binding=act['binding']
    need(sha(parent['witness'])==R12_WITNESS and not validate_plan_state(plan) and
         plan['route']=='OBSERVATION_PLAN' and plan['current_phase']=='commit' and
         plan['pending_plan_phase_activation'] and len(plan['steps'])==2 and
         {q['step_class'] for q in plan['steps']}=={'observe','verify'} and
         all(not q['effectful'] for q in plan['steps']),'r16_observation_plan_scope')
    need(rc['next_cycle_compiler_receipt_digest']==next_cycle_compiler_receipt_digest(rc) and
         rc['compiled_plan_state_digest']==plan['plan_state_digest']==a['plan_state_digest'] and
         rc['next_plan_basis_digest']==plan['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
         a['plan_activation_receipt_digest']==plan_activation_receipt_digest(a) and
         a['plan_phase_receipt_digest']==dg(binding) and
         binding['adapter_state_digest']==ad['snapshot']['adapter_store_state_digest'] and
         binding['mission_state_digest']==m['mission_cycle_state_digest'] and
         m['current_phase']=='plan' and m['cycle_index']==rc['active_from_cycle']==2 and
         plan['mission_contract_digest']==contract['mission_contract_digest']==mission['contract_digest'] and
         mission['lifecycle_state']=='active' and plan['lineage_id']==contract['lineage_id']==mission['lineage_id'] and
         not act['production_activation'] and not act['execution_permission'] and
         rc['non_authority']==NON_AUTHORITY_FLAGS and not rc['host_license_granted'],'r16_source_binding')
    return plan,rc,ad,act,m

def capture_store(ad,path,mutate):
    path=Path(path);path.mkdir(parents=True,exist_ok=False)
    store=NextCycleAdapterStore(path)
    store.genesis_path.write_bytes(raw(ad['genesis']))
    store.ledger_path.write_bytes(b''.join(raw(q) for q in ad['ledger']))
    snapshot=deepcopy(ad['snapshot'])
    if mutate:snapshot['committed_records']+=1
    store.snapshot_path.write_bytes(raw(snapshot))
    files=(store.genesis_path,store.ledger_path,store.snapshot_path)
    before=[q.read_bytes() for q in files]
    state=store.recover(require_snapshot_match=True)
    after=[q.read_bytes() for q in files]
    need(before==after,'r16_read_only_files')
    return dict(genesis_bytes=before[0].decode(),ledger_bytes=before[1].decode(),
        snapshot_bytes=before[2].decode(),native_recovered_bytes=raw(state).decode(),
        native_recover_returned=True,raw_files_unchanged=True,
        native_ledger_commit_count=store.ledger_commit_count(),
        snapshot_validation_errors=validate_adapter_store_state(json.loads(before[2])))

def observe(parent,prior,data,contract,mission,mode,work):
    plan,rc,ad,act,m=sources(parent,prior,data,contract,mission)
    before=raw([plan,rc,ad,act,m])
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r16_host_forbidden')) as host:
        try:
            build_initial_act_state(act_id='r21-r16/'+mode,plan_state=plan,
                plan_activation_receipt=act['receipt'],now_ms=380000)
        except ValueError as ex:
            obstruction=str(ex)
        else:raise ValueError('r16_effect_only_boundary_missing')
        need(obstruction=='source_plan_not_effect_candidate','r16_effect_route_obstruction')
        clean=capture_store(ad,Path(work)/'clean',False)
        changed=capture_store(ad,Path(work)/'changed',True)
        host.assert_not_called()
    need(raw([plan,rc,ad,act,m])==before,'r16_source_immutable')
    return dict(schema='r16-readonly-native-observation-v1',mode=mode,
        parent_roots=roots(data),prior_roots=roots(prior),plan_digest=plan['plan_state_digest'],
        compiler_receipt_digest=rc['next_cycle_compiler_receipt_digest'],
        activation_digest=act['receipt']['plan_activation_receipt_digest'],
        mission_cycle_digest=m['mission_cycle_state_digest'],cycle_index=m['cycle_index'],
        observation_targets=[dict(step_id=q['step_id'],step_digest=q['step_digest'],
            expected_observation_digest=q['expected_observation_digest'],
            verification_criterion_digest=q['verification_criterion_digest']) for q in plan['steps']],
        act_constructor_obstruction=obstruction,clean=clean,changed=changed,
        challenge='isolated_snapshot_record_count_changed_digest_field_retained',
        authority=False,execution_permission=False,host_invoked=False,new_mission_event=False)

def verify(parent,prior,data,contract,mission,obs):
    # Separately reconstruct the single-commit state from genesis and the actual
    # captured ledger. Do not trust returned PASS flags or snapshot digest fields.
    plan,rc,ad,act,m=sources(parent,prior,data,contract,mission)
    need(obs['schema']=='r16-readonly-native-observation-v1' and obs['mode'] in ('sequential','batch','seed','direct') and
         obs['parent_roots']==roots(data) and obs['prior_roots']==roots(prior) and
         obs['plan_digest']==plan['plan_state_digest'] and obs['compiler_receipt_digest']==rc['next_cycle_compiler_receipt_digest'] and
         obs['activation_digest']==act['receipt']['plan_activation_receipt_digest'] and
         obs['mission_cycle_digest']==m['mission_cycle_state_digest'] and obs['cycle_index']==2 and
         obs['observation_targets']==[dict(step_id=q['step_id'],step_digest=q['step_digest'],
             expected_observation_digest=q['expected_observation_digest'],verification_criterion_digest=q['verification_criterion_digest']) for q in plan['steps']] and
         obs['act_constructor_obstruction']=='source_plan_not_effect_candidate' and
         obs['challenge']=='isolated_snapshot_record_count_changed_digest_field_retained' and
         not any(obs[k] for k in ('authority','execution_permission','host_invoked','new_mission_event')),'r16_observation_binding')
    results=[]
    for name in ('clean','changed'):
        x=obs[name];g=json.loads(x['genesis_bytes']);rows=[json.loads(q) for q in x['ledger_bytes'].splitlines()]
        snap=json.loads(x['snapshot_bytes']);returned=json.loads(x['native_recovered_bytes'])
        need(x['genesis_bytes'].encode()==raw(g) and x['ledger_bytes'].encode()==b''.join(raw(q) for q in rows) and
             x['snapshot_bytes'].encode()==raw(snap) and x['native_recovered_bytes'].encode()==raw(returned) and
             g==ad['genesis'] and rows==ad['ledger'] and len(rows)==1 and not validate_adapter_store_state(g) and
             g['committed_records']==0 and x['native_ledger_commit_count']==1 and
             x['native_recover_returned'] is True and x['raw_files_unchanged'] is True,'r16_captured_ledger')
        row=rows[0]
        need(row['version']==STORE_COMMIT_VERSION and row['commit_index']==1 and
             row['predecessor_commit_digest']=='' and row['predecessor_state_digest']==g['adapter_store_state_digest'] and
             row['adapter_store_commit_digest']==adapter_store_commit_digest(row) and row['compiler_receipt']==rc,
             'r16_commit_identity')
        fields=('replan_phase_receipt_digest','next_plan_activation_receipt_digest','next_plan_basis_digest',
                'compiled_plan_state_digest','compiled_plan_basis_digest','next_cycle_compiler_receipt_digest')
        expected=dict(g,committed_records=1,updated_at_ms=rc['issued_at_ms'],
            consumed_replan_receipt_digests=[rc['replan_phase_receipt_digest']],
            consumed_next_plan_basis_digests=[rc['next_plan_basis_digest']],
            compiler_receipt_digests=[rc['next_cycle_compiler_receipt_digest']],records=[{k:rc[k] for k in fields}])
        expected['adapter_store_state_digest']=adapter_store_state_digest(expected)
        need(expected==returned==ad['snapshot'] and not validate_adapter_store_state(expected) and
             row['result_state_digest']==expected['adapter_store_state_digest'],'r16_independent_return_state')
        expected_snapshot=deepcopy(expected)
        if name=='changed':expected_snapshot['committed_records']+=1
        need(snap==expected_snapshot and snap['adapter_store_state_digest']==expected['adapter_store_state_digest'] and
             x['snapshot_validation_errors']==validate_adapter_store_state(snap),'r16_exact_challenge')
        exact=x['snapshot_bytes'].encode()==raw(expected)
        digest_exact=snap['adapter_store_state_digest']==adapter_store_state_digest(snap)
        need(exact==digest_exact==(name=='clean') and bool(x['snapshot_validation_errors'])==(name=='changed'),
             'r16_snapshot_verdict')
        results.append(dict(case=name,raw_snapshot_sha256=sha(x['snapshot_bytes'].encode()),
            recovered_sha256=sha(x['native_recovered_bytes'].encode()),ledger_sha256=sha(x['ledger_bytes'].encode()),
            native_recovery_returned=True,snapshot_bytes_exact=exact,snapshot_digest_valid=digest_exact,
            local_verdict='PASSED' if exact else 'FAILED',counterexample=(not exact)))
    return dict(schema='r16-readonly-verification-v1',observation_pin=sha(raw(obs)),results=results,
        native_recovery_return_state_correct=True,native_snapshot_byte_check_insufficient=True,
        effect_route_obstruction_retained=True,verification_scope='two isolated single-commit adapter copies',
        authority=False,execution_permission=False,native_effect_verify_receipt=False)

def learn(parent,prior,data,contract,mission,obs,ver):
    expected=verify(parent,prior,data,contract,mission,obs)
    need(raw(expected)==raw(ver),'r16_verification_exact_binding')
    chart='r21-r16/'+obs['mode'];state=epistemic.build_initial_belief_state(
        contract=contract,mission_state=mission,chart_id=chart,now_ms=380000)
    genesis=deepcopy(state);events=[]
    propositions={
        'clean':'Clean isolated snapshot equals reconstructed native ledger state',
        'changed':'Native recovery return establishes exact bytes of challenged snapshot'}
    # Scope each claim to its experiment; no assertion of global truth.
    for i,q in enumerate(ver['results'],1):
        claim=q['case'];p=epistemic.build_observation(contract=contract,mission_state=mission,
            observation_id=chart+'/'+claim,chart_id=chart,claim_id=claim,proposition=propositions[claim],
            relation='supports' if q['snapshot_bytes_exact'] else 'opposes',
            source_id=chart+'/actual-native-recovery/'+claim,source_kind='isolated_runtime',
            raw_artifact_digest=q['raw_snapshot_sha256'],
            provenance_digests=[ver['observation_pin'],q['ledger_sha256'],q['recovered_sha256']],
            observed_at_ms=380000+i,valid_until_ms=390000,confidence=1.0,inference_rule_digest=dg(ver))
        result=epistemic.apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=p)
        need(result['status']=='APPLIED','r16_native_epistemic_update')
        events.append(dict(observation=p,result=result));state=result['result_state']
    need(not epistemic.validate_belief_state(state,contract,mission) and state['revision']==2 and
         state['claims']['clean']['status']=='observed_positive' and state['claims']['changed']['status']=='observed_negative' and
         not any(state['non_authority'].values()),'r16_epistemic_scope')
    again=epistemic.apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(again['status']=='REPLAYED' and again['result_state']==state,'r16_epistemic_replay')
    belief=dict(genesis=genesis,events=events,snapshot=state,replay_exact=True)
    old=json.loads(parent['learn'])['snapshot']
    counter=[q for q in ver['results'] if q['counterexample']]
    need(len(counter)==1 and counter[0]['local_verdict']=='FAILED','r16_learning_counterevidence')
    candidate=dict(schema='r16-future-only-readonly-learning-v1',
        source_verification_pin=sha(raw(ver)),source_belief_pin=sha(raw(belief)),
        source_observation_pin=sha(raw(obs)),historical_learn_state_digest=old['learn_state_digest'],
        historical_learning_delta_digest=old['learning_delta_digest'],
        historical_verify_digest=old['source_verify_state_digest'],
        counterevidence_sha256=[q['raw_snapshot_sha256'] for q in counter],
        proposal=dict(kind='repair',target_scope='observation_policy',
            condition='native_recovery_return_is_not_snapshot_byte_verification',
            required_checks=['canonical_snapshot_bytes_equal_reconstructed_state','snapshot_digest_recomputed'],
            reject_on_mismatch=True,retain_counterevidence=True,retain_effect_route_obstruction=True),
        active_from_cycle=obs['cycle_index']+1,future_only=True,active_now=False,
        past_records_changed=False,current_cycle_changed=False,execution_permission=False,
        authority=False,native_learn_receipt=False)
    return belief,candidate

def build(bridges,chain,s15,p15,expected15,contract,mission,mode,store,work):
    a,b=bridges;need(a.pin!=b.pin and a.owner is b.owner and a.port is b.port,'r16_shared_generation')
    with current(a.owner,a.port) as (history,_,__):
        entries={};docs={}
        for i,bridge in enumerate(bridges):
            data=read_r15(bridge,chain,s15,p15,expected15)
            prior=read_r13(bridge,*chain[:7]);parent=read_r12(bridge,*chain[:4],R12_WITNESS)
            binding,_,_,_=inputs(bridge)
            obs=observe(parent,prior,data,contract,mission,mode,Path(work)/str(i))
            ver=verify(parent,prior,data,contract,mission,obs)
            belief,candidate=learn(parent,prior,data,contract,mission,obs,ver)
            product=dict(observation=raw(obs),verification=raw(ver),belief=raw(belief),learning=raw(candidate))
            need(read_r15(bridge,chain,s15,p15,expected15)==data,'r16_parent_reobserve')
            entries[bridge.pin]=dict(binding=binding,parent_product=p15,ancestor_product=chain[8],
                parent_roots=roots(data),roots=roots(product))
            docs.update({bridge.pin+'/'+k:('json',v) for k,v in product.items()})
        need(entries[a.pin]['roots']==entries[b.pin]['roots'] and entries[a.pin]['binding']!=entries[b.pin]['binding'],'r16_distinct_binding')
        original=raw(codec.pack(docs));pins={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,pins);restored=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(restored,k,p['sha256'])==docs[k][1] for k,p in pins.items()),'r16_roundtrip')
        r=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),creation_sha256=sha(history),
            entries=entries,archive=json.loads(compact),archive_sha256=sha(compact),
            original_image_sha256=sha(original),distillation=report,source_bytes=sum(len(v[1]) for v in docs.values()),
            authority=False,execution_permission=False)
        pin=sha(raw(r));need(persist(store,r)==pin,'r16_persist')
        return pin,r

def read_product(bridge,chain,s15,p15,expected15,contract,mission,store,pin,expected):
    with current(bridge.owner,bridge.port) as (history,_,__):
        data=read_r15(bridge,chain,s15,p15,expected15);binding,_,_,_=inputs(bridge)
        prior=read_r13(bridge,*chain[:7]);parent=read_r12(bridge,*chain[:4],R12_WITNESS)
        r=manifest_bytes(store,pin)
        need(r['schema']==SCHEMA and not r['authority'] and not r['execution_permission'],'r16_schema')
        lines=history.splitlines();pos=[i for i,x in enumerate(lines) if sha(x)==r['creation_tip']]
        need(len(pos)==1 and sha(b'\n'.join(lines[:pos[0]+1])+b'\n')==r['creation_sha256'],'r16_creation_lineage')
        need(bridge.pin in r['entries'],'r16_binding_missing')
        e=r['entries'][bridge.pin]
        need(e['binding']==binding and e['parent_product']==p15 and e['ancestor_product']==chain[8] and
             e['parent_roots']==roots(data) and set(e['roots'])=={'observation','verification','belief','learning'} and
             e['roots']['learning']==expected,'r16_entry_binding')
        image=distill.restore(raw(r['archive']),r['archive_sha256'],r['original_image_sha256'])
        product={k:codec.unpack(image,bridge.pin+'/'+k,p) for k,p in e['roots'].items()}
        obs=json.loads(product['observation']);ver=json.loads(product['verification'])
        belief,candidate=learn(parent,prior,data,contract,mission,obs,ver)
        need(raw(belief)==product['belief'] and raw(candidate)==product['learning'],'r16_evidence_binding')
        return product
