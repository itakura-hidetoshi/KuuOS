"""Independent audit of R48 prospective cycle-7 observation and model update.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of R48 runtime or executor. Reuse pinned R46 raw and R47 arithmetic oracles.
A new trial is a sibling observation of cycle 7, never a second sequential cycle.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
DIR="research/minimal_core/evidence/integration/"
OLD_DIR=DIR+"central-core-native-r66-r17-r48-prospective-prediction-execution-49220014765-1"
OLD_RUN=49220014765;OLD_HEAD="e85224babfcf24a56e35d8c8fc11b7b835abbe53";OLD_RUNNER="GitHub Actions 1000449606";OLD_BOOT="9f6e8fab-5e59-49fb-9e0c-8c22ca81e4ef"
OLD_ZIP="2f0875d31469019699043300d95ea10b280865117296d1b14723da7d14b38370"
JOIN="1c747ade6746ace12bf62c46a2cd00b4b39885305b01ac99caf6d8949ca7317a"
PARENT="3f815f5092314646c1315a43acffa9755cc275e4b162af3b2bd37ddcfa05aaff"
CERTS=["e1e3710940ce959ac5ba5db401b16cba039b198c","bd99f6d7c112d65f314a161d8b43181920bca574"]
PINS=((49205418379,"2e805a12bf995abf283d5c6ac469eaffe15bfaf2ec08f14115d587bc5990a435","924e133445f3b0a1428d4ee6c0517871f00352e35cc712360655eeefa918dbdd","47d04dfc69d7359e17fd23e23a3858179fffe37b"),(49207228285,"2a4f8aab9d2f340a158901c780c65f8a9175ac3b18fb3556a161de85d011c348","1d1a7967658d0c08e47a8f5392ef13a8567b8187d85d00b89ad0306b22494fe0","0fd55e52d22e043f58dd6ce81c16bf5d133625a7"))
CFG=dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R48-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def node(**x):return dict(x,head=dig(x))
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(name,pin,mod):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    s=importlib.util.spec_from_file_location(mod,p);m=importlib.util.module_from_spec(s);sys.modules[mod]=m;s.loader.exec_module(m);return m
def oracles():
    a46=load("r66_r17_r46_certified_sequential_learning_independent_r2.py","5c77c2168ee4ab270a157b5d9b788a9d70eadd8e","r48_independent_a46")
    a47=load("r66_r17_r47_prequential_predictive_memory_independent.py","e6ea51ff97bc4130f97b6038021a2a97d64d9fcb","r48_independent_a47")
    q,fix,r44,o=a46.oracles()
    return a46,a47,q,fix,r44,o
def archive(z,size,count,h,preblob):
    need(z.stat().st_size==size and sha(z.read_bytes())==h,"archive_pin")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();rb=f.read("receipt.json");pre=json.loads(rb)
        need(len(names)==len(set(names))==count and f.testzip() is None and blob(rb)==preblob and set(pre["files"])==set(names)-{"receipt.json"} and all(sha(f.read(n))==v for n,v in pre["files"].items()),"archive_members")
    return pre
def parent_data(paths,out):
    a46,a47,q,fix,r44,o=oracles()
    z44a,z44b,z45a,z45b,z45c,z6a,z6b,z7a,z7b=paths
    prior=a46.parents(q,fix,r44,o,z44a,z44b,z45a,z45b,z45c,out)
    old=a46.historical(q,o,z6a,prior,out)
    pre=q.archive(z6b,2041407,630,"c469f3ab54b6c47be61bd2f4671cd75e8b61dc8fe6c94b76afc7c5cdab61465c","028a702f4feb72ce711819adf9daba226107bde4","R46_INDEPENDENT_PREUPLOAD_PASS")
    d=REPO/(DIR+"central-core-native-r66-r17-r46-certified-sequential-learning-independent-r2-49207228285-1-final-audit");fr=read(d/"receipt.json");aa=read(d/"final-zip-audit.json")
    need(blob((d/"receipt.json").read_bytes())==PINS[1][3] and fr["status"]=="R46_CAUSAL_CYCLE6_INDEPENDENT_PASS" and fr["independent_runner_certified"] is True and sha((d/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"],"R46_final")
    with zipfile.ZipFile(z6b) as f:
        live=a46.evaluate(q,o,f.read,f.namelist(),prior);ib=f.read("independent-result.json")
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=a46.final_gate(pre,ib,aa,fr["steps"],scope)
        need(ir["sandbox"]==old and ir["fresh"]==live and sha(ib)==fr["independent_result_sha256"],"R46_rederived")
    b,c=a47.archive_check(z7a,out);packet,report=json.loads(b),json.loads(c)
    a47.independently_bind_packet(packet,z6a,z6b);summary=a47.check_report(packet,report)
    pre=archive(z7b,158643,79,"dc00fa2a69a699eb1fe68fa3521ea4ee256a17d09ddd45ac691a7f2b3fbd77bf","cffa0f963d5a25c339774ade74bbeb95770680ae")
    d=REPO/(DIR+"central-core-native-r66-r17-r47-prequential-predictive-memory-independent-49209175818-1-final-audit");fr=read(d/"receipt.json");aa=read(d/"final-zip-audit.json")
    need(blob((d/"receipt.json").read_bytes())==CERTS[1] and fr["status"]=="R47_PREQUENTIAL_INDEPENDENT_PASS" and fr["independent_runner_certified"] is True and sha((d/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"],"R47_final")
    with zipfile.ZipFile(z7b) as f:
        ib=f.read("independent-result.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=a47.final_gate(pre,ib,aa,fr["steps"],scope)
        need(ir["sandbox"]==ir["fresh"]==summary and sha(ib)==fr["independent_result_sha256"] and f.read("r47-input.json")==b and f.read("r47-normal.json")==f.read("r47-optimized.json")==c,"R47_rederived")
    previous=a46.joined(q,prior[0],prior[1]);branches=[];nodes=[]
    for z,s,(run,ev,bh,rb) in zip((z6a,z6b),(old,live),PINS,strict=True):
        with zipfile.ZipFile(z) as f:e=json.loads(f.read("r46-event.json"))
        need(s["event_digest"]==dig(e)==ev and s["next_head"]==bh and e["row"]["run_id"]==run and e["parent_head"]==previous["head"]==PARENT and e["final_ci_certified"] is False,"R46_sibling")
        need(node(parent=PARENT,event_digest=ev,cycle=6,eligible_from=7,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])["head"]==bh,"R46_node")
        receipt=dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,final_ci_certified=True)
        branches.append(dict(event=e,receipt=receipt));nodes.append(node(parent=bh,event_digest=ev,receipt_digest=dig(receipt),eligible_from=7,scope="FINAL_RECEIPT_STATUS_ONLY"))
    j=node(parents=[n["head"] for n in nodes],prior_head=PARENT,cycle=7,scope="CERTIFIED_CYCLE6_SIBLING_JOIN",packet_digest=dig(packet))
    need(j["head"]==JOIN,"cycle7_join")
    state=dict(schema="r48-checkpoint-v1",cycle=7,head=JOIN,join_node=j,receipt_nodes=nodes,prior_checkpoint_digest=dig(previous),branches=branches,packet_digest=dig(packet),unique_runner_clusters=14,**FLAGS)
    return a46,a47,q,o,prior,packet,report,state
def evaluate(data,read_bytes,names):
    a46,a47,q,o,prior,packet,report,s=data
    def j(n):return json.loads(read_bytes(n))
    x=j("r48-input.json");identity=x["identity"];run=x["run_id"]
    need(x==dict(packet=packet,report=report,branches=s["branches"],identity=identity,run_id=run,r47_independent_receipt_blob=CERTS[1],all_prior_archive_count=20),"input_exact")
    need(s==j("r48-joined.json")==j("r48-checkpoint-start.json"),"start_checkpoint")
    rows=packet["records"];need(len(rows)==14 and all(identity["boot"]!=z["row"]["boot"] and identity["runner"]!=z["row"].get("runner") and run!=z["row"].get("run_id") for z in rows),"new_cluster")
    allf=report["cycle7_forecast_candidates"];target=[f for f in allf if (f["profile"],f["mode"])==("COMPACT_TRIAL","normal")]
    need(len(allf)==48 and len(target)==12,"forecast_scope")
    choices=[dict(view=f["view"],model=f["model"],context_action="REQUEST_MODE_DIAGNOSTIC" if f["diagnostic_efe"]<f["no_change_efe"] else "NO_CHANGE") for f in target]
    ip=j("r46-plan.json");need(ip["diagnostic_dispatch_supported"] is True and a46.key(ip["selected"])==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",CFG),"executor_scope")
    p=dict(schema="r48-prospective-plan-v1",cycle=7,memory_head=JOIN,checkpoint_digest=dig(s),packet_digest=dig(packet),certified_input_sha256=a47.INPUT_HASH,certified_report_sha256=a47.REPORT_HASH,certified_forecast_receipt_blobs=CERTS,all_forecast_digest=dig(allf),target_forecasts=target,context_model_choices=choices,identity=identity,run_id=run,protocol=dict(action="FIXED_RESEARCH_DIAGNOSTIC",profile="COMPACT_TRIAL",mode="normal",allocation=CFG,pairs=2,worker_trials=4,model_choice_not_dispatch_authority=True,preexisting_executor_required=True),inner_executor_plan_digest=dig(ip),global_action="NO_CHANGE",prospective_outcomes_observed=0,model_adoption="HOLD",**FLAGS)
    need(j("r48-frozen-plan.json")==p,"frozen_plan")
    pre=dict(status="R48_FORECASTS_FROZEN_BEFORE_WORKERS",run_id=run,identity=identity,plan_digest=dig(p),plan_file_sha256=sha(read_bytes("r48-frozen-plan.json")),certified_report_sha256=a47.REPORT_HASH,prior_prospective_outcomes=0,**FLAGS)
    need(j("r48-preexecution-receipt.json")==pre,"preexecution")
    raw=a46.evaluate(q,o,read_bytes,names,prior)
    need(raw["raw_workers"]==4 and raw["semantic_members"]==424 and raw["run_id"]==run and identity==dict(boot=raw["boot"],runner=raw["runner"]) and raw["inner_restore_scope"]=="ACTUAL_STANDALONE_R45_AND_OUTER_R46_RECEIPTS","raw_workers")
    ph=sha(read_bytes("r48-preexecution-receipt.json"));receipts={}
    for i in (1,2):
        for arm in ("baseline","candidate"):
            parent="pair"+str(i)+"-"+arm+"/";d=parent+"normal/";n=d+"r48-context-worker.json"
            cfg=CFG if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            for f in ("r48-frozen-plan.json","r48-preexecution-receipt.json","r48-checkpoint-start.json"):need(read_bytes(parent+f)==read_bytes(f),"worker_frozen_copy:"+f)
            need(j(n)==dict(status="PASS",mode="normal",arm=arm,profile="COMPACT_TRIAL",memory_head=JOIN,plan_digest=dig(p),preexecution_receipt_sha256=ph,inner_receipt_sha256=sha(read_bytes(d+"r46-context-worker.json")),actual_allocation=cfg,**FLAGS),"worker_receipt")
            receipts[n]=sha(read_bytes(n))
    ie=j("r46-event.json");h=sha(read_bytes("r44-inner-audit.json"));x46=j("r46-input.json")
    prior_events=[b["event"] for b in x46["entries44"]+x46["entries45"]]+[b["event"] for b in s["branches"]]
    need(ie["inner_observation_sha256"]==raw["inner_observation_sha256"] and ie["row"]["pairs"]==raw["pairs"] and raw["inner_observation_sha256"] not in {e["inner_observation_sha256"] for e in prior_events},"raw_once")
    obs=dict(status="R48_RAW_PROSPECTIVE_OBSERVATION",memory_head=JOIN,frozen_plan_digest=dig(p),preexecution_receipt_sha256=ph,inner_observation_sha256=raw["inner_observation_sha256"],inner_audit_sha256=h,inner_R46_event_digest=dig(ie),worker_receipts=receipts,pairs=raw["pairs"],semantic_members=424,boot=raw["boot"],runner=raw["runner"],run_id=run,**FLAGS)
    need(j("r48-observation.json")==obs,"observation")
    r=dict(source="R48_PROSPECTIVE_SCOPED_TRIAL",boot=raw["boot"],runner=raw["runner"],run_id=run,profile="COMPACT_TRIAL",mode="normal",allocation=CFG,cycle=7,eligible_from=8,plan_digest=dig(p),evidence_sha256=sha(read_bytes("r48-observation.json")),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=raw["pairs"])
    e=dict(row=r,parent_head=JOIN,frozen_plan_digest=dig(p),inner_observation_sha256=raw["inner_observation_sha256"],inner_audit_sha256=h,admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    need(j("r48-event.json")==e and r["evidence_sha256"] not in {z["row"]["evidence_sha256"] for z in rows},"event")
    pending=dict(row=r,admission=e["admission"],provenance_digest=dig(e));k,_=a47.outcomes(pending,"normal")
    need(k==raw["pass_count"],"raw_count")
    scores=[]
    for f in target:
        v,m=f["view"],f["model"]
        probs=a47.verify_prediction({a:b for a,b in f.items() if a!="view"},a47.prediction(packet,rows,7,v,m,"COMPACT_TRIAL","normal"))
        loss=sum((prob-int(i==k))**2 for i,prob in enumerate(probs))
        need(r["evidence_sha256"] not in f["training_ids"],"future_leak")
        scores.append(dict(view=v,model=m,observed_count=k,forecast_digest=dig(f),probability_of_observed_count=str(probs[k]),brier=str(loss),brier_decimal=round(float(loss),12)))
    n=node(parent=JOIN,event_digest=dig(e),cycle=7,eligible_from=8,scope="PROSPECTIVE_MODEL_OBSERVATION",admission=e["admission"])
    nxt=dict(schema="r48-pending-checkpoint-v1",cycle=8,head=n["head"],prior_checkpoint=s,event=e,node=n,unique_runner_clusters=15,**FLAGS)
    need(j("r48-checkpoint-next.json")==nxt,"successor")
    future=j("r48-next-forecasts.json");fc=future["forecast_candidates"];updated=retained=0
    need(len(fc)==48,"future_count")
    for old,f in zip(allf,fc,strict=True):
        v,m,profile,mode=(old[a] for a in ("view","model","profile","mode"))
        need(f["view"]==v,"future_view")
        add=v=="ALL_RAW" and profile=="COMPACT_TRIAL" and mode=="normal"
        train=rows+[pending] if v=="ALL_RAW" else rows
        a47.verify_prediction({a:b for a,b in f.items() if a!="view"},a47.prediction(packet,train,8,v,m,profile,mode))
        if add:
            need(f["training_count"]==old["training_count"]+1 and f["training_ids"].count(r["evidence_sha256"])==1,"future_once");updated+=1
        else:
            need({a:b for a,b in f.items() if a!="cycle"}=={a:b for a,b in old.items() if a!="cycle"},"future_noninterference");retained+=1
    need((updated,retained)==(4,44),"future_update_counts")
    need(future==dict(schema="r48-future-model-candidates-v1",cycle=8,memory_head=n["head"],checkpoint_digest=dig(nxt),prior_forecast_digest=p["all_forecast_digest"],forecast_candidates=fc,eligible_pending_view="ALL_RAW_ONLY",pending_final_certificate=False,prospective_evaluation_clusters=1,model_adoption="HOLD_MORE_PROSPECTIVE_EVIDENCE_AND_INDEPENDENT_CI",global_action="NO_CHANGE",**FLAGS),"future_exact")
    result=dict(status="R48_PROSPECTIVE_CYCLE7_SCORED",initial_memory_head=JOIN,new_memory_head=n["head"],event_digest=dig(e),frozen_plan_digest=dig(p),actual_worker_trials=4,semantic_members=424,prospective_observation_clusters=1,prospective_scores=scores,observed_count=k,unique_runner_clusters=15,updated_forecasts=4,retained_forecasts=44,cycle7_executed=True,cycle8_executed=False,raw_inner_observation_used_once=True,forecast_adoption="HOLD",execution_policy_changed=False,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",independent_arithmetic_scores_checked=12,independent_future_forecasts_checked=48,refusals=dict.fromkeys(("wrong_parent","same_cycle","false_final","wrong_frozen_plan","duplicate_evidence"),True),**FLAGS)
    need(j("r48-result.json")==result,"result_exact")
    need(j("r48-restore.json")==dict(status="R48_SEPARATE_PROCESS_RESTORE_PASS",initial_head=JOIN,next_head=n["head"],cycle=8,checkpoint_digest=dig(nxt),future_forecast_digest=dig(future),inner_restore_sha256={name:sha(read_bytes(name)) for name in ("r45-restore.json","r46-restore.json")},raw_observation_reaudited=True,prospective_observation_clusters=1,cycle8_executed=False,global_action="NO_CHANGE",**FLAGS),"restore")
    return dict(run_id=run,runner=identity["runner"],boot=identity["boot"],initial_head=JOIN,initial_checkpoint_digest=dig(s),forecast_digest=p["all_forecast_digest"],target_forecast_digest=dig(target),protocol_digest=dig(p["protocol"]),inner_executor_plan_digest=dig(ip),frozen_plan_digest=dig(p),event_digest=dig(e),next_head=n["head"],observation_sha256=r["evidence_sha256"],inner_observation_sha256=raw["inner_observation_sha256"],observed_count=k,pairs=r["pairs"],scores=scores,future_forecast_digest=dig(future),updated_forecasts=4,retained_forecasts=44,semantic_members=424,raw_workers=4,prospective_observation_clusters=1,cycle8_executed=False,global_action="NO_CHANGE")
def historical(data,z,out):
    pre=archive(z,2199413,675,OLD_ZIP,"e15a8ca583c214f48515e5ef9c7372bcbacacb31")
    d=REPO/(OLD_DIR+"-final-audit");fr=read(d/"receipt.json");aa=read(d/"final-zip-audit.json")
    need(blob((d/"receipt.json").read_bytes())=="75ea39ca52584d5da77914b86284a5fde08a9e3b" and fr["status"]=="R48_PROSPECTIVE_SANDBOX_PASS" and fr["run_id"]==str(OLD_RUN) and fr["tested_head"]==OLD_HEAD and fr["runner"]==OLD_RUNNER and fr["artifact_id"]=="16720323018" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="b8e7d3ae7cf434ee5fa2565719fd0f4e6906e49d" and fr["evidence_tree"]=="a0face969a705d08fa1924dc4bd9dbeb35872a16" and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success") and fr["independent_runner_certified"] is False,"sandbox_final")
    need(pre["status"]=="R48_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",MEASURE="success",FEEDBACK="success",RESTORE="success") and pre["run_id"]==str(OLD_RUN) and pre["runner"]==OLD_RUNNER and pre["tested_head"]==OLD_HEAD,"sandbox_preupload")
    need(blob((d/"final-zip-audit.json").read_bytes())=="3eb878cc8f3e448967bb03edf781f1e6e50479e0" and sha((d/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"],"sandbox_audit")
    data[0].zip_binding(aa,fr,pre,675)
    api=read(out/"49220014765-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:s=evaluate(data,f.read,f.namelist())
    need(s["run_id"]==OLD_RUN and s["runner"]==OLD_RUNNER and s["boot"]==OLD_BOOT and s["event_digest"]=="0206f2b5802916afd4834426898c6d673af7a20ddc815c0453c72cd3832a29f9" and s["next_head"]=="32b566adbe1f5fa47002c6090787b62fb11f7eff3ed17b51fd445521acb39a52" and s["observed_count"]==0,"sandbox_pinned")
    return s
def run(op,*args):
    *paths,z,out=args;need(len(paths)==9,"parent_archives")
    data=parent_data(paths,out);old=historical(data,z,out)
    if op=="history":put(out/"r48-independent-historical.json",old);return
    need(op=="compare" and read(out/"r48-independent-historical.json")==old,"history_replay")
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    live=evaluate(data,lambda n:(out/n).read_bytes(),names)
    need(live["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and live["runner"]==os.environ["RUNNER_NAME"] and live["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and live["run_id"]!=OLD_RUN and live["runner"]!=OLD_RUNNER and live["boot"]!=OLD_BOOT,"independent_identity")
    need(all(old[k]==live[k] for k in ("initial_head","initial_checkpoint_digest","forecast_digest","target_forecast_digest","protocol_digest","inner_executor_plan_digest")),"same_frozen_forecast")
    need(all(old[k]!=live[k] for k in ("frozen_plan_digest","event_digest","next_head","observation_sha256","inner_observation_sha256")),"distinct_siblings")
    scores=[]
    for a,b in zip(old["scores"],live["scores"],strict=True):
        need((a["view"],a["model"],a["forecast_digest"])==(b["view"],b["model"],b["forecast_digest"]),"same_scored_forecast")
        v=(Q(a["brier"])+Q(b["brier"]))/2
        scores.append(dict(view=a["view"],model=a["model"],prospective_clusters=2,mean_brier=str(v),mean_brier_decimal=round(float(v),12)))
    put(out/"independent-result.json",dict(status="R48_INDEPENDENT_PROSPECTIVE_PASS",sandbox=old,fresh=live,same_certified_forecast=True,independent_raw_oracle=True,independent_prediction_arithmetic=True,independent_checkpoint_rederived=True,distinct_cycle7_siblings=True,prospective_observation_clusters=2,prospective_scores_checked=24,future_forecasts_checked=96,semantic_members_reaudited=848,prior_archives_reaudited=21,aggregate_brier=scores,cycle8_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",forecast_adoption="HOLD",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE","INDEPENDENT")}
    r=read(out/"independent-result.json") if (out/"independent-result.json").is_file() else None
    a=read(out/"r48-result.json") if (out/"r48-result.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and r is not None and r["status"]=="R48_INDEPENDENT_PROSPECTIVE_PASS" and r["prospective_observation_clusters"]==2 and r["prospective_scores_checked"]==24 and r["future_forecasts_checked"]==96 and a is not None and a["actual_worker_trials"]==4 and a["prospective_observation_clusters"]==1 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R48_INDEPENDENT_PREUPLOAD_PASS" if ok else "R48_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=a["actual_worker_trials"] if a is not None else None,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,ib,a,steps,scope):
    need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R48_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(("BIND","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE","INDEPENDENT"),"success") and pre["new_worker_trials"]==4,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["files"]["independent-result.json"]==sha(ib),"receipt_binding")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    ir=json.loads(ib);old,live=ir["sandbox"],ir["fresh"]
    need(ir["status"]=="R48_INDEPENDENT_PROSPECTIVE_PASS" and old["run_id"]==OLD_RUN and old["observed_count"]==0 and live["run_id"]==int(scope["run_id"]) and live["runner"]==scope["runner"]!=OLD_RUNNER and live["boot"]!=OLD_BOOT and ir["prospective_observation_clusters"]==2 and ir["prospective_scores_checked"]==24 and ir["future_forecasts_checked"]==96 and ir["semantic_members_reaudited"]==848,"independent_scope")
    need(all(ir[k] is True for k in ("same_certified_forecast","independent_raw_oracle","independent_prediction_arithmetic","independent_checkpoint_rederived","distinct_cycle7_siblings")) and all(ir[k]==v for k,v in FLAGS.items()) and ir["cycle8_executed"] is False and ir["execution_policy_changed"] is False and ir["global_action"]=="NO_CHANGE","no_authority")
    return ir
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        ib=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");ir=final_gate(pre,ib,a,steps,scope)
        for name in ("r48-frozen-plan.json","r48-preexecution-receipt.json","r48-event.json","r48-next-forecasts.json","r48-result.json","r48-restore.json","r45-restore.json","r46-restore.json","r48-independent-historical.json"):need(pre["files"][name]==sha((d/name).read_bytes()),"persisted:"+name)
        for b,aa in ((ib+b" ",a),(ib,dict(a,git_subtree="0"*40)),(ib,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper_accepted")
        h=sha(ib);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R48_PROSPECTIVE_INDEPENDENT_PASS" if ok else "R48_PROSPECTIVE_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,new_worker_trials=pre["new_worker_trials"],model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(x).resolve() for x in a]
    if op in ("history","compare"):run(op,*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
