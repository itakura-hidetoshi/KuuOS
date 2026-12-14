"""R58 bind certified R57 and evaluate common policies under model uncertainty.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r57-evidence-acquisition-policy-independent-49266997309-1"
ZIP="34656b451e5a01e18592626cb242a83e22dede04af522c156ffe7eb7352e3d57"
INPUT="85e74dcef03219ddf91f2cb1acdd0ad0589e3ccc96a929faeaf6248ce27db84f"
REPORT="0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab"
PRIOR="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
IR="80281a3b68daa82513b595a632a681ee944fe1d39920e2a3985fc4a41f8aa409"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R58:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r57_evidence_acquisition_policy_independent.py","c2ba90ea22df45fd66fbc417723bd62aea81eb46","r58_a57")
def core():return load("runtime/kuuos_native_active_self_organization_robust_acquisition_v0_19.py",None,"r58_core")
def bind(z,out):
    a=oracle();c=core();pre=a.archive_oracle().archive(z,997932,211,ZIP,"d703b05a28ce94b8c95e0ba81396396c8b3b3cab")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="9390ded5e52fca34d3c229a13e124e23f31e22c7" and blob(ap.read_bytes())=="c41d7f3bb43fe28a357276f0f2b8f254946ed3e5" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49266997309-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R57_ACQUISITION_INDEPENDENT_PASS" and fr["run_id"]=="49266997309" and fr["tested_head"]=="f40cfbc2f4417fde37fbb08c69d50c713f335573" and fr["artifact_id"]=="16740364912" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="2f5d6159e1ba3529f05a50b688dd215b3dba47ab" and fr["evidence_tree"]=="f5d57c0aac0d888cabc43cebf46cd3cd19044c67" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49266997309-run.json");need(api["id"]==49266997309 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r57-independent-result.json");b=f.read("r57-input.json");r=f.read("r57-normal.json");p=f.read("r56-normal.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r57-independent-result.json")
        need(blob(ib)=="6d4cb1d98cc58aa3d1ca49a81485fe6e8b12396a" and sha(ib)==fr["independent_result_sha256"]==IR and old["fresh"]==now["fresh"]==old["sandbox"] and sha(b)==INPUT and sha(r)==REPORT and sha(p)==PRIOR and r==f.read("r57-optimized.json") and b==(out/"r57-input.json").read_bytes() and r==(out/"r57-normal.json").read_bytes()==(out/"r57-optimized.json").read_bytes() and p==(out/"r56-normal.json").read_bytes(),"parent_exact")
    need(now["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=old["run_id"] and now["boot"]!=old["boot"] and now["runner"]!=old["runner"],"fresh_reaudit")
    v=json.loads(r);need(v["memory_head"]==c.JOIN==old["fresh"]["memory_head"] and v["checkpoint_digest"]==c.CHECKPOINT==old["fresh"]["checkpoint_digest"] and old["fresh"]["disjoint_local_global_preferences"]==12,"parent_memory")
    put(out/"r58-input.json",dict(schema="r58-robust-acquisition-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(v),parent_input_sha256=INPUT,parent_report_sha256=REPORT,parent_graph_report_sha256=PRIOR,parent_independent_result_sha256=IR,parent_final_receipt_blobs=["a2cb807f36ce8859c154105fc2f663645323a874","9390ded5e52fca34d3c229a13e124e23f31e22c7"],prior_archive_count=43))
def replay(out,dst):
    b=(out/"r57-normal.json").read_bytes();p=(out/"r56-normal.json").read_bytes();need(sha(b)==REPORT and sha(p)==PRIOR,"parent_report");x=read(out/"r58-input.json");c=core()
    need(x["parent_input_sha256"]==INPUT and x["parent_report_sha256"]==REPORT and x["parent_graph_report_sha256"]==PRIOR and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blobs"]==["a2cb807f36ce8859c154105fc2f663645323a874","9390ded5e52fca34d3c229a13e124e23f31e22c7"],"receipt_binding")
    r=json.loads(b);g=json.loads(p);v=c.evaluate(x,r,g)
    for label,xx,rr in (("wrong_parent",dict(x,memory_head="0"*64),r),("false_calibration",x,dict(r,actual_probability_model="CALIBRATED")),("false_authority",x,dict(r,objective_weight_authorized=True)),("false_dependence",x,dict(r,dependence_identified=True))):
        try:c.evaluate(xx,rr,g)
        except ValueError:pass
        else:need(False,label)
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r58-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R58_CONDITIONAL_ROBUST_ACQUISITION" and r.get("local_information_cases")==81 and r.get("policy_cases")==36 and r.get("cross_prior_cases")==324 and r.get("robust_budget_cases")==4 and r.get("actual_probability_model")=="NO_DATA" and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r58-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R58_PREUPLOAD_PASS" if ok else "R58_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R58_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r58-normal.json"]==pre["files"]["r58-optimized.json"]==sha(rb) and pre["files"]["r57-input.json"]==INPUT and pre["files"]["r57-normal.json"]==REPORT and pre["files"]["r56-normal.json"]==PRIOR,"result_binding")
    r=json.loads(rb)
    need(r["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and r["local_information_cases"]==len(r["local_information"])==81 and r["policy_cases"]==len(r["policy_results"])==36 and r["cross_prior_cases"]==len(r["cross_prior_results"])==324 and r["robust_budget_cases"]==len(r["robust_results"])==4 and r["conditional_oracle_checks"]==72 and r["actual_probability_model"]==r["actual_acquisition_cost"]=="NO_DATA" and r["actual_review_ready"] is r["actual_dispatch_allowed"] is False and all(t["execution_permission"] is False for t in r["local_information"]+r["policy_results"]+r["robust_results"]) and r["unique_runner_clusters"]==19 and r["new_native_workers"]==r["new_observation_clusters"]==0 and r["objective_weight_authorized"] is r["total_cpu_budget_authorized"] is r["dependence_identified"] is r["stochastic_independence_certified"] is r["cycle9_executed"] is False and r["global_action"]=="NO_CHANGE" and all(r[k]==v for k,v in core().FLAGS.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r58-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R58_ROBUST_SANDBOX_PASS" if ok else "R58_ROBUST_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
