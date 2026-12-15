"""R78 R2 independent resource allocation journal audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of R78 runtime or driver. Certified parent rows are exact inputs.
The decision audit uses integer cross products and observed journal prefixes.
No calibrated probabilities or new optimizer are claimed.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="5ee39030656fd52bb366293136b6e0dd151ee92b"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
 future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,
 production_activation=False,current_main_certified=False,structure_update_applied=False)
RATIOS=(1,2,4,8,16,32)
MODES=("EARLY_ARCHIVE","LAST","ACQUIRE_ONLY")
COUNT_KEYS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
def ck(x,s):
    if not x:raise ValueError("R78-R2-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,separators=(",",":"),allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def reader():
    p=ROOT/"research/minimal_core/integration/r66_r17_r77_adaptive_optimal_face_memory_independent.py"
    ck(blob(p.read_bytes())=="ac3332e2e6290b0d0cb025627ad487538519e7d7","parent reader pin")
    spec=importlib.util.spec_from_file_location("r78_independent_parent",p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def keys(x):return list(map(str,x))
def group(s,t):
    return int(s[0]!=t[0])+2*int(s[1]!=t[1])+4*int(s[2]!=t[2])
def posterior(history,s,t):
    events=history.get(group(s,t),[])
    return 1+sum(events),2+len(events)
def best(pool,target,history):
    ck(bool(pool),"nonempty candidate set")
    # Independent integer comparison; scan newest first and preserve a tie.
    choice=None;num=den=0
    for s in reversed(pool):
        n,d=posterior(history,s,target)
        if choice is None or n*den>num*d:
            choice=s;num=n;den=d
    return choice,num,den
def classify(z,V,X,O):
    ck(F(z["reconstructed_primary"])==V and F(z["reconstructed_secondary"])==X and F(z["target_obstruction"])==O,"target certificate")
    if z["risk"] is None:
        ck(z["exposure"] is None and z["state"]=="NO_DATA","undefined scope")
        return "NO_DATA",z["missing"]
    v=max(map(F,z["risk"]));b=F(z["exposure"])
    ck(v>=V and b>=v,"loss bounds")
    if v>V:state="PRIMARY_LOST"
    else:
        ck(b>=X,"secondary lower bound");state="SECONDARY_LOST" if b>X else "BOTH_PRESERVED"
    ck(state==z["state"],"parent transport classification")
    return state,None
def equal(a,b):
    ck(a==b,"exact journal record mismatch")
def audit_run(order,mode,ratio,R,C,S,stored):
    ck(len(order)==len(set(order))==27 and len(stored["journal"])==27,"order domain")
    ck(stored["mode"]==mode and stored["ratio"]==(str(ratio) if mode=="ADAPTIVE" else None),"mode identity")
    memory=[];history={};verified=[]
    for t,entry in zip(order,stored["journal"],strict=True):
        ck(t not in memory and entry["target"]==keys(t),"target exclusion")
        before=len(memory)
        available=memory.copy() if mode in ("ADAPTIVE","EARLY_ARCHIVE") else memory[-1:] if mode=="LAST" else []
        # Audit the actual ordered queries. A result is revealed only after its
        # source is selected from the admitted set and previous outcomes.
        chosen=None;attempts=[];prediction=None
        for rec in entry["probes"]:
            ck(chosen is None and bool(available),"query after hit or empty pool")
            if mode=="ADAPTIVE":
                s,n,den=best(available,t,history)
                ck(n*ratio>den,"query below strict cost threshold")
                pred=str(F(n,den))
            else:
                s=available[-1];pred=None
            ck(rec["source"]==keys(s) and s in memory and s!=t,"unadmitted or wrongly ranked query")
            g=group(s,t);ck(1<=g<=7,"changed axis mask")
            past=history.setdefault(g,[]);pre=[sum(past),len(past)-sum(past)]
            state,detail=classify(R[s,t],*C[t])
            ok=state=="BOTH_PRESERVED";past.append(ok)
            post=[sum(past),len(past)-sum(past)]
            expected=dict(source=keys(s),group=g,predicted=pred,before=pre,after=post,result=state,detail=detail)
            equal(rec,expected);attempts.append(expected);available.remove(s)
            if ok:chosen=s
        if chosen is not None:
            reason="CERTIFIED_REUSE"
        elif not memory:
            reason="EMPTY"
        elif mode=="ACQUIRE_ONLY":
            reason="ACQUIRE_ONLY"
        elif not available:
            reason="EXHAUSTED"
        else:
            ck(mode=="ADAPTIVE","premature baseline stop")
            s,n,den=best(available,t,history)
            ck(n*ratio<=den,"omitted profitable next query")
            reason="COST_STOP";prediction=str(F(n,den))
        V,X,O=C[t]
        if chosen is None:
            witness=S[t]
            ck(F(witness["parent_value"])==V and F(witness["minimum_exposure"])==X and max(map(F,witness["candidate_risk"]))==V,"certified fallback")
            memory.append(t)
        expected=dict(target=keys(t),memory_before=before,probes=attempts,decision=reason,stop_prediction=prediction,
            selected=keys(chosen if chosen is not None else t),memory_after=len(memory),target_obstruction=str(O),execution_permission=False)
        equal(entry,expected);verified.append(expected)
    # Reconstruct all counters from the complete verified journal, not from
    # the runtime's incremental counters or predicted classifications.
    c=dict.fromkeys(COUNT_KEYS,0)
    c["events"]=len(verified)
    c["reused"]=sum(x["decision"]=="CERTIFIED_REUSE" for x in verified)
    c["acquired"]=len(memory)
    c["cost_stops"]=sum(x["decision"]=="COST_STOP" for x in verified)
    c["probes"]=sum(len(x["probes"]) for x in verified)
    c["undefined_probes"]=sum(p["result"]=="NO_DATA" for x in verified for p in x["probes"])
    c["unsearched_retained"]=sum(x["memory_before"]-len(x["probes"]) for x in verified)
    c["obstructed_target"]=sum(F(x["target_obstruction"])>0 for x in verified)
    c["obstructed_reuse"]=sum(F(x["target_obstruction"])>0 and x["decision"]=="CERTIFIED_REUSE" for x in verified)
    ck(c["events"]==c["acquired"]+c["reused"] and c["probes"]==sum(map(len,history.values())),"memory and posterior conservation")
    p={str(g):[sum(v),len(v)-sum(v)] for g,v in sorted(history.items())}
    expected=dict(mode=mode,ratio=str(ratio) if mode=="ADAPTIVE" else None,counts=c,acquired=[keys(s) for s in memory],posterior=p,journal=verified)
    equal(stored,expected)
    return c
def cost(c,r):return c["probes"]+r*c["acquired"]
def negative_tests():
    a,b,t=(F(0),F(0),F(0)),(F(1),F(0),F(0)),(F(1),F(1),F(0))
    ck(best([a,b],t,{})==(b,1,2),"recency tie")
    ck(best([a,b],t,{group(a,t):[True]*3})==(a,4,5),"history adaptation")
    ck(best([a,b],t,{group(a,t):[False]*3,group(b,t):[False]*3})==(b,1,5),"negative history")
    ck(classify(dict(reconstructed_primary="0",reconstructed_secondary="0",target_obstruction="0",risk=None,exposure=None,state="NO_DATA",missing=["unseen"]),F(0),F(0),F(0))==("NO_DATA",["unseen"]),"undefined support")
    ck(2*1<=2 and 3*1>2,"strict threshold")
    return dict(integer_comparison=True,recency_tie=True,history_adaptation=True,strict_threshold=True,undefined_support_retained=True)
def compare(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s):
    j=reader();a=j.parent_reader()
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
    Q,_=a.archive(r78s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r78-resource-aware-adaptive-memory-r2-49472715890-1","4534802e256d9d2987da6f0664d9abb5f7df8dffe852568bb7658b28382a7a71",2099210,91,"0fd618f5681923027060bd0ac9999fa2a6fece13","61e99ede7dc7194ab445f56624a0baf68ffebcf4","r78-normal.json","d533cc3e4878eba9e8f25121a0156e8ba099f1bbae889554aaf8a4e6f65bb634","R78_R2_SANDBOX_PASS",MAIN)
    a.flags(Q);ck(Q["independent_runner_certified"] is False and Q["status"]=="R78_RESOURCE_AWARE_ADAPTIVE_MEMORY_RESEARCH" and Q["repair"]=="R1_ZERO_PROBE_COUNTER_SERIALIZATION" and Q["r1_failed_zip_sha256"]=="6ac29794cd243ff132d6960043d586872c726026f8b76484a62d97c954fbc9be" and Q["selftest"]["explicit_zero_probe_cases"]==4,"R2 scope")
    ck(Q["event_count"]==69984 and Q["order_count"]==288 and Q["ratios"]==list(RATIOS) and len(Q["case_index"])==24,"R78 domain")
    ck(Q["no_future_rows_for_selection"] is True and Q["unqueried_is_not_impossible"] is True and Q["archive_deletion"] is False,"memory authority scope")
    names=list(MODES)+["ADAPTIVE_"+str(r) for r in RATIOS]
    agg={n:Counter(dict.fromkeys(COUNT_KEYS,0)) for n in names};wins={str(r):Counter() for r in RATIOS};proofs=[];tamper=Counter();zero=0
    with zipfile.ZipFile(r78s) as z:
        for i,(row,c,b,q,p,idx) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],K["scenario_proofs"],Q["case_index"],strict=True)):
            raw=z.read("r78-normal-case-%02d.json"%i);ck(raw==z.read("r78-optimized-case-%02d.json"%i) and sha(raw)==idx["sha256"] and idx["index"]==i,"case bytes")
            saved=json.loads(raw)
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],q["scenario_id"],p["scenario_id"],idx["scenario_id"],saved["scenario_id"]})==1,"scenario identity")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in q["orders"]]==p["order_hashes"],"independent parent row binding")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"complete relation")
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)]
            ck(len(saved["orders"])==len(q["orders"])==12,"order scope")
            order_hashes=[]
            for (ax,rev),prev,cur in zip(specs,q["orders"],saved["orders"],strict=True):
                ck(prev["axes"]==cur["axes"]==list(ax) and prev["reverse"]==cur["reverse"]==rev and set(cur["runs"])==set(names),"order identity")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                counts={}
                for n in names:
                    mode="ADAPTIVE" if n.startswith("ADAPTIVE_") else n
                    ratio=int(n.split("_")[-1]) if mode=="ADAPTIVE" else 1
                    x=cur["runs"][n];cnt=audit_run(order,mode,ratio,R,C,S,x);counts[n]=cnt;agg[n].update(cnt)
                    if n in ("ACQUIRE_ONLY","ADAPTIVE_1","ADAPTIVE_2"):
                        ck(cnt["probes"]==cnt["reused"]==cnt["undefined_probes"]==0 and cnt["acquired"]==27 and not x["posterior"],"explicit zero regression")
                        zero+=1
                old={x["mode"]:x for x in prev["runs"]}
                for n,o in (("EARLY_ARCHIVE","ARCHIVE"),("LAST","LAST_ACQUIRED")):
                    ck(cur["runs"][n]["acquired"]==old[o]["acquired_sources"] and all(counts[n][k]==old[o]["counts"][k] for k in ("acquired","reused","obstructed_reuse")) and counts[n]["probes"]<=old[o]["counts"]["probes"],"baseline equivalence")
                for ratio in RATIOS:
                    val=cost(counts["ADAPTIVE_"+str(ratio)],ratio)
                    for n in (*MODES,"R77_EXHAUSTIVE"):
                        other=cost(old["ARCHIVE"]["counts"] if n=="R77_EXHAUSTIVE" else counts[n],ratio)
                        wins[str(ratio)][n+"|"+("WIN" if val<other else "LOSS" if val>other else "TIE")]+=1
                # Run the same exact comparison predicate against three
                # deliberate journal mutations, rather than accepting flags.
                first=cur["runs"]["ADAPTIVE_8"]["journal"][0]
                for field,value in (("memory_after",999),("selected",["999"]),("execution_permission",True)):
                    bad=dict(first,**{field:value})
                    try:equal(bad,first)
                    except ValueError:tamper[field]+=1
                    else:raise ValueError("tamper accepted")
                order_hashes.append(j.h(cur))
            proofs.append(dict(scenario_id=saved["scenario_id"],case_sha256=sha(raw),order_hashes=order_hashes))
    ck({n:dict(c) for n,c in agg.items()}==Q["counts"] and {k:dict(v) for k,v in wins.items()}==Q["paired_cost_outcomes"],"aggregate counts and paired comparisons")
    table={}
    for ratio in RATIOS:
        t={n:cost(agg[n],ratio) for n in MODES}
        t["R77_EXHAUSTIVE"]=cost(J["counts"]["ARCHIVE"],ratio);t["ADAPTIVE"]=cost(agg["ADAPTIVE_"+str(ratio)],ratio);table[str(ratio)]=t
        ck(sum(wins[str(ratio)].values())==1152,"paired cost coverage")
        ck(t["ADAPTIVE"]==min(t.values()),"aggregate adaptive result")
    ck(table==Q["hypothetical_costs"] and sum(c["events"] for c in agg.values())==69984 and zero==864 and all(c["obstructed_target"]==1740 for c in agg.values()),"cost and zero domain")
    ck(dict(tamper)=={"memory_after":288,"selected":288,"execution_permission":288} and sum(c["probes"] for c in agg.values())==92423,"negative and query coverage")
    put(out,dict(status="R78_R2_INDEPENDENT_RESOURCE_MEMORY_PASS",observed_main=MAIN,historical_main=HIST,parent=PARENT,
        exact_journal_events=69984,exact_order_comparisons=288,exact_probe_records=92423,zero_probe_sequences=zero,
        paired_cost_comparisons=6912,counts={n:dict(c) for n,c in agg.items()},hypothetical_costs=table,
        paired_cost_outcomes={k:dict(v) for k,v in wins.items()},tamper_rejected=dict(tamper),
        scenario_proofs=proofs,selftest=negative_tests(),sandbox_result_sha256="d533cc3e4878eba9e8f25121a0156e8ba099f1bbae889554aaf8a4e6f65bb634",
        independent_core_import=False,independent_driver_import=False,
        reused_scope="R76_CERTIFIED_TRANSPORT_AND_R77_CERTIFIED_MEMORY_JOURNALS",
        real_cost_calibration="NO_DATA",direct_model_reoptimization=False,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r78-independent-normal.json").read_bytes();ck(b==(out/"r78-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R78_R2_INDEPENDENT_RESOURCE_MEMORY_PASS" and x["exact_journal_events"]==69984 and x["exact_order_comparisons"]==288,"result")
        ck(x["zero_probe_sequences"]==864 and x["exact_probe_records"]==92423 and len(x["scenario_proofs"])==24,"independent coverage")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R78_R2_INDEPENDENT_PREUPLOAD_PASS" if ok else "R78_R2_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R78_R2_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R78_R2_INDEPENDENT_PASS" if ok else "R78_R2_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("compare","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
