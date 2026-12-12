"""R61 R1 Sandbox: real SIGKILL at the fixed R60 append/read boundaries.

All payloads are bound historical R6 evidence, not fresh Native authority.
The fixed read is executed only on a private verification copy. The R60
dispatch/service is not relaunched with historical credentials. A fresh process
classifies bytes without editing them; the original parent survives.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,select,signal,stat,subprocess,sys,tempfile,time,uuid,zipfile
from pathlib import Path,PurePosixPath
DIR="research/minimal_core/integration/"
PARENT="2192eadbd74381f99d5b74d6e2cc3d615c47d3c1"
PARENT_TREE="e12811f77feed645a6c2f038584e94a3b27c157d"
MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
P="research/minimal_core/evidence/integration/central-core-native-r60-formal-preparation-r6-48873268075-1/"
RECEIPT_BLOB="3b44bcc6a0c243868755896ba8301e4921be5ef1"
RECEIPT_SHA="e6f704345d169a9d96e9dd915d03c816c83314059459352f2aac6cddf952a646"
ZIP_SHA="90801cc16eb951046b5cc15962cb87841aca6d9154919d6b8b7b3b08468af8c2"
SOURCE_BLOB="b52baba9f8410145779ee03bc25785b993f44bb1"
INDEPENDENT_BLOB="d194fa8e3787772ab8d32247444b334c9d552d30"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
MODES=("normal","optimized")
CASES=(
 ("before_intent",0,"NO_DURABLE_INTENT_OBSERVED"),
 ("torn_intent",0,"HOLD_TORN_INTENT"),
 ("after_intent",1,"HOLD_CONSUMED_INDETERMINATE"),
 ("after_read",1,"HOLD_CONSUMED_INDETERMINATE"),
 ("torn_completion",1,"HOLD_TORN_COMPLETION"),
 ("after_completion",2,"HISTORICAL_COMPLETION_RETAINED"),
 ("after_obstruction",1,"HOLD_EXPLICIT_OBSTRUCTION"),
 ("clean_exit",2,"HISTORICAL_COMPLETION_RETAINED"),
)
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def mod(path,name):
    s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def put(path,data):
    with path.open("xb") as f:f.write(raw(data))
def durable(path,b):
    fd=os.open(path,os.O_WRONLY|os.O_CREAT|os.O_EXCL|os.O_NOFOLLOW|os.O_CLOEXEC,0o600)
    try:
        with os.fdopen(fd,"wb",closefd=False) as f:f.write(b);f.flush();os.fsync(f.fileno())
    finally:os.close(fd)
    d=os.open(path.parent,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(d)
    finally:os.close(d)
def core(repo):return mod(repo/DIR/"r61_crash_bound_execution_recovery.py","r61_recovery")
def sources(root):
    need(rev(root,"HEAD")==MAIN and rev(root,"HEAD^{tree}")==TREE and not git(root,"diff","--name-only","HEAD","--"),"canonical_identity")
    for n,s in (("r60_scoped_native_read_execution.py",SOURCE_BLOB),("r60_scoped_native_read_execution_independent.py",INDEPENDENT_BLOB),("r59_scoped_research_operation_policy.json",POLICY_BLOB)):
        p=root/DIR/n
        need(blob(p.read_bytes())==s and rev(root,"HEAD:"+DIR+n)==s,"canonical_source:"+n)
    return mod(root/DIR/"r60_scoped_native_read_execution.py","r60_canonical"),mod(root/DIR/"r60_scoped_native_read_execution_independent.py","r60i_canonical")
def audit_parent(repo,root,archive,out):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE,"R61_input_head")
    old,ind=sources(root)
    d=repo/P;rb=(d/"receipt.json").read_bytes();r=json.loads(rb)
    need(blob(rb)==RECEIPT_BLOB and h(rb)==RECEIPT_SHA and rb==git(repo,"show",PARENT+":"+P+"receipt.json"),"R6_receipt")
    need(r["status"]=="R60_FORMAL_PREPARATION_R6_CANDIDATE_LIVE_REEXECUTION_PASS" and r["run_id"]=="48873268075" and r["candidate_tree"]==TREE and r["candidate_live_reexecution_certified"] is True and r["formal_candidate_ready_for_governance_review"] is True and r["actual_read_operations"]==r["completed_receipts"]==r["worker_post_reobservations"]==2 and r["authority"] is False and r["execution_permission"] is False,"R6_scope")
    need(boot()!=r["fresh_boot"] and os.environ["RUNNER_NAME"]!=r["runner"] and h(archive.read_bytes())==ZIP_SHA,"R6_fresh_archive")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==419 and set(ns)==set(r["files"]) and z.testzip() is None,"R6_member_domain")
        for n in ns:
            p=PurePosixPath(n);need(not p.is_absolute() and ".." not in p.parts and p.as_posix()==n,"R6_member_path")
            b=z.read(n);need(h(b)==r["files"][n] and b==(d/n).read_bytes() and blob(b)==rev(repo,PARENT+":"+P+n),"R6_member:"+n)
    rows={}
    for mode in MODES:
        sd=d/("r57-service-"+mode);wd=d/("r53-"+mode)
        j=(sd/"r60-execution.jsonl").read_bytes();i,c=ind.chain(j)
        use=read(wd/"r60-execution-use.json");req=use["request"]
        cp=(sd/"checkpoint.jsonl").read_bytes()[:10834]
        need(len(cp.splitlines())==9 and cp.endswith(b"\n") and use["reply"]["execution"]==c and use["reply"]["intent"]==i,"R6_intent_completion")
        ind.validate_result(c["payload"],cp,req,i["payload"]["subject"],old.fixed_policy(root))
        stats=r["mode_stats"][mode];need(stats["execution_receipt_sha256"]==c["sha256"] and stats["execution_journal_sha256"]==h(j) and stats["result"]==c["payload"]["result"] and 0<stats["supervisor_cpu_usec"]<=5000000 and 0<stats["total_cpu_usec"]<=180000000,"R6_resource_result")
        v=dict(schema="r61-fixed-R6-historical-reference-v1",source_evidence=PARENT,source_receipt_sha256=RECEIPT_SHA,mode=mode,intent=i,completion=c,request=req,checkpoint_sha256=h(cp))
        core(repo).reference(raw(v),cp)
        rows[mode]={"reference_sha256":pin(v),"checkpoint_sha256":h(cp),"execution_journal_sha256":h(j)}
    put(out/"parent-audit.json",dict(status="R6_EXACT_HISTORICAL_INPUTS_PASS",archive_members=419,archive_sha256=ZIP_SHA,receipt_blob=RECEIPT_BLOB,exact_git_blob_and_sha256=True,canonical_main=MAIN,canonical_tree=TREE,source_blob=SOURCE_BLOB,prior_boot=r["fresh_boot"],modes=rows,authority=False,execution_permission=False))
def input_data(repo,root,mode,out):
    old,ind=sources(root);d=repo/P;sd=d/("r57-service-"+mode);wd=d/("r53-"+mode)
    i,c=ind.chain((sd/"r60-execution.jsonl").read_bytes());req=read(wd/"r60-execution-use.json")["request"];cp=(sd/"checkpoint.jsonl").read_bytes()[:10834]
    v=dict(schema="r61-fixed-R6-historical-reference-v1",source_evidence=PARENT,source_receipt_sha256=RECEIPT_SHA,mode=mode,intent=i,completion=c,request=req,checkpoint_sha256=h(cp))
    expected=read(out/"parent-audit.json")["modes"][mode]
    need(pin(v)==expected["reference_sha256"] and h(cp)==expected["checkpoint_sha256"],"fixed_parent_input")
    return old,v,cp
def fixture(repo,path,v,cp):
    c=core(repo);path.mkdir(mode=0o700)
    s=path.stat();a=dict(schema=c.SCHEMA,main=MAIN,source_evidence=PARENT,epoch=h(uuid.uuid4().bytes),boot_id=boot(),supervisor_pid=os.getpid(),supervisor_start_ticks=c.process_start(os.getpid()),directory=dict(device=s.st_dev,inode=s.st_ino),reference_sha256=pin(v),checkpoint_sha256=h(cp))
    durable(path/"reference.json",raw(v));durable(path/"checkpoint.jsonl",cp);durable(path/"anchor.json",raw(a))
    return pin(a)
def state(path):
    rows={}
    for p in sorted(path.iterdir()):
        s=p.lstat()
        rows[p.name]=dict(mode=stat.S_IMODE(s.st_mode),inode=s.st_ino,links=s.st_nlink,uid=s.st_uid,
            sha256=h(os.fsencode(os.readlink(p))) if p.is_symlink() else h(p.read_bytes()))
    return rows
def crash_writer(old,path,v,case,w):
    # Called only in the isolated root-owned verification child.
    journal=path/"r60-execution.jsonl";real_write=os.write
    def barrier(label,result=None):
        b=raw(dict(label=label,pid=os.getpid(),fixture_read_result=result))
        real_write(w,b)
        while True:signal.pause()
    def torn_write(fd,b):
        if os.readlink("/proc/self/fd/"+str(fd))==str(journal):
            n=max(1,len(b)//2);need(real_write(fd,b[:n])==n,"partial_write")
            os.fsync(fd);barrier(case)
        return real_write(fd,b)
    if case=="before_intent":barrier(case)
    if case=="torn_intent":
        old.os.write=torn_write
    i=old.append_event(journal,"INTENT_CONSUMED",v["intent"]["payload"])
    need(i==v["intent"],"exact_R60_intent")
    if case=="after_intent":barrier(case)
    if case=="after_obstruction":
        old.append_event(journal,"OBSTRUCTION_AFTER_CONSUMED_INTENT",dict(intent_sha256=i["sha256"],reason="R61_INJECTED_TEST_ONLY_OBSTRUCTION",retry_permitted=False,operation_completion_unconfirmed=True))
        barrier(case)
    fd=os.open(path/"checkpoint.jsonl",os.O_RDONLY|os.O_NOFOLLOW|os.O_CLOEXEC)
    try:
        before=old.descriptor(fd,path/"checkpoint.jsonl")
        result=old.read_digest(fd,old.MAX)
        need(old.descriptor(fd,path/"checkpoint.jsonl")==before and result==v["completion"]["payload"]["result"],"fixture_digest")
    finally:os.close(fd)
    if case=="after_read":barrier(case,result)
    if case=="torn_completion":old.os.write=torn_write
    z=old.append_event(journal,"COMPLETED",v["completion"]["payload"])
    need(z==v["completion"],"exact_R60_historical_completion_bytes")
    if case=="after_completion":barrier(case,result)
    need(case=="clean_exit","writer_case")
    real_write(w,raw(dict(label=case,pid=os.getpid(),fixture_read_result=result)))
def actual_crash(old,path,v,case,floor):
    r,w=os.pipe();pid=os.fork()
    if pid==0:
        os.close(r)
        try:crash_writer(old,path,v,case,w);os.close(w)
        except BaseException as e:print("R61 writer",repr(e),file=sys.stderr,flush=True);os._exit(91)
        os._exit(0)
    os.close(w);status=None
    try:
        need(select.select([r],[],[],12)[0],"writer_barrier_timeout")
        b=os.read(r,65536);msg=json.loads(b)
        need(msg["label"]==case and msg["pid"]==pid,"writer_barrier")
        jp=path/"r60-execution.jsonl"
        if floor:
            need(jp.is_file(),"floor_missing")
            observed=jp.read_bytes();prefix=raw(v["intent"])+(raw(v["completion"]) if floor==2 else b"")
            need(observed.startswith(prefix),"observed_floor_binding")
        if case!="clean_exit":os.kill(pid,signal.SIGKILL)
        _,s=os.waitpid(pid,0);status=os.waitstatus_to_exitcode(s)
        need(status==(0 if case=="clean_exit" else -signal.SIGKILL),"actual_writer_exit")
        return dict(writer_pid=pid,writer_exit=status,barrier=msg,observed_floor_records=floor,actual_sigkill=case!="clean_exit")
    finally:
        os.close(r)
        if status is None:
            try:os.kill(pid,signal.SIGKILL)
            except ProcessLookupError:pass
            try:os.waitpid(pid,0)
            except ChildProcessError:pass
def recovery_process(repo,path,anchor,floor,mode):
    args=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])
    p=subprocess.run(args+[str(Path(__file__).resolve()),"inspect",str(repo),str(path),anchor,str(floor)],capture_output=True,text=True,timeout=15)
    need(p.returncode==0,"recovery_child:"+p.stderr)
    v=json.loads(p.stdout)
    need(v["recovery_pid"]!=os.getpid() and v["optimized"]==(mode=="optimized"),"fresh_recovery_process")
    return v
def semantic(v):return {k:x for k,x in v.items() if k not in ("recovery_pid","optimized")}
def check_recovery(repo,path,anchor,floor,mode,want,writer=None):
    before=state(path);first=recovery_process(repo,path,anchor,floor,mode);second=recovery_process(repo,path,anchor,floor,mode)
    need(first["recovery_pid"]!=second["recovery_pid"] and (writer is None or first["recovery_pid"]!=writer["writer_pid"] and second["recovery_pid"]!=writer["writer_pid"]),"process_generation")
    need(semantic(first)==semantic(second) and state(path)==before,"read_only_idempotent_recovery")
    need(first["status"]==want and all(first[k] is False for k in ("authority","execution_permission","retry_permitted","redispatch_performed","fresh_native_qualification_constructed","completion_of_interrupted_invocation_certified","production_activation")),"recovery_decision:"+want+":"+str(first))
    return {"first":first,"second":second,"input_unchanged":True,"input_sha256":pin(before)}
def run(repo,root,out,mode):
    need(os.geteuid()==0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"sandbox_mode")
    old,v,cp=input_data(repo,root,mode,out);other="optimized" if mode=="normal" else "normal"
    _,foreign,_=input_data(repo,root,other,out)
    prior=read(out/"parent-audit.json")
    need(boot()!=prior["prior_boot"],"historical_boot_reuse")
    start=time.process_time_ns();wall=time.monotonic_ns();rows=[];negative=[]
    with tempfile.TemporaryDirectory(prefix="kuuos-r61-") as td:
        t=Path(td)
        for case,floor,want in CASES:
            path=t/case;anchor=fixture(repo,path,v,cp)
            writer=actual_crash(old,path,v,case,floor)
            result=check_recovery(repo,path,anchor,floor,mode,want,writer)
            rows.append(dict(case=case,writer=writer,recovery=result))
        ib=raw(v["intent"]);cb=raw(v["completion"])
        def negative_case(name,floor,want,mutate):
            p=t/name;a=fixture(repo,p,v,cp);mutate(p)
            res=check_recovery(repo,p,a,floor,mode,want)
            negative.append(dict(case=name,recovery=res))
        negative_case("deleted_consumed",1,"HOLD_EVIDENCE_BOUNDARY",lambda p:None)
        negative_case("rollback_completion",2,"HOLD_EVIDENCE_BOUNDARY",lambda p:durable(p/"r60-execution.jsonl",ib))
        negative_case("empty_journal",0,"HOLD_TORN_INTENT",lambda p:durable(p/"r60-execution.jsonl",b""))
        negative_case("foreign_mode",0,"HOLD_DIVERGENT_JOURNAL",lambda p:durable(p/"r60-execution.jsonl",raw(foreign["intent"])+raw(foreign["completion"])))
        negative_case("trailing_bytes",2,"HOLD_DIVERGENT_JOURNAL",lambda p:durable(p/"r60-execution.jsonl",ib+cb+b"x"))
        altered=copy.deepcopy(v["completion"]);altered["payload"]["result"]["sha256"]="0"*64
        altered["sha256"]=pin({k:x for k,x in altered.items() if k!="sha256"})
        negative_case("rehashed_completion",1,"HOLD_DIVERGENT_JOURNAL",lambda p:durable(p/"r60-execution.jsonl",ib+raw(altered)))
        def change_checkpoint(p):
            q=p/"checkpoint.jsonl";b=q.read_bytes();q.write_bytes(bytes([b[0]^1])+b[1:])
        negative_case("changed_checkpoint",0,"HOLD_EVIDENCE_BOUNDARY",change_checkpoint)
        def symlink_journal(p):
            durable(p/"reference-journal.bin",ib);(p/"r60-execution.jsonl").symlink_to("reference-journal.bin")
        negative_case("symlink_journal",0,"HOLD_EVIDENCE_BOUNDARY",symlink_journal)
        def hardlink_journal(p):
            durable(p/"reference-journal.bin",ib);os.link(p/"reference-journal.bin",p/"r60-execution.jsonl")
        negative_case("hardlink_journal",0,"HOLD_EVIDENCE_BOUNDARY",hardlink_journal)
        def bad_mode(p):
            durable(p/"r60-execution.jsonl",ib);(p/"r60-execution.jsonl").chmod(0o644)
        negative_case("changed_mode",0,"HOLD_EVIDENCE_BOUNDARY",bad_mode)
        def changed_anchor(p):
            q=p/"anchor.json";a=read(q);a["epoch"]="0"*64;q.write_bytes(raw(a))
        negative_case("changed_anchor",0,"HOLD_EVIDENCE_BOUNDARY",changed_anchor)
        # Real child cannot read the fixed private directory after dropping uid.
        p=t/"uid-denial";fixture(repo,p,v,cp)
        uid=int(os.environ["R61_TEST_UID"]);gid=int(os.environ["R61_TEST_GID"])
        pid=os.fork()
        if pid==0:
            try:
                os.setgroups([]);os.setgid(gid);os.setuid(uid)
                try:(p/"checkpoint.jsonl").read_bytes()
                except PermissionError:os._exit(0)
                os._exit(2)
            except BaseException:os._exit(3)
        _,s=os.waitpid(pid,0);need(os.waitstatus_to_exitcode(s)==0,"unprivileged_private_read")
    need(len(rows)==8 and sum(x["writer"]["actual_sigkill"] for x in rows)==7 and len(negative)==11,"R61_case_domain")
    result=dict(mode=mode,boot_id=boot(),supervisor_pid=os.getpid(),actual_writer_sigkills=7,clean_writer_exits=1,actual_private_uid_denials=1,negative_cases=11,recovery_processes=2*(len(rows)+len(negative)),mode_cases=rows,negative=negative,supervisor_cpu_ns=time.process_time_ns()-start,elapsed_ns=time.monotonic_ns()-wall,historical_payloads_only=True,actual_live_native_service_restart_certified=False,authority=False,execution_permission=False,production_activation=False)
    put(out/("r61-"+mode+".json"),result)
    print("R61",mode,"actual SIGKILL",7,"fresh recovery processes",result["recovery_processes"],flush=True)
def finish(repo,root,out):
    sources(root);a,b=[read(out/("r61-"+m+".json")) for m in MODES]
    def projection(v):
        return [(r["case"],r["writer"]["writer_exit"],r["recovery"]["first"]["status"],r["recovery"]["first"]["reason"]) for r in v["mode_cases"]]+[(r["case"],r["recovery"]["first"]["status"],r["recovery"]["first"]["reason"]) for r in v["negative"]]
    need(a["boot_id"]==b["boot_id"]==boot() and projection(a)==projection(b),"normal_optimized_semantics")
    need(all(x["actual_writer_sigkills"]==7 and x["negative_cases"]==11 and x["actual_private_uid_denials"]==1 and x["recovery_processes"]==38 and x["authority"] is False and x["execution_permission"] is False for x in (a,b)),"result_domain")
    need(not git(root,"diff","--name-only","HEAD","--"),"canonical_mutation")
    r=dict(status="R61_R1_CRASH_BOUND_EXECUTION_RECOVERY_SANDBOX_PASS",canonical_main=MAIN,canonical_tree=TREE,parent_evidence=PARENT,source_blob=SOURCE_BLOB,prior_members_rehashed=419,actual_writer_sigkills=14,clean_writer_exits=2,actual_private_uid_denials=2,negative_recovery_cases=22,fresh_recovery_processes=76,normal_optimized_semantics_exact=True,historical_R60_payloads_only=True,fixed_fixture_digest_reads=True,actual_live_native_service_restart_certified=False,completion_of_interrupted_invocation_certified=False,supervisor_survival_required=True,external_floor_required_for_rollback_detection=True,read_only_recovery=True,redispatch_performed=False,retry_permitted=False,fresh_native_qualification_constructed=False,power_loss_durability_certified=False,global_exactly_once_proved=False,independent_runner_certified=False,current_native_execution_eligibility="HOLD",authority=False,execution_permission=False,production_activation=False,boot_id=boot(),mode_sha256={m:h((out/("r61-"+m+".json")).read_bytes()) for m in MODES})
    put(out/"result.json",r);print(raw(r).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":audit_parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="run":run(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif op=="inspect":
        v=core(Path(sys.argv[2])).recover(Path(sys.argv[3]),sys.argv[4],int(sys.argv[5]))
        print(raw(dict(**v,recovery_pid=os.getpid(),optimized=bool(sys.flags.optimize))).decode().strip(),flush=True)
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
