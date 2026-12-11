"""R41 R1 non-effect live cgroup fixture and durable ledger Sandbox.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,signal,subprocess,sys,threading,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
PARENT="f1f5c84fc1fe08a97852b5a314e1ec074563343c"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-resource-policy-r40-r4-independent-r2-48701904561-1"
BOOT="0325204c-ba17-4de0-9b0c-eb249e05c26e"
DIGEST="99438e78fe339745848c280310a00f4c6a3be080b6d09bbc01c4ed8d02a3b645"
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def mod(repo,name):
    path=repo/(DIR+name+".py");spec=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def parent(repo,archive,out):
    old=mod(repo,"r40_native_resource_policy_independent_r4_r2")
    d=repo/P;rp=d/"receipt.json";r=read(rp)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="d9765240ccb8c9328d9b43e1de89f0e6218c97d4","r41_parent_receipt_pin")
    old.flags(r)
    need(r["status"]=="R40_R4_SCOPED_RESOURCE_HEADROOM_INDEPENDENT_PASS" and r["independent_runner_certified"] is True and r["tested_head"]=="4208221e8206d9dbfb8a26415dac7fbb6bd53b38" and r["run_id"]=="48701904561" and r["runner"]=="GitHub Actions 1000448094" and r["independent_boot"]==BOOT and r["prior_independent_failure_retained"] is True and r["parent_exact_git_bytes"] is True and r["independent_arithmetic_evaluations"]==48,"r41_parent_scope")
    need(h(archive.read_bytes())==DIGEST,"r41_parent_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(r["files"])==270 and set(ns)==set(r["files"]) and z.testzip() is None,"r41_parent_zip")
        need({p.relative_to(d).as_posix() for p in d.rglob("*") if p.is_file()}==set(ns)|{"receipt.json"},"r41_parent_disk")
        for n in ns:
            b=z.read(n);need(h(b)==r["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PARENT+":"+P+"/"+n),"r41_parent_member:"+n)
    v=old.audit(d);need(v["boot"]==BOOT and v["modes"]==r["independent_mode_stats"],"r41_parent_rederive")
    extra=old.extra(repo,d);need(raw(extra)==(d/"r40-independent-additional-tests.json").read_bytes(),"r41_parent_extra_rederive")
    need(read(d/"r40-independent-r1-obstruction.json")["prior_run_remains_failed"] is True,"r41_prior_failure")
    put(out/"r41-parent-audit.json",dict(parent_commit=PARENT,parent_archive_sha256=DIGEST,members=270,crc=True,exact_git_bytes=True,prior_failure_retained=True,independent_arithmetic_rederived=48,additional_tests_rederived=True,boot=BOOT,authority=False,execution_permission=False))
CHILD="""import hashlib,sys,time
print('READY',flush=True)
for line in sys.stdin:
 if line.strip()=='STOP':break
 if line.strip()!='WORK':raise ValueError('fixture command')
 end=time.process_time_ns()+60000000
 x=b'research-only'
 while time.process_time_ns()<end:x=hashlib.sha256(x).digest()
 print('DONE',flush=True)
"""
def refuse(fn,reason,checks):
    try:fn()
    except ValueError as e:need(reason in str(e),"wrong_refusal:"+str(e));checks.append(reason)
    else:raise ValueError("unexpected_success:"+reason)
def crash_copy(q,prefix,record,amount,sync):
    with q.open("xb") as f:f.write(prefix);f.flush();os.fsync(f.fileno())
    pid=os.fork()
    if pid==0:
        fd=os.open(q,os.O_WRONLY|os.O_APPEND|os.O_NOFOLLOW)
        if amount:
            data=record[:amount]
            while data:
                n=os.write(fd,data);data=data[n:]
        if sync:os.fsync(fd)
        os.kill(os.getpid(),signal.SIGKILL)
        os._exit(99)
    _,st=os.waitpid(pid,0);need(os.WIFSIGNALED(st) and os.WTERMSIG(st)==signal.SIGKILL,"crash_fixture_status")
def worker(repo,out,mode,anchor_json):
    p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");r=mod(repo,"r41_scoped_reservation_journal")
    a=json.loads(anchor_json);need(raw(a).decode()==anchor_json,"anchor_bytes")
    d=out/("r41-"+mode);d.mkdir()
    child=subprocess.Popen([sys.executable,"-I","-B","-c",CHILD],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
    checks=[];attempts=[];samples=[]
    try:
        need(child.stdout.readline().strip()=="READY","fixture_ready")
        def sample():
            need(child.poll() is None,"HOLD:inactive_fixture_worker")
            s=j.sample(child.pid);j.check_sample(s)
            need(child.poll() is None and s["worker_identity"]["pid"]==child.pid,"HOLD:inactive_fixture_worker")
            samples.append(s);return s
        def work():
            child.stdin.write("WORK\n");child.stdin.flush();need(child.stdout.readline().strip()=="DONE","fixture_work")
        journal=r.Journal(d/"journal.jsonl",p,j,sample);tip=journal.create(a)
        genesis=tip;genesis_bytes=journal.path.read_bytes()
        barrier=threading.Barrier(3);answers=[];errors=[]
        def contender():
            try:
                barrier.wait(timeout=10)
                answers.append(journal.apply(genesis,dict(kind="reserve",demand=r.amount(2000000,5000000000))))
            except BaseException as e:errors.append(str(e))
        threads=[threading.Thread(target=contender) for _ in range(2)]
        for t in threads:t.start()
        barrier.wait(timeout=10)
        for t in threads:t.join(10)
        need(all(not t.is_alive() for t in threads) and len(answers)==len(errors)==1 and errors==["HOLD:tip_mismatch"],"exclusive_race")
        tip,res=answers[0];rid=res["id"];attempts.append(res)
        before=journal.path.read_bytes()
        refuse(lambda:journal.apply(tip,dict(kind="reserve",demand=r.amount(1,1))),"HOLD:exclusive_busy",checks)
        refuse(lambda:journal.apply(tip,dict(kind="cancel",id="wrong")),"HOLD:reservation_identity",checks)
        need(journal.path.read_bytes()==before,"refused_append")
        work();tip,obs=journal.apply(tip,dict(kind="observe",id=rid));attempts.append(obs)
        need(obs["accounting"]["consumed_group_delta"]["cpu_usec"]>0 and not obs["overrun_latched"],"observed_consumption")
        tip,cancel=journal.apply(tip,dict(kind="cancel",id=rid));attempts.append(cancel)
        need(cancel["released"]==cancel["accounting"]["unused"] and cancel["accounting"]["consumed_group_delta"]["cpu_usec"]>0 and not cancel["research_reservation_open"] and not cancel["overrun_latched"],"cancel_accounting")
        refuse(lambda:journal.apply(tip,dict(kind="cancel",id=rid)),"HOLD:reservation_identity",checks)
        refuse(lambda:journal.apply(tip,dict(kind="reserve",demand=r.amount(180000000,240000000000))),"HOLD:insufficient_headroom",checks)
        tip,res=journal.apply(tip,dict(kind="reserve",demand=r.amount(2000000,5000000000)));attempts.append(res)
        work();tip,settle=journal.apply(tip,dict(kind="settle",id=res["id"]));attempts.append(settle)
        need(settle["accounting"]["consumed_group_delta"]["cpu_usec"]>0 and not settle["overrun_latched"],"settle_accounting")
        tip,res=journal.apply(tip,dict(kind="reserve",demand=r.amount(1,1)));attempts.append(res)
        work();tip,over=journal.apply(tip,dict(kind="settle",id=res["id"]));attempts.append(over)
        need(all(v>0 for v in over["accounting"]["overrun"].values()) and over["overrun_latched"] is True,"overrun_retention")
        refuse(lambda:journal.apply(tip,dict(kind="reserve",demand=r.amount(1,1))),"HOLD:latched_obstruction",checks)
        final=journal.recover(tip);need(final["results"]==attempts and final["state"]["active"] is None and final["state"]["closed"]==3,"exact_recovery")
        def forbidden_sample():raise ValueError("HOLD:current_sampling_forbidden")
        cold=r.Journal(journal.path,p,j,forbidden_sample)
        need(raw(cold.recover(tip))==raw(final),"cold_recovery")
        refuse(lambda:cold.recover(genesis),"HOLD:tip_mismatch",checks)
        whole=journal.path.read_bytes();lines=whole.splitlines(keepends=True);prefix=b"".join(lines[:-1]);last=lines[-1];previous=json.loads(lines[-2])["sha256"]
        for name,n,sync in (("before",0,False),("after",len(last),True),("torn",len(last)//2,True)):
            q=d/("crash-"+name+".jsonl");crash_copy(q,prefix,last,n,sync)
            c=r.Journal(q,p,j,forbidden_sample)
            if name=="before":
                need(c.recover(previous)["tip"]==previous,"crash_before")
                refuse(lambda:c.recover(tip),"HOLD:tip_mismatch",checks)
            elif name=="after":
                need(raw(c.recover(tip))==raw(final),"crash_after")
                refuse(lambda:c.recover(previous),"HOLD:tip_mismatch",checks)
            else:
                refuse(lambda:c.recover(tip),"HOLD:torn_tail",checks)
        tampered=d/"tampered.jsonl";tampered.write_bytes(whole.replace(b'"research_ledger_only":true',b'"research_ledger_only":false',1))
        refuse(lambda:r.Journal(tampered,p,j,forbidden_sample).recover(tip),"HOLD:record_chain",checks)
        rolled=d/"rollback.jsonl";rolled.write_bytes(genesis_bytes)
        refuse(lambda:r.Journal(rolled,p,j,forbidden_sample).recover(tip),"HOLD:tip_mismatch",checks)
        child.stdin.write("STOP\n");child.stdin.flush();need(child.wait(timeout=10)==0,"fixture_exit")
        refuse(lambda:journal.apply(tip,dict(kind="reserve",demand=r.amount(1,1))),"HOLD:inactive_fixture_worker",checks)
        need(journal.path.read_bytes()==whole and raw(journal.recover(tip))==raw(final),"terminal_no_write")
        put(d/"result.json",dict(mode=mode,tip=tip,genesis=genesis,events=final["next_seq"],results=attempts,refusals=checks,exclusive_race_winners=1,exclusive_race_refusals=1,actual_sigkill_fixtures=3,fresh_sample_count=len(samples),terminal_worker_refused=True,exact_cold_recovery=True,scope=final["state"]["scope"],anchor=a,final_journal_sha256=h(whole),**r.FLAGS))
        put(d/"samples.json",samples)
    finally:
        if child.poll() is None:child.kill();child.wait()
def measure(repo,out,uid,gid,mode,home,py):
    p=mod(repo,"r40_scoped_resource_policy");meter=mod(repo,"r37_whole_worker_observation")
    a=p.anchor();args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(out),mode,raw(a).decode()]
    t=meter.observation(uid,gid,args,str(repo),home,dict(cpu_usec=180000000,wall_ns=240000000000))
    z=p.stamp();t.update(anchor=a,after=z,mode=mode,invocation_sha256=h(raw(args)))
    q=out/("r41-cgroup-"+mode+".json");put(q,t);os.chown(q,uid,gid)
    need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["refusal"] is None,"r41_meter_hold")
def finish(repo,out):
    p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");r=mod(repo,"r41_scoped_reservation_journal")
    parent=read(out/"r41-parent-audit.json");need(parent["members"]==270 and parent["exact_git_bytes"] is True,"parent")
    modes={};projections=[];boots=set()
    for mode in ("normal","optimized"):
        d=out/("r41-"+mode);v=read(d/"result.json");t=read(out/("r41-cgroup-"+mode+".json"));samples=read(d/"samples.json")
        need(all(v[k]==val and type(v[k]) is type(val) for k,val in r.FLAGS.items()),"non_authority")
        need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["drained"] is True and t["exit_code"]==0 and t["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and t["descendants_observed"]>=1,"meter")
        need(v["scope"]["boot_id"]==t["boot_id"]==t["anchor"]["start"]["boot_id"]==t["after"]["boot_id"] and v["scope"]["cgroup"]==t["cgroup"] and v["scope"]["inode"]==t["inode"] and all(v["scope"]["root_identity"][k]==t["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and v["anchor"]==t["anchor"],"scope_meter")
        boots.add(t["boot_id"])
        need(t["boot_id"]!=BOOT and t["cpu_delta"]["usage_usec"]<=180000000 and t["after"]["boot_after_ns"]-t["anchor"]["start"]["boot_before_ns"]<=240000000000,"budget")
        need(all(s["cpu"]["usage_usec"]<=t["end_cpu"]["usage_usec"] and r.domain(s)==v["scope"] for s in samples),"sample_meter")
        b=(d/"journal.jsonl").read_bytes();need(h(b)==v["final_journal_sha256"],"journal_hash")
        rr=r.replay(p,j,b,v["tip"]);need(rr["results"]==v["results"] and rr["next_seq"]==v["events"]==8 and rr["state"]["closed"]==3 and rr["state"]["blocked"] is True and rr["state"]["active"] is None,"terminal_replay")
        need(v["exclusive_race_winners"]==v["exclusive_race_refusals"]==1 and v["actual_sigkill_fixtures"]==3 and v["terminal_worker_refused"] is True and v["exact_cold_recovery"] is True,"tests")
        need(len(v["refusals"])==12,"refusal_count")
        projections.append(dict(kinds=[x["kind"] for x in v["results"]],latched=[x["overrun_latched"] for x in v["results"]],open=[x["research_reservation_open"] for x in v["results"]],refusals=v["refusals"]))
        modes[mode]=dict(events=v["events"],refusals=len(v["refusals"]),actual_sigkill_fixtures=3,cpu_usec=t["cpu_delta"]["usage_usec"],elapsed_upper_ns=t["after"]["boot_after_ns"]-t["anchor"]["start"]["boot_before_ns"],fresh_samples=v["fresh_sample_count"])
    need(len(boots)==1 and projections[0]==projections[1],"mode_semantics")
    put(out/"r41-result.json",dict(status="R41_R1_SCOPED_RESERVATION_JOURNAL_SANDBOX_PASS",parent_members_rehashed=270,parent_exact_git_bytes=True,mode_stats=modes,independent_runner_certified=False,fixture_only=True,actual_native_worker_reservation=False,append_only=True,strict_expected_tip=True,**r.FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:4]),*sys.argv[4:])
    elif op=="measure":measure(*map(Path,sys.argv[2:4]),int(sys.argv[4]),int(sys.argv[5]),*sys.argv[6:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
