"""R73: sequential credal memory and nonrectangular self-organization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Finite research only. Keep model-hypothesis joint posterior vertices and
history provenance; compare commitment to a fixed model with a deliberately
rectangularized first-history adversary. No physical descent or real action.
"""
from fractions import Fraction as Q
from itertools import product
from collections import Counter
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
def need(ok,s):
    if not ok:raise ValueError("R73:"+s)
def ss(a):return list(map(str,a))
def vec(a):return tuple(map(Q,a))
def dot(a,b):return sum(x*y for x,y in zip(a,b,strict=True))
def posterior(a,b,q):
    z=q*sum(a)+(1-q)*sum(b)
    if not z:return "NO_DATA"
    return tuple(q*x/z for x in a)+tuple((1-q)*x/z for x in b)
def feasible_label(losses,k):
    # All alpha in [0,1] where label k minimizes conditional expected loss.
    lo,hi=Q(0),Q(1);a,b=losses[k]
    for c,d in losses:
        intercept=b-d;slope=a-b-c+d
        if not slope:
            if intercept>0:return None
        elif slope>0:hi=min(hi,-intercept/slope)
        else:lo=max(lo,-intercept/slope)
    return (lo,hi) if lo<=hi else None
def state(D,a,b,history):
    a=tuple(Q(x,D.M) for x in a);b=tuple(Q(x,D.M) for x in b)
    z=(sum(a),sum(b));n=D.n
    need(all(x>=0 for x in a+b) and max(z)>0,"history support")
    live=[i for i,t in enumerate(z) if t]
    hyp=[tuple(x/z[i] for x in (a,b)[i]) for i in live]
    vertices=[]
    for i,p in zip(live,hyp,strict=True):
        vertices.append(tuple(p if i==0 else (Q(0),)*n)+tuple(p if i==1 else (Q(0),)*n))
    # Exact fractional-linear update; for two live endpoints the posterior
    # mixing parameter alpha traverses [0,1] bijectively. Prove inverse at
    # explicit rational probes and retain the original likelihood pair.
    probes=[]
    for q in (Q(0),Q(1,4),Q(1,2),Q(3,4),Q(1)):
        p=posterior(a,b,q)
        if p=="NO_DATA":probes.append([str(q),p]);continue
        need(sum(p)==1,"posterior normalization")
        alpha=sum(p[:n])
        expected=tuple(alpha*x+(1-alpha)*y for x,y in zip(*vertices,strict=True)) if len(live)==2 else vertices[0]
        need(p==expected,"joint vertex reconstruction")
        if len(live)==2:
            inverse=alpha*z[1]/((1-alpha)*z[0]+alpha*z[1])
            need(inverse==q,"inverse prior coordinate")
        probes.append([str(q),str(alpha)])
    for alpha in (Q(0),Q(1,3),Q(1,2),Q(2,3),Q(1)):
        if len(live)==2:
            q=alpha*z[1]/((1-alpha)*z[0]+alpha*z[1])
            p=posterior(a,b,q)
            need(p!="NO_DATA" and sum(p[:n])==alpha,"posterior coordinate surjectivity")
    dist=[D.d*p[0] for p in hyp]
    losses=[tuple(dot(p,row) for p in hyp) for row in D.C]
    lines=[(r[0],r[-1]) for r in losses]
    regions=[feasible_label(lines,k) for k in range(n)]
    possible=[k for k,r in enumerate(regions) if r is not None]
    stable=[k for k,r in enumerate(regions) if r==(Q(0),Q(1))]
    need(bool(possible),"review cover")
    # The endpoint criterion for a uniformly optimal common label.
    check=[k for k in range(n) if all(losses[k][m]==min(v[m] for v in losses) for m in range(len(live)))]
    need(stable==check,"uniform minimizer")
    correlation=len(live)==2 and hyp[0]!=hyp[1]
    if correlation:
        mid=posterior(a,b,Q(1,2));alpha=sum(mid[:n]);marg=tuple(mid[k]+mid[n+k] for k in range(n))
        need(mid!=tuple(alpha*x for x in marg)+tuple((1-alpha)*x for x in marg),"product obstruction")
    return dict(history=list(history),likelihood=ss(z),model_support=live,joint_vertices=[ss(v) for v in vertices],
        prior_to_posterior_probes=probes,obstruction_distance_interval=ss((min(dist),max(dist))),
        model_hypothesis_product_obstructed=correlation,review_penalty="0",
        possible_review_labels=possible,uniform_review_labels=stable,
        review_regions=[None if r is None else ss(r) for r in regions],
        structural_candidates_only=True,execution_permission=False)
def memory(D):
    first=[];second=[]
    for e,arr in enumerate(D.first):
        for j,m in arr.items():
            r=state(D,m,m,(e,j))
            need(r["likelihood"][0]==r["likelihood"][1] and not r["model_hypothesis_product_obstructed"] and all(q==a for q,a in r["prior_to_posterior_probes"]),"first observation model invariance")
            first.append(r)
    for (e,f),d in D.pair.items():
        for (j,k),(a,b) in d.items():second.append(state(D,a,b,(e,j,f,k)))
    need(len(second)==D.union_count and sum(len(r["model_support"])==1 for r in second)==D.exclusive,"union support coverage")
    return dict(first=first,second=second,zero_first=sum(D.lens)-len(first),zero_both=D.zero_both,
        zero_history_semantics="COMPLEMENT_OF_POSITIVE_HISTORY_DOMAIN_IS_NO_DATA",
        hypothesis_ids=D.ids,source_original_obstruction_distance=str(D.d),source_history_immutable=True)

def branch_class(parent):
    class Local(parent.Game):
        # Reuse the already certified two-model primal-dual envelope solver
        # on one first-history subproblem; risks remain unnormalized.
        def __init__(self,g,e,j):
            self.g=g;self.e=e;self.j=j;self.den=g.den
        def oracle(self,q,sign,scope):
            need(scope=="ADAPTIVE","local scope")
            g,e,j=self.g,self.e,self.j;mass,options=g.first[e][j]
            v,a=g.label(options,q,sign);opts=[(v,[j,-1,a])]
            for f in range(4):
                if f==e:continue
                leaves=[(k,*g.label(o,q,sign)) for k,o in g.second[e,j,f].items()]
                v=parent.addfee(parent.total(z for _,z,_ in leaves),mass*g.fee)
                opts.append((v,[j,f,[[k,a] for k,_,a in leaves]]))
            v,p=parent.best(opts,q,sign)
            return v,p,[z[1] for u,z in opts if parent.dot(u,q)==parent.dot(v,q)]
        def eval_policy(self,p,scope):
            g,e,j=self.g,self.e,self.j
            k,f,a=p;need(k==j and type(f) is int and -1<=f<4 and f!=e,"branch action")
            mass,opts=g.first[e][j]
            if f==-1:
                need(type(a) is int and 0<=a<len(opts),"branch label");return opts[a]
            d=g.second[e,j,f]
            need([r[0] for r in a]==list(d),"branch union support")
            for k,i in a:need(type(i) is int and 0<=i<len(d[k]),"terminal label")
            return parent.addfee(parent.total(d[k][i] for k,i in a),mass*g.fee)
    return Local

def condition(D,g,cert,parent,Local):
    v=g.verify(cert,"ADAPTIVE")
    locals={};records=[];root=[Q(min(r[0] for r in g.stop),g.den)]
    for e in range(4):
        total=Q(g.fee*D.M,g.den);branches=[]
        for j,(mass,_) in g.first[e].items():
            loc=Local(g,e,j);c=loc.robust("ADAPTIVE");lv=loc.verify(c,"ADAPTIVE")
            locals[e,j]=(loc,c);total+=lv
            branches.append(dict(cell=j,first_probability=str(Q(mass,D.M)),local_minimax_contribution=str(lv),certificate=c))
        root.append(total);records.append(dict(edge=e,branches=branches))
    rect=min(root);labels=[k-1 for k,x in enumerate(root) if x==rect]
    chosen=labels[0]
    if chosen==-1:replayed=(root[0],)*2
    else:
        replayed=tuple(Q(g.fee*D.M,g.den)+sum(Q(locals[chosen,j][1]["risk"][m]) for j in g.first[chosen]) for m in range(2))
    need(v<=max(replayed)<=rect<=Q(min(r[0] for r in g.stop),g.den),"rectangular upper bound")
    # Recondition the private randomized parent policy on the actually chosen
    # first edge. First outcome has the same likelihood in the two models,
    # so mixture weights within a fixed chosen edge do not change.
    byedge={}
    for comp in cert["components"]:byedge.setdefault(comp["policy"]["edge"],[]).append(comp)
    realized=[];parent_rect=Q(0)
    for e,comps in sorted(byedge.items()):
        w=sum(Q(c["weight"]) for c in comps)
        if e==-1:
            parent_rect+=sum(Q(c["weight"])*Q(c["risk"][0]) for c in comps);continue
        subtotal=Q(g.fee*D.M,g.den)
        for j in g.first[e]:
            loc,localcert=locals[e,j]
            risks=[]
            for c in comps:
                p=next(p for p in c["policy"]["branches"] if p[0]==j)
                risks.append(tuple(Q(x,g.den) for x in loc.eval_policy(p,"ADAPTIVE")))
            rr=tuple(sum(Q(c["weight"])*r[m] for c,r in zip(comps,risks,strict=True))/w for m in range(2))
            worst=max(rr);lv=Q(localcert["value"])
            need(worst>=lv,"conditional lower bound")
            subtotal+=worst
            realized.append(dict(edge=e,cell=j,chosen_edge_probability=str(w),first_probability=str(Q(g.first[e][j][0],D.M)),
                conditioned_parent_risk=ss(rr),conditional_minimax_contribution=str(lv),
                strict_local_reoptimization=worst>lv,gap=str(worst-lv)))
        parent_rect+=w*subtotal
    need(parent_rect>=v and parent_rect>=rect,"parent rectangular exposure")
    return dict(fixed_model_commitment_value=str(v),rectangularized_value=str(rect),
        rectangularized_root_values=ss(root),rectangularized_root_minimizers=labels,
        chosen_reoptimized_root=chosen,chosen_reoptimized_fixed_model_risk=ss(replayed),
        parent_policy_rectangularized_risk=str(parent_rect),local_certificates=records,
        parent_conditioned_branches=realized,actual_fixed_model_adversary_preserved=True,
        local_reoptimization_is_different_problem=True,execution_permission=False)

def case(c,p,r,parent):
    need(c["scenario_id"]==p["scenario_id"]==r["scenario_id"],"case identity")
    Local=branch_class(parent);priors=[]
    for pr,pp in zip(c["priors"],p["priors"],strict=True):
        D=parent.Data(c,pr,pp);mem=memory(D);rows=[]
        for pen,fee in product(parent.PEN,parent.FEES):
            t=[x for x in r["conditions"] if Q(x["original_prior"])==Q(pr["original_prior"]) and Q(x["penalty"])==pen and Q(x["fee"])==fee]
            need(len(t)==1,"condition domain")
            g=parent.Game(D,pen,fee);a=condition(D,g,t[0]["adaptive"],parent,Local)
            need(Q(a["rectangularized_value"])<=Q(t[0]["one_value"]),"rectangular <= one observation")
            rows.append(dict(penalty=str(pen),fee=str(fee),**a))
        priors.append(dict(original_prior=pr["original_prior"],memory=mem,conditions=rows))
    return dict(scenario_id=c["scenario_id"],priors=priors,**FLAGS)

def summarize(rows):
    C=Counter();gap=Q(0);example=None
    for r in rows:
        for p in r["priors"]:
            mem=p["memory"];C["prior_cases"]+=1
            C["first_positive_histories"]+=len(mem["first"]);C["first_zero_histories"]+=mem["zero_first"]
            C["second_union_histories"]+=len(mem["second"]);C["second_zero_both_histories"]+=mem["zero_both"]
            for h in mem["second"]:
                C["one_model_zero_histories"]+=int(len(h["model_support"])==1)
                C["model_hypothesis_product_obstructions"]+=int(h["model_hypothesis_product_obstructed"])
                C["nondegenerate_obstruction_intervals"]+=int(h["obstruction_distance_interval"][0]!=h["obstruction_distance_interval"][1])
                C["no_uniform_review_label"]+=int(not h["uniform_review_labels"])
                C["multiple_possible_review_labels"]+=int(len(h["possible_review_labels"])>1)
            for t in p["conditions"]:
                C["conditions"]+=1
                v=Q(t["fixed_model_commitment_value"]);x=Q(t["rectangularized_value"]);rr=max(vec(t["chosen_reoptimized_fixed_model_risk"]))
                C["strict_rectangularization_gap"]+=int(x>v)
                C["strict_reoptimized_fixed_model_loss"]+=int(rr>v)
                C["parent_rectangular_exposure_strict"]+=int(Q(t["parent_policy_rectangularized_risk"])>v)
                C["conditional_local_certificates"]+=sum(len(z["branches"]) for z in t["local_certificates"])
                C["conditioned_parent_branches"]+=len(t["parent_conditioned_branches"])
                C["strict_local_reoptimization_branches"]+=sum(z["strict_local_reoptimization"] for z in t["parent_conditioned_branches"])
                C["conditions_with_strict_local_reoptimization"]+=int(any(z["strict_local_reoptimization"] for z in t["parent_conditioned_branches"]))
                if x-v>gap:
                    gap=x-v;example=dict(scenario_id=r["scenario_id"],original_prior=p["original_prior"],penalty=t["penalty"],fee=t["fee"],fixed_model_value=str(v),rectangularized_value=str(x),gap=str(gap))
    need(len(rows)==24 and C["prior_cases"]==72 and C["conditions"]==648 and C["second_union_histories"]==7800 and C["second_zero_both_histories"]==56136 and C["one_model_zero_histories"]==4812,"fixed coverage")
    return dict(cases=len(rows),**C,maximum_rectangularization_gap=str(gap),maximum_gap_case=example)
