"""R22 actual live successor candidate and native-obstruction regression.
Reexecute the R21 live probe using ephemeral callbacks; preserve parent bytes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256
from collections import Counter
import json,sys

def need(ok,reason):
    if not ok:raise ValueError(reason)

def h(b):return sha256(b).hexdigest()

def inventory(d):
    return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}

def run(repo,out):
    c=repo/'research/minimal_core'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r22 as r22
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,pin,FLAGS
    saved=c/'evidence/integration/reassembly-v9-r21-live-evidence-learning-r21-independent'
    rb=(saved/'receipt.json').read_bytes();r=r22.receipt(rb)
    files=inventory(saved);del files['receipt.json']
    need(len(files)==42 and files==r['files'],'r22_parent_file_domain')
    parent=saved/'r21-r21-independent-normal/replay'
    need(inventory(parent)==inventory(saved/'r21-r21-independent-optimized/replay'),
         'r22_parent_normal_optimized')
    out.mkdir(parents=True,exist_ok=False);plans=out/'plans';plans.mkdir()
    rows=[];refusals=[]
    def reject(fn,reason,label,phase,bridge,target):
        before=(inventory(target),inventory(plans))
        try:fn()
        except ValueError as ex:need(str(ex)==reason,'r22_wrong_refusal:'+label+':'+str(ex))
        else:raise ValueError('r22_fail_open:'+label)
        need(before==(inventory(target),inventory(plans)),'r22_refusal_mutation')
        refusals.append(dict(binding=bridge.pin,phase=phase,case=label,reason=reason,stores_unchanged=True))

    def eligible(mode,phase,boundary,bridge,live,ticket,target,q):
        before=inventory(target)
        def make(cycle=4,receipt=rb,record_pin=q):
            return r22.prepare(receipt,boundary,bridge,live,cycle,ticket,target,record_pin)
        for cycle in (3,5,True):
            reject(lambda:make(cycle=cycle),'r22_future_cycle','wrong_cycle:'+str(cycle),phase,bridge,target)
        reject(lambda:make(receipt=rb+b' '),'r22_R21_independent_receipt','modified_receipt',phase,bridge,target)
        reject(lambda:make(record_pin='0'*64),'r21_retained_scope','wrong_record_pin',phase,bridge,target)
        plan=make()
        need(plan==make() and inventory(target)==before,'r22_candidate_determinism')
        b=plan['basis'];e=plan['event']
        need(b['mode']==mode and b['binding']==bridge.pin and b['live_record_pin']==q and
             b['requested_research_cycle']==4 and b['native_cycle_index']==2 and
             b['route']=='OBSERVATION_PLAN' and all(not s['effectful'] for s in b['steps']) and
             plan['event_pin']==pin(e) and e['plan_basis_pin']==pin(b) and
             e['predecessor_event_pin']==b['predecessor_event_pin'] and
             plan['research_successor_constructed'] is True and plan['retained_prefix_unchanged'] is True and
             plan['native_predecessor_unchanged'] is True and
             all(obj[k] is False for obj in (plan,b,e) for k in FLAGS) and
             all(obj['active_now'] is False for obj in (plan,b,e)), 'r22_successor_scope')
        p=pin(plan);path=plans/(p+'.json');need(not path.exists(),'r22_duplicate_candidate')
        path.write_bytes(raw(plan))
        rows.append(dict(mode=mode,phase=phase,binding=bridge.pin,record_pin=q,plan_pin=p,
             native_obstruction=b['native_obstruction'],native_cycle_index=2,requested_research_cycle=4))

    def denied(phase,bridge,boundary,live,y,target):
        reject(lambda:r22.prepare(rb,boundary,bridge,live,4,y['initial_ticket'],target,y['initial_pin']),
               'r21_stale_or_wrong_live_ticket','lifecycle',phase,bridge,target)

    def unavailable(mode,label,bridge,boundary,live,y,target,why):
        reject(lambda:r22.prepare(rb,boundary,bridge,live,4,y['initial_ticket'],target,y['initial_pin']),
               why,'unavailable',label,bridge,target)

    source=c/'integration/probe_live_evidence_learning_v9_r21_r21.py'
    src=source.read_bytes();code=src.decode()
    for anchor,addition in [
        ("            good_records.append(dict(mode=mode,manifest=m,phase=phase,record_pin=q))\n",
         '            r22_eligible(mode,phase,boundary,bridge,live,ticket,target,q)\n'),
        ("                stages.append(dict(mode=mode,manifest=m,phase=phase,decision='HOLD',\n                    current_source_reason=reason,refusals=[denied,stale],**FLAGS))\n",
         '                r22_denied(phase,bridge,boundary,live,y,target)\n'),
        ("            need(y['initial_ticket'] is not None,'r21_unavailable_before_initial')\n",
         '            r22_unavailable(mode,label,bridge,boundary,live,y,target,why)\n')]:
        need(code.count(anchor)==1,'r22_unique_parent_anchor')
        code=code.replace(anchor,anchor+addition)
    scope=dict(__name__='r22_live_parent_replay',__file__=str(source),
               r22_eligible=eligible,r22_denied=denied,r22_unavailable=unavailable)
    exec(compile(code,str(source),'exec'),scope)
    replay=out/'replay';scope['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(parent),'r22_parent_replay_exact')
    need(len(rows)==12 and Counter(q['phase'] for q in rows)=={'initial':8,'shrunk':4} and
         len({q['plan_pin'] for q in rows})==12 and len(inventory(plans))==12,
         'r22_plan_domain')
    kinds=Counter(q['case'] for q in refusals)
    need(kinds=={'wrong_cycle:3':12,'wrong_cycle:5':12,'wrong_cycle:True':12,'modified_receipt':12,
                 'wrong_record_pin':12,'lifecycle':20,'unavailable':24} and
         all(q['stores_unchanged'] for q in refusals),'r22_refusal_domain')
    need(len({(q['binding'],q['phase']) for q in rows})==12,'r22_binding_phase_domain')
    (out/'successor-plans.json').write_bytes(raw(rows))
    (out/'refusals.json').write_bytes(raw(refusals))
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R22_SUCCESSOR_PLAN_SANDBOX_PASS',
        parent_independent_files_rehashed=42,exact_R21_live_replay=True,
        actual_native_obstruction_observations=12,research_successor_candidates=12,
        lifecycle_refusals=20,unavailable_refusals=24,explicit_refusals=60,
        retained_native_cycle_index=2,requested_research_cycle=4,
        certified_research_prefix_unchanged=True,canonical_mission_kernel_repaired=False,
        research_cycle4_activated=False,native_cycle4_activated=False,active_now=False,
        new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
        formal_descent=False,full_integration=False,**FLAGS)
    (out/'result.json').write_bytes(raw(result));print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
