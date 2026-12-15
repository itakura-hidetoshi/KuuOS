"""R70: obstruction-directed finite Bayesian observation and review preference.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Directly authored synthetic experiment; not a calibrated model or a new
general theorem. R56/R57/R60 motivate separate obligations, observations
and decision value; R69 supplies exact distances and dual witnesses.
Only ONE edge observation is allowed. An obstructed hypothesis is a
collection of local tables, never a global joint distribution.
"""
from fractions import Fraction as F
from functools import lru_cache
from itertools import product
from collections import Counter
import hashlib,json
N=(4,3,4,3);E=((0,2),(0,3),(1,2),(1,3))
PRIORS=(F(1,4),F(1,2),F(3,4));PENALTIES=(F(),F(1,2),F(1));FEES=(F(),F(1,64),F(1,16))
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
def need(x,m):
    if not x:raise ValueError("R70:"+m)
def v(x):return tuple(map(F,x))
def ss(x):return list(map(str,x))
def tables(x):return tuple(v(t) for t in x)
def enc(T):return [ss(t) for t in T]
def ident(r,T):return hashlib.sha256(json.dumps(dict(objective=r,tables=enc(T)),sort_keys=True,separators=(",",":"),ensure_ascii=True,allow_nan=False).encode()).hexdigest()
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
def tv(A,B):return sum(abs(x-y) for a,b in zip(A,B,strict=True) for x,y in zip(a,b,strict=True))/2
@lru_cache(None)
def model(r):
    need(r in (0,1,2),"objective")
    M=tuple(tuple(F((6 if j==3 else 2 if j==r else 0) if i%2==0 else (6 if j==r else 1),8) for j in range(n)) for i,n in enumerate(N))
    S=tuple(tuple(j for j,q in enumerate(m) if q) for m in M)
    J=tuple(product(*S))
    U=tuple((i,j) for i,s in enumerate(S) for j in s[:-1])
    P=tuple((e,a,b) for e,(i,j) in enumerate(E) for a in S[i] for b in S[j])
    need((len(J),len(U),len(P))==(36,6,25),"model")
    return M,J,U,P
@lru_cache(None)
def masks(r):
    M,J,U,P=model(r)
    unary=tuple(tuple(k for k,a in enumerate(J) if a[i]==x) for i,n in enumerate(N) for x in range(n))
    pair=tuple(tuple(tuple(k for k,a in enumerate(J) if a[i]==x and a[j]==y) for x in range(N[i]) for y in range(N[j])) for i,j in E)
    return unary,pair
def project(r,p):
    M,J,U,P=model(r);unary,pair=masks(r)
    need(len(p)==36 and min(p)>=0 and sum(p)==1,"joint")
    need(tuple(sum(p[k] for k in I) for I in unary)==tuple(q for m in M for q in m),"fixed_unary")
    return tuple(tuple(sum(p[k] for k in I) for I in row) for row in pair)
def mix(w,X):return tuple(sum(a*b for a,b in zip(w,t,strict=True)) for t in zip(*X,strict=True))
def mix_tables(w,H):return tuple(mix(w,[T[e] for T in H]) for e in range(4))
def dual_value(r,T,y):
    M,J,U,P=model(r)
    return y[0]+sum(y[k+1]*M[i][a] for k,(i,a) in enumerate(U))+sum(y[k+7]*T[e][a*N[E[e][1]]+b] for k,(e,a,b) in enumerate(P))
def dual_check(r,y):
    M,J,U,P=model(r);need(len(y)==32 and all(-1<=z<=1 for z in y[7:]),"dual_residual")
    for a in J:
        z=y[0]+sum(y[k+1] for k,(i,b) in enumerate(U) if a[i]==b)
        z+=sum(y[k+7] for k,(e,b,c) in enumerate(P) if (a[E[e][0]],a[E[e][1]])==(b,c))
        need(z>=0,"dual_atom")
def verify_mixture(r,H,W,y,d,w,cert=None):
    need(len(w)==len(H)==len(W) and min(w)>=0 and sum(w)==1,"posterior")
    T=mix_tables(w,H);p=mix(w,W);L=project(r,p);distance=tv(T,L);lower=-dual_value(r,T,y)/2
    need(distance==lower==w[0]*d,"mixture_primal_dual")
    result=dict(distance=str(distance),dual_lower=str(lower),atom_weights=ss(p))
    if cert is not None:need(cert==result,"mixture_certificate")
    return result
def risks(w,L):
    vals=tuple(dot(w,l) for l in L);best=min(vals)
    return best,[i for i,x in enumerate(vals) if x==best]
def brier(w):return 1-dot(w,w)
def pool(R):
    by={}
    for a in R["catalogue"]:
        r=a["original_scenario"]["objective"];c=a["repair"];T=tables(c["repaired_tables"]);p=v(c["primal"][:36]);k=ident(r,T)
        need(c["state"]=="EXACT_REPAIR_CANDIDATE" and c["execution_permission"] is False and project(r,p)==T,"pool_witness")
        z=by.setdefault(k,dict(objective=r,tables=T,p=p,sources=[]))
        need(z["objective"]==r and z["tables"]==T,"pool_hash")
        z["sources"].append(a["scenario_id"])
    return by
def one_case(a,by):
    r=a["original_scenario"]["objective"];T=tables(a["original_scenario"]["tables"]);c=a["repair"];d=F(c["distance"]);y=v(c["dual"])
    need(d>0 and a["original_certificate"]["state"]=="CERTIFIED_OBSTRUCTION","obstruction")
    dual_check(r,y);need(dual_value(r,T,y)==-2*d,"original_dual")
    # This is an observed finite catalogue, NOT enumeration of the optimal face.
    ids=sorted(k for k,z in by.items() if z["objective"]==r and tv(T,z["tables"])==d)
    need(bool(ids) and ident(r,tables(c["repaired_tables"])) in ids,"own_repair")
    H=[T]+[by[k]["tables"] for k in ids]
    W=[v(c["primal"][:36])]+[by[k]["p"] for k in ids]
    need(project(r,W[0])==tables(c["repaired_tables"]) and tv(T,project(r,W[0]))==d,"own_lift")
    for q in H[1:]:need(dual_value(r,q,y)==0,"common_supporting_face")
    costs=tuple(tuple(tv(q,t) for t in H) for q in H)
    scenarios=[]
    for alpha in PRIORS:
        w=(alpha,)+((1-alpha)/len(ids),)*len(ids)
        initial=verify_mixture(r,H,W,y,d,w)
        actions=[]
        for e in range(4):
            branches=[];post=[];prob=[]
            for j in range(len(T[e])):
                mass=tuple(wi*q[e][j] for wi,q in zip(w,H,strict=True));p=sum(mass);prob.append(p)
                if not p:
                    branches.append(dict(cell=j,probability="0",posterior="NO_DATA",mixture="NO_DATA"));post.append(None);continue
                u=tuple(x/p for x in mass);post.append(u)
                branches.append(dict(cell=j,probability=str(p),posterior=ss(u),mixture=verify_mixture(r,H,W,y,d,u)))
            need(sum(prob)==1 and all(sum(p*u[i] for p,u in zip(prob,post,strict=True) if p)==w[i] for i in range(len(w))),"bayes_martingale")
            expected=sum(p*F(b["mixture"]["distance"]) for p,b in zip(prob,branches,strict=True) if p)
            need(expected==F(initial["distance"])==alpha*d,"no_expected_distance_reduction")
            information=brier(w)-sum(p*brier(u) for p,u in zip(prob,post,strict=True) if p)
            need(information>=0,"epistemic_value")
            values=[]
            for lam in PENALTIES:
                L=tuple(tuple(x+(lam*d if i==0 else 0) for x in row) for i,row in enumerate(costs))
                before,decision=risks(w,L);after=F();decisions=[]
                for p,u in zip(prob,post,strict=True):
                    if not p:decisions.append("NO_DATA");continue
                    value,best=risks(u,L);after+=p*value;decisions.append(dict(risk=str(value),minimizers=best))
                need(before>=after>=0,"bayes_value")
                values.append(dict(penalty=str(lam),prior_risk=str(before),prior_minimizers=decision,expected_posterior_risk=str(after),information_value=str(before-after),branch_decisions=decisions))
            actions.append(dict(edge=e,branches=branches,expected_posterior_distance=str(expected),obstruction_distance_reduction="0",brier_information=str(information),decision_values=values))
        policies=[]
        for k,lam in enumerate(PENALTIES):
            base=F(actions[0]["decision_values"][k]["prior_risk"])
            need(all(F(a["decision_values"][k]["prior_risk"])==base for a in actions),"common_base")
            for fee in FEES:
                vals=(base,)+tuple(F(a["decision_values"][k]["expected_posterior_risk"])+fee for a in actions)
                best=min(vals);minimizers=["STOP" if i==0 else "EDGE_"+str(i-1) for i,x in enumerate(vals) if x==best]
                status="STRICT_OBSERVE_PREFERENCE" if best<base else "STOP_ONLY" if minimizers==["STOP"] else "TIE_STOP_OBSERVE"
                policies.append(dict(penalty=str(lam),fee=str(fee),risks=ss(vals),minimum=str(best),net_value=str(base-best),minimizers=minimizers,status=status,execution_permission=False))
        scenarios.append(dict(original_prior=str(alpha),prior=ss(w),initial_mixture=initial,actions=actions,policies=policies))
    return dict(scenario_id=a["scenario_id"],objective=r,distance=str(d),original_certificate=a["original_certificate"],original_scenario=a["original_scenario"],hypothesis_ids=[a["scenario_id"]]+ids,alternative_sources=[dict(id=k,source_scenario_ids=by[k]["sources"],tables=enc(by[k]["tables"]),atom_weights=ss(by[k]["p"])) for k in ids],original_repair_atom_weights=ss(W[0]),dual=ss(y),pairwise_tv=[ss(row) for row in costs],priors=scenarios)
def evaluate(R):
    need(R["status"]=="R69_MINIMAL_COUPLING_REPAIR_RESEARCH" and R["metric"]=="SUM_FOUR_UNWEIGHTED_EDGE_TOTAL_VARIATION" and R["fixed_unary_marginals"] is True and R["original_evidence_preserved"] is True and all(R[k] is False for k in ("repair_applied","execution_permission","authority","adoption","production_activation","model_calibrated","native_whole_cycle_executed")),"parent_scope")
    by=pool(R);cases=[one_case(a,by) for a in R["catalogue"] if F(a["repair"]["distance"])>0]
    return dict(status="R70_OBSTRUCTION_DIRECTED_BAYES_RESEARCH",hypothesis_scope="ORIGINAL_LOCAL_TABLES_AND_CATALOGUE_NEAREST_COMPATIBLE_PROJECTIONS",complete_optimal_face_enumerated=False,single_edge_observation_only=True,joint_law_for_obstructed_hypothesis=False,original_evidence_preserved=True,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_dispatch_allowed=False,repair_applied=False,terminal_decisions="HYPOTHETICAL_REVIEW_LABELS_ONLY",compatible_pool_count=len(by),cases=cases,occurrences=R["occurrences"],**FLAGS)
def summarize(R):
    out=Counter();alts=Counter();fees=Counter();strict_cases=set();info_cases=set()
    for c in R["cases"]:
        n=len(c["alternative_sources"]);alts[str(n)]+=1;out["repair_alternatives"]+=n
        for s in c["priors"]:
            out["prior_mixture_certificates"]+=1
            for a in s["actions"]:
                out["observation_actions"]+=1
                need(a["obstruction_distance_reduction"]=="0","zero_obstruction_gain")
                out["zero_obstruction_gain"]+=1
                for b in a["branches"]:
                    out["posterior_outcome_rows"]+=1
                    out["positive_outcomes" if F(b["probability"]) else "zero_outcomes"]+=1
                for v in a["decision_values"]:
                    out["action_values"]+=1
                    if F(v["information_value"])>0:out["strict_information_values"]+=1;info_cases.add(c["scenario_id"])
            for p in s["policies"]:
                out["policy_cases"]+=1;out[p["status"]]+=1
                if p["status"]=="STRICT_OBSERVE_PREFERENCE":fees[p["fee"]]+=1;strict_cases.add(c["scenario_id"])
    expected=dict(repair_alternatives=70,prior_mixture_certificates=72,observation_actions=288,zero_obstruction_gain=288,posterior_outcome_rows=3528,positive_outcomes=1260,zero_outcomes=2268,action_values=864,strict_information_values=522,policy_cases=648,STRICT_OBSERVE_PREFERENCE=329,STOP_ONLY=262,TIE_STOP_OBSERVE=57)
    need(dict(out)==expected and dict(fees)=={"0":198,"1/64":119,"1/16":12} and len(strict_cases)==len(info_cases)==24 and R["compatible_pool_count"]==91 and len(R["cases"])==24 and len(R["occurrences"])==2735,"independent_integer_preflight_regression")
    need(alts==Counter({"1":3,"2":10,"3":6,"4":2,"6":1,"7":1,"8":1}),"alternative_counts")
    return dict(cases=24,compatible_pool_count=91,occurrences=2735,obstructed_occurrences=sum(o["state"]=="CERTIFIED_OBSTRUCTION" for o in R["occurrences"]),alternative_histogram=dict(alts),strict_cases=len(strict_cases),information_cases=len(info_cases),strict_by_fee=dict(fees),**out)
def audit(report,R):
    # Sandbox replay check, not a claim of independent implementation.
    need(report==evaluate(R),"full_report_reconstruction")
    stats=summarize(report)
    need(stats["obstructed_occurrences"]==36,"occurrences")
    c=report["cases"][0];r=c["objective"];T=tables(c["original_scenario"]["tables"]);H=[T]+[tables(a["tables"]) for a in c["alternative_sources"]];W=[v(c["original_repair_atom_weights"])]+[v(a["atom_weights"]) for a in c["alternative_sources"]];y=v(c["dual"]);d=F(c["distance"]);s=c["priors"][0];w=v(s["prior"])
    bad=dict(s["initial_mixture"],distance="0")
    try:verify_mixture(r,H,W,y,d,w,bad)
    except ValueError:pass
    else:need(False,"tamper_accept")
    return dict(**stats,mixture_tamper_rejected=1)
