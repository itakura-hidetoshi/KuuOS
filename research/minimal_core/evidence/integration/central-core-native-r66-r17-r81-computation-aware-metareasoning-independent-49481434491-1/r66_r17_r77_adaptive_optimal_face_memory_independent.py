"""R77 independent memory-journal reconstruction from R76 certified rows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of R77 runtime/driver. Reuses fixed R75/R76 evidence, not a new solver.
"""
import hashlib,importlib.util,json,os,sys
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
 future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,
 production_activation=False,current_main_certified=False,structure_update_applied=False)
def ck(x,s):
    if not x:raise ValueError("R77-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def parent_reader():
    p=ROOT/"research/minimal_core/integration/r66_r17_r76_adaptive_optimal_face_independent.py"
    ck(blob(p.read_bytes())=="9e9b276599fe6d20dd9e39f935948371c5991b7a","R76 source pin")
    spec=importlib.util.spec_from_file_location("r77_parent_reader",p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def k(x):return tuple(map(F,x))
def ks(x):return list(map(str,x))
def h(x):return sha(json.dumps(x,sort_keys=True,separators=(",",":")).encode())
def certificate_grid(row):
    a={}
    for p in row["priors"]:
        for c in p["conditions"]:
            t=k((p["original_prior"],c["penalty"],c["fee"]))
            ck(t not in a,"duplicate context")
            v,x,j=map(F,(c["global_value"],c["minimum_exposure"],c["rectangular_lower_bound"]))
            ck(v<=j<=x,"certificate bounds")
            a[t]=(v,x,x-j)
    ck(len(a)==27,"context grid")
    return a
def choose(trials,target):
    # Independent selection: order the finite scored rows explicitly.
    # Only source keys and raw loss/exposure are available to this function.
    ck(all(s!=target for s,_ in trials),"target leakage")
    candidates=[(s,sc) for s,sc in trials if sc is not None]
    candidates.sort(key=lambda z:(z[1][0],z[1][1],z[0]))
    return candidates[0][0] if candidates else None
def require_equal(got,want):
    ck(got==want,"journal mismatch")
def replay(order,mode,R,C):
    admitted=[];journal=[];cnt=Counter();used=set();fallback=set()
    for t in order:
        avail=admitted[:] if mode=="ARCHIVE" else admitted[-1:]
        ck(t not in admitted,"causal exclusion")
        table={};raw=[];detail={}
        for s in avail:
            z=R[s,t];used.add((s,t))
            if z["risk"] is None:
                ck(z["exposure"] is None and z["state"]=="NO_DATA","missing data")
                raw.append((s,None));detail[s]=z["missing"]
            else:
                raw.append((s,(max(k(z["risk"])),F(z["exposure"]))));detail[s]=None
        winner=choose(raw,t)
        V,B,O=C[t]
        for s,sc in raw:
            z=R[s,t]
            if sc is None:
                state="NO_DATA"
            elif sc[0]!=V:
                ck(sc[0]>V,"primary bound");state="PRIMARY_LOST"
            elif sc[1]!=B:
                ck(sc[1]>B,"secondary bound");state="SECONDARY_LOST"
            else:state="BOTH_PRESERVED"
            ck(state==z["state"] and F(z["target_obstruction"])==O,"R76 state")
            table[s]=state
        state="EMPTY" if not avail else "NO_DATA" if winner is None else table[winner]
        hit=state=="BOTH_PRESERVED"
        ck(hit==("BOTH_PRESERVED" in table.values()),"hit completeness")
        before=len(admitted);latest=table.get(admitted[-1]) if admitted else None
        if not hit:
            fallback.add(t);admitted.append(t)
        cnt.update({"events":1,state:1,"reused":int(hit),"acquired":int(not hit),"probes":len(raw),
          "undefined_probes":sum(sc is None for _,sc in raw),"archive_rescue":int(hit and latest not in (None,"BOTH_PRESERVED")),
          "obstructed_target":int(O>0),"obstructed_reuse":int(O>0 and hit),"acquired_obstructed":int(O>0 and not hit)})
        journal.append(dict(target=ks(t),available=[ks(s) for s in avail],
          trials=[dict(source=ks(s),score=None if sc is None else ks(sc),detail=detail[s],state=table[s]) for s,sc in raw],
          proposed=None if winner is None else ks(winner),selected=ks(winner if hit else t),decision=state,
          primary=str(V),secondary=str(B),target_obstruction=str(O),memory_size_before=before,
          memory_size_after=len(admitted),target_witness_acquired=not hit,latest_state=latest,execution_permission=False))
    ck(len(admitted)==cnt["acquired"] and cnt["events"]==cnt["reused"]+cnt["acquired"]==27,"memory conservation")
    return dict(mode=mode,counts=dict(cnt),acquired_sources=[ks(s) for s in admitted],journal=journal),used,fallback
def negative_tests():
    a,b,t=(F(0),),(F(1),),(F(2),)
    ck(choose([(a,(F(0),F(9))),(b,(F(1),F(0)))],t)==a,"lex order")
    ck(choose([(a,None),(b,None)],t) is None,"undefined support")
    ck(choose([(b,(F(1),F(1))),(a,(F(1),F(1)))],t)==a,"tie order")
    try:choose([(t,(F(0),F(0)))],t)
    except ValueError:pass
    else:raise ValueError("target leakage accepted")
    return dict(lexicographic=True,undefined=True,tie=True,leakage_rejected=True)
def compare(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s):
    a=parent_reader()
    # R71 archives are audited in the workflow; R75 and R76 are exact
    # certified inputs. No rerun of the R76 optimization is claimed.
    M,rows=a.archive(r75s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1","794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265",742993,108,"1c67204869da7bc4847908e95ae1245e126514fd","f8bb43fd2f97ebcda6772463d980fa3d5d364f55","r75-normal.json","8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3","R75_SANDBOX_PASS",HIST)
    A,_=a.archive(r75i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1","8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646",178364,66,"dfd5209e4961798bbbb651d177a520016e4ca8c4","093f514b387653d7284794af96576630a982d66c","r75-independent-normal.json","d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d","R75_INDEPENDENT_PASS",HIST)
    B,_=a.archive(r76s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-49469823742-1","8f2dce2501426b17524d80c21131e95adbc9f78180a3ff25526f8ece3a43f23d",644992,18,"85f67269a0a4eebd176c3d85050630e80cc72b0a","2e0575e22d25be512757d1c5fd61e1fbc1484599","r76-normal.json","56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","R76_SANDBOX_PASS",MAIN)
    I,_=a.archive(r76i,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-independent-49470533665-1","ef8e039b5a6bd257cc1bd942639a7a3ce521266330d05d91dc912794aaaf9d3a",34335,23,"0624a8ef5f2b85b6eda07beeadd7174f0ed85f99","e218a190d98de40318c79d7d8a5ed0d435713fa8","r76-independent-normal.json","1a9e1f303804b16e5b6a8d23c26325083bb6c56bca50bc5b6f14955ea887e51c","R76_INDEPENDENT_PASS",MAIN)
    J,_=a.archive(r77s,"research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-49471153797-1","a798af8665cefe6165df8db0ea47d42b8e6f04da690f42395012da69ba1b57ac",2212764,26,"d6c3861c4a7234ca4264f750ed6d1333e7c8a268","2bbe9ff699eb89c6cd0c8559916e24d0a4c70c66","r77-normal.json","e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9","R77_SANDBOX_PASS",MAIN)
    a.flags(J);ck(J["independent_runner_certified"] is False and J["status"]=="R77_ADAPTIVE_OPTIMAL_FACE_MEMORY_RESEARCH" and J["scope"]=="FINITE_OFFLINE_CONTEXT_SEQUENCE_RETRIEVAL_WITH_CERTIFIED_FALLBACK","R77 scope")
    ck(A["case_hashes"]==[x["sha256"] for x in M["case_index"]] and I["status"]=="R76_INDEPENDENT_TRANSPORT_PASS" and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848 and I["sandbox_result_sha256"]=="56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4","parent binding")
    ck(len(rows)==len(A["support_certificates"])==len(B["scenarios"])==len(J["scenarios"])==len(I["case_hashes"])==24,"scenario domain")
    counts={m:Counter() for m in ("ARCHIVE","LAST_ACQUIRED")};summary=Counter();proof=[];tamper=Counter()
    for idx,(r,c,b,j) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],strict=True)):
        ck(len({r["scenario_id"],c["scenario_id"],b["scenario_id"],j["scenario_id"]})==1 and h(b["transitions"])==I["case_hashes"][idx],"scenario and independent row binding")
        C=certificate_grid(c);R={(k(z["source"]),k(z["target"])):z for z in b["transitions"]}
        ck(set(R)=={(s,t) for s in C for t in C if s!=t},"complete transport relation")
        ck(len(j["orders"])==12,"order coverage")
        used=set();fallback=set();computed=[]
        order_specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)]
        for (ax,rev),stored in zip(order_specs,j["orders"],strict=True):
            order=sorted(C,key=lambda x:tuple(x[i] for i in ax),reverse=rev)
            runs=[]
            for mode in ("ARCHIVE","LAST_ACQUIRED"):
                res,u,f=replay(order,mode,R,C);used.update(u);fallback.update(f);counts[mode].update(res["counts"]);runs.append(res)
            n=runs[0]["counts"]["reused"]-runs[1]["counts"]["reused"]
            summary.update({"archive_more_reuse":int(n>0),"archive_less_reuse":int(n<0),"equal_reuse":int(n==0)})
            expected=dict(axes=list(ax),reverse=rev,reuse_difference=n,runs=runs)
            require_equal(stored,expected)
            # The same comparison predicate must reject real altered journals.
            first=expected["runs"][0]["journal"][0]
            for field,value in (("selected",["999"]),("memory_size_after",999),("execution_permission",True)):
                bad=dict(first,**{field:value})
                try:require_equal(bad,first)
                except ValueError:tamper[field]+=1
                else:raise ValueError("altered journal accepted")
            computed.append(h(expected))
        summary.update({"distinct_direct_transport_replays":len(used),"distinct_fallback_witnesses_replayed":len(fallback)})
        proof.append(dict(scenario_id=j["scenario_id"],order_hashes=computed,distinct_pairs=len(used),distinct_acquisitions=len(fallback)))
    ck({m:dict(v) for m,v in counts.items()}==J["counts"] and dict(summary)==J["comparison"],"aggregate comparison")
    ck(counts["ARCHIVE"]["reused"]==5826 and counts["LAST_ACQUIRED"]["reused"]==2791 and counts["ARCHIVE"]["probes"]==33838 and counts["LAST_ACQUIRED"]["probes"]==7488 and summary["archive_more_reuse"]==288 and sum(v["events"] for v in counts.values())==15552,"fixed results")
    ck(dict(tamper)=={"selected":288,"memory_size_after":288,"execution_permission":288},"negative tests")
    put(out,dict(status="R77_INDEPENDENT_MEMORY_PASS",historical_main=HIST,observed_main=MAIN,
        exact_journal_events=15552,exact_order_comparisons=288,counts={m:dict(v) for m,v in counts.items()},
        comparison=dict(summary),tamper_rejected=dict(tamper),selftest=negative_tests(),scenario_proofs=proof,
        independent_core_import=False,independent_driver_import=False,
        reused_scope="R76_INDEPENDENTLY_CERTIFIED_TRANSPORT_ROWS_AND_R75_TARGET_CERTIFICATES",
        direct_model_reoptimization=False,sandbox_result_sha256="e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9",**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r77-independent-normal.json").read_bytes();ck(b==(out/"r77-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R77_INDEPENDENT_MEMORY_PASS" and x["exact_journal_events"]==15552 and x["exact_order_comparisons"]==288,"result")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R77_INDEPENDENT_PREUPLOAD_PASS" if ok else "R77_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R77_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R77_INDEPENDENT_PASS" if ok else "R77_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("compare","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
