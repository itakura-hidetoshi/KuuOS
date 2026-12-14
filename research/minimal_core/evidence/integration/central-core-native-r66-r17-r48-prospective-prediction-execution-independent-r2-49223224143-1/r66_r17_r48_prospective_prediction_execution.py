"""R48: bind independent R47 forecasts before actual cycle-7 diagnostic execution.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The protocol is a fixed research comparison, not a model-selected production action.
"""
import hashlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
DIR="research/minimal_core/evidence/integration/"
LIVE=DIR+"central-core-native-r66-r17-r47-prequential-predictive-memory-independent-49209175818-1"
def need(ok,label):
    if not ok:raise ValueError("R48:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def q47():return load("research/minimal_core/integration/r66_r17_r47_prequential_predictive_memory.py","1211e061f95a37575a7801748cd1fc642da4c34a","r48_r47")
def audit47():return load("research/minimal_core/integration/r66_r17_r47_prequential_predictive_memory_independent.py","e6ea51ff97bc4130f97b6038021a2a97d64d9fcb","r48_audit47")
def components():
    a=load("runtime/kuuos_native_active_self_organization_prospective_memory_v0_9.py",None,"r48_core")
    q=q47();return a,q.core(),q.q46(),audit47()
def bind(*args):
    *paths,out=args;need(len(paths)==20,"archives")
    q=q47();q.bind(*paths[:18],out);a,m,q46,o=components()
    b,c=o.archive_check(paths[18],out);p=json.loads(b);report=json.loads(c)
    o.independently_bind_packet(p,paths[15],paths[17]);old=o.check_report(p,report)
    need((out/"r47-input.json").read_bytes()==b,"parent_packet")
    q.replay(out/"r47-input.json",out/"r47-normal.json")
    need((out/"r47-normal.json").read_bytes()==c,"parent_report")
    z=paths[19];h="dc00fa2a69a699eb1fe68fa3521ea4ee256a17d09ddd45ac691a7f2b3fbd77bf"
    need(z.stat().st_size==158643 and sha(z.read_bytes())==h,"independent_archive")
    fp=REPO/(LIVE+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");aa=read(ap)
    need(blob(fp.read_bytes())=="bd99f6d7c112d65f314a161d8b43181920bca574" and fr["status"]=="R47_PREQUENTIAL_INDEPENDENT_PASS" and fr["run_id"]=="49209175818" and fr["tested_head"]=="62a2882d4684c789479fcc40eb3911192a00b68d" and fr["artifact_id"]=="16715848458" and fr["artifact_digest"]==h and fr["evidence_commit"]=="698c15d50587aef5d05e7033ce8e89a8ba6be70c" and fr["evidence_tree"]=="db2291251c2a561e1ff4eb2ab4a76c16544eec17" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"R47_final")
    need(blob(ap.read_bytes())=="114d310fcc3a9379297cea2422787869c8b71b46" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"R47_audit")
    api=read(out/"49209175818-run.json");need(api["id"]==49209175818 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","R47_run")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();rb=f.read("receipt.json");pre=json.loads(rb);irb=f.read("independent-result.json")
        need(len(names)==len(set(names))==79 and f.testzip() is None and blob(rb)=="cffa0f963d5a25c339774ade74bbeb95770680ae" and set(pre["files"])==set(names)-{"receipt.json"} and all(sha(f.read(n))==s for n,s in pre["files"].items()),"independent_members")
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=o.final_gate(pre,irb,aa,fr["steps"],scope)
        need(blob(irb)=="ca0237174ca656fff1076d885d31295c5d7cc5f6" and sha(irb)==fr["independent_result_sha256"] and ir["sandbox"]==ir["fresh"]==old and f.read("r47-input.json")==b and f.read("r47-normal.json")==f.read("r47-optimized.json")==c,"independent_forecast_binding")
    x=read(out/"r46-input.json");w,_,previous,inner=q46.frozen(out)
    branches=[]
    for path,(run,ev,bh,rb) in zip((paths[15],paths[17]),a.PINS,strict=True):
        with zipfile.ZipFile(path) as f:e=json.loads(f.read("r46-event.json"));n=json.loads(f.read("r46-checkpoint-next.json"))
        w0,u,k,r43,ctx,r42,model=q46.components()
        expected=w0.restore(x["packet"],x["base"],x["entries44"],x["entries45"],[e],u,k,r43,ctx,r42,model,previous)
        need(n==expected and n["head"]==bh and a.digest(e)==ev,"branch_restore")
        branches.append(dict(event=e,receipt=dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,final_ci_certified=True)))
    state=a.join(p,branches,previous);plan=a.freeze(p,report,state,inner,x["current_identity"],x["run_id"],m)
    need(x["current_identity"]["boot"] not in (o.OLD_BOOT,ir["boot"]) and x["current_identity"]["runner"] not in (o.OLD_RUNNER,ir["runner"]),"fresh_forecast_execution")
    put(out/"r48-input.json",dict(packet=p,report=report,branches=branches,identity=x["current_identity"],run_id=x["run_id"],r47_independent_receipt_blob="bd99f6d7c112d65f314a161d8b43181920bca574",all_prior_archive_count=20))
    put(out/"r48-joined.json",state);put(out/"r48-frozen-plan.json",plan)
def frozen(out):
    a,m,q46,o=components();x=read(out/"r48-input.json")
    _,_,previous,inner=q46.frozen(out)
    s=a.join(x["packet"],x["branches"],previous)
    p=a.freeze(x["packet"],x["report"],s,inner,x["identity"],x["run_id"],m)
    need(p==read(out/"r48-frozen-plan.json") and s==read(out/"r48-joined.json"),"frozen_exact")
    return a,m,q46,o,x,s,p
def prepare(root,out):
    a,m,q46,o,x,s,p=frozen(out);q46.prepare(root,out)
    need(p["inner_executor_plan_digest"]==a.digest(read(out/"r46-plan.json")),"executor_binding")
    put(out/"r48-checkpoint-start.json",s);put(out/"r48-preexecution-receipt.json",dict(status="R48_FORECASTS_FROZEN_BEFORE_WORKERS",run_id=x["run_id"],identity=x["identity"],plan_digest=a.digest(p),plan_file_sha256=sha((out/"r48-frozen-plan.json").read_bytes()),certified_report_sha256=a.REPORT_SHA,prior_prospective_outcomes=0,**a.FLAGS))
def worker(root,out,mode,arm):
    a,m,q46,o,x,s,p=frozen(out.parent);pre=read(out.parent/"r48-preexecution-receipt.json")
    need(s==read(out.parent/"r48-checkpoint-start.json") and pre["plan_digest"]==a.digest(p) and pre["plan_file_sha256"]==sha((out.parent/"r48-frozen-plan.json").read_bytes()) and pre["identity"]==x["identity"] and pre["run_id"]==x["run_id"] and pre["prior_prospective_outcomes"]==0 and mode==p["protocol"]["mode"],"preexecution")
    q46.worker(root,out,mode,arm)
    rb=(out/"r46-context-worker.json").read_bytes();r=json.loads(rb)
    need(r["status"]=="PASS" and r["mode"]==mode and r["arm"]==arm and r["profile"]==p["protocol"]["profile"],"inner_worker")
    put(out/"r48-context-worker.json",dict(status="PASS",mode=mode,arm=arm,profile=r["profile"],memory_head=s["head"],plan_digest=a.digest(p),preexecution_receipt_sha256=sha((out.parent/"r48-preexecution-receipt.json").read_bytes()),inner_receipt_sha256=sha(rb),actual_allocation=r["actual_allocation"],**a.FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    q=q47().q46().q45().q44().q42().r40().r37r2();m=q.monitor(root)
    need(os.geteuid()==0 and mode=="normal" and arm in ("baseline","candidate"),"meter_scope")
    argv=[py,"-I","-B",str(HERE),"worker",str(root),str(out),mode,arm]
    old=q.install_fast(m)
    try:
        start=time.process_time_ns();v=m.observation(uid,gid,argv,str(root),home,q.LIMITS);monitor=(time.process_time_ns()-start+999)//1000
    finally:q.restore_fast(m,old)
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY" and 0<monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000 and v["elapsed_ns"]<=240000000000,"resource")
def derive(out,write):
    a,m,q46,o,x,s,p=frozen(out);q46.derive(out,False);v,_=q46.audit_inner(out)
    need(v["boot"]==x["identity"]["boot"] and v["runner"]==x["identity"]["runner"] and a.key(v["initial"])==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",a.CFG),"raw_scope")
    pre=read(out/"r48-preexecution-receipt.json");ph=sha((out/"r48-preexecution-receipt.json").read_bytes());receipts={}
    need(pre==dict(status="R48_FORECASTS_FROZEN_BEFORE_WORKERS",run_id=x["run_id"],identity=x["identity"],plan_digest=a.digest(p),plan_file_sha256=sha((out/"r48-frozen-plan.json").read_bytes()),certified_report_sha256=a.REPORT_SHA,prior_prospective_outcomes=0,**a.FLAGS),"preexecution_receipt")
    need(s==read(out/"r48-checkpoint-start.json"),"checkpoint")
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d=out/("pair"+str(i)+"-"+arm)/"normal";f=d/"r48-context-worker.json";b=f.read_bytes()
            cfg=a.CFG if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(json.loads(b)==dict(status="PASS",mode="normal",arm=arm,profile="COMPACT_TRIAL",memory_head=s["head"],plan_digest=a.digest(p),preexecution_receipt_sha256=ph,inner_receipt_sha256=sha((d/"r46-context-worker.json").read_bytes()),actual_allocation=cfg,**a.FLAGS),"worker_receipt")
            receipts[f.relative_to(out).as_posix()]=sha(b)
    ie=read(out/"r46-event.json");h=sha((out/"r44-inner-audit.json").read_bytes())
    need(ie["inner_observation_sha256"]==v["observation_sha256"] and ie["row"]["pairs"]==v["pairs"] and v["raw_workers"]==4 and v["semantic_members"]==424,"inner_once")
    old=read(out/"r46-input.json")
    previous_events=[b["event"] for b in old["entries44"]+old["entries45"]]+[b["event"] for b in x["branches"]]
    need(v["observation_sha256"] not in {e["inner_observation_sha256"] for e in previous_events},"inner_not_historical")
    obs=dict(status="R48_RAW_PROSPECTIVE_OBSERVATION",memory_head=s["head"],frozen_plan_digest=a.digest(p),preexecution_receipt_sha256=ph,inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=h,inner_R46_event_digest=a.digest(ie),worker_receipts=receipts,pairs=v["pairs"],semantic_members=424,boot=v["boot"],runner=v["runner"],run_id=x["run_id"],**a.FLAGS)
    f=out/"r48-observation.json"
    if write:put(f,obs)
    else:need(read(f)==obs,"observation_rederive")
    r=dict(source="R48_PROSPECTIVE_SCOPED_TRIAL",boot=v["boot"],runner=v["runner"],run_id=x["run_id"],profile="COMPACT_TRIAL",mode="normal",allocation=a.CFG,cycle=7,eligible_from=8,plan_digest=a.digest(p),evidence_sha256=sha(f.read_bytes()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=v["pairs"])
    e=dict(row=r,parent_head=s["head"],frozen_plan_digest=a.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=h,admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    packet=x["packet"];report=x["report"];n,future,result=a.score_and_update(packet,report,s,p,e,m)
    pending=dict(row=r,admission=e["admission"],provenance_digest=a.digest(e));losses=[]
    # Independent R47 prediction arithmetic, not the v0.9 candidate calculation.
    for score,forecast in zip(result["prospective_scores"],p["target_forecasts"],strict=True):
        view,model=forecast["view"],forecast["model"]
        probs=o.verify_prediction({k:z for k,z in forecast.items() if k!="view"},o.prediction(packet,packet["records"],7,view,model,"COMPACT_TRIAL","normal"))
        k=v["pass_count"];loss=sum((prob-int(j==k))**2 for j,prob in enumerate(probs))
        need(score["brier"]==str(loss) and score["probability_of_observed_count"]==str(probs[k]),"independent_loss")
        losses.append(score["brier"])
    for forecast in future["forecast_candidates"]:
        view=forecast["view"];rows=packet["records"]+([pending] if view=="ALL_RAW" else [])
        o.verify_prediction({k:z for k,z in forecast.items() if k!="view"},o.prediction(packet,rows,8,view,forecast["model"],forecast["profile"],forecast["mode"]))
    bad=a.raw(e);tests={}
    for label,edit in (("wrong_parent",lambda y:y.update(parent_head="0"*64)),("same_cycle",lambda y:y["row"].update(eligible_from=7)),("false_final",lambda y:y.update(final_ci_certified=True)),("wrong_frozen_plan",lambda y:y.update(frozen_plan_digest="0"*64)),("duplicate_evidence",lambda y:y["row"].update(evidence_sha256=packet["records"][0]["row"]["evidence_sha256"]))):
        y=json.loads(bad);edit(y)
        try:a.score_and_update(packet,report,s,p,y,m)
        except ValueError:tests[label]=True
        else:need(False,label)
    result.update(independent_arithmetic_scores_checked=len(losses),independent_future_forecasts_checked=48,refusals=tests)
    for name,value in (("r48-event.json",e),("r48-checkpoint-next.json",n),("r48-next-forecasts.json",future),("r48-result.json",result)):
        if write:put(out/name,value)
        else:need(read(out/name)==value,"replay:"+name)
    return result,n,future
def finish(root,out):
    x=read(out/"r48-input.json");need(x["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and x["identity"]==dict(runner=os.environ["RUNNER_NAME"],boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()),"live_identity")
    q47().q46().finish(root,out);derive(out,True)
def restore(out):
    a,*_=components();r,n,f=derive(out,False)
    for name in ("r45-restore.json","r46-restore.json"):need((out/name).is_file(),"inner_restore:"+name)
    put(out/"r48-restore.json",dict(status="R48_SEPARATE_PROCESS_RESTORE_PASS",initial_head=r["initial_memory_head"],next_head=n["head"],cycle=n["cycle"],checkpoint_digest=a.digest(n),future_forecast_digest=a.digest(f),inner_restore_sha256={name:sha((out/name).read_bytes()) for name in ("r45-restore.json","r46-restore.json")},raw_observation_reaudited=True,prospective_observation_clusters=1,cycle8_executed=False,global_action="NO_CHANGE",**a.FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","MEASURE","FEEDBACK","RESTORE")}
    a=read(out/"r48-result.json") if (out/"r48-result.json").is_file() else None
    r=read(out/"r48-restore.json") if (out/"r48-restore.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and a is not None and a["status"]=="R48_PROSPECTIVE_CYCLE7_SCORED" and a["actual_worker_trials"]==4 and a["prospective_observation_clusters"]==1 and len(a["prospective_scores"])==12 and a["independent_future_forecasts_checked"]==48 and a["cycle8_executed"] is False and a["model_calibrated"] is False and a["global_action"]=="NO_CHANGE" and r is not None and r["status"]=="R48_SEPARATE_PROCESS_RESTORE_PASS" and r["next_head"]==a["new_memory_head"] and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R48_PREUPLOAD_PASS" if ok else "R48_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=a["actual_worker_trials"] if a is not None else None,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json");ok=False;obstruction=None
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    try:
        need(all(v=="success" for v in steps.values()) and pre["status"]=="R48_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",MEASURE="success",FEEDBACK="success",RESTORE="success"),"final_steps")
        need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"scope")
        q47().audit46().zip_binding(read(f/"final-zip-audit.json"),scope,pre,len(pre["files"])+1)
        for name in ("r48-frozen-plan.json","r48-preexecution-receipt.json","r48-event.json","r48-result.json","r48-restore.json","r48-next-forecasts.json","r45-restore.json","r46-restore.json"):need(pre["files"][name]==sha((d/name).read_bytes()),"persisted:"+name)
        a=read(d/"r48-result.json");need(a["model_calibrated"] is False and a["adoption"] is False and a["execution_policy_changed"] is False and a["prospective_observation_clusters"]==1,"no_authority")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as exc:obstruction=str(exc)
    put(f/"receipt.json",dict(status="R48_PROSPECTIVE_SANDBOX_PASS" if ok else "R48_PROSPECTIVE_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],new_worker_trials=pre["new_worker_trials"],independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="bind":bind(*(Path(x).resolve() for x in a))
    elif op=="prepare":prepare(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in a))
    elif op=="restore":restore(Path(a[0]).resolve())
    elif op=="preupload":preupload(Path(a[0]).resolve())
    elif op=="final":final(Path(a[0]).resolve())
    else:raise ValueError("command")
