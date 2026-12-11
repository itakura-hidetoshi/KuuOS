"""R41 independent integer ledger and fault-fixture verifier.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No Native or kernel reservation authority.
"""
import copy,fcntl,hashlib,importlib.util,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-reservation-r41-48703541986-1"
PIN="9fdd885ab742725eddbbb06d8b6cc71a596f4301"
TESTED="2e84ecf07f97be9937f6388eda3c7bb3da5bd6dd"
BOOT="c9a68494-8502-4d3f-9c4e-4084d2c65702"
RUNNER="GitHub Actions 1000448097"
ZIP="40ed6ba80dcdf77fbfe7c9656a9f35d6a7165819b53eb3d08505d0f49de2ff80"
POLICY="345c3f748c85c3d698bde4de32b4a30721abe61e0a0822a47516b0bf470b8dac"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,current_compute_admission=False,active_now=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",reservation_created=False,compute_cost_conversion=None,
    universal_budget_feasibility=False,research_ledger_only=True,kernel_reservation=False,
    native_reservation=False,requires_fresh_qualification_at_use=True)
KINDS=["reserve","observe","cancel","reserve","settle","reserve","settle"]
REFUSALS=["HOLD:exclusive_busy","HOLD:reservation_identity","HOLD:reservation_identity","HOLD:insufficient_headroom","HOLD:latched_obstruction","HOLD:tip_mismatch","HOLD:tip_mismatch","HOLD:tip_mismatch","HOLD:torn_tail","HOLD:record_chain","HOLD:tip_mismatch","HOLD:inactive_fixture_worker"]
def need(ok,msg):
    if not ok:raise ValueError(msg)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b):return hashlib.sha256(b).hexdigest()
def pin(x):return h(raw(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def flags(x):need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"independent_non_authority")
def mod(repo,name):
    s=importlib.util.spec_from_file_location(name,repo/("research/minimal_core/integration/"+name+".py"));m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def vec(c,e):return dict(cpu_usec=c,elapsed_ns=e)
def sample_scope(s):return {k:s[k] for k in ("boot_id","cgroup","inode","root_identity","worker_identity")}
def audit(d):
    report=read(d/"r41-result.json");flags(report)
    need(report["status"]=="R41_R1_SCOPED_RESERVATION_JOURNAL_SANDBOX_PASS" and report["fixture_only"] is True and report["actual_native_worker_reservation"] is False and report["independent_runner_certified"] is False and report["parent_members_rehashed"]==270,"independent_report_scope")
    stats={};boots=set()
    for mode in ("normal","optimized"):
        q=d/("r41-"+mode);v=read(q/"result.json");flags(v);meter=read(d/("r41-cgroup-"+mode+".json"))
        b=(q/"journal.jsonl").read_bytes();need(h(b)==v["final_journal_sha256"] and b.endswith(b"\n"),"independent_journal")
        lines=b.splitlines(keepends=True);need(len(lines)==v["events"]==8,"independent_count")
        events=[json.loads(x) for x in lines];g=events[0]["payload"];a=g["anchor"];prev=g["sample"];scope=sample_scope(prev);boots.add(prev["boot_id"])
        need(g["kind"]=="genesis" and g["policy_sha256"]==POLICY and scope==v["scope"] and a==v["anchor"]==meter["anchor"],"independent_genesis")
        need(meter["result"]=="OBSERVED_RESEARCH_ONLY" and meter["exit_code"]==0 and meter["drained"] is True and meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"independent_meter")
        need(scope["boot_id"]==a["start"]["boot_id"]==meter["after"]["boot_id"]==meter["boot_id"] and scope["cgroup"]==meter["cgroup"] and scope["inode"]==meter["inode"] and all(scope["root_identity"][k]==meter["root_identity"][k] for k in ("pid","start_ticks","cgroup")),"independent_scope")
        samples=read(q/"samples.json");need(len(samples)==v["fresh_sample_count"]==13 and all(sample_scope(s)==scope and s["cpu"]["usage_usec"]<=meter["end_cpu"]["usage_usec"] for s in samples),"independent_samples")
        prevhash="0"*64;active=None;blocked=False;closed=0;actual=[]
        for i,(e,line) in enumerate(zip(events,lines)):
            payload=e["payload"];base=dict(schema="r41-reservation-journal-v1",seq=i,prev=prevhash,payload=payload)
            need(type(e["seq"]) is int and e==dict(**base,sha256=pin(base)) and raw(e)==line,"independent_chain")
            prevhash=e["sha256"];s=payload["sample"]
            need(s in samples and sample_scope(s)==scope and s["terminal_receipt"] is False and s["root_owned_group"] is True and a["start"]["boot_after_ns"]<=s["boot_before_ns"]<=s["boot_after_ns"]<=meter["after"]["boot_before_ns"],"independent_sample")
            c=s["cpu"]["usage_usec"];elapsed=s["boot_after_ns"]-a["start"]["boot_before_ns"];remaining=vec(179900000-c,239750000000-elapsed)
            if i==0:need(all(x>=0 for x in remaining.values()),"independent_initial");continue
            need(prev["boot_after_ns"]<=s["boot_before_ns"] and all(prev["cpu"][k]<=s["cpu"][k] for k in prev["cpu"]),"independent_monotone")
            op=payload["op"];kind=op["kind"];res=payload["result"];flags(res)
            need(kind==KINDS[i-1]==res["kind"],"independent_kind")
            if kind=="reserve":
                need(active is None and not blocked,"independent_exclusive")
                dmd=op["demand"];need(set(dmd)=={"cpu_usec","elapsed_ns"} and all(type(x) is int and x>0 for x in dmd.values()) and all(remaining[k]>=dmd[k] for k in dmd),"independent_admission")
                rid=pin(dict(scope=scope,anchor=a,seq=i,demand=dmd));active=(rid,dmd,c,s["boot_after_ns"])
            else:
                need(active is not None and op["id"]==active[0],"independent_id")
            rid,dmd,c0,t0=active;used=vec(c-c0,s["boot_after_ns"]-t0)
            unused={k:max(dmd[k]-used[k],0) for k in dmd};over={k:max(used[k]-dmd[k],0) for k in dmd}
            need(all(used[k]>=0 and dmd[k]+over[k]==used[k]+unused[k] for k in dmd),"independent_conservation")
            if any(over.values()):blocked=True
            close=kind in ("settle","cancel")
            if close:active=None;closed+=1
            held=unused if active else vec(0,0)
            if any(x<0 for x in remaining.values()):blocked=True
            expected=dict(id=rid,accounting=dict(requested=dmd,consumed_group_delta=used,unused=unused,overrun=over),
                balance=dict(cumulative_group_consumption=vec(c,elapsed),remaining_after_floor=remaining,outstanding=held,unallocated={k:remaining[k]-held[k] for k in remaining}),
                released=unused if close else vec(0,0),overrun_latched=blocked,research_reservation_open=active is not None,
                cancellation_does_not_stop_worker=True,whole_group_delta_not_task_attribution=True)
            need(all(raw(res[k])==raw(x) for k,x in expected.items()),"independent_arithmetic")
            actual.append(res);prev=s
        need(v["genesis"]==events[0]["sha256"] and prevhash==v["tip"] and actual==v["results"] and active is None and blocked and closed==3,"independent_terminal")
        need(v["refusals"]==REFUSALS and v["exclusive_race_winners"]==v["exclusive_race_refusals"]==1 and v["actual_sigkill_fixtures"]==3 and v["terminal_worker_refused"] is True and v["exact_cold_recovery"] is True,"independent_fixture_results")
        need((q/"crash-before.jsonl").read_bytes()==b"".join(lines[:-1]) and (q/"crash-after.jsonl").read_bytes()==b and (q/"crash-torn.jsonl").read_bytes()==b"".join(lines[:-1])+lines[-1][:len(lines[-1])//2] and (q/"rollback.jsonl").read_bytes()==lines[0],"independent_crash_bytes")
        cpu=meter["cpu_delta"]["usage_usec"];elapsed=meter["after"]["boot_after_ns"]-a["start"]["boot_before_ns"]
        need(0<cpu<=180000000 and 0<elapsed<=240000000000,"independent_budget")
        stats[mode]=dict(events=8,transitions=7,refusals=12,crash_fixtures=3,cpu_usec=cpu,elapsed_upper_ns=elapsed,scope=scope,tip=prevhash)
    need(len(boots)==1,"independent_boot_domain")
    return dict(boot=next(iter(boots)),modes=stats)
def parent(repo,archive,out):
    d=repo/P;rp=d/"receipt.json";r=read(rp);flags(r)
    need(git(repo,"hash-object",str(rp)).decode().strip()=="4bdfa5d0f19b1380e6eca86b33ec1242c6903e89","parent_receipt_pin")
    need(r["status"]=="R41_R1_SCOPED_RESERVATION_JOURNAL_SANDBOX_PASS" and r["run_id"]=="48703541986" and r["runner"]==RUNNER and r["tested_head"]==TESTED and r["independent_runner_certified"] is False and len(r["files"])==23,"parent_receipt")
    need(h(archive.read_bytes())==ZIP,"parent_zip_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[i.filename for i in z.infolist() if not i.is_dir()]
        need(len(ns)==len(set(ns))==23 and set(ns)==set(r["files"]) and z.testzip() is None,"parent_zip_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"parent_domain")
        for n in ns:
            b=z.read(n);need(h(b)==r["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"parent_bytes:"+n)
    v=audit(d);need(v["boot"]==BOOT,"parent_boot")
    put(out/"r41-independent-parent-audit.json",dict(members=23,crc=True,exact_git_bytes=True,archive_sha256=ZIP,runner=RUNNER,**v,authority=False,execution_permission=False))
def rechain(events):
    lines=[];prev="0"*64
    for i,e in enumerate(events):
        base=dict(schema="r41-reservation-journal-v1",seq=i,prev=prev,payload=e["payload"]);prev=pin(base)
        lines.append(raw(dict(**base,sha256=prev)))
    return b"".join(lines),prev
def extra(repo,d):
    r=mod(repo,"r41_scoped_reservation_journal");p=mod(repo,"r40_scoped_resource_policy");j=mod(repo,"r39_native_condition_join")
    checks=[]
    for mode in ("normal","optimized"):
        q=d/("r41-"+mode);original=(q/"journal.jsonl").read_bytes();events=[json.loads(x) for x in original.splitlines()]
        variants=[]
        def add(name,idx,modify,reason):
            e=copy.deepcopy(events);modify(e[idx]["payload"]);variants.append((name,e,reason))
        add("forged_consumption",2,lambda x:x["result"]["accounting"]["consumed_group_delta"].__setitem__("cpu_usec",0),"HOLD:replay_result")
        add("forged_release",3,lambda x:x["result"]["released"].__setitem__("cpu_usec",2000000),"HOLD:replay_result")
        add("worker_generation",1,lambda x:x["sample"]["worker_identity"].__setitem__("start_ticks",x["sample"]["worker_identity"]["start_ticks"]+1),"HOLD:scope_changed")
        add("counter_regression",1,lambda x:x["sample"]["cpu"].__setitem__("usage_usec",events[0]["payload"]["sample"]["cpu"]["usage_usec"]-1),"HOLD:counter_or_clock_regression")
        add("clock_regression",1,lambda x:x["sample"].update(boot_before_ns=events[0]["payload"]["sample"]["boot_after_ns"]-1,boot_after_ns=events[0]["payload"]["sample"]["boot_after_ns"]),"HOLD:counter_or_clock_regression")
        add("terminal_sample",1,lambda x:x["sample"].__setitem__("terminal_receipt",True),"r39_live_sample_required")
        add("bool_demand",1,lambda x:x["op"]["demand"].__setitem__("cpu_usec",True),"HOLD:demand")
        add("wrong_reservation_id",2,lambda x:x["op"].__setitem__("id","0"*64),"HOLD:reservation_identity")
        for name,e,reason in variants:
            b,tip=rechain(e);need(b!=original,"fault_not_mutated")
            try:r.replay(p,j,b,tip)
            except ValueError as ex:need(str(ex)==reason,"unexpected_fault:"+name+":"+str(ex));checks.append(dict(mode=mode,case=name,refusal=reason,forged_tip_recomputed=True))
            else:raise ValueError("fault_accepted:"+name)
    # Actual separate-process file-lock test on isolated copy, no admission.
    with tempfile.TemporaryDirectory(dir=d) as td:
        q=Path(td)/"lock-fixture.jsonl";q.write_bytes((d/"r41-normal/journal.jsonl").read_bytes())
        fd=os.open(q,os.O_RDONLY|os.O_NOFOLLOW);fcntl.flock(fd,fcntl.LOCK_EX)
        child_code="""import fcntl,os,sys
fd=os.open(sys.argv[1],os.O_RDONLY|os.O_NOFOLLOW)
try:fcntl.flock(fd,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError:print('BLOCKED',flush=True)
else:raise ValueError('lock bypass')
if sys.stdin.readline().strip()!='GO':raise ValueError('fixture handshake')
fcntl.flock(fd,fcntl.LOCK_EX|fcntl.LOCK_NB)
print('ACQUIRED',flush=True)
os.close(fd)
"""
        child=subprocess.Popen([sys.executable,"-I","-B","-c",child_code,str(q)],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
        try:
            need(child.stdout.readline().strip()=="BLOCKED","cross_process_lock")
            fcntl.flock(fd,fcntl.LOCK_UN);child.stdin.write("GO\n");child.stdin.flush()
            need(child.stdout.readline().strip()=="ACQUIRED" and child.wait(timeout=10)==0,"cross_process_release")
        finally:
            os.close(fd)
            if child.poll() is None:child.kill();child.wait()
    return dict(reforged_chain_refusals=checks,real_separate_process_lock_contention=True,isolated_fixture=True,authority=False,execution_permission=False)
def finish(repo,d):
    old=read(d/"r41-independent-parent-audit.json");fresh=audit(d)
    need(os.environ["RUNNER_NAME"]!=RUNNER and fresh["boot"]!=BOOT and fresh["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_runner_boot")
    need(old["members"]==23 and old["exact_git_bytes"] is True,"parent_bound")
    tests=extra(repo,d);need(len(tests["reforged_chain_refusals"])==16,"extra_fault_count");put(d/"r41-independent-extra.json",tests)
    r=read(d/"r41-result.json");r.update(status="R41_R1_SCOPED_RESERVATION_JOURNAL_INDEPENDENT_PASS",independent_runner_certified=True,parent_sandbox_members=23,parent_sandbox_exact_git_bytes=True,independent_boot=fresh["boot"],independent_runner=os.environ["RUNNER_NAME"],independent_arithmetic_transitions=14,additional_reforged_chain_refusals=16,actual_separate_process_lock_contention=True,independent_extra_sha256=h(raw(tests)),independent_mode_stats=fresh["modes"])
    flags(r);put(d/"r41-independent-result.json",r);print(raw(r).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
