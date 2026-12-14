"""R55: rebind R54 independent evidence and audit interval/resource eligibility.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r54-objective-conditioned-selection-independent-49253527949-1"
ZIP="9e76e7e62b804e04e427f4a4c7208f51bdfb69c47e54527455f19ec0bc0e0c8d"
INPUT="2156abdb83497d7ea7f15b7b261967d38b67a9f3ba668ed17981ac50a817e466"
REPORT="6079b27be9c2f3154a7c5b2da47160f6da657b6ae84a5b73ed4aaf81dd787127"
PRIOR="1379691e80cb68b5b7a04eff3e1fe73cfaeb06c0c8009638c0f03101368a705a"
IR="5024024faa9f32f230b01775ea1a19c97cf182c5ce33b836cfe4ac57dd1640c4"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R55:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r54_objective_conditioned_selection_independent.py","4e6b7cc921c0631beb70128d9f0c209d04d8a34e","r55_a54")
def core():return load("runtime/kuuos_native_active_self_organization_objective_resource_v0_16.py",None,"r55_core")
def bind(z,out):
    a=oracle();c=core();pre=a.archive_oracle().archive(z,712294,167,ZIP,"f3bb382f2ae50cbf63cf82dab4fe00445b0c17f6")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="a638975f11ea7ce375a308d2daa0c6bd9a035d76" and blob(ap.read_bytes())=="3231efc39de2a4a6c0a84d95694cbdbe89ba2a3d" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49253527949-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R54_OBJECTIVE_INDEPENDENT_PASS" and fr["run_id"]=="49253527949" and fr["tested_head"]=="38d546fefb29bd1c74da29d994521e08d6b1ec02" and fr["artifact_id"]=="16733644532" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="cb1c67642aecbf281c8ea2617714ac27f80f6466" and fr["evidence_tree"]=="a713e5e525cfb979dc34b791d1a704bb9da743ce" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49253527949-run.json");need(api["id"]==49253527949 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r54-independent-result.json");b=f.read("r54-input.json");r=f.read("r54-normal.json");p=f.read("r53-normal.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r54-independent-result.json")
        need(blob(ib)=="59549a3a052d4c6898e87cdfa27bf042fd4a709c" and sha(ib)==fr["independent_result_sha256"]==IR and old["fresh"]==now["fresh"]==old["sandbox"] and sha(b)==INPUT and sha(r)==REPORT and sha(p)==PRIOR and r==f.read("r54-optimized.json") and b==(out/"r54-input.json").read_bytes() and r==(out/"r54-normal.json").read_bytes()==(out/"r54-optimized.json").read_bytes() and p==(out/"r53-normal.json").read_bytes(),"parent_exact")
    need(now["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=old["run_id"] and now["boot"]!=old["boot"] and now["runner"]!=old["runner"],"fresh_reaudit")
    v=json.loads(r);need(v["memory_head"]==c.JOIN==old["fresh"]["memory_head"] and v["checkpoint_digest"]==old["fresh"]["checkpoint_digest"] and all(t["strict_witness"] is True for t in old["fresh"]["separate_minima_gap_witnesses"]),"parent_memory")
    put(out/"r55-input.json",dict(schema="r55-objective-resource-input-v1",memory_head=v["memory_head"],checkpoint_digest=v["checkpoint_digest"],parent_report_digest=c.dig(v),parent_input_sha256=INPUT,parent_report_sha256=REPORT,parent_independent_result_sha256=IR,parent_final_receipt_blobs=["6930e391aa312ad11e1cb8b5fe02bfba0e2cb0cf","a638975f11ea7ce375a308d2daa0c6bd9a035d76"],prior_archive_count=36))
def replay(out,dst):
    b=(out/"r54-normal.json").read_bytes();p=(out/"r53-normal.json").read_bytes();need(sha(b)==REPORT and sha(p)==PRIOR,"parent_report")
    x=read(out/"r55-input.json");c=core()
    need(x["parent_input_sha256"]==INPUT and x["parent_report_sha256"]==REPORT and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blobs"]==["6930e391aa312ad11e1cb8b5fe02bfba0e2cb0cf","a638975f11ea7ce375a308d2daa0c6bd9a035d76"],"receipt_binding")
    r=json.loads(b);prior=json.loads(p);v=c.evaluate(x,r,prior)
    for label,xx,rr in (("wrong_parent",dict(x,memory_head="0"*64),r),("false_authority",x,dict(r,objective_weight_authorized=True)),("wrong_domain",x,dict(r,scenario_tradeoffs=r["scenario_tradeoffs"][:-1]))):
        try:c.evaluate(xx,rr,prior)
        except ValueError:pass
        else:need(False,label)
    try:c.gate_state(dict.fromkeys(c.GATES,"PASS"))
    except ValueError:pass
    else:need(False,"unknown_gate_token")
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r55-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R55_CONDITIONAL_OBJECTIVE_RESOURCE_ELIGIBILITY" and r.get("interval_count")==300 and len(r.get("budget_cases",[]))==7 and len(r.get("synthetic_gate_cases",[]))==81 and r.get("objective_weight_authorized") is False and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r55-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R55_PREUPLOAD_PASS" if ok else "R55_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R55_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r55-normal.json"]==pre["files"]["r55-optimized.json"]==sha(rb) and pre["files"]["r54-input.json"]==INPUT and pre["files"]["r54-normal.json"]==REPORT and pre["files"]["r53-normal.json"]==PRIOR,"result_binding")
    r=json.loads(rb)
    need(r["status"]=="R55_CONDITIONAL_OBJECTIVE_RESOURCE_ELIGIBILITY" and r["interval_count"]==len(r["interval_results"])==300 and len(r["weight_endpoints"])==24 and r["scenario_count"]==36 and len(r["budget_cases"])==7 and len(r["synthetic_gate_cases"])==81 and r["synthetic_gate_counts"]==dict(NOT_ELIGIBLE_DECLARED_DENIAL=65,HOLD_MISSING_QUALIFICATION=15,CONDITIONAL_PRECONDITIONS_SATISFIED_NOT_DISPATCH=1) and r["actual_gate_status"]==dict(tokens=dict.fromkeys(core().GATES,"MISSING"),status="HOLD_MISSING_QUALIFICATION",execution_permission=False) and r["unique_runner_clusters"]==19 and r["new_native_workers"]==r["new_observation_clusters"]==0 and r["objective_weight_authorized"] is r["total_cpu_budget_authorized"] is r["dependence_identified"] is r["stochastic_independence_certified"] is r["cycle9_executed"] is False and r["global_action"]=="NO_CHANGE" and all(r[k]==v for k,v in core().FLAGS.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r55-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R55_ELIGIBILITY_SANDBOX_PASS" if ok else "R55_ELIGIBILITY_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
