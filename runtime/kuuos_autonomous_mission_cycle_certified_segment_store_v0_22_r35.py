"""R35: immutable, receipt-pinned Native v0.22 successor segment store.
Restores only the exact R34 independently certified bytes. A historical
measurement is not a current resource admission or execution credential.
Cooperating local writers only. The parent R33 store is never rewritten.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import dataclass
from pathlib import Path
import fcntl,json,os,stat

from runtime import kuuos_autonomous_mission_cycle_live_v0_22_r34 as r34
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

r33=r34.r33
r32=r34.r32
r26=r33.r26
r24=r33.r24
SCHEMA='kuuos_native_v022_certified_successor_segment_store_r35'
RECEIPT='0b7db3f40e8617159c594d458355ce7e3eb2e22b91dd1d77877244a1b95f1344'
BLOB='ccd45fc07111359f97234e34df3e46b1c105a8f1'
AUDIT='dd66ba16886b5d16dd8ff5c2115cd7fdb7fd12adbeea0996448124ca67803c9d'
STEM='r21-r34-independent-'
MODES=('normal','optimized')
SEMANTIC=('origin.json','events.jsonl','state.json','manifest.json')
SEGMENT=(*SEMANTIC,'resource-measurement.json')
ORDER=('binding.json',*SEGMENT,'seal.json')
LOCK='.native-segment-v022-r35.lock'
class SegmentHold(ValueError):pass
def need(ok,why):
    if not ok:raise SegmentHold(why)
def flags(x):return all(x.get(k) is False for k in FLAGS)
def pins(d):return {k:h(v) for k,v in d.items()}
@dataclass(frozen=True)
class Certificate:
    receipt34:bytes
    reference_audit:bytes
    receipt33:bytes
    audit33:bytes
    source_plan_pin:str
    mode:str
    origin:bytes
    events:bytes
    state:bytes
    manifest:bytes
    resource:bytes

def fixed(cert,parent):
    need(type(cert) is Certificate and type(parent) is r33.Store and
         type(cert.mode) is str and cert.mode in MODES and
         type(cert.source_plan_pin) is str and cert.source_plan_pin==parent.cert.source_plan_pin,
         'r35_scope')
    need(all(type(getattr(cert,k)) is bytes for k in (
        'receipt34','reference_audit','receipt33','audit33','origin','events','state','manifest','resource')),
         'r35_certificate_type')
    b=cert.receipt34
    need(h(b)==RECEIPT and r32.blob(b)==BLOB,'r35_R34_receipt')
    r=json.loads(b)
    counts=dict(R34_sandbox_files_rehashed=138,R33_independent_files_rehashed=112,
        independent_reference_cycles=3,independent_native_events=15,independent_isolated_observations=18,
        independent_belief_updates=9,real_initial_final_qualifications=6,actual_cold_reopens=6,
        fixed_sandbox_measurements_audited=6,fresh_measurements_audited=3,
        original_refusals_replayed=16,additional_fixed_or_structural_refusals=36,
        standalone_meter_observations=3,standalone_meter_acceptances=3,late_fault_refusals=1)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R34_LIVE_NATIVE_CYCLE_INDEPENDENT_PASS' and
         r['run_id']=='48531958410' and r['tested_head']=='2e04b4bb9f4ae91064bf173c4ca2534fbbd84043' and
         r['sandbox_receipt_sha256']=='c40f980dd1403c9a07e5822fc576d23758a61ba212e41ee290916a8e75f8b8b8' and
         r['R33_independent_receipt_sha256']==r34.RECEIPT and len(r['files'])==170 and
         all(type(r[k]) is int and r[k]==v for k,v in counts.items()) and
         all(r[k] is True for k in ('independent_runner_certified','normal_optimized_semantic_exact',
              'exact_reference_match','old_archive_unchanged','standalone_reopen_not_authentication',
              'current_compute_admission_metered')) and
         all(r[k] is False for k in ('raw_timing_byte_equality_required','new_segment_interruption_repair_certified',
              'production_clock_validated','whole_worker_cpu_metered','active_now','full_integration',
              'formal_descent','canonical_mission_kernel_repaired')) and
         all(r[k]=='HOLD' for k in ('native_promotion','current_native_execution_eligibility','production_resource_policy'))
         and flags(r),'r35_R34_scope')
    need(h(cert.reference_audit)==AUDIT and all(
         r['files'].get(STEM+mode+'/reference-audit.json')==AUDIT for mode in MODES),'r35_reference_audit')
    a=json.loads(cert.reference_audit);by={x['plan_pin']:x for x in a};p=cert.source_plan_pin
    need(raw(a)==cert.reference_audit and len(a)==len(by)==3 and p in by,'r35_audit_domain')
    row=by[p]
    need(all(row[k]==v for k,v in dict(cold_reopens=2,independent_event_count=5,independent_observations=6,
        independent_belief_updates=3,real_initial_final_qualifications=2,fixed_sandbox_measurements=2).items()) and
         row['old_archive_unchanged'] is True and row['fresh_measurement_checked'] is True and
         flags(row),'r35_audit_scope')
    data=dict(zip(SEGMENT,(cert.origin,cert.events,cert.state,cert.manifest,cert.resource),strict=True))
    member_pins=pins(data)
    need(row['exact_reference_members']=={k:member_pins[k] for k in SEMANTIC},'r35_reference_members')
    for mode in MODES:
        prefix=STEM+mode+'/'
        need(all(r['files'].get(prefix+'reference/'+p+'/'+k)==member_pins[k] and
                 r['files'].get(prefix+'fresh/successors/'+p+'/'+k)==member_pins[k]
                 for k in SEMANTIC),'r35_independent_semantics:'+mode)
    prefix=STEM+cert.mode+'/fresh/successors/'+p+'/'
    need(all(r['files'].get(prefix+k)==v for k,v in member_pins.items()),'r35_receipt_member:'+cert.mode)
    migration,c,old,q=r34.fixed(cert.receipt33,cert.audit33,parent)
    events=[json.loads(x) for x in cert.events.splitlines(keepends=True)]
    replay,state=r34.fold(c['state'],[e['payload'] for e in events],events)
    need(len(events)==5 and events==replay and events[0]['payload']['current_source_observation']==q and
         state['event_count']==23 and state['extension_event_count']==10 and
         state['cycle_index']==4 and state['research_cycle_index']==7 and flags(state),'r35_semantic_replay')
    expected=r34.segment(migration,c,old,q,replay,state)
    need(all(expected[k]==data[k] for k in SEMANTIC),'r35_semantic_bytes')
    meas=json.loads(cert.resource);limits=r32.Limits(**meas['limits']);r32.validate_limits(limits)
    need(raw(meas)==cert.resource and meas['schema']=='r34-current-scoped-compute-measurement' and
         meas['manifest_pin']==h(cert.manifest) and meas['accepted_within_research_limits'] is True and
         tuple(x['stage'] for x in meas['stages'])==r34.STAGES and
         all(type(x[k]) is int and x[k]>=0 for x in meas['stages'] for k in ('wall_ns','process_cpu_ns')) and
         all(type(meas[k]) is int and 0<sum(x[k] for x in meas['stages'])<=meas[k]<=getattr(limits,'max_'+k)
             for k in ('wall_ns','process_cpu_ns')) and
         (meas['observed_events'],meas['observed_isolated_observations'],meas['observed_epistemic_updates'])==(5,6,3)
         and meas['cpu_scope']=='invoking_python_process_only' and meas['wall_scope']=='elapsed_including_worker_waits'
         and meas['hard_preemption'] is False and meas['persistence_time_included'] is False and
         meas['compute_cost_conversion'] is None and meas['production_resource_policy']=='HOLD' and flags(meas),
         'r35_measurement')
    binding=dict(schema=SCHEMA,source_plan_pin=p,scope_pin=migration['scope_pin'],measurement_mode=cert.mode,
        independent_receipt_sha256=RECEIPT,reference_audit_sha256=AUDIT,
        parent_receipt_sha256=r34.RECEIPT,parent_manifest_pin=h(old['manifest.json']),
        parent_terminal_digest=c['state']['mission_cycle_state_digest'],candidate_terminal_digest=state['mission_cycle_state_digest'],
        certified_segment_member_pins=member_pins,measurement_historical_only=True,
        current_compute_admission=False,current_native_execution_eligibility='HOLD',
        native_promotion='HOLD',production_resource_policy='HOLD',**FLAGS)
    full={'binding.json':raw(binding),**data}
    endpoint=h(full['binding.json'])
    full['seal.json']=raw(dict(schema=SCHEMA,endpoint_id=endpoint,member_pins=pins(full),
        historical_only=True,external_certificate_bound=True,active_now=False,
        current_compute_admission=False,current_native_execution_eligibility='HOLD',
        native_promotion='HOLD',production_resource_policy='HOLD',**FLAGS))
    need(tuple(full)==ORDER,'r35_order')
    return endpoint,full,old

def endpoint_id(cert,parent):return fixed(cert,parent)[0]

class Store:
    """Only the receipt-bound historical endpoint, not a live append API."""
    def __init__(self,root,cert,parent):
        self.root=Path(root);self.cert=cert;self.parent=parent
        self._identity(fixed(cert,parent)[0])
    def _identity(self,endpoint):
        need(self.root.name==endpoint,'r35_endpoint_identity')
        a=self.root.resolve();b=self.parent.root.resolve()
        need(a!=b and not a.is_relative_to(b) and not b.is_relative_to(a),'r35_parent_alias')
    def initialize(self):
        endpoint,_,old=fixed(self.cert,self.parent);self._identity(endpoint)
        r24._dir(self.root.parent)
        with self.parent._locked():
            need(self.parent._observe(old)==old,'r35_parent_incomplete')
            self.root.mkdir(exist_ok=False)
            r24._exclusive(self.root/LOCK,b'')
            r24._sync_dir(self.root);r24._sync_dir(self.root.parent)
    @contextmanager
    def _locked(self,blocking=True):
        r24._dir(self.root);path=self.root/LOCK;r24._regular(path)
        fd=os.open(path,os.O_RDWR|os.O_NOFOLLOW|os.O_NONBLOCK)
        try:
            fcntl.flock(fd,fcntl.LOCK_EX if blocking else fcntl.LOCK_EX|fcntl.LOCK_NB)
            st=os.fstat(fd);ls=path.lstat()
            need(stat.S_ISREG(st.st_mode) and st.st_nlink==1 and st.st_size==0 and
                 (st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino),'r35_lock_identity')
            yield
            ls=path.lstat()
            need((st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino) and ls.st_size==0,'r35_lock_changed')
        finally:os.close(fd)
    def _observe(self,expected):
        need(tuple(expected)==ORDER and set(p.name for p in self.root.iterdir())<=set(ORDER)|{LOCK},
             'r35_unknown_surface')
        result={};prior=True
        for name in ORDER:
            b=r26._read(self.root/name,len(expected[name]))
            need(b is None or prior,'r35_surface_order:'+name)
            need(b is None or expected[name].startswith(b),'r35_nonprefix:'+name)
            result[name]=b;prior=prior and b==expected[name]
        return result
    def _sync(self):
        for name in ORDER:
            fd=os.open(self.root/name,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK)
            try:os.fsync(fd)
            finally:os.close(fd)
        r24._sync_dir(self.root)
    def recover(self,*,repair=False):
        need(type(repair) is bool,'r35_repair_flag')
        endpoint,expected,old=fixed(self.cert,self.parent);self._identity(endpoint)
        with self.parent._locked():
            need(self.parent._observe(old)==old,'r35_parent_incomplete')
            with self._locked():
                before=self._observe(expected)
                need(before==expected or repair,'r35_incomplete_endpoint')
                appended={}
                for n in ORDER:
                    b=before[n];extra=expected[n][len(b or b''):]
                    if repair and b!=expected[n]:r26._append(self.root,n,b,extra)
                    appended[n]=len(extra)
                if repair:self._sync()
                need(self._observe(expected)==expected,'r35_final_exact_bytes')
                need(self.parent._observe(old)==old,'r35_parent_changed')
                return dict(schema=SCHEMA,status='APPENDED' if any(appended.values()) else 'RECOVERED',
                    endpoint_id=endpoint,measurement_mode=self.cert.mode,source_plan_pin=self.cert.source_plan_pin,
                    binding_pin=h(expected['binding.json']),seal_pin=h(expected['seal.json']),
                    resource_measurement_pin=h(expected['resource-measurement.json']),
                    surface_pins=pins(expected),appended_bytes=appended,exact_endpoint=True,
                    retained_prefix=True,external_certificate_bound=True,historical_only=True,
                    measurement_historical_only=True,current_compute_admission=False,
                    current_native_execution_eligibility='HOLD',native_promotion='HOLD',production_resource_policy='HOLD',
                    active_now=False,**FLAGS)
