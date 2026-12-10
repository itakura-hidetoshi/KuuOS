"""R37 independent R2: reobserve genuine budget failure before one fresh trial.
No budget increase, no change of measured workload or original observer.
A successful retry cannot establish universal 180 s feasibility.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,sys,zipfile
from pathlib import Path
STEM="research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-independent-48563608091-1"
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False)+"\n").encode()
def load(p):return json.loads(p.read_bytes())
def audit(repo,archive,out):
    d=repo/STEM;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="abb9525fc81713c0754c9c7137f69ae724b5b043" and
         r["status"]=="R37_INDEPENDENT_HOLD" and r["run_id"]=="48563608091" and
         r["runner"]=="GitHub Actions 1000447987" and
         r["tested_head"]=="a95ad9777aeffee4ca8b92a69e247ad214ace0b2" and
         r["independent_runner_certified"] is False and r["authority"] is False and
         r["execution_permission"] is False and r["current_native_execution_eligibility"]=="HOLD",
         "r37r2_original_failure")
    files={p.relative_to(d).as_posix():h(p.read_bytes()) for p in d.rglob("*") if p.is_file()}
    files.pop("receipt.json")
    need(len(files)==97 and files==r["files"],"r37r2_failure_inventory")
    z=archive.read_bytes()
    need(len(z)==488189 and h(z)=="2e3481701157c35a488d7c04c45fa75c7c74bd32e391c646caece84e7ce1c4d9",
         "r37r2_failure_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[i.filename for i in zz.infolist() if not i.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==97 and set(names)==set(files),
             "r37r2_failure_zip_inventory")
        need(all(h(zz.read(k))==v for k,v in files.items()),"r37r2_failure_zip_bytes")
    c=load(d/"cgroup-normal.json");p=load(d/"parent-audit.json")
    need(c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and
         c["result"]=="HOLD" and c["refusal"]=="CPU_BUDGET" and
         c["cpu_delta"]["usage_usec"]==180031528 and c["exit_code"]==-9 and
         c["drained"] is True and c["descendants_observed"]==5 and c["authority"] is False and
         c["execution_permission"] is False and c["current_native_execution_eligibility"]=="HOLD" and
         p["retained_members"]==226 and p["archive_crc_ok"] is True,
         "r37r2_original_counterexample")
    log=(d/"normal.log").read_text()
    need("HOLD CPU_BUDGET" in log and "r37_unexpected_terminal" in log,"r37r2_failure_log")
    result=dict(schema="r37-independent-r2-prior-obstruction-v1",prior_run="48563608091",
        prior_saved_head="76fe10c2523be28655df0bc0bd0efb6066d2f431",prior_receipt_sha256=h(b),
        prior_boot_id=c["boot_id"],prior_cpu_usec=c["cpu_delta"]["usage_usec"],
        original_limit_usec=180000000,original_wall_limit_ns=240000000000,
        saved_members=97,zip_sha256=h(z),zip_crc_ok=True,original_budget_refusal_reobserved=True,
        drained=True,universal_budget_feasibility=False,authority=False,execution_permission=False)
    (out/"r1-counterevidence.json").write_bytes(raw(result))
    print("R37 R1 actual budget obstruction retained: 97/97 Git and ZIP bytes; 180031528 > 180000000",flush=True)
def finish(out):
    r=load(out/"independent-result.json"); prior=load(out/"r1-counterevidence.json")
    need(r["status"]=="R37_WHOLE_WORKER_OBSERVATION_INDEPENDENT_PASS" and
         r["independent_boot_id"]!=prior["prior_boot_id"] and
         r["independent_runner"]!="GitHub Actions 1000447987" and r["authority"] is False and
         r["execution_permission"] is False,"r37r2_scope")
    modes={}
    for mode in ("normal","optimized"):
        c=load(out/("cgroup-"+mode+".json"))
        need(c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and
             c["refusal"] is None and c["cpu_delta"]["usage_usec"]<=180000000,"r37r2_budget")
        modes[mode]=c["cpu_delta"]["usage_usec"]
    d=dict(status="R37_INDEPENDENT_R2_SCOPED_PASS",independent_result_sha256=h((out/"independent-result.json").read_bytes()),
           prior_obstruction_sha256=h((out/"r1-counterevidence.json").read_bytes()),
           fresh_cpu_usec=modes,unchanged_budget=True,universal_budget_feasibility=False,
           current_native_execution_eligibility="HOLD",production_resource_policy="HOLD",
           native_promotion="HOLD",authority=False,execution_permission=False)
    (out/"r2-binding.json").write_bytes(raw(d));print(raw(d).decode(),flush=True)
if __name__=="__main__":
    if sys.argv[1]=="audit":audit(*map(Path,sys.argv[2:]))
    elif sys.argv[1]=="finish":finish(Path(sys.argv[2]))
    else:raise SystemExit("unknown operation")
