"""R54: privilege-separated checkpoint of independently observed same Native worker journals.
This is post-invocation reconstruction, not an atomic live checkpoint or permission.
The provider/admin rollback boundary and expired Native contract are retained.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,signal,stat,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/central-core-native-r21-r53-r1-independent-48766436756-1"
PIN="96a47bd41ac9b8af787fa87c78c7598706e02a60"
TESTED="f212a07f7ab477fec24daeb76b7581237e1be885"
ZIP="0bdffbaf68cc88ed28c2985a9b53d0d223dff6b0f35fb0f5f3f6345381062deb"
BOOT="f69d32f3-5b9e-4e64-94fc-b6c34e99e8e3"
RUNNER="GitHub Actions 1000448268"
MODES=("normal","optimized")
STAGES=((1,1),(2,2),(2,3),(2,4),(3,4),(4,5),(4,6),(5,6),(6,7),(7,8))
REASONS=("EXPLICIT_REVOCATION","EXPIRED","RESERVATION_CLOSED")
CASES=("stale_after_lost_ack","qualification_only_prefix","concurrent_stale_cas","uncheckpointed_suffix",
       "local_pair_rollback","advance_rollback","qualification_rollback","reservation_tamper","qualification_tamper",
       "missing_external_tip","foreign_mode_pair","root_rollback_retained_floor","torn_checkpoint")
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def modules(repo):
    old=mod(repo,"r53_same_native_worker_qualification");r52,pub,cust,ind,r,p,j,g,q,k=old.modules(repo)
    c=mod(repo,"r43_monotone_checkpoint_store");return old,pub,cust,ind,r,p,j,g,q,k,c
def flags(old,pub,cust,g,q,k):
    return dict(**old.flags(pub,cust,g,q,k),post_invocation_checkpoint=True,
        same_worker_historical_pair_bound=True,live_atomic_checkpoint_constructed=False,
        live_checkpoint_receipt_required_at_use=True,current_pair_cross_runner_custody_constructed=False)
def require_flags(old,pub,cust,g,q,k,x):
    need(all(n in x and type(x[n]) is type(v) and x[n]==v for n,v in flags(old,pub,cust,g,q,k).items()),"HOLD:r54_non_authority")
def parent(repo,archive,checkpoint_archive,out):
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);i=mod(repo,"r53_same_native_worker_qualification_independent")
    d=repo/P;rp=d/"receipt.json";v=read(rp);old.require_flags(pub,cust,g,q,k,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="b794afe8f0c9023520332d6579c6fe3bcf396ed6","parent_receipt_pin")
    need(v["status"]=="R53_R1_SAME_NATIVE_WORKER_RESEARCH_QUALIFICATION_INDEPENDENT_PASS" and v["run_id"]=="48766436756" and v["tested_head"]==TESTED and
        v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and
        v["independent_context_reconstructions"]==6 and v["independent_reservation_transitions"]==12 and v["independent_qualification_transitions"]==14 and
        v["prior_refusals_rederived"]==36 and v["additional_refusals"]==24 and len(v["files"])==297,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[x.filename for x in z.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==297 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_git_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=i.audit(repo,d,TESTED);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    extra=i.extra(repo,d);need(raw(extra)==(d/"r53-independent-extra.json").read_bytes() and pin(extra)==v["extra_sha256"] and extra["coordinated_local_rollback_with_old_tips_historical_only"] is True,"parent_extra")
    # R50's fixed parent verifier replays the R49 independent checkpoint certificate.
    cust.parent(repo,checkpoint_archive,out)
    ca=read(out/"r50-parent-audit.json")
    need(ca["members"]==38 and ca["exact_git_bytes"] is True and ca["retained_additional_refusals"]==34 and ca["retained_root_rollback_counterexamples"]==2,"checkpoint_parent")
    need(cust.boot()!=BOOT and cust.boot()!=cust.BOOT and os.environ["RUNNER_NAME"] not in (RUNNER,cust.RUNNER),"fresh_runner")
    put(out/"r54-parent-audit.json",dict(r53_members=297,r49_members=38,crc=True,exact_git_bytes=True,r53_archive_sha256=ZIP,
        r49_archive_sha256=cust.ZIP,parent_context_reconstructions=6,parent_reservation_transitions=12,parent_qualification_transitions=14,
        parent_refusals_rederived=36,parent_additional_refusals_rederived=24,parent_checkpoint_refusals_rederived=34,
        retained_local_rollback=True,**flags(old,pub,cust,g,q,k)))
def retained(repo,name):
    data=git(repo,"show",PIN+":"+P+"/"+name)
    need(data==(repo/P/name).read_bytes(),"HOLD:r54_fixed_source_bytes")
    return data
def fixed(repo,mode):
    need(mode in MODES,"HOLD:r54_mode")
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo)
    d="r53-"+mode+"/";rb=retained(repo,d+"reservation.jsonl");qb=retained(repo,d+"qualification.jsonl")
    rs=ind.chain(rb,"r41-reservation-journal-v1");qs=ind.chain(qb,"r48-diagnostic-qualification-journal-v1")
    need(len(rs)==7 and len(qs)==8,"fixed_pair_domain")
    xs=[json.loads(retained(repo,d+"context-%d.json"%i)) for i in range(3)]
    meter=json.loads(retained(repo,"cgroup-"+mode+".json"));sv=json.loads(retained(repo,"supervisor-anchor-"+mode+".json"))
    scope=r.domain(rs[0]["payload"]["sample"])
    need(scope["boot_id"]==BOOT==meter["boot_id"] and scope["inode"]==meter["inode"] and scope["cgroup"]==meter["cgroup"] and meter["drained"] is True and meter["exit_code"]==0 and rs[0]["payload"]["anchor"]==sv["anchor"],"fixed_native_meter")
    need(all(x["scope"]==scope and x["owner_gate_retained"] is True and x["same_confirmed_native_worker"] is True and x["qualification"]=="HOLD" and x["authority"] is False and x["execution_permission"] is False for x in xs),"fixed_native_contexts")
    need(xs[-1]["reservation_tip"]==rs[-1]["sha256"] and xs[-1]["qualification_tip"]==qs[-1]["sha256"] and [x["terminal"]["reason"] for x in xs]==list(REASONS),"fixed_native_tips")
    binding=dict(schema="r54-native-checkpoint-source-binding-v1",source_commit=PIN,source_tested_commit=TESTED,source_run_id="48766436756",source_boot=BOOT,
        mode=mode,native_scope=scope,native_anchor_sha256=pin(sv["anchor"]),native_meter_sha256=pin(meter),
        context_sha256=[pin(x) for x in xs],source_plan_pins=[x["source_plan_pin"] for x in xs],
        reservation_root=rs[0]["sha256"],qualification_root=qs[0]["sha256"],reservation=k.desc(rb),qualification=k.desc(qb),
        source_worker_drained=True,source_is_historical=True,**flags(old,pub,cust,g,q,k))
    return rb,qb,binding,pin(binding)
def pair(rb,qb,stage):
    n,m=STAGES[int(stage)]
    return b"".join(rb.splitlines(keepends=True)[:n]),b"".join(qb.splitlines(keepends=True)[:m])
def service(repo,path,mode,ident,op,stage,expected,cut):
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);rb,qb,binding,expected_id=fixed(repo,mode)
    need(ident==expected_id,"HOLD:r54_store_binding")
    s=k.store(c,r,p,j,g,q,path,ident)
    def kill(which):
        if which==cut:os.kill(os.getpid(),signal.SIGKILL)
    try:
        if op=="read":v=s.read()
        elif op=="init":v=s.init(*pair(rb,qb,stage))
        elif op=="advance":v=s.advance(expected,*pair(rb,qb,stage),cut=kill)
        elif op=="verify":v=s.verify(expected,*pair(rb,qb,stage))
        else:raise ValueError("unknown_fixed_operation")
        print(raw(dict(ok=True,pid=os.getpid(),uid=os.geteuid(),result=v)).decode(),flush=True)
    except ValueError as e:print(raw(dict(ok=False,pid=os.getpid(),uid=os.geteuid(),reason=str(e))).decode(),flush=True)
def exercise(repo,out,private,uid,gid,mode,py):
    need(os.geteuid()==0 and uid>0 and gid>0,"fixture_supervisor")
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);start=cust.meter()
    rb,qb,binding,ident=fixed(repo,mode);target=out/("r54-"+mode);target.mkdir()
    private.mkdir(mode=0o700);path=private/"pair-checkpoint.jsonl";checks=[];states=[];pids=[]
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])
    def command(op,stage=0,expected="-",cut="-"):
        return args+[str(Path(__file__).resolve()),"service",str(repo),str(path),mode,ident,op,str(stage),expected,cut]
    def decode(code,stdout,stderr):
        need(code==0,"service_exit:"+stderr.decode(errors="replace"))
        v=json.loads(stdout);need(v["uid"]==0 and v["pid"]!=os.getpid(),"separate_root_service");pids.append(v["pid"]);return v
    def request(op,stage=0,expected="-",cut="-",case=None,reason=None,killed=False):
        z=subprocess.run(command(op,stage,expected,cut),stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=30)
        if killed:need(z.returncode==-signal.SIGKILL and not z.stdout,"actual_service_sigkill");return
        v=decode(z.returncode,z.stdout,z.stderr)
        if reason is not None:
            need(v["ok"] is False and v["reason"]==reason,"wrong_refusal:"+str(v));checks.append(dict(case=case,refusal=reason));return
        need(v["ok"] is True,"unexpected_hold:"+str(v));return v["result"]
    def refused(name,fn,reason):
        try:fn()
        except ValueError as ex:need(str(ex)==reason,"wrong_refusal:"+name+":"+str(ex));checks.append(dict(case=name,refusal=reason))
        else:raise ValueError("unexpected_accept:"+name)
    a=request("init");states.append(a)
    a=request("advance",1,a["tip"]);states.append(a);before=path.read_bytes()
    request("advance",2,a["tip"],"before_append",killed=True)
    need(path.read_bytes()==before and request("read")==a,"preappend_recovery")
    request("advance",2,a["tip"],"after_fsync",killed=True)
    b=request("read");need(b["next_seq"]==3 and b["tip"]!=a["tip"] and path.read_bytes().startswith(before),"postfsync_recovery");states.append(b)
    request("advance",2,a["tip"],case=CASES[0],reason="HOLD:r49_checkpoint_tip")
    need(request("advance",2,b["tip"])==b,"idempotent")
    request("verify",1,b["tip"],case=CASES[1],reason="HOLD:r49_prefix:qualification")
    # Actual competing services on one expected tip. Only one may append.
    cmd=command("advance",3,b["tip"]);children=[]
    try:
        children=[subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE) for _ in range(2)]
        got=[]
        for child in children:
            stdout,stderr=child.communicate(timeout=30);got.append(decode(child.returncode,stdout,stderr))
    finally:
        for child in children:
            if child.poll() is None:child.kill();child.wait()
    winners=[x for x in got if x["ok"] is True];losers=[x for x in got if x["ok"] is False]
    need(len(winners)==len(losers)==1 and losers[0]["reason"]=="HOLD:r49_checkpoint_tip","actual_two_process_cas")
    checks.append(dict(case=CASES[2],refusal=losers[0]["reason"]));a=winners[0]["result"]
    need(a["next_seq"]==4 and request("read")==a,"race_single_append");states.append(a)
    request("verify",4,a["tip"],case=CASES[3],reason="HOLD:r49_uncheckpointed_suffix")
    for stage in range(4,len(STAGES)):
        a=request("advance",stage,a["tip"]);states.append(a)
    latest=a["tip"];full=path.read_bytes();verified=request("verify",9,latest)
    need(verified["qualification"]=="HOLD" and verified["authority"] is False and verified["execution_permission"] is False and sorted(x["reason"] for x in verified["snapshot"]["entries"].values())==sorted(REASONS),"historical_only")
    request("verify",8,latest,case=CASES[4],reason="HOLD:r49_prefix:reservation")
    request("advance",8,latest,case=CASES[5],reason="HOLD:r49_prefix:reservation")
    s=k.store(c,r,p,j,g,q,path,ident);b8,z8=pair(rb,qb,8)
    refused(CASES[6],lambda:s.verify(latest,rb,z8),"HOLD:r49_prefix:qualification")
    refused(CASES[7],lambda:s.verify(latest,rb[:-2]+b"X\n",qb),"HOLD:r49_prefix:reservation")
    refused(CASES[8],lambda:s.verify(latest,rb,qb[:-2]+b"X\n"),"HOLD:r49_prefix:qualification")
    refused(CASES[9],lambda:s.verify(None,rb,qb),"HOLD:r49_checkpoint_tip")
    foreign_b,foreign_q,_,_=fixed(repo,"optimized" if mode=="normal" else "normal")
    refused(CASES[10],lambda:s.verify(latest,foreign_b,foreign_q),"HOLD:r49_prefix:reservation")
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
    z=subprocess.run(args+["-c",child_code,str(path)],preexec_fn=drop,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=10)
    need(z.returncode==0 and z.stdout.decode().splitlines()==["DENIED"]*4+[str(uid)],"actual_uid_denials")
    need(path.read_bytes()==full and stat.S_IMODE(private.stat().st_mode)==0o700 and stat.S_IMODE(path.stat().st_mode)==0o600 and path.stat().st_uid==0,"private_store")
    rolled=private/"rolled.jsonl";torn=private/"torn.jsonl"
    for f,data in ((rolled,b"".join(full.splitlines(keepends=True)[:9])),(torn,full[:-1])):
        with f.open("xb") as w:w.write(data);w.flush();os.fsync(w.fileno())
        f.chmod(0o600)
    weak=k.store(c,r,p,j,g,q,rolled,ident)
    refused(CASES[11],lambda:weak.verify(latest,b8,z8),"HOLD:r49_checkpoint_tip")
    old_tip=weak.read()["tip"];historical=weak.verify(old_tip,b8,z8)
    need(historical["qualification"]=="HOLD" and historical["authority"] is False and any(x["status"]=="OPEN_DIAGNOSTIC" for x in historical["snapshot"]["entries"].values()),"joint_root_rollback_limit")
    refused(CASES[12],lambda:k.store(c,r,p,j,g,q,torn,ident).read(),"HOLD:r49_checkpoint_torn_or_domain")
    need(request("read")==a and path.read_bytes()==full and [x["case"] for x in checks]==list(CASES),"final_read_cases")
    (target/"checkpoint.jsonl").write_bytes(full);(target/"root-rollback.jsonl").write_bytes(rolled.read_bytes());(target/"torn.jsonl").write_bytes(torn.read_bytes())
    put(target/"source-binding.json",binding)
    put(target/"result.json",dict(mode=mode,store_id=ident,source_binding_sha256=pin(binding),checkpoint_sha256=h(full),latest=a,transitions=states,verified=verified,refusals=checks,
        actual_service_sigkill=2,actual_uid_denials=4,actual_two_process_cas=True,separate_service_pids=pids,root_uid=0,unprivileged_uid=uid,
        root_joint_rollback_counterexample=True,retained_external_floor_refuses_rollback=True,checkpoint_meter=cust.measured(start),**flags(old,pub,cust,g,q,k)))
    for x in target.rglob("*"):os.chown(x,uid,gid)
    os.chown(target,uid,gid)
def finish(repo,out):
    old,pub,cust,ind,r,p,j,g,q,k,c=modules(repo);r48=mod(repo,"r48_persistent_qualification_independent")
    pa=read(out/"r54-parent-audit.json");require_flags(old,pub,cust,g,q,k,pa)
    need(pa["r53_members"]==297 and pa["r49_members"]==38 and pa["exact_git_bytes"] is True,"parent_audit")
    stats={};sem=[];tips={}
    for mode in MODES:
        rb,qb,binding,ident=fixed(repo,mode);x=out/("r54-"+mode);v=read(x/"result.json");require_flags(old,pub,cust,g,q,k,v)
        cp=(x/"checkpoint.jsonl").read_bytes();es=ind.chain(cp,"r49-qualification-pair-checkpoint-v1")
        need(len(es)==len(v["transitions"])==len(STAGES) and v["store_id"]==ident and v["source_binding_sha256"]==ident and raw(binding)==(x/"source-binding.json").read_bytes() and h(cp)==v["checkpoint_sha256"],"checkpoint_binding")
        for i,e in enumerate(es):
            b,z=pair(rb,qb,i);snap=ind.expected_snapshot(r48,g,ident,b,z);state,actual=k.audit(r,p,j,g,q,ident,b"".join(raw(t) for t in es[:i+1]),b,z,e["sha256"])
            need(raw(snap)==raw(actual)==raw(e["payload"]) and raw(state)==raw(v["transitions"][i]),"checkpoint_reconstruction")
        need(raw(state)==raw(v["latest"]) and raw(actual)==raw(v["verified"]["snapshot"]) and v["verified"]["checkpoint_tip"]==state["tip"],"final_verification")
        need((x/"root-rollback.jsonl").read_bytes()==b"".join(raw(e) for e in es[:9]) and (x/"torn.jsonl").read_bytes()==cp[:-1],"rollback_bytes")
        need(v["actual_service_sigkill"]==2 and v["actual_uid_denials"]==4 and v["actual_two_process_cas"] is True and v["root_uid"]==0 and v["unprivileged_uid"]>0 and len(set(v["separate_service_pids"]))>=2 and [y["case"] for y in v["refusals"]]==list(CASES) and v["root_joint_rollback_counterexample"] is True and v["retained_external_floor_refuses_rollback"] is True,"test_domain")
        m=v["checkpoint_meter"];need(0<m["cpu_usec"]<=180000000 and 0<m["elapsed_ns"]<=240000000000,"budget")
        stats[mode]=dict(checkpoint_records=10,refusals=len(CASES),actual_service_sigkill=2,actual_uid_denials=4,actual_competing_writer_races=1,cpu_usec=m["cpu_usec"],elapsed_ns=m["elapsed_ns"])
        sem.append(v["refusals"]);tips[mode]=state["tip"]
    need(sem[0]==sem[1],"mode_semantics")
    put(out/"r54-result.json",dict(status="R54_R1_SAME_NATIVE_QUALIFICATION_CHECKPOINT_SANDBOX_PASS",independent_runner_certified=False,parent_r53_members=297,parent_r49_members=38,
        checkpoint_reconstructions=20,refusal_count=26,actual_service_sigkill=4,actual_uid_denials=8,actual_competing_writer_races=2,
        retained_root_rollback_counterexamples=2,source_native_boot=BOOT,checkpoint_runner_boot=cust.boot(),source_native_worker_already_drained=True,
        current_native_worker_rerun=False,mode_stats=stats,checkpoint_tips=tips,**flags(old,pub,cust,g,q,k)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="service":service(Path(sys.argv[2]),Path(sys.argv[3]),*sys.argv[4:])
    elif op=="exercise":exercise(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
