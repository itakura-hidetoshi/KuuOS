"""R21 R29: fresh non-effect research cycle from a live qualified R28 endpoint.
Real isolated journal observations, native epistemic update, future-only plan.
No new canonical Native event or action; no caller-supplied observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
import json,shutil
from runtime import kuuos_minimal_core_reassembly_v9_r21_r28 as r28
from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS
from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
    build_observation,apply_observation,validate_belief_state)

PIN='d9b71372268e23fc05b4c915003863647aafd2d438f2119ee8b63366e2bb67af'
BLOB='4acdfe9869d2c469ca4be0e487776af1eb79cb54'
SCHEMA='r21-r29-fresh-non-effect-cycle-v1'
NEXT={'plan':'observe','observe':'verify','verify':'learn','learn':'replan','replan':'plan'}
class CycleHold(ValueError):pass
def need(ok,why):
    if not ok:raise CycleHold(why)
def fixed(rb,ab):
    need(type(rb) is bytes and h(rb)==PIN and r28.blob(rb)==BLOB,'r29_R28_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R28_INDEPENDENT_PASS' and
         r['run_id']=='48504203915' and r['tested_head']=='275068065355b9c44b4004b9bded4b0c0c0d084d' and
         r['R27_independent_receipt_sha256']==r28.PIN and r['independent_runner_certified'] is True and
         r['normal_optimized_exact'] is True and r['exact_sandbox_replay'] is True and
         r['selected_mode']=='sequential' and r['current_worker_qualification_reobserved'] is True and
         r['independent_current_observations']==3 and r['independent_step_chain_events']==30 and
         r['retained_refusals']==17 and r['additional_refusals']==21 and len(r['files'])==20 and
         r['native_promotion']=='HOLD' and all(r[k] is False for k in (
             'all_modes_certified','active_now','native_cycle4_activated','canonical_mission_kernel_repaired',
             'recursive_parent_worker_replay','full_integration','formal_descent',*FLAGS)), 'r29_R28_scope')
    need(type(ab) is bytes and all(r['files'].get('r21-r28-independent-'+m+
         '/independent-observations.json')==h(ab) for m in ('normal','optimized')),'r29_R28_audit')
    a=json.loads(ab)
    need(type(a) is list and raw(a)==ab and len(a)==3 and len({x['plan_pin'] for x in a})==3 and
         all(x['current_eligibility']=='OBSERVED_RESEARCH_ONLY' and x['observation_not_capability'] is True
             and x['native_promotion']=='HOLD' and all(x[k] is False for k in (*FLAGS,'active_now')) for x in a),
         'r29_R28_domain')
    return {x['plan_pin']:x for x in a}

def surfaces(st):
    return {k:(st.root/k).read_bytes() for k in ('genesis.json','events.jsonl','journal.lock')}
def pins(d):return {k:h(v) for k,v in d.items()}
def measured(st,operation,args):
    before=surfaces(st)
    try:
        z=operation(*args)
    except ValueError as ex:
        return dict(before=pins(before),after=pins(surfaces(st)),accepted=False,reason=str(ex),
                    result=None,**FLAGS)
    return dict(before=pins(before),after=pins(surfaces(st)),accepted=True,reason='',
                result=z,**FLAGS)

def capture(store,args):
    """New observations in isolated copies, all under genuine live R24 gate.
    The original journal is never edited. No supplied verdict or sample.
    """
    base=surfaces(store);ledger=store.cert.events
    need(base['events.jsonl']==ledger and len(ledger)>8,'r29_source_ledger')
    cut=len(ledger)//2
    prefix=ledger[:cut]
    divergent=bytes([ledger[0]^1])+ledger[1:]
    need(ledger.startswith(prefix) and prefix!=ledger and not ledger.startswith(divergent)
         and len(divergent)==len(ledger),'r29_challenge_domain')
    obs=[]
    with TemporaryDirectory(prefix='r29-isolated-observation-') as tmp:
        for label,data in (('exact_prefix',prefix),('divergent_same_length',divergent)):
            root=Path(tmp)/label;shutil.copytree(store.root,root)
            st=r24.Store(root,store.cert);st.l.write_bytes(data)
            z=measured(st,st.recover,args);obs.append(dict(case=label,operation='recover',**z))
            z=measured(st,st.complete,args);obs.append(dict(case=label,operation='complete',**z))
            if label=='exact_prefix':
                z=measured(st,st.recover,args);obs.append(dict(case='recovered_prefix',operation='recover',**z))
            else:need(st.l.read_bytes()==divergent,'r29_divergent_mutation')
    need(surfaces(store)==base,'r29_original_changed')
    return obs

def verify(samples,cert,base):
    need([ (x['case'],x['operation']) for x in samples ]==[
        ('exact_prefix','recover'),('exact_prefix','complete'),('recovered_prefix','recover'),
        ('divergent_same_length','recover'),('divergent_same_length','complete')],'r29_sample_domain')
    ledger=cert.events;prefix=ledger[:len(ledger)//2];bad=bytes([ledger[0]^1])+ledger[1:]
    full=pins(base);pp={**full,'events.jsonl':h(prefix)};bp={**full,'events.jsonl':h(bad)}
    state=json.loads(cert.candidate)['state'];verdicts=[]
    for i,(sample,before,after,accept,reason) in enumerate(zip(samples,[pp,pp,full,bp,bp],
           [pp,full,full,bp,bp],[False,True,True,False,False],
           ['r24_incomplete_endpoint','','','r24_nonprefix_ledger','r24_nonprefix_ledger'],strict=True)):
        need(sample['before']==before and sample['after']==after and sample['accepted'] is accept and
             sample['reason']==reason and all(sample[k] is False for k in FLAGS),'r29_measurement_mismatch')
        z=sample['result']
        if accept:
            need(z['state']==state and z['ledger_sha256']==h(ledger) and
                 z['certified_endpoint_exact'] is True and all(z[k] is False for k in (*FLAGS,'active_now')),
                 'r29_recovered_endpoint')
            if i==1:need(z['status']=='APPENDED' and z['before_sha256']==h(prefix) and
                 z['appended_bytes']==len(ledger)-len(prefix) and z['suffix_sha256']==h(ledger[len(prefix):])
                 and z['prefix_retained'] is True,'r29_exact_suffix')
            else:need(z['status']=='RECOVERED','r29_recover_status')
        else:need(z is None,'r29_refusal_result')
        verdicts.append(dict(case=sample['case'],operation=sample['operation'],observation_pin=pin(sample),
                             expected_accepted=accept,verified=True))
    return dict(verdict='passed',observations_pin=pin(samples),results=verdicts,
        divergent_same_length_counterevidence=pin(samples[3]),prefix_counterevidence=pin(samples[0]),
        all_checks_passed=True,**FLAGS)

def epistemic(cert,live,verification,scope,p):
    contract=json.loads(live.contract);mission=json.loads(live.mission)
    fixed_belief=json.loads(cert.belief);original=deepcopy(fixed_belief['snapshot']);state=deepcopy(original)
    need(not validate_belief_state(state,contract,mission) and verification['verdict']=='passed',
         'r29_belief_source')
    chart=state['chart_id'];events=[];start=state['updated_at_ms']
    for i,(name,prop,relation,artifact) in enumerate((
        ('prefix','A proper byte prefix is sufficient for the certified journal endpoint','opposes',verification['prefix_counterevidence']),
        ('suffix','Appending the exact missing suffix recovers this certified endpoint','supports',verification['results'][1]['observation_pin']),
        ('same_count','Equal ledger byte length is sufficient for the certified journal endpoint','opposes',verification['divergent_same_length_counterevidence'])),1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r29/'+p+'/'+name,claim_id='r29-'+name,
            proposition=prop,relation=relation,source_id=chart+'/r29-isolated-journal',
            source_kind='isolated_runtime',raw_artifact_digest=artifact,
            provenance_digests=[PIN,pin(verification),h(cert.belief),pin(scope)],
            observed_at_ms=start+i,valid_until_ms=start+1000,confidence=1.0,
            inference_rule_digest=pin(verification))
        z=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=obs)
        need(z['status']=='APPLIED','r29_epistemic_update');state=z['result_state'];events.append(dict(observation=obs,result=z))
    replay=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(replay['status']=='REPLAYED' and replay['result_state']==state and
         not validate_belief_state(state,contract,mission) and state['revision']==original['revision']+3 and
         state['observation_history'][:len(original['observation_history'])]==original['observation_history']
         and not any(state['non_authority'].values()),'r29_epistemic_replay')
    return dict(source_belief_pin=h(cert.belief),events=events,snapshot=state,replay_exact=True,**FLAGS)

def fold(genesis,payloads,offered=None):
    """Deterministic finite candidate fold, NOT an authentication interface.
    The public constructor derives payloads internally from actual evidence.
    """
    need(len(payloads)==5 and genesis['route']=='OBSERVATION_PLAN' and
         genesis['source_candidate_cycle']==4,'r29_fold_domain')
    st=dict(schema=SCHEMA,genesis_pin=pin(genesis),route='OBSERVATION_PLAN',cycle_index=4,
            phase='plan',event_count=0,last_event_pin=None,artifacts={},active_learning_pin=None,**FLAGS)
    events=[]
    for i,payload in enumerate(payloads):
        phase=NEXT[st['phase']]
        event=dict(schema=SCHEMA,route='OBSERVATION_PLAN',source_state_pin=pin(st),previous=st['last_event_pin'],
                   cycle_index=st['cycle_index'],from_phase=st['phase'],to_phase=phase,
                   payload=payload,**FLAGS)
        event=dict(event,event_pin=pin(event))
        if offered is not None:need(len(offered)==5 and raw(offered[i])==raw(event),'r29_event_binding')
        st=deepcopy(st);st['phase']=phase;st['last_event_pin']=event['event_pin'];st['event_count']+=1
        st['artifacts'][phase]=pin(payload)
        if phase=='plan':st['cycle_index']=5
        events.append(event)
    need(st['phase']=='plan' and st['cycle_index']==5 and st['event_count']==5 and
         st['active_learning_pin'] is None,'r29_terminal')
    return events,st

def construct(rb28,ab28,rb27,ab27,p,store,boundary,bridge,live,ticket,directory,record_pin):
    rows=fixed(rb28,ab28)
    need(type(p) is str and p in rows,'r29_certified_scope')
    args=(boundary,bridge,live,ticket,directory,record_pin)
    with current(bridge.owner,bridge.port) as (history,_,ready):
        before=r28.observe(rb27,ab27,p,store,*args)
        need(before==rows[p],'r29_live_R28_binding')
        cert=boundary._cert;candidate=json.loads(store.cert.candidate);scope=candidate['scope']
        source=surfaces(store)
        genesis=dict(schema=SCHEMA,route='OBSERVATION_PLAN',source_plan_pin=p,
            R28_receipt_pin=PIN,R28_observation_pin=pin(before),scope_pin=pin(scope),
            source_candidate_terminal_pin=pin(candidate['state']),source_candidate_cycle=4,
            native_anchor_pin=before['native_anchor_pin'],native_cycle_index=2,
            predecessor_event_pin=candidate['state']['last_event_pin'],
            learning_source_pin=h(cert.learning),**FLAGS)
        need(candidate['state']['candidate_phase']=='plan' and
             candidate['state']['candidate_cycle_index']==4 and
             candidate['state']['active_learning_pin'] is None,'r29_predecessor')
        samples=capture(store,args);ver=verify(samples,store.cert,source)
        belief=epistemic(cert,live,ver,scope,p)
        learning=dict(schema=SCHEMA,source_verification_pin=pin(ver),source_belief_pin=pin(belief),
            previous_learning_pin=h(cert.learning),condition='exact_certified_endpoint_not_equal_length_or_prefix',
            required_checks=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
                             'append_exact_suffix_only','reobserve_terminal','retain_counterevidence'],
            active_from_cycle=5,future_only=True,active_now=False,past_records_changed=False,
            native_learn_receipt=False,**FLAGS)
        replan=dict(route='OBSERVATION_PLAN',source_learning_pin=pin(learning),
                    requested_research_cycle=5,source_cycle=4,observation_targets=learning['required_checks'],
                    native_promotion='HOLD',future_only=True,active_now=False,**FLAGS)
        plan=dict(route='OBSERVATION_PLAN',requested_research_cycle=5,source_replan_pin=pin(replan),
                  steps=[dict(step='reobserve',effectful=False,checks=learning['required_checks']),
                         dict(step='verify',effectful=False,depends_on=['reobserve'])],
                  active_learning_pin=None,active_now=False,requires_fresh_qualification=True,**FLAGS)
        payloads=[dict(samples=samples),ver,dict(learning=learning,belief=belief),replan,plan]
        events,state=fold(genesis,payloads)
        need(fold(genesis,payloads,events)==(events,state),'r29_replay')
        after=r28.observe(rb27,ab27,p,store,*args)
        with current(bridge.owner,bridge.port) as (now,_,fresh):
            need(now==history and fresh['cycle']['point']==ready['cycle']['point'] and
                 after==before and surfaces(store)==source,'r29_final_reobservation')
        return dict(schema=SCHEMA,genesis=genesis,events=events,state=state,
            new_observation_count=len(samples),epistemic_updates=3,
            original_journal_unchanged=True,current_scope_reobserved=True,
            future_plan_constructed=True,native_promotion='HOLD',native_cycle5_activated=False,
            active_now=False,**FLAGS)
