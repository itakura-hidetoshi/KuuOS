"""R52: certified sibling join and dependence-sensitive epistemic learning.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
All shared-latent and independent-redraw likelihoods are conditional research models.
Neither distinct runners nor final receipts certify stochastic independence.
"""
import hashlib,json,math
from fractions import Fraction as Q
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
PROFILES=("R39_WIDE","COMPACT_TRIAL");MODES=("normal","optimized")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
JOIN="ad1967e68805e000aa3dcb70fa6bf19a0522d1a89c8d8f03bd3064fb1bd23fd7"
CERTS=("568e58f94830242aa796451a3e567398ce78f077","548b8db303a825b6b0f85c4b7496f09d64a0943c")
PINS=((49240469111,"0e66131c7cc3ad098365ce80c63b7f554bc33b041496dad0201063a5e186f666","7bb3ab4728c3a3bb5c8512ce27583cff040d4624934f1d9a77017015d29f4f47"),(49242635309,"d90f5be7272a6e6e5215530a4e28d252866a4126f8ef9337f13ffcf981fd4ff5","01f4491cd785a0a792c325fa07c00bf4bb2c49718f94856ea8ec6a7563852b69"))
def need(ok,label):
    if not ok:raise ValueError("R52-core:"+label)
def dig(x):
    return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def node(**x):return dict(x,head=dig(x))
def entropy(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
def likelihood(t,rho):
    return ((1-t)**2+rho*t*(1-t),2*(1-rho)*t*(1-t),t*t+rho*t*(1-t))
def pair_matrix(f,shared):
    p=tuple(Q(x) for x in f["outcome_probabilities"]);post=f["posterior"]
    need(len(p)==3 and sum(p,Q())==1 and all(x>0 for x in p),"marginal")
    if not shared:
        j=[[a*b for b in p] for a in p]
    elif f["model"]==MODELS[3]:
        a=tuple(Q(x) for x in post["alpha"]);n=sum(a,Q())
        need(len(a)==3 and tuple(x/n for x in a)==p,"dirichlet_prior")
        j=[[a[i]*(a[k]+int(i==k))/(n*(n+1)) for k in range(3)] for i in range(3)]
    else:
        w=Q(post["high_latent_weight"]);rho=Q(post["rho"])
        a,b=likelihood(Q(4,5),rho),likelihood(Q(1,5),rho)
        need(0<w<1 and tuple(w*x+(1-w)*y for x,y in zip(a,b,strict=True))==p,"latent_prior")
        j=[[w*a[i]*a[k]+(1-w)*b[i]*b[k] for k in range(3)] for i in range(3)]
    need(all(j[i][k]>0 and j[i][k]==j[k][i] for i in range(3) for k in range(3)) and tuple(sum(r,Q()) for r in j)==p,"joint_marginals")
    return j
def info(ps,w,observed):
    n=len(ps[0]);need(len(ps)==len(w)==4 and sum(w,Q())==1 and all(x>0 for x in w) and all(len(p)==n and sum(p,Q())==1 and all(x>0 for x in p) for p in ps),"probability")
    marginal=[sum((w[i]*ps[i][k] for i in range(4)),Q()) for k in range(n)]
    post=[[w[i]*ps[i][k]/marginal[k] for i in range(4)] for k in range(n)]
    need(all(sum(q,Q())==1 for q in post) and [sum((marginal[k]*post[k][i] for k in range(n)),Q()) for i in range(4)]==list(w),"total_probability")
    kl=[math.fsum(float(a)*math.log(float(a/b)) for a,b in zip(q,w,strict=True)) for q in post]
    mi=math.fsum(float(a)*b for a,b in zip(marginal,kl,strict=True))
    need(abs(mi-(entropy(w)-math.fsum(float(a)*entropy(b) for a,b in zip(marginal,post,strict=True))))<=2e-12 and mi>=-2e-12,"information")
    q=post[observed] if observed is not None else None
    return dict(prior=list(map(str,w)),mixture=list(map(str,marginal)),posterior_by_outcome=[list(map(str,z)) for z in post],expected_information_nats=round(max(0.,mi),15),observed_posterior=list(map(str,q)) if q is not None else None,observed_likelihood=str(marginal[observed]) if q is not None else None,realized_kl_nats=round(kl[observed],15) if q is not None else None,entropy_change_nats=round(entropy(q)-entropy(w),15) if q is not None else None)
def posterior_bounds(fs,w,y,z):
    p=[[Q(x) for x in f["outcome_probabilities"]] for f in fs]
    l=[max(Q(),a[y]+a[z]-1) for a in p];u=[min(a[y],a[z]) for a in p]
    bounds=[]
    for i in range(4):
        lo=w[i]*l[i];hi=w[i]*u[i]
        denlo=lo+sum((w[k]*u[k] for k in range(4) if k!=i),Q())
        denhi=hi+sum((w[k]*l[k] for k in range(4) if k!=i),Q())
        need(denlo>0 and denhi>0,"bound_denominator")
        bounds.append([str(lo/denlo),str(hi/denhi)])
    return dict(likelihood_lower=list(map(str,l)),likelihood_upper=list(map(str,u)),posterior_coordinate_bounds=bounds,scope="FRECHET_OUTER_BOUNDS_GIVEN_FROZEN_MARGINALS_AND_POSITIVE_OBSERVATION_PROBABILITY")
def admitted(rs,v):
    banned=("R48_FINAL_GATE_FAILED_RAW_REAUDITED","R45_FINAL_GATE_FAILED_RAW_REAUDITED","R42_FINAL_GATE_FAILED")
    need(v in VIEWS,"view")
    return [r for r in rs if r["admission"] not in banned[:VIEWS.index(v)]]
def join(inp,m,o):
    s=inp["checkpoint"];fs=inp["forecasts"];packet=inp["packet"];rs=list(s["records"])
    need(s["head"]==JOIN and s["cycle"]==8 and s["unique_runner_clusters"]==len(rs)==17 and dig(s)=="eeffc2ec5ae626a6f63dec94f0fc30f4d448a76b0475e1c8544ceaa5c0fef199" and dig(fs)=="1fe551595b30763e3b20f7e044240820b6c164e524d0dbce08467da919ab71ce","fixed_parent")
    branches=sorted(inp["branches"],key=lambda b:b["event"]["row"]["run_id"]);need(len(branches)==2,"siblings")
    annotation=[];new=[];counts=[]
    for b,(run,ev,head),cert in zip(branches,PINS,CERTS,strict=True):
        e,r,t=b["event"],b["certificate"],b["summary"];row=e["row"]
        need(row["run_id"]==run and dig(e)==ev and e["parent_head"]==JOIN and e["admission"]=="R51_RAW_PENDING_FINAL" and e["final_ci_certified"] is False and row["cycle"]==8 and row["eligible_from"]==9,"immutable_sibling")
        need(r==dict(run_id=run,event_digest=ev,branch_head=head,final_receipt_blob=cert,final_ci_certified=True,raw_oracle_reaudited=True),"certificate")
        need(t["event_digest"]==ev and t["next_head"]==head and t["initial_head"]==JOIN and t["observed_count"]==m.count(dict(row=row),"normal") and t["pairs"]==row["pairs"] and t["observation_sha256"]==row["evidence_sha256"] and t["raw_clusters_added"]==1 and t["inner_adapter_clusters_added"]==0 and t["cycle9_executed"] is False,"summary")
        need(row["profile"]=="COMPACT_TRIAL" and row["mode"]=="normal" and row["semantic_exact"] is True and row["resource_checks_passed"] is True and row["full_coverage"] is False,"scope")
        counts.append(t["observed_count"])
        for k in ("boot","runner","run_id","evidence_sha256"):need(row[k] not in {x["row"].get(k) for x in rs+new},"duplicate:"+k)
        new.append(dict(row=row,admission="R51_FINAL_PASS_REAUDITED",provenance_digest=dig(dict(event=e,certificate=r))))
        annotation.append(node(parent=head,event_digest=ev,receipt_digest=dig(r),eligible_from=9,scope="FINAL_RECEIPT_STATUS_ONLY"))
    need(counts==[1,2],"actual_outcomes")
    joined=m.canonical(rs+new);need(len(joined)==19 and [len(admitted(joined,v)) for v in VIEWS]==[19,18,17,16],"admission_counts")
    j=node(parents=[a["head"] for a in annotation],prior_head=JOIN,cycle=9,scope="R51_CERTIFIED_SIBLING_JOIN",records_digest=dig(joined))
    state=dict(schema="r52-sibling-checkpoint-v1",cycle=9,head=j["head"],join_node=j,receipt_nodes=annotation,prior_checkpoint_digest=dig(s),records=joined,branches=branches,unique_runner_clusters=19,view_cluster_counts={v:len(admitted(joined,v)) for v in VIEWS},**FLAGS)
    return state,counts
def project(inp,m,o):
    state,counts=join(inp,m,o);y,z=counts;rs=inp["checkpoint"]["records"];joined=state["records"];packet=inp["packet"];fs=inp["forecasts"]
    idx={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs}
    need(len(idx)==64,"forecast_domain")
    updates=[];future=[];weights={};changed=retained=0
    for v in VIEWS:
        oldrows=admitted(rs,v);rows=admitted(joined,v);ff=[idx[v,"COMPACT_TRIAL","normal",model] for model in MODELS]
        shared=[pair_matrix(f,True) for f in ff];redraw=[pair_matrix(f,False) for f in ff]
        for f,j in zip(ff,shared,strict=True):
            probs=o.verify_prediction({k:x for k,x in f.items() if k!="view"},o.prediction(packet,oldrows,8,"ALL_RAW",f["model"],"COMPACT_TRIAL","normal"))
            for b,k,l in zip(state["branches"],counts,reversed(counts),strict=True):
                row=b["event"]["row"];one=oldrows+[dict(row=row,admission="R51_FINAL_PASS_REAUDITED",provenance_digest=dig(b))]
                _,_,p1=o.prediction(packet,one,9,"ALL_RAW",f["model"],"COMPACT_TRIAL","normal")
                need(probs[k]*p1[l]==j[k][l],"independent_sequential_joint")
        for pi in PRIORS:
            w=((1-pi)/3,)*3+(pi,);a=info([[x for r in j for x in r] for j in shared],w,3*y+z);b=info([[x for r in j for x in r] for j in redraw],w,3*y+z)
            need(a["observed_posterior"]==a["posterior_by_outcome"][3*z+y] and b["observed_posterior"]==b["posterior_by_outcome"][3*z+y],"order_invariance")
            bounds=posterior_bounds(ff,w,y,z)
            for q in (a,b):
                for p,lr in zip(q["observed_posterior"],bounds["posterior_coordinate_bounds"],strict=True):need(Q(lr[0])<=Q(p)<=Q(lr[1]),"dependence_bound")
            weights[v,str(pi),"SHARED_LATENT"]=tuple(Q(t) for t in a["observed_posterior"])
            weights[v,str(pi),"INDEPENDENT_REDRAW"]=tuple(Q(t) for t in b["observed_posterior"])
            updates.append(dict(view=v,dirichlet_family_prior=str(pi),observed_counts=counts,shared_latent=a,independent_redraw=b,dependence_bounds=bounds))
        for pf in PROFILES:
            for mo in MODES:
                tr=[r for r in m.canonical(rows) if m.local(r,pf,mo) and r["row"]["cycle"]<9 and r["row"]["eligible_from"]<=9]
                for model in MODELS:
                    old=idx[v,pf,mo,model];n=dict(view=v,**m.predict(model,tr,9,pf,mo,packet["demand"]))
                    o.verify_prediction({k:x for k,x in n.items() if k!="view"},o.prediction(packet,rows,9,"ALL_RAW",model,pf,mo))
                    add=(pf,mo)==("COMPACT_TRIAL","normal")
                    if add:
                        expected={b["event"]["row"]["evidence_sha256"] for b in state["branches"]}
                        need(n["training_count"]==old["training_count"]+2 and set(n["training_ids"])-set(old["training_ids"])==expected and len(n["training_ids"])==len(set(n["training_ids"])),"each_sibling_once");changed+=1
                    else:
                        need({k:x for k,x in n.items() if k!="cycle"}=={k:x for k,x in old.items() if k!="cycle"},"noninterference");retained+=1
                    future.append(n)
    need((changed,retained,len(updates))==(16,48,12),"coverage")
    # Shared-latent continuation uses the corresponding fitted per-model predictions.
    # Independent-redraw weights are reported as sensitivity, not substituted into this model.
    lookup={(f["view"],f["profile"],f["mode"],f["model"]):f for f in future}
    options=[]
    for pf in PROFILES:
        for mo in MODES:
            cells=[]
            for v in VIEWS:
                ff=[lookup[v,pf,mo,k] for k in MODELS];ps=[tuple(Q(x) for x in f["outcome_probabilities"]) for f in ff]
                cost=Q(ff[0]["expected_cpu_usec"]);need(cost>0 and all(Q(f["expected_cpu_usec"])==cost for f in ff),"cost")
                for pi in PRIORS:
                    w=weights[v,str(pi),"SHARED_LATENT"];a=info(ps,w,None);mi=a["expected_information_nats"]
                    cells.append(dict(view=v,prior=str(pi),mixture=a["mixture"],information_nats=mi,information_per_cpu_second=mi/(float(cost)/1e6),conditional_weighted_efe=math.fsum(float(t)*f["diagnostic_efe"] for t,f in zip(w,ff,strict=True))))
            options.append(dict(profile=pf,mode=mo,scenarios=cells,worst_information=min(t["information_nats"] for t in cells),worst_information_per_cpu_second=min(t["information_per_cpu_second"] for t in cells),worst_conditional_weighted_efe=max(t["conditional_weighted_efe"] for t in cells)))
    rank=sorted(options,key=lambda a:-a["worst_information_per_cpu_second"])
    pref=dict(profile=rank[0]["profile"],mode=rank[0]["mode"]) if rank[0]["worst_information_per_cpu_second"]-rank[1]["worst_information_per_cpu_second"]>2e-15 else None
    nxt=dict(cycle=9,memory_head=state["head"],forecast_candidates=future,options=options,epistemic_shadow_preference=pref,weight_scope="SHARED_LATENT_CONDITIONAL_AND_CROSS_CONTEXT_SENSITIVITY",dispatch_decision="HOLD_DEPENDENCE_NOT_IDENTIFIED_AND_NO_ADOPTION_AUTHORITY",cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
    result=dict(status="R52_CERTIFIED_SIBLING_CONDITIONAL_LEARNING",memory_head=state["head"],parent_head=JOIN,observed_counts=counts,conditional_updates=updates,prior_archive_count=30,unique_runner_clusters=19,new_historical_clusters=2,new_native_workers=0,inner_adapter_clusters_added=0,failed_rows_added=0,shared_latent_assumption="CONDITIONAL_IID_GIVEN_MODEL_LATENT_NOT_EMPIRICALLY_CERTIFIED",independent_redraw_assumption="PRODUCT_OF_FROZEN_MARGINALS_SENSITIVITY_ONLY",stochastic_independence_certified=False,updated_forecasts=changed,retained_forecasts=retained,conditional_model_updates=12,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
    return dict(checkpoint=state,comparison=result,next_plan=nxt)
