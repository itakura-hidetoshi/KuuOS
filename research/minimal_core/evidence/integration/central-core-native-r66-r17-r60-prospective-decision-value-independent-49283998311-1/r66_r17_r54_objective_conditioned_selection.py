"""R54: rebind R53 independent evidence and evaluate exact preference regions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r53-dependence-hypothesis-learning-independent-49250407670-1"
ZIP="579ead67c68ab000580a9ea7dae53f89957da2a51f2054db725f594e34dc8679"
INPUT="77643168d7dae67141be9a7489d8b1cf7c7b4b1cde6c013ba09db78afac20f20"
REPORT="1379691e80cb68b5b7a04eff3e1fe73cfaeb06c0c8009638c0f03101368a705a"
IR="9366e4788a97832a248273709d68a1e8b5d592fd0555d639459451d835de247a"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R54:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r53_dependence_hypothesis_learning_independent.py","b7f30b6acfb227df61fc286ded4fabf6344b1aa1","r54_a53")
def core():return load("runtime/kuuos_native_active_self_organization_objective_selection_v0_15.py",None,"r54_core")
def bind(z,out):
    a=oracle();c=core();a48,_,_=a.oracle().oracle().oracles()
    pre=a48.archive(z,670271,154,ZIP,"862c49c60fa14af301be0356fcfb55e218c157b5")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="c810ad087286ccb4c1c126ec20abcc4456e01670" and blob(ap.read_bytes())=="4e6a09499082f9b38d4af5981ceb80663ac6c7de" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49250407670-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R53_DEPENDENCE_INDEPENDENT_PASS" and fr["run_id"]=="49250407670" and fr["tested_head"]=="d1d9c6f541e9b988f928b6c9fe869ce4f2e4ee4e" and fr["artifact_id"]=="16733057720" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="aad7f38d13643f47152fe7d3eede1b395ff08fcc" and fr["evidence_tree"]=="c29a35f858c59efa2b2045e85c32ccc0e381da5b" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49250407670-run.json");need(api["id"]==49250407670 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r53-independent-result.json");b=f.read("r53-input.json");r=f.read("r53-normal.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r53-independent-result.json")
        need(blob(ib)=="ee6a2d691bfd38d9eb4f433d58d93dbe5e0c882b" and sha(ib)==fr["independent_result_sha256"]==IR and old["fresh"]==now["fresh"]==old["sandbox"] and sha(b)==INPUT and sha(r)==REPORT and r==f.read("r53-optimized.json") and b==(out/"r53-input.json").read_bytes() and r==(out/"r53-normal.json").read_bytes()==(out/"r53-optimized.json").read_bytes(),"parent_exact")
    need(now["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=old["run_id"] and now["boot"]!=old["boot"] and now["runner"]!=old["runner"],"fresh_reaudit")
    v=json.loads(r)
    need(v["memory_head"]==c.JOIN==old["fresh"]["memory_head"] and v["checkpoint_digest"]==old["fresh"]["checkpoint_digest"] and old["objective_preference_disagreement"] is True,"parent_memory")
    put(out/"r54-input.json",dict(schema="r54-objective-input-v1",memory_head=v["memory_head"],checkpoint_digest=v["checkpoint_digest"],parent_report_digest=c.dig(v),parent_input_sha256=INPUT,parent_report_sha256=REPORT,parent_independent_result_sha256=IR,parent_final_receipt_blobs=["8a7da58c03328fed2420ea15d2c8d62f2e625819","c810ad087286ccb4c1c126ec20abcc4456e01670"],prior_archive_count=34))
def replay(out,dst):
    b=(out/"r53-normal.json").read_bytes();need(sha(b)==REPORT,"parent_report")
    x=read(out/"r54-input.json");c=core()
    need(x["parent_input_sha256"]==INPUT and x["parent_report_sha256"]==REPORT and x["parent_final_receipt_blobs"]==["8a7da58c03328fed2420ea15d2c8d62f2e625819","c810ad087286ccb4c1c126ec20abcc4456e01670"] and x["parent_independent_result_sha256"]==IR,"receipt_binding")
    r=json.loads(b);v=c.evaluate(x,r)
    for label,xx,rr in (("wrong_parent",dict(x,memory_head="0"*64),r),("unjustified_identification",x,dict(r,dependence_identified=True)),("wrong_domain",x,dict(r,cases=r["cases"][:-1]))):
        try:c.evaluate(xx,rr)
        except ValueError:pass
        else:need(False,label)
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r54-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R54_CONDITIONAL_OBJECTIVE_REGIONS" and r.get("scenario_count")==36 and r.get("pareto_nondominated_clusters")==[1,2] and r.get("objective_weight_authorized") is False and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r54-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R54_PREUPLOAD_PASS" if ok else "R54_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R54_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r54-normal.json"]==pre["files"]["r54-optimized.json"]==sha(rb) and pre["files"]["r53-input.json"]==INPUT and pre["files"]["r53-normal.json"]==REPORT,"result_binding")
    r=json.loads(rb)
    need(r["status"]=="R54_CONDITIONAL_OBJECTIVE_REGIONS" and r["scenario_count"]==36 and len(r["scenario_tradeoffs"])==36 and len(r["envelopes"])==6 and r["pareto_nondominated_clusters"]==[1,2] and r["weight_points"][0]["conditional_preference"]==1 and r["weight_points"][-1]["conditional_preference"]==2 and len(r["weight_points"])==len(r["open_weight_intervals"])+1 and r["unique_runner_clusters"]==19 and r["new_native_workers"]==r["new_observation_clusters"]==0 and r["objective_weight_authorized"] is r["total_cpu_budget_authorized"] is r["dependence_identified"] is r["stochastic_independence_certified"] is r["cycle9_executed"] is False and r["global_action"]=="NO_CHANGE" and all(r[k]==v for k,v in core().FLAGS.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r54-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R54_OBJECTIVE_SANDBOX_PASS" if ok else "R54_OBJECTIVE_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
