"""R68: exact finite marginal descent and Farkas obstruction certificates.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Fixed R67 four-potential-signal scope, not a claim about real signal sources.
Every local table occurrence retains its original group, fee and row index.
"""
from fractions import Fraction as Q
from functools import lru_cache
import itertools, hashlib, json

VARS=("ERASURE","NOISY","ERASURE","NOISY")
EDGES=((0,2),(0,3),(1,2),(1,3))
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),
   "NOISY":((6,1,1),(1,6,1),(1,1,6))}
SCOPE="R67_FIXED_FOUR_POTENTIAL_SIGNAL_GLOBAL_LIFT_OF_ALL_FOUR_ORDERED_PAIR_TABLES"
CAP=20000
def need(ok,label):
    if not ok:raise ValueError("R68:"+label)
def v(x):return tuple(map(Q,x))
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def canonical(o):return json.dumps(o,sort_keys=True,separators=(",",":"),ensure_ascii=True,allow_nan=False).encode()
def ident(o):return hashlib.sha256(canonical(o)).hexdigest()

@lru_cache(None)
def support(r):
    return tuple(tuple(j for j,x in enumerate(K[q][r]) if x) for q in VARS)
@lru_cache(None)
def atoms(r):return tuple(itertools.product(*support(r)))
def scenario(o):
    r=o["objective"];T=tuple(v(t) for t in o["tables"])
    need(r in range(3) and len(T)==4,"scenario")
    for (i,j),t in zip(EDGES,T,strict=True):
        a,b=K[VARS[i]][r],K[VARS[j]][r];m,n=len(a),len(b)
        need(len(t)==m*n and min(t)>=0 and tuple(sum(t[k*n+l] for l in range(n)) for k in range(m))==tuple(Q(x,8) for x in a) and tuple(sum(t[k*n+l] for k in range(m)) for l in range(n))==tuple(Q(x,8) for x in b),"local_marginals")
    return r,T
def encode(s):return dict(objective=s[0],tables=[ss(t) for t in s[1]])
def projection(r,p):
    need(len(p)==len(atoms(r)) and min(p)>=0 and sum(p)==1,"joint_law")
    return r,tuple(tuple(sum(w for a,w in zip(atoms(r),p,strict=True) if a[i]==x and a[j]==y) for x in range(len(K[VARS[i]][r])) for y in range(len(K[VARS[j]][r]))) for i,j in EDGES)
@lru_cache(None)
def system(r):
    """Independent coordinates: normalization, six unary indicators,
    nine pair indicators. Omitted last-category cells are forced by
    normalization and the fixed row/column sums."""
    S=support(r);J=atoms(r)
    keys=(("ONE",),)+tuple(("U",i,x) for i in range(4) for x in S[i][:-1])+tuple(("P",k,i,j,x,y) for k,(i,j) in enumerate(EDGES) for x in S[i][:-1] for y in S[j][:-1])
    def value(key,a):
        if key[0]=="ONE":return Q(1)
        if key[0]=="U":return Q(int(a[key[1]]==key[2]))
        _,k,i,j,x,y=key;return Q(int(a[i]==x and a[j]==y))
    C=tuple(tuple(value(k,a) for k in keys) for a in J)
    need(len(keys)==16 and len(C)==36,"system_shape")
    return keys,C
def rhs(s):
    r,T=s;keys,_=system(r);b=[]
    for key in keys:
        if key[0]=="ONE":b.append(Q(1))
        elif key[0]=="U":b.append(Q(K[VARS[key[1]]][r][key[2]],8))
        else:
            _,k,i,j,x,y=key;b.append(T[k][x*len(K[VARS[j]][r])+y])
    return tuple(b)

def verify(s,cert):
    r,T=s;keys,C=system(r);b=rhs(s);state=cert["state"]
    need(cert["coordinate_count"]==len(keys) and cert["atom_count"]==len(C) and cert["execution_permission"] is False,"cert_scope")
    if state=="CERTIFIED_LIFT":
        p=v(cert["atom_weights"])
        need(len(p)==len(C) and min(p)>=0 and sum(p)==1,"primal")
        need(tuple(sum(p[j]*C[j][i] for j in range(len(C))) for i in range(len(b)))==b and projection(r,p)==s,"exact_full_projection")
    elif state=="CERTIFIED_OBSTRUCTION":
        y=v(cert["separator"])
        need(len(y)==len(b) and all(dot(y,c)>=0 for c in C) and dot(y,b)==Q(cert["separation_value"])<0,"farkas")
    elif state=="HOLD":
        need(cert["reason"]=="PHASE_I_PIVOT_CAP" and cert["pivots"]==CAP,"hold")
    else:need(False,"state")
    return state

def solve(s):
    """Exact phase-I simplex, with artificial nonnegative variables.
    Maximize minus total artificial mass. Bland rule prevents cycling.
    On negative optimum the dual supplies A^T y >= 0, b^T y < 0.
    No floating feasibility threshold or external LP solver."""
    r,T=s;keys,C=system(r);b=rhs(s);m=len(b);n=len(C)
    need(min(b)>=0,"nonnegative_rhs")
    M=[list(row)+[Q(int(i==j)) for j in range(m)]+[b[i]] for i,row in enumerate(zip(*C,strict=True))]
    costs=[Q()]*n+[Q(-1)]*m
    B=list(range(n,n+m))
    # Objective row is reduced cost with current objective in last cell.
    z=[costs[j]+sum(M[i][j] for i in range(m)) for j in range(n+m)]+[-sum(b)]
    steps=0
    scope=dict(coordinate_count=m,atom_count=n,execution_permission=False)
    while True:
        enter=next((j for j in range(n+m) if z[j]>0),None)
        if enter is None:break
        if steps==CAP:
            return dict(state="HOLD",reason="PHASE_I_PIVOT_CAP",pivots=steps,**scope)
        candidates=[(M[i][-1]/M[i][enter],B[i],i) for i in range(m) if M[i][enter]>0]
        need(bool(candidates),"phase_i_unbounded")
        _,_,i=min(candidates);p=M[i][enter]
        M[i]=[x/p for x in M[i]]
        for j in range(m):
            if j!=i and M[j][enter]:
                q=M[j][enter];M[j]=[x-q*y for x,y in zip(M[j],M[i],strict=True)]
        q=z[enter]
        # z RHS is objective, unlike constraint rows.
        z=[z[j]-q*M[i][j] for j in range(n+m)]+[z[-1]+q*M[i][-1]]
        B[i]=enter;steps+=1
        need(all(row[-1]>=0 for row in M),"primal_basis")
    x=[Q()]*(n+m)
    for j,row in zip(B,M,strict=True):x[j]=row[-1]
    value=-sum(x[n:]);need(value==z[-1]<=0,"phase_i_objective")
    if value==0:
        cert=dict(state="CERTIFIED_LIFT",atom_weights=ss(x[:n]),pivots=steps,**scope)
    else:
        y=tuple(-1-z[n+i] for i in range(m))
        need(dot(y,b)==value,"phase_i_dual")
        cert=dict(state="CERTIFIED_OBSTRUCTION",separator=ss(y),separation_value=str(value),pivots=steps,**scope)
    verify(s,cert);return cert

def occurrences(r66,r67):
    rows=[]
    for g in r66["groups"]:
        for t in g["fee_cases"]:
            for i,o in enumerate(t["rows"]):
                rows.append((dict(origin="R66",budget=g["budget"],prior_id=g["prior_id"],fee=t["fee"],row=i),scenario(o),None))
    for g in r67["groups"]:
        for t in g["fee_cases"]:
            for i,o in enumerate(t["rows"]):
                r=o["objective"];p=v(o["atom_weights"]);s=projection(r,p);scenario(encode(s))
                rows.append((dict(origin="R67",budget=g["budget"],prior_id=g["prior_id"],fee=t["fee"],row=i),s,p))
    for i,o in enumerate(r67["gluing_scan"]["constructed_obstructions"]):
        rows.append((dict(origin="R67_CONSTRUCTED_OBSTRUCTION",index=i),scenario(o["scenario"]),None))
    return rows
def cycle(s):
    r,T=s;d=[]
    def bit(q,j):return j==r if q=="ERASURE" else j!=r
    for (i,j),t in zip(EDGES,T,strict=True):
        q,z=VARS[i],VARS[j];n=len(K[z][r])
        d.append(sum(p for k,p in enumerate(t) if bit(q,k//n)!=bit(z,k%n)))
    return any(2*x>sum(d) for x in d)

def evaluate(r66,r67,ref,c):
    for x in (r66,r67):need(all(x[k]==z for k,z in ref.FLAGS.items()) and all(x[k]==z for k,z in ref.SCOPE.items()),"scope")
    need(r66["exact_cases"]==r67["exact_cases"]==108 and r67["gluing_scan"]["local_row_occurrences"]==1367 and r67["gluing_scan"]["certified_nonextendible_occurrences"]==26 and r67["memory_head"]==c.JOIN and r67["checkpoint_digest"]==c.CHECKPOINT,"parents")
    catalog={};refs=[];counts={};cycle_only=0;new_obstructions=0;known_lift=0
    for where,s,p in occurrences(r66,r67):
        o=encode(s);key=ident(o)
        if key not in catalog:catalog[key]=dict(scenario=o,certificate=solve(s))
        entry=catalog[key];need(entry["scenario"]==o,"hash_collision")
        cert=entry["certificate"];state=verify(s,cert)
        if p is not None:
            need(state=="CERTIFIED_LIFT" and projection(s[0],p)==s,"parent_global_witness");known_lift+=1
        if where["origin"]=="R67_CONSTRUCTED_OBSTRUCTION":need(state=="CERTIFIED_OBSTRUCTION","constructed_obstruction")
        if where["origin"]=="R66":
            old=cycle(s)
            if old:need(state=="CERTIFIED_OBSTRUCTION","cycle_obstruction");cycle_only+=1
            elif state=="CERTIFIED_OBSTRUCTION":new_obstructions+=1
        group=counts.setdefault(where["origin"],dict(CERTIFIED_LIFT=0,CERTIFIED_OBSTRUCTION=0,HOLD=0))
        group[state]+=1
        refs.append(dict(**where,scenario_id=key,state=state))
    need(sum(counts["R66"].values())==1367 and sum(counts["R67"].values())==1365 and counts["R67_CONSTRUCTED_OBSTRUCTION"]["CERTIFIED_OBSTRUCTION"]==3 and cycle_only==26 and known_lift==1365,"coverage")
    need(len({x["scenario_id"] for x in refs if x["origin"]=="R66"})==55,"r66_distinct")
    return dict(status="R68_COMPLETE_COUPLING_DESCENT_RESEARCH",scope=SCOPE,prior_git_archives=66,raw_failure_artifacts=1,memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,distinct_scenarios=len(catalog),occurrence_counts=counts,r66_cycle_obstruction_occurrences=cycle_only,r66_new_obstruction_occurrences=new_obstructions,r67_parent_global_lift_occurrences=known_lift,unresolved_distinct=sum(x["certificate"]["state"]=="HOLD" for x in catalog.values()),catalogue=[dict(scenario_id=k,**catalog[k]) for k in sorted(catalog)],occurrences=refs,phase_i_cap=CAP,dispatch_decision="HOLD_NO_CALIBRATED_MARGINALS_OR_ACTION_AUTHORITY",**ref.SCOPE,**ref.FLAGS)

def audit(report,r66,r67,ref,c):
    """Independent certificate verification in full pair coordinates;
    reconstruct a separating linear functional directly on all 36 atoms."""
    need(report["status"]=="R68_COMPLETE_COUPLING_DESCENT_RESEARCH" and report["scope"]==SCOPE and report["memory_head"]==c.JOIN and report["checkpoint_digest"]==c.CHECKPOINT,"audit_scope")
    need(all(report[k]==z for k,z in ref.FLAGS.items()) and all(report[k]==z for k,z in ref.SCOPE.items()),"flags")
    cat={x["scenario_id"]:x for x in report["catalogue"]}
    need(len(cat)==len(report["catalogue"])==report["distinct_scenarios"],"catalogue")
    atom_checks=0;full_cells=0;states=dict(CERTIFIED_LIFT=0,CERTIFIED_OBSTRUCTION=0,HOLD=0)
    for h,x in cat.items():
        s=scenario(x["scenario"]);r,T=s;need(ident(encode(s))==h,"identity");cert=x["certificate"];state=verify(s,cert);states[state]+=1
        if state=="CERTIFIED_LIFT":
            p=v(cert["atom_weights"])
            for k,(i,j) in enumerate(EDGES):
                m,n=len(K[VARS[i]][r]),len(K[VARS[j]][r])
                for a,b in itertools.product(range(m),range(n)):
                    need(sum(w for z,w in zip(atoms(r),p,strict=True) if z[i]==a and z[j]==b)==T[k][a*n+b],"full_pair_cell")
                    full_cells+=1
        elif state=="CERTIFIED_OBSTRUCTION":
            # Embed the separator in the full local-table coordinates. Unary
            # terms are taken from one incident edge; constant from edge 0.
            keys,_=system(r);y=v(cert["separator"]);Y=[[Q()]*len(t) for t in T]
            for key,z in zip(keys,y,strict=True):
                if key[0]=="ONE":
                    Y[0]=[a+z for a in Y[0]]
                elif key[0]=="U":
                    _,i,a=key;k=next(k for k,e in enumerate(EDGES) if i in e);u,w=EDGES[k];m,n=len(K[VARS[u]][r]),len(K[VARS[w]][r])
                    for j,l in itertools.product(range(m),range(n)):
                        if (j if i==u else l)==a:Y[k][j*n+l]+=z
                else:
                    _,k,i,j,a,b=key;Y[k][a*len(K[VARS[j]][r])+b]+=z
            for a in atoms(r):
                need(sum(Y[k][a[i]*len(K[VARS[j]][r])+a[j]] for k,(i,j) in enumerate(EDGES))>=0,"full_atom_separator")
                atom_checks+=1
            need(sum(dot(y,t) for y,t in zip(Y,T,strict=True))==Q(cert["separation_value"])<0,"full_separator")
            # Negating a strict separating certificate must be rejected.
            bad=dict(cert,separator=ss(tuple(-z for z in v(cert["separator"]))))
            try:verify(s,bad)
            except ValueError:pass
            else:need(False,"separator_tamper")
    seen=set();counts={};old=new=0
    for (where,s,p),x in zip(occurrences(r66,r67),report["occurrences"],strict=True):
        key=ident(encode(s));state=cat[key]["certificate"]["state"]
        need(x==dict(**where,scenario_id=key,state=state),"occurrence_provenance");seen.add(key)
        if p is not None:need(state=="CERTIFIED_LIFT" and projection(s[0],p)==s,"global_parent")
        if where["origin"]=="R66":
            if cycle(s):need(state=="CERTIFIED_OBSTRUCTION","cycle");old+=1
            elif state=="CERTIFIED_OBSTRUCTION":new+=1
        k=counts.setdefault(where["origin"],dict(CERTIFIED_LIFT=0,CERTIFIED_OBSTRUCTION=0,HOLD=0));k[state]+=1
    need(seen==set(cat) and counts==report["occurrence_counts"] and old==report["r66_cycle_obstruction_occurrences"]==26 and new==report["r66_new_obstruction_occurrences"] and states["HOLD"]==report["unresolved_distinct"],"audit_coverage")
    return dict(distinct_states=states,occurrence_counts=counts,full_pair_cell_checks=full_cells,full_atom_separator_checks=atom_checks,r66_cycle_obstruction_occurrences=old,r66_new_obstruction_occurrences=new,all_occurrences_bound=True)
