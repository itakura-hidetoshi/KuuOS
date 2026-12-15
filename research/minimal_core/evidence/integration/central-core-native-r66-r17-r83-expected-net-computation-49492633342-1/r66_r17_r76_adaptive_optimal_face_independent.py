"""R76 independent ordered transport audit; no R76 runtime/driver import.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Independent reconstruction from pinned R71 data, R75 witnesses and R72 Experiment.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
HEAD="92b39a42382795b9bde91dd8c98d426381c3f197"
D="research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-49469823742-1"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
 future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,
 production_activation=False,current_main_certified=False,structure_update_applied=False)
def ck(x,s):
    if not x:raise ValueError("R76-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def flags(x):
    for k,v in FLAGS.items():ck(x[k] is v,"authority:"+k)
def archive(z,d,digest,size,count,prepin,finalpin,result,respin,status,main):
    p=ROOT/d;f=p.with_name(p.name+"-final-audit");a=rd(p/"receipt.json");b=rd(f/"receipt.json")
    ck(blob((p/"receipt.json").read_bytes())==prepin and blob((f/"receipt.json").read_bytes())==finalpin,"receipt pins")
    ck(b["status"]==status and b["observed_main"]==main and b["artifact_digest"]==digest and b["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"receipt scope")
    ck(z.stat().st_size==size and sha(z.read_bytes())==digest,"archive exact bytes")
    with zipfile.ZipFile(z) as q:
        ns=q.namelist();ck(len(ns)==len(set(ns))==count and set(ns)==set(a["files"])|{"receipt.json"} and q.testzip() is None,"archive domain")
        ck(q.read("receipt.json")== (p/"receipt.json").read_bytes(),"receipt equality")
        for n,h in a["files"].items():
            x=q.read(n);ck(sha(x)==h and x==(p/n).read_bytes(),"member:"+n)
        x=q.read(result);ck(sha(x)==respin and x==q.read(result.replace("normal","optimized")),"report")
        m=json.loads(x);rows=[]
        if result=="r75-normal.json":
            for i,c in enumerate(m["case_index"]):
                n="r75-normal-case-%02d.json"%i;x=q.read(n);ck(c["index"]==i and sha(x)==c["sha256"] and x==q.read(n.replace("normal","optimized")),"case")
                row=json.loads(x);ck(row["scenario_id"]==c["scenario_id"],"case identity");rows.append(row)
        return m,rows
def verifier():
    path=ROOT/"research/minimal_core/integration/r66_r17_r72_dependence_robust_obstruction_bayes_independent.py"
    ck(blob(path.read_bytes())=="c1391941d37b0770c1f441b1abc4e27a4c649d05","evaluator pin")
    spec=importlib.util.spec_from_file_location("r76_independent_r72",path);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def total(x):return sum(x,F(0))
def mass_loss(m,L):return total(a*b for a,b in zip(m,L,strict=True))
class Missing(Exception):pass
def payoff(E,pen,fee,pol):
    # Expand each active conditional branch into an atom with a rational mass.
    # The two fixed hidden models are evaluated separately before local maxima.
    L=[tuple(x+(pen*E.d if a==0 else 0) for x in t) for a,t in enumerate(E.C)]
    def label(a):
        ck(type(a) is int and 0<=a<len(L),"label");return L[a]
    R=[F(0),F(0)];X=F(0);seen=set()
    ck(pol and total(F(x["weight"]) for x in pol)==1,"root simplex")
    for row in pol:
        e,w=row["edge"],F(row["weight"]);ck(type(e) is int and -1<=e<4 and e not in seen and w>0,"root domain");seen.add(e)
        if e==-1:
            x=mass_loss(E.w,label(row["label"]));R[0]+=w*x;R[1]+=w*x;X+=w*x;continue
        R[0]+=w*fee;R[1]+=w*fee;X+=w*fee
        cells={x["cell"]:x for x in row["branches"]}
        ck(len(cells)==len(row["branches"]),"first domain")
        target={j for u,j in E.first if u==e};missing=sorted(target-cells.keys())
        if missing:raise Missing(("first",e,missing))
        for j in sorted(target):
            a=cells[j];q=F(a["upper_weight"]);ck(0<=q<=1,"branch simplex")
            u=[F(0),F(0)];mass=E.first[e,j]
            for weight,action in ((1-q,a["lower_policy"]),(q,a["upper_policy"])):
                if not weight:continue
                jj,f,z=action;ck(jj==j and type(f) is int and -1<=f<4 and f!=e,"action")
                if f==-1:
                    x=mass_loss(mass,label(z));u[0]+=weight*x;u[1]+=weight*x;continue
                mapping=dict(z);ck(len(mapping)==len(z),"terminal duplicate")
                for n in mapping.values():label(n)
                support=set(E.union.get((e,j,f),[]));missing=sorted(support-mapping.keys())
                if missing:raise Missing(("second",e,j,f,missing))
                for m in range(2):
                    u[m]+=weight*(fee*total(mass)+total(mass_loss(E.joint[m][e,j,f,k],label(mapping[k])) for k in sorted(support)))
            for m in range(2):R[m]+=w*u[m]
            X+=w*max(u)
    ck(X>=max(R),"exposure")
    return tuple(R),X
def keyed(row):
    a={(F(p["original_prior"]),F(c["penalty"]),F(c["fee"])):c for p in row["priors"] for c in p["conditions"]}
    ck(len(a)==27 and len(row["priors"])==3 and all(len(p["conditions"])==9 for p in row["priors"]),"condition domain")
    return a
def keystr(k):return list(map(str,k))
def expected(E,source,s,t,V,B,gs,gt):
    axis="+".join(n for n,i in (("prior",0),("penalty",1),("fee",2)) if s[i]!=t[i])
    obs={(False,False):"ABSENT",(True,False):"RESOLVED",(False,True):"EMERGES",(True,True):"PERSISTS"}[bool(gs),bool(gt)]
    ans=dict(source=keystr(s),target=keystr(t),axes=axis,source_obstruction=str(gs),target_obstruction=str(gt),
        obstruction_transition=obs,reconstructed_primary=str(V),reconstructed_secondary=str(B))
    try:r,x=payoff(E,t[1],t[2],source)
    except Missing as e:
        return dict(ans,state="NO_DATA",missing=list(e.args[0]),risk=None,exposure=None,primary_gap=None,secondary_gap=None,reconstruction="TARGET_R75_WITNESS")
    z=max(r)-V;ck(z>=0,"primary certificate")
    h=None if z else x-B;ck(h is None or h>=0,"secondary certificate")
    state="PRIMARY_LOST" if z else "SECONDARY_LOST" if h else "BOTH_PRESERVED"
    return dict(ans,state=state,risk=keystr(r),exposure=str(x),primary_gap=str(z),secondary_gap=None if h is None else str(h),
        reconstruction="SOURCE" if state=="BOTH_PRESERVED" else "TARGET_R75_WITNESS")
def compare(out,r71s,r71i,r75s,r75i,r76s):
    M,rows=archive(r75s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1","794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265",742993,108,"1c67204869da7bc4847908e95ae1245e126514fd","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","R75_SANDBOX_PASS",HIST)
    A,_=archive(r75i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1","8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646",178364,66,"dfd5209e4961798bbbb651d177a520016e4ca8c4","093f514b387653d7284794af96576630a982d66c","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","R75_INDEPENDENT_PASS",HIST)
    B,_=archive(r76s,D,"8f2dce2501426b17524d80c21131e95adbc9f78180a3ff25526f8ece3a43f23d",644992,18,"85f67269a0a4eebd176c3d85050630e80cc72b0a","2e0575e22d25be512757d1c5fd61e1fbc1484599","r76-normal.json","56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","R76_SANDBOX_PASS",MAIN)
    flags(B);ck(B["independent_runner_certified"] is False and B["historical_main"]==HIST and B["observed_main"]==MAIN and B["horizon"]==2 and B["scope"]=="R75_CERTIFIED_WITNESS_TO_FINITE_TARGET_CONTEXT_NOT_ALL_FACE_POINTS","R76 scope")
    ck(A["status"]=="R75_INDEPENDENT_OPTIMAL_FACE_PASS" and A["case_hashes"]==[x["sha256"] for x in M["case_index"]],"R75 witness binding")
    v=verifier();C,P=v.parent_rows(r71s,r71i);cnt=Counter();obs=Counter();axes=Counter();mx=F(0);ngap=0;tamper=0;casehash=[]
    ck(len(C)==len(P)==len(rows)==len(A["support_certificates"])==len(B["scenarios"])==24,"scenarios")
    for c,p,rr,aa,bb in zip(C,P,rows,A["support_certificates"],B["scenarios"],strict=True):
        ck(len({x["scenario_id"] for x in (c,p,rr,aa,bb)})==1,"scenario")
        S,W=keyed(rr),keyed(aa);ck(S.keys()==W.keys(),"keyed witnesses")
        E={F(pr["original_prior"]):v.Experiment(c,pr,pp) for pr,pp in zip(c["priors"],p["priors"],strict=True)}
        bounds={}
        for k in sorted(S):
            V,X,J=map(F,(W[k]["global_value"],W[k]["minimum_exposure"],W[k]["rectangular_lower_bound"]))
            ck(V==F(S[k]["parent_value"]) and X==F(S[k]["minimum_exposure"]) and V<=J<=X,"parent bounds")
            g=v.Audit(E[k[0]],k[1],k[2]);ck(g.optimum(F(S[k]["parent_dual_prior"]),"adaptive")[0]==V,"primary dual")
            risk,ex=payoff(E[k[0]],k[1],k[2],S[k]["candidate_policy"])
            ck(max(risk)==V and ex==X and keystr(risk)==S[k]["candidate_risk"],"identity replay")
            bounds[k]=(V,X,X-J);ngap+=int(X>J);cnt["identity_verified"]+=1
        v.Audit.scalar.cache_clear()
        expected_rows=[]
        for s,t in permutations(sorted(S),2):
            V,X,gap=bounds[t]
            a=expected(E[t[0]],S[s]["candidate_policy"],s,t,V,X,bounds[s][2],gap)
            expected_rows.append(a);cnt[a["state"]]+=1;obs[a["obstruction_transition"]]+=1;axes[a["axes"]+"|"+a["state"]]+=1
            if a["primary_gap"] is not None:mx=max(mx,F(a["primary_gap"]))
        ck(len(bb["transitions"])==702 and bb["transitions"]==expected_rows,"exact ordered transition rows")
        # Reject a changed outcome for every scenario, including same aggregate
        # row count. Comparison is of complete independently reconstructed data.
        bad=dict(bb["transitions"][0],reconstructed_primary="999")
        ck(bad!=expected_rows[0],"tamper rejection");tamper+=1
        casehash.append(sha(json.dumps(expected_rows,sort_keys=True,separators=(",",":")).encode()))
    ck(dict(cnt)==B["counts"] and dict(obs)==B["obstruction_transitions"] and dict(axes)==B["axis_counts"] and str(mx)==B["maximum_primary_gap"] and ngap==B["strict_obstruction_contexts"]==145,"aggregate")
    ck(dict(cnt)=={"identity_verified":648,"BOTH_PRESERVED":3787,"PRIMARY_LOST":13021,"SECONDARY_LOST":40} and sum(obs.values())==16848 and tamper==24,"fixed coverage")
    put(out,dict(status="R76_INDEPENDENT_TRANSPORT_PASS",historical_main=HIST,observed_main=MAIN,
        counts=dict(cnt),axis_counts=dict(axes),obstruction_transitions=dict(obs),maximum_primary_gap=str(mx),strict_obstruction_contexts=ngap,
        exact_transition_rows=16848,independently_replayed_target_witnesses=648,tamper_rejected_cases=tamper,case_hashes=casehash,
        independent_core_import=False,independent_driver_import=False,
        sandbox_result_sha256="56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4",
        secondary_bound_scope="FIXED_R75_INDEPENDENT_CERTIFICATES_NOT_NEW_OPTIMIZATION",
        independent_runner_certified=False,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")};ok=False;why=None;h=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages")
        a=(out/"r76-independent-normal.json").read_bytes();ck(a==(out/"r76-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(a);flags(x);ck(x["status"]=="R76_INDEPENDENT_TRANSPORT_PASS" and x["exact_transition_rows"]==16848 and x["independently_replayed_target_witnesses"]==648,"result")
        h=sha(a);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R76_INDEPENDENT_PREUPLOAD_PASS" if ok else "R76_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=h,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"];ok=False;why=None
    try:
        ck(p["status"]=="R76_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R76_INDEPENDENT_PASS" if ok else "R76_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:];ck(op in ("compare","preupload","final"),"command");globals()[op](*(Path(x).resolve() for x in args))
