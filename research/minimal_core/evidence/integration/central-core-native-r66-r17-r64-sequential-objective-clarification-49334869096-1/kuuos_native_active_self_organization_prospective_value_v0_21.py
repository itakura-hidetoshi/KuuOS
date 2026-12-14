"""R60: success-preserving information for a separate hypothetical future decision.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The four-state latent model is fixed and synthetic. The future decision is an
offline counterfactual, not an actual new request, retry, worker or resource grant.
Only the finite R58 common-policy catalogue at design prior 4 is considered.
"""
import hashlib,itertools,json
from fractions import Fraction as Q
from functools import lru_cache
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
COST=(2,2,2,1,1,1,1,2,2)
EXT=(True,True,True,False,False,False,False,True,True)
PRIORS=(Q(1,4),Q(1,2),Q(3,4));BUDGETS=(13,14,16,18);ALL=511
MODES=("R58_BASELINE","COST_FIRST_INFORMATION","WEIGHTED_1","WEIGHTED_4","WEIGHTED_16","WEIGHTED_64","WEIGHTED_256","COST_FIRST_FUTURE_VALUE","FUTURE_VALUE_MINUS_COST")
REWARDS=(32,128,512)
ACTS=("ABSTAIN","FROZEN_BUDGET_14","FROZEN_BUDGET_16","FROZEN_BUDGET_18")
ZERO=(Q(),)*4
def need(ok,label):
    if not ok:raise ValueError("R60-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def ss(x):return list(map(str,x))
def evaluate(inp,r59,r58,p57,g,ir,ref):
    need(inp["schema"]=="r60-prospective-decision-value-input-v1" and inp["memory_head"]==r59["memory_head"]==r58["memory_head"]==g["memory_head"]==JOIN and inp["checkpoint_digest"]==r59["checkpoint_digest"]==r58["checkpoint_digest"]==g["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(r59) and inp["parent_summary_digest"]==dig(ir["fresh"]) and inp["prior_git_archives"]==48 and inp["raw_failure_artifacts"]==1,"input")
    need(r59["status"]=="R59_CONDITIONAL_SUCCESS_PRESERVING_INFORMATION_COST" and r58["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and p57["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and ir["status"]=="R59_INDEPENDENT_INFORMATION_COST_PASS" and ir["sandbox"]==ir["fresh"] and ir["policy_cases_checked"]==504 and ir["cross_prior_cost_cases_checked"]==4536 and ir["fresh"]["strict_cost_information_tradeoff_cases"]==81 and ir["fresh"]["cost_first_information_improvement_cases"]==0,"parent")
    for t in (r59,r58,ir,ir["fresh"]):need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"parent_scope")
    need(tuple(ref.NAMES)==NAMES and tuple(ref.COST)==COST and tuple(ref.EXT)==EXT and tuple(n for n,w in ref.MODES)==MODES[:7],"reference_schema")
    need(p57["task_costs"]==dict(zip(NAMES,COST)) and p57["task_external"]==dict(zip(NAMES,EXT)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"],"model")
    K=tuple(tuple(tuple(map(Q,m[("external" if EXT[i] else "evidence")+"_"+z])) for m in p57["models"] for z in ("low","high")) for i in range(9))
    need(all(sum(row)==1 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    frontier=ref.graph(g);rv,rf,conv,channel,_=ref.solver(frontier,K)
    roots={(t["budget"],t["policy_id"]):t for t in r58["policy_results"]}
    old={(t["budget"],t["prior_id"],t["mode"]):t for t in r59["policy_results"]}
    need(len(roots)==36 and len(old)==252,"parent_tables")
    # Frozen downstream choices: same catalogue and design prior under every posterior.
    downstream=[(ZERO,ZERO)]
    for B in (14,16,18):
        row=roots[B,4];sv=tuple(map(Q,row["conditional_review_probability"]));cc=tuple(map(Q,row["conditional_expected_spend"]))
        need(sv==tuple(conv(ALL,B,h) for h in range(4)) and all(0<=x<=B for x in cc),"future_policy")
        downstream.append((sv,cc))
    downstream_rows=[dict(action=a,conditional_completion=ss(s),conditional_cost=ss(c),design_prior_id=None if i==0 else 4) for i,(a,(s,c)) in enumerate(zip(ACTS,downstream,strict=True))]
    grid=[(l,q,((1-l)*(1-q),(1-l)*q,l*(1-q),l*q)) for l,q in itertools.product(PRIORS,PRIORS)]
    floor={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    plans=[];groups=[];utilities=[];cache=[];ref_checks=0;new_checks=0;zero=0;positive=0;net_improved=0;free_improved=0;rank_obstruction=0;strict_reverse=0
    for R in REWARDS:
        payoff=tuple(tuple(R*s[h]-c[h] for h in range(4)) for s,c in downstream)
        utilities.append(dict(reward=R,actions=[dict(action=a,conditional_utility=ss(v)) for a,v in zip(ACTS,payoff,strict=True)]))
        @lru_cache(None)
        def best(p):
            vals=tuple(dot(p,a) for a in payoff);v=max(vals);return v,vals.index(v)
        def stop(m,b):return m==ALL or b<floor[m]
        # A value is (current success, current cost, expected future optimal utility, ties).
        def terminal_value(p,done):return (Q(int(done)),Q(),best(p)[0],())
        @lru_cache(None)
        def opt(m,b,p):
            need(m in frontier and b>=0 and sum(p)==1 and min(p)>0,"state")
            if stop(m,b):
                v=terminal_value(p,m==ALL);return v,v
            options=[]
            target=dot(p,tuple(conv(ALL^m,b,h) for h in range(4)))
            for i in frontier[m]:
                if COST[i]>b:continue
                ch,_=channel(i,p)
                rows=[]
                for k,a,t in ch:
                    v=(terminal_value(t,False),)*2 if k==2 else opt(m|1<<i if k==0 else m,b-COST[i],t)
                    rows.append((a,v))
                vals=[]
                for j in range(2):
                    x,y,z=tuple(sum((a*v[j][n] for a,v in rows),Q()) for n in range(3))
                    need(x==target and 0<x<=1 and 0<=y+COST[i]<=b,"opt_success")
                    vals.append((x,y+COST[i],z,(i,)))
                options.append(vals)
            need(bool(options),"frontier")
            result=[]
            for j in range(2):
                def key(v):return (v[0],-v[1],v[2]) if j==0 else (v[0],v[2]-v[1],-v[1])
                a=[v[j] for v in options];high=max(map(key,a));ties=tuple(x[3][0] for x in a if key(x)==high)
                winner=min((x for x in a if key(x)==high),key=lambda x:x[3][0])
                result.append(winner[:3]+(ties,))
            return tuple(result)
        def terminal(p,done):
            v,i=best(p);actions=tuple(Q(int(j==i)) for j in range(4))
            return Q(int(done)),Q(),v,Q(),actions,p
        @lru_cache(None)
        def measure(m,b,p,k):
            if stop(m,b):return terminal(p,m==ALL)
            ties=rv(m,b,p)[k][6] if k<7 else opt(m,b,p)[k-7][3]
            need(bool(ties),"selected")
            i=ties[0];ch,gain=channel(i,p)
            rows=[(a,terminal(t,False) if o==2 else measure(m|1<<i if o==0 else m,b-COST[i],t,k)) for o,a,t in ch]
            s,c,v,G=tuple(sum((a*x[n] for a,x in rows),Q()) for n in range(4))
            dist=tuple(sum((a*x[4][h] for a,x in rows),Q()) for h in range(4))
            posterior_mean=tuple(sum((a*x[5][h] for a,x in rows),Q()) for h in range(4))
            need(posterior_mean==p and sum(dist)==1 and s==dot(p,tuple(conv(ALL^m,b,h) for h in range(4))) and 0<=c+COST[i]<=b,"replay_martingale")
            return s,c+COST[i],v,G+gain[0],dist,posterior_mean
        for b in BUDGETS:
            for j,(l,q,p) in enumerate(grid):
                prior_value,prior_action=best(p)
                perfect=sum((p[h]*max(v[h] for v in payoff) for h in range(4)),Q())
                results=[];baseline=None
                for k,mode in enumerate(MODES):
                    s,c,v,G,dist,mean=measure(0,b,p,k)
                    ties=rv(0,b,p)[k][6] if k<7 else opt(0,b,p)[k-7][3]
                    need(mean==p and s==Q(roots[b,j]["review_probability"]) and prior_value<=v<=perfect and 0<=G<=1-dot(p,p),"root_bounds")
                    evsi=v-prior_value;net=evsi-c
                    if k<7:
                        t=old[b,j,mode]
                        need(s==Q(t["review_probability"]) and c==Q(t["expected_spend"]) and G==Q(t["joint_brier_reduction"]) and [NAMES[i] for i in ties]==t["optimal_first_tasks"],"r59_policy_replay")
                        ref_checks+=1
                    else:
                        need(opt(0,b,p)[k-7][:3]==(s,c,v),"new_policy_replay");new_checks+=1
                    if k==0:baseline=(c,v,G,net)
                    if k==7:
                        need(c==baseline[0] and v>=baseline[1],"future_cost_first")
                        free_improved+=int(v>baseline[1])
                    if k==8:
                        need(net>=max(Q(t["net_decision_value_minus_current_cost"]) for t in results),"net_optimality")
                        net_improved+=int(net>baseline[3])
                    zero+=int(evsi==0);positive+=int(evsi>0)
                    row=dict(reward=R,budget=b,prior_id=j,joint_prior=ss(p),mode=mode,review_probability=str(s),expected_current_cost=str(c),joint_brier_reduction=str(G),future_prior_optimum=str(prior_value),future_prior_action=ACTS[prior_action],future_posterior_optimum_expectation=str(v),future_perfect_information_upper=str(perfect),future_decision_value=str(evsi),net_decision_value_minus_current_cost=str(net),future_action_distribution=dict(zip(ACTS,ss(dist),strict=True)),future_action_switch_probability=str(1-dist[prior_action]),extra_cost_vs_r58=str(c-baseline[0]),extra_future_value_vs_r58=str(v-baseline[1]),extra_net_value_vs_r58=str(net-baseline[3]),optimal_first_tasks=[NAMES[i] for i in ties],synthetic_only=True,execution_permission=False)
                    results.append(row);plans.append(row)
                # More Brier information need not improve a specified downstream decision.
                weak=[];strict=[]
                for a,z in itertools.permutations(results[:7],2):
                    if Q(a["joint_brier_reduction"])>Q(z["joint_brier_reduction"]) and Q(a["future_decision_value"])<=Q(z["future_decision_value"]):
                        weak.append([a["mode"],z["mode"]])
                        if Q(a["future_decision_value"])<Q(z["future_decision_value"]):strict.append([a["mode"],z["mode"]])
                rank_obstruction+=len(weak);strict_reverse+=len(strict)
                groups.append(dict(reward=R,budget=b,prior_id=j,strict_brier_nonimproving_decision_pairs=weak,strict_reversal_pairs=strict,distinct_future_values=len({x["future_decision_value"] for x in results}),cost_first_improves_future_value=Q(results[7]["extra_future_value_vs_r58"])>0,net_optimal_improves_net_value=Q(results[8]["extra_net_value_vs_r58"])>0,execution_permission=False))
        cache.append(dict(reward=R,optimization_states=opt.cache_info().currsize,replay_states=measure.cache_info().currsize,downstream_beliefs=best.cache_info().currsize))
        opt.cache_clear();measure.cache_clear();best.cache_clear()
    need(len(plans)==972 and len(groups)==108 and ref_checks==756 and new_checks==216 and zero+positive==972,"coverage")
    ref_states=rv.cache_info().currsize
    rv.cache_clear();rf.cache_clear();conv.cache_clear();channel.cache_clear()
    return dict(schema="r60-prospective-decision-value-v1",status="R60_CONDITIONAL_PROSPECTIVE_DECISION_VALUE",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r59),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=48,raw_failure_artifacts=1,model_scope=r59["model_scope"],cost_scope=r59["cost_scope"],prior_scope=r59["prior_scope"],retry_scope=r59["retry_scope"],current_stopping_scope=r59["stopping_scope"],future_scope="SEPARATE_HYPOTHETICAL_FUTURE_REVIEW_SHARED_FIXED_LATENT_STATE_CONDITIONAL_INDEPENDENCE_ASSUMED_NOT_ACTUAL_RETRY",future_catalogue_scope="FOUR_FROZEN_COMMON_ACTIONS_NOT_UNRESTRICTED_FUTURE_POLICY_OPTIMUM",utility_scope="SYNTHETIC_COMPLETION_REWARD_MINUS_ABSTRACT_COST_NOT_AUTHORIZED",objective_scope="CURRENT_SUCCESS_FIRST_THEN_COST_FIRST_FUTURE_VALUE_OR_FUTURE_VALUE_MINUS_CURRENT_COST",rewards=list(REWARDS),modes=list(MODES),downstream_actions=downstream_rows,downstream_utilities=utilities,policy_cases=972,group_cases=108,reference_policy_checks=756,new_policy_checks=216,zero_decision_value_cases=zero,positive_decision_value_cases=positive,free_future_value_improvements=free_improved,net_value_improvements=net_improved,strict_brier_nonimproving_decision_pairs=rank_obstruction,strict_brier_decision_reversal_pairs=strict_reverse,cache_states=cache,reference_cache_states=ref_states,policy_results=plans,group_results=groups,actual_frontier=r59["actual_frontier"],actual_future_review_executed=False,dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**SCOPE,**FLAGS)
