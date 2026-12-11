"""R40 R4 Sandbox: fixed historical reconstruction reuse, unchanged live guards and budget.
The same R39/R38/R37/R36 work and refusal tests execute unchanged. The new
research policy evaluates hypothetical demands while the worker is alive.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
PARENT="research/minimal_core/evidence/integration/reassembly-v9-r21-native-condition-r39-r2-independent-48663325288-1"
BOOT="e7e0226a-defa-46f0-8eea-32bc78c2f57d"
KEYS=("usage_usec","user_usec","system_usec")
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
    need(blob(b)=="c8ed03b005e29be245f7ee31905fe24ee928ac59" and
         r["status"]=="R39_R2_INDEPENDENT_JOINT_NATIVE_CONDITION_OBSERVATION_PASS" and
         r["run_id"]=="48663325288" and r["tested_head"]=="ceb8b0034aacd4764a9a11a8e0c209d499500204" and
         r["independent_runner_certified"] is True and r["independent_joint_reference"] is True and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r40_parent")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==247 and files==r["files"],"r40_parent_inventory")
    z=archive.read_bytes()
    need(len(z)==885164 and h(z)=="84e70c1c2632f95937467b7c5703e04abe8ddef56664ee45af074f86f3edcf54","r40_parent_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==247 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r40_parent_zip_members")
    ia=module(repo/(DIR+"r39_native_condition_independent.py"),"r40_R39_audit");q=ia.audit(repo,d)
    need(q["boot"]==BOOT==r["independent_boot_id"] and q["cpu_usec"]==r["fresh_cpu_usec"] and
         q["additional_refusals"]==load(d/"additional-join-refusals.json"),"r40_parent_reference")
    (out/"r39-independent-parent-audit.json").write_bytes(raw(dict(**q,members=247,receipt_sha256=h(b),
         archive_sha256=h(z),archive_crc_ok=True,authority=False,execution_permission=False)))
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40_policy_definition")
    (out/"r40-policy-definition.json").write_bytes(p.policy_bytes())
    print("R40 parent: 247/247 exact R39 independent Git and ZIP members",flush=True)
def prior_failure(repo,archive,out):
    d=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-native-resource-policy-r40-48669205109-1"
    b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="08c57a79de62e3a2611546f8bd8a26002c2e70b8" and
         r["status"]=="R40_SANDBOX_HOLD" and r["run_id"]=="48669205109" and
         r["tested_head"]=="748cad8abc9107699e4c9202e2c085c3021a0920" and
         r["runner"]=="GitHub Actions 1000448055" and r["independent_runner_certified"] is False and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r40r2_prior_receipt")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==207 and files==r["files"],"r40r2_prior_inventory")
    z=archive.read_bytes()
    need(len(z)==843682 and h(z)=="c3944f5877c95fb9b05619beba0d3c78fbbae95b9926244875d05c266dd5fdaf","r40r2_prior_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==207 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r40r2_prior_zip_members")
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40r2_fixed_policy")
    need((d/"r40-policy-definition.json").read_bytes()==p.policy_bytes(),"r40r2_policy_unchanged")
    cpus={}
    for mode,expected in (("normal",10015221),("optimized",11726452)):
        t=load(d/("cgroup-"+mode+".json"));sv=d/("supervisor-anchor-"+mode+".json")
        need(t["result"]=="HOLD" and t["refusal"]=="WORKER_NONZERO" and t["exit_code"]==1 and
             t["drained"] is True and t["boot_id"]=="bc1a934c-de04-4174-9cad-7b81649de04d" and
             t["cpu_delta"]["usage_usec"]==expected and t["limits"]==dict(cpu_usec=p.CPU,wall_ns=p.WALL) and
             t["supervisor_anchor_sha256"]==h(sv.read_bytes()) and
             t["invocation_sha256"]==load(sv)["invocation_sha256"],"r40r2_prior_meter")
        log=(d/(mode+".log")).read_text()
        need("AttributeError: 'SpawnProcess' object has no attribute 'poll'" in log and
             "w.process.poll() is None" in log,"r40r2_prior_api_obstruction")
        need((d/("live-headroom-"+mode+".json")).read_bytes()==b"[]\n" and
             not (d/("policy-faults-"+mode+".json")).exists(),"r40r2_prior_no_policy_observation")
        cpus[mode]=expected
    report=dict(prior_run=r["run_id"],prior_receipt_sha256=h(b),prior_archive_sha256=h(z),prior_members=207,
        prior_zip_crc_ok=True,prior_boot="bc1a934c-de04-4174-9cad-7b81649de04d",prior_cpu_usec=cpus,
        obstruction="SpawnProcess has no poll method",prior_failed_before_headroom_observation=True,
        policy_bytes_unchanged=True,prior_run_remains_failed=True,authority=False,execution_permission=False)
    (out/"r40-r1-obstruction.json").write_bytes(raw(report))
    print("R40 R1 obstruction: 207/207 Git and ZIP members; actual SpawnProcess API mismatch retained",flush=True)
def prior_r2_failure(repo,archive,out):
    d=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-native-resource-policy-r40-r2-48671061805-1"
    b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="b7bfe0eb69b979fae0085908215b52c7e327dfa1" and
         r["status"]=="R40_R2_SANDBOX_HOLD" and r["run_id"]=="48671061805" and
         r["tested_head"]=="0f03b5f2978240117a0f58a8101ddd0cc31833d9" and
         r["runner"]=="GitHub Actions 1000448058" and r["independent_runner_certified"] is False and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r40r3_prior_receipt")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==208 and files==r["files"],"r40r3_prior_inventory")
    z=archive.read_bytes()
    need(len(z)==850198 and h(z)=="91331d506e7c40d82b294bc384c7293a8f2fc7437943d855ee6155241db197a1","r40r3_prior_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==208 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r40r3_prior_zip_members")
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40r3_fixed_policy")
    need((d/"r40-policy-definition.json").read_bytes()==p.policy_bytes(),"r40r3_policy_unchanged")
    cpus={};count=0;fits=0;refused=0;scopes=[]
    for mode,expected in (("normal",164890885),("optimized",166963276)):
        t=load(d/("cgroup-"+mode+".json"));sv=d/("supervisor-anchor-"+mode+".json")
        a=load(sv)["anchor"]
        need(t["result"]=="HOLD" and t["refusal"]=="WORKER_NONZERO" and t["exit_code"]==1 and
             t["drained"] is True and t["boot_id"]=="a35b7acc-9213-4efa-91fb-464ebb198c4f" and
             t["cpu_delta"]["usage_usec"]==expected and t["limits"]==dict(cpu_usec=p.CPU,wall_ns=p.WALL) and
             t["supervisor_anchor_sha256"]==h(sv.read_bytes()) and
             t["invocation_sha256"]==load(sv)["invocation_sha256"],"r40r3_prior_meter")
        log=(d/(mode+".log")).read_text()
        need("r36_wrong_refusal:stopped_worker:r40_worker_alive_before" in log and
             "AttributeError: 'SpawnProcess' object has no attribute 'poll'" not in log,"r40r3_prior_refusal_interception")
        rows=load(d/("live-headroom-"+mode+".json"))
        need(len(rows)==3 and len({x["source_plan_pin"] for x in rows})==3 and
             not (d/("policy-faults-"+mode+".json")).exists() and
             not (d/"r40-result.json").exists(),"r40r3_prior_partial")
        projection=[]
        for x in rows:
            need(x["worker_multiprocessing_alive_both"] is True and x["owner_gate_retained"] is True and
                 x["fixture_demand_only"] is True and x["authority"] is False and x["execution_permission"] is False and
                 x["anchor_sha256"]==pin(a) and x["policy_sha256"]==h(p.policy_bytes()),"r40r3_prior_binding")
            for label in ("first","last"):
                sample=x[label];evaluations=x[label+"_evaluations"]
                need(sample["boot_id"]==t["boot_id"] and sample["cgroup"]==t["cgroup"] and sample["inode"]==t["inode"] and
                     all(0<=sample["cpu"][k]<=t["end_cpu"][k] for k in KEYS) and
                     all(sample["root_identity"][k]==t["root_identity"][k] for k in ("pid","start_ticks","cgroup")) and
                     any(all(sample["worker_identity"][k]==v[k] for k in ("pid","start_ticks","cgroup")) for v in t["members_sampled"]),
                     "r40r3_prior_scope")
                need(evaluations==check_actual(p,a,sample),"r40r3_prior_arithmetic")
                count+=len(evaluations);fits+=int(evaluations["small"]["numerical_headroom_observed"])
                refused+=sum(not v["numerical_headroom_observed"] for k,v in evaluations.items() if k!="small")
            projection.append([x[k] for k in ("source_plan_pin","scope_pin","native_observation_pin")])
        scopes.append(projection);cpus[mode]=expected
    need(count==48 and fits==12 and refused==36 and scopes[0]==scopes[1],"r40r3_prior_counts")
    report=dict(prior_run=r["run_id"],prior_receipt_sha256=h(b),prior_archive_sha256=h(z),prior_members=208,
        prior_zip_crc_ok=True,prior_boot="a35b7acc-9213-4efa-91fb-464ebb198c4f",prior_cpu_usec=cpus,
        prior_partial_headroom_evaluations_rederived=48,prior_small_demand_fits=12,prior_large_demand_refusals=36,
        stopped_worker_refusal_intercepted=True,prior_run_remains_failed=True,
        prior_full_native_audit_not_completed=True,policy_bytes_unchanged=True,authority=False,execution_permission=False)
    (out/"r40-r2-obstruction.json").write_bytes(raw(report))
    print("R40 R2 obstruction: 208/208 Git and ZIP members; 48 partial headroom evaluations rederived; original stopped-worker refusal intercepted",flush=True)
def prior_r3_failure(repo,archive,out):
    d=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-native-resource-policy-r40-r3-48672911131-1"
    b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="2bb6fdeacec68de463ed953a8ec4d9bc2e758199" and
         r["status"]=="R40_R3_SANDBOX_HOLD" and r["run_id"]=="48672911131" and
         r["tested_head"]=="5578d9c0f92eb0ff22d7a61332aa9ed33e25f250" and
         r["runner"]=="GitHub Actions 1000448061" and r["independent_runner_certified"] is False and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r40r4_prior_receipt")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==207 and files==r["files"],"r40r4_prior_inventory")
    z=archive.read_bytes()
    need(len(z)==843237 and h(z)=="c55678596d5fc8396af0a11baab14f65a040241df562b6c2aa0fad961cda42be","r40r4_prior_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==207 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r40r4_prior_zip_members")
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40r4_fixed_policy")
    need((d/"r40-policy-definition.json").read_bytes()==p.policy_bytes(),"r40r4_prior_policy")
    cpus={}
    for mode,expected in (("normal",180012303),("optimized",180036106)):
        t=load(d/("cgroup-"+mode+".json"));sv=d/("supervisor-anchor-"+mode+".json")
        need(t["result"]=="HOLD" and t["refusal"]=="CPU_BUDGET" and t["exit_code"]==-9 and
             t["drained"] is True and t["boot_id"]=="f5d10c9d-395a-41cd-8051-04606f817e0e" and
             t["cpu_delta"]["usage_usec"]==expected>p.CPU and t["limits"]==dict(cpu_usec=p.CPU,wall_ns=p.WALL) and
             t["supervisor_anchor_sha256"]==h(sv.read_bytes()) and
             t["invocation_sha256"]==load(sv)["invocation_sha256"],"r40r4_prior_cpu_obstruction")
        need(not (d/("live-headroom-"+mode+".json")).exists() and
             not (d/("policy-faults-"+mode+".json")).exists(),"r40r4_prior_unfinished")
        cpus[mode]=expected
    need(not (d/"r40-result.json").exists(),"r40r4_no_retroactive_pass")
    prior=load(d/"r40-r2-obstruction.json")
    need(prior["prior_partial_headroom_evaluations_rederived"]==48 and prior["prior_run_remains_failed"] is True,
         "r40r4_prior_R2")
    record=dict(prior_run=r["run_id"],prior_receipt_sha256=h(b),prior_archive_sha256=h(z),prior_members=207,
        prior_zip_crc_ok=True,prior_boot="f5d10c9d-395a-41cd-8051-04606f817e0e",
        prior_cpu_lower_bounds_usec=cpus,unchanged_cpu_limit_usec=p.CPU,both_refused_cpu_budget=True,
        prior_run_remains_failed=True,prior_total_completion_cost_unknown=True,universal_budget_feasibility=False,
        authority=False,execution_permission=False)
    (out/"r40-r3-obstruction.json").write_bytes(raw(record))
    print("R40 R3 obstruction: 207/207 Git and ZIP members; both fixed CPU budget refusals retained",flush=True)
def confirmed_alive(w):
    # Native R8 uses multiprocessing get_context("spawn").Process.
    # Inspect only the parent-owned process, while holding the owner gate.
    return w is not None and w.confirmed is True and w.process.is_alive() is True and w.process.exitcode is None
def check_actual(p,a,s):
    rows={k:p.evaluate(p.policy_bytes(),a,s,d) for k,d in p.demands().items()}
    need("CPU_HEADROOM" in rows["cpu_full"]["insufficiency_reasons"] and
         "ELAPSED_HEADROOM" in rows["elapsed_full"]["insufficiency_reasons"] and
         rows["both_full"]["insufficiency_reasons"]==["CPU_HEADROOM","ELAPSED_HEADROOM"],"r40_actual_insufficient")
    need(all(all(x[k]==v for k,v in p.FLAGS.items()) for x in rows.values()),"r40_flags")
    return rows
def negatives(p,a,s):
    """Synthetic arithmetic and input faults; no actual reservations."""
    cases=[]
    policy=p.policy_bytes();d=p.demands()["small"]
    # Both headroom inequalities are exactly tight in this constructed case.
    x=copy.deepcopy(s);x["cpu"]["usage_usec"]=p.CPU-p.CPU_FLOOR-d["cpu_usec"]
    x["boot_after_ns"]=a["start"]["boot_before_ns"]+p.WALL-p.WALL_FLOOR-d["elapsed_ns"]
    x["boot_before_ns"]=x["boot_after_ns"]
    def check(label,z,w):
        r=p.evaluate(policy,a,z,d)
        need(r["insufficiency_reasons"]==w,"r40_boundary:"+label)
        cases.append(dict(case=label,synthetic=True,reasons=w))
    check("both_exact_boundary",x,[])
    y=copy.deepcopy(x);y["cpu"]["usage_usec"]+=1
    check("cpu_one_microsecond_over",y,["CPU_HEADROOM"])
    y=copy.deepcopy(x);y["boot_before_ns"]+=1;y["boot_after_ns"]+=1
    check("elapsed_one_nanosecond_over",y,["ELAPSED_HEADROOM"])
    y["cpu"]["usage_usec"]+=1
    check("both_one_unit_over",y,["CPU_HEADROOM","ELAPSED_HEADROOM"])
    def reject(label,pp,aa,ss,dd,reason):
        try:p.evaluate(pp,aa,ss,dd)
        except p.PolicyHold as e:need(str(e)==reason,"r40_fault_reason:"+label+":"+str(e))
        else:raise ValueError("r40_fault_open:"+label)
        cases.append(dict(case=label,synthetic=True,refusal=reason))
    reject("unapproved_policy_bytes",policy+b" ",a,s,d,"r40_policy_pin")
    altered=p.definition();altered["cpu_limit_usec"]+=1
    reject("increased_cpu_policy",raw(altered),a,s,d,"r40_policy_pin")
    reject("boolean_demand",policy,a,s,dict(d,cpu_usec=True),"r40_demand_domain")
    reject("wrong_cpu_unit",policy,a,s,dict(d,cpu_unit="cost_units"),"r40_demand_domain")
    reject("unapproved_cost_conversion",policy,a,s,dict(d,mission_cost_units=1),"r40_demand_domain")
    reject("terminal_receipt_not_live",policy,a,dict(s,terminal_receipt=True),d,"r40_live_sample")
    reject("other_boot",policy,a,dict(s,boot_id="different-boot"),d,"r40_boot_mismatch")
    reject("sample_before_anchor",policy,a,dict(s,boot_before_ns=0,boot_after_ns=0),d,"r40_sample_time")
    y=copy.deepcopy(s);y["cpu"]["usage_usec"]=-1
    reject("negative_cpu",policy,a,y,d,"r40_cpu_domain")
    need(len(cases)==13,"r40_fault_count");return cases
def worker_inner(repo,root,out,mode,anchor_json):
    r39=module(repo/(DIR+"r39_native_condition_sandbox_r2.py"),"r40_fixed_R39")
    old=module(repo/(DIR+"r38_native_clock_sandbox.py"),"r40_setup");old.setup(root)
    j=module(repo/(DIR+"r39_native_condition_join.py"),"r40_live_sample")
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40_policy")
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as m
    a=json.loads(anchor_json);need(raw(a).decode()==anchor_json,"r40_anchor_bytes")
    original=m.inspect;rows=[];inactive=[]
    def wrapped(*args,**kwargs):
        owner=args[9].owner
        with owner._gate:
            w=owner.worker
            if not confirmed_alive(w):
                # The lower non-effect inspection owns the established
                # refusal semantics. Do not sample an inactive worker, and
                # do not allow even an unexpected positive result to escape.
                n=len(rows)
                try:original(*args,**kwargs)
                except ValueError as exc:
                    need(len(rows)==n,"r40r3_inactive_emission")
                    inactive.append(dict(reason=str(exc),headroom_record_emitted=False,
                        original_refusal_propagated=True,authority=False,execution_permission=False))
                    raise
                raise ValueError("r40r3_inactive_original_returned")
            pid=w.process.pid;s=j.sample(pid);j.check_sample(s)
            first=check_actual(p,a,s)
            obs,meas=original(*args,**kwargs)
            need(owner.worker is w and confirmed_alive(w) and w.process.pid==pid,"r40_worker_alive_after")
            t=j.sample(pid);j.check_sample(t)
            last=check_actual(p,a,t)
            rows.append(dict(schema="r40-native-headroom-pair-v1",source_plan_pin=obs["source_plan_pin"],
                scope_pin=obs["scope_pin"],native_observation_pin=m.pin(obs),measurement_sha256=pin(meas),
                anchor_sha256=pin(a),policy_sha256=h(p.policy_bytes()),first=s,last=t,
                first_evaluations=first,last_evaluations=last,owner_gate_retained=True,
                worker_multiprocessing_alive_both=True,fixture_demand_only=True,authority=False,execution_permission=False))
            # Append each completed observation before the remaining tests;
            # SIGKILL cannot run a finally block.
            with (out/("headroom-observed-"+mode+"-"+str(len(rows))+".json")).open("xb") as f:
                f.write(raw(rows[-1]));f.flush();os.fsync(f.fileno())
            return obs,meas
    m.inspect=wrapped
    try:r39.worker(repo,root,out,mode)
    finally:
        m.inspect=original
        (out/("live-headroom-"+mode+".json")).write_bytes(raw(rows))
        (out/("inactive-worker-refusals-"+mode+".json")).write_bytes(raw(inactive))
    need(len(rows)==3 and len({x["source_plan_pin"] for x in rows})==3,"r40_actual_rows")
    need(len(inactive)==1 and "HOLD:inactive_generation" in inactive[0]["reason"] and
         inactive[0]["headroom_record_emitted"] is False and inactive[0]["original_refusal_propagated"] is True,
         "r40r3_stopped_worker_refusal")
    faults=negatives(p,a,rows[0]["first"])
    (out/("policy-faults-"+mode+".json")).write_bytes(raw(faults))
    print("R40",mode,"three live headroom pairs, 24 demand observations, 13 synthetic policy cases",flush=True)
def worker(repo,root,out,mode,anchor_json):
    old=module(repo/(DIR+"r38_native_clock_sandbox.py"),"r40r4_bootstrap");old.setup(root)
    cache=module(repo/(DIR+"r40_exact_historical_decode_reuse.py"),"r40r4_history_reuse")
    with cache.install(root) as memos:
        report=dict(scope="single_invocation_historical_reconstruction_only",source_main=MAIN,
            current_file_reads_cached=False,current_owner_worker_clock_checks_cached=False,
            source_modules_unchanged=True,authority=False,execution_permission=False)
        try:
            worker_inner(repo,root,out,mode,anchor_json)
            report["stats"]=[m.audit() for m in memos];report["complete"]=True
        finally:
            if "stats" not in report:report["stats"]=[m.metrics() for m in memos];report["complete"]=False
            (out/("historical-reuse-"+mode+".json")).write_bytes(raw(report))
            print("R40 R4 historical reuse",mode,raw(report).decode(),flush=True)
def measure(repo,root,out,uid,gid,mode,home,py):
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40_supervisor_policy")
    m=module(repo/(DIR+"r37_whole_worker_observation.py"),"r40_fixed_meter")
    a=p.anchor();anchor_json=raw(a).decode()
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(root),str(out),mode,anchor_json]
    d=m.observation(uid,gid,args,str(root),home,dict(cpu_usec=p.CPU,wall_ns=p.WALL))
    z=p.stamp()
    supervisor=dict(schema="r40-supervisor-invocation-anchor-v1",anchor=a,after=z,invocation_sha256=h(raw(args)),
        anchor_precedes_meter_start=True,policy_sha256=h(p.policy_bytes()),authority=False,execution_permission=False)
    sp=out/("supervisor-anchor-"+mode+".json")
    with sp.open("xb") as f:f.write(raw(supervisor))
    os.chown(sp,uid,gid)
    d["mode"]=mode;d["invocation_sha256"]=supervisor["invocation_sha256"];d["source_main"]=MAIN
    d["supervisor_anchor_sha256"]=h(sp.read_bytes())
    if d["result"]=="OBSERVED_RESEARCH_ONLY":
        q=out/("live-"+mode)
        d["r36_result_sha256"]=h((q/"independent-result.json").read_bytes())
        d["r36_observation_sha256"]=h((q/"fresh/integration-observations.json").read_bytes())
        for name in ("cache","clock-native","clock-fixture","live-resource-prefix","joint-conditions","join-refusals","live-headroom","policy-faults","inactive-worker-refusals","historical-reuse"):
            key="immutable_cache_report_sha256" if name=="cache" else name.replace("-","_")+"_sha256"
            d[key]=h((out/(name+"-"+mode+".json")).read_bytes())
    path=out/("cgroup-"+mode+".json")
    with path.open("xb") as f:f.write(raw(d))
    os.chown(path,uid,gid)
    print("R40",mode,d["result"],d["refusal"],d["cpu_delta"],flush=True)
    need(d["result"]=="OBSERVED_RESEARCH_ONLY" and d["refusal"] is None,"r40_worker_hold")
def finish(repo,out):
    ia=module(repo/(DIR+"r39_native_condition_independent.py"),"r40_independent_R39_audit")
    q=ia.audit(repo,out);prior=load(out/"r39-independent-parent-audit.json")
    failure=load(out/"r40-r1-obstruction.json")
    failure2=load(out/"r40-r2-obstruction.json")
    failure3=load(out/"r40-r3-obstruction.json")
    need(q["boot"]!=failure3["prior_boot"] and failure3["both_refused_cpu_budget"] is True,"r40r4_fresh_boot")
    need(q["boot"]!=failure2["prior_boot"] and failure2["prior_partial_headroom_evaluations_rederived"]==48 and
         failure2["prior_full_native_audit_not_completed"] is True,"r40r3_fresh_boot")
    need(q["boot"]!=failure["prior_boot"] and failure["prior_failed_before_headroom_observation"] is True,"r40r2_fresh_boot")
    need(q["boot"]!=BOOT and all(q[k]==prior[k] for k in
         ("scope","cache_semantics","joint_semantics","refusal_semantics","additional_refusals")) and
         not set(q["fixture_ids"])&set(prior["fixture_ids"]),"r40_R39_scope")
    p=module(repo/(DIR+"r40_scoped_resource_policy.py"),"r40_finish_policy")
    need((out/"r40-policy-definition.json").read_bytes()==p.policy_bytes(),"r40_definition")
    stats={};fault_sets=[];scope_sets=[];reuse={};journaled=0
    for mode in ("normal","optimized"):
        need(ia.semantic(out/("live-"+mode))==ia.semantic(repo/PARENT/("live-"+mode)),"r40_R39_baseline")
        t=load(out/("cgroup-"+mode+".json"));sp=out/("supervisor-anchor-"+mode+".json");sv=load(sp);a=sv["anchor"];s=a["start"];z=sv["after"]
        p.check_stamp(s);p.check_stamp(z)
        need(t["supervisor_anchor_sha256"]==h(sp.read_bytes()) and t["invocation_sha256"]==sv["invocation_sha256"] and
             sv["anchor_precedes_meter_start"] is True and sv["policy_sha256"]==h(p.policy_bytes()) and
             s["boot_id"]==z["boot_id"]==t["boot_id"] and s["wall_ns"]<=t["start_wall_ns"]<=t["end_wall_ns"]<=z["wall_ns"] and
             s["boot_after_ns"]<=z["boot_before_ns"] and z["boot_after_ns"]-s["boot_before_ns"]<=p.WALL and
             s["wall_ns"]<=z["wall_ns"] and
             z["boot_before_ns"]-s["boot_after_ns"]-p.MARGIN<=z["wall_ns"]-s["wall_ns"]<=z["boot_after_ns"]-s["boot_before_ns"]+p.MARGIN,
             "r40_supervisor_anchor")
        ip=out/("inactive-worker-refusals-"+mode+".json");ii=load(ip)
        need(t["inactive_worker_refusals_sha256"]==h(ip.read_bytes()) and len(ii)==1 and
             "HOLD:inactive_generation" in ii[0]["reason"] and ii[0]["headroom_record_emitted"] is False and
             ii[0]["original_refusal_propagated"] is True and ii[0]["authority"] is False and
             ii[0]["execution_permission"] is False,"r40r3_inactive_binding")
        rp=out/("historical-reuse-"+mode+".json");rr=load(rp)
        need(t["historical_reuse_sha256"]==h(rp.read_bytes()) and rr["complete"] is True and
             rr["scope"]=="single_invocation_historical_reconstruction_only" and rr["source_main"]==MAIN and
             rr["current_file_reads_cached"] is False and rr["current_owner_worker_clock_checks_cached"] is False and
             rr["source_modules_unchanged"] is True and rr["authority"] is False and rr["execution_permission"] is False and
             {v["label"] for v in rr["stats"]}=={"Archive.restore","terminal_read.replay_record"} and len(rr["stats"])==2,
             "r40r4_history_reuse_binding")
        for v in rr["stats"]:
            need(v["hits"]>0 and v["entries"]>0 and v["entries"]<=128 and v["calls"]==v["hits"]+v["misses"]+v["bypasses"] and
                 all(v[k] is True for k in ("exact_original_recheck","changed_input_refused","failed_result_not_cached","immutable_bytes_or_fresh_copy")),
                 "r40r4_exact_reuse_audit")
        reuse[mode]=rr["stats"]
        hp=out/("live-headroom-"+mode+".json");fp=out/("policy-faults-"+mode+".json")
        need(t["live_headroom_sha256"]==h(hp.read_bytes()) and t["policy_faults_sha256"]==h(fp.read_bytes()),"r40_terminal_binding")
        rows=load(hp);pairs={x["source_plan_pin"]:x for x in load(out/("live-resource-prefix-"+mode+".json"))}
        joint={x["source_plan_pin"]:x for x in load(out/("joint-conditions-"+mode+".json"))}
        need(len(rows)==len(pairs)==len(joint)==3 and {x["source_plan_pin"] for x in rows}==set(pairs)==set(joint),"r40_scope_domain")
        for index,x in enumerate(rows,1):
            need((out/("headroom-observed-"+mode+"-"+str(index)+".json")).read_bytes()==raw(x),"r40r4_append_observation")
            journaled+=1
        fits=0;insufficient=0;forced=0;projection=[]
        for x in rows:
            k=x["source_plan_pin"];y=pairs[k];j=joint[k];aa,bb=x["first"],x["last"]
            need(x["schema"]=="r40-native-headroom-pair-v1" and
                 x["scope_pin"]==y["scope_pin"]==j["scope_pin"] and
                 x["native_observation_pin"]==y["observation_pin"]==j["native_observation_pin"] and
                 x["measurement_sha256"]==y["measurement_sha256"]==j["r36_measurement_sha256"] and
                 x["anchor_sha256"]==pin(a) and x["policy_sha256"]==h(p.policy_bytes()) and
                 x["owner_gate_retained"] is True and x["worker_multiprocessing_alive_both"] is True and
                 x["fixture_demand_only"] is True and x["authority"] is False and x["execution_permission"] is False and
                 j["qualification"]=="HOLD" and j["local_native_contract_time_condition"] is False,"r40_native_binding")
            need(s["boot_after_ns"]<=y["first"]["boot_after_ns"]<=aa["boot_before_ns"]<=aa["boot_after_ns"]<=
                 bb["boot_before_ns"]<=bb["boot_after_ns"]<=y["last"]["boot_before_ns"]<=z["boot_before_ns"],
                 "r40_nested_intervals")
            for label,v in (("first",aa),("last",bb)):
                need(all(v[n]==y["first"][n]==y["last"][n] for n in
                     ("boot_id","cgroup","inode","root_identity","worker_identity")) and
                     all(y["first"]["cpu"][n]<=aa["cpu"][n]<=bb["cpu"][n]<=y["last"]["cpu"][n]<=t["end_cpu"][n] for n in KEYS),
                     "r40_sample_scope")
                expected=check_actual(p,a,v)
                need(expected==x[label+"_evaluations"],"r40_evaluation_rederive")
                # Independent subtraction check; never infer a reservation.
                for name,r in expected.items():
                    d=r["demand"];cpu=180000000-v["cpu"]["usage_usec"]-100000-d["cpu_usec"]
                    elapsed=240000000000-(v["boot_after_ns"]-s["boot_before_ns"])-250000000-d["elapsed_ns"]
                    reasons=(["CPU_HEADROOM"] if cpu<0 else [])+(["ELAPSED_HEADROOM"] if elapsed<0 else [])
                    need(r["cpu_slack_after_request_and_floor_usec"]==cpu and r["elapsed_slack_after_request_and_floor_ns"]==elapsed and
                         r["insufficiency_reasons"]==reasons and r["numerical_headroom_observed"] is (not reasons),"r40_independent_arithmetic")
                    if name=="small":
                        fits+=not reasons;insufficient+=bool(reasons)
                    else:
                        need(bool(reasons),"r40_full_demand_not_refused");forced+=1
            projection.append({n:x[n] for n in ("source_plan_pin","scope_pin","native_observation_pin","fixture_demand_only")})
        need(fits+insufficient==6 and fits>=1 and forced==18,"r40_demand_counts")
        actual_faults=negatives(p,a,rows[0]["first"]);need(raw(actual_faults)==fp.read_bytes(),"r40_fault_rederive")
        fault_sets.append(actual_faults);scope_sets.append(projection)
        stats[mode]=dict(small_demand_fits=fits,small_demand_insufficient=insufficient,full_demand_refusals=forced,
             terminal_cpu_usec=t["cpu_delta"]["usage_usec"],terminal_supervisor_elapsed_upper_ns=z["boot_after_ns"]-s["boot_before_ns"])
    need(scope_sets[0]==scope_sets[1] and fault_sets[0]==fault_sets[1],"r40_mode_scope")
    need(journaled==6,"r40r4_journal_domain")
    report=dict(status="R40_R4_SCOPED_RESOURCE_HEADROOM_SANDBOX_PASS",source_main=MAIN,
        prior_r3_failure_members=207,prior_r3_failure_sha256=h((out/"r40-r3-obstruction.json").read_bytes()),
        prior_cpu_budget_refusals_retained=True,unchanged_cpu_budget=True,historical_reuse_metrics=reuse,
        historical_decode_replay_only=True,current_observation_paths_not_cached=True,incremental_headroom_observations=journaled,
        prior_r2_failure_members=208,prior_r2_failure_sha256=h((out/"r40-r2-obstruction.json").read_bytes()),
        prior_r2_partial_evaluations_rederived=48,original_stopped_worker_refusals_preserved=2,
        inactive_worker_headroom_records=0,
        prior_failure_members=207,prior_failure_sha256=h((out/"r40-r1-obstruction.json").read_bytes()),
        prior_api_obstruction_retained=True,original_policy_unchanged=True,actual_multiprocessing_liveness_checks=12,
        R39_independent_members_rehashed=247,R39_parent_sha256=h((out/"r39-independent-parent-audit.json").read_bytes()),
        policy_sha256=h(p.policy_bytes()),cpu_limit_usec=p.CPU,elapsed_limit_ns=p.WALL,
        research_cpu_reserve_floor_usec=p.CPU_FLOOR,research_elapsed_reserve_floor_ns=p.WALL_FLOOR,
        actual_native_headroom_pairs=6,actual_live_samples=12,actual_hypothetical_demand_evaluations=48,
        actual_full_demand_refusals=36,synthetic_policy_checks=26,mode_stats=stats,
        R39_scope_and_refusals_preserved=True,local_native_contract_expired=6,original_native_contract_unchanged=True,
        same_owner_gate_and_group=True,supervisor_earlier_anchor_bound=True,independent_runner_certified=False,
        production_policy_certified=False,universal_budget_feasibility=False,fixture_demand_only=True,**p.FLAGS)
    (out/"r40-result.json").write_bytes(raw(report));print(raw(report).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="prior-failure":prior_failure(*map(Path,sys.argv[2:]))
    elif op=="prior-r2-failure":prior_r2_failure(*map(Path,sys.argv[2:]))
    elif op=="prior-r3-failure":prior_r3_failure(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),sys.argv[5],sys.argv[6])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
