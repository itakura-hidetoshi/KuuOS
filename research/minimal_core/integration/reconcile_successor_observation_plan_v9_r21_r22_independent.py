"""R22 independent reconstruction, live replay and fail-closed fault audit.
No native event or production activation is constructed. Historical source
and certified research ledger remain immutable.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from collections import Counter
from hashlib import sha256
from copy import deepcopy
from dataclasses import replace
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
SCHEMA='r21-r22-research-successor-observation-plan-v1'
R22_PIN='694f2ba56b2445a2a171ca07c9c8199bb95367ef1fc2967ee9b2594516b06cbe'
R21_PIN='22cb698e2d9b8fb54529e25c4cfb560acf6422ef07848aaeb0b864e648963412'
R20_PIN='bae0aac51eef3a2e164242308bb2a5f24b13c0cd52be0bb9963bdeb74ea30af0'
R18_PIN='e3a0e33a7b5d410c6d705add7e05512cf750dbb56c4ca604a097cf16bc94fcb3'

def fixed(directory,pin_value,status,count):
    rb=(directory/'receipt.json').read_bytes()
    need(h(rb)==pin_value,'r22_independent_receipt:'+directory.name)
    r=json.loads(rb);files=inventory(directory);del files['receipt.json']
    need(r['status']==status and len(files)==count and files==r['files'],
         'r22_independent_inventory:'+directory.name)
    return r

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r22 as r22
    s=e/'reassembly-v9-r21-successor-observation-plan-r22'
    i21=e/'reassembly-v9-r21-live-evidence-learning-r21-independent'
    i20=e/'reassembly-v9-r21-evidence-bound-learning-r20-independent'
    i18=e/'reassembly-v9-r21-non-effect-cycle-r18-independent'
    rs=fixed(s,R22_PIN,'SCOPED_REASSEMBLY_V9_R21_R22_SUCCESSOR_PLAN_SANDBOX_PASS',68)
    r21=fixed(i21,R21_PIN,'SCOPED_REASSEMBLY_V9_R21_R21_INDEPENDENT_PASS',42)
    r20=fixed(i20,R20_PIN,'SCOPED_REASSEMBLY_V9_R21_R20_INDEPENDENT_PASS',150)
    r18=fixed(i18,R18_PIN,'SCOPED_REASSEMBLY_V9_R21_R18_INDEPENDENT_PASS',86)
    need(rs['tested_head']=='fdc32b28fef043a6c2c6295d79461cb980767f00' and rs['run_id']=='48228523896' and
         rs['independent_runner_certified'] is False and rs['R21_independent_receipt_sha256']==R21_PIN and
         r21['independent_runner_certified'] is True and r20['independent_runner_certified'] is True and
         r18['independent_runner_certified'] is True,'r22_independent_scope')
    normal=s/'r21-r22-normal';optimized=s/'r21-r22-optimized'
    need(inventory(normal)==inventory(optimized),'r22_independent_parent_normal_optimized')
    out.mkdir(parents=True,exist_ok=False)
    audit=[];faults=[]
    rows=json.loads((normal/'successor-plans.json').read_bytes())
    need(len(rows)==12 and Counter(x['phase'] for x in rows)=={'initial':8,'shrunk':4},'r22_independent_row_domain')

    # Reconstruct every candidate directly from separately pinned parent
    # evidence rather than calling R22.prepare for the expected value.
    def member(d,r,stem,mode,binding,name):
        a=f'{stem}normal/{mode}/{binding}/{name}'
        b=f'{stem}optimized/{mode}/{binding}/{name}'
        data=(d/a).read_bytes()
        need(data==(d/b).read_bytes() and h(data)==r['files'][a]==r['files'][b],
             'r22_independent_member:'+name)
        return data
    for row in rows:
        mode,m,q,p=(row[k] for k in ('mode','binding','record_pin','plan_pin'))
        record_bytes=member(i21,r21,'r21-r21-independent-','replay/records/'+mode,m,q+'.json')
        rec=json.loads(record_bytes)
        need(h(record_bytes)==q and rec['scope']['binding']==m and rec['scope']['mode']==mode and
             rec['scope']['requested_research_cycle']==4 and rec['retained_not_authority'] is True and
             rec['future_eligible_in_requested_research_cycle'] is True,'r22_independent_live_member')
        gb,lb,sb=(member(i18,r18,'r21-r18-independent-',mode,m,n) for n in
                  ('genesis.json','events.jsonl','state.json'))
        g,state=json.loads(gb),json.loads(sb)
        ledger=[json.loads(x) for x in lb.splitlines()]
        need(len(ledger)==9 and state['event_count']==9 and state['cycle_index']==3 and
             state['phase']=='replan' and ledger[-1]['event_pin']==state['last_event'] and
             state['artifacts']['learn']['active_from_cycle']==4 and
             state['artifacts']['learn']['active_now'] is False and
             g['source_native_cycle_index']==2 and g['mode']==mode and g['binding']==m,
             'r22_independent_predecessor')
        outputs={k:member(i20,r20,'r21-r20-independent-',mode,m,k+'.json') for k in
                 ('admission','verification','belief','learning')}
        need(rec['outputs']=={k:h(v) for k,v in outputs.items()},'r22_independent_output_roots')
        learn=json.loads(outputs['learning'])
        need(learn['source_endpoint']['ledger_sha256']==h(lb) and
             learn['source_endpoint']['state_sha256']==h(sb) and learn['source_endpoint']['binding']==m and
             learn['active_from_cycle']==4 and learn['future_only'] is True and learn['active_now'] is False,
             'r22_independent_learning_endpoint')
        checks=learn['required_checks']
        need(checks==['fixed_independent_receipt','exact_observation_bytes','source_roots',
             'actual_isolated_reobservation','native_learning_replay','counterexample_retention'],
             'r22_independent_learning_checks')
        basis=dict(schema=SCHEMA,mode=mode,binding=m,independent_receipt_pin=R21_PIN,
             live_record_pin=q,current_scope=rec['scope'],predecessor_ledger_pin=h(lb),
             predecessor_state_pin=h(sb),predecessor_event_pin=state['last_event'],
             learning_pin=h(outputs['learning']),belief_pin=h(outputs['belief']),
             verification_pin=h(outputs['verification']),required_checks=checks,requested_research_cycle=4,
             route='OBSERVATION_PLAN',observation_targets=g['observation_targets'],
             steps=[dict(step='reobserve',effectful=False,checks=checks),
                    dict(step='verify',effectful=False,depends_on=['reobserve'])],
             native_cycle_index=2,native_cycle_digest=g['source_native_cycle_digest'],
             native_obstruction=g['source_native_obstruction'],future_only=True,active_now=False,
             native_cycle4_activated=False,canonical_mission_kernel_repaired=False,**FLAGS)
        event=dict(schema=SCHEMA,kind='RESEARCH_SUCCESSOR_PLAN_CANDIDATE',
             predecessor_phase='replan',predecessor_cycle_index=3,predecessor_event_count=9,
             predecessor_event_pin=state['last_event'],requested_research_cycle=4,candidate_phase='plan',
             plan_basis_pin=pin(basis),active_now=False,**FLAGS)
        expected=dict(basis=basis,event=event,event_pin=pin(event),research_successor_constructed=True,
             retained_prefix_unchanged=True,native_predecessor_unchanged=True,active_now=False,
             formal_descent=False,full_integration=False,**FLAGS)
        actual=(normal/'plans'/(p+'.json')).read_bytes()
        need(h(actual)==p and actual==raw(expected) and row['native_obstruction']==basis['native_obstruction'],
             'r22_independent_reconstruction')
        audit.append(dict(mode=mode,binding=m,phase=row['phase'],plan_pin=p,record_pin=q,
             endpoint_state_pin=h(sb),learning_pin=h(outputs['learning']),exact=True))
    need(len({x['plan_pin'] for x in audit})==12,'r22_independent_distinct_plans')

    rb=(i21/'receipt.json').read_bytes()
    def fault_hook(mode,phase,boundary,bridge,live,ticket,target,q,plans):
        before=(inventory(target),inventory(plans))
        def make(l=live,t=ticket):
            return r22.prepare(rb,boundary,bridge,l,4,t,target,q)
        def reject(fn,reason,label,expected_inventory=before):
            try:fn()
            except ValueError as ex:need(str(ex)==reason,'r22_independent_wrong_refusal:'+label+':'+str(ex))
            else:raise ValueError('r22_independent_fail_open:'+label)
            need((inventory(target),inventory(plans))==expected_inventory,'r22_independent_fault_mutation')
            faults.append(dict(mode=mode,binding=bridge.pin,phase=phase,case=label,reason=reason,stores_unchanged=True))
        forged=deepcopy(ticket);forged['mac']='0'*64
        reject(lambda:make(t=forged),'r21_stale_or_wrong_live_ticket','forged_live_ticket')
        reject(lambda:make(l=replace(live,product_expected='0'*64)),
               'r21_live_source_binding','wrong_live_learning_root')
        p=target/(q+'.json');original=p.read_bytes()
        need(h(original)==q,'r22_independent_record_before_fault')
        try:
            p.write_bytes(original+b' ')
            corrupt=(inventory(target),inventory(plans))
            reject(make,'r21_retained_record_bytes','corrupted_retained_record',corrupt)
        finally:p.write_bytes(original)
        need((inventory(target),inventory(plans))==before,'r22_independent_corruption_restore')
        # The first and last retained reads genuinely execute. Inject a
        # divergent return only at the final check; no real owner mutation.
        read=boundary.read_retained;calls=[]
        def divergent(*args,**kw):
            actual=read(*args,**kw);calls.append(1)
            return actual if len(calls)==1 else actual+b' '
        with patch.object(boundary,'read_retained',side_effect=divergent):
            reject(make,'r22_final_live_revalidation','post_construction_live_read_mismatch')
        need(len(calls)==2,'r22_independent_final_read_reached')

    source=c/'integration/probe_successor_observation_plan_v9_r21_r22.py'
    src=source.read_bytes();code=src.decode()
    anchor='        plan=make()\n'
    need(code.count(anchor)==1,'r22_independent_unique_hook')
    code=code.replace(anchor,anchor+'        independent_fault_hook(mode,phase,boundary,bridge,live,ticket,target,q,plans)\n')
    scope=dict(__name__='r22_independent_replay',__file__=str(source),independent_fault_hook=fault_hook)
    exec(compile(code,str(source),'exec'),scope)
    replay=out/'replay';scope['run'](repo,replay)
    need(source.read_bytes()==src and inventory(replay)==inventory(normal),'r22_independent_replay_exact')
    need(len(faults)==48 and Counter(x['case'] for x in faults)==
         {'forged_live_ticket':12,'wrong_live_learning_root':12,'corrupted_retained_record':12,
          'post_construction_live_read_mismatch':12} and
         {(x['binding'],x['phase']) for x in faults}=={(x['binding'],x['phase']) for x in audit} and
         all(n==4 for n in Counter((x['binding'],x['phase']) for x in faults).values()) and
         all(x['stores_unchanged'] for x in faults),'r22_independent_fault_domain')
    refusals=json.loads((replay/'refusals.json').read_bytes())
    need(len(refusals)==104 and all(x['stores_unchanged'] for x in refusals),'r22_independent_refusals')
    (out/'reconstruction-audit.json').write_bytes(raw(audit))
    (out/'additional-faults.json').write_bytes(raw(faults))
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R22_INDEPENDENT_PASS',
         sandbox_files_rehashed=68,parent_independent_files_rehashed=278,
         independently_reconstructed_plans=12,exact_live_replay=True,
         retained_refusals=104,additional_faults=48,
         retained_native_cycle_index=2,requested_research_cycle=4,
         research_cycle4_activated=False,native_cycle4_activated=False,
         canonical_mission_kernel_repaired=False,active_now=False,
         new_native_mission_event_issued=False,new_native_learn_receipt_issued=False,
         formal_descent=False,full_integration=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
