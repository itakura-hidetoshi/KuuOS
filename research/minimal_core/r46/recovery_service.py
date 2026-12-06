"""R46 exact append recovery and confirmed worker-group death.

Reuse R45's transcript grammar, worker, R37 terms and R44 channels.
A retained single host owns the pending append and current tip. Linux
process-group checks apply only to these cooperative spawned fixtures.
No recovery on loss of that host or ambiguous process identity.
"""
from dataclasses import dataclass
from multiprocessing import get_context
from pathlib import Path
import json,os,subprocess,sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'r45'))
from restart_service import Transcript,Owner,Worker,_worker,verify_log,TIP
from monotone_read import validate_history
from bounded_service import Channel,ReadPort
from bound_archive import Held,Missing,need,seal,sha

@dataclass(frozen=True)
class Intent:
    base_size: int
    base_hash: str
    parent: str
    suffix: bytes
    tip: str

class RecoveryLog(Transcript):
    """Exact-prefix completion of one retained append; never truncate."""
    def __init__(self,path,domain,profile,raw,expected_tip):
        verify_log(raw,domain,profile,expected_tip)
        self.path=Path(path);self.domain=domain;self.profile=profile
        self.tip=expected_tip;self.pending=None
        with self.path.open('xb') as f:
            f.write(raw);f.flush();os.fsync(f.fileno())

    def checked(self):
        if self.pending is not None:raise Held('HOLD:pending_transcript_append')
        return super().checked()

    def prepare(self,kind,data):
        raw,(lines,_,_)=self.checked()
        line=seal(dict(seq=len(lines),parent=self.tip,kind=kind,data=data))
        suffix=line+b'\n';tip=sha(line)
        verify_log(raw+suffix,self.domain,self.profile,tip)
        return Intent(len(raw),sha(raw),self.tip,suffix,tip)

    def _append_bytes(self,raw):
        # Existing file only. Missing file must never be initialized here.
        with self.path.open('r+b') as f:
            f.seek(0,os.SEEK_END)
            need(f.write(raw)==len(raw),'short_append')
            f.flush();os.fsync(f.fileno())

    def append(self,kind,data,*,fixture_cut=None):
        intent=self.prepare(kind,data)
        if fixture_cut is not None:
            need(type(fixture_cut) is int and 0<=fixture_cut<=len(intent.suffix),'cut_range')
        self.pending=intent
        if fixture_cut is not None:
            self._append_bytes(intent.suffix[:fixture_cut])
            raise Held('HOLD:injected_append_interruption')
        return self.recover()

    def recover(self):
        if self.pending is None:
            self.checked();return self.tip
        q=self.pending
        need(self.tip==q.parent,'pending_parent')
        if not self.path.is_file():raise Missing('NO_DATA:restart_log')
        raw=self.path.read_bytes()
        base=raw[:q.base_size];tail=raw[q.base_size:]
        need(len(base)==q.base_size and sha(base)==q.base_hash,'pending_base_mismatch')
        verify_log(base,self.domain,self.profile,q.parent)
        need(q.suffix.startswith(tail),'pending_suffix_mismatch')
        full=base+q.suffix
        verify_log(full,self.domain,self.profile,q.tip)
        self._append_bytes(q.suffix[len(tail):])
        need(self.path.read_bytes()==full,'pending_recovery_bytes')
        self.tip=q.tip;self.pending=None
        return self.tip

def _group_worker(inputs,raw,tip,r,a,fixture_survivor):
    # This is a new session for the worker and its cooperating descendants.
    # Never use the parent's process group as a recovery boundary.
    os.setsid()
    child=None
    try:
        if fixture_survivor:
            # A deliberately surviving fixture child tests why observing
            # only the parent exit is insufficient. No external operation.
            child=subprocess.Popen([sys.executable,'-c','import time; time.sleep(120)'])
        _worker(*inputs,raw,tip,r,a)
    finally:
        if child is not None:
            child.terminate();child.wait(timeout=10)

def live_group(pgid):
    """Linux observation of non-zombie members of the known fixture group."""
    need(type(pgid) is int and pgid>1 and pgid!=os.getpgrp(),'fixture_group_identity')
    live=[]
    for p in Path('/proc').iterdir():
        if not p.name.isdecimal():continue
        try:s=(p/'stat').read_text()
        except (FileNotFoundError,ProcessLookupError):continue
        # comm can contain spaces and closing parentheses.
        tail=s[s.rfind(')')+2:].split()
        need(len(tail)>=3,'proc_stat_schema')
        if int(tail[2])==pgid and tail[0] not in ('Z','X','x'):
            live.append(int(p.name))
    return tuple(sorted(live))

class GroupWorker(Worker):
    def __init__(self,inputs,raw,tip,fixture_survivor=False):
        ctx=get_context('spawn');r,rs=ctx.Pipe();a,as_=ctx.Pipe()
        self.read=ReadPort(r);self.admin=Channel(a)
        self.process=ctx.Process(target=_group_worker,args=(inputs,raw,tip,rs,as_,fixture_survivor))
        self.process.start();rs.close();as_.close()
        self.ready=None;self.confirmed=False
        self.reservation=tip;self.pgid=self.process.pid

class RecoveryOwner(Owner):
    """Host remains single-threaded and trusted; only explicit restarts."""
    def __init__(self,inputs,log):
        super().__init__(inputs,log);self.deaths=[]

    def start(self,*,fixture_survivor=False):
        self.stopped()
        _,(_,_,n)=self.log.checked()
        self.log.append('boot',dict(incarnation=n+1))
        raw,(_,policy,boots)=self.log.checked()
        self.worker=GroupWorker(self.inputs,raw,self.log.tip,fixture_survivor)
        ready=self.worker.observe_ready()
        q=validate_history(self.log.domain,policy)
        need(ready['state']['contexts']==q['contexts'] and ready['state']['revoked']==q['revoked'],'restart_policy_state')
        need(ready['transcript_tip']==self.log.tip and ready['incarnations']==boots and
             ready['policy_history']==[json.loads(x) for x in policy] and
             ready['state']['checkpoint']==sha(policy[-1]) and ready['grave_tip']==TIP and
             ready['profile_sha']==self.log.profile and ready['execution_permission'] is False and
             ready['terminal_bytes_unchanged'],'restart_observation')
        records=ready['term_records']
        need(len(records)==boots+2 and all(r['parent']==sha(seal(records[i-1])) and r['generation']==i
             for i,r in enumerate(records) if i),'term_lineage')
        events=[line for line in raw.splitlines()[1:] if json.loads(line)['kind']=='boot']
        need([r['new'] for r in records[2:]]==['r45:'+sha(e) for e in events] and
             ready['state']['term']==sha(seal(records[-1])),'term_boot_binding')
        if self.last is not None:
            need(records[:len(self.last['term_records'])]==self.last['term_records'] and
                 ready['state']['term']!=self.last['state']['term'],'term_continuity')
        need(os.getpgid(self.worker.process.pid)==self.worker.pgid and self.worker.pgid!=os.getpgrp(),'fixture_group_identity')
        self.worker.confirmed=True
        return self.worker.read,ready

    def stop(self):
        need(self.worker is not None and self.worker.confirmed,'worker_identity_unconfirmed')
        w=self.worker
        r=w.stop()
        need(not live_group(w.pgid),'worker_group_still_live')
        need(r==w.ready,'unexpected_stopped_state')
        self.last=r;self.worker=None;return r

    def recover_dead(self):
        need(self.worker is not None,'worker_not_selected')
        w=self.worker
        need(w.confirmed,'worker_identity_unconfirmed')
        w.process.join(0)
        if w.process.exitcode is None:raise Held('HOLD:worker_death_unconfirmed')
        if w.process.exitcode>=0:raise Held('HOLD:abnormal_exit_not_observed')
        if live_group(w.pgid):raise Held('HOLD:worker_group_still_live')
        self.log.checked()
        need(self.log.tip==w.reservation==w.ready['transcript_tip'],'worker_reservation_mismatch')
        w.disconnect()
        record=dict(incarnation=w.ready['incarnations'],reserved_tip=w.reservation,
                    term=w.ready['state']['term'],exitcode=w.process.exitcode,
                    group_nonrunning=True,ready_observed=True)
        self.deaths.append(record);self.last=w.ready;self.worker=None
        return record
