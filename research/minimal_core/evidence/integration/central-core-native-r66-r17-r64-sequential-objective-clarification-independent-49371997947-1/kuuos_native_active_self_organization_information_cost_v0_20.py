"""R59: success-preserving acquisition, cost and epistemic value.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Finite, synthetic, fixed latent model. Stop when complete, declined, or no
possible completion within the remaining budget. No real retry or dispatch.
Primary objective: completion probability. Secondary objectives are explicitly
synthetic: cost first, cost then joint Brier gain, or lambda*gain - cost.
Shannon information is measured separately, never used as an exact comparator.
"""
import hashlib,itertools,json,math
from fractions import Fraction as Q
from functools import lru_cache
from typing import NamedTuple
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2)
EXT=(True,True,True,False,False,False,False,True,True)
EXTERNAL=((2,4,2),(6,1,1),(1,4,3),(4,2,2))
INTERNAL=((4,4,0),(7,1,0),(3,5,0),(6,2,0))
PRIORS=(Q(1,4),Q(1,2),Q(3,4));BUDGETS=(13,14,16,18)
MODES=(("R58_BASELINE",0),("COST_FIRST_INFORMATION",0),("WEIGHTED_1",1),("WEIGHTED_4",4),("WEIGHTED_16",16),("WEIGHTED_64",64),("WEIGHTED_256",256))
ALL=511;ZERO=(Q(),)*4;ONE=(Q(1),)*4
def need(ok,label):
    if not ok:raise ValueError("R59-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def primitive(w):
    g=math.gcd(*w);need(g>0 and all(v>0 for v in w),"positive_mass")
    return tuple(v//g for v in w)
def mass(p):
    d=math.lcm(*(v.denominator for v in p))
    return primitive(tuple(int(x*d) for x in p))
def belief(l,q):return ((1-l)*(1-q),(1-l)*q,l*(1-q),l*q)
@lru_cache(None)
def distribution(w):return tuple(Q(x,sum(w)) for x in w)
def potential(p):
    return dot(p,p),(p[2]+p[3])**2,(p[1]+p[3])**2
def entropy(p):return -math.fsum(float(x)*math.log(float(x)) for x in p if x)
class V(NamedTuple):
    success:Q
    cost:Q
    joint2:Q
    model2:Q
    ready2:Q
    entropy:float
    conditional_success:tuple
    conditional_cost:tuple
    first:int|None
    ties:tuple
def terminal(w,done):
    p=distribution(w);a,m,z=potential(p)
    return V(Q(int(done)),Q(),a,m,z,entropy(p),ONE if done else ZERO,ZERO,None,())
def make_solver(frontier):
    floors={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    kernels=tuple(EXTERNAL if EXT[i] else INTERNAL for i in range(9))
    kernels_q=tuple(tuple(tuple(Q(x,8) for x in row) for row in k) for k in kernels)
    @lru_cache(None)
    def terminal_cached(w,done):return terminal(w,done)
    @lru_cache(None)
    def solve(m,b,w):
        need(m in frontier and b>=0 and primitive(w)==w,"state")
        if m==ALL or b<floors[m]:
            t=terminal_cached(w,m==ALL);return (t,)*len(MODES)
        p=distribution(w);options=[]
        for i in frontier[m]:
            if COST[i]>b:continue
            K=kernels[i];L=kernels_q[i];branches=[]
            for k in range(3):
                ww=tuple(w[h]*K[h][k] for h in range(4))
                if not any(ww):continue
                t=primitive(ww);prob=Q(sum(ww),8*sum(w))
                if k==2:children=(terminal_cached(t,False),)*len(MODES)
                else:children=solve(m|1<<i if k==0 else m,b-COST[i],t)
                branches.append((k,prob,children))
            need(sum(a for k,a,t in branches)==1,"kernel_mass")
            results=[]
            for j in range(len(MODES)):
                rows=[(k,a,t[j]) for k,a,t in branches]
                sv=tuple(sum((L[h][k]*v.conditional_success[h] for k,a,v in rows),Q()) for h in range(4))
                cv=tuple(Q(COST[i])+sum((L[h][k]*v.conditional_cost[h] for k,a,v in rows),Q()) for h in range(4))
                suc=dot(p,sv);cost=dot(p,cv)
                need(suc==sum((a*v.success for k,a,v in rows),Q()) and cost==COST[i]+sum((a*v.cost for k,a,v in rows),Q()),"conditional_scalar_agreement")
                j2,m2,z2=tuple(sum((a*v[idx] for k,a,v in rows),Q()) for idx in (2,3,4))
                ent=math.fsum(float(a)*v.entropy for k,a,v in rows)
                need(0<suc<=1 and 0<=cost<=b and all(0<=v<=1 for v in sv) and all(0<=v<=b for v in cv),"action_bounds")
                results.append(V(suc,cost,j2,m2,z2,ent,sv,cv,i,()))
            options.append(tuple(results))
        need(bool(options),"feasible_frontier")
        # Every permissible first action, followed by a success-maximizing
        # continuation, must preserve the same completion probability.
        need(len({v.success for row in options for v in row})==1,"success_invariance")
        best=[]
        for j,(_,lam) in enumerate(MODES):
            candidates=[row[j] for row in options]
            def key(v):
                if j==0:return v.success,-v.cost
                if j==1:return v.success,-v.cost,v.joint2
                return v.success,lam*v.joint2-v.cost,-v.cost
            high=max(map(key,candidates))
            tied=tuple(v.first for v in candidates if key(v)==high)
            chosen=min((v for v in candidates if key(v)==high),key=lambda v:v.first)
            best.append(chosen._replace(ties=tied))
        return tuple(best)
    return solve,terminal_cached
def evaluate(inp,r,g,ir):
    need(inp["schema"]=="r59-success-preserving-information-cost-input-v1" and inp["memory_head"]==r["memory_head"]==g["memory_head"]==JOIN and inp["checkpoint_digest"]==r["checkpoint_digest"]==g["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(r) and inp["parent_summary_digest"]==dig(ir["fresh"]) and inp["prior_git_archives"]==46 and inp["raw_failure_artifacts"]==1,"input")
    need(r["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and ir["status"]=="R58_INDEPENDENT_ROBUST_ACQUISITION_PASS" and ir["sandbox"]==ir["fresh"] and r["model_revealed_bound_equal_cases"]==ir["fresh"]["model_revealed_bound_equal_cases"]==36 and ir["fresh"]["zero_grid_maximin_gap_cases"]==4 and ir["fresh"]["conditional_convolution_root_checks"]==144,"parent")
    for t in (r,ir,ir["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"parent_scope")
    graph=g["obligation_graph"]
    need(g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and tuple(t["id"] for t in graph["tasks"])==NAMES and tuple(tuple(NAMES.index(a) for a in t["requires"]) for t in graph["tasks"])==PRE,"graph")
    req=tuple(sum(1<<j for j in row) for row in PRE)
    frontier={m:tuple(i for i in range(9) if not m>>i&1 and m&req[i]==req[i]) for m in range(512) if all(not m>>i&1 or m&req[i]==req[i] for i in range(9))}
    observed={sum(1<<NAMES.index(a) for a in t["synthetic_completed"]):tuple(NAMES.index(a) for a in t["next_evidence_obligations"]) for t in graph["closed_states"]}
    need(frontier==observed and len(frontier)==47 and sum(map(len,frontier.values()))==104 and graph["actual_completed"]==[] and graph["actual_dispatch_allowed"] is graph["actual_request_ready"] is False and r["actual_frontier"]==graph["actual_frontier"],"graph_binding")
    old={(t["budget"],t["policy_id"]):t for t in r["policy_results"]};need(len(old)==36,"baseline")
    cv={t["budget"]:tuple(map(Q,t["conditional_success"])) for t in ir["fresh"]["convolution_rows"]}
    need(set(cv)==set(BUDGETS),"convolution_rows")
    grid=[(l,q,belief(l,q)) for l,q in itertools.product(PRIORS,PRIORS)]
    solve,term=make_solver(frontier)
    plans=[];groups=[];cross=[];robust=[];free=0;trade=0;changed=0;monotone=0
    for b in BUDGETS:
        cat=[]
        for j,(l,q,p) in enumerate(grid):
            vals=solve(0,b,mass(p));orig=old[b,j];base=vals[0];costfirst=vals[1];pj,pm,pz=potential(p);H=entropy(p)
            need(base.success==Q(orig["review_probability"]) and base.cost==Q(orig["expected_spend"]) and ss(base.conditional_success)==orig["conditional_review_probability"] and ss(base.conditional_cost)==orig["conditional_expected_spend"] and [NAMES[i] for i in base.ties]==orig["optimal_first_tasks"] and (NAMES[base.first] if base.first is not None else None)==orig["deterministic_first_task"],"r58_baseline_exact")
            need(costfirst.cost==base.cost and costfirst.joint2>=base.joint2,"cost_first")
            free+=int(costfirst.joint2>base.joint2)
            prev=costfirst;rows=[]
            for k,((name,lam),v) in enumerate(zip(MODES,vals,strict=True)):
                need(v.success==base.success and v.conditional_success==cv[b] and v.cost>=base.cost,"success_and_min_cost")
                a,m,z=v.joint2-pj,v.model2-pm,v.ready2-pz;mi=H-v.entropy
                need(0<=a<=1-pj and 0<=m<=p[2]+p[3]-pm and 0<=z<=p[1]+p[3]-pz and -2e-12<=mi<=H+2e-12,"information_bounds")
                if k>=2:
                    need(v.joint2>=prev.joint2 and v.cost>=prev.cost,"weighted_monotonicity")
                    need(all(lam*v.joint2-v.cost>=lam*u.joint2-u.cost for u in vals),"root_weight_optimality")
                    prev=v;monotone+=1
                    trade+=int(v.joint2>costfirst.joint2 and v.cost>base.cost)
                changed+=int(k>0 and v.first!=base.first)
                row=dict(budget=b,prior_id=j,conservative_prior=str(l),readiness_prior=str(q),joint_prior=ss(p),mode=name,weight=str(lam),review_probability=str(v.success),conditional_review_probability=ss(v.conditional_success),expected_spend=str(v.cost),conditional_expected_spend=ss(v.conditional_cost),joint_brier_reduction=str(a),model_variance_reduction=str(m),readiness_variance_reduction=str(z),shannon_information_nats=round(max(0.,mi),15),extra_cost_vs_r58=str(v.cost-base.cost),extra_joint_gain_vs_r58=str(v.joint2-base.joint2),first_task=NAMES[v.first] if v.first is not None else None,optimal_first_tasks=[NAMES[i] for i in v.ties],synthetic_only=True,execution_permission=False)
                rows.append(row);plans.append(row);cat.append((j,k,v))
            nondominated=[x["mode"] for x in rows if not any(Q(y["expected_spend"])<=Q(x["expected_spend"]) and Q(y["joint_brier_reduction"])>=Q(x["joint_brier_reduction"]) and (Q(y["expected_spend"])<Q(x["expected_spend"]) or Q(y["joint_brier_reduction"])>Q(x["joint_brier_reduction"])) for y in rows)]
            groups.append(dict(budget=b,prior_id=j,pareto_sampled_modes=nondominated,distinct_cost_gain_points=len({(x["expected_spend"],x["joint_brier_reduction"]) for x in rows}),cost_first_strict_information_improvement=costfirst.joint2>base.joint2,synthetic_only=True,execution_permission=False))
        costs=[]
        for j,k,v in cat:
            rows=[]
            for e,(l,q,p) in enumerate(grid):
                suc=dot(p,v.conditional_success);sp=dot(p,v.conditional_cost);oracle=old[b,e]
                need(suc==Q(oracle["review_probability"]) and Q(oracle["expected_spend"])<=sp<=b,"cross_prior")
                row=dict(budget=b,policy_prior_id=j,mode=MODES[k][0],evaluation_prior_id=e,review_probability=str(suc),expected_spend=str(sp),cost_regret_vs_prior_optimum=str(sp-Q(oracle["expected_spend"])))
                cross.append(row);rows.append(row)
            costs.append(dict(policy_prior_id=j,mode=MODES[k][0],worst_grid_spend=str(max(Q(x["expected_spend"]) for x in rows)),worst_grid_cost_regret=str(max(Q(x["cost_regret_vs_prior_optimum"]) for x in rows))))
        best=min(Q(x["worst_grid_spend"]) for x in costs);reg=min(Q(x["worst_grid_cost_regret"]) for x in costs)
        robust.append(dict(budget=b,sampled_policy_scores=costs,min_worst_grid_spend=str(best),min_worst_grid_cost_regret=str(reg),min_worst_grid_spend_policies=[dict(policy_prior_id=x["policy_prior_id"],mode=x["mode"]) for x in costs if Q(x["worst_grid_spend"])==best],min_worst_grid_regret_policies=[dict(policy_prior_id=x["policy_prior_id"],mode=x["mode"]) for x in costs if Q(x["worst_grid_cost_regret"])==reg],scope="SAMPLED_COMMON_POLICIES_ONLY_NOT_UNRESTRICTED_COST_MINIMAX",execution_permission=False))
    need(len(plans)==252 and len(groups)==36 and len(cross)==2268 and len(robust)==4 and monotone==180,"coverage")
    cache=solve.cache_info().currsize;solve.cache_clear();term.cache_clear();distribution.cache_clear()
    return dict(schema="r59-success-preserving-information-cost-v1",status="R59_CONDITIONAL_SUCCESS_PRESERVING_INFORMATION_COST",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=46,raw_failure_artifacts=1,model_scope=r["model_scope"],prior_scope=r["prior_scope"],retry_scope=r["retry_scope"],cost_scope=r["cost_scope"],stopping_scope="STOP_ON_COMPLETION_DECLINED_OR_IMPOSSIBLE_REMAINING_COST_FLOOR_NO_POST_FAILURE_EXPLORATION",objective_scope="PRIMARY_COMPLETION_EXACT_THEN_COST_OR_EXACT_JOINT_BRIER_GAIN_WEIGHTED_MINUS_COST",shannon_scope="NUMERICAL_MEASUREMENT_NOT_EXACT_SELECTION",weight_scope="SYNTHETIC_SENSITIVITY_NOT_AUTHORIZED_PREFERENCE",modes=[dict(id=n,weight=str(w)) for n,w in MODES],policy_cases=252,group_cases=36,cross_prior_cost_cases=2268,robust_cost_budget_cases=4,baseline_exact_cases=36,conditional_success_vector_checks=252,weighted_monotonicity_checks=monotone,cost_first_information_improvement_cases=free,strict_cost_information_tradeoff_cases=trade,first_task_changed_cases=changed,policy_cache_states=cache,policy_results=plans,group_results=groups,cross_prior_cost_results=cross,robust_cost_results=robust,actual_frontier=r["actual_frontier"],dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**SCOPE,**FLAGS)
