"""R38: actual clock/contract observations during the fixed R37/R36 replay.
The expired historical contract stays unchanged. A separate synthetic
non-effect contract exercises positive and expiry paths with real clocks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,time,uuid,zipfile
from pathlib import Path
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
DIR="research/minimal_core/integration/"
PARENT="research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-r4b-independent-48623487424-1"
CONTRACT="2c3244aa7f1eb2a557e9d9d94891ed65ae1602f4ef7468a514fc0e84cc61dd54"
CONTRACT_PATH="research/minimal_core/evidence/integration/reassembly-v9-r21-native-migration-store-r33-independent/r21-r33-independent-normal/contract-source.json"
FLAGS=("authority","execution_permission","host_invoked","native_mission_event","production_activation","active_now","current_compute_admission","production_clock_validated","external_time_authority_verified")
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def load(p):return json.loads(p.read_bytes())
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob("*") if p.is_file()}
def module(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def authority(d):
    need(all(d.get(k) is False for k in FLAGS) and
         all(d.get(k)=="HOLD" for k in ("current_native_execution_eligibility","native_promotion","production_resource_policy")) and
         d["observation_not_capability"] is True and d["requires_fresh_qualification_at_use"] is True,"r38_authority")
def parent(repo,zp,out):
    d=repo/PARENT;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="93c3f682bba14fe914f3ca349d397f6b8dbfab15" and
         r["status"]=="R37_R4B_INDEPENDENT_SCOPED_PASS" and r["run_id"]=="48623487424" and
         r["tested_head"]=="c7f2e437e02b8b6e51a041e1eb0a791f5ecff278" and
         r["independent_runner_certified"] is True and r["authority"] is False and
         r["execution_permission"] is False and r["current_native_execution_eligibility"]=="HOLD","r38_R37_scope")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==241 and files==r["files"],"r38_R37_inventory")
    z=zp.read_bytes()
    need(len(z)==867791 and h(z)=="89a27faa5fb688a584b5e128ede2034739a15e25c7ccdd4b51d0587174dfd035","r38_R37_zip")
    with zipfile.ZipFile(zp) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==241 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r38_R37_zip_members")
    (out/"r37-parent-audit.json").write_bytes(raw(dict(receipt_sha256=h(b),archive_sha256=h(z),members=241,
         original_candidate_certified=True,resource_observation_is_not_capability=True,authority=False)))
    print("R38 parent: R37 independent 241/241 exact Git and ZIP members",flush=True)
def setup(root):
    sys.path.insert(0,str(root));sys.path.insert(0,str(root/DIR))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    p35.setup(root)
def fixture(root,clock,out,mode,original):
    from runtime import kuuos_mission_contract_types_v0_20 as ct
    c=clock.contract_bytes(original,CONTRACT)
    now=clock.sample()["wall_ns"]//clock.NS
    identity="r38-clock-fixture-"+uuid.uuid4().hex
    common={k:c[k] for k in ("resource_envelope","evidence_policy","goal_policy")}
    fresh=ct.build_mission_contract(mission_id=identity,lineage_id=identity,revision=0,parent_contract_digest="",
        issuer_id="r38-synthetic-ci",issuer_role="fixture",governance_root_digest="r38-synthetic-not-authority",
        purpose="Non-effect clock boundary test only",success_criteria=["observe_window"],
        failure_criteria=["clock_discontinuity"],invariants=["no_effect"],prohibited_outcomes=["execution"],
        authority_scope=ct.build_authority_scope(domain_scope=["software_runtime"],requested_capabilities=[]),
        renewal_policy=ct.build_renewal_policy(max_renewals=0,renewal_window_ms=1000,authorized_roles=["fixture"]),
        override_policy=ct.build_override_policy({"fixture":["terminate"]}),
        created_at_ms=now-2000,valid_from_ms=now-1000,expires_at_ms=now+1600,**common)
    b=clock.raw(fresh);pin=h(b);scope=h(raw(dict(fixture=identity,source_contract=CONTRACT)))
    first=clock.fresh_fixture(b,pin,scope);authority(first)
    need(first["temporal_result"]=="OBSERVED_WINDOW_ONLY" and first["refusal"] is None,"r38_fixture_positive")
    # Actual expiry in the same invocation; never present first as a ticket.
    deadline=time.monotonic()+5
    while clock.sample()["wall_ns"]<(fresh["expires_at_ms"]+200)*clock.NS:
        need(time.monotonic()<deadline,"r38_expiry_wait")
        time.sleep(.025)
    last=clock.fresh_fixture(b,pin,scope);authority(last)
    need(last["temporal_result"]=="HOLD" and last["refusal"]=="EXPIRED","r38_expiry")
    # Comparison of retained samples is diagnostic, not current admission.
    need(first["last"]["wall_ns"]<last["first"]["wall_ns"],"r38_fresh_use")
    base=dict(boot_id="synthetic-boot",boot_before_ns=1_000_000_000,boot_after_ns=1_000_000_010,wall_ns=3_000_000_000)
    later=dict(base,boot_before_ns=2_000_000_000,boot_after_ns=2_000_000_010,wall_ns=4_000_000_000)
    faults=[]
    for label,s,reason in (
      ("boot_change",dict(later,boot_id="other"),"r38_boot_mismatch"),
      ("boottime_regression",dict(later,boot_before_ns=0,boot_after_ns=1),"r38_boottime_regression"),
      ("wall_regression",dict(later,wall_ns=2_000_000_000),"r38_wall_regression"),
      ("wall_forward_step",dict(later,wall_ns=8_000_000_000),"r38_wall_boottime_discontinuity"),
      ("wide_bracket",dict(later,boot_after_ns=3_000_000_000),"r38_bracket"),
      ("bool_clock",dict(later,wall_ns=True),"r38_bracket"),
      ("wall_slow_step",dict(later,wall_ns=3_500_000_000),"r38_wall_boottime_discontinuity")):
        try:clock.compare(base,s)
        except clock.ClockHold as e:need(str(e)==reason,"r38_fault_reason")
        else:raise ValueError("r38_fault_open:"+label)
        faults.append(dict(case=label,reason=reason,synthetic_comparator_only=True))
    try:clock.contract_bytes(original+b" ",CONTRACT)
    except clock.ClockHold as e:need(str(e)=="r38_contract_bytes","r38_contract_fault")
    else:raise ValueError("r38_altered_contract_open")
    for label,at,wanted in (("before",fresh["valid_from_ms"]-200,"NOT_YET_VALID"),
                            ("start",fresh["valid_from_ms"],"BOUNDARY_UNCERTAIN"),
                            ("inside",fresh["valid_from_ms"]+200,"IN_WINDOW"),
                            ("end",fresh["expires_at_ms"],"BOUNDARY_UNCERTAIN"),
                            ("after",fresh["expires_at_ms"]+200,"EXPIRED")):
        need(clock.classify(fresh,dict(base,wall_ns=at*clock.NS))==wanted,"r38_boundary:"+label)
    (out/("clock-fixture-"+mode+".json")).write_bytes(raw(dict(contract=json.loads(b),contract_sha256=pin,
        first=first,at_use_after_expiry=last,synthetic_comparator_faults=faults,boundary_tests=5,
        altered_contract_refused=True,fixture_is_not_renewal=True,old_contract_sha256=h(original))))
def worker(repo,root,out,mode):
    setup(root)
    clk=module(repo/(DIR+"r38_native_clock_window.py"),"r38_clock")
    r4=module(repo/(DIR+"r37_r4_immutable_validation.py"),"r38_fixed_r4")
    from runtime import kuuos_autonomous_mission_cycle_native_integration_v0_22_r36 as m
    original=(root/CONTRACT_PATH).read_bytes();clk.contract_bytes(original,CONTRACT)
    real=m.inspect;records=[]
    def wrap(*args,**kwargs):
        bridge=args[9];owner=bridge.owner
        # Same owner RLock, not a new authority; existing inspect still runs
        # all original gates including final exact-pair and owner recheck.
        with owner._gate:
            before=clk.sample()
            obs,meas=real(*args,**kwargs)
            with m.current(owner,bridge.port) as (hist,_,ready):
                after=clk.sample()
                contract=args[2].parent.cert.contract
                need(contract==original==args[10].contract and m.pin(obs)==meas["observation_pin"],"r38_native_binding")
                rec=clk.temporal_record(contract,CONTRACT,before,after,scope_pin=obs["scope_pin"],
                    observation_pin=m.pin(obs),history_sha256=h(hist),cycle_point=ready["cycle"]["point"],fixture=False)
                authority(rec)
                need(rec["refusal"]=="EXPIRED" and obs["wall_clock_window_start"]==obs["wall_clock_window_end"]=="EXPIRED" and
                     before["wall_ns"]//clk.NS<=meas["first_wall_clock_ms"]<=meas["last_wall_clock_ms"]<=after["wall_ns"]//clk.NS,
                     "r38_expired_native_contract")
                rec["source_plan_pin"]=obs["source_plan_pin"]
                rec["r36_measurement_sha256"]=h(raw(meas))
                records.append(rec)
                return obs,meas
    m.inspect=wrap
    try:r4.worker(root,out,mode)
    finally:m.inspect=real
    need(len(records)==3 and len({x["source_plan_pin"] for x in records})==3,"r38_native_observation_count")
    (out/("clock-native-"+mode+".json")).write_bytes(raw(records))
    fixture(root,clk,out,mode,original)
    need((root/CONTRACT_PATH).read_bytes()==original,"r38_history_mutation")
    print("R38",mode,"three fresh Native expired-window observations; distinct positive fixture expired at use",flush=True)
def measure(repo,root,out,uid,gid,mode,home,py):
    m=module(repo/(DIR+"r37_whole_worker_observation.py"),"r38_fixed_observer")
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(repo),str(root),str(out),mode]
    d=m.observation(uid,gid,args,str(root),home,dict(cpu_usec=180_000_000,wall_ns=240_000_000_000))
    d["mode"]=mode;d["invocation_sha256"]=h(raw(args));d["source_main"]=MAIN
    if d["result"]=="OBSERVED_RESEARCH_ONLY":
        q=out/("live-"+mode)
        d["r36_result_sha256"]=h((q/"independent-result.json").read_bytes())
        d["r36_observation_sha256"]=h((q/"fresh/integration-observations.json").read_bytes())
        d["immutable_cache_report_sha256"]=h((out/("cache-"+mode+".json")).read_bytes())
        d["clock_native_sha256"]=h((out/("clock-native-"+mode+".json")).read_bytes())
        d["clock_fixture_sha256"]=h((out/("clock-fixture-"+mode+".json")).read_bytes())
    p=out/("cgroup-"+mode+".json")
    with p.open("xb") as f:f.write(raw(d))
    os.chown(p,uid,gid)
    print("R38",mode,d["result"],d["refusal"],d["cpu_delta"],flush=True)
    need(d["result"]=="OBSERVED_RESEARCH_ONLY" and d["refusal"] is None,"r38_worker_hold")
def finish(repo,root,out):
    setup(root);clk=module(repo/(DIR+"r38_native_clock_window.py"),"r38_finish_clock")
    audit=module(repo/(DIR+"r37_whole_worker_independent.py"),"r38_prior_audit")
    result=load(out/"result.json");audit.nonauthority(result);boot=audit.audit_modes(out,result)
    original=(root/CONTRACT_PATH).read_bytes();clk.contract_bytes(original,CONTRACT)
    stats={};scope_sets=[]
    for mode in ("normal","optimized"):
        def semantic(p):return {k:v for k,v in inventory(p).items() if not k.endswith("resource-measurements.json")}
        need(semantic(out/("live-"+mode))==semantic(repo/PARENT/("live-"+mode)),"r38_baseline")
        meter=load(out/("cgroup-"+mode+".json"))
        native=out/("clock-native-"+mode+".json");fp=out/("clock-fixture-"+mode+".json")
        need(meter["clock_native_sha256"]==h(native.read_bytes()) and meter["clock_fixture_sha256"]==h(fp.read_bytes()),"r38_clock_binding")
        rows=load(native);q=out/("live-"+mode)/"fresh";obs=load(q/"integration-observations.json");meas=load(q/"resource-measurements.json")
        by={x["source_plan_pin"]:x for x in obs};mm={x["observation_pin"]:x for x in meas}
        need(len(rows)==len(by)==len(mm)==3,"r38_native_domain")
        scopes=[]
        for x in rows:
            authority(x);o=by[x["source_plan_pin"]]
            need(x["native_observation_pin"]==h(raw(o)) and x["scope_pin"]==o["scope_pin"] and
                 x["r36_measurement_sha256"]==h(raw(mm[x["native_observation_pin"]])) and x["refusal"]=="EXPIRED" and
                 x["first"]["boot_id"]==x["last"]["boot_id"]==boot and x["fixture_only"] is False,
                 "r38_native_evidence")
            expected=clk.temporal_record(original,CONTRACT,x["first"],x["last"],scope_pin=x["scope_pin"],
                observation_pin=x["native_observation_pin"],history_sha256=x["owner_history_sha256"],cycle_point=x["cycle_point"],fixture=False)
            need(all(x[k]==v for k,v in expected.items()),"r38_recomputed_window")
            scopes.append((x["source_plan_pin"],x["native_observation_pin"],x["owner_history_sha256"],x["cycle_point"]))
        scope_sets.append(scopes)
        f=load(fp);fb=clk.raw(f["contract"]);c=clk.contract_bytes(fb,f["contract_sha256"])
        need(c["mission_id"]!=json.loads(original)["mission_id"] and c["parent_contract_digest"]=="" and
             c["revision"]==0 and c["authority_scope"]["requested_capabilities"]==[] and f["fixture_is_not_renewal"] is True and
             f["first"]["temporal_result"]=="OBSERVED_WINDOW_ONLY" and f["at_use_after_expiry"]["refusal"]=="EXPIRED" and
             len(f["synthetic_comparator_faults"])==7 and f["boundary_tests"]==5 and f["altered_contract_refused"] is True,"r38_fixture_audit")
        for name in ("first","at_use_after_expiry"):
            x=f[name];authority(x)
            need(x["first"]["boot_id"]==x["last"]["boot_id"]==boot and
                 clk.temporal_record(fb,h(fb),x["first"],x["last"],scope_pin=x["scope_pin"],observation_pin=None,
                     history_sha256=None,cycle_point=None,fixture=True)==x,"r38_fixture_recompute")
        stats[mode]=meter["cpu_delta"]["usage_usec"]
    need(scope_sets[0]==scope_sets[1],"r38_mode_scope")
    report=dict(status="R38_SCOPED_NATIVE_CLOCK_WINDOW_SANDBOX_PASS",source_main=MAIN,
        R37_members_rehashed=241,R37_parent_audit_sha256=h((out/"r37-parent-audit.json").read_bytes()),
        actual_native_expired_observations=6,actual_separate_positive_windows=2,actual_expiry_reobservations=2,
        synthetic_clock_comparator_refusals=14,synthetic_boundary_checks=10,altered_contract_refusals=2,
        original_native_contract_unchanged=True,normal_optimized_scope_exact=True,
        original_R36_R37_semantics_exact=True,cpu_usec=stats,unchanged_resource_budget=True,
        external_time_authority_verified=False,production_clock_validated=False,absolute_utc_accuracy_unverified=True,
        intermediate_clock_steps_unexcluded=True,clock_margin_is_research_policy=True,
        current_native_execution_eligibility="HOLD",native_promotion="HOLD",production_resource_policy="HOLD",
        authority=False,execution_permission=False,host_invoked=False,production_activation=False,independent_runner_certified=False)
    (out/"r38-result.json").write_bytes(raw(report));print(raw(report).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(*map(Path,sys.argv[2:5]),sys.argv[5])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
