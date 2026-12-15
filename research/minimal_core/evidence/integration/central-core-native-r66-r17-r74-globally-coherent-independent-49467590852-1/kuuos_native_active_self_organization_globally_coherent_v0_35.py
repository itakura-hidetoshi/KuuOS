"""R74: globally coherent adaptive self-organization (finite research).
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Preserve the R72 optimal worst-model risk while varying R73 local patches.
Fixed first-action distribution; one certified replacement kernel per reached
branch. Exact piecewise-linear secondary objective, with an exact box LP
certificate. This is not authority, real repair, or general optimality.
"""
from fractions import Fraction as Q
from collections import Counter
from itertools import product

FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
def need(x,s):
    if not x:raise ValueError("R74:"+s)
def v(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def sumq(xs):return sum(xs,Q(0))
def mix(a,b,t):return tuple((1-t)*x+t*y for x,y in zip(a,b,strict=True))
def dotq(a,q):return q*a[0]+(1-q)*a[1]
def risk_after(base,patches,alphas):
    return tuple(base[m]+sumq(a*p["delta"][m] for a,p in zip(alphas,patches,strict=True)) for m in range(2))
def gain(p,a):
    return p["weight"]*(max(p["old"])-max(mix(p["old"],p["new"],a)))
def segments(p):
    a,b=p["old"];c,d=p["new"];cuts=[Q(0),Q(1)]
    den=(c-d)-(a-b)
    if den:
        t=(b-a)/den
        if 0<t<1:cuts.insert(1,t)
    out=[]
    for l,r in zip(cuts,cuts[1:]):
        s=(gain(p,r)-gain(p,l))/(r-l)
        need(s>=0,"local gain nonmonotone")
        out.append((l,r,s))
    need(all(x[2]>=y[2] for x,y in zip(out,out[1:])),"local gain concavity")
    return out
def build_patches(g,t,old,k):
    basecert=old["adaptive"];V=g.verify(basecert,"adaptive");q=Q(basecert["q"]);base=v(basecert["risk"])
    need(max(base)==V and Q(t["fixed_model_commitment_value"])==V,"parent bound")
    by={}
    for comp in basecert["components"]:by.setdefault(comp["policy"]["edge"],[]).append(comp)
    local={(r["edge"],b["cell"]):b["certificate"] for r in t["local_certificates"] for b in r["branches"]}
    records={(r["edge"],r["cell"]):r for r in t["parent_conditioned_branches"]}
    patches=[]
    for e,cs in sorted(by.items()):
        if e==-1:continue
        w=sumq(Q(c["weight"]) for c in cs)
        for j in sorted(j for u,j in g.E.first if u==e):
            p=records[e,j];cert=local[e,j]
            lv,new=k.certcheck(g,e,j,cert)
            risks=[k.branch_risk(g,e,j,next(b for b in c["policy"]["branches"] if b[0]==j)) for c in cs]
            oldr=tuple(sumq(Q(c["weight"])*r[m] for c,r in zip(cs,risks,strict=True))/w for m in range(2))
            need(oldr==v(p["conditioned_parent_risk"]) and w==Q(p["chosen_edge_probability"]) and lv==Q(p["conditional_minimax_contribution"]) and max(new)==lv,"local binding")
            need(max(oldr)>=max(new) and max(oldr)-max(new)==Q(p["gap"]) and (max(oldr)>max(new))==p["strict_local_reoptimization"],"local gap")
            delta=tuple(w*(b-a) for a,b in zip(oldr,new,strict=True))
            # This replacement is a valid common policy, so the parent's
            # dual lower bound prohibits a negative weighted risk increment.
            need(dotq(delta,q)>=0,"parent dual obstruction")
            x=dict(edge=e,cell=j,weight=w,old=oldr,new=new,delta=delta,cert=cert)
            patches.append(x)
    need(len(patches)==len(records),"branch domain")
    return basecert,V,q,base,patches

def optimize(base,V,q,patches):
    eligible=[dotq(p["delta"],q)==0 for p in patches]
    need(dotq(base,q)==V,"parent complementary slackness")
    interior=0<q<1
    # Interior: both model constraints tight; all eligible increments lie
    # on the dual face, hence one equality suffices.
    axis=0 if interior or q==0 else 1
    budget=Q(0) if interior else V-base[axis]
    if interior:need(base==(V,V),"interior tightness")
    else:need(base[1-axis]==V,"endpoint tightness")
    items=[]
    for i,p in enumerate(patches):
        if not eligible[i]:continue
        d=p["delta"][axis]
        for j,(l,r,s) in enumerate(segments(p)):
            items.append(dict(i=i,j=j,length=r-l,s=s,d=d))
    a=[Q(0)]*len(items)
    pos=[i for i,t in enumerate(items) if t["d"]>0]
    neg=[i for i,t in enumerate(items) if t["d"]<0]
    for i,t in enumerate(items):
        if not t["d"] and t["s"]>0:a[i]=t["length"]
    def capacity(ids):return sumq(abs(items[i]["d"])*items[i]["length"] for i in ids)
    def fill(ids,cap):
        ordered=sorted(ids,key=lambda i:(-items[i]["s"]/abs(items[i]["d"]),items[i]["i"],items[i]["j"]))
        multiplier=Q(0)
        for i in ordered:
            t=items[i];d=abs(t["d"]);x=min(t["length"],cap/d)
            a[i]=x;cap-=x*d
            if x<t["length"]:
                multiplier=t["s"]/d;break
        return multiplier
    if interior:
        P,N=capacity(pos),capacity(neg)
        if P==N:
            for i in pos+neg:a[i]=items[i]["length"]
            lam=Q(0)
        elif P<N:
            for i in pos:a[i]=items[i]["length"]
            lam=-fill(neg,P)
        else:
            for i in neg:a[i]=items[i]["length"]
            lam=fill(pos,N)
    else:
        need(budget>=0,"endpoint budget")
        for i in neg:a[i]=items[i]["length"]
        lam=fill(pos,budget+capacity(neg))
    alphas=[Q(0)]*len(patches)
    for t,x in zip(items,a,strict=True):
        alphas[t["i"]]+=x
    objective=sumq(t["s"]*x for t,x in zip(items,a,strict=True))
    if objective==0:
        a=[Q(0)]*len(items);alphas=[Q(0)]*len(patches)
    cert=dict(eligible=eligible,axis=axis,budget=str(budget),constraint="EQUALITY" if interior else "UPPER_BOUND",
              multiplier=str(lam),segments=[dict(patch=t["i"],segment=t["j"],length=str(t["length"]),gain_slope=str(t["s"]),risk_slope=str(t["d"]),used=str(x)) for t,x in zip(items,a,strict=True)],
              alphas=ss(alphas),value=str(objective))
    verify_opt(base,V,q,patches,cert)
    return cert

def verify_opt(base,V,q,patches,cert):
    interior=0<q<1;axis=0 if interior or q==0 else 1
    budget=Q(0) if interior else V-base[axis]
    need(cert["axis"]==axis and Q(cert["budget"])==budget and cert["constraint"]==("EQUALITY" if interior else "UPPER_BOUND"),"LP domain")
    eligible=[dotq(p["delta"],q)==0 for p in patches]
    need(cert["eligible"]==eligible and all(dotq(p["delta"],q)>=0 for p in patches),"dual face")
    expected=[(i,j,r-l,s,p["delta"][axis]) for i,p in enumerate(patches) if eligible[i] for j,(l,r,s) in enumerate(segments(p))]
    need(len(expected)==len(cert["segments"]),"segment domain")
    alphas=[Q(0)]*len(patches);used={};objective=Q(0);cost=Q(0)
    lam=Q(cert["multiplier"]);need(interior or lam>=0,"dual sign")
    upper=lam*budget
    for (i,j,L,s,d),t in zip(expected,cert["segments"],strict=True):
        need((t["patch"],t["segment"],Q(t["length"]),Q(t["gain_slope"]),Q(t["risk_slope"]))==(i,j,L,s,d),"segment provenance")
        x=Q(t["used"]);need(0<=x<=L,"box bound")
        if j and x:need(used[i,j-1][0]==used[i,j-1][1],"prefix")
        used[i,j]=(x,L);alphas[i]+=x;cost+=d*x;objective+=s*x;upper+=L*max(Q(0),s-lam*d)
    need((cost==budget if interior else cost<=budget),"LP constraint")
    need(tuple(alphas)==v(cert["alphas"]) and all(0<=x<=1 for x in alphas),"alpha domain")
    need(objective==upper==Q(cert["value"])==sumq(gain(p,a) for p,a in zip(patches,alphas,strict=True)),"exact primal dual secondary optimum")
    r=risk_after(base,patches,alphas)
    need(max(r)==V,"global risk unchanged")
    return r

def single_best(base,V,patches):
    ans=[]
    for p in patches:
        a=Q(1)
        for m,d in enumerate(p["delta"]):
            if d>0:a=min(a,(V-base[m])/d)
        need(0<=a<=1,"individual admissibility")
        ans.append((a,gain(p,a)))
    return ans

def direct_replay(g,basecert,patches,alphas,k):
    # Compact ex-ante randomization: draw original component, then one
    # independent Bernoulli and local mixture for each reached branch.
    # Evaluate both fixed models by summing branch risks, without expanding
    # exponentially many deterministic trees or revealing model identity.
    by={(p["edge"],p["cell"]):(p,a) for p,a in zip(patches,alphas,strict=True)}
    result=[Q(0),Q(0)];compact=[]
    for c in basecert["components"]:
        w=Q(c["weight"]);p=c["policy"];e=p["edge"];r=list(g.evaluate(p,"adaptive"))
        if e!=-1:
            for b in p["branches"]:
                j=b[0];x,a=by[e,j]
                oldr=k.branch_risk(g,e,j,b)
                cert=x["cert"];newr=[Q(0),Q(0)]
                for s in cert["components"]:
                    y=k.branch_risk(g,e,j,s["policy"]);ww=Q(s["weight"])
                    for m in range(2):newr[m]+=ww*y[m]
                need(tuple(newr)==x["new"],"local mixture replay")
                for m in range(2):r[m]+=a*(newr[m]-oldr[m])
        for m in range(2):result[m]+=w*r[m]
        compact.append(dict(original_component_weight=str(w),root=e,risk=ss(r)))
    return tuple(result),compact

def condition(g,t,old,k):
    cert,V,q,base,patches=build_patches(g,t,old,k)
    lp=optimize(base,V,q,patches);a=v(lp["alphas"]);risk=verify_opt(base,V,q,patches,lp)
    replay,compact=direct_replay(g,cert,patches,a,k);need(replay==risk,"complete model replay")
    singles=single_best(base,V,patches);single=max((y for _,y in singles),default=Q(0));obj=Q(lp["value"])
    need(obj>=single,"joint dominates one patch")
    # Preserve rejected local candidates with explicit risk excesses.
    rows=[]
    for i,(p,x,(b,y)) in enumerate(zip(patches,a,singles,strict=True)):
        full=tuple(base[m]+p["delta"][m] for m in range(2))
        rows.append(dict(edge=p["edge"],cell=p["cell"],root_weight=str(p["weight"]),old_risk=ss(p["old"]),local_minimax_risk=ss(p["new"]),
            delta=ss(p["delta"]),dual_increment=str(dotq(p["delta"],q)),strict_local_gain=gain(p,Q(1))>0,
            full_patch_risk=ss(full),full_patch_admissible=max(full)<=V,full_patch_excess=ss(max(Q(0),r-V) for r in full),
            max_single_alpha=str(b),single_gain=str(y),selected_alpha=str(x),selected_gain=str(gain(p,x)),
            selected_conditionally_not_authorized=True))
    bad=dict(lp,value=str(obj+1))
    try:verify_opt(base,V,q,patches,bad)
    except ValueError:pass
    else:raise ValueError("tampered secondary bound accepted")
    return dict(parent_value=str(V),parent_dual_prior=str(q),parent_risk=ss(base),candidate_risk=ss(risk),candidate_replay_components=compact,
        secondary_gain=str(obj),best_single_gain=str(single),strict_joint_gain=obj>single,patches=rows,certificate=lp,
        no_change_selected=not any(a),tamper_rejected=True,structure_update_applied=False,execution_permission=False)

def case(c,p,r,s,k,verifier):
    need(c["scenario_id"]==p["scenario_id"]==r["scenario_id"]==s["scenario_id"],"case scope")
    priors=[]
    for pr,pp,sp in zip(c["priors"],p["priors"],s["priors"],strict=True):
        need(pr["original_prior"]==sp["original_prior"],"prior scope")
        E=verifier.Experiment(c,pr,pp);rows=[]
        for pen,fee in product((Q(0),Q(1,2),Q(1)),(Q(0),Q(1,64),Q(1,16))):
            t=[x for x in sp["conditions"] if Q(x["penalty"])==pen and Q(x["fee"])==fee]
            old=[x for x in r["conditions"] if Q(x["original_prior"])==Q(pr["original_prior"]) and Q(x["penalty"])==pen and Q(x["fee"])==fee]
            need(len(t)==len(old)==1,"condition scope")
            g=verifier.Audit(E,pen,fee);rows.append(dict(penalty=str(pen),fee=str(fee),**condition(g,t[0],old[0],k)))
        priors.append(dict(original_prior=pr["original_prior"],conditions=rows))
        verifier.Audit.scalar.cache_clear()
    return dict(scenario_id=c["scenario_id"],priors=priors,**FLAGS)

def summarize(rows):
    C=Counter();maxgain=Q(0);maxcase=None
    for row in rows:
        for p in row["priors"]:
            for t in p["conditions"]:
                C["conditions"]+=1;C["secondary_certificates"]+=1;C["tamper_rejected"]+=int(t["tamper_rejected"])
                C["global_risk_preserved"]+=int(max(v(t["candidate_risk"]))==Q(t["parent_value"]))
                C["strict_joint_gain_conditions"]+=int(t["strict_joint_gain"])
                C["positive_secondary_gain_conditions"]+=int(Q(t["secondary_gain"])>0)
                C["no_change_conditions"]+=int(t["no_change_selected"])
                C["patch_candidates"]+=len(t["patches"])
                for x in t["patches"]:
                    strict=x["strict_local_gain"];admit=x["full_patch_admissible"];a=Q(x["selected_alpha"])
                    C["strict_local_patches"]+=int(strict);C["strict_full_patch_blocked"]+=int(strict and not admit)
                    C["strict_full_patch_allowed"]+=int(strict and admit);C["positive_dual_obstructions"]+=int(Q(x["dual_increment"])>0)
                    C["selected_patches"]+=int(a>0);C["selected_strict_local_patches"]+=int(a>0 and strict)
                    C["selected_individually_full_blocked"]+=int(a>0 and not admit)
                    C["selected_only_by_coordination"]+=int(a>Q(x["max_single_alpha"]))
                C["lp_segments"]+=len(t["certificate"]["segments"])
                g=Q(t["secondary_gain"])
                if g>maxgain:
                    maxgain=g;maxcase=dict(scenario_id=row["scenario_id"],original_prior=p["original_prior"],penalty=t["penalty"],fee=t["fee"],secondary_gain=str(g),best_single_gain=t["best_single_gain"],parent_value=t["parent_value"])
    need(len(rows)==24 and C["conditions"]==C["secondary_certificates"]==C["tamper_rejected"]==C["global_risk_preserved"]==648 and C["patch_candidates"]==1580 and C["strict_local_patches"]==238,"coverage")
    return dict(cases=len(rows),**C,maximum_secondary_gain=str(maxgain),maximum_gain_case=maxcase)
