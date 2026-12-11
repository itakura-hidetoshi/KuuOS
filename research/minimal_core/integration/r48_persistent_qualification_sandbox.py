"""R48: retained R47 evidence and live non-effect revocation/cold recovery.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,subprocess,sys,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-condition-gate-r47-r3-independent-48745949476-1"
PIN="483143e692eb8f7c883bd0c5807301552cfbd465"
TESTED="82035d2941a8c0667c44365b3595cfd0e2763130"
BOOT="47beb1b2-14fc-4abb-a532-4d8e864bb350"
RUNNER="GitHub Actions 1000448180"
ZIP="bddbc87089e86add01fa25b0cf761ed2271edf78b245453a56230780bd8da989"
MAIN="051805f849ebfbcad05ee7b27af064a0438dbda7"
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/(DIR+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*a):return subprocess.check_output(["git","-C",str(repo),*a])
def modules(repo):
    return tuple(mod(repo,n) for n in ("r41_scoped_reservation_journal","r40_scoped_resource_policy","r39_native_condition_join","r47_scoped_condition_gate","r48_persistent_qualification"))
def parent(repo,archive,out):
    old=mod(repo,"r47_condition_gate_independent");g,*_=old.modules(repo);d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(g,v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="cb6836b8a70f197389fff8570dd5db29eb4f69fa","parent_receipt_pin")
    need(v["status"]=="R47_R3_SCOPED_CONDITION_GATE_INDEPENDENT_PASS" and v["run_id"]=="48745949476" and v["tested_head"]==TESTED and v["runner"]==RUNNER and v["independent_boot"]==BOOT and v["independent_runner_certified"] is True and v["additional_refusals"]==22 and v["independent_assessments"]==6 and len(v["files"])==19,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_archive_digest")
    with zipfile.ZipFile(archive) as z:
        names=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(names)==len(set(names))==19 and set(names)==set(v["files"]) and z.testzip() is None,"parent_archive_domain")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(names)|{"receipt.json"},"parent_git_domain")
        for n in names:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(repo,d);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_reconstruction")
    x=old.extra(repo,d);need(raw(x)==(d/"r47-independent-extra.json").read_bytes(),"parent_counterexample_reconstruction")
    need(len(x["diagnostic_window_limitations"])==2 and all(z["short_window_expired"] is True and z["other_anchored_window_matched"] is True and z["global_irrevocable_window_revocation"] is False for z in x["diagnostic_window_limitations"]),"parent_obstruction")
    put(out/"r48-parent-audit.json",dict(parent_members=19,crc=True,exact_git_bytes=True,archive_sha256=ZIP,retained_additional_refusals=22,retained_window_counterexamples=2,boot=BOOT,authority=False,execution_permission=False))
def refuse(fn,reason,checks):
    try:fn()
    except ValueError as e:need(str(e)==reason,"wrong_refusal:"+reason+":"+str(e));checks.append(reason)
    else:raise ValueError("unexpected_accept:"+reason)
def recover(repo,rpath,qpath,rt,qt):
    r,p,j,g,q=modules(repo)
    def no_sample():raise ValueError("unexpected_recovery_sample")
    return q.Journal(qpath,r,r.Journal(rpath,p,j,no_sample),g).recover(rt,qt)
def worker(repo,out,mode,anchor_json):
    r,p,j,g,q=modules(repo);old=mod(repo,"r41_scoped_reservation_sandbox")
    a=json.loads(anchor_json);need(raw(a).decode()==anchor_json,"anchor")
    d=out/("r48-"+mode);d.mkdir()
    child=subprocess.Popen([sys.executable,"-I","-B","-c",old.CHILD],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
    samples=[];checks=[];results=[];cold=[]
    try:
        need(child.stdout.readline().strip()=="READY","ready")
        def sample():
            need(child.poll() is None,"HOLD:inactive_fixture_worker")
            s=j.sample(child.pid);j.check_sample(s);need(child.poll() is None and s["worker_identity"]["pid"]==child.pid,"HOLD:inactive_fixture_worker")
            samples.append(s);return s
        res=r.Journal(d/"reservation.jsonl",p,j,sample);rt=res.create(a)
        qual=q.Journal(d/"qualification.jsonl",r,res,g);qt=qual.create(rt)
        def reserve(c=2000000,w=5000000000):
            nonlocal rt
            rt,v=res.apply(rt,dict(kind="reserve",demand=r.amount(c,w)));return v["id"]
        def close(i):
            nonlocal rt
            rt,_=res.apply(rt,dict(kind="cancel",id=i))
        def op(k,i,**kw):
            nonlocal qt
            qt,v=qual.apply(rt,qt,dict(kind=k,id=i,**kw));results.append(v);return v
        def rejected(k,i,reason,**kw):
            before=(qual.path.read_bytes(),res.path.read_bytes(),len(samples))
            refuse(lambda:qual.apply(rt,qt,dict(kind=k,id=i,**kw)),reason,checks)
            need(before==(qual.path.read_bytes(),res.path.read_bytes(),len(samples)),"refusal_mutated")
        def reopened():
            args=[sys.executable,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"recover",str(repo),str(res.path),str(qual.path),rt,qt]
            x=json.loads(subprocess.check_output(args));need(raw(x)==raw(qual.recover(rt,qt)),"cold_recovery")
            need(x["status"]=="HISTORICAL_STATE_ONLY" and x["qualification"]=="HOLD","cold_not_live")
            cold.append(dict(reservation_tip=rt,qualification_tip=qt,state_sha256=q.pin(x),separate_process=True))
            return x
        i=reserve();origin=res.recover(rt);long=g.window(r,origin,2000000000)
        v=op("issue",i,window_ns=500000000);need(v["persistent_status"]=="OPEN_DIAGNOSTIC","issue_positive")
        v=op("assess",i);need(v["persistent_status"]=="OPEN_DIAGNOSTIC","fresh_positive")
        expiry=qual.recover(rt,qt)["state"]["entries"][i]["window"]["expires_ns"]
        while time.clock_gettime_ns(time.CLOCK_BOOTTIME)<=expiry+1000000:time.sleep(.005)
        previous=qt;v=op("assess",i);need(v["reason"]=="EXPIRED","actual_expiry")
        sample_expired=samples[-1];long_result=g.evaluate(r,p,j,res.recover(rt),long,sample_expired)
        need(long_result["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT","r47_counterexample_live")
        rejected("issue",i,"HOLD:r48_already_registered",window_ns=2000000000)
        rejected("assess",i,"HOLD:r48_terminal")
        need(reopened()["state"]["entries"][i]["reason"]=="EXPIRED","expiry_recovered")
        refuse(lambda:qual.recover(rt,previous),"HOLD:r48_tip_mismatch",checks)
        close(i)
        i2=reserve();need(op("issue",i2,window_ns=2000000000)["persistent_status"]=="OPEN_DIAGNOSTIC","second_issue")
        prior=qt;need(op("revoke",i2)["reason"]=="EXPLICIT_REVOCATION","revoke")
        need(res.recover(rt)["state"]["active"]["id"]==i2,"revoke_does_not_mutate_r41")
        rejected("issue",i2,"HOLD:r48_already_registered",window_ns=2000000000)
        rejected("assess",i2,"HOLD:r48_terminal")
        need(reopened()["state"]["entries"][i2]["reason"]=="EXPLICIT_REVOCATION","revocation_recovered")
        # Real child killed after full fsync or a torn append, on isolated copies.
        lines=qual.path.read_bytes().splitlines(keepends=True);prefix=b"".join(lines[:-1]);record=lines[-1]
        for name,amount,sync,expect,reason in (("rollback",0,False,qt,"HOLD:r48_tip_mismatch"),("torn",len(record)//2,True,qt,"HOLD:r48_torn_or_size"),("lost_ack",len(record),True,prior,"HOLD:r48_tip_mismatch")):
            cp=d/("crash-"+name+".jsonl");old.crash_copy(cp,prefix,record,amount,sync);os.chmod(cp,0o600)
            cq=q.Journal(cp,r,res,g);refuse(lambda:cq.recover(rt,expect),reason,checks)
            if name=="lost_ack":need(cq.recover(rt,qt)["state"]["entries"][i2]["reason"]=="EXPLICIT_REVOCATION","fsynced_revocation")
        oldrt=rt;close(i2)
        refuse(lambda:qual.recover(oldrt,qt),"HOLD:tip_mismatch",checks)
        i3=reserve();need(op("issue",i3,window_ns=2000000000)["persistent_status"]=="OPEN_DIAGNOSTIC","third_issue")
        close(i3);need(op("assess",i3)["reason"]=="RESERVATION_CLOSED","reservation_closed")
        rejected("assess",i3,"HOLD:r48_terminal")
        i4=reserve(c=180000);need(op("issue",i4,window_ns=2000000000)["persistent_status"]=="OPEN_DIAGNOSTIC","fourth_issue")
        for _ in range(4):
            child.stdin.write("WORK\n");child.stdin.flush();need(child.stdout.readline().strip()=="DONE","work")
        v=op("assess",i4);need(v["reason"]=="EXHAUSTED","actual_exhaustion")
        rejected("issue",i4,"HOLD:r48_already_registered",window_ns=2000000000)
        need(reopened()["state"]["entries"][i4]["reason"]=="EXHAUSTED","exhaustion_recovered")
        rt,_=res.apply(rt,dict(kind="settle",id=i4))
        state=qual.recover(rt,qt);need(len(state["state"]["entries"])==4 and all(z["status"]=="TERMINAL" for z in state["state"]["entries"].values()),"all_terminal")
        child.stdin.write("STOP\n");child.stdin.flush();need(child.wait(timeout=10)==0,"child_exit")
        put(d/"samples.json",samples)
        put(d/"result.json",dict(mode=mode,reservation_tip=rt,qualification_tip=qt,scope=r.domain(samples[0]),anchor=a,
            results=results,checks=checks,cold_recoveries=cold,expired_long_counterexample=dict(window=long,sample=sample_expired,result=long_result),
            reservation_sha256=h(res.path.read_bytes()),qualification_sha256=h(qual.path.read_bytes()),terminal_state=state,
            actual_crash_copies=True,**q.flags(g)))
    finally:
        if child.poll() is None:child.kill();child.wait()
def measure(repo,out,uid,gid,mode,home,py):
    p=mod(repo,"r40_scoped_resource_policy");m=mod(repo,"r37_whole_worker_observation")
    a=p.anchor();args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(out),mode,raw(a).decode()]
    t=m.observation(uid,gid,args,str(repo),home,dict(cpu_usec=180000000,wall_ns=240000000000))
    t.update(anchor=a,after=p.stamp(),mode=mode,invocation_sha256=h(raw(args)))
    f=out/("r48-cgroup-"+mode+".json");put(f,t);os.chown(f,uid,gid)
    need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["refusal"] is None,"meter_hold")
def finish(repo,out):
    r,p,j,g,q=modules(repo);parent_audit=read(out/"r48-parent-audit.json")
    need(parent_audit["parent_members"]==19 and parent_audit["exact_git_bytes"] is True,"parent_audit")
    stats={};sem=[];boots=set()
    for mode in ("normal","optimized"):
        d=out/("r48-"+mode);v=read(d/"result.json");t=read(out/("r48-cgroup-"+mode+".json"));s=v["scope"];samples=read(d/"samples.json")
        need(all(k in v and type(v[k]) is type(x) and v[k]==x for k,x in q.flags(g).items()),"non_authority")
        need(s["boot_id"]==t["boot_id"]==v["anchor"]["start"]["boot_id"]==t["after"]["boot_id"] and s["cgroup"]==t["cgroup"] and s["inode"]==t["inode"] and all(s["root_identity"][k]==t["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and v["anchor"]==t["anchor"],"scope_meter")
        boots.add(t["boot_id"]);need(t["boot_id"]!=BOOT and t["result"]=="OBSERVED_RESEARCH_ONLY" and t["drained"] is True and t["exit_code"]==0 and t["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        cpu=t["cpu_delta"]["usage_usec"];elapsed=t["after"]["boot_after_ns"]-t["anchor"]["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"budget")
        for i,x in enumerate(samples):
            j.check_sample(x);need(r.domain(x)==s and x["cpu"]["usage_usec"]<=t["end_cpu"]["usage_usec"] and t["anchor"]["start"]["boot_after_ns"]<=x["boot_before_ns"]<=x["boot_after_ns"]<=t["after"]["boot_before_ns"],"sample_domain")
            if i:need(samples[i-1]["boot_after_ns"]<=x["boot_before_ns"] and all(samples[i-1]["cpu"][k]<=x["cpu"][k] for k in x["cpu"]),"sample_monotone")
        b=(d/"reservation.jsonl").read_bytes();z=(d/"qualification.jsonl").read_bytes()
        need(h(b)==v["reservation_sha256"] and h(z)==v["qualification_sha256"],"journal_bytes")
        src=q.source(r,p,j,b,v["reservation_tip"]);st=q.replay(r,p,j,g,src,z,v["qualification_tip"])
        need(raw(st)==raw(v["terminal_state"]) and len(st["state"]["entries"])==4 and sorted(x["reason"] for x in st["state"]["entries"].values())==["EXHAUSTED","EXPIRED","EXPLICIT_REVOCATION","RESERVATION_CLOSED"],"terminal_replay")
        ev=[json.loads(x) for x in z.splitlines()][1:]
        need([e["payload"]["result"] for e in ev]==v["results"] and all(e["payload"]["sample"] is None or e["payload"]["sample"] in samples for e in ev),"event_bindings")
        for c in v["cold_recoveries"]:
            qprefix=b"".join(raw(e) for e in [json.loads(x) for x in z.splitlines()][:next(i+1 for i,x in enumerate(z.splitlines()) if json.loads(x)["sha256"]==c["qualification_tip"])])
            n=src["index"][c["reservation_tip"]][0];rp=b"".join(b.splitlines(keepends=True)[:n+1])
            old=q.replay(r,p,j,g,q.source(r,p,j,rp,c["reservation_tip"]),qprefix,c["qualification_tip"])
            need(q.pin(old)==c["state_sha256"] and c["separate_process"] is True,"cold_reconstruction")
        need(len(v["cold_recoveries"])==3 and len(v["checks"])==11 and len(v["results"])==9,"test_domain")
        sem.append(dict(refusals=v["checks"],states=[(x["persistent_status"],x["reason"]) for x in v["results"]]))
        stats[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,records=len(ev)+1,terminal_states=4,cold_recoveries=3,refusals=len(v["checks"]),samples=len(samples))
    need(len(boots)==1 and sem[0]==sem[1],"mode_semantics")
    put(out/"r48-result.json",dict(status="R48_R1_PERSISTENT_QUALIFICATION_SANDBOX_PASS",source_main=MAIN,
        parent_members_rehashed=19,parent_counterexamples_retained=2,mode_stats=stats,independent_runner_certified=False,
        actual_native_worker_qualification=False,**q.flags(g)))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:4]),*sys.argv[4:])
    elif op=="measure":measure(*map(Path,sys.argv[2:4]),int(sys.argv[4]),int(sys.argv[5]),*sys.argv[6:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    elif op=="recover":print(raw(recover(*map(Path,sys.argv[2:5]),*sys.argv[5:])).decode(),end="")
    else:raise SystemExit("unknown operation")
