"""R23 R2 actual native non-effect transition candidate, anchored to R22.
Run the R22 lifecycle again with scoped callbacks; retain all old sources.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256
from collections import Counter
from copy import deepcopy
import json,sys

def need(ok,reason):
    if not ok:raise ValueError(reason)

def h(b):return sha256(b).hexdigest()

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,pin,FLAGS
    from runtime.kuuos_autonomous_mission_cycle_kernel_v0_21 import validate_mission_cycle_state
    saved=e/'reassembly-v9-r21-successor-observation-plan-r22-independent'
    rb=(saved/'receipt.json').read_bytes();r=r23.receipt(rb)
    files=inventory(saved);del files['receipt.json']
    need(len(files)==74 and files==r['files'],'r23_R22_file_inventory')
    parent=saved/'r21-r22-independent-normal/replay'
    need(inventory(parent)==inventory(saved/'r21-r22-independent-optimized/replay'),'r23_R22_exact_modes')
    r21rb=(e/'reassembly-v9-r21-live-evidence-learning-r21-independent/receipt.json').read_bytes()
    out.mkdir(parents=True,exist_ok=False)
    candidates=out/'candidates';candidates.mkdir()
    rows=[];refusals=[];initial_plans={}

    def reject(fn,reason,case,phase,bridge,target):
        before=(inventory(target),inventory(candidates))
        try:fn()
        except ValueError as ex:need(str(ex)==reason,'r23_wrong_refusal:'+case+':'+str(ex))
        else:raise ValueError('r23_fail_open:'+case)
        need((inventory(target),inventory(candidates))==before,'r23_refusal_store_mutation')
        refusals.append(dict(binding=bridge.pin,phase=phase,case=case,reason=reason,stores_unchanged=True))

    def eligible(mode,phase,boundary,bridge,live,ticket,target,q,plan):
        offered=raw(plan)
        before=inventory(target)
        if phase=='initial':
            initial_plans[bridge.pin]=offered
        def make(receipt=rb,offered_bytes=offered):
            return r23.construct(receipt,r21rb,boundary,bridge,live,ticket,target,q,offered_bytes)
        reject(lambda:make(receipt=rb+b' '),'r23_R22_independent_receipt','wrong_receipt',phase,bridge,target)
        reject(lambda:make(offered_bytes=offered+b' '),'r23_R22_live_plan','changed_plan_bytes',phase,bridge,target)
        result=make();s=result['state'];anchor=result['anchor'];events=result['events'];expected=result['expected_payloads']
        need(result['actual_recovery_count']==4 and result['R18_ledger_exact'] is True and
             result['native_prefix_unchanged'] is True and result['successor_plan_pin']==h(offered) and
             result['candidate_cycle4_plan_reached'] is True and s['schema']==r23.SCHEMA and
             s['anchor_pin']==pin(anchor) and s['native_prefix_event_count']==anchor['event_count'] and
             anchor['current_phase']=='plan' and anchor['cycle_index']==2 and
             not validate_mission_cycle_state(anchor,json.loads(live.contract),json.loads(live.mission)) and
             s['candidate_cycle_index']==4 and s['candidate_completed_cycles']==4 and
             s['candidate_phase']=='plan' and s['candidate_event_count']==len(events)==10 and
             [e['to_phase'] for e in events]==['observe','verify','learn','replan','plan']*2 and
             [e['cycle_index'] for e in events]==[2]*4+[3]*5+[4] and
             [events[1]['payload']['verdict'],events[6]['payload']['verdict']]==['failed','passed'] and
             len(s['cycle_summaries'])==2 and [x['cycle_index'] for x in s['cycle_summaries']]==[2,3] and
             all('act' not in x['artifacts'] and x['effect_receipt_present'] is False for x in s['cycle_summaries']) and
             s['active_learning_pin'] is None and
             all(obj[k] is False for obj in [result,s,*events] for k in FLAGS),'r23_candidate_scope')
        need(inventory(target)==before,'r23_candidate_source_immutable')
        def fold(evs):
            return r23.fold(anchor,result['scope'],result['source_plan'],evs,expected)
        def changed(index,field,value):
            evs=deepcopy(events);evs[index][field]=value
            evs[index]['event_pin']=pin({k:v for k,v in evs[index].items() if k!='event_pin'})
            return evs
        bad_cases=[
            ('act_in_non_effect_route',changed(0,'to_phase','act')),
            ('wrong_cycle',changed(0,'cycle_index',4)),
            ('wrong_state',changed(0,'source_state_pin','0'*64)),
            ('false_verdict',changed(1,'payload',dict(events[1]['payload'],verdict='passed'))),
            ('authority_escalation',changed(0,'execution_permission',True)),
            ('early_learning',changed(4,'payload',dict(events[4]['payload'],active_from_cycle=2))),
            ('wrong_successor_plan',changed(9,'payload',dict(events[9]['payload'],successor_plan_pin='0'*64))),
            ('reordered_events',[events[1],events[0],*events[2:]])]
        for label,evs in bad_cases:
            reject(lambda:fold(evs),'r23_event_binding',label,phase,bridge,target)
        reject(lambda:fold(events[:5]),'r23_fixed_endpoint_length','valid_prefix_not_terminal',phase,bridge,target)
        extra={'samples':[]};ev=r23.event_for(s,extra)
        reject(lambda:r23.transition(s,ev,extra),'r23_cycle_bound','cycle4_execution_not_authorized',phase,bridge,target)
        need(fold(events)==s,'r23_full_fold')
        root=candidates/(h(offered));root.mkdir()
        # Cold reconstruction of the exact candidate evidence, not a new
        # native persistent mission store. Expected payloads stay bound to
        # the actual observations above, not to arbitrary disk metadata.
        (root/'candidate.json').write_bytes(raw(result))
        (root/'events.jsonl').write_bytes(b''.join(raw(ev) for ev in events))
        (root/'native-anchor.json').write_bytes(raw(anchor))
        recovered=json.loads((root/'candidate.json').read_bytes())
        evs=[json.loads(x) for x in (root/'events.jsonl').read_bytes().splitlines()]
        a=json.loads((root/'native-anchor.json').read_bytes())
        need(recovered==result and raw(a)==raw(anchor) and evs==events and
             r23.fold(a,result['scope'],result['source_plan'],evs,expected)==s,'r23_cold_candidate_replay')
        rows.append(dict(mode=mode,phase=phase,binding=bridge.pin,plan_pin=h(offered),
             candidate_pin=pin(result),native_anchor_pin=pin(anchor),
             candidate_events=len(events),actual_recoveries=4,candidate_completed_cycles=4,
             native_cycle_index=2,cold_replay_exact=True))

    def denied(phase,bridge,boundary,live,y,target):
        reject(lambda:r23.construct(rb,r21rb,boundary,bridge,live,y['initial_ticket'],target,
             y['initial_pin'],initial_plans[bridge.pin]),'r21_stale_or_wrong_live_ticket','lifecycle',phase,bridge,target)
    def unavailable(mode,label,bridge,boundary,live,y,target,why):
        reject(lambda:r23.construct(rb,r21rb,boundary,bridge,live,y['initial_ticket'],target,
             y['initial_pin'],initial_plans[bridge.pin]),why,'unavailable',label,bridge,target)

    source=c/'integration/probe_successor_observation_plan_v9_r21_r22.py'
    src=source.read_bytes();code=src.decode()
    anchors=[
        ("        plan=make()\n","        r23_eligible(mode,phase,boundary,bridge,live,ticket,target,q,plan)\n"),
        ("               'r21_stale_or_wrong_live_ticket','lifecycle',phase,bridge,target)\n",
         "        r23_denied(phase,bridge,boundary,live,y,target)\n"),
        ("               why,'unavailable',label,bridge,target)\n",
         "        r23_unavailable(mode,label,bridge,boundary,live,y,target,why)\n")]
    for anchor,addition in anchors:
        need(code.count(anchor)==1,'r23_unique_parent_hook')
        code=code.replace(anchor,anchor+addition)
    scope=dict(__name__='r23_R22_live_replay',__file__=str(source),
               r23_eligible=eligible,r23_denied=denied,r23_unavailable=unavailable)
    exec(compile(code,str(source),'exec'),scope)
    replay=out/'replay';scope['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(parent),'r23_R22_replay_exact')
    counts=Counter(x['case'] for x in refusals)
    labels=('wrong_receipt','changed_plan_bytes','act_in_non_effect_route','wrong_cycle','wrong_state',
            'false_verdict','authority_escalation','early_learning','wrong_successor_plan',
            'reordered_events','valid_prefix_not_terminal','cycle4_execution_not_authorized')
    need(len(rows)==12 and Counter(x['phase'] for x in rows)=={'initial':8,'shrunk':4} and
         len({x['candidate_pin'] for x in rows})==12 and len(inventory(candidates))==36 and
         counts==dict({k:12 for k in labels},lifecycle=20,unavailable=24) and
         all(x['stores_unchanged'] for x in refusals),'r23_candidate_and_refusal_domain')
    (out/'candidate-audit.json').write_bytes(raw(rows))
    (out/'refusals.json').write_bytes(raw(refusals))
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R23_R2_NATIVE_NON_EFFECT_CANDIDATE_SANDBOX_PASS',
        parent_independent_files_rehashed=74,exact_R22_live_replay=True,
        candidate_bindings=12,actual_recoveries=48,actual_R18_events_reobserved=108,
        candidate_events=120,candidate_cycle_closures=24,cold_candidate_replays=12,
        explicit_refusals=144,lifecycle_refusals=20,unavailable_refusals=24,
        retained_native_cycle_index=2,candidate_cycle_index=4,
        candidate_cycle4_plan_reached=True,native_cycle4_activated=False,
        canonical_mission_kernel_repaired=False,active_now=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,**FLAGS)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
