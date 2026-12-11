"""Central Core Native R48: durable single diagnostic-window state per reservation.
Historical replay is not live qualification. Cooperating local writers and an
externally retained pair of trusted tips are required; no effect authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,fcntl,hashlib,json,os,re,stat
from pathlib import Path
MAX=2_000_000
class Hold(ValueError):pass
def need(ok,msg):
    if not ok:raise Hold(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return hashlib.sha256(raw(x)).hexdigest()
def hexpin(x):return type(x) is str and re.fullmatch("[0-9a-f]{64}",x) is not None
def flags(g):
    return dict(**g.FLAGS,fixture_only=True,durable_state_is_not_authority=True,
        independently_anchored_tip_pair_required=True,global_rollback_protection=False)
def event(seq,prev,payload):
    e=dict(schema="r48-diagnostic-qualification-journal-v1",seq=seq,prev=prev,payload=payload)
    return dict(**e,sha256=pin(e))
def source(r,p,j,b,expected):
    need(type(b) is bytes and 0<len(b)<=MAX and hexpin(expected),"HOLD:r48_reservation_input")
    r.replay(p,j,b,expected)
    lines=b.splitlines(keepends=True);index={}
    for i,line in enumerate(lines):
        e=json.loads(line)
        index[e["sha256"]]=(i,e)
    def at(t):
        need(t in index,"HOLD:r48_unknown_reservation_tip")
        i,_=index[t]
        return r.replay(p,j,b"".join(lines[:i+1]),t)
    return dict(index=index,at=at,root=json.loads(lines[0])["sha256"],tip=expected)
def empty(src):
    return dict(root=src["root"],last_r41_seq=0,last_sample=None,entries={})
def plan(r,g,src,st,op,tip):
    need(type(op) is dict and hexpin(op.get("id")),"HOLD:r48_operation")
    k=op.get("kind");i=op["id"]
    need(k in ("issue","assess","revoke") and set(op)==({"kind","id","window_ns"} if k=="issue" else {"kind","id"}),"HOLD:r48_operation_domain")
    rec=src["at"](tip)
    need(src["index"][tip][0]>=st["last_r41_seq"],"HOLD:r48_reservation_regression")
    active=rec["state"]["active"];old=st["entries"].get(i)
    if k=="issue":
        need(old is None,"HOLD:r48_already_registered")
        need(active is not None and active["id"]==i and rec["state"]["blocked"] is False,"HOLD:r48_no_open_reservation")
        hits=[e for n,e in src["index"].values() if n>0 and e["payload"]["op"]["kind"]=="reserve" and e["payload"]["result"]["id"]==i]
        need(len(hits)==1,"HOLD:r48_reserve_origin")
        origin=src["at"](hits[0]["sha256"])
        need(origin["state"]["active"]==active,"HOLD:r48_reserve_identity")
        return rec,g.window(r,origin,op["window_ns"]),None
    need(old is not None,"HOLD:r48_not_registered")
    need(old["status"]=="OPEN_DIAGNOSTIC","HOLD:r48_terminal")
    if k=="revoke":return rec,old["window"],"EXPLICIT_REVOCATION"
    if active is None or active["id"]!=i:return rec,old["window"],"RESERVATION_CLOSED"
    if rec["state"]["blocked"]:return rec,old["window"],"RESERVATION_OBSTRUCTION"
    return rec,old["window"],None
TERMINALS={"HOLD:r47_window_expired":"EXPIRED","HOLD:r47_reservation_exhausted":"EXHAUSTED",
           "HOLD:r47_resource_headroom":"RESOURCE_HEADROOM_LOST"}
def transition(r,p,j,g,src,st,op,tip,sample):
    rec,win,terminal=plan(r,g,src,st,op,tip);new=copy.deepcopy(st);result=None
    if terminal is None:
        need(type(sample) is dict,"HOLD:r48_fresh_sample_required")
        last=st["last_sample"]
        if last is not None:
            need(r.domain(last)==r.domain(sample) and last["boot_after_ns"]<=sample["boot_before_ns"] and
                 all(last["cpu"][k]<=sample["cpu"][k] for k in last["cpu"]),"HOLD:r48_sample_regression")
        try:result=g.evaluate(r,p,j,rec,win,sample)
        except g.Hold as e:
            if str(e) not in TERMINALS:raise
            terminal=TERMINALS[str(e)]
        new["last_sample"]=sample
    else:need(sample is None,"HOLD:r48_unexpected_sample")
    status="OPEN_DIAGNOSTIC" if terminal is None else "TERMINAL"
    record=dict(window=win,status=status,reason=terminal)
    new["entries"][op["id"]]=record;new["last_r41_seq"]=src["index"][tip][0]
    report=dict(status="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" if terminal is None else "TERMINAL_RESEARCH_RECORD",
        reservation_id=op["id"],window_sha256=win["sha256"],persistent_status=status,reason=terminal,
        reservation_tip=tip,condition_result=result,qualification="HOLD",**flags(g))
    return new,report
def replay(r,p,j,g,src,b,expected):
    need(hexpin(expected),"HOLD:r48_trusted_tip_required")
    need(type(b) is bytes and 0<len(b)<=MAX and b.endswith(b"\n"),"HOLD:r48_torn_or_size")
    prev="0"*64;st=None
    for n,line in enumerate(b.splitlines(keepends=True)):
        try:e=json.loads(line)
        except (ValueError,UnicodeError) as ex:raise Hold("HOLD:r48_parse") from ex
        need(type(e) is dict and type(e.get("seq")) is int and raw(e)==line and raw(e)==raw(event(n,prev,e.get("payload"))),"HOLD:r48_chain")
        v=e["payload"]
        if n==0:
            need(v==dict(kind="genesis",reservation_root=src["root"]),"HOLD:r48_genesis")
            st=empty(src)
        else:
            need(type(v) is dict and set(v)=={"op","reservation_tip","sample","result"},"HOLD:r48_record_domain")
            st,result=transition(r,p,j,g,src,st,v["op"],v["reservation_tip"],v["sample"])
            need(raw(result)==raw(v["result"]),"HOLD:r48_replay_result")
        prev=e["sha256"]
    need(prev==expected,"HOLD:r48_tip_mismatch")
    return dict(tip=prev,next_seq=n+1,state=st,observed_reservation_tip=src["tip"],
        status="HISTORICAL_STATE_ONLY",qualification="HOLD",**flags(g))
class Journal:
    """R41 shared lock, then R48 lock. The trusted harness supplies fresh sample.
    No renewal, no callback that dispatches effects, no recovery by latest-tip guessing.
    """
    def __init__(self,path,r,reservation,g):
        self.path=Path(path);self.r=r;self.res=reservation;self.g=g
    def _open(self,new=False,readonly=False):
        f=(os.O_RDONLY if readonly else os.O_RDWR|os.O_APPEND)|os.O_NOFOLLOW|os.O_CLOEXEC
        if new:f|=os.O_CREAT|os.O_EXCL
        fd=os.open(self.path,f,0o600)
        try:
            fcntl.flock(fd,fcntl.LOCK_SH if readonly else fcntl.LOCK_EX)
            a=os.fstat(fd);b=self.path.stat(follow_symlinks=False)
            need(stat.S_ISREG(a.st_mode) and a.st_nlink==1 and a.st_uid==os.geteuid() and
                 stat.S_IMODE(a.st_mode)==0o600 and (a.st_dev,a.st_ino)==(b.st_dev,b.st_ino),"HOLD:r48_file_identity")
            return fd
        except BaseException:os.close(fd);raise
    def _read(self,fd):
        need(os.fstat(fd).st_size<=MAX,"HOLD:r48_size")
        return self.r.load_bytes(fd)
    def _write(self,fd,e):
        b=raw(e);need(os.fstat(fd).st_size+len(b)<=MAX,"HOLD:r48_size")
        self.r.write_all(fd,b)
    def _source(self,fd,tip):
        return source(self.r,self.res.p,self.res.j,self._read(fd),tip)
    def create(self,reservation_tip):
        a=self.res._open(readonly=True)
        try:
            src=self._source(a,reservation_tip)
            need(src["tip"]==src["root"],"HOLD:r48_create_requires_genesis")
            fd=self._open(new=True)
            try:
                e=event(0,"0"*64,dict(kind="genesis",reservation_root=src["root"]))
                self._write(fd,e)
                d=os.open(self.path.parent,os.O_DIRECTORY|os.O_RDONLY)
                try:os.fsync(d)
                finally:os.close(d)
                return e["sha256"]
            finally:os.close(fd)
        finally:os.close(a)
    def recover(self,reservation_tip,expected):
        a=self.res._open(readonly=True)
        try:
            src=self._source(a,reservation_tip);fd=self._open(readonly=True)
            try:return replay(self.r,self.res.p,self.res.j,self.g,src,self._read(fd),expected)
            finally:os.close(fd)
        finally:os.close(a)
    def apply(self,reservation_tip,expected,op):
        a=self.res._open(readonly=True)
        try:
            src=self._source(a,reservation_tip);fd=self._open()
            try:
                b=self._read(fd);v=replay(self.r,self.res.p,self.res.j,self.g,src,b,expected)
                _,_,terminal=plan(self.r,self.g,src,v["state"],op,reservation_tip)
                sample=self.res.sample() if terminal is None else None
                _,report=transition(self.r,self.res.p,self.res.j,self.g,src,v["state"],op,reservation_tip,sample)
                e=event(v["next_seq"],expected,dict(op=op,reservation_tip=reservation_tip,sample=sample,result=report))
                self._write(fd,e)
                return e["sha256"],report
            finally:os.close(fd)
        finally:os.close(a)
