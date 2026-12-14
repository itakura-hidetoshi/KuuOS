"""R59 certified-parent binding and success-preserving information-cost Sandbox.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No authority, calibration or adoption inferred from synthetic computations.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r58-robust-acquisition-policy-independent-r3-49275356574-1"
ZIP="3cd8f02cc80304e094f936d1cb10fde84675e5f97318ab1e90825a1e916f0d5e"
PINPUT="c83b4980bd91a7f68e50536a808901c60929c7c3daebf9afbeb2edd7add896c2"
PREPORT="9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700"
GRAPH="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
IR="5466cf3fcbe76d18d045d89ed0382f48c780246c1f99b638e06af9a8d69f6092"
AGREEMENT="3cdd06ee985a53a61681a93a5f819b927e8e2e129cf4b2582b8f3bb76ba24577"
FAILED="feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT","R59_POLICY","R59_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R59:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r58_robust_acquisition_policy_independent.py","55ac808a61b68069c246dcc99a80967ce9e31dba","r59_a58")
def core():return load("runtime/kuuos_native_active_self_organization_information_cost_v0_20.py",None,"r59_core")
def bind(z,out):
    a=oracle();c=core()
    pre=a.parent_oracle().archive_oracle().archive(z,2043727,243,ZIP,"89b11fab515a1ba43d49ceeb2cc41fd7170c9666")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="476dd16808d0f45199a081f13b3e8f41fd9966ff" and blob(ap.read_bytes())=="9309be8c1d02711898805949e71c3994d1270909" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49275356574-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R58_ROBUST_INDEPENDENT_PASS" and fr["run_id"]=="49275356574" and fr["tested_head"]=="313c42e8cb657eb365417ee7fdb664f0dfda0893" and fr["artifact_id"]=="16743174488" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="1993185bf9bb1339ad751cf6d1d50f6ecce391fe" and fr["evidence_tree"]=="e5df39782e3a3ece99d32a4120084be0857501fe" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49275356574-run.json");need(api["id"]==49275356574 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r58-independent-result.json");r=f.read("r58-normal.json");p=f.read("r56-normal.json");b=f.read("r58-input.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r58-independent-result.json")
        need(blob(ib)=="fd0535ea35f2ae08a01edbf51017cdf0f383a47c" and sha(ib)==IR==fr["independent_result_sha256"] and sha(r)==PREPORT and sha(p)==GRAPH and sha(b)==PINPUT and r==f.read("r58-optimized.json"),"parent_bytes")
        need(all((out/n).read_bytes()==v for n,v in (("r58-input.json",b),("r58-normal.json",r),("r58-optimized.json",r),("r56-normal.json",p))),"fresh_replay")
        agree=f.read("r58-independent-r1-replay-agreement.json");need(sha(agree)==AGREEMENT and json.loads(agree)["all_nonidentity_fields_equal"] is True and json.loads(agree)["original_independent_receipt"] is False and sha(f.read("r58-independent-r1-failure.zip"))==FAILED and f.read("r58-independent-r1-failure.zip")== (out/"r58-independent-r1-failure.zip").read_bytes(),"old_failure")
        need(read(out/"r58-independent-r1-replay-agreement.json")["all_nonidentity_fields_equal"] is True and read(out/"r58-independent-r2-pre-run-obstruction.json")["root_cause_confirmed"] is False,"retained_obstructions")
    excluded=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in excluded}=={k:v for k,v in now.items() if k not in excluded} and all(old[k]!=now[k] for k in excluded) and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_independent")
    need(now["fresh"]["memory_head"]==c.JOIN and now["fresh"]["checkpoint_digest"]==c.CHECKPOINT,"memory")
    put(out/"r59-input.json",dict(schema="r59-success-preserving-information-cost-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(json.loads(r)),parent_summary_digest=c.dig(old["fresh"]),parent_input_sha256=PINPUT,parent_report_sha256=PREPORT,parent_graph_report_sha256=GRAPH,parent_independent_result_sha256=IR,parent_final_receipt_blob="476dd16808d0f45199a081f13b3e8f41fd9966ff",prior_git_archives=46,raw_failure_artifacts=1))
def replay(out,dst):
    r=(out/"r58-normal.json").read_bytes();g=(out/"r56-normal.json").read_bytes();ir=read(out/"r58-independent-result.json");x=read(out/"r59-input.json");c=core()
    need(sha(r)==PREPORT and sha(g)==GRAPH and x["parent_input_sha256"]==PINPUT and x["parent_report_sha256"]==PREPORT and x["parent_graph_report_sha256"]==GRAPH and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blob"]=="476dd16808d0f45199a081f13b3e8f41fd9966ff","receipt_binding")
    p=json.loads(r);graph=json.loads(g);v=c.evaluate(x,p,graph,ir)
    for label,xx,rr in (("memory",dict(x,memory_head="0"*64),p),("authority",x,dict(p,authority=True)),("calibration",x,dict(p,actual_probability_model="CALIBRATED")),("archive",dict(x,prior_git_archives=45),p)):
        try:c.evaluate(xx,rr,graph,ir)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r59-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R59_CONDITIONAL_SUCCESS_PRESERVING_INFORMATION_COST" and r.get("policy_cases")==252 and r.get("cross_prior_cost_cases")==2268 and r.get("baseline_exact_cases")==36 and r.get("weighted_monotonicity_checks")==180 and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r59-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R59_PREUPLOAD_PASS" if ok else "R59_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R59_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r59-normal.json"]==pre["files"]["r59-optimized.json"]==sha(rb) and pre["files"]["r58-input.json"]==PINPUT and pre["files"]["r58-normal.json"]==PREPORT and pre["files"]["r56-normal.json"]==GRAPH and pre["files"]["r58-independent-r1-failure.zip"]==FAILED,"result_binding")
    r=json.loads(rb);c=core()
    need(r["status"]=="R59_CONDITIONAL_SUCCESS_PRESERVING_INFORMATION_COST" and r["schema"]=="r59-success-preserving-information-cost-v1" and r["policy_cases"]==len(r["policy_results"])==252 and r["group_cases"]==len(r["group_results"])==36 and r["cross_prior_cost_cases"]==len(r["cross_prior_cost_results"])==2268 and r["robust_cost_budget_cases"]==len(r["robust_cost_results"])==4 and r["baseline_exact_cases"]==36 and r["conditional_success_vector_checks"]==252 and r["weighted_monotonicity_checks"]==180 and r["prior_git_archives"]==46 and r["raw_failure_artifacts"]==1 and all(t["execution_permission"] is False for t in r["policy_results"]+r["group_results"]+r["robust_cost_results"]) and r["memory_head"]==c.JOIN and r["checkpoint_digest"]==c.CHECKPOINT and all(r[k]==v for k,v in c.FLAGS.items()) and all(r[k]==v for k,v in c.SCOPE.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r59-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for bs,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,bs,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R59_INFORMATION_COST_SANDBOX_PASS" if ok else "R59_INFORMATION_COST_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
