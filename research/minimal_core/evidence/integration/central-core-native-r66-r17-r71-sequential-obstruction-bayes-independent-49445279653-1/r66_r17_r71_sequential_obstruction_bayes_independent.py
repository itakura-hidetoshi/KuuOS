"""R71 independent sequential Bayes audit (direct authorship).
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent exact conditional-mass and finite-policy reconstruction.
The R71 runtime is not imported. R70's pinned, previously certified
primal/dual mixture checker is reused only for terminal certificates.
"""
import hashlib, importlib.util, json, os, sys, zipfile
from pathlib import Path
from fractions import Fraction as F
from bisect import bisect_right
from itertools import accumulate, combinations, product
from collections import Counter

ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
HEAD="4b896bc8f8e102a9d9fbf6b8b2bd7d92846aad94"
PARENT="46a7f1299d454096c7db8916b6d1cc5f76d4c960"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r71-sequential-obstruction-bayes-49444168843-1"
ZIP="a4e0e10d0e46d7dd7d313305321b8f286e4499d0024945fdc977fce9abb43e96"
MAN="5d9e40c160fa5600e6fa6851f090aa09b9d98f357fdbc902b95a9c2d9c629651"
R70="edea521fd17132f17ce7fbd95ffdc3559440ee4923d926c0a8ffa0185578d049"
MODES=("FRESH_PRODUCT","SHARED_QUANTILE")
PAIRS=tuple(combinations(range(4),2))
ACTIONS=("STOP",)+tuple("EDGE_"+str(i) for i in range(4))
PEN=(F(0),F(1,2),F(1))
FEES=(F(0),F(1,64),F(1,16))
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
EXPECTED=dict(policy_cases=1296,positive_history_certificates=10788,zero_history_cells=117084,
              pair_marginal_checks=27636,case_files=24,hypotheses=94)
CROSS=dict(conditions=648,different_optimal_value=344,different_root_minimizers=223,
           different_strict_two_step_gain=69)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")

def check(x,s):
    if not x: raise ValueError("R71-independent:"+s)
def h(b): return hashlib.sha256(b).hexdigest()
def blob(b): return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p): return json.loads(p.read_bytes())
def dump(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False)
        f.write("\n"); f.flush(); os.fsync(f.fileno())
def vec(x): return tuple(map(F,x))
def ss(x): return list(map(str,x))
def tables(x): return tuple(vec(t) for t in x)
def total(x): return sum(x,F(0))
def minimum(vals,labels):
    q=min(vals)
    return q,[a for a,v in zip(labels,vals,strict=True) if v==q]
def loss(m,L):
    values=[total(a*b for a,b in zip(m,row,strict=True)) for row in L]
    return minimum(values,range(len(L)))
def tv(a,b):
    return total(abs(x-y) for u,v in zip(a,b,strict=True) for x,y in zip(u,v,strict=True))/2

def parent_checker():
    p=ROOT/"runtime/kuuos_native_active_self_organization_obstruction_directed_bayes_v0_31.py"
    check(blob(p.read_bytes())=="3e323bf3716cee5c4148c881285c46b2512dee26","R70 checker pin")
    spec=importlib.util.spec_from_file_location("r71_independent_r70",p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
    return m

def coupling(a,b,mode):
    check(total(a)==total(b)==1 and min(a)>=0 and min(b)>=0,"marginal inputs")
    if mode=="FRESH_PRODUCT":
        J=[[x*y for y in b] for x in a]
    elif mode=="SHARED_QUANTILE":
        # Independent sweep of the union of cumulative breakpoints.
        A=list(accumulate(a)); B=list(accumulate(b))
        cuts=sorted(set([F(0)]+A+B))
        J=[[F(0) for _ in b] for _ in a]
        for lo,hi in zip(cuts,cuts[1:]):
            mid=(lo+hi)/2
            J[bisect_right(A,mid)][bisect_right(B,mid)]+=hi-lo
    else: raise ValueError("unknown model")
    check(tuple(map(total,J))==a and tuple(total(row[j] for row in J) for j in range(len(b)))==b,"marginal reconstruction")
    return J

def archive_rows(archive,out):
    frp=D.with_name(D.name+"-final-audit")/"receipt.json"
    fr=read(frp); pre=read(D/"receipt.json")
    check(blob(frp.read_bytes())=="f402305b97000f53e60dceeeb003d13075850442","final receipt pin")
    check(blob((D/"receipt.json").read_bytes())=="3c04fe929c2c2533f2df4c0a2656aa2386b2fce0","preupload pin")
    check(fr["status"]=="R71_SEQUENTIAL_SANDBOX_PASS" and fr["tested_head"]==HEAD and fr["observed_main"]==MAIN and fr["artifact_digest"]==ZIP and fr["artifact_id"]=="16835191993" and fr["result_sha256"]==MAN and fr["independent_runner_certified"] is False,"fixed receipt scope")
    check(pre["status"]=="R71_SEQUENTIAL_PREUPLOAD_PASS" and pre["tested_head"]==HEAD and pre["steps"]==dict.fromkeys(STEPS,"success"),"fixed sandbox stages")
    for k,v in FLAGS.items(): check(fr[k] is v and pre[k] is v,"authority:"+k)
    audit=read(out/"r71-sandbox-zip-audit.json")
    oldaudit=read(frp.with_name("final-zip-audit.json"))
    check(audit==oldaudit and h(frp.with_name("final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"],"fresh archive byte audit")
    check(archive.stat().st_size==3149308 and h(archive.read_bytes())==ZIP,"fixed archive digest")
    oldrun=read(out/"49444168843-run.json")
    check(oldrun["id"]==49444168843 and oldrun["head_sha"]==HEAD and oldrun["conclusion"]=="success" and oldrun["status"]=="completed","sandbox run")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        check(len(names)==len(set(names))==73 and set(names)==set(pre["files"])|{"receipt.json"} and z.testzip() is None,"archive domain")
        check(z.read("receipt.json")== (D/"receipt.json").read_bytes(),"archive receipt")
        for n,x in pre["files"].items():
            b=z.read(n);check(h(b)==x and b==(D/n).read_bytes(),"archive member:"+n)
        identity=json.loads(z.read("r71-runner-identity.json"))
        now=read(out/"r71-runner-identity.json")
        oldjob=read(out/"49444168843-jobs.json")["jobs"]
        check(len(oldjob)==1 and oldjob[0]["id"]==identity["job_id"]==152200879505 and oldjob[0]["runner_id"]==identity["runner_id"]==1000449843,"old runner API")
        check(identity["run_id"]==49444168843 and identity["tested_head"]==HEAD and now["run_id"]!=identity["run_id"] and now["job_id"]!=identity["job_id"] and now["runner_id"]!=identity["runner_id"] and now["boot"]!=identity["boot"] and now["runner"]!=identity["runner"],"independent runner")
        b=z.read("r71-sequential-normal.json");check(h(b)==MAN and b==z.read("r71-sequential-optimized.json"),"manifest")
        M=json.loads(b)
        check(M["models_known_within_each_policy"] is True and M["model_uncertainty_robust_policy_certified"] is False and M["joint_law_for_original_obstruction"] is False and M["observation_horizon"]==2,"model scope")
        for k,v in FLAGS.items():
            if k in M: check(M[k] is v,"manifest authority:"+k)
        rows=[]
        for i,idx in enumerate(M["case_index"]):
            n="r71-sequential-normal-case-%02d.json"%i
            bb=z.read(n)
            check(idx["index"]==i and h(bb)==idx["sha256"] and bb==z.read(n.replace("normal","optimized")),"case bytes")
            row=json.loads(bb);check(row["scenario_id"]==idx["scenario_id"],"case index")
            rows.append(row)
        check(len(rows)==24,"case count")
    return M,rows

def derive_case(c,ref):
    r=c["objective"]; d=F(c["distance"]); y=vec(c["dual"])
    H=[tables(c["original_scenario"]["tables"])]+[tables(x["tables"]) for x in c["alternative_sources"]]
    W=[vec(c["original_repair_atom_weights"])]+[vec(x["atom_weights"]) for x in c["alternative_sources"]]
    n=len(H);lens=list(map(len,H[0]))
    check(c["original_certificate"]["state"]=="CERTIFIED_OBSTRUCTION" and n==len(c["hypothesis_ids"])==len(W) and d>0,"hypothesis scope")
    ref.dual_check(r,y)
    check(ref.dual_value(r,H[0],y)==-2*d and tv(H[0],ref.project(r,W[0]))==d,"original certificate")
    for T,p in zip(H[1:],W[1:],strict=True):
        check(ref.project(r,p)==T and tv(H[0],T)==d and ref.dual_value(r,T,y)==0,"alternative certificate")
    C=[[tv(a,b) for b in H] for a in H]
    check([ss(t) for t in C]==c["pairwise_tv"],"loss geometry")
    L=[[[v+(lam*d if a==0 else 0) for v in row] for a,row in enumerate(C)] for lam in PEN]
    K={mode:{(e,f):[coupling(T[e],T[f],mode) for T in H] for e,f in PAIRS} for mode in MODES}
    checks=len(MODES)*n*sum(lens[e]+lens[f] for e,f in PAIRS)
    priors=[]
    for pr in c["priors"]:
        w=vec(pr["prior"]);alpha=F(pr["original_prior"])
        check(w==(alpha,)+((1-alpha)/(n-1),)*(n-1),"prior")
        initial=F(ref.verify_mixture(r,H,W,y,d,w,pr["initial_mixture"])["distance"])
        first=[[tuple(w[i]*H[i][e][j] for i in range(n)) for j in range(lens[e])] for e in range(4)]
        for e in range(4):
            act=pr["actions"][e];check(act["edge"]==e and len(act["branches"])==lens[e],"first domain")
            for j,m in enumerate(first[e]):
                b=act["branches"][j];z=total(m)
                check(b["cell"]==j and F(b["probability"])==z,"first mass")
                if z:
                    u=tuple(x/z for x in m)
                    check(vec(b["posterior"])==u,"first posterior")
                    ref.verify_mixture(r,H,W,y,d,u,b["mixture"])
                else: check(b["posterior"]==b["mixture"]=="NO_DATA","first zero")
        model_rows=[]
        for mode in MODES:
            joints={}; pair_rows=[]; fixed={}
            for e,f in PAIRS:
                JJ=K[mode][e,f];pos=[];zeros=0;dist=F(0);term=[F(0)]*3
                for j,k in product(range(lens[e]),range(lens[f])):
                    m=tuple(w[i]*JJ[i][j][k] for i in range(n))
                    joints[e,j,f,k]=m;joints[f,k,e,j]=m
                    z=total(m)
                    if z==0: zeros+=1;continue
                    u=tuple(x/z for x in m)
                    cert=ref.verify_mixture(r,H,W,y,d,u)
                    check(F(cert["distance"])*z==d*m[0],"distance mass")
                    dist+=F(cert["distance"])*z
                    risks=[]
                    for ell,LL in enumerate(L):
                        v,labels=loss(m,LL);term[ell]+=v
                        risks.append(dict(unnormalized_risk=str(v),minimizers=labels))
                    pos.append(dict(cells=[j,k],mass=ss(m),probability=str(z),posterior=ss(u),mixture=cert,decision_risks=risks))
                for a,b in ((e,f),(f,e)):
                    for j,m in enumerate(first[a]):
                        child=[joints[a,j,b,k] for k in range(lens[b])]
                        check(tuple(total(t[i] for t in child) for i in range(n))==m,"conditional marginal")
                        check(total(t[0]*d for t in child)==m[0]*d,"conditional distance")
                check(dist==initial and total(F(p["probability"]) for p in pos)==1 and len(pos)+zeros==lens[e]*lens[f],"pair coverage")
                fixed[e,f]=term
                pair_rows.append(dict(edges=[e,f],shape=[lens[e],lens[f]],positive_histories=pos,zero_histories=zeros,zero_history_representation="COMPLEMENT_OF_POSITIVE_CELLS_IS_NO_DATA",fixed_terminal_risks=ss(term),expected_terminal_distance=str(dist)))
            policies=[]
            for ell,fee in product(range(3),FEES):
                LL=L[ell];lam=PEN[ell];base=loss(w,LL)[0]
                one=[base]+[fee+total(loss(m,LL)[0] for m in first[e]) for e in range(4)]
                best1,labels1=minimum(one,ACTIONS)
                old=next(p for p in pr["policies"] if F(p["penalty"])==lam and F(p["fee"])==fee)
                check(old["risks"]==ss(one) and F(old["minimum"])==best1 and old["minimizers"]==labels1,"horizon one reduction")
                fs=one+[fixed[e,f][ell]+2*fee for e,f in PAIRS]
                fl=list(ACTIONS)+["PAIR_%d_%d"%(e,f) for e,f in PAIRS]
                fv,fo=minimum(fs,fl)
                values=[base]; allbranches=[]
                for e in range(4):
                    branches=[];cont=F(0)
                    for j,m in enumerate(first[e]):
                        z=total(m)
                        if z==0: branches.append("NO_DATA");continue
                        stop,review=loss(m,LL)
                        rest=[f for f in range(4) if f!=e]
                        labels=["STOP"]+["EDGE_"+str(f) for f in rest]
                        # Direct terminal leaf sum, no reuse of R71 Bellman cache.
                        offers=[stop]+[z*fee+total(loss(joints[e,j,f,k],LL)[0] for k in range(lens[f])) for f in rest]
                        val,opts=minimum(offers,labels);cont+=val
                        branches.append(dict(cell=j,probability=str(z),conditional_risks=ss(x/z for x in offers),actions=labels,minimizers=opts,minimum=str(val/z),stop_review_labels=review,expected_terminal_distance=str(d*m[0]/z)))
                    values.append(fee+cont);allbranches.append(dict(edge=e,branches=branches))
                best,labels=minimum(values,ACTIONS)
                check(0<=best<=min(best1,fv),"adaptive dominance")
                status="STRICT_OBSERVE" if best<base else "STOP_ONLY" if labels==["STOP"] else "TIE_STOP_OBSERVE"
                policies.append(dict(penalty=str(lam),fee=str(fee),horizon_one_risks=ss(one),horizon_one_minimum=str(best1),horizon_one_minimizers=labels1,fixed_plan_labels=fl,fixed_plan_risks=ss(fs),fixed_minimum=str(fv),fixed_minimizers=fo,adaptive_root_risks=ss(values),adaptive_minimum=str(best),adaptive_minimizers=labels,strict_two_vs_one=best<best1,strict_adaptive_vs_fixed=best<fv,status=status,first_edge_continuations=allbranches,expected_terminal_distance=str(initial),execution_permission=False))
            model_rows.append(dict(model=mode,pairs=pair_rows,policies=policies))
        priors.append(dict(original_prior=str(alpha),prior=ss(w),initial_distance=str(initial),models=model_rows))
    return dict(scenario_id=c["scenario_id"],objective=r,hypothesis_ids=c["hypothesis_ids"],distance=str(d),original_certificate=c["original_certificate"],pair_marginal_checks=checks,priors=priors)

def summarize(rows):
    counts={m:Counter() for m in MODES};fees={m:Counter() for m in MODES};gainfees={m:Counter() for m in MODES}
    gc={m:set() for m in MODES};ac={m:set() for m in MODES};cross=Counter()
    for row in rows:
        for p in row["priors"]:
            for m in p["models"]:
                k=m["model"];c=counts[k]
                for a in m["pairs"]:
                    c["positive_histories"]+=len(a["positive_histories"]);c["zero_histories"]+=a["zero_histories"]
                for q in m["policies"]:
                    c["policy_cases"]+=1;c[q["status"]]+=1
                    if q["status"]=="STRICT_OBSERVE":fees[k][q["fee"]]+=1
                    if q["strict_two_vs_one"]:
                        c["strict_two_vs_one"]+=1;gainfees[k][q["fee"]]+=1;gc[k].add(row["scenario_id"])
                    if q["strict_adaptive_vs_fixed"]:
                        c["strict_adaptive_vs_fixed"]+=1;ac[k].add(row["scenario_id"])
            for a,b in zip(*(m["policies"] for m in p["models"]),strict=True):
                check(a["penalty"]==b["penalty"] and a["fee"]==b["fee"] and a["horizon_one_risks"]==b["horizon_one_risks"],"model alignment")
                cross["conditions"]+=1
                cross["different_optimal_value"]+=int(a["adaptive_minimum"]!=b["adaptive_minimum"])
                cross["different_root_minimizers"]+=int(a["adaptive_minimizers"]!=b["adaptive_minimizers"])
                cross["different_strict_two_step_gain"]+=int(a["strict_two_vs_one"]!=b["strict_two_vs_one"])
    models={m:dict(**counts[m],strict_by_fee=dict(fees[m]),two_vs_one_by_fee=dict(gainfees[m]),strict_two_step_cases=len(gc[m]),strict_adaptive_cases=len(ac[m])) for m in MODES}
    return dict(policy_cases=sum(c["policy_cases"] for c in counts.values()),positive_history_certificates=sum(c["positive_histories"] for c in counts.values()),zero_history_cells=sum(c["zero_histories"] for c in counts.values()),pair_marginal_checks=sum(r["pair_marginal_checks"] for r in rows),case_files=len(rows),hypotheses=sum(len(r["hypothesis_ids"]) for r in rows)),dict(cross),models

def replay(out,archive,dst):
    M,stored=archive_rows(archive,out)
    b=(out/"r70-observation-normal.json").read_bytes();check(h(b)==R70,"R70 report pin")
    R=json.loads(b);ref=parent_checker()
    check(len(R["cases"])==24 and len(R["occurrences"])==2735 and sum(o["state"]=="CERTIFIED_OBSTRUCTION" for o in R["occurrences"])==36,"parent domain")
    rows=[];hashes=[]
    for i,(c,s) in enumerate(zip(R["cases"],stored,strict=True)):
        row=derive_case(c,ref)
        check(row==s,"independent case mismatch:"+str(i))
        rows.append(row);hashes.append(M["case_index"][i]["sha256"])
    counts,cross,models=summarize(rows)
    check(counts==EXPECTED and cross==CROSS and cross==M["summary"]["cross_model"] and models==M["summary"]["models"],"independent coverage")
    check(all(M["summary"][k]==v for k,v in counts.items() if k!="case_files"),"summary cross-check")
    c=R["cases"][0];p=rows[0]["priors"][0]["models"][0]["pairs"][0]["positive_histories"][0]
    H=[tables(c["original_scenario"]["tables"])]+[tables(a["tables"]) for a in c["alternative_sources"]]
    W=[vec(c["original_repair_atom_weights"])]+[vec(a["atom_weights"]) for a in c["alternative_sources"]]
    bad=dict(p["mixture"],distance=str(F(p["mixture"]["distance"])+1))
    try: ref.verify_mixture(c["objective"],H,W,vec(c["dual"]),F(c["distance"]),vec(p["posterior"]),bad)
    except ValueError: pass
    else: raise ValueError("tampered certificate accepted")
    dump(dst,dict(status="R71_INDEPENDENT_EXACT_RECONSTRUCTION_PASS",sandbox_manifest_sha256=MAN,sandbox_zip_sha256=ZIP,case_sha256=hashes,counts=counts,cross_model=cross,models=models,mixture_tamper_rejected=True,independent_runtime_import=False,runner=read(out/"r71-runner-identity.json"),**FLAGS))

def audit(out):
    a=out/"r71-independent-normal.json";b=out/"r71-independent-optimized.json"
    x=read(a)
    check(a.read_bytes()==b.read_bytes() and x["status"]=="R71_INDEPENDENT_EXACT_RECONSTRUCTION_PASS" and x["counts"]==EXPECTED and x["cross_model"]==CROSS and len(x["case_sha256"])==24 and x["mixture_tamper_rejected"] is True and x["independent_runtime_import"] is False,"independent replay equality")
    dump(out/"r71-independent-audit.json",dict(status="R71_INDEPENDENT_AUDIT_PASS",result_sha256=h(a.read_bytes()),**EXPECTED,**FLAGS))

def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p): return {x.relative_to(p).as_posix():h(x.read_bytes()) for x in p.rglob("*") if x.is_file()}
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS}; sc=scope();ok=False;why=None
    try:
        check(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages/main")
        a=read(out/"r71-independent-audit.json");x=read(out/"r71-independent-normal.json")
        check(a["status"]=="R71_INDEPENDENT_AUDIT_PASS" and all(a[k]==v for k,v in EXPECTED.items()) and a["result_sha256"]==h((out/"r71-independent-normal.json").read_bytes())==h((out/"r71-independent-optimized.json").read_bytes()),"independent result")
        j=x["runner"];check(j["run_id"]==int(sc["run_id"]) and j["runner"]==sc["runner"] and j["tested_head"]==sc["tested_head"],"run scope")
        check(x["counts"]==EXPECTED and x["cross_model"]==CROSS and x["mixture_tamper_rejected"] is True,"exact counts")
        ok=True
    except (ValueError,KeyError,TypeError,OSError) as exc:why=str(exc)
    dump(out/"receipt.json",dict(status="R71_SEQUENTIAL_INDEPENDENT_PREUPLOAD_PASS" if ok else "R71_SEQUENTIAL_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=False,obstruction=why,files=files(out)))

def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    commit=os.environ["COMMIT"];tree=os.environ["TREE"];digest=os.environ["DIGEST"]
    ok=False;why=None;result=None
    try:
        check(pre["status"]=="R71_SEQUENTIAL_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"final stages")
        check(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final scope")
        a=read(out/"final-zip-audit.json")
        check(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==commit and a["git_subtree"]==tree and a["zip_sha256"]==digest and a["exact_member_count"]==len(pre["files"])+1,"final archive")
        check(files(p)==dict(pre["files"],**{"receipt.json":h((p/"receipt.json").read_bytes())}),"persisted exact members")
        x=read(p/"r71-independent-normal.json");b=read(p/"r71-independent-audit.json")
        check(x["counts"]==EXPECTED and x["cross_model"]==CROSS and b["result_sha256"]==pre["files"]["r71-independent-normal.json"]==pre["files"]["r71-independent-optimized.json"],"final result")
        result=b["result_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as exc:why=str(exc)
    dump(out/"receipt.json",dict(status="R71_SEQUENTIAL_INDEPENDENT_PASS" if ok else "R71_SEQUENTIAL_INDEPENDENT_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=ok,artifact_id=os.environ["ARTIFACT"],artifact_digest=digest,evidence_commit=commit,evidence_tree=tree,independent_result_sha256=result,obstruction=why,files=files(out)))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("replay","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
