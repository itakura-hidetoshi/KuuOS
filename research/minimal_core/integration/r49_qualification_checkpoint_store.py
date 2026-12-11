"""R49: privilege-separated monotone checkpoint for the R48 journal pair.
A protected checkpoint detects local rollback, not administrator/provider rollback.
Historical snapshots do not create execution authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,re
MAX=2_000_000
class Hold(ValueError):pass
def need(ok,msg):
    if not ok:raise Hold(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(x):return hashlib.sha256(x).hexdigest()
def pin(x):return h(raw(x))
def hexpin(x):return type(x) is str and re.fullmatch("[0-9a-f]{64}",x) is not None
def desc(b):return dict(bytes=len(b),sha256=h(b))
def flags(g,q):
    return dict(**q.flags(g),privilege_separated_local_checkpoint=True,
        external_checkpoint_tip_required=True,independent_failure_domains=False,
        host_wide_rollback_protection=False,checkpoint_is_not_live_qualification=True)
def event(n,prev,payload):
    e=dict(schema="r49-qualification-pair-checkpoint-v1",seq=n,prev=prev,payload=payload)
    return dict(**e,sha256=pin(e))
def snapshot(r,p,j,g,q,ident,b,z):
    need(hexpin(ident) and type(b) is type(z) is bytes and 0<len(b)<=MAX and 0<len(z)<=MAX,"HOLD:r49_snapshot_domain")
    try:
        rs=[json.loads(x) for x in b.splitlines()];qs=[json.loads(x) for x in z.splitlines()]
        rt=rs[-1]["sha256"];qt=qs[-1]["sha256"];root=rs[0]["sha256"];qr=qs[0]["sha256"]
    except (ValueError,IndexError,KeyError,TypeError) as e:raise Hold("HOLD:r49_snapshot_parse") from e
    src=q.source(r,p,j,b,rt);st=q.replay(r,p,j,g,src,z,qt)
    need(st["qualification"]=="HOLD" and st["authority"] is False and st["execution_permission"] is False,"HOLD:r49_non_authority")
    entries={i:dict(window_sha256=x["window"]["sha256"],status=x["status"],reason=x["reason"]) for i,x in st["state"]["entries"].items()}
    return dict(store_id=ident,reservation_root=root,qualification_root=qr,reservation_tip=rt,qualification_tip=qt,
        reservation=desc(b),qualification=desc(z),reservation_records=len(rs),qualification_records=len(qs),entries=entries)
def state(data,ident):
    need(hexpin(ident) and type(data) is bytes and 0<len(data)<=MAX and data.endswith(b"\n"),"HOLD:r49_checkpoint_torn_or_domain")
    prev="0"*64;history=[]
    for n,line in enumerate(data.splitlines(keepends=True)):
        try:e=json.loads(line)
        except (ValueError,UnicodeError) as ex:raise Hold("HOLD:r49_checkpoint_parse") from ex
        need(type(e) is dict and type(e.get("seq")) is int and raw(e)==line==raw(event(n,prev,e.get("payload"))),"HOLD:r49_checkpoint_chain")
        v=e["payload"]
        need(type(v) is dict and set(v)=={"store_id","reservation_root","qualification_root","reservation_tip","qualification_tip","reservation","qualification","reservation_records","qualification_records","entries"} and v["store_id"]==ident,"HOLD:r49_checkpoint_payload")
        need(all(hexpin(v[k]) for k in ("reservation_root","qualification_root","reservation_tip","qualification_tip")),"HOLD:r49_tip_domain")
        for k in ("reservation","qualification"):
            x=v[k];need(type(x) is dict and set(x)=={"bytes","sha256"} and type(x["bytes"]) is int and 0<x["bytes"]<=MAX and hexpin(x["sha256"]) and type(v[k+"_records"]) is int and v[k+"_records"]>0,"HOLD:r49_descriptor")
        need(type(v["entries"]) is dict,"HOLD:r49_entries")
        for i,x in v["entries"].items():
            need(hexpin(i) and type(x) is dict and set(x)=={"window_sha256","status","reason"} and hexpin(x["window_sha256"]) and
                ((x["status"]=="OPEN_DIAGNOSTIC" and x["reason"] is None) or (x["status"]=="TERMINAL" and x["reason"] in ("EXPLICIT_REVOCATION","RESERVATION_CLOSED","RESERVATION_OBSTRUCTION","EXPIRED","EXHAUSTED","RESOURCE_HEADROOM_LOST"))),"HOLD:r49_entry")
        if not history:
            need(v["reservation_records"]==v["qualification_records"]==1 and v["reservation_root"]==v["reservation_tip"] and v["qualification_root"]==v["qualification_tip"] and not v["entries"],"HOLD:r49_genesis")
        else:
            old=history[-1]["payload"]
            need(v["reservation_root"]==old["reservation_root"] and v["qualification_root"]==old["qualification_root"],"HOLD:r49_lineage")
            for k in ("reservation","qualification"):
                need(v[k]["bytes"]>=old[k]["bytes"] and v[k+"_records"]>=old[k+"_records"],"HOLD:r49_monotonic")
                if v[k]["bytes"]==old[k]["bytes"]:need(v[k]==old[k] and v[k+"_tip"]==old[k+"_tip"] and v[k+"_records"]==old[k+"_records"],"HOLD:r49_equal_length")
                else:need(v[k+"_records"]>old[k+"_records"],"HOLD:r49_record_growth")
            need(v["reservation"]["bytes"]>old["reservation"]["bytes"] or v["qualification"]["bytes"]>old["qualification"]["bytes"],"HOLD:r49_no_growth")
            for i,x in old["entries"].items():
                need(i in v["entries"] and v["entries"][i]["window_sha256"]==x["window_sha256"],"HOLD:r49_entry_regression")
                if x["status"]=="TERMINAL":need(v["entries"][i]==x,"HOLD:r49_terminal_regression")
        history.append(e);prev=e["sha256"]
    return dict(tip=prev,next_seq=len(history),latest=history[-1]["payload"],history=history)
def prefix(v,b,z):
    for k,data in (("reservation",b),("qualification",z)):
        d=v[k];need(len(data)>=d["bytes"] and desc(data[:d["bytes"]])==d,"HOLD:r49_prefix:"+k)
def audit(r,p,j,g,q,ident,checkpoint,b,z,expected,exact=True):
    st=state(checkpoint,ident)
    need(hexpin(expected) and st["tip"]==expected,"HOLD:r49_checkpoint_tip")
    for e in st["history"]:
        v=e["payload"];prefix(v,b,z)
        snap=snapshot(r,p,j,g,q,ident,b[:v["reservation"]["bytes"]],z[:v["qualification"]["bytes"]])
        need(raw(snap)==raw(v),"HOLD:r49_checkpoint_reconstruction")
    current=snapshot(r,p,j,g,q,ident,b,z)
    if exact:need(raw(current)==raw(st["latest"]),"HOLD:r49_uncheckpointed_suffix")
    return st,current
def store(c,r,p,j,g,q,path,ident):
    # Reuse the fixed R43 UID, private-directory, inode, lock and fsync
    # boundary; adapt only the snapshot semantics, not the old schema.
    class PairStore(c.Store):
        def __init__(self):super().__init__(path,ident,r,p,j,None)
        def init(self,b,z):
            v=snapshot(r,p,j,g,q,ident,b,z);e=event(0,"0"*64,v)
            state(raw(e),ident)
            fd=self._open(new=True)
            try:
                self._append(fd,e)
                d=os.open(self.path.parent,os.O_DIRECTORY|os.O_RDONLY)
                try:os.fsync(d)
                finally:os.close(d)
                return state(self._read(fd),ident)
            finally:os.close(fd)
        def read(self):
            fd=self._open(readonly=True)
            try:return state(self._read(fd),ident)
            finally:os.close(fd)
        def advance(self,expected,b,z,cut=lambda stage:None):
            fd=self._open()
            try:
                data=self._read(fd)
                old,v=audit(r,p,j,g,q,ident,data,b,z,expected,exact=False)
                if raw(v)==raw(old["latest"]):return old
                e=event(old["next_seq"],old["tip"],v)
                state(data+raw(e),ident)
                cut("before_append");self._append(fd,e);cut("after_fsync")
                return state(self._read(fd),ident)
            finally:os.close(fd)
        def verify(self,expected,b,z):
            fd=self._open(readonly=True)
            try:
                st,v=audit(r,p,j,g,q,ident,self._read(fd),b,z,expected)
                return dict(status="CHECKPOINTED_HISTORICAL_QUALIFICATION_PAIR",qualification="HOLD",checkpoint_tip=st["tip"],snapshot=v,**flags(g,q))
            finally:os.close(fd)
    return PairStore()
