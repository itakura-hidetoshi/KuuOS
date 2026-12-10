"""R31 focused Native v0.22 route construction sandbox.
Use certified history and the R28 real sequential worker fixture only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256
import json,shutil,sys
STATUS='SCOPED_REASSEMBLY_V9_R21_R31_NATIVE_ROUTE_KERNEL_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration'
    sys.path.append(str(repo))
    for k in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/k))
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_22 as m
    from run_generation import build_loop
    d=e/'reassembly-v9-r21-fresh-cycle-persistence-r30-independent'
    rb=(d/'receipt.json').read_bytes();ab=(d/'r21-r30-independent-normal/independent-live-qualification.json').read_bytes()
    rows=m.fixed(rb,ab);r=json.loads(rb);f=inventory(d);del f['receipt.json']
    need(len(f)==44 and f==r['files'],'r31_R30_inventory')
    parent=e/'reassembly-v9-r21-fresh-cycle-r29-independent'
    rb29=(parent/'receipt.json').read_bytes();ab29=(parent/'r21-r29-independent-normal/independent-fresh-cycles.json').read_bytes()
    f=inventory(parent);del f['receipt.json'];need(f==json.loads(rb29)['files'] and len(f)==18,'r31_R29_inventory')
    need(m.next_phase(m.EFFECT,'plan')=='act' and m.next_phase(m.OBSERVATION,'plan')=='observe' and
         all(m.next_phase(m.EFFECT,k)==m.next_phase(m.OBSERVATION,k) for k in m.COMMON),'r31_route_graph')
    need(m.next_phase(m.EFFECT,'mission')=='plan' and m.next_phase(m.EFFECT,'act')=='observe','r31_legacy_graph')
    out.mkdir(parents=True,exist_ok=False);products=[];faults=[];saved={}
    def deny(p,case,fn,why,roots=()):
        before=[inventory(root) for root in roots]
        try:fn()
        except ValueError as exc:
            reason=str(exc);need(why in reason,'r31_wrong_refusal:'+case+':'+reason)
        else:raise ValueError('r31_fail_open:'+case)
        need(before==[inventory(root) for root in roots],'r31_denial_mutation:'+case)
        faults.append(dict(plan_pin=p,case=case,reason=why,**m.FLAGS))
    deny(None,'unknown_route',lambda:m.next_phase('forged','plan'),'r31_route')
    deny(None,'non_effect_act',lambda:m.next_phase(m.OBSERVATION,'act'),'r31_phase_for_route')
    with TemporaryDirectory(prefix='r31-historical-genesis-') as t:
        loop,_=build_loop(Path(t)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                          'reobservation','observation_policy')
        initial=json.loads(loop.first_cycle.initial)
    journals=out/'journals';journals.mkdir()
    def hook(r27,a27,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        cert=m.r30.load(rb29,ab29,p);root=journals/p
        shutil.copytree(d/'r21-r30-independent-normal/journals'/p,root)
        st=m.r30.Store(root,cert);need(st.recover()['current_eligibility']=='HOLD','r31_archival_only')
        args=(rb,ab,st,r27,a27,source,boundary,bridge,live,directory,q,initial)
        roots=(root,source.root,Path(directory));baseline=[inventory(x) for x in roots]
        def alter(i,v):
            a=list(args);a[i]=v;return m.construct(*a)
        deny(p,'changed_receipt',lambda:alter(0,rb+b' '),'r31_R30_receipt',roots)
        deny(p,'changed_audit',lambda:alter(1,ab+b' '),'r31_R30_audit',roots)
        other=next(k for k in rows if k!=p);mixed=m.r30.Store(root,m.r30.load(rb29,ab29,other))
        deny(p,'cross_scope',lambda:alter(2,mixed),'r31_scope',roots)
        broken=deepcopy(initial);broken['event_count']=1
        deny(p,'wrong_native_genesis',lambda:alter(11,broken),'r31_legacy_initial',roots)
        product=m.construct(*args);state=product['state'];events=product['events'];start=product['initial']
        need(state['cycle_index']==3 and state['research_cycle_index']==6 and state['event_count']==18 and
             state['legacy_event_count']==13 and state['consumed_learning_pin']==start['pending_learning_pin'] and
             state['active_learning_pin'] is None and state['accounted_effect_cost']==0.0 and
             [x['to_phase'] for x in events]==['observe','verify','learn','replan','plan'] and
             all(x['route']==m.OBSERVATION and m.nonauthority(x) for x in events) and
             product['legacy_anchor']==json.loads(source.cert.anchor) and
             [inventory(x) for x in roots]==baseline,'r31_construct')
        payloads=[x['payload'] for x in events];changed=deepcopy(events);changed[0]['to_phase']='act'
        deny(p,'offered_event_route_change',lambda:m._fold(start,payloads,changed),'r31_event_binding',roots)
        contract=json.loads(live.contract);mission=json.loads(live.mission)
        deny(p,'legacy_observation_event',lambda:m.apply_legacy(contract,mission,product['legacy_anchor'],events[0]),
             'r31_legacy_phase',roots)
        if not products:
            real=m.r30.qualify;calls=[];learned=[]
            def diverge(*a,**kw):
                q=real(*a,**kw);calls.append(1)
                return dict(q,next_plan_pin='0'*64) if len(calls)==2 else q
            native_learn=m.learn
            def track(*a,**kw):
                b=native_learn(*a,**kw);learned.append(len(b['events']));return b
            with patch.object(m.r30,'qualify',side_effect=diverge),patch.object(m,'learn',side_effect=track):
                deny(p,'final_qualification_after_learning',lambda:m.construct(*args),'r31_final_reobservation',roots)
            need(calls==[1,1] and learned==[3],'r31_final_fault_reached')
        products.append(product);saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p];deny(p,case,lambda:m.construct(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r31_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r31_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r31_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r31_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r31_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,added in anchors:
        need(code.count(anchor)==1,'r31_hook_anchor');code=code.replace(anchor,added+anchor)
    env=dict(__name__='r31_parent',__file__=str(source),r31_hook=hook,r31_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r31_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r30-independent-normal/replay'),
         'r31_exact_parent_replay')
    need(len(products)==3 and len(faults)==25 and {x['initial']['source_plan_pin'] for x in products}==set(rows),
         'r31_counts')
    for p in rows:
        need(inventory(journals/p)==inventory(d/'r21-r30-independent-normal/journals'/p),'r31_archival_immutable')
    (out/'native-candidate-cycles.json').write_bytes(raw(products));(out/'additional-refusals.json').write_bytes(raw(faults))
    result=dict(status=STATUS,R30_independent_members_rehashed=44,R29_independent_members_rehashed=18,
        actual_worker_boots=1,legacy_native_replayed_events=39,new_native_candidate_cycles=3,
        new_native_candidate_events=15,new_isolated_observations=18,native_epistemic_updates=9,
        research_learning_consumptions=3,additional_refusals=25,final_fault_after_learning=True,
        legacy_route_preserved=True,common_tail_checked=True,non_effect_route_constructed=True,
        exact_parent_replay=True,original_journals_unchanged=True,legacy_native_cycle_index=2,
        candidate_native_cycle_index=3,legacy_native_event_count=13,candidate_native_event_count=18,
        source_research_cycle_index=5,successor_research_cycle_index=6,selected_mode='sequential',
        all_modes_certified=False,recursive_parent_worker_replay=False,native_promotion='HOLD',
        canonical_mission_kernel_repaired=False,formal_descent=False,full_integration=False,active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
