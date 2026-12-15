"""R78 R2 finite offline resource allocation on certified R76/R77 observations.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
A probe reveals exactly one certified row; future rows are not ranking inputs.
Unit costs are hypothetical, and no new model calibration is asserted.
"""
import hashlib,importlib.util,json,os,sys
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="80822bc4502314b44f1664cc4969dd7aa0ce5b24"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
 future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,
 production_activation=False,current_main_certified=False,structure_update_applied=False,
 independent_runner_certified=False)
RATIOS=(1,2,4,8,16,32)
MODES=("EARLY_ARCHIVE","LAST","ACQUIRE_ONLY")
def ck(x,s):
    if not x:raise ValueError("R78-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,separators=(",",":"),allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=ROOT/path;ck(pin is None or blob(p.read_bytes())==pin,"source pin:"+path)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def casepath(p,i):
    return p.with_name(p.stem+"-case-%02d.json"%i)
def cost(c,ratio):
    return c["probes"]+ratio*c["acquired"]
def solve(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i):
    j=load("research/minimal_core/integration/r66_r17_r77_adaptive_optimal_face_memory_independent.py","r78_r77_reader","ac3332e2e6290b0d0cb025627ad487538519e7d7")
    a=j.parent_reader()
    m=load("runtime/kuuos_native_active_self_organization_resource_aware_adaptive_memory_v0_39_r2.py","r78_r2_core")
    tests=m.selftest()
    # R71 archives are independently byte-audited by the workflow.
    M,rows=a.archive(r75s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1","794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265",742993,108,"1c67204869da7bc4847908e95ae1245e126514fd","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","R75_SANDBOX_PASS",HIST)
    A,_=a.archive(r75i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1","8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646",178364,66,"dfd5209e4961798bbbb651d177a520016e4ca8c4","093f514b387653d7284794af96576630a982d66c","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","R75_INDEPENDENT_PASS",HIST)
    B,_=a.archive(r76s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-49469823742-1","8f2dce2501426b17524d80c21131e95adbc9f78180a3ff25526f8ece3a43f23d",644992,18,"85f67269a0a4eebd176c3d85050630e80cc72b0a","2e0575e22d25be512757d1c5fd61e1fbc1484599","r76-normal.json","56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","R76_SANDBOX_PASS",MAIN)
    I,_=a.archive(r76i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-independent-49470533665-1","ef8e039b5a6bd257cc1bd942639a7a3ce521266330d05d91dc912794aaaf9d3a",34335,23,"0624a8ef5f2b85b6eda07beeadd7174f0ed85f99","e218a190d98de40318c79d7d8a5ed0d435713fa8","r76-independent-normal.json","1a9e1f303804b16e5b6a8d23c26325083bb6c56bca50bc5b6f14955ea887e51c","R76_INDEPENDENT_PASS",MAIN)
    J,_=a.archive(r77s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-49471153797-1","a798af8665cefe6165df8db0ea47d42b8e6f04da690f42395012da69ba1b57ac",2212764,26,"d6c3861c4a7234ca4264f750ed6d1333e7c8a268","2bbe9ff699eb89c6cd0c8559916e24d0a4c70c66","r77-normal.json","e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9","R77_SANDBOX_PASS",MAIN)
    K,_=a.archive(r77i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-independent-49471605154-1","3b1b42c26891b4d0e84122b306db1b706b7b8ceada2a404e2bbf70dc827694c5",68609,31,"5ffe27df93a6d90c186c6a7aede8e025911dd5b6","26fdad024d4c757ddc3d9b454cee8c57cd4aa9d6","r77-independent-normal.json","b0e1c14118525df1dd264d2a38f41931a3161978f1bb257c75410a54368068e1","R77_INDEPENDENT_PASS",MAIN)
    ck(A["case_hashes"]==[x["sha256"] for x in M["case_index"]] and I["status"]=="R76_INDEPENDENT_TRANSPORT_PASS" and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848,"R76 binding")
    ck(K["status"]=="R77_INDEPENDENT_MEMORY_PASS" and K["sandbox_result_sha256"]=="e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9" and K["counts"]==J["counts"] and K["comparison"]==J["comparison"] and K["exact_journal_events"]==15552 and K["exact_order_comparisons"]==288,"R77 binding")
    ck(len(rows)==len(A["support_certificates"])==len(B["scenarios"])==len(I["case_hashes"])==len(J["scenarios"])==len(K["scenario_proofs"])==24,"case domain")
    names=list(MODES)+["ADAPTIVE_"+str(x) for x in RATIOS]
    agg={x:Counter() for x in names};wins={str(x):Counter() for x in RATIOS};index=[]
    for i,(row,c,b,q,proof) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],K["scenario_proofs"],strict=True)):
        ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],q["scenario_id"],proof["scenario_id"]})==1,"case identity")
        ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(x) for x in q["orders"]]==proof["order_hashes"],"independent row hashes")
        C=j.certificate_grid(c);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
        S=a.keyed(row);ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"complete relation")
        def verify(s,t):
            z=R[s,t];V,X,O=C[t]
            ck(F(z["target_obstruction"])==O and F(z["reconstructed_primary"])==V and F(z["reconstructed_secondary"])==X,"target bounds")
            if z["risk"] is None:
                ck(z["state"]=="NO_DATA" and z["exposure"] is None,"missing support")
                return "NO_DATA",z["missing"]
            risk=max(j.k(z["risk"]));ex=F(z["exposure"]);ck(risk>=V and ex>=risk,"risk bounds")
            state="PRIMARY_LOST" if risk>V else "SECONDARY_LOST" if ex>X else "BOTH_PRESERVED"
            ck((risk>V or ex>=X) and state==z["state"],"certified classification")
            return state,None
        # The evaluation callback exposes only the currently requested row.
        # Acquisition callback checks either the hit or exact R75 fallback.
        def acquire(t,s):
            V,X,O=C[t]
            if s is None:
                ck(F(S[t]["parent_value"])==V and F(S[t]["minimum_exposure"])==X and max(j.k(S[t]["candidate_risk"]))==V,"fallback")
            else:ck(verify(s,t)[0]=="BOTH_PRESERVED","selected reuse")
            return O
        orders=[]
        for (ax,rev),stored in zip(((ax,rev) for ax in permutations(range(3)) for rev in (False,True)),q["orders"],strict=True):
            order=sorted(C,key=lambda z:tuple(z[x] for x in ax),reverse=rev)
            ck(stored["axes"]==list(ax) and stored["reverse"]==rev,"order")
            prior={x["mode"]:x for x in stored["runs"]};results={}
            for mode in MODES:
                res=m.run(order,mode,F(1),verify,acquire);results[mode]=res;agg[mode].update(res["counts"])
            for new,old in (("EARLY_ARCHIVE","ARCHIVE"),("LAST","LAST_ACQUIRED")):
                n=results[new];o=prior[old]
                ck(n["acquired"]==o["acquired_sources"] and all(n["counts"][x]==o["counts"][x] for x in ("reused","acquired","obstructed_reuse")) and n["counts"]["probes"]<=o["counts"]["probes"],"R77 baseline equivalence")
            for ratio in RATIOS:
                name="ADAPTIVE_"+str(ratio);res=m.run(order,"ADAPTIVE",F(ratio),verify,acquire);results[name]=res;agg[name].update(res["counts"])
                z=cost(res["counts"],ratio);base={x:cost(results[x]["counts"],ratio) for x in MODES}
                base["R77_EXHAUSTIVE"]=cost(prior["ARCHIVE"]["counts"],ratio)
                for label,v in base.items():
                    wins[str(ratio)][label+"|"+("WIN" if z<v else "LOSS" if z>v else "TIE")]+=1
            orders.append(dict(axes=list(ax),reverse=rev,runs=results))
        data=dict(scenario_id=q["scenario_id"],orders=orders)
        f=casepath(out,i);put(f,data);index.append(dict(index=i,scenario_id=q["scenario_id"],sha256=sha(f.read_bytes())))
    ck(all(x["events"]==7776==x["acquired"]+x["reused"] and x["obstructed_target"]==1740 for x in agg.values()),"coverage")
    ck(agg["EARLY_ARCHIVE"]["reused"]==5826 and agg["LAST"]["reused"]==2791 and agg["ACQUIRE_ONLY"]["acquired"]==7776 and agg["LAST"]["probes"]==7488,"baseline")
    table={}
    for ratio in RATIOS:
        v={x:cost(agg[x],ratio) for x in MODES}
        v["R77_EXHAUSTIVE"]=cost(J["counts"]["ARCHIVE"],ratio);v["ADAPTIVE"]=cost(agg["ADAPTIVE_"+str(ratio)],ratio)
        ck(sum(wins[str(ratio)].values())==288*4,"paired comparison")
        table[str(ratio)]=v
    put(out,dict(status="R78_RESOURCE_AWARE_ADAPTIVE_MEMORY_RESEARCH",historical_main=HIST,observed_main=MAIN,parent=PARENT,
        scope="FINITE_OFFLINE_CAUSAL_QUERY_SIMULATION_ON_CERTIFIED_R76_R77_CONTEXTS",candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",
        search_rule="BETA_1_1_PREDICTIVE_PER_CHANGED_AXIS_MASK_STRICT_ONE_STEP_EXPECTED_SAVING",
        query_cost_includes_certification=True,prior_calibration="NO_DATA",real_cost_calibration="NO_DATA",
        no_future_rows_for_selection=True,unqueried_is_not_impossible=True,archive_deletion=False,
        cost_model="PROBES_PLUS_RATIO_TIMES_ACQUISITIONS_NOT_MEASURED_RUNTIME",
        fallback="FIXED_R75_WITNESS_NOT_NEW_SOLVER",ratios=list(RATIOS),order_count=288,event_count=69984,
        counts={x:dict(v) for x,v in agg.items()},hypothetical_costs=table,paired_cost_outcomes={k:dict(v) for k,v in wins.items()},
        case_index=index,selftest=tests,repair="R1_ZERO_PROBE_COUNTER_SERIALIZATION",r1_failed_zip_sha256="6ac29794cd243ff132d6960043d586872c726026f8b76484a62d97c954fbc9be",**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r78-normal.json").read_bytes();ck(b==(out/"r78-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R78_RESOURCE_AWARE_ADAPTIVE_MEMORY_RESEARCH" and x["event_count"]==69984 and x["order_count"]==288,"result")
        ck(x["repair"]=="R1_ZERO_PROBE_COUNTER_SERIALIZATION" and x["selftest"]["explicit_zero_probe_cases"]==4 and len(x["case_index"])==24,"repair regression and case index")
        for i,z in enumerate(x["case_index"]):
            p=casepath(out/"r78-normal.json",i);q=casepath(out/"r78-optimized.json",i)
            ck(z["index"]==i and p.read_bytes()==q.read_bytes() and sha(p.read_bytes())==z["sha256"],"case process equality")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R78_R2_SANDBOX_PREUPLOAD_PASS" if ok else "R78_R2_SANDBOX_PREUPLOAD_FAILURE",steps=st,obstruction=why,result_sha256=digest,files=files(out),**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R78_R2_SANDBOX_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R78_R2_SANDBOX_PASS" if ok else "R78_R2_SANDBOX_FAILURE",steps=st,obstruction=why,result_sha256=p["result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
