"""R56 receipt binding and obstruction-directed finite planning.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r55-objective-resource-eligibility-independent-r2-49261704532-1"
ZIP="87b63d3e41133fd21ed84f9001026087869dd05900d504c05cc1942801fc5692"
INPUT="e92ffcad5c9390886d653735b5648e8a3fbd623336be1216a27a0a7b5fcfcb73"
REPORT="2a86f17b56080a3e43791dbceab7bfc172f7b74ef586046f3762ce4019649b01"
IR="2c8907537ecf950630f8982be491c00513e991764ebdb8f46d223fd0dc754ae3"
FAILURE="206abf512843ac3346051b58cd313f9f006b01700fc1fefd8301994740346c17"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R56:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r55_objective_resource_eligibility_independent_r2.py","ff2eab24ff534b1ff24c3a7bd3dc154e656cf236","r56_a55")
def core():return load("runtime/kuuos_native_active_self_organization_obstruction_exploration_v0_17.py",None,"r56_core")
def bind(z,out):
    a=oracle();c=core();pre=a.oracle().archive_oracle().archive(z,866623,185,ZIP,"da6ca16f2aeffd9fd90e238a0c3862009c411a36")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="b19767395f82104dbb7c175417b391a675c6557b" and blob(ap.read_bytes())=="251b19d953805316d1dee80965d785ab27e763aa" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49261704532-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R55_ELIGIBILITY_INDEPENDENT_PASS" and fr["run_id"]=="49261704532" and fr["tested_head"]=="1be77fda8db91ffe8ebe5068493706cd1712452c" and fr["artifact_id"]=="16738106794" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="d68444aa1a21ce01ae7427230bb5a60d0a8ad43d" and fr["evidence_tree"]=="4267a8a87c82d5c360b3e0d01f8c1e2d920fe1b1" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49261704532-run.json");need(api["id"]==49261704532 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r55-independent-result.json");b=f.read("r55-input.json");r=f.read("r55-normal.json");e=f.read("r55-independent-r1-failure-reaudit.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r55-independent-result.json")
        need(blob(ib)=="2f65a8cba40eb1a0200bb5016ea2e3546e999012" and sha(ib)==fr["independent_result_sha256"]==IR and old["fresh"]==now["fresh"]==old["sandbox"] and sha(b)==INPUT and sha(r)==REPORT and r==f.read("r55-optimized.json") and b==(out/"r55-input.json").read_bytes() and r==(out/"r55-normal.json").read_bytes()==(out/"r55-optimized.json").read_bytes(),"parent_exact")
        need(blob(e)=="715d37684d89bf643a2e6410c4c46db891250aef" and sha(e)==FAILURE==old["r1_failure_reaudit_sha256"]==now["r1_failure_reaudit_sha256"] and e==(out/"r55-independent-r1-failure-reaudit.json").read_bytes() and json.loads(e)["certificate_promoted"] is False,"failure_retained")
    need(now["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=old["run_id"] and now["boot"]!=old["boot"] and now["runner"]!=old["runner"],"fresh_reaudit")
    v=json.loads(r);need(v["memory_head"]==c.JOIN==old["fresh"]["memory_head"] and v["checkpoint_digest"]==c.CHECKPOINT==old["fresh"]["checkpoint_digest"] and old["fresh"]["regret_preference_disagreements"]==176,"parent_memory")
    put(out/"r56-input.json",dict(schema="r56-obstruction-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(v),parent_input_sha256=INPUT,parent_report_sha256=REPORT,parent_independent_result_sha256=IR,parent_failure_reaudit_sha256=FAILURE,parent_final_receipt_blobs=["aa92cfc68a222dc53b7fe09901c5dff7050f9140","b19767395f82104dbb7c175417b391a675c6557b"],prior_archive_count=39))
def replay(out,dst):
    b=(out/"r55-normal.json").read_bytes();need(sha(b)==REPORT,"parent_report")
    x=read(out/"r56-input.json");c=core()
    need(x["parent_input_sha256"]==INPUT and x["parent_report_sha256"]==REPORT and x["parent_independent_result_sha256"]==IR and x["parent_failure_reaudit_sha256"]==FAILURE and x["parent_final_receipt_blobs"]==["aa92cfc68a222dc53b7fe09901c5dff7050f9140","b19767395f82104dbb7c175417b391a675c6557b"],"receipt_binding")
    r=json.loads(b);v=c.evaluate(x,r)
    for label,xx,rr in (("wrong_parent",dict(x,memory_head="0"*64),r),("false_authority",x,dict(r,objective_weight_authorized=True)),("wrong_domain",x,dict(r,interval_results=r["interval_results"][:-1])),("false_dependence",x,dict(r,dependence_identified=True))):
        try:c.evaluate(xx,rr)
        except ValueError:pass
        else:need(False,label)
    need(c.maximal_subintervals([(0,2),(1,2),(1,3),(2,3)])==[(0,2),(1,3)],"refinement_regression")
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r56-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and r.get("interval_count")==300 and r.get("refinement_group_count")==2400 and r.get("conditional_matrix_count")==8400 and r.get("objective_weight_authorized") is False and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r56-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R56_PREUPLOAD_PASS" if ok else "R56_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R56_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r56-normal.json"]==pre["files"]["r56-optimized.json"]==sha(rb) and pre["files"]["r55-input.json"]==INPUT and pre["files"]["r55-normal.json"]==REPORT and pre["files"]["r55-independent-r1-failure-reaudit.json"]==FAILURE,"result_binding")
    r=json.loads(rb);g=r["obligation_graph"]
    need(r["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and r["interval_count"]==len(r["refinement_results"])==300 and r["refinement_group_count"]==2400 and r["conditional_matrix_count"]==8400 and len(r["conditional_matrix_summaries"])==28 and g["synthetic_completion_subsets"]==512 and g["actual_completed"]==[] and g["actual_request_ready"] is False and g["actual_dispatch_allowed"] is False and r["actual_gate_status"]["execution_permission"] is False and r["unique_runner_clusters"]==19 and r["new_native_workers"]==r["new_observation_clusters"]==0 and r["objective_weight_authorized"] is r["total_cpu_budget_authorized"] is r["dependence_identified"] is r["stochastic_independence_certified"] is r["cycle9_executed"] is False and r["global_action"]=="NO_CHANGE" and all(r[k]==v for k,v in core().FLAGS.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r56-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R56_OBSTRUCTION_SANDBOX_PASS" if ok else "R56_OBSTRUCTION_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
