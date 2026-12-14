"""R66: full marginal-constrained coupling robustness, horizon two.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
For each fixed objective and ordered first/second query pair, nature selects
an arbitrary coupling of the fixed R64 marginals before the root random draw.
The four pair tables may differ; a common potential-outcome joint law across
counterfactual protocols is not imposed. This class contains R65.
No real calibration, permission, observation, activation, or adoption.
"""
from fractions import Fraction as Q
from functools import lru_cache
import itertools
A=("ERASURE","NOISY")
PAIRS=tuple(itertools.product(A,repeat=2))
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),
   "NOISY":((6,1,1),(1,6,1),(1,1,6))}
MULT={"ERASURE":1,"NOISY":2}
FEES=(Q(),Q(1,1024),Q(1,64))
LIMIT=96
SHAPES=tuple((len(K[a][0]),len(K[b][0])) for a,b in PAIRS)
NCOEF=1+sum(m*n for m,n in SHAPES)
OFFSETS=tuple(1+sum(m*n for m,n in SHAPES[:k]) for k in range(4))
def need(ok,label):
    if not ok:raise ValueError("R66-coupling:"+label)
def v(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def simplex(x):return bool(x) and min(x)>=0 and sum(x)==1

def allocations(total,caps):
    if len(caps)==1:
        if 0<=total<=caps[0]:yield (total,)
        return
    for a in range(max(0,total-sum(caps[1:])),min(total,caps[0])+1):
        for b in allocations(total-a,caps[1:]):yield (a,)+b

@lru_cache(None)
def tables(a,b):
    """All nonnegative integer tables with integer row/column margins."""
    need(sum(a)==sum(b)==8 and min(a)>=0 and min(b)>=0,"margins")
    def walk(i,rem):
        if i==len(a):
            if not any(rem):yield ()
            return
        for row in allocations(a[i],rem):
            for tail in walk(i+1,tuple(x-y for x,y in zip(rem,row,strict=True))):yield row+tail
    out=tuple(walk(0,b));need(bool(out),"empty_transport")
    return out

def verify_transport(a,b,C,P,u,z,val):
    m,n=len(a),len(b)
    need(len(P)==len(C)==m*n and len(u)==m and len(z)==n and min(P)>=0,"transport_shape")
    need(tuple(sum(P[i*n+j] for j in range(n)) for i in range(m))==tuple(Q(x,8) for x in a) and tuple(sum(P[i*n+j] for i in range(m)) for j in range(n))==tuple(Q(x,8) for x in b),"transport_marginal")
    need(all(u[i]+z[j]>=C[i*n+j] for i in range(m) for j in range(n)),"transport_dual_feasible")
    need(dot(C,P)==val==sum(Q(x,8)*y for x,y in zip(a,u,strict=True))+sum(Q(x,8)*y for x,y in zip(b,z,strict=True)),"transport_duality")

def transport(a,b,C):
    """Exact maximizing coupling plus a dual for ALL real couplings.
    Integer enumeration is only a search mechanism, not the upper-bound
    argument. A rational feasible transport dual proves the continuous bound.
    """
    m,n=len(a),len(b)
    ints=max(tables(a,b),key=lambda t:(dot(C,t),t))
    P=tuple(Q(x,8) for x in ints);val=dot(C,P)
    # x_i=-u_i, y_j=z_j: y_j >= x_i+C_ij. Equality on support.
    edges=[(i,m+j,C[i*n+j]) for i in range(m) for j in range(n)]
    edges.extend((m+j,i,-C[i*n+j]) for i in range(m) for j in range(n) if P[i*n+j])
    d=[Q()]*(m+n)
    for _ in range(m+n):
        change=False
        for i,j,c in edges:
            if d[j]<d[i]+c:d[j]=d[i]+c;change=True
        if not change:break
    need(all(d[j]>=d[i]+c for i,j,c in edges),"transport_dual_obstruction")
    u=tuple(-x for x in d[:m]);z=tuple(d[m:])
    verify_transport(a,b,C,P,u,z,val)
    return P,dict(value=str(val),row_dual=ss(u),column_dual=ss(z))

def scenario_json(s):return dict(objective=s[0],tables=[ss(t) for t in s[1]])
def scenario_read(s):return s["objective"],tuple(v(t) for t in s["tables"])
def verify_scenario(s):
    r,T=s;need(r in range(3) and len(T)==4,"scenario")
    for k,(a,b) in enumerate(PAIRS):
        m,n=SHAPES[k];P=T[k]
        need(len(P)==m*n and min(P)>=0 and tuple(sum(P[i*n+j] for j in range(n)) for i in range(m))==tuple(Q(x,8) for x in K[a][r]) and tuple(sum(P[i*n+j] for i in range(m)) for j in range(n))==tuple(Q(x,8) for x in K[b][r]),"scenario_marginal")
def seeds(parent):
    out=[]
    for model,r in parent.STATES:
        s=(r,tuple(tuple(x for row in parent.joint(model,r,a,b) for x in row) for a,b in PAIRS))
        verify_scenario(s)
        if s not in out:out.append(s)
    return out

def likelihood(h,s):
    r,T=s
    if not h:return Q(1)
    q,i=h[0]
    if len(h)==1:return Q(K[q][r][i],8)
    need(len(h)==2,"history")
    z,j=h[1];k=PAIRS.index((q,z))
    return T[k][i*SHAPES[k][1]+j]

def leaf(t,success):
    need(t["action"]=="STOP","leaf_action")
    p=t["terminal"];d=v(p["regrets"]);w=v(p["weights"])
    need(len(d)==len(w)==3 and min(d)>=0 and simplex(w) and dot(w,d)==Q(p["weighted_regret"]) and p["conditional_success"]==success and p["execution_permission"] is False,"leaf_success")
    return d

def profile(tree,fee,success):
    """Affine regret in pair-coupling coordinates, one vector per objective.
    Only the realized history selects actions. All unreachable branches
    remain defined, including states absent from a dual support.
    """
    if tree["action"]=="STOP":
        d=leaf(tree,success)
        return tuple((x,)+(Q(),)*(NCOEF-1) for x in d)
    q=tree["action"];need(q in A,"root_action")
    m=len(K[q][0]);B=tree["branches"]
    need([b["signal"] for b in B]==list(range(m)),"root_branches")
    P=[[fee*MULT[q]]+[Q()]*(NCOEF-1) for _ in range(3)]
    for i,b in enumerate(B):
        t=b["tree"];z=t["action"]
        if z=="STOP":
            d=leaf(t,success)
            for r in range(3):P[r][0]+=Q(K[q][r][i],8)*d[r]
        else:
            need(z in A,"second_action");k=PAIRS.index((q,z));n=SHAPES[k][1]
            need([b["signal"] for b in t["branches"]]==list(range(n)),"second_branches")
            for r in range(3):P[r][0]+=Q(K[q][r][i],8)*fee*MULT[z]
            for j,x in enumerate(t["branches"]):
                d=leaf(x["tree"],success)
                for r in range(3):P[r][OFFSETS[k]+i*n+j]+=d[r]
    return tuple(map(tuple,P))

def constant_profile(d):
    return tuple((x,)+(Q(),)*(NCOEF-1) for x in d)

def loss(P,s):
    r,T=s;return P[r][0]+sum(dot(P[r][off:off+m*n],t) for off,(m,n),t in zip(OFFSETS,SHAPES,T,strict=True))

def mix_profile(P,mu):
    need(len(P)==len(mu) and simplex(mu),"mixture")
    return tuple(tuple(sum(z*p[r][j] for p,z in zip(P,mu,strict=True)) for j in range(NCOEF)) for r in range(3))

def worst(P):
    offers=[]
    for r in range(3):
        T=[];certs=[];val=P[r][0]
        for k,(a,b) in enumerate(PAIRS):
            m,n=SHAPES[k];C=P[r][OFFSETS[k]:OFFSETS[k]+m*n]
            t,cert=transport(K[a][r],K[b][r],C)
            T.append(t);certs.append(cert);val+=Q(cert["value"])
        s=(r,tuple(T));verify_scenario(s);need(loss(P,s)==val,"response")
        offers.append(dict(scenario=scenario_json(s),value=str(val),transport_duals=certs))
    return max(Q(x["value"]) for x in offers),offers

def check_worst(P,offers):
    need([x["scenario"]["objective"] for x in offers]==[0,1,2],"response_coverage")
    for r,x in enumerate(offers):
        s=scenario_read(x["scenario"]);verify_scenario(s);val=P[r][0]
        need(len(x["transport_duals"])==4,"response_pairs")
        for k,((a,b),cert) in enumerate(zip(PAIRS,x["transport_duals"],strict=True)):
            m,n=SHAPES[k];C=P[r][OFFSETS[k]:OFFSETS[k]+m*n]
            z=Q(cert["value"]);verify_transport(K[a][r],K[b][r],C,s[1][k],v(cert["row_dual"]),v(cert["column_dual"]),z);val+=z
        need(val==Q(x["value"])==loss(P,s),"response_value")
    return max(Q(x["value"]) for x in offers)

def price_tree(rows,w,fee,price,success):
    """Full-class scalar pricing by absolute history mass Bellman.
    The belief is a dual certificate, not an authorized real distribution.
    """
    need(len(rows)==len(w) and simplex(w),"pricing_weights")
    nodes=0
    @lru_cache(None)
    def choose(h):
        nonlocal nodes
        nodes+=1
        mass=tuple(z*likelihood(h,s) for z,s in zip(w,rows,strict=True));p=sum(mass)
        W=tuple(sum(z for z,s in zip(mass,rows,strict=True) if s[0]==r) for r in range(3))
        post=tuple(x/p for x in W) if p else (Q(1,3),)*3
        d,cert=price(post)
        need(v(cert["regrets"])==d and v(cert["weights"])==post and leaf(dict(action="STOP",terminal=cert),success)==d,"terminal")
        best=(dot(W,d),dict(action="STOP",terminal=cert))
        if len(h)==2 or not p:return best
        for q in A:
            children=[choose(h+((q,j),)) for j in range(len(K[q][0]))]
            value=p*fee*MULT[q]+sum(x[0] for x in children)
            if value<best[0]:best=(value,dict(action=q,branches=[dict(signal=j,tree=x[1]) for j,x in enumerate(children)]))
        return best
    val,tree=choose(())
    P=profile(tree,fee,success)
    need(val==dot(w,tuple(loss(P,s) for s in rows)),"pricing_replay")
    return val,tree,P,nodes

def parent_columns(parent,row,fee,success):
    full=[(r,tuple(tuple(x for line in parent.joint(m,r,a,b) for x in line) for a,b in PAIRS)) for m,r in parent.STATES]
    cols=[];profiles=[]
    for c in row["columns"]:
        if "source_parent" in c:
            d=v(c["regrets"]);need(d==parent.expand(d[:3]),"one_step_lift")
            P=constant_profile(d[:3])
        else:P=profile(c["tree"],fee,success)
        need(tuple(loss(P,s) for s in full)==v(c["regrets"]),"r65_column_replay")
        cols.append(dict(id=c["id"],source="R65"));profiles.append(P)
    mu=v(row["rounds"][-1]["primal"]);need(len(mu)==len(cols) and simplex(mu),"r65_mixture")
    need(max(loss(mix_profile(profiles,mu),s) for s in full)==Q(row["upper"]),"r65_value")
    return cols,profiles,mu

def solve(parent,row,one,fee,price,success):
    lo0=Q(row["upper"]);hi0=Q(one["upper"])
    need(row["exact"] and Q(row["lower"])==lo0 and Q(one["lower"])==hi0 and lo0<=hi0,"parent_exact")
    rows=seeds(parent);initial_rows=len(rows)
    cols,P,parent_mu=parent_columns(parent,row,fee,success);initial_cols=len(cols)
    byid={x["id"]:i for i,x in enumerate(cols)}
    one_mu=[Q()]*len(cols)
    for m in one["mixture"]:one_mu[byid["R63_"+m["id"]]]=Q(m["probability"])
    one_mu=tuple(one_mu);need(simplex(one_mu),"one_step_mixture")
    one_value,one_cert=worst(mix_profile(P,one_mu));need(one_value==hi0,"one_step_embedding")
    parent_value,parent_cert=worst(mix_profile(P,parent_mu));need(lo0<=parent_value,"parent_coupling")
    L=lo0;U=hi0;inc=one_mu;inc_cert=one_cert;inc_source="R63"
    if parent_value<U:U=parent_value;inc=parent_mu;inc_cert=parent_cert;inc_source="R65"
    rounds=[]
    for k in range(LIMIT):
        ds=[tuple(loss(p,s) for s in rows) for p in P]
        t,w,mu,E,pivots=parent.finite_game(ds)
        l,tree,p,nodes=price_tree(rows,w,fee,price,success)
        mix=mix_profile(P,mu);u,resp=worst(mix)
        need(l<=t<=u and lo0<=t<=hi0 and check_worst(mix,resp)==u,"game_bounds")
        L=max(L,l)
        if u<U:U=u;inc=mu;inc_cert=resp;inc_source="ROUND_"+str(k)
        need(L<=U,"global_bounds")
        rr=dict(round=k,rows=len(rows),columns=len(cols),restricted_value=str(t),dual=ss(w),primal=ss(mu),expected=ss(E),pricing_value=str(l),pricing_tree=tree,pricing_nodes=nodes,worst_value=str(u),responses=resp,pivots=pivots,lower=str(L),upper=str(U),added_rows=0,added_column=False)
        rounds.append(rr)
        if L==U or k+1==LIMIT:break
        if l<t:
            need(p not in P,"new_policy")
            P.append(p);cols.append(dict(id="PRICE_"+str(k),source="R66",tree=tree));rr["added_column"]=True
        for x in resp:
            if Q(x["value"])>t:
                s=scenario_read(x["scenario"]);need(s not in rows,"new_coupling")
                rows.append(s);rr["added_rows"]+=1
        need(rr["added_column"] or rr["added_rows"],"separation_stall")
    inc=inc+(Q(),)*(len(P)-len(inc))
    need(simplex(inc) and check_worst(mix_profile(P,inc),inc_cert)==U and lo0<=L<=U<=min(hi0,parent_value),"final_bounds")
    return dict(fee=str(fee),r65_value=str(lo0),r63_value=str(hi0),r65_full_coupling_worst=str(parent_value),r65_worst_certificate=parent_cert,lower=str(L),upper=str(U),gap=str(U-L),exact=L==U,initial_rows=initial_rows,initial_columns=initial_cols,rows=[scenario_json(s) for s in rows],columns=cols,rounds=rounds,incumbent=ss(inc),incumbent_source=inc_source,incumbent_worst_certificate=inc_cert,execution_permission=False)

def audit_case(parent,row,one,fee,success,t):
    """Direct primal/dual and affine transport verification; no simplex call."""
    cols,P,pmu=parent_columns(parent,row,fee,success);n=len(cols)
    R=[scenario_read(x) for x in t["rows"]];need(R[:t["initial_rows"]]==seeds(parent) and len(R)==len(set(R)),"initial_rows")
    for s in R:verify_scenario(s)
    need(t["columns"][:n]==cols and t["initial_columns"]==n,"initial_columns")
    for c in t["columns"][n:]:P.append(profile(c["tree"],fee,success))
    need(check_worst(mix_profile(P[:n],pmu),t["r65_worst_certificate"])==Q(t["r65_full_coupling_worst"]),"r65_worst")
    L=Q(row["upper"]);U=Q(one["upper"]);U=min(U,Q(t["r65_full_coupling_worst"]))
    nr=t["initial_rows"];nc=n
    for rr in t["rounds"]:
        need(rr["rows"]==nr and rr["columns"]==nc,"round_shape")
        ds=[tuple(loss(p,s) for s in R[:nr]) for p in P[:nc]]
        w,mu,E=v(rr["dual"]),v(rr["primal"]),v(rr["expected"]);val=Q(rr["restricted_value"])
        parent.verify_game(ds,w,mu,val,E)
        l=Q(rr["pricing_value"]);p=profile(rr["pricing_tree"],fee,success)
        need(l==dot(w,tuple(loss(p,s) for s in R[:nr]))<=val,"price_witness")
        u=check_worst(mix_profile(P[:nc],mu),rr["responses"]);need(u==Q(rr["worst_value"])>=val,"worst_witness")
        L=max(L,l);U=min(U,u);need(L==Q(rr["lower"])<=U==Q(rr["upper"]),"running_bounds")
        if rr["added_column"]:
            need(l<val and t["columns"][nc]["tree"]==rr["pricing_tree"],"column")
            nc+=1
        add=[scenario_read(x["scenario"]) for x in rr["responses"] if Q(x["value"])>val]
        if rr["added_rows"]:
            need(len(add)==rr["added_rows"] and R[nr:nr+len(add)]==add,"rows");nr+=len(add)
    need(nr==len(R) and nc==len(P) and check_worst(mix_profile(P,v(t["incumbent"])),t["incumbent_worst_certificate"])==U and L==Q(t["lower"])<=U==Q(t["upper"]) and Q(t["gap"])==U-L and t["exact"]==(L==U),"final_certificate")
    return len(t["rounds"]),sum(len(x["responses"])*4 for x in t["rounds"])+24

def evaluate(r65,r63,r62,r60,r58,p57,g,parent,c,ref,independent_factory=None):
    need(r65["status"]=="R65_FINITE_DEPENDENCE_RESEARCH" and r65["exact_cases"]==108 and r65["memory_head"]==c.JOIN and r65["checkpoint_digest"]==c.CHECKPOINT,"r65")
    for x in (r65,r63,r62,r60):need(all(x[k]==v for k,v in ref.FLAGS.items()) and all(x[k]==v for k,v in ref.SCOPE.items()),"scope")
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    one={(x["budget"],x["prior_id"]):x for x in r63["groups"]};base={(x["budget"],x["prior_id"]):x for x in r62["groups"]}
    if independent_factory is None:raw,clear=c.make_oracle(ref,r60,p57,g,r58)
    else:
        ind,clear=independent_factory(r60,r58,p57,g)
        def raw(b,p,w,star,j):
            cert=ind(b,j,p,w,star);return v(cert["regrets"]),cert
    out=[];counts=[0,0]
    for x in r65["groups"]:
        b,j=k=x["budget"],x["prior_id"];prior=v(x["joint_prior"]);success=base[k]["rounds"][0]["pricing"]["conditional_success"]
        star=tuple(Q(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
        @lru_cache(None)
        def price(w):return raw(b,prior,w,star,j)
        rows=[]
        for rr,oo,fee in zip(x["fee_cases"],one[k]["optional"],FEES,strict=True):
            need(Q(rr["fee"])==Q(oo["fee_unit"])==fee,"fee")
            t=solve(parent,rr,oo,fee,price,success)
            n,d=audit_case(parent,rr,oo,fee,success,t);counts[0]+=n;counts[1]+=d;rows.append(t)
        need(all(Q(a["lower"])<=Q(b["upper"]) for a,b in zip(rows,rows[1:])),"fee_monotone")
        out.append(dict(budget=b,prior_id=j,joint_prior=ss(prior),historical_deterministic_obstruction=x["historical_deterministic_obstruction"],fee_cases=rows,execution_permission=False))
        price.cache_clear()
    clear()
    allrows=[x for g in out for x in g["fee_cases"]];need(len(out)==36 and len(allrows)==108,"coverage")
    return dict(status="R66_FULL_PROTOCOL_PAIR_COUPLING_RESEARCH",coupling_scope="ALL_MARGINAL_PRESERVING_ORDERED_PAIR_COUPLINGS_HORIZON_TWO_FIXED_EX_ANTE_BEFORE_ROOT_RANDOMIZATION",counterfactual_global_joint_required=False,continuous_transport_duals=True,dependence_scope_not_real=True,memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,prior_git_archives=60,raw_failure_artifacts=1,group_cases=36,fee_cases=108,exact_cases=sum(t["exact"] for t in allrows),bounded_cases=sum(not t["exact"] for t in allrows),pricing_rounds=counts[0],transport_dual_checks=counts[1],strict_robust_improvement_vs_one_step=sum(Q(t["upper"])<Q(t["r63_value"]) for t in allrows),strict_robustness_premium_vs_r65=sum(Q(t["lower"])>Q(t["r65_value"]) for t in allrows),r65_policy_worst_increased=sum(Q(t["r65_full_coupling_worst"])>Q(t["r65_value"]) for t in allrows),robust_improves_over_r65_policy=sum(Q(t["upper"])<Q(t["r65_full_coupling_worst"]) for t in allrows),groups=out,dispatch_decision="HOLD_NO_CALIBRATED_MARGINALS_OR_AUTHORITY",**ref.SCOPE,**ref.FLAGS)
