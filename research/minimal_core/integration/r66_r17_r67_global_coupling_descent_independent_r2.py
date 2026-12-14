"""R67 independent R2: exact centered-unary dual transport and global optimality.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Direct atom-event arithmetic, feasible global witnesses and dual inequalities.
Uses the certified R66 R2 independent trajectory and scalar pricing machinery,
not the R67 runtime LP, profile converter, or row/column optimizer.
Synthetic two-stage shared-potential-signal model only.
"""
import hashlib,importlib.util,itertools,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r67-global-coupling-descent-49405054836-1"
RUN=49405054836;HEAD="dee98437f78a3e7b63cff2e54b1395c0c02fa9ac";RUNNER="GitHub Actions 1000449773";BOOT="2fb3fb90-316c-4a40-b7b2-7583bd5e0a74"
ZIP="65a133f18f2132d4ef31bf1eba88486f6f846f3734ad97f85a81b5e696256bf3"
PRE="6423ebc6e6ac071a7fdc083f02dbfee3b9686ecc";FINAL="832dc0a5547ef30fb78f714b044fff39264759a1";AUDIT="2139dcbc711e4f86aa5403b2a4acdb9b85edb131"
REPORT="22d182e71646136a171ee8daf0f3db906a0c64867385b763d706437f1547bd2b";CERT="641bd92782e22d9f8a0787b0f228842275787b9d410ea81d42f2331418295bc9"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
SCOPE="ALL_GLOBAL_FOUR_POTENTIAL_SIGNAL_LAWS_FIXED_UNIVARIATE_MARGINALS_HORIZON_TWO_EX_ANTE_SHARED_SECOND_STAGE"
VARS=("ERASURE","NOISY","ERASURE","NOISY");EDGES=((0,2),(0,3),(1,2),(1,3))
A=VARS[:2];PAIRS=tuple(itertools.product(A,repeat=2))
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),"NOISY":((6,1,1),(1,6,1),(1,1,6))}
FEES=(F(),F(1,1024),F(1,64));MODELS=("INDEPENDENT","SHARED_LATENT","DUPLICATE","MIXED")
def need(ok,label):
    if not ok:raise ValueError("R67-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def v(x):return tuple(map(F,x))
def ss(x):return list(map(str,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
def simplex(x):return bool(x) and min(x)>=0 and sum(x)==1
def driver():
    p=REPO/"research/minimal_core/integration/r66_r17_r67_global_coupling_descent.py"
    need(blob(p.read_bytes())=="6fc654b3f3a6bddd5ac94ee80c37d6faff7cfe14","driver_pin")
    s=importlib.util.spec_from_file_location("r67_fixed_driver",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def steps(z,a66,d66,a65,d65):return z.steps(a66,d66,a65,d65)+("R67_R1_REAUDIT","R67_INDEPENDENT",)
def flags(ref,x):need(all(x[k]==a for k,a in ref.FLAGS.items()) and all(x[k]==a for k,a in ref.SCOPE.items()),"scope")

@lru_cache(None)
def support(r):
    return tuple(tuple(j for j,x in enumerate(K[q][r]) if x) for q in VARS)
@lru_cache(None)
def atoms(r):return tuple(itertools.product(*support(r)))
def law(o):
    r=o["objective"];p=v(o["atom_weights"]);need(r in range(3) and len(p)==len(atoms(r))==36 and simplex(p),"joint_law")
    for k,q in enumerate(VARS):
        m=tuple(sum(z for a,z in zip(atoms(r),p,strict=True) if a[k]==j) for j in range(len(K[q][r])))
        need(m==tuple(F(x,8) for x in K[q][r]),"univariate_marginal")
    return r,p
def encode(s):return dict(objective=s[0],atom_weights=ss(s[1]))
@lru_cache(None)
def projection(s):
    r,p=s;out=[]
    for (q,z),(i,j) in zip(PAIRS,EDGES,strict=True):
        out.append(tuple(sum(w for a,w in zip(atoms(r),p,strict=True) if a[i]==x and a[j]==y) for x in range(len(K[q][r])) for y in range(len(K[z][r]))))
    return r,tuple(out)
def seed_law(r,model):
    def interval(q,s):
        a=K[q][r];return sum(a[:s]),sum(a[:s+1])
    independent=[];shared=[];duplicate=[]
    for a in atoms(r):
        z=F(1)
        for q,j in zip(VARS,a,strict=True):z*=F(K[q][r][j],8)
        independent.append(z)
        I=[interval(q,j) for q,j in zip(VARS,a,strict=True)]
        shared.append(F(max(0,min(t for _,t in I)-max(s for s,_ in I)),8))
        duplicate.append(F(K["ERASURE"][r][a[0]]*K["NOISY"][r][a[1]],64) if a[0]==a[2] and a[1]==a[3] else F())
    p={"INDEPENDENT":tuple(independent),"SHARED_LATENT":tuple(shared),"DUPLICATE":tuple(duplicate),"MIXED":tuple((a+b)/2 for a,b in zip(independent,shared,strict=True))}[model]
    return law(encode((r,p)))
def seeds(a66,a65):
    local,full=a66.seeds(a65);out=[];alllaws=[]
    for model,r in itertools.product(MODELS,range(3)):
        s=seed_law(r,model);alllaws.append(s)
        if projection(s) not in [projection(t) for t in out]:out.append(s)
    need([projection(s) for s in alllaws]==full and [projection(s) for s in out]==local and len(out)==len(alllaws)==12,"r65_global_lifts")
    return out,full
def atom_payoff(P,r,a):
    """Sum the actual observed-history coefficients for a single global atom.
    No R67 affine-profile calculation or optimization is imported."""
    total=F()
    for h,x in P[r].items():
        if all(a[2*k+A.index(q)]==s for k,(q,s) in enumerate(h)):total+=x
    return total
def dual_transport_stats():
    return dict(certificates=0,atom_inequalities=0,old_failed_certificates=0,old_failed_atoms=0,nonzero_transports=0,folded_violations=0,transported_violations=0,first_old_failure=None)

def joint_upper(a66,P,offers,stats):
    """The producer integrates first-stage history terms against the fixed
    univariate marginals. The independent trajectory representation retains
    those terms pointwise. Transport the dual by the centered unary function
    without changing the objective, then verify BOTH representations.
    The raw and folded loss need not agree atomwise.
    """
    need(len(offers)==3,"response_count");vals=[]
    for r,o in enumerate(offers):
        s=law(o["law"]);need(s[0]==r and projection(s)==a66.scenario(o["projection"]),"projection")
        J=atoms(r);S=support(r);y=v(o["dual"])
        ind=tuple((k,j) for k in range(4) for j in S[k][:-1])
        need(len(ind)==6 and len(y)==7,"dual_shape")
        def unary(k,j):
            return P[r].get(((A[k],j),),F()) if k<2 else F()
        mean=sum(F(K[VARS[k]][r][j],8)*unary(k,j) for k in range(2) for j in S[k])
        shift=(sum(unary(k,S[k][-1]) for k in range(4))-mean,)+tuple(unary(k,j)-unary(k,S[k][-1]) for k,j in ind)
        y2=tuple(x+d for x,d in zip(y,shift,strict=True))
        def at(Y,a):
            return Y[0]+sum(t for t,(k,j) in zip(Y[1:],ind,strict=True) if a[k]==j)
        def expected(Y):
            return Y[0]+sum(t*F(K[VARS[k]][r][j],8) for t,(k,j) in zip(Y[1:],ind,strict=True))
        need(expected(shift)==0 and expected(y)==expected(y2),"dual_transport_zero_mean")
        raw=tuple(atom_payoff(P,r,a) for a in J)
        folded=tuple(z-sum(unary(k,a[k]) for k in range(4))+mean for a,z in zip(J,raw,strict=True))
        # Reconstruct the producer's coefficient convention independently:
        # empty history plus integrated first-stage terms plus realized pairs.
        def direct_fold(a):
            return P[r].get((),F())+mean+sum(x for h,x in P[r].items() if len(h)==2 and all(a[2*k+A.index(q)]==j for k,(q,j) in enumerate(h)))
        need(folded==tuple(direct_fold(a) for a in J),"folded_representation")
        need(all(at(shift,a)==z-f and at(y2,a)-z==at(y,a)-f for a,z,f in zip(J,raw,folded,strict=True)),"pointwise_transport")
        old_fail=[i for i,(a,z) in enumerate(zip(J,raw,strict=True)) if at(y,a)<z]
        folded_fail=sum(at(y,a)<z for a,z in zip(J,folded,strict=True))
        transported_fail=sum(at(y2,a)<z for a,z in zip(J,raw,strict=True))
        stats["certificates"]+=1;stats["atom_inequalities"]+=len(J)
        stats["old_failed_certificates"]+=int(bool(old_fail));stats["old_failed_atoms"]+=len(old_fail)
        stats["nonzero_transports"]+=int(any(shift))
        stats["folded_violations"]+=folded_fail;stats["transported_violations"]+=transported_fail
        if old_fail and stats["first_old_failure"] is None:
            i=old_fail[0];a=J[i]
            stats["first_old_failure"]=dict(objective=r,atom=list(a),old_dual=str(at(y,a)),raw=str(raw[i]),folded=str(folded[i]),shift=str(at(shift,a)),transported_dual=str(at(y2,a)))
        need(folded_fail==transported_fail==0,"global_dual_feasible_after_transport")
        val=F(o["value"])
        need(dot(s[1],raw)==dot(s[1],folded)==expected(y)==expected(y2)==val==a66.value(P,projection(s)),"global_duality")
        vals.append(val)
    return max(vals)
def bit(q,r,s):return s==r if q=="ERASURE" else s!=r
def cycle(s):
    r,T=s;d=[]
    for (q,z),t in zip(PAIRS,T,strict=True):
        n=len(K[z][r]);d.append(sum(p for i,p in enumerate(t) if bit(q,r,i//n)!=bit(z,r,i%n)))
    return [dict(edge=k,mismatches=ss(d),violation=str(2*x-sum(d))) for k,x in enumerate(d) if 2*x>sum(d)]
def gluing(a66,report,parent):
    # For any four bits, no one edge can disagree while the other three agree.
    # This verifies the universal pointwise inequality before applying it to laws.
    for a in itertools.product((False,True),repeat=4):
        ds=[int(a[i]!=a[j]) for i,j in EDGES]
        need(all(2*x<=sum(ds) for x in ds),"pointwise_cycle")
    total=0;witnesses=[]
    for g in parent["groups"]:
        for t in g["fee_cases"]:
            for i,row in enumerate(t["rows"]):
                total+=1;obs=cycle(a66.scenario(row))
                if obs:witnesses.append(dict(budget=g["budget"],prior_id=g["prior_id"],fee=t["fee"],row=i,violations=obs))
    obs=report["gluing_scan"]
    need(total==obs["local_row_occurrences"]==1367 and len(witnesses)==obs["certified_nonextendible_occurrences"]==26 and total-len(witnesses)==obs["not_classified_by_this_test"]==1341 and obs["cycle_witnesses"]==witnesses and obs["absence_is_not_extendibility"] is True,"cycle_scan")
    bad=obs["constructed_obstructions"];need(len(bad)==3,"obstructions")
    for r,o in enumerate(bad):
        s=a66.scenario(o["scenario"]);need(s[0]==r and o["global_lift_impossible"] is True and cycle(s)==o["cycle_violations"]==[dict(edge=3,mismatches=["0","0","0","1/2"],violation="1/2")],"constructed_nonextendibility")
    return dict(local_row_occurrences=total,certified_nonextendible_occurrences=len(witnesses),not_classified_by_this_test=total-len(witnesses),constructed_obstructions=3,pointwise_cycle_cases=16,absence_is_not_extendibility=True)
def key(x):
    need(x["source"] in ("R65","R66","R67") and isinstance(x["id"],str) and bool(x["id"]),"column_identity")
    return x["source"],x["id"]
def derive(report,r66,r65,r63,r62,r60,r58,p57,g,a66,a65,a,ref,c):
    for x in (report,r66,r65,r63,r62,r60):flags(ref,x)
    need(report["status"]=="R67_GLOBAL_COUPLING_DESCENT_RESEARCH" and report["coupling_scope"]==SCOPE and report["shared_second_stage_potential_signals"] is True and report["continuous_joint_duals"] is True and report["dependence_scope_not_real"] is True and report["prior_git_archives"]==63 and report["raw_failure_artifacts"]==1 and report["memory_head"]==c.JOIN and report["checkpoint_digest"]==c.CHECKPOINT and report["dispatch_decision"]=="HOLD_NO_CALIBRATED_MARGINALS_OR_GLOBAL_LAW_AUTHORITY","report_scope")
    need(report["global_atom_count_per_objective"]==36 and report["independent_marginal_constraint_count"]==7 and report["r65_global_lifts"]==report["distinct_seed_projections"]==12,"law_scope")
    # The constant and six indicators are linearly independent: compare a
    # reference atom to each of the six single-coordinate changes.
    for r in range(3):
        S=support(r);a0=tuple(s[-1] for s in S);J=atoms(r)
        need(a0 in J and all(a0[:k]+(j,)+a0[k+1:] in J for k in range(4) for j in S[k][:-1]),"marginal_basis")
    initial,full=seeds(a66,a65);scan=gluing(a66,report,r66);transport=dual_transport_stats()
    raw,clear=a.model(r60,r58,p57,g)
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    def groups(t):return {(x["budget"],x["prior_id"]):x for x in t["groups"]}
    old,p65,one,base=map(groups,(r66,r65,r63,r62));seen=set();results=[]
    count=dict(groups=0,cases=0,exact_cases=0,bounded_cases=0,pricing_rounds=0,joint_dual_checks=0,pricing_nodes=0,equal_r66_cases=0,strict_improvement_vs_r66=0,strict_improvement_vs_one_step=0,strict_premium_vs_r65=0)
    feesummary={str(f):[0,0,0,0] for f in FEES}
    for row in report["groups"]:
        b,j=k=row["budget"],row["prior_id"];need(k in old and k not in seen,"group");seen.add(k);count["groups"]+=1
        prior=v(row["joint_prior"]);need(prior==v(old[k]["joint_prior"])==v(p65[k]["joint_prior"])==v(one[k]["joint_prior"]) and row["historical_deterministic_obstruction"]==old[k]["historical_deterministic_obstruction"] and row["execution_permission"] is False,"group_binding")
        success=base[k]["rounds"][0]["pricing"]["conditional_success"]
        star=tuple(F(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
        @lru_cache(None)
        def price(w):return raw(b,j,prior,w,star)
        values=[]
        for t,p,q,u,fee in zip(row["fee_cases"],old[k]["fee_cases"],p65[k]["fee_cases"],one[k]["optional"],FEES,strict=True):
            need(F(t["fee"])==F(p["fee"])==F(q["fee"])==F(u["fee_unit"])==fee and t["execution_permission"] is False,"fee")
            lo0=F(q["upper"]);hi0=F(p["upper"]);one_value=F(u["upper"])
            need(q["exact"] is p["exact"] is True and F(q["lower"])==lo0==F(t["r65_value"]) and F(p["lower"])==hi0==F(t["r66_value"]) and F(t["r63_value"])==F(u["lower"])==one_value and lo0<=hi0<=one_value,"parent_exact")
            uc={x["id"]:x for x in u["initial_columns"]+u["added_columns"]}
            P=[];prefix=[]
            for x in q["columns"]:
                if "source_parent" in x:
                    y=uc[x["source_parent"]];need(x["id"]=="R63_"+y["id"] and v(x["regrets"])==v(y["regrets"])*4,"one_step_column")
                    z=a66.constant(v(y["regrets"]))
                else:z=a66.trajectory(x["tree"],fee,success,price)
                need(tuple(a66.value(z,s) for s in full)==v(x["regrets"]),"r65_column")
                P.append(z);prefix.append(dict(id=x["id"],source="R65"))
            nc65=len(P);need(p["initial_columns"]==nc65 and p["columns"][:nc65]==prefix,"r66_prefix")
            mu65=v(q["rounds"][-1]["primal"]);need(max(a66.value(a66.mix(P,mu65),s) for s in full)==lo0,"r65_value")
            for x in p["columns"][nc65:]:
                need(x["source"]=="R66","r66_column_scope");P.append(a66.trajectory(x["tree"],fee,success,price))
            nc0=len(P);columns=t["columns"];need(t["initial_columns"]==nc0 and columns[:nc0]==p["columns"] and len(columns)==len({key(x) for x in columns}),"typed_column_catalogue")
            mu65=mu65+(F(),)*(nc0-nc65);mu66=v(p["incumbent"])
            M66=a66.mix(P,mu66);M65=a66.mix(P,mu65)
            need(a66.continuous_upper(M66,p["incumbent_worst_certificate"])==hi0,"r66_parent_upper")
            value66=joint_upper(a66,M66,t["r66_worst_certificate"],transport);value65=joint_upper(a66,M65,t["r65_worst_certificate"],transport);count["joint_dual_checks"]+=6
            need(lo0<=value66==F(t["r66_policy_global_worst"])<=hi0 and value65==F(t["r65_policy_global_worst"])>=lo0,"parent_global_upper")
            for x in columns[nc0:]:
                need(x["source"]=="R67","r67_column_scope");P.append(a66.trajectory(x["tree"],fee,success,price))
            R=[law(x) for x in t["rows"]];proj=[projection(s) for s in R];nr0=len(initial)
            need(t["initial_rows"]==nr0 and R[:nr0]==initial and len(proj)==len(set(proj)),"law_seed")
            for s in proj:need(a66.scenario(a66.encode(s))==s,"local_projection")
            nc,nr=nc0,nr0;L,U=lo0,min(value66,value65);best=mu66 if value66<=value65 else mu65;source="R66" if value66<=value65 else "R65"
            rounds=t["rounds"];need(1<=len(rounds)<=96,"rounds")
            for i,rr in enumerate(rounds):
                need(rr["round"]==i and rr["rows"]==nr and rr["columns"]==nc,"round_shape")
                rs=proj[:nr];ps=P[:nc];ds=[tuple(a66.value(z,s) for s in rs) for z in ps]
                w,mu,E=v(rr["dual"]),v(rr["primal"]),v(rr["expected"]);T=F(rr["restricted_value"])
                a66.game_certificate(ds,w,mu,E,T)
                l,nodes=a66.bellman(rs,w,fee,price);count["pricing_nodes"]+=nodes
                new=a66.trajectory(rr["pricing_tree"],fee,success,price)
                need(l==F(rr["pricing_value"])==dot(w,tuple(a66.value(new,s) for s in rs))<=T,"full_class_lower")
                h=joint_upper(a66,a66.mix(ps,mu),rr["responses"],transport);count["joint_dual_checks"]+=3
                need(h==F(rr["worst_value"])>=T and lo0<=T<=hi0,"full_class_upper")
                L=max(L,l)
                if h<U:U=h;best=mu;source="ROUND_"+str(i)
                need(L==F(rr["lower"])<=U==F(rr["upper"]),"bounds")
                count["pricing_rounds"]+=1
                if i+1<len(rounds):
                    need(L<U and rr["added_column"]==(l<T),"column_decision")
                    if l<T:
                        need(nc<len(columns) and columns[nc]==dict(id="PRICE_"+str(i),source="R67",tree=rr["pricing_tree"]) and P[nc]==new,"column_append");nc+=1
                    add=[law(x["law"]) for x in rr["responses"] if F(x["value"])>T]
                    need(rr["added_rows"]==len(add) and R[nr:nr+len(add)]==add and (bool(add) or l<T),"law_append");nr+=len(add)
                else:need(rr["added_rows"]==0 and rr["added_column"] is False and (L==U or len(rounds)==96),"termination")
            need(nr==len(R) and nc==len(columns),"complete_catalogue")
            best=best+(F(),)*(len(columns)-len(best))
            need(best==v(t["incumbent"]) and t["incumbent_source"]==source,"incumbent")
            need(joint_upper(a66,a66.mix(P,best),t["incumbent_worst_certificate"],transport)==U,"incumbent_upper");count["joint_dual_checks"]+=3
            need(lo0<=L==F(t["lower"])<=U==F(t["upper"])<=hi0 and F(t["gap"])==U-L and t["exact"]==(L==U),"final_bounds")
            count["cases"]+=1;count["exact_cases"]+=int(L==U);count["bounded_cases"]+=int(L<U)
            bits=(L==U==hi0,U<hi0,U<one_value,L>lo0)
            for name,yes in zip(("equal_r66_cases","strict_improvement_vs_r66","strict_improvement_vs_one_step","strict_premium_vs_r65"),bits,strict=True):count[name]+=int(yes)
            for i,yes in enumerate(bits):feesummary[str(fee)][i]+=int(yes)
            results.append(dict(budget=b,prior_id=j,fee=str(fee),r65=str(lo0),r66=str(hi0),r63=str(one_value),lower=str(L),upper=str(U),exact=L==U))
            values.append((L,U))
        need(all(x[0]<=y[1] for x,y in zip(values,values[1:])),"fee_monotone");price.cache_clear()
    clear()
    need(seen==set(old)==set(p65)==set(one)==set(base) and count["groups"]==report["group_cases"]==36 and count["cases"]==report["fee_cases"]==count["exact_cases"]==report["exact_cases"]==count["equal_r66_cases"]==108 and count["bounded_cases"]==report["bounded_cases"]==0 and count["pricing_rounds"]==report["pricing_rounds"]==165 and count["joint_dual_checks"]==report["joint_dual_checks"]==1467,"coverage")
    need(count["strict_improvement_vs_r66"]==report["strict_improvement_vs_r66"]==0 and count["strict_improvement_vs_one_step"]==report["strict_improvement_vs_one_step"]==3 and count["strict_premium_vs_r65"]==report["strict_premium_vs_r65"]==10,"outcomes")
    need(transport["certificates"]==1467 and transport["atom_inequalities"]==52812 and transport["old_failed_certificates"]==transport["nonzero_transports"]==67 and transport["old_failed_atoms"]==750 and transport["folded_violations"]==transport["transported_violations"]==0 and transport["first_old_failure"] is not None,"transport_regression_coverage")
    return dict(**count,dual_transport=transport,fee_summary=feesummary,results=results,gluing_scan=scan,r65_global_lifts=12,global_atom_count_per_objective=36,independent_marginal_constraint_count=7,coupling_scope=SCOPE,continuous_joint_duals=True,shared_second_stage_potential_signals=True,**ref.SCOPE,**ref.FLAGS)
R1_RUN=49408579542
R1_HEAD="509b611bc72cd97fdb14dec6ce564b5760aa460d"
R1_RUNNER="GitHub Actions 1000449776"
R1_BOOT="cd3056f2-0023-4071-97e6-dcd7c6292053"
R1_ZIP="79cc0ecbeee05d6c17449efbcb131ef71c00ce1e5db4821ee4f1afc1445c4a3d"
R1_D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r67-global-coupling-descent-independent-49408579542-1"
R1_SRC="research/minimal_core/integration/r66_r17_r67_global_coupling_descent_independent.py"
R1_WF=".github/workflows/central-core-native-r66-r17-r67-global-coupling-descent-independent.yml"
R1_SRC_BLOB="0d5ad55c9022b6f0600278c8814c965d715b0d4d"
R1_WF_BLOB="4c3497f2db11acd8d7ef0b3a4b95546db5036add"
REG="r67-global-r1-regression.json"
def regression(archive,out):
    z=driver();a66,d66,a65,d65,o,old,y,x,a,d,ref,c=z.deps()
    fp=R1_D.with_name(R1_D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="bf7c925a37018c16ec530d8a040bcd0972a6732c" and blob(ap.read_bytes())=="504cb44c52817c71f579018a00f2b039dd36fff9" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49408579542-zip-audit.json"),"r1_receipts")
    need(fr["status"]=="R67_GLOBAL_INDEPENDENT_FAILURE" and fr["steps"]==dict(PERSIST="failure",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(R1_RUN) and fr["tested_head"]==R1_HEAD and fr["runner"]==R1_RUNNER and fr["artifact_id"]=="16817222951" and fr["artifact_digest"]==R1_ZIP and fr["evidence_commit"]=="dacdda474a7f6e2b8eb0d74858176df769873d5e" and fr["evidence_tree"]=="b283de5b088feac969f757767f180911f4534591" and fr["independent_result_sha256"] is None and fr["independent_runner_certified"] is False,"r1_final")
    need(all(fr[k]==val for k,val in ref.FLAGS.items()) and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==R1_ZIP and aa["exact_member_count"]==400 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"r1_audit")
    api=read(out/"49408579542-run.json");need(api["id"]==R1_RUN and api["head_sha"]==R1_HEAD and api["status"]=="completed" and api["conclusion"]=="failure","r1_run")
    need(archive.stat().st_size==6630319 and sha(archive.read_bytes())==R1_ZIP,"r1_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==400 and f.testzip() is None and blob(pb)=="94dda5828858ecc3caac7ccbfcde8d6bb585d57e" and pb==(R1_D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"r1_members")
        want=dict.fromkeys(z.steps(a66,d66,a65,d65),"success");want["R67_INDEPENDENT"]="failure"
        need(pre["status"]=="R67_GLOBAL_INDEPENDENT_PREUPLOAD_FAILURE" and pre["steps"]==want and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and "r67-global-independent-result.json" not in names,"r1_preupload")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(R1_D/n).read_bytes(),"r1_member:"+n)
        for path,pin in ((R1_SRC,R1_SRC_BLOB),(R1_WF,R1_WF_BLOB)):
            data=f.read(Path(path).name);need(blob(data)==pin and data==(REPO/path).read_bytes(),"r1_source")
        old_src=f.read(Path(R1_SRC).name).decode()
        need('loss=tuple(atom_payoff(P,r,a) for a in J)' in old_src and 'for a,z in zip(J,loss,strict=True)),"global_dual_feasible")' in old_src,"r1_predicate")
        plan=json.loads(f.read("r51-frozen-plan.json"))
        need(plan["identity"]==dict(boot=R1_BOOT,runner=R1_RUNNER) and plan["run_id"]==R1_RUN,"r1_identity")
        for n,h in (("r67-global-normal.json",REPORT),("r67-global-optimized.json",REPORT),("r67-global-certificate-audit.json",CERT),("r66-coupling-normal.json",z.REPORT)):
            need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"r1_frozen:"+n)
        for n in z.ORDER:need(f.read(n)==(out/n).read_bytes(),"r1_input:"+n)
    # Bind the historical failure. The actual exact predicate regression is
    # computed on every atom in derive(), not assumed from this receipt.
    put(out/REG,dict(status="R67_R1_FAILED_ARCHIVE_BOUND",failed_run=R1_RUN,failed_head=R1_HEAD,failed_runner=R1_RUNNER,failed_boot=R1_BOOT,failed_archive_sha256=R1_ZIP,failed_receipt_blob="bf7c925a37018c16ec530d8a040bcd0972a6732c",frozen_report_sha256=REPORT,source_blob=R1_SRC_BLOB,old_predicate_bound=True,archive_members=400,**ref.FLAGS))

def compare(archive,out):
    z=driver();a66,d66,a65,d65,o,old,y,x,a,d,ref,c=z.deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49405054836-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R67_GLOBAL_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16815967458" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="73ccbe66f64b840ed55d7850ad5e17cde4f28461" and fr["evidence_tree"]=="405aa81f97ddb01acc9341bc135173f83f35e4b5" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False,"sandbox_final")
    need(all(fr[k]==val for k,val in ref.FLAGS.items()) and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==ZIP and aa["exact_member_count"]==395 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip_audit")
    api=read(out/"49405054836-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    need(archive.stat().st_size==6598018 and sha(archive.read_bytes())==ZIP,"sandbox_zip")
    order=("r67-global-normal.json",)+z.ORDER
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==395 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        need(pre["status"]=="R67_GLOBAL_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(z.steps(a66,d66,a65,d65),"success") and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")),"preupload")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        fixed=dict(o.fixed_files(old,y,x,d),**{"r65-normal.json":d66.REPORT,"r65-optimized.json":d66.REPORT,"r65-certificate-audit.json":d66.CERT,"r66-coupling-normal.json":z.REPORT,"r66-coupling-optimized.json":z.REPORT,"r66-coupling-certificate-audit.json":z.CERT,"r66-coupling-r1-regression.json":z.REG,"r67-global-normal.json":REPORT,"r67-global-optimized.json":REPORT,"r67-global-certificate-audit.json":CERT})
        for n,h in fixed.items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fixed:"+n)
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=BOOT,runner=RUNNER) and plan["run_id"]==RUN,"sandbox_identity")
        frozen=[json.loads(f.read(n)) for n in order]
    current=[read(out/n) for n in order];need(frozen==current,"fixed_inputs")
    reg=read(out/REG);need(reg["status"]=="R67_R1_FAILED_ARCHIVE_BOUND" and reg["failed_archive_sha256"]==R1_ZIP and reg["frozen_report_sha256"]==REPORT and reg["old_predicate_bound"] is True,"r1_regression")
    result=derive(*current,a66,a65,a,ref,c)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();plan=read(out/"r51-frozen-plan.json")
    need(run not in (RUN,R1_RUN) and runner not in (RUNNER,R1_RUNNER) and boot not in (BOOT,R1_BOOT) and plan["identity"]==dict(boot=boot,runner=runner) and plan["run_id"]==run,"distinct_runner")
    put(out/"r67-global-independent-result.json",dict(status="R67_INDEPENDENT_GLOBAL_COUPLING_PASS",sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,run_id=run,runner=runner,boot=boot,report_sha256=REPORT,sandbox_zip_sha256=ZIP,prior_git_archives_reaudited=65,raw_failure_artifacts=1,archived_fresh_inputs_equal=True,r1_regression_sha256=sha((out/REG).read_bytes()),r1_failed_run=R1_RUN,independent_derivation=result,current_main_certified=False,**ref.SCOPE,**ref.FLAGS))
def valid(r,ref,sc):
    need(r["status"]=="R67_INDEPENDENT_GLOBAL_COUPLING_PASS" and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(sc["run_id"])!=RUN and r["runner"]==sc["runner"]!=RUNNER and r["boot"]!=BOOT and r["report_sha256"]==REPORT and r["sandbox_zip_sha256"]==ZIP and r["prior_git_archives_reaudited"]==65 and r["raw_failure_artifacts"]==1 and r["archived_fresh_inputs_equal"] is True and r["current_main_certified"] is False,"identity")
    need(r["r1_failed_run"]==R1_RUN and len(r["r1_regression_sha256"])==64 and r["run_id"]!=R1_RUN and r["runner"]!=R1_RUNNER and r["boot"]!=R1_BOOT,"r1_result_binding")
    flags(ref,r);s=r["independent_derivation"];flags(ref,s)
    t=s["dual_transport"];need(t["certificates"]==1467 and t["atom_inequalities"]==52812 and t["old_failed_certificates"]==t["nonzero_transports"]==67 and t["old_failed_atoms"]==750 and t["folded_violations"]==t["transported_violations"]==0 and t["first_old_failure"] is not None,"transport_coverage")
    need(s["groups"]==36 and s["cases"]==s["exact_cases"]==s["equal_r66_cases"]==108 and s["bounded_cases"]==s["strict_improvement_vs_r66"]==0 and s["pricing_rounds"]==165 and s["joint_dual_checks"]==1467 and s["pricing_nodes"]>0 and s["strict_improvement_vs_one_step"]==3 and s["strict_premium_vs_r65"]==10 and s["r65_global_lifts"]==12 and s["global_atom_count_per_objective"]==36 and s["independent_marginal_constraint_count"]==7 and s["coupling_scope"]==SCOPE and s["continuous_joint_duals"] is True and s["shared_second_stage_potential_signals"] is True,"coverage")
    need(s["gluing_scan"]==dict(local_row_occurrences=1367,certified_nonextendible_occurrences=26,not_classified_by_this_test=1341,constructed_obstructions=3,pointwise_cycle_cases=16,absence_is_not_extendibility=True),"gluing_coverage")
    need(len(s["results"])==len({(x["budget"],x["prior_id"],x["fee"]) for x in s["results"]})==108 and all(F(x["r65"])<=F(x["lower"])==F(x["upper"])==F(x["r66"])<=F(x["r63"]) and x["exact"] is True for x in s["results"]),"bounds")
def preupload(out):
    z=driver();a66,d66,a65,d65,o,old,y,x,a,d,ref,c=z.deps();st={k:os.environ[k] for k in steps(z,a66,d66,a65,d65)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        r=read(out/"r67-global-independent-result.json");valid(r,ref,dict(run_id=os.environ["GITHUB_RUN_ID"],runner=os.environ["RUNNER_NAME"]))
        need(r["r1_regression_sha256"]==sha((out/REG).read_bytes()),"regression_digest")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R67_GLOBAL_INDEPENDENT_PREUPLOAD_PASS" if ok else "R67_GLOBAL_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,aa,st,sc,z,a66,d66,a65,d65,ref):
    need(pre["status"]=="R67_GLOBAL_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(z,a66,d66,a65,d65),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN and pre["independent_runner_certified"] is False and pre["current_main_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r67-global-independent-result.json"]==sha(rb) and pre["files"]["r67-global-normal.json"]==pre["files"]["r67-global-optimized.json"]==REPORT and pre["files"]["r67-global-certificate-audit.json"]==CERT,"binding")
    r=json.loads(rb);valid(r,ref,sc)
    need(pre["files"][REG]==r["r1_regression_sha256"],"regression_digest")
def final(f):
    z=driver();a66,d66,a65,d65,o,old,y,x,a,d,ref,c=z.deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r67-global-independent-result.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,sc,z,a66,d66,a65,d65,ref)
        for n,h0 in pre["files"].items():need(sha((p/n).read_bytes())==h0,"persisted:"+n)
        for b0,a0,s0 in ((rb+b" ",aa,sc),(rb,dict(aa,git_subtree="0"*40),sc),(rb,dict(aa,zip_sha256="0"*64),sc),(rb,aa,dict(sc,observed_main="0"*40))):
            try:final_gate(pre,b0,a0,st,s0,z,a66,d66,a65,d65,ref)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R67_GLOBAL_INDEPENDENT_PASS" if ok else "R67_GLOBAL_INDEPENDENT_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,independent_result_sha256=h if ok else None,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("regression","compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
