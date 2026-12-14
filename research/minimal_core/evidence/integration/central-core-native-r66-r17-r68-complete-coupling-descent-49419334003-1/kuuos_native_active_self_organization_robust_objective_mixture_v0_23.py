"""R62: exact robust mixture on the R61 revealed-future objective class.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Research only; no objective, budget, execution or production authorization.
The hidden-future and deterministic minimax problems are not identified with
the mixed revealed-future game. All probabilities and payoffs are synthetic.
"""
import hashlib,itertools,json,math
from fractions import Fraction as Q
from functools import lru_cache

JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
LIMIT=64
ZERO=(Q(),)*4

def need(ok,label):
    if not ok: raise ValueError("R62-core:"+label)

def dig(x):
    return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()

def dot(a,b):
    return sum((x*y for x,y in zip(a,b,strict=True)),Q())

def ss(v): return list(map(str,v))

def linear(rows,rhs):
    """Exact square Gaussian elimination; singular systems are skipped."""
    n=len(rhs); a=[list(map(Q,r))+[Q(b)] for r,b in zip(rows,rhs,strict=True)]
    need(len(a)==n and all(len(r)==n+1 for r in a),"linear_shape")
    for j in range(n):
        i=next((k for k in range(j,n) if a[k][j]),None)
        if i is None: return None
        a[i],a[j]=a[j],a[i]
        p=a[j][j];a[j]=[x/p for x in a[j]]
        for k in range(n):
            if k==j or not a[k][j]:continue
            p=a[k][j];a[k]=[x-p*y for x,y in zip(a[k],a[j],strict=True)]
    return tuple(r[-1] for r in a)

def finite_game(cols):
    """Exact primal/dual certificate for a finite catalogue, not yet global."""
    need(bool(cols) and all(len(d)==3 and min(d)>=0 for d in cols),"columns")
    ds=tuple(dict.fromkeys(cols))
    planes=[((1,0,0),0),((0,1,0),0),((1,1,0),1)]
    planes.extend(((d[0]-d[2],d[1]-d[2],-1),-d[2]) for d in ds)
    best=None
    for act in itertools.combinations(planes,3):
        x=linear([r for r,b in act],[b for r,b in act])
        if x is None:continue
        a,b,t=x; w=(a,b,1-a-b)
        if min(w)<0 or any(dot(w,d)<t for d in ds):continue
        if best is None or (t,w)>best:best=(t,w)
    need(best is not None,"dual_vertex")
    t,w=best
    need(t==min(dot(w,d) for d in cols),"dual_feasible")
    # At most three positive primal weights suffice at a basic solution.
    support=None
    for k in range(1,min(3,len(cols))+1):
        for ids in itertools.combinations(range(len(cols)),k):
            if any(dot(w,cols[j])!=t for j in ids):continue
            for rows in itertools.combinations(range(3),k):
                x=linear([(1,)*k+(0,)]+[tuple(cols[j][r] for j in ids)+(-1,) for r in rows],[1]+[0]*k)
                if x is None:continue
                mu=x[:-1];u=x[-1]
                if u!=t or min(mu)<=0:continue
                v=tuple(sum((mu[i]*cols[j][r] for i,j in enumerate(ids)),Q()) for r in range(3))
                if max(v)==t:
                    support=(ids,mu,v);break
            if support is not None:break
        if support is not None:break
    need(support is not None,"primal_vertex")
    ids,mu,v=support
    need(sum(mu)==sum(w)==1 and min(mu)>0 and min(w)>=0 and max(v)==t and dot(w,v)==t,"strong_dual")
    need(all(w[r]==0 or v[r]==t for r in range(3)),"complementarity")
    return t,w,ids,mu,v

def primitive(raw):
    d=math.gcd(*raw)
    need(d>0 and min(raw)>=0,"mass")
    return tuple(x//d for x in raw),d

def mass(p):
    d=math.lcm(*(x.denominator for x in p))
    return primitive(tuple(int(x*d) for x in p))[0]

def make_oracle(ref,r60,p57,g,r58):
    """All admissible current acquisition actions, exact unnormalized masses.
    R61's forced continuation/stopping class, future objective revealed only
    after current acquisition, and fixed downstream catalogue.
    """
    names,cost,ext=ref.NAMES,ref.COST,ref.EXT
    f=ref.graph(g); allmask=ref.ALL
    need(p57["task_costs"]==dict(zip(names,cost)) and p57["task_external"]==dict(zip(names,ext)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"],"model")
    raw=tuple(tuple(tuple(Q(x)*8 for x in m[("external" if ext[i] else "evidence")+"_"+z]) for m in p57["models"] for z in ("low","high")) for i in range(9))
    need(all(x.denominator==1 for L in raw for row in L for x in row),"integer_kernel")
    K=tuple(tuple(tuple(map(int,row)) for row in L) for L in raw)
    need(len(K)==9 and all(len(L)==4 for L in K) and all(len(row)==3 and sum(row)==8 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    complete,poly=ref.oracle().polynomial_oracle(K)
    floor={m:sum(cost[i] for i in range(9) if not m>>i&1) for m in f}
    downstream=r60["downstream_actions"]
    need([a["action"] for a in downstream]==list(ref.ACTS) and r60["rewards"]==list(ref.REWARDS),"downstream")
    sv=tuple(tuple(map(Q,a["conditional_completion"])) for a in downstream)
    cv=tuple(tuple(map(Q,a["conditional_cost"])) for a in downstream)
    roots={(t["budget"],t["policy_id"]):t for t in r58["policy_results"]}
    need(len(roots)==36 and sv[0]==cv[0]==ZERO,"baseline")
    for i,b in enumerate((14,16,18),1):
        need(downstream[i]["design_prior_id"]==4 and sv[i]==tuple(complete(allmask,b,h) for h in range(4)) and ss(cv[i])==roots[b,4]["conditional_expected_spend"],"fixed_downstream")
    payoff=tuple(tuple(tuple(R*s[h]-c[h] for h in range(4)) for s,c in zip(sv,cv,strict=True)) for R in ref.REWARDS)
    need(r60["downstream_utilities"]==[dict(reward=R,actions=[dict(action=a,conditional_utility=ss(v)) for a,v in zip(ref.ACTS,u,strict=True)]) for R,u in zip(ref.REWARDS,payoff,strict=True)],"payoff")
    def stop(m,b):return m==allmask or b<floor[m]
    def actions(m,b):
        return tuple(i for i in f[m] if cost[i]<=b)
    @lru_cache(None)
    def success(m,b):
        s=tuple(complete(allmask^m,b,h) for h in range(4))
        if stop(m,b):need(s==(Q(int(m==allmask)),)*4,"success_terminal")
        else:
            need(bool(actions(m,b)) and actions(m,b)==f[m],"complete_actions")
            for i in actions(m,b):
                a=success(m|1<<i,b-cost[i]);z=success(m,b-cost[i])
                need(s==tuple((K[i][h][0]*a[h]+K[i][h][1]*z[h])/8 for h in range(4)),"success_invariant")
        return s
    @lru_cache(None)
    def terminal(x):
        return tuple(max(dot(x,a) for a in u) for u in payoff)
    @lru_cache(None)
    def branches(i,x):
        out=[]
        for k in range(3):
            raw=tuple(x[h]*K[i][h][k] for h in range(4))
            if any(raw):
                y,d=primitive(raw);out.append((k,y,Q(d,8)))
        need(tuple(sum((q*y[h] for k,y,q in out),Q()) for h in range(4))==x,"mass_conservation")
        return tuple(out)
    def price(b,p,w,known,j):
        need(len(w)==3 and min(w)>=0 and sum(w)==1 and sum(p)==1 and min(p)>0,"weight_or_prior")
        x=mass(p);N=sum(x);prior=tuple(v/N for v in terminal(x))
        s0=success(0,b)
        need(ss(s0)==roots[b,j]["conditional_review_probability"] and dot(p,s0)==Q(roots[b,j]["review_probability"]),"root_success")
        @lru_cache(None)
        def opt(m,left,y):
            if stop(m,left):return terminal(y),Q(),-1
            out=[]
            for i in actions(m,left):
                immediate=Q(sum(y)*cost[i]); v=[-immediate]*3;c=immediate
                for k,z,q in branches(i,y):
                    child=(terminal(z),Q(),-1) if k==2 else opt(m|1<<i if k==0 else m,left-cost[i],z)
                    for r in range(3):v[r]+=q*child[0][r]
                    c+=q*child[1]
                need(0<=c<=left*sum(y),"cost")
                out.append((tuple(v),c,i))
            need(bool(out),"nonterminal_actions")
            return max(out,key=lambda a:(dot(w,a[0]),-a[1],-a[2]))
        chosen=opt(0,b,x)
        trace={}
        @lru_cache(None)
        def replay(m,left,y):
            if stop(m,left):return terminal(y),(Q(int(m==allmask)),)*4,ZERO
            i=opt(m,left,y)[2];need(i in actions(m,left),"selected")
            trace[(m,left,y)]=i
            v=[-Q(sum(y)*cost[i])]*3;s=[Q()]*4;c=[Q(cost[i])]*4
            for k,z,q in branches(i,y):
                a=(terminal(z),ZERO,ZERO) if k==2 else replay(m|1<<i if k==0 else m,left-cost[i],z)
                for r in range(3):v[r]+=q*a[0][r]
                for h in range(4):
                    zprob=Q(K[i][h][k],8);s[h]+=zprob*a[1][h];c[h]+=zprob*a[2][h]
            need(tuple(s)==success(m,left) and all(0<=z<=left for z in c),"policy_replay")
            return tuple(v),tuple(s),tuple(c)
        net,s,c=replay(0,b,x)
        need(chosen[:2]==(net,dot(x,c)) and s==s0,"pricing_replay")
        d=tuple(k+u-v/N for k,u,v in zip(known,prior,net,strict=True))
        need(min(d)>=0,"known_objective_upper")
        policy=dict(weights=ss(w),regrets=ss(d),weighted_regret=str(dot(w,d)),conditional_success=ss(s),conditional_cost=ss(c),expected_cost=str(dot(p,c)),first_task=None if chosen[2]<0 else names[chosen[2]],policy_digest=dig([[m,l,list(y),i] for (m,l,y),i in sorted(trace.items())]),policy_states=len(trace),bellman_states=opt.cache_info().currsize,execution_permission=False)
        opt.cache_clear();replay.cache_clear()
        return d,policy
    def clear():
        for fun in (success,terminal,branches,complete,poly):fun.cache_clear()
    return price,clear

def solve_group(initial,labels,price,old_lower,old_upper):
    cols=list(initial); labels=list(labels);rounds=[];added=[]
    need(len(cols)==len(labels)==12 and min(max(d) for d in cols)==old_upper,"parent_catalogue")
    for n in range(LIMIT):
        t,w,ids,mu,v=finite_game(cols)
        d,policy=price(w)
        lower=dot(w,d)
        need(lower<=t and old_lower<=t<=old_upper,"pricing_bound")
        need(lower==Q(policy["weighted_regret"]),"pricing_certificate")
        rounds.append(dict(round=n,restricted_value=str(t),dual_weights=ss(w),restricted_mixture=[dict(id=labels[i],probability=str(a),regrets=ss(cols[i])) for i,a in zip(ids,mu,strict=True)],restricted_expected_regret=ss(v),pricing=policy,strict_violation=lower<t))
        if lower==t:break
        need(d not in cols,"strict_new_column")
        if n+1==LIMIT:break
        labels.append("PRICE_"+str(n));cols.append(d);added.append(dict(id=labels[-1],**policy))
    # The old certified lower is also valid for mixtures. Do not assert a
    # global equality if the pricing iteration cap leaves a residual.
    L=max(old_lower,lower);U=t
    need(L<=U,"global_bounds")
    pure_upper=min(max(d) for d in cols)
    need(U<=pure_upper<=old_upper,"pure_bound")
    return dict(initial_columns=[dict(id=k,regrets=ss(d)) for k,d in zip(labels[:12],initial,strict=True)],added_columns=added,rounds=rounds,lower=str(L),upper=str(U),gap=str(U-L),pricing_lower=str(lower),dual_weights=ss(w),mixture=[dict(id=labels[i],probability=str(a),regrets=ss(cols[i])) for i,a in zip(ids,mu,strict=True)],expected_regret=ss(v),mixed_status="EXACT_FULL_STATED_FINITE_CLASS" if lower==t else "BOUNDED_PRICING_CAP",deterministic_lower=str(L),deterministic_upper=str(pure_upper),deterministic_status="EXACT_BOUNDS_MEET" if L==pure_upper else "BOUNDED_NOT_CERTIFIED_OPTIMAL",execution_permission=False)

def evaluate(inp,r61,ir,r60,r58,p57,g,ref):
    need(inp["schema"]=="r62-exact-robust-objective-mixture-input-v1" and inp["parent_report_digest"]==dig(r61) and inp["parent_summary_digest"]==dig(ir["fresh"]) and inp["prior_git_archives"]==52 and inp["raw_failure_artifacts"]==1,"input")
    need(inp["memory_head"]==r61["memory_head"]==r60["memory_head"]==r58["memory_head"]==g["memory_head"]==JOIN and inp["checkpoint_digest"]==r61["checkpoint_digest"]==r60["checkpoint_digest"]==r58["checkpoint_digest"]==g["checkpoint_digest"]==CHECKPOINT,"memory")
    need(ir["status"]=="R61_INDEPENDENT_OBJECTIVE_UNCERTAIN_PASS" and ir["sandbox"]==ir["fresh"] and ir["policy_cases_checked"]==864 and ir["open_bound_checks"]==12 and ir["fresh"]["closed_minimax_bound_cases"]==30 and ir["fresh"]["open_minimax_bound_cases"]==6 and r61["status"]=="R61_CONDITIONAL_OBJECTIVE_UNCERTAIN_DECISION_VALUE","parent")
    for t in (r61,ir,ir["fresh"],r60):
        need(all(t[k]==v for k,v in ref.FLAGS.items()) and all(t[k]==v for k,v in ref.SCOPE.items()),"scope")
    need(r61["modes"]==list(ref.MODES) and r61["rewards"]==list(ref.REWARDS),"mode")
    policies={(t["budget"],t["prior_id"],t["mode"]):t for t in r61["policy_results"]}
    groups={(t["budget"],t["prior_id"]):t for t in r61["group_results"]}
    old={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    need(len(policies)==432 and len(groups)==36 and len(old)==972,"coverage")
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(ref.PRIORS,ref.PRIORS)]
    price,clear=make_oracle(ref,r60,p57,g,r58)
    results=[]
    for b in ref.BUDGETS:
        for j,p in enumerate(grid):
            known=tuple(Q(old[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
            rows=[policies[b,j,m] for m in ref.MODES]; prev=groups[b,j]
            initial=[]
            for row in rows:
                rr=row["reward_evaluations"];need(row["joint_prior"]==ss(p) and row["execution_permission"] is False and [r["reward"] for r in rr]==list(ref.REWARDS),"catalogue_row")
                d=tuple(Q(r["regret_vs_known_objective"]) for r in rr)
                need(d==tuple(k-Q(r["net_decision_value"]) for k,r in zip(known,rr,strict=True)) and max(d)==Q(row["worst_objective_regret"]),"catalogue_regret")
                initial.append(d)
            ol=Q(prev["unrestricted_common_policy_minimax_regret_lower"]);ou=Q(prev["catalogue_minimax_regret_upper"])
            need(ou-ol==Q(prev["minimax_gap"]),"old_gap")
            r=solve_group(initial,ref.MODES,lambda w:price(b,p,w,known,j),ol,ou)
            r.update(budget=b,prior_id=j,joint_prior=ss(p),old_lower=str(ol),old_upper=str(ou),old_gap=str(ou-ol),historical_obstruction_preserved=ou>ol)
            if ol==ou:need(Q(r["lower"])==Q(r["upper"])==ol,"preserve_closed")
            results.append(r)
    clear()
    obstructions=[r for r in results if r["historical_obstruction_preserved"]]
    need(len(obstructions)==6 and {(r["budget"],r["prior_id"]) for r in obstructions}=={(16,0),(16,2),(18,0),(18,2),(18,3),(18,6)},"historical_obstructions")
    need({(r["budget"],r["prior_id"],r["old_gap"]) for r in obstructions}=={(r["budget"],r["prior_id"],r["gap"]) for r in ir["fresh"]["remaining_obstructions"]},"historical_gap_exact")
    return dict(schema="r62-exact-robust-objective-mixture-v1",status="R62_CONDITIONAL_EXACT_ROBUST_OBJECTIVE_MIXTURE",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r61),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=52,raw_failure_artifacts=1,objective_scope="R61_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY",mixture_scope="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE",policy_scope="R61_FIXED_HORIZON_SUCCESS_PRESERVING_FORCED_CONTINUATION_CLASS",pricing_limit=LIMIT,group_cases=36,catalogue_rows=432,mixed_exact_cases=sum(r["mixed_status"]=="EXACT_FULL_STATED_FINITE_CLASS" for r in results),deterministic_exact_cases=sum(r["deterministic_status"]=="EXACT_BOUNDS_MEET" for r in results),historical_obstructions=6,historical_mixed_closed=sum(r["mixed_status"]=="EXACT_FULL_STATED_FINITE_CLASS" for r in obstructions),pricing_rounds=sum(len(r["rounds"]) for r in results),new_columns=sum(len(r["added_columns"]) for r in results),groups=results,dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**ref.SCOPE,**ref.FLAGS)

def selftest():
    cases=[([(Q(0),Q(2),Q(2)),(Q(2),Q(0),Q(2)),(Q(2),Q(2),Q(0))],Q(4,3)), ([(Q(0),Q(0),Q(0))],Q()), ([(Q(2),Q(3),Q(4)),(Q(2),Q(3),Q(4))],Q(4)), ([(Q(0),Q(4),Q(0)),(Q(2),Q(0),Q(0))],Q(4,3))]
    for cols,t in cases:need(finite_game(cols)[0]==t,"unit_game")
    # Strict missing column lowers the restricted value, then pricing closes.
    initial=[(Q(2),Q(2),Q(2))]*12;extra=(Q(1),)*3
    def price(w):return extra,dict(weighted_regret=str(dot(w,extra)))
    r=solve_group(initial,[str(i) for i in range(12)],price,Q(0),Q(2))
    need(r["mixed_status"]=="EXACT_FULL_STATED_FINITE_CLASS" and r["upper"]=="1" and len(r["added_columns"])==1 and len(r["rounds"])==2,"unit_pricing")
