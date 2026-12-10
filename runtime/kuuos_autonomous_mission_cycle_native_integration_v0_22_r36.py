"""R36: scoped native integration observation for the v0.22 candidate.
Joins the two receipt-bound R35 measurement endpoints with the actual current
owner and R33 source. This is a review candidate, not a new mission event,
execution credential, authority grant or production activation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import ExitStack
from pathlib import Path
import json,time

from runtime import kuuos_autonomous_mission_cycle_certified_segment_store_v0_22_r35 as r35
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

r33=r35.r33
r34=r35.r34
r32=r35.r32
SCHEMA='kuuos_native_v022_scoped_integration_observation_r36'
RECEIPT='8b065bff22101126f9e94f4e636bc385170f7f0a53e8bc282374c1c38bb2874c'
BLOB='f07b942238dbbd173681c537050effd057efc8d6'
AUDIT='7641f6cdedd349b55106eee8df63756f638537b6919e82f08a6a85d6068fa965'
STEM='r21-r35-independent-'
MODES=('normal','optimized')
STAGES=('fixed_pair_certificate','initial_exact_pair','current_source_observation','final_exact_pair_and_owner')
HOLD=dict(current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD')
class IntegrationHold(ValueError):pass
def need(ok,why):
    if not ok:raise IntegrationHold(why)
def flags(x):return all(x.get(k) is False for k in FLAGS)

def fixed(rb,ab,normal,optimized):
    need(type(rb) is bytes and h(rb)==RECEIPT and r32.blob(rb)==BLOB,'r36_R35_receipt')
    r=json.loads(rb)
    counts=dict(R35_sandbox_files_rehashed=174,R34_independent_files_rehashed=170,
        R33_independent_files_rehashed=112,independent_certified_endpoints=6,scope_count=3,
        measurement_mode_count=2,fixed_sandbox_recovery_rows_audited=84,independent_resource_measurements=6,
        preserved_native_events=15,real_interrupted_repairs=42,cold_incomplete_refusals=42,cold_repairs=42,
        cold_reopens=42,idempotent_repairs=42,stable_lock_exclusions=6,initial_lock_interrupted_processes=6,
        initial_lock_fail_closed=6,unbound_meter_refusals=18,additional_refusals=96,actual_worker_boots=0)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R35_CERTIFIED_NATIVE_SEGMENT_STORE_INDEPENDENT_PASS' and
         r['run_id']=='48536371107' and r['tested_head']=='6f164bb44453c9f7778ef85bafc9438ba0870f78' and
         r['sandbox_receipt_sha256']=='0ea0f285dc9290db628d71a9310fd895451977c4ce09a408c9f8ca19a1ba197d' and
         r['R34_independent_receipt_sha256']==r35.RECEIPT and r['R33_independent_receipt_sha256']==r34.RECEIPT and
         len(r['files'])==176 and all(type(r[k]) is int and r[k]==v for k,v in counts.items()) and
         all(r[k] is True for k in ('independent_runner_certified','normal_optimized_exact','exact_reference_match',
             'alternate_crash_cuts','existing_inodes_preserved','retained_parent_bytes','external_certificate_bound',
             'measurement_historical_only','cooperating_local_writers_only')) and
         all(r[k] is False for k in ('initial_lock_creation_repair_certified','power_loss_safety_proven',
             'production_clock_validated','whole_worker_cpu_metered','current_compute_admission','active_now',
             'canonical_mission_kernel_repaired','full_integration','formal_descent','recursive_parent_worker_replay')) and
         all(r[k]==v for k,v in HOLD.items()) and flags(r),'r36_R35_scope')
    need(type(ab) is bytes and h(ab)==AUDIT and all(
        r['files'].get(STEM+x+'/reference-audit.json')==AUDIT for x in MODES),'r36_R35_audit')
    rows=json.loads(ab);by={(x['plan_pin'],x['measurement_mode']):x for x in rows}
    need(raw(rows)==ab and len(rows)==len(by)==6 and
         len(set(x[0] for x in by))==3 and {x[1] for x in by}==set(MODES),'r36_audit_domain')
    need(type(normal) is r35.Store and type(optimized) is r35.Store and normal is not optimized and
         normal.cert.mode=='normal' and optimized.cert.mode=='optimized','r36_mode_pair')
    need(normal.parent is optimized.parent and normal.cert.source_plan_pin==optimized.cert.source_plan_pin,
         'r36_parent_identity')
    parent=normal.parent;p=parent.cert.source_plan_pin
    a=normal.root.resolve();b=optimized.root.resolve()
    need(a!=b and not a.is_relative_to(b) and not b.is_relative_to(a),'r36_segment_alias')
    data={}
    for st in (normal,optimized):
        mode=st.cert.mode;endpoint,full,old=r35.fixed(st.cert,parent)
        st._identity(endpoint)
        row=by.get((p,mode))
        need(row is not None and row['endpoint_id']==endpoint and row['exact_reference_pins']==r35.pins(full) and
             row['resource_measurement_pin']==h(full['resource-measurement.json']) and
             row['fixed_sandbox_modes_matched']==2 and row['alternate_crash_cuts']==7 and
             row['initial_lock_fail_closed'] is True and flags(row),'r36_reference_binding:'+mode)
        for exe in MODES:
            stem=STEM+exe+'/stores/'+mode+'/'+endpoint+'/'
            need(all(r['files'].get(stem+k)==h(v) for k,v in full.items()) and
                 r['files'].get(stem+r35.LOCK)==h(b''),'r36_receipt_member:'+mode+':'+exe)
            pp=STEM+exe+'/parents/'+p+'/'
            need(all(r['files'].get(pp+k)==h(v) for k,v in old.items()) and
                 r['files'].get(pp+r33.LOCK)==h(b''),'r36_parent_receipt_member:'+exe)
        data[mode]=(st,endpoint,full,old)
    n,o=data['normal'],data['optimized'];need(n[3]==o[3] and n[1]!=o[1] and
         all(n[2][k]==o[2][k] for k in r35.SEMANTIC) and
         n[2]['resource-measurement.json']!=o[2]['resource-measurement.json'],'r36_semantic_pair')
    old=n[3];state=json.loads(n[2]['state.json']);origin=json.loads(n[2]['origin.json'])
    events=[json.loads(x) for x in n[2]['events.jsonl'].splitlines()]
    plan=events[-1]['payload'];learning=events[2]['payload']['learning']
    need(state['event_count']==23 and state['extension_event_count']==10 and
         (state['cycle_index'],state['research_cycle_index'],state['current_phase'])==(4,7,'plan') and
         state['current_plan_pin']==pin(plan) and state['pending_learning_pin']==pin(learning)==plan['future_learning_pin'] and
         state['active_learning_pin'] is None and learning['future_only'] is True and learning['active_now'] is False and
         (learning['active_from_native_cycle'],learning['active_from_research_cycle'])==(4,7) and
         plan['requires_fresh_qualification'] is True and all(flags(x) for x in (state,plan,learning,origin)),
         'r36_successor_boundary')
    need(origin['source_plan_pin']==p and origin['parent_manifest_pin']==h(old['manifest.json']),'r36_origin')
    return parent,p,data,old,state,origin

def exact_pair(parent,data,old):
    """Lock order is parent then segment by endpoint, never invoke live under file locks."""
    with parent._locked():
        need(parent._observe(old)==old,'r36_parent_incomplete')
        with ExitStack() as stack:
            for st,_,_,_ in sorted(data.values(),key=lambda x:x[1]):
                stack.enter_context(st._locked())
            for mode,(st,_,full,_) in data.items():
                need(st._observe(full)==full,'r36_segment_incomplete:'+mode)
            return dict(parent_manifest_pin=h(old['manifest.json']),
                endpoint_pins={mode:x[1] for mode,x in data.items()},
                seal_pins={mode:h(x[2]['seal.json']) for mode,x in data.items()},
                resource_pins={mode:h(x[2]['resource-measurement.json']) for mode,x in data.items()})

def clock_window(contract,at_ms):
    start=contract['valid_from_ms'];end=contract['expires_at_ms']
    need(type(start) is int and type(end) is int and start<end and type(at_ms) is int,'r36_clock_domain')
    return 'NOT_YET_VALID' if at_ms<start else 'EXPIRED' if at_ms>=end else 'IN_WINDOW'

def inspect(rb,ab,normal,optimized,journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin,*,limits=r32.CAP):
    """Perform a new bounded, non-effect observation of the integrated native candidate.
    No ticket input or output; an old returned observation cannot authorize another call.
    Production eligibility is never inferred from a historical logical clock.
    """
    meter=r32.Meter(limits)
    parent,p,data,old,state,origin=meter.step('fixed_pair_certificate',lambda:fixed(rb,ab,normal,optimized))
    contract=json.loads(parent.cert.contract)
    need(live.contract==parent.cert.contract and h(source.cert.plan)==p and journal.cert.source_plan_pin==p,
         'r36_live_binding')
    for st,_,_,_ in data.values():
        for other in (journal.root,source.root,Path(directory)):
            a=st.root.resolve();b=Path(other).resolve()
            need(a!=b and not a.is_relative_to(b) and not b.is_relative_to(a),'r36_live_alias')
    with current(bridge.owner,bridge.port) as (hist,_,ready):
        first_clock=time.time_ns()//1_000_000
        initial=meter.step('initial_exact_pair',lambda:exact_pair(parent,data,old))
        q=meter.step('current_source_observation',lambda:r33.inspect_live(parent,journal,rb27,ab27,source,
            boundary,bridge,live,directory,record_pin))
        need(pin(q)==origin['current_source_observation_pin'] and q['source_scope_pin']==origin['scope_pin'] and
             q['source_plan_pin']==p and q['observation_not_capability'] is True and
             q['current_native_execution_eligibility']=='HOLD' and flags(q),'r36_fresh_source')
        def final():
            with current(bridge.owner,bridge.port) as (now,_,fresh):
                need(now==hist and fresh['cycle']['point']==ready['cycle']['point'],'r36_owner_changed')
                after=exact_pair(parent,data,old)
                need(after==initial,'r36_pair_changed')
                return after
        end=meter.step('final_exact_pair_and_owner',final)
        last_clock=time.time_ns()//1_000_000
        need(last_clock>=first_clock,'r36_clock_regression')
        clock_start=clock_window(contract,first_clock);clock_end=clock_window(contract,last_clock)
        meter.counts(0,1,0)
        measurement=meter.check()
        observation=dict(schema=SCHEMA,source_plan_pin=p,scope_pin=origin['scope_pin'],R35_receipt_sha256=RECEIPT,
            exact_pair=end,source_observation_pin=pin(q),candidate_terminal_digest=state['mission_cycle_state_digest'],
            candidate_native_cycle_index=4,candidate_research_cycle_index=7,legacy_events=13,extension_events=10,
            next_plan_pin=state['current_plan_pin'],future_learning_pin=state['pending_learning_pin'],
            current_scope_observed=True,mode_semantics_agree=True,historical_measurements_distinct=True,
            old_archive_retained=True,observation_not_capability=True,requires_fresh_qualification_at_use=True,
            wall_clock_window_start=clock_start,wall_clock_window_end=clock_end,
            production_clock_validated=False,production_contract_in_window=clock_start==clock_end=='IN_WINDOW',
            review_scope='NON_EFFECT_NATIVE_INTEGRATION_REVIEW_CANDIDATE',
            new_native_events=0,current_compute_admission=False,current_scoped_observation_metered=True,
            active_now=False,**HOLD,**FLAGS)
        record=dict(schema='r36-scoped-integration-observation-measurement',**measurement,
            observation_pin=pin(observation),first_wall_clock_ms=first_clock,last_wall_clock_ms=last_clock,
            resource_scope='invoking_process_only',worker_cpu_metered=False,
            observation_only=True,production_resource_policy='HOLD',**FLAGS)
        return observation,record
