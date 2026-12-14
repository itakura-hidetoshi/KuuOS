"""R53 receipt binding and conditional eight-state dependence learning.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r52-epistemic-sibling-join-independent-49247239559-1"
ZIP="cd638000003d81a76ca0c7001e0c86986c4b4a3fb6b148301f65bcac060f9b62"
INPUT="41bf6b5403fc18ef5593f3f875721a20ca39391a097987d9f3d9a14df0dfe944"
REPORT="e61379e6b09e85e0667d114dcc28122a18432d0d393ef5304bb35517c7c28f03"
IR="71296f965fc0aed3d0f5ac4bbf748f6ec60e28f798bc85c42a7b89f15fc096fa"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R53:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r52_epistemic_sibling_join_independent.py","438d2ef465bdaf17b00346ba435a85c221c22d4b","r53_a52")
def prior():return load("runtime/kuuos_native_active_self_organization_epistemic_sibling_join_v0_13.py","8e534a0873594e9beb818157884e3390274a60e9","r53_r52")
def core():return load("runtime/kuuos_native_active_self_organization_dependence_learning_v0_14.py",None,"r53_core")
def bind(z,out):
    a=oracle();c=core();a48,_,_=a.oracle().oracles()
    pre=a48.archive(z,433586,141,ZIP,"e3cc9aef60d777a6f0496169d9557fc7fb29a1b3")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="a1531d02e385c028286ba1509a0f12a3c70d1ba3" and blob(ap.read_bytes())=="6a9b1aa6de5455b33261a9a247d48c833bf5a252" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49247239559-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R52_EPISTEMIC_SIBLING_INDEPENDENT_PASS" and fr["run_id"]=="49247239559" and fr["tested_head"]=="23cc02cc107bfcff200e99f7a91311bf6d26a554" and fr["artifact_id"]=="16731824042" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="7d49c558161ace186ce9d760ea1ee2704c3baab4" and fr["evidence_tree"]=="2d0c013aefaca1f1aa55541974534683337f8db0" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49247239559-run.json");need(api["id"]==49247239559 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r52-independent-result.json");b=f.read("r52-input.json");r=f.read("r52-normal.json")
        old=a.final_gate(pre,ib,aa,fr["steps"],scope);now=read(out/"r52-independent-result.json")
        need(blob(ib)=="be6d767a5b429b9862e267613133b7a4ce130ba1" and sha(ib)==fr["independent_result_sha256"]==IR and old["fresh"]==now["fresh"]==old["sandbox"] and sha(b)==INPUT and sha(r)==REPORT and r==f.read("r52-optimized.json") and b==(out/"r52-input.json").read_bytes() and r==(out/"r52-normal.json").read_bytes()==(out/"r52-optimized.json").read_bytes(),"parent_exact")
    need(now["run_id"]==int(os.environ["GITHUB_RUN_ID"])!=old["run_id"] and now["boot"]!=old["boot"] and now["runner"]!=old["runner"],"fresh_reaudit")
    p=json.loads(b);v=json.loads(r);st=v["checkpoint"]
    need(st["head"]==c.JOIN and old["fresh"]["checkpoint_digest"]==c.dig(st)=="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8" and old["fresh"]["future_plan_digest"]==c.dig(v["next_plan"])=="f24e5518d9734af0b30f4b47d7cc1a1e5fb8b2eb5a52305fdb4dd92a767c595d","parent_memory")
    put(out/"r53-input.json",dict(schema="r53-dependence-input-v1",memory_head=st["head"],checkpoint_digest=c.dig(st),parent_input_digest=c.dig(p),parent_report_digest=c.dig(v),parent_input_sha256=INPUT,parent_report_sha256=REPORT,parent_independent_result_sha256=IR,parent_final_receipt_blobs=["82c20d139557a432f3b3d2fc2c95af107e805625","a1531d02e385c028286ba1509a0f12a3c70d1ba3"],prior_archive_count=32))
def replay(out,dst):
    p=(out/"r52-input.json").read_bytes();v=(out/"r52-normal.json").read_bytes()
    need(sha(p)==INPUT and sha(v)==REPORT,"parent_pins")
    x=read(out/"r53-input.json");c=core();a=oracle();r52=prior()
    need(x["parent_final_receipt_blobs"]==["82c20d139557a432f3b3d2fc2c95af107e805625","a1531d02e385c028286ba1509a0f12a3c70d1ba3"] and x["parent_independent_result_sha256"]==IR,"receipt_binding")
    parent=json.loads(p);report=json.loads(v);r=c.evaluate(x,parent,report,r52,a)
    bad=json.loads(v);bad["comparison"]["observed_counts"]=[2,2]
    for xx,rr in ((dict(x,memory_head="0"*64),report),(x,bad)):
        try:c.evaluate(xx,parent,rr,r52,a)
        except ValueError:pass
        else:need(False,"invalid_parent_accepted")
    put(dst,r)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r53-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R53_CONDITIONAL_MODEL_AND_DEPENDENCE_LEARNING" and r.get("case_count")==36 and r.get("R52_conditional_model_posteriors_checked")==648 and r.get("future_information_evaluations")==72 and r.get("new_native_workers")==0 and r.get("dependence_identified") is False and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r53-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R53_PREUPLOAD_PASS" if ok else "R53_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R53_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r53-normal.json"]==pre["files"]["r53-optimized.json"]==sha(rb) and pre["files"]["r52-input.json"]==INPUT and pre["files"]["r52-normal.json"]==REPORT,"result_binding")
    r=json.loads(rb)
    need(r["status"]=="R53_CONDITIONAL_MODEL_AND_DEPENDENCE_LEARNING" and r["case_count"]==36 and r["hypothesis_count"]==8 and r["R52_conditional_model_posteriors_checked"]==648 and r["historical_posteriors_checked"]==324 and r["exact_projection_checks"]==72 and r["future_information_evaluations"]==72 and r["unique_runner_clusters"]==19 and r["new_observation_clusters"]==r["new_native_workers"]==0 and r["global_action"]=="NO_CHANGE" and r["dependence_identified"] is False and r["stochastic_independence_certified"] is False and r["cycle9_executed"] is False and all(r[k]==v for k,v in core().FLAGS.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r53-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R53_DEPENDENCE_SANDBOX_PASS" if ok else "R53_DEPENDENCE_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
