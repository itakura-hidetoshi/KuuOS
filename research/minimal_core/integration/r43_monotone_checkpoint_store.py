"""R43: privilege-separated local checkpoint log for R42.
No production authority, independent host, or protection against root rollback.
A trusted administrator provisions the store and its identity. A checkpoint
records exact historical bytes and does not certify their physical provenance.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import fcntl,hashlib,json,os,re,stat
from pathlib import Path
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
    universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,native_reservation=False,
    requires_fresh_qualification_at_use=True,external_witness_authority_certified=False,
    historical_resolution_not_current_qualification=True,independent_failure_domains=False,
    host_wide_rollback_protection=False)
MAX=2_000_000
class Hold(ValueError):pass
def need(ok,msg):
    if not ok:raise Hold(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def hexpin(x):return type(x) is str and re.fullmatch("[0-9a-f]{64}",x) is not None
def desc(b):
    return dict(bytes=len(b),sha256=h(b))
def envelope(seq,prev,payload):
    e=dict(schema="r43-checkpoint-v1",seq=seq,prev=prev,payload=payload)
    return dict(**e,sha256=pin(e))
def state(b,store_id):
    need(hexpin(store_id),"HOLD:store_id")
    need(b and len(b)<=MAX and b.endswith(b"\n"),"HOLD:checkpoint_torn")
    prev="0"*64;last=None
    for seq,line in enumerate(b.splitlines(keepends=True)):
        try:e=json.loads(line)
        except (ValueError,UnicodeError) as ex:raise Hold("HOLD:checkpoint_parse") from ex
        need(type(e) is dict and raw(e)==line and type(e.get("seq")) is int and e==envelope(seq,prev,e.get("payload")),"HOLD:checkpoint_chain")
        v=e["payload"]
        need(set(v)=={"store_id","root","witness_tip","journal","witness","commits","aborts"} and v["store_id"]==store_id and hexpin(v["root"]) and hexpin(v["witness_tip"]),"HOLD:checkpoint_domain")
        for k in ("journal","witness"):
            d=v[k];need(set(d)=={"bytes","sha256"} and type(d["bytes"]) is int and 0<d["bytes"]<=MAX and hexpin(d["sha256"]),"HOLD:descriptor")
        need(all(type(v[k]) is int and v[k]>=0 for k in ("commits","aborts")),"HOLD:counts")
        if last is None:
            need(v["root"]==v["witness_tip"] and v["commits"]==v["aborts"]==0,"HOLD:checkpoint_genesis")
        else:
            need(v["root"]==last["root"] and v["witness"]["bytes"]>last["witness"]["bytes"] and v["journal"]["bytes"]>=last["journal"]["bytes"] and v["commits"]>=last["commits"] and v["aborts"]>=last["aborts"],"HOLD:checkpoint_regression")
        last=v;prev=e["sha256"]
    return dict(tip=prev,next_seq=seq+1,latest=last)
def snapshot(r,p,j,w,store_id,b,z,old=None):
    need(type(b) is type(z) is bytes and 0<len(b)<=MAX and 0<len(z)<=MAX,"HOLD:snapshot_size")
    if old is None:
        try:root=json.loads(z.splitlines()[0])["sha256"]
        except (ValueError,KeyError,IndexError,TypeError) as ex:raise Hold("HOLD:snapshot_genesis") from ex
        cp=root
    else:
        root=old["root"];cp=old["witness_tip"]
        for data,kind in ((b,"journal"),(z,"witness")):
            d=old[kind]
            need(len(data)>=d["bytes"] and h(data[:d["bytes"]])==d["sha256"],"HOLD:checkpoint_prefix:"+kind)
    x=w.witness_state(r,p,j,z,b,cp)
    need(x["status"]=="MATCHED" and x["pending"] is None,"HOLD:checkpoint_unresolved")
    if old is None:
        need(x["witness_tip"]==root and x["next_seq"]==1 and x["committed"]["events"]==1,"HOLD:initial_snapshot_not_genesis")
    return dict(store_id=store_id,root=root,witness_tip=x["witness_tip"],journal=desc(b),witness=desc(z),commits=x["commits"],aborts=x["aborts"])
class Store:
    """Root-owned private directory and append-only journal, cooperative writers.
    Only fixed research inputs are accepted by the separate-process harness.
    """
    def __init__(self,path,store_id,r,p,j,w):
        self.path=Path(path);self.id=store_id;self.r=r;self.p=p;self.j=j;self.w=w
    def _open(self,new=False,readonly=False):
        need(os.geteuid()==0,"HOLD:checkpoint_writer_uid")
        d=self.path.parent.stat(follow_symlinks=False)
        need(stat.S_ISDIR(d.st_mode) and d.st_uid==0 and stat.S_IMODE(d.st_mode)==0o700,"HOLD:private_directory")
        fl=(os.O_RDONLY if readonly else os.O_RDWR|os.O_APPEND)|os.O_NOFOLLOW|os.O_CLOEXEC
        if new:fl|=os.O_CREAT|os.O_EXCL
        fd=os.open(self.path,fl,0o600)
        try:
            fcntl.flock(fd,fcntl.LOCK_SH if readonly else fcntl.LOCK_EX)
            a=os.fstat(fd);b=self.path.stat(follow_symlinks=False)
            need(stat.S_ISREG(a.st_mode) and a.st_uid==0 and stat.S_IMODE(a.st_mode)==0o600 and a.st_nlink==1 and (a.st_dev,a.st_ino)==(b.st_dev,b.st_ino),"HOLD:checkpoint_file_identity")
            return fd
        except BaseException:os.close(fd);raise
    def _read(self,fd):
        need(os.fstat(fd).st_size<=MAX,"HOLD:checkpoint_size")
        return self.r.load_bytes(fd)
    def _append(self,fd,e):
        data=raw(e);need(os.fstat(fd).st_size+len(data)<=MAX,"HOLD:checkpoint_size")
        self.r.write_all(fd,data)
    def init(self,b,z):
        v=snapshot(self.r,self.p,self.j,self.w,self.id,b,z)
        fd=self._open(new=True)
        try:
            self._append(fd,envelope(0,"0"*64,v))
            df=os.open(self.path.parent,os.O_RDONLY|os.O_DIRECTORY)
            try:os.fsync(df)
            finally:os.close(df)
            return state(self._read(fd),self.id)
        finally:os.close(fd)
    def read(self):
        fd=self._open(readonly=True)
        try:return state(self._read(fd),self.id)
        finally:os.close(fd)
    def advance(self,expected,b,z,cut=lambda stage:None):
        fd=self._open()
        try:
            old=state(self._read(fd),self.id)
            need(old["tip"]==expected,"HOLD:checkpoint_cas")
            v=snapshot(self.r,self.p,self.j,self.w,self.id,b,z,old["latest"])
            if v==old["latest"]:return old
            need(v["witness"]["bytes"]>old["latest"]["witness"]["bytes"],"HOLD:checkpoint_not_advanced")
            e=envelope(old["next_seq"],old["tip"],v)
            cut("before_append");self._append(fd,e);cut("after_fsync")
            return state(self._read(fd),self.id)
        finally:os.close(fd)
    def verify(self,b,z):
        fd=self._open(readonly=True)
        try:
            old=state(self._read(fd),self.id);v=snapshot(self.r,self.p,self.j,self.w,self.id,b,z,old["latest"])
            need(v==old["latest"],"HOLD:snapshot_not_checkpointed")
            return dict(checkpoint_tip=old["tip"],witness_tip=v["witness_tip"],status="CHECKPOINT_MATCHED_HISTORICAL",**FLAGS)
        finally:os.close(fd)
