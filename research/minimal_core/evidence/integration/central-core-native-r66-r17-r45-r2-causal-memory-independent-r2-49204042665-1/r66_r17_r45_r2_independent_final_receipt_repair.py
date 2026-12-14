"""R45 independent attempt 2: reobserve failed final receipt, exact final gate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Historical success of raw checks does not rewrite the failed CI receipt.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
FAILED_RUN=49202625889
FAILED_HEAD="5b8f9e745b93522e548d713493158ea06de0fcf4"
FAILED_RUNNER="GitHub Actions 1000449587"
FAILED_BOOT="889b1a8c-4446-4218-98bf-0c39c8ebb70b"
FAILED_ZIP="df24167541e67bd58352ce187f7606bdeff0747f9745a2f5b9c510ee51bdbdb6"
FAILED_COMMIT="dbdc0c813b34abb4d4d2cb752e845844ad4b20f9"
FAILED_TREE="87ff18fb8c81047f831270856b8555d266ce57d1"
FAILED_DIR="research/minimal_core/evidence/integration/central-core-native-r66-r17-r45-r2-causal-memory-independent-49202625889-1"
PRE_STEPS=("BIND","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE","INDEPENDENT")
def need(ok,label):
    if not ok:raise ValueError("R45-final-repair:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load_oracle():
    p=HERE.with_name("r66_r17_r45_r2_causal_memory_independent.py")
    need(blob(p.read_bytes())=="f32f0a3a446080ee9c00c0eaf1a9d047a4ec115c","oracle_pin")
    spec=importlib.util.spec_from_file_location("r45_final_repair_oracle",p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
    return m
def independent_gate(pre,irb,a,steps,scope):
    # All inputs are from the persisted evidence directory or the final ZIP audit.
    # This is a predicate, not a retroactive certificate.
    need(all(v=="success" for v in steps.values()) and set(steps)=={"FINALZIP","PERSIST","UPLOAD"},"final_steps")
    need(pre["status"]=="R45_R2_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(PRE_STEPS+(("REPAIR_HISTORY",) if scope["run_id"]!=str(FAILED_RUN) else ()),"success") and pre["new_worker_trials"]==4 and pre["independent_runner_certified"] is False,"preupload")
    for k in ("run_id","attempt","tested_head","runner","observed_main"):need(pre[k]==scope[k],"pre_scope:"+k)
    need(scope["observed_main"]==MAIN and pre["files"]["independent-result.json"]==sha(irb),"independent_result_hash")
    ir=json.loads(irb);fresh=ir["fresh"];old=ir["sandbox"]
    need(ir["status"]=="R45_R2_INDEPENDENT_CAUSAL_CYCLE5_PASS" and ir["context_models_checked"]==96 and ir["semantic_members_reaudited"]==848 and ir["prior_R44_context_models_reaudited"]==96 and ir["prior_R44_semantic_members_reaudited"]==848,"independent_counts")
    need(ir["independent_raw_oracle"] is True and ir["independent_join_reconstructed"] is True and ir["independent_checkpoint_rederived"] is True and ir["same_certified_start"] is True and ir["successor_siblings_not_sequentially_merged"] is True,"independent_flags")
    need(str(fresh["run_id"])==scope["run_id"] and fresh["runner"]==scope["runner"] and fresh["boot"]!=old["boot"] and fresh["runner"]!=old["runner"] and fresh["run_id"]!=old["run_id"] and fresh["raw_workers"]==4 and old["pass_count"]==0 and ir["sandbox_failed_margin_retained"] is True,"raw_scope")
    need(ir["cycle6_executed"] is False and ir["global_action"]=="NO_CHANGE" and ir["all_local_margins_passed"] is False,"research_only")
    for x in (pre,ir,a):
        for k in ("authority","adoption","performance_certified","production_activation","native_whole_cycle_executed"):need(x[k] is False,"authority:"+k)
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and a["crc_pass"] is True and a["all_git_zip_bytes_equal"] is True and a["reconstructed_subtree_equal"] is True,"zip_exact")
    need(a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    return ir
def scope_of(fr):
    return {k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
def reaudit(z1,z2,z3,failed,out):
    q=load_oracle();r44,o=q.load_oracle();prior=q.parents(r44,o,z1,z2);old=q.historical(o,z3,prior,out)
    pre=q.archive(failed,1925878,589,FAILED_ZIP,"834c064b6d44f5c691a524604c8540fea88c58a3","R45_R2_INDEPENDENT_PREUPLOAD_PASS")
    frp=REPO/(FAILED_DIR+"-final-audit/receipt.json");fr=read(frp);ap=REPO/(FAILED_DIR+"-final-audit/final-zip-audit.json");a=read(ap)
    need(blob(frp.read_bytes())=="31d200d3188da3ebfc25d99324327298bc2e3a92" and fr["status"]=="R45_R2_CAUSAL_CYCLE5_INDEPENDENT_FAILURE" and fr["independent_runner_certified"] is False and fr["artifact_id"]=="16713766193" and fr["artifact_digest"]==FAILED_ZIP and fr["evidence_commit"]==FAILED_COMMIT and fr["evidence_tree"]==FAILED_TREE and fr["tested_head"]==FAILED_HEAD and fr["run_id"]==str(FAILED_RUN) and fr["runner"]==FAILED_RUNNER,"old_final_receipt")
    need(blob(ap.read_bytes())=="e7535db27b41d851e1cd6d465b8429e22f356738" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"old_final_zip_audit")
    api=read(out/"49202625889-run.json");need(api["id"]==FAILED_RUN and api["head_sha"]==FAILED_HEAD and api["status"]=="completed" and api["conclusion"]=="failure","old_run_api")
    with zipfile.ZipFile(failed) as z:
        irb=z.read("independent-result.json");ir=json.loads(irb)
        need(blob(irb)=="ae0605943693f90ce3c4c543cde1ea8d3ebb56bb","independent_result_pin")
        live=q.evaluate(o,z.read,z.namelist(),prior)
        need(ir["sandbox"]==old and ir["fresh"]==live and live["run_id"]==FAILED_RUN and live["runner"]==FAILED_RUNNER and live["boot"]==FAILED_BOOT and live["pass_count"]==2 and live["next_head"]=="92e7b8debededb2aea636b737f88331e3c46eb93a7269ff32c04d345b502d35a","independent_raw_replay")
        wf=z.read("central-core-native-r66-r17-r45-r2-causal-memory-independent.yml")
        need(blob(wf)=="52fd6accd5000c08215f353ef98515a71ddf5dd8" and b'ir=json.loads((d/"independent-result.json").read_bytes()) if (d/"independent-result.json").is_file() else None' in wf,"old_fault_source")
    # The historical final-audit directory did not contain independent-result.json.
    # Evaluate the repaired predicate using the same actual evidence, without issuing a certificate.
    need(not (frp.parent/"independent-result.json").exists(),"old_wrong_directory")
    need(independent_gate(pre,irb,a,fr["steps"],scope_of(fr))==ir,"correct_directory_regression")
    refusals={}
    for label,b,b_a in (("altered_result",irb+b" ",a),("wrong_tree",irb,dict(a,git_subtree="0"*40)),("wrong_zip",irb,dict(a,zip_sha256="0"*64))):
        try:independent_gate(pre,b,b_a,fr["steps"],scope_of(fr))
        except ValueError:refusals[label]=True
        else:need(False,label)
    put(out/"r45-independent-final-repair-history.json",dict(status="R45_FAILED_FINAL_RECEIPT_REAUDITED",historical_ci_conclusion="failure",historical_final_receipt_unchanged=True,historical_final_certificate=False,raw_independent_replay_pass=True,failed_run=FAILED_RUN,failed_runner=FAILED_RUNNER,failed_boot=FAILED_BOOT,failed_event_digest=live["event_digest"],failed_observation_sha256=live["observation_sha256"],failed_inner_observation_sha256=live["inner_observation_sha256"],failed_next_head=live["next_head"],old_predicate_false=True,corrected_predicate_true_on_same_evidence=True,archive_members=589,receipt_hashes=588,semantic_members_reaudited=848,context_models_checked=96,refusals=refusals,training_rows_added=0,performance_certified=False,authority=False,adoption=False,production_activation=False))
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    pre=read(d/"receipt.json");ok=False;obstruction=None;irhash=None
    try:
        irb=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json")
        ir=independent_gate(pre,irb,a,steps,scope)
        h=read(d/"r45-independent-final-repair-history.json")
        need(pre["files"]["r45-independent-final-repair-history.json"]==sha((d/"r45-independent-final-repair-history.json").read_bytes()) and h["status"]=="R45_FAILED_FINAL_RECEIPT_REAUDITED" and h["historical_final_certificate"] is False and h["training_rows_added"]==0,"retained_failure")
        live=ir["fresh"]
        need(live["run_id"]!=FAILED_RUN and live["runner"]!=FAILED_RUNNER and live["boot"]!=FAILED_BOOT and live["event_digest"]!=h["failed_event_digest"] and live["observation_sha256"]!=h["failed_observation_sha256"] and live["inner_observation_sha256"]!=h["failed_inner_observation_sha256"] and live["next_head"]!=h["failed_next_head"],"third_distinct_sibling")
        irhash=sha(irb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as exc:obstruction=str(exc)
    r=dict(status="R45_R2_CAUSAL_CYCLE5_INDEPENDENT_PASS" if ok else "R45_R2_CAUSAL_CYCLE5_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],zip_audit_legacy_label="R37_UPLOADED_ZIP_PASS",new_worker_trials=pre["new_worker_trials"],independent_runner_certified=ok,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,independent_result_sha256=irhash,final_receipt_repair=True,failed_independent_run=FAILED_RUN,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()})
    put(f/"receipt.json",r)
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="reaudit":reaudit(*(Path(x).resolve() for x in a))
    elif op=="final":final(Path(a[0]).resolve())
    else:raise ValueError("command")
