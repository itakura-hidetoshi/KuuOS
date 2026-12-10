"""R21 R20: receipt-bound observation admission and actual reobservation.
Only fixed independently certified R19 data are admitted. Fresh observations
are generated internally on isolated stores; arbitrary caller metadata is
not an input to the epistemic kernel. No production or native LearnOS receipt.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
import json

from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import NonEffectCycleStore,raw,h,pin,FLAGS
from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
    build_observation,apply_observation,validate_belief_state)

RECEIPT_BLOB='9caa017eb2c0506e05b50c32895e58060bdcd139'
RECEIPT_SHA256='ceafb284a9d8d9909bf4bf92efb0c4492ca511d85725d7d748c50615e03b7b08'
RECEIPT_HEAD='45444e1b7f6857183ce6bf06f546c84b9b2478b1'
SCHEMA='r21-r20-evidence-bound-learning-v1'
MEMBERS=('context.json','observations.json','belief.json','learning.json',
         'observation-interface-counterexample.json','challenged-input.json')

class EvidenceHold(ValueError):pass
def need(ok,reason):
    if not ok:raise EvidenceHold(reason)

@dataclass(frozen=True)
class BoundSource:
    endpoint:r19.Endpoint
    receipt:bytes
    selection:bytes
    context:bytes
    observations:bytes
    belief:bytes
    learning:bytes
    counterexample:bytes
    challenged:bytes

def _validate(source):
    need(type(source) is BoundSource and all(type(getattr(source,k)) is bytes for k in
         ('receipt','selection','context','observations','belief','learning','counterexample','challenged')),
         'r20_source_type')
    need(h(source.receipt)==RECEIPT_SHA256 and r19.blob(source.receipt)==RECEIPT_BLOB,
         'r20_independent_receipt_pin')
    rec=json.loads(source.receipt)
    need(rec['status']=='SCOPED_REASSEMBLY_V9_R21_R19_R2_INDEPENDENT_PASS' and
         rec['run_id']=='48183757042' and rec['tested_head']=='7fe28f25b6eb7f7eb8393292c500453045f2ccbf' and
         rec['independent_runner_certified'] is True and rec['observation_input_metadata_counterexamples']==8 and
         rec['observation_input_authenticity_enforced_by_candidate'] is False and len(rec['files'])==118 and
         rec['active_from_cycle']==4 and rec['active_now'] is False and all(rec[k] is False for k in FLAGS),
         'r20_receipt_scope')
    ep=source.endpoint;ctx=r19.context(ep)
    rows=[q for q in rec['bindings'] if (q['mode'],q['manifest'])==(ep.mode,ep.binding)]
    need(len(rows)==1,'r20_binding')
    row=rows[0]
    vals=(source.context,source.observations,source.belief,source.learning,source.counterexample,source.challenged)
    for name,b in zip(MEMBERS,vals,strict=True):
        need(all(rec['files'].get(f'r21-r19-r2-independent-{kind}/{ep.mode}/{ep.binding}/{name}')==h(b)
            for kind in ('normal','optimized')),'r20_member:'+name)
        need(raw(json.loads(b))==b,'r20_noncanonical_member:'+name)
    need(h(source.selection)==row['selection_pin'] and raw(json.loads(source.selection))==source.selection,
         'r20_selection_pin')
    sel=json.loads(source.selection)
    need(sel['candidate']==r19.generate(ep)[-1] and sel['research_only'] is True and
         all(sel[k] is False for k in FLAGS),'r20_selection_scope')
    need(raw(ctx)==source.context and h(source.context)==row['context_pin'] and
         h(source.observations)==row['actual_observations_pin'] and
         h(source.belief)==row['belief_pin'] and h(source.learning)==row['learning_pin'],
         'r20_parent_binding')
    ce=json.loads(source.counterexample)
    need(ce==row['interface_counterexample'] and ce['test_only'] is True and
         ce['fabricated_metadata_not_observed'] is True and ce['candidate_returned'] is True and
         ce['source_metadata_verified_by_candidate'] is False and
         ce['actual_observations_pin']==h(source.observations) and
         ce['challenged_input_pin']==h(source.challenged) and all(ce[k] is False for k in FLAGS),
         'r20_counterexample_binding')
    expected=deepcopy(json.loads(source.observations));expected[0]['event_count']=999;expected[0]['raw_files_unchanged']=False
    need(raw(expected)==source.challenged and source.challenged!=source.observations,
         'r20_counterexample_exact')
    old=json.loads(source.learning);belief=json.loads(source.belief)
    need(old['source_endpoint']==ctx and old['source_observations_pin']==h(source.observations) and
         old['source_belief_pin']==h(source.belief) and old['active_from_cycle']==4 and
         old['future_only'] is True and old['active_now'] is False and
         all(old[k] is False and belief[k] is False for k in FLAGS),'r20_parent_learning_scope')
    return ctx,sel,ce

def load_source(endpoint,receipt,selection,context,observations,belief,learning,counterexample,challenged):
    src=BoundSource(endpoint,receipt,selection,context,observations,belief,learning,counterexample,challenged)
    _validate(src)
    return src

def admit(source,offered):
    """Validate caller bytes against the external observation pin before use."""
    ctx,sel,ce=_validate(source)
    need(type(offered) is bytes and offered==source.observations,'r20_offered_observation_bytes')
    # Never use a caller-supplied parsed object as the source of new beliefs.
    return dict(schema='r20-historical-observation-admission-v1',context_pin=pin(ctx),
        receipt_blob=RECEIPT_BLOB,receipt_sha256=RECEIPT_SHA256,receipt_head=RECEIPT_HEAD,
        historical_observation_pin=h(source.observations),counterexample_pin=h(source.counterexample),
        exact_bytes=True,live_reobservation_required=True,**FLAGS)

def _inputs(source,inputs):
    g=json.loads(source.endpoint.genesis_bytes)
    need(type(inputs) is dict and set(inputs)==set(g['source_roots'])|{'contract','mission'} and
         all(type(v) is bytes for v in inputs.values()) and
         all(h(inputs[k])==v for k,v in g['source_roots'].items()) and
         h(inputs['contract'])==r19.CONTRACT_PIN and h(inputs['mission'])==r19.MISSION_PIN,
         'r20_source_roots')
    return dict(inputs)

def _materialize(root,g,inputs,ledger):
    st=NonEffectCycleStore(root,g,inputs);st.initialize()
    st.l.write_bytes(ledger)
    return st

def _observe(st,operation):
    before=(st.g.read_bytes(),st.l.read_bytes())
    try:state=operation()
    except r19.EndpointHold as ex:
        out=dict(accepted=False,reason=str(ex),state_sha256=None,event_count=None)
    else:out=dict(accepted=True,reason='',state_sha256=pin(state),event_count=state['event_count'])
    need((st.g.read_bytes(),st.l.read_bytes())==before,'r20_observation_mutated_store')
    return dict(**out,genesis_sha256=h(before[0]),ledger_sha256=h(before[1]),raw_files_unchanged=True)

def reobserve(source,inputs):
    """Internally construct exact isolated copies and execute genuine recovery.
    No outside writer or external host invocation participates in this scope.
    """
    ctx,sel,ce=_validate(source);data=_inputs(source,inputs)
    ep=source.endpoint;g=json.loads(ep.genesis_bytes)
    prefix=b''.join(ep.ledger_bytes.splitlines(keepends=True)[:5])
    need(h(prefix)==ctx['counterexample_pin'],'r20_prefix_pin')
    with TemporaryDirectory(prefix='r20-evidence-') as tmp:
        root=Path(tmp);st=_materialize(root/'prefix',g,data,prefix)
        first=_observe(st,st.recover)
        second=_observe(st,lambda:r19.recover_strict(st,ep,sel))
        before=st.l.read_bytes();result=r19.append_missing_suffix(st,ep,sel)
        need(result['status']=='APPENDED' and st.g.read_bytes()==ep.genesis_bytes and
             st.l.read_bytes()==ep.ledger_bytes and result['appended_bytes']==len(ep.ledger_bytes)-len(before) and
             result['appended_sha256']==h(ep.ledger_bytes[len(before):]),'r20_append_reobservation')
        # Reopen the durable store; no reuse of the in-memory returned state.
        cold=NonEffectCycleStore(st.root,g,data)
        third=_observe(cold,lambda:r19.recover_strict(cold,ep,sel))
        observed=[dict(case='legacy_prefix',**first),dict(case='strict_prefix',**second),
                  dict(case='restored_endpoint',**third)]
        need(raw(observed)==source.observations,'r20_actual_reobservation_mismatch')
        return raw(observed),dict(before_prefix_sha256=h(before),after_ledger_sha256=h(st.l.read_bytes()),
            appended_bytes=result['appended_bytes'],appended_sha256=result['appended_sha256'],
            terminal_state_sha256=third['state_sha256'],cold_recovered=True,**FLAGS)

def learn(source,inputs,offered):
    """Sole R20 learning entry. Admission and actual reobservation precede
    native epistemic calls. Historical R19 remains immutable and separate.
    """
    admission=admit(source,offered);ctx,_,ce=_validate(source);data=_inputs(source,inputs)
    live,repair=reobserve(source,data)
    contract=json.loads(data['contract']);mission=json.loads(data['mission'])
    historical_belief,historical_learning=r19.new_learning(source.endpoint,contract,mission,json.loads(live))
    need(raw(historical_belief)==source.belief and raw(historical_learning)==source.learning,
         'r20_historical_learning_replay')
    # Actual isolated interface challenge, explicitly not a factual observation
    # about the claimed event count or file mutations.
    fb,fl=r19.new_learning(source.endpoint,contract,mission,json.loads(source.challenged))
    need(pin(fb)==ce['challenged_belief_pin'] and pin(fl)==ce['challenged_learning_pin'] and
         fl['active_now'] is False and all(fl[k] is False for k in FLAGS),'r20_legacy_challenge_reproduction')
    try:admit(source,source.challenged)
    except EvidenceHold as ex:need(str(ex)=='r20_offered_observation_bytes','r20_challenge_reason')
    else:raise EvidenceHold('r20_challenge_admitted')
    verification=dict(schema='r20-scoped-reobservation-verification-v1',
        admission_pin=pin(admission),historical_observation_pin=h(source.observations),
        actual_reobservation_pin=h(live),actual_recovery_observations=3,repair=repair,
        retained_interface_counterexample_pin=h(source.counterexample),challenged_input_pin=h(source.challenged),
        legacy_interface_acceptance_reproduced=True,new_gate_refused=True,
        challenged_metadata_not_observed=True,exact_historical_replay=True,
        scope='fixed independent R19 binding and internally isolated R18 stores',**FLAGS)
    original=json.loads(source.belief)['snapshot'];state=deepcopy(original)
    need(not validate_belief_state(state,contract,mission),'r20_belief_source')
    chart=state['chart_id'];events=[]
    tests=[
        ('reobservation','The internally reobserved recovery record equals the fixed independent record','supports',h(live)),
        ('interface_counterexample','The old learning interface excludes caller-edited observation metadata','opposes',h(source.challenged)),
        ('admission_gate','The new gate refuses the retained modified observation bytes','supports',h(source.challenged))]
    for i,(name,proposition,relation,artifact) in enumerate(tests,1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r20/'+source.endpoint.binding+'/'+name,claim_id='r20-'+name,
            proposition=proposition,relation=relation,source_id=chart+'/r20-isolated-interface-test',
            source_kind='isolated_runtime',raw_artifact_digest=artifact,
            provenance_digests=[RECEIPT_SHA256,pin(verification),h(source.learning)],
            observed_at_ms=440000+i,valid_until_ms=450000,confidence=1.0,inference_rule_digest=pin(admission))
        result=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=obs)
        need(result['status']=='APPLIED','r20_native_update')
        events.append(dict(observation=obs,result=result));state=result['result_state']
    replay=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(not validate_belief_state(state,contract,mission) and state['revision']==original['revision']+3 and
         state['observation_history'][:len(original['observation_history'])]==original['observation_history'] and
         replay['status']=='REPLAYED' and replay['result_state']==state and not any(state['non_authority'].values()),
         'r20_native_replay')
    belief=dict(source_belief_pin=pin(original),events=events,snapshot=state,replay_exact=True,**FLAGS)
    learning=dict(schema='r20-future-only-evidence-bound-learning-v1',
        source_endpoint=ctx,source_parent_learning_pin=h(source.learning),
        source_admission_pin=pin(admission),source_verification_pin=pin(verification),source_belief_pin=pin(belief),
        condition='caller_metadata_is_not_authenticated_observation',
        required_checks=['fixed_independent_receipt','exact_observation_bytes','source_roots','actual_isolated_reobservation',
                         'native_learning_replay','counterexample_retention'],
        active_from_cycle=4,future_only=True,active_now=False,past_records_changed=False,
        arbitrary_live_observation_authenticity_proven=False,global_latest_endpoint_proven=False,
        native_learn_receipt=False,**FLAGS)
    return dict(admission=admission,verification=verification,belief=belief,learning=learning)
