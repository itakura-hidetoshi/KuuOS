"""R47 Sandbox: actual cgroup, expiring research window, cancel and fresh checks.
No effect dispatcher and no production qualification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,time,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
P="research/minimal_core/evidence/integration/reassembly-v9-r21-historical-current-context-r46-independent-48734690323-1"
PIN="826b7bae70e43939a4146242f0d15d21574989ee"
TESTED="533d43f1a296da574bf50f97cc40bf910f0f2abe"
BOOT="8a26efc0-57d9-45ca-92fe-eab612be811e"
ZIP="bf5da9b1fddbf1b6a5d4d8d496c5c436f929b42a14ff213a2371167ffb609685"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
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
    old=mod(repo,"r46_historical_current_context_independent");d=repo/P;rp=d/"receipt.json";v=read(rp);old.flags(v)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="a7e1ca16f29904908bcde9f91f1931b47c3b6b12","parent_pin")
    need(v["status"]=="R46_R1_HISTORICAL_CURRENT_CONTEXT_INDEPENDENT_PASS" and v["independent_runner_certified"] is True and v["tested_head"]==TESTED and v["run_id"]=="48734690323" and v["runner"]=="GitHub Actions 1000448169" and v["independent_boot"]==BOOT and v["independent_context_reconstructions"]==6 and v["additional_refusals"]==20,"parent_scope")
    need(h(archive.read_bytes())==ZIP,"parent_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==len(v["files"])==282 and set(ns)==set(v["files"]) and z.testzip() is None,"parent_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_domain")
        for n in ns:
            b=z.read(n);need(h(b)==v["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_exact:"+n)
    a=old.audit(repo,d,TESTED);need(a["boot"]==BOOT and a["modes"]==v["independent_mode_stats"],"parent_rederive")
    tests=old.extra(repo,d,TESTED);need(raw(tests)==(d/"r46-independent-extra.json").read_bytes(),"parent_extra")
    # Observe the actual immutable Native contract type source, not a fabricated
    # positive production contract. Import the fixed source in a detached tree.
    put(out/"r47-parent-audit.json",dict(members=282,crc=True,exact_git_bytes=True,archive_sha256=ZIP,context_reconstructions=6,resource_evaluations=48,additional_refusals_rederived=20,authority=False,execution_permission=False))
def refuse(fn,reason,checks):
    try:fn()
    except ValueError as e:need(str(e)==reason,"wrong_refusal:"+str(e));checks.append(reason)
    else:raise ValueError("unexpected_accept:"+reason)
def worker(repo,out,mode,anchor_json):
    p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");r=mod(repo,"r41_scoped_reservation_journal");g=mod(repo,"r47_scoped_condition_gate");old=mod(repo,"r41_scoped_reservation_sandbox")
    a=json.loads(anchor_json);need(raw(a).decode()==anchor_json,"anchor")
    d=out/("r47-"+mode);d.mkdir()
    child=subprocess.Popen([sys.executable,"-I","-B","-c",old.CHILD],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
    samples=[];checks=[];positive=[]
    try:
        need(child.stdout.readline().strip()=="READY","ready")
        def sample():
            need(child.poll() is None,"HOLD:inactive_fixture_worker")
            s=j.sample(child.pid);j.check_sample(s);need(child.poll() is None and s["worker_identity"]["pid"]==child.pid,"HOLD:inactive_fixture_worker")
            samples.append(s);return s
        journal=r.Journal(d/"journal.jsonl",p,j,sample);tip=journal.create(a);gate=g.Gate(r,journal)
        def reserve(t,c=2000000,w=5000000000):
            t,v=journal.apply(t,dict(kind="reserve",demand=r.amount(c,w)))
            return t,v,g.window(r,journal.recover(t),1000000000)
        tip,res,win=reserve(tip);first=tip
        x=gate.assess(tip,win);positive.append(dict(window=win,result=x,sample=samples[-1]))
        need(x["status"]=="RESEARCH_CONDITIONS_MATCHED_NO_EFFECT" and x["qualification"]=="HOLD","positive_scope")
        child.stdin.write("WORK\n");child.stdin.flush();need(child.stdout.readline().strip()=="DONE","work")
        tip,_=journal.apply(tip,dict(kind="observe",id=res["id"]))
        y=gate.assess(tip,win);positive.append(dict(window=win,result=y,sample=samples[-1]))
        need(y["sample_sha256"]!=x["sample_sha256"] and y["accounting"]["consumed_group_delta"]["cpu_usec"]>x["accounting"]["consumed_group_delta"]["cpu_usec"],"fresh_consumption")
        refuse(lambda:gate.assess(first,win),"HOLD:tip_mismatch",checks)
        bad=copy.deepcopy(win);bad["expires_ns"]+=1
        refuse(lambda:gate.assess(tip,bad),"HOLD:r47_window_binding",checks)
        bad=copy.deepcopy(win);bad["issued_from_tip"]="0"*64
        refuse(lambda:gate.assess(tip,bad),"HOLD:r47_origin_not_in_journal",checks)
        tip,_=journal.apply(tip,dict(kind="cancel",id=res["id"]))
        refuse(lambda:gate.assess(tip,win),"HOLD:r47_reservation_closed",checks)
        tip,res,win2=reserve(tip);need(win2["reservation_id"]!=win["reservation_id"],"distinct_reservation")
        refuse(lambda:gate.assess(tip,win),"HOLD:r47_reservation_identity",checks)
        x=gate.assess(tip,win2);positive.append(dict(window=win2,result=x,sample=samples[-1]))
        # Actual monotonic expiry: use a short separately bound window on the
        # same accepted reservation; the old window is not extended.
        short=g.window(r,journal.recover(tip),20000000)
        while time.clock_gettime_ns(time.CLOCK_BOOTTIME)<=short["expires_ns"]+1000000:time.sleep(.005)
        refuse(lambda:gate.assess(tip,short),"HOLD:r47_window_expired",checks)
        tip,_=journal.apply(tip,dict(kind="cancel",id=res["id"]))
        tip,res,win3=reserve(tip,c=1,w=5000000000)
        child.stdin.write("WORK\n");child.stdin.flush();need(child.stdout.readline().strip()=="DONE","overrun_work")
        refuse(lambda:gate.assess(tip,win3),"HOLD:r47_reservation_exhausted",checks)
        tip,_=journal.apply(tip,dict(kind="settle",id=res["id"]))
        need(journal.recover(tip)["state"]["blocked"] is True,"overrun_latched")
        # Stopped actual worker: a fresh check cannot be obtained.
        child.stdin.write("STOP\n");child.stdin.flush();need(child.wait(timeout=10)==0,"child_exit")
        refuse(lambda:gate.assess(tip,win3),"HOLD:inactive_fixture_worker",checks)
        b=journal.path.read_bytes()
        need(journal.recover(tip)["state"]["active"] is None,"closed")
        need(len(positive)==3 and len(checks)==8,"case_count")
        put(d/"result.json",dict(mode=mode,tip=tip,anchor=a,scope=r.domain(samples[0]),positive=positive,refusals=checks,
          windows=[win,win2,short,win3],journal_sha256=h(b),fresh_sample_count=len(samples),actual_expiry_observed=True,
          cancellation_retained=True,overrun_latched=True,stopped_worker_refused=True,**g.FLAGS))
        put(d/"samples.json",samples)
    finally:
        if child.poll() is None:child.kill();child.wait()
def measure(repo,out,uid,gid,mode,home,py):
    p=mod(repo,"r40_scoped_resource_policy");m=mod(repo,"r37_whole_worker_observation")
    a=p.anchor();args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(out),mode,raw(a).decode()]
    t=m.observation(uid,gid,args,str(repo),home,dict(cpu_usec=180000000,wall_ns=240000000000))
    t.update(anchor=a,after=p.stamp(),mode=mode,invocation_sha256=h(raw(args)))
    q=out/("r47-cgroup-"+mode+".json");put(q,t);os.chown(q,uid,gid)
    need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["refusal"] is None,"meter_hold")
def finish(repo,out):
    r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join");g=mod(repo,"r47_scoped_condition_gate")
    parent=read(out/"r47-parent-audit.json");need(parent["members"]==282 and parent["exact_git_bytes"] is True,"parent")
    stats={};sem=[];boots=set()
    for mode in ("normal","optimized"):
        d=out/("r47-"+mode);v=read(d/"result.json");t=read(out/("r47-cgroup-"+mode+".json"));samples=read(d/"samples.json")
        need(all(type(v[k]) is type(x) and v[k]==x for k,x in g.FLAGS.items()),"non_authority")
        s=v["scope"];need(s["boot_id"]==t["boot_id"]==v["anchor"]["start"]["boot_id"]==t["after"]["boot_id"] and s["cgroup"]==t["cgroup"] and s["inode"]==t["inode"] and all(s["root_identity"][k]==t["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and v["anchor"]==t["anchor"],"scope_meter")
        boots.add(t["boot_id"]);need(t["boot_id"]!=BOOT and t["result"]=="OBSERVED_RESEARCH_ONLY" and t["drained"] is True and t["exit_code"]==0 and t["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        cpu=t["cpu_delta"]["usage_usec"];elapsed=t["after"]["boot_after_ns"]-t["anchor"]["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"budget")
        need(len(samples)==v["fresh_sample_count"] and all(r.domain(x)==s and x["cpu"]["usage_usec"]<=t["end_cpu"]["usage_usec"] for x in samples),"sample_domain")
        b=(d/"journal.jsonl").read_bytes();need(h(b)==v["journal_sha256"],"journal_bytes")
        events=[json.loads(x) for x in b.splitlines()];terminal=r.replay(p,j,b,v["tip"])
        need(len(events)==8 and terminal["state"]["active"] is None and terminal["state"]["blocked"] is True and terminal["state"]["closed"]==3,"terminal_state")
        for x in v["positive"]:
            tip=x["result"]["journal_tip"];prefix=b"".join(raw(e) for e in events[:next(i+1 for i,e in enumerate(events) if e["sha256"]==tip)])
            state=r.replay(p,j,prefix,tip);need(x["sample"] in samples and raw(g.evaluate(r,p,j,state,x["window"],x["sample"]))==raw(x["result"]),"exact_assessment_replay")
        need(len(v["positive"])==3 and len(v["refusals"])==8 and all(v[k] is True for k in ("actual_expiry_observed","cancellation_retained","overrun_latched","stopped_worker_refused")),"test_domain")
        sem.append(v["refusals"])
        stats[mode]=dict(cpu_usec=cpu,elapsed_upper_ns=elapsed,positive_research_assessments=3,refusals=8,journal_records=8,fresh_samples=len(samples))
    need(len(boots)==1 and sem[0]==sem[1],"mode_semantics")
    put(out/"r47-result.json",dict(status="R47_R1_SCOPED_CONDITION_GATE_SANDBOX_PASS",parent_members_rehashed=282,mode_stats=stats,independent_runner_certified=False,fixture_only=True,actual_native_worker_qualification=False,source_main=MAIN,**g.FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:4]),*sys.argv[4:])
    elif op=="measure":measure(*map(Path,sys.argv[2:4]),int(sys.argv[4]),int(sys.argv[5]),*sys.argv[6:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
