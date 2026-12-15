"""R74 independent zero-gain certificate audit (direct authorship).
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R74 optimizer or runtime import. Reuse the certified R72/R73 direct
policy verifiers and the R74 archive-binding function only.
Independently prove zero secondary gain by a supporting tangent at zero.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import product
ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
HEAD="9337c2e704cc8e7e0f50bc2d72e0e3dfb1f77ad3"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r74-globally-coherent-49465962440-1"
ZIP="8a8b4ea3c18aa6712d9ae6e04cc4a4490c2f06c38d72785e541b6707e9e2856d"
MAN="0a79d49e01a67d4d445ffae57631418b458210baa4eb3f169f63ba95179fdd1c"
PMAN="ad67249d57aa866665abb55a41bfeed133248790c7fff8042b7269c5159cb578"
PIR="aa6bb06c1f0e591b3aa0fb98d8bde5050ef1bc953f90f098582ff626d177f21f"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
EXPECTED=dict(cases=24,conditions=648,global_risk_preserved=648,lp_segments=1380,
    no_change_conditions=648,patch_candidates=1580,positive_dual_obstructions=200,
    positive_secondary_gain_conditions=0,secondary_certificates=648,
    selected_individually_full_blocked=0,selected_only_by_coordination=0,
    selected_patches=0,selected_strict_local_patches=0,strict_full_patch_allowed=0,
    strict_full_patch_blocked=238,strict_joint_gain_conditions=0,strict_local_patches=238,tamper_rejected=648)
def ck(x,s):
    if not x:raise ValueError("R74-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def v(a):return tuple(map(F,a))
def ss(a):return list(map(str,a))
def total(a):return sum(a,F(0))
def weighted(a,q):return q*a[0]+(1-q)*a[1]
def load(path,pin,name):
    p=ROOT/path;ck(blob(p.read_bytes())==pin,"source:"+path)
    sp=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(sp);sys.modules[sp.name]=m;sp.loader.exec_module(m);return m
def binder():return load("research/minimal_core/integration/r66_r17_r74_globally_coherent.py","14c80d20a237d9f6dfcb4fd31ccd84ad8873766f","r74_archive_only")
def flags(a):
    for k,x in FLAGS.items():ck(a[k] is x,"authority:"+k)
def archive(out,z):
    p=D/"receipt.json";f=D.with_name(D.name+"-final-audit");fp=f/"receipt.json";pre=rd(p);fr=rd(fp)
    ck(blob(p.read_bytes())=="4617122ee8b3463d65bf9a8569cbd18a29b4311b" and blob(fp.read_bytes())=="baaa07e977163614d983a90bf502b41383a817a8","receipt pins")
    for r in (pre,fr):
        flags(r);ck(r["tested_head"]==HEAD and r["observed_main"]==MAIN and r["run_id"]=="49465962440" and r["runner"]=="GitHub Actions 1000449861" and r["independent_runner_certified"] is False,"parent scope")
    ck(pre["status"]=="R74_SANDBOX_PREUPLOAD_PASS" and fr["status"]=="R74_SANDBOX_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"parent stages")
    ck(fr["artifact_id"]=="16844837666" and fr["artifact_digest"]==ZIP and fr["result_sha256"]==MAN and fr["evidence_commit"]=="1c83e8607cba4dc529e6e8d56b63f2fbcb319e5a" and fr["evidence_tree"]=="de379cb18b368b86fca74d0cc3d5f559efc6e2d0","parent archive")
    a=rd(out/"r74-sandbox-zip-audit.json")
    ck(a==rd(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and a["status"]=="R37_UPLOADED_ZIP_PASS" and a["exact_member_count"]==94 and a["zip_sha256"]==ZIP and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh ZIP audit")
    run=rd(out/"49465962440-run.json");jobs=rd(out/"49465962440-jobs.json")["jobs"]
    ck(run["id"]==49465962440 and run["head_sha"]==HEAD and run["status"]=="completed" and run["conclusion"]=="success" and len(jobs)==1 and jobs[0]["id"]==152274343768 and jobs[0]["runner_id"]==1000449861 and jobs[0]["conclusion"]=="success","CI")
    ck(z.stat().st_size==286436 and sha(z.read_bytes())==ZIP,"ZIP bytes")
    now=rd(out/"r72-runner-identity.json")
    with zipfile.ZipFile(z) as a:
        names=a.namelist();ck(len(names)==len(set(names))==94 and set(names)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"member domain")
        ck(a.read("receipt.json")==p.read_bytes(),"receipt bytes")
        for n,h in pre["files"].items():ck(sha(a.read(n))==h and a.read(n)==(D/n).read_bytes(),"member:"+n)
        old=json.loads(a.read("r72-runner-identity.json"))
        ck(old["runner_id"]==1000449861 and old["job_id"]==152274343768 and old["tested_head"]==HEAD and all(old[k]!=now[k] for k in ("runner_id","job_id","run_id","boot","runner")),"distinct runner")
        b=a.read("r74-normal.json");ck(sha(b)==MAN and b==a.read("r74-optimized.json"),"report")
        M=json.loads(b);flags(M)
        ck(M["status"]=="R74_GLOBALLY_COHERENT_REORGANIZATION_RESEARCH" and M["parent_manifest_sha256"]==PMAN and M["parent_independent_sha256"]==PIR and M["actual_model_scope"]=="ONE_FIXED_HIDDEN_MODEL" and M["parent_first_action_distribution_fixed"] is True and M["patch_scope"]=="ONE_R73_CERTIFIED_LOCAL_REPLACEMENT_MIXTURE_PER_REACHED_FIRST_HISTORY" and M["patch_randomization"]=="EX_ANTE_MODEL_BLIND_PRODUCT_MIXTURE" and M["secondary_optimality_scope"]=="FIXED_PARENT_AND_FIXED_REPLACEMENT_KERNELS_ONLY" and M["structure_update_applied"] is False and M["repair_applied"] is False and M["real_action_allowed"] is False and M["observation_horizon"]==2 and M["distinct_edges_only"] is True,"model scope")
        rows=[]
        for j,x in enumerate(M["case_index"]):
            n="r74-normal-case-%02d.json"%j;bb=a.read(n)
            ck(x["index"]==j and sha(bb)==x["sha256"] and bb==a.read(n.replace("normal","optimized")),"case hash")
            row=json.loads(bb);flags(row);ck(row["scenario_id"]==x["scenario_id"],"case identity");rows.append(row)
        ck(len(rows)==24,"case coverage")
    return M,rows
def gain(p,a):
    return p["w"]*(max(p["a"])-max((1-a)*x+a*y for x,y in zip(p["a"],p["b"],strict=True)))
def tangent(p):
    # Right derivative of w*(max old - max of two affine risks).
    return -p["w"]*max(p["b"][m]-p["a"][m] for m in range(2) if p["a"][m]==max(p["a"]))
def independently_find_multiplier(patches,axis,budget,interior,eligible):
    # All feasible changes have nonnegative dual increment; positive ones
    # are excluded. Concavity gives gain_i(t) <= tangent_i*t.
    # Solve the interval of multipliers satisfying tangent_i <= lambda*d_i.
    lo=None if interior else F(0);hi=None
    if not interior and budget>0:lo=hi=F(0)
    for p,e in zip(patches,eligible,strict=True):
        if not e:continue
        d=p["d"][axis];s=tangent(p)
        ck(s>=0,"nonnegative gain tangent")
        if d>0:lo=s/d if lo is None else max(lo,s/d)
        elif d<0:hi=s/d if hi is None else min(hi,s/d)
        else:ck(s<=0,"zero slope obstruction")
    ck(lo is None or hi is None or lo<=hi,"tangent multiplier interval")
    lam=F(0)
    if lo is not None and lam<lo:lam=lo
    if hi is not None and lam>hi:lam=hi
    check_bound(patches,axis,budget,interior,eligible,lam)
    return lam,lo,hi
def check_bound(patches,axis,budget,interior,eligible,lam):
    ck(interior or lam>=0,"multiplier sign")
    ck(lam*budget==0,"zero budget bound")
    for p,e in zip(patches,eligible,strict=True):
        if e:ck(tangent(p)<=lam*p["d"][axis],"tangent domination")
def reconstruct_segments(p):
    a,b=p["a"];c,d=p["b"];cuts=[F(0),F(1)]
    s0=c-a;s1=d-b
    if s0!=s1:
        t=(b-a)/(s0-s1)
        if 0<t<1:cuts.insert(1,t)
    ans=[]
    for l,r in zip(cuts,cuts[1:]):
        mid=(l+r)/2
        active=max(range(2),key=lambda m:p["a"][m]+mid*(p["b"][m]-p["a"][m]))
        slope=-p["w"]*(p["b"][active]-p["a"][active])
        ck(slope>=0 and slope*(r-l)==gain(p,r)-gain(p,l),"piecewise gain")
        ans.append((r-l,slope))
    ck(ans[0][1]==tangent(p) and all(x[1]>=y[1] for x,y in zip(ans,ans[1:])),"concavity")
    return ans
def patches_from_parent(g,t,old,k):
    cert=old["adaptive"];V=g.verify(cert,"adaptive");q=F(cert["q"])
    base=v(cert["risk"]);ck(max(base)==V and weighted(base,q)==V and F(t["fixed_model_commitment_value"])==V,"parent optimum")
    by={}
    for x in cert["components"]:by.setdefault(x["policy"]["edge"],[]).append(x)
    local={(z["edge"],b["cell"]):b["certificate"] for z in t["local_certificates"] for b in z["branches"]}
    records={(z["edge"],z["cell"]):z for z in t["parent_conditioned_branches"]}
    patches=[]
    for e,cs in sorted(by.items()):
        if e==-1:continue
        w=total(F(c["weight"]) for c in cs)
        for j in sorted(j for u,j in g.E.first if u==e):
            p=records[e,j];L=local[e,j];value,b=k.certcheck(g,e,j,L)
            a0=[k.branch_risk(g,e,j,next(s for s in c["policy"]["branches"] if s[0]==j)) for c in cs]
            a=tuple(total(F(c["weight"])*r[m] for c,r in zip(cs,a0,strict=True))/w for m in range(2))
            ck(a==v(p["conditioned_parent_risk"]) and w==F(p["chosen_edge_probability"]) and value==F(p["conditional_minimax_contribution"]) and max(b)==value and max(a)>=max(b) and max(a)-max(b)==F(p["gap"]) and (max(a)>max(b))==p["strict_local_reoptimization"],"parent local binding")
            d=tuple(w*(y-x) for x,y in zip(a,b,strict=True))
            ck(weighted(d,q)>=0,"global dual obstruction")
            patches.append(dict(edge=e,cell=j,w=w,a=a,b=b,d=d))
    ck(len(patches)==len(records),"branch domain")
    return cert,V,q,base,patches
def condition(g,t,old,stored,k,C,extra):
    cert,V,q,base,patches=patches_from_parent(g,t,old,k)
    interior=0<q<1;axis=0 if interior or q==0 else 1
    budget=F(0) if interior else V-base[axis]
    ck(budget>=0 and (base==(V,V) if interior else base[1-axis]==V),"global face")
    eligible=[weighted(p["d"],q)==0 for p in patches]
    lam,lo,hi=independently_find_multiplier(patches,axis,budget,interior,eligible)
    saved=stored["certificate"];mu=F(saved["multiplier"])
    ck(saved["eligible"]==eligible and saved["axis"]==axis and F(saved["budget"])==budget and saved["constraint"]==("EQUALITY" if interior else "UPPER_BOUND"),"saved LP domain")
    check_bound(patches,axis,budget,interior,eligible,mu)
    ck(v(saved["alphas"])==(F(0),)*len(patches) and F(saved["value"])==0,"zero primal")
    expect=[]
    for i,(p,e) in enumerate(zip(patches,eligible,strict=True)):
        if e:
            for j,(length,s) in enumerate(reconstruct_segments(p)):
                expect.append(dict(patch=i,segment=j,length=str(length),gain_slope=str(s),risk_slope=str(p["d"][axis]),used="0"))
    ck(saved["segments"]==expect,"saved segments")
    upper=mu*budget+total(F(x["length"])*max(F(0),F(x["gain_slope"])-mu*F(x["risk_slope"])) for x in expect)
    ck(upper==0,"saved dual bound")
    # Verify the actual selected zero-change policy directly against R72.
    compact=[]
    for x in cert["components"]:
        risk=g.evaluate(x["policy"],"adaptive");ck(risk==v(x["risk"]),"direct component risk")
        compact.append(dict(original_component_weight=x["weight"],root=x["policy"]["edge"],risk=ss(risk)))
    rr=tuple(total(F(x["original_component_weight"])*F(x["risk"][m]) for x in compact) for m in range(2))
    ck(rr==base and stored["candidate_replay_components"]==compact and v(stored["candidate_risk"])==rr and v(stored["parent_risk"])==base and F(stored["parent_value"])==V and F(stored["parent_dual_prior"])==q,"actual policy replay")
    ck(len(patches)==len(stored["patches"]),"saved patch coverage")
    singles=[]
    for p,x,e in zip(patches,stored["patches"],eligible,strict=True):
        d=p["d"];full=tuple(base[m]+d[m] for m in range(2))
        a=min([F(1)]+[(V-base[m])/d[m] for m in range(2) if d[m]>0])
        ck(0<=a<=1,"single admissibility")
        single=gain(p,a);strict=gain(p,F(1))>0;admit=max(full)<=V
        expect_patch=dict(edge=p["edge"],cell=p["cell"],root_weight=str(p["w"]),old_risk=ss(p["a"]),local_minimax_risk=ss(p["b"]),delta=ss(d),dual_increment=str(weighted(d,q)),strict_local_gain=strict,full_patch_risk=ss(full),full_patch_admissible=admit,full_patch_excess=ss(max(F(0),r-V) for r in full),max_single_alpha=str(a),single_gain=str(single),selected_alpha="0",selected_gain="0",selected_conditionally_not_authorized=True)
        ck(x==expect_patch and single==0,"patch certificate")
        C["patch_candidates"]+=1;C["strict_local_patches"]+=int(strict);C["strict_full_patch_blocked"]+=int(strict and not admit);C["strict_full_patch_allowed"]+=int(strict and admit);C["positive_dual_obstructions"]+=int(not e)
        extra["strict_positive_dual_patches"]+=int(strict and not e);extra["strict_on_dual_face_patches"]+=int(strict and e)
        extra["positive_tangent_on_dual_face"]+=int(e and tangent(p)>0)
        singles.append(single)
    ck(F(stored["secondary_gain"])==F(stored["best_single_gain"])==max(singles,default=F(0))==0 and stored["strict_joint_gain"] is False and stored["no_change_selected"] is True and stored["tamper_rejected"] is True and stored["structure_update_applied"] is False and stored["execution_permission"] is False,"zero optimum and scope")
    # Independent negative test: a claimed positive optimum contradicts
    # the derived upper bound. Also reject a deliberately wrong multiplier
    # on a synthetic one-coordinate tangent inequality in every replay.
    def check_value(x):ck(x==0 and x<=upper,"zero optimality claim")
    try:check_value(F(1))
    except ValueError:pass
    else:raise ValueError("tampered positive gain accepted")
    try:check_bound([dict(w=F(1),a=(F(1),F(0)),b=(F(0),F(0)),d=(F(1),F(0)))],0,F(0),False,[True],F(0))
    except ValueError:pass
    else:raise ValueError("tampered multiplier accepted")
    C["conditions"]+=1;C["global_risk_preserved"]+=1;C["secondary_certificates"]+=1;C["tamper_rejected"]+=1;C["no_change_conditions"]+=1;C["lp_segments"]+=len(expect)
    extra["fresh_tangent_certificates"]+=1;extra["nonzero_fresh_multiplier"]+=int(lam!=0);extra["interior_conditions"]+=int(interior)
    return dict(penalty=stored["penalty"],fee=stored["fee"],parent_value=str(V),dual_prior=str(q),axis=axis,budget=str(budget),eligible_count=sum(eligible),tangent_multiplier=str(lam),multiplier_interval=[None if lo is None else str(lo),None if hi is None else str(hi)],secondary_upper_bound="0",primal_value="0")
def compare(out,s,i,z,a,ps,pi,zz,dst):
    M,rows=archive(out,zz);C,P,R,T,k=binder().inputs(out,s,i,z,a,ps,pi);ver=k.verifier()
    counts=Counter(dict.fromkeys(EXPECTED,0));extra=Counter(dict.fromkeys(("strict_positive_dual_patches","strict_on_dual_face_patches","positive_tangent_on_dual_face","fresh_tangent_certificates","nonzero_fresh_multiplier","interior_conditions"),0))
    witnesses=[]
    for c,p,r,t,row in zip(C,P,R,T,rows,strict=True):
        ck(c["scenario_id"]==p["scenario_id"]==r["scenario_id"]==t["scenario_id"]==row["scenario_id"],"case identity")
        ck(len(c["priors"])==len(row["priors"])==len(t["priors"])==3,"prior coverage")
        priors=[]
        for pr,pp,tp,rp in zip(c["priors"],p["priors"],t["priors"],row["priors"],strict=True):
            ck(pr["original_prior"]==tp["original_prior"]==rp["original_prior"] and len(rp["conditions"])==9,"prior identity")
            E=ver.Experiment(c,pr,pp);w=[]
            for pen,fee in product((F(0),F(1,2),F(1)),(F(0),F(1,64),F(1,16))):
                old=[x for x in r["conditions"] if F(x["original_prior"])==F(pr["original_prior"]) and F(x["penalty"])==pen and F(x["fee"])==fee]
                tc=[x for x in tp["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
                rc=[x for x in rp["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
                ck(len(old)==len(tc)==len(rc)==1,"condition domain")
                g=ver.Audit(E,pen,fee);w.append(condition(g,tc[0],old[0],rc[0],k,counts,extra))
            priors.append(dict(original_prior=pr["original_prior"],conditions=w));ver.Audit.scalar.cache_clear()
        witnesses.append(dict(scenario_id=row["scenario_id"],priors=priors))
    counts["cases"]=len(rows)
    ck(dict(counts)==EXPECTED and all(M["summary"][k]==v for k,v in counts.items()) and M["summary"]["maximum_secondary_gain"]=="0" and M["summary"]["maximum_gain_case"] is None,"aggregate")
    ck(extra["fresh_tangent_certificates"]==648 and extra["strict_positive_dual_patches"]+extra["strict_on_dual_face_patches"]==238,"extra counts")
    put(dst,dict(status="R74_INDEPENDENT_ZERO_GAIN_PASS",counts=dict(counts),independent_tangent_counts=dict(extra),tangent_certificates=witnesses,sandbox_manifest_sha256=MAN,sandbox_zip_sha256=ZIP,case_hashes=[x["sha256"] for x in M["case_index"]],independent_core_import=False,independent_optimizer_import=False,runner=rd(out/"r72-runner-identity.json"),**FLAGS))
def audit(out):
    a=out/"r74-independent-normal.json";b=out/"r74-independent-optimized.json";x=rd(a)
    ck(a.read_bytes()==b.read_bytes() and x["status"]=="R74_INDEPENDENT_ZERO_GAIN_PASS" and x["counts"]==EXPECTED and x["independent_core_import"] is False and x["independent_optimizer_import"] is False and x["independent_tangent_counts"]["fresh_tangent_certificates"]==648 and len(x["case_hashes"])==24,"independent process equality")
    put(out/"r74-independent-audit.json",dict(status="R74_INDEPENDENT_AUDIT_PASS",counts=EXPECTED,independent_tangent_counts=x["independent_tangent_counts"],result_sha256=sha(a.read_bytes()),**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    try:
        ck(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages")
        a=rd(out/"r74-independent-audit.json");x=rd(out/"r74-independent-normal.json")
        ck(a["status"]=="R74_INDEPENDENT_AUDIT_PASS" and a["counts"]==x["counts"]==EXPECTED and a["independent_tangent_counts"]==x["independent_tangent_counts"] and a["result_sha256"]==sha((out/"r74-independent-normal.json").read_bytes())==sha((out/"r74-independent-optimized.json").read_bytes()),"result")
        j=x["runner"];ck(j["run_id"]==int(sc["run_id"]) and j["runner"]==sc["runner"] and j["tested_head"]==sc["tested_head"],"runner");ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R74_INDEPENDENT_PREUPLOAD_PASS" if ok else "R74_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=False,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=rd(p/"receipt.json");sc=scope();st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c=os.environ["COMMIT"];t=os.environ["TREE"];d=os.environ["DIGEST"];ok=False;why=None;res=None
    try:
        ck(pre["status"]=="R74_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"stages")
        ck(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"scope")
        a=rd(out/"final-zip-audit.json");ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==d and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        ck(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        x=rd(p/"r74-independent-normal.json");b=rd(p/"r74-independent-audit.json")
        ck(x["counts"]==b["counts"]==EXPECTED and x["independent_tangent_counts"]==b["independent_tangent_counts"] and b["result_sha256"]==pre["files"]["r74-independent-normal.json"]==pre["files"]["r74-independent-optimized.json"],"final result");res=b["result_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R74_INDEPENDENT_PASS" if ok else "R74_INDEPENDENT_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=ok,artifact_id=os.environ["ARTIFACT"],artifact_digest=d,evidence_commit=c,evidence_tree=t,independent_result_sha256=res,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("compare","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
