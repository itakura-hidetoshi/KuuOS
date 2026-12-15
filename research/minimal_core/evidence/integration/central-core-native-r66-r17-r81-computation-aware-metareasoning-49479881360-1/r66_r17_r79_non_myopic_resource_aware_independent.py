"""R79 independent exact saving-form Bellman and causal replay audit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Does not import the R79 runtime or driver. Reconstructs complete journal hashes
from independently certified R76 rows, not from saved R79 decisions.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from functools import lru_cache
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="c8a419aa28d9c6a11a4d9fa30e4f79d1b22f2d1a"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,
 structure_update_applied=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
COUNTS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
LOOK=("nonmyopic_probes","nonmyopic_hits","nonmyopic_misses","positive_future_value_probes","horizon_truncated_events")
def ck(x,s):
    if not x:raise ValueError("R79-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,separators=(",",":"),allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin):
    p=ROOT/path;ck(blob(p.read_bytes())==pin,"source pin")
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def keys(x):return list(map(str,x))
def group(s,t):return int(s[0]!=t[0])+2*int(s[1]!=t[1])+4*int(s[2]!=t[2])
@lru_cache(maxsize=262144)
def saving(n,a,b,A):
    # W = n*A - V: maximize savings against unconditional acquisitions.
    # Work in the savings representation, not the candidate cost recurrence.
    if n==0:return F(0)
    rest=saving(n-1,a,b,A)
    trial=F(a*A-a-b,a+b)+F(a,a+b)*saving(n-1,a+1,b,A)+F(b,a+b)*saving(n-1,a,b+1,A)
    return max(rest,trial)
@lru_cache(maxsize=262144)
def actions(n,a,b,A):
    ck(n>=1 and a>=1 and b>=1 and A>=1,"state domain")
    no=saving(n-1,a,b,A)
    yes=F(a*A-a-b,a+b)+(a*saving(n-1,a+1,b,A)+b*saving(n-1,a,b+1,A))/(a+b)
    return yes-no,F(a,a+b),n*A-no,n*A-yes
def best(pool,t,history,n,A):
    winner=None;record=None
    # Rank newest to oldest; ties retain the first candidate.
    for s in reversed(pool):
        past=history.get(group(s,t),[]);a=1+sum(past);b=1+len(past)-sum(past)
        x=actions(n,a,b,A)
        if winner is None or x[0]>record[0]:winner,record=s,x
    ck(winner is not None,"empty ranking")
    return winner,record
def replay(order,A,H,R,C,S,classify):
    mem=[];history={};journal=[];forecasts=[]
    for i,t in enumerate(order):
        ck(t not in mem,"causal exclusion")
        n=min(H,len(order)-i);pool=mem.copy();attempts=[];forecast=[];selected=None;reason="EMPTY" if not mem else "EXHAUSTED";stop=None
        while pool:
            s,(gain,p,q0,q1)=best(pool,t,history,n,A)
            ck(s in mem and s!=t,"admission")
            immediate=p*A-1
            rec=dict(source=keys(s),horizon=n,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(immediate))
            if gain<=0:
                reason="COST_STOP";stop=str(p);forecast.append(dict(rec,action="STOP"));break
            g=group(s,t);ck(1<=g<=7,"axis");past=history.setdefault(g,[])
            pre=[sum(past),len(past)-sum(past)]
            state,detail=classify(R[s,t],*C[t]);hit=state=="BOTH_PRESERVED"
            past.append(hit);post=[sum(past),len(past)-sum(past)]
            attempts.append(dict(source=keys(s),group=g,predicted=str(p),before=pre,after=post,result=state,detail=detail))
            forecast.append(dict(rec,action="QUERY",result=state));pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        before=len(mem);V,X,O=C[t]
        if selected is None:
            w=S[t];ck(F(w["parent_value"])==V and F(w["minimum_exposure"])==X and max(map(F,w["candidate_risk"]))==V,"fallback")
            mem.append(t)
        journal.append(dict(target=keys(t),memory_before=before,probes=attempts,decision=reason,stop_prediction=stop,
            selected=keys(selected if selected is not None else t),memory_after=len(mem),target_obstruction=str(O),execution_permission=False))
        forecasts.append(forecast)
    cnt=dict.fromkeys(COUNTS,0);look=dict.fromkeys(LOOK,0)
    cnt["events"]=len(journal);cnt["acquired"]=len(mem)
    cnt["reused"]=sum(e["decision"]=="CERTIFIED_REUSE" for e in journal)
    cnt["cost_stops"]=sum(e["decision"]=="COST_STOP" for e in journal)
    cnt["unsearched_retained"]=sum(e["memory_before"]-len(e["probes"]) for e in journal)
    cnt["obstructed_target"]=sum(F(e["target_obstruction"])>0 for e in journal)
    cnt["obstructed_reuse"]=sum(F(e["target_obstruction"])>0 and e["decision"]=="CERTIFIED_REUSE" for e in journal)
    cnt["probes"]=sum(len(e["probes"]) for e in journal)
    cnt["undefined_probes"]=sum(x["result"]=="NO_DATA" for e in journal for x in e["probes"])
    query=[q for f in forecasts for q in f if q["action"]=="QUERY"]
    non=[q for q in query if F(q["immediate_gain"])<=0]
    look["nonmyopic_probes"]=len(non);look["nonmyopic_hits"]=sum(q["result"]=="BOTH_PRESERVED" for q in non)
    look["nonmyopic_misses"]=len(non)-look["nonmyopic_hits"]
    look["positive_future_value_probes"]=sum(F(q["gain"])>F(q["immediate_gain"]) for q in query)
    look["horizon_truncated_events"]=sum(min(H,len(order)-i)<H for i in range(len(order)))
    ck(cnt["events"]==cnt["acquired"]+cnt["reused"] and cnt["probes"]==len(query)==sum(map(len,history.values())),"journal conservation")
    return dict(mode="ADAPTIVE",ratio=str(A),counts=cnt,acquired=[keys(s) for s in mem],posterior={str(g):[sum(v),len(v)-sum(v)] for g,v in sorted(history.items())},
        journal=journal,horizon=H,lookahead_counts=look,forecast=forecasts)
def first_probe(x):
    for e,ff in zip(x["journal"],x["forecast"],strict=True):
        for t in ff:
            if t["action"]=="QUERY" and F(t["immediate_gain"])<=0:
                return dict(target=e["target"],probe=t,memory_before=e["memory_before"])
    return None
def eq(x,y):
    ck(x==y,"exact independent comparison")
def cost(c,A):return c["probes"]+A*c["acquired"]
def selftest():
    # Independent exhaustive contingent decision trees with rational path weights.
    def brute(n,a,b,A):
        if not n:return F(0)
        # Enumerate the costs of the two possible first actions and optimal tails.
        tails=(brute(n-1,a,b,A),brute(n-1,a+1,b,A),brute(n-1,a,b+1,A))
        return min(A+tails[0],F((a+b)+b*A,a+b)+F(a,a+b)*tails[1]+F(b,a+b)*tails[2])
    nchecks=0
    for A in RATIOS:
        for a in range(1,5):
            for b in range(1,5):
                ck(actions(1,a,b,A)[0]==F(a*A-a-b,a+b),"one-step limit")
                for n in range(1,5):
                    val=n*A-saving(n,a,b,A)
                    ck(val==brute(n,a,b,A) and 0<=val<=n*A,"saving/cost equivalence")
                    nchecks+=1
    x=actions(2,1,1,2);ck(x==(F(1,6),F(1,2),F(4),F(23,6)),"strict learning witness")
    ck(actions(1,1,1,2)[0]==0,"myopic tie")
    return dict(saving_representation_checks=nchecks,strict_learning_gain="1/6",one_step_limit=True)
def compare(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i,r79s):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r79_independent_parent","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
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
    names=[(H,A) for H in HORIZONS for A in RATIOS]
    agg={x:Counter(dict.fromkeys(COUNTS,0)) for x in names};look={x:Counter(dict.fromkeys(LOOK,0)) for x in names};wins={x:Counter() for x in names if x[0]>1}
    proofrows=[];tamper=Counter();one=0;example=None
    with zipfile.ZipFile(r78s) as z,zipfile.ZipFile(r79s) as zz:
        for i,(row,c,b,q,proof,idx,tp,ui) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],K["scenario_proofs"],Q["case_index"],T["scenario_proofs"],U["case_index"],strict=True)):
            raw=z.read("r78-normal-case-%02d.json"%i);raw2=zz.read("r79-normal-case-%02d.json"%i)
            ck(raw==z.read("r78-optimized-case-%02d.json"%i) and sha(raw)==idx["sha256"]==tp["case_sha256"] and idx["index"]==i,"R78 case")
            ck(raw2==zz.read("r79-optimized-case-%02d.json"%i) and sha(raw2)==ui["sha256"] and ui["index"]==i,"R79 case")
            prev=json.loads(raw);saved=json.loads(raw2)
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],q["scenario_id"],proof["scenario_id"],idx["scenario_id"],tp["scenario_id"],prev["scenario_id"],saved["scenario_id"],ui["scenario_id"]})==1,"scenario")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in q["orders"]]==proof["order_hashes"] and [j.h(o) for o in prev["orders"]]==tp["order_hashes"],"parent bindings")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"relation")
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)]
            ck(len(saved["orders"])==len(prev["orders"])==12,"orders")
            hashes=[]
            for (ax,rev),old,cur in zip(specs,prev["orders"],saved["orders"],strict=True):
                ck(old["axes"]==cur["axes"]==list(ax) and old["reverse"]==cur["reverse"]==rev and set(cur["runs"])=={str(H)+":"+str(A) for H,A in names},"order scope")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                expected={};baseline={}
                for H,A0 in names:
                    x=replay(order,A0,H,R,C,S,p.classify);cnt=x["counts"];lc=x["lookahead_counts"]
                    agg[H,A0].update(cnt);look[H,A0].update(lc);v=cost(cnt,A0)
                    if H==1:
                        projection={k:v for k,v in x.items() if k not in ("horizon","lookahead_counts","forecast")}
                        eq(projection,old["runs"]["ADAPTIVE_"+str(A0)]);ck(lc["nonmyopic_probes"]==0,"one-step replay")
                        baseline[A0]=v;one+=1
                    else:wins[H,A0]["WIN" if v<baseline[A0] else "LOSS" if v>baseline[A0] else "TIE"]+=1
                    w=first_probe(x);ck(bool(w)==bool(lc["nonmyopic_probes"]),"witness coverage")
                    if example is None and w is not None:example=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,H=H,ratio=A0,**w)
                    k=str(H)+":"+str(A0)
                    expected[k]=dict(counts=cnt,lookahead_counts=lc,cost=v,full_journal_sha256=j.h(x),first_nonmyopic_probe=w)
                    eq(cur["runs"][k],expected[k])
                # Mutation checks on exact summary/hash comparator.
                first=expected["8:8"]
                for field,value in (("cost",-1),("full_journal_sha256","0"*64),("first_nonmyopic_probe",{"invented":True})):
                    try:eq(dict(first,**{field:value}),first)
                    except ValueError:tamper[field]+=1
                    else:raise ValueError("tamper accepted")
                hashes.append(j.h(dict(axes=list(ax),reverse=rev,runs=expected)))
            proofrows.append(dict(scenario_id=saved["scenario_id"],case_sha256=sha(raw2),order_hashes=hashes))
    key=lambda n:str(n[0])+":"+str(n[1])
    counts={key(n):dict(c) for n,c in agg.items()};lcs={key(n):dict(c) for n,c in look.items()}
    paired={key(n):dict(c) for n,c in wins.items()};table={str(A):{str(H):cost(agg[H,A],A) for H in HORIZONS} for A in RATIOS}
    ck(counts==U["counts"] and lcs==U["lookahead_counts"] and paired==U["paired_cost_outcomes"] and table==U["hypothetical_costs"] and example==U["first_nonmyopic_probe"],"aggregate equality")
    ck(one==1728 and sum(c["events"] for c in agg.values())==186624 and all(c["events"]==c["acquired"]+c["reused"]==7776 and c["obstructed_target"]==1740 for c in agg.values()),"coverage")
    ck(sum(sum(v.values()) for v in wins.values())==5184 and dict(tamper)=={"cost":288,"full_journal_sha256":288,"first_nonmyopic_probe":288},"paired and tamper coverage")
    ck(table["8"]["8"]==33451 and table["8"]["1"]==33969 and table["2"]["8"]>table["2"]["1"] and table["4"]["8"]>table["4"]["1"],"retain improvements and obstructions")
    put(out,dict(status="R79_INDEPENDENT_NON_MYOPIC_PASS",observed_main=MAIN,historical_main=HIST,parent=PARENT,
      exact_journal_events=186624,exact_full_journal_hashes=6912,exact_R78_limit_runs=one,paired_cost_comparisons=5184,
      counts=counts,lookahead_counts=lcs,hypothetical_costs=table,paired_cost_outcomes=paired,first_nonmyopic_probe=example,
      scenario_proofs=proofrows,selftest=selftest(),tamper_rejected=dict(tamper),sandbox_result_sha256="4d29fedc9d9abbe8cb10b210df73b81fb1d1447f8b5f028eeac5240968e2c683",
      independent_core_import=False,independent_driver_import=False,actual_memory_state_bellman_optimality=False,
      real_cost_calibration="NO_DATA",real_probability_calibration="NO_DATA",**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r79-independent-normal.json").read_bytes();ck(b==(out/"r79-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R79_INDEPENDENT_NON_MYOPIC_PASS" and x["exact_journal_events"]==186624 and x["exact_full_journal_hashes"]==6912,"result")
        ck(x["exact_R78_limit_runs"]==1728 and x["selftest"]["saving_representation_checks"]==384 and len(x["scenario_proofs"])==24,"independent coverage")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R79_INDEPENDENT_PREUPLOAD_PASS" if ok else "R79_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R79_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R79_INDEPENDENT_PASS" if ok else "R79_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("compare","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
