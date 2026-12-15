"""R80 R2 causal adaptive predictive horizon.
R2 repairs only the R79 independent archive interface and adds regression checks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Fixed R79 results are retrospective comparators, not selector inputs.
All context-level journals are reconstructed and hashed.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="2896e2e3eff66a5a4f87ad1fb0a01eb0e3794e53"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,
 structure_update_applied=False,independent_runner_certified=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
MODES=("FIXED_1","GLOBAL","SIZE_STRATIFIED")
def ck(x,s):
    if not x:raise ValueError("R80-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,separators=(",",":"),allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=ROOT/path;ck(pin is None or blob(p.read_bytes())==pin,"source pin:"+path)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def casepath(p,i):return p.with_name(p.stem+"-case-%02d.json"%i)
def cost(c,A):return c["probes"]+A*c["acquired"]
def archive_interface_regression(archive):
    import ast,inspect
    original=ROOT/"research/minimal_core/integration/r66_r17_r80_adaptive_predictive_horizon.py"
    ck(blob(original.read_bytes())=="e92df7f123c13675c2445fc25836a4740925f0ab","R1 driver pin")
    sig=inspect.signature(archive)
    ck(tuple(sig.parameters)==("z","d","digest","size","count","prepin","finalpin","result","respin","status","main"),"archive interface")
    def calls(path):
        nodes=[x for x in ast.walk(ast.parse(path.read_text())) if isinstance(x,ast.Call) and isinstance(x.func,ast.Attribute) and isinstance(x.func.value,ast.Name) and x.func.value.id=="a" and x.func.attr=="archive"]
        ck(len(nodes)==10,"exact parent archive call domain")
        rejected=[]
        for x in nodes:
            ck(all(k.arg is not None for k in x.keywords),"explicit keyword arguments")
            try:sig.bind(*[None for _ in x.args],**{k.arg:None for k in x.keywords})
            except TypeError as e:rejected.append((x,str(e)))
        return nodes,rejected
    old,fail=calls(original);new,errors=calls(Path(__file__))
    ck(len(fail)==1 and not errors and "main" in fail[0][1] and "r79i" in ast.unparse(fail[0][0]),"R1 signature failure reproduction")
    target=[x for x in new if any(k.arg=="z" and isinstance(k.value,ast.Name) and k.value.id=="r79i" for k in x.keywords)]
    ck(len(target)==1 and len(target[0].args)==0,"named R79 independent arguments")
    n={k.arg:k.value for k in target[0].keywords}
    ck(isinstance(n["count"],ast.Constant) and n["count"].value==59,"fixed member count")
    return dict(r1_missing_argument_reproduced=True,r2_archive_calls_bound=10,r79_independent_member_count=59)
def solve(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i,r79s,r79i):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r80_parent_reader","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
    interface=archive_interface_regression(a.archive)
    bellman=load("runtime/kuuos_native_active_self_organization_non_myopic_resource_aware_v0_40.py","r80_fixed_bellman","719a8ce1484f3559c1d38d7d43b015dc5aa109c0");m=load("runtime/kuuos_native_active_self_organization_adaptive_predictive_horizon_v0_41.py","r80_core","cd1afba74c0995b6426c1901afcccee795db05d8");tests=m.selftest(bellman)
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
    U,_=a.archive(r79s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r79-non-myopic-resource-aware-49474555959-1","88fdb5286dd1fc72262b84f9929dae9755ee91da668d018cfae4a882c92bc1eb",875408,102,"682afe2b97763f29d9e8b9140b027df597ebc807","3cb9e906e9719000bb9c1aae7bdfc2ce9ee19cc7","r79-normal.json","4d29fedc9d9abbe8cb10b210df73b81fb1d1447f8b5f028eeac5240968e2c683","R79_SANDBOX_PASS",MAIN)
    a.flags(U);ck(U["independent_runner_certified"] is False and U["status"]=="R79_NON_MYOPIC_RESOURCE_AWARE_RESEARCH" and U["actual_memory_state_bellman_optimality"] is False,"candidate scope")
    ck(U["event_count"]==186624 and U["exact_R78_limit_runs"]==1728 and U["order_count"]==288 and U["ratios"]==list(RATIOS) and U["horizons"]==list(HORIZONS) and len(U["case_index"])==24,"candidate domain")
    ck(U["future_context_labels_used"] is False and U["future_outcomes_used"] is False and U["archive_deletion"] is False,"causal scope")
    V79,_=a.archive(z=r79i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r79-non-myopic-resource-aware-independent-49475744867-1",digest="8d74778c36a7a0d023271666aaf60c86d927e87b18b7a6d822b58e20981e34e1",size=152654,count=59,prepin="c97cba19fb5aaa0c47c5fd7464b3d55b7d960c65",finalpin="9a5f926c663cde712824b3748c715cda7f3e5013",result="r79-independent-normal.json",respin="7f33217edb58089f1f59d99736bb03f406b99c906c2163ba70576cd02a245f04",status="R79_INDEPENDENT_PASS",main=MAIN)
    ck(V79["status"]=="R79_INDEPENDENT_NON_MYOPIC_PASS" and V79["sandbox_result_sha256"]=="4d29fedc9d9abbe8cb10b210df73b81fb1d1447f8b5f028eeac5240968e2c683" and V79["exact_full_journal_hashes"]==6912 and V79["exact_journal_events"]==186624 and len(V79["scenario_proofs"])==24,"R79 binding")
    ck(all(V79[k]==U[k] for k in ("counts","lookahead_counts","hypothetical_costs","paired_cost_outcomes","first_nonmyopic_probe")),"R79 independent equality")
    names=[(mode,A0) for mode in MODES for A0 in RATIOS]
    agg={n:Counter() for n in names};selection={n:Counter() for n in names};wins={n:Counter() for n in names};proxy=Counter();switch=Counter();regret=Counter();first=None;one=0;index=[]
    with zipfile.ZipFile(r79s) as z:
        for i,(row,c,b,q,proof,ui,vi) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],K["scenario_proofs"],U["case_index"],V79["scenario_proofs"],strict=True)):
            raw=z.read("r79-normal-case-%02d.json"%i)
            ck(raw==z.read("r79-optimized-case-%02d.json"%i) and sha(raw)==ui["sha256"]==vi["case_sha256"] and ui["index"]==i,"R79 case")
            prev=json.loads(raw)
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],q["scenario_id"],proof["scenario_id"],ui["scenario_id"],vi["scenario_id"],prev["scenario_id"]})==1,"scenario")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in q["orders"]]==proof["order_hashes"] and [j.h(o) for o in prev["orders"]]==vi["order_hashes"],"certified rows")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"relation")
            def probe(s,t):return p.classify(R[s,t],*C[t])
            def acquire(t,s):
                V,X,O=C[t]
                if s is None:ck(F(S[t]["parent_value"])==V and F(S[t]["minimum_exposure"])==X and max(j.k(S[t]["candidate_risk"]))==V,"fallback")
                else:ck(probe(s,t)[0]=="BOTH_PRESERVED","reuse")
                return O
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)];ck(len(prev["orders"])==12,"order coverage")
            orders=[]
            for (ax,rev),old in zip(specs,prev["orders"],strict=True):
                ck(old["axes"]==list(ax) and old["reverse"]==rev,"order")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                results={}
                for mode,A0 in names:
                    x=m.run(order,A0,mode,probe,acquire,bellman)
                    cnt=x["counts"];v=cost(cnt,A0)
                    ck(sum(x["horizon_counts"].values())==27 and sum(e["observed_cost"] for e in x["horizon_journal"])==v,"selector conservation")
                    ck(sum(t["count"] for t in x["feedback_table"])==26 and sum(t["total_cost"] for t in x["feedback_table"])==v-A0,"selected feedback accounting")
                    ck(all(e["execution_permission"] is False for e in x["horizon_journal"]),"authority")
                    n=(mode,A0);agg[n].update(cnt);selection[n].update(x["horizon_counts"]);proxy[n]+=x["planning_work_proxy"];switch[n]+=x["horizon_switches"]
                    # Frozen comparators enter only after the entire run.
                    baseline={H:old["runs"][str(H)+":"+str(A0)]["cost"] for H in HORIZONS}
                    if mode=="FIXED_1":
                        ck(j.h(m.r79_projection(x))==old["runs"]["1:"+str(A0)]["full_journal_sha256"] and v==baseline[1],"exact R79/R78 fixed limit");one+=1
                    for H,y in baseline.items():wins[n][str(H)+"|"+("WIN" if v<y else "LOSS" if v>y else "TIE")]+=1
                    regret[n]+=v-min(baseline.values())
                    w=next((e for e in x["horizon_journal"] if e["chosen"]>1 and e["eligible"]),None)
                    if first is None and mode!="FIXED_1" and w is not None:first=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,mode=mode,ratio=A0,decision=w)
                    results[mode+":"+str(A0)]=dict(counts=cnt,horizon_counts=x["horizon_counts"],cost=v,
                        retrospective_fixed_costs={str(H):y for H,y in baseline.items()},signed_gap_to_retrospective_best=v-min(baseline.values()),
                        horizon_switches=x["horizon_switches"],planning_work_proxy=x["planning_work_proxy"],
                        full_journal_sha256=j.h(x),feedback_table=x["feedback_table"],first_deep_choice=w)
                orders.append(dict(axes=list(ax),reverse=rev,runs=results))
            f=casepath(out,i);put(f,dict(scenario_id=row["scenario_id"],orders=orders));index.append(dict(index=i,scenario_id=row["scenario_id"],sha256=sha(f.read_bytes())))
    ck(one==1728 and all(c["events"]==c["acquired"]+c["reused"]==7776 and c["obstructed_target"]==1740 for c in agg.values()),"complete evaluation")
    ck(all(sum(c.values())==7776 for c in selection.values()) and all(sum(c.values())==1152 for c in wins.values()),"selector and pair coverage")
    ck(all(dict(agg["FIXED_1",r])==U["counts"]["1:"+str(r)] for r in RATIOS),"fixed aggregate limit")
    key=lambda n:n[0]+":"+str(n[1])
    table={str(A0):{**{"R79_H"+str(H):U["hypothetical_costs"][str(A0)][str(H)] for H in HORIZONS},**{mode:cost(agg[mode,A0],A0) for mode in MODES}} for A0 in RATIOS}
    put(out,dict(status="R80_ADAPTIVE_PREDICTIVE_HORIZON_RESEARCH",observed_main=MAIN,historical_main=HIST,parent=PARENT,
      scope="FINITE_OFFLINE_CAUSAL_SELECTED_ARM_FEEDBACK_ON_R79_PREDICTIVE_PROXY",candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",
      selector="OPTIMISTIC_ZERO_COST_PSEUDOCOUNT_MINIMIZATION",selection_feedback="ONLY_ACTUALLY_CHOSEN_EVENT_COST",
      contextual_bucket="CURRENT_ADMITTED_MEMORY_SIZE_1_2_TO_4_5_PLUS",future_context_labels_used=False,future_outcomes_used=False,
      known_remaining_count=True,retrospective_comparators_used_in_selection=False,stationarity_assumed_for_certification=False,
      regret_theorem_claimed=False,planning_work_proxy="SUM_EFFECTIVE_HORIZON_TIMES_RANKED_POOL_SIZE_NOT_RUNTIME",
      real_cost_calibration="NO_DATA",actual_memory_state_bellman_optimality=False,archive_deletion=False,unqueried_is_not_impossible=True,
      modes=list(MODES),ratios=list(RATIOS),horizons=list(HORIZONS),event_count=139968,order_count=288,exact_R79_fixed_limit_runs=one,
      counts={key(n):dict(c) for n,c in agg.items()},horizon_counts={key(n):dict(c) for n,c in selection.items()},
      planning_work_proxy_counts={key(n):proxy[n] for n in names},horizon_switch_counts={key(n):switch[n] for n in names},
      signed_gap_to_retrospective_best={key(n):regret[n] for n in names},hypothetical_costs=table,
      paired_cost_outcomes={key(n):dict(c) for n,c in wins.items()},first_deep_choice=first,case_index=index,selftest=tests,archive_interface=interface,repair="R1_R79_INDEPENDENT_ARCHIVE_MEMBER_COUNT",r1_failed_zip_sha256="aaa6e13b252f9eb2f84700d6a13001444006945da2fdea43f5960700bc94cb49",**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r80-normal.json").read_bytes();ck(b==(out/"r80-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R80_ADAPTIVE_PREDICTIVE_HORIZON_RESEARCH" and x["event_count"]==139968 and x["order_count"]==288,"result")
        ck(x["exact_R79_fixed_limit_runs"]==1728 and x["selftest"]["selected_feedback_only"] is True and len(x["case_index"])==24,"fixed limit and feedback tests")
        ck(x["archive_interface"]==dict(r1_missing_argument_reproduced=True,r2_archive_calls_bound=10,r79_independent_member_count=59) and x["repair"]=="R1_R79_INDEPENDENT_ARCHIVE_MEMBER_COUNT","archive interface regression")
        for i,z in enumerate(x["case_index"]):
            p=casepath(out/"r80-normal.json",i);q=casepath(out/"r80-optimized.json",i)
            ck(z["index"]==i and p.read_bytes()==q.read_bytes() and sha(p.read_bytes())==z["sha256"],"case process equality")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R80_R2_SANDBOX_PREUPLOAD_PASS" if ok else "R80_R2_SANDBOX_PREUPLOAD_FAILURE",steps=st,obstruction=why,result_sha256=digest,files=files(out),**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R80_R2_SANDBOX_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R80_R2_SANDBOX_PASS" if ok else "R80_R2_SANDBOX_FAILURE",steps=st,obstruction=why,result_sha256=p["result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
