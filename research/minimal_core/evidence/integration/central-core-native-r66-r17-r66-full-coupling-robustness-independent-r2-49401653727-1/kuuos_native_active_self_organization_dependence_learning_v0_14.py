"""R53: conditional joint model/dependence learning and local experiment design.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The two mechanisms are conditional predictive hypotheses, not exhaustive or identified.
Shared latent persistence and frozen independent redraw continuation are explicit assumptions.
No new execution, no new observation, no authority or calibration.
"""
import hashlib,json,math
from fractions import Fraction as Q
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
DEPS=("SHARED_LATENT_PERSISTENCE","FROZEN_INDEPENDENT_REDRAW")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
def need(ok,label):
    if not ok:raise ValueError("R53-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def strings(x):return list(map(str,x))
def entropy(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
def kl(q,w):
    return math.fsum(float(a)*math.log(float(a/b)) for a,b in zip(q,w,strict=True) if a)
def distribution(x,n):
    need(len(x)==n and all(t>0 for t in x) and sum(x,Q())==1,"positive_distribution")
def marginal_model(w):return tuple(w[2*i]+w[2*i+1] for i in range(4))
def marginal_dep(w):return tuple(sum((w[2*i+d] for i in range(4)),Q()) for d in range(2))
def information(ps,w):
    n=len(ps[0]);distribution(w,8);need(len(ps)==8,"eight_hypotheses")
    for p in ps:distribution(p,n)
    mix=tuple(sum((a*p[k] for a,p in zip(w,ps,strict=True)),Q()) for k in range(n));distribution(mix,n)
    post=[tuple(a*p[k]/mix[k] for a,p in zip(w,ps,strict=True)) for k in range(n)]
    for p in post:distribution(p,8)
    need(tuple(sum((mix[k]*post[k][i] for k in range(n)),Q()) for i in range(8))==tuple(w),"posterior_martingale")
    mw=marginal_model(w);dw=marginal_dep(w)
    mj=[marginal_model(q) for q in post];dj=[marginal_dep(q) for q in post]
    ij=math.fsum(float(p)*kl(q,w) for p,q in zip(mix,post,strict=True))
    im=math.fsum(float(p)*kl(q,mw) for p,q in zip(mix,mj,strict=True))
    idp=math.fsum(float(p)*kl(q,dw) for p,q in zip(mix,dj,strict=True))
    # Conditional information from conditional entropies, independent of subtraction of KL totals.
    hdm=entropy(w)-entropy(mw);hmd=entropy(w)-entropy(dw)
    cdm=hdm-math.fsum(float(p)*(entropy(q)-entropy(a)) for p,q,a in zip(mix,post,mj,strict=True))
    cmd=hmd-math.fsum(float(p)*(entropy(q)-entropy(a)) for p,q,a in zip(mix,post,dj,strict=True))
    need(min(ij,im,idp,cdm,cmd)>=-2e-12 and abs(ij-im-cdm)<=2e-12 and abs(ij-idp-cmd)<=2e-12 and abs(ij-(entropy(w)-math.fsum(float(p)*entropy(q) for p,q in zip(mix,post,strict=True))))<=2e-12,"information_chain_rule")
    return dict(prior=strings(w),mixture=strings(mix),posterior_by_outcome=[strings(q) for q in post],model_posterior_by_outcome=[strings(q) for q in mj],dependence_posterior_by_outcome=[strings(q) for q in dj],information_nats=dict(joint=round(max(0.,ij),15),model=round(max(0.,im),15),dependence=round(max(0.,idp),15),dependence_given_model=round(max(0.,cdm),15),model_given_dependence=round(max(0.,cmd),15)))
def pair_laws(old,new,r52,a52):
    before=[];after=[]
    for f,g in zip(old,new,strict=True):
        need(f["model"]==g["model"] and f["view"]==g["view"] and f["cycle"]==8 and g["cycle"]==9 and (f["profile"],f["mode"])==(g["profile"],g["mode"])==("COMPACT_TRIAL","normal"),"local_context")
        for shared in (True,False):
            j=r52.pair_matrix(f,shared);expected=a52.joint_matrix(f,shared)
            need([tuple(row) for row in j]==expected,"historical_pair_oracle")
            before.append(tuple(x for row in j for x in row))
            # Shared latent updates on both observations; redraw is a fixed reference law,
            # not a second fitted or calibrated continuation of the shared-latent model.
            h=g if shared else f
            j2=r52.pair_matrix(h,shared);expected2=a52.joint_matrix(h,shared)
            need([tuple(row) for row in j2]==expected2,"future_pair_oracle")
            after.append(tuple(x for row in j2 for x in row))
    return before,after
def first_marginals(ps):return [tuple(sum(p[3*i:3*i+3],Q()) for i in range(3)) for p in ps]
def verify_projection(single,pair):
    sm=[Q(t) for t in single["mixture"]];pm=[Q(t) for t in pair["mixture"]]
    sp=[[Q(t) for t in q] for q in single["posterior_by_outcome"]];pp=[[Q(t) for t in q] for q in pair["posterior_by_outcome"]]
    for i in range(3):
        need(sum(pm[3*i:3*i+3],Q())==sm[i] and [sum((pm[3*i+j]*pp[3*i+j][h] for j in range(3)),Q())/sm[i] for h in range(8)]==sp[i],"exact_first_marginal")
    for k in ("joint","model","dependence"):
        need(single["information_nats"][k]<=pair["information_nats"][k]+2e-12,"data_processing:"+k)
def evaluate(inp,parent,report,r52,a52):
    s=report["checkpoint"];comp=report["comparison"];fs=parent["forecasts"];future=report["next_plan"]["forecast_candidates"]
    need(inp["schema"]=="r53-dependence-input-v1" and inp["memory_head"]==s["head"]==JOIN and inp["checkpoint_digest"]==dig(s) and inp["prior_archive_count"]==32 and s["cycle"]==9 and len(s["records"])==s["unique_runner_clusters"]==19,"fixed_parent")
    need(comp["observed_counts"]==[1,2] and comp["stochastic_independence_certified"] is False and comp["new_historical_clusters"]==2 and comp["new_native_workers"]==0 and report["next_plan"]["cycle9_executed"] is False,"historical_scope")
    need(inp["parent_report_digest"]==dig(report) and inp["parent_input_digest"]==dig(parent),"parent_hashes")
    old={(f["view"],f["profile"],f["mode"],f["model"]):f for f in fs};new={(f["view"],f["profile"],f["mode"],f["model"]):f for f in future}
    need(len(fs)==len(future)==len(old)==len(new)==64,"forecast_domain")
    cells={(u["view"],u["dirichlet_family_prior"]):u for u in comp["conditional_updates"]}
    need(len(cells)==12,"R52_scenarios")
    cases=[];projection_checks=0;old_checks=0;conditional_checks=0
    for v in VIEWS:
        of=[old[v,"COMPACT_TRIAL","normal",m] for m in MODELS];nf=[new[v,"COMPACT_TRIAL","normal",m] for m in MODELS]
        oldlaw,newlaw=pair_laws(of,nf,r52,a52)
        cost=Q(nf[0]["expected_cpu_usec"])
        need(0<cost<=720000000 and all(Q(f["expected_cpu_usec"])==cost for f in nf),"cost_scope")
        for pi in PRIORS:
            mw=((1-pi)/3,)*3+(pi,);u=cells[v,str(pi)]
            need(u["dependence_bounds"]["posterior_coordinate_bounds"]==[["0","1"]]*4,"unidentified_dependence_retained")
            for lam in PRIORS:
                dw=(lam,1-lam);w=tuple(a*b for a in mw for b in dw);hist=information(oldlaw,w)
                first=information(first_marginals(oldlaw),w);verify_projection(first,hist);projection_checks+=1
                # The isolated historical outcome has identical marginal law under both D hypotheses.
                need(first["information_nats"]["dependence"]<=2e-12 and all(tuple(Q(t) for t in q)==dw for q in first["dependence_posterior_by_outcome"]),"historical_single_no_D_information")
                for d,key in enumerate(("shared_latent","independent_redraw")):
                    expected=u[key];L=Q(expected["observed_likelihood"])
                    for k,qstr in enumerate(hist["posterior_by_outcome"]):
                        q=tuple(Q(t) for t in qstr);den=marginal_dep(q)[d]
                        cond=tuple(q[2*i+d]/den for i in range(4))
                        need(strings(cond)==expected["posterior_by_outcome"][k],"R52_conditional_model_posterior")
                        conditional_checks+=1
                    need(sum((mw[i]*oldlaw[2*i+d][5] for i in range(4)),Q())==L,"R52_likelihood")
                k=5;q=tuple(Q(t) for t in hist["posterior_by_outcome"][k]);postD=marginal_dep(q);postM=marginal_model(q)
                need(postD[0]/postD[1]==lam/(1-lam)*Q(u["shared_latent"]["observed_likelihood"])/Q(u["independent_redraw"]["observed_likelihood"]),"dependence_bayes_factor")
                need(hist["posterior_by_outcome"][5]==hist["posterior_by_outcome"][7],"sibling_order")
                old_checks+=1
                # Future conditional continuation remains local and hypothetical. No
                # new evidence and no transfer to Wide or optimized contexts.
                one=information(first_marginals(newlaw),q);two=information(newlaw,q);verify_projection(one,two);projection_checks+=1
                common=dict(cost_scope="R52_HISTORICAL_MEAN_FOUR_WORKER_CPU_NOT_RUNTIME_GUARANTEE",new_observation=False)
                options=[]
                for n,r in ((1,one),(2,two)):
                    options.append(dict(clusters=n,worker_trials=4*n,expected_cpu_usec=str(cost*n),predictive=r,dependence_information_per_cpu_second=r["information_nats"]["dependence"]/(float(cost*n)/1e6),joint_information_per_cpu_second=r["information_nats"]["joint"]/(float(cost*n)/1e6),**common))
                cases.append(dict(view=v,dirichlet_family_prior=str(pi),shared_dependence_prior=str(lam),historical_pair=hist,historical_single_dependence_information_nats=first["information_nats"]["dependence"],observed_counts=[1,2],observed_joint_posterior=strings(q),observed_model_posterior=strings(postM),observed_dependence_posterior=strings(postD),dependence_bayes_factor=str(Q(u["shared_latent"]["observed_likelihood"])/Q(u["independent_redraw"]["observed_likelihood"])),realized_joint_kl_nats=round(kl(q,w),15),realized_dependence_kl_nats=round(kl(postD,dw),15),future_options=options))
    need(len(cases)==36 and projection_checks==72 and old_checks==36 and conditional_checks==648,"coverage")
    rank=[]
    for n in (1,2):
        opts=[a["future_options"][n-1] for a in cases]
        rank.append(dict(clusters=n,worker_trials=n*4,worst_dependence_information_nats=min(a["predictive"]["information_nats"]["dependence"] for a in opts),worst_joint_information_nats=min(a["predictive"]["information_nats"]["joint"] for a in opts),worst_dependence_information_per_cpu_second=min(a["dependence_information_per_cpu_second"] for a in opts),worst_joint_information_per_cpu_second=min(a["joint_information_per_cpu_second"] for a in opts)))
    ordered=sorted(rank,key=lambda t:-t["worst_dependence_information_per_cpu_second"])
    best=ordered[0]["clusters"] if ordered[0]["worst_dependence_information_per_cpu_second"]-ordered[1]["worst_dependence_information_per_cpu_second"]>2e-15 else None
    return dict(schema="r53-joint-dependence-learning-v1",status="R53_CONDITIONAL_MODEL_AND_DEPENDENCE_LEARNING",cycle=9,memory_head=JOIN,checkpoint_digest=dig(s),parent_input_digest=dig(parent),parent_report_digest=dig(report),prior_archive_count=32,unique_runner_clusters=19,observed_counts=[1,2],hypothesis_order=[dict(model=m,dependence=d) for m in MODELS for d in DEPS],hypothesis_count=8,prior_scope="FACTORIZED_RESEARCH_SENSITIVITY_NOT_CALIBRATED",historical_dependence_scope="TWO_CONDITIONAL_MECHANISMS_NOT_EXHAUSTIVE",future_scope="COMPACT_NORMAL_ONLY_SHARED_PERSISTENCE_VERSUS_FROZEN_REDRAW_NO_CROSS_CONTEXT_TRANSFER",cases=cases,case_count=36,historical_posteriors_checked=324,R52_conditional_model_posteriors_checked=conditional_checks,exact_projection_checks=projection_checks,future_information_evaluations=72,options=rank,conditional_dependence_epistemic_preference_clusters=best,unrestricted_dependence_bounds="ALL_MODEL_COORDINATES_0_TO_1_RETAINED",dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NONEXHAUSTIVE_DEPENDENCE_HYPOTHESES_AND_NO_EXECUTION_AUTHORITY",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",**FLAGS)
