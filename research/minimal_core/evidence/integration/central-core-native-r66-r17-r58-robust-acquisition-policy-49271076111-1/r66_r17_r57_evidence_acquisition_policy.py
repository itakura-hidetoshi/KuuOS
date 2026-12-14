"""R57 bind certified R56 and replay synthetic evidence acquisition policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r56-obstruction-directed-exploration-independent-49264166718-1"
ZIP="7326816ba4e19d4a00afd158234a2838f2a8a57a167ea4fc87bf1724b94e766c"
INPUT="9e0436aa13a40618d30960f5443a2e8dd6b6e18fdcee183907121be76143313c"
REPORT="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
IR="cec1f67b87461ee28482e21a7027fd0e7ebd29e91b5476e1e55e0c46aea7560b"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R57:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r56_obstruction_directed_exploration_independent.py","91f44a0ac2884b2f1ca47ca59677369867bb0b7e","r57_a56")
def core():return load("runtime/kuuos_native_active_self_organization_evidence_acquisition_v0_18.py",None,"r57_core")
def bind(z,out):
    a=oracle();c=core();pre=a.oracle().oracle().archive_oracle().archive(z,948244,198,ZIP,"67f93fd18610a1f479ddfdc1d3ac4456b6bcbf8d")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="f3761c4d495aaa96b16a18f22fe7042f17f642c5" and blob(ap.read_bytes())=="86fb7e986daad79720215400e3de2a61a8396d52" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49264166718-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R56_OBSTRUCTION_INDEPENDENT_PASS" and fr["run_id"]=="49264166718" and fr["tested_head"]=="b225bd77ab14671897e60a077cdcf2171d4ee40c" and fr["artifact_id"]=="16740225895" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="4be6077ac3827474a20842bc9b1bcf80cfdf986d" and fr["evidence_tree"]=="d432f3a6a9b9156036db6c058acf9b3abc40056b" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49264166718-run.json");need(api["id"]==49264166718 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r56-independent-result.json");b=f.read("r56-input.json");r=f.read("r56-normal.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r56-independent-result.json")
        need(blob(ib)=="f1a2889aaca0868ff57c7ed2b3a32be035b07c75" and sha(ib)==fr["independent_result_sha256"]==IR and old["fresh"]==now["fresh"]==old["sandbox"] and sha(b)==INPUT and sha(r)==REPORT and r==f.read("r56-optimized.json") and b==(out/"r56-input.json").read_bytes() and r==(out/"r56-normal.json").read_bytes()==(out/"r56-optimized.json").read_bytes(),"parent_exact")
    need(now["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=old["run_id"] and now["boot"]!=old["boot"] and now["runner"]!=old["runner"],"fresh_reaudit")
    v=json.loads(r);need(v["memory_head"]==c.JOIN==old["fresh"]["memory_head"] and v["checkpoint_digest"]==c.CHECKPOINT==old["fresh"]["checkpoint_digest"] and old["fresh"]["graph_transitions_checked"]==104,"parent_memory")
    put(out/"r57-input.json",dict(schema="r57-acquisition-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(v),parent_input_sha256=INPUT,parent_report_sha256=REPORT,parent_independent_result_sha256=IR,parent_final_receipt_blobs=["3c23b1ae73510992cdd7126316ea8fd5bdbf76b6","f3761c4d495aaa96b16a18f22fe7042f17f642c5"],prior_archive_count=41))
def replay(out,dst):
    b=(out/"r56-normal.json").read_bytes();need(sha(b)==REPORT,"parent_report");x=read(out/"r57-input.json");c=core()
    need(x["parent_input_sha256"]==INPUT and x["parent_report_sha256"]==REPORT and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blobs"]==["3c23b1ae73510992cdd7126316ea8fd5bdbf76b6","f3761c4d495aaa96b16a18f22fe7042f17f642c5"],"receipt_binding")
    r=json.loads(b);v=c.evaluate(x,r)
    for label,xx,rr in (("wrong_parent",dict(x,memory_head="0"*64),r),("false_authority",x,dict(r,objective_weight_authorized=True)),("false_dependence",x,dict(r,dependence_identified=True))):
        try:c.evaluate(xx,rr)
        except ValueError:pass
        else:need(False,label)
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r57-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and r.get("local_information_cases")==624 and r.get("policy_cases")==36 and r.get("actual_probability_model")=="NO_DATA" and r.get("actual_dispatch_allowed") is False and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r57-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R57_PREUPLOAD_PASS" if ok else "R57_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R57_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r57-normal.json"]==pre["files"]["r57-optimized.json"]==sha(rb) and pre["files"]["r56-input.json"]==INPUT and pre["files"]["r56-normal.json"]==REPORT,"result_binding")
    r=json.loads(rb)
    need(r["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and r["local_information_cases"]==len(r["local_information"])==624 and r["policy_cases"]==len(r["policy_results"])==36 and r["budget_and_information_bounds_checked"]==36 and r["closed_states"]==47 and r["graph_transitions"]==104 and r["actual_probability_model"]==r["actual_acquisition_cost"]=="NO_DATA" and r["actual_review_ready"] is r["actual_dispatch_allowed"] is False and all(t["synthetic_only"] is True and t["execution_permission"] is False for t in r["local_information"]+r["policy_results"]) and r["unique_runner_clusters"]==19 and r["new_native_workers"]==r["new_observation_clusters"]==0 and r["objective_weight_authorized"] is r["total_cpu_budget_authorized"] is r["dependence_identified"] is r["stochastic_independence_certified"] is r["cycle9_executed"] is False and r["global_action"]=="NO_CHANGE" and all(r[k]==v for k,v in core().FLAGS.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r57-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R57_ACQUISITION_SANDBOX_PASS" if ok else "R57_ACQUISITION_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
