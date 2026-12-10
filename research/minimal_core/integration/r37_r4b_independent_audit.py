"""R37 R4B independent audit: exact retained bytes and fresh full reconstruction.
Never derive current admission from historical receipts or measured CPU.
Only the original R4 research candidate is exercised; no runtime mutation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
DIR="research/minimal_core/integration/"
STEM="research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-r4b-48568050020-1"
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
BOOT="354c73b0-eae4-4ee8-87c2-54a5ce7e7539"
RUNNER="GitHub Actions 1000447995"
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False)+"\n").encode()
def load(p):return json.loads(p.read_bytes())
def inventory(d):return {p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob("*") if p.is_file()}
def module(p,name):
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def audit_cache(root,mode):
    c=load(root/("cache-"+mode+".json"));m=load(root/("cgroup-"+mode+".json"))
    need(c["mode"]==mode and c["cache_scope"]=="single_trusted_process" and
         c["exact_inputs_only"] is True and c["live_gates_cached"] is False and
         c["original_modules_modified"] is False and c["authority"] is False and
         c["execution_permission"] is False and m["immutable_cache_report_sha256"]==h((root/("cache-"+mode+".json")).read_bytes()),"r37r4bi_cache_binding")
    expected={
      "runtime.kuuos_autonomous_mission_cycle_certified_segment_store_v0_22_r35.fixed":(56,49,7,6),
      "runtime.kuuos_autonomous_mission_cycle_store_v0_22.validate":(30,26,4,3),
      "runtime.kuuos_minimal_core_reassembly_v9_r21_r24._validate":(45,32,13,12),
      "runtime.kuuos_minimal_core_reassembly_v9_r21_r30.validate":(23,19,4,3)}
    need(set(c["stats"])==set(expected),"r37r4bi_validator_domain")
    for k,s in c["stats"].items():
        need(tuple(s[n] for n in ("calls","hits","misses","entries"))==expected[k] and
             s["bypasses"]==0 and s["calls"]==s["hits"]+s["misses"] and s["misses"]==s["entries"]+1 and
             all(s[n] is True for n in ("exact_original_recheck","return_alias_refused","changed_input_refused","failed_result_not_cached")) and
             s["original_cpu_ns"]>0 and s["hit_decode_cpu_ns"]>0,"r37r4bi_cache_scope:"+k)
    return {k:{n:s[n] for n in ("calls","hits","misses","entries","bypasses","exact_original_recheck","return_alias_refused","changed_input_refused","failed_result_not_cached")} for k,s in c["stats"].items()}
def audit_result(repo,d):
    a=module(repo/(DIR+"r37_whole_worker_independent.py"),"r37_original_audit")
    res=load(d/"result.json");a.nonauthority(res);boot=a.audit_modes(d,res)
    r=load(d/"r4-result.json")
    need(r["status"]=="R37_R4_IMMUTABLE_VALIDATION_SANDBOX_PASS" and r["source_main"]==MAIN and
         r["full_baseline_semantics_exact"] is True and r["unchanged_budget"] is True and
         r["current_resource_measurements_fresh"] is True and r["live_gates_cached"] is False and
         r["cache_guard_tests"]==8 and r["independent_runner_certified"] is False and
         r["universal_budget_feasibility"] is False and r["current_native_execution_eligibility"]=="HOLD" and
         r["native_promotion"]=="HOLD" and r["production_resource_policy"]=="HOLD" and
         all(r[k] is False for k in ("authority","execution_permission","host_invoked","production_activation")),"r37r4bi_result")
    caches={m:audit_cache(d,m) for m in ("normal","optimized")}
    need(caches["normal"]==caches["optimized"],"r37r4bi_cache_modes")
    for m in caches:
        cpu=load(d/("cgroup-"+m+".json"))
        need(cpu["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and
             cpu["cpu_delta"]["usage_usec"]==r["cpu_usec"][m] and
             r["cache_stats"][m]==load(d/("cache-"+m+".json"))["stats"],"r37r4bi_cpu_cache_link")
    need(r["R2_obstruction_sha256"]==h((d/"r2-obstruction.json").read_bytes()) and
         r["R3_obstruction_sha256"]==h((d/"r3-obstruction.json").read_bytes()),"r37r4bi_counterevidence")
    need(load(d/"r4-preflight-obstruction.json")["corrected_source_pin"] is True,"r37r4bi_preflight")
    v=load(d/"reaped-child-cgroup.json");n=load(d/"no-descendant-cgroup.json");a.audit_counter(v);a.audit_counter(n)
    child=load(d/"child-wait4.json")
    need(v["boot_id"]==n["boot_id"]==boot and v["result"]=="OBSERVED_RESEARCH_ONLY" and
         n["refusal"]=="NO_DESCENDANT_WITNESS" and child["root_migration_refused"] is True and
         child["wait4_cpu_usec"]>=295000 and v["cpu_delta"]["usage_usec"]+5000>=child["wait4_cpu_usec"]+child["root_cpu_usec"],
         "r37r4bi_child_accounting")
    return boot,r,caches
def parent(repo,archive,out):
    d=repo/STEM;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="1407702aa708ce57a8035255951788f20d4bc5b2" and
         r["run_id"]=="48568050020" and r["runner"]==RUNNER and
         r["tested_head"]=="5284cc3922f73d11f92ae69128015eff967aa9a3","r37r4bi_parent")
    files=inventory(d);files.pop("receipt.json")
    need(len(files)==239 and files==r["files"],"r37r4bi_inventory")
    z=archive.read_bytes()
    need(len(z)==866347 and h(z)=="d71cb53442436a8a20568d5021ec073d121a79002139f0b8eafb63aa5c8a4731","r37r4bi_archive")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==239 and set(names)==set(files) and
             all(h(zz.read(k))==v for k,v in files.items()),"r37r4bi_zip")
    boot,rr,c=audit_result(repo,d)
    need(boot==BOOT and all(r[k]==v for k,v in rr.items()),"r37r4bi_receipt_result")
    (out/"r4b-parent-audit.json").write_bytes(raw(dict(sandbox_run=r["run_id"],sandbox_boot_id=boot,
        sandbox_runner=RUNNER,sandbox_receipt_sha256=h(b),archive_sha256=h(z),archive_crc_ok=True,
        all_git_zip_members=239,hidden_members_included=True,cache_semantics=c,authority=False,execution_permission=False)))
    print("R37 R4B 239/239 saved Git and ZIP members; exact cache and resource scope",flush=True)
def finish(repo,out):
    p=load(out/"r4b-parent-audit.json");boot,r,c=audit_result(repo,out)
    need(boot!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER and os.environ["GITHUB_RUN_ID"]!="48568050020","r37r4bi_runner")
    need(c==p["cache_semantics"],"r37r4bi_cache_semantics")
    for mode in ("normal","optimized"):
        def semantic(d):return {k:v for k,v in inventory(d).items() if not k.endswith("resource-measurements.json")}
        need(semantic(out/("live-"+mode))==semantic(repo/STEM/("live-"+mode)),"r37r4bi_semantics:"+mode)
    for name in ("r1-counterevidence.json","r2-obstruction.json","r3-obstruction.json","r4-preflight-obstruction.json"):
        need((out/name).read_bytes()==(repo/STEM/name).read_bytes(),"r37r4bi_prior_obstruction:"+name)
    record=dict(status="R37_R4B_INDEPENDENT_SCOPED_PASS",source_main=MAIN,independent_runner_certified=True,
        sandbox_members=239,sandbox_receipt_sha256=p["sandbox_receipt_sha256"],sandbox_archive_sha256=p["archive_sha256"],
        sandbox_boot_id=BOOT,independent_boot_id=boot,independent_runner=os.environ["RUNNER_NAME"],
        same_fixed_r4_candidate=True,full_baseline_semantics_exact=True,cache_semantics_exact=True,
        prior_obstructions_retained=True,fresh_cpu_usec=r["cpu_usec"],unchanged_budget=True,
        reaped_child_cpu_observed=True,live_gates_cached=False,current_resource_measurements_fresh=True,
        universal_budget_feasibility=False,current_native_execution_eligibility="HOLD",native_promotion="HOLD",
        production_resource_policy="HOLD",authority=False,execution_permission=False,host_invoked=False,production_activation=False)
    (out/"r4b-independent-result.json").write_bytes(raw(record));print(raw(record).decode(),flush=True)
if __name__=="__main__":
    if sys.argv[1]=="parent":parent(*map(Path,sys.argv[2:]))
    elif sys.argv[1]=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
