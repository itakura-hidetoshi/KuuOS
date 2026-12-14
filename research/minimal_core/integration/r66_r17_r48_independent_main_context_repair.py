"""R48 independent R2: exact main-context transition, preserved failed sibling.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Do not rewrite the failed R1 receipt or promote its raw observation retroactively.
Historical main pins and fixed Native root remain unchanged.
"""
import hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
OLD_MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
ROOT_TREE="f2d111b66287503712e4722eb736583a3f1213d7"
ADDED="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean"
FAILED_RUN=49221836292
FAILED_HEAD="d58dc2e5a666a522ca3d4a2db46ad0cb0b47c750"
FAILED_RUNNER="GitHub Actions 1000449609"
FAILED_BOOT="cbbc7e09-c2e3-438e-9eb1-3970cebce9bd"
FAILED_ZIP="a4dcb8fe6cea160430902f219e070908560733346fac6a1ca30d7b4f5a96ee7a"
FAILED_COMMIT="16a57c0c14cf92266dabfcd634f52c33479644cb"
FAILED_TREE="b0129158f12c109df31303552126dca8ce7a3358"
FAILED_DIR="research/minimal_core/evidence/integration/central-core-native-r66-r17-r48-prospective-prediction-execution-independent-49221836292-1"
STEPS=("BIND","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE","INDEPENDENT")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R48-main-context:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def git(*args):
    return subprocess.check_output(["git","-C",str(REPO),*args],text=True).strip()
def oracle():
    p=HERE.with_name("r66_r17_r48_prospective_prediction_execution_independent.py")
    need(blob(p.read_bytes())=="3babd0adaed367bd564ffd37aee3ceb0b21749c2","oracle_pin")
    s=importlib.util.spec_from_file_location("r48_main_context_prior_oracle",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def context():
    need(git("rev-parse",OLD_MAIN+"^{tree}")=="45d894f3884a0d18a457765c053859018ec0a15f" and git("rev-parse",MAIN+"^{tree}")=="0f5fb44102f6ed4df85e562731b8658907be680a","main_trees")
    need(git("rev-parse",MAIN+"^1")==OLD_MAIN and git("rev-parse",MAIN+"^2")=="788aa8f9393e4985119d0577b5d58894e7bc82f6","merge_parents")
    need(git("diff","--no-renames","--name-status",OLD_MAIN,MAIN)=="A\t"+ADDED,"exact_delta")
    need(git("rev-parse",MAIN+":"+ADDED)=="41dbcf612229c1667b9a90cd031afc6400363eac" and git("diff","--numstat",OLD_MAIN,MAIN)=="194\t0\t"+ADDED,"addition_pin")
    need(git("rev-parse",ROOT+"^{tree}")==ROOT_TREE,"native_root_tree")
    return dict(status="R48_EXACT_MAIN_CONTEXT_TRANSITION",historical_main=OLD_MAIN,observed_main=MAIN,old_main_tree="45d894f3884a0d18a457765c053859018ec0a15f",new_main_tree="0f5fb44102f6ed4df85e562731b8658907be680a",added_path=ADDED,added_blob="41dbcf612229c1667b9a90cd031afc6400363eac",added_lines=194,existing_files_changed=0,existing_files_deleted=0,fixed_native_root=ROOT,fixed_native_root_tree=ROOT_TREE,scope="SOURCE_DELTA_DISJOINT_FROM_FIXED_NATIVE_EXECUTION",historical_main_pins_retained=True,current_main_certified=False,authority=False,adoption=False,performance_certified=False)
def aggregate(siblings):
    need(len(siblings)>=2,"sibling_count")
    scores=[]
    for group in zip(*(s["scores"] for s in siblings),strict=True):
        a=group[0];need(all((b["view"],b["model"],b["forecast_digest"])==(a["view"],a["model"],a["forecast_digest"]) for b in group),"forecast_identity")
        v=sum((Q(b["brier"]) for b in group),Q())/len(group)
        scores.append(dict(view=a["view"],model=a["model"],prospective_clusters=len(group),mean_brier=str(v),mean_brier_decimal=round(float(v),12)))
    need(len(scores)==12,"score_count")
    return scores
def same_forecast(a,b):
    need(all(a[k]==b[k] for k in ("initial_head","initial_checkpoint_digest","forecast_digest","target_forecast_digest","protocol_digest","inner_executor_plan_digest")),"same_frozen_forecast")
    need(all(a[k]!=b[k] for k in ("run_id","runner","boot","frozen_plan_digest","event_digest","next_head","observation_sha256","inner_observation_sha256")),"distinct_siblings")
def reaudit(q,data,old,z,out):
    pre=q.archive(z,2214832,681,FAILED_ZIP,"b74e265ffded089efcdf49d079f31280c5cc2ba9")
    d=REPO/(FAILED_DIR+"-final-audit");fp=d/"receipt.json";ap=d/"final-zip-audit.json";fr=read(fp);a=read(ap)
    need(blob(fp.read_bytes())=="7f2e8ff8938260381c00af38f95f5c513c3211e8" and fr["status"]=="R48_PROSPECTIVE_INDEPENDENT_FAILURE" and fr["run_id"]==str(FAILED_RUN) and fr["runner"]==FAILED_RUNNER and fr["tested_head"]==FAILED_HEAD and fr["observed_main"]==MAIN and fr["artifact_id"]=="16721960745" and fr["artifact_digest"]==FAILED_ZIP and fr["evidence_commit"]==FAILED_COMMIT and fr["evidence_tree"]==FAILED_TREE and fr["independent_runner_certified"] is False and fr["independent_result_sha256"] is None and fr["obstruction"]=="R48-independent:final_steps" and fr["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success"),"failed_final_receipt")
    need(pre["status"]=="R48_INDEPENDENT_PREUPLOAD_FAILURE" and pre["steps"]==dict.fromkeys(STEPS,"success") and pre["new_worker_trials"]==4 and pre["observed_main"]==MAIN and pre["tested_head"]==FAILED_HEAD and pre["run_id"]==str(FAILED_RUN) and pre["runner"]==FAILED_RUNNER,"failed_preupload")
    need(blob(ap.read_bytes())=="d28e8d65e5d3f1cebbc8f95b7f31945cab87b2e2" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"failed_audit")
    data[0].zip_binding(a,fr,pre,681)
    api=read(out/"49221836292-run.json");need(api["id"]==FAILED_RUN and api["head_sha"]==FAILED_HEAD and api["status"]=="completed" and api["conclusion"]=="failure","failed_run_api")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();b=f.read("independent-result.json");ir=json.loads(b)
        need(blob(b)=="d9361ae2a66a7a1af24715e067a4fddc89314c98" and sha(b)=="db9de6b7b79f303e6d6b15d65149c8fa3986cc031c20ebd13d3abe6fafe41725" and sha(b)==pre["files"]["independent-result.json"],"failed_independent_pin")
        live=q.evaluate(data,f.read,names)
        need(ir["sandbox"]==old and ir["fresh"]==live and ir["status"]=="R48_INDEPENDENT_PROSPECTIVE_PASS" and ir["prospective_observation_clusters"]==2 and ir["prospective_scores_checked"]==24 and ir["future_forecasts_checked"]==96 and ir["semantic_members_reaudited"]==848 and ir["aggregate_brier"]==aggregate([old,live]) and all(ir[k]==v for k,v in FLAGS.items()),"failed_raw_rederived")
        need(live["run_id"]==FAILED_RUN and live["runner"]==FAILED_RUNNER and live["boot"]==FAILED_BOOT and live["event_digest"]=="e43df1f7ad3599aeb44eea5748d7c1ce6752d0814df4a10d0754b9b5b8e0508e" and live["next_head"]=="247dff2883b5fed753e7a136c0791411a0ffe983482c1a28a45246d5ece7be59" and live["observed_count"]==1,"failed_raw_pin")
    same_forecast(old,live)
    # Reproduce the real historical final gate; do not change its status.
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    try:q.final_gate(pre,b,a,fr["steps"],scope)
    except ValueError as exc:need(str(exc)=="R48-independent:final_steps","original_refusal")
    else:need(False,"historical_failure_not_reproduced")
    need(pre["observed_main"]!=OLD_MAIN and pre["observed_main"]==MAIN,"main_gate_contrast")
    return dict(status="R48_R1_MAIN_DRIFT_REAUDITED",failed_run=FAILED_RUN,failed_archive_sha256=FAILED_ZIP,archive_members=681,receipt_hashes=680,failed_final_receipt_blob=blob(fp.read_bytes()),historical_final_certificate=False,historical_ci_conclusion="failure",historical_failure_unchanged=True,raw_independent_replay_pass=True,old_main_gate_refused=True,failed_observation_retained_not_certified=True,failed_sibling=live,aggregate_sandbox_and_failed_raw_brier=ir["aggregate_brier"],training_rows_added=0,main_context=context())
def run(op,*args):
    *paths,z,failed,out=args;need(len(paths)==9,"parent_archives")
    q=oracle();data=q.parent_data(paths,out);old=q.historical(data,z,out)
    repair=reaudit(q,data,old,failed,out);ctx=context()
    if op=="history":
        put(out/"r48-independent-historical.json",old);put(out/"r48-independent-r1-main-drift-reaudit.json",repair);return
    need(op=="compare" and read(out/"r48-independent-historical.json")==old and read(out/"r48-independent-r1-main-drift-reaudit.json")==repair and read(out/"r48-main-context.json")==ctx,"historical_replay")
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    live=q.evaluate(data,lambda n:(out/n).read_bytes(),names)
    need(live["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"live_runner")
    f=repair["failed_sibling"];same_forecast(old,live);same_forecast(f,live)
    result=dict(status="R48_INDEPENDENT_PROSPECTIVE_PASS",sandbox=old,fresh=live,failed_final_gate_sibling=f,failed_final_gate_sibling_certified=False,same_certified_forecast=True,independent_raw_oracle=True,independent_prediction_arithmetic=True,independent_checkpoint_rederived=True,distinct_cycle7_siblings=True,prospective_observation_clusters=2,all_raw_prospective_observation_clusters=3,prospective_scores_checked=24,failed_sibling_scores_reaudited=12,future_forecasts_checked=96,failed_sibling_future_forecasts_reaudited=48,semantic_members_reaudited=848,failed_sibling_semantic_members_reaudited=424,prior_archives_reaudited=22,aggregate_brier=aggregate([old,live]),aggregate_all_raw_brier=aggregate([old,f,live]),main_context=ctx,failed_independent_run_reaudited=True,cycle8_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",forecast_adoption="HOLD",**FLAGS)
    put(out/"independent-result.json",result)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS}
    r=read(out/"independent-result.json") if (out/"independent-result.json").is_file() else None
    a=read(out/"r48-result.json") if (out/"r48-result.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and r is not None and r["status"]=="R48_INDEPENDENT_PROSPECTIVE_PASS" and r["prospective_observation_clusters"]==2 and r["all_raw_prospective_observation_clusters"]==3 and r["prospective_scores_checked"]==24 and r["future_forecasts_checked"]==96 and r["main_context"]==context() and a is not None and a["actual_worker_trials"]==4 and a["prospective_observation_clusters"]==1 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R48_INDEPENDENT_PREUPLOAD_PASS" if ok else "R48_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=OLD_MAIN,new_worker_trials=a["actual_worker_trials"] if a is not None else None,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,ib,a,steps,scope):
    need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R48_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and pre["new_worker_trials"]==4 and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["historical_main"]==OLD_MAIN and pre["files"]["independent-result.json"]==sha(ib),"receipt_binding")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    ir=json.loads(ib);old,live,f=(ir[k] for k in ("sandbox","fresh","failed_final_gate_sibling"))
    need(ir["status"]=="R48_INDEPENDENT_PROSPECTIVE_PASS" and old["run_id"]==49220014765 and old["observed_count"]==0 and f["run_id"]==FAILED_RUN and f["runner"]==FAILED_RUNNER and f["boot"]==FAILED_BOOT and f["observed_count"]==1 and live["run_id"]==int(scope["run_id"]) and live["runner"]==scope["runner"] and ir["prospective_observation_clusters"]==2 and ir["all_raw_prospective_observation_clusters"]==3 and ir["prospective_scores_checked"]==24 and ir["future_forecasts_checked"]==96 and ir["semantic_members_reaudited"]==848 and ir["failed_sibling_scores_reaudited"]==12 and ir["failed_sibling_future_forecasts_reaudited"]==48 and ir["failed_sibling_semantic_members_reaudited"]==424,"independent_scope")
    same_forecast(old,live);same_forecast(f,live);same_forecast(old,f)
    need(ir["aggregate_brier"]==aggregate([old,live]) and ir["aggregate_all_raw_brier"]==aggregate([old,f,live]) and ir["main_context"]==context() and ir["failed_final_gate_sibling_certified"] is False,"aggregate_and_context")
    need(all(ir[k] is True for k in ("same_certified_forecast","independent_raw_oracle","independent_prediction_arithmetic","independent_checkpoint_rederived","distinct_cycle7_siblings","failed_independent_run_reaudited")) and all(ir[k]==v for k,v in FLAGS.items()) and ir["cycle8_executed"] is False and ir["execution_policy_changed"] is False and ir["global_action"]=="NO_CHANGE","no_authority")
    return ir
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        ib=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");ir=final_gate(pre,ib,a,steps,scope)
        for name in ("r48-frozen-plan.json","r48-preexecution-receipt.json","r48-event.json","r48-next-forecasts.json","r48-result.json","r48-restore.json","r45-restore.json","r46-restore.json","r48-independent-historical.json","r48-independent-r1-main-drift-reaudit.json","r48-main-context.json"):need(pre["files"][name]==sha((d/name).read_bytes()),"persisted:"+name)
        rr=read(d/"r48-independent-r1-main-drift-reaudit.json")
        need(rr["status"]=="R48_R1_MAIN_DRIFT_REAUDITED" and rr["historical_final_certificate"] is False and rr["training_rows_added"]==0 and rr["failed_sibling"]==ir["failed_final_gate_sibling"] and read(d/"r48-main-context.json")==context(),"retained_failure")
        for b,aa,ss in ((ib+b" ",a,scope),(ib,dict(a,git_subtree="0"*40),scope),(ib,dict(a,zip_sha256="0"*64),scope),(ib,a,dict(scope,observed_main=OLD_MAIN))):
            try:final_gate(pre,b,aa,steps,ss)
            except ValueError:pass
            else:need(False,"tamper_accepted")
        h=sha(ib);ok=True
    except (ValueError,KeyError,OSError,TypeError,subprocess.CalledProcessError) as exc:obstruction=str(exc)
    put(f/"receipt.json",dict(status="R48_PROSPECTIVE_INDEPENDENT_PASS" if ok else "R48_PROSPECTIVE_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=OLD_MAIN,main_context_transition_verified=ok,failed_independent_run=FAILED_RUN,independent_result_sha256=h,independent_runner_certified=ok,new_worker_trials=pre["new_worker_trials"],model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(x).resolve() for x in a]
    if op=="context":put(p[0],context())
    elif op in ("history","compare"):run(op,*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
