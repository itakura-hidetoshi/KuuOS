"""R77 sequential certified-witness memory experiment.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Finite offline replay, not calibrated real-world active inference or new solver.
"""
import hashlib,importlib.util,json,os,sys
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="d25cc6a0a945c5b300d41821d6d586974909ddeb"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
 future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,
 production_activation=False,current_main_certified=False,structure_update_applied=False,
 independent_runner_certified=False)
def ck(x,s):
    if not x:raise ValueError("R77-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=ROOT/path
    ck(pin is None or blob(p.read_bytes())==pin,"source pin:"+path)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def solve(out,r71s,r71i,r75s,r75i,r76s,r76i):
    a=load("research/minimal_core/integration/r66_r17_r76_adaptive_optimal_face_independent.py","r77_parent_archive","9e9b276599fe6d20dd9e39f935948371c5991b7a")
    m=load("runtime/kuuos_native_active_self_organization_adaptive_optimal_face_memory_v0_38.py","r77_core")
    v=a.verifier()
    M,rows=a.archive(r75s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1","794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265",742993,108,"1c67204869da7bc4847908e95ae1245e126514fd","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","R75_SANDBOX_PASS",HIST)
    A,_=a.archive(r75i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1","8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646",178364,66,"dfd5209e4961798bbbb651d177a520016e4ca8c4","093f514b387653d7284794af96576630a982d66c","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","R75_INDEPENDENT_PASS",HIST)
    B,_=a.archive(r76s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-49469823742-1","8f2dce2501426b17524d80c21131e95adbc9f78180a3ff25526f8ece3a43f23d",644992,18,"85f67269a0a4eebd176c3d85050630e80cc72b0a","2e0575e22d25be512757d1c5fd61e1fbc1484599","r76-normal.json","56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","R76_SANDBOX_PASS",MAIN)
    I,_=a.archive(r76i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-independent-49470533665-1","ef8e039b5a6bd257cc1bd942639a7a3ce521266330d05d91dc912794aaaf9d3a",34335,23,"0624a8ef5f2b85b6eda07beeadd7174f0ed85f99","e218a190d98de40318c79d7d8a5ed0d435713fa8","r76-independent-normal.json","1a9e1f303804b16e5b6a8d23c26325083bb6c56bca50bc5b6f14955ea887e51c","R76_INDEPENDENT_PASS",MAIN)
    ck(A["case_hashes"]==[x["sha256"] for x in M["case_index"]] and I["status"]=="R76_INDEPENDENT_TRANSPORT_PASS" and I["sandbox_result_sha256"]=="56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4" and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848,"parent binding")
    C,P=v.parent_rows(r71s,r71i);ck(len(C)==len(P)==len(rows)==len(A["support_certificates"])==len(B["scenarios"])==len(I["case_hashes"])==24,"scenario scope")
    agg={z:Counter() for z in ("ARCHIVE","LAST_ACQUIRED")};summ=Counter();scenarios=[]
    for idx,(c,p,row,w,br) in enumerate(zip(C,P,rows,A["support_certificates"],B["scenarios"],strict=True)):
        ck(len({x["scenario_id"] for x in (c,p,row,w,br)})==1,"identity")
        ck(sha(json.dumps(br["transitions"],sort_keys=True,separators=(",",":")).encode())==I["case_hashes"][idx],"R76 independently bound rows")
        S,W=a.keyed(row),a.keyed(w);ck(S.keys()==W.keys(),"context keys")
        R={(tuple(map(F,x["source"])),tuple(map(F,x["target"]))):x for x in br["transitions"]}
        ck(len(R)==702,"parent transition domain")
        E={F(pr["original_prior"]):v.Experiment(c,pr,pp) for pr,pp in zip(c["priors"],p["priors"],strict=True)}
        def certificate(t):
            z=W[t];V,B,J=map(F,(z["global_value"],z["minimum_exposure"],z["rectangular_lower_bound"]))
            ck(V<=J<=B,"target certificate")
            return V,B,B-J
        acquired=set();cache={};identity_cache=set()
        def score(s,t):
            ck(s in acquired and s!=t,"unadmitted or target witness")
            k=(s,t)
            if k not in cache:
                saved=R[k]
                try:
                    rr,x=a.payoff(E[t[0]],t[1],t[2],S[s]["candidate_policy"])
                    ck(saved["risk"]==list(map(str,rr)) and saved["exposure"]==str(x),"direct replay agrees with R76")
                    cache[k]=((max(rr),x),None)
                except a.Missing as ex:
                    detail=list(ex.args[0]);ck(saved["state"]=="NO_DATA" and saved["missing"]==detail,"undefined support")
                    cache[k]=(None,detail)
            return cache[k]
        def acquire(t,V,B):
            ck(t not in acquired,"duplicate acquisition")
            if t not in identity_cache:
                rr,x=a.payoff(E[t[0]],t[1],t[2],S[t]["candidate_policy"])
                ck(max(rr)==V and x==B and list(map(str,rr))==S[t]["candidate_risk"],"fallback witness")
                identity_cache.add(t)
            acquired.add(t)
        trials=[]
        for axes in permutations(range(3)):
            for reverse in (False,True):
                order=sorted(S,key=lambda k:tuple(k[i] for i in axes),reverse=reverse)
                rs=[]
                for mode in ("ARCHIVE","LAST_ACQUIRED"):
                    acquired.clear();res=m.cycle(order,mode,score,certificate,acquire)
                    ck(acquired=={tuple(map(F,k)) for k in res["acquired_sources"]},"admission journal")
                    agg[mode].update(res["counts"]);rs.append(res)
                n=rs[0]["counts"]["reused"]-rs[1]["counts"]["reused"]
                summ["archive_more_reuse"]+=int(n>0);summ["archive_less_reuse"]+=int(n<0);summ["equal_reuse"]+=int(n==0)
                trials.append(dict(axes=list(axes),reverse=reverse,reuse_difference=n,runs=rs))
        summ["distinct_direct_transport_replays"]+=len(cache);summ["distinct_fallback_witnesses_replayed"]+=len(identity_cache)
        scenarios.append(dict(scenario_id=row["scenario_id"],orders=trials))
    ck(all(x["events"]==7776 and x["reused"]+x["acquired"]==7776 and x["obstructed_target"]==1740 for x in agg.values()),"evaluation coverage")
    ck(sum(summ[k] for k in ("archive_more_reuse","archive_less_reuse","equal_reuse"))==288,"order coverage")
    ck(agg["LAST_ACQUIRED"]["archive_rescue"]==0,"single memory counterfactual")
    put(out,dict(status="R77_ADAPTIVE_OPTIMAL_FACE_MEMORY_RESEARCH",historical_main=HIST,observed_main=MAIN,parent=PARENT,
        scope="FINITE_OFFLINE_CONTEXT_SEQUENCE_RETRIEVAL_WITH_CERTIFIED_FALLBACK",
        candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",ranking="DIRECT_TARGET_PRIMARY_THEN_SECONDARY_THEN_SOURCE_KEY",
        target_certificate_used_only_after_ranking=True,target_witness_used_only_on_acquisition=True,
        fallback="FIXED_R75_WITNESS_NOT_NEW_OPTIMIZATION",cache_scope="SIMULATION_MEMO_OF_ALREADY_REQUESTED_DIRECT_EVALUATIONS",
        memory_retention="APPEND_ONLY_ACQUIRED_SOURCES_AND_FULL_JOURNAL",real_world_calibration="NO_DATA",
        order_count=288,event_count=15552,counts={k:dict(v) for k,v in agg.items()},comparison=dict(summ),
        selftest=m.selftest(),scenarios=scenarios,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r77-normal.json").read_bytes();ck(b==(out/"r77-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R77_ADAPTIVE_OPTIMAL_FACE_MEMORY_RESEARCH" and x["event_count"]==15552 and x["order_count"]==288,"result")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R77_SANDBOX_PREUPLOAD_PASS" if ok else "R77_SANDBOX_PREUPLOAD_FAILURE",steps=st,obstruction=why,result_sha256=digest,files=files(out),**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R77_SANDBOX_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R77_SANDBOX_PASS" if ok else "R77_SANDBOX_FAILURE",steps=st,obstruction=why,result_sha256=p["result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
