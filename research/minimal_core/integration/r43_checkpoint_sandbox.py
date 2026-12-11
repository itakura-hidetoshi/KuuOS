"""R43 Sandbox: fresh R42 cgroup evidence plus separate root checkpoint process.
All operations restricted to local research snapshots; no network or production.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,resource,signal,stat,subprocess,sys,time,uuid,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-reservation-witness-r42-independent-48716651769-1"
PIN="9914a611235bba54540a16c51fa4e287f2b7b0bb"
BOOT="6270e05c-19b4-41ed-9935-71a770dd2bd8"
ZIP="666934942b8d84e02e75039ecf587b0fb6733486e3718f7e5839d42d172f57e9"
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def parent(repo,archive,out):
    old=mod(repo,"r42_witnessed_reservation_independent");d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="baed84f6aa82e6544dba95bd07e0c8aa64c55432","parent_pin")
    need(v["status"]=="R42_R1_WITNESSED_RESERVATION_COMMIT_INDEPENDENT_PASS" and v["independent_runner_certified"] is True and v["run_id"]=="48716651769" and v["tested_head"]=="d36620e8ac405a77e13d5b4780c32697c48be263" and v["runner"]=="GitHub Actions 1000448131" and v["independent_boot"]==BOOT and v["additional_refusals"]==26 and v["independent_snapshot_reconstructions"]==18,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(v["files"])==54 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_rederive")
    import tempfile,shutil
    with tempfile.TemporaryDirectory(dir=out) as temp:
        target=Path(temp)/"parent";shutil.copytree(d,target)
        e=old.extra(repo,target);need(raw(e)==(d/"r42-independent-extra.json").read_bytes(),"parent_extra")
    put(out/"r43-parent-audit.json",dict(members=54,crc=True,exact_git_bytes=True,archive_sha256=ZIP,reconstructed_snapshots=18,refusals=26,authority=False,execution_permission=False))
def modules(repo):
    return tuple(mod(repo,n) for n in ("r43_monotone_checkpoint_store","r41_scoped_reservation_journal","r40_scoped_resource_policy","r39_native_condition_join","r42_witnessed_reservation_commit"))
def store(repo,path,ident):
    c,r,p,j,w=modules(repo);return c.Store(path,ident,r,p,j,w)
def pair(d,label):
    return ((d/(label+"-journal.jsonl")).read_bytes(),(d/(label+"-witness.jsonl")).read_bytes())
def service(repo,path,ident,d,op,label,expected,cut):
    need(os.geteuid()==0,"root_service")
    s=store(repo,path,ident)
    def crash(stage):
        if stage==cut:os.kill(os.getpid(),signal.SIGKILL)
    try:
        if op=="read":result=s.read()
        elif op=="init":result=s.init(*pair(d,label))
        elif op=="advance":result=s.advance(expected,*pair(d,label),cut=crash)
        elif op=="verify":result=s.verify(*pair(d,label))
        else:raise ValueError("unknown_fixed_operation")
        print(raw(dict(ok=True,pid=os.getpid(),uid=os.geteuid(),result=result)).decode(),flush=True)
    except ValueError as e:
        print(raw(dict(ok=False,pid=os.getpid(),uid=os.geteuid(),reason=str(e))).decode(),flush=True)
def exercise(repo,out,private,uid,gid,mode,py):
    need(os.geteuid()==0 and uid>0 and gid>0,"fixture_supervisor")
    c,r,p,j,w=modules(repo)
    d=out/("r42-"+mode);target=out/("r43-"+mode);target.mkdir()
    q=private/mode;q.mkdir(mode=0o700);path=q/"checkpoints.jsonl"
    ident=h(("r43:"+uuid.uuid4().hex).encode());pids=[];checks=[];transitions=[]
    modeargs=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])
    def request(op,label="-",expected="-",cut="-",reason=None,killed=False):
        cmd=modeargs+[str(Path(__file__).resolve()),"service",str(repo),str(path),ident,str(d),op,label,expected,cut]
        v=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=10)
        if killed:
            need(v.returncode==-signal.SIGKILL and not v.stdout,"actual_service_sigkill");return None
        need(v.returncode==0,"service_exit:"+v.stderr.decode(errors="replace"))
        x=json.loads(v.stdout);need(x["uid"]==0 and type(x["pid"]) is int and x["pid"]!=os.getpid(),"separate_process")
        pids.append(x["pid"])
        if reason is not None:
            need(x["ok"] is False and x["reason"]==reason,"wrong_refusal:"+str(x));checks.append(reason);return None
        need(x["ok"] is True,"unexpected_hold:"+str(x));return x["result"]
    a=request("init","genesis");transitions.append(a);genesis=a["tip"]
    before=path.read_bytes()
    request("advance","normal",genesis,"before_append",killed=True)
    need(path.read_bytes()==before and request("read")==a,"before_append_restart")
    request("advance","normal",genesis,"after_fsync",killed=True)
    b=request("read");need(b["next_seq"]==2 and b["tip"]!=genesis and path.read_bytes().startswith(before),"after_fsync_restart")
    transitions.append(b)
    request("advance","normal",genesis,reason="HOLD:checkpoint_cas")
    need(request("advance","normal",b["tip"])==b,"idempotent_same_snapshot")
    request("advance","prepared_no_append",b["tip"],reason="HOLD:checkpoint_unresolved")
    a=request("advance","aborted",b["tip"]);transitions.append(a)
    need(a["latest"]["journal"]==b["latest"]["journal"] and a["latest"]["aborts"]==1,"abort_no_journal_change")
    request("advance","prepared_exact_append",a["tip"],reason="HOLD:checkpoint_unresolved")
    b=request("advance","recovered",a["tip"]);transitions.append(b)
    a=request("advance","committed_lost_response",b["tip"]);transitions.append(a)
    b=request("advance","clean",a["tip"]);transitions.append(b)
    latest=b["tip"];before=path.read_bytes()
    verified=request("verify","clean");need(verified["status"]=="CHECKPOINT_MATCHED_HISTORICAL" and verified["checkpoint_tip"]==latest,"verify_latest")
    request("verify","genesis",reason="HOLD:checkpoint_prefix:journal")
    request("advance","normal",latest,reason="HOLD:checkpoint_prefix:journal")
    request("advance","torn",latest,reason="HOLD:checkpoint_unresolved")
    # Same length is not enough; preserve both byte-prefix checks.
    bad=target/"bad";bad.mkdir()
    x,z=pair(d,"clean");(bad/"foreign-journal.jsonl").write_bytes(x);(bad/"foreign-witness.jsonl").write_bytes(z[:-2]+b"X\n")
    s=store(repo,path,ident)
    try:s.verify(*pair(bad,"foreign"))
    except ValueError as e:need(str(e)=="HOLD:checkpoint_prefix:witness","witness_changed");checks.append(str(e))
    else:raise ValueError("bad_witness_accepted")
    need(path.read_bytes()==before,"refused_write")
    # Actual unprivileged child tries read, append, unlink and replace. No
    # caller-supplied paths are passed to a privileged service.
    child_code="""import os,sys
p=sys.argv[1]
attempts=[lambda:open(p,'rb'),lambda:open(p,'ab'),lambda:os.unlink(p),lambda:os.rename(p,p+'.replacement')]
for f in attempts:
 try:f()
 except PermissionError:print('DENIED',flush=True)
 else:raise ValueError('private store accessible')
print(os.geteuid(),flush=True)
"""
    def drop():
        os.setgroups([]);os.setgid(gid);os.setuid(uid)
        import ctypes
        if ctypes.CDLL(None,use_errno=True).prctl(38,1,0,0,0)!=0:os._exit(126)
    z=subprocess.run(modeargs+["-c",child_code,str(path)],preexec_fn=drop,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=10)
    need(z.returncode==0 and z.stdout.decode().splitlines()==["DENIED"]*4+[str(uid)],"actual_uid_isolation")
    need(path.read_bytes()==before and stat.S_IMODE(q.stat().st_mode)==0o700 and stat.S_IMODE(path.stat().st_mode)==0o600 and path.stat().st_uid==0,"protected_store")
    # Preserve a torn-checkpoint counterexample in a separate root-only fixture.
    torn=q/"torn.jsonl"
    with torn.open("xb") as f:f.write(before[:-1]);f.flush();os.fsync(f.fileno())
    os.chmod(torn,0o600)
    try:store(repo,torn,ident).read()
    except ValueError as e:need(str(e)=="HOLD:checkpoint_torn","torn_reason");checks.append(str(e))
    else:raise ValueError("torn_checkpoint_accepted")
    # Explicit limitation: privileged rollback of the checkpoint file itself
    # is not detected by a same-host store alone.
    rolled=q/"rolled.jsonl"
    with rolled.open("xb") as f:f.write(before.splitlines(keepends=True)[0]);f.flush();os.fsync(f.fileno())
    os.chmod(rolled,0o600)
    weak=store(repo,rolled,ident);need(weak.read()["tip"]==genesis and weak.verify(*pair(d,"genesis"))["status"]=="CHECKPOINT_MATCHED_HISTORICAL","root_rollback_limit")
    need(request("read")==b,"final_restart")
    (target/"checkpoint-log.jsonl").write_bytes(before)
    (target/"torn-checkpoint.jsonl").write_bytes(torn.read_bytes())
    (target/"root-rollback-counterexample.jsonl").write_bytes(rolled.read_bytes())
    put(target/"result.json",dict(mode=mode,store_id=ident,latest=b,transitions=transitions,refusals=checks,
        separate_service_pids=pids,actual_service_sigkill=2,unprivileged_uid=uid,root_uid=0,actual_uid_denials=4,
        checkpoint_file_mode="0600",checkpoint_dir_mode="0700",same_snapshot_idempotent=True,
        root_joint_rollback_counterexample=True,verified=verified,checkpoint_sha256=h(before),**c.FLAGS))
    for x in target.rglob("*"):
        os.chown(x,uid,gid)
    os.chown(target,uid,gid)
def measure(repo,out,uid,gid,mode,home,py):
    start=time.monotonic_ns();self0=time.process_time_ns();children0=resource.getrusage(resource.RUSAGE_CHILDREN)
    # Fresh R42 uses the fixed actual cgroup meter; checkpoint service then
    # handles its historical bytes in a different privileged process.
    q=out.parent/("r43-private-"+mode);q.mkdir(mode=0o700)
    try:
        old=mod(repo,"r42_witnessed_reservation_sandbox")
        old.measure(repo,out,uid,gid,mode,home,py)
        exercise(repo,out,q,uid,gid,mode,py)
        end=resource.getrusage(resource.RUSAGE_CHILDREN)
        cpu=(time.process_time_ns()-self0)//1000+int((end.ru_utime+end.ru_stime-children0.ru_utime-children0.ru_stime)*1000000)
        elapsed=time.monotonic_ns()-start
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"combined_observed_budget")
        put(out/("r43-combined-"+mode+".json"),dict(cpu_usec=cpu,elapsed_ns=elapsed,measurement="supervisor_plus_waited_children_rusage",not_hard_realtime=True,authority=False,execution_permission=False))
        os.chown(out/("r43-combined-"+mode+".json"),uid,gid)
    finally:
        # Evidence retained in output; only the private research fixture is left
        # to runner teardown. Never touch existing checkpoint stores.
        pass
def finish(repo,out):
    c,r,p,j,w=modules(repo);old=mod(repo,"r42_witnessed_reservation_sandbox")
    # Reuse R42 end-to-end reconstruction with the original required parent
    # report in a temporary directory, never claim R42 re-certification here.
    parent=read(out/"r43-parent-audit.json");need(parent["members"]==54 and parent["exact_git_bytes"] is True,"parent")
    stats={};sem=[];boots=set()
    for mode in ("normal","optimized"):
        d=out/("r43-"+mode);v=read(d/"result.json");b=(d/"checkpoint-log.jsonl").read_bytes()
        need(all(type(v[k]) is type(x) and v[k]==x for k,x in c.FLAGS.items()),"flags")
        need(h(b)==v["checkpoint_sha256"] and c.state(b,v["store_id"])==v["latest"] and v["latest"]["next_seq"]==6 and len(v["transitions"])==6,"checkpoint_replay")
        records=[json.loads(x) for x in b.splitlines()]
        need(all(c.state(b"".join(raw(e) for e in records[:i+1]),v["store_id"])==x for i,x in enumerate(v["transitions"])),"transition_replay")
        labels=("genesis","normal","aborted","recovered","committed_lost_response","clean");oldv=None
        q=out/("r42-"+mode)
        for i,label in enumerate(labels):
            x=c.snapshot(r,p,j,w,v["store_id"],*pair(q,label),oldv)
            need(x==records[i]["payload"],"snapshot_replay:"+label);oldv=x
        rv=read(q/"result.json");meter=read(out/("r42-cgroup-"+mode+".json"));boots.add(meter["boot_id"])
        need(meter["boot_id"]!=BOOT and meter["boot_id"]==rv["scope"]["boot_id"] and meter["drained"] is True and meter["exit_code"]==0 and meter["result"]=="OBSERVED_RESEARCH_ONLY" and meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"fresh_cgroup")
        need(v["actual_service_sigkill"]==2 and v["actual_uid_denials"]==4 and v["unprivileged_uid"]>0 and v["root_uid"]==0 and len(set(v["separate_service_pids"]))>=2 and len(v["refusals"])==8 and v["root_joint_rollback_counterexample"] is True,"test_domain")
        combined=read(out/("r43-combined-"+mode+".json"));need(0<combined["cpu_usec"]<=180000000 and 0<combined["elapsed_ns"]<=240000000000,"combined_budget")
        sem.append(v["refusals"])
        stats[mode]=dict(checkpoint_records=6,refusals=8,actual_uid_denials=4,actual_service_sigkill=2,combined_cpu_usec=combined["cpu_usec"],combined_elapsed_ns=combined["elapsed_ns"],fresh_r42_cpu_usec=meter["cpu_delta"]["usage_usec"])
    need(len(boots)==1 and sem[0]==sem[1],"mode_semantics")
    put(out/"r43-result.json",dict(status="R43_R1_MONOTONE_CHECKPOINT_STORE_SANDBOX_PASS",parent_members_rehashed=54,mode_stats=stats,independent_runner_certified=False,fixture_only=True,append_only=True,privilege_separated_local_store=True,external_host_not_constructed=True,root_joint_rollback_counterexample=True,**c.FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="service":service(Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[4],Path(sys.argv[5]),*sys.argv[6:])
    elif op=="measure":measure(*map(Path,sys.argv[2:4]),int(sys.argv[4]),int(sys.argv[5]),*sys.argv[6:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
