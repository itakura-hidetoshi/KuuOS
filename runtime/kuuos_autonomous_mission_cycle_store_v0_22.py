"""R33: versioned, fixed-endpoint Native migration store candidate.
Legacy v0.21 bytes remain unchanged; v0.22 events and migration/measurement
evidence form a separately typed extension. Only externally pinned R31/R32
certificates are accepted. Recovery is archival, not a live capability.
Cooperating local writers only; no legacy mixed-writer or power-loss claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import dataclass,asdict
from pathlib import Path
from copy import deepcopy
import fcntl,json,os,stat
from runtime import kuuos_autonomous_mission_cycle_migration_v0_22 as r32
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

r31=r32.r31
r30=r31.r30
r26=r30.r26
r24=r30.r24
SCHEMA='kuuos_autonomous_mission_migration_store_v0_22'
R32_RECEIPT='9ac32d749e71f2a818a7a0334145da7a7afca1026e963832cbaafa2ff7bea50c'
R32_BLOB='0a1e92d02d92f24f6e17ae291d08b3ae6591e157'
R32_AUDIT='946e836a39c7b3794c2cac8d22eaa248dc5122e05ae10f622e7f6278cf024f88'
RESOURCE_PINS={'normal':'f57cb06aa18596050c57bc4ee87e567ab7b7d4077818d0f099824aab642f5896',
               'optimized':'6d2fd407111d07c080e2c45fe38b8445d9fbe32e67c039a10c73e5de5af253d3'}
CONTRACT_PIN='2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54'
MISSION_PIN='fa2d64712cde56ed80d20eb5f840e15512618b19d9e7397b6f91a21c265ff0fb'
STEM='r21-r32-independent-'
STAGES=('source_qualification','legacy_witness','legacy_replay','independent_observations',
        'independent_native_cycle','migration_reconstruction','final_source_qualification')
ORDER=('contract.json','legacy-genesis.json','legacy-ledger.jsonl','legacy-snapshot.json',
       'migration.json','native-initial.json','native-events.jsonl','native-state.json',
       'resource-evidence.json','manifest.json')
LOCK='.native-v022.lock'
class StoreHold(ValueError):pass
def need(v,why):
    if not v:raise StoreHold(why)
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)

@dataclass(frozen=True)
class Certificate:
    receipt32:bytes
    migrations:bytes
    resource_normal:bytes
    resource_optimized:bytes
    receipt31:bytes
    cycles:bytes
    contract:bytes
    legacy_genesis:bytes
    legacy_ledger:bytes
    legacy_snapshot:bytes
    source_plan_pin:str

def _fixed(cert):
    need(type(cert) is Certificate and all(type(getattr(cert,k)) is bytes for k in (
        'receipt32','migrations','resource_normal','resource_optimized','receipt31','cycles',
        'contract','legacy_genesis','legacy_ledger','legacy_snapshot')),'r33_certificate_type')
    b=cert.receipt32
    need(h(b)==R32_RECEIPT and r32.blob(b)==R32_BLOB,'r33_R32_receipt')
    r=json.loads(b)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R32_NATIVE_MIGRATION_BUDGET_INDEPENDENT_PASS' and
         r['run_id']=='48521253064' and r['tested_head']=='7e982088de9bb8067bec5b308115ca970c44bea7' and
         r['R31_independent_receipt_sha256']==r32.R31_RECEIPT and r['independent_runner_certified'] is True and
         r['normal_optimized_semantic_exact'] is True and r['raw_timing_byte_equality_required'] is False and
         len(r['files'])==50 and r['independent_migrations']==3 and r['independent_candidate_events']==15 and
         r['independently_metered_reconstructions']==3 and r['saved_accepted_measurements_audited']==6 and
         r['actual_postwork_overrun_refusals']==2 and r['additional_refusals']==52 and
         r['exact_R32_semantic_match'] is True and r['exact_legacy_prefix'] is True and
         r['measurement_binding_checked'] is True and r['selected_mode']=='sequential' and
         r['native_promotion']=='HOLD' and r['production_resource_policy']=='HOLD' and nonauthority(r) and
         all(r[k] is False for k in ('active_now','hard_preemption','worker_cpu_metered','compute_cost_metered',
             'production_clock_validated','legacy_prefix_rewritten','archived_candidate_retroactively_committed')),
         'r33_R32_scope')
    need(h(cert.migrations)==R32_AUDIT and all(
         r['files'].get(STEM+m+'/independent-migrations.json')==R32_AUDIT for m in RESOURCE_PINS),
         'r33_R32_migrations')
    rows=json.loads(cert.migrations)
    need(type(rows) is list and len(rows)==3 and raw(rows)==cert.migrations,'r33_migrations_domain')
    migrations={x['route_source_plan_pin']:x for x in rows}
    p=cert.source_plan_pin
    need(len(migrations)==3 and p in migrations,'r33_scope')
    cycles=r32.fixed31(cert.receipt31,cert.cycles)
    need(set(cycles)==set(migrations),'r33_R31_R32_domain')
    return r,migrations,cycles

def _resource(a,m):
    l=asdict(r32.CAP)
    need(a['schema']=='r32-scoped-resource-measurement-v1' and
         a['migration_pin']==m['migration_pin'] and a['plan_pin']==m['route_source_plan_pin'] and
         a['candidate_pin']==m['fresh_candidate_pin'] and a['limits']==m['resource_policy']==l and
         a['observed_events']==m['new_events']==5 and
         a['observed_isolated_observations']==m['new_observations']==6 and
         a['observed_epistemic_updates']==m['epistemic_updates']==3 and
         a['accepted_within_research_limits'] is True and a['compute_cost_conversion'] is None and
         a['hard_preemption'] is False and a['cpu_scope']=='invoking_python_process_only' and
         a['wall_scope']=='elapsed_including_worker_waits' and nonauthority(a),'r33_resource_relation')
    need(tuple(x['stage'] for x in a['stages'])==STAGES and all(
         type(x[k]) is int and x[k]>=0 for x in a['stages'] for k in ('wall_ns','process_cpu_ns')) and
         all(type(a[k]) is int and 0<a[k]<=l['max_'+k] and sum(x[k] for x in a['stages'])<=a[k]
             for k in ('wall_ns','process_cpu_ns')),'r33_resource_bound')

def validate(cert):
    r,rows,cycles=_fixed(cert);p=cert.source_plan_pin;m=rows[p];c=cycles[p]
    need(m['schema']==r32.SCHEMA and m['migration_pin']==pin({k:v for k,v in m.items() if k!='migration_pin'}) and
         m['R31_receipt_pin']==r32.R31_RECEIPT and m['R26_receipt_pin']==r32.R26_RECEIPT and
         m['legacy_version']=='v0.21' and m['successor_version']=='v0.22' and
         m['from_route']==r31.EFFECT and m['to_route']==r31.OBSERVATION and m['migration_boundary_phase']=='plan' and
         m['legacy_event_count']==13 and m['legacy_cycle_index']==2 and m['candidate_event_count']==18 and
         m['candidate_native_cycle_index']==3 and m['candidate_research_cycle_index']==6 and
         m['archived_R31_candidate_pin']==m['fresh_candidate_pin']==pin(c) and
         m['native_initial']==c['initial'] and m['candidate_terminal_digest']==c['state']['mission_cycle_state_digest'] and
         m['candidate_event_digests']==[x['mission_cycle_event_digest'] for x in c['events']] and
         m['qualification_pin']==c['initial']['source_qualification_pin'] and m['scope_pin']==c['initial']['source_scope_pin'] and
         m['native_promotion']=='HOLD' and m['production_resource_policy']=='HOLD' and
         m['new_native_candidate_only'] is True and m['fresh_compute_acceptance_metered'] is True and
         all(m[k] is False for k in ('compute_cost_metered','legacy_prefix_rewritten','archived_candidate_retroactively_committed','active_now'))
         and nonauthority(m),'r33_migration_relation')
    legacy={'genesis.json':cert.legacy_genesis,'cycle-ledger.jsonl':cert.legacy_ledger,'snapshot.json':cert.legacy_snapshot}
    need(all(m['legacy_surfaces'][n]==h(v) and all(r['files'].get(STEM+mode+'/legacy-history/'+n)==h(v)
             for mode in RESOURCE_PINS) for n,v in legacy.items()),'r33_legacy_member')
    need(h(cert.contract)==CONTRACT_PIN,'r33_contract_pin')
    contract=json.loads(cert.contract);g=json.loads(cert.legacy_genesis);mission=g['mission_state']
    need(raw(contract)==cert.contract and h(raw(mission))==MISSION_PIN and
         g['contract_digest']==contract['mission_contract_digest'] and g['mission_id']==contract['mission_id'],
         'r33_contract_relation')
    commits=[json.loads(line) for line in cert.legacy_ledger.splitlines(keepends=True)]
    anchor=r31.replay_legacy(contract,mission,g['initial_cycle_state'],commits)
    need(b''.join(raw(x) for x in commits)==cert.legacy_ledger and r26.pretty(g)==cert.legacy_genesis and
         r26.pretty(anchor)==cert.legacy_snapshot and anchor==c['legacy_anchor'] and
         pin(commits)==m['legacy_commits_pin']==c['legacy_commits_pin'] and
         anchor['mission_cycle_state_digest']==m['legacy_anchor_digest']==c['initial']['legacy_anchor_digest'],
         'r33_legacy_replay')
    events,state=r31._fold(c['initial'],[x['payload'] for x in c['events']],c['events'])
    need(events==c['events'] and state==c['state'] and state['event_count']==18 and state['cycle_index']==3 and
         state['research_cycle_index']==6 and state['active_learning_pin'] is None and
         all(x['route']==r31.OBSERVATION and x['metadata']=={'effectful':False} and nonauthority(x) for x in events),
         'r33_extension_replay')
    need(r32.mission_budget(contract,mission,anchor,effect_cost=0.0,additional_cycles=1)==m['legacy_resource_envelope'],
         'r33_legacy_budget')
    resource={}
    for mode,b in (('normal',cert.resource_normal),('optimized',cert.resource_optimized)):
        need(h(b)==RESOURCE_PINS[mode]==r['files'].get(STEM+mode+'/resource-measurements.json'),
             'r33_R32_resource:'+mode)
        a=json.loads(b);accepted=a['accepted']
        by={x['plan_pin']:x for x in accepted}
        need(len(accepted)==len(by)==3 and set(by)==set(rows),'r33_resource_domain:'+mode)
        for key,x in by.items():_resource(x,rows[key])
        resource[mode]=dict(parent_member_sha256=h(b),measurement=by[p])
    re=raw(dict(schema='r33-retained-resource-evidence-v1',migration_pin=m['migration_pin'],
         source_plan_pin=p,parent_receipt_sha256=R32_RECEIPT,mode_evidence=resource,
         historical_only=True,current_metered_admission=False,compute_cost_conversion=None,**FLAGS))
    vals=(cert.contract,cert.legacy_genesis,cert.legacy_ledger,cert.legacy_snapshot,raw(m),
          raw(c['initial']),b''.join(raw(x) for x in events),raw(state),re)
    data=dict(zip(ORDER[:-1],vals,strict=True))
    manifest=dict(schema=SCHEMA,R32_receipt_pin=R32_RECEIPT,R31_receipt_pin=r32.R31_RECEIPT,
         migration_pin=m['migration_pin'],source_plan_pin=p,scope_pin=m['scope_pin'],
         legacy_anchor_digest=m['legacy_anchor_digest'],candidate_terminal_digest=m['candidate_terminal_digest'],
         legacy_event_count=13,extension_event_count=5,candidate_event_count=18,
         legacy_cycle_index=2,candidate_native_cycle_index=3,candidate_research_cycle_index=6,
         member_pins={k:h(v) for k,v in data.items()},historical_only=True,
         legacy_prefix_rewritten=False,production_resource_policy='HOLD',native_promotion='HOLD',
         current_eligibility='HOLD',active_now=False,**FLAGS)
    data['manifest.json']=raw(manifest)
    return m,c,data

def load(**kwargs):
    cert=Certificate(**kwargs);validate(cert);return cert

class Store:
    """Exact R31/R32 certified endpoint; append-only ordered repair.
    The fixed lock is never removed. Old v0.21 Store must not write here.
    A complete archived endpoint is not a production commit or authority.
    """
    def __init__(self,root,cert):
        validate(cert);self.root=Path(root);self.cert=cert
    def initialize(self):
        r24._dir(self.root.parent);self.root.mkdir(exist_ok=False)
        r24._exclusive(self.root/LOCK,b'');r24._sync_dir(self.root);r24._sync_dir(self.root.parent)
    @contextmanager
    def _locked(self,blocking=True):
        r24._dir(self.root);path=self.root/LOCK;r24._regular(path)
        fd=os.open(path,os.O_RDWR|os.O_NOFOLLOW|os.O_NONBLOCK)
        try:
            fcntl.flock(fd,fcntl.LOCK_EX if blocking else fcntl.LOCK_EX|fcntl.LOCK_NB)
            st=os.fstat(fd);ls=path.lstat()
            need(stat.S_ISREG(st.st_mode) and st.st_nlink==1 and st.st_size==0 and
                 (st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino),'r33_lock_identity')
            yield
            ls=path.lstat()
            need((st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino) and ls.st_size==0,'r33_lock_changed')
        finally:os.close(fd)
    def _observe(self,expected):
        need(tuple(expected)==ORDER and set(p.name for p in self.root.iterdir())<=set(ORDER)|{LOCK},
             'r33_unknown_surface')
        result={};prior=True
        for n in ORDER:
            b=r26._read(self.root/n,len(expected[n]))
            need(b is None or prior,'r33_surface_order:'+n)
            need(b is None or expected[n].startswith(b),'r33_nonprefix:'+n)
            result[n]=b;prior=prior and b==expected[n]
        return result
    def _sync(self):
        for name in ORDER:
            fd=os.open(self.root/name,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK)
            try:os.fsync(fd)
            finally:os.close(fd)
        r24._sync_dir(self.root)
    def recover(self,*,repair=False):
        need(type(repair) is bool,'r33_repair_flag')
        m,c,expected=validate(self.cert)
        with self._locked():
            before=self._observe(expected)
            need(before==expected or repair,'r33_incomplete_endpoint')
            appended={}
            for n in ORDER:
                b=before[n];extra=expected[n][len(b or b''):]
                if repair and b!=expected[n]:r26._append(self.root,n,b,extra)
                appended[n]=len(extra)
            if repair:self._sync()
            need(self._observe(expected)==expected,'r33_final_exact_bytes')
            return dict(schema=SCHEMA,status='APPENDED' if any(appended.values()) else 'RECOVERED',
                migration_pin=m['migration_pin'],source_plan_pin=m['route_source_plan_pin'],
                surface_pins={k:h(v) for k,v in expected.items()},appended_bytes=appended,
                manifest_pin=h(expected['manifest.json']),legacy_event_count=13,extension_event_count=5,
                candidate_event_count=18,legacy_cycle_index=2,candidate_native_cycle_index=3,
                candidate_state=deepcopy(c['state']),exact_endpoint=True,retained_prefix=True,
                historical_only=True,current_eligibility='HOLD',production_resource_policy='HOLD',
                native_promotion='HOLD',active_now=False,**FLAGS)

def _qualify(args):return r30.qualify(*args)
def inspect_live(target,journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin):
    """Freshly observe the old source and the exact archived migration.
    Does not mint v0.22 execution credentials or activate the candidate."""
    need(type(target) is Store and type(journal) is r30.Store and type(source) is r24.Store,'r33_live_type')
    m,c,expected=validate(target.cert);p=target.cert.source_plan_pin
    need(journal.cert.source_plan_pin==p==h(source.cert.plan),'r33_scope')
    for other in (journal.root,source.root,directory):
        op=Path(other).resolve();rp=target.root.resolve()
        need(op!=rp and not op.is_relative_to(rp) and not rp.is_relative_to(op),'r33_target_alias')
    need(live.contract==target.cert.contract and h(live.mission)==MISSION_PIN and
         source.cert.anchor==raw(c['legacy_anchor']),'r33_live_legacy_binding')
    args=(journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin)
    with current(bridge.owner,bridge.port) as (hist,_,ready):
        q=_qualify(args)
        need(pin(q)==m['qualification_pin'] and q['source_scope_pin']==m['scope_pin'] and
             q['source_plan_pin']==p and q['cycle5_execution_eligibility']=='HOLD','r33_live_scope')
        with target._locked():
            need(target._observe(expected)==expected,'r33_incomplete_endpoint')
            after=_qualify(args)
            with current(bridge.owner,bridge.port) as (now,_,fresh):
                need(after==q and now==hist and ready['cycle']['point']==fresh['cycle']['point'] and
                     target._observe(expected)==expected,'r33_final_live_reobservation')
    return dict(schema=SCHEMA,source_plan_pin=p,migration_pin=m['migration_pin'],
        manifest_pin=h(expected['manifest.json']),source_qualification_pin=pin(q),
        candidate_terminal_digest=m['candidate_terminal_digest'],source_scope_pin=m['scope_pin'],
        exact_archive_observed=True,fresh_source_observed=True,source_cycle_qualification=4,
        candidate_native_cycle_index=3,candidate_research_cycle_index=6,
        observation_not_capability=True,requires_fresh_qualification_at_use=True,
        current_native_execution_eligibility='HOLD',production_resource_policy='HOLD',
        native_promotion='HOLD',active_now=False,**FLAGS)
