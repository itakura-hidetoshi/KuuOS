"""R38 independent R2 audit: canonical JSON scope representation repair.
Historical observations are never live credentials. No UTC accuracy claim.
The same fixed R38 candidate runs on a different boot/runner.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,re,subprocess,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
STEM="research/minimal_core/evidence/integration/reassembly-v9-r21-native-clock-r38-48625870169-1"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
OBSERVED_MAIN="a216458393866d262274070a8262149503979f12"
BOOT="cdc899ac-2d4f-4a65-b7c9-5588cc10bc6c"
RUNNER="GitHub Actions 1000448006"
CONTRACT="2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54"
CONTRACT_PATH="research/minimal_core/evidence/integration/reassembly-v9-r21-native-migration-store-r33-independent/r21-r33-independent-normal/contract-source.json"
NS=1_000_000
MARGIN=100_000_000
CAP=240_000_000_000
FALSE=("authority","execution_permission","host_invoked","native_mission_event","production_activation",
       "active_now","current_compute_admission","production_clock_validated","external_time_authority_verified")
HOLD=("current_native_execution_eligibility","native_promotion","production_resource_policy")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def load(p):return json.loads(p.read_bytes())
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob("*") if p.is_file()}
def semantic(d):return {k:v for k,v in inventory(d).items() if not k.endswith("resource-measurements.json")}
def module(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def nonauthority(x):
    need(all(x.get(k) is False for k in FALSE) and all(x.get(k)=="HOLD" for k in HOLD) and
         x.get("observation_not_capability") is True and x.get("requires_fresh_qualification_at_use") is True and
         x.get("historical_receipt_is_not_current_clock") is True and x.get("absolute_utc_accuracy_unverified") is True and
         x.get("margin_is_not_utc_error_bound") is True and x.get("intermediate_clock_steps_unexcluded") is True,
         "r38i_non_authority")
def contract(b,pin):
    c=json.loads(b)
    need(raw(c)==b and h(b)==pin and
         h(raw({k:v for k,v in c.items() if k!="mission_contract_digest"})[:-1])==c["mission_contract_digest"] and
         type(c["valid_from_ms"]) is type(c["expires_at_ms"]) is int and
         0<=c["valid_from_ms"]<c["expires_at_ms"] and
         all(v is False for v in c["non_authority"].values()),"r38i_contract")
    return c
def interval(c,s):
    # Independent formulation: characterize containment and disjointness
    # of the closed guard interval and the half-open contract interval.
    start,end=c["valid_from_ms"]*NS,c["expires_at_ms"]*NS
    t=s["wall_ns"]
    if t+MARGIN<start:return "NOT_YET_VALID"
    if t-MARGIN>=end:return "EXPIRED"
    if start<=t-MARGIN and t+MARGIN<end:return "IN_WINDOW"
    return "BOUNDARY_UNCERTAIN"
def bracket(a,b,boot):
    for x in (a,b):
        need(set(x)=={"boot_id","boot_before_ns","wall_ns","boot_after_ns"} and
             x["boot_id"]==boot and all(type(x[k]) is int and x[k]>=0 for k in
             ("boot_before_ns","boot_after_ns","wall_ns")) and
             0<=x["boot_after_ns"]-x["boot_before_ns"]<=MARGIN,"r38i_bracket")
    # Difference of the two intervals for the BOOTTIME acquisition.
    minimum=b["boot_before_ns"]-a["boot_after_ns"]
    maximum=b["boot_after_ns"]-a["boot_before_ns"]
    elapsed=b["wall_ns"]-a["wall_ns"]
    need(0<=minimum<=maximum<=CAP and elapsed>=0 and
         max(minimum-elapsed,elapsed-maximum,0)<=MARGIN,"r38i_continuity")
    return elapsed,minimum,maximum
def clock_record(x,c,pin,boot,expected,fixture,meter):
    nonauthority(x)
    need(x["schema"]=="r38-local-clock-window-observation-v1" and
         x["clock_scope"]=="local_linux_realtime_and_boottime_samples" and
         x["guard_margin_ns"]==MARGIN and x["contract_sha256"]==pin and
         x["fixture_only"] is fixture and all(x[k]==c[k] for k in
         ("mission_id","lineage_id","valid_from_ms","expires_at_ms")) and
         x["contract_digest"]==c["mission_contract_digest"],"r38i_record")
    a,b=x["first"],x["last"]
    diff=bracket(a,b,boot)
    need(diff==tuple(x[k] for k in ("wall_elapsed_ns","boot_elapsed_lower_ns","boot_elapsed_upper_ns")) and
         meter["start_wall_ns"]<=a["wall_ns"]<=b["wall_ns"]<=meter["end_wall_ns"],"r38i_meter_clock_scope")
    need(interval(c,a)==interval(c,b)==x["first_window"]==x["last_window"]==expected,"r38i_window")
    need((x["temporal_result"],x["refusal"])==(("OBSERVED_WINDOW_ONLY",None) if expected=="IN_WINDOW" else ("HOLD",expected)),"r38i_window_decision")
def hexpin(v):return type(v) is str and re.fullmatch("[0-9a-f]{64}",v) is not None
def audit(repo,d):
    original=(repo/CONTRACT_PATH).read_bytes();old=contract(original,CONTRACT)
    need((old["valid_from_ms"],old["expires_at_ms"])==(0,1000000),"r38i_old_window")
    r=load(d/"r38-result.json")
    counts=dict(R37_members_rehashed=241,actual_native_expired_observations=6,
        actual_separate_positive_windows=2,actual_expiry_reobservations=2,synthetic_clock_comparator_refusals=14,
        synthetic_boundary_checks=10,altered_contract_refusals=2)
    need(r["status"]=="R38_SCOPED_NATIVE_CLOCK_WINDOW_SANDBOX_PASS" and r["source_main"]==MAIN and
         all(type(r[k]) is int and r[k]==v for k,v in counts.items()) and
         all(r[k] is True for k in ("original_native_contract_unchanged","normal_optimized_scope_exact",
           "original_R36_R37_semantics_exact","unchanged_resource_budget","absolute_utc_accuracy_unverified",
           "intermediate_clock_steps_unexcluded","clock_margin_is_research_policy")) and
         all(r[k] is False for k in ("independent_runner_certified","external_time_authority_verified",
           "production_clock_validated","authority","execution_permission","host_invoked","production_activation")) and
         all(r[k]=="HOLD" for k in HOLD),"r38i_result_scope")
    need(r["R37_parent_audit_sha256"]==h((d/"r37-parent-audit.json").read_bytes()),"r38i_R37_binding")
    res=load(d/"result.json")
    ma=module(repo/(DIR+"r37_whole_worker_independent.py"),"r38i_meter_audit")
    ma.nonauthority(res);boot=ma.audit_modes(d,res)
    scopes=[];fixtures=[];cache=[]
    for mode in ("normal","optimized"):
        m=load(d/("cgroup-"+mode+".json"));n=d/("clock-native-"+mode+".json");f=d/("clock-fixture-"+mode+".json")
        need(m["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and
             m["cpu_delta"]["usage_usec"]==r["cpu_usec"][mode] and m["descendants_observed"]>0 and
             m["clock_native_sha256"]==h(n.read_bytes()) and m["clock_fixture_sha256"]==h(f.read_bytes()) and
             m["immutable_cache_report_sha256"]==h((d/("cache-"+mode+".json")).read_bytes()),"r38i_measurement_binding")
        q=d/("live-"+mode)/"fresh"
        by={x["source_plan_pin"]:x for x in load(q/"integration-observations.json")}
        mm={x["observation_pin"]:x for x in load(q/"resource-measurements.json")}
        rr=load(n);need(len(rr)==len(by)==len(mm)==3 and len({x["source_plan_pin"] for x in rr})==3,"r38i_native_domain")
        ss=[]
        for x in rr:
            clock_record(x,old,CONTRACT,boot,"EXPIRED",False,m)
            o=by[x["source_plan_pin"]];p=h(raw(o));meas=mm[p]
            need(x["native_observation_pin"]==p and x["r36_measurement_sha256"]==h(raw(meas)) and
                 x["scope_pin"]==o["scope_pin"] and all(hexpin(x[k]) for k in
                 ("scope_pin","owner_history_sha256","cycle_point","source_plan_pin")) and
                 x["first"]["wall_ns"]//NS<=meas["first_wall_clock_ms"]<=meas["last_wall_clock_ms"]<=x["last"]["wall_ns"]//NS and
                 o["wall_clock_window_start"]==o["wall_clock_window_end"]=="EXPIRED" and
                 o["current_native_execution_eligibility"]=="HOLD","r38i_native_binding")
            # JSON arrays load as lists. Preserve all five exact pins and order.
            ss.append([x[k] for k in ("source_plan_pin","scope_pin","native_observation_pin","owner_history_sha256","cycle_point")])
        scopes.append(ss)
        z=load(f);c=contract(raw(z["contract"]),z["contract_sha256"]);a,b=z["first"],z["at_use_after_expiry"]
        need(c["mission_id"]==c["lineage_id"] and c["mission_id"]!=old["mission_id"] and c["issuer_role"]=="fixture" and
             c["revision"]==0 and c["parent_contract_digest"]=="" and c["renewal_policy"]["max_renewals"]==0 and
             c["authority_scope"]["requested_capabilities"]==[] and z["fixture_is_not_renewal"] is True and
             z["old_contract_sha256"]==CONTRACT and z["altered_contract_refused"] is True and z["boundary_tests"]==5 and
             len(z["synthetic_comparator_faults"])==7,"r38i_fixture_scope")
        pin=h(raw(dict(fixture=c["mission_id"],source_contract=CONTRACT)))
        for x,w in ((a,"IN_WINDOW"),(b,"EXPIRED")):
            clock_record(x,c,z["contract_sha256"],boot,w,True,m)
            need(x["scope_pin"]==pin and all(x[k] is None for k in ("native_observation_pin","owner_history_sha256","cycle_point")),"r38i_fixture_no_native_scope")
        bracket(a["last"],b["first"],boot)
        need(a["last"]["wall_ns"]<c["expires_at_ms"]*NS<=b["first"]["wall_ns"] and
             a["last"]["wall_ns"]<b["first"]["wall_ns"],"r38i_actual_expiry")
        fixtures.append(c["mission_id"])
        cache.append({k:{n:v for n,v in s.items() if not n.endswith("_ns")} for k,s in load(d/("cache-"+mode+".json"))["stats"].items()})
    need(scopes[0]==scopes[1] and len(set(fixtures))==2 and cache[0]==cache[1],"r38i_mode_scope")
    return dict(boot=boot,scope=scopes[0],fixture_ids=fixtures,cpu_usec=r["cpu_usec"],cache_semantics=cache[0])
def parent(repo,archive,out):
    d=repo/STEM;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="8fa81c8ae1b1c192d1fcea629a05c0c6ef6dddbb" and
         r["run_id"]=="48625870169" and r["runner"]==RUNNER and
         r["tested_head"]=="33132e9f203e2dc5bc78950ecd7a60ad00af14c3","r38i_parent")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==235 and files==r["files"],"r38i_inventory")
    z=archive.read_bytes()
    need(len(z)==870435 and h(z)=="4e0f7cfca05a77c6f573ca6ce6a842b6464d67a65fb82fe59ad39a7faca9b0d5","r38i_zip_bytes")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==235 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r38i_zip_members")
    result=audit(repo,d);rr=load(d/"r38-result.json")
    need(result["boot"]==BOOT and all(r[k]==v for k,v in rr.items()),"r38i_saved_result")
    (out/"r38-parent-audit.json").write_bytes(raw(dict(**result,sandbox_members=235,sandbox_receipt_sha256=h(b),
        archive_sha256=h(z),archive_crc_ok=True,independent_integer_reference=True)))
    print("R38 independent parent: 235/235 Git and ZIP members; 6 historical Native and 4 fixture clock pairs rederived",flush=True)
def edges(repo,root,out):
    sys.path.insert(0,str(root))
    clk=module(repo/(DIR+"r38_native_clock_window.py"),"r38i_edges")
    # Synthetic integer arithmetic only: no simulation passed off as real time.
    # Exact margins: start inclusive, end exclusive; equality matters.
    c=dict(valid_from_ms=1000,expires_at_ms=2000)
    s=dict(boot_id="r38i-synthetic",boot_before_ns=1_000_000,boot_after_ns=1_000_001,wall_ns=1_000_000_000)
    rows=[]
    for t,w in ((899999999,"NOT_YET_VALID"),(900000000,"BOUNDARY_UNCERTAIN"),
                (1099999999,"BOUNDARY_UNCERTAIN"),(1100000000,"IN_WINDOW"),
                (1899999999,"IN_WINDOW"),(1900000000,"BOUNDARY_UNCERTAIN"),
                (2099999999,"BOUNDARY_UNCERTAIN"),(2100000000,"EXPIRED")):
        a=dict(s,wall_ns=t);need(interval(c,a)==clk.classify(c,a)==w,"r38i_exact_margin")
        rows.append(dict(wall_ns=t,classification=w,synthetic=True))
    a=dict(s,boot_before_ns=0,boot_after_ns=0,wall_ns=1_000_000_000)
    for label,b,why in (
      ("maximum_span_exceeded",dict(a,boot_before_ns=CAP+1,boot_after_ns=CAP+1,wall_ns=a["wall_ns"]+CAP+1),"r38_observation_span"),
      ("overlapping_brackets",dict(s,boot_before_ns=1_000_000,boot_after_ns=1_000_002),"r38_boottime_regression"),
      ("forward_discontinuity_1ns_outside",dict(a,boot_before_ns=1_000_000_000,boot_after_ns=1_000_000_000,wall_ns=2_100_000_001),"r38_wall_boottime_discontinuity"),
      ("backward_discontinuity_1ns_outside",dict(a,boot_before_ns=1_000_000_000,boot_after_ns=1_000_000_000,wall_ns=1_899_999_999),"r38_wall_boottime_discontinuity")):
        first=s if label=="overlapping_brackets" else a
        try:clk.compare(first,b)
        except clk.ClockHold as exc:need(str(exc)==why,"r38i_fault_reason")
        else:raise ValueError("r38i_fault_open:"+label)
        rows.append(dict(case=label,refusal=why,synthetic=True))
    # A supplied sample pair crossing a deadline must not be classified as
    # a period-in-window observation, even with consistent elapsed clocks.
    old=(root/CONTRACT_PATH).read_bytes();oldc=contract(old,CONTRACT)
    edge=oldc["expires_at_ms"]*NS
    aa=dict(a,wall_ns=edge-2*MARGIN)
    zz=dict(a,wall_ns=edge+2*MARGIN,boot_before_ns=4*MARGIN,boot_after_ns=4*MARGIN)
    q=clk.temporal_record(old,CONTRACT,aa,zz,scope_pin="synthetic-only",observation_pin=None,history_sha256=None,cycle_point=None,fixture=True)
    need(q["first_window"]=="IN_WINDOW" and q["last_window"]=="EXPIRED" and
         q["temporal_result"]=="HOLD" and q["refusal"]=="WINDOW_TRANSITION","r38i_crossing")
    nonauthority(q)
    rows.append(dict(case="crossing_expiry_consistent_elapsed",refusal=q["refusal"],synthetic=True))
    (out/"additional-clock-boundaries.json").write_bytes(raw(rows))
    print("R38 independent extra checks:",len(rows),"synthetic boundary/continuity/crossing cases",flush=True)
def prior_failure(repo,archive,out):
    d=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-native-clock-r38-independent-48647999153-1"
    b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="f0f53315fa9b5369d8c133fe2fe771924575d23b" and
         r["status"]=="R38_INDEPENDENT_HOLD" and r["run_id"]=="48647999153" and
         r["tested_head"]=="0d9137577f902b69661ece00227b3a73a0da4f6c" and
         r["runner"]=="GitHub Actions 1000448030" and r["independent_runner_certified"] is False and
         r["authority"] is False and r["execution_permission"] is False and
         r["current_native_execution_eligibility"]=="HOLD","r38i2_prior_receipt")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==238 and files==r["files"],"r38i2_prior_inventory")
    z=archive.read_bytes()
    need(len(z)==872427 and h(z)=="3c409aac2f95944c1f726743424e56bd4088072602acead29dd557f1f3d879bf","r38i2_prior_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==238 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r38i2_prior_members")
    # R1 completed both real worker invocations. Its failure was final
    # representation equality, not elapsed-time admission or a clock fault.
    q=audit(repo,d);p=load(d/"r38-parent-audit.json")
    need((d/"r38-parent-audit.json").read_bytes()==(out/"r38-parent-audit.json").read_bytes() and
         q["boot"]=="a7edbb1a-3926-45b6-a66b-73f264d22ab5" and
         q["cpu_usec"]==dict(normal=132876210,optimized=131145168) and
         q["scope"]==p["scope"] and q["cache_semantics"]==p["cache_semantics"] and
         not set(q["fixture_ids"])&set(p["fixture_ids"]) and
         len(load(d/"additional-clock-boundaries.json"))==13,"r38i2_prior_rederived")
    need(not (d/"r38-independent-result.json").exists(),"r38i2_no_retroactive_certification")
    for mode in ("normal","optimized"):
        need(semantic(d/("live-"+mode))==semantic(repo/STEM/("live-"+mode)),"r38i2_prior_semantics")
    source=(repo/(DIR+"r38_native_clock_independent.py")).read_text()
    need('ss.append(tuple(x[k] for k in ("source_plan_pin","scope_pin","native_observation_pin","owner_history_sha256","cycle_point")))' in source and
         'need(q["scope"]==p["scope"]' in source,"r38i2_original_comparator")
    # Reproduce the old representation mismatch from the actual saved pins.
    as_tuple=[tuple(row) for row in q["scope"]]
    need(as_tuple!=p["scope"] and raw(as_tuple)==raw(p["scope"]) and
         q["scope"]==p["scope"],"r38i2_representation_counterexample")
    # No equality relaxation: a changed pin, missing row, or permutation
    # must still be distinct after choosing canonical arrays.
    altered=[list(row) for row in q["scope"]]
    altered[0][3]="0"*64
    need(altered!=p["scope"] and raw(altered)!=raw(p["scope"]) and
         q["scope"][1:]!=p["scope"] and list(reversed(q["scope"]))!=p["scope"],
         "r38i2_mutation_negative_controls")
    report=dict(prior_run=r["run_id"],prior_tested_head=r["tested_head"],
        prior_receipt_sha256=h(b),prior_archive_sha256=h(z),prior_members=238,prior_zip_crc_ok=True,
        prior_boot=q["boot"],prior_fixture_ids=q["fixture_ids"],prior_cpu_usec=q["cpu_usec"],
        old_tuple_list_mismatch_reproduced=True,exact_ordered_pins_equal=True,
        three_scope_mutations_distinguished=True,prior_real_observations_rederived=True,
        prior_semantics_exact=True,prior_run_remains_failed=True,
        failure="R1 final Python tuple versus JSON list equality",authority=False,execution_permission=False)
    (out/"r38-r1-obstruction.json").write_bytes(raw(report))
    print("R38 R1 obstruction: 238/238 Git and ZIP bytes; old tuple/list mismatch reproduced; exact pins and order retained",flush=True)
def finish(repo,out):
    p=load(out/"r38-parent-audit.json");q=audit(repo,out)
    prior=load(out/"r38-r1-obstruction.json")
    need(q["boot"]!=prior["prior_boot"] and os.environ["RUNNER_NAME"]!="GitHub Actions 1000448030" and
         not set(q["fixture_ids"])&set(prior["prior_fixture_ids"]),"r38i2_fresh_after_R1")
    need(q["boot"]!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and os.environ["GITHUB_RUN_ID"]!="48625870169","r38i_runner")
    need(q["scope"]==p["scope"] and q["cache_semantics"]==p["cache_semantics"] and
         not set(q["fixture_ids"])&set(p["fixture_ids"]),"r38i_fresh_semantic")
    for mode in ("normal","optimized"):
        need(semantic(out/("live-"+mode))==semantic(repo/STEM/("live-"+mode)),"r38i_r36_r37_semantics")
    need(len(load(out/"additional-clock-boundaries.json"))==13,"r38i_additional")
    drift=load(out/"observed-main-scope.json")
    need(drift["fixed_main"]==MAIN and drift["observed_main"]==OBSERVED_MAIN and drift["native_paths_unchanged"] is True,"r38i_main_scope")
    result=dict(status="R38_INDEPENDENT_SCOPED_CLOCK_WINDOW_PASS",source_main=MAIN,observed_main=OBSERVED_MAIN,
        repair="R2 canonical JSON arrays for scope comparison",prior_failure_members=238,
        prior_failure_sha256=h((out/"r38-r1-obstruction.json").read_bytes()),prior_failure_retained=True,
        old_representation_obstruction_reproduced=True,scope_equality_not_weakened=True,
        native_paths_unchanged_at_observed_main=True,sandbox_members=235,sandbox_receipt_sha256=p["sandbox_receipt_sha256"],
        sandbox_archive_sha256=p["archive_sha256"],sandbox_boot_id=BOOT,independent_boot_id=q["boot"],
        independent_runner=os.environ["RUNNER_NAME"],independent_runner_certified=True,independent_integer_reference=True,
        fresh_native_expired_observations=6,fresh_positive_fixture_windows=2,fresh_expiry_reobservations=2,
        additional_synthetic_checks=13,original_contract_unchanged=True,exact_scope_and_R36_R37_semantics=True,
        current_resource_measurements_fresh=True,unchanged_resource_budget=True,fresh_cpu_usec=q["cpu_usec"],
        external_time_authority_verified=False,production_clock_validated=False,absolute_utc_accuracy_unverified=True,
        intermediate_clock_steps_unexcluded=True,universal_budget_feasibility=False,authority=False,
        execution_permission=False,host_invoked=False,production_activation=False,
        current_native_execution_eligibility="HOLD",native_promotion="HOLD",production_resource_policy="HOLD")
    (out/"r38-independent-result.json").write_bytes(raw(result));print(raw(result).decode(),flush=True)
if __name__=="__main__":
    if sys.argv[1]=="parent":parent(*map(Path,sys.argv[2:]))
    elif sys.argv[1]=="prior-failure":prior_failure(*map(Path,sys.argv[2:]))
    elif sys.argv[1]=="edges":edges(*map(Path,sys.argv[2:]))
    elif sys.argv[1]=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
