"""R32: evidence-bound v0.21 -> v0.22 migration and resource admission.
The old 13 commits remain byte-identical. R31's extension is an archived
candidate, not past Native execution. A fresh isolated reconstruction is
measured and admitted only within a bounded research policy.
Legacy cost_units and elapsed/CPU time are distinct; no production tariff,
clock authority, hard preemption, or general promotion is claimed.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass,asdict
from hashlib import sha1
import json,math,time
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_22 as r31
from runtime import kuuos_autonomous_mission_cycle_kernel_v0_21 as legacy
from runtime.kuuos_mission_state_v0_20 import validate_mission_state
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

SCHEMA='kuuos_native_mission_migration_candidate_v0_22'
R31_RECEIPT='e33fd9b2d8e05fe1ea636f3560611de91288891246927acbfa5cfe63f806bd36'
R31_BLOB='d63ebae8e3f59163bc9c2c56e151631c207d7992'
R31_AUDIT='f0cd8d3a781a557c2cd02b861d52217d2136dbce7b8e8443e711b93cfc0d616e'
R26_RECEIPT='bc41ba65ce7be46348dba0ae5e8413df0ade6f876cc0b92900e0d60178129f7e'
R26_BLOB='26d96919cff97f843c66fc894cb5fd3ea4f4591d'
R26_AUDIT='74a115d7f509fbef211eab450d9b603a4bc3934587d539b969ee23731edc0d87'
LEGACY_SURFACES=('genesis.json','cycle-ledger.jsonl','snapshot.json')
class MigrationHold(ValueError):pass
class ResourceHold(MigrationHold):pass
def need(ok,why):
    if not ok:raise MigrationHold(why)
def blob(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)

def _member(rb,ab,receipt_pin,blob_pin,audit_pin,status,stem,member,count):
    need(type(rb) is bytes and h(rb)==receipt_pin and blob(rb)==blob_pin,'r32_'+stem+'_receipt')
    r=json.loads(rb)
    need(r['status']==status and r['independent_runner_certified'] is True and
         r['normal_optimized_exact'] is True and len(r['files'])==count and nonauthority(r),
         'r32_'+stem+'_scope')
    need(type(ab) is bytes and h(ab)==audit_pin and all(
         r['files'].get(stem+'-independent-'+mode+'/'+member)==audit_pin
         for mode in ('normal','optimized')),'r32_'+stem+'_audit')
    a=json.loads(ab)
    need(type(a) is list and raw(a)==ab and all(nonauthority(x) for x in a),'r32_'+stem+'_domain')
    return r,a

def fixed31(rb,ab):
    r,a=_member(rb,ab,R31_RECEIPT,R31_BLOB,R31_AUDIT,
        'SCOPED_REASSEMBLY_V9_R21_R31_NATIVE_ROUTE_KERNEL_INDEPENDENT_PASS',
        'r21-r31','independent-native-cycles.json',44)
    need(r['run_id']=='48516563036' and r['tested_head']=='8c247fa7e23448853cfb659cff6091493b913390' and
         r['R30_independent_receipt_sha256']==r31.R30_RECEIPT and r['exact_sandbox_reconstruction'] is True and
         r['legacy_native_replayed_events']==39 and r['legacy_idempotent_replays']==39 and
         r['independent_native_candidate_cycles']==3 and r['independent_native_candidate_events']==15 and
         r['independent_isolated_observations']==18 and r['independent_native_epistemic_updates']==9 and
         r['research_learning_consumptions']==3 and r['additional_refusals']==49 and
         r['selected_mode']=='sequential' and r['native_promotion']=='HOLD' and
         r['compute_cost_metered'] is False and r['active_now'] is False and len(a)==3,'r32_R31_scope')
    rows={x['initial']['source_plan_pin']:x for x in a}
    need(len(rows)==3 and all(x['version']==r31.STATE and x['native_promotion']=='HOLD' and
         x['initial']['event_count']==13 and x['initial']['cycle_index']==2 and
         x['state']['event_count']==18 and x['state']['cycle_index']==3 and
         x['state']['research_cycle_index']==6 and x['state']['compute_cost_metered'] is False and
         x['state']['active_learning_pin'] is None and len(x['events'])==5 and
         x['legacy_anchor']['event_count']==13 and
         all(nonauthority(y) for y in (x['initial'],x['state'],*x['events'])) for x in a),'r32_R31_domain')
    return rows

def fixed26(rb,ab):
    r,a=_member(rb,ab,R26_RECEIPT,R26_BLOB,R26_AUDIT,
        'SCOPED_REASSEMBLY_V9_R21_R26_INDEPENDENT_PASS',
        'r21-r26','independent-reconstruction.json',266)
    need(r['run_id']=='48466020073' and r['independent_recoveries']==12 and
         r['historical_commits_replayed']==156 and r['fixed_endpoint_only'] is True and
         r['cooperating_writers_only'] is True and r['legacy_store_integrated'] is False and
         len(a)==12,'r32_R26_scope')
    rows={x['plan_pin']:x for x in a}
    need(len(rows)==12 and all(x['history']==13 and x['independently_replayed'] is True and
         x['current_eligibility_reobserved'] is True for x in a),'r32_R26_domain')
    return rows

@dataclass(frozen=True)
class Limits:
    max_wall_ns:int=240_000_000_000
    max_process_cpu_ns:int=180_000_000_000
    max_events:int=5
    max_observations:int=6
    max_epistemic_updates:int=3
CAP=Limits()

def validate_limits(limits):
    need(type(limits) is Limits,'r32_limits_type')
    for key,cap in asdict(CAP).items():
        value=getattr(limits,key)
        need(type(value) is int and 0<value<=cap,'r32_limit:'+key)

class Meter:
    """Cooperative acceptance meter, not an OS-wide resource sandbox.
    Wall time covers waits; CPU is the invoking Python process only.
    The meter is created internally, not supplied as a usage receipt.
    """
    def __init__(self,limits):
        validate_limits(limits);self.limits=limits
        self.wall0=time.monotonic_ns();self.cpu0=time.process_time_ns();self.stages=[]
    def sample(self):
        return dict(wall_ns=time.monotonic_ns()-self.wall0,
            process_cpu_ns=time.process_time_ns()-self.cpu0,stages=[dict(x) for x in self.stages],
            limits=asdict(self.limits),cpu_scope='invoking_python_process_only',
            wall_scope='elapsed_including_worker_waits',hard_preemption=False)
    def check(self):
        v=self.sample()
        if not 0<=v['wall_ns']<=self.limits.max_wall_ns:
            raise ResourceHold('r32_wall_budget')
        if not 0<=v['process_cpu_ns']<=self.limits.max_process_cpu_ns:
            raise ResourceHold('r32_cpu_budget')
        return v
    def counts(self,events,observations,updates):
        for k,n in (('max_events',events),('max_observations',observations),
                    ('max_epistemic_updates',updates)):
            if type(n) is not int or not 0<=n<=getattr(self.limits,k):
                raise ResourceHold('r32_work_budget:'+k)
    def step(self,name,fn):
        self.check();w=time.monotonic_ns();c=time.process_time_ns()
        try:result=fn()
        finally:self.stages.append(dict(stage=name,wall_ns=time.monotonic_ns()-w,
                                     process_cpu_ns=time.process_time_ns()-c))
        self.check()
        return result

def route_for(plan):
    need(plan['route']==r31.OBSERVATION and plan['requested_research_cycle']==5 and
         plan['requires_fresh_qualification'] is True and plan['active_now'] is False and
         plan['active_learning_pin'] is None and nonauthority(plan) and
         plan['steps']==[dict(step='reobserve',effectful=False,checks=list(r31.CHECKS)),
                         dict(step='verify',effectful=False,depends_on=['reobserve'])],
         'r32_route_not_observation')
    return r31.OBSERVATION

def mission_budget(contract,mission,anchor,*,effect_cost,additional_cycles):
    """Compatibility with the old contract's unit, not a CPU-to-cost tariff."""
    need(not validate_mission_state(mission,contract) and
         not legacy.validate_mission_cycle_state(anchor,contract,mission),'r32_mission_source')
    need(mission['lifecycle_state']=='active' and
         contract['valid_from_ms']<=anchor['updated_at_ms']<contract['expires_at_ms'],
         'r32_historical_contract_window')
    need(type(effect_cost) in (int,float) and math.isfinite(effect_cost) and effect_cost>=0 and
         type(additional_cycles) is int and additional_cycles>=0,'r32_cost_domain')
    env=contract['resource_envelope'];base=max(anchor['cumulative_cost'],mission['used_cost'])
    total=base+effect_cost;cycle=anchor['cycle_cost']+effect_cost
    cycles=max(anchor['completed_cycles'],mission['completed_cycles'])+additional_cycles
    need(total<=env['max_total_cost']-env['reserve_floor'],'r32_mission_total_budget')
    need(cycle<=env['max_cycle_cost'],'r32_mission_cycle_budget')
    need(cycles<=env['max_cycles_before_renewal'],'r32_mission_renewal_required')
    return dict(cost_unit=env['cost_unit'],historical_cumulative_cost=base,
        newly_accounted_effect_cost=effect_cost,projected_total_effect_cost=total,
        projected_cycle_effect_cost=cycle,projected_completed_cycles=cycles,
        max_total_cost=env['max_total_cost'],max_cycle_cost=env['max_cycle_cost'],
        reserve_floor=env['reserve_floor'],max_cycles_before_renewal=env['max_cycles_before_renewal'],
        historical_clock_only=True,production_clock_validated=False,
        compute_cost_conversion=None,production_resource_policy='HOLD',**FLAGS)

def bind_surfaces(data,audit):
    need(set(data)==set(LEGACY_SURFACES) and all(type(data[k]) is bytes for k in LEGACY_SURFACES),
         'r32_legacy_surface_domain')
    pins={k:h(data[k]) for k in LEGACY_SURFACES}
    need(all(pins[k]==audit['surface_pins'][k] for k in LEGACY_SURFACES),'r32_legacy_surface_mismatch')
    return pins

def _qualify(args):return r31.r30.qualify(*args)

def migrate(rb31,ab31,rb26,ab26,rb30,ab30,journal,rb27,ab27,source,boundary,bridge,live,
            directory,record_pin,initial,*,limits=CAP):
    """A fresh, measured, isolated migration candidate.
    Neither archived R31 success nor a meter packet is an admission ticket.
    No caller-supplied transition, cost conversion, or route choice.
    """
    meter=Meter(limits)
    try:
        rows=meter.step('fixed_R31',lambda:fixed31(rb31,ab31))
        old=meter.step('fixed_R26',lambda:fixed26(rb26,ab26))
        need(type(journal) is r31.r30.Store and type(source) is r31.r30.r24.Store,'r32_source_type')
        p=journal.cert.source_plan_pin
        need(p in rows and p in old and h(source.cert.plan)==p,'r32_scope')
        row,_=r31.r30.validate(journal.cert);reference=rows[p];g=row['genesis']
        route=route_for(row['events'][4]['payload'])
        meter.counts(5,6,3)
        qa=(journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin)
        with current(bridge.owner,bridge.port) as (history,_,ready):
            q=meter.step('source_qualification',lambda:_qualify(qa))
            need(q['source_plan_pin']==p and q['source_scope_pin']==g['scope_pin'] and
                 pin(q)==reference['initial']['source_qualification_pin'] and
                 q['cycle5_execution_eligibility']=='HOLD','r32_fresh_scope')
            source_bytes=r31._snapshot(journal)
            wbytes=meter.step('legacy_witness',lambda:r31.r16.read_r12(
                bridge,*live.chain[:4],r31.r16.R12_WITNESS)['witness'])
            need(h(wbytes)==r31.r16.R12_WITNESS,'r32_native_witness')
            w=json.loads(wbytes);commits=w['mission_commits']
            contract=json.loads(live.contract);mission=json.loads(live.mission)
            anchor=meter.step('legacy_replay',lambda:r31.replay_legacy(contract,mission,initial,commits))
            need(raw(anchor)==source.cert.anchor and anchor==w['mission_snapshot']==reference['legacy_anchor'] and
                 pin(commits)==reference['legacy_commits_pin'] and
                 pin(anchor)==g['native_anchor_pin'],'r32_legacy_anchor')
            legacy_genesis=dict(contract_digest=contract['mission_contract_digest'],mission_id=contract['mission_id'],
                mission_state=mission,initial_cycle_state=initial)
            data={'genesis.json':r31.r30.r26.pretty(legacy_genesis),
                  'cycle-ledger.jsonl':b''.join(raw(x) for x in commits),
                  'snapshot.json':r31.r30.r26.pretty(anchor)}
            surface_pins=bind_surfaces(data,old[p])
            budget=mission_budget(contract,mission,anchor,effect_cost=0.0,additional_cycles=1)
            candidate=meter.step('new_native_candidate',lambda:r31.construct(rb30,ab30,journal,rb27,ab27,
                source,boundary,bridge,live,directory,record_pin,initial))
            need(raw(candidate)==raw(reference),'r32_independent_candidate_mismatch')
            ev=candidate['events'];meter.counts(len(ev),candidate['new_observations'],candidate['epistemic_updates'])
            need(candidate['initial']['cycle_index']==2 and candidate['initial']['event_count']==13 and
                 candidate['state']['cycle_index']==3 and candidate['state']['event_count']==18 and
                 all(x['route']==route and x['metadata']=={'effectful':False} and nonauthority(x) for x in ev),
                 'r32_candidate_route')
            migration=dict(schema=SCHEMA,legacy_version='v0.21',successor_version='v0.22',
                legacy_anchor_digest=anchor['mission_cycle_state_digest'],legacy_surfaces=surface_pins,
                legacy_commits_pin=pin(commits),legacy_event_count=13,legacy_cycle_index=2,
                migration_boundary_phase='plan',from_route=r31.EFFECT,to_route=route,
                route_source_plan_pin=p,scope_pin=g['scope_pin'],qualification_pin=pin(q),
                R26_receipt_pin=R26_RECEIPT,R31_receipt_pin=R31_RECEIPT,
                archived_R31_candidate_pin=pin(reference),fresh_candidate_pin=pin(candidate),
                native_initial=candidate['initial'],candidate_terminal_digest=candidate['state']['mission_cycle_state_digest'],
                candidate_event_digests=[x['mission_cycle_event_digest'] for x in ev],
                candidate_event_count=18,candidate_native_cycle_index=3,candidate_research_cycle_index=6,
                new_events=5,new_observations=6,epistemic_updates=3,
                resource_policy=asdict(limits),legacy_resource_envelope=budget,
                legacy_prefix_rewritten=False,archived_candidate_retroactively_committed=False,
                new_native_candidate_only=True,compute_cost_metered=False,
                fresh_compute_acceptance_metered=True,production_resource_policy='HOLD',
                native_promotion='HOLD',active_now=False,**FLAGS)
            migration['migration_pin']=pin(migration)
            after=meter.step('final_source_qualification',lambda:_qualify(qa))
            with current(bridge.owner,bridge.port) as (now,_,fresh):
                need(after==q and now==history and ready['cycle']['point']==fresh['cycle']['point'] and
                     r31._snapshot(journal)==source_bytes,'r32_final_reobservation')
        measured=meter.check()
        measured.update(schema='r32-scoped-resource-measurement-v1',migration_pin=migration['migration_pin'],
            plan_pin=p,candidate_pin=pin(candidate),observed_events=len(ev),
            observed_isolated_observations=candidate['new_observations'],
            observed_epistemic_updates=candidate['epistemic_updates'],
            accepted_within_research_limits=True,compute_cost_conversion=None,**FLAGS)
        return dict(migration=migration,measurement=measured,legacy_bytes=data)
    except ValueError as exc:
        exc.r32_measurement=meter.sample()
        raise
