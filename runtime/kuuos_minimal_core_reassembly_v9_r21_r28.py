"""R21 R28: read-only common archival cycle connected to the real live gate.
The R27 result remains historical. A positive result is an observation
under the current owner gate, not a transferable ticket or permission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json
from hashlib import sha256,sha1
from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current,Bridge
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,FLAGS

PIN='31e1260d340e73771ec3bbb9664c7f37e531a02fada1e659d73f1f9eff606059'
BLOB='6c52e9df885d989b621c0914ddb3da9f371b1fc7'
R26_PIN='bc41ba65ce7be46348dba0ae5e8413df0ade6f876cc0b92900e0d60178129f7e'
SCHEMA='r21-r28-live-qualified-archival-observation-v1'
class LiveHold(ValueError):pass
def need(ok,reason):
    if not ok:raise LiveHold(reason)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()

def archive(receipt,reconstruction):
    need(type(receipt) is bytes and h(receipt)==PIN and blob(receipt)==BLOB,'r28_R27_receipt')
    r=json.loads(receipt)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R27_INDEPENDENT_PASS' and
         r['run_id']=='48502129136' and r['tested_head']=='5e226c4e7fd6e74be66b099960b1834c3e774d62' and
         r['R26_independent_receipt_sha256']==R26_PIN and r['independent_runner_certified'] is True and
         r['normal_optimized_exact'] is True and r['archival_only'] is True and
         r['current_eligibility']=='HOLD' and r['native_promotion']=='HOLD' and
         r['independent_route_results']==13 and r['independent_candidate_events']==120 and
         r['independent_native_events']==13 and len(r['files'])==16 and
         all(r[k] is False for k in ('current_worker_qualification_reobserved','active_now',
            'native_cycle4_activated','canonical_mission_kernel_repaired','full_integration','formal_descent',*FLAGS)),
         'r28_R27_scope')
    need(type(reconstruction) is bytes and all(r['files'].get('r21-r27-independent-'+m+
         '/independent-reconstruction.json')==h(reconstruction) for m in ('normal','optimized')),
         'r28_R27_reconstruction')
    a=json.loads(reconstruction);need(raw(a)==reconstruction and type(a) is list and len(a)==13,
                                         'r28_R27_domain')
    need(all(x['archival_only'] is True and x['current_eligibility']=='HOLD' and
             x['native_promotion']=='HOLD' and all(x[k] is False for k in (*FLAGS,'active_now')) for x in a),
         'r28_archival_scope')
    n=[x for x in a if x['route']=='LEGACY_EFFECT_CYCLE']
    c={x['plan_pin']:x for x in a if x['route']=='OBSERVATION_PLAN'}
    need(len(n)==1 and len(c)==12 and n[0]['plan_pin'] is None and
         len(n[0]['steps'])==13 and all(len(x['steps'])==10 for x in c.values()),'r28_route_domain')
    return n[0],c

def observe(rb,ab,plan_pin,store,boundary,bridge,live,ticket,directory,record_pin):
    """Observe current qualification of an exact archived observation route.
    No native effect authorization and no reusable success credential.
    Only R21/R24 can establish the actual live read and retained endpoint.
    """
    native,rows=archive(rb,ab)
    need(type(plan_pin) is str and plan_pin in rows,'r28_observation_route_required')
    need(type(store) is r24.Store and type(boundary) is r21.Boundary and type(bridge) is Bridge,
         'r28_live_types')
    need(h(store.cert.plan)==plan_pin,'r28_plan_pin')
    candidate=json.loads(store.cert.candidate);plan=json.loads(store.cert.plan);row=rows[plan_pin]
    scope=candidate['scope'];state=candidate['state'];anchor=candidate['anchor']
    need(scope==plan['basis']['current_scope'] and scope['binding']==bridge.pin and
         row['scope_pin']==h(raw(scope)) and row['terminal_pin']==h(raw(state)) and
         row['native_anchor_pin']==native['native_anchor_pin']==h(raw(anchor)) and
         native['terminal_pin']==anchor['mission_cycle_state_digest'] and
         [x['event'] for x in row['steps']]==[x['event_pin'] for x in candidate['events']] and
         record_pin==plan['basis']['live_record_pin'],'r28_archive_live_binding')
    with current(bridge.owner,bridge.port) as (history,_,ready):
        # Cheap rejection before doing repeated full semantic reads. This
        # is not a substitute for the real live R24 qualification below.
        need(scope['current_history_sha256']==h(history) and scope['current_tip']==ready['r5']['unified_tip'] and
             scope['current_term']==ready['state']['term'] and scope['current_cycle_point']==ready['cycle']['point'],
             'r28_scope_not_current')
        z=store.recover(boundary,bridge,live,ticket,directory,record_pin)
        need(z['status']=='RECOVERED' and z['certified_endpoint_exact'] is True and
             z['ledger_sha256']==h(store.cert.events) and raw(z['state'])==raw(state) and
             all(z[k] is False for k in (*FLAGS,'active_now')),'r28_live_endpoint')
        with current(bridge.owner,bridge.port) as (after,_,fresh):
            need(after==history and fresh['r5']['unified_tip']==scope['current_tip'] and
                 fresh['state']['term']==scope['current_term'] and
                 fresh['cycle']['point']==scope['current_cycle_point'] and
                 bridge.owner.worker.process.is_alive(),'r28_final_generation')
        return dict(schema=SCHEMA,route='OBSERVATION_PLAN',plan_pin=plan_pin,
            archival_receipt_pin=PIN,archival_row_pin=h(raw(row)),native_anchor_pin=row['native_anchor_pin'],
            candidate_terminal_pin=row['terminal_pin'],scope_pin=row['scope_pin'],record_pin=record_pin,
            current_history_sha256=h(history),current_tip=scope['current_tip'],current_term=scope['current_term'],
            current_cycle_point=scope['current_cycle_point'],binding=bridge.pin,
            current_eligibility='OBSERVED_RESEARCH_ONLY',observation_not_capability=True,
            native_promotion='HOLD',active_now=False,**FLAGS)
