"""R79 finite offline non-myopic search experiment.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
R78 is the exact H=1 comparator. Full journals are generated and hashed;
per-order summaries and first non-myopic query witnesses are persisted.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="d39a989ab23117636a1dcb2fba3d27df162a8229"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,
 structure_update_applied=False,independent_runner_certified=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
def ck(x,s):
    if not x:raise ValueError("R79-driver:"+s)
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
def cost(c,r):return c["probes"]+r*c["acquired"]
def solve(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r79_parent_reader","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
    m=load("runtime/kuuos_native_active_self_organization_non_myopic_resource_aware_v0_40.py","r79_core");tests=m.selftest()
    M,rows=a.archive(r75s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1","794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265",742993,108,"1c67204869da7bc4847908e95ae1245e126514fd","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","R75_SANDBOX_PASS",HIST)
    A,_=a.archive(r75i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1","8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646",178364,66,"dfd5209e4961798bbbb651d177a520016e4ca8c4","093f514b387653d7284794af96576630a982d66c","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","R75_INDEPENDENT_PASS",HIST)
    B,_=a.archive(r76s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-49469823742-1","8f2dce2501426b17524d80c21131e95adbc9f78180a3ff25526f8ece3a43f23d",644992,18,"85f67269a0a4eebd176c3d85050630e80cc72b0a","2e0575e22d25be512757d1c5fd61e1fbc1484599","r76-normal.json","56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","R76_SANDBOX_PASS",MAIN)
    I,_=a.archive(r76i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-independent-49470533665-1","ef8e039b5a6bd257cc1bd942639a7a3ce521266330d05d91dc912794aaaf9d3a",34335,23,"0624a8ef5f2b85b6eda07beeadd7174f0ed85f99","e218a190d98de40318c79d7d8a5ed0d435713fa8","r76-independent-normal.json","1a9e1f303804b16e5b6a8d23c26325083bb6c56bca50bc5b6f14955ea887e51c","R76_INDEPENDENT_PASS",MAIN)
    J,_=a.archive(r77s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-49471153797-1","a798af8665cefe6165df8db0ea47d42b8e6f04da690f42395012da69ba1b57ac",2212764,26,"d6c3861c4a7234ca4264f750ed6d1333e7c8a268","2bbe9ff699eb89c6cd0c8559916e24d0a4c70c66","r77-normal.json","e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9","R77_SANDBOX_PASS",MAIN)
    K,_=a.archive(r77i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-independent-49471605154-1","3b1b42c26891b4d0e84122b306db1b706b7b8ceada2a404e2bbf70dc827694c5",68609,31,"5ffe27df93a6d90c186c6a7aede8e025911dd5b6","26fdad024d4c757ddc3d9b454cee8c57cd4aa9d6","r77-independent-normal.json","b0e1c14118525df1dd264d2a38f41931a3161978f1bb257c75410a54368068e1","R77_INDEPENDENT_PASS",MAIN)
    ck(A["case_hashes"]==[x["sha256"] for x in M["case_index"]] and I["status"]=="R76_INDEPENDENT_TRANSPORT_PASS" and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848,"R76 binding")
    ck(K["status"]=="R77_INDEPENDENT_MEMORY_PASS" and K["sandbox_result_sha256"]=="e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9" and K["counts"]==J["counts"] and K["comparison"]==J["comparison"] and K["exact_journal_events"]==15552 and K["exact_order_comparisons"]==288,"R77 binding")
    ck(len(rows)==len(A["support_certificates"])==len(B["scenarios"])==len(I["case_hashes"])==len(J["scenarios"])==len(K["scenario_proofs"])==24,"case domain")
    Q,_=a.archive(r78s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r78-resource-aware-adaptive-memory-r2-49472715890-1","4534802e256d9d2987da6f0664d9abb5f7df8dffe852568bb7658b28382a7a71",2099210,91,"0fd618f5681923027060bd0ac9999fa2a6fece13","61e99ede7dc7194ab445f56624a0baf68ffebcf4","r78-normal.json","d533cc3e4878eba9e8f25121a0156e8ba099f1bbae889554aaf8a4e6f65bb634","R78_R2_SANDBOX_PASS",MAIN)
    a.flags(Q);ck(Q["independent_runner_certified"] is False and Q["status"]=="R78_RESOURCE_AWARE_ADAPTIVE_MEMORY_RESEARCH" and Q["repair"]=="R1_ZERO_PROBE_COUNTER_SERIALIZATION" and Q["r1_failed_zip_sha256"]=="6ac29794cd243ff132d6960043d586872c726026f8b76484a62d97c954fbc9be" and Q["selftest"]["explicit_zero_probe_cases"]==4,"R2 scope")
    ck(Q["event_count"]==69984 and Q["order_count"]==288 and Q["ratios"]==list(RATIOS) and len(Q["case_index"])==24,"R78 domain")
    ck(Q["no_future_rows_for_selection"] is True and Q["unqueried_is_not_impossible"] is True and Q["archive_deletion"] is False,"memory authority scope")
    T,_=a.archive(r78i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r78-resource-aware-adaptive-memory-r2-independent-49473253833-1","ca5d4b44a53418edf32c12d8c3a4a64c27d7d20f235134465d64b20e9f6d4209",116688,48,"d89a795daf0c7331bc88ea672a15e7f01e807136","a1589300466a2aab1e9c86e00dbe4e96ffc4baef","r78-independent-normal.json","af29236a5a349e93ac7ae3244d783db0975a2d8f28ef2fb7c143953973931480","R78_R2_INDEPENDENT_PASS",MAIN)
    ck(T["status"]=="R78_R2_INDEPENDENT_RESOURCE_MEMORY_PASS" and T["sandbox_result_sha256"]=="d533cc3e4878eba9e8f25121a0156e8ba099f1bbae889554aaf8a4e6f65bb634" and T["counts"]==Q["counts"] and T["hypothetical_costs"]==Q["hypothetical_costs"] and T["paired_cost_outcomes"]==Q["paired_cost_outcomes"] and T["exact_journal_events"]==69984 and T["exact_probe_records"]==92423 and len(T["scenario_proofs"])==24,"R78 independent scope")
    names=[(H,r) for H in HORIZONS for r in RATIOS];agg={n:Counter() for n in names};look={n:Counter() for n in names};wins={n:Counter() for n in names if n[0]>1};index=[];one=0;example=None
    with zipfile.ZipFile(r78s) as z:
        for i,(row,c,b,q,proof,idx,tp) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],K["scenario_proofs"],Q["case_index"],T["scenario_proofs"],strict=True)):
            raw=z.read("r78-normal-case-%02d.json"%i)
            ck(raw==z.read("r78-optimized-case-%02d.json"%i) and sha(raw)==idx["sha256"]==tp["case_sha256"] and idx["index"]==i,"R78 case bytes")
            prev=json.loads(raw)
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],q["scenario_id"],proof["scenario_id"],idx["scenario_id"],tp["scenario_id"],prev["scenario_id"]})==1,"scenario identity")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in q["orders"]]==proof["order_hashes"] and [j.h(o) for o in prev["orders"]]==tp["order_hashes"],"certified parent rows")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"context relation")
            def probe(s,t):
                return p.classify(R[s,t],*C[t])
            def acquire(t,s):
                V,X,O=C[t]
                if s is None:
                    ck(F(S[t]["parent_value"])==V and F(S[t]["minimum_exposure"])==X and max(j.k(S[t]["candidate_risk"]))==V,"fallback certificate")
                else:ck(probe(s,t)[0]=="BOTH_PRESERVED","reuse certificate")
                return O
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)];ck(len(prev["orders"])==12,"order count")
            orders=[]
            for (ax,rev),old in zip(specs,prev["orders"],strict=True):
                ck(old["axes"]==list(ax) and old["reverse"]==rev,"order identity")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev);results={};baseline={}
                for H,r in names:
                    x=m.run(order,r,H,probe,acquire);cnt=x["counts"];lc=x["lookahead_counts"];agg[H,r].update(cnt);look[H,r].update(lc);v=cost(cnt,r)
                    if H==1:
                        ck(m.projection(x)==old["runs"]["ADAPTIVE_"+str(r)] and lc["nonmyopic_probes"]==0,"exact R78 H=1 replay")
                        one+=1;baseline[r]=v
                    else:
                        wins[H,r]["WIN" if v<baseline[r] else "LOSS" if v>baseline[r] else "TIE"]+=1
                    w=None
                    if lc["nonmyopic_probes"]:
                        for e,f in zip(x["journal"],x["forecast"],strict=True):
                            hits=[t for t in f if t["action"]=="QUERY" and F(t["immediate_gain"])<=0]
                            if hits:
                                w=dict(target=e["target"],probe=hits[0],memory_before=e["memory_before"]);break
                        ck(w is not None,"nonmyopic witness")
                        if example is None:example=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,H=H,ratio=r,**w)
                    results[str(H)+":"+str(r)]=dict(counts=cnt,lookahead_counts=lc,cost=v,full_journal_sha256=j.h(x),first_nonmyopic_probe=w)
                orders.append(dict(axes=list(ax),reverse=rev,runs=results))
            f=casepath(out,i);put(f,dict(scenario_id=row["scenario_id"],orders=orders));index.append(dict(index=i,scenario_id=row["scenario_id"],sha256=sha(f.read_bytes())))
    ck(one==1728 and all(c["events"]==7776==c["acquired"]+c["reused"] and c["obstructed_target"]==1740 for c in agg.values()),"complete evaluation")
    ck(all(dict(agg[1,r])==Q["counts"]["ADAPTIVE_"+str(r)] for r in RATIOS),"R78 aggregate limit")
    ck(all(sum(x.values())==288 for x in wins.values()),"paired comparison coverage")
    key=lambda n:str(n[0])+":"+str(n[1])
    table={str(r):{str(H):cost(agg[H,r],r) for H in HORIZONS} for r in RATIOS}
    put(out,dict(status="R79_NON_MYOPIC_RESOURCE_AWARE_RESEARCH",historical_main=HIST,observed_main=MAIN,parent=PARENT,
        scope="EXACT_SINGLE_GROUP_BETA_BELLMAN_PROXY_AND_CAUSAL_RECEDING_HORIZON_REPLAY",
        candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",
        predictive_model="ONE_QUERY_OR_ACQUISITION_PER_HYPOTHETICAL_SAME_GROUP_FUTURE_OPPORTUNITY",
        future_context_labels_used=False,future_outcomes_used=False,horizon_clipped_to_remaining_context_count=True,
        actual_memory_state_bellman_optimality=False,query_cost_includes_certification=True,
        real_probability_calibration="NO_DATA",real_cost_calibration="NO_DATA",archive_deletion=False,
        unqueried_is_not_impossible=True,fallback="FIXED_R75_WITNESS_NOT_NEW_SOLVER",
        horizons=list(HORIZONS),ratios=list(RATIOS),event_count=186624,order_count=288,exact_R78_limit_runs=one,
        counts={key(n):dict(c) for n,c in agg.items()},lookahead_counts={key(n):dict(c) for n,c in look.items()},
        hypothetical_costs=table,paired_cost_outcomes={key(n):dict(c) for n,c in wins.items()},
        first_nonmyopic_probe=example,case_index=index,selftest=tests,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r79-normal.json").read_bytes();ck(b==(out/"r79-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R79_NON_MYOPIC_RESOURCE_AWARE_RESEARCH" and x["event_count"]==186624 and x["order_count"]==288,"result")
        ck(x["exact_R78_limit_runs"]==1728 and x["selftest"]["exact_tree_checks"]==384 and len(x["case_index"])==24,"R78 limit and finite tree tests")
        for i,z in enumerate(x["case_index"]):
            p=casepath(out/"r79-normal.json",i);q=casepath(out/"r79-optimized.json",i)
            ck(z["index"]==i and p.read_bytes()==q.read_bytes() and sha(p.read_bytes())==z["sha256"],"case process equality")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R79_SANDBOX_PREUPLOAD_PASS" if ok else "R79_SANDBOX_PREUPLOAD_FAILURE",steps=st,obstruction=why,result_sha256=digest,files=files(out),**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R79_SANDBOX_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R79_SANDBOX_PASS" if ok else "R79_SANDBOX_FAILURE",steps=st,obstruction=why,result_sha256=p["result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
