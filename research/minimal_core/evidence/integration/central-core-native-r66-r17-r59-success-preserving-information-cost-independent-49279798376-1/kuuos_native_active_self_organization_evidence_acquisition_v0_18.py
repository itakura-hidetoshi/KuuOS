"""R57: finite Bayesian evidence-acquisition policy under synthetic models.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The likelihoods and costs are illustrative, not estimates or grants.
NO_DATA may be retried ONLY in this mathematical model. DECLINED terminates.
Goal: reach a hypothetical completed review, not gain execution authority.
"""
import hashlib,json,math,itertools
from functools import lru_cache
from fractions import Fraction as Q
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
OUT=("SYNTHETIC_COMPLETED","NO_DATA","DECLINED")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
COST=(2,2,2,1,1,1,1,2,2)
EXT=(True,True,True,False,False,False,False,True,True)
MODELS=(
 ("BASE_SYNTHETIC",((Q(1,4),Q(1,2),Q(1,4)),(Q(3,4),Q(1,8),Q(1,8))),((Q(1,2),Q(1,2),Q()),(Q(7,8),Q(1,8),Q()))),
 ("CONSERVATIVE_SYNTHETIC",((Q(1,8),Q(1,2),Q(3,8)),(Q(1,2),Q(1,4),Q(1,4))),((Q(3,8),Q(5,8),Q()),(Q(3,4),Q(1,4),Q()))),
)
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
BUDGETS=(0,4,13,14,16,18)
ALL=(1<<9)-1
def need(ok,label):
    if not ok:raise ValueError("R57-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def s(x):return str(x)
def h(q):
    return -math.fsum(float(v)*math.log(float(v)) for v in (q,1-q) if v)
def kernel(model,i,q):
    lo,hi=model[1] if EXT[i] else model[2]
    need(sum(lo)==sum(hi)==1 and min(lo+hi)>=0 and 0<=q<=1,"kernel")
    p=tuple((1-q)*a+q*b for a,b in zip(lo,hi,strict=True))
    post=tuple(q*b/v if v else None for b,v in zip(hi,p,strict=True))
    need(sum(p)==1 and sum(v*t for v,t in zip(p,post,strict=True) if v)==q,"posterior_martingale")
    return p,post
def information(p,post,q):
    v=sum(a*(b-q)**2 for a,b in zip(p,post,strict=True) if a)
    need(v>=0 and v<=q*(1-q),"variance")
    direct=math.fsum(float(a)*(h(q)-h(b)) for a,b in zip(p,post,strict=True) if a)
    entropy=h(q)-math.fsum(float(a)*h(b) for a,b in zip(p,post,strict=True) if a)
    need(abs(direct-entropy)<2e-12 and entropy>=-2e-12,"information")
    return v,round(max(0.,entropy),15)
def make_solver(model,frontier):
    @lru_cache(maxsize=None)
    def solve(mask,b,q):
        need(mask in frontier and b>=0 and 0<=q<=1,"state")
        if mask==ALL:return Q(1),Q(),()
        # No possible completed-review path within the budget. Stop at zero cost.
        if sum(COST[i] for i in range(9) if not mask>>i&1)>b:return Q(),Q(),()
        options=[]
        for i in frontier[mask]:
            if COST[i]>b:continue
            prob,post=kernel(model,i,q);succ=Q();cost=Q(COST[i])
            for k,(p,w) in enumerate(zip(prob,post,strict=True)):
                if not p or k==2:continue
                m=mask|(1<<i) if k==0 else mask
                a,z,_=solve(m,b-COST[i],w)
                succ+=p*a;cost+=p*z
            need(0<=succ<=1 and 0<=cost<=b,"bellman_bounds")
            options.append((succ,cost,i))
        # Include abstention, prefer less expected cost among equal review probabilities.
        best=max((x[0] for x in options),default=Q())
        if best==0:return Q(),Q(),()
        cost=min(x[1] for x in options if x[0]==best)
        return best,cost,tuple(x[2] for x in options if x[:2]==(best,cost))
    def alternatives(mask,b,q):
        out=[]
        for i in frontier[mask]:
            if COST[i]>b:continue
            prob,post=kernel(model,i,q);succ=Q();spent=Q(COST[i])
            for k,(p,w) in enumerate(zip(prob,post,strict=True)):
                if not p or k==2:continue
                m=mask|(1<<i) if k==0 else mask
                a,z,_=solve(m,b-COST[i],w);succ+=p*a;spent+=p*z
            v,mi=information(prob,post,q)
            out.append(dict(task=NAMES[i],cost=COST[i],review_probability=s(succ),expected_spend=s(spent),information_nats=mi,posterior_variance_reduction=s(v),variance_reduction_per_cost=s(v/COST[i])))
        return out
    return solve,alternatives
def evaluate(inp,r):
    need(inp["schema"]=="r57-acquisition-input-v1" and inp["memory_head"]==r["memory_head"]==JOIN and inp["checkpoint_digest"]==r["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(r) and inp["prior_archive_count"]==41,"fixed_parent")
    need(r["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and r["cycle"]==9 and r["unique_runner_clusters"]==19 and r["cycle9_executed"] is False and r["objective_weight_authorized"] is False and r["total_cpu_budget_authorized"] is False and r["dependence_identified"] is False and r["stochastic_independence_certified"] is False and r["unrestricted_dependence_bounds_retained"] is True and r["new_native_workers"]==r["new_observation_clusters"]==0,"parent")
    g=r["obligation_graph"];need(g["actual_completed"]==[] and g["actual_frontier"]==["objective_spec","executor_binding","current_evidence_binding"] and g["actual_request_ready"] is False and g["actual_dispatch_allowed"] is False,"actual")
    tasks=g["tasks"];need(tuple(t["id"] for t in tasks)==NAMES and len(tasks)==9,"tasks")
    pre=[sum(1<<NAMES.index(a) for a in t["requires"]) for t in tasks]
    frontier={}
    for st in g["closed_states"]:
        m=sum(1<<NAMES.index(a) for a in st["synthetic_completed"])
        f=tuple(i for i in range(9) if not m>>i&1 and m&pre[i]==pre[i])
        need(m not in frontier and all(not m>>i&1 or m&pre[i]==pre[i] for i in range(9)) and list(map(NAMES.__getitem__,f))==st["next_evidence_obligations"] and st["synthetic_only"] is True and st["execution_permission"] is False,"closed_state")
        frontier[m]=f
    need(len(frontier)==47 and sum(map(len,frontier.values()))==104 and all(m|1<<i in frontier for m,f in frontier.items() for i in f),"graph")
    need(sum(COST)==14,"cost_floor")
    local=[];plans=[];mismatch=0;zero_info=0;bounds=0
    for model in MODELS:
        solve,alts=make_solver(model,frontier)
        for m in sorted(frontier):
            for i in frontier[m]:
                for q in PRIORS:
                    p,t=kernel(model,i,q);v,mi=information(p,t,q);zero_info+=int(mi==0)
                    local.append(dict(model=model[0],completed=[NAMES[j] for j in range(9) if m>>j&1],task=NAMES[i],prior_ready=s(q),cost=COST[i],outcomes=[dict(outcome=o,probability=s(a),posterior_ready=s(b) if b is not None else None) for o,a,b in zip(OUT,p,t,strict=True)],information_nats=mi,posterior_variance_reduction=s(v),variance_reduction_per_cost=s(v/COST[i]),synthetic_only=True,execution_permission=False))
        for q in PRIORS:
            previous=Q()
            for b in BUDGETS:
                prob,spent,optimal=solve(0,b,q);options=alts(0,b,q)
                informed=(1-q)*solve(0,b,Q())[0]+q*solve(0,b,Q(1))[0]
                need(previous<=prob<=informed<=1 and spent<=b,"budget_and_perfect_information_bound");previous=prob;bounds+=1
                if b<14:need(prob==spent==0 and not optimal,"budget_floor")
                else:need(prob>0 and optimal and prob==max(Q(a["review_probability"]) for a in options),"positive_feasibility")
                best=max((Q(a["variance_reduction_per_cost"]) for a in options),default=Q())
                greedy=[a["task"] for a in options if Q(a["variance_reduction_per_cost"])==best and best>0]
                optnames=list(map(NAMES.__getitem__,optimal))
                disagree=bool(greedy and optnames and not set(greedy)&set(optnames));mismatch+=int(disagree)
                plans.append(dict(model=model[0],prior_ready=s(q),budget=b,review_probability=s(prob),expected_spend=s(spent),perfect_information_upper_bound=s(informed),optimal_first_tasks=optnames,one_step_variance_greedy_tasks=greedy,disjoint_preferences=disagree,alternatives=options,synthetic_only=True,execution_permission=False))
        solve.cache_clear()
    need(len(local)==624 and len(plans)==36 and bounds==36,"coverage")
    return dict(schema="r57-evidence-acquisition-policy-v1",status="R57_CONDITIONAL_EVIDENCE_ACQUISITION",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r),prior_archive_count=41,unique_runner_clusters=19,synthetic_model_scope="TWO_ILLUSTRATIVE_FIXED_LATENT_READINESS_MODELS_NOT_EMPIRICAL",cost_scope="ILLUSTRATIVE_ABSTRACT_COST_UNITS_NOT_CPU_OR_RESOURCE_GRANT",models=[dict(id=m[0],external_low=list(map(s,m[1][0])),external_high=list(map(s,m[1][1])),evidence_low=list(map(s,m[2][0])),evidence_high=list(map(s,m[2][1]))) for m in MODELS],outcome_order=list(OUT),task_costs=dict(zip(NAMES,COST,strict=True)),task_external=dict(zip(NAMES,EXT,strict=True)),one_step_information_scope="SHANNON_NUMERICAL_AND_EXACT_POSTERIOR_VARIANCE_REDUCTION_DISTINCT",policy_scope="FINITE_BUDGET_BAYES_ADAPTIVE_REVIEW_COMPLETION_PROBABILITY_THEN_MIN_EXPECTED_COST",retry_scope="SYNTHETIC_NO_DATA_RETRY_ONLY_DECLINED_TERMINATES_NO_REAL_AUTHORIZATION",closed_states=47,graph_transitions=104,local_information_cases=624,local_information=local,local_zero_information_cases=zero_info,policy_cases=36,policy_results=plans,budget_and_information_bounds_checked=bounds,disjoint_local_global_preferences=mismatch,actual_frontier=g["actual_frontier"],actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NO_ACTUAL_ACQUISITION_MODEL_OR_AUTHORITY",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS)
