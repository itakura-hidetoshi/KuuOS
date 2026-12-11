"""R39 R2 Sandbox: distinguish original historical hash rejection from boot rejection.
All original R36/R37/R38 checks run. Cross-scope and historical reuse are
explicitly refused. Only diagnostic observations are produced.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
PARENT="research/minimal_core/evidence/integration/reassembly-v9-r21-native-clock-r38-independent-r2-48649941265-1"
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return h(raw(x))
def load(p):return json.loads(p.read_bytes())
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob("*") if p.is_file()}
def module(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def parent(repo,archive,out):
    d=repo/PARENT;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="b4b18eafe4b898f6a1cc0b443939252858ea3889" and
         r["status"]=="R38_INDEPENDENT_SCOPED_CLOCK_WINDOW_PASS" and r["run_id"]=="48649941265" and
         r["tested_head"]=="e80ac6f010a092a075f3b400a1fa8fa69f819fbf" and
         r["independent_runner_certified"] is True and r["scope_equality_not_weakened"] is True and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r39_parent")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==240 and files==r["files"],"r39_parent_inventory")
    z=archive.read_bytes()
    need(len(z)==874157 and h(z)=="a6671bb13d568f54539153e692f83290f5ab7dfd7e6a4ab5bd78773137f49ec3","r39_parent_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==240 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r39_parent_zip_members")
    ia=module(repo/(DIR+"r38_native_clock_independent_r2.py"),"r39_parent_clock_audit")
    q=ia.audit(repo,d)
    need(q["boot"]==r["independent_boot_id"] and q["cpu_usec"]==r["fresh_cpu_usec"],"r39_parent_clock")
    (out/"r38-independent-parent-audit.json").write_bytes(raw(dict(receipt_sha256=h(b),archive_sha256=h(z),
        members=240,boot=q["boot"],scope=q["scope"],cache_semantics=q["cache_semantics"],
        prior_r38_clock_rederived=True,authority=False,execution_permission=False)))
    print("R39 parent: 240/240 exact R38 independent Git and ZIP members",flush=True)
def prior_failure(repo,archive,out):
    d=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-native-condition-r39-48652080690-1"
    b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="8020c6bd3a67aa3a168d8d55f2cb8b359a47c567" and
         r["status"]=="R39_SANDBOX_HOLD" and r["run_id"]=="48652080690" and
         r["tested_head"]=="05d6c90d80239e2debcbc2ef10b085ff56dd1028" and
         r["runner"]=="GitHub Actions 1000448038" and r["independent_runner_certified"] is False and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r39r2_prior_receipt")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==234 and files==r["files"],"r39r2_prior_inventory")
    z=archive.read_bytes()
    need(len(z)==870803 and h(z)=="dfac9847ff1bfbe568f8687127f76ba4ab7b0f6525f927aab079ffe30f978260","r39r2_prior_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[i.filename for i in zz.infolist() if not i.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==234 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r39r2_prior_zip_members")
    j=module(repo/(DIR+"r39_native_condition_join.py"),"r39r2_prior_join")
    rows=[];cpus={};boots=set()
    for mode,wanted_cpu in (("normal",163527459),("optimized",163161248)):
        meter=load(d/("cgroup-"+mode+".json"))
        need(meter["result"]=="HOLD" and meter["refusal"]=="WORKER_NONZERO" and meter["drained"] is True and
             meter["cpu_delta"]["usage_usec"]==wanted_cpu and
             meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"r39r2_prior_meter")
        boots.add(meter["boot_id"]);cpus[mode]=wanted_cpu
        log=(d/(mode+".log")).read_text()
        need("r39_fault_reason:historical_R38_clock_same_scope:r39_clock_native_binding" in log,"r39r2_prior_log")
        q=d/("live-"+mode)/"fresh"
        obs={x["source_plan_pin"]:x for x in load(q/"integration-observations.json")}
        mm={x["observation_pin"]:x for x in load(q/"resource-measurements.json")}
        old={x["source_plan_pin"]:x for x in load(repo/PARENT/("clock-native-"+mode+".json"))}
        fresh=load(d/("clock-native-"+mode+".json"))
        need(len(obs)==len(mm)==len(old)==len(fresh)==3,"r39r2_prior_scope")
        for c in fresh:
            p=c["source_plan_pin"];o=obs[p];m=mm[pin(o)];previous=old[p]
            need(c["scope_pin"]==previous["scope_pin"]==o["scope_pin"] and
                 c["native_observation_pin"]==previous["native_observation_pin"]==pin(o) and
                 c["r36_measurement_sha256"]==pin(m) and
                 previous["r36_measurement_sha256"]!=pin(m) and
                 previous["first"]["boot_id"]!=c["first"]["boot_id"]==meter["boot_id"],
                 "r39r2_prior_distinct_measurement")
            # The original invocation did not persist live prefix pairs.
            # This rederives only the earlier, input-binding rejection,
            # which precedes inspection of any prefix.
            try:j.join(o,m,previous,{})
            except j.JoinHold as e:need(str(e)=="r39_clock_native_binding","r39r2_prior_rejection")
            else:raise ValueError("r39r2_prior_fail_open")
            rows.append(dict(mode=mode,source_plan_pin=p,same_scope=True,same_observation=True,
                different_measurement=True,different_boot=True,rederived_first_rejection="r39_clock_native_binding"))
        need(not (d/("live-resource-prefix-"+mode+".json")).exists() and
             not (d/("joint-conditions-"+mode+".json")).exists(),"r39r2_prior_no_prefix_evidence")
    need(len(boots)==1 and len(rows)==6,"r39r2_prior_domain")
    report=dict(prior_run=r["run_id"],prior_receipt_sha256=h(b),prior_archive_sha256=h(z),
        prior_members=234,prior_zip_crc_ok=True,prior_boot=next(iter(boots)),prior_cpu_usec=cpus,
        prior_binding_refusals_rederived=6,prior_live_prefix_not_saved=True,
        prior_run_remains_failed=True,observations=rows,authority=False,execution_permission=False)
    (out/"r39-r1-obstruction.json").write_bytes(raw(report))
    print("R39 R1 obstruction: 234/234 Git and ZIP members; six exact historical binding refusals rederived",flush=True)
def records(repo,out,mode,pairs):
    j=module(repo/(DIR+"r39_native_condition_join.py"),"r39_join")
    q=out/("live-"+mode)/"fresh"
    obs=load(q/"integration-observations.json");meas=load(q/"resource-measurements.json")
    clocks=load(out/("clock-native-"+mode+".json"))
    prior=load(repo/PARENT/("clock-native-"+mode+".json"))
    fixture=load(out/("clock-fixture-"+mode+".json"))["first"]
    by={x["source_plan_pin"]:x for x in obs};mm={x["observation_pin"]:x for x in meas}
    pp={x["source_plan_pin"]:x for x in pairs};old={x["source_plan_pin"]:x for x in prior}
    need(len(by)==len(mm)==len(pp)==len(clocks)==3 and set(by)==set(pp)==set(old),"r39_join_domain")
    rows=[];faults=[]
    for i,c in enumerate(clocks):
        p=c["source_plan_pin"];o=by[p];m=mm[pin(o)];x=pp[p]
        result=j.join(o,m,c,x);rows.append(result)
        def refuse(label,cx,px,why):
            try:j.join(o,m,cx,px)
            except j.JoinHold as e:need(str(e)==why,"r39_fault_reason:"+label+":"+str(e))
            else:raise ValueError("r39_fault_open:"+label)
            faults.append(dict(source_plan_pin=p,case=label,reason=why,diagnostic_only=True,authority=False))
        refuse("different_contract_positive_fixture",fixture,x,"r39_clock_native_binding")
        refuse("other_native_scope",clocks[(i+1)%len(clocks)],x,"r39_clock_native_binding")
        refuse("historical_R38_clock_same_scope",old[p],x,"r39_clock_native_binding")
        # Deliberately alter just one field in a COPY, not the archived
        # receipt. This synthetic counterexample reaches the next guard.
        changed=copy.deepcopy(old[p]);changed["r36_measurement_sha256"]=pin(m)
        need(changed["first"]["boot_id"]!=c["first"]["boot_id"],"r39r2_prior_boot_distinct")
        refuse("synthetic_old_clock_with_current_measurement_hash",changed,x,"r39_common_process_domain")
        y=copy.deepcopy(x);y["scope_pin"]="0"*64
        refuse("changed_resource_scope",c,y,"r39_prefix_native_binding")
        y=copy.deepcopy(x);y["last"]["inode"]+=1
        refuse("different_group_inode",c,y,"r39_common_process_domain")
        y=copy.deepcopy(x);y["last"]["worker_identity"]["start_ticks"]+=1
        refuse("worker_generation_mismatch",c,y,"r39_common_process_domain")
        y=copy.deepcopy(x);y["last"]["boot_before_ns"]=c["last"]["boot_before_ns"]+1
        y["last"]["boot_after_ns"]=y["last"]["boot_before_ns"]
        refuse("nonoverlapping_resource_sample",c,y,"r39_temporal_overlap")
        y=copy.deepcopy(x);y["last"]["cpu"]["usage_usec"]=x["first"]["cpu"]["usage_usec"]-1
        refuse("cpu_regression",c,y,"r39_cpu_regression")
        y=copy.deepcopy(x);y["last"]["cpu"]["usage_usec"]=j.CPU_LIMIT+1
        refuse("cpu_budget_exceeded",c,y,"r39_prefix_budget")
        y=copy.deepcopy(x);y["last"]=dict(schema="kuuos-r37-cgroup-observation-v1",drained=True)
        refuse("terminal_receipt_as_live_sample",c,y,"r39_live_sample_required")
    need(len(rows)==3 and len(faults)==33,"r39_case_count")
    return rows,faults
def worker(repo,root,out,mode):
    old=module(repo/(DIR+"r38_native_clock_sandbox.py"),"r39_fixed_r38")
    old.setup(root)
    j=module(repo/(DIR+"r39_native_condition_join.py"),"r39_live_join")
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as m
    original=m.inspect;pairs=[]
    def wrapped(*args,**kwargs):
        owner=args[9].owner
        # R38 holds this same RLock over its outer clock bracket.
        with owner._gate:
            w=owner.worker
            pid=w.process.pid if w is not None and w.confirmed else None
            a=j.sample(pid)
            obs,measurement=original(*args,**kwargs)
            need(w is not None and w.confirmed and owner.worker is w and w.process.pid==pid,"r39_owner_worker_changed")
            b=j.sample(pid)
            j.check_sample(a);j.check_sample(b)
            pairs.append(dict(schema="r39-native-prefix-pair-v1",source_plan_pin=obs["source_plan_pin"],
                scope_pin=obs["scope_pin"],observation_pin=m.pin(obs),measurement_sha256=pin(measurement),
                first=a,last=b,owner_gate_retained=True,same_confirmed_worker=True))
            return obs,measurement
    m.inspect=wrapped
    try:old.worker(repo,root,out,mode)
    finally:m.inspect=original
    need(len(pairs)==3,"r39_pair_count")
    # Preserve the actual prefix bytes even if later refusal tests fail.
    (out/("live-resource-prefix-"+mode+".json")).write_bytes(raw(pairs))
    rows,faults=records(repo,out,mode,pairs)
    for name,data in (("joint-conditions",rows),("join-refusals",faults)):
        (out/(name+"-"+mode+".json")).write_bytes(raw(data))
    print("R39",mode,"three co-observed Native resource/clock/context records, 33 join refusal cases; HOLD",flush=True)
def measure(repo,root,out,uid,gid,mode,home,py):
    m=module(repo/(DIR+"r37_whole_worker_observation.py"),"r39_fixed_meter")
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(root),str(out),mode]
    d=m.observation(uid,gid,args,str(root),home,dict(cpu_usec=180_000_000,wall_ns=240_000_000_000))
    d["mode"]=mode;d["invocation_sha256"]=h(raw(args));d["source_main"]=MAIN
    if d["result"]=="OBSERVED_RESEARCH_ONLY":
        q=out/("live-"+mode)
        d["r36_result_sha256"]=h((q/"independent-result.json").read_bytes())
        d["r36_observation_sha256"]=h((q/"fresh/integration-observations.json").read_bytes())
        for name in ("cache","clock-native","clock-fixture","live-resource-prefix","joint-conditions","join-refusals"):
            key="immutable_cache_report_sha256" if name=="cache" else name.replace("-","_")+"_sha256"
            d[key]=h((out/(name+"-"+mode+".json")).read_bytes())
    p=out/("cgroup-"+mode+".json")
    with p.open("xb") as f:f.write(raw(d))
    os.chown(p,uid,gid)
    print("R39",mode,d["result"],d["refusal"],d["cpu_delta"],flush=True)
    need(d["result"]=="OBSERVED_RESEARCH_ONLY" and d["refusal"] is None,"r39_worker_hold")
def finish(repo,out):
    ia=module(repo/(DIR+"r38_native_clock_independent_r2.py"),"r39_clock_audit")
    q=ia.audit(repo,out);parent=load(out/"r38-independent-parent-audit.json")
    prior=load(out/"r39-r1-obstruction.json")
    need(q["boot"]!=prior["prior_boot"] and prior["prior_binding_refusals_rederived"]==6,"r39r2_fresh_boot")
    need(q["boot"]!=parent["boot"] and q["scope"]==parent["scope"] and
         q["cache_semantics"]==parent["cache_semantics"],"r39_parent_scope")
    projections=[]
    for mode in ("normal","optimized"):
        m=load(out/("cgroup-"+mode+".json"))
        pp=out/("live-resource-prefix-"+mode+".json");p=load(pp)
        a=out/("joint-conditions-"+mode+".json");b=out/("join-refusals-"+mode+".json")
        need(m["live_resource_prefix_sha256"]==h(pp.read_bytes()) and m["joint_conditions_sha256"]==h(a.read_bytes()) and
             m["join_refusals_sha256"]==h(b.read_bytes()),"r39_terminal_binding")
        rows,faults=records(repo,out,mode,p)
        need(raw(rows)==a.read_bytes() and raw(faults)==b.read_bytes(),"r39_exact_rederive")
        need(m["start_cpu"]==dict(usage_usec=0,user_usec=0,system_usec=0) and m["drained"] is True,"r39_initial_meter")
        for x in p:
            for s in (x["first"],x["last"]):
                root=s["root_identity"];child=s["worker_identity"]
                need(s["boot_id"]==m["boot_id"] and s["cgroup"]==m["cgroup"] and s["inode"]==m["inode"] and
                     all(root[k]==m["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and
                     any(all(child[k]==v[k] for k in ("pid","start_ticks","cgroup")) for v in m["members_sampled"]) and
                     all(0<=s["cpu"][k]<=m["end_cpu"][k] for k in s["cpu"]),"r39_supervisor_crosscheck")
        projections.append([{k:x[k] for k in ("source_plan_pin","scope_pin","native_observation_pin",
            "owner_history_sha256","cycle_point","qualification","obstruction_reasons")} for x in rows])
    need(projections[0]==projections[1],"r39_mode_semantics")
    result=dict(status="R39_R2_JOINT_NATIVE_CONDITION_OBSERVATION_SANDBOX_PASS",source_main=MAIN,
        prior_failure_members=234,prior_failure_sha256=h((out/"r39-r1-obstruction.json").read_bytes()),
        prior_binding_refusals_rederived=6,original_join_guard_unchanged=True,prior_failure_retained=True,
        R38_independent_members_rehashed=240,R38_parent_sha256=h((out/"r38-independent-parent-audit.json").read_bytes()),
        live_prefix_pairs=6,live_prefix_samples=12,joint_native_observations=6,
        join_refusal_tests=66,terminal_supervisor_crosscheck=True,exact_R38_scope_and_cache_semantics=True,
        local_native_contract_expired=6,research_resource_prefix_within_budget=6,
        current_resource_measurements_fresh=True,original_native_contract_unchanged=True,
        external_time_authority_verified=False,production_clock_validated=False,
        production_resource_policy="HOLD",current_native_execution_eligibility="HOLD",native_promotion="HOLD",
        current_compute_admission=False,authority=False,execution_permission=False,host_invoked=False,
        production_activation=False,observation_not_capability=True,independent_runner_certified=False,
        universal_budget_feasibility=False,fresh_cpu_usec=q["cpu_usec"])
    (out/"r39-result.json").write_bytes(raw(result));print(raw(result).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="prior-failure":prior_failure(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),sys.argv[5])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
