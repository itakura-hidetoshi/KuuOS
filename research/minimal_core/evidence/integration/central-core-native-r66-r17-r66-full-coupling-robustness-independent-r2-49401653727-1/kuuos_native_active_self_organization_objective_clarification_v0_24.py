"""R63: robust objective clarification before the R62 acquisition policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Synthetic one-query menu, not a live request, authorization, calibrated
likelihood or resource grant. Objective signal depends on the fixed reward
index only; it is conditionally independent of latent acquisition state.
Future objective revelation and success-preserving acquisition class remain
exactly those of R62. Query fee is a separate synthetic utility cost, NOT
a deduction from or authorization of the fixed acquisition budget.
"""
import itertools,math
from fractions import Fraction as Q
from functools import lru_cache

LIMIT=32
ONE=(Q(1),)*3
UNIFORM=(Q(1,3),)*3
CHANNELS={
    "SKIP":((Q(1),),(Q(1),),(Q(1),)),
    "ERASURE":tuple(tuple(Q(1,4) if j==r else Q(3,4) if j==3 else Q(0) for j in range(4)) for r in range(3)),
    "NOISY":tuple(tuple(Q(3,4) if j==r else Q(1,8) for j in range(3)) for r in range(3)),
}
FEES=(Q(0),Q(1,1024),Q(1,64))
MULT={"SKIP":0,"ERASURE":1,"NOISY":2}

def need(ok,label):
    if not ok:raise ValueError("R63-core:"+label)
def ss(v):return list(map(str,v))
def vec(v):return tuple(map(Q,v))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())

def channel_check():
    for name,C in CHANNELS.items():
        need(len(C)==3 and all(len(r)==len(C[0]) and min(r)>=0 and sum(r)==1 for r in C),"channel:"+name)
    need(all(f>=0 for f in FEES),"fees")

def contingent(price,w,action):
    """Exact dual pricing for a deterministic query plus a policy per signal.
    At zero dual signal mass use an arbitrary admissible policy (uniform
    objective pricing); its full vector is still replayed for off-support
    objectives. Randomization at the root never observes r or h.
    """
    C=CHANNELS[action];branches=[];D=[Q()]*3
    for s in range(len(C[0])):
        mass=tuple(w[r]*C[r][s] for r in range(3));q=sum(mass)
        post=tuple(x/q for x in mass) if q else UNIFORM
        regret,cert=price(post)
        need(vec(cert["regrets"])==regret and vec(cert["weights"])==post and Q(cert["weighted_regret"])==dot(post,regret) and cert["execution_permission"] is False,"child")
        for r in range(3):D[r]+=C[r][s]*regret[r]
        branches.append(dict(signal=s,dual_signal_probability=str(q),posterior_weights=ss(post),zero_dual_mass=q==0,policy=cert))
    need(sum(Q(s["dual_signal_probability"]) for s in branches)==1 and tuple(sum(Q(s["dual_signal_probability"])*Q(s["posterior_weights"][r]) for s in branches) for r in range(3))==w,"objective_martingale")
    need(dot(w,D)==sum(Q(s["dual_signal_probability"])*Q(s["policy"]["weighted_regret"]) for s in branches),"weighted_decomposition")
    need(min(D)>=0,"nonnegative")
    success=branches[0]["policy"]["conditional_success"]
    need(all(t["policy"]["conditional_success"]==success for t in branches),"success_preservation")
    return tuple(D),dict(action=action,weights=ss(w),gross_regrets=ss(D),branches=branches,conditional_success=success,execution_permission=False)

def make_col(id,action,gross,fee,source):
    c=fee*MULT[action];return dict(id=id,action=action,gross_regrets=ss(gross),fee=str(c),regrets=ss(tuple(x+c for x in gross)),source=source,execution_permission=False)

def refee(col,fee):
    return make_col(col["id"],col["action"],vec(col["gross_regrets"]),fee,col["source"])

def solve(core,initial,actions,price,fee,baseline):
    cols=list(initial);rounds=[]
    need(bool(cols) and len(set(c["id"] for c in cols))==len(cols) and all(c["action"] in actions for c in cols),"initial")
    for n in range(LIMIT):
        d=[vec(c["regrets"]) for c in cols]
        t,w,ids,mu,v=core.finite_game(d)
        offers=[]
        for action in actions:
            gross,cert=contingent(price,w,action)
            offers.append(make_col("PRICE_"+str(n)+"_"+action,action,gross,fee,cert))
        best=min(offers,key=lambda c:(dot(w,vec(c["regrets"])),actions.index(c["action"])))
        lo=dot(w,vec(best["regrets"]))
        need(Q(0)<=lo<=t,"pricing")
        support=[dict(id=cols[i]["id"],probability=str(z)) for i,z in zip(ids,mu,strict=True)]
        rounds.append(dict(round=n,dual_weights=ss(w),restricted_value=str(t),mixture=support,expected_regret=ss(v),all_action_prices=offers,best_action=best["action"],pricing_lower=str(lo),strict_violation=lo<t))
        if lo==t:break
        need(vec(best["regrets"]) not in d,"strict_new_vector")
        if n+1==LIMIT:break
        cols.append(best)
    # Every pricing bound is global for this menu; retain the best of them.
    lower=max(Q(r["pricing_lower"]) for r in rounds);upper=t
    need(lower<=upper and (actions!=tuple(CHANNELS) or upper<=baseline),"bounds")
    if lo==t:need(lower==upper,"exact")
    byid={c["id"]:c for c in cols}
    masses={a:sum((Q(m["probability"]) for m in support if byid[m["id"]]["action"]==a),Q()) for a in actions}
    expected_fee=sum((masses[a]*fee*MULT[a] for a in actions),Q())
    need(sum(masses.values())==1,"action_mass")
    return dict(menu=list(actions),fee_unit=str(fee),initial_columns=initial,added_columns=cols[len(initial):],rounds=rounds,lower=str(lower),upper=str(upper),gap=str(upper-lower),status="EXACT_FULL_STATED_FINITE_CLASS" if lo==t else "BOUNDED_PRICING_CAP",mixture=support,action_probabilities={a:str(p) for a,p in masses.items()},expected_query_fee=str(expected_fee),net_improvement_lower=str(baseline-upper),net_improvement_upper=str(baseline-lower),execution_permission=False)

def evaluate(inp,r62,ir,r61,r60,r58,p57,g,core,ref):
    channel_check()
    need(inp["schema"]=="r63-robust-objective-clarification-input-v1" and inp["memory_head"]==r62["memory_head"]==r60["memory_head"]==g["memory_head"]==core.JOIN and inp["checkpoint_digest"]==r62["checkpoint_digest"]==r60["checkpoint_digest"]==g["checkpoint_digest"]==core.CHECKPOINT and inp["parent_report_digest"]==core.dig(r62) and inp["parent_summary_digest"]==core.dig(ir["fresh"]) and inp["prior_git_archives"]==54 and inp["raw_failure_artifacts"]==1,"input")
    need(r62["status"]=="R62_CONDITIONAL_EXACT_ROBUST_OBJECTIVE_MIXTURE" and r62["mixed_exact_cases"]==36 and r62["deterministic_exact_cases"]==30 and ir["status"]=="R62_INDEPENDENT_EXACT_ROBUST_MIXTURE_PASS" and ir["sandbox"]==ir["fresh"] and ir["pricing_rounds_checked"]==74 and ir["fresh"]["mixed_exact_cases"]==36 and ir["fresh"]["historical_mixed_closed"]==6,"parent")
    for t in (r62,ir,ir["fresh"],r61,r60):need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(r62["objective_scope"]=="R61_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and r62["policy_scope"]=="R61_FIXED_HORIZON_SUCCESS_PRESERVING_FORCED_CONTINUATION_CLASS","policy_scope")
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    groups={(t["budget"],t["prior_id"]):t for t in r62["groups"]}
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(ref.PRIORS,ref.PRIORS)]
    need(len(groups)==36 and len(known)==972,"coverage")
    raw_price,clear=core.make_oracle(ref,r60,p57,g,r58)
    out=[]
    for b in ref.BUDGETS:
        for j,p in enumerate(grid):
            parent=groups[b,j];base=Q(parent["upper"]);need(base==Q(parent["lower"]) and parent["mixed_status"]=="EXACT_FULL_STATED_FINITE_CLASS","base")
            vstar=tuple(Q(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
            @lru_cache(None)
            def price(w):return raw_price(b,p,w,vstar,j)
            basecols=[]
            for c in parent["initial_columns"]+parent["added_columns"]:
                basecols.append(make_col("BASE_"+c["id"],"SKIP",vec(c["regrets"]),Q(),dict(parent_policy=c["id"])))
            mandatory=[];all_query=[]
            for a in ("ERASURE","NOISY"):
                seeds=[]
                for n,w in enumerate((vec(parent["dual_weights"]),UNIFORM,(Q(1),Q(0),Q(0)),(Q(0),Q(1),Q(0)),(Q(0),Q(0),Q(1)))):
                    gross,cert=contingent(price,w,a)
                    if any(vec(x["gross_regrets"])==gross for x in seeds):continue
                    seeds.append(make_col("SEED_"+a+"_"+str(n),a,gross,Q(),cert))
                r=solve(core,seeds,(a,),price,Q(),base)
                # Ignoring the signal always gives the old robust value.
                # If the restricted master has not found that policy yet,
                # preserve the generic upper bound separately.
                r["signal_ignoring_upper"]=str(base)
                r["effective_upper"]=str(min(base,Q(r["upper"])))
                need(Q(r["lower"])<=Q(r["effective_upper"]),"ignore_signal_bound")
                mandatory.append(r)
                # Prefix IDs to keep menus distinct even after pricing.
                for c in r["initial_columns"]+r["added_columns"]:
                    all_query.append(dict(c,id="MAND_"+a+"_"+c["id"]))
            # Erasure observation: exact reveal with q=1/4, else no information.
            # At the erasure branch the old minimax game remains unchanged.
            er=mandatory[0];need(Q(er["lower"])<=base*Q(3,4)<=Q(er["effective_upper"]),"erasure_analytic")
            if er["status"]=="EXACT_FULL_STATED_FINITE_CLASS":need(Q(er["upper"])==base*Q(3,4),"erasure_exact")
            options=[]
            for fee in FEES:
                initial=basecols+[refee(c,fee) for c in all_query]
                r=solve(core,initial,tuple(CHANNELS),price,fee,base)
                options.append(r)
            need(all(Q(a["lower"])<=Q(z["upper"]) for a,z in zip(options,options[1:])),"fee_monotonic_bounds")
            if all(t["status"]=="EXACT_FULL_STATED_FINITE_CLASS" for t in options):
                need(all(Q(a["upper"])<=Q(z["upper"]) for a,z in zip(options,options[1:])),"fee_monotonic")
            if base==0:need(all(Q(r["upper"])==0 for r in options),"zero_base")
            out.append(dict(budget=b,prior_id=j,joint_prior=ss(p),baseline_robust_regret=str(base),historical_deterministic_obstruction=parent["deterministic_status"]!="EXACT_BOUNDS_MEET",mandatory=mandatory,optional=options,price_cache_entries=price.cache_info().currsize,execution_permission=False))
            price.cache_clear()
    clear()
    allrows=[r for g0 in out for r in g0["mandatory"]+g0["optional"]];optional=[r for g0 in out for r in g0["optional"]]
    return dict(schema="r63-robust-objective-clarification-v1",status="R63_CONDITIONAL_ROBUST_OBJECTIVE_CLARIFICATION",cycle=9,memory_head=core.JOIN,checkpoint_digest=core.CHECKPOINT,parent_report_digest=core.dig(r62),parent_summary_digest=core.dig(ir["fresh"]),prior_git_archives=54,raw_failure_artifacts=1,objective_scope="R62_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY",clarification_scope="AT_MOST_ONE_PRE_ACQUISITION_SYNTHETIC_OBJECTIVE_SIGNAL_CONDITIONALLY_INDEPENDENT_OF_LATENT_ACQUISITION_STATE",fee_scope="SEPARATE_SYNTHETIC_UTILITY_FEE_NOT_ACQUISITION_BUDGET_OR_AUTHORIZATION",mixture_scope="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE",channels={k:[ss(r) for r in C] for k,C in CHANNELS.items()},fee_units=ss(FEES),fee_multipliers=MULT,pricing_limit=LIMIT,group_cases=36,mandatory_cases=72,optional_cases=108,exact_cases=sum(r["status"]=="EXACT_FULL_STATED_FINITE_CLASS" for r in allrows),strict_net_improvement_cases=sum(Q(r["net_improvement_lower"])>0 for r in optional),query_used_cases=sum(sum(Q(v) for k,v in r["action_probabilities"].items() if k!="SKIP")>0 for r in optional),pricing_rounds=sum(len(r["rounds"]) for r in allrows),new_columns=sum(len(r["added_columns"]) for r in allrows),groups=out,dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**ref.SCOPE,**ref.FLAGS)
