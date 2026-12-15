"""R76 Sandbox: exact ordered witness transport on 24 x 27 contexts.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Reuse exact R75-certified optimum witnesses and R72 model evaluator.
Not a complete face-to-face transport proof or real-world calibration.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import product
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="fbb28a5b588f9a69ab606779de964ce24700d0c0"
S="research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1"
I="research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1"
PINS=("794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265","8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646")
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,
    model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,
    production_activation=False,current_main_certified=False,independent_runner_certified=False,
    structure_update_applied=False)
def ck(ok,s):
    if not ok:raise ValueError("R76-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=ROOT/path
    ck(pin is None or blob(p.read_bytes())==pin,"source pin:"+path)
    sp=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(sp);sys.modules[sp.name]=m;sp.loader.exec_module(m);return m
def archive(path,folder,digest,count,receipt_pin,result,result_sha,final_pin,status):
    d=ROOT/folder;pre=rd(d/"receipt.json");fp=d.with_name(d.name+"-final-audit")/"receipt.json";fr=rd(fp)
    ck(blob((d/"receipt.json").read_bytes())==receipt_pin and blob(fp.read_bytes())==final_pin,"receipt pins")
    ck(fr["status"]==status and fr["observed_main"]==HIST and fr["artifact_digest"]==digest and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"historical receipt")
    ck(sha(path.read_bytes())==digest,"archive digest")
    with zipfile.ZipFile(path) as a:
        ns=a.namelist()
        ck(len(ns)==len(set(ns))==count and set(ns)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"archive domain")
        ck(a.read("receipt.json")== (d/"receipt.json").read_bytes(),"preupload receipt")
        for n,h in pre["files"].items():
            b=a.read(n);ck(sha(b)==h and b==(d/n).read_bytes(),"Git byte binding:"+n)
        b=a.read(result);ck(sha(b)==result_sha and b==a.read(result.replace("normal","optimized")),"result process equality")
        M=json.loads(b)
        if result=="r75-normal.json":
            rows=[]
            for j,x in enumerate(M["case_index"]):
                n="r75-normal-case-%02d.json"%j;bb=a.read(n)
                ck(x["index"]==j and sha(bb)==x["sha256"] and bb==a.read(n.replace("normal","optimized")),"case")
                row=json.loads(bb);ck(row["scenario_id"]==x["scenario_id"],"scenario");rows.append(row)
            return M,rows
        return M
def keyed(row):
    ret={}
    for p in row["priors"]:
        for t in p["conditions"]:
            key=(F(p["original_prior"]),F(t["penalty"]),F(t["fee"]))
            ck(key not in ret,"duplicate condition");ret[key]=t
    ck(len(ret)==27 and all(len(set(k[i] for k in ret))==3 for i in range(3)),"27 condition grid")
    return ret
def solve(out,r71s,r71i,r75s,r75i):
    M,rows=archive(r75s,S,PINS[0],108,"1c67204869da7bc4847908e95ae1245e126514fd","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","R75_SANDBOX_PASS")
    A=archive(r75i,I,PINS[1],66,"dfd5209e4961798bbbb651d177a520016e4ca8c4","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","093f514b387653d7284794af96576630a982d66c","R75_INDEPENDENT_PASS")
    ck(A["status"]=="R75_INDEPENDENT_OPTIMAL_FACE_PASS" and A["case_hashes"]==[x["sha256"] for x in M["case_index"]],"independent binding")
    ck(A["independent_support_counts"]["rectangular_lower_bound_attained"]==503 and A["independent_support_counts"]["strict_optimal_face_rectangular_gap"]==145,"historical obstruction scope")
    v=load("research/minimal_core/integration/r66_r17_r72_dependence_robust_obstruction_bayes_independent.py","r76_parent_eval","c1391941d37b0770c1f441b1abc4e27a4c649d05")
    m=load("runtime/kuuos_native_active_self_organization_adaptive_optimal_face_v0_37.py","r76_transport")
    C,P=v.parent_rows(r71s,r71i)
    counts=Counter();obs=Counter();axes=Counter();maxgap=F(0);obstructions=0;result=[]
    ck(len(C)==len(P)==len(rows)==len(A["support_certificates"])==24,"scenario coverage")
    for c,p,row,a in zip(C,P,rows,A["support_certificates"],strict=True):
        ck(len({z["scenario_id"] for z in (c,p,row,a)})==1,"case identity")
        source=keyed(row);wit=keyed(a);ck(source.keys()==wit.keys(),"witness domain")
        gmap={};vals={};gaps={}
        for pr,pp in zip(c["priors"],p["priors"],strict=True):
            E=v.Experiment(c,pr,pp);alpha=F(pr["original_prior"])
            for k in sorted(k for k in source if k[0]==alpha):
                g=v.Audit(E,k[1],k[2]);t=source[k];w=wit[k]
                V,B,rect=map(F,(w["global_value"],w["minimum_exposure"],w["rectangular_lower_bound"]))
                ck(V==F(t["parent_value"]) and B==F(t["minimum_exposure"]) and V<=rect<=B,"target certificate values")
                ck(g.optimum(F(t["parent_dual_prior"]),"adaptive")[0]==V,"replayed primary lower bound")
                rr,x=m.replay(g,t["candidate_policy"])
                ck(rr==tuple(map(F,t["candidate_risk"])) and max(rr)==V and x==B,"target optimal witness replay")
                gmap[k]=g;vals[k]=(V,B);gaps[k]=B-rect
                obstructions+=int(B>rect);counts["identity_verified"]+=1
            v.Audit.scalar.cache_clear()
        ck(len(gmap)==27,"context model coverage")
        transitions=[]
        for s,t in product(sorted(source),repeat=2):
            if s==t:continue
            V,B=vals[t];x=m.classify(gmap[t],source[s]["candidate_policy"],V,B)
            state=x["state"];axis="+".join(n for j,n in enumerate(("prior","penalty","fee")) if s[j]!=t[j])
            ob=m.obstruction(gaps[s],gaps[t])
            counts[state]+=1;obs[ob]+=1;axes[axis+"|"+state]+=1
            if x["primary_gap"] is not None:maxgap=max(maxgap,F(x["primary_gap"]))
            # Target witness has been directly replayed above. On ties retain source,
            # otherwise reference the verified target witness, never auto-execute.
            chosen="SOURCE" if state=="BOTH_PRESERVED" else "TARGET_R75_WITNESS"
            transitions.append(dict(source=m.ss(s),target=m.ss(t),axes=axis,
                source_obstruction=str(gaps[s]),target_obstruction=str(gaps[t]),obstruction_transition=ob,
                reconstruction=chosen,reconstructed_primary=str(V),reconstructed_secondary=str(B),**x))
        result.append(dict(scenario_id=row["scenario_id"],transitions=transitions))
    ck(counts["identity_verified"]==648 and obstructions==145 and sum(counts[k] for k in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"))==16848 and sum(obs.values())==16848,"complete ordered domain")
    put(out,dict(status="R76_ADAPTIVE_OPTIMAL_FACE_RESEARCH",historical_main=HIST,observed_main=MAIN,parent=PARENT,
        scope="R75_CERTIFIED_WITNESS_TO_FINITE_TARGET_CONTEXT_NOT_ALL_FACE_POINTS",
        candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",horizon=2,
        source_witness="R75_CANDIDATE_POLICY_INCLUDING_TIES_NOT_ACTUAL_ADOPTED_POLICY",
        zero_history_semantics="NO_DATA_IF_NEW_POSITIVE_SUPPORT_UNDEFINED",
        target_secondary_bound="REUSE_R75_INDEPENDENT_CERTIFICATE_IN_EXACT_TARGET_SCOPE",
        actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",
        counts=dict(counts),obstruction_transitions=dict(obs),axis_counts=dict(axes),
        maximum_primary_gap=str(maxgap),strict_obstruction_contexts=obstructions,scenarios=result,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r76-normal.json").read_bytes();ck(b==(out/"r76-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R76_ADAPTIVE_OPTIMAL_FACE_RESEARCH" and x["counts"]["identity_verified"]==648,"result")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R76_SANDBOX_PREUPLOAD_PASS" if ok else "R76_SANDBOX_PREUPLOAD_FAILURE",steps=st,obstruction=why,result_sha256=digest,files=files(out),**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R76_SANDBOX_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R76_SANDBOX_PASS" if ok else "R76_SANDBOX_FAILURE",steps=st,obstruction=why,result_sha256=p["result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
