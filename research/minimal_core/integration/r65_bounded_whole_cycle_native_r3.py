"""R65 R3: distinct-runner controlled replay of the unchanged R2 cycle.
Retain R1 namespace failure and R2 actual cycle-budget obstruction.
Run the real fault fixtures first so that their observations survive a live
cycle refusal. No caching, gate omission, policy change or relaxed threshold.
A success is an observed scoped cycle, not universal runner feasibility.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,platform,subprocess,sys
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="9a4f2021abd5b9d7318eac26a7c849b96e48bd7c"
PARENT_TREE="65162eab451cc2fe4dbeec0588c43b8e7dc6beb3"
R2_TESTED="c3b62c8234866c3c432b006294d568510e51b0a6"
R2_TREE="823205131aa181afad259f42cefc96f295676b87"
R2_SOURCE="r65_bounded_whole_cycle_native_r2.py"
R2_BLOB="cf7641f9a12b6aa7e7a417dff5f99b018c0f5717"
R2_E=E+"central-core-native-r21-r65-r2-48912723760-1/"
R2_RECEIPT="6841eb8ffbe7aaca5a075b74d9376f4a8f873aaa"
R2_RECEIPT_SHA="b9cc1f2667f637d84a85e0a2dedad53c44c2679b2623edb67e13cd498b66f8df"
R2_ZIP="ad39a22c5c9b2553371d401020327d9073e413704b3531547f2274255672f684"
R2_BOOT="ee8c628f-28b9-4230-b1ff-d6d71a8de8f4"
R2_RUNNER="GitHub Actions 1000448862"
MAIN="546d6cc832838db839c3ef01889830eed5ae16c3"
MAIN_TREE="068eb0b68c210a78edd7519141cbf81f4ccbbdb1"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(out,n,x):
    with (out/n).open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
    fd=os.open(out,os.O_RDONLY|os.O_DIRECTORY)
    try:os.fsync(fd)
    finally:os.close(fd)
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def fixed_check(repo,r2,fixed,root):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R2_TESTED and rev(repo,R2_TESTED+"^{tree}")==R2_TREE and rev(repo,MAIN+"^{tree}")==MAIN_TREE,"fixed_parent")
    need(rev(r2,"HEAD")==R2_TESTED and rev(r2,"HEAD^{tree}")==R2_TREE and not git(r2,"diff","--name-only","HEAD","--") and rev(r2,"HEAD:"+D+R2_SOURCE)==R2_BLOB==rev(repo,"HEAD:"+D+R2_SOURCE),"fixed_R2_source")
    v=load(r2/D/R2_SOURCE,R2_BLOB,"fixed_r65_r2")
    need((v.CPU,v.WALL,v.SUP,v.SERVICE,v.POLL)==(180000000,240000000000,5000000,10000000,.02),"policy_unchanged")
    return v,v.canonical_relation(repo,root,fixed)
def stage(repo,r2,fixed,root,out,archive):
    v,relation=fixed_check(repo,r2,fixed,root)
    need(boot()!=R2_BOOT and os.environ["RUNNER_NAME"]!=R2_RUNNER,"distinct_R2_runner")
    arc=load(root/D/R62_SOURCE,R62_BLOB,"r62_archive")
    r=arc.archive(repo,archive,R2_E,PARENT,R2_RECEIPT,R2_ZIP,288);d=repo/R2_E
    need(h((d/"receipt.json").read_bytes())==R2_RECEIPT_SHA and r["status"]=="R65_R2_HOLD" and r["tested_head"]==R2_TESTED and r["run_id"]=="48912723760" and r["runner"]==R2_RUNNER and r["authority"] is r["execution_permission"] is r["production_activation"] is False and r["current_base_matches"] is True,"R2_failure_scope")
    cyc=read(d/"r65-cycle-normal.json");mi=read(d/"r65-inner-normal.json");mb=read(d/"r65-mount-before-normal.json");ma=read(d/"r65-mount-after-normal.json");ad=read(d/"r65-fresh-admission-normal.json")
    need(cyc["boot"]==mi["boot"]==mb["boot"]==ma["boot"]==R2_BOOT and cyc["outer_inode"]==mi["root_inode"]==ma["root_inode"]==ma["expected_outer_inode"] and cyc["inner_pid"]==mi["pid"]==mb["pid"]==ma["pid"] and ma["old_mount_detached"] is ma["new_cgroup2_mount"] is True and ma["remounted"]["fs_type"]=="cgroup2" and mi["cgroup"]=="0::/" and all(ma["self_namespaces"][n]!=ma["parent_namespaces"][n] for n in ma["self_namespaces"]),"R2_remount_reached")
    need(cyc["refusal"]=="CPU_BUDGET" and cyc["exit_code"]==-9 and cyc["kill_issued"] is cyc["drained"] is True and cyc["total_cpu_usec"]==180024017 and cyc["total_cpu_usec"]==cyc["cgroup_cpu"]["usage_usec"]+cyc["monitor_cpu_usec"] and cyc["monitor_cpu_usec"]==1429228 and cyc["elapsed_ns"]==176646046147 and cyc["limits"]==dict(cpu_usec=v.CPU,wall_ns=v.WALL),"R2_actual_cycle_budget_kill")
    need(cyc["cgroup_cpu"]==v.delta(cyc["cpu_before"],cyc["cpu_after"]) and cyc["total_cpu_usec"]>v.CPU and cyc["elapsed_ns"]<v.WALL,"R2_accounting")
    cr=d/"reexecution/replay/crash";fr=d/"reexecution/replay/fresh";cut=read(cr/"r62-old-service-normal/r62-cut.json");old=read(cr/"r62-normal.json");cp=(cr/"r62-old-service-normal/checkpoint.jsonl").read_bytes()
    need(old["total_cpu_usec"]==95129925 and old["actual_service_sigkill"] is old["completion_unconfirmed"] is old["old_requests_refused"] is True and old["old_service_exit"]==-9 and old["new_service_exit"]==0 and old["supervisor_pid"]==cyc["inner_pid"] and cut["actual_read_result"]==dict(bytes=len(cp),sha256=h(cp)) and cut["completion_written"] is cut["worker_reply_sent"] is False and (cr/"r62-old-service-normal/r60-execution.jsonl").read_bytes()==v.raw(cut["intent"]) and cut["intent"]["kind"]=="INTENT_CONSUMED","R2_old_evidence")
    need(ad["remaining_cpu_usec"]==v.CPU-ad["observed_cpu"]["usage_usec"]==84785343 and ad["minimum_reserved_cpu_usec"]==15100000,"R2_transition_headroom")
    last=read(fr/"r53-normal/r59-use-07.json")
    need(last["current"]["scoped_research_operation_eligible"] is False and not (fr/"r53-normal/r59-use-08.json").exists() and not (fr/"r53-normal/r60-execution-use.json").exists() and not (fr/"r53-normal/r64-stale-wire.json").exists() and not (d/"r65-inner-terminal-normal.json").exists() and not (d/"r65-cycle-optimized.json").exists() and not (d/"result.json").exists(),"R2_fresh_completion_not_observed")
    groups={}
    for sample in cyc["samples"]:
        for name,x in sample["descendant_groups"].items():groups.setdefault(name,[]).append(x)
    need(len(groups)==2 and old["cgroup"]["cgroup"] in groups and all(x["inode"]==old["cgroup"]["inode"] for x in groups[old["cgroup"]["cgroup"]]),"R2_old_nested_group")
    fresh_group=next(n for n in groups if n!=old["cgroup"]["cgroup"])
    fresh_terminal=cyc["remaining_child_groups"][fresh_group]
    need(len(cyc["remaining_child_groups"])==1 and fresh_terminal["populated"]==0 and fresh_terminal["cpu"]["usage_usec"]==80714431 and any(x["inode"]==fresh_terminal["inode"] and x["cpu"]["usage_usec"]>0 for x in groups[fresh_group]),"R2_new_nested_group_drained")
    need("whole_cycle_result:CPU_BUDGET" in (d/"reexecution/replay/normal.log").read_text(),"R2_diagnostic")
    put(out,"r65-r2-failure-audit.json",dict(archive_members=288,archive_sha256=R2_ZIP,receipt_blob=R2_RECEIPT,receipt_sha256=R2_RECEIPT_SHA,exact_git_bytes=True,prior_boot=R2_BOOT,prior_runner=R2_RUNNER,prior_total_cpu_usec=cyc["total_cpu_usec"],prior_elapsed_ns=cyc["elapsed_ns"],prior_excess_cpu_usec=cyc["total_cpu_usec"]-v.CPU,actual_nested_cycle_kill=True,drained=True,namespace_remount_succeeded=True,old_completion_unconfirmed=True,old_read_sha256=h(cp),fresh_last_observed_stage=7,fresh_completion_unconfirmed=True,optimized_not_reached=True,old_nested_group=old["cgroup"]["cgroup"],new_nested_group=fresh_group,remaining_before_fresh_cpu_usec=ad["remaining_cpu_usec"],resource_policy_unchanged=True,main_relation=relation,**FLAGS))
    model=next((line.split(":",1)[1].strip() for line in Path("/proc/cpuinfo").read_text().splitlines() if line.startswith("model name") and ":" in line),None)
    put(out,"r65-r3-runner-observation.json",dict(boot=boot(),runner=os.environ["RUNNER_NAME"],machine=platform.machine(),python=platform.python_version(),cpu_model=model,cpu_affinity_count=len(os.sched_getaffinity(0)),kernel=platform.release(),runner_selection_by_performance=False,diagnostic_only=True,**FLAGS))
def fault_preflight(r2,out):
    v=load(r2/D/R2_SOURCE,R2_BLOB,"r2_fixed_fault_policy")
    rows={}
    for mode,(limit,wall,reason) in v.FIXTURES.items():
        a=read(out/("r65-cycle-"+mode+".json"));i=read(out/("r65-inner-"+mode+".json"));m=read(out/("r65-mount-after-"+mode+".json"))
        need(a["refusal"]==reason and a["exit_code"]!=0 and a["drained"] is True and a["boot"]==i["boot"]==m["boot"]==boot() and a["outer_inode"]==i["root_inode"]==m["root_inode"] and a["inner_pid"]==i["pid"]==m["pid"] and a["limits"]==dict(cpu_usec=limit,wall_ns=wall),"fault_preflight:"+mode)
        need(a["total_cpu_usec"]==a["cgroup_cpu"]["usage_usec"]+a["monitor_cpu_usec"] and a["cgroup_cpu"]==v.delta(a["cpu_before"],a["cpu_after"]),"fault_accounting:"+mode)
        if mode in ("cpu","wall"):
            g=a["remaining_child_groups"]["r65-fault-descendant"]
            need(a["kill_issued"] is True and g["populated"]==0 and g["cpu"]["usage_usec"]>0,"actual_nested_fault:"+mode)
        if mode=="cpu":need(a["total_cpu_usec"]>limit,"cpu_excess")
        if mode=="wall":need(a["elapsed_ns"]>wall,"wall_excess")
        rows[mode]=dict(refusal=reason,kill_issued=a["kill_issued"],drained=True,cycle_blob=blob((out/("r65-cycle-"+mode+".json")).read_bytes()),end_ns=a["end_ns"],**FLAGS)
    put(out,"r65-r3-fault-preflight.json",dict(boot=boot(),faults=rows,actual_fault_refusals=3,executed_before_live_cycles=True,**FLAGS))
def finish(repo,r2,fixed,root,out):
    v,relation=fixed_check(repo,r2,fixed,root);f=read(out/"r65-r2-failure-audit.json");pre=read(out/"r65-r3-fault-preflight.json")
    need(f["archive_members"]==288 and f["exact_git_bytes"] is True and f["actual_nested_cycle_kill"] is True and f["prior_boot"]!=boot() and f["prior_runner"]!=os.environ["RUNNER_NAME"] and f["main_relation"]==relation and pre["boot"]==boot() and pre["actual_fault_refusals"]==3,"prior_and_preflight")
    for mode,rec in pre["faults"].items():
        need(rec["cycle_blob"]==blob((out/("r65-cycle-"+mode+".json")).read_bytes()),"fault_record_unchanged")
    for mode in v.MODES:
        a=read(out/("r65-cycle-"+mode+".json"))
        need(all(x["end_ns"]<=a["start_ns"] for x in pre["faults"].values()),"faults_preceded_cycle:"+mode)
    # Invoke the exact R2 final verifier; no threshold or guard is replaced.
    v.finish(r2,fixed,root,out)
    r=read(out/"result.json")
    need(r["status"]=="R65_R2_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS" and r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==2 and r["actual_nested_fault_refusals"]==3 and r["old_completion_receipts"]==0 and r["actual_stale_request_refusals"]==r["actual_new_completed_operations"]==2 and r["independent_runner_certified"] is False and r["hard_zero_overshoot_guarantee"] is False,"R2_fixed_replay_result")
    put(out,"r65-r3-result.json",dict(r,status="R65_R3_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS",prior_R2_failure_members=288,prior_R2_budget_kill_revalidated=True,prior_R2_remount_success_revalidated=True,distinct_R2_runner=True,faults_preceded_live_cycles=True,R2_source_blob=R2_BLOB,R2_result_sha256=h((out/"result.json").read_bytes()),execution_implementation_unchanged=True,universal_runner_feasibility=False))
    print(raw(read(out/"r65-r3-result.json")).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="fault-preflight":fault_preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    else:raise ValueError("command")
