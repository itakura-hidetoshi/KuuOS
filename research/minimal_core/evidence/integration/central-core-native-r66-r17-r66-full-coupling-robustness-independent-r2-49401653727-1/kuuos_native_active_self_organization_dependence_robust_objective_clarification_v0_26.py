"""R65 finite dependence-robust objective clarification; research only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Fixed R62 success-preserving acquisition class; hidden objective and hidden
dependence model. No real observations, calibration, authority or activation.
"""
from fractions import Fraction as Q
from functools import lru_cache
import itertools

MODELS=("INDEPENDENT","SHARED_LATENT","DUPLICATE","MIXED")
STATES=tuple((m,r) for m in MODELS for r in range(3))
N=len(STATES)
ZERO=(Q(),)*N
LIMIT=64
CHANNELS={
 "ERASURE":((Q(1,4),Q(0),Q(0),Q(3,4)),(Q(0),Q(1,4),Q(0),Q(3,4)),(Q(0),Q(0),Q(1,4),Q(3,4))),
 "NOISY":((Q(3,4),Q(1,8),Q(1,8)),(Q(1,8),Q(3,4),Q(1,8)),(Q(1,8),Q(1,8),Q(3,4)))}
MULT={"STOP":0,"ERASURE":1,"NOISY":2}
FEES=(Q(),Q(1,1024),Q(1,64))
def need(ok,label):
    if not ok:raise ValueError("R65:"+label)
def vec(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def dot(x,y):return sum((a*b for a,b in zip(x,y,strict=True)),Q())
def norm(x):
    s=sum(x)
    return tuple(v/s for v in x) if s else (Q(1,len(x)),)*len(x)
def collapse(w):return tuple(sum(w[i] for i,(_,r) in enumerate(STATES) if r==j) for j in range(3))
def expand(x):return tuple(x[r] for _,r in STATES)

def atoms(q,r):
    row=CHANNELS[q][r]
    a=tuple(s for s,p in enumerate(row) for _ in range(int(p*8)))
    need(len(a)==8 and all(Q(a.count(s),8)==p for s,p in enumerate(row)),"atom_marginal")
    return a

@lru_cache(None)
def joint(m,r,q1,q2):
    a,b=CHANNELS[q1][r],CHANNELS[q2][r]
    u,v=atoms(q1,r),atoms(q2,r)
    out=[]
    for s,p in enumerate(a):
        row=[]
        for t,z in enumerate(b):
            independent=p*z
            shared=Q(sum(x==s and y==t for x,y in zip(u,v,strict=True)),8)
            duplicate=Q(int(s==t))*p if q1==q2 else independent
            row.append(dict(INDEPENDENT=independent,SHARED_LATENT=shared,DUPLICATE=duplicate,MIXED=(independent+shared)/2)[m])
        out.append(tuple(row))
    out=tuple(out)
    need(tuple(map(sum,out))==a and tuple(sum(row[t] for row in out) for t in range(len(b)))==b and all(x>=0 for row in out for x in row),"joint_marginals")
    return out

@lru_cache(None)
def kernel(h,q):
    need(len(h)<=1 and q in CHANNELS,"history")
    out=[]
    for m,r in STATES:
        row=CHANNELS[q][r]
        if h:
            q1,s=h[0];p=CHANNELS[q1][r][s]
            if p:row=tuple(x/p for x in joint(m,r,q1,q)[s])
            # Unreachable under this state: arbitrary normalized extension,
            # always multiplied by zero on entry to that history.
        need(sum(row)==1 and min(row)>=0,"conditional")
        out.append(row)
    return tuple(out)

def likelihood(h,i):
    m,r=STATES[i]
    if not h:return Q(1)
    if len(h)==1:
        q,s=h[0];return CHANNELS[q][r][s]
    (q,s),(z,t)=h
    return joint(m,r,q,z)[s][t]

def model_checks():
    for m,r in STATES:
        for q,z in itertools.product(CHANNELS,repeat=2):joint(m,r,q,z)
    for q in CHANNELS:
        for r,row in enumerate(CHANNELS[q]):
            for s,p in enumerate(row):
                if p:
                    i=STATES.index(("DUPLICATE",r))
                    need(kernel(((q,s),),q)[i]==tuple(Q(int(t==s)) for t in range(len(row))),"duplicate")
    return dict(state_count=N,joint_tables=N*4,marginal_preservation=True,duplicate_no_new_information_given_model=True)

def finite_game(cols):
    """Exact positive-shift packing LP. Bland pivots, exact dual certificate.
    min over column mixtures max coordinate regret. No floating LP.
    """
    n=len(cols);m=len(cols[0])
    need(n>0 and m>0 and all(len(d)==m and min(d)>=0 for d in cols),"lp_input")
    a=[[1+d[i] for d in cols]+[Q(int(i==k)) for k in range(m)]+[Q(1)] for i in range(m)]
    a.append([Q(-1)]*n+[Q()]*(m+1))
    basis=list(range(n,n+m))
    pivots=0
    while True:
        j=next((j for j,v in enumerate(a[-1][:-1]) if v<0),None)
        if j is None:break
        options=[(a[i][-1]/a[i][j],basis[i],i) for i in range(m) if a[i][j]>0]
        need(bool(options),"lp_unbounded")
        _,_,i=min(options);p=a[i][j];a[i]=[x/p for x in a[i]]
        for k in range(m+1):
            if k!=i and a[k][j]:
                z=a[k][j];a[k]=[u-z*v for u,v in zip(a[k],a[i],strict=True)]
        basis[i]=j;pivots+=1
        need(pivots<=20000,"lp_pivot_cap")
    scale=a[-1][-1];need(scale>0,"lp_scale")
    xs=[Q()]*n
    for i,j in enumerate(basis):
        if j<n:xs[j]=a[i][-1]
    y=a[-1][n:n+m]
    need(sum(xs)==sum(y)==scale and min(xs)>=0 and min(y)>=0,"lp_mass")
    mu=tuple(v/scale for v in xs);w=tuple(v/scale for v in y);t=1/scale-1
    v=tuple(sum(mu[j]*cols[j][i] for j in range(n)) for i in range(m))
    verify_game(cols,w,mu,t,v)
    return t,w,mu,v,pivots

def verify_game(cols,w,mu,t,v):
    need(len(w)==len(v)==len(cols[0]) and len(mu)==len(cols) and min(w)>=0 and min(mu)>=0 and sum(w)==sum(mu)==1,"lp_feasible")
    need(v==tuple(sum(mu[j]*cols[j][i] for j in range(len(cols))) for i in range(len(w))) and max(v)==dot(w,v)==t and min(dot(w,d) for d in cols)==t,"lp_duality")

def make_solver(price,fee,success):
    def choose(h,w):
        base,cert=price(collapse(w))
        need(vec(cert["regrets"])==base and vec(cert["weights"])==collapse(w) and Q(cert["weighted_regret"])==dot(collapse(w),base) and cert["conditional_success"]==success and cert["execution_permission"] is False,"terminal")
        best=(expand(base),ZERO,ZERO,dict(action="STOP",terminal=cert))
        if len(h)==2:return best
        for q in CHANNELS:
            K=kernel(h,q);g=[Q()]*N;f=[fee*MULT[q]]*N;n=[Q(1)]*N;branches=[]
            for s in range(len(K[0])):
                mass=tuple(w[i]*K[i][s] for i in range(N));post=norm(mass)
                cg,cf,cn,tree=choose(h+((q,s),),post)
                branches.append(dict(signal=s,mass=str(sum(mass)),posterior=ss(post),tree=tree))
                for i in range(N):
                    g[i]+=K[i][s]*cg[i];f[i]+=K[i][s]*cf[i];n[i]+=K[i][s]*cn[i]
            need(sum(Q(b["mass"]) for b in branches)==1 and tuple(sum(Q(b["mass"])*Q(b["posterior"][i]) for b in branches) for i in range(N))==w,"posterior_martingale")
            cand=(tuple(g),tuple(f),tuple(n),dict(action=q,branches=branches))
            if dot(w,tuple(x+y for x,y in zip(cand[0],cand[1],strict=True)))<dot(w,tuple(x+y for x,y in zip(best[0],best[1],strict=True))):best=cand
        return best
    def solve(w):
        need(len(w)==N and min(w)>=0 and sum(w)==1,"belief")
        g,f,n,tree=choose((),w)
        d=tuple(x+y for x,y in zip(g,f,strict=True))
        need(min(g)>=0 and all(0<=x<=2 for x in n) and all(0<=x<=4*fee for x in f),"bounds")
        return dict(regrets=ss(d),gross=ss(g),fees=ss(f),queries=ss(n),tree=tree,weighted=str(dot(w,d)))
    return solve

def replay_tree(tree,fee,success):
    """Forward, unconditional trajectory masses, independent of posterior DP."""
    g=[Q()]*N;f=[Q()]*N;n=[Q()]*N
    def go(t,h):
        action=t["action"]
        if action=="STOP":
            p=t["terminal"];need(p["conditional_success"]==success and p["execution_permission"] is False,"leaf_success")
            for i,(_,r) in enumerate(STATES):g[i]+=likelihood(h,i)*Q(p["regrets"][r])
            return
        need(len(h)<2 and action in CHANNELS,"tree_action")
        for i in range(N):
            mass=likelihood(h,i);f[i]+=mass*fee*MULT[action];n[i]+=mass
        need([x["signal"] for x in t["branches"]]==list(range(len(CHANNELS[action][0]))),"tree_branches")
        for b in t["branches"]:go(b["tree"],h+((action,b["signal"]),))
    go(tree,())
    return tuple(g),tuple(f),tuple(n)

def old_tree(cert):
    nodes={n["id"]:n for n in cert["nodes"]}
    def go(k):
        n=nodes[k];a=n["offers"][n["selected"]]
        if a["action"]=="STOP":return dict(action="STOP",terminal=a["policy"])
        return dict(action=a["action"],branches=[dict(signal=b["signal"],tree=go(b["child"])) for b in a["branches"]])
    return go(cert["root"])

def parent_columns(one,seq,fee,success):
    cols={c["id"]:c for c in one["initial_columns"]+one["added_columns"]}
    def onecol(k):
        c=cols[k];d=expand(vec(c["regrets"]));g=expand(vec(c["gross_regrets"]));f=(Q(c["fee"]),)*N;n=(Q(int(c["action"]!="SKIP")),)*N
        need(d==tuple(x+y for x,y in zip(g,f,strict=True)),"one_step")
        return dict(id="R63_"+k,regrets=ss(d),gross=ss(g),fees=ss(f),queries=ss(n),source_parent=k)
    initial=[onecol(m["id"]) for m in one["mixture"]]
    old={c["id"]:c for c in seq["initial_columns"]+seq["added_columns"]}
    naive=[]
    for mix in seq["mixture"]:
        c=old[mix["id"]]
        if "source_parent" in c:t=onecol(c["source_parent"])
        else:
            tree=old_tree(seq["rounds"][c["source_round"]]["pricing"])
            g,f,n=replay_tree(tree,fee,success);d=tuple(x+y for x,y in zip(g,f,strict=True))
            t=dict(id="R64_"+c["id"],regrets=ss(d),gross=ss(g),fees=ss(f),queries=ss(n),tree=tree)
        need(vec(t["regrets"])[:3]==vec(c["regrets"]) and vec(t["gross"])[:3]==vec(c["gross_regrets"]) and vec(t["fees"])[:3]==vec(c["conditional_fees"]),"independent_policy_replay")
        naive.append((Q(mix["probability"]),t))
        if t["id"] not in [x["id"] for x in initial]:initial.append(t)
    def avg(field):return tuple(sum(z*Q(t[field][i]) for z,t in naive) for i in range(N))
    d=avg("regrets")
    need(max(d[:3])==Q(seq["upper"]) and sum(z for z,t in naive)==1,"r64_replay")
    return initial,dict(regrets=ss(d),gross=ss(avg("gross")),fees=ss(avg("fees")),queries=ss(avg("queries")),mixture=[dict(id=t["id"],probability=str(z)) for z,t in naive])

def master(one,seq,price,fee,success):
    need(Q(one["lower"])==Q(one["upper"]) and Q(seq["lower"])==Q(seq["upper"]),"parent_exact")
    lo0=Q(seq["upper"]);hi0=Q(one["upper"])
    solve=make_solver(price,fee,success)
    w0=vec(seq["rounds"][-1]["dual_weights"])+(Q(),)*(N-3)
    independent=solve(w0)
    need(Q(independent["weighted"])==lo0,"r64_independent_recovery")
    initial,naive=parent_columns(one,seq,fee,success);cols=list(initial);rounds=[];low=lo0
    for k in range(LIMIT):
        ds=[vec(c["regrets"]) for c in cols];t,w,mu,v,pivots=finite_game(ds)
        p=solve(w);d=vec(p["regrets"]);l=dot(w,d)
        need(l==Q(p["weighted"])<=t and lo0<=t<=hi0 and t<=max(vec(naive["regrets"])),"robust_bounds")
        g,f,n=replay_tree(p["tree"],fee,success)
        need((g,f,n)==(vec(p["gross"]),vec(p["fees"]),vec(p["queries"])),"forward_replay")
        low=max(low,l)
        rounds.append(dict(dual=ss(w),primal=ss(mu),value=str(t),expected=ss(v),pricing=p,pivots=pivots))
        if l==t or k+1==LIMIT:break
        need(d not in ds,"strict_new_column")
        cols.append(dict(id="PRICE_"+str(k),**{x:p[x] for x in ("regrets","gross","fees","queries","tree")}))
    need(low<=t,"lower")
    def avg(field):return tuple(sum(z*Q(c[field][i]) for z,c in zip(mu,cols,strict=True)) for i in range(N))
    gross,fees,queries=map(avg,("gross","fees","queries"))
    need(tuple(x+y for x,y in zip(gross,fees,strict=True))==v,"mixture")
    return dict(fee=str(fee),lower=str(low),upper=str(t),gap=str(t-low),exact=low==t,r64_value=str(lo0),r63_value=str(hi0),r64_naive=naive,independent_recovery=independent,columns=cols,rounds=rounds,expected=ss(v),gross=ss(gross),fees=ss(fees),queries=ss(queries),strict_improvement=t<hi0,execution_permission=False)

def evaluate(r64,r63,r62,r60,r58,p57,g,c,ref,independent_factory=None):
    checks=model_checks()
    need(r64["exact_cases"]==108 and r64["strict_sequential_improvement_cases"]==10 and r64["memory_head"]==c.JOIN and r64["checkpoint_digest"]==c.CHECKPOINT,"r64")
    for p in (r64,r63,r62,r60):need(all(p[k]==v for k,v in ref.FLAGS.items()) and all(p[k]==v for k,v in ref.SCOPE.items()),"scope")
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    a={(x["budget"],x["prior_id"]):x for x in r63["groups"]};b={(x["budget"],x["prior_id"]):x for x in r62["groups"]}
    if independent_factory is None:raw,clear=c.make_oracle(ref,r60,p57,g,r58)
    else:
        ind,clear=independent_factory(r60,r58,p57,g)
        def raw(b,p,w,vstar,j):
            cert=ind(b,j,p,w,vstar);return vec(cert["regrets"]),cert
    groups=[]
    for x in r64["groups"]:
        k=x["budget"],x["prior_id"];budget,j=k;prior=vec(x["joint_prior"])
        pg=a[k];base=b[k];success=base["rounds"][0]["pricing"]["conditional_success"]
        vstar=tuple(Q(known[R,budget,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
        @lru_cache(None)
        def price(w):return raw(budget,prior,w,vstar,j)
        rows=[]
        for one,seq,fee in zip(pg["optional"],x["fee_cases"],FEES,strict=True):
            need(Q(one["fee_unit"])==Q(seq["fee_unit"])==fee,"fee")
            rows.append(master(one,seq,price,fee,success))
        need(all(Q(u["lower"])<=Q(v["upper"]) for u,v in zip(rows,rows[1:])),"fee_monotone")
        groups.append(dict(budget=budget,prior_id=j,joint_prior=ss(prior),historical_deterministic_obstruction=x["historical_deterministic_obstruction"],fee_cases=rows,execution_permission=False))
        price.cache_clear()
    clear()
    rows=[r for g in groups for r in g["fee_cases"]]
    need(len(groups)==36 and len(rows)==108,"coverage")
    return dict(status="R65_FINITE_DEPENDENCE_RESEARCH",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,models=list(MODELS),states=[list(s) for s in STATES],model_checks=checks,prior_git_archives=58,raw_failure_artifacts=1,group_cases=36,fee_cases=108,exact_cases=sum(r["exact"] for r in rows),strict_robust_sequential_improvement_cases=sum(r["strict_improvement"] for r in rows),r64_naive_worst_cases_increased=sum(max(vec(r["r64_naive"]["regrets"]))>Q(r["r64_value"]) for r in rows),robust_improves_over_naive_cases=sum(Q(r["upper"])<max(vec(r["r64_naive"]["regrets"])) for r in rows),groups=groups,dispatch_decision="HOLD_NO_CALIBRATED_DEPENDENCE_OR_AUTHORITY",**ref.SCOPE,**ref.FLAGS)
