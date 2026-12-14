"""R51: conditional model learning from one prospective Native cluster.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Research candidate; no historical promotion, dispatch, calibration or activation.
"""
import hashlib,json,math
from fractions import Fraction as Q
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R51-core:"+label)
def dig(x):
    return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def posterior(ps,w,k):
    need(type(k) is int and 0<=k<3 and len(ps)==len(w)==4,"domain")
    need(all(x>0 for x in w) and sum(w,Q())==1 and all(len(p)==3 and all(x>0 for x in p) and sum(p,Q())==1 for p in ps),"distribution")
    z=sum((a*p[k] for a,p in zip(w,ps,strict=True)),Q())
    q=tuple(a*p[k]/z for a,p in zip(w,ps,strict=True))
    need(z>0 and sum(q,Q())==1,"posterior")
    kl=math.fsum(float(a)*math.log(float(a/b)) for a,b in zip(q,w,strict=True))
    need(kl>=-2e-12,"kl")
    return z,q,max(0.,kl)
def update(plan,row,checkpoint,all_forecasts,packet,c,m,o,a50):
    need(plan["memory_head"]==checkpoint["head"] and plan["cycle"]==8 and checkpoint["cycle"]==8 and checkpoint["unique_runner_clusters"]==17,"parent")
    need(row["cycle"]==8 and row["eligible_from"]==9 and row["source"]=="R51_EPISTEMIC_SCOPED_TRIAL" and row["semantic_exact"] is True and row["resource_checks_passed"] is True and row["full_coverage"] is False,"row")
    need(row["profile"]=="COMPACT_TRIAL" and row["mode"]=="normal" and row["allocation"]==plan["protocol"]["allocation"] and row["plan_digest"]==dig(plan),"scope")
    rs=checkpoint["records"]
    for field in ("boot","runner","evidence_sha256","run_id"):
        need(row[field] not in {z["row"].get(field) for z in rs},"duplicate:"+field)
    need(len(rs)==17 and len({z["row"]["boot"] for z in rs})==17,"history")
    need(set(row["pairs"])=={"normal-1","normal-2"},"pairs")
    for p in row["pairs"].values():
        x,y=p["baseline_cpu_usec"],p["candidate_cpu_usec"]
        need(type(x) is int and type(y) is int and 0<x<=180000000 and 0<y<=180000000 and p["pass_margin"] is (100*y<=95*x),"margin")
    k=m.count(dict(row=row),"normal")
    event=dict(row=row,parent_head=checkpoint["head"],plan_digest=dig(plan),admission="R51_RAW_PENDING_FINAL",final_ci_certified=False,**FLAGS)
    pending=dict(row=row,admission=event["admission"],provenance_digest=dig(event))
    rec=m.canonical(rs+[pending])
    body=dict(schema="r51-branch-checkpoint-v1",parent_head=checkpoint["head"],parent_checkpoint_digest=dig(checkpoint),cycle=9,event_digest=dig(event),records=rec,unique_runner_clusters=18,view_cluster_counts=dict(zip(VIEWS,(18,16,15,14),strict=True)),**FLAGS)
    nxt=dict(body,head=dig(body))
    old={(f["view"],f["profile"],f["mode"],f["model"]):f for f in all_forecasts}
    need(len(old)==64 and dig(all_forecasts)==plan["all_forecasts_digest"],"frozen_forecasts")
    cells={(s["view"],s["dirichlet_family_prior"]):s for s in plan["scenarios"]}
    need(len(cells)==12 and set(cells)=={(v,str(pi)) for v in VIEWS for pi in PRIORS},"cells")
    updates=[];scores=[];future=[];weights={}
    for v in VIEWS:
        original=c.admitted(rs,v)
        admitted=original+([pending] if v=="ALL_RAW" else [])
        need(len(admitted)==nxt["view_cluster_counts"][v],"qualification")
        ff=[old[v,"COMPACT_TRIAL","normal",model] for model in MODELS]
        ps=[tuple(Q(x) for x in f["outcome_probabilities"]) for f in ff]
        for f in ff:
            p=o.verify_prediction({key:value for key,value in f.items() if key!="view"},o.prediction(packet,original,8,"ALL_RAW",f["model"],"COMPACT_TRIAL","normal"))
            scores.append(dict(view=v,model=f["model"],forecast_digest=dig(f),outcome=k,brier=str(sum((a-int(i==k))**2 for i,a in enumerate(p)))))
        for pi in PRIORS:
            s=cells[v,str(pi)];w=((1-pi)/3,)*3+(pi,)
            z,q,kl=posterior(ps,w,k)
            marginal,post,mi=a50.joint_model(ps,w)
            saved=s["model_information"]
            need(z==marginal[k] and q==post[k] and list(map(str,q))==saved["posterior_by_outcome"][k] and str(z)==saved["mixture"][k] and list(map(str,w))==saved["prior"],"independent_frozen_bayes")
            need(list(map(str,(sum(q[:3],Q()),q[3])))==s["family_information"]["posterior_by_outcome"][k],"family_posterior")
            applied=q if v=="ALL_RAW" else w
            weights[v,str(pi)]=applied
            updates.append(dict(view=v,dirichlet_family_prior=str(pi),prior=list(map(str,w)),conditional_posterior=list(map(str,q)),eligible_cycle9_weights=list(map(str,applied)),likelihood=str(z),realized_kl_nats=round(kl,15),expected_information_nats=mi,entropy_change_nats=round(-sum(float(a)*math.log(float(a)) for a in q)+sum(float(a)*math.log(float(a)) for a in w),15),pending_applied=(v=="ALL_RAW")))
        for profile in m.PROFILES:
            for mode in m.MODES:
                tr=[z for z in m.canonical(admitted) if m.local(z,profile,mode) and z["row"]["cycle"]<9 and z["row"]["eligible_from"]<=9]
                for model in MODELS:
                    f=old[v,profile,mode,model]
                    n=dict(view=v,**m.predict(model,tr,9,profile,mode,packet["demand"]))
                    o.verify_prediction({key:value for key,value in n.items() if key!="view"},o.prediction(packet,admitted,9,"ALL_RAW",model,profile,mode))
                    changed=v=="ALL_RAW" and (profile,mode)==("COMPACT_TRIAL","normal")
                    need(n["training_count"]==f["training_count"]+int(changed),"once_only")
                    need(n["training_ids"]==f["training_ids"]+([row["evidence_sha256"]] if changed else []),"training_identity")
                    if not changed:
                        need({key:value for key,value in n.items() if key!="cycle"}=={key:value for key,value in f.items() if key!="cycle"},"untouched_context")
                    else:
                        op,np=f["posterior"],n["posterior"]
                        if model==MODELS[3]:
                            alpha=op["alpha"].copy();alpha[k]+=1
                            need(np["alpha"]==alpha,"dirichlet_once")
                        else:
                            h=Q(op["high_latent_weight"]);rho=Q(op["rho"])
                            a,b=m.likelihood(Q(4,5),rho),m.likelihood(Q(1,5),rho)
                            need(Q(np["high_latent_weight"])==h*a[k]/(h*a[k]+(1-h)*b[k]),"latent_once")
                    future.append(n)
    need(len(updates)==12 and len(scores)==16 and len(future)==64,"coverage")
    # Transferring weights to other contexts is explicitly conditional research.
    idx={(f["view"],f["profile"],f["mode"],f["model"]):f for f in future}
    options=[]
    for profile in m.PROFILES:
        for mode in m.MODES:
            scenarios=[]
            for v in VIEWS:
                fs=[idx[v,profile,mode,model] for model in MODELS]
                ps=[tuple(Q(x) for x in f["outcome_probabilities"]) for f in fs]
                for pi in PRIORS:
                    w=weights[v,str(pi)];marg,_,mi=a50.joint_model(ps,w)
                    cost=Q(fs[0]["expected_cpu_usec"])
                    need(cost>0 and all(Q(f["expected_cpu_usec"])==cost for f in fs),"cost")
                    scenarios.append(dict(view=v,prior=str(pi),mixture=list(map(str,marg)),information_nats=mi,information_per_cpu_second=mi/(float(cost)/1e6),conditional_weighted_efe=math.fsum(float(a)*f["diagnostic_efe"] for a,f in zip(w,fs,strict=True))))
            options.append(dict(profile=profile,mode=mode,scenarios=scenarios,worst_information=min(s["information_nats"] for s in scenarios),worst_information_per_cpu_second=min(s["information_per_cpu_second"] for s in scenarios),worst_conditional_weighted_efe=max(s["conditional_weighted_efe"] for s in scenarios)))
    info=sorted(options,key=lambda x:-x["worst_information_per_cpu_second"])
    winner=dict(profile=info[0]["profile"],mode=info[0]["mode"]) if info[0]["worst_information_per_cpu_second"]-info[1]["worst_information_per_cpu_second"]>2e-15 else None
    next_plan=dict(cycle=9,forecast_candidates=future,options=options,epistemic_shadow_preference=winner,preference_scope="CONDITIONAL_RESEARCH_ONLY",dispatch_decision="HOLD_PENDING_FINAL_AND_INDEPENDENT_REVIEW",global_action="NO_CHANGE",cycle9_executed=False,**FLAGS)
    result=dict(status="R51_CYCLE8_CONDITIONAL_LEARNING",memory_head=checkpoint["head"],next_head=nxt["head"],observed_count=k,model_updates=updates,prospective_scores=scores,raw_clusters_added=1,inner_adapter_clusters_added=0,unique_runner_clusters=18,forecasts_checked=64,model_posteriors_checked=12,cycle8_executed=True,cycle9_executed=False,prior_r49_hold_retained=True,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
    return event,nxt,next_plan,result
