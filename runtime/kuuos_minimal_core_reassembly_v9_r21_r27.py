"""R21 R27: common route-tagged archival replay, not a live authority gate.
Reuse fixed independent evidence; execute the two existing kernels without
recursively rerunning prior worker trials. No new Native event or host call.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from hashlib import sha256
import json,re
from runtime import kuuos_minimal_core_reassembly_v9_r21_r26 as r26
from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as nk
from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import store_commit_digest
from runtime.kuuos_minimal_core_reassembly_v9_r21_r13 import R12_WITNESS

SCHEMA='r21-r27-common-archival-cycle-v1'
NATIVE='LEGACY_EFFECT_CYCLE'
OBS='OBSERVATION_PLAN'
R26_PIN='bc41ba65ce7be46348dba0ae5e8413df0ade6f876cc0b92900e0d60178129f7e'
R26_BLOB='26d96919cff97f843c66fc894cb5fd3ea4f4591d'
R25_PIN=r26.R25_SHA
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
class ReplayHold(ValueError):pass
def need(ok,why):
    if not ok:raise ReplayHold(why)
def h(b):return sha256(b).hexdigest()
def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pretty(v):
    return (json.dumps(v,sort_keys=True,ensure_ascii=False,indent=2,allow_nan=False)+'\n').encode()
def decoded(b):
    need(type(b) is bytes,'r27_bytes')
    v=json.loads(b);need(raw(v)==b,'r27_canonical_bytes')
    return v

def bindings(rb25,ab25,cb25,rb26,ab26):
    a=r26.receipt(rb25,ab25);r25=json.loads(rb25)
    need(type(cb25) is bytes and all(r25['files'].get('r21-r25-independent-'+m+'/replay/connection-audit.json')==h(cb25)
          for m in ('normal','optimized')),'r27_R25_connection_bytes')
    c=decoded(cb25);need(type(c) is list and len(c)==12,'r27_R25_domain')
    c={x['plan_pin']:x['connection'] for x in c}
    need(type(rb26) is bytes and h(rb26)==R26_PIN and r19.blob(rb26)==R26_BLOB,'r27_R26_receipt')
    r=json.loads(rb26)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R26_INDEPENDENT_PASS' and r['run_id']=='48466020073'
         and r['tested_head']=='9632364cd32c44ee39f841dc945abac9ba5319eb' and
         r['R25_independent_receipt_sha256']==R25_PIN and
         r['independent_runner_certified'] is True and r['normal_optimized_exact'] is True and
         r['fixed_endpoint_only'] is True and r['cooperating_writers_only'] is True and
         r['independent_recoveries']==12 and r['historical_commits_replayed']==156 and
         r['post_write_qualification_refusals']==12 and r['prequalification_lock_side_effects']==12 and
         len(r['files'])==266 and all(r[k] is False for k in ('native_cycle4_activated',
             'legacy_store_integrated','canonical_mission_kernel_repaired','active_now','full_integration',
             'formal_descent','power_loss_safety_proven','legacy_mixed_writer_safety_proven',*FLAGS)),
         'r27_R26_scope')
    need(type(ab26) is bytes and all(r['files'].get('r21-r26-independent-'+m+'/independent-reconstruction.json')==h(ab26)
          for m in ('normal','optimized')),'r27_R26_audit')
    b=decoded(ab26);need(type(b) is list and len(b)==12,'r27_R26_domain')
    b={x['plan_pin']:x for x in b}
    need(set(a)==set(b)==set(c) and len(a)==12,'r27_binding_domain')
    for p in a:
        con=c[p];x=b[p];pins=x['surface_pins']
        need(a[p]['connection_pin']==h(raw(con)) and con['candidate_plan_pin']==p and
             con['native_promotion']=='HOLD' and con['native_cycle_index']==2 and
             con['candidate_cycle_index']==4 and con['native_witness_pin']==R12_WITNESS and
             x['history']==13 and x['independently_replayed'] is True and x['current_eligibility_reobserved'] is True
             and all(z[k] is False for z in (con,x) for k in FLAGS),'r27_historical_binding')
        expect={'genesis.json':a[p]['native_genesis_pin'],'cycle-ledger.jsonl':a[p]['native_ledger_pin'],
                'snapshot.json':a[p]['native_snapshot_pin']}
        marker=raw(dict(schema=r26.SCHEMA,receipt_pin=R25_PIN,connection_pin=h(raw(con)),
             candidate_plan_pin=p,scope_pin=con['scope_pin'],witness_pin=R12_WITNESS,
             surfaces=expect,native_cycle_index=2,native_event_count=13,native_promotion='HOLD',**FLAGS))
        need(pins=={**expect,'r26-anchor.json':h(marker)},'r27_R26_marker')
    return a,c,b

def native_fold(contract_bytes,mission_bytes,initial_bytes,witness_bytes,rows):
    need(h(contract_bytes)==r19.CONTRACT_PIN and h(mission_bytes)==r19.MISSION_PIN and
         h(witness_bytes)==R12_WITNESS,'r27_native_source_pin')
    contract=decoded(contract_bytes);mission=decoded(mission_bytes);initial=decoded(initial_bytes)
    w=decoded(witness_bytes);history=w['mission_commits']
    need(len(history)==13 and initial['event_count']==0 and
         not nk.validate_mission_cycle_state(initial,contract,mission),'r27_native_genesis')
    state=initial;steps=[]
    for row in history:
        need(row['mission_cycle_store_commit_digest']==store_commit_digest(row) and
             row['mission_id']==contract['mission_id'] and row['contract_digest']==contract['mission_contract_digest']
             and row['source_state_digest']==state['mission_cycle_state_digest'] and
             row['event_digest']==row['event']['mission_cycle_event_digest'],'r27_native_chain')
        result=nk.apply_mission_cycle_event(contract=contract,mission_state=row['mission_state'],
             cycle_state=state,event=row['event'])
        need(result['status']=='APPLIED' and result['result_state_digest']==row['result_state_digest'] and
             raw(result['mission_usage_delta'])==raw(row['mission_usage_delta']),'r27_native_usage')
        state=result['result_state']
        steps.append(dict(source=row['source_state_digest'],event=row['event_digest'],
                          target=row['result_state_digest'],phase=state['current_phase']))
    need(raw(state)==raw(w['mission_snapshot']) and state['cycle_index']==2 and
         state['event_count']==13 and state['current_phase']=='plan','r27_native_terminal')
    data={'native_genesis_pin':h(pretty(dict(contract_digest=contract['mission_contract_digest'],
         mission_id=contract['mission_id'],mission_state=mission,initial_cycle_state=initial))),
         'native_ledger_pin':h(b''.join(raw(x) for x in history)),'native_snapshot_pin':h(pretty(state))}
    # The same 13-commit native prefix was certified for all 12 contexts.
    need(len(rows)==12 and all(all(x[k]==v for k,v in data.items()) for x in rows.values()),
         'r27_shared_native_bytes')
    return state,steps,data

def _record(route,plan_pin,source,terminal,steps,scope_pin,native_pin):
    return dict(schema=SCHEMA,route=route,plan_pin=plan_pin,source_pin=source,
         terminal_pin=terminal,steps=steps,scope_pin=scope_pin,native_anchor_pin=native_pin,
         archival_only=True,current_eligibility='HOLD',native_promotion='HOLD',
         active_now=False,**FLAGS)

def candidate_fold(rb23,packet,p,native,rows,connections):
    need(type(packet) is tuple and len(packet)==4,'r27_candidate_packet')
    plan_bytes,candidate_bytes,anchor_bytes,event_bytes=packet
    need(h(plan_bytes)==p and p in rows,'r27_plan_pin')
    r24.load_certificate(rb23,*packet)
    c=decoded(candidate_bytes);a=decoded(anchor_bytes);con=connections[p]
    need(raw(a)==raw(native) and raw(c['anchor'])==raw(native) and
         con['native_state_digest']==native['mission_cycle_state_digest'] and
         con['candidate_ledger_pin']==h(event_bytes) and con['scope_pin']==h(raw(c['scope'])),
         'r27_same_native_anchor')
    s=r23.initial(a,OBS,c['scope'],c['source_plan']);source=h(raw(s));steps=[]
    for ev,payload in zip(c['events'],c['expected_payloads'],strict=True):
        before=h(raw(s));s=r23.transition(s,ev,payload)
        steps.append(dict(source=before,event=ev['event_pin'],target=h(raw(s)),phase=s['candidate_phase']))
    terminal=h(raw(s))
    need(len(steps)==10 and raw(s)==raw(c['state']) and
         terminal==con['candidate_terminal_pin']==rows[p]['candidate_terminal_pin'] and
         s['candidate_cycle_index']==4 and s['candidate_phase']=='plan' and
         s['active_learning_pin'] is None and all(x['phase']!='act' for x in steps),'r27_candidate_terminal')
    return _record(OBS,p,source,terminal,steps,h(raw(c['scope'])),h(raw(native)))

def replay(requests,*,rb25,ab25,cb25,rb26,ab26,rb23,contract,mission,initial,witness,packets):
    """Common archival entry with disjoint route schemas and authenticated
    endpoints. No caller-supplied PASS or current eligibility is accepted.
    This function is NOT the live R21/R26 public recovery entry.
    """
    rows,connections,_=bindings(rb25,ab25,cb25,rb26,ab26)
    need(type(requests) is list and 0<len(requests)<=13,'r27_request_domain')
    keys=[]
    for q in requests:
        need(type(q) is dict and set(q)=={'route','plan_pin'},'r27_request_shape')
        route,p=q['route'],q['plan_pin']
        need((route==NATIVE and p is None) or
             (route==OBS and type(p) is str and re.fullmatch('[0-9a-f]{64}',p) and p in rows),
             'r27_route_or_scope')
        keys.append((route,p))
    need(len(set(keys))==len(keys),'r27_duplicate_request')
    need(type(packets) is dict and set(packets)=={p for route,p in keys if route==OBS},
         'r27_packet_domain')
    native,steps,_=native_fold(contract,mission,initial,witness,rows)
    out=[]
    for route,p in keys:
        if route==NATIVE:
            out.append(_record(NATIVE,None,steps[0]['source'],native['mission_cycle_state_digest'],
                              steps,None,h(raw(native))))
        else:out.append(candidate_fold(rb23,packets[p],p,native,rows,connections))
    return out
