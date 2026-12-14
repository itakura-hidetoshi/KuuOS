"""R61: common prospective policies with uncertain future objectives.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
A separate hypothetical future decision, not an actual retry or execution.
The reward scenario is independent of the four-state latent acquisition model
and unobserved throughout current acquisition. Two future revelation regimes
are evaluated separately. The objective weights are synthetic, not authorized.
"""
import hashlib,itertools,json
from fractions import Fraction as Q
from functools import lru_cache
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",actual_future_review_executed=False)
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
COST=(2,2,2,1,1,1,1,2,2);EXT=(True,True,True,False,False,False,False,True,True)
PRIORS=(Q(1,4),Q(1,2),Q(3,4));BUDGETS=(13,14,16,18);ALL=511
REWARDS=(32,128,512);ACTS=("ABSTAIN","FROZEN_BUDGET_14","FROZEN_BUDGET_16","FROZEN_BUDGET_18")
WEIGHTS=(("UNIFORM",(Q(1,3),)*3),("LOW_HEAVY",(Q(1,2),Q(1,4),Q(1,4))),("MID_HEAVY",(Q(1,4),Q(1,2),Q(1,4))),("HIGH_HEAVY",(Q(1,4),Q(1,4),Q(1,2))))
# Three known-objective benchmarks are not policies that can observe the
# actual objective during current acquisition. Each is frozen as a candidate.
MODES=("R58_BASELINE",)+tuple("FIXED_REWARD_"+str(r) for r in REWARDS)+tuple("REVEALED_"+n for n,w in WEIGHTS)+tuple("HIDDEN_"+n for n,w in WEIGHTS)
def need(ok,label):
    if not ok:raise ValueError("R61-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def ss(v):return list(map(str,v))
def evaluate(inp,r60,r58,p57,g,ir,ref):
    need(inp["schema"]=="r61-objective-uncertain-value-input-v1" and inp["memory_head"]==r60["memory_head"]==r58["memory_head"]==g["memory_head"]==JOIN and inp["checkpoint_digest"]==r60["checkpoint_digest"]==r58["checkpoint_digest"]==g["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(r60) and inp["parent_summary_digest"]==dig(ir["fresh"]) and inp["prior_git_archives"]==50 and inp["raw_failure_artifacts"]==1,"input")
    need(r60["status"]=="R60_CONDITIONAL_PROSPECTIVE_DECISION_VALUE" and ir["status"]=="R60_INDEPENDENT_PROSPECTIVE_VALUE_PASS" and ir["sandbox"]==ir["fresh"] and ir["policy_cases_checked"]==1944 and ir["fresh"]["strict_brier_decision_reversal_pairs"]==10 and ir["fresh"]["positive_decision_value_cases"]==526 and r58["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and p57["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING","parent")
    for t in (r60,ir,ir["fresh"],r58):
        need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items() if k!="actual_future_review_executed" or t is not r58),"scope")
    need(r60["rewards"]==list(REWARDS) and tuple(ref.NAMES)==NAMES and tuple(ref.COST)==COST and tuple(ref.EXT)==EXT and tuple(ref.REWARDS)==REWARDS and tuple(ref.ACTS)==ACTS,"reference_schema")
    need(p57["task_costs"]==dict(zip(NAMES,COST)) and p57["task_external"]==dict(zip(NAMES,EXT)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"],"model")
    K=tuple(tuple(tuple(int(Q(x)*8) for x in m[("external" if EXT[i] else "evidence")+"_"+z]) for m in p57["models"] for z in ("low","high")) for i in range(9))
    need(all(sum(row)==8 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    frontier=ref.graph(g);complete,poly=ref.polynomial_oracle(K);floor={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    roots={(t["budget"],t["policy_id"]):t for t in r58["policy_results"]}
    old={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    need(len(roots)==36 and len(old)==972,"parent_tables")
    downstream=r60["downstream_actions"]
    need([t["action"] for t in downstream]==list(ACTS),"actions")
    sv=tuple(tuple(map(Q,t["conditional_completion"])) for t in downstream)
    cc=tuple(tuple(map(Q,t["conditional_cost"])) for t in downstream)
    need(sv[0]==cc[0]==(Q(),)*4,"abstain")
    for j,b in enumerate((14,16,18),1):
        need(downstream[j]["design_prior_id"]==4 and sv[j]==tuple(complete(ALL,b,h) for h in range(4)) and ss(cc[j])==roots[b,4]["conditional_expected_spend"],"frozen_downstream")
    payoff=tuple(tuple(tuple(R*s[h]-c[h] for h in range(4)) for s,c in zip(sv,cc,strict=True)) for R in REWARDS)
    need(r60["downstream_utilities"]==[dict(reward=R,actions=[dict(action=a,conditional_utility=ss(v)) for a,v in zip(ACTS,u,strict=True)]) for R,u in zip(REWARDS,payoff,strict=True)],"utility_binding")
    mixture_payoff=tuple(tuple(tuple(sum(w[r]*payoff[r][a][h] for r in range(3)) for h in range(4)) for a in range(4)) for name,w in WEIGHTS)
    @lru_cache(None)
    def decisions(p):
        revealed=tuple(max(dot(p,a) for a in u) for u in payoff)
        hidden=tuple(max(dot(p,a) for a in u) for u in mixture_payoff)
        need(all(dot(w,revealed)>=v for (_,w),v in zip(WEIGHTS,hidden,strict=True)),"revelation_inequality")
        return revealed,hidden
    @lru_cache(None)
    def channel(i,p):
        rows=[]
        for k in range(3):
            raw=tuple(p[h]*Q(K[i][h][k],8) for h in range(4));a=sum(raw)
            if a:rows.append((k,a,tuple(x/a for x in raw)))
        need(sum(a for k,a,t in rows)==1 and tuple(sum(a*t[h] for k,a,t in rows) for h in range(4))==p,"posterior_martingale")
        return tuple(rows)
    def stop(m,b):return m==ALL or b<floor[m]
    # Terminal objectives are fixed before current acquisition; no reward
    # index is exposed by the current outcome channel.
    @lru_cache(None)
    def terminal(p):
        rev,hid=decisions(p)
        utility=(Q(),)+rev+tuple(dot(w,rev) for n,w in WEIGHTS)+hid
        return tuple((u,Q(),()) for u in utility)
    @lru_cache(None)
    def success_vector(m,b):
        target=tuple(complete(ALL^m,b,h) for h in range(4))
        if stop(m,b):
            need(target==(Q(int(m==ALL)),)*4,"terminal_success")
        else:
            for i in frontier[m]:
                if COST[i]>b:continue
                # The fixed-latent success vector is invariant for every
                # admissible non-abstaining action and continuation.
                a=success_vector(m|1<<i,b-COST[i]);z=success_vector(m,b-COST[i])
                v=tuple(Q(K[i][h][0],8)*a[h]+Q(K[i][h][1],8)*z[h] for h in range(4))
                need(v==target,"action_success_invariance")
        return target
    @lru_cache(None)
    def opt(m,b,p):
        need(m in frontier and b>=0 and sum(p)==1 and min(p)>0,"state")
        if stop(m,b):return terminal(p)
        success_vector(m,b)
        options=[]
        for i in frontier[m]:
            if COST[i]>b:continue
            ch=channel(i,p);children=[(a,terminal(t) if k==2 else opt(m|1<<i if k==0 else m,b-COST[i],t)) for k,a,t in ch]
            vals=[]
            for j in range(len(MODES)):
                u=sum((a*v[j][0] for a,v in children),Q())
                c=Q(COST[i])+sum((a*v[j][1] for a,v in children),Q())
                need(0<=c<=b,"cost")
                vals.append((u,c,i))
            options.append(vals)
        need(bool(options),"frontier")
        result=[]
        for j in range(len(MODES)):
            candidates=[row[j] for row in options]
            def key(v):return v[0]-v[1],-v[1]
            high=max(map(key,candidates));ties=tuple(v[2] for v in candidates if key(v)==high)
            chosen=min((v for v in candidates if key(v)==high),key=lambda v:v[2])
            result.append((chosen[0],chosen[1],ties))
        return tuple(result)
    def terminal_measure(p,done):
        rev,hid=decisions(p)
        return (Q(int(done)),)*4,(Q(),)*4,rev,hid,p
    @lru_cache(None)
    def measure(m,b,p,j):
        if stop(m,b):return terminal_measure(p,m==ALL)
        ties=opt(m,b,p)[j][2];need(bool(ties),"selected")
        i=ties[0]
        rows=[(k,a,terminal_measure(t,False) if k==2 else measure(m|1<<i if k==0 else m,b-COST[i],t,j)) for k,a,t in channel(i,p)]
        v=tuple(sum((Q(K[i][h][k],8)*x[0][h] for k,a,x in rows),Q()) for h in range(4))
        c=tuple(Q(COST[i])+sum((Q(K[i][h][k],8)*x[1][h] for k,a,x in rows),Q()) for h in range(4))
        rev=tuple(sum((a*x[2][h] for k,a,x in rows),Q()) for h in range(3))
        hid=tuple(sum((a*x[3][h] for k,a,x in rows),Q()) for h in range(4))
        mean=tuple(sum((a*x[4][h] for k,a,x in rows),Q()) for h in range(4))
        need(v==success_vector(m,b) and mean==p and all(0<=x<=b for x in c) and all(dot(w,rev)>=u for (_,w),u in zip(WEIGHTS,hid,strict=True)),"common_policy_replay")
        return v,c,rev,hid,mean
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(PRIORS,PRIORS)]
    plans=[];groups=[];reward_count=mixture_count=parent_checks=0;closed=0;positive_gap=0;revealed_switch=0;strict_cost=0
    for b in BUDGETS:
        for j,p in enumerate(grid):
            prior_rev,prior_hid=decisions(p);W=opt(0,b,p)
            perfect=tuple(sum((p[h]*max(a[h] for a in u) for h in range(4)),Q()) for u in payoff)
            known=tuple(Q(old[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in REWARDS)
            rows=[];netrows=[]
            for k,mode in enumerate(MODES):
                v,cvec,rev,hid,mean=measure(0,b,p,k);c=dot(p,cvec);prob=dot(p,v)
                need(mean==p and prob==Q(roots[b,j]["review_probability"]) and ss(v)==roots[b,j]["conditional_review_probability"],"root_success")
                selected_value=(Q(),)+rev+tuple(dot(w,rev) for n,w in WEIGHTS)+hid
                need(W[k][:2]==(selected_value[k],c),"fixed_objective_replay")
                ev=tuple(x-u for x,u in zip(rev,prior_rev,strict=True));net=tuple(x-c for x in ev)
                regret=tuple(o-x for o,x in zip(known,net,strict=True));need(all(x>=0 for x in regret),"known_objective_upper")
                need(all(u<=v0<=mx for u,v0,mx in zip(prior_rev,rev,perfect,strict=True)),"evsi_bounds")
                if k==0:
                    for i,R in enumerate(REWARDS):
                        t=old[R,b,j,"R58_BASELINE"];need(c==Q(t["expected_current_cost"]) and rev[i]==Q(t["future_posterior_optimum_expectation"]) and ev[i]==Q(t["future_decision_value"]) and [NAMES[i] for i in W[k][2]]==t["optimal_first_tasks"],"baseline_parent")
                        parent_checks+=1
                if 1<=k<=3:
                    t=old[REWARDS[k-1],b,j,"FUTURE_VALUE_MINUS_COST"]
                    need(c==Q(t["expected_current_cost"]) and rev[k-1]==Q(t["future_posterior_optimum_expectation"]) and net[k-1]==known[k-1] and [NAMES[i] for i in W[k][2]]==t["optimal_first_tasks"],"known_parent")
                    parent_checks+=1
                rr=[dict(reward=R,prior_value=str(prior_rev[i]),posterior_value_expectation=str(rev[i]),perfect_information_upper=str(perfect[i]),decision_value=str(ev[i]),net_decision_value=str(net[i]),regret_vs_known_objective=str(regret[i])) for i,R in enumerate(REWARDS)]
                mr=[]
                for i,(n,w) in enumerate(WEIGHTS):
                    rp=dot(w,prior_rev);re=dot(w,rev);hp=prior_hid[i];he=hid[i]
                    # Separate absolute revelation value from difference in EVSI.
                    need(rp>=hp and re>=he and he>=hp and re>=rp,"revelation_bounds")
                    mr.append(dict(weight_id=n,weights=ss(w),revealed_prior_value=str(rp),hidden_prior_value=str(hp),revealed_terminal_expectation=str(re),hidden_terminal_expectation=str(he),prior_revelation_value=str(rp-hp),terminal_revelation_value=str(re-he),revealed_evsi=str(re-rp),hidden_evsi=str(he-hp),revealed_net=str(re-rp-c),hidden_net=str(he-hp-c),revealed_absolute_net=str(re-c),hidden_absolute_net=str(he-c),known_objective_weighted_net_upper=str(dot(w,known)),revealed_weighted_regret=str(dot(w,regret))))
                reward_count+=len(rr);mixture_count+=len(mr)
                row=dict(budget=b,prior_id=j,joint_prior=ss(p),mode=mode,review_probability=str(prob),conditional_review_probability=ss(v),expected_current_cost=str(c),conditional_current_cost=ss(cvec),optimal_first_tasks=[NAMES[i] for i in W[k][2]],reward_evaluations=rr,mixture_evaluations=mr,worst_objective_regret=str(max(regret)),synthetic_only=True,execution_permission=False)
                plans.append(row);rows.append(row);netrows.append((net,regret))
            mixture_bounds=[]
            for i,(n,w) in enumerate(WEIGHTS):
                re=rows[4+i]["mixture_evaluations"][i];hi=rows[8+i]["mixture_evaluations"][i]
                rev_opt=Q(re["revealed_absolute_net"]);hid_opt=Q(hi["hidden_absolute_net"])
                need(rev_opt==max(Q(t["mixture_evaluations"][i]["revealed_absolute_net"]) for t in rows) and hid_opt==max(Q(t["mixture_evaluations"][i]["hidden_absolute_net"]) for t in rows) and rev_opt>=hid_opt,"mixture_optimality")
                # Lower bound: max_r regret >= weighted average regret for
                # every common current policy; revealed mixture optimum
                # minimizes the latter over the full stated finite horizon class.
                lb=dot(w,known)-Q(re["revealed_net"]);need(lb>=0,"weighted_regret_lower")
                mixture_bounds.append(dict(weight_id=n,weighted_regret_lower_bound=str(lb),optimal_revealed_absolute_net=str(rev_opt),optimal_hidden_absolute_net=str(hid_opt),optimized_objective_revelation_gap=str(rev_opt-hid_opt),revealed_first_tasks=rows[4+i]["optimal_first_tasks"],hidden_first_tasks=rows[8+i]["optimal_first_tasks"]))
                positive_gap+=int(rev_opt>hid_opt);revealed_switch+=int(rows[4+i]["optimal_first_tasks"]!=rows[8+i]["optimal_first_tasks"])
            lower=max(Q(t["weighted_regret_lower_bound"]) for t in mixture_bounds)
            upper=min(Q(t["worst_objective_regret"]) for t in rows)
            need(0<=lower<=upper,"minimax_bounds")
            closed+=int(lower==upper)
            selected=[t["mode"] for t in rows if Q(t["worst_objective_regret"])==upper]
            base_reg=Q(rows[0]["worst_objective_regret"]);strict_cost+=int(upper<base_reg)
            groups.append(dict(budget=b,prior_id=j,mixture_bounds=mixture_bounds,unrestricted_common_policy_minimax_regret_lower=str(lower),catalogue_minimax_regret_upper=str(upper),minimax_gap=str(upper-lower),catalogue_minimax_modes=selected,baseline_worst_objective_regret=str(base_reg),strict_regret_improvement_vs_baseline=upper<base_reg,minimax_status="EXACT_BOUNDS_MEET_FOR_STATED_FINITE_CLASS" if lower==upper else "BOUNDED_NOT_CERTIFIED_OPTIMAL",execution_permission=False))
    need((len(plans),len(groups),reward_count,mixture_count,parent_checks)==(432,36,1296,1728,216),"coverage")
    cache=dict(policy_states=opt.cache_info().currsize,fixed_replay_states=measure.cache_info().currsize,success_vector_states=success_vector.cache_info().currsize,channel_states=channel.cache_info().currsize,decision_beliefs=decisions.cache_info().currsize)
    for f in (opt,measure,success_vector,channel,decisions,terminal,complete,poly):f.cache_clear()
    return dict(schema="r61-objective-uncertain-value-v1",status="R61_CONDITIONAL_OBJECTIVE_UNCERTAIN_DECISION_VALUE",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r60),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=50,raw_failure_artifacts=1,model_scope=r60["model_scope"],future_scope=r60["future_scope"],future_catalogue_scope=r60["future_catalogue_scope"],current_stopping_scope=r60["current_stopping_scope"],cost_scope=r60["cost_scope"],retry_scope=r60["retry_scope"],objective_scope="FIXED_SYNTHETIC_REWARD_SCENARIO_INDEPENDENT_OF_LATENT_MODEL_AND_CURRENT_OBSERVATIONS_NOT_AUTHORIZED",revelation_scope="CURRENT_POLICY_CANNOT_OBSERVE_REWARD_FUTURE_REVEALED_OR_HIDDEN_ACTION_CHOICE_SEPARATE",robust_scope="COMMON_POLICY_MINIMAX_REGRET_LOWER_FROM_WEIGHTED_OPTIMA_UPPER_FROM_FINITE_CATALOGUE_NO_UNPROVEN_EQUALITY",rewards=list(REWARDS),weights=[dict(id=n,weights=ss(w)) for n,w in WEIGHTS],modes=list(MODES),policy_cases=432,group_cases=36,reward_evaluation_cases=1296,mixture_evaluation_cases=1728,parent_policy_checks=216,closed_minimax_bound_cases=closed,positive_optimized_objective_revelation_gap_cases=positive_gap,revealed_hidden_first_task_difference_cases=revealed_switch,strict_minimax_regret_improvement_cases=strict_cost,cache_states=cache,policy_results=plans,group_results=groups,actual_frontier=r60["actual_frontier"],dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**SCOPE,**FLAGS)
