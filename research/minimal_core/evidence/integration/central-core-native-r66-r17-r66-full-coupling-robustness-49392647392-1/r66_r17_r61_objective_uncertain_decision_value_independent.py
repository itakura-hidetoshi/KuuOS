"""R61 independent: integer likelihood-mass regret recursion and common-policy replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R61 runtime import. Objectives are fixed synthetic scenarios, not authority.
Only the stated finite horizon, stopping class and downstream catalogue apply.
"""
import hashlib,importlib.util,itertools,json,math,os,sys,zipfile,copy
from pathlib import Path
from fractions import Fraction as Q
from functools import lru_cache
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a";HISTORICAL="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r61-objective-uncertain-decision-value-49286411723-1"
OLD_RUN=49286411723;OLD_HEAD="5ebefb2d22ad7fde3ab330f8ae89af5920180b25"
OLD_RUNNER="GitHub Actions 1000449744";OLD_BOOT="adff9000-f91b-4189-b08e-7d6712ea3c17"
ZIP="ea34b317130a9a2dafb766e739fd10281baab8d3f3b731b4f78ddde2b0f37319"
INPUT="0e3b0b09a4bcefabd285dd738a440bc2f44e2ab6ea6ee6bb1b4c19f289d28599"
REPORT="72e91cf44f16c18e2bc934466b03908036fa2be94c119a7b26c3ba5e2375dc56"
IR="6c986a8933b6efc141294c6290cbda1b52e66acaa5f8809576fcb930e01a68a4"
FILES={"r60-input.json":"c5a643a3f3b50290862290b88cbe0d290ce19ecc0c3877d720f1c77583a27647","r60-normal.json":"f789cb59126ffd761e70b446bef9d235fefe775e25a6278ea2cd1149cf37d36e","r60-optimized.json":"f789cb59126ffd761e70b446bef9d235fefe775e25a6278ea2cd1149cf37d36e","r60-main-context.json":"eff67dda54e401b4499ee588f2d1fa87824f5e8c863c951c651c8285e463d455","r59-input.json":"3b3a6c63d392eeeb91e600bc6e8bf846f80f85e88b4a076a60f4563408daaf3b","r59-normal.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r58-normal.json":"9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700","r57-normal.json":"0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab","r56-normal.json":"1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37","r59-r1-replay-agreement.json":"9fd6d20fd8a5052621b59dcc5ef6ccc45a984a31605f3056ab89ee1b7867c707","r59-r1-git-obstruction.json":"cea88a19cc882687344317bd1da104c8c8401fa197a5aaa1a7e1690221522556","r58-independent-r1-failure.zip":"feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"}
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",actual_future_review_executed=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT","R59_POLICY","R59_RESTORE","R59_INDEPENDENT","R60_POLICY","R60_RESTORE","R60_INDEPENDENT","R61_POLICY","R61_RESTORE","R61_INDEPENDENT")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2);EXT=(True,True,True,False,False,False,False,True,True)
REWARDS=(32,128,512);ACTS=("ABSTAIN","FROZEN_BUDGET_14","FROZEN_BUDGET_16","FROZEN_BUDGET_18")
WEIGHTS=(("UNIFORM",(Q(1,3),)*3),("LOW_HEAVY",(Q(1,2),Q(1,4),Q(1,4))),("MID_HEAVY",(Q(1,4),Q(1,2),Q(1,4))),("HIGH_HEAVY",(Q(1,4),Q(1,4),Q(1,2))))
MODES=("R58_BASELINE",)+tuple("FIXED_REWARD_"+str(r) for r in REWARDS)+tuple("REVEALED_"+n for n,w in WEIGHTS)+tuple("HIDDEN_"+n for n,w in WEIGHTS)
BUDGETS=(13,14,16,18);PRIORS=(Q(1,4),Q(1,2),Q(3,4));ALL=511;ZERO=(Q(),)*4
def need(ok,label):
    if not ok:raise ValueError("R61-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def oracle():
    p=HERE.with_name("r66_r17_r60_prospective_decision_value_independent.py")
    need(blob(p.read_bytes())=="72ef48242d942c3e68a64232b71bd4aae4b27419","parent_oracle_pin")
    s=importlib.util.spec_from_file_location("r61_a60",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def check(a,b,label="report"):
    if isinstance(b,dict):
        need(isinstance(a,dict) and set(a)==set(b),label+":fields")
        for k,v in b.items():check(a[k],v,label+"."+k)
    elif isinstance(b,list):
        need(isinstance(a,list) and len(a)==len(b),label+":length")
        for x,y in zip(a,b,strict=True):check(x,y,label+"[]")
    else:need(type(a)==type(b) and a==b,label)
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def ss(v):return list(map(str,v))
def primitive(w):
    d=math.gcd(*w);need(d>0 and min(w)>0,"positive_mass")
    return tuple(x//d for x in w),d
def mass(p):
    d=math.lcm(*(x.denominator for x in p));return primitive(tuple(int(x*d) for x in p))[0]
def graph(g):
    # Fixed graph independently enumerated by reachable ideals.
    ts=g["obligation_graph"]["tasks"]
    need(tuple(t["id"] for t in ts)==NAMES and tuple(tuple(NAMES.index(a) for a in t["requires"]) for t in ts)==PRE,"graph_tasks")
    f={};todo=[0]
    while todo:
        m=todo.pop()
        if m in f:continue
        enabled=tuple(i for i,r in enumerate(PRE) if not m>>i&1 and all(m>>j&1 for j in r))
        f[m]=enabled;todo.extend(m|1<<i for i in enabled)
    recorded={sum(1<<NAMES.index(x) for x in t["synthetic_completed"]):tuple(NAMES.index(x) for x in t["next_evidence_obligations"]) for t in g["obligation_graph"]["closed_states"]}
    need(f==recorded and len(f)==47 and sum(map(len,f.values()))==104,"graph")
    need(g["obligation_graph"]["actual_completed"]==[] and g["obligation_graph"]["actual_request_ready"] is g["obligation_graph"]["actual_dispatch_allowed"] is False,"actual_graph")
    return f
def solver(f,K,payoff,mixture,complete):
    floor={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in f}
    perfect=tuple(tuple(max(a[h] for a in u) for h in range(4)) for u in payoff)
    hidden_perfect=tuple(tuple(max(a[h] for a in u) for h in range(4)) for u in mixture)
    def stop(m,b):return m==ALL or b<floor[m]
    @lru_cache(None)
    def decision(w):
        # Linear perfect-information value minus the best common action.
        u=tuple(max(dot(w,a) for a in v) for v in payoff)
        v=tuple(max(dot(w,a) for a in z) for z in mixture)
        r=tuple(dot(w,p)-x for p,x in zip(perfect,u,strict=True))
        t=tuple(dot(w,p)-x for p,x in zip(hidden_perfect,v,strict=True))
        need(all(x>=0 for x in r+t) and all(dot(z,u)>=x for (_,z),x in zip(WEIGHTS,v,strict=True)),"terminal_regret")
        return r,t
    def mode_regret(r,t):return (Q(),)+r+tuple(dot(w,r) for n,w in WEIGHTS)+t
    def terminal_opt(w):
        r,t=decision(w)
        return tuple((Q(),x,()) for x in mode_regret(r,t))
    def branches(i,w):
        for k in range(3):
            raw=tuple(w[h]*K[i][h][k] for h in range(4))
            if any(raw):
                v,d=primitive(raw);yield k,v,Q(d,8)
    @lru_cache(None)
    def success(m,b):
        s=tuple(complete(ALL^m,b,h) for h in range(4))
        if stop(m,b):need(s==(Q(int(m==ALL)),)*4,"terminal_success")
        else:
            for i in f[m]:
                a=success(m|1<<i,b-COST[i]);n=success(m,b-COST[i])
                need(s==tuple((K[i][h][0]*a[h]+K[i][h][1]*n[h])/8 for h in range(4)),"success_invariance")
        return s
    @lru_cache(None)
    def opt(m,b,w):
        need(m in f and b>=0 and primitive(w)[0]==w,"state")
        if stop(m,b):return terminal_opt(w)
        success(m,b);options=[]
        for i in f[m]:
            rows=[(q,terminal_opt(v) if k==2 else opt(m|1<<i if k==0 else m,b-COST[i],v)) for k,v,q in branches(i,w)]
            vals=[]
            for j in range(len(MODES)):
                cost=Q(sum(w)*COST[i])+sum((q*z[j][0] for q,z in rows),Q())
                regret=sum((q*z[j][1] for q,z in rows),Q())
                need(0<=cost<=b*sum(w) and regret>=0,"action_values")
                vals.append((cost,regret,i))
            options.append(vals)
        need(bool(options),"enabled")
        best=[]
        for j in range(len(MODES)):
            a=[v[j] for v in options];key=lambda x:(x[0]+x[1],x[0])
            v=min(map(key,a));ties=tuple(sorted(x[2] for x in a if key(x)==v))
            selected=min((x for x in a if key(x)==v),key=lambda x:x[2])
            best.append(selected[:2]+(ties,))
        return tuple(best)
    def terminal(w,done):
        r,t=decision(w);return (Q(int(done)),)*4,ZERO,r,t,tuple(map(Q,w))
    @lru_cache(None)
    def replay(m,b,w,j):
        if stop(m,b):return terminal(w,m==ALL)
        ties=opt(m,b,w)[j][2];need(bool(ties),"policy_choice");i=ties[0]
        s=[Q()]*4;c=[Q(COST[i])]*4;r=[Q()]*3;t=[Q()]*4;mean=[Q()]*4
        for k,v,q in branches(i,w):
            a=terminal(v,False) if k==2 else replay(m|1<<i if k==0 else m,b-COST[i],v,j)
            for h in range(4):
                x=Q(K[i][h][k],8);s[h]+=x*a[0][h];c[h]+=x*a[1][h]
                t[h]+=q*a[3][h];mean[h]+=q*a[4][h]
            for h in range(3):r[h]+=q*a[2][h]
        need(tuple(s)==success(m,b) and tuple(mean)==w and all(0<=x<=b for x in c),"fixed_replay")
        need(opt(m,b,w)[j][:2]==(dot(w,c),mode_regret(tuple(r),tuple(t))[j]),"mass_scalar_agreement")
        return tuple(s),tuple(c),tuple(r),tuple(t),tuple(mean)
    return opt,replay,decision,success,perfect,hidden_perfect
def derive(inp,r60,r58,p57,g,ir,report):
    need(inp==dict(schema="r61-objective-uncertain-value-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r60),parent_summary_digest=dig(ir["fresh"]),parent_file_sha256=FILES,parent_independent_result_sha256=IR,parent_final_receipt_blob="f4002e352e914dc90bee64503248db023c6e0758",prior_git_archives=50,raw_failure_artifacts=1),"input")
    need(r60["status"]=="R60_CONDITIONAL_PROSPECTIVE_DECISION_VALUE" and ir["status"]=="R60_INDEPENDENT_PROSPECTIVE_VALUE_PASS" and ir["sandbox"]==ir["fresh"] and ir["policy_cases_checked"]==1944 and ir["fresh"]["strict_brier_decision_reversal_pairs"]==10 and ir["fresh"]["positive_decision_value_cases"]==526 and r58["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and p57["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING","parent")
    for t in (r60,ir,ir["fresh"],r58):
        need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items() if k!="actual_future_review_executed" or t is not r58),"parent_scope")
    need(r60["memory_head"]==r58["memory_head"]==g["memory_head"]==ir["fresh"]["memory_head"]==JOIN and r60["checkpoint_digest"]==r58["checkpoint_digest"]==g["checkpoint_digest"]==ir["fresh"]["checkpoint_digest"]==CHECKPOINT,"memory")
    need(p57["task_costs"]==dict(zip(NAMES,COST)) and p57["task_external"]==dict(zip(NAMES,EXT)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"] and [m["id"] for m in p57["models"]]==["BASE_SYNTHETIC","CONSERVATIVE_SYNTHETIC"],"kernel_scope")
    K=tuple(tuple(tuple(int(Q(x)*8) for x in m[("external" if EXT[i] else "evidence")+"_"+z]) for m in p57["models"] for z in ("low","high")) for i in range(9))
    need(all(sum(row)==8 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    ref=oracle();f=graph(g);complete,poly=ref.polynomial_oracle(K)
    roots={(t["budget"],t["policy_id"]):t for t in r58["policy_results"]}
    old={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    need(len(roots)==36 and len(old)==972 and r60["rewards"]==list(REWARDS),"parent_tables")
    downstream=[(ZERO,ZERO)]
    for b in (14,16,18):
        row=roots[b,4];s=tuple(map(Q,row["conditional_review_probability"]));c=tuple(map(Q,row["conditional_expected_spend"]))
        need(s==tuple(complete(ALL,b,h) for h in range(4)) and all(0<=x<=b for x in c),"frozen_action");downstream.append((s,c))
    check(r60["downstream_actions"],[dict(action=a,conditional_completion=ss(s),conditional_cost=ss(c),design_prior_id=None if i==0 else 4) for i,(a,(s,c)) in enumerate(zip(ACTS,downstream,strict=True))],"frozen_actions")
    payoff=tuple(tuple(tuple(R*s[h]-c[h] for h in range(4)) for s,c in downstream) for R in REWARDS)
    check(r60["downstream_utilities"],[dict(reward=R,actions=[dict(action=a,conditional_utility=ss(v)) for a,v in zip(ACTS,u,strict=True)]) for R,u in zip(REWARDS,payoff,strict=True)],"payoff")
    # Objective hidden: affine reward mean, before the action maximum.
    mixture=tuple(tuple(tuple(sum(w[r]*payoff[r][a][h] for r in range(3)) for h in range(4)) for a in range(4)) for n,w in WEIGHTS)
    opt,replay,decision,success,perfect,hperfect=solver(f,K,payoff,mixture,complete)
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(PRIORS,PRIORS)]
    plans=[];groups=[];rc=mc=pc=closed=positive_gap=switch=improved=0
    for b in BUDGETS:
        for j,p in enumerate(grid):
            w=mass(p);W=sum(w);pr,ph=decision(w)
            upper=tuple(dot(p,v) for v in perfect);hupper=tuple(dot(p,v) for v in hperfect)
            prior_rev=tuple(u-x/W for u,x in zip(upper,pr,strict=True));prior_hid=tuple(u-x/W for u,x in zip(hupper,ph,strict=True))
            known=tuple(Q(old[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in REWARDS)
            rows=[]
            for k,name in enumerate(MODES):
                s,cv,r,t,mean=replay(0,b,w,k);c=dot(p,cv);prob=dot(p,s);ties=opt(0,b,w)[k][2]
                need(tuple(x/W for x in mean)==p and prob==Q(roots[b,j]["review_probability"]) and ss(s)==roots[b,j]["conditional_review_probability"],"root_replay")
                rev=tuple(u-x/W for u,x in zip(upper,r,strict=True));hid=tuple(u-x/W for u,x in zip(hupper,t,strict=True))
                ev=tuple((x-y)/W for x,y in zip(pr,r,strict=True));net=tuple(x-c for x in ev)
                regrets=tuple(a-z for a,z in zip(known,net,strict=True))
                need(all(x>=0 for x in regrets+ev) and all(a<=z<=u for a,z,u in zip(prior_rev,rev,upper,strict=True)) and ev==tuple(z-a for z,a in zip(rev,prior_rev,strict=True)),"known_objective_and_regret")
                if k==0:
                    for i,R in enumerate(REWARDS):
                        a=old[R,b,j,"R58_BASELINE"]
                        need(c==Q(a["expected_current_cost"]) and rev[i]==Q(a["future_posterior_optimum_expectation"]) and ev[i]==Q(a["future_decision_value"]) and [NAMES[x] for x in ties]==a["optimal_first_tasks"],"baseline")
                        pc+=1
                if 1<=k<=3:
                    a=old[REWARDS[k-1],b,j,"FUTURE_VALUE_MINUS_COST"]
                    need(c==Q(a["expected_current_cost"]) and rev[k-1]==Q(a["future_posterior_optimum_expectation"]) and net[k-1]==known[k-1] and [NAMES[x] for x in ties]==a["optimal_first_tasks"],"fixed_objective")
                    pc+=1
                rr=[dict(reward=R,prior_value=str(prior_rev[i]),posterior_value_expectation=str(rev[i]),perfect_information_upper=str(upper[i]),decision_value=str(ev[i]),net_decision_value=str(net[i]),regret_vs_known_objective=str(regrets[i])) for i,R in enumerate(REWARDS)]
                mr=[]
                for i,(n,z) in enumerate(WEIGHTS):
                    rp=dot(z,prior_rev);re=dot(z,rev);hp=prior_hid[i];he=hid[i]
                    need(rp>=hp and re>=he>=hp and re>=rp,"revelation")
                    mr.append(dict(weight_id=n,weights=ss(z),revealed_prior_value=str(rp),hidden_prior_value=str(hp),revealed_terminal_expectation=str(re),hidden_terminal_expectation=str(he),prior_revelation_value=str(rp-hp),terminal_revelation_value=str(re-he),revealed_evsi=str(re-rp),hidden_evsi=str(he-hp),revealed_net=str(re-rp-c),hidden_net=str(he-hp-c),revealed_absolute_net=str(re-c),hidden_absolute_net=str(he-c),known_objective_weighted_net_upper=str(dot(z,known)),revealed_weighted_regret=str(dot(z,regrets))))
                rc+=len(rr);mc+=len(mr)
                row=dict(budget=b,prior_id=j,joint_prior=ss(p),mode=name,review_probability=str(prob),conditional_review_probability=ss(s),expected_current_cost=str(c),conditional_current_cost=ss(cv),optimal_first_tasks=[NAMES[x] for x in ties],reward_evaluations=rr,mixture_evaluations=mr,worst_objective_regret=str(max(regrets)),synthetic_only=True,execution_permission=False)
                plans.append(row);rows.append(row)
            bounds=[]
            for i,(n,z) in enumerate(WEIGHTS):
                a=rows[4+i]["mixture_evaluations"][i];v=rows[8+i]["mixture_evaluations"][i]
                R=Q(a["revealed_absolute_net"]);H=Q(v["hidden_absolute_net"])
                need(R==max(Q(t["mixture_evaluations"][i]["revealed_absolute_net"]) for t in rows) and H==max(Q(t["mixture_evaluations"][i]["hidden_absolute_net"]) for t in rows) and R>=H,"mixture_optimality")
                # Weighted regret dual bound from the independently optimized
                # mixture, not a minimum restricted to the sampled catalogue.
                lb=Q(a["revealed_weighted_regret"]);need(lb==dot(z,known)-Q(a["revealed_net"]) and lb>=0,"dual_bound")
                bounds.append(dict(weight_id=n,weighted_regret_lower_bound=str(lb),optimal_revealed_absolute_net=str(R),optimal_hidden_absolute_net=str(H),optimized_objective_revelation_gap=str(R-H),revealed_first_tasks=rows[4+i]["optimal_first_tasks"],hidden_first_tasks=rows[8+i]["optimal_first_tasks"]))
                positive_gap+=int(R>H);switch+=int(rows[4+i]["optimal_first_tasks"]!=rows[8+i]["optimal_first_tasks"])
            low=max(Q(t["weighted_regret_lower_bound"]) for t in bounds);high=min(Q(t["worst_objective_regret"]) for t in rows)
            need(0<=low<=high,"bound")
            closed+=int(low==high);base=Q(rows[0]["worst_objective_regret"]);improved+=int(high<base)
            groups.append(dict(budget=b,prior_id=j,mixture_bounds=bounds,unrestricted_common_policy_minimax_regret_lower=str(low),catalogue_minimax_regret_upper=str(high),minimax_gap=str(high-low),catalogue_minimax_modes=[t["mode"] for t in rows if Q(t["worst_objective_regret"])==high],baseline_worst_objective_regret=str(base),strict_regret_improvement_vs_baseline=high<base,minimax_status="EXACT_BOUNDS_MEET_FOR_STATED_FINITE_CLASS" if low==high else "BOUNDED_NOT_CERTIFIED_OPTIMAL",execution_permission=False))
    need((len(plans),len(groups),rc,mc,pc,closed,positive_gap,switch,improved)==(432,36,1296,1728,216,30,144,6,2),"coverage")
    gaps=[dict(budget=t["budget"],prior_id=t["prior_id"],lower=t["unrestricted_common_policy_minimax_regret_lower"],upper=t["catalogue_minimax_regret_upper"],gap=t["minimax_gap"]) for t in groups if Q(t["minimax_gap"])>0]
    need(len(gaps)==6,"obstructions")
    expected=dict(schema="r61-objective-uncertain-value-v1",status="R61_CONDITIONAL_OBJECTIVE_UNCERTAIN_DECISION_VALUE",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r60),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=50,raw_failure_artifacts=1,model_scope=r60["model_scope"],future_scope=r60["future_scope"],future_catalogue_scope=r60["future_catalogue_scope"],current_stopping_scope=r60["current_stopping_scope"],cost_scope=r60["cost_scope"],retry_scope=r60["retry_scope"],objective_scope="FIXED_SYNTHETIC_REWARD_SCENARIO_INDEPENDENT_OF_LATENT_MODEL_AND_CURRENT_OBSERVATIONS_NOT_AUTHORIZED",revelation_scope="CURRENT_POLICY_CANNOT_OBSERVE_REWARD_FUTURE_REVEALED_OR_HIDDEN_ACTION_CHOICE_SEPARATE",robust_scope="COMMON_POLICY_MINIMAX_REGRET_LOWER_FROM_WEIGHTED_OPTIMA_UPPER_FROM_FINITE_CATALOGUE_NO_UNPROVEN_EQUALITY",rewards=list(REWARDS),weights=[dict(id=n,weights=ss(w)) for n,w in WEIGHTS],modes=list(MODES),policy_cases=432,group_cases=36,reward_evaluation_cases=1296,mixture_evaluation_cases=1728,parent_policy_checks=216,closed_minimax_bound_cases=closed,positive_optimized_objective_revelation_gap_cases=positive_gap,revealed_hidden_first_task_difference_cases=switch,strict_minimax_regret_improvement_cases=improved,policy_results=plans,group_results=groups,actual_frontier=r60["actual_frontier"],dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**SCOPE,**FLAGS)
    check({k:v for k,v in report.items() if k!="cache_states"},expected)
    source_cache=report["cache_states"]
    need(set(source_cache)=={"channel_states","decision_beliefs","fixed_replay_states","policy_states","success_vector_states"} and all(type(v) is int and v>0 for v in source_cache.values()),"source_cache_metadata")
    summary=dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,policy_cases_checked=432,group_cases_checked=36,reward_evaluation_cases_checked=1296,mixture_evaluation_cases_checked=1728,parent_policy_checks=216,closed_minimax_bound_cases=closed,open_minimax_bound_cases=6,positive_optimized_objective_revelation_gap_cases=positive_gap,revealed_hidden_first_task_difference_cases=switch,strict_minimax_regret_improvement_cases=improved,remaining_obstructions=gaps,independent_cache_states=dict(regret_states=opt.cache_info().currsize,fixed_replay_states=replay.cache_info().currsize,decision_states=decision.cache_info().currsize,success_states=success.cache_info().currsize,polynomial_states=poly.cache_info().currsize),source_cache_metadata_exactly_replayed_separately=True,independent_method="UNNORMALIZED_MASS_PERFECT_INFORMATION_REGRET_AND_FIXED_COMMON_POLICY_DUAL_BOUNDS",**SCOPE,**FLAGS)
    for fun in (opt,replay,decision,success,complete,poly):fun.cache_clear()
    return summary,expected
def compare(z,out):
    a=oracle();pre=a.oracle().oracle().parent_oracle().archive_oracle().archive(z,2766089,290,ZIP,"67d0315944955f4c63ad97cd77c2ed19d02a593a")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="a78c50d17cad460c9cde1933e8abb078724c608f" and blob(ap.read_bytes())=="c32bff44ebb58302cd81f07321b7584bd0c0b897" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49286411723-zip-audit.json"),"receipts")
    need(pre["status"]=="R61_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["status"]=="R61_OBJECTIVE_UNCERTAIN_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["observed_main"]==pre["observed_main"]==MAIN and fr["historical_main"]==pre["historical_main"]==HISTORICAL and fr["current_main_certified"] is pre["current_main_certified"] is False and fr["artifact_id"]=="16751540655" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="2436aa42bda86021819c8f6c0da399ff96c88636" and fr["evidence_tree"]=="a679ff454dd36d1b1e89bd1e3b4fa45be88d9b90" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_gate")
    api=read(out/"49286411723-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    files=dict(FILES,**{"r61-input.json":INPUT,"r61-normal.json":REPORT,"r61-optimized.json":REPORT})
    with zipfile.ZipFile(z) as f:
        data={n:f.read(n) for n in files}
        for n,h in files.items():need(sha(data[n])==h and pre["files"][n]==h and data[n]==(out/n).read_bytes(),"exact:"+n)
        oldir=json.loads(f.read("r60-independent-result.json"));newir=read(out/"r60-independent-result.json");omit=("run_id","runner","boot")
        need({k:v for k,v in oldir.items() if k not in omit}=={k:v for k,v in newir.items() if k not in omit},"parent_replay")
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and plan["run_id"]==OLD_RUN and f.testzip() is None,"sandbox_identity")
    order=("r61-input.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
    old,expected=derive(*(json.loads(data[n]) for n in order),oldir,json.loads(data["r61-normal.json"]))
    fresh,expected2=derive(*(read(out/n) for n in order),newir,read(out/"r61-normal.json"))
    need(old==fresh,"independent_summary");check(expected,expected2,"independent_replay")
    for section,key,value in (("policy_results","review_probability","1"),("policy_results","expected_current_cost","1"),("policy_results","worst_objective_regret","1"),("group_results","minimax_gap","1"),("group_results","catalogue_minimax_regret_upper","1")):
        bad=copy.deepcopy(expected[section]);bad[0][key]=value
        try:check(bad,expected[section],key)
        except ValueError:pass
        else:need(False,"tamper:"+key)
    for section,key in (("reward_evaluations","regret_vs_known_objective"),("mixture_evaluations","terminal_revelation_value")):
        bad=copy.deepcopy(expected["policy_results"]);bad[0][section][0][key]=str(Q(bad[0][section][0][key])+1)
        try:check(bad,expected["policy_results"],key)
        except ValueError:pass
        else:need(False,"tamper:"+key)
    for key,value in (("authority",True),("actual_future_review_executed",True),("objective_weight_authorized",True)):
        try:check(value,expected[key],key)
        except ValueError:pass
        else:need(False,"tamper:"+key)
    ctx=a.context();need(read(out/"r60-main-context.json")==ctx,"main_context")
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r61-independent-result.json",dict(status="R61_INDEPENDENT_OBJECTIVE_UNCERTAIN_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_git_archives_reaudited=51,raw_failure_artifacts=1,r1_git_manifest_hashes_verified=251,policy_cases_checked=864,group_cases_checked=72,reward_evaluation_cases_checked=2592,mixture_evaluation_cases_checked=3456,parent_policy_checks=432,closed_bound_checks=60,open_bound_checks=12,independent_tamper_refusals=True,main_context=ctx,current_main_certified=False,**SCOPE,**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r61-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R61_INDEPENDENT_OBJECTIVE_UNCERTAIN_PASS" and r.get("policy_cases_checked")==864 and r.get("open_bound_checks")==12 and r.get("main_context")==oracle().context() and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R61_INDEPENDENT_PREUPLOAD_PASS" if ok else "R61_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=HISTORICAL,independent_runner_certified=False,current_main_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R61_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False and pre["current_main_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["historical_main"]==HISTORICAL,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r61-independent-result.json"]==sha(rb) and pre["files"]["r61-input.json"]==INPUT and pre["files"]["r61-normal.json"]==pre["files"]["r61-optimized.json"]==REPORT and all(pre["files"][n]==h for n,h in FILES.items()),"binding")
    r=json.loads(rb);need(r["status"]=="R61_INDEPENDENT_OBJECTIVE_UNCERTAIN_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox_runner"]==OLD_RUNNER and r["sandbox_boot"]==OLD_BOOT and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    required=dict(prior_git_archives_reaudited=51,raw_failure_artifacts=1,r1_git_manifest_hashes_verified=251,policy_cases_checked=864,group_cases_checked=72,reward_evaluation_cases_checked=2592,mixture_evaluation_cases_checked=3456,parent_policy_checks=432,closed_bound_checks=60,open_bound_checks=12,independent_tamper_refusals=True)
    need(all(r[k]==v for k,v in required.items()) and r["main_context"]==oracle().context() and r["current_main_certified"] is False,"coverage")
    for t in (r,r["fresh"],r["sandbox"]):need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"no_authority")
    f=r["fresh"];need(f["policy_cases_checked"]==432 and f["closed_minimax_bound_cases"]==30 and f["open_minimax_bound_cases"]==6 and f["positive_optimized_objective_revelation_gap_cases"]==144 and f["revealed_hidden_first_task_difference_cases"]==6 and f["strict_minimax_regret_improvement_cases"]==2 and len(f["remaining_obstructions"])==6 and all(Q(t["gap"])==Q(t["upper"])-Q(t["lower"])>0 for t in f["remaining_obstructions"]),"numeric")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r61-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for n,v in pre["files"].items():need(sha((d/n).read_bytes())==v,"persisted:"+n)
        need(read(d/"r60-main-context.json")==oracle().context(),"persisted_context")
        for bs,aa,ss0 in ((rb+b" ",a,scope),(rb,dict(a,git_subtree="0"*40),scope),(rb,dict(a,zip_sha256="0"*64),scope),(rb,a,dict(scope,observed_main=HISTORICAL))):
            try:final_gate(pre,bs,aa,steps,ss0)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R61_OBJECTIVE_UNCERTAIN_INDEPENDENT_PASS" if ok else "R61_OBJECTIVE_UNCERTAIN_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=HISTORICAL,current_main_certified=False,independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
