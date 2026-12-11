"""R41 research-only single-invocation exclusive accounting journal.
Not a kernel reservation, Native capability, or production policy.
Trusted harness supplies fresh samples under the journal lock.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,fcntl,hashlib,json,os,stat
from pathlib import Path
CPU=180000000; WALL=240000000000; CF=100000; WF=250000000
POLICY="345c3f748c85c3d698bde4de32b4a30721abe61e0a0822a47516b0bf470b8dac"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
    universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,
    native_reservation=False,requires_fresh_qualification_at_use=True)
class Hold(ValueError):pass
def need(ok,msg):
    if not ok:raise Hold(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return hashlib.sha256(raw(x)).hexdigest()
def domain(x):return {k:x[k] for k in ("boot_id","cgroup","inode","root_identity","worker_identity")}
def amount(c,w):return dict(cpu_usec=c,elapsed_ns=w)
def delta(a,b):return amount(b["cpu"]["usage_usec"]-a["cpu"]["usage_usec"],b["boot_after_ns"]-a["boot_after_ns"])
def accounting(res,s):
    used=delta(res["start"],s);d=res["demand"]
    need(all(type(v) is int and v>=0 for v in used.values()),"HOLD:counter_regression")
    unused={k:max(0,d[k]-used[k]) for k in d};excess={k:max(0,used[k]-d[k]) for k in d}
    need(all(d[k]+excess[k]==used[k]+unused[k] for k in d),"HOLD:conservation")
    return dict(requested=d,consumed_group_delta=used,unused=unused,overrun=excess)
def balance(a,s,active):
    elapsed=s["boot_after_ns"]-a["start"]["boot_before_ns"]
    remaining=amount(CPU-s["cpu"]["usage_usec"]-CF,WALL-elapsed-WF)
    held=accounting(active,s)["unused"] if active else amount(0,0)
    return dict(cumulative_group_consumption=amount(s["cpu"]["usage_usec"],elapsed),
        remaining_after_floor=remaining,outstanding=held,unallocated={k:remaining[k]-held[k] for k in remaining})
def valid_sample(p,j,a,s):
    j.check_sample(s)
    need(hashlib.sha256(p.policy_bytes()).hexdigest()==POLICY,"HOLD:policy")
    p.evaluate(p.policy_bytes(),a,s,p.demand(1,1))
def initial(p,j,a,s):
    valid_sample(p,j,a,s)
    need(all(v>=0 for v in balance(a,s,None)["unallocated"].values()),"HOLD:initial_budget")
    return dict(anchor=a,scope=domain(s),last=s,active=None,closed=0,blocked=False)
def advance(p,j,state,op,s,seq):
    st=copy.deepcopy(state);a=st["anchor"];prev=st["last"]
    valid_sample(p,j,a,s)
    need(domain(s)==st["scope"],"HOLD:scope_changed")
    need(prev["boot_after_ns"]<=s["boot_before_ns"] and all(prev["cpu"][k]<=s["cpu"][k] for k in prev["cpu"]),"HOLD:counter_or_clock_regression")
    need(type(op) is dict and type(op.get("kind")) is str,"HOLD:operation")
    kind=op["kind"];active=st["active"]
    if kind=="reserve":
        need(set(op)=={"kind","demand"},"HOLD:reserve_domain")
        need(active is None,"HOLD:exclusive_busy")
        need(st["blocked"] is False,"HOLD:latched_obstruction")
        d=op["demand"];need(type(d) is dict and set(d)=={"cpu_usec","elapsed_ns"} and all(type(v) is int and v>0 for v in d.values()),"HOLD:demand")
        v=p.evaluate(p.policy_bytes(),a,s,p.demand(d["cpu_usec"],d["elapsed_ns"]))
        need(v["numerical_headroom_observed"] is True,"HOLD:insufficient_headroom")
        active=dict(id=pin(dict(scope=st["scope"],anchor=a,seq=seq,demand=d)),start=s,demand=d)
        st["active"]=active
        report=accounting(active,s)
    else:
        need(kind in ("observe","cancel","settle") and set(op)=={"kind","id"},"HOLD:operation_domain")
        need(active is not None and op["id"]==active["id"],"HOLD:reservation_identity")
        report=accounting(active,s)
        if any(report["overrun"].values()):st["blocked"]=True
        if kind in ("cancel","settle"):
            st["active"]=None;st["closed"]+=1
    st["last"]=s
    bal=balance(a,s,st["active"])
    if any(v<0 for v in bal["remaining_after_floor"].values()):st["blocked"]=True
    result=dict(kind=kind,id=active["id"],accounting=report,balance=bal,
        released=report["unused"] if kind in ("cancel","settle") else amount(0,0),
        overrun_latched=st["blocked"],research_reservation_open=st["active"] is not None,
        cancellation_does_not_stop_worker=True,whole_group_delta_not_task_attribution=True,**FLAGS)
    return st,result
def event(seq,prev,payload):
    base=dict(schema="r41-reservation-journal-v1",seq=seq,prev=prev,payload=payload)
    return dict(**base,sha256=pin(base))
def write_all(fd,b):
    while b:
        n=os.write(fd,b);need(n>0,"HOLD:short_write");b=b[n:]
    os.fsync(fd)
def load_bytes(fd):
    os.lseek(fd,0,os.SEEK_SET);chunks=[]
    while True:
        b=os.read(fd,65536)
        if not b:break
        chunks.append(b)
    return b"".join(chunks)
def replay(p,j,b,expected):
    need(type(expected) is str and len(expected)==64,"HOLD:trusted_tip_required")
    need(b and b.endswith(b"\n"),"HOLD:torn_tail")
    state=None;prev="0"*64;results=[]
    for seq,line in enumerate(b.splitlines(keepends=True)):
        try:e=json.loads(line)
        except (ValueError,UnicodeError) as exc:raise Hold("HOLD:invalid_record") from exc
        need(type(e) is dict and raw(e)==line and type(e.get("seq")) is int and e==event(seq,prev,e.get("payload")),"HOLD:record_chain")
        v=e["payload"]
        if seq==0:
            need(set(v)=={"anchor","sample","policy_sha256","kind"} and v["kind"]=="genesis" and v["policy_sha256"]==POLICY,"HOLD:genesis")
            state=initial(p,j,v["anchor"],v["sample"])
        else:
            need(set(v)=={"op","sample","result"},"HOLD:record_domain")
            state,res=advance(p,j,state,v["op"],v["sample"],seq)
            need(raw(res)==raw(v["result"]),"HOLD:replay_result")
            results.append(res)
        prev=e["sha256"]
    need(prev==expected,"HOLD:tip_mismatch")
    return dict(tip=prev,next_seq=seq+1,state=state,results=results,**FLAGS)
class Journal:
    """Trusted local directory/cooperating callers; no same-uid adversary claim.
    Expected tip is externally supplied; log alone cannot detect valid suffix rollback.
    """
    def __init__(self,path,p,j,sample):
        self.path=Path(path);self.p=p;self.j=j;self.sample=sample
    def _open(self,create=False,readonly=False):
        flags=(os.O_RDONLY if readonly else os.O_RDWR|os.O_APPEND)|os.O_NOFOLLOW|os.O_CLOEXEC
        if create:flags|=os.O_CREAT|os.O_EXCL
        fd=os.open(self.path,flags,0o600)
        try:
            fcntl.flock(fd,fcntl.LOCK_SH if readonly else fcntl.LOCK_EX)
            a=os.fstat(fd);b=self.path.stat(follow_symlinks=False)
            need(stat.S_ISREG(a.st_mode) and a.st_nlink==1 and (a.st_dev,a.st_ino)==(b.st_dev,b.st_ino),"HOLD:journal_identity")
            return fd
        except BaseException:os.close(fd);raise
    def create(self,anchor):
        fd=self._open(create=True)
        try:
            s=self.sample();initial(self.p,self.j,anchor,s)
            e=event(0,"0"*64,dict(kind="genesis",anchor=anchor,sample=s,policy_sha256=POLICY))
            write_all(fd,raw(e));dfd=os.open(self.path.parent,os.O_DIRECTORY|os.O_RDONLY)
            try:os.fsync(dfd)
            finally:os.close(dfd)
            return e["sha256"]
        finally:os.close(fd)
    def recover(self,expected):
        fd=self._open(readonly=True)
        try:return replay(self.p,self.j,load_bytes(fd),expected)
        finally:os.close(fd)
    def apply(self,expected,op):
        fd=self._open()
        try:
            old=replay(self.p,self.j,load_bytes(fd),expected)
            s=self.sample() # Actual current observation after CAS under lock.
            state,result=advance(self.p,self.j,old["state"],op,s,old["next_seq"])
            e=event(old["next_seq"],expected,dict(op=op,sample=s,result=result))
            write_all(fd,raw(e))
            return e["sha256"],result
        finally:os.close(fd)
