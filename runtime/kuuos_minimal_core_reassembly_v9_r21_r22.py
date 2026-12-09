"""R21 R22: receipt-bound successor observation-plan construction.
Keep the native effect-only graph and the certified R18 ledger unchanged.
The cycle-4 successor below is a scoped research candidate, not a native
mission event, activation, action receipt, or authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
import json

from runtime import kuuos_minimal_core_reassembly_v9_r21_r16 as r16
from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime import kuuos_minimal_core_reassembly_v9_r21_r20 as r20
from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import (
    validate_mission_cycle_state,build_mission_cycle_event)

RECEIPT_HEAD='cdc81e1a06fc1ba4b489f2bf416e83a51ecf85f9'
RECEIPT_BLOB='475f81b4c1470a0c4f1c9a8402698178ccf3cfbb'
RECEIPT_SHA256='22cb698e2d9b8fb54529e25c4cfb560acf6422ef07848aaeb0b864e648963412'
SCHEMA='r21-r22-research-successor-observation-plan-v1'

class SuccessorHold(ValueError):pass

def need(ok,reason):
    if not ok:raise SuccessorHold(reason)

def receipt(rb):
    need(type(rb) is bytes and h(rb)==RECEIPT_SHA256 and r19.blob(rb)==RECEIPT_BLOB,
         'r22_R21_independent_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R21_INDEPENDENT_PASS' and
         r['run_id']=='48222099975' and r['tested_head']=='d58c5e3e3bcc9701174beb4e17522f61118dd7fd' and
         r['sandbox_run_id']=='48219352870' and r['independent_runner_certified'] is True and
         r['sandbox_outputs_exact'] is True and r['exact_live_replay'] is True and
         r['additional_faults']==48 and r['eligible_records']==12 and
         r['live_decisions']==32 and len(r['files'])==42 and r['future_eligibility_only'] is True and
         all(r[k] is False for k in ('active_now','native_cycle4_activated','new_native_mission_event_issued',
             'new_native_learn_receipt_issued','formal_descent','full_integration','production_activation',
             'authority','execution_permission','host_invoked')),'r22_R21_scope')
    return r

def prepare(rb,boundary,bridge,live,cycle,ticket,directory,record_pin):
    """Construct a deterministic successor *candidate* from a live qualified
    retained R21 record and the fixed R18 endpoint. Hold the current owner
    gate through all checks. No durable native-state transition is attempted.
    """
    r=receipt(rb)
    need(type(cycle) is int and cycle==4,'r22_future_cycle')
    need(type(boundary) is r21.Boundary,'r22_boundary_type')
    with current(bridge.owner,bridge.port) as (history,_,ready):
        b=boundary.read_retained(bridge,live,cycle,ticket,directory,record_pin)
        cert=boundary._cert;ep=cert.source.endpoint
        p=f'replay/records/{ep.mode}/{ep.binding}/{record_pin}.json'
        need(h(b)==record_pin and all(r['files'].get(f'r21-r21-independent-{kind}/{p}')==record_pin
             for kind in ('normal','optimized')),'r22_independent_record_member')
        record=json.loads(b);scope=r21._scope(cert,bridge,live,cycle,history,ready)
        docs=r21._fixed(cert)
        need(raw(record)==b and record['scope']==scope and record['outputs']=={k:h(raw(v)) for k,v in docs.items()} and
             record['future_eligible_in_requested_research_cycle'] is True and record['retained_not_authority'] is True and
             record['native_cycle4_activated'] is False and record['active_now'] is False and
             all(record[k] is False for k in FLAGS),'r22_live_record_scope')
        data=r21._read_live(cert,bridge,live)
        ctx=r19.context(ep);g=json.loads(ep.genesis_bytes)
        with TemporaryDirectory(prefix='r22-exact-endpoint-') as tmp:
            st=r20._materialize(Path(tmp)/'endpoint',g,data,ep.ledger_bytes)
            previous=(st.g.read_bytes(),st.l.read_bytes())
            state=r19.recover_strict(st,ep,json.loads(cert.source.selection))
            need(raw(state)==ep.state_bytes and previous==(st.g.read_bytes(),st.l.read_bytes()) and
                 state['cycle_index']==3 and state['phase']=='replan' and state['event_count']==9 and
                 state['artifacts']['learn']['active_from_cycle']==4 and
                 state['artifacts']['learn']['active_now'] is False,
                 'r22_exact_predecessor')
        learning=docs['learning']
        need(learning['source_endpoint']==ctx and learning['active_from_cycle']==4 and
             learning['future_only'] is True and learning['active_now'] is False and
             learning['condition']=='caller_metadata_is_not_authenticated_observation',
             'r22_learning_predecessor')
        checks=learning['required_checks']
        need(checks==['fixed_independent_receipt','exact_observation_bytes','source_roots',
             'actual_isolated_reobservation','native_learning_replay','counterexample_retention'],
             'r22_required_checks')
        # Observe the genuine native obstruction on the original mission state;
        # never construct fictitious action/lower-authority receipts.
        parent=r16.read_r12(bridge,*live.chain[:4],r16.R12_WITNESS)
        native=json.loads(parent['witness'])['mission_snapshot']
        contract=json.loads(live.contract);mission=json.loads(live.mission)
        need(not validate_mission_cycle_state(native,contract,mission) and
             native['mission_cycle_state_digest']==g['source_native_cycle_digest'] and
             native['cycle_index']==g['source_native_cycle_index']==2 and native['current_phase']=='plan',
             'r22_native_predecessor')
        native_before=raw(native)
        try:
            build_mission_cycle_event(contract=contract,mission_state=mission,cycle_state=native,
                artifact_digest=g['source_plan_digest'],actor_id='r22-research',actor_role='read-only-observer',
                issued_at_ms=native['updated_at_ms']+1,metadata={})
        except ValueError as exc:
            obstruction=str(exc)
            need(obstruction==g['source_native_obstruction'] and
                 'act_licensed_effect_receipt_required' in obstruction and
                 'act_lower_authority_receipt_digest_missing' in obstruction,
                 'r22_native_obstruction')
        else:raise SuccessorHold('r22_native_effect_gate_lost')
        need(raw(native)==native_before,'r22_native_predecessor_mutated')
        # New research-only plan and successor link. The native cycle counter
        # is not changed and the nine-event certified R18 prefix is not extended.
        basis=dict(schema=SCHEMA,mode=ep.mode,binding=ep.binding,
            independent_receipt_pin=RECEIPT_SHA256,live_record_pin=record_pin,
            current_scope=scope,predecessor_ledger_pin=ctx['ledger_sha256'],
            predecessor_state_pin=ctx['state_sha256'],predecessor_event_pin=state['last_event'],
            learning_pin=h(cert.learning),belief_pin=h(cert.belief),
            verification_pin=h(cert.verification),required_checks=checks,
            requested_research_cycle=4,route='OBSERVATION_PLAN',
            observation_targets=g['observation_targets'],
            steps=[dict(step='reobserve',effectful=False,checks=checks),
                   dict(step='verify',effectful=False,depends_on=['reobserve'])],
            native_cycle_index=2,native_cycle_digest=native['mission_cycle_state_digest'],
            native_obstruction=obstruction,future_only=True,active_now=False,
            native_cycle4_activated=False,canonical_mission_kernel_repaired=False,**FLAGS)
        event=dict(schema=SCHEMA,kind='RESEARCH_SUCCESSOR_PLAN_CANDIDATE',
            predecessor_phase='replan',predecessor_cycle_index=3,predecessor_event_count=9,
            predecessor_event_pin=state['last_event'],requested_research_cycle=4,
            candidate_phase='plan',plan_basis_pin=pin(basis),active_now=False,**FLAGS)
        # Revalidate live source while still inside the existing owner gate.
        need(boundary.read_retained(bridge,live,cycle,ticket,directory,record_pin)==b and
             r21._read_live(cert,bridge,live)==data,'r22_final_live_revalidation')
        return dict(basis=basis,event=event,event_pin=pin(event),
            research_successor_constructed=True,retained_prefix_unchanged=True,
            native_predecessor_unchanged=True,active_now=False,formal_descent=False,
            full_integration=False,**FLAGS)
