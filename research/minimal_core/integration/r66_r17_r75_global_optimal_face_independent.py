"""R75 independent full optimal-face projection certificate audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R75 core or optimizer import. Reuse pinned parent scalar/direct
verifiers and archive binding only. Independent Bellman tie intervals,
separable supporting lower bound, and direct policy reconstruction.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import product
ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
HEAD="252ac3aadfa702c59159c5c7fb3f3b7706d9da26"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1"
ZIP="794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265"
MAN="8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3"
PMAN="0a79d49e01a67d4d445ffae57631418b458210baa4eb3f169f63ba95179fdd1c"
PIR="d52ca4ffa3821f377ae5909b43168a15fe83f91ac24097cdd017d7cef0d0c03a"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
EXPECTED=dict(cases=24,conditions=648,global_value_preserved=648,secondary_certificates=648,
    strict_secondary_gain_conditions=34,no_change_conditions=614,multiple_optimal_roots=257,
    projected_vertices=2659,nondegenerate_local_faces=1084,local_faces=3567,two_vertex_certificates=49,
    two_root_candidates=15,selected_root_distribution_changes=34,selected_same_root_reorganization=0,
    tamper_rejected=648,parent_exposure_strictly_above_global=232,candidate_exposure_strictly_above_global=221)
def ck(x,s):
    if not x:raise ValueError("R75-independent:"+s)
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
def diff(a):return a[0]-a[1]
def phi(d,q):return max((1-q)*d,-q*d)
def load(path,pin,name):
    p=ROOT/path;ck(blob(p.read_bytes())==pin,"source:"+path)
    sp=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(sp);sys.modules[sp.name]=m;sp.loader.exec_module(m);return m
def binder():return load("research/minimal_core/integration/r66_r17_r75_global_optimal_face.py","fe5f8db3d5a63f382bc5635d78bbc069490a616e","r75_archive_only")
def flags(a):
    for k,x in FLAGS.items():ck(a[k] is x,"authority:"+k)
def archive(out,z):
    p=D/"receipt.json";f=D.with_name(D.name+"-final-audit");fp=f/"receipt.json";pre=rd(p);fr=rd(fp)
    ck(blob(p.read_bytes())=="1c67204869da7bc4847908e95ae1245e126514fd" and blob(fp.read_bytes())=="f8bb43fd2f97ebcda6772463d980fa3d5d364f55","receipt pins")
    for r in (pre,fr):
        flags(r);ck(r["tested_head"]==HEAD and r["observed_main"]==MAIN and r["run_id"]=="49468272830" and r["runner"]=="GitHub Actions 1000449867" and r["independent_runner_certified"] is False,"parent scope")
    ck(pre["status"]=="R75_SANDBOX_PREUPLOAD_PASS" and fr["status"]=="R75_SANDBOX_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"parent stages")
    ck(fr["artifact_id"]=="16844969019" and fr["artifact_digest"]==ZIP and fr["result_sha256"]==MAN and fr["evidence_commit"]=="24dd6d5a837d1215b34b8de0974d7c1a657b37a2" and fr["evidence_tree"]=="4f47479e4ef25964f27ab2a2ee5c3b82dad0ccaf","parent archive")
    a=rd(out/"r75-sandbox-zip-audit.json")
    ck(a==rd(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and a["status"]=="R37_UPLOADED_ZIP_PASS" and a["exact_member_count"]==108 and a["zip_sha256"]==ZIP and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh ZIP audit")
    run=rd(out/"49468272830-run.json");jobs=rd(out/"49468272830-jobs.json")["jobs"]
    ck(run["id"]==49468272830 and run["head_sha"]==HEAD and run["status"]=="completed" and run["conclusion"]=="success" and len(jobs)==1 and jobs[0]["id"]==152281966878 and jobs[0]["runner_id"]==1000449867 and jobs[0]["conclusion"]=="success","CI")
    ck(z.stat().st_size==742993 and sha(z.read_bytes())==ZIP,"ZIP bytes")
    now=rd(out/"r72-runner-identity.json")
    with zipfile.ZipFile(z) as a:
        names=a.namelist();ck(len(names)==len(set(names))==108 and set(names)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"member domain")
        ck(a.read("receipt.json")==p.read_bytes(),"receipt bytes")
        for n,h in pre["files"].items():ck(sha(a.read(n))==h and a.read(n)==(D/n).read_bytes(),"member:"+n)
        old=json.loads(a.read("r72-runner-identity.json"))
        ck(old["runner_id"]==1000449867 and old["job_id"]==152281966878 and old["tested_head"]==HEAD and all(old[k]!=now[k] for k in ("runner_id","job_id","run_id","boot","runner")),"distinct runner")
        b=a.read("r75-normal.json");ck(sha(b)==MAN and b==a.read("r75-optimized.json"),"report")
        M=json.loads(b);flags(M)
        ck(M["status"]=="R75_GLOBAL_OPTIMAL_FACE_RESEARCH" and M["parent_manifest_sha256"]==PMAN and M["parent_independent_sha256"]==PIR and M["actual_model_scope"]=="ONE_FIXED_HIDDEN_MODEL" and M["parent_first_action_distribution_fixed"] is False and M["primary_objective"]=="PRESERVE_R72_GLOBAL_MINIMAX_VALUE" and M["secondary_objective"]=="MINIMIZE_R73_ROOT_WEIGHTED_LOCAL_WORST_MODEL_EXPOSURE" and M["secondary_optimality_scope"]=="FULL_MODEL_BLIND_RANDOMIZED_ADAPTIVE_TREE_CLASS_IN_FIXED_R72_EXPERIMENT" and M["optimal_face_representation"]=="EXACT_RISK_PROJECTION_NOT_ENUMERATION_OF_POLICY_IDENTITIES" and M["root_and_branch_randomization"]=="MODEL_BLIND_EX_ANTE" and M["structure_update_applied"] is False and M["repair_applied"] is False and M["real_action_allowed"] is False and M["observation_horizon"]==2 and M["distinct_edges_only"] is True,"model scope")
        rows=[]
        for j,x in enumerate(M["case_index"]):
            n="r75-normal-case-%02d.json"%j;bb=a.read(n)
            ck(x["index"]==j and sha(bb)==x["sha256"] and bb==a.read(n.replace("normal","optimized")),"case hash")
            row=json.loads(bb);flags(row);ck(row["scenario_id"]==x["scenario_id"],"case identity");rows.append(row)
        ck(len(rows)==24,"case coverage")
    return M,rows
def face(g,e,j,q):
    # All scalar-minimizing choices: for each possible continuation,
    # sum independent terminal tie intervals, then union their extremes.
    st=min(g.stop[e,j]);opts={-1:(st,F(0),F(0))}
    for f in range(4):
        if f==e:continue
        c=g.fee*sum(g.E.first[e,j]);lo=hi=F(0)
        for l in g.E.union.get((e,j,f),[]):
            h=(e,j,f,l);rs=list(zip(g.leaf[0][h],g.leaf[1][h],strict=True))
            z=min(weighted(r,q) for r in rs)
            ds=[diff(r) for r in rs if weighted(r,q)==z]
            c+=z;lo+=min(ds);hi+=max(ds)
        opts[f]=(c,lo,hi)
    c=min(x[0] for x in opts.values());a=[f for f,x in opts.items() if x[0]==c]
    l=min(opts[f][1] for f in a);u=max(opts[f][2] for f in a)
    return c,l,u,a
def root_faces(g,k,q,V,stored,C):
    av=g.scalar(q)[0];ck(min(av.values())==V,"primary scalar bound")
    expected_edges=[-1 if s=="STOP" else int(s.split("_")[-1]) for s,x in av.items() if x==V]
    ck(stored["optimal_root_edges"]==expected_edges and [r["edge"] for r in stored["root_faces"]]==expected_edges,"complete root ties")
    roots={};vertices=[]
    for r in stored["root_faces"]:
        e=r["edge"];ck(F(r["scalar"])==V,"root value")
        if e==-1:
            a=r["stop_label"];ck(type(a) is int and 0<=a<len(g.root) and g.root[a]==V,"stop witness")
            roots[e]=[]
            vertices.append(dict(edge=e,kind="STOP",difference="0",excess="0",coordinates=[]));continue
        js=sorted(j for u,j in g.E.first if u==e)
        ck([b["cell"] for b in r["branches"]]==js,"branch domain")
        faces=[]
        for b in r["branches"]:
            j=b["cell"];c,l,u,actions=face(g,e,j,q)
            z=min(max(F(0),l),u)
            ck(F(b["bayes_cost"])==c and v(b["difference_interval"])==(l,u) and F(b["zero_projection"])==z and b["optimal_actions"]==actions,"complete branch tie interval")
            a=k.branch_risk(g,e,j,b["lower_policy"]);d=k.branch_risk(g,e,j,b["upper_policy"])
            ck(a==v(b["lower_risk"]) and d==v(b["upper_risk"]) and diff(a)==l and diff(d)==u and weighted(a,q)==weighted(d,q)==c,"interval endpoint witnesses")
            faces.append((j,c,l,z,u,b));C["local_faces"]+=1;C["nondegenerate_local_faces"]+=int(l!=u)
        ck(g.fee+total(b[1] for b in faces)==V,"root factorization")
        roots[e]=faces
        for kind,t in (("LOWER",2),("ZERO_PROJECTION",3),("UPPER",4)):
            ds=[b[t] for b in faces]
            vertices.append(dict(edge=e,kind=kind,difference=str(total(ds)),excess=str(total(phi(d,q) for d in ds)),coordinates=ss(ds)))
    ck(vertices==stored["projected_vertices"],"projected vertices")
    return roots,vertices
def support(roots,q,lam):
    # For every scalar-optimal conditional policy, its loss difference
    # belongs to [l,u]. Minimize phi(d)-lam*d on that interval directly.
    # A root mixture cannot lower the minimum of these separable bounds.
    return {e:total(min(phi(d,q)-lam*d for d in (b[2],b[3],b[4])) for b in fs) for e,fs in roots.items()}
def bound(q,roots,value,lam):
    ck((q!=0 or lam<=0) and (q!=1 or lam>=0),"dual sign")
    r=support(roots,q,lam);ck(min(r.values())==value,"separable dual bound")
    return r
def allowed(d,q):return d==0 if 0<q<1 else d<=0 if q==0 else d>=0
def policy_exposure(g,k,cert):
    by={}
    for x in cert["components"]:by.setdefault(x["policy"]["edge"],[]).append(x)
    r=F(0)
    for e,cs in by.items():
        w=total(F(c["weight"]) for c in cs)
        if e==-1:
            r+=total(F(c["weight"])*F(c["risk"][0]) for c in cs);continue
        r+=w*g.fee
        for u,j in g.E.first:
            if u!=e:continue
            a=[k.branch_risk(g,e,j,next(b for b in c["policy"]["branches"] if b[0]==j)) for c in cs]
            r+=max(total(F(c["weight"])*x[m] for c,x in zip(cs,a,strict=True)) for m in range(2))
    return r
def condition(g,k,t,old,r74,x,C,X):
    cert=old["adaptive"];V=g.verify(cert,"adaptive");q=F(cert["q"]);base=policy_exposure(g,k,cert)
    ck(V==F(x["parent_value"])==F(t["fixed_model_commitment_value"])==F(r74["parent_value"]) and q==F(x["parent_dual_prior"]) and base==F(t["parent_policy_rectangularized_risk"])==F(x["parent_exposure"]) and F(r74["secondary_gain"])==0 and r74["no_change_selected"] is True,"parent scope")
    roots,vertices=root_faces(g,k,q,V,x,C)
    val=F(x["secondary_excess"]);c=x["certificate"];lam=F(c["dual_multiplier"])
    ck(val==F(c["upper_bound"])==F(c["lower_bound"]) and val>=0,"certificate value")
    lowers=bound(q,roots,val,lam)
    # Verify the saved projected dual interval independently.
    lo=F(0) if q==1 else None;hi=F(0) if q==0 else None
    for a in vertices:
        d,b=F(a["difference"]),F(a["excess"])
        if d>0:
            t0=(b-val)/d;hi=t0 if hi is None else min(hi,t0)
        elif d<0:
            t0=(b-val)/d;lo=t0 if lo is None else max(lo,t0)
        else:ck(b>=val,"zero difference lower bound")
    ck(c["dual_interval"]==[None if z is None else str(z) for z in (lo,hi)] and (lo is None or lam>=lo) and (hi is None or lam<=hi),"dual interval")
    choice=[(i,F(w)) for i,w in c["choice"]]
    ck(1<=len(choice)<=2 and len({i for i,w in choice})==len(choice) and all(type(i) is int and 0<=i<len(vertices) and w>0 for i,w in choice) and total(w for i,w in choice)==1,"primal weights")
    D0=total(w*F(vertices[i]["difference"]) for i,w in choice);B0=total(w*F(vertices[i]["excess"]) for i,w in choice)
    ck(allowed(D0,q) and B0==val,"projected primal")
    by={}
    for i,w in choice:by.setdefault(vertices[i]["edge"],[]).append((vertices[i],w))
    pol=x["candidate_policy"]
    ck([p["edge"] for p in pol]==sorted(by),"root mixture")
    risk=[F(0),F(0)];exposure=F(0)
    for p in pol:
        e=p["edge"];vs=by[e];w=total(a for _,a in vs)
        ck(F(p["weight"])==w,"root weight")
        if e==-1:
            a=p["label"];ck(type(a) is int and 0<=a<len(g.root) and g.root[a]==V,"stop label")
            rr=(V,V);bex=V
        else:
            fs=roots[e];ck([b["cell"] for b in p["branches"]]==[b[0] for b in fs],"candidate branch domain")
            rr=[g.fee,g.fee];bex=g.fee
            for n,(b,f) in enumerate(zip(p["branches"],fs,strict=True)):
                j,s,l,z,u,face_record=f
                d=total(a*F(t["coordinates"][n]) for t,a in vs)/w
                t0=F(b["upper_weight"])
                ck(l<=d<=u and 0<=t0<=1 and d==F(b["difference"]) and d==(1-t0)*l+t0*u,"branch coordinate")
                ck(b["lower_policy"]==face_record["lower_policy"] and b["upper_policy"]==face_record["upper_policy"],"witness provenance")
                a=k.branch_risk(g,e,j,b["lower_policy"]);b1=k.branch_risk(g,e,j,b["upper_policy"])
                br=tuple((1-t0)*r+t0*s0 for r,s0 in zip(a,b1,strict=True))
                ck(br==v(b["risk"]) and weighted(br,q)==s and diff(br)==d,"direct branch replay")
                for m in range(2):rr[m]+=br[m]
                bex+=max(br)
        ck(tuple(rr)==v(p["risk"]) and weighted(rr,q)==V,"direct root replay")
        for m in range(2):risk[m]+=w*rr[m]
        exposure+=w*bex
    ck(tuple(risk)==v(x["candidate_risk"]) and max(risk)==V and diff(risk)==D0 and exposure==V+val==F(x["minimum_exposure"]) and exposure<=base,"direct primal risk and exposure")
    gain=base-exposure;oldroot={}
    for p in cert["components"]:
        e=p["policy"]["edge"];oldroot[e]=oldroot.get(e,F(0))+F(p["weight"])
    newroot={p["edge"]:F(p["weight"]) for p in pol};changed=oldroot!=newroot
    ck(gain==F(x["secondary_gain"]) and x["root_distribution_changed"]==changed and x["selected_structure_change"]==(gain>0) and x["tamper_rejected"] is True and x["structure_update_applied"] is False and x["execution_permission"] is False,"selection")
    try:bound(q,roots,val+1,lam)
    except ValueError:pass
    else:raise ValueError("tampered lower bound accepted")
    # R73 allowed the adversary to reselect after the first history.
    # Its optimal value is a lower bound on this secondary objective.
    rect=F(t["rectangularized_value"]);ck(V<=rect<=exposure,"rectangular relaxation lower bound")
    X["rectangular_lower_bound_attained"]+=int(rect==exposure)
    X["strict_optimal_face_rectangular_gap"]+=int(rect<exposure)
    X["separable_support_certificates"]+=1
    C["conditions"]+=1;C["global_value_preserved"]+=1;C["secondary_certificates"]+=1;C["tamper_rejected"]+=1
    C["strict_secondary_gain_conditions"]+=int(gain>0);C["no_change_conditions"]+=int(gain==0)
    C["multiple_optimal_roots"]+=int(len(roots)>1);C["projected_vertices"]+=len(vertices)
    C["two_vertex_certificates"]+=int(len(choice)==2);C["two_root_candidates"]+=int(len(pol)==2)
    C["selected_root_distribution_changes"]+=int(gain>0 and changed);C["selected_same_root_reorganization"]+=int(gain>0 and not changed)
    C["parent_exposure_strictly_above_global"]+=int(base>V);C["candidate_exposure_strictly_above_global"]+=int(exposure>V)
    return gain,exposure-rect,dict(penalty=x["penalty"],fee=x["fee"],global_value=str(V),parent_exposure=str(base),minimum_exposure=str(exposure),rectangular_lower_bound=str(rect),secondary_excess=str(val),support_multiplier=str(lam),root_support_lower_bounds={str(e):str(z) for e,z in lowers.items()})
def compare(out,s,i,z,a,ps,pi,ts,ti,zz,dst):
    M,rows=archive(out,zz);A,P,R,T,U,k=binder().inputs(out,s,i,z,a,ps,pi,ts,ti);ver=k.verifier()
    counts=Counter(dict.fromkeys(EXPECTED,0));extra=Counter(dict.fromkeys(("rectangular_lower_bound_attained","strict_optimal_face_rectangular_gap","separable_support_certificates"),0))
    maxgain=F(0);example=None;maxgap=F(0);witness=[]
    for c,p,r,t,u,row in zip(A,P,R,T,U,rows,strict=True):
        ck(len({x["scenario_id"] for x in (c,p,r,t,u,row)})==1,"case identity")
        ck(len(c["priors"])==len(row["priors"])==len(t["priors"])==len(u["priors"])==3,"prior domain")
        priors=[]
        for pr,pp,tp,up,rp in zip(c["priors"],p["priors"],t["priors"],u["priors"],row["priors"],strict=True):
            ck(pr["original_prior"]==tp["original_prior"]==up["original_prior"]==rp["original_prior"] and len(rp["conditions"])==9,"prior identity")
            E=ver.Experiment(c,pr,pp);ws=[]
            for pen,fee in product((F(0),F(1,2),F(1)),(F(0),F(1,64),F(1,16))):
                old=[x for x in r["conditions"] if F(x["original_prior"])==F(pr["original_prior"]) and F(x["penalty"])==pen and F(x["fee"])==fee]
                tc=[x for x in tp["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
                uc=[x for x in up["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
                rc=[x for x in rp["conditions"] if F(x["penalty"])==pen and F(x["fee"])==fee]
                ck(len(old)==len(tc)==len(uc)==len(rc)==1,"condition scope")
                g=ver.Audit(E,pen,fee);gain,gap,w=condition(g,k,tc[0],old[0],uc[0],rc[0],counts,extra);ws.append(w)
                maxgap=max(maxgap,gap)
                if gain>maxgain:
                    maxgain=gain;example=dict(scenario_id=row["scenario_id"],original_prior=pr["original_prior"],penalty=str(pen),fee=str(fee),gain=str(gain),parent_exposure=w["parent_exposure"],minimum_exposure=w["minimum_exposure"],global_value=w["global_value"])
            priors.append(dict(original_prior=pr["original_prior"],conditions=ws));ver.Audit.scalar.cache_clear()
        witness.append(dict(scenario_id=row["scenario_id"],priors=priors))
    counts["cases"]=len(rows)
    ck(dict(counts)==EXPECTED and all(M["summary"][k]==v for k,v in counts.items()) and str(maxgain)==M["summary"]["maximum_secondary_gain"]=="53/3584" and example==M["summary"]["maximum_gain_case"],"aggregate")
    ck(extra["separable_support_certificates"]==648 and extra["rectangular_lower_bound_attained"]+extra["strict_optimal_face_rectangular_gap"]==648,"additional coverage")
    put(dst,dict(status="R75_INDEPENDENT_OPTIMAL_FACE_PASS",counts=dict(counts),independent_support_counts=dict(extra),maximum_secondary_gain=str(maxgain),maximum_gain_case=example,maximum_optimal_face_rectangular_gap=str(maxgap),support_certificates=witness,sandbox_manifest_sha256=MAN,sandbox_zip_sha256=ZIP,case_hashes=[x["sha256"] for x in M["case_index"]],independent_core_import=False,independent_optimizer_import=False,runner=rd(out/"r72-runner-identity.json"),**FLAGS))
def audit(out):
    a=out/"r75-independent-normal.json";b=out/"r75-independent-optimized.json";x=rd(a)
    ck(a.read_bytes()==b.read_bytes() and x["status"]=="R75_INDEPENDENT_OPTIMAL_FACE_PASS" and x["counts"]==EXPECTED and x["independent_core_import"] is False and x["independent_optimizer_import"] is False and x["independent_support_counts"]["separable_support_certificates"]==648 and len(x["case_hashes"])==24,"independent process equality")
    put(out/"r75-independent-audit.json",dict(status="R75_INDEPENDENT_AUDIT_PASS",counts=EXPECTED,independent_support_counts=x["independent_support_counts"],maximum_optimal_face_rectangular_gap=x["maximum_optimal_face_rectangular_gap"],result_sha256=sha(a.read_bytes()),**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    try:
        ck(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages")
        a=rd(out/"r75-independent-audit.json");x=rd(out/"r75-independent-normal.json")
        ck(a["status"]=="R75_INDEPENDENT_AUDIT_PASS" and a["counts"]==x["counts"]==EXPECTED and a["independent_support_counts"]==x["independent_support_counts"] and a["result_sha256"]==sha((out/"r75-independent-normal.json").read_bytes())==sha((out/"r75-independent-optimized.json").read_bytes()),"result")
        j=x["runner"];ck(j["run_id"]==int(sc["run_id"]) and j["runner"]==sc["runner"] and j["tested_head"]==sc["tested_head"],"runner");ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R75_INDEPENDENT_PREUPLOAD_PASS" if ok else "R75_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=False,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=rd(p/"receipt.json");sc=scope();st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c=os.environ["COMMIT"];t=os.environ["TREE"];d=os.environ["DIGEST"];ok=False;why=None;res=None
    try:
        ck(pre["status"]=="R75_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"stages")
        ck(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"scope")
        a=rd(out/"final-zip-audit.json");ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==d and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        ck(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        x=rd(p/"r75-independent-normal.json");b=rd(p/"r75-independent-audit.json")
        ck(x["counts"]==b["counts"]==EXPECTED and x["independent_support_counts"]==b["independent_support_counts"] and b["result_sha256"]==pre["files"]["r75-independent-normal.json"]==pre["files"]["r75-independent-optimized.json"],"final result");res=b["result_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R75_INDEPENDENT_PASS" if ok else "R75_INDEPENDENT_FAILURE",steps=st,**sc,**FLAGS,independent_runner_certified=ok,artifact_id=os.environ["ARTIFACT"],artifact_digest=d,evidence_commit=c,evidence_tree=t,independent_result_sha256=res,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("compare","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
