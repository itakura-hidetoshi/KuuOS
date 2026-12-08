"""Run the fixed native fixture through one v0.2 writer and original R23 codec.

The fixture's host effect is generated only by its original local test builder.
Replaying stored events does not invoke a host. This is a finite fixture,
not production adoption, not an authenticated global cycle.
"""
from dataclasses import replace
from pathlib import Path
import importlib.util
import json
import sys
import tempfile
from runtime import kuuos_minimal_core_v0_2 as core
from runtime import kuuos_minimal_core_reassembly_v9_r17 as r
from runtime.kuuos_qi_world_native_full_cycle_v1_3 import build_native_full_cycle_receipt,validate_native_full_cycle_receipt
from runtime.kuuos_belief_os_types_v0_1 import sha
from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
from runtime.kuuos_plan_os_kernel_v0_1 import build_plan_phase_activation_receipt
from runtime.kuuos_act_os_kernel_v0_1 import build_initial_act_state
from runtime.kuuos_observe_os_kernel_v0_1 import build_initial_observe_state
from runtime.kuuos_verify_os_kernel_v0_1 import build_initial_verify_state
from runtime.kuuos_learn_os_kernel_v0_1 import build_initial_learn_state

STEMS=('decision','plural','wa','plan','act','observe','verify','learn')
UPPER={'DecisionOSPlural':('plural_id','thresholds'),'DecisionOSWa':('wa_id','weights','thresholds'),
       'PlanOS':('plan_id','plan_budget','maximum_step_risk')}
LOWER={'ActOS':('act_id','plan_state',build_initial_act_state),
       'ObserveOS':('observe_id','act_state',build_initial_observe_state),
       'VerifyOS':('verify_id','observe_state',build_initial_verify_state),
       'LearnOS':('learn_id','verify_state',build_initial_learn_state)}

def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(s):return tuple(p.read_bytes() for p in (s.genesis_path,s.ledger_path,s.snapshot_path))
def load_codec(repo):
    p=repo/'research/minimal_core/r23/memory_image.py'
    spec=importlib.util.spec_from_file_location('r23_fixed_codec',p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    return m
def write(p,v):
    with p.open('xb') as f:f.write(json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()+b'\n')
def run(repo,out):
    m=load_codec(repo);out.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory(prefix='r17-native-cycle-') as d:
        t=Path(d);src=t/'original';dst=t/'replayed'
        full=build_native_full_cycle_receipt(src)
        need(not validate_native_full_cycle_receipt(full),'original_fixture_validation')
        states=full['native_artifacts']
        stores={name:core._new_store(name,(src/stem if i<5 else src/'downstream'/stem))[0]
                for i,(name,stem) in enumerate(zip(r.NAMES,STEMS))}
        initial={name:json.loads(s.genesis_path.read_bytes()) for name,s in stores.items()}
        baseline={name:raw(s) for name,s in stores.items()}
        roots={name:dst/stem for name,stem in zip(r.NAMES,STEMS)}
        tips={};terminal={};counts={};receipts={};initial_checks=[];rejects=[]
        for i,name in enumerate(r.NAMES):
            store=core._new_store(name,roots[name])[0];g=initial[name]
            if i==0:store.initialize(g)
            else:
                prev=r.NAMES[i-1];one=terminal[prev]
                key=prev+'->'+name
                if name=='PlanOS':
                    receipts[key]=build_replan_wa_activation_receipt(
                        state=one,mission_cycle_phase='replan',
                        mission_cycle_state_digest=g['mission_cycle_state_digest'],
                        replan_receipt_digest=g['replan_receipt_digest'],
                        next_plan_basis_digest=g['next_plan_basis_digest'],now_ms=50_000)
                    need(receipts[key]['wa_activation_receipt_digest']==g['replan_activation_receipt_digest'],'wa_receipt_identity')
                if name=='ActOS':
                    receipts[key]=build_plan_phase_activation_receipt(
                        state=one,mission_cycle_phase='plan',
                        mission_cycle_state_digest=sha('native-full-cycle-plan-phase-state'),
                        plan_phase_receipt_digest=sha('native-full-cycle-plan-phase-receipt'),now_ms=80_000)
                    need(receipts[key]['plan_activation_receipt_digest']==g['plan_activation_receipt_digest'],'plan_receipt_identity')
                if name in UPPER:
                    cfg={k:g[k] for k in UPPER[name]};cfg['now_ms']=g['updated_at_ms']
                    h=core.initialize_successor(prev,roots[prev],name,roots[name],
                        expected_source_tip=tips[prev],config=cfg,replan_activation_receipt=receipts.get(key))
                    need(h.target.state==g and h.source_tip==tips[prev],'upper_genesis:'+name)
                else:
                    ident,arg,build=LOWER[name]
                    kw={ident:g[ident],arg:one,'now_ms':g['updated_at_ms']}
                    if name=='ActOS':kw['plan_activation_receipt']=receipts[key]
                    constructed=build(**kw)
                    need(constructed==g,'lower_genesis:'+name)
                    # Fixture-only local initialization, not a generic lower writer.
                    store.initialize(constructed)
                initial_checks.append(key)
            need(store.genesis_path.read_bytes()==baseline[name][0],'genesis_bytes:'+name)
            tip=core.observe_native(name,roots[name]).tip
            rows=[json.loads(line) for line in baseline[name][1].splitlines()]
            need(bool(rows),'empty_original_ledger:'+name)
            for row in rows:
                x=core.commit_native(name,roots[name],row['event'],expected_tip=tip)
                need(x.result['status']=='APPLIED' and x.tip.commit_digest==row[STEMS[i]+'_store_commit_digest'],'native_row:'+name)
                tip=core.observe_native(name,roots[name]).tip
                need(tip==x.tip,'native_tip:'+name)
            observed=core.observe_native(name,roots[name])
            need(raw(store)==baseline[name] and observed.state==states[name],'native_exact_bytes:'+name)
            before=raw(store)
            for event,status in ((rows[0]['event'],'REPLAYED'),({},'REJECTED')):
                x=core.commit_native(name,roots[name],event,expected_tip=tip)
                need(x.result['status']==status and x.tip==tip and raw(store)==before,'native_no_write:'+name+':'+status)
                rejects.append([name,status])
            tips[name]=tip;terminal[name]=observed.state;counts[name]=len(rows)
        audit=r.audit_cycle(roots,tips,receipts)
        # Preserve actual per-edge observations even if a genuine original
        # fixture reveals a compatibility obstruction.
        write(out/'edges.json',dict(status=audit['status'],errors=audit['errors'],missing=audit['missing'],edges=audit['edges']))
        need(audit['status']==r.STATUS and len(audit['edges'])==7,'native_typed_cycle:'+str(audit['errors'])+str(audit['missing']))
        need(all(audit['nodes'][n]['state']==states[n] for n in r.NAMES),'full_cycle_receipt_binding')
        need(terminal['DecisionOS']['source_belief_receipt_digest']==states['BeliefOSReceipt']['belief_gerbe_receipt_digest'],'belief_decision_binding')
        controls=[]
        bad=dict(tips);bad.pop('LearnOS')
        controls.append(('missing_tip',r.audit_cycle(roots,bad,receipts)['status'],'NO_DATA'))
        bad=dict(tips);bad['PlanOS']=replace(tips['PlanOS'],ledger_sha256='0'*64)
        controls.append(('wrong_tip',r.audit_cycle(roots,bad,receipts)['status'],'BLOCKED'))
        bad=dict(receipts);bad.pop('PlanOS->ActOS')
        controls.append(('missing_activation',r.audit_cycle(roots,tips,bad)['status'],'NO_DATA'))
        bad=dict(receipts);bad['PlanOS->ActOS']={}
        controls.append(('empty_activation',r.audit_cycle(roots,tips,bad)['status'],'NO_DATA'))
        bad=dict(receipts);bad['PlanOS->ActOS']=dict(receipts['PlanOS->ActOS'],plan_activation_receipt_digest='0'*64)
        controls.append(('contradictory_activation',r.audit_cycle(roots,tips,bad)['status'],'BLOCKED'))
        need(all(got==want for _,got,want in controls),'control_results:'+str(controls))
        docs={}
        for n in r.NAMES:
            for key,data in audit['nodes'][n]['documents'].items():
                docs[n+'/'+key]=('jsonl' if key.endswith('jsonl') else 'json',data)
        docs['BeliefOS/receipt.json']=('json',m.seal(states['BeliefOSReceipt'])+b'\n')
        docs['native-cycle/receipt.json']=('json',m.seal(full)+b'\n')
        packed=m.pack(docs);pins={k:m.h(v[1]) for k,v in docs.items()}
        need(all(m.unpack(packed,k,pins[k])==v[1] for k,v in docs.items()),'all_original_bytes_restored')
        # Dependence follows validated source links, not equal content.
        chain=('BeliefOS',)+r.NAMES
        parents={n:[] if i==0 else [chain[i-1]] for i,n in enumerate(chain)}
        closure={n:sorted(m.affected(parents,{n})) for n in chain}
        need(all(set(closure[n])==set(chain[i:]) for i,n in enumerate(chain)),'explicit_causal_closure')
        try:m.unpack(packed,'absent','0'*64)
        except m.Missing:pass
        else:raise ValueError('absent_root_not_missing')
        try:m.unpack(packed,'PlanOS/snapshot.json','0'*64)
        except m.Conflict:pass
        else:raise ValueError('wrong_pin_not_conflict')
        need(all(raw(stores[n])==baseline[n] for n in r.NAMES),'original_source_mutation')
        need(all(raw(core._new_store(n,roots[n])[0])==baseline[n] for n in r.NAMES),'audit_mutated_native_bytes')
        write(out/'native-cycle-receipt.json',full)
        write(out/'memory-image.json',packed)
        write(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R17_NATIVE_CYCLE_PASS',
            native_stores=8,typed_edges=7,actual_initializations=initial_checks,
            native_event_counts=counts,native_events=sum(counts.values()),native_replay_and_rejection=rejects,
            controls=controls,root_sha256=pins,exact_restored_roots=len(docs),shared_objects=len(packed['objects']),
            original_bytes=sum(len(v[1]) for v in docs.values()),compact_bytes=len(m.seal(packed))+1,
            belief_decision_link=True,explicit_causal_closure=closure,authority=False,execution_permission=False,
            full_integration=False,global_atomicity=False,global_revocation_certified=False,
            formal_descent=False,source_retirement=False,learn_next_cycle_connected=False,
            memoryos_live_read_authority_connected=False,self_organization_connected=False,
            all_stage_operational_connections_certified=False,R16_independent_pending=True))
    print('SCOPED_REASSEMBLY_V9_R17_NATIVE_CYCLE_PASS',flush=True)
if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
