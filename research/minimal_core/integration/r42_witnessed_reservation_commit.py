"""R42: separately persisted witness log for R41's research-only ledger.
Trusted cooperating local writers, separately retained external checkpoint.
Two files on one host are not independent failure domains or a trusted clock.
No production authorization, native reservation, or automatic retry of work.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,stat,fcntl,re
from pathlib import Path
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
    universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,native_reservation=False,
    requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
    historical_resolution_not_current_qualification=True)
class Hold(ValueError):pass
def need(ok,msg):
    if not ok:raise Hold(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def hexpin(x):return type(x) is str and re.fullmatch("[0-9a-f]{64}",x) is not None
def entry(seq,prev,payload):
    v=dict(schema="r42-witness-v1",seq=seq,prev=prev,payload=payload)
    return dict(**v,sha256=pin(v))
def descriptor(r,p,j,b,tip):
    state=r.replay(p,j,b,tip)
    return dict(tip=tip,bytes=len(b),sha256=h(b),events=state["next_seq"])
def witness_state(r,p,j,w,b,checkpoint):
    need(hexpin(checkpoint),"HOLD:checkpoint_required")
    need(w and w.endswith(b"\n"),"HOLD:witness_torn")
    prev="0"*64;seen=False;committed=None;pending=None;aborts=commits=0;prefix=None
    for seq,line in enumerate(w.splitlines(keepends=True)):
        try:e=json.loads(line)
        except (ValueError,UnicodeError) as exc:raise Hold("HOLD:witness_parse") from exc
        need(type(e) is dict and raw(e)==line and type(e.get("seq")) is int and e==entry(seq,prev,e.get("payload")),"HOLD:witness_chain")
        v=e["payload"];kind=v["kind"]
        if seq==0:
            need(kind=="genesis" and set(v)=={"kind","journal"},"HOLD:witness_genesis")
            committed=v["journal"]
            need(type(committed["bytes"]) is int and committed["bytes"]>0 and committed["events"]==1,"HOLD:witness_genesis_domain")
            prefix=b[:committed["bytes"]]
            need(len(prefix)==committed["bytes"] and h(prefix)==committed["sha256"],"HOLD:committed_prefix_missing")
            need(descriptor(r,p,j,prefix,committed["tip"])==committed,"HOLD:witness_genesis_binding")
        elif kind=="prepare":
            need(pending is None and set(v)=={"kind","old","next","event_utf8"} and v["old"]==committed,"HOLD:witness_prepare_order")
            need(type(v["event_utf8"]) is str,"HOLD:prepared_event_domain")
            add=v["event_utf8"].encode("utf-8")
            need(add.endswith(b"\n") and len(add.splitlines())==1,"HOLD:prepared_event_domain")
            full=prefix+add
            need(descriptor(r,p,j,full,v["next"]["tip"])==v["next"] and v["next"]["events"]==committed["events"]+1,"HOLD:prepared_binding")
            pending=dict(record=e["sha256"],next=v["next"],event_utf8=v["event_utf8"])
        elif kind in ("commit","recover_commit","abort"):
            need(pending is not None and set(v)=={"kind","prepare","journal"} and v["prepare"]==pending["record"],"HOLD:witness_resolution_order")
            if kind=="abort":
                need(v["journal"]==committed,"HOLD:abort_binding");aborts+=1
            else:
                need(v["journal"]==pending["next"],"HOLD:commit_binding")
                prefix+=pending["event_utf8"].encode("utf-8");committed=pending["next"];commits+=1
                need(b[:len(prefix)]==prefix,"HOLD:committed_prefix_missing")
            pending=None
        else:raise Hold("HOLD:witness_kind")
        prev=e["sha256"];seen=seen or prev==checkpoint
    need(seen,"HOLD:checkpoint_missing")
    need(b.startswith(prefix),"HOLD:committed_prefix_missing")
    if pending is None:
        need(b==prefix,"HOLD:unwitnessed_suffix")
        status="MATCHED"
    else:
        full=prefix+pending["event_utf8"].encode("utf-8")
        if b==prefix:status="PREPARED_NO_APPEND"
        elif b==full:status="PREPARED_EXACT_APPEND"
        elif full.startswith(b):status="PREPARED_TORN_APPEND"
        else:status="PREPARED_FOREIGN_APPEND"
    state=r.replay(p,j,prefix,committed["tip"])
    return dict(status=status,witness_tip=prev,next_seq=seq+1,committed=committed,pending=pending,
        commits=commits,aborts=aborts,historical_active=state["state"]["active"] is not None,
        historical_blocked=state["state"]["blocked"],**FLAGS)
class Witness:
    """Exclusive coordinator lock then R41 lock. Direct R41 writers are outside
    the cooperation contract. A checkpoint held outside these two files is
    required to reject joint rollback. Recovery never samples or performs work.
    """
    def __init__(self,path,journal):
        self.path=Path(path);self.journal=journal;self.r=None
    def bind(self,r):
        self.r=r;return self
    def _open(self,create=False,readonly=False):
        fl=(os.O_RDONLY if readonly else os.O_RDWR|os.O_APPEND)|os.O_NOFOLLOW|os.O_CLOEXEC
        if create:fl|=os.O_CREAT|os.O_EXCL
        fd=os.open(self.path,fl,0o600)
        try:
            fcntl.flock(fd,fcntl.LOCK_SH if readonly else fcntl.LOCK_EX)
            a=os.fstat(fd);b=self.path.stat(follow_symlinks=False)
            need(stat.S_ISREG(a.st_mode) and a.st_nlink==1 and (a.st_dev,a.st_ino)==(b.st_dev,b.st_ino),"HOLD:witness_identity")
            return fd
        except BaseException:os.close(fd);raise
    def _pair(self,wf,jf,checkpoint):
        return witness_state(self.r,self.journal.p,self.journal.j,self.r.load_bytes(wf),self.r.load_bytes(jf),checkpoint)
    def create(self,genesis_tip):
        wf=self._open(create=True)
        try:
            jf=self.journal._open(readonly=True)
            try:
                d=descriptor(self.r,self.journal.p,self.journal.j,self.r.load_bytes(jf),genesis_tip)
                need(d["events"]==1,"HOLD:only_genesis")
                e=entry(0,"0"*64,dict(kind="genesis",journal=d))
                self.r.write_all(wf,raw(e))
                df=os.open(self.path.parent,os.O_DIRECTORY|os.O_RDONLY)
                try:os.fsync(df)
                finally:os.close(df)
                return e["sha256"]
            finally:os.close(jf)
        finally:os.close(wf)
    def inspect(self,checkpoint):
        wf=self._open(readonly=True)
        try:
            jf=self.journal._open(readonly=True)
            try:return self._pair(wf,jf,checkpoint)
            finally:os.close(jf)
        finally:os.close(wf)
    def _write_journal(self,jf,b):self.r.write_all(jf,b)
    def apply(self,checkpoint,expected,op,cut=lambda stage:None):
        wf=self._open()
        try:
            jf=self.journal._open()
            try:
                old=self._pair(wf,jf,checkpoint)
                need(old["witness_tip"]==expected,"HOLD:witness_cas")
                need(old["status"]=="MATCHED","HOLD:pending_resolution")
                r=self.r;p=self.journal.p;j=self.journal.j;b=r.load_bytes(jf)
                state=r.replay(p,j,b,old["committed"]["tip"])
                s=self.journal.sample() # fresh, under both exclusive locks
                _,result=r.advance(p,j,state["state"],op,s,state["next_seq"])
                ev=r.event(state["next_seq"],state["tip"],dict(op=op,sample=s,result=result));add=raw(ev)
                target=descriptor(r,p,j,b+add,ev["sha256"])
                prep=entry(old["next_seq"],expected,dict(kind="prepare",old=old["committed"],next=target,event_utf8=add.decode("utf-8")))
                cut("before_prepare");r.write_all(wf,raw(prep));cut("after_prepare")
                self._write_journal(jf,add);cut("after_journal")
                check=self._pair(wf,jf,checkpoint)
                need(check["status"]=="PREPARED_EXACT_APPEND" and check["pending"]["record"]==prep["sha256"],"HOLD:post_append")
                done=entry(old["next_seq"]+1,prep["sha256"],dict(kind="commit",prepare=prep["sha256"],journal=target))
                r.write_all(wf,raw(done));cut("after_commit")
                final=self._pair(wf,jf,checkpoint);need(final["status"]=="MATCHED" and final["witness_tip"]==done["sha256"],"HOLD:post_commit")
                return final,result
            finally:os.close(jf)
        finally:os.close(wf)
    def resolve(self,checkpoint,expected):
        """Explicit historical reconciliation, no sampler, no replayed work."""
        wf=self._open()
        try:
            jf=self.journal._open()
            try:
                v=self._pair(wf,jf,checkpoint);need(v["witness_tip"]==expected,"HOLD:witness_cas")
                need(v["status"] in ("PREPARED_NO_APPEND","PREPARED_EXACT_APPEND"),"HOLD:unresolvable")
                # Recovered exact bytes are fsynced before the witness decision.
                os.fsync(jf)
                k="abort" if v["status"]=="PREPARED_NO_APPEND" else "recover_commit"
                d=v["committed"] if k=="abort" else v["pending"]["next"]
                e=entry(v["next_seq"],expected,dict(kind=k,prepare=v["pending"]["record"],journal=d))
                self.r.write_all(wf,raw(e))
                final=self._pair(wf,jf,checkpoint);need(final["status"]=="MATCHED" and final["witness_tip"]==e["sha256"],"HOLD:resolution_binding")
                return final
            finally:os.close(jf)
        finally:os.close(wf)
