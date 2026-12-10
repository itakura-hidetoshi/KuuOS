"""R21 R19 endpoint-bound recovery of the fixed R18 research ledger.
The independent Git receipt is an external fixed evidence anchor, not a
self-issued latest-head claim. Existing R18 source and all evidence remain.
Repair is append-only on isolated research stores; no production authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass
from hashlib import sha1
from copy import deepcopy
import json,os

from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import (
    initial,transition,raw,h,pin,FLAGS)
from runtime.kuuos_minimal_core_reassembly_v9_r21_r14 import (
    unique_eligible,organize_candidates)
from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
    build_observation,apply_observation,validate_belief_state)

RECEIPT_BLOB='8a44731d5164e8fbf101ba59cf64e499d13a2f6e'
RECEIPT_SHA256='e3a0e33a7b5d410c6d705add7e05512cf750dbb56c4ca604a097cf16bc94fcb3'
RECEIPT_HEAD='580312c511142d68cbecc543adbfc786d86b6d8f'
CONTRACT_PIN='2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54'
MISSION_PIN='fa2d64712cde56ed80d20eb5f840e15512618b19d9e7397b6f91a21c265ff0fb'
SCHEMA='r21-r19-fixed-endpoint-recovery-v1'
MODES=('legacy','count_only','certified_endpoint')

class EndpointHold(ValueError):pass
def need(ok,why):
    if not ok:raise EndpointHold(why)
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

@dataclass(frozen=True)
class Endpoint:
    receipt_bytes:bytes
    mode:str
    binding:str
    genesis_bytes:bytes
    ledger_bytes:bytes
    state_bytes:bytes

def _read(path):
    try:return path.read_bytes()
    except OSError as exc:raise EndpointHold('r19_missing_or_unreadable:'+path.name) from exc

def _validate_endpoint(ep):
    need(type(ep) is Endpoint and all(type(x) is bytes for x in
         (ep.receipt_bytes,ep.genesis_bytes,ep.ledger_bytes,ep.state_bytes)),'r19_endpoint_type')
    need(h(ep.receipt_bytes)==RECEIPT_SHA256 and blob(ep.receipt_bytes)==RECEIPT_BLOB,
         'r19_external_receipt_pin')
    r=json.loads(ep.receipt_bytes)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS' and
         r['run_id']=='48169184587' and r['tested_head']=='234ae9d301bcb8e064b8d4b1939be5e659633c77' and
         r['independent_runner_certified'] is True and len(r['files'])==86 and
         r['valid_prefix_rollback_counterexamples']==8 and
         r['durable_latest_endpoint_enforced_by_candidate'] is False and
         r['research_future_cycle4_activated'] is False and
         all(r[k] is False for k in FLAGS),'r19_receipt_scope')
    rows=[q for q in r['bindings'] if (q['mode'],q['manifest'])==(ep.mode,ep.binding)]
    need(len(rows)==1,'r19_external_binding')
    row=rows[0]
    need(row['events']==9 and row['cycle3_verdict']=='passed' and row['cold_restore_exact'] is True and
         row['rollback_counterexample']['fixed_endpoint_match'] is False and
         row['rollback_counterexample']['native_recovery_returned'] is True and
         row['rollback_counterexample']['accepted_event_count']==5 and
         row['rollback_counterexample']['certified_event_count']==9,'r19_parent_counterexample')
    paths={'genesis.json':(ep.genesis_bytes,row['genesis_pin']),
           'events.jsonl':(ep.ledger_bytes,row['ledger_sha256']),
           'state.json':(ep.state_bytes,row['state_sha256'])}
    for file,(data,digest) in paths.items():
        need(h(data)==digest and all(r['files'][f'r21-r18-independent-{kind}/{ep.mode}/{ep.binding}/{file}']==digest
             for kind in ('normal','optimized')),'r19_external_member:'+file)
    g=json.loads(ep.genesis_bytes);s=json.loads(ep.state_bytes)
    need(raw(g)==ep.genesis_bytes and raw(s)==ep.state_bytes and
         g['mode']==ep.mode and g['binding']==ep.binding and
         s['genesis_pin']==row['genesis_pin'] and s['event_count']==9 and
         s['cycle_index']==3 and s['phase']=='replan' and
         s['artifacts']['learn']['active_from_cycle']==4 and s['artifacts']['learn']['active_now'] is False and
         s['active_learning_pin']==g['context']['learning_pin'] and
         all(g[k] is False and s[k] is False for k in FLAGS),'r19_terminal_scope')
    return row,g,s

def load_endpoint(receipt_bytes,mode,binding,genesis_bytes,ledger_bytes,state_bytes):
    ep=Endpoint(receipt_bytes,mode,binding,genesis_bytes,ledger_bytes,state_bytes)
    _validate_endpoint(ep)
    return ep

def context(ep):
    row,g,s=_validate_endpoint(ep)
    return dict(schema=SCHEMA,receipt_blob=RECEIPT_BLOB,receipt_sha256=RECEIPT_SHA256,
        receipt_head=RECEIPT_HEAD,mode=ep.mode,binding=ep.binding,
        genesis_sha256=row['genesis_pin'],ledger_sha256=row['ledger_sha256'],
        state_sha256=row['state_sha256'],event_count=9,last_event=s['last_event'],
        active_learning_pin=s['active_learning_pin'],
        pending_learning_pin=pin(s['artifacts']['learn']),
        counterexample_pin=row['rollback_counterexample']['prefix_sha256'],
        future_only=True,authority=False,execution_permission=False)

def generate(ep):
    c=context(ep)
    result=[]
    for mode in MODES:
        body=dict(context_pin=pin(c),mode=mode)
        result.append(dict(**body,candidate_id=pin(body)))
    return result

def qualify(ep,assessments):
    candidates=generate(ep)
    need([q['candidate_id'] for q in assessments]==[q['candidate_id'] for q in candidates],
         'r19_assessment_domain')
    selected=unique_eligible(assessments)
    org=organize_candidates(context(ep),assessments)
    winner=next(q for q in candidates if q['candidate_id']==selected)
    need(winner['mode']=='certified_endpoint','r19_learning_condition')
    return dict(candidate=winner,organization=org,research_only=True,**FLAGS)

def _expected_fold(store,ep):
    row,g,s=_validate_endpoint(ep)
    need(raw(store.genesis)==ep.genesis_bytes and _read(store.g)==ep.genesis_bytes,
         'r19_local_genesis')
    need(set(store.data)==set(g['source_roots'])|{'contract','mission'} and
         all(h(store.data[k])==v for k,v in g['source_roots'].items()) and
         h(store.data['contract'])==CONTRACT_PIN and h(store.data['mission'])==MISSION_PIN,
         'r19_local_source_roots')
    state=initial(g);seen=set()
    for line in ep.ledger_bytes.splitlines(keepends=True):
        q=json.loads(line)
        need(raw(q)==line and q['event_pin'] not in seen,'r19_certified_record')
        state=transition(g,state,q,store.data);seen.add(q['event_pin'])
    need(len(seen)==9 and raw(state)==ep.state_bytes,'r19_certified_fold')
    return state

def _complete(store,ep,expected):
    need(_read(store.l)==ep.ledger_bytes,'r19_local_endpoint')
    state,events=store._fold()
    need(len(events)==9 and raw(state)==ep.state_bytes and state==expected,
         'r19_local_state')
    return deepcopy(state)

def recover_candidate(store,ep,mode):
    need(mode in MODES,'r19_candidate_mode')
    if mode=='legacy':return store.recover()
    if mode=='count_only':
        with store.locked():
            state,events=store._fold()
            need(len(events)==context(ep)['event_count'],'r19_event_count')
            return deepcopy(state)
    with store.locked():
        expected=_expected_fold(store,ep)
        return _complete(store,ep,expected)

def _selected(ep,selection):
    need(selection['candidate'] in generate(ep) and selection['candidate']['mode']=='certified_endpoint' and
         selection['research_only'] is True and all(selection[k] is False for k in FLAGS),
         'r19_selection_binding')

def recover_strict(store,ep,selection):
    _selected(ep,selection)
    return recover_candidate(store,ep,'certified_endpoint')

def append_missing_suffix(store,ep,selection):
    """Append only missing certified bytes, including a torn exact prefix.
    Divergent bytes, absent source files, or missing fixed evidence HOLD.
    A cooperating writer cannot interleave within the shared R18 flock.
    """
    _selected(ep,selection)
    with store.locked():
        expected=_expected_fold(store,ep)
        before=_read(store.l)
        need(ep.ledger_bytes.startswith(before),'r19_divergent_history')
        suffix=ep.ledger_bytes[len(before):]
        fd=os.open(store.l,os.O_WRONLY|os.O_APPEND)
        try:
            view=memoryview(suffix)
            while view:
                n=os.write(fd,view)
                need(0<n<=len(view),'r19_append_progress')
                view=view[n:]
            os.fsync(fd)
        finally:os.close(fd)
        state=_complete(store,ep,expected)
        return dict(status='APPENDED' if suffix else 'REPLAYED',
            before_sha256=h(before),appended_sha256=h(suffix),appended_bytes=len(suffix),
            ledger_sha256=h(ep.ledger_bytes),state=state,genesis_unchanged=True,
            prefix_retained=True,**FLAGS)

def new_learning(ep,contract,mission,observations):
    """Native epistemic updates on a fork of the retained R18 belief.
    No mission event or production LearnOS receipt is issued.
    """
    _,g,s=_validate_endpoint(ep)
    need(h(raw(contract))==CONTRACT_PIN and h(raw(mission))==MISSION_PIN,'r19_epistemic_source')
    by={q['case']:q for q in observations}
    need(len(observations)==3 and set(by)=={'legacy_prefix','strict_prefix','restored_endpoint'} and
         by['legacy_prefix']['accepted'] is True and
         by['strict_prefix']['accepted'] is False and by['restored_endpoint']['accepted'] is True,
         'r19_observation_domain')
    cp=context(ep)
    need(by['legacy_prefix']['ledger_sha256']==by['strict_prefix']['ledger_sha256']==cp['counterexample_pin'] and
         by['restored_endpoint']['ledger_sha256']==cp['ledger_sha256'],'r19_observed_lineage')
    original=s['artifacts']['learn']['epistemic']['snapshot'];state=deepcopy(original)
    need(not validate_belief_state(state,contract,mission),'r19_belief_source')
    chart=state['chart_id'];events=[]
    for i,q in enumerate(observations,1):
        relation='opposes' if q['case']=='legacy_prefix' else 'supports'
        proposition=('A valid prefix proves the fixed certified endpoint' if q['case']=='legacy_prefix' else
                     'The endpoint-bound policy distinguishes the tested prefix and certified terminal ledger')
        ob=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r19/'+q['case'],claim_id='r19-'+q['case'],
            proposition=proposition,relation=relation,source_id=chart+'/r19-isolated-recovery',
            source_kind='isolated_runtime',raw_artifact_digest=q['ledger_sha256'],
            provenance_digests=[RECEIPT_SHA256,pin(q),cp['pending_learning_pin']],
            observed_at_ms=420000+i,valid_until_ms=430000,confidence=1.0,
            inference_rule_digest=pin(cp))
        result=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=ob)
        need(result['status']=='APPLIED','r19_native_epistemic_update')
        state=result['result_state'];events.append(dict(observation=ob,result=result))
    replay=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(not validate_belief_state(state,contract,mission) and state['revision']==original['revision']+3 and
         state['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
         replay['status']=='REPLAYED' and replay['result_state']==state and
         not any(state['non_authority'].values()),'r19_epistemic_replay')
    belief=dict(source_belief_pin=pin(original),events=events,snapshot=state,replay_exact=True,**FLAGS)
    learning=dict(schema='r19-future-only-endpoint-learning-v1',
        source_endpoint=context(ep),source_observations_pin=pin(observations),source_belief_pin=pin(belief),
        condition='valid_prefix_does_not_establish_certified_endpoint',
        required_checks=['external_receipt_pin','genesis_and_source_roots','full_ledger_bytes','terminal_state_bytes'],
        repair_requires_exact_byte_prefix=True,active_from_cycle=4,future_only=True,active_now=False,
        past_records_changed=False,global_latest_endpoint_proven=False,native_learn_receipt=False,**FLAGS)
    return belief,learning
