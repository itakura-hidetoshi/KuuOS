"""R69: exact marginal-preserving minimum repair of R68 coupling scenarios.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Finite synthetic runtime research, not a new general mathematical theorem.
Nonweighted sum of four TV distances; never apply a repair automatically.
"""
from fractions import Fraction as F
from functools import lru_cache
from itertools import product
from collections import Counter
CAP=20000
N=(4,3,4,3);E=((0,2),(0,3),(1,2),(1,3))
def need(ok,label):
    if not ok:raise ValueError("R69:"+label)
def v(x):return tuple(map(F,x))
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
class Limit(Exception):pass
@lru_cache(None)
def model(r):
    need(r in range(3),"objective")
    M=tuple(tuple(F((6 if j==3 else 2 if j==r else 0) if i%2==0 else (6 if j==r else 1),8) for j in range(n)) for i,n in enumerate(N))
    S=tuple(tuple(j for j,q in enumerate(m) if q) for m in M)
    J=tuple(product(*S))
    U=tuple((i,j) for i,s in enumerate(S) for j in s[:-1])
    P=tuple((e,i,j,a,b) for e,(i,j) in enumerate(E) for a in S[i] for b in S[j])
    need(len(J)==36 and len(U)==6 and len(P)==25,"model")
    return M,S,J,U,P
def problem(s):
    r=s["objective"];T=tuple(v(t) for t in s["tables"]);M,S,J,U,P=model(r)
    need(len(T)==4,"pair_count")
    for (i,j),t in zip(E,T,strict=True):
        need(len(t)==N[i]*N[j] and min(t)>=0 and sum(t)==1,"local_simplex")
        need(tuple(sum(t[a*N[j]+b] for b in range(N[j])) for a in range(N[i]))==M[i],"row")
        need(tuple(sum(t[a*N[j]+b] for a in range(N[i])) for b in range(N[j]))==M[j],"col")
    # variables: 36 atom masses, followed by 25 pairs of nonnegative residuals.
    # maximize -sum(residuals), so the TV distance is -optimum/2.
    b=(F(1),)+tuple(M[i][a] for i,a in U)+tuple(T[e][a*N[j]+b] for e,i,j,a,b in P)
    A=[(F(1),)*36+(F(),)*50]
    A.extend(tuple(F(a[i]==x) for a in J)+(F(),)*50 for i,x in U)
    for k,(_,i,j,x,y) in enumerate(P):
        A.append(tuple(F(a[i]==x and a[j]==y) for a in J)+tuple(F(1 if z==2*k else -1 if z==2*k+1 else 0) for z in range(50)))
    c=(F(),)*36+(F(-1),)*50
    need(len(A)==len(b)==32 and len(c)==86,"lp_shape")
    return r,T,tuple(A),b,c
def projection(r,p):
    M,S,J,U,P=model(r);need(len(p)==36 and min(p)>=0 and sum(p)==1,"joint")
    for i,n in enumerate(N):
        need(tuple(sum(w for a,w in zip(J,p,strict=True) if a[i]==x) for x in range(n))==M[i],"joint_marginals")
    return tuple(tuple(sum(w for a,w in zip(J,p,strict=True) if a[i]==x and a[j]==y) for x in range(N[i]) for y in range(N[j])) for i,j in E)
def verify(s,cert):
    r,T,A,b,c=problem(s)
    if cert["state"]=="HOLD":
        need(cert["reason"]=="PIVOT_CAP" and cert["pivots"]==CAP,"hold")
        return None
    need(cert["state"]=="EXACT_REPAIR_CANDIDATE" and cert["execution_permission"] is False and 0<=cert["pivots"]<=CAP,"scope")
    x=v(cert["primal"]);y=v(cert["dual"])
    need(len(x)==86 and len(y)==32 and min(x)>=0,"certificate_shape")
    need(tuple(dot(row,x) for row in A)==b,"primal")
    need(all(dot(col,y)>=z for col,z in zip(zip(*A,strict=True),c,strict=True)),"dual")
    val=dot(c,x);need(val==dot(b,y)<=0,"strong_duality")
    Q=projection(r,x[:36])
    tv=tuple(sum(abs(a-b) for a,b in zip(t,q,strict=True))/2 for t,q in zip(T,Q,strict=True))
    need(tuple(v(t) for t in cert["repaired_tables"])==Q and v(cert["edge_tv"])==tv and sum(tv)==-val/2==F(cert["distance"]),"full_distance")
    return sum(tv)
def solve_lp(A,b,c):
    m=len(b);n=len(c);nt=n+m
    M=[list(row)+[F(i==j) for j in range(m)]+[b[i]] for i,row in enumerate(A)]
    B=list(range(n,nt));pivots=0
    def objective(cost):
        return [cost[j]-sum(cost[B[i]]*M[i][j] for i in range(m)) for j in range(nt)]+[sum(cost[B[i]]*M[i][-1] for i in range(m))]
    def pivot(i,j,z):
        nonlocal pivots
        if pivots==CAP:raise Limit()
        p=M[i][j];need(p!=0,"pivot")
        M[i]=[x/p for x in M[i]]
        for k in range(m):
            if k!=i and M[k][j]:
                q=M[k][j];M[k]=[x-q*y for x,y in zip(M[k],M[i],strict=True)]
        q=z[j];z[:nt]=[z[k]-q*M[i][k] for k in range(nt)];z[-1]+=q*M[i][-1]
        B[i]=j;pivots+=1
        need(all(row[-1]>=0 for row in M),"basis")
    def maximize(z,limit):
        while True:
            j=next((j for j in range(limit) if z[j]>0),None)
            if j is None:return
            rows=[(M[i][-1]/M[i][j],B[i],i) for i in range(m) if M[i][j]>0]
            need(bool(rows),"unbounded")
            pivot(min(rows)[2],j,z)
    z=objective((F(),)*n+(F(-1),)*m);maximize(z,nt)
    need(z[-1]==0,"repair_feasibility")
    for i in range(m):
        if B[i]>=n:
            need(M[i][-1]==0,"artificial_mass")
            j=next((j for j in range(n) if M[i][j] and j not in B),None)
            need(j is not None,"independent_constraints")
            pivot(i,j,z)
    z=objective(c+(F(),)*m);maximize(z,n)
    x=[F()]*n
    for j,row in zip(B,M,strict=True):need(j<n,"artificial_basis");x[j]=row[-1]
    y=tuple(-z[n+i] for i in range(m))
    need(dot(c,x)==z[-1]==dot(b,y),"objective")
    return tuple(x),y,pivots
def solve(s,old):
    r,T,A,b,c=problem(s)
    if old["state"]=="CERTIFIED_LIFT":
        # A certified parent lift gives a zero-cost feasible primal and zero dual.
        x=v(old["atom_weights"])+(F(),)*50;y=(F(),)*32;pivots=0;method="PARENT_LIFT_ZERO_DUAL"
    elif old["state"]=="CERTIFIED_OBSTRUCTION":
        try:x,y,pivots=solve_lp(A,b,c)
        except Limit:return dict(state="HOLD",reason="PIVOT_CAP",pivots=CAP,execution_permission=False)
        method="EXACT_TWO_PHASE_SIMPLEX"
    else:raise ValueError("R69:uncertified_parent")
    Q=projection(r,x[:36])
    tv=tuple(sum(abs(a-b) for a,b in zip(t,q,strict=True))/2 for t,q in zip(T,Q,strict=True))
    cert=dict(state="EXACT_REPAIR_CANDIDATE",method=method,primal=ss(x),dual=ss(y),repaired_tables=[ss(t) for t in Q],edge_tv=ss(tv),distance=str(sum(tv)),pivots=pivots,execution_permission=False)
    d=verify(s,cert);need((d==0)==(old["state"]=="CERTIFIED_LIFT"),"zero_iff_parent_lift")
    return cert
def evaluate(R):
    rows=[]
    for a in R["catalogue"]:
        old=a["certificate"];cert=solve(a["scenario"],old)
        rows.append(dict(scenario_id=a["scenario_id"],original_scenario=a["scenario"],original_certificate=old,repair=cert))
    return dict(status="R69_MINIMAL_COUPLING_REPAIR_RESEARCH",metric="SUM_FOUR_UNWEIGHTED_EDGE_TOTAL_VARIATION",fixed_unary_marginals=True,original_evidence_preserved=True,repair_applied=False,execution_permission=False,authority=False,adoption=False,production_activation=False,model_calibrated=False,native_whole_cycle_executed=False,prior_report_scope=R["scope"],catalogue=rows,occurrences=R["occurrences"])
def audit(report,R):
    import copy
    need(report["metric"]=="SUM_FOUR_UNWEIGHTED_EDGE_TOTAL_VARIATION" and report["fixed_unary_marginals"] is True and report["original_evidence_preserved"] is True and report["prior_report_scope"]==R["scope"] and all(report[k] is False for k in ("repair_applied","execution_permission","authority","adoption","production_activation","model_calibrated","native_whole_cycle_executed")),"scope")
    need(report["occurrences"]==R["occurrences"],"provenance")
    byid={};dist=Counter();hold=0;tamper=0;pc=dc=0;piv=[]
    def reject(s,c):
        try:verify(s,c)
        except ValueError:return
        raise ValueError("R69:tamper_accepted")
    for a,z in zip(R["catalogue"],report["catalogue"],strict=True):
        h=a["scenario_id"];s=a["scenario"];old=a["certificate"];c=z["repair"]
        need(z["scenario_id"]==h and h not in byid and z["original_scenario"]==s and z["original_certificate"]==old,"original")
        d=verify(s,c);byid[h]=d
        if d is None:hold+=1;continue
        need((d==0)==(old["state"]=="CERTIFIED_LIFT"),"zero_iff")
        pc+=32;dc+=86;piv.append(c["pivots"]);dist[str(d)]+=1
        b=copy.deepcopy(c);b["primal"][0]="-1";reject(s,b);tamper+=1
        b=copy.deepcopy(c);b["distance"]=str(d+1);reject(s,b);tamper+=1
        if d>0:
            b=copy.deepcopy(c);b["dual"]=["0"]*32;reject(s,b);tamper+=1
    need(len(byid)==93 and len(report["occurrences"])==2735,"coverage")
    origin={}
    for o in report["occurrences"]:
        d=byid[o["scenario_id"]];origin.setdefault(o["origin"],Counter())["HOLD" if d is None else str(d)]+=1
    if not hold:
        need(dist["0"]==69 and sum(dist.values())==93,"distinct_distance")
        need(origin["R66"]==Counter({"0":1334,"1/4":26,"1/2":7}),"R66_preliminary_regression")
        need(origin["R67"]==Counter({"0":1365}),"R67_regression")
        need(sum(origin["R67_CONSTRUCTED_OBSTRUCTION"].values())==3 and "0" not in origin["R67_CONSTRUCTED_OBSTRUCTION"],"synthetic_regression")
    return dict(distinct_distances=dict(dist),occurrence_distances={k:dict(v) for k,v in origin.items()},distinct=len(byid),occurrences=len(report["occurrences"]),unresolved=hold,primal_equalities=pc,dual_inequalities=dc,tamper_rejected=tamper,pivot_range=[min(piv),max(piv)] if piv else None)
