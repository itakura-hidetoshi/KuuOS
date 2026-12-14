"""R64: sequential robust objective clarification with adaptive stopping.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Finite synthetic extension of R63: at most two objective observations,
conditionally independent given the fixed objective, before acquisition.
No real query, calibrated model, resource grant, or execution.
"""
import itertools
from fractions import Fraction as Q
from functools import lru_cache

LIMIT=32
HORIZON=2
UNIFORM=(Q(1,3),)*3
ZERO=(Q(0),)*3
CHANNELS={
    "ERASURE":((Q(1,4),Q(0),Q(0),Q(3,4)),(Q(0),Q(1,4),Q(0),Q(3,4)),(Q(0),Q(0),Q(1,4),Q(3,4))),
    "NOISY":((Q(3,4),Q(1,8),Q(1,8)),(Q(1,8),Q(3,4),Q(1,8)),(Q(1,8),Q(1,8),Q(3,4))),
}
FEES=(Q(0),Q(1,1024),Q(1,64))
MULT={"STOP":0,"ERASURE":1,"NOISY":2}

def need(ok,label):
    if not ok:raise ValueError("R64-core:"+label)
def vec(v):return tuple(map(Q,v))
def ss(v):return list(map(str,v))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())

def make_sequential(price,fee,success):
    """Finite-horizon full-policy pricing; weights are dual beliefs, not
    an authorized objective distribution. Every zero-mass branch receives
    a feasible fallback, so its off-support regret remains defined.
    """
    def key(h,w):return str(h)+":"+",".join(ss(w))
    def total(c):return tuple(a+b for a,b in zip(vec(c["gross"]),vec(c["fees"]),strict=True))
    @lru_cache(None)
    def opt(h,w):
        need(0<=h<=HORIZON and min(w)>=0 and sum(w)==1,"state")
        d,policy=price(w)
        need(vec(policy["weights"])==w and vec(policy["regrets"])==d and Q(policy["weighted_regret"])==dot(w,d) and policy["conditional_success"]==success and policy["execution_permission"] is False,"base_policy")
        offers=[dict(action="STOP",gross=ss(d),fees=ss(ZERO),queries=ss(ZERO),weighted_regret=str(dot(w,d)),policy=policy,branches=[])]
        if h:
            for action,K in CHANNELS.items():
                children=[];gross=[Q()]*3;fees=[fee*MULT[action]]*3;queries=[Q(1)]*3
                for s in range(len(K[0])):
                    joint=tuple(w[r]*K[r][s] for r in range(3));q=sum(joint)
                    post=tuple(z/q for z in joint) if q else UNIFORM
                    node=opt(h-1,post);child=node["offers"][node["selected"]]
                    for r in range(3):
                        z=K[r][s]
                        gross[r]+=z*Q(child["gross"][r]);fees[r]+=z*Q(child["fees"][r]);queries[r]+=z*Q(child["queries"][r])
                    children.append(dict(signal=s,mass=str(q),posterior=ss(post),zero_mass=q==0,child=key(h-1,post)))
                need(sum(Q(x["mass"]) for x in children)==1 and tuple(sum(Q(x["mass"])*Q(x["posterior"][r]) for x in children) for r in range(3))==w,"posterior_martingale")
                need(all(0<=v<=h for v in queries) and all(0<=v<=2*fee*h for v in fees) and min(gross)>=0,"bounds")
                value=dot(w,tuple(x+y for x,y in zip(gross,fees,strict=True)))
                offers.append(dict(action=action,gross=ss(gross),fees=ss(fees),queries=ss(queries),weighted_regret=str(value),branches=children))
        # Prefer stopping on ties; no extra observation without strict value
        # in this local scalar pricing problem.
        selected=min(range(len(offers)),key=lambda i:(Q(offers[i]["weighted_regret"]),i))
        need(Q(offers[selected]["weighted_regret"])==dot(w,total(offers[selected])),"scalar")
        return dict(id=key(h,w),remaining=h,weights=ss(w),offers=offers,selected=selected)
    def solve(h,w):
        root=opt(h,w);nodes={}
        def visit(node):
            if node["id"] in nodes:return
            nodes[node["id"]]=node
            for offer in node["offers"]:
                for branch in offer["branches"]:
                    nxt=opt(node["remaining"]-1,vec(branch["posterior"]))
                    need(nxt["id"]==branch["child"],"child")
                    visit(nxt)
        visit(root)
        best=root["offers"][root["selected"]]
        return dict(weights=ss(w),horizon=h,root=root["id"],root_action=best["action"],gross_regrets=best["gross"],conditional_fees=best["fees"],conditional_queries=best["queries"],regrets=ss(total(best)),weighted_regret=best["weighted_regret"],nodes=[nodes[k] for k in sorted(nodes)],conditional_success=success,execution_permission=False)
    return solve,opt.cache_clear

def seed(parent):
    cols={c["id"]:c for c in parent["initial_columns"]+parent["added_columns"]}
    support=[]
    for m in parent["mixture"]:
        c=cols[m["id"]];q=Q(int(c["action"]!="SKIP"));f=Q(c["fee"])
        support.append(dict(id="R63_"+c["id"],source_parent=c["id"],root_action="STOP" if c["action"]=="SKIP" else c["action"],regrets=c["regrets"],gross_regrets=c["gross_regrets"],conditional_fees=ss((f,)*3),conditional_queries=ss((q,)*3),execution_permission=False))
    need(len(support)==len({c["id"] for c in support}) and 1<=len(support)<=3,"seed")
    return support

def master(core,parent,solve,base):
    initial=seed(parent);cols=list(initial);rounds=[]
    prev=Q(parent["upper"]);need(prev==Q(parent["lower"]) and parent["status"]=="EXACT_FULL_STATED_FINITE_CLASS","parent_exact")
    w1=vec(parent["rounds"][-1]["dual_weights"]);h1=solve(1,w1)
    need(Q(h1["weighted_regret"])==prev,"one_step_embedding")
    for n in range(LIMIT):
        ds=[vec(c["regrets"]) for c in cols]
        t,w,ids,mu,v=core.finite_game(ds)
        cert=solve(HORIZON,w);d=vec(cert["regrets"]);lo=dot(w,d)
        need(lo==Q(cert["weighted_regret"])<=t<=prev<=base,"bounds")
        support=[dict(id=cols[i]["id"],probability=str(z)) for i,z in zip(ids,mu,strict=True)]
        rounds.append(dict(round=n,restricted_value=str(t),dual_weights=ss(w),mixture=support,expected_regret=ss(v),pricing=cert,strict_violation=lo<t))
        if lo==t:break
        need(d not in ds,"strict_new_column")
        if n+1==LIMIT:break
        cols.append(dict(id="PRICE_"+str(n),root_action=cert["root_action"],regrets=cert["regrets"],gross_regrets=cert["gross_regrets"],conditional_fees=cert["conditional_fees"],conditional_queries=cert["conditional_queries"],source_round=n,execution_permission=False))
    lower=max(Q(r["pricing"]["weighted_regret"]) for r in rounds)
    need(lower<=t,"global_bound")
    byid={c["id"]:c for c in cols}
    def avg(k):
        return tuple(sum(Q(m["probability"])*Q(byid[m["id"]][k][r]) for m in support) for r in range(3))
    gross=avg("gross_regrets");fees=avg("conditional_fees");queries=avg("conditional_queries")
    need(tuple(x+y for x,y in zip(gross,fees,strict=True))==v and all(0<=z<=HORIZON for z in queries),"mixture_replay")
    root={a:sum((Q(m["probability"]) for m in support if byid[m["id"]]["root_action"]==a),Q()) for a in MULT}
    need(sum(root.values())==1,"root_distribution")
    return dict(horizon=HORIZON,one_step_value=str(prev),one_step_pricing=h1,initial_columns=initial,added_columns=cols[len(initial):],rounds=rounds,lower=str(lower),upper=str(t),gap=str(t-lower),status="EXACT_FULL_STATED_FINITE_CLASS" if lo==t else "BOUNDED_PRICING_CAP",mixture=support,expected_regret=ss(v),conditional_gross_regret=ss(gross),conditional_query_fees=ss(fees),conditional_query_counts=ss(queries),root_action_probabilities={a:str(z) for a,z in root.items()},improvement_vs_one_step_lower=str(prev-t),improvement_vs_one_step_upper=str(prev-lower),improvement_vs_no_query_lower=str(base-t),second_query_used=any(queries[r]>sum(root[a] for a in CHANNELS) for r in range(3)),execution_permission=False)

def evaluate(inp,r63,ir,r62,r60,r58,p57,g,core,ref,independent_factory=None):
    need(inp["schema"]=="r64-sequential-objective-clarification-input-v1" and inp["memory_head"]==r63["memory_head"]==r62["memory_head"]==r60["memory_head"]==g["memory_head"]==core.JOIN and inp["checkpoint_digest"]==r63["checkpoint_digest"]==r62["checkpoint_digest"]==r60["checkpoint_digest"]==g["checkpoint_digest"]==core.CHECKPOINT and inp["parent_report_digest"]==core.dig(r63) and inp["parent_summary_digest"]==core.dig(ir["fresh"]) and inp["prior_git_archives"]==56 and inp["raw_failure_artifacts"]==1,"input")
    need(r63["status"]=="R63_CONDITIONAL_ROBUST_OBJECTIVE_CLARIFICATION" and r63["exact_cases"]==180 and r63["strict_net_improvement_cases"]==11 and ir["status"]=="R63_INDEPENDENT_ROBUST_OBJECTIVE_CLARIFICATION_PASS" and ir["sandbox"]==ir["fresh"] and ir["exact_cases_checked"]==360 and ir["signal_policy_checks"]==5544 and ir["fresh"]["strict_net_improvement_cases"]==11,"parent")
    for t in (r63,ir,ir["fresh"],r62,r60):need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(r63["channels"]==dict(SKIP=[["1"],["1"],["1"]],**{k:[ss(r) for r in z] for k,z in CHANNELS.items()}) and r63["fee_units"]==ss(FEES) and r63["fee_multipliers"]==dict(SKIP=0,ERASURE=1,NOISY=2),"channel_inheritance")
    need(r63["clarification_scope"]=="AT_MOST_ONE_PRE_ACQUISITION_SYNTHETIC_OBJECTIVE_SIGNAL_CONDITIONALLY_INDEPENDENT_OF_LATENT_ACQUISITION_STATE" and r62["policy_scope"]=="R61_FIXED_HORIZON_SUCCESS_PRESERVING_FORCED_CONTINUATION_CLASS","scope_inheritance")
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    groups={(t["budget"],t["prior_id"]):t for t in r63["groups"]};old={(t["budget"],t["prior_id"]):t for t in r62["groups"]}
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(ref.PRIORS,ref.PRIORS)]
    need(len(groups)==len(old)==36 and len(known)==972,"coverage")
    if independent_factory is None:
        raw_price,clear=core.make_oracle(ref,r60,p57,g,r58)
    else:
        independent,clear=independent_factory(r60,r58,p57,g)
        def raw_price(b,p,w,vstar,j):
            cert=independent(b,j,p,w,vstar);return vec(cert["regrets"]),cert
    results=[]
    for b in ref.BUDGETS:
        for j,p in enumerate(grid):
            pg=groups[b,j];prior=old[b,j];base=Q(prior["upper"])
            need(base==Q(prior["lower"])==Q(pg["baseline_robust_regret"]) and pg["joint_prior"]==ss(p) and pg["execution_permission"] is False and len(pg["optional"])==3,"group")
            vstar=tuple(Q(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
            success=prior["rounds"][0]["pricing"]["conditional_success"]
            @lru_cache(None)
            def price(w):return raw_price(b,p,w,vstar,j)
            rows=[]
            for fee,parent in zip(FEES,pg["optional"],strict=True):
                need(parent["menu"]==["SKIP","ERASURE","NOISY"] and Q(parent["fee_unit"])==fee,"parent_menu")
                solve,clear_seq=make_sequential(price,fee,success)
                result=master(core,parent,solve,base);result["fee_unit"]=str(fee)
                need(all(0<=Q(x)<=2*fee*HORIZON for x in result["conditional_query_fees"]),"fee_bound")
                rows.append(result);clear_seq()
            need(all(Q(x["lower"])<=Q(y["upper"]) for x,y in zip(rows,rows[1:])),"fee_monotonic_bounds")
            if all(r["status"]=="EXACT_FULL_STATED_FINITE_CLASS" for r in rows):
                need([Q(r["upper"]) for r in rows]==sorted(Q(r["upper"]) for r in rows),"fee_monotonic")
            if base==0:need(all(Q(r["upper"])==0 for r in rows),"zero_baseline")
            results.append(dict(budget=b,prior_id=j,joint_prior=ss(p),no_query_value=str(base),historical_deterministic_obstruction=pg["historical_deterministic_obstruction"],fee_cases=rows,distinct_bellman_weights=price.cache_info().currsize,execution_permission=False))
            price.cache_clear()
    clear()
    rows=[r for x in results for r in x["fee_cases"]]
    return dict(schema="r64-sequential-objective-clarification-v1",status="R64_CONDITIONAL_SEQUENTIAL_OBJECTIVE_CLARIFICATION",cycle=9,memory_head=core.JOIN,checkpoint_digest=core.CHECKPOINT,parent_report_digest=core.dig(r63),parent_summary_digest=core.dig(ir["fresh"]),prior_git_archives=56,raw_failure_artifacts=1,objective_scope="R62_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY",clarification_scope="AT_MOST_TWO_ADAPTIVE_PRE_ACQUISITION_SIGNALS_CONDITIONALLY_INDEPENDENT_GIVEN_FIXED_OBJECTIVE_AND_INDEPENDENT_OF_LATENT_ACQUISITION_STATE",fee_scope="SEPARATE_SYNTHETIC_UTILITY_FEE_NOT_ACQUISITION_BUDGET_OR_AUTHORIZATION",mixture_scope="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE",channels={k:[ss(r) for r in z] for k,z in CHANNELS.items()},fee_units=ss(FEES),fee_multipliers=MULT,horizon=HORIZON,pricing_limit=LIMIT,group_cases=36,fee_cases=108,one_step_embedding_checks=108,exact_cases=sum(r["status"]=="EXACT_FULL_STATED_FINITE_CLASS" for r in rows),strict_sequential_improvement_cases=sum(Q(r["improvement_vs_one_step_lower"])>0 for r in rows),second_query_used_cases=sum(r["second_query_used"] for r in rows),pricing_rounds=sum(len(r["rounds"]) for r in rows),new_columns=sum(len(r["added_columns"]) for r in rows),groups=results,dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**ref.SCOPE,**ref.FLAGS)
