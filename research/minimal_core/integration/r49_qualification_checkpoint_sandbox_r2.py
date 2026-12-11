"""R49: actual root-owned pair checkpoint, restart, UID denial and rollback.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,resource,signal,stat,subprocess,sys,time,uuid,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r48-r1-independent-48752395247-1"
PIN="aa9991243061edeaf2fb272c6ef6f87303cbd7c3"
TESTED="597840b89b3a8512ee63f0fb20c90137832f5887"
BOOT="160b7e79-d483-4403-8321-785db579a7dd"
RUNNER="GitHub Actions 1000448237"
ZIP="0b1a7627560ddd9b7b804a54f2431095da89cbe9f7dbebb4bd4ea0a613e6aa68"
MAIN="c10037b780eb4634279669291c4de035ea8efe37"
STAGES=((1,1),(2,3),(2,4),(4,5),(4,6),(9,10))
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(x):return hashlib.sha256(x).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def modules(repo):
    return tuple(mod(repo,n) for n in ("r43_monotone_checkpoint_store","r41_scoped_reservation_journal","r40_scoped_resource_policy","r39_native_condition_join","r47_scoped_condition_gate","r48_persistent_qualification","r49_qualification_checkpoint_store"))
def parent(repo,archive,out):
    old=mod(repo,"r48_persistent_qualification_independent");d=repo/P;rp=d/"receipt.json";v=read(rp);r,p,j,g,q=old.modules(repo);old.flags(g,q,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="07fb570bba91b20059d97e233b7bd2dd64bcc486","parent_receipt_pin")
    need(v["status"]=="R48_R1_PERSISTENT_QUALIFICATION_INDEPENDENT_PASS" and v["run_id"]=="48752395247" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and v["additional_refusals"]==38 and v["independent_transition_reconstructions"]==18 and len(v["files"])==25,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_digest")
    with zipfile.ZipFile(archive) as f:
        ns=[x.filename for x in f.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==25 and set(ns)==set(v["files"]) and f.testzip() is None,"parent_archive")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=f.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    # Reproduce the actual CAS/refusal and rollback tests in a separate scratch directory.
    import shutil,tempfile
    with tempfile.TemporaryDirectory() as td:
        target=Path(td)/"parent";shutil.copytree(d,target)
        x=old.extra(repo,target);need(raw(x)==(d/"r48-independent-extra.json").read_bytes(),"parent_extra")
    need(len(x["rollback_limitations"])==2 and all(y["both_historical_tips_accepted"] and y["old_diagnostic_open"] and not y["live_qualification"] for y in x["rollback_limitations"]),"parent_rollback")
    put(out/"r49-parent-audit.json",dict(members=25,crc=True,exact_git_bytes=True,archive_sha256=ZIP,retained_rollback_counterexamples=2,retained_additional_refusals=38,authority=False,execution_permission=False))
def pair(d,stage):
    n,m=STAGES[int(stage)]
    return (b"".join((d/"reservation.jsonl").read_bytes().splitlines(keepends=True)[:n]),
        b"".join((d/"qualification.jsonl").read_bytes().splitlines(keepends=True)[:m]))
def service(repo,path,ident,d,op,stage,expected,cut):
    c,r,p,j,g,q,k=modules(repo);s=k.store(c,r,p,j,g,q,path,ident)
    def kill(which):
        if which==cut:os.kill(os.getpid(),signal.SIGKILL)
    try:
        if op=="read":v=s.read()
        elif op=="init":v=s.init(*pair(d,stage))
        elif op=="advance":v=s.advance(expected,*pair(d,stage),cut=kill)
        elif op=="verify":v=s.verify(expected,*pair(d,stage))
        else:raise ValueError("unknown_fixed_operation")
        print(raw(dict(ok=True,pid=os.getpid(),uid=os.geteuid(),result=v)).decode(),flush=True)
    except ValueError as e:print(raw(dict(ok=False,pid=os.getpid(),uid=os.geteuid(),reason=str(e))).decode(),flush=True)
def exercise(repo,out,private,uid,gid,mode,py):
    need(os.geteuid()==0 and uid>0 and gid>0,"fixture_supervisor")
    c,r,p,j,g,q,k=modules(repo);d=out/("r48-"+mode);target=out/("r49-"+mode);target.mkdir()
    private.mkdir(mode=0o700);path=private/"pair-checkpoint.jsonl";ident=h(("r49:"+uuid.uuid4().hex).encode())
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])
    checks=[];transitions=[];pids=[]
    def request(op,stage=0,expected="-",cut="-",reason=None,killed=False):
        cmd=args+[str(Path(__file__).resolve()),"service",str(repo),str(path),ident,str(d),op,str(stage),expected,cut]
        res=subprocess.run(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=15)
        if killed:need(res.returncode==-signal.SIGKILL and not res.stdout,"actual_service_sigkill");return
        need(res.returncode==0,"service_exit:"+res.stderr.decode(errors="replace"))
        v=json.loads(res.stdout);need(v["uid"]==0 and v["pid"]!=os.getpid(),"separate_root_service");pids.append(v["pid"])
        if reason is not None:need(v["ok"] is False and v["reason"]==reason,"wrong_refusal:"+str(v));checks.append(reason);return
        need(v["ok"] is True,"unexpected_hold:"+str(v));return v["result"]
    a=request("init");transitions.append(a);genesis=a["tip"]
    a=request("advance",1,genesis);transitions.append(a);before=path.read_bytes()
    request("advance",2,a["tip"],"before_append",killed=True)
    need(path.read_bytes()==before and request("read")==a,"preappend_recovery")
    request("advance",2,a["tip"],"after_fsync",killed=True)
    b=request("read");need(b["next_seq"]==3 and b["tip"]!=a["tip"] and path.read_bytes().startswith(before),"postfsync_recovery")
    transitions.append(b)
    request("advance",2,a["tip"],reason="HOLD:r49_checkpoint_tip")
    need(request("advance",2,b["tip"])==b,"idempotent")
    request("verify",1,b["tip"],reason="HOLD:r49_prefix:qualification")
    request("verify",1,a["tip"],reason="HOLD:r49_checkpoint_tip")
    a=request("advance",3,b["tip"]);transitions.append(a)
    request("verify",4,a["tip"],reason="HOLD:r49_uncheckpointed_suffix")
    b=request("advance",4,a["tip"]);transitions.append(b)
    revoked=b["tip"]
    request("verify",3,revoked,reason="HOLD:r49_prefix:qualification")
    a=request("advance",5,revoked);transitions.append(a);latest=a["tip"];before=path.read_bytes()
    verified=request("verify",5,latest)
    need(verified["status"]=="CHECKPOINTED_HISTORICAL_QUALIFICATION_PAIR" and verified["qualification"]=="HOLD" and verified["authority"] is False,"historical_only")
    request("verify",3,latest,reason="HOLD:r49_prefix:qualification")
    request("advance",4,latest,reason="HOLD:r49_prefix:reservation")
    s=k.store(c,r,p,j,g,q,path,ident);jr,qu=pair(d,5)
    for name,x,z,why in (("reservation",jr[:-2]+b"X\n",qu,"HOLD:r49_prefix:reservation"),("qualification",jr,qu[:-2]+b"X\n","HOLD:r49_prefix:qualification")):
        try:s.verify(latest,x,z)
        except ValueError as e:need(str(e)==why,"tamper_refusal:"+str(e));checks.append(why)
        else:raise ValueError("tamper_accepted:"+name)
    need(path.read_bytes()==before,"refusal_no_write")
    # A real UID without elevated privilege cannot read, append, unlink or rename.
    child_code="""import os,sys
p=sys.argv[1]
for f in (lambda:open(p,'rb'),lambda:open(p,'ab'),lambda:os.unlink(p),lambda:os.rename(p,p+'.replacement')):
 try:f()
 except PermissionError:print('DENIED',flush=True)
 else:raise ValueError('private store accessible')
print(os.geteuid(),flush=True)
"""
    def drop():
        os.setgroups([]);os.setgid(gid);os.setuid(uid)
        import ctypes
        if ctypes.CDLL(None,use_errno=True).prctl(38,1,0,0,0)!=0:os._exit(126)
    res=subprocess.run(args+["-c",child_code,str(path)],preexec_fn=drop,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=10)
    need(res.returncode==0 and res.stdout.decode().splitlines()==["DENIED"]*4+[str(uid)],"actual_uid_denials")
    need(path.read_bytes()==before and stat.S_IMODE(private.stat().st_mode)==0o700 and stat.S_IMODE(path.stat().st_mode)==0o600 and path.stat().st_uid==0,"protected_store")
    # The protected store itself is an additional external floor, but root can
    # roll it back too. Preserve that boundary instead of hiding the counterexample.
    rolled=private/"rolled.jsonl";torn=private/"torn.jsonl"
    for pth,data in ((rolled,b"".join(before.splitlines(keepends=True)[:4])),(torn,before[:-1])):
        with pth.open("xb") as f:f.write(data);f.flush();os.fsync(f.fileno())
        pth.chmod(0o600)
    weak=k.store(c,r,p,j,g,q,rolled,ident)
    try:weak.verify(latest,*pair(d,3))
    except ValueError as e:need(str(e)=="HOLD:r49_checkpoint_tip","external_floor");checks.append(str(e))
    else:raise ValueError("rollback_accepted_with_floor")
    old=weak.read();v=weak.verify(old["tip"],*pair(d,3))
    need(v["qualification"]=="HOLD" and any(x["status"]=="OPEN_DIAGNOSTIC" for x in v["snapshot"]["entries"].values()),"joint_root_rollback_counterexample")
    try:k.store(c,r,p,j,g,q,torn,ident).read()
    except ValueError as e:need(str(e)=="HOLD:r49_checkpoint_torn_or_domain","torn");checks.append(str(e))
    else:raise ValueError("torn_accepted")
    need(request("read")==a and len(checks)==11,"final_read_cases")
    (target/"checkpoint.jsonl").write_bytes(before);(target/"root-rollback.jsonl").write_bytes(rolled.read_bytes());(target/"torn.jsonl").write_bytes(torn.read_bytes())
    put(target/"result.json",dict(mode=mode,store_id=ident,checkpoint_sha256=h(before),latest=a,transitions=transitions,verified=verified,
        refusals=checks,actual_service_sigkill=2,actual_uid_denials=4,separate_service_pids=pids,unprivileged_uid=uid,root_uid=0,
        root_joint_rollback_counterexample=True,retained_external_floor_refuses_rollback=True,**k.flags(g,q)))
    for x in target.rglob("*"):os.chown(x,uid,gid)
    os.chown(target,uid,gid)
def measure(repo,out,uid,gid,mode,home,py):
    start=time.monotonic_ns();cpu0=time.process_time_ns();children0=resource.getrusage(resource.RUSAGE_CHILDREN)
    old=mod(repo,"r48_persistent_qualification_sandbox");old.measure(repo,out,uid,gid,mode,home,py)
    exercise(repo,out,out.parent/("r49-private-"+mode),uid,gid,mode,py)
    end=resource.getrusage(resource.RUSAGE_CHILDREN)
    cpu=(time.process_time_ns()-cpu0)//1000+int((end.ru_utime+end.ru_stime-children0.ru_utime-children0.ru_stime)*1000000);elapsed=time.monotonic_ns()-start
    need(0<cpu<=180000000 and 0<elapsed<=240000000000,"combined_budget")
    f=out/("r49-combined-"+mode+".json");put(f,dict(cpu_usec=cpu,elapsed_ns=elapsed,measurement="supervisor_plus_waited_children_rusage",not_hard_realtime=True,authority=False,execution_permission=False));os.chown(f,uid,gid)
def finish(repo,out):
    c,r,p,j,g,q,k=modules(repo);parent_audit=read(out/"r49-parent-audit.json");need(parent_audit["members"]==25 and parent_audit["exact_git_bytes"] is True,"parent")
    old=mod(repo,"r48_persistent_qualification_independent");fresh=old.audit(repo,out);need(fresh["boot"]!=BOOT,"fresh_r48_boot")
    stats={};sem=[]
    for mode in ("normal","optimized"):
        d=out/("r48-"+mode);x=out/("r49-"+mode);v=read(x/"result.json");data=(x/"checkpoint.jsonl").read_bytes()
        need(all(key in v and type(v[key]) is type(val) and v[key]==val for key,val in k.flags(g,q).items()),"non_authority")
        b,z=pair(d,5);state,snap=k.audit(r,p,j,g,q,v["store_id"],data,b,z,v["latest"]["tip"])
        need(h(data)==v["checkpoint_sha256"] and raw(state)==raw(v["latest"]) and len(state["history"])==6 and len(v["transitions"])==6,"checkpoint_replay")
        lines=data.splitlines(keepends=True)
        for i,e in enumerate(state["history"]):
            bb,zz=pair(d,i);ss,vv=k.audit(r,p,j,g,q,v["store_id"],b"".join(lines[:i+1]),bb,zz,e["sha256"])
            need(raw(ss)==raw(v["transitions"][i]) and raw(vv)==raw(e["payload"]),"transition_replay")
        need((x/"root-rollback.jsonl").read_bytes()==b"".join(lines[:4]) and (x/"torn.jsonl").read_bytes()==data[:-1],"counterexample_bytes")
        need(v["actual_service_sigkill"]==2 and v["actual_uid_denials"]==4 and v["root_uid"]==0 and v["unprivileged_uid"]>0 and len(set(v["separate_service_pids"]))>=2 and len(v["refusals"])==11 and v["root_joint_rollback_counterexample"] is True and v["retained_external_floor_refuses_rollback"] is True,"test_domain")
        need(v["verified"]["snapshot"]==snap and v["verified"]["qualification"]=="HOLD" and v["verified"]["checkpoint_tip"]==state["tip"],"verification")
        m=read(out/("r49-combined-"+mode+".json"));need(0<m["cpu_usec"]<=180000000 and 0<m["elapsed_ns"]<=240000000000,"budget")
        sem.append(v["refusals"]);stats[mode]=dict(checkpoint_records=6,refusals=11,actual_uid_denials=4,actual_service_sigkill=2,
            combined_cpu_usec=m["cpu_usec"],combined_elapsed_ns=m["elapsed_ns"],fresh_r48_cpu_usec=fresh["modes"][mode]["cpu_usec"])
    need(sem[0]==sem[1],"mode_semantics")
    obstruction=read(out/"r49-r1-obstruction.json")
    need(obstruction["prior_run_remains_failed"] is True and obstruction["members"]==22 and obstruction["reconstructed_first_failures"]==2,"r1_failure_rederived")
    put(out/"r49-result.json",dict(r1_failure_rederived=True,r1_failure_members=22,status="R49_R2_QUALIFICATION_PAIR_CHECKPOINT_SANDBOX_PASS",source_main=MAIN,parent_members_rehashed=25,
        parent_rollback_counterexamples=2,mode_stats=stats,independent_runner_certified=False,append_only=True,root_joint_rollback_counterexample=True,
        cross_runner_checkpoint_custody_not_constructed=True,**k.flags(g,q)))

def failure(repo,archive,out):
    """Reconstruct the first failing guard from retained R1 inputs.
    The private R1 checkpoint was not saved; this is reconstruction, not a
    claim of identical checkpoint bytes or a retroactive R1 success.
    """
    rel="research/minimal_core/evidence/integration/central-core-native-r21-r49-r1-48753248817-1"
    d=repo/rel;rp=d/"receipt.json";v=read(rp)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="d87e9b1a13bb12ef862fc53c3e02357c5035d88f","r1_receipt_pin")
    need(v["status"]=="R49_R1_SANDBOX_HOLD" and v["run_id"]=="48753248817" and v["tested_head"]=="987207ad864ba06809b659fc32bf67619abb0e28" and v["runner"]=="GitHub Actions 1000448240" and v["authority"] is False and v["execution_permission"] is False and len(v["files"])==22,"r1_receipt_scope")
    digest="405b4f2b28dfed6728c8f0a770eaa3d31f1027df5548f45244b4acca5a66a5fc"
    need(h(archive.read_bytes())==digest,"r1_archive_sha256")
    with zipfile.ZipFile(archive) as z:
        names=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(names)==len(set(names))==22 and set(names)==set(v["files"]) and z.testzip() is None,"r1_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"r1_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show","af67c1bf77e12c50be24282a91a63e8fde1f8546:"+rel+"/"+n),"r1_exact:"+n)
    need((d/"mode-exit-codes.txt").read_text()=="normal=1 optimized=1\n","r1_failed_modes")
    need(not (d/"r49-result.json").exists(),"r1_not_retroactively_green")
    c,r,p,j,g,q,k=modules(repo);old=mod(repo,"r48_persistent_qualification_independent")
    reports=[]
    for mode in ("normal","optimized"):
        log=(d/(mode+".log")).read_text()
        need('request("verify",3,latest,reason="HOLD:r49_prefix:reservation")' in log and "'reason': 'HOLD:r49_prefix:qualification'" in log and "ValueError: wrong_refusal:" in log,"r1_actual_failure_log")
        boot,stats=old.mode_audit(repo,d,mode)
        need(boot=="f231b323-c597-4fa1-953f-710f0aa83ccf","r1_boot")
        x=d/("r48-"+mode);ident=h(("r49-r1-reconstruction:"+mode).encode());records=[];prev="0"*64
        for i in range(6):
            b,z=pair(x,i);s=k.snapshot(r,p,j,g,q,ident,b,z)
            e=k.event(i,prev,s);records.append(e);prev=e["sha256"]
        cp=b"".join(raw(e) for e in records);full_b,full_z=pair(x,5)
        k.audit(r,p,j,g,q,ident,cp,full_b,full_z,prev)
        def first_refusal(stage,reason):
            b,z=pair(x,stage);failed=[]
            for e in records:
                try:k.prefix(e["payload"],b,z)
                except k.Hold as ex:failed.append((e["seq"],str(ex)));break
            need(len(failed)==1 and failed[0][1]==reason,"r1_first_prefix")
            try:k.audit(r,p,j,g,q,ident,cp,b,z,prev)
            except k.Hold as ex:need(str(ex)==reason,"r1_audit_reason")
            else:raise ValueError("r1_rollback_accepted")
            return failed[0][0]
        first=first_refusal(3,"HOLD:r49_prefix:qualification")
        other=first_refusal(4,"HOLD:r49_prefix:reservation")
        need(first==4 and other==5,"r1_checkpoint_order")
        reports.append(dict(mode=mode,requested_stage=3,first_failing_checkpoint=first,prior_expected="HOLD:r49_prefix:reservation",
            actual_rederived="HOLD:r49_prefix:qualification",separate_reservation_refusal_stage=4,separate_reservation_first_checkpoint=other,
            separate_reservation_refusal="HOLD:r49_prefix:reservation",r48_inputs_reconstructed=True,private_r1_checkpoint_exact_bytes_available=False))
    put(out/"r49-r1-obstruction.json",dict(run_id="48753248817",job_id="149874070196",archive_sha256=digest,members=22,crc=True,exact_git_bytes=True,
        prior_run_remains_failed=True,reconstructed_first_failures=2,reports=reports,core_store_unchanged=True,authority=False,execution_permission=False))

if __name__=="__main__":
    op=sys.argv[1]
    if op=="failure":failure(*map(Path,sys.argv[2:]))
    elif op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="service":service(Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[4],Path(sys.argv[5]),*sys.argv[6:])
    elif op=="measure":measure(*map(Path,sys.argv[2:4]),int(sys.argv[4]),int(sys.argv[5]),*sys.argv[6:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
