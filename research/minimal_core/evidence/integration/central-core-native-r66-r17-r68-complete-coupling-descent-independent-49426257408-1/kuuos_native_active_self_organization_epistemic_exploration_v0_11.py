"""R50: epistemic experiment proposal under qualified model disagreement.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No calibrated model probabilities, no new observation, no dispatch authority.
"""
import hashlib,json,math
from fractions import Fraction as Q
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
PROFILES=("R39_WIDE","COMPACT_TRIAL");MODES=("normal","optimized")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
JOIN="ad1967e68805e000aa3dcb70fa6bf19a0522d1a89c8d8f03bd3064fb1bd23fd7"
FORECAST="1fe551595b30763e3b20f7e044240820b6c164e524d0dbce08467da919ab71ce"
CERTS=["8488c03fdcbad8590da9778c374de74d91108e14","5be95c7cffd6b21967e3ffb60ae33ba508e2dccb"]
CFG=dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R50-epistemic:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def dist(p):return len(p)>0 and all(x>0 for x in p) and sum(p,Q())==1
def h(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
def weighted(ps,w):
    need(dist(w) and len(ps)==len(w) and all(dist(p) and len(p)==3 for p in ps),"distribution")
    return tuple(sum((a*p[k] for a,p in zip(w,ps,strict=True)),Q()) for k in range(3))
def information(ps,w):
    mix=weighted(ps,w)
    post=[tuple(a*p[k]/mix[k] for a,p in zip(w,ps,strict=True)) for k in range(3)]
    need(all(dist(p) for p in post),"posterior_normalized")
    need(tuple(sum((mix[k]*post[k][i] for k in range(3)),Q()) for i in range(len(w)))==tuple(w),"posterior_martingale")
    # Entropy reduction in observation space; distinct from within-model EFE.
    mi=h(mix)-math.fsum(float(a)*h(p) for a,p in zip(w,ps,strict=True))
    # Independent numerical identity via expected KL in hypothesis space.
    alt=math.fsum(float(mix[k])*math.fsum(float(b)*math.log(float(b/a)) for a,b in zip(w,post[k],strict=True)) for k in range(3))
    need(-2e-12<=mi<=min(h(w),h(mix))+2e-12 and abs(mi-alt)<=2e-12,"information_identity")
    return dict(mixture=[str(v) for v in mix],posterior_by_outcome=[[str(v) for v in p] for p in post],prior=[str(v) for v in w],information_nats=round(max(0.,mi),15),expected_kl_nats=round(max(0.,alt),15))
def proposal(inp):
    z=inp["qualified_report"];s=z["checkpoint"];r=z["comparison"]
    need(inp["schema"]=="r50-epistemic-input-v1" and inp["all_prior_archive_count"]==25 and inp["r49_final_receipt_blobs"]==CERTS,"input_scope")
    need(s["head"]==JOIN and s["cycle"]==r["cycle"]==8 and s["unique_runner_clusters"]==17 and r["checkpoint_digest"]==digest(s) and r["memory_head"]==JOIN and r["view_cluster_counts"]==dict(zip(VIEWS,(17,16,15,14),strict=True)),"checkpoint")
    need(r["dispatch_decision"]=="HOLD_MODEL_PREFERENCE_DISAGREEMENT" and r["model_preferences_agree"] is False and r["shadow_candidate"]==MODELS[3] and r["global_action"]=="NO_CHANGE" and r["model_calibrated"] is False and r["cycle8_executed"] is False and r["adoption"] is False,"inherited_hold")
    fs=r["cycle8_forecasts"]
    need(len(fs)==64 and digest(fs)==FORECAST,"forecast_pin")
    idx={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs}
    need(len(idx)==64 and set(idx)=={(v,p,m,k) for v in VIEWS for p in PROFILES for m in MODES for k in MODELS},"forecast_domain")
    scenarios=[];options=[]
    for profile in PROFILES:
        for mode in MODES:
            cells=[]
            for v in VIEWS:
                ff=[idx[v,profile,mode,k] for k in MODELS];ps=[tuple(Q(x) for x in f["outcome_probabilities"]) for f in ff]
                need(all(dist(p) and len(p)==3 for p in ps) and all(f["cycle"]==8 for f in ff),"model_distribution")
                costs={Q(f["expected_cpu_usec"]) for f in ff};counts={f["training_count"] for f in ff}
                need(len(costs)==len(counts)==1 and all(f["training_ids"]==ff[0]["training_ids"] and f["allocation"]==ff[0]["allocation"] for f in ff),"matched_scope")
                cost=next(iter(costs));count=next(iter(counts));need(0<cost<=720000000,"aggregate_cpu_scope")
                family=(weighted(ps[:3],(Q(1,3),)*3),ps[3])
                for pi in PRIORS:
                    w=((1-pi)/3,)*3+(pi,);fw=(1-pi,pi)
                    model=information(ps,w);coarse=information(family,fw)
                    pairs=[information((p,ps[3]),fw) for p in ps[:3]]
                    need(coarse["mixture"]==model["mixture"] and all(Q(a[0])==sum((Q(x) for x in b[:3]),Q()) and Q(a[1])==Q(b[3]) for a,b in zip(coarse["posterior_by_outcome"],model["posterior_by_outcome"],strict=True)),"coarse_posterior")
                    need(coarse["information_nats"]<=model["information_nats"]+2e-12,"coarse_information")
                    # CPU is an observed historical mean for all four workers, not a per-worker budget.
                    cpu_s=float(cost)/1e6
                    row=dict(view=v,profile=profile,mode=mode,dirichlet_family_prior=str(pi),training_count=count,expected_four_worker_cpu_usec=str(cost),forecast_digests=[digest(f) for f in ff],family_information=coarse,model_information=model,pair_information=pairs,minimum_pair_information_nats=min(p["information_nats"] for p in pairs),family_information_per_cpu_second=round(coarse["information_nats"]/cpu_s,15))
                    cells.append(row);scenarios.append(row)
            half=[r for r in cells if r["dirichlet_family_prior"]=="1/2"]
            options.append(dict(profile=profile,mode=mode,allocation=idx[VIEWS[0],profile,mode,MODELS[0]]["allocation"],training_count_range=[min(c["training_count"] for c in cells),max(c["training_count"] for c in cells)],max_expected_four_worker_cpu_usec=str(max(Q(c["expected_four_worker_cpu_usec"]) for c in cells)),worst_family_information_nats=min(c["family_information"]["information_nats"] for c in cells),worst_model_information_nats=min(c["model_information"]["information_nats"] for c in cells),worst_pair_information_nats=min(c["minimum_pair_information_nats"] for c in cells),worst_family_information_per_cpu_second=min(c["family_information_per_cpu_second"] for c in cells),equal_family_prior_worst_information_nats=min(c["family_information"]["information_nats"] for c in half),equal_family_prior_worst_information_per_cpu_second=min(c["family_information_per_cpu_second"] for c in half),existing_scoped_executor_supported=(profile,mode)==("COMPACT_TRIAL","normal")))
    need(len(scenarios)==48 and len(options)==4,"scenario_domain")
    metrics=("worst_family_information_nats","worst_model_information_nats","worst_pair_information_nats","worst_family_information_per_cpu_second")
    winners={}
    for k in metrics:
        ordered=sorted(options,key=lambda o:o[k],reverse=True)
        eps=2e-12 if "per_cpu" not in k else 2e-14
        winners[k]=dict(profile=ordered[0]["profile"],mode=ordered[0]["mode"],gap=round(ordered[0][k]-ordered[1][k],15)) if ordered[0][k]-ordered[1][k]>eps else None
    chosen={(v["profile"],v["mode"]) for v in winners.values() if v is not None}
    agree=len(chosen)==1 and all(v is not None for v in winners.values())
    selected=next((o for o in options if agree and (o["profile"],o["mode"]) in chosen),None)
    supported=selected is not None and selected["existing_scoped_executor_supported"]
    protocol=inp["prior_scoped_protocol"]
    need(protocol==dict(action="FIXED_RESEARCH_DIAGNOSTIC",profile="COMPACT_TRIAL",mode="normal",allocation=CFG,pairs=2,worker_trials=4,model_choice_not_dispatch_authority=True,preexisting_executor_required=True),"executor_protocol")
    target=[f for f in fs if supported and (f["profile"],f["mode"])==(selected["profile"],selected["mode"])]
    need(not supported or len(target)==16,"target_scope")
    return dict(schema="r50-epistemic-proposal-v1",status="R50_CONDITIONAL_EPISTEMIC_COMPARISON",cycle=8,root=ROOT,memory_head=JOIN,checkpoint_digest=digest(s),certified_r49_forecast_digest=FORECAST,certified_r49_receipt_blobs=CERTS,prior_r49_dispatch_decision=r["dispatch_decision"],prior_weights="RESEARCH_SENSITIVITY_NOT_CALIBRATED_MODEL_PROBABILITIES",dirichlet_family_priors=[str(p) for p in PRIORS],inherited_family_conditional_weights=["1/3"]*3,all_hypotheses_information_distinct_from_within_model_efe=True,scenarios=scenarios,options=options,metric_winners=winners,robust_preference_agreement=agree,selected_epistemic_proposal=selected,selected_executor_compatible=supported,frozen_target_forecasts=target,proposed_protocol=protocol if supported else None,proposed_protocol_status="HOLD_INDEPENDENT_CERTIFICATION_AND_FUTURE_EXECUTION_GATE",no_change_reference=dict(information_nats=0,worker_trials=0,information_per_cpu_second=None),no_change_not_production_dispatch_override=True,expected_cpu_scope="SUM_FOUR_WORKERS_HISTORICAL_MEAN_NOT_PER_WORKER_OR_WALL_LIMIT",new_native_worker_trials=0,prospective_outcomes_observed=0,model_weights_updated=False,cycle8_executed=False,execution_policy_changed=False,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
