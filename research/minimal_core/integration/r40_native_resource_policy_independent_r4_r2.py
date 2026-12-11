"""R40 R4 independent R2: retain R1 failure and distinguish isolated negative fixture stores.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No admission, reservation, production policy or current authority.
"""
import copy,hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
P="research/minimal_core/evidence/integration/reassembly-v9-r21-native-resource-policy-r40-r4-48680603839-1"
PIN="561b2952b16d17c72f04ff71bd39de8661ac8b7b"
TESTED="e2b6278c7999e0a7af175bb1d647b8430a7f2c31"
BOOT="e5b3d591-16b9-4b47-b776-35c2bd75ae1d"
RUNNER="GitHub Actions 1000448069"
POLICY="345c3f748c85c3d698bde4de32b4a30721abe61e0a0822a47516b0bf470b8dac"
ZIP="3254f29e2ddeedecd784127676e1e454af7766aa2415013dfeb4e5d2bbf0195d"
FLAGS=dict(authority=False,execution_permission=False,host_invoked=False,native_mission_event=False,
    production_activation=False,active_now=False,current_compute_admission=False,production_clock_validated=False,
    external_time_authority_verified=False,production_resource_policy="HOLD",native_promotion="HOLD",
    current_native_execution_eligibility="HOLD",observation_not_capability=True,
    requires_fresh_qualification_at_use=True,reservation_created=False,compute_cost_conversion=None)
DEMANDS=dict(small=(1000000,2000000000),cpu_full=(180000000,1),elapsed_full=(1,240000000000),both_full=(180000000,240000000000))
def need(ok,msg):
    if not ok: raise ValueError(msg)
def raw(x): return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def h(b): return hashlib.sha256(b).hexdigest()
def read(p): return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f: f.write(raw(x)); f.flush(); os.fsync(f.fileno())
def flags(x): need(all(k in x and type(x[k]) is type(v) and x[k]==v for k,v in FLAGS.items()),"non_authority")
def git(repo,*args): return subprocess.check_output(["git","-C",str(repo),*args])
def module(path,name):
    spec=importlib.util.spec_from_file_location(name,path); m=importlib.util.module_from_spec(spec); spec.loader.exec_module(m); return m
def audit(d):
    r=read(d/"r40-result.json"); flags(r)
    need(r["status"]=="R40_R4_SCOPED_RESOURCE_HEADROOM_SANDBOX_PASS" and r["independent_runner_certified"] is False and r["universal_budget_feasibility"] is False and r["production_policy_certified"] is False,"scope")
    need(r["source_main"]=="dae017a705a8edb3587db5dca916a91a24714855" and r["policy_sha256"]==POLICY and h((d/"r40-policy-definition.json").read_bytes())==POLICY,"policy")
    need(r["cpu_limit_usec"]==180000000 and r["elapsed_limit_ns"]==240000000000,"budget")
    need(r["actual_hypothetical_demand_evaluations"]==48 and r["actual_full_demand_refusals"]==36 and r["synthetic_policy_checks"]==26 and r["incremental_headroom_observations"]==6 and r["original_stopped_worker_refusals_preserved"]==2 and r["inactive_worker_headroom_records"]==0,"counts")
    modes={}; scopes={}; boots=set()
    for mode in ("normal","optimized"):
        t=read(d/("cgroup-"+mode+".json")); sv=read(d/("supervisor-anchor-"+mode+".json")); a=sv["anchor"]; s=a["start"]; z=sv["after"]; boots.add(s["boot_id"])
        need(t["boot_id"]==s["boot_id"]==z["boot_id"] and t["exit_code"]==0 and t["drained"] is True and t["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),"meter")
        need(0<=t["cpu_delta"]["usage_usec"]<=180000000 and 0<=z["boot_after_ns"]-s["boot_before_ns"]<=240000000000,"actual_budget")
        need(t["supervisor_anchor_sha256"]==h((d/("supervisor-anchor-"+mode+".json")).read_bytes()),"anchor_binding")
        rows=read(d/("live-headroom-"+mode+".json")); pairs={x["source_plan_pin"]:x for x in read(d/("live-resource-prefix-"+mode+".json"))}; joint={x["source_plan_pin"]:x for x in read(d/("joint-conditions-"+mode+".json"))}
        need(len(rows)==len(pairs)==len(joint)==3 and {x["source_plan_pin"] for x in rows}==set(pairs)==set(joint),"scope_domain")
        small=full=n=0
        for i,row in enumerate(rows,1):
            need((d/("headroom-observed-"+mode+"-"+str(i)+".json")).read_bytes()==raw(row),"journal")
            k=row["source_plan_pin"]; y=pairs[k]; j=joint[k]
            need(row["scope_pin"]==y["scope_pin"]==j["scope_pin"] and row["native_observation_pin"]==y["observation_pin"]==j["native_observation_pin"] and row["measurement_sha256"]==y["measurement_sha256"]==j["r36_measurement_sha256"] and j["qualification"]=="HOLD" and j["local_native_contract_time_condition"] is False,"scope_join")
            need(row["worker_multiprocessing_alive_both"] is True and row["owner_gate_retained"] is True and row["fixture_demand_only"] is True and row["authority"] is False and row["execution_permission"] is False,"worker")
            aa,bb=row["first"],row["last"]
            need(s["boot_after_ns"]<=y["first"]["boot_after_ns"]<=aa["boot_before_ns"]<=aa["boot_after_ns"]<=bb["boot_before_ns"]<=bb["boot_after_ns"]<=y["last"]["boot_before_ns"]<=z["boot_before_ns"],"nested")
            for key in ("boot_id","cgroup","inode","root_identity","worker_identity"):
                need(aa[key]==bb[key]==y["first"][key]==y["last"][key],"sample_scope")
            for key in ("usage_usec","system_usec","user_usec"):
                need(y["first"]["cpu"][key]<=aa["cpu"][key]<=bb["cpu"][key]<=y["last"]["cpu"][key]<=t["end_cpu"][key],"monotonic")
            for label in ("first","last"):
                sample=row[label]; ev=row[label+"_evaluations"]
                need(set(ev)==set(DEMANDS),"demand_domain")
                for name,(dc,dw) in DEMANDS.items():
                    x=ev[name]; flags(x); demand=x["demand"]
                    need(type(demand["cpu_usec"]) is int and type(demand["elapsed_ns"]) is int and (demand["cpu_usec"],demand["elapsed_ns"])==(dc,dw) and demand["hypothetical_only"] is True and demand["mission_cost_units"] is None and demand["cpu_unit"]=="microseconds" and demand["elapsed_unit"]=="boottime_nanoseconds","demand")
                    c=sample["cpu"]["usage_usec"]; e=sample["boot_after_ns"]-s["boot_before_ns"]
                    need(type(c) is int and type(e) is int and c>=0 and e>=0,"sample_domain")
                    cr=180000000-c; er=240000000000-e; cs=cr-100000-dc; es=er-250000000-dw
                    reasons=(["CPU_HEADROOM"] if cs<0 else [])+(["ELAPSED_HEADROOM"] if es<0 else [])
                    expected=dict(cpu_used_usec=c,elapsed_upper_ns=e,cpu_remaining_usec=cr,elapsed_remaining_ns=er,cpu_slack_after_request_and_floor_usec=cs,elapsed_slack_after_request_and_floor_ns=es,insufficiency_reasons=reasons,numerical_headroom_observed=not reasons,capacity_observation="INSUFFICIENT_AT_SAMPLE" if reasons else "FITS_AT_SAMPLE",capacity_not_reservation=True,future_consumption_unbounded_by_this_record=True,fixture_demand_is_not_native_plan_budget=True,policy_sha256=POLICY,anchor_sha256=h(raw(a)),sample_sha256=h(raw(sample)))
                    need(all(type(x[key]) is type(v) and x[key]==v for key,v in expected.items()),"independent_integer_rederive")
                    n+=1
                    if name=="small": small+=not reasons
                    else: need(bool(reasons),"full_demand"); full+=1
        need(n==24 and full==18 and small>=1,"mode_counts")
        inactive=read(d/("inactive-worker-refusals-"+mode+".json")); need(len(inactive)==1 and inactive[0]["reason"]=="HOLD:inactive_generation" and inactive[0]["headroom_record_emitted"] is False and inactive[0]["original_refusal_propagated"] is True,"inactive")
        hist=read(d/("historical-reuse-"+mode+".json"))
        need(hist["complete"] is True and hist["current_file_reads_cached"] is False and hist["current_owner_worker_clock_checks_cached"] is False and hist["source_modules_unchanged"] is True and hist["authority"] is False and hist["execution_permission"] is False,"history_scope")
        need({x["label"] for x in hist["stats"]}=={"Archive.restore","terminal_read.replay_record"},"memo_domain")
        for v in hist["stats"]:
            need(v["calls"]==v["hits"]+v["misses"]+v["bypasses"] and v["hits"]>0 and 0<v["entries"]<=128 and all(v[k] is True for k in ("exact_original_recheck","changed_input_refused","failed_result_not_cached","immutable_bytes_or_fresh_copy")),"memo_audit")
        need(len(read(d/("policy-faults-"+mode+".json")))==13,"faults")
        modes[mode]=dict(evaluations=n,full_refusals=full,small_fits=small,cpu_usec=t["cpu_delta"]["usage_usec"],elapsed_ns=z["boot_after_ns"]-s["boot_before_ns"])
        scopes[mode]=sorted((x["source_plan_pin"],x["scope_pin"]) for x in rows)
    need(len(boots)==1 and scopes["normal"]==scopes["optimized"],"mode_scope")
    return dict(boot=next(iter(boots)),modes=modes,scopes=scopes)
def parent(repo,archive,out):
    d=repo/P; receipt=d/"receipt.json"; r=read(receipt)
    need(git(repo,"hash-object",str(receipt)).decode().strip()=="b008ba9e974ad7f9f4319298af3b2ace6518ab8e","receipt_pin")
    flags(r); need(r["runner"]==RUNNER and r["tested_head"]==TESTED and r["run_id"]=="48680603839" and len(r["files"])==266,"receipt")
    need(h(archive.read_bytes())==ZIP,"archive_digest")
    with zipfile.ZipFile(archive) as f:
        ns=[x.filename for x in f.infolist() if not x.is_dir()]
        need(len(ns)==len(set(ns))==266 and set(ns)==set(r["files"]) and f.testzip() is None,"archive_domain_crc")
        disk={x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}
        need(disk==set(ns)|{"receipt.json"},"git_domain")
        for n in ns:
            b=f.read(n); need(h(b)==r["files"][n] and b==(d/n).read_bytes()==git(repo,"show",PIN+":"+P+"/"+n),"archive_git_exact:"+n)
    v=audit(d); need(v["boot"]==BOOT,"parent_boot")
    put(out/"r40-independent-parent-audit.json",dict(archive_sha256=ZIP,members=266,crc=True,exact_git_bytes=True,runner=RUNNER,**v,authority=False,execution_permission=False))
def extra(repo,d):
    p=module(repo/"research/minimal_core/integration/r40_scoped_resource_policy.py","independent_policy")
    m=module(repo/"research/minimal_core/integration/r40_exact_historical_decode_reuse.py","independent_memo")
    a=read(d/"supervisor-anchor-normal.json")["anchor"]; s=copy.deepcopy(read(d/"live-headroom-normal.json")[0]["first"])
    # Independent boundary cases, preserving valid sample clock ordering.
    s["cpu"]["usage_usec"]=178900000; s["boot_after_ns"]=a["start"]["boot_before_ns"]+237750000000; s["boot_before_ns"]=s["boot_after_ns"]
    cases=[]
    for dc,dw,reason in ((0,0,[]),(1,0,["CPU_HEADROOM"]),(0,1,["ELAPSED_HEADROOM"]),(1,1,["CPU_HEADROOM","ELAPSED_HEADROOM"]),(-1,-1,[])):
        v=p.evaluate(p.policy_bytes(),a,s,p.demand(1000000+dc,2000000000+dw));flags(v);need(v["insufficiency_reasons"]==reason,"additional_boundary")
        cases.append(dict(cpu_delta=dc,elapsed_delta=dw,reasons=reason))
    for label,bad in (("bool_cpu",True),("float_cpu",1000000.0),("zero_cpu",0),("negative_cpu",-1)):
        try:p.evaluate(p.policy_bytes(),a,s,p.demand(bad,2000000000))
        except ValueError:cases.append(dict(case=label,refused=True))
        else:raise ValueError("additional_invalid_demand")
    for x,y in [(True,1),(1,1.0),([1],(1,)),({"a":1,"b":2},{"b":2,"a":1}),(0.0,-0.0),(b"x","x")]:
        need(m.freeze(x)!=m.freeze(y),"typed_key_collision")
    calls=[]
    def pure(v):
        calls.append(copy.deepcopy(v))
        if v.get("bad"):raise ValueError("fixture_refusal")
        return {"nested":[copy.deepcopy(v)]}
    memo=m.Memo("independent_fixture",pure,m.freeze,False,copy.deepcopy,lambda a:a)
    v={"x":[1,2]}; r=memo(v);r["nested"][0]["x"][0]=99
    need(memo(v)=={"nested":[v]} and len(calls)==1,"nested_copy")
    v["x"][0]=3;need(memo(v)=={"nested":[v]} and len(calls)==2,"changed_input")
    before=len(memo.cache)
    for _ in range(2):
        try:memo({"bad":True})
        except ValueError:pass
        else:raise ValueError("failed_cached")
    need(len(memo.cache)==before and len(calls)==4,"failure_not_cached")
    # Inspect actual install scope: only historical function bindings; no current API reassignment.
    source=repo/"research/minimal_core/integration/r40_exact_historical_decode_reuse.py"
    need(git(repo,"hash-object",str(source)).decode().strip()=="465786849f520def39f9f8054ac9c9ef6428f13b","memo_source_pin")
    text=source.read_text()
    attrs=inspect_install(text)
    # Mutate only in-memory source fixtures, never the certified implementation.
    mutations=[
        text.replace("archive.restore=restored","archive.restore=restored;tr.current_clock=replayed",1),
        text.replace("changed=copy.copy(obj)","changed=obj",1),
        text.replace('changed._inventory_bytes=b"{}"','changed._inventory_bytes=b"{}";obj._inventory_bytes=b"{}"',1),
        text.replace("tr.replay_record=replayed","tr.replay_record=restore",1),
        text.replace("ma.cache.clear();mr.cache.clear()","ma.cache.clear();mr.cache.clear();del tr.current_clock",1),
    ]
    for altered in mutations:
        need(altered!=text,"ast_fixture_not_changed")
        try:inspect_install(altered)
        except ValueError:pass
        else:raise ValueError("ast_mutation_accepted")
    return dict(boundary_cases=cases,typed_key_pairs=6,nested_return_isolation=True,changed_input_miss=True,failed_result_not_cached=True,actual_install_targets=attrs["runtime"],isolated_fixture_target=attrs["fixture"],ast_fault_injections=len(mutations),fixture_only=True)
def inspect_install(text):
    import ast
    tree=ast.parse(text)
    install=next(n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name=="install")
    # Inspect every attribute store/delete in the function tree. The one
    # exception is an explicit store on an independently copied negative-test
    # object, with the exact two preceding bindings and exact return.
    bad=next(n for n in install.body if isinstance(n,ast.FunctionDef) and n.name=="bad_archive")
    need([ast.unparse(n) for n in bad.body]==[
        "obj, key = args","changed = copy.copy(obj)","changed._inventory_bytes = b'{}'","return (changed, key)"
    ],"negative_fixture_copy_structure")
    store_nodes=[n for n in ast.walk(install) if isinstance(n,ast.Attribute) and isinstance(n.ctx,(ast.Store,ast.Del))]
    fixture=bad.body[2].targets[0]
    need(sum(n is fixture for n in store_nodes)==1,"negative_fixture_store")
    runtime=[n for n in store_nodes if n is not fixture]
    need(all(isinstance(n.ctx,ast.Store) for n in runtime),"unexpected_attribute_delete")
    need(sorted(ast.unparse(n) for n in runtime)==["archive.restore","archive.restore","tr.replay_record","tr.replay_record"],"unexpected_runtime_targets")
    # Bind both installation and restoration to their intended RHS, not just names.
    actual=[(ast.unparse(t),ast.unparse(n.value)) for n in ast.walk(install) if isinstance(n,ast.Assign) for t in n.targets if any(t is x for x in runtime)]
    need(sorted(actual)==sorted([("archive.restore","restored"),("tr.replay_record","replayed"),("archive.restore","restore"),("tr.replay_record","replay")]),"unexpected_runtime_binding")
    return dict(runtime=sorted(ast.unparse(n) for n in runtime),fixture=ast.unparse(fixture))
def prior_failure(repo,archive,out):
    prior_pin="01ff02aa27603c54eb39d7de348363524676adc7"
    path="research/minimal_core/evidence/integration/reassembly-v9-r21-native-resource-policy-r40-r4-independent-48691209729-1"
    d=repo/path; receipt=d/"receipt.json"; r=read(receipt)
    need(git(repo,"hash-object",str(receipt)).decode().strip()=="edf2334a543f37cc70352254bbd7a271145f0e96","failed_receipt_pin")
    need(r["status"]=="R40_R4_INDEPENDENT_HOLD" and r["independent_runner_certified"] is False and r["authority"] is False and r["execution_permission"] is False and r["current_native_execution_eligibility"]=="HOLD" and r["run_id"]=="48691209729" and r["tested_head"]=="335c8bcb110a62c064c6ac8e47ce626e4af6845b" and r["runner"]=="GitHub Actions 1000448093","failed_receipt")
    digest="e8822f0d85a1aaebe7c3dc7a7f80cd724e70aefdf6269a576b8eb65cf7d3b391"
    need(h(archive.read_bytes())==digest,"failed_archive_digest")
    with zipfile.ZipFile(archive) as z:
        ns=[n.filename for n in z.infolist() if not n.is_dir()]
        need(len(ns)==len(set(ns))==len(r["files"])==267 and set(ns)==set(r["files"]) and z.testzip() is None,"failed_archive_domain_crc")
        need({x.relative_to(d).as_posix() for x in d.rglob("*") if x.is_file()}==set(ns)|{"receipt.json"},"failed_disk_domain")
        for n in ns:
            b=z.read(n); need(h(b)==r["files"][n] and b==(d/n).read_bytes()==git(repo,"show",prior_pin+":"+path+"/"+n),"failed_archive_git_exact:"+n)
    need(not (d/"r40-independent-result.json").exists(),"failed_run_not_pass")
    old=module(repo/"research/minimal_core/integration/r40_native_resource_policy_independent_r4.py","fixed_failed_verifier")
    observed=audit(d)
    need(observed["boot"]=="016befc2-ad08-4d49-83e3-e4bd0fdcb48a" and observed["boot"]!=BOOT and observed["modes"]["normal"]["cpu_usec"]==127711786 and observed["modes"]["optimized"]["cpu_usec"]==129471748,"failed_run_partial_observation")
    try:old.extra(repo,d)
    except ValueError as e:need(str(e)=="unexpected_install_targets","failed_reason_changed")
    else:raise ValueError("failed_reason_not_reproduced")
    repaired=extra(repo,d)
    put(out/"r40-independent-r1-obstruction.json",dict(prior_run="48691209729",prior_run_remains_failed=True,prior_archive_sha256=digest,prior_members=267,prior_crc=True,prior_exact_git_bytes=True,prior_boot=observed["boot"],prior_partial_observations=observed["modes"],old_error="unexpected_install_targets",reproduced=True,repair_on_historical_fixture=repaired,current_qualification_not_reused=True,authority=False,execution_permission=False))
def finish(repo,d):
    prior=read(d/"r40-independent-parent-audit.json"); fresh=audit(d)
    need(os.environ["RUNNER_NAME"]!=RUNNER and fresh["boot"]!=BOOT and fresh["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"runner_boot")
    need(prior["scopes"]==json.loads(raw(fresh["scopes"])),"fixed_semantic_scope")
    prior_failure_record=read(d/"r40-independent-r1-obstruction.json")
    need(prior_failure_record["prior_run_remains_failed"] is True and prior_failure_record["reproduced"] is True and prior_failure_record["prior_exact_git_bytes"] is True and fresh["boot"]!=prior_failure_record["prior_boot"] and os.environ["RUNNER_NAME"]!="GitHub Actions 1000448093","prior_obstruction_or_fresh_runner")
    tests=extra(repo,d);put(d/"r40-independent-additional-tests.json",tests)
    r=read(d/"r40-result.json");r.update(status="R40_R4_SCOPED_RESOURCE_HEADROOM_INDEPENDENT_PASS",independent_runner_certified=True,independent_arithmetic_evaluations=48,parent_members_rehashed=266,parent_zip_crc_ok=True,parent_exact_git_bytes=True,parent_boot=BOOT,independent_boot=fresh["boot"],independent_runner=os.environ["RUNNER_NAME"],fixed_semantic_scope=True,prior_independent_failure_retained=True,prior_independent_failure_members=267,prior_independent_obstruction_sha256=h((d/"r40-independent-r1-obstruction.json").read_bytes()),additional_tests_sha256=h(raw(tests)),independent_mode_stats=fresh["modes"])
    flags(r);put(d/"r40-independent-result.json",r);print(raw(r).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="parent":parent(*map(Path,sys.argv[2:]))
    elif op=="prior-failure":prior_failure(*map(Path,sys.argv[2:]))
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
