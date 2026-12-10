"""R29 focused worker fixture plus fresh candidate cycle construction.
No recursive historical CI. No serialized live tickets.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256,sha1
from unittest.mock import patch
from copy import deepcopy
import json,sys
STATUS='SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(v):return (json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def fixed(d,pin,status,count):
    b=(d/'receipt.json').read_bytes();r=json.loads(b);f=inventory(d);del f['receipt.json']
    need(blob(b)==pin and r['status']==status and len(f)==count and f==r['files'],'r29_fixed:'+d.name)
    return b,r

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for p in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/p))
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r29 as m
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r28 as r28
    d=e/'reassembly-v9-r21-live-archival-connection-r28-independent'
    rb28,r=fixed(d,m.BLOB,'SCOPED_REASSEMBLY_V9_R21_R28_INDEPENDENT_PASS',20)
    ab28=(d/'r21-r28-independent-normal/independent-observations.json').read_bytes()
    rows=m.fixed(rb28,ab28)
    s=e/'reassembly-v9-r21-live-archival-connection-r28'
    sb,sr=fixed(s,'247470115f4a091e6f81489d0fb31b25e0a12146',
                'SCOPED_REASSEMBLY_V9_R21_R28_LIVE_ARCHIVAL_CONNECTION_SANDBOX_PASS',12)
    need(r['sandbox_receipt_sha256']==h(sb) and sr['run_id']=='48503412972' and
         inventory(s/'r21-r28-normal')==inventory(d/'r21-r28-independent-normal/replay'),'r29_R28_replay')
    out.mkdir(parents=True,exist_ok=False);results=[];faults=[]
    def hook(rb,ab,p,store,boundary,bridge,live,ticket,directory,q,z):
        base=(inventory(store.root),inventory(Path(directory)))
        args=(rb28,ab28,rb,ab,p,store,boundary,bridge,live,ticket,directory,q)
        need(z==rows[p],'r29_parent_observed')
        def deny(case,fn,why):
            try:fn()
            except ValueError as ex:need(why in str(ex),'r29_wrong_refusal:'+case+':'+str(ex))
            else:raise ValueError('r29_fail_open:'+case)
            need(base==(inventory(store.root),inventory(Path(directory))),'r29_denial_mutation')
            faults.append(dict(plan_pin=p,case=case,reason=why,**m.FLAGS))
        def alter(i,v):
            a=list(args);a[i]=v;return m.construct(*a)
        deny('receipt_noncanonical',lambda:alter(0,rb28+b' '),'r29_R28_receipt')
        deny('audit_noncanonical',lambda:alter(1,ab28+b' '),'r29_R28_audit')
        deny('native_route',lambda:alter(4,None),'r29_certified_scope')
        deny('wrong_boundary',lambda:alter(6,r21.Boundary(boundary._cert)),'r21_stale_or_wrong_live_ticket')
        deny('saved_observation_as_ticket',lambda:alter(9,z),'r21_stale_or_wrong_live_ticket')
        product=m.construct(*args);events=product['events'];payloads=[x['payload'] for x in events]
        need([x['to_phase'] for x in events]==['observe','verify','learn','replan','plan'] and
             product['state']['cycle_index']==5 and product['state']['phase']=='plan' and
             product['state']['active_learning_pin'] is None and all(product[k] is False for k in m.FLAGS)
             and product['native_promotion']=='HOLD' and base==(inventory(store.root),inventory(Path(directory))),
             'r29_new_cycle')
        changed=deepcopy(events);changed[1]['payload']['verdict']='failed'
        deny('forged_fold_event',lambda:m.fold(product['genesis'],payloads,changed),'r29_event_binding')
        # The scope is checked again at actual use. Test a deliberately
        # divergent final observation without substituting the real gate.
        original=m.r28.observe;calls=[]
        def diverge(*a,**kw):
            observed=original(*a,**kw);calls.append(1)
            return dict(observed,current_cycle_point='0'*64) if len(calls)==2 else observed
        with patch.object(m.r28,'observe',side_effect=diverge):
            # Keep only the final-check fault on one of the three bindings.
            if not results:deny('final_observation_divergence',lambda:m.construct(*args),'r29_final_reobservation')
        if not results:need(len(calls)==2,'r29_final_fault_reached')
        results.append(product)
    src=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=src.read_bytes()
    code=original.decode();anchor='            observations.append(z);return ticket\n'
    need(code.count(anchor)==1,'r29_unique_hook')
    code=code.replace(anchor,'            r29_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'+anchor)
    env=dict(__name__='r29_parent',__file__=str(src),r29_hook=hook)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r29_no_host')) as forbidden:
        exec(compile(code,str(src),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(src.read_bytes()==original and inventory(out/'replay')==inventory(s/'r21-r28-normal'),
         'r29_R28_exact_replay')
    need(len(results)==3 and len(faults)==19 and {x['genesis']['source_plan_pin'] for x in results}==set(rows),
         'r29_domain')
    for name,v in (('fresh-cycles',results),('additional-refusals',faults)):
        (out/(name+'.json')).write_bytes(raw(v))
    result=dict(status=STATUS,R28_independent_members_rehashed=20,R28_sandbox_members_rehashed=12,
        exact_R28_focused_replay=True,actual_worker_boots=1,new_research_cycles=3,new_research_events=15,
        new_isolated_observations=15,native_epistemic_updates=9,new_future_plans=3,
        additional_refusals=19,selected_mode='sequential',all_modes_certified=False,
        historical_native_cycle_index=2,successor_research_cycle_index=5,
        original_journal_unchanged=True,recursive_parent_worker_replay=False,
        native_promotion='HOLD',native_cycle5_activated=False,canonical_mission_kernel_repaired=False,
        active_now=False,full_integration=False,formal_descent=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
