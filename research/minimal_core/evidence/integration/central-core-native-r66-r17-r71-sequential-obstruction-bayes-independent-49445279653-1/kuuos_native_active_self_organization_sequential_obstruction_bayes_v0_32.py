"""R71: sequential obstruction-directed Bayesian observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Finite synthetic experiment, reusing R70 mixture certificates and R64/R65
finite-horizon design. Two distinct edge observations at most.
FRESH_PRODUCT uses separate conditional draws. SHARED_QUANTILE uses one
common abstract uniform response variable and fixed cell ordering.
Neither experiment is a joint law of the original obstructed signals.
No real observation, repair, calibration, resource grant or dispatch.
"""
from fractions import Fraction as Q
from itertools import combinations,product
from collections import Counter
from functools import lru_cache
MODELS=("FRESH_PRODUCT","SHARED_QUANTILE")
PEN=(Q(),Q(1,2),Q(1));FEES=(Q(),Q(1,64),Q(1,16))
PAIRS=tuple(combinations(range(4),2))
ACTIONS=("STOP","EDGE_0","EDGE_1","EDGE_2","EDGE_3")
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
def need(ok,label):
    if not ok:raise ValueError("R71:"+label)
def vec(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def tabs(x):return tuple(vec(t) for t in x)
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def tv(A,B):return sum(abs(x-y) for a,b in zip(A,B,strict=True) for x,y in zip(a,b,strict=True))/2
def minimum(values,labels):
    z=min(values);return z,[lab for lab,x in zip(labels,values,strict=True) if x==z]
def intervals(t):
    out=[];a=Q()
    for x in t:out.append((a,a+x));a+=x
    need(a==1 and min(t)>=0,"response_marginal")
    return tuple(out)
@lru_cache(None)
def coupling(a,b,mode):
    if mode=="FRESH_PRODUCT":
        J=tuple(tuple(x*y for y in b) for x in a)
    elif mode=="SHARED_QUANTILE":
        I,K=intervals(a),intervals(b)
        J=tuple(tuple(max(Q(),min(hi,v)-max(lo,u)) for u,v in K) for lo,hi in I)
    else:raise ValueError("R71:unknown_mode")
    need(tuple(map(sum,J))==a and tuple(sum(row[k] for row in J) for k in range(len(b)))==b and all(x>=0 for row in J for x in row),"pair_marginals")
    return J
def parent_scope(R):
    need(R["status"]=="R70_OBSTRUCTION_DIRECTED_BAYES_RESEARCH" and R["hypothesis_scope"]=="ORIGINAL_LOCAL_TABLES_AND_CATALOGUE_NEAREST_COMPATIBLE_PROJECTIONS" and R["single_edge_observation_only"] is True and R["complete_optimal_face_enumerated"] is False and R["joint_law_for_obstructed_hypothesis"] is False and len(R["cases"])==24 and len(R["occurrences"])==2735,"parent")
    need(all(R[k] is v for k,v in FLAGS.items()) and R["actual_probability_model"]==R["actual_acquisition_cost"]=="NO_DATA" and R["repair_applied"] is False,"parent_authority")
def one_case(c,ref):
    r=c["objective"];d=Q(c["distance"]);y=vec(c["dual"])
    H=[tabs(c["original_scenario"]["tables"])]+[tabs(a["tables"]) for a in c["alternative_sources"]]
    W=[vec(c["original_repair_atom_weights"])]+[vec(a["atom_weights"]) for a in c["alternative_sources"]]
    ids=c["hypothesis_ids"];n=len(H);lens=tuple(map(len,H[0]))
    need(n==len(ids)==len(W) and d>0 and c["original_certificate"]["state"]=="CERTIFIED_OBSTRUCTION","hypotheses")
    ref.dual_check(r,y)
    need(ref.dual_value(r,H[0],y)==-2*d and tv(H[0],ref.project(r,W[0]))==d,"obstruction")
    for t,p in zip(H[1:],W[1:],strict=True):
        need(ref.project(r,p)==t and tv(H[0],t)==d and ref.dual_value(r,t,y)==0,"compatible_alternative")
    C=tuple(tuple(tv(a,b) for b in H) for a in H);need([ss(x) for x in C]==c["pairwise_tv"],"loss_geometry")
    losses=tuple(tuple(tuple(x+(lam*d if i==0 else 0) for x in row) for i,row in enumerate(C)) for lam in PEN)
    # Compute all conditional experiment kernels once per hypothesis and mode.
    kernels={};checks=0
    for mode in MODELS:
        K={}
        for e,f in PAIRS:
            K[e,f]=tuple(coupling(T[e],T[f],mode) for T in H)
            checks+=n*(lens[e]+lens[f])
        kernels[mode]=K
    priors=[]
    for pr in c["priors"]:
        w=vec(pr["prior"]);alpha=Q(pr["original_prior"])
        need(w==(alpha,)+((1-alpha)/(n-1),)*(n-1),"prior")
        initial=Q(ref.verify_mixture(r,H,W,y,d,w,pr["initial_mixture"])["distance"])
        first=tuple(tuple(tuple(w[i]*T[e][j] for i,T in enumerate(H)) for j in range(lens[e])) for e in range(4))
        # Ref retains all zero-probability outcomes and original evidence.
        for e in range(4):
            act=pr["actions"][e];need(act["edge"]==e and len(act["branches"])==lens[e],"first_domain")
            for j,m in enumerate(first[e]):
                z=sum(m);b=act["branches"][j]
                need(b["cell"]==j and Q(b["probability"])==z,"first_mass")
                if z:need(vec(b["posterior"])==tuple(x/z for x in m),"first_posterior")
                else:need(b["posterior"]==b["mixture"]=="NO_DATA","first_zero")
        root=[];one=[];stop_by_branch=[]
        for L in losses:
            z,bs=minimum(tuple(dot(w,row) for row in L),tuple(range(n)));root.append(z)
            st=tuple(tuple(minimum(tuple(dot(m,row) for row in L),tuple(range(n))) for m in first[e]) for e in range(4))
            stop_by_branch.append(st);one.append(tuple(sum(t[0] for t in row) for row in st))
        mode_reports=[]
        for mode in MODELS:
            K=kernels[mode];pair_reports=[]
            # Unnormalized child risks indexed by (penalty, first edge, cell, next edge).
            child={};fixed={}
            for k in range(3):
                for e in range(4):
                    for f in range(4):
                        if f!=e:
                            for j in range(lens[e]):child[k,e,j,f]=Q()
            for e,f in PAIRS:
                J=K[e,f];positive=[];zcount=0;totals=[Q()]*3;expected_dist=Q()
                marginal_e=[[Q()]*n for _ in range(lens[e])];marginal_f=[[Q()]*n for _ in range(lens[f])]
                distance_e=[Q()]*lens[e];distance_f=[Q()]*lens[f]
                for j,k in product(range(lens[e]),range(lens[f])):
                    m=tuple(w[i]*J[i][j][k] for i in range(n));z=sum(m)
                    for i,x in enumerate(m):marginal_e[j][i]+=x;marginal_f[k][i]+=x
                    if not z:zcount+=1;continue
                    u=tuple(x/z for x in m)
                    cert=ref.verify_mixture(r,H,W,y,d,u)
                    dz=Q(cert["distance"])*z
                    need(dz==d*m[0],"terminal_distance")
                    expected_dist+=dz;distance_e[j]+=dz;distance_f[k]+=dz
                    risks=[]
                    for ell,L in enumerate(losses):
                        val,labels=minimum(tuple(dot(m,row) for row in L),tuple(range(n)))
                        totals[ell]+=val;child[ell,e,j,f]+=val;child[ell,f,k,e]+=val
                        risks.append(dict(unnormalized_risk=str(val),minimizers=labels))
                    positive.append(dict(cells=[j,k],mass=ss(m),probability=str(z),posterior=ss(u),mixture=cert,decision_risks=risks))
                need(tuple(map(tuple,marginal_e))==first[e] and tuple(map(tuple,marginal_f))==first[f],"history_marginals")
                need(expected_dist==initial and all(x==d*m[0] for x,m in zip(distance_e,first[e],strict=True)) and all(x==d*m[0] for x,m in zip(distance_f,first[f],strict=True)),"conditional_distance_martingale")
                need(sum(Q(x["probability"]) for x in positive)==1 and len(positive)+zcount==lens[e]*lens[f],"history_coverage")
                for ell in range(3):fixed[ell,e,f]=totals[ell]
                pair_reports.append(dict(edges=[e,f],shape=[lens[e],lens[f]],positive_histories=positive,zero_histories=zcount,zero_history_representation="COMPLEMENT_OF_POSITIVE_CELLS_IS_NO_DATA",fixed_terminal_risks=ss(totals),expected_terminal_distance=str(expected_dist)))
            policies=[]
            for ell,fee in product(range(3),FEES):
                lam=PEN[ell];base=root[ell]
                one_values=(base,)+tuple(x+fee for x in one[ell]);best1,labels1=minimum(one_values,ACTIONS)
                old=next(p for p in pr["policies"] if Q(p["penalty"])==lam and Q(p["fee"])==fee)
                need(old["risks"]==ss(one_values) and Q(old["minimum"])==best1 and old["minimizers"]==labels1,"R70_horizon_one")
                fixed_values=one_values+tuple(fixed[ell,e,f]+2*fee for e,f in PAIRS)
                fixed_labels=ACTIONS+tuple("PAIR_"+str(e)+"_"+str(f) for e,f in PAIRS)
                fix,fixlabs=minimum(fixed_values,fixed_labels)
                values=[base];branches=[]
                for e in range(4):
                    branch=[];continuation=Q()
                    for j,m in enumerate(first[e]):
                        z=sum(m)
                        if not z:branch.append("NO_DATA");continue
                        rest=tuple(f for f in range(4) if f!=e)
                        offers=(stop_by_branch[ell][e][j][0],)+tuple(child[ell,e,j,f]+z*fee for f in rest)
                        labs=("STOP",)+tuple("EDGE_"+str(f) for f in rest)
                        opt,opts=minimum(offers,labs);continuation+=opt
                        branch.append(dict(cell=j,probability=str(z),conditional_risks=ss(x/z for x in offers),actions=list(labs),minimizers=opts,minimum=str(opt/z),stop_review_labels=stop_by_branch[ell][e][j][1],expected_terminal_distance=str(d*m[0]/z)))
                    values.append(fee+continuation);branches.append(dict(edge=e,branches=branch))
                best,labels=minimum(values,ACTIONS)
                need(best<=best1 and best<=fix and best>=0,"adaptive_dominance")
                status="STRICT_OBSERVE" if best<base else "STOP_ONLY" if labels==["STOP"] else "TIE_STOP_OBSERVE"
                policies.append(dict(penalty=str(lam),fee=str(fee),horizon_one_risks=ss(one_values),horizon_one_minimum=str(best1),horizon_one_minimizers=labels1,fixed_plan_labels=list(fixed_labels),fixed_plan_risks=ss(fixed_values),fixed_minimum=str(fix),fixed_minimizers=fixlabs,adaptive_root_risks=ss(values),adaptive_minimum=str(best),adaptive_minimizers=labels,strict_two_vs_one=best<best1,strict_adaptive_vs_fixed=best<fix,status=status,first_edge_continuations=branches,expected_terminal_distance=str(initial),execution_permission=False))
            mode_reports.append(dict(model=mode,pairs=pair_reports,policies=policies))
        priors.append(dict(original_prior=str(alpha),prior=ss(w),initial_distance=str(initial),models=mode_reports))
    return dict(scenario_id=c["scenario_id"],objective=r,hypothesis_ids=ids,distance=str(d),original_certificate=c["original_certificate"],pair_marginal_checks=checks,priors=priors)
def evaluate(R,ref):
    parent_scope(R)
    for c in R["cases"]:yield one_case(c,ref)
def summarize(rows,R):
    counts={mode:Counter() for mode in MODELS}
    fee_counts={mode:Counter() for mode in MODELS};two_fees={mode:Counter() for mode in MODELS}
    two_cases={mode:set() for mode in MODELS};adapt_cases={mode:set() for mode in MODELS}
    cross=Counter();marginals=0
    for case in rows:
        marginals+=case["pair_marginal_checks"];h=case["scenario_id"]
        for pr in case["priors"]:
            for m in pr["models"]:
                mode=m["model"];c=counts[mode]
                for pair in m["pairs"]:
                    c["positive_histories"]+=len(pair["positive_histories"]);c["zero_histories"]+=pair["zero_histories"]
                for p in m["policies"]:
                    c["policy_cases"]+=1;c[p["status"]]+=1
                    if p["status"]=="STRICT_OBSERVE":fee_counts[mode][p["fee"]]+=1
                    if p["strict_two_vs_one"]:c["strict_two_vs_one"]+=1;two_fees[mode][p["fee"]]+=1;two_cases[mode].add(h)
                    if p["strict_adaptive_vs_fixed"]:c["strict_adaptive_vs_fixed"]+=1;adapt_cases[mode].add(h)
            for a,b in zip(*(m["policies"] for m in pr["models"]),strict=True):
                need(a["fee"]==b["fee"] and a["penalty"]==b["penalty"] and a["horizon_one_risks"]==b["horizon_one_risks"],"cross_model_scope")
                cross["conditions"]+=1;cross["different_optimal_value"]+=int(a["adaptive_minimum"]!=b["adaptive_minimum"]);cross["different_root_minimizers"]+=int(a["adaptive_minimizers"]!=b["adaptive_minimizers"]);cross["different_strict_two_step_gain"]+=int(a["strict_two_vs_one"]!=b["strict_two_vs_one"])
    expected={
        "FRESH_PRODUCT":dict(positive_histories=7800,zero_histories=56136,policy_cases=648,STRICT_OBSERVE=332,STOP_ONLY=262,TIE_STOP_OBSERVE=54,strict_two_vs_one=306,strict_adaptive_vs_fixed=140),
        "SHARED_QUANTILE":dict(positive_histories=2988,zero_histories=60948,policy_cases=648,STRICT_OBSERVE=386,STOP_ONLY=240,TIE_STOP_OBSERVE=22,strict_two_vs_one=365,strict_adaptive_vs_fixed=265)}
    need(len(rows)==24 and marginals==27636 and all(dict(counts[m])==expected[m] for m in MODELS),"integer_preflight")
    need(dict(cross)==dict(conditions=648,different_optimal_value=344,different_root_minimizers=223,different_strict_two_step_gain=69),"cross_model_preflight")
    need(dict(fee_counts[MODELS[0]])=={"0":198,"1/64":122,"1/16":12} and dict(fee_counts[MODELS[1]])=={"0":207,"1/64":154,"1/16":25},"observe_fees")
    need(dict(two_fees[MODELS[0]])=={"0":189,"1/64":113,"1/16":4} and dict(two_fees[MODELS[1]])=={"0":195,"1/64":146,"1/16":24},"two_step_fees")
    need([len(two_cases[m]) for m in MODELS]==[21,24] and [len(adapt_cases[m]) for m in MODELS]==[21,21],"case_coverage")
    return dict(cases=24,occurrences=len(R["occurrences"]),obstructed_occurrences=sum(o["state"]=="CERTIFIED_OBSTRUCTION" for o in R["occurrences"]),hypotheses=sum(len(c["hypothesis_ids"]) for c in rows),pair_marginal_checks=marginals,positive_history_certificates=sum(counts[m]["positive_histories"] for m in MODELS),zero_history_cells=sum(counts[m]["zero_histories"] for m in MODELS),policy_cases=sum(counts[m]["policy_cases"] for m in MODELS),cross_model=dict(cross),models={m:dict(**counts[m],strict_by_fee=dict(fee_counts[m]),two_vs_one_by_fee=dict(two_fees[m]),strict_two_step_cases=len(two_cases[m]),strict_adaptive_cases=len(adapt_cases[m])) for m in MODELS})
