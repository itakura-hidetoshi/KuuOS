"""R42 Sandbox: live non-effect cgroup and actual transaction SIGKILL.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,signal,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-reservation-r41-independent-48703925414-1"
PIN="d956ba7ecdfb7ac71d7e6b140a61caf2bb4a1f66"
BOOT="4309230d-d4af-495d-9d95-2fba16387433"
ZIP="febff0ac04085f30972f9afef6d6f2ab103fc45fc69e84600f4c86b22ca406a9"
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
    old=mod(repo,"r41_scoped_reservation_independent");d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="3d285e4755103b938ccc37621794f4fc05b4bc7a","parent_pin")
    need(v["status"]=="R41_R1_SCOPED_RESERVATION_JOURNAL_INDEPENDENT_PASS" and v["independent_runner_certified"] is True and v["tested_head"]=="898717fa53fbc66cd80f977088763ade09421e90" and v["run_id"]=="48703925414" and v["runner"]=="GitHub Actions 1000448098" and v["independent_boot"]==BOOT and v["additional_reforged_chain_refusals"]==16 and v["independent_arithmetic_transitions"]==14,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(v["files"])==26 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_zip")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_arithmetic")
    # Extra R41 test creates temporary files; use a separate output copy, not retained evidence.
    import tempfile,shutil
    with tempfile.TemporaryDirectory(dir=out) as temp:
        target=Path(temp)/"parent";shutil.copytree(d,target)
        tests=old.extra(repo,target);need(raw(tests)==(d/"r41-independent-extra.json").read_bytes(),"parent_extra")
    put(out/"r42-parent-audit.json",dict(members=26,crc=True,exact_git_bytes=True,parent_sha256=ZIP,arithmetic=14,reforged_refusals=16,boot=BOOT,authority=False,execution_permission=False))
def refuse(fn,reason,checks):
    try:fn()
    except ValueError as e:need(str(e)==reason,"wrong_refusal:"+str(e));checks.append(reason)
    else:raise ValueError("unexpected_success:"+reason)
def crash(w,checkpoint,tip,op,stage,sample):
    # Child owns locks, root process supplies a fresh real sample on request.
    rr,rw=os.pipe();sr,sw=os.pipe()
    pid=os.fork()
    if pid==0:
        os.close(rr);os.close(sw)
        try:
            def rpc():
                os.write(rw,b"S")
                with os.fdopen(os.dup(sr),"rb") as f:return json.loads(f.readline())
            w.journal.sample=rpc
            def cut(k):
                if k==stage:os.kill(os.getpid(),signal.SIGKILL)
            if stage=="torn_journal":
                def partial(fd,b):
                    data=b[:len(b)//2]
                    while data:
                        n=os.write(fd,data);data=data[n:]
                    os.fsync(fd);os.kill(os.getpid(),signal.SIGKILL)
                w._write_journal=partial
            w.apply(checkpoint,tip,op,cut)
        except BaseException as e:
            print("R42 crash fixture unexpected",repr(e),file=sys.stderr,flush=True)
        os._exit(99)
    os.close(rw);os.close(sr)
    try:
        need(os.read(rr,1)==b"S","sample_rpc")
        b=raw(sample())
        while b:
            n=os.write(sw,b);b=b[n:]
    finally:os.close(rr);os.close(sw)
    _,status=os.waitpid(pid,0)
    need(os.WIFSIGNALED(status) and os.WTERMSIG(status)==signal.SIGKILL,"actual_sigkill:"+stage)
def worker(repo,out,mode,anchor_json):
    p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");r=mod(repo,"r41_scoped_reservation_journal");wmod=mod(repo,"r42_witnessed_reservation_commit");old=mod(repo,"r41_scoped_reservation_sandbox")
    a=json.loads(anchor_json);need(raw(a).decode()==anchor_json,"anchor")
    d=out/("r42-"+mode);d.mkdir();(d/"journal").mkdir();(d/"witness").mkdir()
    child=subprocess.Popen([sys.executable,"-I","-B","-c",old.CHILD],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
    samples=[];checks=[];cases=[]
    try:
        need(child.stdout.readline().strip()=="READY","ready")
        def sample():
            need(child.poll() is None,"HOLD:inactive_fixture_worker")
            s=j.sample(child.pid);j.check_sample(s);need(child.poll() is None and s["worker_identity"]["pid"]==child.pid,"HOLD:inactive_fixture_worker")
            samples.append(s);return s
        journal=r.Journal(d/"journal"/"ledger.jsonl",p,j,sample);gen=journal.create(a)
        w=wmod.Witness(d/"witness"/"witness.jsonl",journal).bind(r);root=w.create(gen)
        reserve=dict(kind="reserve",demand=r.amount(2000000,5000000000))
        def snap():return (journal.path.read_bytes(),w.path.read_bytes())
        def inspect(cp=root):
            before=snap();count=len(samples);v=w.inspect(cp);need(snap()==before and len(samples)==count,"inspect_effect");return v
        def checkpoint(label):
            b,c=snap();(d/(label+"-journal.jsonl")).write_bytes(b);(d/(label+"-witness.jsonl")).write_bytes(c)
        def resolve(v):
            count=len(samples);result=w.resolve(root,v["witness_tip"]);need(len(samples)==count,"recovery_sampled");return result
        checkpoint("genesis")
        v,res=w.apply(root,root,reserve);need(v["status"]=="MATCHED" and v["historical_active"],"normal_reserve")
        v,_=w.apply(root,v["witness_tip"],dict(kind="cancel",id=res["id"]));need(not v["historical_active"],"normal_cancel")
        checkpoint("normal");tip=v["witness_tip"]
        before=snap();crash(w,root,tip,reserve,"before_prepare",sample);v=inspect();need(snap()==before and v["status"]=="MATCHED" and v["witness_tip"]==tip,"before_prepare")
        cases.append(dict(stage="before_prepare",status=v["status"],resolution="NONE"))
        crash(w,root,tip,reserve,"after_prepare",sample);v=inspect();checkpoint("prepared_no_append")
        need(v["status"]=="PREPARED_NO_APPEND","prepared_no_append")
        refuse(lambda:w.apply(root,v["witness_tip"],reserve),"HOLD:pending_resolution",checks)
        v=resolve(v);need(v["aborts"]==1 and not v["historical_active"],"abort")
        cases.append(dict(stage="after_prepare",status="PREPARED_NO_APPEND",resolution="ABORT"));checkpoint("aborted")
        crash(w,root,v["witness_tip"],reserve,"after_journal",sample);v=inspect();checkpoint("prepared_exact_append")
        need(v["status"]=="PREPARED_EXACT_APPEND" and not v["historical_active"],"exact_append_pending")
        v=resolve(v);need(v["historical_active"] and v["commits"]==3,"recovered_commit")
        cases.append(dict(stage="after_journal",status="PREPARED_EXACT_APPEND",resolution="RECOVER_COMMIT"));checkpoint("recovered")
        active=journal.recover(v["committed"]["tip"])["state"]["active"]
        v,_=w.apply(root,v["witness_tip"],dict(kind="cancel",id=active["id"]))
        oldtip=v["witness_tip"]
        crash(w,root,oldtip,reserve,"after_commit",sample);v=inspect(oldtip);checkpoint("committed_lost_response")
        need(v["status"]=="MATCHED" and v["historical_active"] and v["witness_tip"]!=oldtip,"lost_response")
        refuse(lambda:w.apply(root,oldtip,reserve),"HOLD:witness_cas",checks)
        cases.append(dict(stage="after_commit",status="MATCHED",resolution="READ_EXISTING_COMMIT"))
        active=journal.recover(v["committed"]["tip"])["state"]["active"]
        v,_=w.apply(root,v["witness_tip"],dict(kind="cancel",id=active["id"]))
        latest=v["witness_tip"];checkpoint("clean")
        # Independent checkpoint protects against rollback of both stores.
        gb=(d/"genesis-journal.jsonl").read_bytes();gw=(d/"genesis-witness.jsonl").read_bytes()
        refuse(lambda:wmod.witness_state(r,p,j,gw,gb,latest),"HOLD:checkpoint_missing",checks)
        weak=wmod.witness_state(r,p,j,gw,gb,root);need(weak["status"]=="MATCHED","old_checkpoint_limitation")
        refuse(lambda:wmod.witness_state(r,p,j,gw,journal.path.read_bytes(),root),"HOLD:unwitnessed_suffix",checks)
        refuse(lambda:wmod.witness_state(r,p,j,w.path.read_bytes(),gb,root),"HOLD:committed_prefix_missing",checks)
        refuse(lambda:wmod.witness_state(r,p,j,w.path.read_bytes()[:-1],journal.path.read_bytes(),root),"HOLD:witness_torn",checks)
        crash(w,root,latest,reserve,"torn_journal",sample);v=inspect();checkpoint("torn")
        need(v["status"]=="PREPARED_TORN_APPEND","torn")
        before=snap();refuse(lambda:w.resolve(root,v["witness_tip"]),"HOLD:unresolvable",checks)
        refuse(lambda:w.apply(root,v["witness_tip"],reserve),"HOLD:pending_resolution",checks)
        need(snap()==before,"torn_no_repair")
        cases.append(dict(stage="torn_journal",status=v["status"],resolution="HOLD"))
        child.stdin.write("STOP\n");child.stdin.flush();need(child.wait(timeout=10)==0,"child_exit")
        # A cold historical inspection is possible with a sampler that always refuses.
        def no_sample():raise ValueError("HOLD:no_current_sample")
        journal.sample=no_sample;need(raw(w.inspect(root))==raw(v),"cold_inspection")
        put(d/"result.json",dict(mode=mode,root_checkpoint=root,latest_clean_checkpoint=latest,final=v,cases=cases,refusals=checks,
            actual_sigkill=5,sample_count=len(samples),same_host_separate_logs=True,old_checkpoint_joint_rollback_not_detectable=True,
            journal_sha256=h(before[0]),witness_sha256=h(before[1]),scope=r.domain(samples[0]),anchor=a,**wmod.FLAGS))
        put(d/"samples.json",samples)
    finally:
        if child.poll() is None:child.kill();child.wait()
def measure(repo,out,uid,gid,mode,home,py):
    p=mod(repo,"r40_scoped_resource_policy");m=mod(repo,"r37_whole_worker_observation")
    a=p.anchor();args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(out),mode,raw(a).decode()]
    t=m.observation(uid,gid,args,str(repo),home,dict(cpu_usec=180000000,wall_ns=240000000000))
    t.update(anchor=a,after=p.stamp(),mode=mode,invocation_sha256=h(raw(args)))
    q=out/("r42-cgroup-"+mode+".json");put(q,t);os.chown(q,uid,gid)
    need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["refusal"] is None,"meter_hold")
def finish(repo,out):
    r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");w=mod(repo,"r42_witnessed_reservation_commit")
    parent=read(out/"r42-parent-audit.json");need(parent["members"]==26 and parent["exact_git_bytes"] is True,"parent")
    stats={};sem=[];boots=set()
    for mode in ("normal","optimized"):
        d=out/("r42-"+mode);v=read(d/"result.json");t=read(out/("r42-cgroup-"+mode+".json"));samples=read(d/"samples.json")
        need(all(type(v[k]) is type(val) and v[k]==val for k,val in w.FLAGS.items()),"non_authority")
        need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["drained"] is True and t["exit_code"]==0 and t["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        s=v["scope"];need(s["boot_id"]==t["boot_id"]==v["anchor"]["start"]["boot_id"]==t["after"]["boot_id"] and s["cgroup"]==t["cgroup"] and s["inode"]==t["inode"] and all(s["root_identity"][k]==t["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and v["anchor"]==t["anchor"],"scope")
        boots.add(t["boot_id"]);need(t["boot_id"]!=BOOT and t["cpu_delta"]["usage_usec"]<=180000000 and t["after"]["boot_after_ns"]-t["anchor"]["start"]["boot_before_ns"]<=240000000000,"budget")
        need(len(samples)==v["sample_count"] and all(r.domain(x)==s and x["cpu"]["usage_usec"]<=t["end_cpu"]["usage_usec"] for x in samples),"samples")
        b=(d/"journal"/"ledger.jsonl").read_bytes();z=(d/"witness"/"witness.jsonl").read_bytes();need(h(b)==v["journal_sha256"] and h(z)==v["witness_sha256"],"final_bytes")
        final=w.witness_state(r,p,j,z,b,v["root_checkpoint"]);need(raw(final)==raw(v["final"]) and final["status"]=="PREPARED_TORN_APPEND" and final["commits"]==6 and final["aborts"]==1,"final_replay")
        names={"genesis":"MATCHED","normal":"MATCHED","prepared_no_append":"PREPARED_NO_APPEND","aborted":"MATCHED","prepared_exact_append":"PREPARED_EXACT_APPEND","recovered":"MATCHED","committed_lost_response":"MATCHED","clean":"MATCHED","torn":"PREPARED_TORN_APPEND"}
        for label,status in names.items():
            x=w.witness_state(r,p,j,(d/(label+"-witness.jsonl")).read_bytes(),(d/(label+"-journal.jsonl")).read_bytes(),v["root_checkpoint"]);need(x["status"]==status,"snapshot:"+label)
        need(v["actual_sigkill"]==5 and len(v["refusals"])==8 and len(v["cases"])==5 and v["old_checkpoint_joint_rollback_not_detectable"] is True,"test_domain")
        sem.append((v["cases"],v["refusals"]))
        stats[mode]=dict(cpu_usec=t["cpu_delta"]["usage_usec"],elapsed_upper_ns=t["after"]["boot_after_ns"]-t["anchor"]["start"]["boot_before_ns"],actual_sigkill=5,refusals=8,snapshots=9,commits=6,aborts=1,samples=len(samples))
    need(len(boots)==1 and sem[0]==sem[1],"mode_semantics")
    put(out/"r42-result.json",dict(status="R42_R1_WITNESSED_RESERVATION_COMMIT_SANDBOX_PASS",parent_members_rehashed=26,mode_stats=stats,independent_runner_certified=False,fixture_only=True,append_only=True,same_host_separate_logs=True,independent_failure_domains=False,external_checkpoint_required=True,old_checkpoint_joint_rollback_not_detectable=True,**w.FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:4]),*sys.argv[4:])
    elif op=="measure":measure(*map(Path,sys.argv[2:4]),int(sys.argv[4]),int(sys.argv[5]),*sys.argv[6:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
