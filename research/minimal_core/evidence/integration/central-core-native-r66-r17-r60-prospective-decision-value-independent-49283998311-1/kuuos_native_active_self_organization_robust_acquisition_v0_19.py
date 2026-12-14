"""R58 finite common-policy evaluation under uncertain acquisition model.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Both model family and readiness are fixed latent variables in the synthetic
experiment. Model/latent state is not revealed to the policy. Robust selection
is over a finite catalogue of Bayes policies and a finite prior grid, not the
unrestricted minimax POMDP. No empirical calibration, grant, retry or dispatch.
"""
import hashlib,itertools,json,math
from fractions import Fraction as Q
from functools import lru_cache
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2)
EXT=(True,True,True,False,False,False,False,True,True)
MODELS=("BASE_SYNTHETIC","CONSERVATIVE_SYNTHETIC")
# Four hypotheses (base-low, base-high, conservative-low, conservative-high).
EXTERNAL=((2,4,2),(6,1,1),(1,4,3),(4,2,2))
INTERNAL=((4,4,0),(7,1,0),(3,5,0),(6,2,0))
OUT=("SYNTHETIC_COMPLETED","NO_DATA","DECLINED")
PRIORS=(Q(1,4),Q(1,2),Q(3,4))
BUDGETS=(13,14,16,18)
ALL=511
Z=(Q(),)*4;O=(Q(1),)*4
def need(ok,label):
    if not ok:raise ValueError("R58-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def kernel(i):return EXTERNAL if EXT[i] else INTERNAL
def primitive(w):
    g=math.gcd(*w);need(g>0 and all(x>=0 for x in w),"positive_mass")
    return tuple(x//g for x in w)
def intmass(p):
    d=math.lcm(*(v.denominator for v in p))
    return primitive(tuple(int(x*d) for x in p))
def belief(lam,q):return ((1-lam)*(1-q),(1-lam)*q,lam*(1-q),lam*q)
def marginal(p,which):
    return (p[0]+p[1],p[2]+p[3]) if which=="model" else (p[0]+p[2],p[1]+p[3])
def entropy(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
def info(prior,i):
    L=kernel(i);need(sum(prior)==1 and all(x>0 for x in prior) and all(sum(r)==8 and min(r)>=0 for r in L),"likelihood")
    p=[sum(prior[h]*Q(L[h][k],8) for h in range(4)) for k in range(3)]
    t=[tuple(prior[h]*Q(L[h][k],8)/p[k] for h in range(4)) if p[k] else None for k in range(3)]
    need(sum(p)==1 and tuple(sum(p[k]*t[k][h] for k in range(3) if p[k]) for h in range(4))==prior,"posterior_martingale")
    vals={}
    for key in ("joint","model","readiness"):
        f=(lambda x:x) if key=="joint" else (lambda x:marginal(x,key))
        a=f(prior)
        v=entropy(a)-math.fsum(float(p[k])*entropy(f(t[k])) for k in range(3) if p[k])
        direct=math.fsum(float(p[k]*x)*math.log(float(x/y)) for k in range(3) if p[k] for x,y in zip(f(t[k]),a,strict=True) if x)
        need(abs(v-direct)<=2e-12 and v>=-2e-12,"information")
        vals[key]=max(0.,v)
    need(vals["joint"]+2e-12>=max(vals["model"],vals["readiness"]),"data_processing")
    vals["readiness_given_model"]=max(0.,vals["joint"]-vals["model"])
    vals["model_given_readiness"]=max(0.,vals["joint"]-vals["readiness"])
    # Exact covariance can arise even though the initial prior is factorized.
    cov=[str(t[k][3]-(t[k][2]+t[k][3])*(t[k][1]+t[k][3])) if p[k] else None for k in range(3)]
    return dict(task=NAMES[i],outcomes=[dict(outcome=OUT[k],probability=str(p[k]),joint_posterior=ss(t[k]) if p[k] else None,model_posterior=ss(marginal(t[k],"model")) if p[k] else None,readiness_posterior=ss(marginal(t[k],"readiness")) if p[k] else None,posterior_model_readiness_covariance=cov[k]) for k in range(3)],information_nats={k:round(v,15) for k,v in vals.items()},synthetic_only=True,execution_permission=False)
def solver(frontier):
    floors={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    def action(m,b,w,i):
        L=kernel(i);v=[Q()]*4;c=[Q(COST[i])]*4
        for k in (0,1):
            weights=tuple(w[h]*L[h][k] for h in range(4))
            if not any(weights):continue
            nextm=m|1<<i if k==0 else m
            p,z,_,_=solve(nextm,b-COST[i],primitive(weights))
            for h in range(4):
                v[h]+=Q(L[h][k],8)*p[h];c[h]+=Q(L[h][k],8)*z[h]
        need(all(0<=x<=1 for x in v) and all(0<=x<=b for x in c),"conditional_bounds")
        return tuple(v),tuple(c)
    @lru_cache(maxsize=None)
    def solve(m,b,w):
        need(m in frontier and b>=0 and primitive(w)==w,"state")
        if m==ALL:return O,Z,(),None
        if b<floors[m]:return Z,Z,(),None
        options=[]
        for i in frontier[m]:
            if COST[i]<=b:
                v,c=action(m,b,w,i);options.append((dot(w,v),dot(w,c),i,v,c))
        best=max((t[0] for t in options),default=Q())
        if best==0:return Z,Z,(),None
        cost=min(t[1] for t in options if t[0]==best)
        tied=[t for t in options if t[:2]==(best,cost)]
        chosen=min(tied,key=lambda t:t[2])
        # The same action is used for every latent state; later actions
        # depend only on the observable history via the joint belief.
        return chosen[3],chosen[4],tuple(t[2] for t in tied),chosen[2]
    return solve
def evaluate(inp,p,parent):
    need(inp["schema"]=="r58-robust-acquisition-input-v1" and inp["memory_head"]==p["memory_head"]==parent["memory_head"]==JOIN and inp["checkpoint_digest"]==p["checkpoint_digest"]==parent["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(p) and inp["prior_archive_count"]==43,"fixed_parent")
    need(p["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and p["cycle"]==9 and p["unique_runner_clusters"]==19 and p["actual_probability_model"]==p["actual_acquisition_cost"]=="NO_DATA" and p["actual_review_ready"] is p["actual_dispatch_allowed"] is p["cycle9_executed"] is p["objective_weight_authorized"] is p["total_cpu_budget_authorized"] is p["dependence_identified"] is p["stochastic_independence_certified"] is False and p["unrestricted_dependence_bounds_retained"] is True and p["new_native_workers"]==p["new_observation_clusters"]==0,"parent_scope")
    need(p["models"]==[dict(id=m,external_low=ss(Q(x,8) for x in EXTERNAL[2*j]),external_high=ss(Q(x,8) for x in EXTERNAL[2*j+1]),evidence_low=ss(Q(x,8) for x in INTERNAL[2*j]),evidence_high=ss(Q(x,8) for x in INTERNAL[2*j+1])) for j,m in enumerate(MODELS)] and p["task_costs"]==dict(zip(NAMES,COST,strict=True)) and p["task_external"]==dict(zip(NAMES,EXT,strict=True)) and p["outcome_order"]==list(OUT),"kernel_binding")
    g=parent["obligation_graph"];need(parent["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and tuple(t["id"] for t in g["tasks"])==NAMES and tuple(tuple(NAMES.index(a) for a in t["requires"]) for t in g["tasks"])==PRE,"graph")
    req=[sum(1<<j for j in row) for row in PRE];frontier={}
    for m in range(512):
        if all(not m>>i&1 or m&req[i]==req[i] for i in range(9)):frontier[m]=tuple(i for i in range(9) if not m>>i&1 and m&req[i]==req[i])
    observed={sum(1<<NAMES.index(a) for a in t["synthetic_completed"]):tuple(NAMES.index(a) for a in t["next_evidence_obligations"]) for t in g["closed_states"]}
    need(observed==frontier and len(frontier)==47 and sum(map(len,frontier.values()))==104 and g["actual_completed"]==[] and g["actual_request_ready"] is g["actual_dispatch_allowed"] is False and p["actual_frontier"]==g["actual_frontier"]==["objective_spec","executor_binding","current_evidence_binding"],"frontier")
    oracle={(t["model"],Q(t["prior_ready"]),t["budget"]):t for t in p["policy_results"]}
    need(len(oracle)==36,"R57_oracle")
    grid=[(l,q,belief(l,q)) for l,q in itertools.product(PRIORS,PRIORS)]
    local=[];cov_count=0
    for j,(l,q,w) in enumerate(grid):
        for i in range(9):
            t=info(w,i);cov_count+=sum(a["posterior_model_readiness_covariance"] not in (None,"0") for a in t["outcomes"])
            local.append(dict(prior_id=j,conservative_prior=str(l),readiness_prior=str(q),joint_prior=ss(w),**t))
    solve=solver(frontier);plans=[];cross=[];robust=[];equal_oracle=0;oracle_checks=0
    for b in BUDGETS:
        catalogue=[]
        for j,(l,q,w) in enumerate(grid):
            v,c,ties,chosen=solve(0,b,intmass(w));prob=dot(w,v);spend=dot(w,c)
            upper=(1-l)*Q(oracle[MODELS[0],q,b]["review_probability"])+l*Q(oracle[MODELS[1],q,b]["review_probability"])
            need(0<=prob<=upper<=1 and 0<=spend<=b and (prob==0)==(chosen is None),"model_information_bound")
            # A common policy cannot exceed a model-specific optimal policy.
            for m in range(2):
                mprob=(1-q)*v[2*m]+q*v[2*m+1];mcost=(1-q)*c[2*m]+q*c[2*m+1];o=oracle[MODELS[m],q,b]
                need(mprob<=Q(o["review_probability"]),"conditional_oracle")
                if mprob==Q(o["review_probability"]):need(mcost>=Q(o["expected_spend"]),"conditional_cost_oracle")
                oracle_checks+=1
            equal_oracle+=int(prob==upper)
            row=dict(budget=b,policy_id=j,conservative_prior=str(l),readiness_prior=str(q),joint_prior=ss(w),conditional_review_probability=ss(v),conditional_expected_spend=ss(c),review_probability=str(prob),expected_spend=str(spend),model_revealed_upper_bound=str(upper),optimal_first_tasks=[NAMES[i] for i in ties],deterministic_first_task=NAMES[chosen] if chosen is not None else None,synthetic_only=True,execution_permission=False)
            plans.append(row);catalogue.append((v,c,row))
        # Evaluate each FIXED common policy under each other prior, without
        # substituting a newly optimized policy for any scenario.
        values=[]
        for j,(v,c,row) in enumerate(catalogue):
            table=[]
            for k,(l,q,w) in enumerate(grid):
                pr=dot(w,v);sp=dot(w,c);best=Q(catalogue[k][2]["review_probability"]);best_cost=Q(catalogue[k][2]["expected_spend"])
                need(pr<=best and (pr<best or sp>=best_cost),"cross_prior_bayes_optimality")
                upper=(1-l)*Q(oracle[MODELS[0],q,b]["review_probability"])+l*Q(oracle[MODELS[1],q,b]["review_probability"])
                need(pr<=upper,"cross_oracle_upper")
                table.append(dict(budget=b,policy_id=j,evaluation_prior_id=k,review_probability=str(pr),expected_spend=str(sp),regret=str(best-pr)))
            cross.extend(table)
            values.append(dict(policy_id=j,worst_grid_review_probability=str(min(Q(t["review_probability"]) for t in table)),worst_grid_expected_spend=str(max(Q(t["expected_spend"]) for t in table)),max_grid_probability_regret=str(max(Q(t["regret"]) for t in table)),worst_four_state_probability=str(min(v))))
        best=max(Q(t["worst_grid_review_probability"]) for t in values);cost=min(Q(t["worst_grid_expected_spend"]) for t in values if Q(t["worst_grid_review_probability"])==best)
        regret=min(Q(t["max_grid_probability_regret"]) for t in values)
        upper=min(Q(t[2]["review_probability"]) for t in catalogue)
        need(best<=upper,"unrestricted_grid_maximin_upper")
        robust.append(dict(budget=b,catalogue_scores=values,finite_catalogue_maximin_probability=str(best),maximin_then_cost_policy_ids=[t["policy_id"] for t in values if (Q(t["worst_grid_review_probability"]),Q(t["worst_grid_expected_spend"]))==(best,cost)],finite_catalogue_minimax_regret=str(regret),minimax_regret_policy_ids=[t["policy_id"] for t in values if Q(t["max_grid_probability_regret"])==regret],unrestricted_grid_maximin_upper_bound=str(upper),unrestricted_grid_maximin_gap=str(upper-best),selection_status="HOLD_NO_REVIEW_PATH" if best==0 else "CONDITIONAL_CATALOGUE_ONLY",execution_permission=False))
    need(len(local)==81 and len(plans)==36 and len(cross)==324 and len(robust)==4 and oracle_checks==72,"coverage")
    cache=solve.cache_info().currsize;solve.cache_clear()
    return dict(schema="r58-robust-acquisition-policy-v1",status="R58_CONDITIONAL_ROBUST_ACQUISITION",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(p),prior_archive_count=43,unique_runner_clusters=19,hypothesis_order=[dict(model=m,readiness=z) for m in MODELS for z in ("LOW","HIGH")],model_scope="FIXED_SYNTHETIC_MODEL_AND_READINESS_LATENT_NOT_EMPIRICAL",prior_scope="NINE_FACTORIZED_PRIORS_POSTERIOR_NOT_FACTORIZED",robust_scope="FINITE_DETERMINISTIC_BAYES_POLICY_CATALOGUE_AND_NINE_PRIORS_NOT_UNRESTRICTED_MINIMAX",tie_scope="LOWEST_TASK_INDEX_AMONG_EQUAL_BAYES_PROBABILITY_AND_EXPECTED_COST",cost_scope=p["cost_scope"],retry_scope=p["retry_scope"],local_information_cases=81,local_information=local,nonzero_posterior_covariances=cov_count,policy_cases=36,policy_results=plans,cross_prior_cases=324,cross_prior_results=cross,robust_budget_cases=4,robust_results=robust,conditional_oracle_checks=oracle_checks,model_revealed_bound_equal_cases=equal_oracle,belief_policy_cache_states=cache,actual_frontier=p["actual_frontier"],actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS)
