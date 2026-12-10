"""R32 bounded Native migration candidate and actual resource observations.
The old Native ledger is reconstructed from live certified evidence and
compared with R26's exact byte pins. Only the new candidate is re-executed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256
import json,shutil,sys,time
STATUS='SCOPED_REASSEMBLY_V9_R21_R32_NATIVE_MIGRATION_BUDGET_SANDBOX_PASS'
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def receipt(d,member,count=None):
    rb=(d/'receipt.json').read_bytes();ab=(d/member).read_bytes()
    if count is not None:
        f=inventory(d);del f['receipt.json']
        need(len(f)==count and f==json.loads(rb)['files'],'r32_inventory:'+d.name)
    return rb,ab
def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration';sys.path.append(str(repo))
    for k in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/k))
    from runtime import kuuos_autonomous_mission_cycle_migration_v0_22 as m
    from run_generation import build_loop
    d=e/'reassembly-v9-r21-native-route-kernel-r31-independent'
    d26=e/'reassembly-v9-r21-strict-native-recovery-r26-independent'
    d30=e/'reassembly-v9-r21-fresh-cycle-persistence-r30-independent'
    d29=e/'reassembly-v9-r21-fresh-cycle-r29-independent'
    rb31,ab31=receipt(d,'r21-r31-independent-normal/independent-native-cycles.json',44)
    rb26,ab26=receipt(d26,'r21-r26-independent-normal/independent-reconstruction.json')
    rb30,ab30=receipt(d30,'r21-r30-independent-normal/independent-live-qualification.json',44)
    rb29,ab29=receipt(d29,'r21-r29-independent-normal/independent-fresh-cycles.json',18)
    rows=m.fixed31(rb31,ab31);old=m.fixed26(rb26,ab26)
    need(set(rows)<=set(old) and h(rb30)==m.r31.R30_RECEIPT and
         h(rb29)==m.r31.r30.RECEIPT,'r32_parent')
    out.mkdir(parents=True,exist_ok=False);legacy=out/'legacy-history';legacy.mkdir()
    journals=out/'journals';journals.mkdir()
    products=[];metrics=[];faults=[];saved={};failed_measurements=[]
    def deny(p,case,fn,why,roots=()):
        before=[inventory(root) for root in roots]
        try:fn()
        except ValueError as exc:
            need(why in str(exc),'r32_wrong_refusal:'+case+':'+str(exc))
            measured=getattr(exc,'r32_measurement',None)
            if measured is not None:failed_measurements.append(dict(case=case,plan_pin=p,measurement=measured))
        else:raise ValueError('r32_fail_open:'+case)
        need(before==[inventory(root) for root in roots],'r32_denial_mutation:'+case)
        faults.append(dict(plan_pin=p,case=case,reason=why,**m.FLAGS))
    deny(None,'loosen_wall_cap',lambda:m.validate_limits(replace(m.CAP,max_wall_ns=m.CAP.max_wall_ns+1)),
         'r32_limit:max_wall_ns')
    deny(None,'negative_work_cap',lambda:m.validate_limits(replace(m.CAP,max_events=-1)),
         'r32_limit:max_events')
    tiny=m.Meter(replace(m.CAP,max_wall_ns=1));time.sleep(.001)
    deny(None,'actual_elapsed_budget',tiny.check,'r32_wall_budget')
    need(tiny.sample()['wall_ns']>1,'r32_real_clock')
    cpu=m.Meter(replace(m.CAP,max_process_cpu_ns=1))
    for i in range(1000):h(str(i).encode())
    deny(None,'actual_cpu_budget',cpu.check,'r32_cpu_budget')
    need(cpu.sample()['process_cpu_ns']>1,'r32_real_cpu')
    with TemporaryDirectory(prefix='r32-historical-genesis-') as t:
        loop,_=build_loop(Path(t)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                          'reobservation','observation_policy')
        initial=json.loads(loop.first_cycle.initial)
    def hook(r27,a27,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        root=journals/p;shutil.copytree(d/'r21-r31-independent-normal/journals'/p,root)
        st=m.r31.r30.Store(root,m.r31.r30.load(rb29,ab29,p))
        args=(rb31,ab31,rb26,ab26,rb30,ab30,st,r27,a27,source,boundary,bridge,live,directory,q,initial)
        roots=(root,source.root,Path(directory));baseline=[inventory(x) for x in roots]
        def alter(i,v):
            a=list(args);a[i]=v;return m.migrate(*a)
        deny(p,'changed_R31_receipt',lambda:alter(0,rb31+b' '),'r32_r21-r31_receipt',roots)
        deny(p,'changed_R31_audit',lambda:alter(1,ab31+b' '),'r32_r21-r31_audit',roots)
        deny(p,'changed_R26_receipt',lambda:alter(2,rb26+b' '),'r32_r21-r26_receipt',roots)
        deny(p,'changed_R26_audit',lambda:alter(3,ab26+b' '),'r32_r21-r26_audit',roots)
        other=next(k for k in rows if k!=p)
        mixed=m.r31.r30.Store(root,m.r31.r30.load(rb29,ab29,other))
        deny(p,'mixed_scope',lambda:alter(6,mixed),'r32_scope',roots)
        for field,n in [('max_events',4),('max_observations',5),('max_epistemic_updates',2)]:
            deny(p,'insufficient_'+field,lambda:m.migrate(*args,limits=replace(m.CAP,**{field:n})),
                 'r32_work_budget:'+field,roots)
        product=m.migrate(*args);migration=product['migration'];measure=product['measurement'];data=product['legacy_bytes']
        need(migration['migration_pin']==m.pin({k:v for k,v in migration.items() if k!='migration_pin'}) and
             migration['legacy_event_count']==13 and migration['candidate_event_count']==18 and
             migration['native_initial']['event_count']==13 and migration['native_initial']['cycle_index']==2 and
             migration['candidate_native_cycle_index']==3 and migration['archived_candidate_retroactively_committed'] is False and
             migration['legacy_prefix_rewritten'] is False and migration['native_promotion']=='HOLD' and
             migration['compute_cost_metered'] is False and migration['fresh_compute_acceptance_metered'] is True and
             migration['production_resource_policy']=='HOLD' and measure['migration_pin']==migration['migration_pin'] and
             measure['accepted_within_research_limits'] is True and measure['wall_ns']>0 and measure['process_cpu_ns']>0 and
             [x['stage'] for x in measure['stages']]==['fixed_R31','fixed_R26','source_qualification','legacy_witness',
                 'legacy_replay','new_native_candidate','final_source_qualification'] and
             measure['wall_ns']<=measure['limits']['max_wall_ns'] and
             measure['process_cpu_ns']<=measure['limits']['max_process_cpu_ns'] and
             baseline==[inventory(x) for x in roots],'r32_migration')
        if not products:
            for name,b in data.items():
                with (legacy/name).open('xb') as f:f.write(b)
        else:need(all((legacy/name).read_bytes()==b for name,b in data.items()),'r32_same_legacy_bytes')
        need(len(data['cycle-ledger.jsonl'].splitlines())==13 and
             m.bind_surfaces(data,old[p])==migration['legacy_surfaces'],'r32_legacy_retained')
        bad=dict(data);bad['cycle-ledger.jsonl']=bad['cycle-ledger.jsonl'][:-1]
        deny(p,'wrong_legacy_bytes',lambda:m.bind_surfaces(bad,old[p]),'r32_legacy_surface_mismatch',roots)
        contract=json.loads(live.contract);mission=json.loads(live.mission);anchor=rows[p]['legacy_anchor']
        env=contract['resource_envelope']
        deny(p,'legacy_total_budget',lambda:m.mission_budget(contract,mission,anchor,
            effect_cost=env['max_total_cost']+1,additional_cycles=1),'r32_mission_total_budget',roots)
        deny(p,'legacy_cycle_budget',lambda:m.mission_budget(contract,mission,anchor,
            effect_cost=env['max_cycle_cost']+1,additional_cycles=1),'r32_mission_cycle_budget',roots)
        deny(p,'legacy_renewal',lambda:m.mission_budget(contract,mission,anchor,effect_cost=0.0,
            additional_cycles=env['max_cycles_before_renewal']+1),'r32_mission_renewal_required',roots)
        row,_=m.r31.r30.validate(st.cert);badplan=deepcopy(row['events'][4]['payload'])
        badplan['steps'][0]['effectful']=True
        deny(p,'effectful_route_injection',lambda:m.route_for(badplan),'r32_route_not_observation',roots)
        with TemporaryDirectory(prefix='r32-partial-') as td:
            target=Path(td)/'journal';shutil.copytree(root,target)
            f=target/'state.json';f.write_bytes(f.read_bytes()[:-1])
            partial=m.r31.r30.Store(target,st.cert)
            a=list(args);a[6]=partial
            deny(p,'incomplete_source',lambda:m.migrate(*a),'r30_incomplete_endpoint',(target,*roots))
        if not products:
            real=m._qualify;calls=[]
            def diverge(*a,**kw):
                value=real(*a,**kw);calls.append(1)
                return dict(value,next_plan_pin='0'*64) if len(calls)==2 else value
            with patch.object(m,'_qualify',side_effect=diverge):
                deny(p,'final_scope_divergence',lambda:m.migrate(*args),'r32_final_reobservation',roots)
            need(calls==[1,1] and any(x['case']=='final_scope_divergence' and
                any(y['stage']=='new_native_candidate' for y in x['measurement']['stages'])
                for x in failed_measurements),'r32_final_fault_reached')
        products.append(migration);metrics.append(measure);saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p];deny(p,case,lambda:m.migrate(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r32_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r32_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r32_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r32_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r32_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,added in anchors:
        need(code.count(anchor)==1,'r32_hook_anchor');code=code.replace(anchor,added+anchor)
    env=dict(__name__='r32_parent',__file__=str(source),r32_hook=hook,r32_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r32_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r31-independent-normal/replay'),
         'r32_exact_parent_replay')
    need(len(products)==len(metrics)==3 and len(faults)==51 and
         {x['route_source_plan_pin'] for x in products}==set(rows) and
         {x['migration_pin'] for x in metrics}=={x['migration_pin'] for x in products},'r32_counts')
    for p in rows:need(inventory(journals/p)==inventory(d/'r21-r31-independent-normal/journals'/p),'r32_original_journal')
    (out/'migration-candidates.json').write_bytes(raw(products))
    (out/'additional-refusals.json').write_bytes(raw(faults))
    # Real timing evidence is intentionally separate from deterministic semantic output.
    (out/'resource-measurements.json').write_bytes(raw(dict(accepted=metrics,refused=failed_measurements,
         wall_refusal=tiny.sample(),cpu_refusal=cpu.sample())))
    result=dict(status=STATUS,R31_independent_members_rehashed=44,R30_independent_members_rehashed=44,
        R29_independent_members_rehashed=18,R26_targeted_audit_rehashed=True,actual_worker_boots=1,
        migration_candidates=3,legacy_surface_matches=9,legacy_history_events=13,legacy_events_replayed=39,
        fresh_candidate_events=15,fresh_candidate_observations=18,fresh_candidate_epistemic_updates=9,
        metered_candidate_reconstructions=3,additional_refusals=51,exact_legacy_prefix=True,
        exact_R31_candidate_match=True,exact_parent_replay=True,final_scope_fault_refused=True,
        actual_wall_and_cpu_refused=True,resource_measurements_separate=True,cooperative_acceptance_meter=True,
        legacy_cost_and_renewal_checks=True,legacy_prefix_rewritten=False,
        archived_candidate_retroactively_committed=False,compute_cost_metered=False,production_resource_policy='HOLD',
        hard_preemption=False,worker_cpu_metered=False,production_clock_validated=False,
        selected_mode='sequential',all_modes_certified=False,recursive_parent_worker_replay=False,
        native_promotion='HOLD',canonical_mission_kernel_repaired=False,formal_descent=False,full_integration=False,
        active_now=False,**m.FLAGS)
    (out/'result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
