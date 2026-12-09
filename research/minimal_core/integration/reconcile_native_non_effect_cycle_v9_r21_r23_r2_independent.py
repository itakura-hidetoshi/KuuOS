"""R23 R2 independent native-style cycle reconstruction and boundary audit.
Expected event/state bytes are derived from separately pinned R18/R22
members, not from the candidate's own expected_payloads field.
Retain the limitation of the low-level caller-trusting fold.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from collections import Counter
from hashlib import sha256
from copy import deepcopy
from unittest.mock import patch
import json,sys

def need(ok,reason):
    if not ok:raise ValueError(reason)

def h(b):return sha256(b).hexdigest()

def raw(v):
    return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()

def pin(v):return h(raw(v))

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
SCHEMA='kuuos_native_non_effect_cycle_v0_22_candidate'
R23_PIN='8350ed33c561f8da7855d912694946f9da93eb19cc8b3c047140aa2f4cc7a5a7'
R22_PIN='7f93b7b79857ebce156705d93ac77fdff71fed28f1112a136b7d45d25014fc80'
R18_PIN='e3a0e33a7b5d410c6d705add7e05512cf750dbb56c4ca604a097cf16bc94fcb3'
R21_PIN='22cb698e2d9b8fb54529e25c4cfb560acf6422ef07848aaeb0b864e648963412'

def fixed(d,p,status,count):
    b=(d/'receipt.json').read_bytes()
    need(h(b)==p,'r23_independent_receipt:'+d.name)
    r=json.loads(b);files=inventory(d);del files['receipt.json']
    need(r['status']==status and len(files)==count and r['files']==files,
         'r23_independent_inventory:'+d.name)
    return r

def member(d,r,stem,tail):
    a=stem+'normal/'+tail;b=stem+'optimized/'+tail
    v=(d/a).read_bytes()
    need(v==(d/b).read_bytes() and h(v)==r['files'][a]==r['files'][b],
         'r23_independent_member:'+tail)
    return v

def reconstruct(anchor,scope,plan_pin,plan,g,ledger,non_authority):
    """Independent arithmetic/state reconstruction of the finite two-cycle
    extension; does not call R23.initial/event_for/transition/fold.
    """
    route='OBSERVATION_PLAN'
    s=dict(schema=SCHEMA,route=route,anchor_pin=pin(anchor),scope_pin=pin(scope),
        candidate_cycle_index=2,candidate_completed_cycles=2,
        native_prefix_event_count=anchor['event_count'],candidate_event_count=0,
        candidate_phase='plan',last_event_pin=None,current_artifacts={'plan':g['source_plan_digest']},
        active_learning_pin=None,pending_learning_pin=None,history=[],cycle_summaries=[],
        non_authority=deepcopy(non_authority),active_now=False,**FLAGS)
    phases=['observe','verify','learn','replan','plan']*2
    indices=[2]*4+[3]*5+[4]
    events=[];payloads=[]
    for i,(target,cycle) in enumerate(zip(phases,indices,strict=True)):
        need(s['candidate_cycle_index']==cycle,'r23_independent_cycle_index')
        if i<9:
            old=ledger[i]
            need(old['to_phase']==target and old['cycle_index']==(2 if i<5 else 3),
                 'r23_independent_parent_phase')
            payload=deepcopy(old['payload'])
        if target=='replan':
            payload['learning_event_pin']=s['last_event_pin']
        if i==4:
            payload=dict(active_from_cycle=3,learning_pin=s['pending_learning_pin'],
                source_research_plan_pin=pin(ledger[i]['payload']),route=route,**FLAGS)
        if i==9:
            payload=dict(active_from_cycle=4,learning_pin=s['pending_learning_pin'],
                successor_plan_pin=plan_pin,future_evidence_learning_pin=plan['basis']['learning_pin'],
                route=route,**FLAGS)
        ev=dict(schema=SCHEMA,route=route,source_state_pin=pin(s),previous=s['last_event_pin'],
            cycle_index=cycle,from_phase=s['candidate_phase'],to_phase=target,payload=payload,**FLAGS)
        ev['event_pin']=pin(ev)
        if target=='plan':
            need(payload['learning_pin']==s['pending_learning_pin'] and payload['active_from_cycle']==cycle,
                 'r23_independent_future_learning')
            s['active_learning_pin']=s['pending_learning_pin'] if cycle==3 else None
            s['pending_learning_pin']=None
            s['current_artifacts']={'plan':pin(payload)}
        else:
            s['current_artifacts'][target]=pin(payload)
            if target=='replan':
                s['cycle_summaries'].append(dict(cycle_index=cycle,closed_by_event_pin=ev['event_pin'],
                    artifacts=deepcopy(s['current_artifacts']),effect_receipt_present=False))
                s['pending_learning_pin']=payload['learning_pin']
                s['candidate_cycle_index']=cycle+1
                s['candidate_completed_cycles']=cycle+1
        s['history'].append(deepcopy(ev));s['candidate_event_count']=i+1
        s['candidate_phase']=target;s['last_event_pin']=ev['event_pin']
        events.append(ev);payloads.append(payload)
    return events,payloads,s

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
    from runtime.kuuos_autonomous_mission_cycle_types_v0_21 import NON_AUTHORITY_FLAGS,state_digest
    from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import (
        validate_mission_cycle_event,apply_mission_cycle_event)
    s=e/'reassembly-v9-r21-native-non-effect-cycle-r23-r2'
    i22=e/'reassembly-v9-r21-successor-observation-plan-r22-independent'
    i18=e/'reassembly-v9-r21-non-effect-cycle-r18-independent'
    i21=e/'reassembly-v9-r21-live-evidence-learning-r21-independent'
    rs=fixed(s,R23_PIN,'SCOPED_REASSEMBLY_V9_R21_R23_R2_NATIVE_NON_EFFECT_CANDIDATE_SANDBOX_PASS',146)
    r22=fixed(i22,R22_PIN,'SCOPED_REASSEMBLY_V9_R21_R22_INDEPENDENT_PASS',74)
    r18=fixed(i18,R18_PIN,'SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',86)
    r21=fixed(i21,R21_PIN,'SCOPED_REASSEMBLY_V9_R21_R21_INDEPENDENT_PASS',42)
    need(rs['run_id']=='48260919170' and rs['tested_head']=='f4a08bda3e4ced17259fa4ecf1e2ddd2575089c3' and
         rs['independent_runner_certified'] is False and rs['R22_independent_receipt_sha256']==R22_PIN and
         rs['preflight_R1_executed'] is False and all(r['independent_runner_certified'] is True for r in (r18,r21,r22)),
         'r23_independent_scope')
    normal=s/'r21-r23-r2-normal';optimized=s/'r21-r23-r2-optimized'
    need(inventory(normal)==inventory(optimized),'r23_independent_modes')
    out.mkdir(parents=True,exist_ok=False);audits=[];faults=[];counterexamples=[]
    rows=json.loads((normal/'candidate-audit.json').read_bytes())
    need(len(rows)==12 and Counter(x['phase'] for x in rows)=={'initial':8,'shrunk':4},
         'r23_independent_rows')
    for row in rows:
        mode,m,p=(row[k] for k in ('mode','binding','plan_pin'))
        prefix='candidates/'+p+'/'
        b=member(s,rs,'r21-r23-r2-',prefix+'candidate.json');actual=json.loads(b)
        ab=member(s,rs,'r21-r23-r2-',prefix+'native-anchor.json');anchor=json.loads(ab)
        eb=member(s,rs,'r21-r23-r2-',prefix+'events.jsonl')
        pb=member(i22,r22,'r21-r22-independent-','replay/plans/'+p+'.json');plan=json.loads(pb)
        gb,lb,sb=(member(i18,r18,'r21-r18-independent-',mode+'/'+m+'/'+name)
                  for name in ('genesis.json','events.jsonl','state.json'))
        g,end=json.loads(gb),json.loads(sb);ledger=[json.loads(x) for x in lb.splitlines()]
        scope=plan['basis']['current_scope']
        record_pin=plan['basis']['live_record_pin']
        record_bytes=member(i21,r21,'r21-r21-independent-',
            'replay/records/'+mode+'/'+m+'/'+record_pin+'.json')
        record=json.loads(record_bytes)
        need(h(record_bytes)==record_pin and record['scope']==scope and
             record['outputs']['learning']==plan['basis']['learning_pin'] and
             scope['binding']==m and scope['mode']==mode and h(pb)==p and
             plan['basis']['predecessor_ledger_pin']==h(lb) and plan['basis']['predecessor_state_pin']==h(sb) and
             plan['basis']['predecessor_event_pin']==end['last_event']==ledger[-1]['event_pin'] and
             g['source_native_cycle_digest']==anchor['mission_cycle_state_digest']==state_digest(anchor) and
             anchor['mission_cycle_state_digest']==plan['basis']['native_cycle_digest'] and
             anchor['cycle_index']==anchor['completed_cycles']==2 and anchor['current_phase']=='plan' and
             anchor['non_authority']==NON_AUTHORITY_FLAGS and len(ledger)==9 and end['event_count']==9 and
             g['mode']==mode and g['binding']==m,'r23_independent_source_chain')
        events,expected,state=reconstruct(anchor,scope,p,plan,g,ledger,NON_AUTHORITY_FLAGS)
        result=dict(anchor=anchor,scope=scope,source_plan=g['source_plan_digest'],
            successor_plan_pin=p,events=events,expected_payloads=expected,state=state,
            actual_recovery_count=4,R18_ledger_exact=True,native_prefix_unchanged=True,
            candidate_cycle4_plan_reached=True,native_cycle4_activated=False,
            canonical_mission_kernel_repaired=False,active_now=False,**FLAGS)
        need(raw(anchor)==ab and pin(anchor)==row['native_anchor_pin'] and
             raw(result)==b and h(b)==row['candidate_pin'] and
             eb==b''.join(raw(ev) for ev in events) and state['candidate_phase']=='plan' and
             state['candidate_cycle_index']==4 and state['candidate_completed_cycles']==4 and
             state['active_learning_pin'] is None and
             len(state['cycle_summaries'])==2,'r23_independent_exact_reconstruction')
        audits.append(dict(mode=mode,binding=m,phase=row['phase'],candidate_pin=h(b),
             plan_pin=p,exact=True,event_count=len(events),native_anchor_pin=pin(anchor),
             research_ledger_pin=h(lb),candidate_terminal_pin=pin(state)))

    rb=(i22/'receipt.json').read_bytes()
    r21rb=(i21/'receipt.json').read_bytes()
    def fault_hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,candidates):
        before=(inventory(target),inventory(candidates))
        offered=raw(plan);anchor=result['anchor'];events=result['events'];expected=result['expected_payloads']
        contract=json.loads(live.contract);mission=json.loads(live.mission)
        def make(t=ticket,offer=offered):
            return r23.construct(rb,r21rb,boundary,bridge,live,t,target,q,offer)
        def reject(fn,reason,label,expected_inventory=before):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,'r23_independent_wrong_refusal:'+label+':'+str(ex))
            else:raise ValueError('r23_independent_fail_open:'+label)
            need((inventory(target),inventory(candidates))==expected_inventory,'r23_independent_fault_mutation')
            faults.append(dict(mode=mode,binding=bridge.pin,phase=phase,case=label,reason=reason,stores_unchanged=True))
        forged=deepcopy(ticket);forged['mac']='0'*64
        reject(lambda:make(t=forged),'r21_stale_or_wrong_live_ticket','forged_ticket')
        p=target/(q+'.json');exact=p.read_bytes()
        need(h(exact)==q,'r23_independent_entry_record')
        try:
            p.write_bytes(exact+b' ')
            corrupted=(inventory(target),inventory(candidates))
            reject(make,'r21_retained_record_bytes','corrupt_record',corrupted)
        finally:p.write_bytes(exact)
        need((inventory(target),inventory(candidates))==before,'r23_independent_corruption_restore')
        # Four real retained reads: R22 entry/final, R23 entry/final.
        read=boundary.read_retained;calls=[]
        def divergent(*args,**kw):
            actual=read(*args,**kw);calls.append(1)
            return actual if len(calls)!=4 else actual+b' '
        with patch.object(boundary,'read_retained',side_effect=divergent):
            reject(make,'r23_final_live_scope','final_read_mismatch')
        need(len(calls)==4,'r23_independent_final_read_reached')
        # The actual historical native validator/apply must reject a candidate
        # event. This is a boundary check, not a fabricated native event.
        errors=validate_mission_cycle_event(events[0],contract,mission,anchor)
        need('cycle_event_version_invalid' in errors and 'cycle_event_phase_order_invalid' in errors,
             'r23_independent_native_version_route')
        reject(lambda:apply_mission_cycle_event(contract=contract,mission_state=mission,
              cycle_state=anchor,event=events[0]),';'.join(errors),'canonical_native_rejection')
        # Counterexample to trusting fold alone: truncating both caller inputs
        # still produces a coherent earlier state. This is expected because
        # fold is internal and has no independent external endpoint authority.
        earlier=r23.fold(anchor,result['scope'],result['source_plan'],events[:5],expected[:5])
        need(earlier['candidate_cycle_index']==3 and earlier['candidate_phase']=='plan' and
             earlier['candidate_event_count']==5 and earlier!=result['state'],
             'r23_independent_unpinned_prefix_counterexample')
        # Likewise a coherent, caller-paired false verdict is accepted by the
        # low-level transition, but not by the certified construct entry.
        first=r23.fold(anchor,result['scope'],result['source_plan'],events[:1],expected[:1])
        false=deepcopy(expected[1]);false['verdict']='passed'
        ev=r23.event_for(first,false);after=r23.transition(first,ev,false)
        need(after['current_artifacts']['verify']==pin(false) and false!=expected[1] and
             all(after[k] is False for k in FLAGS),'r23_independent_untrusted_expected_counterexample')
        need((inventory(target),inventory(candidates))==before,'r23_independent_counterexample_mutation')
        counterexamples.append(dict(mode=mode,binding=bridge.pin,phase=phase,
             caller_paired_valid_prefix_accepted=True,prefix_candidate_cycle=3,prefix_event_count=5,
             caller_paired_false_verdict_accepted=True,coherent_false_verdict_pin=pin(false),
             construct_input_authentication_not_general_fold_authority=True,
             historical_native_rejected=True,stores_unchanged=True,**FLAGS))

    source=c/'integration/probe_native_non_effect_cycle_v9_r21_r23_r2.py'
    src=source.read_bytes();code=src.decode()
    anchor="        result=make();s=result['state'];anchor=result['anchor'];events=result['events'];expected=result['expected_payloads']\n"
    need(code.count(anchor)==1,'r23_independent_unique_hook')
    code=code.replace(anchor,anchor+'        independent_fault_hook(mode,phase,boundary,bridge,live,ticket,target,q,plan,result,candidates)\n')
    scope=dict(__name__='r23_independent_replay',__file__=str(source),independent_fault_hook=fault_hook)
    exec(compile(code,str(source),'exec'),scope)
    replay=out/'replay';scope['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(normal),'r23_independent_replay_exact')
    need(len(faults)==48 and Counter(x['case'] for x in faults)==
         {'forged_ticket':12,'corrupt_record':12,'final_read_mismatch':12,'canonical_native_rejection':12} and
         len(counterexamples)==12 and all(x['stores_unchanged'] for x in faults+counterexamples) and
         {(x['binding'],x['phase']) for x in counterexamples}=={(x['binding'],x['phase']) for x in audits},
         'r23_independent_additional_domain')
    refused=json.loads((replay/'refusals.json').read_bytes())
    need(len(refused)==188 and all(x['stores_unchanged'] for x in refused),'r23_independent_refusal_domain')
    (out/'reconstruction-audit.json').write_bytes(raw(audits))
    (out/'additional-faults.json').write_bytes(raw(faults))
    (out/'fold-boundary-counterexamples.json').write_bytes(raw(counterexamples))
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R23_R2_INDEPENDENT_PASS',
        sandbox_files_rehashed=146,parent_independent_files_rehashed=202,
        independently_reconstructed_candidates=12,independently_reconstructed_events=120,
        exact_live_replay=True,retained_refusals=188,additional_faults=48,
        native_candidate_event_refusals=12,unpinned_fold_counterexamples=12,
        caller_paired_false_verdict_counterexamples=12,actual_recoveries=48,
        retained_native_cycle_index=2,candidate_cycle_index=4,candidate_cycle4_plan_reached=True,
        general_fold_endpoint_authentication=False,general_fold_payload_authentication=False,
        native_cycle4_activated=False,canonical_mission_kernel_repaired=False,
        active_now=False,new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
