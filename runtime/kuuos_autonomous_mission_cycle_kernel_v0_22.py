"""R31: route-aware Native mission kernel candidate, version 0.22.
Preserve v0.21 effect history byte-for-byte; admit a non-effect cycle only
from an independently pinned R30 endpoint and fresh live source evidence.
The first new Native candidate cycle starts at legacy cycle 2, not at
research cycle 5. No retrospective promotion or production authorization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from copy import deepcopy
from pathlib import Path
from tempfile import TemporaryDirectory
import json,shutil
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as legacy
from runtime import kuuos_autonomous_mission_cycle_types_v0_21 as legacy_types
from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as legacy_store
from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as r30
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS
from runtime.kuuos_observation_belief_state_kernel_v0_21 import (
    build_observation,apply_observation,validate_belief_state)

STATE='kuuos_autonomous_mission_cycle_state_v0_22'
EVENT='kuuos_autonomous_mission_cycle_event_v0_22'
EFFECT='LEGACY_EFFECT_CYCLE'
OBSERVATION='OBSERVATION_PLAN'
COMMON={'observe':'verify','verify':'learn','learn':'replan','replan':'plan'}
R30_RECEIPT='2ec0277e6f8f0877b22f13c526fa379c2c62789a8748fbf45347cf2e787093d2'
R30_BLOB='3a9133e232f6735ae82b857d1e55547c9c80e4b9'
R30_AUDIT='6a1edd5a98c20fc46ada635a1d1c623084c99801c55a39cf25c5832c7692698d'
CHECKS=('current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence')
class NativeHold(ValueError):pass
def need(ok,why):
    if not ok:raise NativeHold(why)
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)
def next_phase(route,phase):
    if route==EFFECT:
        graph={'mission':'plan','plan':'act','act':'observe',**COMMON}
    elif route==OBSERVATION:
        graph={'plan':'observe',**COMMON}
    else:raise NativeHold('r31_route')
    need(phase in graph,'r31_phase_for_route')
    return graph[phase]

def fixed(rb,ab):
    need(type(rb) is bytes and h(rb)==R30_RECEIPT and r30.r28.blob(rb)==R30_BLOB,'r31_R30_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R30_FRESH_CYCLE_PERSISTENCE_INDEPENDENT_PASS' and
         r['run_id']=='48512117846' and r['tested_head']=='d94a89ceca6e79f94b735ee1246e9b6d7034ab42' and
         r['R29_independent_receipt_sha256']==r30.RECEIPT and r['independent_runner_certified'] is True and
         r['normal_optimized_exact'] is True and r['exact_sandbox_journals'] is True and
         r['exact_sandbox_qualification'] is True and r['actual_repair_interrupted'] is True and
         r['killed_writers']==9 and r['cold_repairs']==9 and r['cold_reopens']==9 and
         r['idempotent_repairs']==9 and r['independent_journals']==3 and r['independent_research_events']==15 and
         r['renewed_source_qualifications']==3 and r['additional_refusals']==35 and len(r['files'])==44 and
         r['source_cycle_qualification']==4 and r['research_cycle_index']==5 and r['selected_mode']=='sequential' and
         r['cycle5_execution_eligibility']=='HOLD' and r['native_promotion']=='HOLD' and nonauthority(r) and
         all(r[k] is False for k in ('active_now','canonical_mission_kernel_repaired','native_cycle5_activated',
                                    'all_modes_certified','full_integration','formal_descent')),'r31_R30_scope')
    need(type(ab) is bytes and h(ab)==R30_AUDIT and all(
         r['files'].get('r21-r30-independent-'+m+'/independent-live-qualification.json')==h(ab)
         for m in ('normal','optimized')),'r31_R30_audit')
    a=json.loads(ab)
    need(type(a) is list and len(a)==3 and raw(a)==ab and all(
         x['cycle5_plan_source_requalified'] is True and x['observation_not_capability'] is True and
         x['source_cycle_qualification']==4 and x['research_cycle_index']==5 and
         x['cycle5_execution_eligibility']=='HOLD' and nonauthority(x) for x in a),'r31_R30_domain')
    rows={x['source_plan_pin']:x for x in a};need(len(rows)==3,'r31_R30_distinct')
    return rows

def apply_legacy(contract,mission,state,event):
    """Exact v0.21 semantics, never use this pure function as authority to act."""
    if event.get('mission_cycle_event_digest') not in state.get('processed_event_digests',[]):
        need(next_phase(EFFECT,state['current_phase'])==event.get('to_phase'),'r31_legacy_phase')
    return legacy.apply_mission_cycle_event(contract=contract,mission_state=mission,cycle_state=state,event=event)

def replay_legacy(contract,mission,initial,commits):
    """Replay the original Native commits, not a conversion of research events."""
    need(type(commits) is list and len(commits)==13 and initial['event_count']==0 and
         not legacy.validate_mission_cycle_state(initial,contract,mission) and
         initial['mission_cycle_state_digest']==commits[0]['source_state_digest'],'r31_legacy_initial')
    state=deepcopy(initial)
    for row in commits:
        need(not legacy_store._validate_store_commit(row) and row['mission_id']==contract['mission_id'] and
             row['contract_digest']==contract['mission_contract_digest'] and
             row['source_state_digest']==state['mission_cycle_state_digest'] and
             row['event_digest']==row['event']['mission_cycle_event_digest'],'r31_legacy_commit')
        result=apply_legacy(contract,row['mission_state'],state,row['event'])
        need(result['status']=='APPLIED' and result['result_state_digest']==row['result_state_digest'] and
             raw(result['mission_usage_delta'])==raw(row['mission_usage_delta']),'r31_legacy_usage')
        state=result['result_state']
    need(state['cycle_index']==2 and state['event_count']==13 and state['current_phase']=='plan',
         'r31_legacy_endpoint')
    return state

def _snapshot(st):
    row,full=r30.validate(st.cert)
    with st._locked():
        need(st._observe(full)==full,'r31_source_not_exact')
        return {k:(st.root/k).read_bytes() for k in (*r30.ORDER,r30.LOCK)}
def _read(root):
    return {k:(root/k).read_bytes() if (root/k).is_file() else None for k in (*r30.ORDER,r30.LOCK)}
def _pins(x):return {k:h(v) if v is not None else None for k,v in x.items()}

def observe(journal):
    """Actual new isolated R30 observations, never consume a saved verdict."""
    source=_snapshot(journal);full={k:source[k] for k in r30.ORDER}
    prefix=full['events.jsonl'][:len(full['events.jsonl'])//2]
    divergent=bytes([full['events.jsonl'][0]^1])+full['events.jsonl'][1:]
    expected_prefix=dict(source,**{'events.jsonl':prefix,'state.json':None})
    expected_bad=dict(source,**{'events.jsonl':divergent})
    expected_order=dict(source,**{'genesis.json':full['genesis.json'][:-1]})
    samples=[]
    with TemporaryDirectory(prefix='r31-native-observation-') as t:
        for label,setup,trials in (
            ('exact_prefix',expected_prefix,[('recover',False,False,'r30_incomplete_endpoint'),
                  ('repair',True,True,''),('reobserve',False,True,'')]),
            ('same_length_divergence',expected_bad,[('recover',False,False,'r30_nonprefix:events.jsonl'),
                  ('repair',True,False,'r30_nonprefix:events.jsonl')]),
            ('out_of_order',expected_order,[('repair',True,False,'r30_surface_order:events.jsonl')])):
            root=Path(t)/label;shutil.copytree(journal.root,root)
            for name,v in setup.items():
                if v is None:(root/name).unlink()
                elif v!=source[name]:(root/name).write_bytes(v)
            st=r30.Store(root,journal.cert)
            for operation,repair,ok,reason in trials:
                before=_read(root);result=None;error=''
                try:result=st.recover(repair=repair)
                except ValueError as exc:error=str(exc)
                after=_read(root)
                need((result is not None) is ok and error==reason,'r31_observed_verdict:'+label+':'+operation)
                if ok:
                    counts={k:len(full[k])-len(before[k] or b'') for k in r30.ORDER}
                    need(after==source and result['surface_pins']==_pins(full) and
                         result['appended_bytes']==counts and result['current_eligibility']=='HOLD' and
                         result['historical_only'] is True and nonauthority(result) and
                         result['status']==('APPENDED' if repair else 'RECOVERED'),'r31_exact_recovery')
                else:need(after==before,'r31_refusal_mutation')
                samples.append(dict(case=label,operation=operation,before=_pins(before),after=_pins(after),
                    accepted=ok,reason=error,result=result,**FLAGS))
    need(_snapshot(journal)==source and len(samples)==6,'r31_source_changed')
    return samples

def verify(samples,qualification,row):
    need([(x['case'],x['operation'],x['accepted']) for x in samples]==[
         ('exact_prefix','recover',False),('exact_prefix','repair',True),('exact_prefix','reobserve',True),
         ('same_length_divergence','recover',False),('same_length_divergence','repair',False),
         ('out_of_order','repair',False)] and all(nonauthority(x) for x in samples),'r31_sample_domain')
    l=row['events'][2]['payload']['learning']
    need(l['required_checks']==list(CHECKS) and l['active_from_cycle']==5 and l['future_only'] is True and
         l['active_now'] is False and qualification['cycle5_execution_eligibility']=='HOLD',
         'r31_learning_source')
    return dict(verdict='passed',observations_pin=pin(samples),qualification_pin=pin(qualification),
        applied_learning_pin=pin(l),checks=list(CHECKS),checks_observed=True,
        refused_observation_pins=[pin(x) for x in samples if not x['accepted']],
        exact_suffix_observation_pin=pin(samples[1]),terminal_observation_pin=pin(samples[2]),**FLAGS)

def learn(row,verification,samples,contract,mission,scope,p):
    parent=row['events'][2]['payload']['belief'];original=parent['snapshot'];state=deepcopy(original)
    need(not validate_belief_state(state,contract,mission) and state['revision']==13,'r31_belief_source')
    chart=state['chart_id'];start=state['updated_at_ms'];events=[]
    for i,(key,prop,rel,source) in enumerate((
        ('suffix','The certified R30 journal can be recovered by appending its exact missing ordered suffix','supports',samples[1]),
        ('length','Equal ledger length is sufficient for the certified R30 journal endpoint','opposes',samples[3]),
        ('order','A later R30 journal surface may precede completion of its required predecessor','opposes',samples[5])),1):
        obs=build_observation(contract=contract,mission_state=mission,chart_id=chart,
            observation_id=chart+'/r31/'+p+'/'+key,claim_id='r31-'+key,proposition=prop,relation=rel,
            source_id=chart+'/r31-isolated-native-journal',source_kind='isolated_runtime',
            raw_artifact_digest=pin(source),provenance_digests=[R30_RECEIPT,pin(parent),pin(verification),scope],
            observed_at_ms=start+i,valid_until_ms=start+1000,confidence=1.0,inference_rule_digest=pin(verification))
        z=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=obs)
        need(z['status']=='APPLIED','r31_belief_apply');state=z['result_state'];events.append(dict(observation=obs,result=z))
    again=apply_observation(contract=contract,mission_state=mission,belief_state=state,observation=events[-1]['observation'])
    need(again['status']=='REPLAYED' and again['result_state']==state and state['revision']==16 and
         not validate_belief_state(state,contract,mission) and not any(state['non_authority'].values()) and
         state['observation_history'][:len(original['observation_history'])]==original['observation_history'],
         'r31_belief_replay')
    return dict(source_belief_pin=pin(parent),events=events,snapshot=state,replay_exact=True,**FLAGS)

def state_pin(st):return legacy_types.state_digest(st)
def event_pin(ev):return legacy_types.event_digest(ev)
def _sealed(st):
    st=dict(st,mission_cycle_state_digest='');st['mission_cycle_state_digest']=state_pin(st);return st

def _initial(anchor,commit_pin,qualification,row,contract,mission):
    plan=row['events'][4]['payload'];g=row['genesis'];l=row['events'][2]['payload']['learning']
    need(qualification['next_plan_pin']==pin(plan) and plan['route']==OBSERVATION and
         plan['requires_fresh_qualification'] is True and plan['active_now'] is False and
         g['native_anchor_pin']==pin(anchor),'r31_plan_binding')
    return _sealed(dict(version=STATE,mission_id=contract['mission_id'],lineage_id=contract['lineage_id'],
        contract_digest=contract['mission_contract_digest'],mission_state_digest=mission['mission_state_digest'],
        route=OBSERVATION,legacy_anchor_digest=anchor['mission_cycle_state_digest'],
        legacy_commit_chain_pin=commit_pin,legacy_event_count=13,legacy_completed_cycles=2,
        source_plan_pin=g['source_plan_pin'],source_scope_pin=g['scope_pin'],
        source_qualification_pin=pin(qualification),source_research_terminal_pin=pin(row['state']),
        current_plan_pin=pin(plan),pending_learning_pin=pin(l),consumed_learning_pin=None,
        cycle_index=2,completed_cycles=2,event_count=13,phase_index=13,current_phase='plan',
        research_cycle_index=5,extension_event_count=0,last_extension_event_digest=None,
        artifact_digests={'plan':pin(plan)},active_learning_pin=None,
        historical_cumulative_cost=anchor['cumulative_cost'],accounted_effect_cost=0.0,
        compute_cost_metered=False,non_authority=legacy_types.copy_non_authority(),**FLAGS))

def _fold(initial,payloads,offered=None):
    """Private deterministic fold. It is not a caller-payload admission API."""
    need(len(payloads)==5 and initial['version']==STATE and initial['route']==OBSERVATION and
         initial['mission_cycle_state_digest']==state_pin(initial) and initial['current_phase']=='plan' and
         initial['event_count']==13 and initial['extension_event_count']==0,'r31_fold_source')
    st=deepcopy(initial);events=[]
    for i,payload in enumerate(payloads):
        phase=next_phase(st['route'],st['current_phase'])
        need(nonauthority(payload) and phase!='act','r31_payload_route')
        if phase=='verify':
            need(payload['verdict']=='passed' and payload['observations_pin']==st['artifact_digests']['observe'] and
                 payload['applied_learning_pin']==st['pending_learning_pin'],'r31_verify_binding')
        if phase=='learn':
            need(payload['learning']['verification_pin']==st['artifact_digests']['verify'] and
                 payload['learning']['future_only'] is True and payload['learning']['active_now'] is False and
                 payload['learning']['active_from_native_cycle']==3 and payload['learning']['active_from_research_cycle']==6,
                 'r31_learn_binding')
        if phase=='replan':need(payload['source_learning_artifact_pin']==st['artifact_digests']['learn'],'r31_replan_binding')
        if phase=='plan':need(payload['source_replan_pin']==st['artifact_digests']['replan'] and
                            payload['requested_native_cycle']==3 and payload['requested_research_cycle']==6 and
                            payload['requires_fresh_qualification'] is True,'r31_plan_binding')
        ev=dict(version=EVENT,mission_id=st['mission_id'],lineage_id=st['lineage_id'],
            contract_digest=st['contract_digest'],source_mission_state_digest=st['mission_state_digest'],
            source_cycle_state_digest=st['mission_cycle_state_digest'],route=OBSERVATION,
            cycle_index=st['cycle_index'],research_cycle_index=st['research_cycle_index'],
            from_phase=st['current_phase'],to_phase=phase,artifact_kind=legacy_types.ARTIFACT_KIND[phase],
            artifact_digest=pin(payload),payload=payload,metadata={'effectful':False},
            event_index=st['event_count']+1,previous_extension_event_digest=st['last_extension_event_digest'],
            non_authority=legacy_types.copy_non_authority(),**FLAGS)
        ev['mission_cycle_event_digest']=event_pin(ev)
        if offered is not None:need(len(offered)==5 and raw(offered[i])==raw(ev),'r31_event_binding')
        st=deepcopy(st);st.update(current_phase=phase,event_count=st['event_count']+1,
            phase_index=st['phase_index']+1,extension_event_count=st['extension_event_count']+1,
            last_extension_event_digest=ev['mission_cycle_event_digest'])
        st['artifact_digests'][phase]=pin(payload)
        if phase=='verify':st['consumed_learning_pin']=st['pending_learning_pin']
        if phase=='replan':
            st['cycle_index']+=1;st['completed_cycles']+=1;st['research_cycle_index']+=1
        if phase=='plan':
            st['current_plan_pin']=pin(payload);st['pending_learning_pin']=payload['future_learning_pin']
        st=_sealed(st);events.append(ev)
    need(st['cycle_index']==3 and st['completed_cycles']==3 and st['research_cycle_index']==6 and
         st['event_count']==18 and st['current_phase']=='plan' and st['active_learning_pin'] is None,
         'r31_terminal')
    return events,st

def construct(rb,ab,journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin,initial):
    """One isolated v0.22 Native candidate cycle. No supplied observation,
    verification, transition payload, route choice, or reusable ticket.
    Live source and both exact endpoints are reobserved before return.
    """
    rows=fixed(rb,ab);need(type(journal) is r30.Store,'r31_journal_type')
    row,_=r30.validate(journal.cert);p=journal.cert.source_plan_pin
    need(p in rows and h(source.cert.plan)==p,'r31_scope')
    g=row['genesis'];args=(journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin)
    with current(bridge.owner,bridge.port) as (history,_,ready):
        qualification=r30.qualify(*args)
        need(qualification==rows[p],'r31_live_qualification')
        original=_snapshot(journal)
        wbytes=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)['witness']
        need(h(wbytes)==r16.R12_WITNESS,'r31_native_witness')
        w=json.loads(wbytes);contract=json.loads(live.contract);mission=json.loads(live.mission)
        anchor=replay_legacy(contract,mission,initial,w['mission_commits'])
        need(raw(anchor)==source.cert.anchor and anchor==w['mission_snapshot'] and pin(anchor)==g['native_anchor_pin'],
             'r31_native_anchor')
        start=_initial(anchor,pin(w['mission_commits']),qualification,row,contract,mission)
        samples=observe(journal);verification=verify(samples,qualification,row)
        # Observe payload's digest, not a caller-provided verdict.
        observation=dict(samples=samples,**FLAGS)
        verification=dict(verification,observations_pin=pin(observation))
        belief=learn(row,verification,samples,contract,mission,g['scope_pin'],p)
        learning=dict(verification_pin=pin(verification),belief_pin=pin(belief),
            previous_learning_pin=verification['applied_learning_pin'],condition='exact_ordered_surfaces_and_suffix',
            required_checks=list(CHECKS)+['ordered_surface_predecessor'],
            future_only=True,active_now=False,active_from_native_cycle=3,active_from_research_cycle=6,
            past_records_changed=False,native_learn_receipt=False,**FLAGS)
        lp=dict(learning=learning,belief=belief,**FLAGS)
        rp=dict(source_learning_artifact_pin=pin(lp),requested_native_cycle=3,requested_research_cycle=6,
            route=OBSERVATION,future_only=True,active_now=False,**FLAGS)
        plan=dict(source_replan_pin=pin(rp),future_learning_pin=pin(learning),requested_native_cycle=3,
            requested_research_cycle=6,route=OBSERVATION,requires_fresh_qualification=True,
            steps=[dict(step='reobserve',effectful=False,checks=learning['required_checks']),
                   dict(step='verify',effectful=False,depends_on=['reobserve'])],active_now=False,**FLAGS)
        payloads=[observation,verification,lp,rp,plan];events,state=_fold(start,payloads)
        need(_fold(start,payloads,events)==(events,state),'r31_exact_replay')
        after=r30.qualify(*args)
        with current(bridge.owner,bridge.port) as (now,_,fresh):
            need(after==qualification and history==now and ready['cycle']['point']==fresh['cycle']['point'] and
                 _snapshot(journal)==original,'r31_final_reobservation')
        return dict(version=STATE,legacy_anchor=anchor,legacy_commits_pin=pin(w['mission_commits']),
            initial=start,events=events,state=state,new_observations=6,epistemic_updates=3,
            consumed_research_learning_pin=verification['applied_learning_pin'],
            exact_legacy_history=True,legacy_replayed_events=13,new_native_candidate_events=5,
            fresh_source_qualification=True,original_journal_unchanged=True,
            native_promotion='HOLD',production_activation=False,active_now=False,
            formal_descent=False,full_integration=False,**{k:v for k,v in FLAGS.items() if k!='production_activation'})
