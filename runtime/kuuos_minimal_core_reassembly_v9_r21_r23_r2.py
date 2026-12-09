"""R21 R23 R2: route-sensitive native-cycle transition candidate.
Preflight correction: distinguish the native plan-basis digest from the
compiled PlanOS state digest and compare final retained bytes to the entry.
Preserve the exact v0.21 native prefix. Replay two actual non-effect cycles
against separately certified evidence and reach a candidate cycle-4 plan.
The new state/event schema is NOT accepted as a canonical native event.
No effects, production activation, migration or authority are issued.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from copy import deepcopy
from pathlib import Path
from tempfile import TemporaryDirectory
import json

from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
from runtime import kuuos_minimal_core_reassembly_v9_r21_r18 as r18
from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
from runtime import kuuos_minimal_core_reassembly_v9_r21_r22 as r22
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS
from runtime.kuuos_plan_os_next_cycle_store_v0_3 import NextCycleAdapterStore
from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import validate_mission_cycle_state
from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import NON_AUTHORITY_FLAGS,NEXT_PHASE

SCHEMA='kuuos_native_non_effect_cycle_v0_22_candidate'
RECEIPT_SHA256='7f93b7b79857ebce156705d93ac77fdff71fed28f1112a136b7d45d25014fc80'
RECEIPT_BLOB='d974713b09677fe79f90f1b5d48e4152aa30f177'
NEXT={'plan':'observe','observe':'verify','verify':'learn','learn':'replan','replan':'plan'}

class CycleHold(ValueError):pass

def need(ok,reason):
    if not ok:raise CycleHold(reason)

def receipt(rb):
    need(type(rb) is bytes and h(rb)==RECEIPT_SHA256 and r19.blob(rb)==RECEIPT_BLOB,
         'r23_R22_independent_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R22_INDEPENDENT_PASS' and
         r['run_id']=='48236527502' and r['tested_head']=='dcbd21649d614faff021e052d487e120e9790e89' and
         r['independent_runner_certified'] is True and r['sandbox_outputs_exact'] is True and
         r['exact_live_replay'] is True and r['independently_reconstructed_plans']==12 and
         r['additional_faults']==48 and len(r['files'])==74 and
         all(r[k] is False for k in ('active_now','native_cycle4_activated','research_cycle4_activated',
             'new_native_mission_event_issued','new_native_learn_receipt_issued',
             'canonical_mission_kernel_repaired','formal_descent','full_integration',*FLAGS)),
         'r23_R22_scope')
    return r

def resolve_route(plan):
    """Only the actual non-effect route can use the new branch.
    The existing effect route is not reimplemented or weakened here.
    """
    need(not r16.validate_plan_state(plan),'r23_plan_state')
    need(plan['route']=='OBSERVATION_PLAN' and len(plan['steps'])==2 and
         {x['step_class'] for x in plan['steps']}=={'observe','verify'} and
         all(x['effectful'] is False for x in plan['steps']),
         'r23_non_effect_route')
    need(NEXT_PHASE['plan']=='act','r23_historical_effect_graph')
    return 'OBSERVATION_PLAN'

def initial(anchor,route,scope,source_plan):
    need(route=='OBSERVATION_PLAN' and anchor['current_phase']=='plan' and
         anchor['cycle_index']==anchor['completed_cycles']==2 and
         anchor['non_authority']==NON_AUTHORITY_FLAGS,'r23_native_anchor')
    return dict(schema=SCHEMA,route=route,anchor_pin=pin(anchor),scope_pin=pin(scope),
        candidate_cycle_index=2,candidate_completed_cycles=anchor['completed_cycles'],
        native_prefix_event_count=anchor['event_count'],candidate_event_count=0,
        candidate_phase='plan',last_event_pin=None,
        current_artifacts={'plan':source_plan},active_learning_pin=None,pending_learning_pin=None,
        history=[],cycle_summaries=[],non_authority=deepcopy(NON_AUTHORITY_FLAGS),
        active_now=False,**FLAGS)

def event_for(state,payload):
    need(state['candidate_phase'] in NEXT and state['candidate_cycle_index'] in (2,3,4),
         'r23_phase')
    e=dict(schema=SCHEMA,route=state['route'],source_state_pin=pin(state),
           previous=state['last_event_pin'],cycle_index=state['candidate_cycle_index'],
           from_phase=state['candidate_phase'],to_phase=NEXT[state['candidate_phase']],
           payload=deepcopy(payload),**FLAGS)
    return dict(e,event_pin=pin(e))

def transition(state,event,expected):
    """The expected payload is internally derived from actual observations
    and authenticated parent artifacts, never supplied by an untrusted caller.
    This pure fold is not a general-purpose authority or storage API.
    """
    need(state['schema']==SCHEMA and state['route']=='OBSERVATION_PLAN' and
         state['non_authority']==NON_AUTHORITY_FLAGS and
         all(state[k] is False for k in FLAGS),'r23_state_scope')
    need(type(event) is dict and event==event_for(state,expected),'r23_event_binding')
    target=event['to_phase'];cycle=state['candidate_cycle_index']
    need(target!='act' and ((target=='plan' and cycle in (3,4)) or
         (target!='plan' and cycle in (2,3))), 'r23_cycle_bound')
    s=deepcopy(state);a=s['current_artifacts']
    if target=='plan':
        need(s['pending_learning_pin'] is not None and expected['active_from_cycle']==cycle and
             expected['learning_pin']==s['pending_learning_pin'],'r23_future_activation')
        # Cycle-4 plan is a candidate only: no active R20 learning or execution.
        s['active_learning_pin']=s['pending_learning_pin'] if cycle==3 else None
        s['pending_learning_pin']=None
        s['current_artifacts']={'plan':pin(expected)}
    else:
        need('act' not in a and (target=='observe' or NEXT[state['candidate_phase']]==target),
             'r23_no_effect_artifact')
        a[target]=pin(expected)
        if target=='replan':
            need(expected['active_from_cycle']==cycle+1 and
                 'learn' in a and expected['learning_event_pin']==state['last_event_pin'],
                 'r23_replan_learning_binding')
            s['pending_learning_pin']=expected['learning_pin']
            s['cycle_summaries'].append(dict(cycle_index=cycle,closed_by_event_pin=event['event_pin'],
                artifacts=deepcopy(a),effect_receipt_present=False))
            s['candidate_completed_cycles']+=1
            s['candidate_cycle_index']+=1
    s['history'].append(deepcopy(event))
    s['candidate_event_count']+=1;s['candidate_phase']=target
    s['last_event_pin']=event['event_pin']
    need(s['candidate_completed_cycles']==s['candidate_cycle_index'] and
         s['candidate_event_count']==len(s['history']),'r23_candidate_counters')
    return s

def fold(anchor,scope,source_plan,events,expected,require_terminal=True):
    need(type(events) is list and len(events)<=len(expected),'r23_ledger_domain')
    if require_terminal:
        need(len(events)==len(expected),'r23_fixed_endpoint_length')
    state=initial(anchor,'OBSERVATION_PLAN',scope,source_plan)
    for ev,payload in zip(events,expected):
        state=transition(state,ev,payload)
    return state

def actual_transcript(ep,data,genesis):
    """Fresh isolated recoveries for both prior non-effect cycles.
    Reconstruct, compare and fold every R18 event; no copied PASS booleans.
    """
    fixed=[json.loads(line) for line in ep.ledger_bytes.splitlines()]
    need(len(fixed)==9 and b''.join(raw(ev) for ev in fixed)==ep.ledger_bytes,'r23_R18_ledger')
    state=r18.initial(genesis);events=[];payloads=[];obs=json.loads(data['observation'])
    with TemporaryDirectory(prefix='r23-non-effect-reobservation-') as tmp:
        for cycle in (2,3):
            need(state['cycle_index']==cycle and state['phase']=='plan','r23_research_phase')
            samples=[]
            for name in ('clean','changed'):
                path=Path(tmp)/f'{cycle}-{name}';path.mkdir()
                store=NextCycleAdapterStore(path)
                for p,key in zip((store.genesis_path,store.ledger_path,store.snapshot_path),
                                 ('genesis_bytes','ledger_bytes','snapshot_bytes'),strict=True):
                    p.write_bytes(obs[name][key].encode())
                samples.append(r18.observation_payload(store,genesis,state,name))
            verification=r18.verify_observations(genesis,cycle,samples)
            learning=r18.learning_payload(genesis,cycle,verification,data)
            for payload in (dict(samples=samples),verification,learning):
                ev=r18.make_event(genesis,state,payload)
                need(ev==fixed[len(events)],'r23_R18_actual_event')
                state=r18.transition(genesis,state,ev,data);events.append(ev);payloads.append(payload)
            replan=dict(active_from_cycle=cycle+1,learning_event_pin=state['last_event'],
                learning_pin=genesis['context']['learning_pin'] if cycle==2 else pin(learning),
                selected_candidate=genesis['selection']['candidate']['candidate_id'],
                route='OBSERVATION_PLAN',**FLAGS)
            ev=r18.make_event(genesis,state,replan)
            need(ev==fixed[len(events)],'r23_R18_actual_replan')
            state=r18.transition(genesis,state,ev,data);events.append(ev);payloads.append(replan)
            if cycle==2:
                plan=dict(replan_pin=pin(replan),cycle_index=3,route='OBSERVATION_PLAN',**FLAGS)
                ev=r18.make_event(genesis,state,plan)
                need(ev==fixed[len(events)],'r23_R18_actual_plan')
                state=r18.transition(genesis,state,ev,data);events.append(ev);payloads.append(plan)
    need(raw(state)==ep.state_bytes and b''.join(raw(ev) for ev in events)==ep.ledger_bytes,
         'r23_R18_exact_replay')
    return payloads,state

def construct(rb,r21rb,boundary,bridge,live,ticket,directory,record_pin,offered):
    r=receipt(rb)
    need(type(offered) is bytes,'r23_offer_type')
    with current(bridge.owner,bridge.port) as (history,_,ready):
        p=r22.prepare(r21rb,boundary,bridge,live,4,ticket,directory,record_pin)
        need(raw(p)==offered,'r23_R22_live_plan')
        plan_pin=h(offered)
        need(all(r['files'].get(f'r21-r22-independent-{kind}/replay/plans/{plan_pin}.json')==plan_pin
                 for kind in ('normal','optimized')),'r23_R22_independent_member')
        cert=boundary._cert;ep=cert.source.endpoint;g=json.loads(ep.genesis_bytes)
        data=r21._read_live(cert,bridge,live)
        parent=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)
        prior=r16.read_r13(bridge,*live.chain[:7])
        source=r16.read_r15(bridge,live.chain,live.adapter_store,live.adapter_pin,live.adapter_expected)
        contract=json.loads(live.contract);mission=json.loads(live.mission)
        plan,rc,adapter,activation,native=r16.sources(parent,prior,source,contract,mission)
        native_event=json.loads(parent['witness'])['mission_commits'][-1]['event']
        retained=boundary.read_retained(bridge,live,4,ticket,directory,record_pin)
        need(h(retained)==record_pin,'r23_retained_entry_pin')
        route=resolve_route(plan);native_bytes=raw(native)
        need(not validate_mission_cycle_state(native,contract,mission) and
             native['mission_cycle_state_digest']==g['source_native_cycle_digest'] and
             plan['plan_state_digest']==g['source_plan_digest'] and
             native['artifact_digests']['plan']==native_event['artifact_digest']==rc['next_plan_basis_digest']==plan['next_plan_basis_digest'] and
             native_event['to_phase']=='plan' and
             activation['binding']['mission_event_digest']==native_event['mission_cycle_event_digest'] and
             activation['binding']['compiled_plan_digest']==g['source_plan_digest'] and
             activation['binding']['adapter_state_digest']==adapter['snapshot']['adapter_store_state_digest'],
             'r23_native_plan_binding')
        scope=r21._scope(cert,bridge,live,4,history,ready)
        historical,terminal=actual_transcript(ep,data,g)
        # Project actual R18 payloads into a new native-style candidate graph.
        # Replan uses this graph's own preceding learning event pin.
        s=initial(native,route,scope,g['source_plan_digest']);events=[];expected=[]
        for q in historical:
            payload=deepcopy(q);target=NEXT[s['candidate_phase']]
            if target=='replan':
                payload['learning_event_pin']=s['last_event_pin']
            if target=='plan':
                payload=dict(active_from_cycle=s['candidate_cycle_index'],
                    learning_pin=s['pending_learning_pin'],source_research_plan_pin=pin(q),
                    route=route,**FLAGS)
            ev=event_for(s,payload);s=transition(s,ev,payload);events.append(ev);expected.append(payload)
        need(s['candidate_phase']=='replan' and s['candidate_cycle_index']==4 and
             s['candidate_event_count']==9 and terminal['last_event']==p['basis']['predecessor_event_pin'],
             'r23_predecessor_completion')
        # Separate the R18 pending learning from R20's independently certified
        # future plan. It is retained as lineage, not silently replaced.
        payload=dict(active_from_cycle=4,learning_pin=s['pending_learning_pin'],
            successor_plan_pin=plan_pin,future_evidence_learning_pin=p['basis']['learning_pin'],
            route=route,**FLAGS)
        ev=event_for(s,payload);s=transition(s,ev,payload);events.append(ev);expected.append(payload)
        need(s['candidate_cycle_index']==4 and s['candidate_completed_cycles']==4 and
             s['candidate_phase']=='plan' and s['candidate_event_count']==10 and
             s['active_learning_pin'] is None and len(s['cycle_summaries'])==2 and
             all(x['effect_receipt_present'] is False for x in s['cycle_summaries']) and
             raw(native)==native_bytes,'r23_candidate_terminal')
        need(fold(native,scope,g['source_plan_digest'],events,expected)==s,'r23_cold_fold')
        with current(bridge.owner,bridge.port) as (after,_,fresh):
            need(boundary.read_retained(bridge,live,4,ticket,directory,record_pin)==retained and
                 r21._read_live(cert,bridge,live)==data and
                 r21._scope(cert,bridge,live,4,after,fresh)==scope,'r23_final_live_scope')
        return dict(anchor=native,scope=scope,source_plan=g['source_plan_digest'],
            successor_plan_pin=plan_pin,events=events,expected_payloads=expected,state=s,
            actual_recovery_count=4,R18_ledger_exact=True,native_prefix_unchanged=True,
            candidate_cycle4_plan_reached=True,native_cycle4_activated=False,
            canonical_mission_kernel_repaired=False,active_now=False,**FLAGS)
