"""R32 independent migration reconstruction and real resource observations.
Use R31's independently certified reconstruction primitives, not R32.migrate
for the positive reference. Compare archived R32 semantics only afterwards.
Timing is a scoped observation, not a production cost or reusable authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from copy import deepcopy
from unittest.mock import patch
from hashlib import sha256,sha1
import json,shutil,sys,time

STATUS='SCOPED_REASSEMBLY_V9_R21_R32_NATIVE_MIGRATION_BUDGET_INDEPENDENT_PASS'
R32='48a43808853a46c8c022578993441ce5ff709307d03d5a1c7eccc71dc25c14cb'
R31='e33fd9b2d8e05fe1ea636f3560611de91288891246927acbfa5cfe63f806bd36'
R30='2ec0277e6f8f0877b22f13c526fa379c2c62789a8748fbf45347cf2e787093d2'
R29='1c0e879e2d94d574e2e718a076e81748c7f6e743e6e622b2da66f642a97aec2d'
R26='bc41ba65ce7be46348dba0ae5e8413df0ade6f876cc0b92900e0d60178129f7e'
SCHEMA='kuuos_native_mission_migration_candidate_v0_22'
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,
           native_mission_event=False,production_activation=False)
LIMITS=dict(max_wall_ns=240_000_000_000,max_process_cpu_ns=180_000_000_000,
            max_events=5,max_observations=6,max_epistemic_updates=3)
CHECKS=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence']
SURFACES=('genesis.json','cycle-ledger.jsonl','snapshot.json')
STAGES=['source_qualification','legacy_witness','legacy_replay','independent_observations',
        'independent_native_cycle','migration_reconstruction','final_source_qualification']
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return sha256(b).hexdigest()
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False)+'\n').encode()
def pretty(x):return (json.dumps(x,sort_keys=True,indent=2,ensure_ascii=False,allow_nan=False)+'\n').encode()
def pin(x):return h(raw(x))
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob('*') if p.is_file()}
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)
def fixed(d,sp,bp,status,count,all_members=True):
    b=(d/'receipt.json').read_bytes();r=json.loads(b)
    need(h(b)==sp and blob(b)==bp and r['status']==status and len(r['files'])==count and nonauthority(r),
         'r32i_fixed:'+d.name)
    if all_members:
        f=inventory(d);del f['receipt.json'];need(f==r['files'],'r32i_inventory:'+d.name)
    return b,r
def member(d,r,stem,name,expected):
    a=(d/(stem+'-normal')/name).read_bytes()
    b=(d/(stem+'-optimized')/name).read_bytes()
    need(a==b and h(a)==expected and all(r['files'][stem+'-'+mode+'/'+name]==expected
         for mode in ('normal','optimized')),'r32i_member:'+name)
    return a

class IndependentMeter:
    def __init__(self):
        self.w=time.monotonic_ns();self.c=time.process_time_ns();self.stages=[]
    def now(self):
        return time.monotonic_ns()-self.w,time.process_time_ns()-self.c
    def check(self):
        w,c=self.now()
        need(0<=w<=LIMITS['max_wall_ns'] and 0<=c<=LIMITS['max_process_cpu_ns'],'r32i_resource_bound')
        return w,c
    def step(self,name,fn):
        self.check();w=time.monotonic_ns();c=time.process_time_ns()
        result=fn()
        self.stages.append(dict(stage=name,wall_ns=time.monotonic_ns()-w,
                                process_cpu_ns=time.process_time_ns()-c))
        self.check();return result
    def finish(self,migration,candidate):
        w,c=self.check()
        return dict(schema='r32-scoped-resource-measurement-v1',migration_pin=migration['migration_pin'],
            plan_pin=migration['route_source_plan_pin'],candidate_pin=pin(candidate),
            wall_ns=w,process_cpu_ns=c,stages=self.stages,limits=dict(LIMITS),
            cpu_scope='invoking_python_process_only',wall_scope='elapsed_including_worker_waits',
            hard_preemption=False,observed_events=len(candidate['events']),
            observed_isolated_observations=candidate['new_observations'],
            observed_epistemic_updates=candidate['epistemic_updates'],
            accepted_within_research_limits=True,compute_cost_conversion=None,**FLAGS)

def validate_measurement(a,migration,stages):
    """Relational/structural audit only. Authenticity requires fixed source
    receipt and, for fresh admission, internally observed measurements."""
    need(a['schema']=='r32-scoped-resource-measurement-v1' and
         a['migration_pin']==migration['migration_pin'] and
         a['plan_pin']==migration['route_source_plan_pin'] and
         a['candidate_pin']==migration['fresh_candidate_pin'],'r32i_measurement_binding')
    need(a['limits']==migration['resource_policy']==LIMITS and
         all(type(a[k]) is int and 0<a[k]<=LIMITS['max_'+k] for k in ('wall_ns','process_cpu_ns')),
         'r32i_measurement_bound')
    need(a['observed_events']==migration['new_events']==5 and
         a['observed_isolated_observations']==migration['new_observations']==6 and
         a['observed_epistemic_updates']==migration['epistemic_updates']==3 and
         a['accepted_within_research_limits'] is True and a['compute_cost_conversion'] is None and
         a['hard_preemption'] is False and nonauthority(a) and
         a['cpu_scope']=='invoking_python_process_only' and a['wall_scope']=='elapsed_including_worker_waits',
         'r32i_measurement_scope')
    need([x['stage'] for x in a['stages']]==stages and all(
         type(x[k]) is int and x[k]>=0 for x in a['stages'] for k in ('wall_ns','process_cpu_ns')) and
         all(sum(x[k] for x in a['stages'])<=a[k] for k in ('wall_ns','process_cpu_ns')),
         'r32i_measurement_stages')

def replay(contract,mission,initial,commits,reference):
    from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as legacy
    from runtime import kuuos_autonomous_mission_cycle_store_v0_21 as store
    from runtime.kuuos_mission_state_v0_20 import validate_mission_state
    need(len(commits)==13 and initial['event_count']==0 and
         not validate_mission_state(mission,contract) and
         not legacy.validate_mission_cycle_state(initial,contract,mission),'r32i_legacy_initial')
    st=deepcopy(initial)
    for x in commits:
        need(not store._validate_store_commit(x) and x['source_state_digest']==st['mission_cycle_state_digest']
             and x['event_digest']==x['event']['mission_cycle_event_digest'],'r32i_legacy_chain')
        z=legacy.apply_mission_cycle_event(contract=contract,mission_state=x['mission_state'],
                                           cycle_state=st,event=x['event'])
        need(z['status']=='APPLIED' and z['result_state_digest']==x['result_state_digest'] and
             raw(z['mission_usage_delta'])==raw(x['mission_usage_delta']),'r32i_legacy_result')
        st=z['result_state']
    need(st==reference and st['event_count']==13 and st['cycle_index']==2 and
         st['current_phase']=='plan','r32i_legacy_terminal')
    return st

def build_migration(row,qual,archived,candidate,anchor,commits,contract,mission,initial,old):
    g=row['genesis'];p=g['source_plan_pin'];plan=row['events'][4]['payload']
    need(plan['route']=='OBSERVATION_PLAN' and plan['requested_research_cycle']==5 and
         plan['requires_fresh_qualification'] is True and plan['active_now'] is False and
         plan['active_learning_pin'] is None and nonauthority(plan) and plan['steps']==[
             dict(step='reobserve',effectful=False,checks=CHECKS),
             dict(step='verify',effectful=False,depends_on=['reobserve'])],'r32i_route')
    need(raw(candidate)==raw(archived) and pin(commits)==archived['legacy_commits_pin'] and
         pin(qual)==candidate['initial']['source_qualification_pin'] and
         raw(anchor)==raw(candidate['legacy_anchor']) and pin(anchor)==g['native_anchor_pin'] and
         candidate['initial']['event_count']==13 and candidate['state']['event_count']==18 and
         candidate['initial']['cycle_index']==2 and candidate['state']['cycle_index']==3 and
         candidate['state']['research_cycle_index']==6 and all(
             ev['route']=='OBSERVATION_PLAN' and ev['metadata']=={'effectful':False} and nonauthority(ev)
             for ev in candidate['events']),'r32i_candidate')
    genesis=dict(contract_digest=contract['mission_contract_digest'],mission_id=contract['mission_id'],
                 mission_state=mission,initial_cycle_state=initial)
    data={'genesis.json':pretty(genesis),'cycle-ledger.jsonl':b''.join(raw(x) for x in commits),
          'snapshot.json':pretty(anchor)}
    pins={k:h(v) for k,v in data.items()}
    need(all(pins[k]==old['surface_pins'][k] for k in SURFACES),'r32i_legacy_pins')
    env=contract['resource_envelope'];base=max(anchor['cumulative_cost'],mission['used_cost'])
    cycles=max(anchor['completed_cycles'],mission['completed_cycles'])+1
    need(mission['lifecycle_state']=='active' and contract['valid_from_ms']<=anchor['updated_at_ms']<contract['expires_at_ms']
         and base<=env['max_total_cost']-env['reserve_floor'] and anchor['cycle_cost']<=env['max_cycle_cost']
         and cycles<=env['max_cycles_before_renewal'],'r32i_legacy_envelope')
    budget=dict(cost_unit=env['cost_unit'],historical_cumulative_cost=base,newly_accounted_effect_cost=0.0,
        projected_total_effect_cost=base+0.0,projected_cycle_effect_cost=anchor['cycle_cost']+0.0,
        projected_completed_cycles=cycles,max_total_cost=env['max_total_cost'],max_cycle_cost=env['max_cycle_cost'],
        reserve_floor=env['reserve_floor'],max_cycles_before_renewal=env['max_cycles_before_renewal'],
        historical_clock_only=True,production_clock_validated=False,compute_cost_conversion=None,
        production_resource_policy='HOLD',**FLAGS)
    migration=dict(schema=SCHEMA,legacy_version='v0.21',successor_version='v0.22',
        legacy_anchor_digest=anchor['mission_cycle_state_digest'],legacy_surfaces=pins,
        legacy_commits_pin=pin(commits),legacy_event_count=13,legacy_cycle_index=2,
        migration_boundary_phase='plan',from_route='LEGACY_EFFECT_CYCLE',to_route='OBSERVATION_PLAN',
        route_source_plan_pin=p,scope_pin=g['scope_pin'],qualification_pin=pin(qual),
        R26_receipt_pin=R26,R31_receipt_pin=R31,archived_R31_candidate_pin=pin(archived),
        fresh_candidate_pin=pin(candidate),native_initial=candidate['initial'],
        candidate_terminal_digest=candidate['state']['mission_cycle_state_digest'],
        candidate_event_digests=[x['mission_cycle_event_digest'] for x in candidate['events']],
        candidate_event_count=18,candidate_native_cycle_index=3,candidate_research_cycle_index=6,
        new_events=5,new_observations=6,epistemic_updates=3,resource_policy=dict(LIMITS),
        legacy_resource_envelope=budget,legacy_prefix_rewritten=False,
        archived_candidate_retroactively_committed=False,new_native_candidate_only=True,
        compute_cost_metered=False,fresh_compute_acceptance_metered=True,production_resource_policy='HOLD',
        native_promotion='HOLD',active_now=False,**FLAGS)
    migration['migration_pin']=pin(migration)
    return migration,data

def run(repo,out):
    c=repo/'research/minimal_core';e=c/'evidence/integration';sys.path.append(str(repo))
    for k in ('r52','r10','r33_r3','integration'):sys.path.insert(0,str(c/k))
    from runtime import kuuos_autonomous_mission_cycle_migration_v0_22 as m
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
    from reconcile_native_route_kernel_v9_r21_r31_independent import measure,reconstruct
    from run_generation import build_loop
    s=e/'reassembly-v9-r21-native-migration-budget-r32'
    d=e/'reassembly-v9-r21-native-route-kernel-r31-independent'
    d30=e/'reassembly-v9-r21-fresh-cycle-persistence-r30-independent'
    d29=e/'reassembly-v9-r21-fresh-cycle-r29-independent'
    d26=e/'reassembly-v9-r21-strict-native-recovery-r26-independent'
    sb,sr=fixed(s,R32,'7ab2347e3448719c84989ac7416273c5e0a7c223',
        'SCOPED_REASSEMBLY_V9_R21_R32_NATIVE_MIGRATION_BUDGET_SANDBOX_PASS',50)
    rb31,r31=fixed(d,R31,'d63ebae8e3f59163bc9c2c56e151631c207d7992',
        'SCOPED_REASSEMBLY_V9_R21_R31_NATIVE_ROUTE_KERNEL_INDEPENDENT_PASS',44)
    rb30,r30=fixed(d30,R30,'3a9133e232f6735ae82b857d1e55547c9c80e4b9',
        'SCOPED_REASSEMBLY_V9_R21_R30_FRESH_CYCLE_PERSISTENCE_INDEPENDENT_PASS',44)
    rb29,r29=fixed(d29,R29,'ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59',
        'SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS',18)
    rb26,r26=fixed(d26,R26,'26d96919cff97f843c66fc894cb5fd3ea4f4591d',
        'SCOPED_REASSEMBLY_V9_R21_R26_INDEPENDENT_PASS',266,False)
    need(sr['run_id']=='48518712437' and sr['tested_head']=='728dba01a983bffe17c0a1b93181a316313699e1' and
         sr['R31_independent_receipt_sha256']==R31 and sr['normal_optimized_semantic_exact'] is True and
         sr['raw_timing_byte_equality_required'] is False and sr['independent_runner_certified'] is False and
         sr['native_promotion']=='HOLD' and sr['production_resource_policy']=='HOLD' and
         all(r['independent_runner_certified'] is True and r['normal_optimized_exact'] is True
             for r in (r31,r30,r29,r26)),'r32i_scope')
    ab31=member(d,r31,'r21-r31-independent','independent-native-cycles.json',
                'f0cd8d3a781a557c2cd02b861d52217d2136dbce7b8e8443e711b93cfc0d616e')
    ab30=member(d30,r30,'r21-r30-independent','independent-live-qualification.json',
                '6a1edd5a98c20fc46ada635a1d1c623084c99801c55a39cf25c5832c7692698d')
    ab29=member(d29,r29,'r21-r29-independent','independent-fresh-cycles.json',
                'cf95529bae626415a1b946d8835fb90549963cb2ae28887d14ef39b1785d3ec3')
    ab26=member(d26,r26,'r21-r26-independent','independent-reconstruction.json',
                '74a115d7f509fbef211eab450d9b603a4bc3934587d539b969ee23731edc0d87')
    archived={x['initial']['source_plan_pin']:x for x in json.loads(ab31)}
    rows={x['genesis']['source_plan_pin']:x for x in json.loads(ab29)}
    quals={x['source_plan_pin']:x for x in json.loads(ab30)}
    old={x['plan_pin']:x for x in json.loads(ab26)}
    need(len(rows)==len(archived)==len(quals)==3 and len(old)==12 and
         set(rows)==set(archived)==set(quals)<=set(old),'r32i_domain')
    out.mkdir(parents=True,exist_ok=False);journals=out/'journals';journals.mkdir()
    legacy_dir=out/'legacy-history';legacy_dir.mkdir()
    products=[];measurements=[];faults=[];failed_measurements=[];saved={};clock_faults=[]
    def deny(p,case,fn,why,roots=()):
        before=[inventory(x) for x in roots]
        try:fn()
        except ValueError as exc:
            need(why in str(exc),'r32i_wrong_refusal:'+case+':'+str(exc))
            v=getattr(exc,'r32_measurement',None)
            if v is not None:failed_measurements.append(dict(plan_pin=p,case=case,measurement=v))
        else:raise ValueError('r32i_fail_open:'+case)
        need(before==[inventory(x) for x in roots],'r32i_denial_mutation:'+case)
        faults.append(dict(plan_pin=p,case=case,reason=why,**FLAGS))
    deny(None,'oversized_wall_cap',lambda:m.validate_limits(replace(m.CAP,max_wall_ns=LIMITS['max_wall_ns']+1)),
         'r32_limit:max_wall_ns')
    deny(None,'boolean_work_cap',lambda:m.validate_limits(replace(m.CAP,max_events=True)),'r32_limit:max_events')
    deny(None,'zero_cpu_cap',lambda:m.validate_limits(replace(m.CAP,max_process_cpu_ns=0)),'r32_limit:max_process_cpu_ns')
    for kind,key,reason in [('wall','max_wall_ns','r32_wall_budget'),('cpu','max_process_cpu_ns','r32_cpu_budget')]:
        cap=100_000_000;meter=m.Meter(replace(m.CAP,**{key:cap}));ran=[]
        def work():
            ran.append(1)
            if kind=='wall':time.sleep(.16)
            else:
                start=time.process_time_ns()
                while time.process_time_ns()-start<160_000_000:h(b'r32i-real-cpu')
            return 'computed-but-must-not-be-admitted'
        try:meter.step('actual_overrun',work)
        except m.ResourceHold as exc:
            at_refusal=meter.sample()
            need(str(exc)==reason and ran==[1] and len(at_refusal['stages'])==1 and
                 at_refusal[key.removeprefix('max_')]>cap,'r32i_actual_postwork_refusal')
        else:raise ValueError('r32i_overrun_accepted')
        clock_faults.append(dict(kind=kind,measurement_at_refusal=at_refusal))
        faults.append(dict(plan_pin=None,case='postwork_'+kind+'_overrun',reason=reason,**FLAGS))
    with TemporaryDirectory(prefix='r32i-legacy-genesis-') as td:
        loop,_=build_loop(Path(td)/'historical','inconclusive','INCONCLUSIVE','INDETERMINATE',
                          'reobservation','observation_policy')
        initial=json.loads(loop.first_cycle.initial)
    def hook(r27,a27,p,source,boundary,bridge,live,old_ticket,directory,q,z):
        root=journals/p;shutil.copytree(d/'r21-r31-independent-normal/journals'/p,root)
        st=m.r31.r30.Store(root,m.r31.r30.load(rb29,ab29,p))
        args=(rb31,ab31,rb26,ab26,rb30,ab30,st,r27,a27,source,boundary,bridge,live,directory,q,initial)
        qa=(st,r27,a27,source,boundary,bridge,live,directory,q)
        roots=(root,source.root,Path(directory));baseline=[inventory(x) for x in roots]
        row=rows[p];meter=IndependentMeter()
        with current(bridge.owner,bridge.port) as (hist,_,ready):
            qual=meter.step('source_qualification',lambda:m.r31.r30.qualify(*qa))
            need(qual==quals[p] and qual['source_observation_pin']==pin(z),'r32i_fresh_qualification')
            wbytes=meter.step('legacy_witness',lambda:m.r31.r16.read_r12(
                bridge,*live.chain[:4],m.r31.r16.R12_WITNESS)['witness'])
            need(h(wbytes)==m.r31.r16.R12_WITNESS,'r32i_witness')
            w=json.loads(wbytes);commits=w['mission_commits'];contract=json.loads(live.contract);mission=json.loads(live.mission)
            anchor=meter.step('legacy_replay',lambda:replay(contract,mission,initial,commits,w['mission_snapshot']))
            need(raw(anchor)==source.cert.anchor,'r32i_anchor')
            samples=meter.step('independent_observations',lambda:measure(st,row))
            candidate=meter.step('independent_native_cycle',lambda:reconstruct(
                row,qual,anchor,commits,contract,mission,samples))
            migration,data=meter.step('migration_reconstruction',lambda:build_migration(
                row,qual,archived[p],candidate,anchor,commits,contract,mission,initial,old[p]))
            after=meter.step('final_source_qualification',lambda:m.r31.r30.qualify(*qa))
            with current(bridge.owner,bridge.port) as (now,_,fresh):
                need(after==qual and now==hist and ready['cycle']['point']==fresh['cycle']['point'] and
                     baseline==[inventory(x) for x in roots],'r32i_final_qualification')
        metric=meter.finish(migration,candidate);validate_measurement(metric,migration,STAGES)
        for name,b in data.items():
            target=legacy_dir/name
            if not products:
                with target.open('xb') as f:f.write(b)
            else:need(target.read_bytes()==b,'r32i_same_legacy_bytes')
            for mode in ('normal','optimized'):
                need((s/('r21-r32-'+mode)/'legacy-history'/name).read_bytes()==b,'r32i_legacy_comparison')
        def alter(i,v):
            a=list(args);a[i]=v;return m.migrate(*a)
        deny(p,'wrong_R31_receipt',lambda:alter(0,rb31+b' '),'r32_r21-r31_receipt',roots)
        deny(p,'wrong_R26_audit',lambda:alter(3,ab26+b' '),'r32_r21-r26_audit',roots)
        other=next(k for k in rows if k!=p)
        cross=m.r31.r30.Store(root,m.r31.r30.load(rb29,ab29,other))
        deny(p,'mixed_scope',lambda:alter(6,cross),'r32_scope',roots)
        for field,n in [('max_events',4),('max_observations',5),('max_epistemic_updates',2)]:
            deny(p,'work_cap_'+field,lambda:m.migrate(*args,limits=replace(m.CAP,**{field:n})),
                 'r32_work_budget:'+field,roots)
        envelope=contract['resource_envelope']
        deny(p,'legacy_total_reserve',lambda:m.mission_budget(contract,mission,anchor,
            effect_cost=envelope['max_total_cost']-envelope['reserve_floor']+1,additional_cycles=1),
            'r32_mission_total_budget',roots)
        deny(p,'legacy_cycle_budget',lambda:m.mission_budget(contract,mission,anchor,
            effect_cost=envelope['max_cycle_cost']+1,additional_cycles=1),'r32_mission_cycle_budget',roots)
        deny(p,'legacy_renewal',lambda:m.mission_budget(contract,mission,anchor,effect_cost=0.0,
            additional_cycles=envelope['max_cycles_before_renewal']+1),'r32_mission_renewal_required',roots)
        badplan=deepcopy(row['events'][4]['payload']);badplan['steps'][0]['effectful']=True
        deny(p,'effect_route_injection',lambda:m.route_for(badplan),'r32_route_not_observation',roots)
        with TemporaryDirectory(prefix='r32i-partial-') as td:
            target=Path(td)/'journal';shutil.copytree(root,target)
            f=target/'state.json';f.write_bytes(f.read_bytes()[:-1])
            partial=m.r31.r30.Store(target,st.cert);a=list(args);a[6]=partial
            deny(p,'incomplete_source',lambda:m.migrate(*a),'r30_incomplete_endpoint',(target,*roots))
        for field,value,why in [('migration_pin','0'*64,'r32i_measurement_binding'),
                                ('candidate_pin','0'*64,'r32i_measurement_binding'),
                                ('wall_ns',LIMITS['max_wall_ns']+1,'r32i_measurement_bound')]:
            forged=dict(metric,**{field:value})
            deny(p,'measurement_'+field,lambda:validate_measurement(forged,migration,STAGES),why,roots)
        if not products:
            actual=m._qualify;calls=[]
            def divergent(*a,**kw):
                v=actual(*a,**kw);calls.append(1)
                return dict(v,next_plan_pin='0'*64) if len(calls)==2 else v
            with patch.object(m,'_qualify',side_effect=divergent):
                deny(p,'final_scope_after_candidate',lambda:m.migrate(*args),'r32_final_reobservation',roots)
            need(calls==[1,1] and any(x['case']=='final_scope_after_candidate' and
                any(y['stage']=='new_native_candidate' for y in x['measurement']['stages'])
                for x in failed_measurements),'r32i_late_fault')
        products.append(migration);measurements.append(metric);saved[p]=(args,roots)
    def stale(case,p,why):
        args,roots=saved[p];deny(p,case,lambda:m.migrate(*args),why,roots)
    source=c/'integration/probe_live_archival_connection_v9_r21_r28.py';original=source.read_bytes();code=original.decode()
    anchors=[
        ('            observations.append(z);return ticket\n',
         '            r32i_hook(rb,ab,p,st,bounds[mp],bridges[mp],lives[mp],ticket,records,q,z)\n'),
        ("            deny('old_scope_after_shrink',lambda:call(pa,ta),'r28_scope_not_current')\n",
         "            r32i_stale('old_scope_after_shrink',pa,'r28_scope_not_current')\n"
         "            r32i_stale('removed_scope_after_shrink',pb,'HOLD:inactive_context')\n"),
        ("            deny('revoked_scope',lambda:call(ps,ts),'r28_scope_not_current')\n",
         "            r32i_stale('revoked_scope',ps,'HOLD:bridge_revoked_dependency')\n"),
        ("            deny('stopped_worker',lambda:call(ps,ts),'HOLD:inactive_generation')\n",
         "            r32i_stale('stopped_worker',ps,'HOLD:inactive_generation')\n")]
    for anchor,added in anchors:
        need(code.count(anchor)==1,'r32i_hook_anchor');code=code.replace(anchor,added+anchor)
    env=dict(__name__='r32i_parent',__file__=str(source),r32i_hook=hook,r32i_stale=stale)
    with patch('runtime.kuuos_act_os_kernel_v0_1.run_host_tick',side_effect=AssertionError('r32i_no_host')) as forbidden:
        exec(compile(code,str(source),'exec'),env);env['run'](repo,out/'replay');forbidden.assert_not_called()
    need(source.read_bytes()==original and inventory(out/'replay')==inventory(d/'r21-r31-independent-normal/replay'),
         'r32i_parent_replay')
    need(len(products)==len(measurements)==3 and len(faults)==52 and
         {x['route_source_plan_pin'] for x in products}==set(rows),'r32i_counts')
    for p in rows:need(inventory(journals/p)==inventory(d/'r21-r31-independent-normal/journals'/p),'r32i_journal')
    # Saved R32 is comparison target, never a source of the reference migration.
    actual=raw(products);(out/'independent-migrations.json').write_bytes(actual)
    expected_by={x['migration_pin']:x for x in products};audited=0
    for mode in ('normal','optimized'):
        base=s/('r21-r32-'+mode)
        need(actual==(base/'migration-candidates.json').read_bytes(),'r32i_migration_mismatch:'+mode)
        metric=json.loads((base/'resource-measurements.json').read_bytes())
        need(len(metric['accepted'])==3 and {a['migration_pin'] for a in metric['accepted']}==set(expected_by),
             'r32i_saved_measurement_domain')
        for a in metric['accepted']:
            validate_measurement(a,expected_by[a['migration_pin']],['fixed_R31','fixed_R26','source_qualification',
                'legacy_witness','legacy_replay','new_native_candidate','final_source_qualification'])
            audited+=1
    need(audited==6,'r32i_saved_measurements')
    (out/'additional-refusals.json').write_bytes(raw(faults))
    (out/'resource-measurements.json').write_bytes(raw(dict(accepted=measurements,
        refused=failed_measurements,actual_postwork_overruns=clock_faults)))
    result=dict(status=STATUS,sandbox_files_rehashed=50,R31_independent_members_rehashed=44,
        R30_independent_members_rehashed=44,R29_independent_members_rehashed=18,R26_targeted_audit_rehashed=True,
        actual_worker_boots=1,independent_migrations=3,legacy_surface_matches=9,legacy_history_events=13,
        legacy_events_replayed=39,independent_candidate_events=15,independent_candidate_observations=18,
        independent_candidate_epistemic_updates=9,independently_metered_reconstructions=3,
        saved_accepted_measurements_audited=6,actual_postwork_overrun_refusals=2,additional_refusals=52,
        exact_legacy_prefix=True,exact_R31_candidate_match=True,exact_R32_semantic_match=True,
        exact_parent_replay=True,final_scope_fault_refused=True,resource_measurements_separate=True,
        cooperative_acceptance_meter=True,legacy_cost_and_renewal_checks=True,measurement_binding_checked=True,
        legacy_prefix_rewritten=False,archived_candidate_retroactively_committed=False,
        compute_cost_metered=False,production_resource_policy='HOLD',hard_preemption=False,
        worker_cpu_metered=False,production_clock_validated=False,selected_mode='sequential',all_modes_certified=False,
        recursive_parent_worker_replay=False,native_promotion='HOLD',canonical_mission_kernel_repaired=False,
        formal_descent=False,full_integration=False,active_now=False,**FLAGS)
    (out/'independent-result.json').write_bytes(raw(result));print(STATUS,flush=True)
if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
