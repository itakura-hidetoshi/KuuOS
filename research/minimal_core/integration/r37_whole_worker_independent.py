"""R37 independent audit and real descendant-accounting discrimination.
Separate runner; same source; fresh measured CPU and wall values are not
required to reproduce historical timings. No qualification or authority grant.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
SANDBOX="45a2330cc35a29b698ba804bf47c343d37dedd16"
SAVED="fb28d1881561278308403c2989912a43c6b4952c"
RUN="48561692073"
RUNNER="GitHub Actions 1000447985"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
RECEIPT="299b4bd4031cff80fda966cc30b6519ec3f88c0b"
ZIP="0f6365262048fb9523bbf56818d521a49cd6d6c4fe32896196bebbd58747f60b"
STEM="research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-48561692073-1"
OBSERVER="research/minimal_core/integration/r37_whole_worker_observation.py"
FLAGS=("authority","execution_permission","host_invoked","native_mission_event","production_activation",
       "current_compute_admission","active_now","production_clock_validated","hard_preemption")
HOLDS=("current_native_execution_eligibility","native_promotion","production_resource_policy")
KEYS={"usage_usec","user_usec","system_usec"}
def need(ok,why):
    if not ok: raise ValueError(why)
def h(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x): return (json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False)+"\n").encode()
def load(p): return json.loads(p.read_bytes())
def inventory(root): return {p.relative_to(root).as_posix():h(p.read_bytes()) for p in root.rglob("*") if p.is_file()}
def nonauthority(d):
    need(all(d.get(k) is False for k in FLAGS) and all(d.get(k)=="HOLD" for k in HOLDS),"r37i_authority")
def audit_counter(d):
    nonauthority(d)
    need(d["scope"]=="dedicated_cgroup_v2_invocation_including_descendants" and
         d["usage_is_kernel_cumulative"] is True and d["membership_samples_are_not_exhaustive"] is True and
         d["drained"] is True and set(d["cpu_delta"])==set(d["start_cpu"])==set(d["end_cpu"])==KEYS,
         "r37i_counter_scope")
    for k in KEYS:
        a,b,c=d["start_cpu"][k],d["end_cpu"][k],d["cpu_delta"][k]
        need(type(a) is type(b) is type(c) is int and 0<=a<=b and c==b-a,"r37i_counter:"+k)
    need(d["cpu_delta"]["usage_usec"]>0 and d["elapsed_ns"]>0,"r37i_counter_zero")
    # The kernel reports integral microseconds; independently rounded totals
    # may differ by one or two microseconds. This is not a proof of additivity.
    v=d["cpu_delta"]
    need(abs(v["usage_usec"]-v["user_usec"]-v["system_usec"])<=4,"r37i_counter_rounding")
    root=d["root_identity"]; rows=d["members_sampled"]
    identities={(x["pid"],x["start_ticks"]) for x in rows}
    need(len(identities)==len(rows) and (root["pid"],root["start_ticks"]) in identities and
         all(x["cgroup"]=="0::/"+d["cgroup"] and x["pid"]>0 and x["start_ticks"]>=0 for x in rows) and
         d["descendants_observed"]==sum(x["pid"]!=root["pid"] for x in rows),"r37i_identity")
def audit_modes(root,record):
    boots=set(); groups=set()
    for mode,reason in (("normal",None),("optimized",None),("cpu","CPU_BUDGET"),
                        ("wall","WALL_BUDGET"),("nonzero","WORKER_NONZERO")):
        p=root/("cgroup-"+mode+".json"); d=load(p);audit_counter(d)
        need(d["mode"]==mode and d["source_main"]==MAIN and d["refusal"]==reason and
             d["result"]==("OBSERVED_RESEARCH_ONLY" if reason is None else "HOLD") and
             h(p.read_bytes())==record["resource_receipt_sha256"][mode],"r37i_mode")
        boots.add(d["boot_id"]);groups.add(d["cgroup"])
        if reason is None:
            q=root/("live-"+mode)
            result=(q/"independent-result.json").read_bytes()
            observation=(q/"fresh/integration-observations.json").read_bytes()
            need(d["r36_result_sha256"]==h(result) and d["r36_observation_sha256"]==h(observation) and
                 d["exit_code"]==0 and d["descendants_observed"]>0 and
                 d["cpu_delta"]["usage_usec"]<=d["limits"]["cpu_usec"] and
                 d["elapsed_ns"]<=d["limits"]["wall_ns"] and
                 d["end_wall_ns"]>=d["start_wall_ns"],"r37i_positive")
            j=json.loads(result); o=json.loads(observation)
            need(j["actual_worker_boots"]==1 and j["independent_integrated_observations"]==3 and
                 j["new_native_events"]==0 and j["authority"] is False and j["execution_permission"] is False and
                 len(o)==3 and len({x["source_plan_pin"] for x in o})==3 and
                 all(x["observation_not_capability"] and x["authority"] is False and
                     x["current_native_execution_eligibility"]=="HOLD" for x in o),"r37i_r36_scope")
        elif mode=="cpu": need(d["cpu_delta"]["usage_usec"]>d["limits"]["cpu_usec"],"r37i_cpu")
        elif mode=="wall": need(d["elapsed_ns"]>d["limits"]["wall_ns"],"r37i_wall")
        else: need(d["exit_code"]==9,"r37i_exit")
    need(len(boots)==1 and len(groups)==5,"r37i_execution_distinctness")
    return next(iter(boots))
def parent(repo,archive,out):
    d=repo/STEM; p=d/"receipt.json"; b=p.read_bytes(); rec=json.loads(b)
    need(blob(b)==RECEIPT and rec["run_id"]==RUN and rec["tested_head"]==SANDBOX and
         rec["runner"]==RUNNER and rec["status"]=="R37_WHOLE_WORKER_OBSERVATION_SANDBOX_PASS" and
         rec["independent_runner_certified"] is False and rec["source_members"]==95 and
         rec["fixed_r36_members"]==219 and rec["fixed_r4_members"]==240,"r37i_parent_identity")
    nonauthority(rec)
    actual=inventory(d);actual.pop("receipt.json")
    need(len(actual)==226 and actual==rec["files"],"r37i_saved_inventory")
    # Sandbox upload excluded hidden lock files by default. Audit both scopes
    # rather than claiming all Git-retained members are in that ZIP.
    hidden={k for k in actual if any(x.startswith(".") for x in k.split("/"))}
    visible=set(actual)-hidden
    need(len(hidden)==18 and all(k.endswith((".native-v022.lock",".native-segment-v022-r35.lock")) and
                                actual[k]==h(b"") for k in hidden),"r37i_hidden_scope")
    zbytes=archive.read_bytes()
    need(len(zbytes)==852899 and h(zbytes)==ZIP,"r37i_archive")
    with zipfile.ZipFile(archive) as z:
        names=[i.filename for i in z.infolist() if not i.is_dir()]
        need(z.testzip() is None and len(names)==len(set(names)) and
             set(names)==visible,"r37i_zip_domain")
        for k in names: need(h(z.read(k))==actual[k],"r37i_zip_member:"+k)
    boot=audit_modes(d,rec)
    report=dict(sandbox_run=RUN,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,
                sandbox_receipt_sha256=h(b),retained_members=len(actual),archive_sha256=ZIP,
                archive_visible_members=len(visible),archive_excluded_hidden_lock_members=len(hidden),
                archive_crc_ok=True,sandbox_boot_id=boot,sandbox_runner=RUNNER)
    (out/"parent-audit.json").write_bytes(raw(report))
    print("R37 parent Git evidence:",len(actual),"ZIP:",len(visible),"excluded empty locks:",len(hidden),flush=True)
def fixture(repo,root,out,uid,gid,home,py):
    spec=importlib.util.spec_from_file_location("r37_fixed_observer",repo/OBSERVER)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
    # Observe real child CPU, not a synthetic counter. The child is reaped
    # before the cgroup is read at its empty terminal state.
    f=out/"child-wait4.json"
    code=r"""import json,os,sys,time
from pathlib import Path
pid=os.fork()
if pid==0:
    try:
        with open("/sys/fs/cgroup/cgroup.procs","w") as w:w.write(str(os.getpid()))
    except PermissionError:
        pass
    else:os._exit(27)
    end=time.process_time_ns()+300_000_000
    while time.process_time_ns()<end:pass
    os._exit(0)
p,s,ru=os.wait4(pid,0)
if p!=pid or s!=0:raise RuntimeError("child or migration check")
Path(sys.argv[1]).write_text(json.dumps(dict(child_pid=pid,wait4_cpu_usec=round((ru.ru_utime+ru.ru_stime)*1e6),root_pid=os.getpid(),root_cpu_usec=time.process_time_ns()//1000,root_migration_refused=True),sort_keys=True))
"""
    d=m.observation(uid,gid,[py,"-I","-B","-c",code,str(f)],str(root),home,dict(cpu_usec=10_000_000,wall_ns=15_000_000_000))
    audit_counter(d)
    x=load(f)
    need(d["result"]=="OBSERVED_RESEARCH_ONLY" and d["exit_code"]==0 and
         x["root_migration_refused"] is True and x["root_pid"]==d["root_identity"]["pid"] and
         x["wait4_cpu_usec"]>=295_000 and
         any(v["pid"]==x["child_pid"] for v in d["members_sampled"]) and
         d["cpu_delta"]["usage_usec"]+5_000>=x["wait4_cpu_usec"]+x["root_cpu_usec"] and
         d["cpu_delta"]["usage_usec"]>x["root_cpu_usec"]+200_000,
         "r37i_reaped_child_cpu_missing")
    # A successful process with no sampled descendant is not the claimed
    # whole-worker observation. It must be rejected, even with CPU evidence.
    no=m.observation(uid,gid,[py,"-I","-B","-c","import time;time.sleep(.15)"],str(root),home,
                     dict(cpu_usec=10_000_000,wall_ns=15_000_000_000))
    audit_counter(no)
    need(no["result"]=="HOLD" and no["refusal"]=="NO_DESCENDANT_WITNESS" and
         no["exit_code"]==0 and no["descendants_observed"]==0,"r37i_no_descendant")
    for name,data in (("reaped-child-cgroup",d),("no-descendant-cgroup",no)):
        p=out/(name+".json")
        with p.open("xb") as w:w.write(raw(data))
        os.chown(p,uid,gid)
    print("R37 real wait4 child CPU",x["wait4_cpu_usec"],"cgroup",d["cpu_delta"]["usage_usec"],
          "migration refused; missing descendant rejected",flush=True)
def reconcile(repo,out):
    p=load(out/"parent-audit.json");fresh=load(out/"result.json")
    nonauthority(fresh); need(fresh["status"]=="R37_WHOLE_WORKER_OBSERVATION_SANDBOX_PASS","r37i_fresh")
    boot=audit_modes(out,fresh)
    need(boot!=p["sandbox_boot_id"] and os.environ["RUNNER_NAME"]!=RUNNER and
         os.environ["GITHUB_RUN_ID"]!=RUN,"r37i_runner_independence")
    old=repo/STEM
    for mode in ("normal","optimized"):
        x=inventory(old/("live-"+mode));y=inventory(out/("live-"+mode))
        x={k:v for k,v in x.items() if not k.endswith("resource-measurements.json")}
        y={k:v for k,v in y.items() if not k.endswith("resource-measurements.json")}
        need(x==y,"r37i_fresh_historical_semantic:"+mode)
    reaped=load(out/"reaped-child-cgroup.json"); no=load(out/"no-descendant-cgroup.json")
    audit_counter(reaped);audit_counter(no);x=load(out/"child-wait4.json")
    need(reaped["boot_id"]==no["boot_id"]==boot and
         reaped["result"]=="OBSERVED_RESEARCH_ONLY" and x["root_migration_refused"] is True and
         reaped["cpu_delta"]["usage_usec"]+5000>=x["wait4_cpu_usec"]+x["root_cpu_usec"] and
         no["refusal"]=="NO_DESCENDANT_WITNESS","r37i_fixture_receipt")
    result=dict(fresh,status="R37_WHOLE_WORKER_OBSERVATION_INDEPENDENT_PASS",
                independent_runner_certified=True,**p,independent_boot_id=boot,
                independent_runner=os.environ["RUNNER_NAME"],fresh_semantics_match_historical=True,
                reaped_child_cpu_observed=True,unprivileged_root_migration_refused=True,
                missing_descendant_refused=True,additional_real_refusals=2,
                actual_wait4_child_usec=x["wait4_cpu_usec"],
                actual_fixture_cgroup_usec=reaped["cpu_delta"]["usage_usec"],
                whole_invocation_accounting_only=True,production_eligibility_unchanged=True)
    (out/"independent-result.json").write_bytes(raw(result))
    print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="fixture":
        repo,root,out=map(Path,sys.argv[2:5]);uid,gid=map(int,sys.argv[5:7])
        fixture(repo,root,out,uid,gid,*sys.argv[7:])
    elif op=="reconcile":reconcile(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
