"""R51 R2: retain the R1 pre-worker failure and test all possible outcomes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Synthetic arithmetic trials are never observations or training data.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r51-epistemic-native-execution-49239787687-1"
H="5ddff85f2f429a0a9f654067522fff415c9a1478bb791e73c33d1f8db655ad6d"
def need(ok,label):
    if not ok:raise ValueError("R51-R2:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def source():
    p=HERE.with_name("r66_r17_r51_epistemic_native_execution.py")
    need(blob(p.read_bytes())=="736481562cd675e6828f98fb5078a9439d4f2bac","R1_source")
    s=importlib.util.spec_from_file_location("r51_r2_base",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def audit(z,out):
    need(z.stat().st_size==327133 and sha(z.read_bytes())==H,"failed_zip")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    r=read(fp);a=read(ap)
    need(blob(fp.read_bytes())=="f3342f87c1193c3ca12d684e12f1cba7536a7365" and blob(ap.read_bytes())=="5bf98a2331a09192f7d0c90a1e6321f9d4cf5fa7" and sha(ap.read_bytes())==r["files"]["final-zip-audit.json"],"failure_receipts")
    need(r["status"]=="R51_EPISTEMIC_SANDBOX_FAILURE" and r["artifact_digest"]==H and r["artifact_id"]=="16729121836" and r["run_id"]=="49239787687" and r["tested_head"]=="ef393a652fee64b7d771af322b9a70a7cd6f5992" and r["evidence_commit"]=="ed9c26f397e0ad8a0b2cdde429d6a1bc761fd2b4" and r["evidence_tree"]=="2d6ac47fb28ba3127e8085f2ea72a51875d08d7f" and r["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success") and r["result_sha256"] is None and r["independent_runner_certified"] is False,"failure_status")
    actual=read(out/"49239787687-zip-audit.json")
    need(actual==a and a["exact_member_count"]==119 and a["zip_sha256"]==H and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"failed_git_zip_reaudit")
    api=read(out/"49239787687-run.json")
    need(api["id"]==49239787687 and api["head_sha"]==r["tested_head"] and api["status"]=="completed" and api["conclusion"]=="failure","run")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();b=f.read("receipt.json");p=json.loads(b);plan=f.read("r51-frozen-plan.json");old=json.loads(plan)
        need(len(names)==len(set(names))==119 and f.testzip() is None and blob(b)=="6e4f25527cfadfd8443fb0050195c8a42a96563e" and set(p["files"])==set(names)-{"receipt.json"} and all(sha(f.read(n))==h for n,h in p["files"].items()),"failed_members")
        need(p["status"]=="R51_PREUPLOAD_FAILURE" and p["steps"]==dict(BIND="success",R50REPLAY="success",R50RESTORE="success",HISTORY="success",REPLAY="failure",MEASURE="skipped",FEEDBACK="skipped",RESTORE="skipped"),"failure_boundary")
        need(not any(n.startswith("pair") or n in ("fixture-stage.json","r51-preexecution-receipt.json","r51-observation.json","r51-event.json","r51-result.json","r51-checkpoint-next.json") for n in names),"no_worker_or_learning")
        need(blob(plan)=="209230dae183cc8b431f3f4eae8f2651c1fbf314" and old["identity"]==dict(boot="13f27d2f-ff8c-4b7c-82d0-e6b9bc84c6c6",runner="GitHub Actions 1000449647"),"failed_plan")
        need(sha(f.read("r50-normal.json"))==source().a50().REPORT_SHA,"certified_report_retained")
    put(out/"r51-r1-failure-reaudit.json",dict(status="R51_R1_PRE_WORKER_FAILURE_RETAINED",run_id=49239787687,zip_sha256=H,exact_members=119,old_plan_blob=blob(plan),failure_stage="FIXED_NATIVE_WORKTREE_NOT_CREATED",actual_workers=0,training_rows_added=0,certificate_promoted=False,**source().core().FLAGS))
def selftest(out,dst):
    q=source();c=q.core();a=q.a50();p=q.frozen(out)
    need(read(out/"r51-r1-failure-reaudit.json")["training_rows_added"]==0 and p["identity"]["boot"]!="13f27d2f-ff8c-4b7c-82d0-e6b9bc84c6c6" and p["identity"]["runner"]!="GitHub Actions 1000449647","fresh_attempt")
    x=read(out/"r50-input.json");s=x["qualified_report"]["checkpoint"];fs=x["qualified_report"]["comparison"]["cycle8_forecasts"];packet=read(out/"r49-input.json")["packet"]
    _,m,_,o=q.q48().components()
    cases=[]
    for k in range(3):
        row=dict(source="R51_EPISTEMIC_SCOPED_TRIAL",boot="SYNTHETIC_NEVER_OBSERVED_"+str(k),runner="SYNTHETIC_NEVER_OBSERVED_"+str(k),run_id=-(k+1),profile="COMPACT_TRIAL",mode="normal",allocation=a.CFG,cycle=8,eligible_from=9,plan_digest=c.dig(p),evidence_sha256=sha(("R51_SYNTHETIC_NEVER_OBSERVED_"+str(k)).encode()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs={"normal-"+str(i):dict(baseline_cpu_usec=100000000,candidate_cpu_usec=94000000 if i<=k else 100000000,pass_margin=i<=k) for i in (1,2)})
        ev,n,f,r=c.update(p,row,s,fs,packet,q.c49(),m,o,a)
        need(r["observed_count"]==k and r["model_posteriors_checked"]==12 and r["forecasts_checked"]==64 and n["view_cluster_counts"]==dict(zip(c.VIEWS,(18,16,15,14),strict=True)) and r["global_action"]=="NO_CHANGE","synthetic_case")
        # Never persist these synthetic events, checkpoints, forecasts or model weights.
        cases.append(dict(synthetic_count=k,conditional_posteriors_checked=12,forecasts_checked=64,actual_observation=False,eligible_for_learning=False))
    need(len(s["records"])==17 and not (out/"r51-event.json").exists(),"no_synthetic_commit")
    put(dst,dict(status="R51_ALL_OUTCOMES_ARITHMETIC_SELFTEST_PASS",cases=cases,actual_native_workers=0,training_rows_added=0,**c.FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op=="audit":audit(*(Path(v).resolve() for v in args))
    elif op=="selftest":selftest(*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
