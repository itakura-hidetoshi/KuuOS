"""R67: globally consistent counterfactual coupling descent, horizon two.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Four potential signals E1,N1,E2,N2 have a common joint law, fixed before
root randomization, with the R64 fixed univariate marginals for each objective.
Second-stage potential signals are shared across counterfactual first queries:
this is a stronger synthetic compatibility assumption, NOT a real finding.
Only the chosen query and observed signal enter the policy.
"""
import itertools
from fractions import Fraction as Q
from functools import lru_cache
A=("ERASURE","NOISY");PAIRS=tuple(itertools.product(A,repeat=2))
VARS=("ERASURE","NOISY","ERASURE","NOISY")
EDGES=((0,2),(0,3),(1,2),(1,3))
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),
   "NOISY":((6,1,1),(1,6,1),(1,1,6))}
FEES=(Q(),Q(1,1024),Q(1,64))
LIMIT=96
SCOPE="ALL_GLOBAL_FOUR_POTENTIAL_SIGNAL_LAWS_FIXED_UNIVARIATE_MARGINALS_HORIZON_TWO_EX_ANTE_SHARED_SECOND_STAGE"
def need(ok,label):
    if not ok:raise ValueError("R67:"+label)
def v(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def simplex(x):return bool(x) and min(x)>=0 and sum(x)==1

@lru_cache(None)
def support(r):
    return tuple(tuple(i for i,z in enumerate(K[q][r]) if z) for q in VARS)
@lru_cache(None)
def atoms(r):return tuple(itertools.product(*support(r)))
@lru_cache(None)
def constraints(r):
    S=support(r)
    ind=tuple((k,s) for k in range(4) for s in S[k][:-1])
    C=tuple((Q(1),)+tuple(Q(int(a[k]==s)) for k,s in ind) for a in atoms(r))
    b=(Q(1),)+tuple(Q(K[VARS[k]][r][s],8) for k,s in ind)
    need(len(C)==36 and len(b)==7,"constraint_shape")
    return C,b,ind
def transpose(cols):return tuple(zip(*cols,strict=True))
def encode(s):return dict(objective=s[0],atom_weights=ss(s[1]))
def decode(s):return s["objective"],v(s["atom_weights"])
def valid_law(s):
    r,p=s;need(r in range(3) and len(p)==len(atoms(r)) and simplex(p),"joint_law")
    C,b,_=constraints(r);need(tuple(sum(p[j]*C[j][i] for j in range(len(p))) for i in range(len(b)))==b,"joint_marginals")
    for k,q in enumerate(VARS):
        need(tuple(sum(z for a,z in zip(atoms(r),p,strict=True) if a[k]==j) for j in range(len(K[q][r])))==tuple(Q(z,8) for z in K[q][r]),"all_marginals")
@lru_cache(None)
def project(s):
    valid_law(s);r,p=s;out=[]
    for (q,z),(i,j) in zip(PAIRS,EDGES,strict=True):
        m,n=len(K[q][r]),len(K[z][r]);t=[Q()]*(m*n)
        for a,x in zip(atoms(r),p,strict=True):t[a[i]*n+a[j]]+=x
        out.append(tuple(t))
    return r,tuple(out)
def quantile(r,k,u):
    total=0
    for s,z in enumerate(K[VARS[k]][r]):
        total+=z
        if u<total:return s
    raise ValueError("quantile")
@lru_cache(None)
def seed_law(r,model):
    independent=tuple(Q(K[VARS[0]][r][a[0]]*K[VARS[1]][r][a[1]]*K[VARS[2]][r][a[2]]*K[VARS[3]][r][a[3]],8**4) for a in atoms(r))
    counts={a:0 for a in atoms(r)}
    for u in range(8):counts[tuple(quantile(r,k,u) for k in range(4))]+=1
    shared=tuple(Q(counts[a],8) for a in atoms(r))
    duplicate=tuple(Q(K["ERASURE"][r][a[0]]*K["NOISY"][r][a[1]],64) if a[0]==a[2] and a[1]==a[3] else Q() for a in atoms(r))
    p={"INDEPENDENT":independent,"SHARED_LATENT":shared,"DUPLICATE":duplicate,"MIXED":tuple((x+y)/2 for x,y in zip(independent,shared,strict=True))}[model]
    s=r,p;valid_law(s);return s
def seeds(parent):
    out=[];full=[]
    for model,r in parent.STATES:
        s=seed_law(r,model);expected=(r,tuple(tuple(x for line in parent.joint(model,r,q,z) for x in line) for q,z in PAIRS))
        need(project(s)==expected,"r65_global_lift")
        full.append(s)
        if project(s) not in [project(t) for t in out]:out.append(s)
    return out,full

def linear(M,b):
    n=len(b);a=[list(map(Q,row))+[Q(z)] for row,z in zip(M,b,strict=True)]
    need(len(a)==n and all(len(row)==n+1 for row in a),"linear_shape")
    for j in range(n):
        i=next((k for k in range(j,n) if a[k][j]),None)
        if i is None:return None
        a[i],a[j]=a[j],a[i];q=a[j][j];a[j]=[x/q for x in a[j]]
        for k in range(n):
            if k!=j and a[k][j]:
                q=a[k][j];a[k]=[x-q*y for x,y in zip(a[k],a[j],strict=True)]
    return tuple(row[-1] for row in a)
def rank(cols):
    basis={}
    for col in cols:
        x=list(col)
        for i,row in sorted(basis.items()):
            if x[i]:
                a=x[i];x=[b-a*c for b,c in zip(x,row,strict=True)]
        pivot=next((i for i,z in enumerate(x) if z),None)
        if pivot is not None:
            q=x[pivot];basis[pivot]=tuple(z/q for z in x)
    return len(basis)
@lru_cache(None)
def initial_basis(r):
    C,b,_=constraints(r);p=seed_law(r,"SHARED_LATENT")[1]
    B=[i for i,z in enumerate(p) if z]
    need(rank([C[i] for i in B])==len(B),"monotone_support_rank")
    for i in range(len(C)):
        if len(B)==len(b):break
        if i not in B and rank([C[j] for j in B]+[C[i]])>len(B):B.append(i)
    x=linear(transpose([C[i] for i in B]),b)
    need(len(B)==len(b) and x is not None and tuple(p[i] for i in B)==x and min(x)>=0,"initial_basis")
    return tuple(B)

def verify_lp(r,cost,p,y,t):
    valid_law((r,p));C,b,_=constraints(r)
    need(len(cost)==len(C) and len(y)==len(b) and all(dot(y,col)>=z for col,z in zip(C,cost,strict=True)),"joint_dual_feasibility")
    need(dot(p,cost)==t==dot(y,b),"joint_duality")
def joint_lp(r,cost):
    """Exact feasible-basis simplex with Bland's rule. Real-valued global
    law upper bound follows from the rational dual on every supported atom."""
    C,b,_=constraints(r);B=list(initial_basis(r));n=len(C);steps=0
    while True:
        M=transpose([C[j] for j in B]);x=linear(M,b);y=linear([C[j] for j in B],tuple(cost[j] for j in B))
        need(x is not None and y is not None and min(x)>=0,"basis")
        enter=next((j for j in range(n) if j not in B and cost[j]>dot(y,C[j])),None)
        if enter is None:
            p=[Q()]*n
            for j,z in zip(B,x,strict=True):p[j]=z
            p=tuple(p);t=dot(p,cost);verify_lp(r,cost,p,y,t)
            return p,y,t,steps
        d=linear(M,C[enter]);need(d is not None and any(z>0 for z in d),"unbounded")
        _,_,i=min((x[i]/d[i],B[i],i) for i in range(len(B)) if d[i]>0)
        B[i]=enter;steps+=1;need(steps<=10000,"simplex_cap")

def atom_cost(R,P,r,a):
    z=P[r][0]
    for k,((q,t),(i,j)) in enumerate(zip(PAIRS,EDGES,strict=True)):
        z+=P[r][R.OFFSETS[k]+a[i]*R.SHAPES[k][1]+a[j]]
    return z
def worst(R,P):
    out=[]
    for r in range(3):
        cost=tuple(atom_cost(R,P,r,a) for a in atoms(r));p,y,t,steps=joint_lp(r,cost);s=r,p
        need(R.loss(P,project(s))==t,"joint_projection_value")
        out.append(dict(law=encode(s),projection=R.scenario_json(project(s)),dual=ss(y),value=str(t),pivots=steps))
    return max(Q(x["value"]) for x in out),out
def check_worst(R,P,offers):
    need(len(offers)==3,"worst_count")
    vals=[]
    for r,o in enumerate(offers):
        s=decode(o["law"]);need(s[0]==r and R.scenario_read(o["projection"])==project(s),"projection")
        cost=tuple(atom_cost(R,P,r,a) for a in atoms(r));val=Q(o["value"])
        verify_lp(r,cost,s[1],v(o["dual"]),val);need(R.loss(P,project(s))==val,"value");vals.append(val)
    return max(vals)

def event(q,r,s):return s==r if q=="ERASURE" else s!=r
def mismatch(s):
    r,T=s;out=[]
    for (q,z),t in zip(PAIRS,T,strict=True):
        m,n=len(K[q][r]),len(K[z][r])
        out.append(sum(t[i*n+j] for i in range(m) for j in range(n) if event(q,r,i)!=event(z,r,j)))
    return tuple(out)
def cycle_witness(s):
    d=mismatch(s);bad=[k for k,x in enumerate(d) if x>sum(d)-x]
    return [dict(edge=k,mismatches=ss(d),violation=str(2*d[k]-sum(d))) for k in bad]
def impossible_local(R,r):
    """All four event marginals 1/4. Three equalities along a path and
    disagreement on the closing edge violate a necessary global inequality."""
    T=[]
    for k,(q,z) in enumerate(PAIRS):
        a,b=K[q][r],K[z][r];t=[]
        for i,x in enumerate(a):
            for j,y in enumerate(b):
                e,f=event(q,r,i),event(z,r,j)
                if k!=3:mass=(Q(1,4) if e else Q(3,4)) if e==f else Q()
                else:mass=Q() if e and f else Q(1,2) if not e and not f else Q(1,4)
                t.append(mass*Q(x,2 if e else 6)*Q(y,2 if f else 6))
        T.append(tuple(t))
    s=r,tuple(T);R.verify_scenario(s)
    d=mismatch(s);need(d==(Q(),Q(),Q(),Q(1,2)),"obstruction_witness")
    return dict(scenario=R.scenario_json(s),cycle_violations=cycle_witness(s),global_lift_impossible=True)
def gluing_scan(R,r66):
    """Sufficient cycle witness only; absence of a violation is not a lift."""
    total=bad=0;examples=[]
    for g in r66["groups"]:
        for t in g["fee_cases"]:
            for i,x in enumerate(t["rows"]):
                total+=1;s=R.scenario_read(x);R.verify_scenario(s);obs=cycle_witness(s)
                if obs:
                    bad+=1;examples.append(dict(budget=g["budget"],prior_id=g["prior_id"],fee=t["fee"],row=i,violations=obs))
    return dict(local_row_occurrences=total,certified_nonextendible_occurrences=bad,not_classified_by_this_test=total-bad,cycle_witnesses=examples,constructed_obstructions=[impossible_local(R,r) for r in range(3)],absence_is_not_extendibility=True)

def column_key(x):return x["source"],x["id"]
def inherited(R,parent,p65,p66,fee,success):
    cols,P,mu65=R.parent_columns(parent,p65,fee,success)
    n=len(cols);need(p66["initial_columns"]==n and p66["columns"][:n]==cols,"r66_prefix")
    for x in p66["columns"][n:]:
        need(x["source"]=="R66","r66_column_scope");P.append(R.profile(x["tree"],fee,success))
    cols=list(p66["columns"]);need(len(cols)==len({column_key(x) for x in cols}),"typed_columns")
    mu66=v(p66["incumbent"]);need(simplex(mu66) and len(mu66)==len(P),"r66_incumbent")
    need(R.check_worst(R.mix_profile(P,mu66),p66["incumbent_worst_certificate"])==Q(p66["upper"]),"r66_parent_bound")
    mu65=mu65+(Q(),)*(len(P)-len(mu65))
    return cols,P,mu65,mu66

def solve(R,parent,p65,p66,one,fee,price,success):
    lo0=Q(p65["upper"]);hi0=Q(p66["upper"]);need(p65["exact"] and p66["exact"] and Q(p65["lower"])==lo0<=Q(p66["lower"])==hi0<=Q(one["upper"]),"parent_exact")
    rows,full=seeds(parent);nr0=len(rows)
    cols,P,mu65,mu66=inherited(R,parent,p65,p66,fee,success);nc0=len(cols)
    need(max(R.loss(R.mix_profile(P,mu65),project(s)) for s in full)==lo0,"r65_value")
    value66,cert66=worst(R,R.mix_profile(P,mu66));need(lo0<=value66<=hi0,"global_r66_bound")
    value65,cert65=worst(R,R.mix_profile(P,mu65));need(value65>=lo0,"global_r65_bound")
    L=lo0;U=value66;inc=mu66;cert=cert66;source="R66"
    if value65<U:U=value65;inc=mu65;cert=cert65;source="R65"
    rounds=[]
    for k in range(LIMIT):
        proj=[project(s) for s in rows]
        ds=[tuple(R.loss(p,s) for s in proj) for p in P]
        t,w,mu,E,pivots=parent.finite_game(ds)
        l,tree,p,nodes=R.price_tree(proj,w,fee,price,success)
        M=R.mix_profile(P,mu);u,resp=worst(R,M)
        need(l<=t<=u and lo0<=t<=hi0 and check_worst(R,M,resp)==u,"game_bounds")
        L=max(L,l)
        if u<U:U=u;inc=mu;cert=resp;source="ROUND_"+str(k)
        need(L<=U,"global_bounds")
        rr=dict(round=k,rows=len(rows),columns=len(cols),restricted_value=str(t),dual=ss(w),primal=ss(mu),expected=ss(E),pricing_value=str(l),pricing_tree=tree,pricing_nodes=nodes,worst_value=str(u),responses=resp,pivots=pivots,lower=str(L),upper=str(U),added_rows=0,added_column=False)
        rounds.append(rr)
        if L==U or k+1==LIMIT:break
        if l<t:
            need(p not in P,"new_policy")
            P.append(p);cols.append(dict(id="PRICE_"+str(k),source="R67",tree=tree));rr["added_column"]=True
        for x in resp:
            if Q(x["value"])>t:
                s=decode(x["law"]);need(project(s) not in [project(z) for z in rows],"new_global_law")
                rows.append(s);rr["added_rows"]+=1
        need(rr["added_column"] or rr["added_rows"],"separation_stall")
    inc=inc+(Q(),)*(len(P)-len(inc));need(simplex(inc) and check_worst(R,R.mix_profile(P,inc),cert)==U and lo0<=L<=U<=hi0,"final_bounds")
    return dict(fee=str(fee),r65_value=str(lo0),r66_value=str(hi0),r63_value=one["upper"],r66_policy_global_worst=str(value66),r66_worst_certificate=cert66,r65_policy_global_worst=str(value65),r65_worst_certificate=cert65,lower=str(L),upper=str(U),gap=str(U-L),exact=L==U,initial_rows=nr0,initial_columns=nc0,rows=[encode(s) for s in rows],columns=cols,rounds=rounds,incumbent=ss(inc),incumbent_source=source,incumbent_worst_certificate=cert,execution_permission=False)

def audit_case(R,parent,p65,p66,fee,success,t):
    cols,P,mu65,mu66=inherited(R,parent,p65,p66,fee,success);nc0=len(cols)
    initial,_=seeds(parent);laws=[decode(s) for s in t["rows"]];proj=[project(s) for s in laws]
    need(t["initial_rows"]==len(initial) and laws[:len(initial)]==initial and len(proj)==len(set(proj)),"law_catalogue")
    need(t["initial_columns"]==nc0 and t["columns"][:nc0]==cols and len(t["columns"])==len({column_key(c) for c in t["columns"]}),"column_catalogue")
    u66=check_worst(R,R.mix_profile(P,mu66),t["r66_worst_certificate"])
    u65=check_worst(R,R.mix_profile(P,mu65),t["r65_worst_certificate"])
    need(u66==Q(t["r66_policy_global_worst"]) and u65==Q(t["r65_policy_global_worst"]),"parent_upper")
    for c in t["columns"][nc0:]:
        need(c["source"]=="R67","new_column_scope");P.append(R.profile(c["tree"],fee,success))
    L=Q(p65["upper"]);U=min(u66,u65);nr=len(initial);nc=nc0
    for i,rr in enumerate(t["rounds"]):
        need(rr["round"]==i and rr["rows"]==nr and rr["columns"]==nc,"round_shape")
        ds=[tuple(R.loss(p,s) for s in proj[:nr]) for p in P[:nc]];w,mu,E=v(rr["dual"]),v(rr["primal"]),v(rr["expected"]);val=Q(rr["restricted_value"])
        parent.verify_game(ds,w,mu,val,E)
        l=Q(rr["pricing_value"]);p=R.profile(rr["pricing_tree"],fee,success)
        need(l==dot(w,tuple(R.loss(p,s) for s in proj[:nr]))<=val,"price_witness")
        u=check_worst(R,R.mix_profile(P[:nc],mu),rr["responses"]);need(u==Q(rr["worst_value"])>=val,"worst_witness")
        L=max(L,l);U=min(U,u);need(L==Q(rr["lower"])<=U==Q(rr["upper"]),"running_bounds")
        if i+1<len(t["rounds"]):
            need(rr["added_column"]==(l<val),"column_decision")
            if rr["added_column"]:
                need(t["columns"][nc]==dict(id="PRICE_"+str(i),source="R67",tree=rr["pricing_tree"]) and p==P[nc],"column_append");nc+=1
            add=[decode(x["law"]) for x in rr["responses"] if Q(x["value"])>val]
            need(len(add)==rr["added_rows"] and laws[nr:nr+len(add)]==add and (bool(add) or l<val),"law_append");nr+=len(add)
        else:need(not rr["added_column"] and rr["added_rows"]==0 and (L==U or len(t["rounds"])==LIMIT),"termination")
    need(nr==len(laws) and nc==len(P) and check_worst(R,R.mix_profile(P,v(t["incumbent"])),t["incumbent_worst_certificate"])==U and Q(t["r65_value"])<=L==Q(t["lower"])<=U==Q(t["upper"])<=Q(t["r66_value"]) and Q(t["gap"])==U-L and t["exact"]==(L==U),"final_certificate")
    return len(t["rounds"]),3*len(t["rounds"])+9

def evaluate(r66,r65,r63,r62,r60,r58,p57,g,R,parent,c,ref,independent_factory=None):
    need(r66["status"]=="R66_FULL_PROTOCOL_PAIR_COUPLING_RESEARCH" and r66["exact_cases"]==108 and r66["memory_head"]==c.JOIN and r66["checkpoint_digest"]==c.CHECKPOINT,"r66")
    for x in (r66,r65,r63,r62,r60):need(all(x[k]==z for k,z in ref.FLAGS.items()) and all(x[k]==z for k,z in ref.SCOPE.items()),"scope")
    seed_rows,full=seeds(parent);need(len(full)==12,"r65_lifts")
    scan=gluing_scan(R,r66)
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    p65={(x["budget"],x["prior_id"]):x for x in r65["groups"]};one={(x["budget"],x["prior_id"]):x for x in r63["groups"]};base={(x["budget"],x["prior_id"]):x for x in r62["groups"]}
    if independent_factory is None:raw,clear=c.make_oracle(ref,r60,p57,g,r58)
    else:
        ind,clear=independent_factory(r60,r58,p57,g)
        def raw(b,p,w,star,j):
            cert=ind(b,j,p,w,star);return v(cert["regrets"]),cert
    out=[];counts=[0,0]
    for x in r66["groups"]:
        b,j=k=x["budget"],x["prior_id"];prior=v(x["joint_prior"]);success=base[k]["rounds"][0]["pricing"]["conditional_success"]
        star=tuple(Q(known[R0,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R0 in ref.REWARDS)
        @lru_cache(None)
        def price(w):return raw(b,prior,w,star,j)
        rows=[]
        for pp,rr,oo,fee in zip(p65[k]["fee_cases"],x["fee_cases"],one[k]["optional"],FEES,strict=True):
            need(Q(pp["fee"])==Q(rr["fee"])==Q(oo["fee_unit"])==fee,"fee")
            t=solve(R,parent,pp,rr,oo,fee,price,success);n,d=audit_case(R,parent,pp,rr,fee,success,t);counts[0]+=n;counts[1]+=d;rows.append(t)
        need(all(Q(a["lower"])<=Q(b["upper"]) for a,b in zip(rows,rows[1:])),"fee_monotone")
        out.append(dict(budget=b,prior_id=j,joint_prior=ss(prior),historical_deterministic_obstruction=x["historical_deterministic_obstruction"],fee_cases=rows,execution_permission=False))
        price.cache_clear()
    clear()
    allrows=[x for g in out for x in g["fee_cases"]];need(len(out)==36 and len(allrows)==108,"coverage")
    return dict(status="R67_GLOBAL_COUPLING_DESCENT_RESEARCH",coupling_scope=SCOPE,shared_second_stage_potential_signals=True,continuous_joint_duals=True,dependence_scope_not_real=True,global_atom_count_per_objective=36,independent_marginal_constraint_count=7,r65_global_lifts=12,distinct_seed_projections=len(seed_rows),gluing_scan=scan,memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,prior_git_archives=63,raw_failure_artifacts=1,group_cases=36,fee_cases=108,exact_cases=sum(t["exact"] for t in allrows),bounded_cases=sum(not t["exact"] for t in allrows),pricing_rounds=counts[0],joint_dual_checks=counts[1],strict_improvement_vs_r66=sum(Q(t["upper"])<Q(t["r66_value"]) for t in allrows),strict_improvement_vs_one_step=sum(Q(t["upper"])<Q(t["r63_value"]) for t in allrows),strict_premium_vs_r65=sum(Q(t["lower"])>Q(t["r65_value"]) for t in allrows),groups=out,dispatch_decision="HOLD_NO_CALIBRATED_MARGINALS_OR_GLOBAL_LAW_AUTHORITY",**ref.SCOPE,**ref.FLAGS)
