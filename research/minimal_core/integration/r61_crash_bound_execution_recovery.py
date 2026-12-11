"""R61 R1: read-only recovery classification for a fixed R60 evidence lineage.

A surviving trusted supervisor binds the private directory, historical reference,
and monotone observed record floor. No redispatch, repair, authority transfer,
or inference of current execution qualification. This is the process-crash
substrate, not a cross-power-loss or production execution guarantee.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,re,stat
from pathlib import Path
SCHEMA="r61-crash-bound-recovery-anchor-v1"
MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
R6_EVIDENCE="2192eadbd74381f99d5b74d6e2cc3d615c47d3c1"
R6_RECEIPT="e6f704345d169a9d96e9dd915d03c816c83314059459352f2aac6cddf952a646"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
POLICY_SHA="acc9e035553a5b4e9774820a383ed51425f5178a11b8ab343fd7131f5812590d"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
ZERO="0"*64
MAX=8_500_000
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_native_execution_eligibility="HOLD",retry_permitted=False,
    fresh_native_qualification_constructed=False,redispatch_performed=False,
    cross_supervisor_rollback_protection_certified=False,power_loss_durability_certified=False,
    global_exactly_once_proved=False)
class Hold(ValueError): pass
def need(ok,why):
    if not ok:raise Hold(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def hexpin(v):return type(v) is str and re.fullmatch("[0-9a-f]{64}",v) is not None
def process_start(pid):
    return int((Path("/proc")/str(pid)/"stat").read_text().rsplit(")",1)[1].split()[19])
def canonical(b):
    v=json.loads(b)
    need(raw(v)==b,"NONCANONICAL_BYTES")
    return v
def private_dir(path):
    fd=os.open(path,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW|os.O_CLOEXEC)
    try:
        s=os.fstat(fd)
        need(os.geteuid()==0 and s.st_uid==0 and stat.S_IMODE(s.st_mode)==0o700,"PRIVATE_DIRECTORY_IDENTITY")
        return fd,{"device":s.st_dev,"inode":s.st_ino}
    except BaseException:
        os.close(fd);raise
def read_member(fd,name,optional=False):
    need(name in ("anchor.json","reference.json","checkpoint.jsonl","r60-execution.jsonl"),"FIXED_MEMBER_DOMAIN")
    try:p=os.open(name,os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK|os.O_CLOEXEC,dir_fd=fd)
    except FileNotFoundError:
        if optional:return None
        raise Hold("MISSING_"+name)
    try:
        a=os.fstat(p)
        need(stat.S_ISREG(a.st_mode) and a.st_uid==0 and stat.S_IMODE(a.st_mode)==0o600 and a.st_nlink==1 and 0<=a.st_size<=MAX,"MEMBER_IDENTITY:"+name)
        data=bytearray()
        while True:
            b=os.read(p,65536)
            if not b:break
            data.extend(b);need(len(data)<=MAX,"MEMBER_SIZE:"+name)
        z=os.fstat(p);named=os.stat(name,dir_fd=fd,follow_symlinks=False)
        need((a.st_dev,a.st_ino,a.st_size,a.st_mtime_ns)==(z.st_dev,z.st_ino,z.st_size,z.st_mtime_ns) and (z.st_dev,z.st_ino)==(named.st_dev,named.st_ino) and len(data)==a.st_size,"MEMBER_CHANGED:"+name)
        return bytes(data)
    finally:os.close(p)
def event(e,seq,prev,kind):
    need(type(e) is dict and set(e)=={"schema","seq","prev","kind","payload","sha256"} and e["schema"]=="r60-execution-journal-v1" and type(e["seq"]) is int and e["seq"]==seq and e["prev"]==prev and e["kind"]==kind and type(e["payload"]) is dict and e["sha256"]==pin({k:v for k,v in e.items() if k!="sha256"}),"JOURNAL_CHAIN")
def reference(b,cp):
    v=canonical(b)
    need(set(v)=={"schema","source_evidence","source_receipt_sha256","mode","intent","completion","request","checkpoint_sha256"} and v["schema"]=="r61-fixed-R6-historical-reference-v1" and v["source_evidence"]==R6_EVIDENCE and v["source_receipt_sha256"]==R6_RECEIPT and v["mode"] in ("normal","optimized"),"REFERENCE_SCOPE")
    i,c=v["intent"],v["completion"]
    event(i,0,ZERO,"INTENT_CONSUMED");event(c,1,i["sha256"],"COMPLETED")
    a,z=i["payload"],c["payload"];s=a["subject"]
    need(v["checkpoint_sha256"]==h(cp) and len(cp)==10834 and len(cp.splitlines())==9 and cp.endswith(b"\n"),"REFERENCE_CHECKPOINT")
    need(s["policy_blob"]==POLICY_BLOB and s["policy_sha256"]==POLICY_SHA and s["mode"]==v["mode"] and s["scope"]["boot_id"]!=boot(),"HISTORICAL_SUBJECT")
    need(a["operation"]==z["operation"]==OP and a["request_sha256"]==z["request_sha256"]==pin(v["request"]) and a["subject"]==z["subject"] and a["object"]==z["object"] and a["checkpoint_tip"]==z["checkpoint_tip"]==v["request"]["expected"] and a["store_id"]==v["request"]["store_id"] and z["intent_sha256"]==i["sha256"],"REFERENCE_BINDING")
    need(z["result"]=={"bytes":len(cp),"sha256":h(cp)} and all(z[k] is True for k in ("actual_read_operation_executed","scoped_research_operation_completed","checkpoint_unchanged")) and all(z[k] is False for k in ("authority","execution_permission","production_activation","raw_bytes_returned")),"REFERENCE_COMPLETION")
    need(0<=z["operation_cpu_usec"]<=100000 and 0<=z["operation_elapsed_ns"]<=100000000,"REFERENCE_BUDGET")
    return v
def projection(status,reason,anchor_pin,floor,journal=None,completion=None):
    return dict(schema="r61-recovery-observation-v1",status=status,reason=reason,
        anchor_sha256=anchor_pin,observed_floor_records=floor,
        observed_journal_bytes=None if journal is None else len(journal),
        observed_journal_sha256=None if journal is None else h(journal),
        historical_completion=completion,completion_of_interrupted_invocation_certified=False,
        process_crash_scope_only=True,**FLAGS)
def recover(path,anchor_pin,floor):
    """The anchor digest and floor come from a surviving trusted supervisor.
    No caller-supplied anchor may grant authority. Missing or divergent evidence
    stays blocked; even an exact completion is historical evidence only."""
    fd=None;journal=None
    try:
        need(hexpin(anchor_pin) and type(floor) is int and 0<=floor<=2,"TRUSTED_FLOOR_DOMAIN")
        fd,identity=private_dir(path)
        ab=read_member(fd,"anchor.json")
        need(h(ab)==anchor_pin,"ANCHOR_PIN")
        a=canonical(ab)
        need(set(a)=={"schema","main","source_evidence","epoch","boot_id","supervisor_pid","supervisor_start_ticks","directory","reference_sha256","checkpoint_sha256"} and a["schema"]==SCHEMA and a["main"]==MAIN and a["source_evidence"]==R6_EVIDENCE and hexpin(a["epoch"]) and a["boot_id"]==boot() and a["directory"]==identity,"ANCHOR_SCOPE")
        need(type(a["supervisor_pid"]) is int and a["supervisor_pid"]==os.getppid() and process_start(a["supervisor_pid"])==a["supervisor_start_ticks"],"SURVIVING_SUPERVISOR")
        rb=read_member(fd,"reference.json");cp=read_member(fd,"checkpoint.jsonl")
        need(h(rb)==a["reference_sha256"] and h(cp)==a["checkpoint_sha256"],"ANCHOR_INPUT_BYTES")
        v=reference(rb,cp)
        ib=raw(v["intent"]);cb=raw(v["completion"])
        journal=read_member(fd,"r60-execution.jsonl",optional=True)
        if floor>=1:need(journal is not None and journal.startswith(ib),"CONSUMED_FLOOR_ROLLBACK")
        if floor==2:need(journal is not None and journal.startswith(ib+cb),"COMPLETION_FLOOR_ROLLBACK")
        if journal is None:
            return projection("NO_DURABLE_INTENT_OBSERVED","MISSING_JOURNAL_NOT_RETRY_PERMISSION",anchor_pin,floor)
        if journal==ib:
            return projection("HOLD_CONSUMED_INDETERMINATE","INTENT_WITHOUT_COMPLETION",anchor_pin,floor,journal)
        if journal==ib+cb:
            return projection("HISTORICAL_COMPLETION_RETAINED","EXACT_CERTIFIED_HISTORICAL_BYTES_ONLY",anchor_pin,floor,journal,
                {"receipt_sha256":v["completion"]["sha256"],"result":v["completion"]["payload"]["result"],"source_mode":v["mode"]})
        if journal.startswith(ib):
            tail=journal[len(ib):]
            if tail and len(tail)<len(cb) and cb.startswith(tail):
                return projection("HOLD_TORN_COMPLETION","PARTIAL_COMPLETION_BYTES",anchor_pin,floor,journal)
            try:
                e=canonical(tail);event(e,1,v["intent"]["sha256"],"OBSTRUCTION_AFTER_CONSUMED_INTENT")
                p=e["payload"]
                need(set(p)=={"intent_sha256","reason","retry_permitted","operation_completion_unconfirmed"} and p["intent_sha256"]==v["intent"]["sha256"] and type(p["reason"]) is str and p["retry_permitted"] is False and p["operation_completion_unconfirmed"] is True,"OBSTRUCTION_BINDING")
            except (ValueError,TypeError,KeyError,UnicodeError):
                return projection("HOLD_DIVERGENT_JOURNAL","UNRECOGNIZED_SUFFIX",anchor_pin,floor,journal)
            return projection("HOLD_EXPLICIT_OBSTRUCTION","CONSUMED_OBSTRUCTION",anchor_pin,floor,journal)
        if len(journal)<len(ib) and ib.startswith(journal):
            return projection("HOLD_TORN_INTENT","PARTIAL_OR_EMPTY_JOURNAL",anchor_pin,floor,journal)
        return projection("HOLD_DIVERGENT_JOURNAL","UNRECOGNIZED_INTENT",anchor_pin,floor,journal)
    except Hold as exc:
        return projection("HOLD_EVIDENCE_BOUNDARY",str(exc),anchor_pin,floor,journal)
    except (OSError,ValueError,TypeError,KeyError,UnicodeError) as exc:
        return projection("HOLD_EVIDENCE_BOUNDARY",type(exc).__name__,anchor_pin,floor,journal)
    finally:
        if fd is not None:os.close(fd)
