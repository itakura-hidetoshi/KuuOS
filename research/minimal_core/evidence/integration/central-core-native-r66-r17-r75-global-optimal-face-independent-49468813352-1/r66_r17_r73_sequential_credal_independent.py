"""R73 independent credal and conditional minimax verification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Reuse pinned R72 scalar verifier and R73 archive-binding only.
No R73 core import or optimizer reuse. Exact rational calculations.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from itertools import combinations,product
from collections import Counter
ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
HEAD="961e230315941445f1eaa7f45fcf28d4e1f669a3"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r73-sequential-credal-49460840298-1"
ZIP="1d8a59c3b9639ca70f90aad9a072a9a18e7715acc639c2a276bece884cda5a97"
MAN="ad67249d57aa866665abb55a41bfeed133248790c7fff8042b7269c5159cb578"
PARENT_MAN="5d2378f9df01ecbecbad1b2a05e4d8d6f3ae29c7606b001990f395cfa3add5ef"
PARENT_IR="0d23098ee4c386f052b2ecf1f06b8d11c5d4e8d33f69bcfd37972ca904fe73eb"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
EXPECTED=dict(cases=24,prior_cases=72,conditions=648,conditional_local_certificates=11340,conditioned_parent_branches=1580,conditions_with_strict_local_reoptimization=138,first_positive_histories=1260,first_zero_histories=2268,model_hypothesis_product_obstructions=1350,multiple_possible_review_labels=456,no_uniform_review_label=183,nondegenerate_obstruction_intervals=1149,one_model_zero_histories=4812,parent_rectangular_exposure_strict=232,second_union_histories=7800,second_zero_both_histories=56136,strict_local_reoptimization_branches=238,strict_rectangularization_gap=221,strict_reoptimized_fixed_model_loss=145)
def ck(ok,s):
    if not ok:raise ValueError("R73-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def v(a):return tuple(map(F,a))
def ss(a):return list(map(str,a))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F(0))
def load(path,pin,name):
    p=ROOT/path;ck(blob(p.read_bytes())==pin,"source pin:"+path)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def binder():return load("research/minimal_core/integration/r66_r17_r73_sequential_credal.py","df9e9e2fa0c8dbb8fa4015affe24df0a2668e25d","r73_archive_only")
def verifier():return load("research/minimal_core/integration/r66_r17_r72_dependence_robust_obstruction_bayes_independent.py","c1391941d37b0770c1f441b1abc4e27a4c649d05","r72_fixed_verifier")
def flags(x):
    for k,w in FLAGS.items():ck(x[k] is w,"authority:"+k)
def archive(out,z):
    p=D/"receipt.json";f=D.with_name(D.name+"-final-audit");fp=f/"receipt.json";pre=rd(p);fr=rd(fp)
    ck(blob(p.read_bytes())=="0b93a49015efd8b4543381008267fcde17efe45b" and blob(fp.read_bytes())=="5fbd9fbba16b484aff763e5217fb54f4081a1cd8","receipt pins")
    for r in (pre,fr):
        flags(r);ck(r["tested_head"]==HEAD and r["observed_main"]==MAIN and r["run_id"]=="49460840298" and r["runner"]=="GitHub Actions 1000449852" and r["independent_runner_certified"] is False,"parent scope")
    ck(pre["status"]=="R73_SANDBOX_PREUPLOAD_PASS" and fr["status"]=="R73_SANDBOX_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"parent stages")
    ck(fr["artifact_id"]=="16842620932" and fr["artifact_digest"]==ZIP and fr["result_sha256"]==MAN and fr["evidence_commit"]=="7d09d538d7080e00ad93e7c737b7aa0aa6f739e3" and fr["evidence_tree"]=="7aa034af03cec92f656726ac2f28be3eb5d55462","parent archive")
    aa=rd(out/"r73-sandbox-zip-audit.json")
    ck(aa==rd(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["exact_member_count"]==80 and aa["zip_sha256"]==ZIP and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh ZIP audit")
    run=rd(out/"49460840298-run.json");jobs=rd(out/"49460840298-jobs.json")["jobs"]
    ck(run["id"]==49460840298 and run["head_sha"]==HEAD and run["status"]=="completed" and run["conclusion"]=="success" and len(jobs)==1 and jobs[0]["id"]==152257215066 and jobs[0]["runner_id"]==1000449852 and jobs[0]["conclusion"]=="success","CI")
    ck(z.stat().st_size==1694007 and sha(z.read_bytes())==ZIP,"ZIP bytes")
    now=rd(out/"r72-runner-identity.json")
    with zipfile.ZipFile(z) as a:
        names=a.namelist();ck(len(names)==len(set(names))==80 and set(names)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"member domain")
        ck(a.read("receipt.json")==p.read_bytes(),"receipt bytes")
        for n,h in pre["files"].items():ck(sha(a.read(n))==h and a.read(n)==(D/n).read_bytes(),"member:"+n)
        old=json.loads(a.read("r72-runner-identity.json"))
        ck(old["runner_id"]==1000449852 and old["job_id"]==152257215066 and old["tested_head"]==HEAD and all(old[k]!=now[k] for k in ("runner_id","job_id","run_id","boot","runner")),"distinct runner")
        b=a.read("r73-normal.json");ck(sha(b)==MAN and b==a.read("r73-optimized.json"),"report")
        M=json.loads(b);flags(M)
        ck(M["status"]=="R73_SEQUENTIAL_CREDAL_RESEARCH" and M["parent_manifest_sha256"]==PARENT_MAN and M["parent_independent_sha256"]==PARENT_IR and M["actual_model_scope"]=="ONE_FIXED_HIDDEN_MODEL" and M["rectangularized_adversary_is_original_model"] is False and M["repair_applied"] is False and M["posterior_model_hypothesis_joint_vertices"] is True and M["observation_horizon"]==2 and M["zero_history_semantics"]=="NO_DATA","model scope")
        rows=[]
        for j,x in enumerate(M["case_index"]):
            n="r73-normal-case-%02d.json"%j;bb=a.read(n)
            ck(x["index"]==j and sha(bb)==x["sha256"] and bb==a.read(n.replace("normal","optimized")),"case hash")
            row=json.loads(bb);flags(row);ck(row["scenario_id"]==x["scenario_id"],"identity");rows.append(row)
        ck(len(rows)==24,"case coverage")
    return M,rows
def expected_state(E,a,b,h):
    z=(sum(a),sum(b));n=E.n;live=[i for i in range(2) if z[i]>0]
    ck(bool(live),"nonzero history")
    hyp=[tuple(x/z[i] for x in (a,b)[i]) for i in live]
    joint=[]
    for i,p in zip(live,hyp,strict=True):
        joint.append(tuple(p if i==0 else (F(0),)*n)+tuple(p if i==1 else (F(0),)*n))
    probes=[]
    for q in (F(0),F(1,4),F(1,2),F(3,4),F(1)):
        den=q*z[0]+(1-q)*z[1]
        if den==0:probes.append([str(q),"NO_DATA"]);continue
        alpha=q*z[0]/den
        u=tuple(q*x/den for x in a)+tuple((1-q)*x/den for x in b)
        expect=tuple(alpha*x+(1-alpha)*y for x,y in zip(*joint,strict=True)) if len(joint)==2 else joint[0]
        ck(u==expect and sum(u)==1,"fractional update")
        probes.append([str(q),str(alpha)])
    if len(live)==2:
        for alpha in (F(0),F(1,3),F(1,2),F(2,3),F(1)):
            q=alpha*z[1]/(z[0]*(1-alpha)+alpha*z[1])
            ck(q*z[0]/(q*z[0]+(1-q)*z[1])==alpha,"inverse coordinate")
    # Alternative region computation: all intersections of loss lines, and
    # exact evaluation of each point and each open interval midpoint.
    lines=[(dot(hyp[0],t),dot(hyp[-1],t)) for t in E.C]
    cuts={F(0),F(1)}
    for (a0,b0),(a1,b1) in combinations(lines,2):
        slope=(a0-b0)-(a1-b1)
        if slope:
            t=(b1-b0)/slope
            if 0<=t<=1:cuts.add(t)
    cuts=sorted(cuts);winners=[set() for _ in lines]
    def labels(t):
        losses=[t*a+(1-t)*b for a,b in lines];m=min(losses)
        return [j for j,x in enumerate(losses) if x==m]
    for t in cuts:
        for j in labels(t):winners[j].add(t)
    for l,r in zip(cuts,cuts[1:]):
        for j in labels((l+r)/2):
            ck(j in labels(l) and j in labels(r),"closed region");winners[j].update((l,r))
    regions=[None if not w else ss((min(w),max(w))) for w in winners]
    dist=[E.d*p[0] for p in hyp]
    return dict(history=list(h),likelihood=ss(z),model_support=live,joint_vertices=[ss(j) for j in joint],prior_to_posterior_probes=probes,obstruction_distance_interval=ss((min(dist),max(dist))),model_hypothesis_product_obstructed=len(live)==2 and hyp[0]!=hyp[1],review_penalty="0",possible_review_labels=[j for j,w in enumerate(winners) if w],uniform_review_labels=[j for j,w in enumerate(regions) if w==["0","1"]],review_regions=regions,structural_candidates_only=True,execution_permission=False)
def memory(E,c,stored,C):
    ck(stored["hypothesis_ids"]==c["hypothesis_ids"] and F(stored["source_original_obstruction_distance"])==E.d and stored["source_history_immutable"] is True and stored["zero_history_semantics"]=="COMPLEMENT_OF_POSITIVE_HISTORY_DOMAIN_IS_NO_DATA","memory scope")
    first={h:expected_state(E,m,m,h) for h,m in E.first.items()}
    second={h:expected_state(E,m,E.joint[1][h],h) for h,m in E.joint[0].items() if h[0]<h[2]}
    for n,expected in (("first",first),("second",second)):
        got={tuple(t["history"]):t for t in stored[n]};ck(len(got)==len(stored[n]) and got==expected,"memory rows:"+n)
    ck(stored["zero_first"]==sum(E.lens)-len(first) and stored["zero_both"]==E.zeros,"zero coverage")
    C["prior_cases"]+=1;C["first_positive_histories"]+=len(first);C["first_zero_histories"]+=stored["zero_first"];C["second_union_histories"]+=len(second);C["second_zero_both_histories"]+=E.zeros
    for h in second.values():
        C["one_model_zero_histories"]+=int(len(h["model_support"])==1)
        C["model_hypothesis_product_obstructions"]+=int(h["model_hypothesis_product_obstructed"])
        C["nondegenerate_obstruction_intervals"]+=int(h["obstruction_distance_interval"][0]!=h["obstruction_distance_interval"][1])
        C["no_uniform_review_label"]+=int(not h["uniform_review_labels"])
        C["multiple_possible_review_labels"]+=int(len(h["possible_review_labels"])>1)
def branch_risk(g,e,j,p):
    k,f,a=p;ck(k==j and type(f) is int and -1<=f<4 and f!=e,"branch action")
    if f==-1:
        ck(type(a) is int and 0<=a<len(g.L),"stop review")
        return (g.stop[e,j][a],)*2
    ck([t[0] for t in a]==sorted(g.E.union.get((e,j,f),[])),"complete branch support")
    for _,l in a:ck(type(l) is int and 0<=l<len(g.L),"review label")
    return tuple(g.fee*sum(g.E.first[e,j])+sum(g.leaf[m][e,j,f,k][l] for k,l in a) for m in range(2))
def lower(g,e,j,q):
    costs=[min(g.stop[e,j])]
    for f in range(4):
        if f==e:continue
        costs.append(g.fee*sum(g.E.first[e,j])+sum(min(q*a+(1-q)*b for a,b in zip(g.leaf[0][e,j,f,k],g.leaf[1][e,j,f,k],strict=True)) for k in g.E.union.get((e,j,f),[])))
    return min(costs)
def certcheck(g,e,j,c):
    q,x=F(c["q"]),F(c["value"]);ck(0<=q<=1 and lower(g,e,j,q)==x,"scalar lower bound")
    w=v([t["weight"] for t in c["components"]]);ck(1<=len(w)<=2 and min(w)>0 and sum(w)==1,"mixture")
    risks=[]
    for t in c["components"]:
        r=branch_risk(g,e,j,t["policy"]);ck(r==v(t["risk"]) and q*r[0]+(1-q)*r[1]==x,"component")
        risks.append(r)
    rr=tuple(sum(a*r[m] for a,r in zip(w,risks,strict=True)) for m in range(2))
    ck(rr==v(c["risk"]) and max(rr)==x,"upper bound")
    return x,rr
def condition(g,t,old,C):
    parent=old["adaptive"];value=g.verify(parent,"adaptive");ck(F(t["fixed_model_commitment_value"])==value,"parent value")
    root=[min(g.root)];local={}
    ck([x["edge"] for x in t["local_certificates"]]==list(range(4)),"root coverage")
    for r in t["local_certificates"]:
        e=r["edge"];js=sorted(j for u,j in g.E.first if u==e)
        ck([x["cell"] for x in r["branches"]]==js,"branch coverage")
        cost=g.fee
        for b in r["branches"]:
            j=b["cell"];x,risk=certcheck(g,e,j,b["certificate"])
            ck(F(b["first_probability"])==sum(g.E.first[e,j]) and F(b["local_minimax_contribution"])==x,"local value")
            local[e,j]=(x,risk);cost+=x;C["conditional_local_certificates"]+=1
        root.append(cost)
    rect=min(root);labels=[k-1 for k,w in enumerate(root) if w==rect];chosen=labels[0]
    replay=(root[0],)*2 if chosen==-1 else tuple(g.fee+sum(r[m] for (e,j),(x,r) in local.items() if e==chosen) for m in range(2))
    ck(v(t["rectangularized_root_values"])==tuple(root) and t["rectangularized_root_minimizers"]==labels and t["chosen_reoptimized_root"]==chosen and F(t["rectangularized_value"])==rect and v(t["chosen_reoptimized_fixed_model_risk"])==replay and value<=max(replay)<=rect<=F(old["one_value"]),"root comparison")
    by={}
    for c in parent["components"]:by.setdefault(c["policy"]["edge"],[]).append(c)
    exposure=F(0);real=[]
    for e,cs in sorted(by.items()):
        w=sum(F(c["weight"]) for c in cs)
        if e==-1:
            exposure+=sum(F(c["weight"])*F(c["risk"][0]) for c in cs);continue
        subtotal=g.fee
        for j in sorted(j for u,j in g.E.first if u==e):
            risks=[branch_risk(g,e,j,next(p for p in c["policy"]["branches"] if p[0]==j)) for c in cs]
            r=tuple(sum(F(c["weight"])*x[m] for c,x in zip(cs,risks,strict=True))/w for m in range(2))
            x=local[e,j][0];gap=max(r)-x;ck(gap>=0,"conditional gap")
            real.append(dict(edge=e,cell=j,chosen_edge_probability=str(w),first_probability=str(sum(g.E.first[e,j])),conditioned_parent_risk=ss(r),conditional_minimax_contribution=str(x),strict_local_reoptimization=gap>0,gap=str(gap)))
            subtotal+=max(r)
        exposure+=w*subtotal
    ck(real==t["parent_conditioned_branches"] and exposure==F(t["parent_policy_rectangularized_risk"]) and exposure>=max(value,rect),"conditional exposure")
    ck(t["actual_fixed_model_adversary_preserved"] is True and t["local_reoptimization_is_different_problem"] is True and t["execution_permission"] is False,"scope")
    C["conditions"]+=1;C["strict_rectangularization_gap"]+=int(rect>value);C["strict_reoptimized_fixed_model_loss"]+=int(max(replay)>value);C["parent_rectangular_exposure_strict"]+=int(exposure>value)
    C["conditioned_parent_branches"]+=len(real);C["strict_local_reoptimization_branches"]+=sum(x["strict_local_reoptimization"] for x in real);C["conditions_with_strict_local_reoptimization"]+=int(any(x["strict_local_reoptimization"] for x in real))
    return value,rect
def compare(out,s,i,z,a,zz,dst):
    M,R=archive(out,zz);cases,parents,old=binder().inputs(out,s,i,z,a);k=verifier()
    counts=Counter();maxgap=F(0);example=None
    for c,p,r,row in zip(cases,parents,old,R,strict=True):
        ck(c["scenario_id"]==p["scenario_id"]==r["scenario_id"]==row["scenario_id"],"case scope")
        ck(len(row["priors"])==len(c["priors"])==3,"prior domain")
        for pr,pp,t in zip(c["priors"],p["priors"],row["priors"],strict=True):
            ck(pr["original_prior"]==t["original_prior"] and len(t["conditions"])==9,"prior scope")
            E=k.Experiment(c,pr,pp);memory(E,c,t["memory"],counts)
            for pen,fee in product((F(0),F(1,2),F(1)),(F(0),F(1,64),F(1,16))):
                ts=[x for x in t["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee];os_=[x for x in r["conditions"] if F(x["original_prior"])==F(pr["original_prior"]) and F(x["penalty"])==pen and F(x["fee"])==fee]
                ck(len(ts)==len(os_)==1,"condition domain")
                g=k.Audit(E,pen,fee);val,rect=condition(g,ts[0],os_[0],counts)
                if rect-val>maxgap:
                    maxgap=rect-val;example=dict(scenario_id=row["scenario_id"],original_prior=t["original_prior"],penalty=str(pen),fee=str(fee),fixed_model_value=str(val),rectangularized_value=str(rect),gap=str(maxgap))
                # Reject a perturbed upper bound, without changing a valid certificate.
                r0=ts[0]["local_certificates"][0]["branches"][0];bad=dict(r0["certificate"],risk=["-1","-1"])
                try:certcheck(g,0,r0["cell"],bad)
                except ValueError:pass
                else:raise ValueError("tampered certificate accepted")
            # Release the inherited scalar memo between prior cases.
            k.Audit.scalar.cache_clear()
    counts["cases"]=len(R);ck(dict(counts)==EXPECTED and all(M["summary"][t]==v for t,v in counts.items()),"independent summary")
    ck(M["summary"]["maximum_rectangularization_gap"]==str(maxgap) and M["summary"]["maximum_gap_case"]==example,"maximum gap")
    put(dst,dict(status="R73_INDEPENDENT_CREDAL_PASS",counts=dict(counts),maximum_rectangularization_gap=str(maxgap),maximum_gap_case=example,sandbox_manifest_sha256=MAN,sandbox_zip_sha256=ZIP,case_hashes=[x["sha256"] for x in M["case_index"]],tamper_rejected=counts["conditions"],independent_core_import=False,runner=rd(out/"r72-runner-identity.json"),**FLAGS))
def audit(out):
    a=out/"r73-independent-normal.json";b=out/"r73-independent-optimized.json";x=rd(a)
    ck(a.read_bytes()==b.read_bytes() and x["status"]=="R73_INDEPENDENT_CREDAL_PASS" and x["counts"]==EXPECTED and x["independent_core_import"] is False and x["tamper_rejected"]==648 and len(x["case_hashes"])==24,"independent process equality")
    put(out/"r73-independent-audit.json",dict(status="R73_INDEPENDENT_AUDIT_PASS",counts=EXPECTED,result_sha256=sha(a.read_bytes()),**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};sc=scope();ok=False;why=None
    try:
        ck(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages")
        a=rd(out/"r73-independent-audit.json");x=rd(out/"r73-independent-normal.json")
        ck(a["status"]=="R73_INDEPENDENT_AUDIT_PASS" and a["counts"]==x["counts"]==EXPECTED and a["result_sha256"]==sha((out/"r73-independent-normal.json").read_bytes())==sha((out/"r73-independent-optimized.json").read_bytes()),"result")
        j=x["runner"];ck(j["run_id"]==int(sc["run_id"]) and j["runner"]==sc["runner"] and j["tested_head"]==sc["tested_head"],"runner");ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R73_INDEPENDENT_PREUPLOAD_PASS" if ok else "R73_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=False,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=rd(p/"receipt.json");sc=scope();st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c=os.environ["COMMIT"];t=os.environ["TREE"];d=os.environ["DIGEST"];ok=False;why=None;res=None
    try:
        ck(pre["status"]=="R73_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"stages")
        ck(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"scope")
        a=rd(out/"final-zip-audit.json");ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==d and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        ck(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        x=rd(p/"r73-independent-normal.json");b=rd(p/"r73-independent-audit.json");ck(x["counts"]==b["counts"]==EXPECTED and b["result_sha256"]==pre["files"]["r73-independent-normal.json"]==pre["files"]["r73-independent-optimized.json"],"final result");res=b["result_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R73_INDEPENDENT_PASS" if ok else "R73_INDEPENDENT_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=ok,artifact_id=os.environ["ARTIFACT"],artifact_digest=d,evidence_commit=c,evidence_tree=t,independent_result_sha256=res,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("compare","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
