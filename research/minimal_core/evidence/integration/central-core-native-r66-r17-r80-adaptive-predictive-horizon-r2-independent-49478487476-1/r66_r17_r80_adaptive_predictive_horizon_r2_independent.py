"""R80 R2 independent adaptive-horizon reconstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No import of the R80 runtime or drivers. Reuse the independently certified
R79 savings representation and certified R76 transport classifications.
All horizon choices and feedback are regenerated from observed prefixes.
"""
import ast,inspect,hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="1eb989c8dbef32507290ef4bc757fc8c2dd687e5"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,structure_update_applied=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
MODES=("FIXED_1","GLOBAL","SIZE_STRATIFIED")
COUNT_KEYS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
LOOK=("nonmyopic_probes","nonmyopic_hits","nonmyopic_misses","positive_future_value_probes","horizon_truncated_events")
def ck(x,s):
    if not x:raise ValueError("R80-R2-independent:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def rd(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,separators=(",",":"),allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin):
    p=ROOT/path;ck(blob(p.read_bytes())==pin,"source pin:"+path)
    spec=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def keys(x):return list(map(str,x))
def equal(x,y):ck(x==y,"independent exact comparison")
def cost(c,A):return c["probes"]+A*c["acquired"]
def interface_check(archive):
    sig=inspect.signature(archive)
    ck(tuple(sig.parameters)==("z","d","digest","size","count","prepin","finalpin","result","respin","status","main"),"archive interface")
    observed=[]
    for path,pin in (("research/minimal_core/integration/r66_r17_r80_adaptive_predictive_horizon.py","e92df7f123c13675c2445fc25836a4740925f0ab"),("research/minimal_core/integration/r66_r17_r80_adaptive_predictive_horizon_r2.py","b9694c8681e75843d3616328d8606e529195f326")):
        raw=(ROOT/path).read_bytes();ck(blob(raw)==pin,"R80 driver pin")
        calls=[n for n in ast.walk(ast.parse(raw)) if isinstance(n,ast.Call) and isinstance(n.func,ast.Attribute) and isinstance(n.func.value,ast.Name) and n.func.value.id=="a" and n.func.attr=="archive"]
        ck(len(calls)==10,"R80 archive call scope")
        errors=[]
        for n in calls:
            try:sig.bind(*([0]*len(n.args)),**{k.arg:0 for k in n.keywords})
            except TypeError as e:errors.append((ast.unparse(n),str(e)))
        observed.append(errors)
        if not errors:
            z=[n for n in calls if any(k.arg=="z" and isinstance(k.value,ast.Name) and k.value.id=="r79i" for k in n.keywords)]
            ck(len(z)==1 and not z[0].args and any(k.arg=="count" and isinstance(k.value,ast.Constant) and k.value.value==59 for k in z[0].keywords),"R79 exact member count")
    ck(len(observed[0])==1 and "r79i" in observed[0][0][0] and "main" in observed[0][0][1] and observed[1]==[],"R1 failed interface and R2 repair")
    return dict(r1_missing_argument_reproduced=True,r2_archive_calls_bound=10,r79_independent_member_count=59)
def select(mode,size,remaining,observed):
    ck(mode in MODES and remaining>0 and size>=0,"selection domain")
    if size==0:return 1,"EMPTY",[]
    g="ALL"
    if mode=="SIZE_STRATIFIED":
        g="ONE" if size==1 else "TWO_TO_FOUR" if size<=4 else "FIVE_PLUS"
    eligible=(1,) if mode=="FIXED_1" else tuple(h for h in HORIZONS if h<=remaining)
    # Independently derive costs from lists of actual selected observations.
    # Compare the rational indices via cross multiplication.
    rows=[];winner=None;wn=wd=0
    for h in eligible:
        samples=observed.get((g,h),[])
        ck(all(type(c) is int and c>=1 for c in samples),"observed sample domain")
        num=sum(samples);den=len(samples)+1
        rows.append(dict(horizon=h,count=den-1,total_cost=num,index=str(F(num,den))))
        if winner is None or num*wd<wn*den:
            winner=h;wn=num;wd=den
    ck(winner is not None,"available horizon")
    return winner,g,rows
def replay(order,A,mode,R,C,S,model,classify):
    mem=[];history={};observed={};journal=[];forecast_rows=[];selector=[];work=0
    for pos,t in enumerate(order):
        before=len(mem);ck(t not in mem,"causal target exclusion")
        H,g,arms=select(mode,before,len(order)-pos,observed)
        pool=mem.copy();attempts=[];forecasts=[];selected=None
        reason="EMPTY" if not mem else "EXHAUSTED";stop=None
        while pool:
            # The pinned R79 independent savings evaluator ranks a pool using
            # prior query outcomes only; no R80 code or future rows enter.
            work+=H*len(pool)
            s,(gain,p,q0,q1)=model.best(pool,t,history,H,A)
            ck(s in mem and s!=t,"admitted source")
            item=dict(source=keys(s),horizon=H,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(p*A-1))
            if gain<=0:
                reason="COST_STOP";stop=str(p);forecasts.append(dict(item,action="STOP"));break
            axis=model.group(s,t);ck(1<=axis<=7,"axis mask")
            past=history.setdefault(axis,[]);pre=[sum(past),len(past)-sum(past)]
            state,detail=classify(R[s,t],*C[t]);hit=state=="BOTH_PRESERVED";past.append(hit)
            post=[sum(past),len(past)-sum(past)]
            attempts.append(dict(source=keys(s),group=axis,predicted=str(p),before=pre,after=post,result=state,detail=detail))
            forecasts.append(dict(item,action="QUERY",result=state));pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        V,X,O=C[t]
        if selected is None:
            w=S[t];ck(F(w["parent_value"])==V and F(w["minimum_exposure"])==X and max(map(F,w["candidate_risk"]))==V,"fallback certificate")
            mem.append(t)
        else:ck(classify(R[selected,t],V,X,O)[0]=="BOTH_PRESERVED","reuse certificate")
        journal.append(dict(target=keys(t),memory_before=before,probes=attempts,decision=reason,stop_prediction=stop,
            selected=keys(selected if selected is not None else t),memory_after=len(mem),target_obstruction=str(O),execution_permission=False))
        forecast_rows.append(forecasts)
        z=len(attempts)+A*int(selected is None)
        feedback=None
        if before:
            samples=observed.setdefault((g,H),[]);samples.append(z)
            feedback=[len(samples),sum(samples)]
        selector.append(dict(target=keys(t),bucket=g,eligible=arms,chosen=H,observed_cost=z,feedback=feedback,execution_permission=False))
    # Derive all counters after the fact, rather than sharing runtime counters.
    c=dict.fromkeys(COUNT_KEYS,0);lc=dict.fromkeys(LOOK,0)
    c["events"]=len(journal);c["acquired"]=len(mem);c["reused"]=sum(x["decision"]=="CERTIFIED_REUSE" for x in journal)
    c["cost_stops"]=sum(x["decision"]=="COST_STOP" for x in journal)
    c["probes"]=sum(len(x["probes"]) for x in journal)
    c["undefined_probes"]=sum(y["result"]=="NO_DATA" for x in journal for y in x["probes"])
    c["unsearched_retained"]=sum(x["memory_before"]-len(x["probes"]) for x in journal)
    c["obstructed_target"]=sum(F(x["target_obstruction"])>0 for x in journal)
    c["obstructed_reuse"]=sum(F(x["target_obstruction"])>0 and x["decision"]=="CERTIFIED_REUSE" for x in journal)
    queries=[q for ff in forecast_rows for q in ff if q["action"]=="QUERY"]
    non=[q for q in queries if F(q["immediate_gain"])<=0]
    lc["nonmyopic_probes"]=len(non);lc["nonmyopic_hits"]=sum(q["result"]=="BOTH_PRESERVED" for q in non)
    lc["nonmyopic_misses"]=len(non)-lc["nonmyopic_hits"]
    lc["positive_future_value_probes"]=sum(F(q["gain"])>F(q["immediate_gain"]) for q in queries)
    ck(c["events"]==c["acquired"]+c["reused"]==len(order) and c["probes"]==len(queries)==sum(map(len,history.values())),"journal conservation")
    chosen=[e["chosen"] for e in selector]
    counts={str(h):chosen.count(h) for h in HORIZONS}
    table=[dict(bucket=g,horizon=h,count=len(v),total_cost=sum(v)) for (g,h),v in sorted(observed.items())]
    ck(sum(v["count"] for v in table)==len(order)-1 and sum(v["total_cost"] for v in table)==cost(c,A)-A,"selected feedback conservation")
    ck(sum(e["observed_cost"] for e in selector)==cost(c,A),"observed cost conservation")
    return dict(mode="ADAPTIVE",ratio=str(A),counts=c,acquired=[keys(s) for s in mem],posterior={str(g):[sum(v),len(v)-sum(v)] for g,v in sorted(history.items())},
        journal=journal,horizon=1 if mode=="FIXED_1" else None,lookahead_counts=lc,forecast=forecast_rows,
        selector_mode=mode,horizon_journal=selector,horizon_counts=counts,feedback_table=table,
        horizon_switches=sum(x!=y for x,y in zip(chosen,chosen[1:])),planning_work_proxy=work)
def selftest():
    ck(select("GLOBAL",0,27,{})==(1,"EMPTY",[]),"empty memory")
    ck(select("GLOBAL",1,27,{})[0]==1,"tie")
    observed={("ALL",1):[8]}
    ck(select("GLOBAL",1,27,observed)[0]==2 and len(observed)==1,"no unseen update")
    observed.update({("ALL",2):[1],("ALL",4):[4],("ALL",8):[9]})
    ck(select("GLOBAL",2,27,observed)[0]==2 and select("GLOBAL",2,1,observed)[0]==1,"feedback and horizon boundary")
    ck(select("SIZE_STRATIFIED",1,27,{("FIVE_PLUS",1):[99]})[0]==1,"bucket isolation")
    # An unseen arm is a zero index, not an observed zero cost.
    rows=select("GLOBAL",1,27,{("ALL",1):[8]})[2]
    ck(rows[1]==dict(horizon=2,count=0,total_cost=0,index="0"),"unobserved arm")
    return dict(integer_index_comparison=True,empty=True,tie=True,selected_feedback_only=True,bucket_isolation=True,finite_boundary=True,unseen_arm_retained=True)
def compare(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i,r79s,r79i,r80s):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r80_independent_parent","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
    model=load("research/minimal_core/integration/r66_r17_r79_non_myopic_resource_aware_independent.py","r80_independent_bellman","68c0ba1341debb51df0bee88aed5c9d5c70ea0d4")
    interface=interface_check(a.archive)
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
    W,_=a.archive(z=r80s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r80-adaptive-predictive-horizon-r2-49477796276-1",digest="f149241811a32aaa3dd7f9722a11ccc4b8f70cd418d00c1aafbf7859c23dc89d",size=1086045,count=119,prepin="aa5e154465970a3d8a0ff49a556c2a55773b3521",finalpin="14cdf1f443a7dab387c7b67dc727d12218602bb9",result="r80-normal.json",respin="837c8608c5a4ff3bf4534df5186ab2a986b229643c431a96b8a3d250fae058df",status="R80_R2_SANDBOX_PASS",main=MAIN)
    a.flags(W);ck(W["independent_runner_certified"] is False and W["status"]=="R80_ADAPTIVE_PREDICTIVE_HORIZON_RESEARCH" and W["archive_interface"]==interface and W["repair"]=="R1_R79_INDEPENDENT_ARCHIVE_MEMBER_COUNT","R80 scope")
    ck(W["r1_failed_zip_sha256"]=="aaa6e13b252f9eb2f84700d6a13001444006945da2fdea43f5960700bc94cb49" and W["event_count"]==139968 and W["exact_R79_fixed_limit_runs"]==1728 and W["order_count"]==288 and W["modes"]==list(MODES) and W["ratios"]==list(RATIOS) and W["horizons"]==list(HORIZONS) and len(W["case_index"])==24,"R80 domain")
    ck(W["selection_feedback"]=="ONLY_ACTUALLY_CHOSEN_EVENT_COST" and W["future_context_labels_used"] is False and W["future_outcomes_used"] is False and W["retrospective_comparators_used_in_selection"] is False and W["archive_deletion"] is False,"causal scope")
    names=[(mode,A0) for mode in MODES for A0 in RATIOS]
    agg={n:Counter(dict.fromkeys(COUNT_KEYS,0)) for n in names};selection={n:Counter(dict.fromkeys(map(str,HORIZONS),0)) for n in names};wins={n:Counter() for n in names};proxy=Counter();switch=Counter();gap=Counter();tamper=Counter();first=None;one=feedback_count=0;proofs=[]
    with zipfile.ZipFile(r79s) as z,zipfile.ZipFile(r80s) as zz:
        for i,(row,c,b,q,proof,ui,vi,wi) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],J["scenarios"],K["scenario_proofs"],U["case_index"],V79["scenario_proofs"],W["case_index"],strict=True)):
            raw=z.read("r79-normal-case-%02d.json"%i);raw2=zz.read("r80-normal-case-%02d.json"%i)
            ck(raw==z.read("r79-optimized-case-%02d.json"%i) and sha(raw)==ui["sha256"]==vi["case_sha256"] and ui["index"]==i,"R79 case")
            ck(raw2==zz.read("r80-optimized-case-%02d.json"%i) and sha(raw2)==wi["sha256"] and wi["index"]==i,"R80 case")
            prev=json.loads(raw);saved=json.loads(raw2)
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],q["scenario_id"],proof["scenario_id"],ui["scenario_id"],vi["scenario_id"],wi["scenario_id"],prev["scenario_id"],saved["scenario_id"]})==1,"scenario")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in q["orders"]]==proof["order_hashes"] and [j.h(o) for o in prev["orders"]]==vi["order_hashes"],"certified rows")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"relation")
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)]
            ck(len(prev["orders"])==len(saved["orders"])==12,"order coverage")
            hashes=[]
            for (ax,rev),old,cur in zip(specs,prev["orders"],saved["orders"],strict=True):
                ck(old["axes"]==cur["axes"]==list(ax) and old["reverse"]==cur["reverse"]==rev and set(cur["runs"])=={m+":"+str(A0) for m,A0 in names},"order scope")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                expected={}
                for mode,A0 in names:
                    x=replay(order,A0,mode,R,C,S,model,p.classify)
                    cnt=x["counts"];v=cost(cnt,A0);n=(mode,A0)
                    ck(sum(x["horizon_counts"].values())==27 and sum(t["count"] for t in x["feedback_table"])==26,"feedback coverage");feedback_count+=26
                    agg[n].update(cnt);selection[n].update(x["horizon_counts"]);proxy[n]+=x["planning_work_proxy"];switch[n]+=x["horizon_switches"]
                    # Only after replay, consult retrospective fixed comparators.
                    baseline={H:old["runs"][str(H)+":"+str(A0)]["cost"] for H in HORIZONS}
                    if mode=="FIXED_1":
                        projection={k:v for k,v in x.items() if k not in ("selector_mode","horizon_journal","horizon_counts","feedback_table","horizon_switches","planning_work_proxy")}
                        ck(j.h(projection)==old["runs"]["1:"+str(A0)]["full_journal_sha256"] and v==baseline[1],"R79 fixed limit");one+=1
                    for H,y in baseline.items():wins[n][str(H)+"|"+("WIN" if v<y else "LOSS" if v>y else "TIE")]+=1
                    delta=v-min(baseline.values());gap[n]+=delta
                    witness=next((e for e in x["horizon_journal"] if e["chosen"]>1 and e["eligible"]),None)
                    if first is None and mode!="FIXED_1" and witness is not None:first=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,mode=mode,ratio=A0,decision=witness)
                    key=mode+":"+str(A0)
                    expected[key]=dict(counts=cnt,horizon_counts=x["horizon_counts"],cost=v,
                        retrospective_fixed_costs={str(H):y for H,y in baseline.items()},signed_gap_to_retrospective_best=delta,
                        horizon_switches=x["horizon_switches"],planning_work_proxy=x["planning_work_proxy"],
                        full_journal_sha256=j.h(x),feedback_table=x["feedback_table"],first_deep_choice=witness)
                    equal(cur["runs"][key],expected[key])
                firstrec=expected["GLOBAL:8"]
                for field,value in (("full_journal_sha256","0"*64),("feedback_table",[{"invented":True}]),("planning_work_proxy",-1)):
                    try:equal(dict(firstrec,**{field:value}),firstrec)
                    except ValueError:tamper[field]+=1
                    else:raise ValueError("mutated evidence accepted")
                hashes.append(j.h(dict(axes=list(ax),reverse=rev,runs=expected)))
            proofs.append(dict(scenario_id=saved["scenario_id"],case_sha256=sha(raw2),order_hashes=hashes))
    key=lambda n:n[0]+":"+str(n[1])
    counts={key(n):dict(c) for n,c in agg.items()};sel={key(n):dict(c) for n,c in selection.items()}
    work={key(n):proxy[n] for n in names};switches={key(n):switch[n] for n in names};gaps={key(n):gap[n] for n in names}
    paired={key(n):dict(c) for n,c in wins.items()}
    table={str(A0):{**{"R79_H"+str(H):U["hypothetical_costs"][str(A0)][str(H)] for H in HORIZONS},**{m:cost(agg[m,A0],A0) for m in MODES}} for A0 in RATIOS}
    ck(counts==W["counts"] and sel==W["horizon_counts"] and work==W["planning_work_proxy_counts"] and switches==W["horizon_switch_counts"] and gaps==W["signed_gap_to_retrospective_best"] and paired==W["paired_cost_outcomes"] and table==W["hypothetical_costs"] and first==W["first_deep_choice"],"aggregate equality")
    ck(one==1728 and feedback_count==134784 and sum(c["events"] for c in agg.values())==139968 and all(c["events"]==c["acquired"]+c["reused"]==7776 and c["obstructed_target"]==1740 for c in agg.values()),"event domain")
    ck(sum(sum(v.values()) for v in wins.values())==20736 and dict(tamper)=={"full_journal_sha256":288,"feedback_table":288,"planning_work_proxy":288},"comparison domain")
    ck(table["8"]["GLOBAL"]==33697 and table["8"]["FIXED_1"]==33969 and table["2"]["GLOBAL"]>table["2"]["FIXED_1"] and table["4"]["SIZE_STRATIFIED"]>table["4"]["FIXED_1"] and work["GLOBAL:8"]==193532 and work["FIXED_1:8"]==70011,"retain tradeoffs")
    put(out,dict(status="R80_R2_INDEPENDENT_ADAPTIVE_HORIZON_PASS",observed_main=MAIN,historical_main=HIST,parent=PARENT,
        exact_journal_events=139968,exact_full_journal_hashes=5184,exact_R79_fixed_limit_runs=one,selected_feedback_events=feedback_count,paired_cost_comparisons=20736,
        counts=counts,horizon_counts=sel,planning_work_proxy_counts=work,horizon_switch_counts=switches,signed_gap_to_retrospective_best=gaps,
        hypothetical_costs=table,paired_cost_outcomes=paired,first_deep_choice=first,scenario_proofs=proofs,
        archive_interface=interface,selftest=selftest(),tamper_rejected=dict(tamper),sandbox_result_sha256="837c8608c5a4ff3bf4534df5186ab2a986b229643c431a96b8a3d250fae058df",
        independent_core_import=False,independent_driver_import=False,reused_scope="R79_INDEPENDENT_SAVINGS_BELLMAN_AND_R76_TRANSPORT_CLASSIFICATION",
        regret_theorem_claimed=False,actual_memory_state_bellman_optimality=False,real_cost_calibration="NO_DATA",**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r80-independent-normal.json").read_bytes();ck(b==(out/"r80-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R80_R2_INDEPENDENT_ADAPTIVE_HORIZON_PASS" and x["exact_journal_events"]==139968 and x["exact_full_journal_hashes"]==5184,"result")
        ck(x["exact_R79_fixed_limit_runs"]==1728 and x["selected_feedback_events"]==134784 and x["paired_cost_comparisons"]==20736 and x["selftest"]["selected_feedback_only"] is True and len(x["scenario_proofs"])==24,"independent coverage")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R80_R2_INDEPENDENT_PREUPLOAD_PASS" if ok else "R80_R2_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R80_R2_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R80_R2_INDEPENDENT_PASS" if ok else "R80_R2_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("compare","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
