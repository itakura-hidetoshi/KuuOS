"""R62 R2 independent certification: revalidate Sandbox bytes and replay on a distinct runner.

Use the exact canonical R60 worker, dispatch, gates, and journal writer.
A test-only hook kills the actual service immediately after its real digest
read. A fresh service is constructed without the old store or qualification.
Observe refusal of old requests, not current execution authority. No retry of
the interrupted read, no inferred completion, no power-loss claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ctypes,hashlib,importlib.util,inspect,json,os,re,select,shutil,signal,stat,subprocess,sys,tempfile,time,uuid,zipfile
from pathlib import Path,PurePosixPath
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
MAIN="c53b65f98183731810f8a66b15c7adc141a6c3d4"
TREE="525983bfc14179b8e6f2342ed3b7bb90889cc90b"
PARENT="006aa5ff2927ed29c2f85843a1bb11b9b58cba38"
R1_HEAD="62303ac4a067dfd52db4176f7e9f44b4f610d621"
R2_TESTED="616d0f1ae6a47f35bb9a3429027d8471eaeff3e5"
R61_HEAD="00c94bc22fa94035eacc7056c5056836722f5492"
R1_TESTED="291159fcc721b044617693abd08e9282364973a1"
PARENT_TREE="eebdf2714a5c7d954aed1c8a9f0a72fece442c9b"
R61=E+"central-core-native-r21-r61-r1-independent-48881817111-1/"
R61_BLOB="459535d50ec8bbc5391271f9b27883e16db51f91"
R61_ZIP="c83f5d3fc738cddf3d0a57e233e17b035531c8a6c3f5b88d309d43f40a9c2aed"
R6=E+"central-core-native-r60-formal-preparation-r6-48873268075-1/"
R6_HEAD="2192eadbd74381f99d5b74d6e2cc3d615c47d3c1"
R6_BLOB="3b44bcc6a0c243868755896ba8301e4921be5ef1"
R6_ZIP="90801cc16eb951046b5cc15962cb87841aca6d9154919d6b8b7b3b08468af8c2"
R1=E+"central-core-native-r21-r62-r1-48884376438-1/"
R1_BLOB="ff20bce2d8b394fa993e9f57b5a7a10c4e9c2601"
R1_ZIP="587c04999cec4b0665d9aeb420f45c423ee26cddd97aeee7ca1348279740ff85"
R2=E+"central-core-native-r21-r62-r2-48887176352-1/"
R2_BLOB="daaee69ef6ee48ebb1ed581c7b0e683c9879f2f4"
R2_ZIP="db09989b9a9983a22dc666ceaee80eb2046b7ca0bc3ee36b7612e877725c011c"
R2_BOOT="174d5618-8da7-4f27-82f3-b2bcc4a91fd0"
R2_RUNNER="GitHub Actions 1000448602"
R2_SOURCE="b4b0bacfc27fe0ee54ff2d6ace7b66ad0d1ca024"
FROZEN="9abb0d67dcff72b5ca783f5d3597438236bd8a7f"
HIST="dae017a705a8edb3587db5dca916a91a24714855"
R60="r60_scoped_native_read_execution.py"
R59I="r59_scoped_research_operation_qualification_independent.py"
SOURCE_BLOB="b52baba9f8410145779ee03bc25785b993f44bb1"
POLICY_BLOB="5c5be0b289f03a9d78a09adeb07e5216c3a1b5b1"
OP="READ_PROTECTED_CHECKPOINT_SHA256"
MODES=("normal","optimized")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def now():return time.clock_gettime_ns(time.CLOCK_BOOTTIME)
def start_ticks(pid):return int((Path("/proc")/str(pid)/"stat").read_text().rsplit(")",1)[1].split()[19])
def load(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def canonical(root):
    need(rev(root,"HEAD")==MAIN and rev(root,"HEAD^{tree}")==TREE and not git(root,"diff","--name-only","HEAD","--"),"canonical_identity")
    need(blob((root/D/R60).read_bytes())==SOURCE_BLOB and blob((root/D/"r59_scoped_research_operation_policy.json").read_bytes())==POLICY_BLOB,"canonical_R60_policy")
def archive(repo,zip_path,rel,ref,receipt_blob,zip_hash,count):
    d=repo/rel;rb=(d/"receipt.json").read_bytes();r=json.loads(rb)
    need(blob(rb)==receipt_blob and rb==git(repo,"show",ref+":"+rel+"receipt.json"),"receipt_binding")
    need(h(zip_path.read_bytes())==zip_hash,"archive_hash")
    with zipfile.ZipFile(zip_path) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==count and set(ns)==set(r["files"]) and z.testzip() is None,"archive_domain")
        for n in ns:
            p=PurePosixPath(n);need(not p.is_absolute() and ".." not in p.parts and p.as_posix()==n,"archive_path")
            b=z.read(n);need(h(b)==r["files"][n] and b==(d/n).read_bytes() and blob(b)==rev(repo,ref+":"+rel+n),"archive_member:"+n)
    return r
def failure_audit(repo,root,archive_path,out):
    r=archive(repo,archive_path,R1,R1_HEAD,R1_BLOB,R1_ZIP,109)
    need(r["status"]=="R62_R1_HOLD" and r["tested_head"]==R1_TESTED and r["run_id"]=="48884376438" and r["authority"] is False and r["execution_permission"] is False,"R1_failure_scope")
    d=repo/R1;sd=d/"r62-old-service-normal";log=(d/"normal.log").read_text()
    reason="spawn.<locals>.dispatch() takes 12 positional arguments but 13 were given"
    need(reason in log and "HOLD:r60_wrong_refusal:early_stage" in log and "R62 service TimeoutError('timed out')" in log and "R62_actual_service_and_worker_death" in log,"R1_failure_diagnostic")
    rows=[json.loads(l) for l in (sd/"r60-requests.jsonl").read_bytes().splitlines()]
    service=[json.loads(l) for l in (sd/"service.jsonl").read_bytes().splitlines()]
    qs=[json.loads(l) for l in (sd/"r59-qualification.jsonl").read_bytes().splitlines()]
    bd=read(sd/"binding.json")
    need(len(rows)==len(qs)==1 and len(service)==2 and len((sd/"checkpoint.jsonl").read_bytes().splitlines())==1,"R1_partial_domain")
    need(rows[0]["seq"]==0 and rows[0]["reply"]==dict(ok=False,reason=reason,authority=False,execution_permission=False) and qs[0]["scoped_research_operation_eligible"] is False,"R1_refusal_mismatch")
    need(service[0]["reply"]["op"]=="commit" and service[1]["reply"]["op"]=="verify" and service[1]["reply"]["r59_qualification"]==qs[0],"R1_actual_early_checkpoint")
    old=load(root/D/R60,"r60_r2_preflight")
    need(rows[0]["request"]==old.execution_request(service[1]["reply"]),"R1_request_binding")
    need(not (sd/"r62-cut.json").exists() and not (sd/"r60-execution.jsonl").exists() and not (d/"optimized.log").exists(),"R1_no_read_or_optimized")
    need(boot()!=bd["scope"]["boot_id"] and os.environ["RUNNER_NAME"]!=r["runner"],"R2_distinct_runner")
    params=list(inspect.signature(old.dispatch).parameters)
    need(params==["ds","pol","anchor","head","mode","req","latest","store","private","pid","who","supervisor","uid"],"R60_exact_dispatch_signature")
    put(out/"r2-prior-failure-audit.json",dict(archive_members=109,archive_sha256=R1_ZIP,exact_git_bytes=True,old_hook_arity=12,canonical_dispatch_parameters=params,canonical_arity=13,prior_service_timeout=True,prior_boot=bd["scope"]["boot_id"],prior_runner=r["runner"],prior_eligible=False,prior_intent_present=False,prior_read_cut_present=False,prior_optimized_executed=False,**FLAGS))
def sandbox_audit(repo,root,archive_path,out):
    r=archive(repo,archive_path,R2,PARENT,R2_BLOB,R2_ZIP,290)
    need(r["status"]=="R62_R2_LIVE_NATIVE_SERVICE_CRASH_REENTRY_SANDBOX_PASS" and r["tested_head"]==R2_TESTED and r["run_id"]=="48887176352" and r["runner"]==R2_RUNNER and r["canonical_main"]==MAIN and r["canonical_tree"]==TREE and r["independent_runner_certified"] is False,"sandbox_scope")
    need(boot()!=R2_BOOT and os.environ["RUNNER_NAME"]!=R2_RUNNER,"distinct_runner_boot")
    need(all(r[k] is False for k in ("authority","execution_permission","production_activation","redispatch_performed","fresh_native_qualification_constructed","actual_new_native_operation_after_restart","global_exactly_once_proved","power_loss_durability_certified")),"sandbox_nonpromotion")
    need(r["actual_native_service_sigkills"]==r["actual_live_reads_before_crash"]==r["actual_new_service_starts"]==2 and r["actual_old_request_refusals"]==6 and r["actual_private_uid_denials"]==4 and r["completion_receipts"]==0,"sandbox_counts")
    old=root/D/R60
    source=repo/D/"r62_live_native_service_crash_reentry_r2.py"
    need(blob(source.read_bytes())==R2_SOURCE and rev(repo,R2_TESTED+":"+D+"r62_live_native_service_crash_reentry_r2.py")==R2_SOURCE and blob(old.read_bytes())==SOURCE_BLOB,"sandbox_source")
    results={}
    for mode in MODES:
        d=repo/R2;sd=d/("r62-old-service-"+mode);nd=d/("r62-new-service-"+mode)
        rep=read(d/("r62-"+mode+".json"));cut=read(sd/"r62-cut.json")
        ot=read(d/("r2-old-terminal-"+mode+".json"));nt=read(d/("r2-new-terminal-"+mode+".json"))
        need(rep["boot"]==cut["boot_id"]==R2_BOOT and ot["forced_cleanup"] is False and nt["forced_cleanup"] is False and ot["exit"]==-9 and nt["exit"]==0,"sandbox_terminal")
        j=(sd/"r60-execution.jsonl").read_bytes();cp=(sd/"checkpoint.jsonl").read_bytes();intent=json.loads(j)
        need(j==raw(intent)==raw(cut["intent"]) and intent["kind"]=="INTENT_CONSUMED" and intent["seq"]==0 and intent["prev"]=="0"*64 and intent["sha256"]==pin({k:v for k,v in intent.items() if k!="sha256"}),"sandbox_intent")
        need(cut["actual_read_result"]=={"bytes":len(cp),"sha256":h(cp)} and len(cp.splitlines())==9 and cut["completion_written"] is False and cut["worker_reply_sent"] is False,"sandbox_read")
        need(len(cut["gates"])==2 and all(g["scoped_research_operation_eligible"] is True for g in cut["gates"]),"sandbox_pre_gates")
        need(not (nd/"r60-execution.jsonl").exists() and not (nd/"checkpoint.jsonl").exists(),"sandbox_fresh_no_state")
        results[mode]={"old_service_pid":rep["old_service_pid"],"new_service_pid":rep["new_service_pid"],"request_sha256":pin(cut["request"]),"intent_sha256":intent["sha256"],"read_sha256":h(cp),"total_cpu_usec":rep["total_cpu_usec"]}
    put(out/"r2-sandbox-audit.json",dict(archive_members=290,archive_sha256=R2_ZIP,exact_git_bytes=True,prior_boot=R2_BOOT,prior_runner=R2_RUNNER,source_blob=R2_SOURCE,mode_results=results,projection=r["projection"],**FLAGS))
def stage(repo,root,historical,out,a61,a6,a1,a2):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE,"R62_parent_head")
    canonical(root);need(rev(historical,"HEAD")==HIST,"historical_root")
    failure_audit(repo,root,a1,out)
    sandbox_audit(repo,root,a2,out)
    r=archive(repo,a61,R61,R61_HEAD,R61_BLOB,R61_ZIP,11)
    r6=archive(repo,a6,R6,R6_HEAD,R6_BLOB,R6_ZIP,419)
    need(r["status"]=="R61_R1_CRASH_BOUND_EXECUTION_RECOVERY_INDEPENDENT_PASS" and r["run_id"]=="48881817111" and r["independent_runner_certified"] is True and r["actual_writer_sigkills"]==22 and r["fresh_recovery_processes"]==108 and r["authority"] is False and r["execution_permission"] is False and r["actual_live_native_service_restart_certified"] is False,"R61_scope")
    need(r6["status"]=="R60_FORMAL_PREPARATION_R6_CANDIDATE_LIVE_REEXECUTION_PASS" and r6["candidate_tree"]==TREE and r6["authority"] is False and r6["execution_permission"] is False,"R6_scope")
    need(boot() not in (r["independent_boot"],r6["fresh_boot"]) and os.environ["RUNNER_NAME"] not in (r["runner"],r6["runner"]),"fresh_runner")
    staged=read(repo/R6/"r3-staged-verification-inputs.json")["files"]
    modes=read(repo/R6/"r4-staged-file-modes.json")["modes"]
    need(len(staged)==17416 and set(staged)==set(modes),"fixed_fixture_domain")
    later={}
    for x in git(repo,"ls-tree","-r","-z",FROZEN,"--",E.rstrip("/")).split(b"\0"):
        if x:
            a,n=x.split(b"\t",1);m,t,oid=a.decode().split();later[n.decode()]=(m,t,oid)
    counts={"historical":0,"frozen_research":0}
    for n,digest in sorted(staged.items()):
        q=PurePosixPath(n);need(not q.is_absolute() and ".." not in q.parts and q.as_posix()==n,"fixture_path")
        old=historical/n
        if old.is_file() and not old.is_symlink() and h(old.read_bytes())==digest:
            src=old;counts["historical"]+=1
        else:
            src=repo/n;need(n in later and later[n][1]=="blob" and src.is_file() and not src.is_symlink() and blob(src.read_bytes())==later[n][2],"frozen_fixture:"+n)
            counts["frozen_research"]+=1
        data=src.read_bytes();mode=modes[n]
        need(h(data)==digest and type(mode) is int and mode&0o400 and not mode&0o7002,"fixture_bytes_mode:"+n)
        dst=root/n
        need(not dst.is_symlink(),"fixture_symlink:"+n)
        if dst.exists():need(dst.is_file() and dst.read_bytes()==data and stat.S_IMODE(dst.stat().st_mode)==mode,"fixture_collision:"+n)
        else:
            dst.parent.mkdir(parents=True,exist_ok=True)
            with dst.open("xb") as f:f.write(data)
            dst.chmod(mode)
        need(stat.S_IMODE(dst.stat().st_mode)==mode,"staged_mode:"+n)
    canonical(root)
    put(out/"parent-audit.json",dict(R61_members=11,R6_members=419,exact_git_bytes=True,canonical_main=MAIN,canonical_tree=TREE,staged_verification_files=len(staged),staging_sources=counts,prior_boot=r["independent_boot"],prior_runner=r["runner"],**FLAGS))
def get_source(root,name):return load(root/D/name,name[:-3]+"_r62_bound")
def child_cpu(u):return int((u.ru_utime+u.ru_stime)*1000000)
def spawn(old,root,private,label,uid,supervisor,anchor,mode,head,crash):
    rr,rw=os.pipe();pid=os.fork()
    if pid==0:
        os.close(rr)
        try:
            if crash:
                original_dispatch=old.dispatch;original_fresh=old.fresh;original_append=old.append_event;original_read=old.read_digest
                context={}
                signature=inspect.signature(original_dispatch)
                need(list(signature.parameters)==["ds","pol","anchor","head","mode","req","latest","store","private","pid","who","supervisor","uid"],"R62_exact_dispatch_signature")
                def dispatch(*args,**kwargs):
                    # Bind every canonical argument, including the private journal root.
                    b=signature.bind(*args,**kwargs);v=b.arguments
                    need(v["private"]==private,"R62_private_dispatch_binding")
                    context.clear();context.update(request=v["req"],latest=v["latest"],gates=[],store=v["store"],peer_pid=v["pid"],peer_uid=v["who"])
                    return original_dispatch(*args,**kwargs)
                def fresh(*args):
                    v=original_fresh(*args);context["gates"].append(v);return v
                def append(path,kind,payload):
                    e=original_append(path,kind,payload)
                    if kind=="INTENT_CONSUMED":context["intent"]=e
                    return e
                def digest(fd,maximum):
                    need("intent" in context and len(context["gates"])==2,"R62_actual_intent_and_gates")
                    path=context["store"].path;before=old.descriptor(fd,path)
                    start=now();cpu=time.process_time_ns();result=original_read(fd,maximum)
                    used=(time.process_time_ns()-cpu+999)//1000;end=now()
                    after=old.descriptor(fd,path)
                    need(before==after==context["intent"]["payload"]["object"] and result["bytes"]==before["bytes"],"R62_object_stability")
                    need(0<=used<=100000 and 0<=end-start<=100000000,"R62_read_budget")
                    need(all(x["scoped_research_operation_eligible"] is True for x in context["gates"]),"R62_live_gates")
                    v,reply=context["latest"]
                    marker=dict(schema="r62-test-only-read-cut-v1",cut="AFTER_ACTUAL_READ_BEFORE_COMPLETION",boot_id=boot(),service_pid=os.getpid(),service_start_ticks=start_ticks(os.getpid()),supervisor_pid=supervisor,request=context["request"],verify_request=v,verify_reply=reply,gates=context["gates"],intent=context["intent"],object=before,actual_read_result=result,read_start_ns=start,read_end_ns=end,operation_cpu_usec=used,completion_written=False,worker_reply_sent=False,test_only_fault_observation=True,**FLAGS)
                    put(private/"r62-cut.json",marker)
                    d=os.open(private,os.O_RDONLY|os.O_DIRECTORY)
                    try:os.fsync(d)
                    finally:os.close(d)
                    os.kill(os.getpid(),signal.SIGKILL);os._exit(99)
                old.dispatch=dispatch;old.fresh=fresh;old.append_event=append;old.read_digest=digest
            old.service(root,root,private,label,uid,supervisor,anchor,mode,head,rw)
        except BaseException as e:print("R62 service",repr(e),file=sys.stderr,flush=True);os._exit(91)
        os._exit(0)
    os.close(rw)
    try:
        need(select.select([rr],[],[],15)[0] and os.read(rr,1)==b"R","service_ready")
        return pid,start_ticks(pid)
    except BaseException:
        try:os.kill(pid,signal.SIGKILL)
        except ProcessLookupError:pass
        os.waitpid(pid,0);raise
    finally:os.close(rr)
def kill_wait(pid):
    try:os.kill(pid,signal.SIGKILL)
    except ProcessLookupError:pass
    try:os.waitpid(pid,0)
    except ChildProcessError:pass
def bounded_reap(pid,seconds=2.0):
    # Only a child of this trusted supervisor; never kill a reused PID.
    deadline=time.monotonic()+seconds
    while True:
        w,s,u=os.wait4(pid,os.WNOHANG)
        if w:
            need(w==pid,"reap_child_identity")
            return s,u,False
        if time.monotonic()>=deadline:
            # Unreaped child remains owned by this supervisor. A forced
            # cleanup is NOT the actual injected service crash.
            try:os.kill(pid,signal.SIGKILL)
            except ProcessLookupError:pass
            w,s,u=os.wait4(pid,0)
            need(w==pid,"cleanup_child_identity")
            return s,u,True
        time.sleep(.02)
def read_private(p):
    rows={}
    for x in p.iterdir():
        s=x.lstat();need(stat.S_ISREG(s.st_mode) and s.st_uid==0 and s.st_nlink==1,"private_member_identity:"+x.name)
        rows[x.name]={"sha256":h(x.read_bytes()),"mode":stat.S_IMODE(s.st_mode),"bytes":s.st_size}
    return rows
def export(p,target):
    target.mkdir()
    for name in sorted(read_private(p)):
        with (target/name).open("xb") as f:f.write((p/name).read_bytes())
def stale_client(old,label0,dead,label1,fresh,old_dir,new_dir,uid,gid,cut):
    r,w=os.pipe();pid=os.fork()
    if pid==0:
        os.close(r)
        try:
            os.setgroups([]);os.setgid(gid);os.setuid(uid)
            need(ctypes.CDLL(None,use_errno=True).prctl(38,1,0,0,0)==0 and os.geteuid()==uid,"client_no_new_privs")
            try:old.request(label0,cut["request"],dead)
            except (ConnectionRefusedError,FileNotFoundError) as e:dead_reason=type(e).__name__
            else:raise ValueError("old_endpoint_replied")
            private=[]
            for p in (old_dir/"checkpoint.jsonl",new_dir):
                try:
                    if p==new_dir:list(p.iterdir())
                    else:p.read_bytes()
                except PermissionError:private.append(True)
                else:raise ValueError("private_access")
            replies=[]
            for request in (cut["request"],cut["verify_request"],cut["request"]):
                replies.append(old.request(label1,request,fresh))
            b=raw(dict(client_pid=os.getpid(),client_uid=os.geteuid(),dead_endpoint_refusal=dead_reason,private_uid_denials=private,replies=replies))
            with os.fdopen(w,"wb") as f:f.write(b)
        except BaseException as e:print("R62 stale client",repr(e),file=sys.stderr,flush=True);os._exit(92)
        os._exit(0)
    os.close(w);status=None
    try:
        chunks=[];deadline=time.monotonic()+30
        while True:
            need(time.monotonic()<deadline and select.select([r],[],[],max(0,deadline-time.monotonic()))[0],"client_timeout")
            b=os.read(r,65536)
            if not b:break
            chunks.append(b);need(sum(map(len,chunks))<1000000,"client_response_limit")
        _,s,u=os.wait4(pid,0);status=os.waitstatus_to_exitcode(s)
        need(status==0,"client_exit")
        x=json.loads(b"".join(chunks));need(x["client_pid"]==pid and x["client_uid"]==uid,"client_identity")
        x["client_cpu_usec"]=child_cpu(u);return x
    finally:
        os.close(r)
        if status is None:kill_wait(pid)
def run(root,out,mode,uid,gid,home,head):
    need(os.geteuid()==0 and uid>0 and gid>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"R62_mode")
    old=get_source(root,R60);meter=get_source(root,"r37_whole_worker_observation.py");policy=get_source(root,"r40_scoped_resource_policy.py")
    need(blob((root/D/R60).read_bytes())==SOURCE_BLOB and old.fixed_policy(root)["operation"]==OP,"R62_fixed_runtime")
    anchor=policy.anchor();sup=os.getpid();begin=now();cpu=time.process_time_ns();dead=None;fresh=None
    with tempfile.TemporaryDirectory(prefix="kuuos-r62-") as td:
        temp=Path(td);p=temp/"old";q=temp/"new";p.mkdir(mode=0o700);q.mkdir(mode=0o700)
        label0="kuuos-r62-"+uuid.uuid4().hex;label1="kuuos-r62-"+uuid.uuid4().hex
        try:
            dead,ds=spawn(old,root,p,label0,uid,sup,anchor,mode,head,True)
            argv=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(root/D/R60),"worker",str(root),str(root),str(out),mode,raw(anchor).decode(),label0,str(dead),str(p/"checkpoint.jsonl"),head]
            d=meter.observation(uid,gid,argv,str(root),home,dict(cpu_usec=policy.CPU,wall_ns=policy.WALL))
            # The original worker must fail closed after the service's reply is lost.
            s,u,forced0=bounded_reap(dead);exit0=os.waitstatus_to_exitcode(s);service_cpu0=child_cpu(u);dead_reaped=dead;dead=None
            put(out/("r2-old-terminal-"+mode+".json"),dict(service_pid=dead_reaped,exit=exit0,forced_cleanup=forced0,cgroup=d,service_cpu_usec=service_cpu0,**FLAGS))
            need(not forced0 and exit0==-signal.SIGKILL and d["result"]=="HOLD" and d["refusal"]=="WORKER_NONZERO" and d["exit_code"]!=0 and d["drained"] is True,"R62_actual_service_and_worker_death")
            cut=read(p/"r62-cut.json");need(cut["service_pid"]==dead_reaped and cut["service_start_ticks"]==ds and cut["supervisor_pid"]==sup and cut["boot_id"]==boot(),"R62_cut_identity")
            j=(p/"r60-execution.jsonl").read_bytes();need(j==raw(cut["intent"]) and cut["intent"]["kind"]=="INTENT_CONSUMED","R62_no_completion")
            cp=(p/"checkpoint.jsonl").read_bytes();need(len(cp.splitlines())==9 and cut["actual_read_result"]=={"bytes":len(cp),"sha256":h(cp)},"R62_read_evidence")
            before=read_private(p)
            need(not (out/("r53-"+mode)/"r60-execution-use.json").exists(),"R62_no_worker_success_receipt")
            next_anchor=policy.anchor();need(next_anchor!=anchor,"R62_new_anchor")
            fresh,fs=spawn(old,root,q,label1,uid,sup,next_anchor,mode,head,False)
            need(fresh!=dead_reaped and fs>=ds,"R62_new_service_generation")
            x=stale_client(old,label0,dead_reaped,label1,fresh,p,q,uid,gid,cut)
            expected=["HOLD:r60_no_current_observation","HOLD:r57_peer_binding","HOLD:r60_no_current_observation"]
            need(x["replies"]==[dict(ok=False,reason=k,authority=False,execution_permission=False) for k in expected] and x["private_uid_denials"]==[True,True],"R62_stale_refusals")
            stop=old.request(label1,{"op":"stop"},fresh);need(stop["ok"] is True,"R62_new_stop")
            s,u,forced1=bounded_reap(fresh);exit1=os.waitstatus_to_exitcode(s);service_cpu1=child_cpu(u);fresh_reaped=fresh;fresh=None
            put(out/("r2-new-terminal-"+mode+".json"),dict(service_pid=fresh_reaped,exit=exit1,forced_cleanup=forced1,service_cpu_usec=service_cpu1,**FLAGS))
            need(not forced1 and exit1==0 and not any((q/n).exists() for n in ("checkpoint.jsonl","binding.json","r60-execution.jsonl","r58-contracts.jsonl","r59-qualification.jsonl")),"R62_new_service_no_inherited_state")
            need(read_private(p)==before,"R62_recovery_mutated_old_state")
            dest=out/("r62-old-service-"+mode);export(p,dest);export(q,out/("r62-new-service-"+mode))
            own=(time.process_time_ns()-cpu+999)//1000;elapsed=now()-begin
            total=d["cpu_delta"]["usage_usec"]+service_cpu0+service_cpu1+own+x["client_cpu_usec"]
            report=dict(mode=mode,boot=boot(),old_service_pid=dead_reaped,old_service_start_ticks=ds,old_service_exit=exit0,new_service_pid=fresh_reaped,new_service_start_ticks=fs,new_service_exit=exit1,supervisor_pid=sup,old_anchor=anchor,new_anchor=next_anchor,cgroup=d,old_private_inventory=before,new_private_inventory=read_private(q),client=x,old_service_cpu_usec=service_cpu0,new_service_cpu_usec=service_cpu1,supervisor_cpu_usec=own,total_cpu_usec=total,elapsed_ns=elapsed,old_journal_retained=True,actual_service_sigkill=True,new_service_started=True,old_requests_refused=True,completion_unconfirmed=True,redispatch_performed=False,fresh_native_qualification_constructed=False,**FLAGS)
            put(out/("r62-"+mode+".json"),report)
            need(0<service_cpu0+service_cpu1<=10000000 and 0<own<=5000000 and 0<total<=180000000 and 0<elapsed<=240000000000,"R62_unchanged_budget")
            print("R62",mode,"SIGKILL after actual read; fresh service refused old requests; total CPU",total,flush=True)
        finally:
            for pid in (dead,fresh):
                if pid is not None:kill_wait(pid)
            # Preserve available fault evidence even if a subsequent assertion fails.
            for src,name in ((p,"r62-old-service-"+mode),(q,"r62-new-service-"+mode)):
                if not (out/name).exists() and any(src.iterdir()):export(src,out/name)
def finish(repo,root,out):
    canonical(root)
    old=get_source(root,R60);i59=get_source(root,R59I);ds=old.deps(root,root);pol=old.fixed_policy(root)
    _,_,_,core=ds;_,pub,cust,ind,r,p,j,g,q,k,c=core
    staged=read(repo/R6/"r3-staged-verification-inputs.json")["files"];modes=read(repo/R6/"r4-staged-file-modes.json")["modes"]
    need(all(h((root/n).read_bytes())==v and stat.S_IMODE((root/n).stat().st_mode)==modes[n] for n,v in staged.items()),"staged_inputs_unchanged")
    projections={};stats={}
    for mode in MODES:
        d=read(out/("r62-"+mode+".json"));sd=out/("r62-old-service-"+mode);nd=out/("r62-new-service-"+mode);cut=read(sd/"r62-cut.json")
        journal=(sd/"r60-execution.jsonl").read_bytes();intent=json.loads(journal)
        need(journal==raw(intent) and intent==cut["intent"] and intent["schema"]=="r60-execution-journal-v1" and intent["seq"]==0 and intent["prev"]=="0"*64 and intent["kind"]=="INTENT_CONSUMED" and intent["sha256"]==pin({a:b for a,b in intent.items() if a!="sha256"}),"independent_intent")
        v,reply=cut["verify_request"],cut["verify_reply"];req=cut["request"];auth=reply["r59_qualification"]["subject"]
        need(req==old.execution_request(reply) and reply["records"]==9 and intent["payload"]["request_sha256"]==pin(req) and intent["payload"]["subject"]==auth and intent["payload"]["store_id"]==req["store_id"] and auth["service_pid"]==d["old_service_pid"] and auth["scope"]["boot_id"]==boot(),"independent_live_binding")
        gates=cut["gates"];need(len(gates)==2 and intent["payload"]["initial_qualification_sha256"]==pin(gates[0]) and all(x["subject"]==auth for x in gates),"independent_gate_binding")
        for x in [reply["r59_qualification"],*gates]:
            a=i59.inspect(ds,pol,d["old_anchor"],auth["head"],mode,v,reply,x,d["old_service_pid"],8);need(a["eligible"] is True,"independent_live_gate")
        need(gates[0]["clock_last"]["boot_after_ns"]<=gates[1]["clock_first"]["boot_before_ns"] and gates[1]["clock_last"]["boot_after_ns"]<=cut["read_start_ns"]<=cut["read_end_ns"],"independent_read_order")
        cp=(sd/"checkpoint.jsonl").read_bytes();st,snap=k.audit(r,p,j,g,q,req["store_id"],cp,bytes.fromhex(v["reservation"]),bytes.fromhex(v["qualification"]),req["expected"])
        need(st["next_seq"]==9 and st["latest"]==snap==reply["snapshot"] and len(cp.splitlines())==9 and cut["actual_read_result"]=={"bytes":len(cp),"sha256":h(cp)} and cut["object"]==intent["payload"]["object"] and cut["object"]["bytes"]==len(cp),"independent_checkpoint_read")
        need(cut["completion_written"] is False and cut["worker_reply_sent"] is False and not (out/("r53-"+mode)/"r60-execution-use.json").exists(),"independent_no_completion")
        ot=read(out/("r2-old-terminal-"+mode+".json"));nt=read(out/("r2-new-terminal-"+mode+".json"))
        need(ot["forced_cleanup"] is False and nt["forced_cleanup"] is False and ot["exit"]==-9 and nt["exit"]==0 and ot["service_pid"]==d["old_service_pid"] and nt["service_pid"]==d["new_service_pid"],"R2_actual_death_not_cleanup")
        need(d["old_service_exit"]==-9 and d["new_service_exit"]==0 and d["old_service_pid"]!=d["new_service_pid"] and d["cgroup"]["drained"] is True and d["cgroup"]["refusal"]=="WORKER_NONZERO","independent_service_lifecycle")
        for name,row in d["old_private_inventory"].items():need(h((sd/name).read_bytes())==row["sha256"],"old_bytes_retained")
        for name,row in d["new_private_inventory"].items():need(h((nd/name).read_bytes())==row["sha256"],"new_bytes_retained")
        newexec=[json.loads(l) for l in (nd/"r60-requests.jsonl").read_bytes().splitlines()]
        newverify=[json.loads(l) for l in (nd/"service.jsonl").read_bytes().splitlines()]
        need(len(newexec)==2 and len(newverify)==1 and all(x["request"]==req and x["reply"]["reason"]=="HOLD:r60_no_current_observation" for x in newexec) and newverify[0]["request_sha256"]==pin(v) and newverify[0]["reply"]["reason"]=="HOLD:r57_peer_binding","independent_restart_protocol")
        need(not any((nd/n).exists() for n in ("checkpoint.jsonl","binding.json","r60-execution.jsonl")) and d["client"]["private_uid_denials"]==[True,True],"independent_no_inherited_store")
        need(d["old_service_cpu_usec"]+d["new_service_cpu_usec"]<=10000000 and d["supervisor_cpu_usec"]<=5000000 and d["total_cpu_usec"]<=180000000 and d["elapsed_ns"]<=240000000000,"independent_budget")
        projections[mode]=dict(actual_read_before_crash=True,consumed_intent=True,completion_unconfirmed=True,worker_failed_closed=True,new_service_started=True,old_endpoint_refused=True,old_requests_refused=3,private_uid_denials=2,new_service_no_inherited_state=True,redispatch_performed=False,**FLAGS)
        stats[mode]={x:d[x] for x in ("old_service_cpu_usec","new_service_cpu_usec","supervisor_cpu_usec","total_cpu_usec","elapsed_ns")}
    need(projections["normal"]==projections["optimized"]==read(out/"r2-sandbox-audit.json")["projection"],"normal_optimized_and_sandbox_semantics")
    need(boot()!=R2_BOOT and os.environ["RUNNER_NAME"]!=R2_RUNNER,"final_independent_runner")
    prior=read(out/"r2-sandbox-audit.json")["mode_results"]
    for mode in MODES:
        cut=read(out/("r62-old-service-"+mode)/"r62-cut.json")
        need(cut["boot_id"]!=R2_BOOT and pin(cut["request"])!=prior[mode]["request_sha256"] and cut["intent"]["sha256"]!=prior[mode]["intent_sha256"] and cut["actual_read_result"]["sha256"]!=prior[mode]["read_sha256"],"fresh_not_replayed_bytes:"+mode)
    result=dict(status="R62_R2_LIVE_NATIVE_SERVICE_CRASH_REENTRY_INDEPENDENT_PASS",canonical_main=MAIN,canonical_tree=TREE,parent_evidence=PARENT,parent_R61_members=11,parent_R6_members=419,prior_R1_failure_members=109,sandbox_R2_members=290,sandbox_projection_exact=True,distinct_runner_boot=True,fresh_request_intent_read_bytes=True,exact_dispatch_signature_bound=True,forced_cleanup_not_counted_as_injected_crash=True,actual_native_service_sigkills=2,actual_live_reads_before_crash=2,consumed_intents=2,completion_receipts=0,actual_new_service_starts=2,actual_old_request_refusals=6,actual_old_endpoint_refusals=2,actual_private_uid_denials=4,normal_optimized_semantics_exact=True,old_invocation_completion_unconfirmed=True,fresh_native_qualification_constructed=False,actual_new_native_operation_after_restart=False,redispatch_performed=False,global_exactly_once_proved=False,power_loss_durability_certified=False,independent_runner_certified=True,mode_stats=stats,projection=projections["normal"],**FLAGS)
    put(out/"result.json",result);print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="run":run(Path(sys.argv[2]).resolve(),Path(sys.argv[3]).resolve(),sys.argv[4],int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
