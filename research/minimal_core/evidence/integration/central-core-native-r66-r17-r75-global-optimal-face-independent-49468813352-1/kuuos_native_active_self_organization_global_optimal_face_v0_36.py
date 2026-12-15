"""R75: global optimal-face self-organization, finite research.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
All model-blind randomized adaptive trees in the fixed R72 two-model,
at-most-two-distinct-observation experiment. Primary minimax value fixed.
Secondary loss is the R73 first-history rectangularized exposure of the
conditional policy (not a claim of physical descent or authority).
Exact rational projection to (model risk difference, secondary excess).
"""
from fractions import Fraction as F
from itertools import combinations,product
from collections import Counter

FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
def ck(x,s):
    if not x:raise ValueError("R75:"+s)
def total(x):return sum(x,F(0))
def v(x):return tuple(map(F,x))
def ss(x):return list(map(str,x))
def dot(r,q):return q*r[0]+(1-q)*r[1]
def diff(r):return r[0]-r[1]
def phi(d,q):return max((1-q)*d,-q*d)
def mix(a,b,w):return tuple((1-w)*x+w*y for x,y in zip(a,b,strict=True))
def risk(c,d,q):return (c+(1-q)*d,c-q*d)
def label_pair(a,b,q):
    costs=[q*x+(1-q)*y for x,y in zip(a,b,strict=True)]
    val=min(costs);ties=[i for i,x in enumerate(costs) if x==val]
    lo=min(ties,key=lambda i:(a[i]-b[i],i))
    hi=max(ties,key=lambda i:(a[i]-b[i],-i))
    return val,lo,hi
def branch_face(g,k,e,j,q):
    stop=g.stop[e,j];c,lo,hi=label_pair(stop,stop,q)
    opts=[(c,[j,-1,lo],[j,-1,hi])]
    for f in range(4):
        if f==e:continue
        L=[];H=[];cost=g.fee*sum(g.E.first[e,j])
        for l in sorted(g.E.union.get((e,j,f),[])):
            h=(e,j,f,l);a,b=g.leaf[0][h],g.leaf[1][h]
            s,i,t=label_pair(a,b,q);cost+=s;L.append([l,i]);H.append([l,t])
        opts.append((cost,[j,f,L],[j,f,H]))
    c=min(o[0] for o in opts);ties=[o for o in opts if o[0]==c]
    lopts=[(k.branch_risk(g,e,j,x[1]),x[1]) for x in ties]
    hopts=[(k.branch_risk(g,e,j,x[2]),x[2]) for x in ties]
    L,lp=min(lopts,key=lambda z:diff(z[0]));U,up=max(hopts,key=lambda z:diff(z[0]))
    ck(all(dot(x[0],q)==c for x in lopts+hopts) and diff(L)<=diff(U),"branch optimal face")
    # Independent scalar subproblem checks all stopping and observation options.
    ck(k.lower(g,e,j,q)==c,"branch scalar lower bound")
    l,u=diff(L),diff(U)
    return dict(cell=j,c=c,l=l,u=u,z=min(max(F(0),l),u),
        lo=lp,hi=up,lo_risk=L,hi_risk=U,actions=[x[1][1] for x in ties])
def branch_report(b):
    return dict(cell=b["cell"],bayes_cost=str(b["c"]),difference_interval=ss((b["l"],b["u"])),
        zero_projection=str(b["z"]),lower_policy=b["lo"],upper_policy=b["hi"],
        lower_risk=ss(b["lo_risk"]),upper_risk=ss(b["hi_risk"]),optimal_actions=b["actions"])
def branch_at(b,d):
    ck(b["l"]<=d<=b["u"],"branch coordinate")
    w=(d-b["l"])/(b["u"]-b["l"]) if b["u"]!=b["l"] else F(0)
    r=mix(b["lo_risk"],b["hi_risk"],w)
    ck(diff(r)==d,"branch witness")
    return r,w
def project(g,k,q,V):
    stop=min(g.root);roots=[];vertices=[]
    if stop==V:
        a=g.root.index(stop)
        roots.append(dict(edge=-1,stop_label=a,branches=[],scalar=stop))
        vertices.append(dict(edge=-1,kind="STOP",D=F(0),B=F(0),coordinates=[]))
    avals=g.scalar(q)[0]
    for e in range(4):
        faces=[branch_face(g,k,e,j,q) for u,j in sorted(g.E.first) if u==e]
        c=g.fee+total(b["c"] for b in faces)
        ck(c==avals["EDGE_"+str(e)] and c>=V,"root scalar")
        if c!=V:continue
        roots.append(dict(edge=e,branches=faces,scalar=c))
        for kind,key in (("LOWER","l"),("ZERO_PROJECTION","z"),("UPPER","u")):
            ds=[b[key] for b in faces]
            D=total(ds);B=total(phi(d,q) for d in ds)
            vertices.append(dict(edge=e,kind=kind,D=D,B=B,coordinates=ds))
        r=vertices[-3:];l,z,u=[x["D"] for x in r];b0=r[1]["B"]
        ck(l<=z<=u and r[0]["B"]==b0+phi(l-z,q) and r[2]["B"]==b0+phi(u-z,q),"projected root epigraph")
    ck(bool(vertices),"empty optimal face")
    return roots,vertices
def feasible(d,q):return d==0 if 0<q<1 else d<=0 if q==0 else d>=0
def solve(vertices,q):
    # Minimization on a finite planar convex hull cut by one halfspace
    # (or equality); an optimum is a vertex or a segment intersection.
    opts=[]
    for j,x in enumerate(vertices):
        if feasible(x["D"],q):opts.append((x["B"],((j,F(1)),)))
    for (i,a),(j,b) in combinations(enumerate(vertices),2):
        if a["D"]*b["D"]<0:
            w=b["D"]/(b["D"]-a["D"])
            ck(0<w<1,"intersection weight")
            opts.append((w*a["B"]+(1-w)*b["B"],((i,w),(j,1-w))))
    ck(bool(opts),"no feasible optimal face")
    value,choice=min(opts,key=lambda x:(x[0],len(x[1]),x[1]))
    # B >= value + lambda D for every projected vertex. Its extension to
    # the full epigraph follows from the same two slopes on every branch.
    lo=F(0) if q==1 else None;hi=F(0) if q==0 else None
    for a in vertices:
        d,b=a["D"],a["B"]
        if d>0:
            t=(b-value)/d;hi=t if hi is None else min(hi,t)
        elif d<0:
            t=(b-value)/d;lo=t if lo is None else max(lo,t)
        else:ck(b>=value,"zero difference bound")
    ck(lo is None or hi is None or lo<=hi,"dual interval")
    lam=F(0)
    if lo is not None and lam<lo:lam=lo
    if hi is not None and lam>hi:lam=hi
    ck(all(a["B"]>=value+lam*a["D"] for a in vertices),"projected dual")
    ck(q!=0 or lam<=0,"endpoint dual")
    ck(q!=1 or lam>=0,"endpoint dual")
    return value,choice,lam,(lo,hi)
def parent_exposure(g,k,cert):
    by={}
    for p in cert["components"]:by.setdefault(p["policy"]["edge"],[]).append(p)
    out=F(0)
    for e,cs in sorted(by.items()):
        w=total(F(c["weight"]) for c in cs)
        if e==-1:
            out+=total(F(c["weight"])*F(c["risk"][0]) for c in cs);continue
        out+=w*g.fee
        for u,j in sorted(g.E.first):
            if u!=e:continue
            risks=[k.branch_risk(g,e,j,next(t for t in c["policy"]["branches"] if t[0]==j)) for c in cs]
            rr=tuple(total(F(c["weight"])*r[m] for c,r in zip(cs,risks,strict=True)) for m in range(2))
            out+=max(rr)
    return out
def construct(g,k,roots,vertices,choice,q,V,value):
    # Merge selected vertices with the same initial edge. Conditional
    # risk vectors average before the local max is taken.
    by={}
    for i,w in choice:by.setdefault(vertices[i]["edge"],[]).append((vertices[i],w))
    rr=[F(0),F(0)];exposure=F(0);policy=[]
    rootmap={r["edge"]:r for r in roots}
    for e,vs in sorted(by.items()):
        w=total(t for x,t in vs);r=rootmap[e]
        if e==-1:
            a=r["stop_label"];risk0=g.root[a]
            ck(risk0==V,"stop root")
            for m in range(2):rr[m]+=w*risk0
            exposure+=w*risk0
            policy.append(dict(edge=e,weight=str(w),label=a,risk=ss((risk0,risk0))));continue
        risk0=[g.fee,g.fee];brows=[];bex=g.fee
        for j,b in enumerate(r["branches"]):
            d=total(t*x["coordinates"][j] for x,t in vs)/w
            r0,a=branch_at(b,d);c=b["cell"]
            l=k.branch_risk(g,e,c,b["lo"]);u=k.branch_risk(g,e,c,b["hi"])
            ck(l==b["lo_risk"] and u==b["hi_risk"] and r0==mix(l,u,a) and dot(r0,q)==b["c"],"direct conditional policy replay")
            for m in range(2):risk0[m]+=r0[m]
            bex+=max(r0)
            brows.append(dict(cell=c,difference=str(d),upper_weight=str(a),lower_policy=b["lo"],upper_policy=b["hi"],risk=ss(r0)))
        for m in range(2):rr[m]+=w*risk0[m]
        exposure+=w*bex
        policy.append(dict(edge=e,weight=str(w),branches=brows,risk=ss(risk0)))
    D=total(w*vertices[j]["D"] for j,w in choice)
    B=total(w*vertices[j]["B"] for j,w in choice)
    ck(total(w for j,w in choice)==1 and all(w>0 for j,w in choice) and feasible(D,q) and B==value,"projected primal")
    ck(tuple(rr)==risk(V,D,q) and max(rr)==V and exposure==V+value,"full policy replay")
    return tuple(rr),exposure,policy
def verify_bound(vertices,q,value,lam):
    ck((q!=0 or lam<=0) and (q!=1 or lam>=0) and all(a["B"]>=value+lam*a["D"] for a in vertices),"secondary dual lower bound")
def condition(g,k,t,old,r74):
    cert=old["adaptive"];V=g.verify(cert,"adaptive");q=F(cert["q"])
    base=parent_exposure(g,k,cert)
    ck(base==F(t["parent_policy_rectangularized_risk"]) and V==F(t["fixed_model_commitment_value"]) and V==F(r74["parent_value"]) and F(r74["secondary_gain"])==0 and r74["no_change_selected"] is True,"certified predecessor")
    roots,vertices=project(g,k,q,V)
    value,choice,lam,interval=solve(vertices,q)
    verify_bound(vertices,q,value,lam)
    rr,exposure,policy=construct(g,k,roots,vertices,choice,q,V,value)
    ck(V<=exposure<=base,"secondary improvement")
    oldroot={}
    for c in cert["components"]:
        e=c["policy"]["edge"];oldroot[e]=oldroot.get(e,F(0))+F(c["weight"])
    newroot={x["edge"]:F(x["weight"]) for x in policy}
    # Retain the previous policy on secondary ties: proposed witness is
    # still saved, but a zero-gain structure change is not selected.
    selected=exposure<base
    try:verify_bound(vertices,q,value+1,lam)
    except ValueError:pass
    else:raise ValueError("tampered secondary lower bound accepted")
    return dict(parent_value=str(V),parent_dual_prior=str(q),parent_exposure=str(base),
        minimum_exposure=str(exposure),secondary_gain=str(base-exposure),secondary_excess=str(value),
        root_distribution_changed=oldroot!=newroot,selected_structure_change=selected,
        optimal_root_edges=[r["edge"] for r in roots],
        root_faces=[dict(edge=r["edge"],scalar=str(r["scalar"]),**({"stop_label":r["stop_label"]} if r["edge"]==-1 else {"branches":[branch_report(b) for b in r["branches"]]})) for r in roots],
        projected_vertices=[dict(edge=x["edge"],kind=x["kind"],difference=str(x["D"]),excess=str(x["B"]),coordinates=ss(x["coordinates"])) for x in vertices],
        certificate=dict(choice=[[j,str(w)] for j,w in choice],dual_multiplier=str(lam),dual_interval=[None if x is None else str(x) for x in interval],lower_bound=str(value),upper_bound=str(value)),
        candidate_risk=ss(rr),candidate_policy=policy,tamper_rejected=True,
        structure_update_applied=False,execution_permission=False)
def case(c,p,r,s,t,k,ver):
    ck(len({a["scenario_id"] for a in (c,p,r,s,t)})==1,"case identity")
    priors=[]
    for pr,pp,sp,tp in zip(c["priors"],p["priors"],s["priors"],t["priors"],strict=True):
        ck(pr["original_prior"]==sp["original_prior"]==tp["original_prior"],"prior identity")
        E=ver.Experiment(c,pr,pp);rows=[]
        for pen,fee in product((F(0),F(1,2),F(1)),(F(0),F(1,64),F(1,16))):
            a=[x for x in r["conditions"] if F(x["original_prior"])==F(pr["original_prior"]) and F(x["penalty"])==pen and F(x["fee"])==fee]
            b=[x for x in sp["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
            d=[x for x in tp["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
            ck(len(a)==len(b)==len(d)==1,"condition coverage")
            g=ver.Audit(E,pen,fee);rows.append(dict(penalty=str(pen),fee=str(fee),**condition(g,k,b[0],a[0],d[0])))
        priors.append(dict(original_prior=pr["original_prior"],conditions=rows))
        ver.Audit.scalar.cache_clear()
    return dict(scenario_id=c["scenario_id"],priors=priors,**FLAGS)
def selftest():
    # Two roots of opposite differences; neither alone is feasible at an
    # interior prior. Exact crossing beats the high-cost feasible vertex.
    vertices=[dict(D=F(-1),B=F(1,2)),dict(D=F(1),B=F(1,2)),dict(D=F(0),B=F(1))]
    b,w,l,_=solve(vertices,F(1,2));ck(b==F(1,2) and len(w)==2,"strict crossing")
    verify_bound(vertices,F(1,2),b,l)
    for q in (F(0),F(1)):
        b,w,l,_=solve(vertices,q);ck(b==F(1,2) and len(w)==1,"endpoint")
    return dict(status="R75_EXACT_PROJECTED_FACE_SELFTEST_PASS",interior_crossing=True,endpoint_cases=2)
def summarize(rows):
    keys=("conditions","global_value_preserved","secondary_certificates","strict_secondary_gain_conditions",
          "no_change_conditions","multiple_optimal_roots","projected_vertices","nondegenerate_local_faces",
          "local_faces","two_vertex_certificates","two_root_candidates","selected_root_distribution_changes",
          "selected_same_root_reorganization","tamper_rejected","parent_exposure_strictly_above_global",
          "candidate_exposure_strictly_above_global")
    C=Counter(dict.fromkeys(keys,0));maxgain=F(0);example=None
    for row in rows:
        for p in row["priors"]:
            for t in p["conditions"]:
                G=F(t["secondary_gain"]);V=F(t["parent_value"])
                C["conditions"]+=1;C["secondary_certificates"]+=1
                C["global_value_preserved"]+=int(max(v(t["candidate_risk"]))==V)
                C["strict_secondary_gain_conditions"]+=int(G>0);C["no_change_conditions"]+=int(not t["selected_structure_change"])
                C["multiple_optimal_roots"]+=int(len(t["optimal_root_edges"])>1)
                C["projected_vertices"]+=len(t["projected_vertices"])
                for root in t["root_faces"]:
                    for b in root.get("branches",[]):
                        C["local_faces"]+=1;C["nondegenerate_local_faces"]+=int(b["difference_interval"][0]!=b["difference_interval"][1])
                C["two_vertex_certificates"]+=int(len(t["certificate"]["choice"])==2)
                C["two_root_candidates"]+=int(len(t["candidate_policy"])==2)
                C["selected_root_distribution_changes"]+=int(G>0 and t["root_distribution_changed"])
                C["selected_same_root_reorganization"]+=int(G>0 and not t["root_distribution_changed"])
                C["tamper_rejected"]+=int(t["tamper_rejected"])
                C["parent_exposure_strictly_above_global"]+=int(F(t["parent_exposure"])>V)
                C["candidate_exposure_strictly_above_global"]+=int(F(t["minimum_exposure"])>V)
                if G>maxgain:
                    maxgain=G;example=dict(scenario_id=row["scenario_id"],original_prior=p["original_prior"],penalty=t["penalty"],fee=t["fee"],gain=str(G),parent_exposure=t["parent_exposure"],minimum_exposure=t["minimum_exposure"],global_value=str(V))
    ck(len(rows)==24 and C["conditions"]==C["global_value_preserved"]==C["secondary_certificates"]==C["tamper_rejected"]==648 and C["parent_exposure_strictly_above_global"]==232,"coverage")
    ck(C["strict_secondary_gain_conditions"]+C["no_change_conditions"]==648,"selection domain")
    return dict(cases=len(rows),**C,maximum_secondary_gain=str(maxgain),maximum_gain_case=example,selftest=selftest())
