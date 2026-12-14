"""R50 independent joint-probability and epistemic experiment audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of R50 candidate runtime or executor. All model weights are sensitivity
assumptions, not calibrated probabilities. A research proposal is not authority.
"""
import hashlib,importlib.util,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
DIR="research/minimal_core/evidence/integration/"
OLD_DIR=DIR+"central-core-native-r66-r17-r50-epistemic-exploration-49236489576-1"
LIVE_DIR=DIR+"central-core-native-r66-r17-r49-qualified-predictive-model-selection-independent-49235579671-1"
OLD_RUN=49236489576;OLD_HEAD="95197fd632f7899ab6ace71ea91d873ba7937439"
OLD_RUNNER="GitHub Actions 1000449644";OLD_BOOT="780844a1-b298-4f96-980d-66b231ecd103"
OLD_ZIP="2cdbf09e63cc906dea8ab63d65f1fd4fc1405983866ea7f4e8fcb9d2bead1c62"
INPUT_SHA="7733a76d33d4cce3457221c701216cb85ad6696151bae74d422e2fd36a509310"
REPORT_SHA="4dfe3de3391b8267dd6c3e3c9fb31c641ce0497d6808db9078bae004ab37d533"
JOIN="ad1967e68805e000aa3dcb70fa6bf19a0522d1a89c8d8f03bd3064fb1bd23fd7"
FORECAST="1fe551595b30763e3b20f7e044240820b6c164e524d0dbce08467da919ab71ce"
CERTS=["8488c03fdcbad8590da9778c374de74d91108e14","5be95c7cffd6b21967e3ffb60ae33ba508e2dccb"]
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
PROFILES=("R39_WIDE","COMPACT_TRIAL");MODES=("normal","optimized")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
CFG=dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382)
PROTOCOL=dict(action="FIXED_RESEARCH_DIAGNOSTIC",profile="COMPACT_TRIAL",mode="normal",allocation=CFG,pairs=2,worker_trials=4,model_choice_not_dispatch_authority=True,preexisting_executor_required=True)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R50-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def close(a,b,tol,label):
    need(type(a) in (int,float) and math.isfinite(a) and math.isfinite(b) and abs(a-b)<=tol,label)
def audit49():
    p=HERE.with_name("r66_r17_r49_qualified_predictive_model_selection_independent.py");need(blob(p.read_bytes())=="f550cb51ca8b168af77263cfd2e4b5026a2b1749","parent_oracle")
    s=importlib.util.spec_from_file_location("r50_independent_a49",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def parent_data(paths,out):
    need(len(paths)==14,"parent_archives")
    a=audit49();q,o,x=a.parent_data(paths[:12],out)
    b,r=a.archive_check(q,paths[12],out);need(json.loads(b)==x==read(out/"r49-input.json") and b==(out/"r49-input.json").read_bytes() and r==(out/"r49-normal.json").read_bytes(),"parent_input_report")
    old=a.check_report(x,json.loads(r),o)
    z=paths[13];h="dcc81d07c856441056a67b380ed05700be22cf267e393647682c598b0ee5a26b"
    pre=q.archive(z,255929,104,h,"41f7162fd7edf3b39de32715ed36f2e1f1496260")
    fp=REPO/(LIVE_DIR+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");aa=read(ap)
    need(blob(fp.read_bytes())==CERTS[1] and fr["status"]=="R49_QUALIFIED_MODEL_INDEPENDENT_PASS" and fr["run_id"]=="49235579671" and fr["tested_head"]=="6fa035146e47a57a43ca9c25fc6fb609835b0178" and fr["artifact_id"]=="16727600491" and fr["artifact_digest"]==h and fr["evidence_commit"]=="5d12d66e01b4b6981aea058a7405bf0eab95207e" and fr["evidence_tree"]=="afcb3506ce1ec37403f045f2a65d82d0cfff1c92" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    need(blob(ap.read_bytes())=="cabfa58bdccadc230d0b345b7fb73cb6ad751be4" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"parent_audit")
    api=read(out/"49235579671-run.json");need(api["id"]==49235579671 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    with zipfile.ZipFile(z) as f:
        ib=f.read("independent-result.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        ir=a.final_gate(pre,ib,aa,fr["steps"],scope)
        need(blob(ib)=="ffb7c92261b759e1050966c5c799cb1441bb55db" and sha(ib)==fr["independent_result_sha256"] and ir["sandbox"]==ir["fresh"]==old and f.read("r49-input.json")==b and f.read("r49-normal.json")==f.read("r49-optimized.json")==r,"parent_rederived")
    with zipfile.ZipFile(paths[9]) as f:proto=json.loads(f.read("r48-frozen-plan.json"))["protocol"]
    need(proto==PROTOCOL and all(y["summary"]["protocol_digest"]==dig(proto) for y in x["branches"]),"prior_protocol")
    p=dict(schema="r50-epistemic-input-v1",qualified_report=json.loads(r),r49_input_sha256=sha(b),r49_report_sha256=sha(r),r49_independent_result_sha256=sha(ib),r49_final_receipt_blobs=CERTS,prior_scoped_protocol=proto,all_prior_archive_count=25)
    return q,p
def positive_distribution(x):
    need(len(x)>0 and all(v>0 for v in x) and sum(x,Q())==1,"positive_distribution")
def joint_model(ps,w):
    positive_distribution(w);need(len(ps)==len(w) and all(len(p)==3 for p in ps),"joint_domain")
    for p in ps:positive_distribution(p)
    j=[[a*b for b in p] for a,p in zip(w,ps,strict=True)]
    marginal=tuple(sum((row[k] for row in j),Q()) for k in range(3));positive_distribution(marginal)
    posterior=[tuple(row[k]/marginal[k] for row in j) for k in range(3)]
    for p in posterior:positive_distribution(p)
    need(tuple(sum((marginal[k]*posterior[k][i] for k in range(3)),Q()) for i in range(len(w)))==tuple(w),"exact_total_probability")
    mi=math.fsum(float(v)*math.log(float(v/(w[i]*marginal[k]))) for i,row in enumerate(j) for k,v in enumerate(row))
    # Entropy of hypothesis before/after observation, rather than observation entropy.
    def ent(p):return -math.fsum(float(a)*math.log(float(a)) for a in p)
    reduction=ent(w)-math.fsum(float(a)*ent(p) for a,p in zip(marginal,posterior,strict=True))
    need(-2e-12<=mi<=min(ent(w),ent(marginal))+2e-12 and abs(mi-reduction)<=2e-12,"entropy_identity")
    return marginal,posterior,max(0.,mi)
def verify_information(ps,w,s):
    marg,post,mi=joint_model(ps,w)
    need(set(s)=={"mixture","posterior_by_outcome","prior","information_nats","expected_kl_nats"} and s["mixture"]==list(map(str,marg)) and s["posterior_by_outcome"]==[list(map(str,p)) for p in post] and s["prior"]==list(map(str,w)),"exact_distribution")
    close(s["information_nats"],mi,2e-12,"direct_joint_mi");close(s["expected_kl_nats"],mi,2e-12,"expected_kl")
    return mi,post,marg
def check_report(inp,r):
    z=inp["qualified_report"];s=z["checkpoint"];prior=z["comparison"];fs=prior["cycle8_forecasts"]
    need(inp["schema"]=="r50-epistemic-input-v1" and inp["all_prior_archive_count"]==25 and inp["r49_final_receipt_blobs"]==CERTS and inp["prior_scoped_protocol"]==PROTOCOL,"input")
    need(s["head"]==JOIN and s["cycle"]==prior["cycle"]==8 and s["unique_runner_clusters"]==17 and prior["checkpoint_digest"]==dig(s) and prior["view_cluster_counts"]==dict(zip(VIEWS,(17,16,15,14),strict=True)),"checkpoint")
    need(prior["dispatch_decision"]=="HOLD_MODEL_PREFERENCE_DISAGREEMENT" and prior["model_preferences_agree"] is False and prior["shadow_candidate"]==MODELS[3] and prior["global_action"]=="NO_CHANGE" and all(prior[k] is False for k in ("model_calibrated","adoption","cycle8_executed","authority")),"parent_hold")
    need(len(fs)==64 and dig(fs)==FORECAST,"forecast_pin")
    idx={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs}
    need(len(idx)==64 and set(idx)=={(v,p,m,k) for v in VIEWS for p in PROFILES for m in MODES for k in MODELS},"forecast_domain")
    it=iter(r["scenarios"]);opts=[];numbers=[];checks=0;post_checks=0
    for profile in PROFILES:
        for mode in MODES:
            cells=[];verified=[]
            for v in VIEWS:
                ff=[idx[v,profile,mode,k] for k in MODELS]
                ps=[tuple(Q(t) for t in f["outcome_probabilities"]) for f in ff]
                cost=Q(ff[0]["expected_cpu_usec"]);count=ff[0]["training_count"]
                need(0<cost<=720000000 and all(f["cycle"]==8 and Q(f["expected_cpu_usec"])==cost and f["training_count"]==count and f["training_ids"]==ff[0]["training_ids"] and f["allocation"]==ff[0]["allocation"] for f in ff),"common_cost_context")
                fam=(tuple(sum((q[k] for q in ps[:3]),Q())/3 for k in range(3)),ps[3])
                for pi in PRIORS:
                    c=next(it);fw=(1-pi,pi);mw=((1-pi)/3,)*3+(pi,)
                    mi,mp,mm=verify_information(ps,mw,c["model_information"])
                    fi,fp,fm=verify_information(fam,fw,c["family_information"])
                    need(mm==fm and all((sum(p[:3],Q()),p[3])==f for p,f in zip(mp,fp,strict=True)) and fi<=mi+2e-12,"coarse_grain")
                    pairs=[verify_information((p,ps[3]),fw,t)[0] for p,t in zip(ps[:3],c["pair_information"],strict=True)]
                    need(len(pairs)==3,"pair_domain");checks+=5;post_checks+=15
                    exact=dict(view=v,profile=profile,mode=mode,dirichlet_family_prior=str(pi),training_count=count,expected_four_worker_cpu_usec=str(cost),forecast_digests=[dig(f) for f in ff],family_information=c["family_information"],model_information=c["model_information"],pair_information=c["pair_information"],minimum_pair_information_nats=min(t["information_nats"] for t in c["pair_information"]),family_information_per_cpu_second=c["family_information_per_cpu_second"])
                    need(c==exact,"scenario_fields")
                    close(c["minimum_pair_information_nats"],min(pairs),2e-12,"pair_min")
                    rate=fi/(float(cost)/1e6);close(c["family_information_per_cpu_second"],rate,2e-15,"cpu_information")
                    cells.append(c);verified.append((fi,mi,min(pairs),rate))
            half=[c for c in cells if c["dirichlet_family_prior"]=="1/2"]
            opts.append(dict(profile=profile,mode=mode,allocation=idx[VIEWS[0],profile,mode,MODELS[0]]["allocation"],training_count_range=[min(c["training_count"] for c in cells),max(c["training_count"] for c in cells)],max_expected_four_worker_cpu_usec=str(max(Q(c["expected_four_worker_cpu_usec"]) for c in cells)),worst_family_information_nats=min(c["family_information"]["information_nats"] for c in cells),worst_model_information_nats=min(c["model_information"]["information_nats"] for c in cells),worst_pair_information_nats=min(c["minimum_pair_information_nats"] for c in cells),worst_family_information_per_cpu_second=min(c["family_information_per_cpu_second"] for c in cells),equal_family_prior_worst_information_nats=min(c["family_information"]["information_nats"] for c in half),equal_family_prior_worst_information_per_cpu_second=min(c["family_information_per_cpu_second"] for c in half),existing_scoped_executor_supported=(profile,mode)==("COMPACT_TRIAL","normal")))
            numbers.append(tuple(min(t[i] for t in verified) for i in range(4)))
    need(next(it,None) is None and len(r["scenarios"])==48 and len(opts)==4 and checks==240 and post_checks==720 and r["options"]==opts,"scenario_coverage")
    metrics=("worst_family_information_nats","worst_model_information_nats","worst_pair_information_nats","worst_family_information_per_cpu_second");winners={}
    for i,k in enumerate(metrics):
        order=sorted(range(4),key=lambda j:numbers[j][i],reverse=True)
        j,l=order[:2];eps=2e-12 if i<3 else 2e-14
        need(numbers[j][i]-numbers[l][i]>eps and (opts[j]["profile"],opts[j]["mode"])==("COMPACT_TRIAL","normal"),"robust_rank")
        saved=sorted(opts,key=lambda x:x[k],reverse=True);need(saved[0]==opts[j],"rounded_rank")
        gap=round(saved[0][k]-saved[1][k],15)
        close(gap,numbers[j][i]-numbers[l][i],eps,"ranking_gap")
        winners[k]=dict(profile=opts[j]["profile"],mode=opts[j]["mode"],gap=gap)
    selected=next(o for o in opts if o["profile"]=="COMPACT_TRIAL" and o["mode"]=="normal")
    target=[f for f in fs if (f["profile"],f["mode"])==("COMPACT_TRIAL","normal")]
    need(len(target)==16 and selected["allocation"]==CFG and selected["existing_scoped_executor_supported"] is True,"proposal_scope")
    marg,post,zero=joint_model([(Q(1,3),)*3]*4,(Q(1,4),)*4)
    need(zero<=2e-12 and post==[(Q(1,4),)*4]*3,"identical_zero_information")
    for ps,w in ((((Q(1),Q(0),Q(0)),(Q(1,3),)*3),(Q(1,2),)*2),(((Q(1,3),)*3,)*2,(Q(1,2),Q(1,3)))):
        try:joint_model(ps,w)
        except ValueError:pass
        else:need(False,"invalid_distribution_admitted")
    expected=dict(schema="r50-epistemic-proposal-v1",status="R50_CONDITIONAL_EPISTEMIC_COMPARISON",cycle=8,root=ROOT,memory_head=JOIN,checkpoint_digest=dig(s),certified_r49_forecast_digest=FORECAST,certified_r49_receipt_blobs=CERTS,prior_r49_dispatch_decision=prior["dispatch_decision"],prior_weights="RESEARCH_SENSITIVITY_NOT_CALIBRATED_MODEL_PROBABILITIES",dirichlet_family_priors=[str(p) for p in PRIORS],inherited_family_conditional_weights=["1/3"]*3,all_hypotheses_information_distinct_from_within_model_efe=True,scenarios=r["scenarios"],options=opts,metric_winners=winners,robust_preference_agreement=True,selected_epistemic_proposal=selected,selected_executor_compatible=True,frozen_target_forecasts=target,proposed_protocol=PROTOCOL,proposed_protocol_status="HOLD_INDEPENDENT_CERTIFICATION_AND_FUTURE_EXECUTION_GATE",no_change_reference=dict(information_nats=0,worker_trials=0,information_per_cpu_second=None),no_change_not_production_dispatch_override=True,expected_cpu_scope="SUM_FOUR_WORKERS_HISTORICAL_MEAN_NOT_PER_WORKER_OR_WALL_LIMIT",new_native_worker_trials=0,prospective_outcomes_observed=0,model_weights_updated=False,cycle8_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",independent_joint_information_checks=240,conditional_posterior_outcomes_checked=720,identical_models_zero_information=True,refusals=dict(false_adoption=True,invalid_prior=True,invalid_probability=True,modified_forecast=True),**FLAGS)
    need(r==expected,"full_report")
    return dict(scenarios_checked=48,information_checks=checks,posterior_outcomes_checked=post_checks,exact_posterior_martingale=True,identical_models_zero_information=True,invalid_probability_and_prior_refused=True,robust_metric_winners=winners,selected_profile=selected["profile"],selected_mode=selected["mode"],scenario_digest=dig(r["scenarios"]),options_digest=dig(opts),target_forecast_digest=dig(target),protocol_digest=dig(PROTOCOL),independent_joint_entropy_identity=True,information_tolerance=2e-12,cpu_rate_tolerance=2e-15,prior_weight_scope="CONDITIONAL_SENSITIVITY_ONLY")
def historical(q,z,out):
    pre=q.archive(z,290589,108,OLD_ZIP,"dcfa147b170cdee8042b7eb1c8f11f93b5969fc6")
    fp=REPO/(OLD_DIR+"-final-audit/receipt.json");fr=read(fp);ap=fp.with_name("final-zip-audit.json");a=read(ap)
    need(blob(fp.read_bytes())=="3c852c16ba19e22da48136a533cb23c120881cfc" and fr["status"]=="R50_EPISTEMIC_SANDBOX_PASS" and fr["run_id"]==str(OLD_RUN) and fr["tested_head"]==OLD_HEAD and fr["runner"]==OLD_RUNNER and fr["artifact_id"]=="16727627770" and fr["artifact_digest"]==OLD_ZIP and fr["evidence_commit"]=="313574626430b74f8f1444e4a73cbf96e1c98aa2" and fr["evidence_tree"]=="26f59b2d28b691796c0c0af7d14186d88d53cada" and fr["independent_runner_certified"] is False and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success"),"sandbox_final")
    need(pre["status"]=="R50_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success") and pre["run_id"]==str(OLD_RUN) and pre["runner"]==OLD_RUNNER and pre["tested_head"]==OLD_HEAD and pre["observed_main"]==fr["observed_main"]==MAIN and pre["new_worker_trials"]==0,"sandbox_pre")
    need(blob(ap.read_bytes())=="dae8f822a4102eea138f23c183ce5b92277f2a39" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"sandbox_audit")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==fr["evidence_commit"] and a["git_subtree"]==fr["evidence_tree"] and a["zip_sha256"]==OLD_ZIP and a["exact_member_count"]==108,"sandbox_zip")
    api=read(out/"49236489576-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    with zipfile.ZipFile(z) as f:
        b=f.read("r50-input.json");c=f.read("r50-normal.json");x=json.loads(f.read("r48-input.json"))
        need(sha(b)==INPUT_SHA and sha(c)==REPORT_SHA and c==f.read("r50-optimized.json") and x["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and x["run_id"]==OLD_RUN,"sandbox_fixed")
    return b,c
def run(*args):
    *paths,z,out=args;q,p=parent_data(paths,out);b,c=historical(q,z,out)
    need(json.loads(b)==p==read(out/"r50-input.json"),"independent_parent")
    old=check_report(p,json.loads(c))
    newb=(out/"r50-input.json").read_bytes();newc=(out/"r50-normal.json").read_bytes()
    need(newb==b and newc==c and newc==(out/"r50-optimized.json").read_bytes(),"exact_fresh_replay")
    fresh=check_report(json.loads(newb),json.loads(newc));need(fresh==old,"independent_agreement")
    # Challenge the independent gate with actual altered saved inputs.
    bad=json.loads(b);bad["qualified_report"]["comparison"]["adoption"]=True
    changed=json.loads(b);changed["qualified_report"]["comparison"]["cycle8_forecasts"].pop()
    for label,x in (("false_adoption",bad),("missing_forecast",changed)):
        try:check_report(x,json.loads(c))
        except ValueError:pass
        else:need(False,label)
    x=read(out/"r48-input.json");run=os.environ["GITHUB_RUN_ID"];runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(x["identity"]==dict(boot=boot,runner=runner) and x["run_id"]==int(run) and int(run)!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"independent-result.json",dict(status="R50_INDEPENDENT_EPISTEMIC_PASS",sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT_SHA,report_sha256=REPORT_SHA,sandbox=old,fresh=fresh,prior_archives_reaudited=26,scenarios_checked=96,information_checks=480,posterior_outcomes_checked=1440,exact_posterior_martingale=True,robust_preference_agreement=True,selected_profile="COMPACT_TRIAL",selected_mode="normal",target_forecasts=16,independent_refusal_checks=True,prior_r49_hold_retained=True,new_native_worker_trials=0,prospective_outcomes_observed=0,model_weights_updated=False,cycle8_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in ("BIND","REPLAY","RESTORE","INDEPENDENT")}
    r=read(out/"independent-result.json") if (out/"independent-result.json").is_file() else None
    ok=all(v=="success" for v in steps.values()) and r is not None and r["status"]=="R50_INDEPENDENT_EPISTEMIC_PASS" and r["information_checks"]==480 and r["posterior_outcomes_checked"]==1440 and r["prior_r49_hold_retained"] is True and r["model_calibrated"] is False and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R50_INDEPENDENT_PREUPLOAD_PASS" if ok else "R50_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],new_worker_trials=0,independent_runner_certified=False,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,ib,a,steps,scope):
    need(steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["status"]=="R50_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict(BIND="success",REPLAY="success",RESTORE="success",INDEPENDENT="success") and pre["new_worker_trials"]==0 and pre["independent_runner_certified"] is False,"steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["files"]["independent-result.json"]==sha(ib),"scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip_binding")
    r=json.loads(ib)
    need(r["status"]=="R50_INDEPENDENT_EPISTEMIC_PASS" and r["run_id"]==scope["run_id"] and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT_SHA and r["report_sha256"]==REPORT_SHA and r["scenarios_checked"]==96 and r["information_checks"]==480 and r["posterior_outcomes_checked"]==1440 and r["target_forecasts"]==16,"independent_scope")
    need(all(r[k] is True for k in ("exact_posterior_martingale","robust_preference_agreement","independent_refusal_checks","prior_r49_hold_retained")) and (r["selected_profile"],r["selected_mode"])==("COMPACT_TRIAL","normal"),"epistemic_scope")
    need(all(r[k]==v for k,v in FLAGS.items()) and r["new_native_worker_trials"]==r["prospective_outcomes_observed"]==0 and all(r[k] is False for k in ("cycle8_executed","execution_policy_changed","model_weights_updated")) and r["global_action"]=="NO_CHANGE","no_authority")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        b=(d/"independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,b,a,steps,scope)
        for name,h0 in (("r50-input.json",INPUT_SHA),("r50-normal.json",REPORT_SHA),("r50-optimized.json",REPORT_SHA)):need(sha((d/name).read_bytes())==pre["files"][name]==h0,"persisted:"+name)
        for bb,aa in ((b+b" ",a),(b,dict(a,git_subtree="0"*40)),(b,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,bb,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper_accepted")
        h=sha(b);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R50_EPISTEMIC_INDEPENDENT_PASS" if ok else "R50_EPISTEMIC_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,new_worker_trials=0,model_calibrated=False,performance_certified=False,native_whole_cycle_executed=False,authority=False,adoption=False,production_activation=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:];p=[Path(v).resolve() for v in a]
    if op=="compare":run(*p)
    elif op=="preupload":preupload(*p)
    elif op=="final":final(*p)
    else:raise ValueError("command")
