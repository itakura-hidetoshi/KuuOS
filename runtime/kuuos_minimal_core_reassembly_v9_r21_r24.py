"""R21 R24: externally pinned, live-qualified candidate cycle journal.
Only the exact R23 independent transcript is admitted. Recovering a valid
prefix is not recovering its certified endpoint. Repair only appends the
missing exact bytes, including after a torn last line.
All public store operations recheck the retained owner gate and live ticket.
This is a scoped research journal, not the canonical Native Mission Store.
No claim about an uncooperative filesystem writer or a global latest tip.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
from dataclasses import dataclass
from pathlib import Path
import fcntl,json,os,re,stat

from runtime import kuuos_minimal_core_reassembly_v9_r21_r19_r2 as r19
from runtime import kuuos_minimal_core_reassembly_v9_r21_r21 as r21
from runtime import kuuos_minimal_core_reassembly_v9_r21_r23_r2 as r23
from runtime.kuuos_minimal_core_reassembly_v9_r21_r9 import current
from runtime.kuuos_minimal_core_reassembly_v9_r21_r18 import raw,h,pin,FLAGS

SCHEMA='r21-r24-certified-candidate-cycle-journal-v1'
RECEIPT_SHA256='05ebc19871237bef8b02a1efad74e552ec859a98b0d19c2a984f471612df137d'
RECEIPT_BLOB='0bb141e0f9b476a88db12666c4a26964673a0929'
RECEIPT_HEAD='c0e9855deca62a5b28c96335e5775c8fa37859d7'

class JournalHold(ValueError):pass

def need(ok,why):
    if not ok:raise JournalHold(why)

def receipt(rb):
    need(type(rb) is bytes and h(rb)==RECEIPT_SHA256 and r19.blob(rb)==RECEIPT_BLOB,
         'r24_R23_independent_receipt')
    r=json.loads(rb)
    need(r['status']=='SCOPED_REASSEMBLY_V9_R21_R23_R2_INDEPENDENT_PASS' and
         r['run_id']=='48270856219' and r['tested_head']=='4b300130153e780782155e2f9ef1a3efbe58bdfd' and
         r['sandbox_run_id']=='48260919170' and r['independent_runner_certified'] is True and
         r['sandbox_outputs_exact'] is True and r['exact_live_replay'] is True and
         r['independently_reconstructed_candidates']==12 and r['independently_reconstructed_events']==120 and
         r['unpinned_fold_counterexamples']==12 and r['caller_paired_false_verdict_counterexamples']==12 and
         len(r['files'])==154 and all(r[k] is False for k in
         ('general_fold_endpoint_authentication','general_fold_payload_authentication','native_cycle4_activated',
          'canonical_mission_kernel_repaired','new_native_mission_event_issued','new_native_learn_receipt_issued',
          'formal_descent','full_integration','active_now',*FLAGS)),'r24_R23_scope')
    return r

@dataclass(frozen=True)
class Certificate:
    receipt:bytes
    plan:bytes
    candidate:bytes
    anchor:bytes
    events:bytes

def _validate(cert):
    need(type(cert) is Certificate and all(type(getattr(cert,k)) is bytes for k in
         ('receipt','plan','candidate','anchor','events')),'r24_certificate_type')
    r=receipt(cert.receipt);p=h(cert.plan)
    members={'replay/replay/plans/'+p+'.json':cert.plan,
        'replay/candidates/'+p+'/candidate.json':cert.candidate,
        'replay/candidates/'+p+'/native-anchor.json':cert.anchor,
        'replay/candidates/'+p+'/events.jsonl':cert.events}
    for tail,b in members.items():
        need(all(r['files'].get(f'r21-r23-r2-independent-{mode}/{tail}')==h(b)
                 for mode in ('normal','optimized')),'r24_independent_member')
    plan=json.loads(cert.plan);c=json.loads(cert.candidate);anchor=json.loads(cert.anchor)
    events=[json.loads(line) for line in cert.events.splitlines(keepends=True)]
    need(raw(plan)==cert.plan and raw(c)==cert.candidate and raw(anchor)==cert.anchor and
         b''.join(raw(ev) for ev in events)==cert.events and c['events']==events and
         c['anchor']==anchor and c['successor_plan_pin']==p and c['scope']==plan['basis']['current_scope'] and
         len(events)==len(c['expected_payloads'])==10 and
         c['state']['candidate_cycle_index']==4 and c['state']['candidate_phase']=='plan' and
         c['state']['active_learning_pin'] is None and anchor['cycle_index']==2 and
         c['candidate_cycle4_plan_reached'] is True and c['native_prefix_unchanged'] is True and
         all(x[k] is False for x in (plan,plan['basis'],c,c['state'],*events) for k in FLAGS) and
         c['native_cycle4_activated'] is False and c['active_now'] is False,'r24_certificate_relation')
    state=r23.fold(anchor,c['scope'],c['source_plan'],events,c['expected_payloads'])
    need(state==c['state'] and state['candidate_event_count']==10,'r24_certified_fold')
    return plan,c,state

def load_certificate(rb,plan,candidate,anchor,events):
    cert=Certificate(rb,plan,candidate,anchor,events);_validate(cert);return cert

def _genesis(cert,plan,c,state):
    return dict(schema=SCHEMA,external_receipt_sha256=RECEIPT_SHA256,
        plan_pin=h(cert.plan),candidate_pin=h(cert.candidate),anchor_pin=h(cert.anchor),
        expected_ledger_sha256=h(cert.events),expected_ledger_bytes=len(cert.events),
        expected_event_count=10,expected_terminal_pin=pin(state),scope_pin=pin(c['scope']),
        record_pin=plan['basis']['live_record_pin'],mode=c['scope']['mode'],binding=c['scope']['binding'],
        candidate_cycle_index=4,native_cycle_index=2,
        future_candidate_only=True,active_now=False,**FLAGS)

def _regular(path):
    try:st=path.lstat()
    except OSError as exc:raise JournalHold('r24_missing_or_unreadable:'+path.name) from exc
    need(stat.S_ISREG(st.st_mode) and st.st_nlink==1,'r24_regular_file:'+path.name)

def _dir(path):
    need(path.is_dir() and not path.is_symlink(),'r24_journal_directory')

def _sync_dir(path):
    fd=os.open(path,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW)
    try:os.fsync(fd)
    finally:os.close(fd)

def _write_all(fd,data):
    view=memoryview(data)
    while view:
        n=os.write(fd,view)
        need(0<n<=len(view),'r24_write_progress')
        view=view[n:]

def _exclusive(path,data):
    fd=os.open(path,os.O_WRONLY|os.O_CREAT|os.O_EXCL|os.O_NOFOLLOW,0o600)
    try:_write_all(fd,data);os.fsync(fd)
    finally:os.close(fd)

class Store:
    """Fixed certified endpoint; no arbitrary event submission interface.
    Local flock coordinates cooperating journal users. The existing owner
    gate is held before taking the journal lock, throughout qualification
    and I/O. A stored candidate is historical evidence, not a capability.
    """
    def __init__(self,root,cert):
        _validate(cert);self.root=Path(root);self.cert=cert
        self.g=self.root/'genesis.json';self.l=self.root/'events.jsonl';self.lock=self.root/'journal.lock'

    @contextmanager
    def _qualified(self,boundary,bridge,live,ticket,directory,record_pin):
        plan,c,state=_validate(self.cert)
        need(type(boundary) is r21.Boundary,'r24_live_boundary')
        with current(bridge.owner,bridge.port) as (history,_,ready):
            observed=boundary.read_retained(bridge,live,4,ticket,directory,record_pin)
            scope=r21._scope(boundary._cert,bridge,live,4,history,ready)
            rec=json.loads(observed);basis=plan['basis']
            need(h(observed)==record_pin==basis['live_record_pin'] and raw(rec)==observed and
                 rec['scope']==scope==c['scope']==basis['current_scope'] and
                 rec['outputs']['learning']==basis['learning_pin'] and
                 rec['outputs']['belief']==basis['belief_pin'] and
                 rec['outputs']['verification']==basis['verification_pin'] and
                 basis['binding']==bridge.pin and basis['requested_research_cycle']==4 and
                 rec['future_eligible_in_requested_research_cycle'] is True and
                 rec['retained_not_authority'] is True,'r24_live_scope')
            genesis=_genesis(self.cert,plan,c,state)
            def recheck():
                with current(bridge.owner,bridge.port) as (after,_,fresh):
                    need(boundary.read_retained(bridge,live,4,ticket,directory,record_pin)==observed and
                         r21._scope(boundary._cert,bridge,live,4,after,fresh)==scope,'r24_final_live_scope')
            yield genesis,state,recheck

    @contextmanager
    def _locked(self):
        _dir(self.root);_regular(self.lock)
        fd=os.open(self.lock,os.O_RDWR|os.O_NOFOLLOW)
        try:
            fcntl.flock(fd,fcntl.LOCK_EX)
            need(set(x.name for x in self.root.iterdir())=={'genesis.json','events.jsonl','journal.lock'},
                 'r24_journal_domain')
            for p in (self.g,self.l,self.lock):_regular(p)
            yield
        finally:
            fcntl.flock(fd,fcntl.LOCK_UN);os.close(fd)

    def _prefix(self,g):
        need(self.g.read_bytes()==raw(g),'r24_genesis_pin')
        b=self.l.read_bytes()
        need(self.cert.events.startswith(b),'r24_nonprefix_ledger')
        return b

    def initialize(self,boundary,bridge,live,ticket,directory,record_pin):
        with self._qualified(boundary,bridge,live,ticket,directory,record_pin) as (g,_,recheck):
            recheck()
            _dir(self.root.parent)
            self.root.mkdir(exist_ok=False)
            _exclusive(self.lock,b'')
            with self.lock.open('r+b') as lock:
                fcntl.flock(lock.fileno(),fcntl.LOCK_EX)
                _exclusive(self.g,raw(g));_exclusive(self.l,b'')
                _sync_dir(self.root);_sync_dir(self.root.parent)
            return dict(status='INITIALIZED',genesis_pin=pin(g),**FLAGS)

    def recover(self,boundary,bridge,live,ticket,directory,record_pin):
        with self._qualified(boundary,bridge,live,ticket,directory,record_pin) as (g,state,recheck):
            with self._locked():
                before=self._prefix(g)
                need(before==self.cert.events,'r24_incomplete_endpoint')
                recheck()
                need(self._prefix(g)==before,'r24_final_ledger')
                return dict(status='RECOVERED',ledger_sha256=h(before),state=state,
                     certified_endpoint_exact=True,active_now=False,**FLAGS)

    def complete(self,boundary,bridge,live,ticket,directory,record_pin):
        with self._qualified(boundary,bridge,live,ticket,directory,record_pin) as (g,state,recheck):
            with self._locked():
                before=self._prefix(g);suffix=self.cert.events[len(before):]
                recheck()
                need(self._prefix(g)==before,'r24_preappend_ledger')
                if suffix:
                    fd=os.open(self.l,os.O_WRONLY|os.O_APPEND|os.O_NOFOLLOW)
                    try:_write_all(fd,suffix);os.fsync(fd)
                    finally:os.close(fd)
                else:
                    # A previous process may have died after write but before fsync.
                    fd=os.open(self.l,os.O_RDONLY|os.O_NOFOLLOW)
                    try:os.fsync(fd)
                    finally:os.close(fd)
                after=self._prefix(g)
                need(after==self.cert.events and after==before+suffix,'r24_append_exact')
                recheck()
                need(self._prefix(g)==after,'r24_final_ledger')
                return dict(status='APPENDED' if suffix else 'REPLAYED',
                    before_sha256=h(before),appended_bytes=len(suffix),suffix_sha256=h(suffix),
                    ledger_sha256=h(after),state=state,certified_endpoint_exact=True,
                    prefix_retained=True,active_now=False,**FLAGS)
