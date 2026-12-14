"""R49: reobserve R48 final and failed branches; qualified predictive comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No new Native trial. All historical certificates and the fixed main transition remain pinned.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
DIR="research/minimal_core/evidence/integration/"
LIVE=DIR+"central-core-native-r66-r17-r48-prospective-prediction-execution-independent-r2-49223224143-1"
def need(ok,label):
    if not ok:raise ValueError("R49:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def repair():return load("research/minimal_core/integration/r66_r17_r48_independent_main_context_repair.py","59c7dc32eefff90812791b0305a288a2915a880b","r49_repair48")
def q48():return load("research/minimal_core/integration/r66_r17_r48_prospective_prediction_execution.py","d298bcf3fe741e6341d310a0156c4d329efeb5f0","r49_q48")
def components():
    c=load("runtime/kuuos_native_active_self_organization_model_selection_v0_10.py",None,"r49_core")
    _,m,_,o=q48().components();return c,m,o
def bind(*args):
    *paths,out=args;need(len(paths)==23,"archive_count")
    q48().bind(*paths[:20],out);r=repair();q=r.oracle();data=q.parent_data([paths[i] for i in (9,10,12,13,14,15,17,18,19)],out)
    old=q.historical(data,paths[20],out);failure=r.reaudit(q,data,old,paths[21],out);ctx=r.context()
    need(ctx==read(out/"r48-main-context.json") and failure["historical_final_certificate"] is False and failure["training_rows_added"]==0,"retained_failure")
    put(out/"r49-r48-failure-reaudit.json",failure)
    z=paths[22];h="68aa012b99c54a0d47af41c5defcd828fef90e2277797778d4ba5edb4ea2d153"
    pre=q.archive(z,2230842,687,h,"84094039a5ae22a8943c2ac14a57481d8745df92")
    fp=REPO/(LIVE+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
    need(blob(fp.read_bytes())=="bb8b75c7fd57a515b53ae1bc15ef02dd4fb2f48b" and fr["status"]=="R48_PROSPECTIVE_INDEPENDENT_PASS" and fr["run_id"]=="49223224143" and fr["tested_head"]=="18945397daf07bd39a4347e66b33ac28b2498238" and fr["artifact_id"]=="16722401896" and fr["artifact_digest"]==h and fr["evidence_commit"]=="ae3261364ba546a3204baf7e8bcb6d37c3cd912e" and fr["evidence_tree"]=="f47f2d2476d590c8490417127859ce259e86acfa" and fr["independent_runner_certified"] is True and fr["main_context_transition_verified"] is True and fr["final_gate_tamper_checks_passed"] is True,"final_receipt")
    need(blob(ap.read_bytes())=="4c72b796f97f8ecd4b120c326b15c348f49cef46" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"final_audit")
    api=read(out/"49223224143-run.json");need(api["id"]==49223224143 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","run_api")
    with zipfile.ZipFile(z) as f:
        ib=f.read("independent-result.json");live=q.evaluate(data,f.read,f.namelist());scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=r.final_gate(pre,ib,a,fr["steps"],scope)
        need(blob(ib)=="9649ba2d37630c21681539f589bced8d814e4f33" and sha(ib)==fr["independent_result_sha256"] and ir["sandbox"]==old and ir["fresh"]==live and ir["failed_final_gate_sibling"]==failure["failed_sibling"],"raw_replay")
    c,m,o=components();packet,report,previous=data[5:];bs=[]
    for path,s,(run,ev,bh,rb,ad,ok) in zip(paths[20:23],(old,failure["failed_sibling"],live),c.PINS,strict=True):
        with zipfile.ZipFile(path) as f:e=json.loads(f.read("r48-event.json"))
        need(c.digest(e)==ev and s["next_head"]==bh,"fixed_branch")
        bs.append(dict(event=e,receipt=dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,admission=ad,final_ci_certified=ok),summary=s))
    need(previous==read(out/"r48-joined.json") and packet==read(out/"r47-input.json") and report==read(out/"r47-normal.json"),"inherited_fixed_input")
    inp=dict(schema="r49-qualified-input-v1",packet=packet,report=report,prior_checkpoint=previous,branches=bs,prior_independent_result_sha256=sha(ib),prior_independent_final_receipt_blob=blob(fp.read_bytes()),main_context=ctx,all_prior_archive_count=23)
    put(out/"r49-input.json",inp)
def replay(inp,dst):
    c,m,o=components();x=read(inp);s,r=c.compare(x,m);rs=s["records"]
    need(c.compare(dict(x,branches=list(reversed(x["branches"]))),m)==(s,r),"canonical_siblings")
    # Independent numerical route for every candidate: the view is prefiltered
    # explicitly, then the R47 oracle uses its unfiltered training path.
    for f in r["cycle8_forecasts"]:
        v=f["view"];filtered=c.admitted(rs,v)
        o.verify_prediction({k:z for k,z in f.items() if k!="view"},o.prediction(x["packet"],filtered,8,"ALL_RAW",f["model"],f["profile"],f["mode"]))
    # Prior predictions must remain identical even if new outcomes are present.
    for f in x["report"]["cycle7_forecast_candidates"]:
        o.verify_prediction({k:z for k,z in f.items() if k!="view"},o.prediction(x["packet"],rs,7,f["view"],f["model"],f["profile"],f["mode"]))
    bad=json.loads(c.raw(x));bad["branches"][1]["receipt"]["final_ci_certified"]=True
    tests={}
    for name,arg in (("false_final_promotion",bad),("duplicate_sibling",dict(x,branches=[x["branches"][0],x["branches"][0],x["branches"][2]])),("dropped_sibling",dict(x,branches=x["branches"][:2]))):
        try:c.compare(arg,m)
        except ValueError:tests[name]=True
        else:need(False,name)
    r.update(independent_arithmetic_forecasts_checked=64,prior_forecasts_unchanged=48,canonical_sibling_permutation=True,refusals=tests)
    put(dst,dict(checkpoint=s,comparison=r))
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","RESTORE")}
    a=read(out/"r49-normal.json") if (out/"r49-normal.json").is_file() else None
    b=read(out/"r49-optimized.json") if (out/"r49-optimized.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and a is not None and a==b and a["comparison"]["status"]=="R49_QUALIFIED_SHADOW_MODEL_COMPARISON" and a["checkpoint"]["unique_runner_clusters"]==17 and a["comparison"]["independent_arithmetic_forecasts_checked"]==64 and a["comparison"]["model_calibrated"] is False and a["comparison"]["execution_policy_changed"] is False and a["comparison"]["global_action"]=="NO_CHANGE" and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R49_PREUPLOAD_PASS" if ok else "R49_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None
    try:
        need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R49_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success"),"final_steps")
        need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
        a=read(f/"final-zip-audit.json");repair().oracle().oracles()[0].zip_binding(a,scope,pre,len(pre["files"])+1)
        b=(d/"r49-normal.json").read_bytes();c=(d/"r49-optimized.json").read_bytes()
        need(b==c and sha(b)==pre["files"]["r49-normal.json"]==pre["files"]["r49-optimized.json"],"replay")
        for name in ("r49-input.json","r49-r48-failure-reaudit.json","r48-main-context.json"):need(pre["files"][name]==sha((d/name).read_bytes()),"persisted:"+name)
        x=json.loads(b)["comparison"];need(x["model_calibrated"] is False and x["adoption"] is False and x["execution_policy_changed"] is False and x["new_native_worker_trials"]==0 and x["global_action"]=="NO_CHANGE","no_authority")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R49_QUALIFIED_MODEL_SANDBOX_PASS" if ok else "R49_QUALIFIED_MODEL_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(x).resolve() for x in a]
    if op=="bind":bind(*p)
    elif op=="replay":replay(*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
