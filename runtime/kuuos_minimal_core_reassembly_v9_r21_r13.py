"""R13 scoped retry gate and dual-Wa compiler validation/reobservation.
The learned rule is enforced at this research entry, not all OS entries.
No externally supplied PASS flag can bypass the actual local validation phase.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha1
from unittest.mock import patch
import json
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,manifest_bytes
from runtime.kuuos_minimal_core_reassembly_v9_r21_r10 import organization
from runtime.kuuos_minimal_core_reassembly_v9_r21_r12 import read_product as read_r12
from runtime.kuuos_minimal_core_reassembly_v9_r21_r11 import inputs
from runtime.kuuos_minimal_core_reassembly_v9_r16 import persist
from runtime import kuuos_plan_os_dual_wa_compiler_v0_4_candidate as compiler
from bound_archive import Held,Missing,need,seal,sha
from research.minimal_core.r23 import memory_image as codec
from research.minimal_core.memoryos import distill_history as distill

SCHEMA='r21-r13-qualified-repair-v1'
R12_WITNESS='ee3eb62cf8ceb6f02a5bd521d3c88281f146e517a3abf4b4ec50bca8f31efb87'
OLD_BLOB='298b51bd691ed29abec083d418f5844804f2ea7b'
NEW_BLOB='a5179e46cab616205121acb30b14a78bea63adf9'
def raw(v):return seal(v)+b'\n'
def dg(v):return sha(seal(v))
def gitblob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def gate(parent,candidate):
    if candidate==OLD_BLOB:raise Held('HOLD:unmodified_compiler_retry')
    if candidate!=NEW_BLOB:raise Held('HOLD:unvalidated_compiler_identity')
    need(gitblob(Path(compiler.__file__).read_bytes())==candidate,'r13_actual_candidate_blob')
    need(sha(parent['witness'])==R12_WITNESS,'r13_fixed_parent_witness')
    f=json.loads(parent['feedback'])['projection'];p=f['proposal']
    l=json.loads(parent['learn'])['snapshot'];w=json.loads(parent['witness'])
    o=json.loads(parent['observation'])
    need(p['avoid_unmodified_retry'] is True and p['observed_obstruction_persists'] is True and
         p['prerequisite']=='new_compatible_compiler_candidate_and_separate_validation' and
         p['observation_request']=='recheck_only_after_compiler_compatibility_change' and
         f['fresh_diagnostic']==o and f['fresh_diagnostic_sha256']==dg(o) and
         l['learning_delta']['after_candidate_digest']==dg(p) and
         l['learning_delta']['change_rationale_digest']==dg(f) and
         w['replan']['genesis']['source_learning_delta']==l['learning_delta'] and
         not p['active_now'] and not p['execution_permission'],'r13_learned_gate')
    return dict(candidate_blob=candidate,previous_compiler_blob=OLD_BLOB,
        parent_roots={k:sha(z) for k,z in parent.items()},learned_request=dg(p),
        learned_delta=l['learning_delta_digest'],original_diagnostic=sha(parent['observation']))

def validate_result(parent,previous,oldwa,result,store_root):
    """Separate native constructor/store replay, not candidate self-attestation."""
    from runtime.kuuos_plan_os_state_v0_1 import build_initial_plan_state,validate_plan_state
    from runtime.kuuos_plan_os_store_v0_1 import PlanStore
    from runtime.kuuos_plan_os_next_cycle_types_v0_3 import next_plan_activation_receipt_digest
    from runtime.kuuos_decision_os_wa_types_v0_3 import wa_activation_receipt_digest
    w=json.loads(parent['witness']);rp=w['replan']['snapshot'];wa=w['wa']['snapshot']
    a=result['historical_activation'];b=result['successor_wa_activation'];trace=result['plan_trace']
    need(result['schema']=='r13-dual-wa-compiler-candidate-v1' and
         result['route_projection_compatible'] is True and
         result['previous_plan_digest']==previous['plan_state_digest'] and
         result['old_wa_digest']==oldwa['wa_state_digest'] and
         result['new_wa_digest']==wa['wa_state_digest'] and
         result['replan_digest']==rp['replan_state_digest'] and
         result['selected_candidate_id']==rp['selected_candidate_id'] and
         result['materialization']==w['raw_materialized_steps'] and
         not any(result[k] for k in ('canonical_compiler_receipt_issued','single_use_consumption_certified',
         'plan_phase_activation_issued','execution_permission','authority')),'r13_separate_source_validation')
    need(a['next_plan_activation_receipt_digest']==next_plan_activation_receipt_digest(a) and
         b['wa_activation_receipt_digest']==wa_activation_receipt_digest(b) and
         a['source_wa_state_digest']==oldwa['wa_state_digest'] and
         a['current_plan_state_digest']==previous['plan_state_digest'] and
         b['wa_state_digest']==wa['wa_state_digest'] and
         b['replan_receipt_digest']==a['next_plan_activation_receipt_digest'] and
         a['next_plan_basis_digest']==b['next_plan_basis_digest']==rp['next_plan_basis_digest'],
         'r13_separate_activation_validation')
    g=trace['genesis']
    expected=build_initial_plan_state(plan_id=g['plan_id'],source_wa_state=wa,
        replan_activation_receipt=b,plan_budget=g['plan_budget'],maximum_step_risk=g['maximum_step_risk'],
        now_ms=g['updated_at_ms'])
    need(expected==g and g['route']=='OBSERVATION_PLAN','r13_separate_genesis_validation')
    store=PlanStore(store_root);store.initialize(expected)
    for i,e in enumerate(trace['events'],1):
        v=store.apply(e);need(v['status']=='APPLIED' and store.ledger_commit_count()==i,'r13_separate_plan_event:'+str(i))
    plan=store.recover()
    need(plan==trace['snapshot'] and not validate_plan_state(plan) and plan['current_phase']=='commit' and
         plan['route']=='OBSERVATION_PLAN' and plan['steps']==w['plan']['snapshot']['steps'] and
         all(not x['effectful'] for x in plan['steps']) and
         plan['replan_receipt_digest']==a['next_plan_activation_receipt_digest'] and
         plan['next_plan_basis_digest']==rp['next_plan_basis_digest'] and
         plan['source_wa_state_digest']==wa['wa_state_digest'],'r13_separate_plan_validation')
    genesis=store.genesis_path.read_bytes();ledger=store.ledger_path.read_bytes();snapshot=store.snapshot_path.read_bytes()
    need(genesis==raw(g) and snapshot==raw(plan),'r13_native_bytes')
    return dict(schema='r13-local-separate-validation-v1',result_sha256=dg(result),
        genesis_sha256=sha(genesis),ledger_sha256=sha(ledger),snapshot_sha256=sha(snapshot),
        native_plan_commits=len(trace['events']),source_roles_valid=True,route_compatible=True,
        independent_runner_certified=False,authority=False,execution_permission=False),ledger

def run_candidate(parent,candidate,previous,oldwa,root):
    # Gate precedes either native invocation. There is no generic callable
    # accepted from the user or arbitrary changed source execution path.
    request=gate(parent,candidate)
    root=Path(root);root.mkdir(parents=True,exist_ok=False)
    preflight=compiler.compile_candidate(parent,previous,oldwa,root/'preflight')
    validation,ledger=validate_result(parent,previous,oldwa,preflight,root/'validation')
    validation.update(request=request)
    # No externally supplied receipt or success flag. Only this actual completed
    # validation permits a second scoped read-only invocation.
    need(validation['route_compatible'] and validation['source_roles_valid'] and
         validation['result_sha256']==dg(preflight) and gate(parent,candidate)==request,
         'r13_validation_gate')
    observed=compiler.compile_candidate(parent,previous,oldwa,root/'reobservation')
    need(raw(observed)==raw(preflight) and (root/'reobservation/plan/plan-ledger.jsonl').read_bytes()==ledger,
         'r13_reobservation_exact')
    evidence=dict(schema='r13-qualified-reobservation-v1',request=request,
        validation_sha256=dg(validation),candidate_result_sha256=dg(observed),
        old_obstruction_retained=True,classification='SCOPED_ROUTE_COMPATIBILITY_OBSERVED',
        independent_runner_certified=False,canonical_compiler_repaired=False,
        native_new_mission_cycle_completed=False,authority=False,execution_permission=False)
    return dict(validation=raw(validation),reobservation=raw(evidence),
                compiler=raw(dict(result=observed,ledger=[json.loads(x) for x in ledger.splitlines()])))

def build(bridges,base_loop,r11_store,r11_pin,r12_store,r12_pin,store,work):
    a,b=bridges
    need(a.pin!=b.pin and a.owner is b.owner and a.port is b.port,'r13_shared_generation')
    previous=json.loads(base_loop.upper[-1].snapshot);oldwa=json.loads(base_loop.upper[2].snapshot)
    with current(a.owner,a.port) as (history,_,__):
        entries={};docs={}
        for i,bridge in enumerate((a,b)):
            parent=read_r12(bridge,r11_store,r11_pin,r12_store,r12_pin,R12_WITNESS)
            binding,_,_,_=inputs(bridge)
            data=run_candidate(parent,NEW_BLOB,previous,oldwa,Path(work)/str(i))
            need(read_r12(bridge,r11_store,r11_pin,r12_store,r12_pin,R12_WITNESS)==parent,'r13_parent_reobserve')
            entries[bridge.pin]=dict(binding=binding,parent_product=r12_pin,
                ancestor_product=r11_pin,parent_roots={k:sha(z) for k,z in parent.items()},
                roots={k:sha(z) for k,z in data.items()})
            docs.update({bridge.pin+'/'+k:('json',z) for k,z in data.items()})
        need(entries[a.pin]['roots']==entries[b.pin]['roots'] and
             entries[a.pin]['binding']!=entries[b.pin]['binding'],'r13_distinct_binding')
        image=codec.pack(docs);original=raw(image)
        pins={k:dict(sha256=sha(v[1])) for k,v in docs.items()}
        compact,report=distill.distill(original,pins)
        restored=distill.restore(compact,sha(compact),sha(original))
        need(all(codec.unpack(restored,k,v['sha256'])==docs[k][1] for k,v in pins.items()),'r13_exact_roundtrip')
        record=dict(schema=SCHEMA,creation_tip=sha(history.splitlines()[-1]),creation_sha256=sha(history),
            entries=entries,archive=json.loads(compact),archive_sha256=sha(compact),
            original_image_sha256=sha(original),distillation=report,
            source_bytes=sum(len(v[1]) for v in docs.values()),authority=False,execution_permission=False)
        pin=sha(raw(record));need(persist(store,record)==pin,'r13_persist')
        return pin,record

def read_product(bridge,r11_store,r11_pin,r12_store,r12_pin,store,pin,expected_compiler):
    with current(bridge.owner,bridge.port) as (history,_,__):
        parent=read_r12(bridge,r11_store,r11_pin,r12_store,r12_pin,R12_WITNESS)
        request=gate(parent,NEW_BLOB)
        binding,_,_,_=inputs(bridge)
        r=manifest_bytes(store,pin)
        need(r['schema']==SCHEMA and r['authority'] is False and r['execution_permission'] is False,'r13_schema')
        lines=history.splitlines();pos=[i for i,x in enumerate(lines) if sha(x)==r['creation_tip']]
        need(len(pos)==1 and sha(b'\n'.join(lines[:pos[0]+1])+b'\n')==r['creation_sha256'],'r13_creation_lineage')
        if bridge.pin not in r['entries']:raise Missing('NO_DATA:r13_binding')
        e=r['entries'][bridge.pin]
        need(e['binding']==binding and e['parent_product']==r12_pin and e['ancestor_product']==r11_pin and
             e['parent_roots']=={k:sha(z) for k,z in parent.items()} and
             set(e['roots'])=={'validation','reobservation','compiler'} and
             e['roots']['compiler']==expected_compiler,'r13_entry_binding')
        image=distill.restore(raw(r['archive']),r['archive_sha256'],r['original_image_sha256'])
        data={k:codec.unpack(image,bridge.pin+'/'+k,p) for k,p in e['roots'].items()}
        val,obs,doc=(json.loads(data[k]) for k in ('validation','reobservation','compiler'))
        result=doc['result']
        need(val['request']==obs['request']==request and obs['validation_sha256']==dg(val) and
             val['result_sha256']==obs['candidate_result_sha256']==dg(result) and
             val['ledger_sha256']==sha(b''.join(raw(x) for x in doc['ledger'])) and
             obs['classification']=='SCOPED_ROUTE_COMPATIBILITY_OBSERVED' and
             val['route_compatible'] and val['source_roles_valid'] and
             all(not x['authority'] and not x['execution_permission'] for x in (val,obs,result)),
             'r13_evidence_link')
        return data
