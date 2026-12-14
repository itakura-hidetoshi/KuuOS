"""R47: exact historical archive audit and prequential prediction replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No new Native worker, no retroactive forecasts represented as live predictions.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
DIR="research/minimal_core/evidence/integration/"
OLD_DIR=DIR+"central-core-native-r66-r17-r46-certified-sequential-learning-49205418379-1"
LIVE_DIR=DIR+"central-core-native-r66-r17-r46-certified-sequential-learning-independent-r2-49207228285-1"
def need(ok,label):
    if not ok:raise ValueError("R47:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def q46():return load("research/minimal_core/integration/r66_r17_r46_certified_sequential_learning.py","315293cf7b119b1e2dba4b1b611c2f6ad3358561","r47_r46")
def audit46():return load("research/minimal_core/integration/r66_r17_r46_certified_sequential_learning_independent_r2.py","5c77c2168ee4ab270a157b5d9b788a9d70eadd8e","r47_r46_oracle")
def core():return load("runtime/kuuos_native_active_self_organization_predictive_memory_v0_8.py",None,"r47_core")
def bind(*args):
    *paths,out=args;need(len(paths)==18,"archive_count")
    q46().bind(*paths[:15],out);a46=audit46();q,fix,r44,o=a46.oracles()
    prior=a46.parents(q,fix,r44,o,paths[9],paths[10],paths[12],paths[13],paths[14],out)
    old=a46.historical(q,o,paths[15],prior,out)
    obstruction=a46.reaudit_failure(q,o,paths[15],paths[16],prior,out)
    need(obstruction["synthetic_receipt_created"] is False and obstruction["failed_trial_training_rows_added"]==0,"failure_scope")
    put(out/"r47-r46-independent-failure-reaudit.json",obstruction)
    z=paths[17];pre=q.archive(z,2041407,630,"c469f3ab54b6c47be61bd2f4671cd75e8b61dc8fe6c94b76afc7c5cdab61465c","028a702f4feb72ce711819adf9daba226107bde4","R46_INDEPENDENT_PREUPLOAD_PASS")
    fp=REPO/(LIVE_DIR+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");audit=read(ap)
    need(blob(fp.read_bytes())=="0fd55e52d22e043f58dd6ce81c16bf5d133625a7" and fr["status"]=="R46_CAUSAL_CYCLE6_INDEPENDENT_PASS" and fr["independent_runner_certified"] is True and fr["nested_restore_repair"] is True and fr["final_gate_tamper_checks_passed"] is True and fr["run_id"]=="49207228285" and fr["tested_head"]=="a8f033866539654639994449e46f884c410bfd61" and fr["artifact_id"]=="16715890084" and fr["evidence_commit"]=="b01357a43c97c27021d7ec5d112d3df230ad34b7" and fr["evidence_tree"]=="2be767451e2bab71f36f562a92a0ed58cd567075","R46_final_receipt")
    need(blob(ap.read_bytes())=="3c908f377bc1f2ee3d7c7c9f0e0e8fd5009ade0e" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"R46_final_audit")
    api=read(out/"49207228285-run.json");need(api["id"]==49207228285 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","R46_run")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();irb=f.read("independent-result.json");ir=json.loads(irb);live=a46.evaluate(q,o,f.read,names,prior)
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        need(blob(irb)=="6a0b62aae176974c91836b8646d1c658266beab7" and sha(irb)==fr["independent_result_sha256"] and a46.final_gate(pre,irb,audit,fr["steps"],scope)==ir and ir["sandbox"]==old and ir["fresh"]==live,"R46_raw_and_final")
        need(live["next_head"]=="1d1a7967658d0c08e47a8f5392ef13a8567b8187d85d00b89ad0306b22494fe0" and live["event_digest"]=="2a4f8aab9d2f340a158901c780c65f8a9175ac3b18fb3556a161de85d011c348" and live["pass_count"]==old["pass_count"]==1,"R46_fixed_result")
        e6b=json.loads(f.read("r46-event.json"))
    with zipfile.ZipFile(paths[15]) as f:e6a=json.loads(f.read("r46-event.json"))
    (packet,base,e44,_),e45,_=prior
    m=core();records=[]
    def append(row,admission,proof):
        records.append(dict(row=row,admission=admission,provenance_digest=m.digest(proof)))
    for r in packet["rows"]:append(r,"LEGACY_RAW",dict(row=r,packet_digest=m.digest(packet)))
    for b in base["branches"]:append(b["row"],"R42_FINAL_GATE_FAILED" if b["certificate"]["state"]=="OBSERVED_MAIN_GATE_FAILED" else "FINAL_PASS",b)
    for b in e44:append(b["event"]["row"],"FINAL_PASS",b)
    for b in e45:append(b["event"]["row"],"FINAL_PASS" if b["receipt"]["final_ci_certified"] else "R45_FINAL_GATE_FAILED_RAW_REAUDITED",b)
    for e,s,rb in ((e6a,old,"47d04dfc69d7359e17fd23e23a3858179fffe37b"),(e6b,live,"0fd55e52d22e043f58dd6ce81c16bf5d133625a7")):
        need(m.digest(e)==s["event_digest"] and e["final_ci_certified"] is False and e["row"]["cycle"]==6 and e["row"]["eligible_from"]==7,"R46_immutable_event")
        append(e["row"],"FINAL_PASS",dict(event=e,branch_head=s["next_head"],final_receipt_blob=rb,final_ci_certified=True))
    q.unique([v["row"] for v in records],[b["event"] for b in e44]+[b["event"] for b in e45]+[e6a,e6b],base)
    m.valid(records);need(len(records)==14 and [sum(m.admitted(v,w) for v in records) for w in m.VIEWS]==[14,13,12],"view_totals")
    p=dict(schema="r47-predictive-input-v1",root=ROOT,next_cycle=7,records=m.canonical(records),demand=packet["demand"],prior_join_head=old["initial_head"],certified_cycle6_branch_heads=[old["next_head"],live["next_head"]],cycle6_final_receipt_blobs=["47d04dfc69d7359e17fd23e23a3858179fffe37b","0fd55e52d22e043f58dd6ce81c16bf5d133625a7"],failed_r46_run_training_rows=0,all_prior_archive_count=18)
    put(out/"r47-input.json",p)
def replay(inp,dst):
    m=core();p=read(inp);r=m.report(p);records=p["records"]
    need(m.report(dict(p,records=list(reversed(records))))==r,"canonical_permutation")
    need(len(r["history"])==84 and len(r["scores"])==12 and len(r["cycle7_forecast_candidates"])==48,"coverage")
    refusals={}
    tr=m.training(records,4,"ALL_RAW","COMPACT_TRIAL","normal")
    target=next(z for z in records if z["row"]["cycle"]==4)
    for label,fn in (("same_cycle_training",lambda:m.predict(m.MODELS[0],tr+[target],4,"COMPACT_TRIAL","normal",p["demand"])),("wrong_context_training",lambda:m.predict(m.MODELS[0],tr+[next(z for z in records if z["row"]["profile"]=="R39_WIDE")],4,"COMPACT_TRIAL","normal",p["demand"])),("duplicate_observation",lambda:m.report(dict(p,records=records+[records[0]])))):
        try:fn()
        except ValueError:refusals[label]=True
        else:need(False,label)
    # Replace the outcomes of a held-out wave with a valid contrast.
    # Its frozen predictions must not change, although later predictions may change.
    changed=json.loads(m.raw(records))
    for z in changed:
        if z["row"]["cycle"]==5:
            for y in z["row"]["pairs"].values():y.update(baseline_cpu_usec=100000000,candidate_cpu_usec=99000000,pass_margin=False)
    altered=m.report(dict(p,records=changed))
    a=[z["forecast"] for z in r["history"] if z["cycle"]==5];b=[z["forecast"] for z in altered["history"] if z["cycle"]==5]
    need(a==b and len(a)==36,"sibling_wave_no_leak")
    need(any(a["forecast"]!=b["forecast"] for a,b in zip(r["history"],altered["history"],strict=True) if a["cycle"]==6),"future_sensitive")
    r.update(refusals=refusals,sibling_wave_prediction_invariance=True,later_wave_prediction_sensitive=True,canonical_permutation=True)
    put(dst,r)
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","RESTORE")}
    x=read(out/"r47-normal.json") if (out/"r47-normal.json").is_file() else None
    y=read(out/"r47-optimized.json") if (out/"r47-optimized.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and x is not None and x==y and x["status"]=="R47_RETROSPECTIVE_MODEL_COMPARISON" and x["model_calibrated"] is False and x["global_action"]=="NO_CHANGE" and x["new_native_worker_trials"]==0 and len(x["history"])==84 and len(x["cycle7_forecast_candidates"])==48 and os.environ["OBSERVED_MAIN"]==MAIN
    r=dict(status="R47_PREUPLOAD_PASS" if ok else "R47_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=0,native_whole_cycle_executed=False,performance_certified=False,model_calibrated=False,authority=False,adoption=False,production_activation=False,independent_runner_certified=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()})
    put(out/"receipt.json",r)
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json");ok=False;obstruction=None
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    try:
        need(all(v=="success" for v in steps.values()) and pre["status"]=="R47_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success"),"final_steps")
        need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
        a=read(f/"final-zip-audit.json");audit46().zip_binding(a,scope,pre,len(pre["files"])+1)
        b=(d/"r47-normal.json").read_bytes();c=(d/"r47-optimized.json").read_bytes()
        need(b==c and sha(b)==pre["files"]["r47-normal.json"]==pre["files"]["r47-optimized.json"],"exact_replay")
        x=json.loads(b);need(x["model_calibrated"] is False and x["adoption"] is False and x["execution_policy_changed"] is False and x["new_native_worker_trials"]==0,"no_authority")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R47_PREQUENTIAL_SANDBOX_PASS" if ok else "R47_PREQUENTIAL_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="bind":bind(*(Path(x).resolve() for x in a))
    elif op=="replay":replay(*(Path(x).resolve() for x in a))
    elif op=="preupload":preupload(Path(a[0]).resolve())
    elif op=="final":final(Path(a[0]).resolve())
    else:raise ValueError("command")
