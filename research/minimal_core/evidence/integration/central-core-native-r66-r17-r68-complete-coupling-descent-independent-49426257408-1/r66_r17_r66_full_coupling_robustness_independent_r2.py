"""R66 independent R2: source-qualified column identity repair and full-policy certification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent trajectory loss reconstruction, absolute mass Bellman,
direct finite-game and continuous transportation primal/dual inequalities.
No R66 runtime transport search, profile converter, simplex or Bellman used
by the independent derivation. Fixed synthetic two-query scope only.
"""
import hashlib,importlib.util,itertools,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r66-full-coupling-robustness-49392647392-1"
RUN=49392647392;HEAD="7cc0094be72186f6b2690e98f2f613d443fac36a";RUNNER="GitHub Actions 1000449767";BOOT="84d029bb-b3b1-47c8-afc3-df6d443ce3dc"
ZIP="06d8ec7eaaddd9319c126057395d0bde955ea2807509c1c904b8a2e9437eec63"
PRE="0d838fa2443f33e59828e0b43743f12695fa323c";FINAL="6db6334e2352b76d77b99e4138efbde4cd088b40";AUDIT="6e828b2577479c4495b90f48c8a35558f73c505b"
REPORT="c32631ae747950fc9932e16796d310f1dd168fc2046d204b2f001c09dce5db33";CERT="bfd6422b231b8e422e032701725437dbc2091d021e205f51deb4cc5f5060f28d"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
A=("ERASURE","NOISY");PAIRS=tuple(itertools.product(A,repeat=2))
K={"ERASURE":((2,0,0,6),(0,2,0,6),(0,0,2,6)),"NOISY":((6,1,1),(1,6,1),(1,1,6))}
MULT={"ERASURE":1,"NOISY":2};FEES=(F(),F(1,1024),F(1,64))
SCOPE="ALL_MARGINAL_PRESERVING_ORDERED_PAIR_COUPLINGS_HORIZON_TWO_FIXED_EX_ANTE_BEFORE_ROOT_RANDOMIZATION"
def need(ok,label):
    if not ok:raise ValueError("R66-independent:"+label)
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
    p=REPO/"research/minimal_core/integration/r66_r17_r66_full_coupling_robustness.py"
    need(blob(p.read_bytes())=="81ba2b82a44cda46da27201588ba6dc5e0cacd1d","driver_pin")
    s=importlib.util.spec_from_file_location("r66_coupling_fixed_driver",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def steps(z,a65,d65):return z.steps(a65,d65)+("R66_R1_REAUDIT","R66_INDEPENDENT",)
def flags(ref,x):need(all(x[k]==a for k,a in ref.FLAGS.items()) and all(x[k]==a for k,a in ref.SCOPE.items()),"scope")

def column_key(x):
    need(x["source"] in ("R65","R66") and isinstance(x["id"],str) and bool(x["id"]),"column_identity")
    return x["source"],x["id"]
def columns_unique(columns):return len({column_key(x) for x in columns})==len(columns)

def scenario(x):
    r=x["objective"];T=tuple(v(t) for t in x["tables"])
    need(r in range(3) and len(T)==4,"scenario")
    for (q,z),t in zip(PAIRS,T,strict=True):
        a,b=K[q][r],K[z][r];m,n=len(a),len(b)
        need(len(t)==m*n and min(t)>=0,"coupling_shape")
        need(tuple(sum(t[i*n+j] for j in range(n)) for i in range(m))==tuple(F(x,8) for x in a),"row_marginal")
        need(tuple(sum(t[i*n+j] for i in range(m)) for j in range(n))==tuple(F(x,8) for x in b),"column_marginal")
    return r,T
def encode(s):return dict(objective=s[0],tables=[ss(t) for t in s[1]])
def seeds(a65):
    out=[];full=[]
    for k,(_,r) in enumerate(a65.S):
        s=(r,tuple(tuple(a65.prob(((q,i),(z,j)),k) for i in range(len(K[q][r])) for j in range(len(K[z][r]))) for q,z in PAIRS))
        need(scenario(encode(s))==s,"r65_seed")
        full.append(s)
        if s not in out:out.append(s)
    return out,full

def prob(h,s):
    r,T=s
    if not h:return F(1)
    q,i=h[0]
    if len(h)==1:return F(K[q][r][i],8)
    need(len(h)==2,"horizon")
    z,j=h[1];return T[PAIRS.index((q,z))][i*len(K[z][r])+j]

def trajectory(tree,fee,success,price):
    """Each terminal loss and acquisition fee is attached to its actual
    observed history, never to a hidden model or future counterfactual."""
    P=[{} for _ in range(3)]
    def add(r,h,x):P[r][h]=P[r].get(h,F())+x
    def walk(t,h):
        action=t["action"]
        if action=="STOP":
            p=t["terminal"];w=v(p["weights"]);d=v(p["regrets"])
            need(len(w)==len(d)==3 and simplex(w) and min(d)>=0 and dot(w,d)==F(p["weighted_regret"]) and p["conditional_success"]==success and p["execution_permission"] is False,"terminal")
            need(price(w)==p,"independent_leaf_price")
            for r in range(3):add(r,h,d[r])
            return
        need(action in A and len(h)<2 and [b["signal"] for b in t["branches"]]==list(range(len(K[action][0]))),"policy_tree")
        for r in range(3):add(r,h,fee*MULT[action])
        for b in t["branches"]:walk(b["tree"],h+((action,b["signal"]),))
    walk(tree,())
    return tuple(P)
def constant(d):return tuple({():x} for x in d)
def value(p,s):return sum(x*prob(h,s) for h,x in p[s[0]].items())
def mix(P,mu):
    need(len(P)==len(mu) and simplex(mu),"mix")
    M=[{} for _ in range(3)]
    for p,z in zip(P,mu,strict=True):
        for r in range(3):
            for h,x in p[r].items():M[r][h]=M[r].get(h,F())+z*x
    return tuple(M)

def continuous_upper(P,offers):
    """A feasible dual plus equality at the feasible witness proves maximum
    over all real-valued couplings, not just the integer search catalogue."""
    need(len(offers)==3,"response_count")
    vals=[]
    for r,o in enumerate(offers):
        s=scenario(o["scenario"]);need(s[0]==r and len(o["transport_duals"])==4,"response_scope")
        b=sum(x*prob(h,s) for h,x in P[r].items() if len(h)<2)
        for k,((q,z),d) in enumerate(zip(PAIRS,o["transport_duals"],strict=True)):
            a,c=K[q][r],K[z][r];m,n=len(a),len(c)
            u,w=v(d["row_dual"]),v(d["column_dual"])
            C=tuple(P[r].get(((q,i),(z,j)),F()) for i in range(m) for j in range(n))
            need(len(u)==m and len(w)==n and all(u[i]+w[j]>=C[i*n+j] for i in range(m) for j in range(n)),"continuous_dual_feasible")
            val=dot(C,s[1][k])
            need(val==F(d["value"])==sum(F(x,8)*y for x,y in zip(a,u,strict=True))+sum(F(x,8)*y for x,y in zip(c,w,strict=True)),"continuous_dual_equality")
            b+=val
        need(b==F(o["value"])==value(P,s),"response_value")
        vals.append(b)
    return max(vals)

def bellman(rows,w,fee,price):
    """Independent scalar lower bound on the entire admissible policy class."""
    need(len(w)==len(rows) and simplex(w),"dual")
    nodes=0
    @lru_cache(None)
    def opt(h):
        nonlocal nodes
        nodes+=1;mass=[F(),F(),F()]
        for s,z in zip(rows,w,strict=True):mass[s[0]]+=z*prob(h,s)
        total=sum(mass)
        if not total:return F()
        stop=total*F(price(tuple(x/total for x in mass))["weighted_regret"])
        if len(h)==2:return stop
        return min([stop]+[total*fee*MULT[q]+sum(opt(h+((q,j),)) for j in range(len(K[q][0]))) for q in A])
    return opt(()),nodes

def game_certificate(ds,w,mu,E,t):
    need(len(ds)==len(mu) and all(len(d)==len(w) for d in ds) and simplex(w) and simplex(mu),"game_feasible")
    need(E==tuple(sum(z*d[i] for z,d in zip(mu,ds,strict=True)) for i in range(len(w))),"primal_vector")
    need(max(E)==dot(w,E)==t and min(dot(w,d) for d in ds)==t,"game_duality")

def derive(report,r65,r63,r62,r60,r58,p57,g,a65,a,ref,c):
    for x in (report,r65,r63,r62,r60):flags(ref,x)
    need(report["status"]=="R66_FULL_PROTOCOL_PAIR_COUPLING_RESEARCH" and report["coupling_scope"]==SCOPE and report["counterfactual_global_joint_required"] is False and report["continuous_transport_duals"] is True and report["dependence_scope_not_real"] is True and report["prior_git_archives"]==60 and report["raw_failure_artifacts"]==1 and report["memory_head"]==c.JOIN and report["checkpoint_digest"]==c.CHECKPOINT and report["dispatch_decision"]=="HOLD_NO_CALIBRATED_MARGINALS_OR_AUTHORITY","report_scope")
    initial,full=seeds(a65)
    raw,clear=a.model(r60,r58,p57,g)
    known={(t["reward"],t["budget"],t["prior_id"],t["mode"]):t for t in r60["policy_results"]}
    def groups(t):return {(x["budget"],x["prior_id"]):x for x in t["groups"]}
    old,one,base=map(groups,(r65,r63,r62));seen=set();results=[]
    count=dict(groups=0,cases=0,exact_cases=0,bounded_cases=0,pricing_rounds=0,transport_dual_checks=0,pricing_nodes=0,strict_improvement_vs_one_step=0,strict_premium_vs_r65=0,r65_worst_increased=0,robust_improves_over_r65=0,one_step_embedding=0)
    feesummary={str(f):[0,0,0,0] for f in FEES}
    for row in report["groups"]:
        b,j=k=row["budget"],row["prior_id"];need(k in old and k not in seen,"group");seen.add(k);count["groups"]+=1
        prior=v(row["joint_prior"]);need(prior==v(old[k]["joint_prior"])==v(one[k]["joint_prior"]) and row["historical_deterministic_obstruction"]==old[k]["historical_deterministic_obstruction"] and row["execution_permission"] is False,"group_binding")
        success=base[k]["rounds"][0]["pricing"]["conditional_success"]
        star=tuple(F(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in ref.REWARDS)
        @lru_cache(None)
        def price(w):return raw(b,j,prior,w,star)
        values=[]
        for t,p,u,fee in zip(row["fee_cases"],old[k]["fee_cases"],one[k]["optional"],FEES,strict=True):
            need(F(t["fee"])==F(p["fee"])==F(u["fee_unit"])==fee and t["execution_permission"] is False,"fee")
            lo0=F(p["upper"]);hi0=F(u["upper"])
            need(p["exact"] is True and lo0==F(p["lower"])==F(t["r65_value"]) and hi0==F(u["lower"])==F(t["r63_value"]) and lo0<=hi0,"parent_exact")
            uc={x["id"]:x for x in u["initial_columns"]+u["added_columns"]}
            policies=[];expected=[]
            for x in p["columns"]:
                if "source_parent" in x:
                    y=uc[x["source_parent"]];need(x["id"]=="R63_"+y["id"] and v(x["regrets"])==v(y["regrets"])*4,"parent_one_step")
                    P=constant(v(y["regrets"]))
                else:P=trajectory(x["tree"],fee,success,price)
                need(tuple(value(P,s) for s in full)==v(x["regrets"]),"r65_column")
                policies.append(P);expected.append(dict(id=x["id"],source="R65"))
            nc0=len(policies);columns=t["columns"]
            need(t["initial_columns"]==nc0 and columns[:nc0]==expected and columns_unique(columns),"column_seed")
            pmu=v(p["rounds"][-1]["primal"])
            need(max(value(mix(policies,pmu),s) for s in full)==lo0,"r65_parent_value")
            worst=continuous_upper(mix(policies,pmu),t["r65_worst_certificate"])
            need(worst==F(t["r65_full_coupling_worst"])>=lo0,"r65_worst");count["transport_dual_checks"]+=12
            ids={x["id"]:i for i,x in enumerate(columns[:nc0])};omu=[F()]*nc0
            for m in u["mixture"]:omu[ids["R63_"+m["id"]]]=F(m["probability"])
            omu=tuple(omu);O=mix(policies,omu)
            need(all(all(len(h)==0 or x==0 for h,x in O[r].items()) for r in range(3)) and max(O[r].get((),F()) for r in range(3))==hi0,"one_step_embedding")
            count["one_step_embedding"]+=1
            for x in columns[nc0:]:
                need(x["source"]=="R66","new_column_scope");policies.append(trajectory(x["tree"],fee,success,price))
            R=[scenario(s) for s in t["rows"]];nr0=len(initial)
            need(t["initial_rows"]==nr0 and R[:nr0]==initial and len(R)==len(set(R)),"scenario_seed")
            nc,nr=nc0,nr0;L,U=lo0,min(hi0,worst)
            best=omu if hi0<=worst else pmu;source="R63" if hi0<=worst else "R65"
            rounds=t["rounds"];need(1<=len(rounds)<=96,"rounds")
            for i,rr in enumerate(rounds):
                need(rr["round"]==i and rr["rows"]==nr and rr["columns"]==nc,"round_shape")
                rows=R[:nr];P=policies[:nc];ds=[tuple(value(z,s) for s in rows) for z in P]
                w,mu,E=v(rr["dual"]),v(rr["primal"]),v(rr["expected"]);T=F(rr["restricted_value"])
                game_certificate(ds,w,mu,E,T)
                l,nodes=bellman(rows,w,fee,price);count["pricing_nodes"]+=nodes
                new=trajectory(rr["pricing_tree"],fee,success,price);newv=tuple(value(new,s) for s in rows)
                need(l==F(rr["pricing_value"])==dot(w,newv)<=T,"full_class_lower")
                h=continuous_upper(mix(P,mu),rr["responses"]);count["transport_dual_checks"]+=12
                need(h==F(rr["worst_value"])>=T and lo0<=T<=hi0,"full_class_upper")
                L=max(L,l)
                if h<U:U=h;best=mu;source="ROUND_"+str(i)
                need(L==F(rr["lower"])<=U==F(rr["upper"]),"bounds")
                count["pricing_rounds"]+=1
                if i+1<len(rounds):
                    need(L<U,"continued_after_exact")
                    need(rr["added_column"]==(l<T),"column_decision")
                    if l<T:
                        need(nc<len(columns) and columns[nc]==dict(id="PRICE_"+str(i),source="R66",tree=rr["pricing_tree"]) and policies[nc]==new,"column_append");nc+=1
                    add=[scenario(x["scenario"]) for x in rr["responses"] if F(x["value"])>T]
                    need(rr["added_rows"]==len(add) and R[nr:nr+len(add)]==add and (bool(add) or l<T),"row_append");nr+=len(add)
                else:need(rr["added_rows"]==0 and rr["added_column"] is False and (L==U or len(rounds)==96),"termination")
            need(nr==len(R) and nc==len(columns),"complete_catalogue")
            best=best+(F(),)*(len(columns)-len(best))
            need(best==v(t["incumbent"]) and t["incumbent_source"]==source,"incumbent")
            need(continuous_upper(mix(policies,best),t["incumbent_worst_certificate"])==U,"incumbent_upper");count["transport_dual_checks"]+=12
            need(lo0<=L==F(t["lower"])<=U==F(t["upper"])<=min(hi0,worst) and F(t["gap"])==U-L and t["exact"]==(L==U),"final_bounds")
            count["cases"]+=1;count["exact_cases"]+=int(L==U);count["bounded_cases"]+=int(L<U)
            bits=(U<hi0,L>lo0,worst>lo0,U<worst)
            for key,yes in zip(("strict_improvement_vs_one_step","strict_premium_vs_r65","r65_worst_increased","robust_improves_over_r65"),bits,strict=True):count[key]+=int(yes)
            for i,yes in enumerate(bits):feesummary[str(fee)][i]+=int(yes)
            results.append(dict(budget=b,prior_id=j,fee=str(fee),r65=str(lo0),r63=str(hi0),r65_worst=str(worst),lower=str(L),upper=str(U),exact=L==U))
            values.append((L,U))
        need(all(x[0]<=y[1] for x,y in zip(values,values[1:])),"fee_monotone");price.cache_clear()
    clear()
    need(seen==set(old)==set(one)==set(base) and count["groups"]==report["group_cases"]==36 and count["cases"]==report["fee_cases"]==count["one_step_embedding"]==108 and count["exact_cases"]==report["exact_cases"]==108 and count["bounded_cases"]==report["bounded_cases"]==0 and count["pricing_rounds"]==report["pricing_rounds"]==182 and count["transport_dual_checks"]==report["transport_dual_checks"]==4776,"coverage")
    need(count["strict_improvement_vs_one_step"]==report["strict_robust_improvement_vs_one_step"]==3 and count["strict_premium_vs_r65"]==report["strict_robustness_premium_vs_r65"]==10 and count["r65_worst_increased"]==report["r65_policy_worst_increased"]==10 and count["robust_improves_over_r65"]==report["robust_improves_over_r65_policy"]==10,"outcomes")
    return dict(**count,fee_summary=feesummary,results=results,coupling_scope=SCOPE,continuous_transport_duals=True,counterfactual_global_joint_required=False,**ref.SCOPE,**ref.FLAGS)

R1_RUN=49396074027
R1_HEAD="ebe65d8eec4d90723db645e10a9f1978ba137865"
R1_RUNNER="GitHub Actions 1000449768"
R1_BOOT="2ac762a8-4cca-443a-8a50-72beb1d10772"
R1_ZIP="35e2b4136ebf1234066f4bfde7685cd69630f4223fa9aebbd6f384dc63ab36c9"
R1_D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r66-full-coupling-robustness-independent-49396074027-1"
R1_SRC="research/minimal_core/integration/r66_r17_r66_full_coupling_robustness_independent.py"
R1_WF=".github/workflows/central-core-native-r66-r17-r66-full-coupling-robustness-independent.yml"
R1_SRC_BLOB="6cc062cb85cac22a9fc32868f57d0e397bdd7543"
R1_WF_BLOB="66c1efdd339c2ca89275fb821786b9253ceadc7a"
REG="r66-coupling-r1-regression.json"

def regression(archive,out):
    """Reaudit the retained failure; reproduce the old predicate on frozen
    columns, require the source-qualified injection and retain every collision.
    No report, policy tree, loss, or numerical certificate is changed."""
    z=driver();a65,d65,o,old,y,x,a,d,ref,c=z.deps()
    fp=R1_D.with_name(R1_D.name+"-final-audit")/"receipt.json"
    ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="95eaa1a8e780529837621d2c43ae56b1edd446d7" and blob(ap.read_bytes())=="3ae7306908f8b072694d221b150fdec89ffeba81" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49396074027-zip-audit.json"),"r1_receipts")
    need(fr["status"]=="R66_COUPLING_INDEPENDENT_FAILURE" and fr["steps"]==dict(PERSIST="failure",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(R1_RUN) and fr["tested_head"]==R1_HEAD and fr["runner"]==R1_RUNNER and fr["artifact_id"]=="16812396444" and fr["artifact_digest"]==R1_ZIP and fr["evidence_commit"]=="b6d66568a0ab92c076f2721f3944ed85d39cec01" and fr["evidence_tree"]=="4368f814e2d3c8ca4209c38249c8850acc4f429b" and fr["independent_result_sha256"] is None and fr["independent_runner_certified"] is False,"r1_final")
    need(all(fr[k]==v for k,v in ref.FLAGS.items()) and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==R1_ZIP and aa["exact_member_count"]==378 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"r1_zip_audit")
    api=read(out/"49396074027-run.json")
    need(api["id"]==R1_RUN and api["head_sha"]==R1_HEAD and api["status"]=="completed" and api["conclusion"]=="failure","r1_run")
    need(archive.stat().st_size==5728434 and sha(archive.read_bytes())==R1_ZIP,"r1_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==378 and f.testzip() is None and blob(pb)=="36dcde7cd35c1800c4c8ff6bb294fa4ed6196224" and pb==(R1_D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"r1_members")
        want=dict.fromkeys(z.steps(a65,d65),"success");want["R66_INDEPENDENT"]="failure"
        need(pre["status"]=="R66_COUPLING_INDEPENDENT_PREUPLOAD_FAILURE" and pre["steps"]==want and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and "r66-coupling-independent-result.json" not in names,"r1_preupload")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(R1_D/n).read_bytes(),"r1_member:"+n)
        for path,pin in ((R1_SRC,R1_SRC_BLOB),(R1_WF,R1_WF_BLOB)):
            data=f.read(Path(path).name);need(blob(data)==pin and data==(REPO/path).read_bytes(),"r1_source")
        old_src=f.read(Path(R1_SRC).name).decode()
        need('len({x["id"] for x in columns})==len(columns),"column_seed")' in old_src,"r1_predicate")
        plan=json.loads(f.read("r51-frozen-plan.json"))
        need(plan["identity"]==dict(boot=R1_BOOT,runner=R1_RUNNER) and plan["run_id"]==R1_RUN,"r1_identity")
        for n,h in (("r66-coupling-normal.json",REPORT),("r66-coupling-optimized.json",REPORT),("r66-coupling-certificate-audit.json",CERT),("r65-normal.json",z.REPORT)):
            need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"r1_frozen:"+n)
        frozen=json.loads(f.read("r66-coupling-normal.json"));parent=json.loads(f.read("r65-normal.json"))
    parent_groups={(g["budget"],g["prior_id"]):g for g in parent["groups"]}
    collisions=[];cases=0
    for g in frozen["groups"]:
        p=parent_groups[g["budget"],g["prior_id"]]
        for t,u in zip(g["fee_cases"],p["fee_cases"],strict=True):
            cases+=1;columns=t["columns"];expected=[dict(id=x["id"],source="R65") for x in u["columns"]]
            need(t["initial_columns"]==len(expected) and columns[:len(expected)]==expected,"parent_prefix")
            need(columns_unique(columns),"typed_collision")
            need(not columns_unique(columns+[columns[0]]),"same_source_duplicate_refusal")
            ids={x["id"] for x in columns}
            if len(ids)!=len(columns):
                dup=[]
                for k in sorted(ids):
                    entries=[dict(index=i,source=x["source"]) for i,x in enumerate(columns) if x["id"]==k]
                    if len(entries)>1:
                        need(len(entries)==2 and {x["source"] for x in entries}=={"R65","R66"},"collision_scope")
                        dup.append(dict(id=k,entries=entries))
                collisions.append(dict(budget=g["budget"],prior_id=g["prior_id"],fee=t["fee"],collisions=dup))
    need(cases==108 and len(collisions)==3 and sum(len(x["collisions"]) for x in collisions)==10,"regression_coverage")
    put(out/REG,dict(status="R66_R1_COLUMN_IDENTITY_FAILURE_REPRODUCED",failed_run=R1_RUN,failed_head=R1_HEAD,failed_runner=R1_RUNNER,failed_boot=R1_BOOT,failed_archive_sha256=R1_ZIP,failed_receipt_blob="95eaa1a8e780529837621d2c43ae56b1edd446d7",frozen_report_sha256=REPORT,cases=cases,old_predicate_rejections=3,cross_source_collisions=10,source_qualified_passes=108,same_source_duplicate_refusals=108,collisions=collisions,**ref.FLAGS))

def compare(archive,out):
    z=driver();a65,d65,o,old,y,x,a,d,ref,c=z.deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49392647392-zip-audit.json"),"sandbox_receipts")
    need(fr["status"]=="R66_COUPLING_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16808014723" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="76bb693ea235bd6b1f72db6e70a46117b442397c" and fr["evidence_tree"]=="96fe18dd319af2e5a1ba43246d91f13e2348ef19" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False,"sandbox_final")
    need(all(fr[k]==val for k,val in ref.FLAGS.items()) and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["git_commit"]==fr["evidence_commit"] and aa["git_subtree"]==fr["evidence_tree"] and aa["zip_sha256"]==ZIP and aa["exact_member_count"]==373 and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"sandbox_zip_audit")
    api=read(out/"49392647392-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    need(archive.stat().st_size==5697871 and sha(archive.read_bytes())==ZIP,"sandbox_zip")
    order=("r66-coupling-normal.json",)+z.ORDER
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==373 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        need(pre["status"]=="R66_COUPLING_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(z.steps(a65,d65),"success") and all(pre[k]==fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main")),"preupload")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        fixed=dict(o.fixed_files(old,y,x,d),**{"r65-normal.json":z.REPORT,"r65-optimized.json":z.REPORT,"r65-certificate-audit.json":z.CERT,"r66-coupling-normal.json":REPORT,"r66-coupling-optimized.json":REPORT,"r66-coupling-certificate-audit.json":CERT})
        for n,h in fixed.items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fixed:"+n)
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=BOOT,runner=RUNNER) and plan["run_id"]==RUN,"sandbox_identity")
        frozen=[json.loads(f.read(n)) for n in order]
    current=[read(out/n) for n in order];need(frozen==current,"fixed_inputs")
    reg=read(out/REG);need(reg["status"]=="R66_R1_COLUMN_IDENTITY_FAILURE_REPRODUCED" and reg["failed_archive_sha256"]==R1_ZIP and reg["frozen_report_sha256"]==REPORT and reg["source_qualified_passes"]==108 and reg["same_source_duplicate_refusals"]==108,"r1_regression")
    result=derive(*current,a65,a,ref,c)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();plan=read(out/"r51-frozen-plan.json")
    need(run not in (RUN,R1_RUN) and runner not in (RUNNER,R1_RUNNER) and boot not in (BOOT,R1_BOOT) and plan["identity"]==dict(boot=boot,runner=runner) and plan["run_id"]==run,"distinct_runner")
    put(out/"r66-coupling-independent-result.json",dict(status="R66_INDEPENDENT_FULL_COUPLING_PASS",sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,run_id=run,runner=runner,boot=boot,report_sha256=REPORT,sandbox_zip_sha256=ZIP,prior_git_archives_reaudited=62,raw_failure_artifacts=1,archived_fresh_inputs_equal=True,r1_regression_sha256=sha((out/REG).read_bytes()),r1_failed_run=R1_RUN,r1_cross_source_collisions=10,r1_old_predicate_rejections=3,independent_derivation=result,current_main_certified=False,**ref.SCOPE,**ref.FLAGS))

def valid(r,ref,sc):
    need(r["status"]=="R66_INDEPENDENT_FULL_COUPLING_PASS" and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(sc["run_id"])!=RUN and r["runner"]==sc["runner"]!=RUNNER and r["boot"]!=BOOT and r["report_sha256"]==REPORT and r["sandbox_zip_sha256"]==ZIP and r["prior_git_archives_reaudited"]==62 and r["raw_failure_artifacts"]==1 and r["archived_fresh_inputs_equal"] is True and r["current_main_certified"] is False,"identity")
    need(r["r1_failed_run"]==R1_RUN and r["r1_cross_source_collisions"]==10 and r["r1_old_predicate_rejections"]==3 and len(r["r1_regression_sha256"])==64 and r["run_id"]!=R1_RUN and r["runner"]!=R1_RUNNER and r["boot"]!=R1_BOOT,"r1_result_binding")
    flags(ref,r);s=r["independent_derivation"];flags(ref,s)
    need(s["groups"]==36 and s["cases"]==s["exact_cases"]==s["one_step_embedding"]==108 and s["bounded_cases"]==0 and s["pricing_rounds"]==182 and s["transport_dual_checks"]==4776 and s["pricing_nodes"]>0 and s["strict_improvement_vs_one_step"]==3 and s["strict_premium_vs_r65"]==s["r65_worst_increased"]==s["robust_improves_over_r65"]==10 and s["coupling_scope"]==SCOPE and s["continuous_transport_duals"] is True and s["counterfactual_global_joint_required"] is False,"coverage")
    need(len(s["results"])==len({(x["budget"],x["prior_id"],x["fee"]) for x in s["results"]})==108 and all(F(x["r65"])<=F(x["lower"])==F(x["upper"])<=min(F(x["r63"]),F(x["r65_worst"])) and x["exact"] is True for x in s["results"]),"bounds")
def preupload(out):
    z=driver();a65,d65,o,old,y,x,a,d,ref,c=z.deps();st={k:os.environ[k] for k in steps(z,a65,d65)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        r=read(out/"r66-coupling-independent-result.json");valid(r,ref,dict(run_id=os.environ["GITHUB_RUN_ID"],runner=os.environ["RUNNER_NAME"]))
        need(r["r1_regression_sha256"]==sha((out/REG).read_bytes()),"regression_digest")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R66_COUPLING_INDEPENDENT_PREUPLOAD_PASS" if ok else "R66_COUPLING_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,aa,st,sc,z,a65,d65,ref):
    need(pre["status"]=="R66_COUPLING_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(z,a65,d65),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
    need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN and pre["independent_runner_certified"] is False and pre["current_main_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r66-coupling-independent-result.json"]==sha(rb) and pre["files"]["r66-coupling-normal.json"]==pre["files"]["r66-coupling-optimized.json"]==REPORT and pre["files"]["r66-coupling-certificate-audit.json"]==CERT,"binding")
    r=json.loads(rb);valid(r,ref,sc)
    need(pre["files"][REG]==r["r1_regression_sha256"],"regression_digest")
def final(f):
    z=driver();a65,d65,o,old,y,x,a,d,ref,c=z.deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r66-coupling-independent-result.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,sc,z,a65,d65,ref)
        for n,h0 in pre["files"].items():need(sha((p/n).read_bytes())==h0,"persisted:"+n)
        for b0,a0,s0 in ((rb+b" ",aa,sc),(rb,dict(aa,git_subtree="0"*40),sc),(rb,dict(aa,zip_sha256="0"*64),sc),(rb,aa,dict(sc,observed_main="0"*40))):
            try:final_gate(pre,b0,a0,st,s0,z,a65,d65,ref)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R66_COUPLING_INDEPENDENT_PASS" if ok else "R66_COUPLING_INDEPENDENT_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,independent_result_sha256=h if ok else None,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("regression","compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
