"""R51 independent audit: rederive raw workers, model posterior, future predictions and sibling branches.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No candidate learning routine used for independent numerical evaluation.
"""
import hashlib,importlib.util,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r51-epistemic-native-execution-r2-49240469111-1"
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
OLD_RUN=49240469111;OLD_HEAD="99fde35cdb1277a0647f08abf52608991ee175e6"
OLD_BOOT="4640ba07-627e-4eb2-be51-7f7c1f01e58a";OLD_RUNNER="GitHub Actions 1000449649"
OLD_ZIP="37a88f82036e225ad5bae5fb91cbc9e4bc14bce3b532967aa384aba97b7cb27a"
JOIN="ad1967e68805e000aa3dcb70fa6bf19a0522d1a89c8d8f03bd3064fb1bd23fd7"
CHECKPOINT="eeffc2ec5ae626a6f63dec94f0fc30f4d448a76b0475e1c8544ceaa5c0fef199"
TARGET="24ef2f049c10689d026ff7732b4ed3e8099447dd5922434ef56e7d9cee1187fa"
FORECAST="1fe551595b30763e3b20f7e044240820b6c164e524d0dbce08467da919ab71ce"
CERTS=["3c852c16ba19e22da48136a533cb23c120881cfc","37728a64bd01869cacfea8aa35e32970b0bc04bf"]
PARENT_RESULT="644b87db0e87589f3f43e81defe80e1f5f5e04b4bcfef981c2113fddc74c541c"
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
PROFILES=("R39_WIDE","COMPACT_TRIAL");MODES=("normal","optimized")
CFG=dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382)
PROTOCOL=dict(action="FIXED_RESEARCH_DIAGNOSTIC",profile="COMPACT_TRIAL",mode="normal",allocation=CFG,pairs=2,worker_trials=4,model_choice_not_dispatch_authority=True,preexisting_executor_required=True)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE","INDEPENDENT")
def need(ok,label):
    if not ok:raise ValueError("R51-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def close(x,y,tol,label):
    need(type(x) in (int,float) and math.isfinite(x) and math.isfinite(y) and abs(x-y)<=tol,label)
def load(name,pin,mod):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    s=importlib.util.spec_from_file_location(mod,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracles():
    a48=load("r66_r17_r48_prospective_prediction_execution_independent.py","3babd0adaed367bd564ffd37aee3ceb0b21749c2","r51_independent_a48")
    a49=load("r66_r17_r49_qualified_predictive_model_selection_independent.py","f550cb51ca8b168af77263cfd2e4b5026a2b1749","r51_independent_a49")
    a50=load("r66_r17_r50_epistemic_exploration_independent.py","8b56fcacf7aac144dabcdd26e3786680969c4e6d","r51_independent_a50")
    return a48,a49,a50
def exact_joint(ps,w,k=None):
    need(len(ps)==len(w)==4 and sum(w,Q())==1 and all(t>0 for t in w) and all(len(p)==3 and sum(p,Q())==1 and all(t>0 for t in p) for p in ps),"probability_domain")
    joint=[[w[i]*ps[i][j] for j in range(3)] for i in range(4)]
    marg=[sum((joint[i][j] for i in range(4)),Q()) for j in range(3)]
    post=[[joint[i][j]/marg[j] for i in range(4)] for j in range(3)]
    need(all(sum(q,Q())==1 for q in post) and [sum((marg[j]*post[j][i] for j in range(3)),Q()) for i in range(4)]==list(w),"exact_total_probability")
    def entropy(p):return -math.fsum(float(t)*math.log(float(t)) for t in p)
    kl=[math.fsum(float(q[i])*math.log(float(q[i]/w[i])) for i in range(4)) for q in post]
    mi=math.fsum(float(a)*b for a,b in zip(marg,kl,strict=True))
    close(mi,entropy(w)-math.fsum(float(a)*entropy(b) for a,b in zip(marg,post,strict=True)),2e-12,"entropy")
    return marg,post,mi,kl,[entropy(q)-entropy(w) for q in post]
def evaluate(a48,a49,a50,data,rd,names):
    def j(n):return json.loads(rd(n))
    need(sha(rd("r50-input.json"))==a50.INPUT_SHA and sha(rd("r50-normal.json"))==a50.REPORT_SHA and rd("r50-normal.json")==rd("r50-optimized.json"),"parent_bytes")
    x=j("r50-input.json");r50=j("r50-normal.json");s=x["qualified_report"]["checkpoint"];rs=s["records"];fs=x["qualified_report"]["comparison"]["cycle8_forecasts"]
    packet=j("r49-input.json")["packet"];o=data[1]
    need(packet==data[5] and a49.reconstruct(j("r49-input.json"),o)==s and len(rs)==17 and s["head"]==JOIN and dig(s)==CHECKPOINT and dig(fs)==FORECAST,"parent_memory")
    parent_summary=a50.check_report(x,r50)
    need(parent_summary["target_forecast_digest"]==TARGET and parent_summary["protocol_digest"]==dig(PROTOCOL),"certified_report")
    raw=a48.evaluate(data,rd,names);p=j("r51-frozen-plan.json");identity=dict(boot=raw["boot"],runner=raw["runner"]);run=raw["run_id"]
    target=r50["frozen_target_forecasts"];sc=[v for v in r50["scenarios"] if (v["profile"],v["mode"])==("COMPACT_TRIAL","normal")]
    expected_plan=dict(schema="r51-frozen-plan-v1",cycle=8,root=ROOT,memory_head=JOIN,checkpoint_digest=CHECKPOINT,all_forecasts_digest=FORECAST,target=target,scenarios=sc,protocol=PROTOCOL,parent_final_receipt_blobs=CERTS,parent_independent_result_sha256=PARENT_RESULT,parent_report_sha256=a50.REPORT_SHA,identity=identity,run_id=run,inner_adapter_plan_digest=dig(j("r48-frozen-plan.json")),prior_archive_count=27,**FLAGS)
    need(p==expected_plan and dig(target)==TARGET and len(target)==16 and len(sc)==12 and raw["raw_workers"]==4 and raw["semantic_members"]==424 and raw["protocol_digest"]==dig(PROTOCOL),"plan")
    for f in ("boot","runner","run_id"):
        v=run if f=="run_id" else identity[f]
        need(v not in {z["row"].get(f) for z in rs},"fresh:"+f)
    pre=dict(status="R51_FORECASTS_FROZEN_BEFORE_WORKERS",plan_digest=dig(p),plan_file_sha256=sha(rd("r51-frozen-plan.json")),identity=identity,run_id=run,prior_cycle8_outcomes=0,**FLAGS)
    need(j("r51-preexecution-receipt.json")==pre,"preexecution")
    receipts={}
    for i in (1,2):
        for arm in ("baseline","candidate"):
            parent="pair"+str(i)+"-"+arm;d=parent+"/normal/";n=d+"r51-context-worker.json"
            for f in ("r51-frozen-plan.json","r51-preexecution-receipt.json"):need(rd(parent+"/"+f)==rd(f),"frozen_copy")
            cfg=CFG if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(j(n)==dict(status="PASS",pair=parent,arm=arm,mode="normal",plan_digest=dig(p),preexecution_receipt_sha256=sha(rd("r51-preexecution-receipt.json")),inner_receipt_sha256=sha(rd(d+"r48-context-worker.json")),actual_allocation=cfg,**FLAGS),"worker_receipt")
            receipts[n]=sha(rd(n))
    obs=dict(status="R51_RAW_EPISTEMIC_OBSERVATION",memory_head=JOIN,plan_digest=dig(p),preexecution_receipt_sha256=sha(rd("r51-preexecution-receipt.json")),inner_observation_sha256=raw["inner_observation_sha256"],inner_audit_sha256=sha(rd("r44-inner-audit.json")),adapter_observation_sha256=sha(rd("r48-observation.json")),worker_receipts=receipts,pairs=raw["pairs"],semantic_members=424,identity=identity,run_id=run,**FLAGS)
    need(j("r51-observation.json")==obs and obs["inner_observation_sha256"] not in {b["summary"]["inner_observation_sha256"] for b in s["branches"]},"raw_observation")
    row=dict(source="R51_EPISTEMIC_SCOPED_TRIAL",boot=raw["boot"],runner=raw["runner"],run_id=run,profile="COMPACT_TRIAL",mode="normal",allocation=CFG,cycle=8,eligible_from=9,plan_digest=dig(p),evidence_sha256=sha(rd("r51-observation.json")),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=raw["pairs"])
    need(row["evidence_sha256"] not in {z["row"]["evidence_sha256"] for z in rs},"evidence_once")
    k,cost=o.outcomes(dict(row=row),"normal");need(k==raw["observed_count"],"raw_count")
    e=dict(row=row,parent_head=JOIN,plan_digest=dig(p),admission="R51_RAW_PENDING_FINAL",final_ci_certified=False,**FLAGS)
    need(j("r51-event.json")==e,"event")
    pending=dict(row=row,admission=e["admission"],provenance_digest=dig(e))
    body=dict(schema="r51-branch-checkpoint-v1",parent_head=JOIN,parent_checkpoint_digest=CHECKPOINT,cycle=9,event_digest=dig(e),records=o.sort_records(rs+[pending]),unique_runner_clusters=18,view_cluster_counts=dict(zip(VIEWS,(18,16,15,14),strict=True)),**FLAGS)
    nxt=dict(body,head=dig(body));need(j("r51-checkpoint-next.json")==nxt,"causal_memory")
    report=j("r51-result.json");future=j("r51-next-plan.json");fc=future["forecast_candidates"]
    old={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs}
    new={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fc}
    domain={(v,pf,mo,m) for v in VIEWS for pf in PROFILES for mo in MODES for m in MODELS}
    need(len(fs)==len(fc)==len(old)==len(new)==64 and set(old)==set(new)==domain,"forecast_domain")
    idx={(s["view"],s["dirichlet_family_prior"]):s for s in sc}
    ups=iter(report["model_updates"]);updates=[];scores=[];weights={};changed=retained=0
    for v in VIEWS:
        rows=a49.admitted(rs,v);train=rows+([pending] if v=="ALL_RAW" else [])
        need(len(train)==nxt["view_cluster_counts"][v],"qualification")
        ff=[old[v,"COMPACT_TRIAL","normal",m] for m in MODELS]
        ps=[]
        for f in ff:
            prob=o.verify_prediction({a:b for a,b in f.items() if a!="view"},o.prediction(packet,rows,8,"ALL_RAW",f["model"],"COMPACT_TRIAL","normal"))
            ps.append(prob);need(row["evidence_sha256"] not in f["training_ids"],"no_future_leak")
            scores.append(dict(view=v,model=f["model"],forecast_digest=dig(f),outcome=k,brier=str(sum((a-int(i==k))**2 for i,a in enumerate(prob)))))
        for pi in PRIORS:
            u=next(ups);w=((1-pi)/3,)*3+(pi,);marg,post,mi,kl,de=exact_joint(ps,w,k)
            s0=idx[v,str(pi)];q=post[k]
            need(s0["model_information"]["posterior_by_outcome"]==[list(map(str,z)) for z in post] and s0["model_information"]["mixture"]==list(map(str,marg)),"R50_all_outcomes")
            need(s0["family_information"]["posterior_by_outcome"][k]==list(map(str,(sum(q[:3],Q()),q[3]))),"R50_family")
            applied=q if v=="ALL_RAW" else w;weights[v,str(pi)]=applied
            expected=dict(view=v,dirichlet_family_prior=str(pi),prior=list(map(str,w)),conditional_posterior=list(map(str,q)),eligible_cycle9_weights=list(map(str,applied)),likelihood=str(marg[k]),realized_kl_nats=u["realized_kl_nats"],expected_information_nats=u["expected_information_nats"],entropy_change_nats=u["entropy_change_nats"],pending_applied=(v=="ALL_RAW"))
            need(u==expected,"posterior_fields")
            close(u["realized_kl_nats"],kl[k],2e-12,"realized_kl");close(u["expected_information_nats"],mi,2e-12,"expected_mi");close(u["entropy_change_nats"],de[k],2e-12,"realized_entropy")
            updates.append(u)
        for pf in PROFILES:
            for mo in MODES:
                for m in MODELS:
                    f=old[v,pf,mo,m];n=new[v,pf,mo,m]
                    o.verify_prediction({a:b for a,b in n.items() if a!="view"},o.prediction(packet,train,9,"ALL_RAW",m,pf,mo))
                    add=v=="ALL_RAW" and (pf,mo)==("COMPACT_TRIAL","normal")
                    need(n["training_ids"]==f["training_ids"]+([row["evidence_sha256"]] if add else []) and n["training_count"]==f["training_count"]+int(add),"training_once")
                    if add:changed+=1
                    else:
                        need({a:b for a,b in n.items() if a!="cycle"}=={a:b for a,b in f.items() if a!="cycle"},"noninterference");retained+=1
    need(next(ups,None) is None and len(updates)==12 and report["prospective_scores"]==scores and (changed,retained)==(4,60),"learning_coverage")
    options=future["options"];rates=[]
    need(len(options)==4,"options")
    for opt,(pf,mo) in zip(options,[(pf,mo) for pf in PROFILES for mo in MODES],strict=True):
        need((opt["profile"],opt["mode"])==(pf,mo) and len(opt["scenarios"])==12,"option_scope")
        calc=[]
        for t,(v,pi) in zip(opt["scenarios"],[(v,pi) for v in VIEWS for pi in PRIORS],strict=True):
            ff=[new[v,pf,mo,m] for m in MODELS];ps=[tuple(Q(z) for z in f["outcome_probabilities"]) for f in ff]
            w=weights[v,str(pi)];marg,_,mi,_,_=exact_joint(ps,w);cost=Q(ff[0]["expected_cpu_usec"])
            need(cost>0 and all(Q(f["expected_cpu_usec"])==cost for f in ff) and t["view"]==v and t["prior"]==str(pi) and t["mixture"]==list(map(str,marg)),"option_mixture")
            rate=mi/(float(cost)/1e6);efe=math.fsum(float(a)*f["diagnostic_efe"] for a,f in zip(w,ff,strict=True))
            close(t["information_nats"],mi,2e-12,"option_mi");close(t["information_per_cpu_second"],rate,2e-15,"option_rate");close(t["conditional_weighted_efe"],efe,2e-12,"option_efe")
            calc.append((mi,rate,efe))
        close(opt["worst_information"],min(t[0] for t in calc),2e-12,"worst_mi")
        close(opt["worst_information_per_cpu_second"],min(t[1] for t in calc),2e-15,"worst_rate")
        close(opt["worst_conditional_weighted_efe"],max(t[2] for t in calc),2e-12,"worst_efe")
        rates.append((min(t[1] for t in calc),pf,mo))
    rank=sorted(rates,reverse=True);win=dict(profile=rank[0][1],mode=rank[0][2]) if rank[0][0]-rank[1][0]>2e-15 else None
    need(future==dict(cycle=9,forecast_candidates=fc,options=options,epistemic_shadow_preference=win,preference_scope="CONDITIONAL_RESEARCH_ONLY",dispatch_decision="HOLD_PENDING_FINAL_AND_INDEPENDENT_REVIEW",global_action="NO_CHANGE",cycle9_executed=False,**FLAGS),"future_plan")
    need(report==dict(status="R51_CYCLE8_CONDITIONAL_LEARNING",memory_head=JOIN,next_head=nxt["head"],observed_count=k,model_updates=updates,prospective_scores=scores,raw_clusters_added=1,inner_adapter_clusters_added=0,unique_runner_clusters=18,forecasts_checked=64,model_posteriors_checked=12,cycle8_executed=True,cycle9_executed=False,prior_r49_hold_retained=True,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS),"result")
    need(j("r51-restore.json")==dict(status="R51_SEPARATE_PROCESS_RESTORE_PASS",next_head=nxt["head"],event_digest=dig(e),next_plan_digest=dig(future),cycle=9,raw_clusters_added=1,cycle9_executed=False,**FLAGS),"restore")
    synthetic=dict(status="R51_ALL_OUTCOMES_ARITHMETIC_SELFTEST_PASS",cases=[dict(synthetic_count=i,conditional_posteriors_checked=12,forecasts_checked=64,actual_observation=False,eligible_for_learning=False) for i in range(3)],actual_native_workers=0,training_rows_added=0,**FLAGS)
    need(j("r51-synthetic-normal.json")==synthetic and rd("r51-synthetic-normal.json")==rd("r51-synthetic-optimized.json") and j("r51-r1-failure-reaudit.json")["training_rows_added"]==0,"synthetic_boundary")
    return dict(run_id=run,runner=raw["runner"],boot=raw["boot"],initial_head=JOIN,initial_checkpoint_digest=CHECKPOINT,all_forecasts_digest=FORECAST,target_forecast_digest=TARGET,protocol_digest=dig(PROTOCOL),frozen_plan_digest=dig(p),event_digest=dig(e),next_head=nxt["head"],observation_sha256=row["evidence_sha256"],inner_observation_sha256=raw["inner_observation_sha256"],result_sha256=sha(rd("r51-result.json")),observed_count=k,pairs=row["pairs"],actual_workers=4,semantic_members=424,model_posteriors_checked=12,preexecution_scores_checked=16,future_forecasts_checked=64,updated_forecasts=4,retained_forecasts=60,next_plan_digest=dig(future),epistemic_shadow_preference=win,raw_clusters_added=1,inner_adapter_clusters_added=0,view_cluster_counts=nxt["view_cluster_counts"],cycle8_executed=True,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
def compare(*args):
    *paths,z,out=args;need(len(paths)==9,"parent_paths");a48,a49,a50=oracles()
    data=a48.parent_data(paths,out)
    pre=a48.archive(z,2420480,737,OLD_ZIP,"852c8746685eeff54af01c9c0713a3d16fcb3bb3")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);a=read(ap)
    need(blob(fp.read_bytes())=="568e58f94830242aa796451a3e567398ce78f077" and blob(ap.read_bytes())=="e95f315476d7ebdbffdb6a9a78dd395593805548" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"sandbox_receipt_pins")
    need(fr["status"]=="R51_EPISTEMIC_SANDBOX_PASS" and fr["run_id"]==str(OLD_RUN) and fr["tested_head"]==OLD_HEAD and fr["runner"]==OLD_RUNNER and fr["artifact_id"]=="16728419386" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="a06f2e82a4d32715b5fa5543f10023a2e6af31a7" and fr["evidence_tree"]=="6c46d7f23169d111d330f5aab5db1cd918a71a1d" and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success") and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_final")
    need(a==read(out/"49240469111-zip-audit.json") and a["exact_member_count"]==737 and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip")
    need(pre["status"]=="R51_PREUPLOAD_PASS" and pre["run_id"]==str(OLD_RUN) and pre["tested_head"]==OLD_HEAD and pre["runner"]==OLD_RUNNER and all(v=="success" for v in pre["steps"].values()),"sandbox_pre")
    api=read(out/"49240469111-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        old=evaluate(a48,a49,a50,data,f.read,f.namelist())
        need(old["result_sha256"]==fr["result_sha256"]=="bf556919f1ad56f0390d745af7721f93fe54a016665476e95b2418224b233549" and old["boot"]==OLD_BOOT and old["runner"]==OLD_RUNNER and old["run_id"]==OLD_RUN and old["observed_count"]==1 and old["next_head"]=="7bb3ab4728c3a3bb5c8512ce27583cff040d4624934f1d9a77017015d29f4f47" and old["event_digest"]=="0e66131c7cc3ad098365ce80c63b7f554bc33b041496dad0201063a5e186f666","sandbox_fixed")
    names=[p.relative_to(out).as_posix() for p in out.rglob("*") if p.is_file()]
    rd=lambda n:(out/n).read_bytes()
    live=evaluate(a48,a49,a50,data,rd,names)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(live["run_id"]==run!=OLD_RUN and live["runner"]==runner!=OLD_RUNNER and live["boot"]==boot!=OLD_BOOT and live["next_head"]!=old["next_head"] and live["inner_observation_sha256"]!=old["inner_observation_sha256"],"separate_runner")
    keys=("initial_head","initial_checkpoint_digest","all_forecasts_digest","target_forecast_digest","protocol_digest")
    need(all(old[k]==live[k] for k in keys) and old["raw_clusters_added"]==live["raw_clusters_added"]==1,"sibling_not_sequential")
    # Reject altered receipt and posterior input through independent evaluation.
    def tamper(n):
        x=json.loads(rd(n))
        if n=="r51-result.json":x["model_updates"][0]["conditional_posterior"][0]="0"
        elif n=="r51-event.json":x["row"]["eligible_from"]=8
        else:x["records"].pop()
        return json.dumps(x).encode()
    for name in ("r51-result.json","r51-event.json","r51-checkpoint-next.json"):
        try:evaluate(a48,a49,a50,data,lambda n:tamper(n) if n==name else rd(n),names)
        except ValueError:pass
        else:need(False,"tamper:"+name)
    put(out/"r51-independent-result.json",dict(status="R51_INDEPENDENT_EPISTEMIC_NATIVE_PASS",sandbox=old,fresh=live,run_id=run,runner=runner,boot=boot,prior_archives_reaudited=29,independent_raw_workers=8,semantic_members_checked=848,model_posteriors_checked=24,preexecution_scores_checked=32,future_forecasts_checked=128,distinct_sibling_branches=True,independent_tamper_refusals=True,old_failure_training_rows=0,prior_hold_retained=True,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r51-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R51_INDEPENDENT_EPISTEMIC_NATIVE_PASS" and r.get("independent_raw_workers")==8 and r.get("model_posteriors_checked")==24 and r.get("future_forecasts_checked")==128 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R51_INDEPENDENT_PREUPLOAD_PASS" if ok else "R51_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R51_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    need(pre["files"]["r51-independent-result.json"]==sha(rb),"result_binding");r=json.loads(rb)
    need(r["status"]=="R51_INDEPENDENT_EPISTEMIC_NATIVE_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox"]["run_id"]==OLD_RUN and r["sandbox"]["observed_count"]==1 and r["fresh"]["run_id"]==r["run_id"] and r["fresh"]["runner"]==r["runner"] and r["fresh"]["boot"]==r["boot"],"identity")
    need(r["distinct_sibling_branches"] is True and r["independent_tamper_refusals"] is True and r["prior_archives_reaudited"]==29 and r["independent_raw_workers"]==8 and r["semantic_members_checked"]==848 and r["model_posteriors_checked"]==24 and r["future_forecasts_checked"]==128 and r["old_failure_training_rows"]==0 and r["prior_hold_retained"] is True,"independent_coverage")
    for t in (r,r["sandbox"],r["fresh"]):need(all(t[k]==v for k,v in FLAGS.items()) and t["cycle9_executed"] is False and t["global_action"]=="NO_CHANGE","no_authority")
    need(all(r["sandbox"][k]==r["fresh"][k] for k in ("initial_head","initial_checkpoint_digest","all_forecasts_digest","target_forecast_digest","protocol_digest")) and r["sandbox"]["next_head"]!=r["fresh"]["next_head"],"siblings")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r51-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");r=final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R51_EPISTEMIC_NATIVE_INDEPENDENT_PASS" if ok else "R51_EPISTEMIC_NATIVE_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
