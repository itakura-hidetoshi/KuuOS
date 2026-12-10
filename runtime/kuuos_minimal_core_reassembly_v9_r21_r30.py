"""R21 R30: strictly pinned fresh-cycle journal and renewed source qualification.
Cold recovery is archival only. Requalification uses a new live R21 boundary
and the existing cycle-4 source gate; no general cycle-5 credential is issued.
Cooperating local filesystem users only; no power-loss or Native promotion claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import dataclass
from pathlib import Path
import fcntl,json,os,stat
from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
from runtime import kuuos_minimal_core_reassembly_v9_r21_r26 as r26
from runtime import kuuos_minimal_core_reassembly_v9_r21_r28 as r28
from runtime import kuuos_minimal_core_reassembly_v9_r21_r29 as r29
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

RECEIPT='1c0e879e2d94d574e2e718a076e81748c7f6e743e6e622b2da66f642a97aec2d'
BLOB='ae75bb6376b54ffe9ef6c09e9f48f58cddb55a59'
AUDIT='cf95529bae626415a1b946d8835fb90549963cb2ae28887d14ef39b1785d3ec3'
SCHEMA='r21-r30-fresh-cycle-persistence-v1'
ORDER=('genesis.json','events.jsonl','state.json')
LOCK='journal.lock'
CHECKS=['current_owner_qualification','fixed_receipt_and_scope','exact_ledger_bytes',
        'append_exact_suffix_only','reobserve_terminal','retain_counterevidence']
class PersistenceHold(ValueError):pass
def need(ok,why):
    if not ok:raise PersistenceHold(why)
def nonauthority(x):return all(x.get(k) is False for k in FLAGS)
def fixed(rb,ab):
    need(type(rb) is bytes and h(rb)==RECEIPT and r28.blob(rb)==BLOB,'r30_R29_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R29_FRESH_CYCLE_INDEPENDENT_PASS' and
         r['run_id']=='48508807213' and r['tested_head']=='cefdc5dfedb48a9099bdc5c6ecf18dd0bf36d26f' and
         r['R28_independent_receipt_sha256']==r29.PIN and
         r['sandbox_receipt_sha256']=='4f324589ff7f7f81aecd2ae64e96481aa55302d9ce7ea56763d1d5dabf399226' and
         r['independent_runner_certified'] is True and r['normal_optimized_exact'] is True and
         r['exact_sandbox_reconstruction'] is True and r['final_fault_after_learning'] is True and
         r['independent_research_cycles']==3 and r['independent_research_events']==15 and
         r['independent_isolated_observations']==15 and r['independent_native_epistemic_updates']==9 and
         r['independent_future_plans']==3 and r['additional_refusals']==19 and len(r['files'])==18 and
         r['selected_mode']=='sequential' and r['native_promotion']=='HOLD' and nonauthority(r) and
         all(r[k] is False for k in ('active_now','native_cycle5_activated','canonical_mission_kernel_repaired',
                 'full_integration','formal_descent','all_modes_certified','recursive_parent_worker_replay')),
         'r30_R29_scope')
    need(type(ab) is bytes and h(ab)==AUDIT and all(
         r['files'].get('r21-r29-independent-'+m+'/independent-fresh-cycles.json')==h(ab)
         for m in ('normal','optimized')),'r30_R29_audit')
    a=json.loads(ab)
    need(type(a) is list and len(a)==3 and raw(a)==ab,'r30_R29_domain')
    rows={x['genesis']['source_plan_pin']:x for x in a}
    need(len(rows)==3,'r30_R29_distinct')
    return rows

@dataclass(frozen=True)
class Certificate:
    receipt:bytes
    audit:bytes
    source_plan_pin:str

def validate(cert):
    need(type(cert) is Certificate,'r30_certificate_type')
    rows=fixed(cert.receipt,cert.audit);p=cert.source_plan_pin
    need(type(p) is str and p in rows,'r30_certified_scope')
    row=rows[p];g=row['genesis'];ev=row['events'];st=row['state']
    need(g['source_plan_pin']==p and g['source_candidate_cycle']==4 and g['native_cycle_index']==2 and
         g['route']=='OBSERVATION_PLAN' and g['R28_receipt_pin']==r29.PIN and len(ev)==5 and
         st['phase']=='plan' and st['cycle_index']==5 and st['event_count']==5 and
         st['active_learning_pin'] is None and row['native_promotion']=='HOLD' and
         row['active_now'] is False and row['native_cycle5_activated'] is False and
         row['current_scope_reobserved'] is True and row['original_journal_unchanged'] is True and
         all(nonauthority(x) for x in (row,g,st,*ev)),'r30_candidate_relation')
    payloads=[x['payload'] for x in ev]
    need(r29.fold(g,payloads,ev)==(ev,st),'r30_pinned_fold')
    v=payloads[1];l=payloads[2]['learning'];b=payloads[2]['belief'];rp=payloads[3];plan=payloads[4]
    samples=payloads[0]['samples']
    need(len(samples)==5 and len(b['events'])==3 and b['snapshot']['revision']==13 and
         v['verdict']=='passed' and v['all_checks_passed'] is True and v['observations_pin']==pin(samples) and
         v['prefix_counterevidence']==pin(samples[0]) and v['divergent_same_length_counterevidence']==pin(samples[3]) and
         samples[0]['accepted'] is False and samples[3]['accepted'] is False and
         l['source_verification_pin']==pin(v) and l['source_belief_pin']==pin(b) and
         l['previous_learning_pin']==g['learning_source_pin'] and
         l['condition']=='exact_certified_endpoint_not_equal_length_or_prefix' and
         l['required_checks']==CHECKS and l['active_from_cycle']==5 and l['future_only'] is True and
         l['active_now'] is False and l['past_records_changed'] is False and l['native_learn_receipt'] is False and
         rp['source_learning_pin']==pin(l) and rp['native_promotion']=='HOLD' and
         plan['source_replan_pin']==pin(rp) and plan['requested_research_cycle']==5 and
         plan['requires_fresh_qualification'] is True and plan['active_learning_pin'] is None and
         plan['active_now'] is False and plan['steps']==[
            dict(step='reobserve',effectful=False,checks=CHECKS),
            dict(step='verify',effectful=False,depends_on=['reobserve'])] and
         all(nonauthority(x) for x in (v,l,b,rp,plan)),'r30_future_plan')
    ledger=b''.join(raw(x) for x in ev)
    marker=dict(schema=SCHEMA,receipt_pin=RECEIPT,audit_pin=AUDIT,source_plan_pin=p,
         R29_genesis=g,scope_pin=g['scope_pin'],R29_product_pin=pin(row),ledger_sha256=h(ledger),
         ledger_bytes=len(ledger),state_pin=pin(st),plan_pin=pin(plan),learning_pin=pin(l),
         native_cycle_index=2,research_cycle_index=5,historical_only=True,active_now=False,**FLAGS)
    return row,dict(zip(ORDER,(raw(marker),ledger,raw(st)),strict=True))
def load(rb,ab,p):
    cert=Certificate(rb,ab,p);validate(cert);return cert

class Store:
    """Fixed R29 certificate, stable lock and exact ordered-prefix recovery.
    An existing local prefix is never accepted as the endpoint. No arbitrary
    event append entry. Repair may complete a prefix; refusal is not rollback.
    """
    def __init__(self,root,cert):
        validate(cert);self.root=Path(root);self.cert=cert
    def initialize(self):
        r24._dir(self.root.parent);self.root.mkdir(exist_ok=False)
        r24._exclusive(self.root/LOCK,b'');r24._sync_dir(self.root);r24._sync_dir(self.root.parent)
    @contextmanager
    def _locked(self):
        r24._dir(self.root);path=self.root/LOCK;r24._regular(path)
        fd=os.open(path,os.O_RDWR|os.O_NOFOLLOW|os.O_NONBLOCK)
        try:
            fcntl.flock(fd,fcntl.LOCK_EX)
            st=os.fstat(fd);ls=path.lstat()
            need(stat.S_ISREG(st.st_mode) and st.st_nlink==1 and st.st_size==0 and
                 (st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino),'r30_lock_identity')
            yield
            ls=path.lstat()
            need((st.st_dev,st.st_ino)==(ls.st_dev,ls.st_ino) and ls.st_size==0,'r30_lock_changed')
        finally:os.close(fd)
    def _observe(self,expected):
        need(set(x.name for x in self.root.iterdir())<=set(ORDER)|{LOCK},'r30_unknown_target')
        result={};prior=True
        for name in ORDER:
            full=expected[name];data=r26._read(self.root/name,len(full))
            need(data is None or prior,'r30_surface_order:'+name)
            need(data is None or full.startswith(data),'r30_nonprefix:'+name)
            result[name]=data;prior=prior and data==full
        return result
    def _sync(self):
        for name in ORDER:
            fd=os.open(self.root/name,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK)
            try:os.fsync(fd)
            finally:os.close(fd)
        r24._sync_dir(self.root)
    def recover(self,*,repair=False):
        need(type(repair) is bool,'r30_repair_flag')
        row,expected=validate(self.cert)
        with self._locked():
            before=self._observe(expected)
            need(before==expected or repair,'r30_incomplete_endpoint')
            counts={}
            for name in ORDER:
                b=before[name];suffix=expected[name][len(b or b''):]
                if repair and b!=expected[name]:r26._append(self.root,name,b,suffix)
                counts[name]=len(suffix)
            if repair:self._sync()
            need(self._observe(expected)==expected,'r30_final_exact_bytes')
            return dict(schema=SCHEMA,status='APPENDED' if any(counts.values()) else 'RECOVERED',
                source_plan_pin=self.cert.source_plan_pin,surface_pins={k:h(v) for k,v in expected.items()},
                appended_bytes=counts,terminal_pin=pin(row['state']),research_cycle_index=5,
                research_event_count=5,native_cycle_index=2,exact_endpoint=True,retained_prefix=True,
                historical_only=True,current_eligibility='HOLD',native_promotion='HOLD',active_now=False,**FLAGS)

def qualify(journal,rb27,ab27,source,boundary,bridge,live,directory,record_pin):
    """New source qualification, not a cycle-5 ticket or execution permission.
    No caller-supplied ticket. The source cycle-4 qualification is issued in
    a fresh Boundary incarnation and the two certified endpoints are joined.
    The observation is nontransferable and must be made again at later use.
    """
    need(type(journal) is Store and type(source) is r24.Store and type(boundary) is r21.Boundary
         and type(bridge) is r28.Bridge,'r30_live_types')
    row,expected=validate(journal.cert);g=row['genesis'];p=journal.cert.source_plan_pin
    need(h(source.cert.plan)==p,'r30_source_plan')
    root=journal.root.resolve()
    for other in (source.root,directory):
        op=Path(other).resolve()
        need(root!=op and not root.is_relative_to(op) and not op.is_relative_to(root),'r30_target_alias')
    with current(bridge.owner,bridge.port) as (hist,_,ready):
        fresh=r21.Boundary(boundary._cert)
        ticket=fresh.issue(bridge,live,4)
        args=(rb27,ab27,p,source,fresh,bridge,live,ticket,directory,record_pin)
        observed=r28.observe(*args)
        need(pin(observed)==g['R28_observation_pin'] and observed['scope_pin']==g['scope_pin'] and
             observed['candidate_terminal_pin']==g['source_candidate_terminal_pin'] and
             observed['native_anchor_pin']==g['native_anchor_pin'] and
             observed['current_eligibility']=='OBSERVED_RESEARCH_ONLY','r30_source_scope')
        with journal._locked():
            need(journal._observe(expected)==expected,'r30_incomplete_endpoint')
            after=r28.observe(*args)
            with current(bridge.owner,bridge.port) as (hist2,_,ready2):
                need(after==observed and hist2==hist and ready2['cycle']['point']==ready['cycle']['point'] and
                     journal._observe(expected)==expected,'r30_final_live_reobservation')
        return dict(schema=SCHEMA,source_plan_pin=p,source_observation_pin=pin(observed),
            journal_terminal_pin=pin(row['state']),next_plan_pin=pin(row['events'][4]['payload']),
            source_scope_pin=g['scope_pin'],research_cycle_index=5,native_cycle_index=2,
            fresh_source_boundary=True,source_cycle_qualification=4,cycle5_plan_source_requalified=True,
            current_source_eligibility='OBSERVED_RESEARCH_ONLY',cycle5_execution_eligibility='HOLD',
            observation_not_capability=True,requires_fresh_qualification_at_use=True,
            native_promotion='HOLD',native_cycle5_activated=False,active_now=False,**FLAGS)
