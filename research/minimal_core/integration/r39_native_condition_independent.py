"""R39 R2 independent exact scope/interval/resource evidence reconstruction.
The fixed R2 candidate runs afresh on a different boot. Independently
derived diagnostics authenticate no arbitrary caller and grant no authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,re,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
STEM="research/minimal_core/evidence/integration/reassembly-v9-r21-native-condition-r39-r2-48658593204-1"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
BOOT="0fd72299-d4ed-42ff-a046-e913e295403d"
RUNNER="GitHub Actions 1000448040"
RUN="48658593204"
CONTRACT="2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54"
LIMIT=180_000_000
KEYS=("usage_usec","user_usec","system_usec")
FALSE=("authority","execution_permission","host_invoked","native_mission_event","production_activation",
       "current_compute_admission","active_now","production_clock_validated","external_time_authority_verified")
HOLD=("native_promotion","current_native_execution_eligibility","production_resource_policy")
OBSTRUCTIONS=["NATIVE_CONTRACT_EXPIRED","PRODUCTION_CLOCK_UNVERIFIED","PRODUCTION_RESOURCE_POLICY_UNCERTIFIED","CURRENT_EXECUTION_AUTHORITY_ABSENT"]
CASES={
 "different_contract_positive_fixture":"r39_clock_native_binding",
 "other_native_scope":"r39_clock_native_binding",
 "historical_R38_clock_same_scope":"r39_clock_native_binding",
 "synthetic_old_clock_with_current_measurement_hash":"r39_common_process_domain",
 "changed_resource_scope":"r39_prefix_native_binding",
 "different_group_inode":"r39_common_process_domain",
 "worker_generation_mismatch":"r39_common_process_domain",
 "nonoverlapping_resource_sample":"r39_temporal_overlap",
 "cpu_regression":"r39_cpu_regression",
 "cpu_budget_exceeded":"r39_prefix_budget",
 "terminal_receipt_as_live_sample":"r39_live_sample_required"}
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def pin(x):return h(raw(x))
def load(p):return json.loads(p.read_bytes())
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob("*") if p.is_file()}
def semantic(d):return {k:v for k,v in inventory(d).items() if not k.endswith("resource-measurements.json")}
def module(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def noauthority(x):
    need(all(x.get(k) is False for k in FALSE) and all(x.get(k)=="HOLD" for k in HOLD) and
         x.get("observation_not_capability") is True and x.get("requires_fresh_qualification_at_use") is True,
         "r39i_non_authority")
def identity(x):
    need(type(x) is dict and type(x.get("pid")) is int and x["pid"]>0 and
         type(x.get("start_ticks")) is int and x["start_ticks"]>=0 and type(x.get("cgroup")) is str,"r39i_identity")
    return (x["pid"],x["start_ticks"],x["cgroup"])
def reference(o,m,c,p,t):
    """Derive exact positive observation independently of R39.join."""
    noauthority(c)
    op=pin(o);mp=pin(m)
    need(c["fixture_only"] is False and c["contract_sha256"]==CONTRACT and
         c["native_observation_pin"]==m["observation_pin"]==p["observation_pin"]==op and
         c["r36_measurement_sha256"]==p["measurement_sha256"]==mp and
         c["source_plan_pin"]==p["source_plan_pin"]==o["source_plan_pin"] and
         c["scope_pin"]==p["scope_pin"]==o["scope_pin"] and
         p["schema"]=="r39-native-prefix-pair-v1" and p["owner_gate_retained"] is True and
         p["same_confirmed_worker"] is True and o["current_scope_observed"] is True and
         o["authority"] is False and o["execution_permission"] is False and
         o["current_native_execution_eligibility"]=="HOLD" and
         c["first_window"]==c["last_window"]==c["refusal"]=="EXPIRED" and
         c["temporal_result"]=="HOLD","r39i_native_binding")
    a,b=p["first"],p["last"]
    group=t["cgroup"];boot=t["boot_id"];root=identity(t["root_identity"])
    need(t["result"]=="OBSERVED_RESEARCH_ONLY" and t["drained"] is True and t["exit_code"]==0 and
         t["limits"]==dict(cpu_usec=LIMIT,wall_ns=240000000000) and
         t["start_cpu"]==dict(usage_usec=0,user_usec=0,system_usec=0) and
         t["cpu_delta"]["usage_usec"]<=LIMIT and t["elapsed_ns"]<=t["limits"]["wall_ns"] and
         re.fullmatch("kuuos-r37-[0-9a-f]{32}",group) is not None,"r39i_terminal")
    need(c["first"]["boot_id"]==c["last"]["boot_id"]==boot,"r39i_clock_boot")
    child=identity(a["worker_identity"]);observed={identity(v) for v in t["members_sampled"]}
    need(child==identity(b["worker_identity"]) and child in observed and root in observed and
         child[0]!=root[0] and child[2]==root[2]=="0::/"+group,"r39i_worker_generation")
    for x in (a,b):
        need(x["schema"]=="r39-live-cgroup-prefix-v1" and x["terminal_receipt"] is False and
             x["root_owned_group"] is True and x["boot_id"]==boot and x["cgroup"]==group and
             type(x["inode"]) is int and x["inode"]>0 and x["inode"]==t["inode"] and identity(x["root_identity"])==root and
             type(x["boot_before_ns"]) is type(x["boot_after_ns"]) is int and
             0<=x["boot_after_ns"]-x["boot_before_ns"]<=100000000 and
             set(x["cpu"])==set(KEYS),"r39i_sample")
    times=[c["first"]["boot_after_ns"],a["boot_before_ns"],a["boot_after_ns"],
           b["boot_before_ns"],b["boot_after_ns"],c["last"]["boot_before_ns"]]
    need(times==sorted(times),"r39i_nested_intervals")
    for k in KEYS:
        need(type(a["cpu"][k]) is type(b["cpu"][k]) is int and
             0<=a["cpu"][k]<=b["cpu"][k]<=t["end_cpu"][k],"r39i_cpu_prefix")
    need(b["cpu"]["usage_usec"]<=LIMIT,"r39i_prefix_limit")
    return dict(schema="r39-joint-condition-observation-v1",source_plan_pin=o["source_plan_pin"],
        scope_pin=o["scope_pin"],native_observation_pin=op,r36_measurement_sha256=mp,
        clock_observation_sha256=pin(c),live_resource_pair_sha256=pin(p),
        owner_history_sha256=c["owner_history_sha256"],cycle_point=c["cycle_point"],
        boot_id=boot,cgroup=group,inode=t["inode"],native_worker=a["worker_identity"],
        root_identity=a["root_identity"],live_cpu_prefix_before_usec=a["cpu"]["usage_usec"],
        live_cpu_prefix_after_usec=b["cpu"]["usage_usec"],research_cpu_budget_usec=LIMIT,
        owner_and_resource_coobserved=True,local_native_contract_time_condition=False,
        resource_prefix_within_research_budget=True,terminal_resource_receipt_not_current=True,
        local_wall_budget_admission_not_constructed=True,obstruction_reasons=OBSTRUCTIONS,
        qualification="HOLD",observation_not_capability=True,requires_fresh_qualification_at_use=True,
        **{k:False for k in FALSE},**{k:"HOLD" for k in HOLD})
def extra(join,o,m,c,p):
    """Seven additional isolated diagnostic mutations, never live tickets."""
    rows=[]
    def reject(label,change,why):
        oo,mm,cc,pp=copy.deepcopy((o,m,c,p))
        change(oo,mm,cc,pp)
        try:join.join(oo,mm,cc,pp)
        except join.JoinHold as e:need(str(e)==why,"r39i_additional_reason:"+label+":"+str(e))
        else:raise ValueError("r39i_additional_fail_open:"+label)
        rows.append(dict(source_plan_pin=o["source_plan_pin"],case=label,reason=why,synthetic=True,authority=False))
    reject("owner_gate_missing",lambda o,m,c,p:p.update(owner_gate_retained=False),"r39_prefix_native_binding")
    reject("worker_unconfirmed",lambda o,m,c,p:p.update(same_confirmed_worker=False),"r39_prefix_native_binding")
    reject("worker_identity_missing",lambda o,m,c,p:p["last"].update(worker_identity=None),"r39_live_worker_identity")
    reject("active_now_forged",lambda o,m,c,p:c.update(active_now=True),"r39_native_nonpromotion")
    reject("root_generation_changed",lambda o,m,c,p:p["last"]["root_identity"].update(start_ticks=p["last"]["root_identity"]["start_ticks"]+1),"r39_common_process_domain")
    need(p["first"]["cpu"]["system_usec"]>0,"r39i_system_counter_fixture")
    reject("system_cpu_regression",lambda o,m,c,p:p["last"]["cpu"].update(system_usec=p["first"]["cpu"]["system_usec"]-1),"r39_cpu_regression")
    reject("measurement_observation_pin_changed",lambda o,m,c,p:m.update(observation_pin="0"*64),"r39_clock_native_binding")
    return rows
def audit(repo,d):
    ia=module(repo/(DIR+"r38_native_clock_independent_r2.py"),"r39i_clock_audit")
    q=ia.audit(repo,d);r=load(d/"r39-result.json")
    counts=dict(R38_independent_members_rehashed=240,prior_failure_members=234,prior_binding_refusals_rederived=6,
        live_prefix_pairs=6,live_prefix_samples=12,joint_native_observations=6,join_refusal_tests=66,
        local_native_contract_expired=6,research_resource_prefix_within_budget=6)
    need(r["status"]=="R39_R2_JOINT_NATIVE_CONDITION_OBSERVATION_SANDBOX_PASS" and r["source_main"]==MAIN and
         all(type(r[k]) is int and r[k]==v for k,v in counts.items()) and
         all(r[k] is True for k in ("prior_failure_retained","original_join_guard_unchanged","terminal_supervisor_crosscheck",
          "exact_R38_scope_and_cache_semantics","current_resource_measurements_fresh","original_native_contract_unchanged","observation_not_capability")) and
         all(r[k] is False for k in ("independent_runner_certified","universal_budget_feasibility","authority","execution_permission","host_invoked","production_activation","current_compute_admission",
           "production_clock_validated","external_time_authority_verified")) and all(r[k]=="HOLD" for k in HOLD) and
         r["fresh_cpu_usec"]==q["cpu_usec"],"r39i_result")
    need(r["R38_parent_sha256"]==h((d/"r38-independent-parent-audit.json").read_bytes()) and
         r["prior_failure_sha256"]==h((d/"r39-r1-obstruction.json").read_bytes()),"r39i_parent_binding")
    join=module(repo/(DIR+"r39_native_condition_join.py"),"r39i_fixed_join")
    prior=load(d/"r38-independent-parent-audit.json")
    need(q["scope"]==prior["scope"] and q["cache_semantics"]==prior["cache_semantics"],"r39i_R38_scope")
    projections=[];faults=[];extra_rows=[]
    for mode in ("normal","optimized"):
        t=load(d/("cgroup-"+mode+".json"))
        data={}
        for name in ("live-resource-prefix","joint-conditions","join-refusals"):
            p=d/(name+"-"+mode+".json")
            need(t[name.replace("-","_")+"_sha256"]==h(p.read_bytes()),"r39i_supervisor_hash:"+name)
            data[name]=load(p)
        pp=data["live-resource-prefix"];jj=data["joint-conditions"];ff=data["join-refusals"]
        live=d/("live-"+mode)/"fresh"
        oo=load(live/"integration-observations.json");mm=load(live/"resource-measurements.json")
        cc=load(d/("clock-native-"+mode+".json"))
        keys=[o["source_plan_pin"] for o in oo]
        need(len(set(keys))==len(oo)==len(mm)==len(cc)==len(pp)==len(jj)==3 and len(ff)==33,"r39i_domain")
        obs={o["source_plan_pin"]:o for o in oo};meas={m["observation_pin"]:m for m in mm}
        clock={c["source_plan_pin"]:c for c in cc};pairs={p["source_plan_pin"]:p for p in pp}
        need(set(obs)==set(clock)==set(pairs) and len(meas)==3,"r39i_distinct")
        expected=[];project=[];ordered_faults=[];last=None
        for row in jj:
            k=row["source_plan_pin"];o=obs[k];m=meas[pin(o)];c=clock[k];p=pairs[k]
            ref=reference(o,m,c,p,t)
            need(row==ref and raw(row)==raw(join.join(o,m,c,p)),"r39i_exact_joint_reference")
            noauthority(row)
            if last is not None:
                need(last["boot_after_ns"]<=p["first"]["boot_before_ns"] and
                     all(last["cpu"][v]<=p["first"]["cpu"][v] for v in KEYS),"r39i_prefix_sequence")
            last=p["last"]
            expected.append(k)
            project.append({n:row[n] for n in ("source_plan_pin","scope_pin","native_observation_pin","owner_history_sha256","cycle_point","qualification","obstruction_reasons")})
            ordered_faults.extend(dict(source_plan_pin=k,case=case,reason=reason,diagnostic_only=True,authority=False) for case,reason in CASES.items())
            extra_rows.extend(dict(mode=mode,**z) for z in extra(join,o,m,c,p))
        need(len(set(expected))==3 and set(expected)==set(keys) and ff==ordered_faults,"r39i_refusal_domain")
        projections.append(project);faults.append(ff)
    need(projections[0]==projections[1] and faults[0]==faults[1] and len(extra_rows)==42,"r39i_mode_projection")
    return dict(boot=q["boot"],scope=q["scope"],cache_semantics=q["cache_semantics"],fixture_ids=q["fixture_ids"],
        joint_semantics=projections[0],refusal_semantics=faults[0],additional_refusals=extra_rows,cpu_usec=q["cpu_usec"])
def parent(repo,archive,out):
    d=repo/STEM;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="2a7ff63752d879ad5aad5bd8fc697aed33a6e6bb" and
         r["run_id"]==RUN and r["runner"]==RUNNER and r["tested_head"]=="da35d3855d22cefc151b7853e18524d63df7c271","r39i_parent")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==244 and files==r["files"],"r39i_inventory")
    z=archive.read_bytes()
    need(len(z)==881149 and h(z)=="d9218acbe1e54b1ef5bf7b680f6a6a543454665e39614f3fbedc50ab6bc95c63","r39i_archive")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==244 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r39i_zip_members")
    q=audit(repo,d);rr=load(d/"r39-result.json")
    need(q["boot"]==BOOT and all(r[k]==v for k,v in rr.items()),"r39i_saved_result")
    (out/"r39-parent-audit.json").write_bytes(raw(dict(**q,sandbox_members=244,sandbox_receipt_sha256=h(b),
        sandbox_archive_sha256=h(z),archive_crc_ok=True,independent_joint_reference=True)))
    print("R39 independent parent: 244/244 Git and ZIP members, six joint observations rederived, 42 extra diagnostic refusals",flush=True)
def finish(repo,out):
    p=load(out/"r39-parent-audit.json");q=audit(repo,out)
    need(q["boot"]!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and os.environ["GITHUB_RUN_ID"]!=RUN,"r39i_runner")
    for k in ("scope","cache_semantics","joint_semantics","refusal_semantics","additional_refusals"):
        need(q[k]==p[k],"r39i_independent_semantics:"+k)
    need(not set(q["fixture_ids"])&set(p["fixture_ids"]),"r39i_fresh_fixture")
    for mode in ("normal","optimized"):
        need(semantic(out/("live-"+mode))==semantic(repo/STEM/("live-"+mode)),"r39i_baseline")
    for name in ("r39-r1-obstruction.json","r38-independent-parent-audit.json","r37-parent-audit.json"):
        need((out/name).read_bytes()==(repo/STEM/name).read_bytes(),"r39i_prior:"+name)
    (out/"additional-join-refusals.json").write_bytes(raw(q["additional_refusals"]))
    result=dict(status="R39_R2_INDEPENDENT_JOINT_NATIVE_CONDITION_OBSERVATION_PASS",source_main=MAIN,
        sandbox_members=244,sandbox_receipt_sha256=p["sandbox_receipt_sha256"],sandbox_archive_sha256=p["sandbox_archive_sha256"],
        sandbox_boot_id=BOOT,independent_boot_id=q["boot"],independent_runner=os.environ["RUNNER_NAME"],
        independent_runner_certified=True,independent_joint_reference=True,same_fixed_R2_candidate=True,
        live_prefix_pairs=6,live_prefix_samples=12,joint_native_observations=6,join_refusal_tests=66,
        additional_diagnostic_refusals=42,prior_failure_retained=True,terminal_supervisor_crosscheck=True,
        exact_scope_cache_and_joint_semantics=True,current_resource_measurements_fresh=True,
        local_native_contract_expired=6,original_native_contract_unchanged=True,
        research_resource_prefix_within_budget=6,fresh_cpu_usec=q["cpu_usec"],
        external_time_authority_verified=False,production_clock_validated=False,
        production_resource_policy="HOLD",current_native_execution_eligibility="HOLD",native_promotion="HOLD",
        current_compute_admission=False,authority=False,execution_permission=False,host_invoked=False,
        production_activation=False,observation_not_capability=True,universal_budget_feasibility=False)
    (out/"r39-independent-result.json").write_bytes(raw(result));print(raw(result).decode(),flush=True)
if __name__=="__main__":
    if sys.argv[1]=="parent":parent(*map(Path,sys.argv[2:]))
    elif sys.argv[1]=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
