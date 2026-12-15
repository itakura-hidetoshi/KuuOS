"""R81 independent causal metareasoning verification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
R81 runtime and Sandbox driver are not imported or executed.
Pinned R79 independent savings Bellman and certified transport rows only;
R80-style prefix replay, exact Fraction charges, comparator after replay.
"""
import ast,inspect,hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="41c70b6d68603cf8076b5573a9a8d4e899ac8d4e"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,
 structure_update_applied=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
MODES=("FIXED_1","GLOBAL","SIZE_STRATIFIED") # R80 archive domain
NEW_MODES=("METACOST_GLOBAL","GUARDED_GLOBAL")
LAMBDAS=tuple(map(F,("0","1/1000","1/400","1/10")))
BASES=("R80_FIXED_1","R80_GLOBAL","R80_SIZE_STRATIFIED","DIRECT")
def ck(x,s):
    if not x:raise ValueError("R81-driver:"+s)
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
def cost(c,A,w,lam):return F(c["probes"]+A*c["acquired"])+lam*w
def bound_calls(archive):
    # Reuse the R80 lesson: check every direct call against the real signature.
    sig=inspect.signature(archive)
    nodes=[x for x in ast.walk(ast.parse(Path(__file__).read_bytes())) if isinstance(x,ast.Call) and isinstance(x.func,ast.Attribute) and isinstance(x.func.value,ast.Name) and x.func.value.id=="a" and x.func.attr=="archive"]
    ck(tuple(sig.parameters)==("z","d","digest","size","count","prepin","finalpin","result","respin","status","main") and len(nodes)==13,"archive call count/interface")
    for x in nodes:sig.bind(*([None]*len(x.args)),**{k.arg:None for k in x.keywords})
    return len(nodes)

COUNT_KEYS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
def keys(x):return list(map(str,x))
def serial(v):
    q=F(v)
    return q.numerator if q.denominator==1 else str(q)
def select(mode,size,remaining,observed,A,lam):
    ck(mode in NEW_MODES and size>=0 and remaining>0 and A>=1 and lam>=0,"selection domain")
    if size==0:return 1,"EMPTY",[],[]
    eligible=[];excluded=[];winner=None;wn=F(0);wd=1
    for h in HORIZONS:
        if h>remaining:continue
        bound=F(1)+lam*h*size
        if mode=="GUARDED_GLOBAL" and lam>0 and bound>=A:
            excluded.append(dict(horizon=h,lower_bound=str(bound),acquire_cost=A,reason="IMMEDIATE_COST_BOUND"))
            continue
        samples=observed.get(h,[])
        ck(all(isinstance(v,F) and v>=1 for v in samples),"selected samples")
        num=sum(samples,F(0));den=len(samples)+1
        eligible.append(dict(horizon=h,count=den-1,total_cost=serial(num),index=str(num/den)))
        if winner is None or num*wd<wn*den:
            winner=h;wn=num;wd=den
    if winner is None:
        ck(mode=="GUARDED_GLOBAL" and lam>0 and bool(excluded),"direct scope")
        return 0,"COMPUTE_GUARD",[],excluded
    return winner,"ALL",eligible,excluded
def replay(order,A,mode,lam,R,C,S,model,classify):
    # Independent R80-style lists of actual selected observations; derive counters
    # from the causal transcript rather than from R81's incremental counters.
    mem=[];history={};observed={};journal=[];forecast_rows=[];selector=[];meta=[]
    for pos,t in enumerate(order):
        before=len(mem);ck(t not in mem,"causal target exclusion")
        H,g,arms,excluded=select(mode,before,len(order)-pos,observed,A,lam)
        pool=mem.copy() if H else [];attempts=[];forecasts=[];selected=None
        reason="EMPTY" if not mem else "COMPUTE_GUARD" if H==0 else "EXHAUSTED";stop=None;work=0
        while pool:
            work+=H*len(pool)
            s,(gain,p,q0,q1)=model.best(pool,t,history,H,A)
            ck(s in mem and s!=t,"admitted source")
            item=dict(source=keys(s),horizon=H,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(p*A-1))
            if gain<=0:
                reason="COST_STOP";stop=str(p);forecasts.append(dict(item,action="STOP"));break
            axis=model.group(s,t);ck(1<=axis<=7,"axis mask")
            past=history.setdefault(axis,[]);pre=[sum(past),len(past)-sum(past)]
            state,detail=classify(R[s,t],*C[t]);hit=state=="BOTH_PRESERVED";past.append(hit)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"classification")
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
        z=len(attempts)+A*int(selected is None);charged=F(z)+lam*work
        feedback=None
        if before and H:
            samples=observed.setdefault(H,[]);samples.append(charged)
            feedback=[len(samples),serial(sum(samples,F(0)))]
        if H==0:ck(before>0 and work==0 and not attempts and selected is None and bool(excluded),"direct witness")
        ck(all(F(e["lower_bound"])>=A for e in excluded),"guard bound")
        selector.append(dict(target=keys(t),bucket=g,eligible=arms,chosen=H,observed_cost=z,feedback=feedback,execution_permission=False))
        meta.append(dict(target=keys(t),planning_work=work,augmented_cost=str(charged),excluded=excluded,direct_acquisition=H==0,execution_permission=False))
    c=dict.fromkeys(COUNT_KEYS,0)
    c["events"]=len(journal);c["acquired"]=len(mem);c["reused"]=sum(x["decision"]=="CERTIFIED_REUSE" for x in journal)
    c["cost_stops"]=sum(x["decision"]=="COST_STOP" for x in journal)
    c["probes"]=sum(len(x["probes"]) for x in journal)
    c["undefined_probes"]=sum(y["result"]=="NO_DATA" for x in journal for y in x["probes"])
    c["unsearched_retained"]=sum(x["memory_before"]-len(x["probes"]) for x in journal)
    c["obstructed_target"]=sum(F(x["target_obstruction"])>0 for x in journal)
    c["obstructed_reuse"]=sum(F(x["target_obstruction"])>0 and x["decision"]=="CERTIFIED_REUSE" for x in journal)
    queries=[q for ff in forecast_rows for q in ff if q["action"]=="QUERY"]
    non=[q for q in queries if F(q["immediate_gain"])<=0]
    lc=dict(nonmyopic_probes=len(non),nonmyopic_hits=sum(q["result"]=="BOTH_PRESERVED" for q in non),nonmyopic_misses=sum(q["result"]!="BOTH_PRESERVED" for q in non),
        positive_future_value_probes=sum(F(q["gain"])>F(q["immediate_gain"]) for q in queries),horizon_truncated_events=0)
    chosen=[e["chosen"] for e in selector];direct=chosen.count(0);work=sum(e["planning_work"] for e in meta)
    charged=sum((F(e["augmented_cost"]) for e in meta),F(0))
    table=[dict(bucket="ALL",horizon=h,count=len(v),total_cost=serial(sum(v,F(0)))) for h,v in sorted(observed.items())]
    ck(c["events"]==c["acquired"]+c["reused"]==len(order) and c["probes"]==len(queries)==sum(map(len,history.values())),"journal conservation")
    ck(charged==cost(c,A,work,lam) and sum(v["count"] for v in table)==len(order)-1-direct and sum((F(v["total_cost"]) for v in table),F(0))==charged-A*(1+direct),"cost and selected feedback conservation")
    return dict(mode="ADAPTIVE",ratio=str(A),counts=c,acquired=[keys(s) for s in mem],posterior={str(g):[sum(v),len(v)-sum(v)] for g,v in sorted(history.items())},
        journal=journal,horizon=None,lookahead_counts=lc,forecast=forecast_rows,selector_mode="GLOBAL",horizon_journal=selector,
        horizon_counts={str(h):chosen.count(h) for h in HORIZONS},feedback_table=table,horizon_switches=sum(x!=y for x,y in zip(chosen,chosen[1:])),planning_work_proxy=work,
        meta_mode=mode,meta_lambda=str(lam),meta_journal=meta,guarded_acquisitions=direct,excluded_horizon_count=sum(len(e["excluded"]) for e in meta),augmented_total_cost=str(charged))
def projection(x):
    return {k:v for k,v in x.items() if k not in ("meta_mode","meta_lambda","meta_journal","guarded_acquisitions","excluded_horizon_count","augmented_total_cost")}
def selftest():
    lam=F(1,10)
    ck(select("GUARDED_GLOBAL",0,27,{},1,lam)==(1,"EMPTY",[],[]),"empty")
    h,g,arms,e=select("GUARDED_GLOBAL",10,27,{},2,lam)
    ck(h==0 and g=="COMPUTE_GUARD" and not arms and len(e)==4,"direct")
    h,g,arms,e=select("GUARDED_GLOBAL",2,27,{},2,lam)
    ck(h==1 and [x["horizon"] for x in arms]==[1,2,4] and [x["horizon"] for x in e]==[8],"partial")
    obs={1:[F(11,10)]}
    ck(select("METACOST_GLOBAL",2,27,obs,2,lam)[0]==2 and len(obs)==1,"unselected samples")
    ck(select("METACOST_GLOBAL",2,1,obs,2,lam)[0]==1,"remaining")
    ck(select("GUARDED_GLOBAL",10,27,{},1,F(0))[0]==1,"zero guard disabled")
    return dict(selected_feedback_only=True,guard_bound=True,empty=True,remaining=True,zero_guard_disabled=True)

def solve(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i,r79s,r79i,r80s,r80i,r81s):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r81_parent_reader","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
    par=load("research/minimal_core/integration/r66_r17_r80_adaptive_predictive_horizon_r2_independent.py","r81_r80_independent","2fc10d834a5799c22c0e6986efea173e67242377");interface=par.interface_check(a.archive)
    calls=bound_calls(a.archive)
    model=load("research/minimal_core/integration/r66_r17_r79_non_myopic_resource_aware_independent.py","r81_independent_bellman","68c0ba1341debb51df0bee88aed5c9d5c70ea0d4");tests=selftest()
    M,rows=a.archive(z=r75s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-49468272830-1",digest="794519d66ab2d64e7ecdfe7070d04f09b8a4614d6e0d4ba3cc23dad60c202265",size=742993,count=108,prepin="1c67204869da7bc4847908e95ae1245e126514fd",finalpin="f8bb43fd2f97ebcda6772463d980fa3d5d364f55",result="r75-normal.json",respin="8c5e575c70c6e439f0561480e2feb9669c72fcc8bf682596ccbf88ab25b23bf3",status="R75_SANDBOX_PASS",main=HIST)
    A,_=a.archive(z=r75i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r75-global-optimal-face-independent-49468813352-1",digest="8a7b45258c4852bc8db4435077677d9eb31752de0455c02401bdb26a94443646",size=178364,count=66,prepin="dfd5209e4961798bbbb651d177a520016e4ca8c4",finalpin="093f514b387653d7284794af96576630a982d66c",result="r75-independent-normal.json",respin="d6921e81929fb6ada281ff438cf67d21df483292a8036805d4aeca925ed0ae3d",status="R75_INDEPENDENT_PASS",main=HIST)
    B,_=a.archive(z=r76s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-49469823742-1",digest="8f2dce2501426b17524d80c21131e95adbc9f78180a3ff25526f8ece3a43f23d",size=644992,count=18,prepin="85f67269a0a4eebd176c3d85050630e80cc72b0a",finalpin="2e0575e22d25be512757d1c5fd61e1fbc1484599",result="r76-normal.json",respin="56c8e495fb88cfefaa19af1924a60a9ff54bebb69d57a0358543a0e887be3db4",status="R76_SANDBOX_PASS",main=MAIN)
    I,_=a.archive(z=r76i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r76-adaptive-optimal-face-independent-49470533665-1",digest="ef8e039b5a6bd257cc1bd942639a7a3ce521266330d05d91dc912794aaaf9d3a",size=34335,count=23,prepin="0624a8ef5f2b85b6eda07beeadd7174f0ed85f99",finalpin="e218a190d98de40318c79d7d8a5ed0d435713fa8",result="r76-independent-normal.json",respin="1a9e1f303804b16e5b6a8d23c26325083bb6c56bca50bc5b6f14955ea887e51c",status="R76_INDEPENDENT_PASS",main=MAIN)
    J,_=a.archive(z=r77s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-49471153797-1",digest="a798af8665cefe6165df8db0ea47d42b8e6f04da690f42395012da69ba1b57ac",size=2212764,count=26,prepin="d6c3861c4a7234ca4264f750ed6d1333e7c8a268",finalpin="2bbe9ff699eb89c6cd0c8559916e24d0a4c70c66",result="r77-normal.json",respin="e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9",status="R77_SANDBOX_PASS",main=MAIN)
    K,_=a.archive(z=r77i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r77-adaptive-optimal-face-memory-independent-49471605154-1",digest="3b1b42c26891b4d0e84122b306db1b706b7b8ceada2a404e2bbf70dc827694c5",size=68609,count=31,prepin="5ffe27df93a6d90c186c6a7aede8e025911dd5b6",finalpin="26fdad024d4c757ddc3d9b454cee8c57cd4aa9d6",result="r77-independent-normal.json",respin="b0e1c14118525df1dd264d2a38f41931a3161978f1bb257c75410a54368068e1",status="R77_INDEPENDENT_PASS",main=MAIN)
    ck(A["case_hashes"]==[x["sha256"] for x in M["case_index"]] and I["status"]=="R76_INDEPENDENT_TRANSPORT_PASS" and I["counts"]==B["counts"] and I["exact_transition_rows"]==16848,"R76 binding")
    ck(K["status"]=="R77_INDEPENDENT_MEMORY_PASS" and K["sandbox_result_sha256"]=="e4c97c62bff567f71cbdf2161b6f763e4980c8646df64cdcfa95bc5f42896ba9" and K["counts"]==J["counts"] and K["comparison"]==J["comparison"] and K["exact_journal_events"]==15552 and K["exact_order_comparisons"]==288,"R77 binding")
    ck(len(rows)==len(A["support_certificates"])==len(B["scenarios"])==len(I["case_hashes"])==len(J["scenarios"])==len(K["scenario_proofs"])==24,"case domain")
    Q,_=a.archive(z=r78s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r78-resource-aware-adaptive-memory-r2-49472715890-1",digest="4534802e256d9d2987da6f0664d9abb5f7df8dffe852568bb7658b28382a7a71",size=2099210,count=91,prepin="0fd618f5681923027060bd0ac9999fa2a6fece13",finalpin="61e99ede7dc7194ab445f56624a0baf68ffebcf4",result="r78-normal.json",respin="d533cc3e4878eba9e8f25121a0156e8ba099f1bbae889554aaf8a4e6f65bb634",status="R78_R2_SANDBOX_PASS",main=MAIN)
    a.flags(Q);ck(Q["independent_runner_certified"] is False and Q["status"]=="R78_RESOURCE_AWARE_ADAPTIVE_MEMORY_RESEARCH" and Q["repair"]=="R1_ZERO_PROBE_COUNTER_SERIALIZATION" and Q["r1_failed_zip_sha256"]=="6ac29794cd243ff132d6960043d586872c726026f8b76484a62d97c954fbc9be" and Q["selftest"]["explicit_zero_probe_cases"]==4,"R2 scope")
    ck(Q["event_count"]==69984 and Q["order_count"]==288 and Q["ratios"]==list(RATIOS) and len(Q["case_index"])==24,"R78 domain")
    ck(Q["no_future_rows_for_selection"] is True and Q["unqueried_is_not_impossible"] is True and Q["archive_deletion"] is False,"memory authority scope")
    T,_=a.archive(z=r78i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r78-resource-aware-adaptive-memory-r2-independent-49473253833-1",digest="ca5d4b44a53418edf32c12d8c3a4a64c27d7d20f235134465d64b20e9f6d4209",size=116688,count=48,prepin="d89a795daf0c7331bc88ea672a15e7f01e807136",finalpin="a1589300466a2aab1e9c86e00dbe4e96ffc4baef",result="r78-independent-normal.json",respin="af29236a5a349e93ac7ae3244d783db0975a2d8f28ef2fb7c143953973931480",status="R78_R2_INDEPENDENT_PASS",main=MAIN)
    ck(T["status"]=="R78_R2_INDEPENDENT_RESOURCE_MEMORY_PASS" and T["sandbox_result_sha256"]=="d533cc3e4878eba9e8f25121a0156e8ba099f1bbae889554aaf8a4e6f65bb634" and T["counts"]==Q["counts"] and T["hypothetical_costs"]==Q["hypothetical_costs"] and T["paired_cost_outcomes"]==Q["paired_cost_outcomes"] and T["exact_journal_events"]==69984 and T["exact_probe_records"]==92423 and len(T["scenario_proofs"])==24,"R78 independent scope")
    U,_=a.archive(z=r79s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r79-non-myopic-resource-aware-49474555959-1",digest="88fdb5286dd1fc72262b84f9929dae9755ee91da668d018cfae4a882c92bc1eb",size=875408,count=102,prepin="682afe2b97763f29d9e8b9140b027df597ebc807",finalpin="3cb9e906e9719000bb9c1aae7bdfc2ce9ee19cc7",result="r79-normal.json",respin="4d29fedc9d9abbe8cb10b210df73b81fb1d1447f8b5f028eeac5240968e2c683",status="R79_SANDBOX_PASS",main=MAIN)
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
    Y,_=a.archive(z=r80i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r80-adaptive-predictive-horizon-r2-independent-49478487476-1",digest="b2b92eadb327529509e5baad0ec5cc36426075e7f863b63af07d3020e19fd3c8",size=212397,count=76,prepin="595c1b35299721a928d39770283aabe633082c41",finalpin="f76aa0874b49eaacc90b6386c6635b1964a6ef70",result="r80-independent-normal.json",respin="bf68033ed342daa378d3cb6aa61b53c394db28ca78cea143b9a8c1a2b1b3d1c2",status="R80_R2_INDEPENDENT_PASS",main=MAIN)
    ck(Y["status"]=="R80_R2_INDEPENDENT_ADAPTIVE_HORIZON_PASS" and Y["sandbox_result_sha256"]=="837c8608c5a4ff3bf4534df5186ab2a986b229643c431a96b8a3d250fae058df" and Y["exact_journal_events"]==139968 and Y["exact_full_journal_hashes"]==5184 and Y["selected_feedback_events"]==134784 and len(Y["scenario_proofs"])==24,"R80 independent scope")
    ck(all(Y[k]==W[k] for k in ("counts","horizon_counts","planning_work_proxy_counts","horizon_switch_counts","signed_gap_to_retrospective_best","hypothetical_costs","paired_cost_outcomes","first_deep_choice","archive_interface")),"R80 independent equality")
    Z,_=a.archive(z=r81s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r81-computation-aware-metareasoning-49479881360-1",digest="b03e710ddb8fb7aac84a8fc01c8c5742c0b05fafb8cbbfaf16b6c20fff973139",size=2542789,count=130,prepin="90f377f35c0500d639351a3630cf9dd4e72b9957",finalpin="f53e316b4428c06796005b44710a1d56bf690956",result="r81-normal.json",respin="9bc98b882ffb8ca16f3e952eaf3a69b2acf9f80336c197fd0ed7203a07f1b2bd",status="R81_SANDBOX_PASS",main=MAIN)
    a.flags(Z);ck(Z["status"]=="R81_COMPUTATION_AWARE_METAREASONING_RESEARCH" and Z["event_count"]==373248 and Z["order_count"]==288 and Z["archive_signature_calls_bound"]==12 and len(Z["case_index"])==24,"R81 fixed scope")
    ck(Z["unselected_outcomes_used"] is False and Z["future_outcomes_used"] is False and Z["fixed_comparators_used_in_selection"] is False and Z["unqueried_is_not_impossible"] is True and Z["selector_overhead_charged"] is False and Z["guard_scope"]=="IMMEDIATE_COST_ONLY_NOT_GLOBAL_OR_FUTURE_LEARNING_DOMINANCE","R81 causal scope")
    names=[(mode,A0,lam) for mode in NEW_MODES for A0 in RATIOS for lam in LAMBDAS]
    agg={n:Counter() for n in names};selection={n:Counter() for n in names};wins={n:Counter() for n in names};proxy=Counter();direct=Counter();excluded=Counter();switch=Counter();totals={n:F(0) for n in names}
    base_totals={(A0,lam,b):F(0) for A0 in RATIOS for lam in LAMBDAS for b in BASES}
    one=0;index=[];first_guard=None;hashes=0;tamper=Counter()
    with zipfile.ZipFile(r80s) as z,zipfile.ZipFile(r81s) as zz:
        for i,(row,c,b,wi,yi) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],W["case_index"],Y["scenario_proofs"],strict=True)):
            raw=z.read("r80-normal-case-%02d.json"%i)
            ck(raw==z.read("r80-optimized-case-%02d.json"%i) and sha(raw)==wi["sha256"]==yi["case_sha256"] and wi["index"]==i,"R80 case")
            prev=json.loads(raw)
            raw2=zz.read("r81-normal-case-%02d.json"%i);saved=json.loads(raw2)
            ck(raw2==zz.read("r81-optimized-case-%02d.json"%i) and sha(raw2)==Z["case_index"][i]["sha256"] and Z["case_index"][i]["index"]==i and saved["scenario_id"]==row["scenario_id"],"R81 case bytes")
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],wi["scenario_id"],yi["scenario_id"],prev["scenario_id"]})==1,"scenario")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in prev["orders"]]==yi["order_hashes"],"independently certified rows")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"relation")
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)];ck(len(prev["orders"])==len(saved["orders"])==12,"order coverage")
            orders=[]
            for (ax,rev),old,cur in zip(specs,prev["orders"],saved["orders"],strict=True):
                ck(old["axes"]==cur["axes"]==list(ax) and old["reverse"]==cur["reverse"]==rev,"order")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                results={}
                # First run all causal policies, with no access to comparator costs.
                for mode,A0,lam in names:
                    x=replay(order,A0,mode,lam,R,C,S,model,p.classify);cnt=x["counts"];w=x["planning_work_proxy"];g=x["guarded_acquisitions"]
                    v=cost(cnt,A0,w,lam);ck(F(x["augmented_total_cost"])==v and sum(F(e["augmented_cost"]) for e in x["meta_journal"])==v,"charge conservation")
                    ck(sum(e["planning_work"] for e in x["meta_journal"])==w and sum(x["horizon_counts"].values())+g==27,"work and horizon conservation")
                    ck(sum(t["count"] for t in x["feedback_table"])==26-g and sum((F(t["total_cost"]) for t in x["feedback_table"]),F(0))==v-A0*(1+g),"feedback scope")
                    ck(sum(e["direct_acquisition"] for e in x["meta_journal"])==g and all(e["execution_permission"] is False for e in x["meta_journal"]),"guard and authority")
                    ck(all(F(e["lower_bound"])>=A0 for t in x["meta_journal"] for e in t["excluded"]),"guard witness")
                    n=(mode,A0,lam);agg[n].update(cnt);selection[n].update(x["horizon_counts"]);proxy[n]+=w;direct[n]+=g;excluded[n]+=x["excluded_horizon_count"];switch[n]+=x["horizon_switches"];totals[n]+=v
                    if mode=="GUARDED_GLOBAL" and A0==1 and lam>0:
                        ck(w==cnt["probes"]==0 and g==26 and cnt["acquired"]==27,"zero-benefit guard")
                    if lam==0:
                        ck(j.h(projection(x))==old["runs"]["GLOBAL:"+str(A0)]["full_journal_sha256"] and g==0,"exact R80 zero-charge limit");one+=1
                    witness=next((e for e in x["meta_journal"] if e["direct_acquisition"]),None)
                    if first_guard is None and witness is not None:first_guard=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,mode=mode,ratio=A0,lam=str(lam),event=witness)
                    key=mode+":"+str(A0)+":"+str(lam)
                    results[key]=dict(counts=cnt,horizon_counts=x["horizon_counts"],base_cost=cnt["probes"]+A0*cnt["acquired"],augmented_cost=str(v),planning_work_proxy=w,
                        guarded_acquisitions=g,excluded_horizon_count=x["excluded_horizon_count"],horizon_switches=x["horizon_switches"],
                        full_journal_sha256=j.h(x),feedback_table=x["feedback_table"],first_guard=witness)
                # Comparators enter only after causal replay.
                bases={}
                for A0 in RATIOS:
                    for lam in LAMBDAS:
                        d={"DIRECT":F(27*A0)}
                        for bm in MODES:
                            oldrun=old["runs"][bm+":"+str(A0)]
                            d["R80_"+bm]=F(oldrun["cost"])+lam*oldrun["planning_work_proxy"]
                        for k,v in d.items():base_totals[A0,lam,k]+=v
                        bases[A0,lam]=d
                for n in names:
                    mode,A0,lam=n;k=mode+":"+str(A0)+":"+str(lam);v=F(results[k]["augmented_cost"])
                    d=bases[A0,lam];results[k]["retrospective_augmented_costs"]={k:str(x) for k,x in d.items()}
                    for bname,x in d.items():wins[n][bname+"|"+("WIN" if v<x else "LOSS" if v>x else "TIE")]+=1
                ck(results==cur["runs"],"R81 exact per-run transcript and comparator equality")
                hashes+=len(results)
                for field,value in (("full_journal_sha256","0"*64),("feedback_table",[{"invented":True}]),("planning_work_proxy",-1),("excluded_horizon_count",-1)):
                    k="GUARDED_GLOBAL:8:1/10"
                    ck(dict(results[k],**{field:value})!=cur["runs"][k],"tamper rejection");tamper[field]+=1
                orders.append(dict(axes=list(ax),reverse=rev,runs=results))
            expected=dict(scenario_id=row["scenario_id"],orders=orders);ck(expected==saved,"complete case equality");index.append(dict(index=i,scenario_id=row["scenario_id"],case_sha256=sha(raw2),order_hashes=[j.h(o) for o in orders]))
    ck(one==3456 and all(c["events"]==c["acquired"]+c["reused"]==7776 and c["obstructed_target"]==1740 for c in agg.values()),"evaluation domain")
    ck(all(sum(selection[n].values())+direct[n]==7776 and sum(wins[n].values())==1152 and totals[n]==cost(agg[n],n[1],proxy[n],n[2]) for n in names),"selection and objective domain")
    ck(all(dict(agg[mode,r,F(0)])==W["counts"]["GLOBAL:"+str(r)] and proxy[mode,r,F(0)]==W["planning_work_proxy_counts"]["GLOBAL:"+str(r)] for mode in NEW_MODES for r in RATIOS),"R80 exact aggregate limit")
    key=lambda n:n[0]+":"+str(n[1])+":"+str(n[2])
    table={str(r)+":"+str(lam):{**{b:str(base_totals[r,lam,b]) for b in BASES},**{mode:str(totals[mode,r,lam]) for mode in NEW_MODES}} for r in RATIOS for lam in LAMBDAS}
    ck(all(base_totals[r,lam,"R80_GLOBAL"]==F(W["hypothetical_costs"][str(r)]["GLOBAL"])+lam*W["planning_work_proxy_counts"]["GLOBAL:"+str(r)] for r in RATIOS for lam in LAMBDAS),"baseline aggregation")
    actual=dict(counts={key(n):dict(c) for n,c in agg.items()},horizon_counts={key(n):dict(c) for n,c in selection.items()},planning_work_proxy_counts={key(n):proxy[n] for n in names},
       guarded_acquisitions={key(n):direct[n] for n in names},excluded_horizon_counts={key(n):excluded[n] for n in names},horizon_switch_counts={key(n):switch[n] for n in names},
       hypothetical_augmented_costs=table,paired_cost_outcomes={key(n):dict(c) for n,c in wins.items()},first_guard=first_guard)
    ck(all(Z[k]==v for k,v in actual.items()),"R81 aggregate equality")
    events=sum(c["events"] for c in agg.values());comparisons=sum(sum(c.values()) for c in wins.values())
    ck(events==373248 and hashes==13824 and comparisons==55296 and sum(direct.values())==26205 and sum(excluded.values())==104645 and all(v==288 for v in tamper.values()),"independent coverage")
    ck(all(min(F(row[m]) for m in NEW_MODES)>=min(F(row[b]) for b in BASES) for row in table.values()),"retain absence of strict overall improvement")
    put(out,dict(status="R81_INDEPENDENT_COMPUTATION_AWARE_METAREASONING_PASS",observed_main=MAIN,historical_main=HIST,parent=PARENT,
        exact_journal_events=events,exact_full_journal_hashes=hashes,exact_R80_zero_charge_runs=one,paired_cost_comparisons=comparisons,
        exact_guarded_acquisitions=sum(direct.values()),exact_excluded_horizons=sum(excluded.values()),sandbox_zip_members=130,scenario_proofs=index,
        sandbox_result_sha256="9bc98b882ffb8ca16f3e952eaf3a69b2acf9f80336c197fd0ed7203a07f1b2bd",archive_signature_calls_bound=calls,
        selftest=tests,tamper_rejected=dict(tamper),independent_core_import=False,independent_driver_import=False,independent_runner_certified=False,
        guard_scope="IMMEDIATE_COST_ONLY_NOT_GLOBAL_OR_FUTURE_LEARNING_DOMINANCE",unqueried_is_not_impossible=True,selector_overhead_charged=False,
        regret_theorem_claimed=False,actual_memory_state_bellman_optimality=False,real_cost_calibration="NO_DATA",**actual,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r81-independent-normal.json").read_bytes();ck(b==(out/"r81-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R81_INDEPENDENT_COMPUTATION_AWARE_METAREASONING_PASS" and x["exact_journal_events"]==373248 and x["exact_full_journal_hashes"]==13824,"result")
        ck(x["exact_R80_zero_charge_runs"]==3456 and x["paired_cost_comparisons"]==55296 and x["exact_guarded_acquisitions"]==26205 and x["exact_excluded_horizons"]==104645 and x["archive_signature_calls_bound"]==13 and len(x["scenario_proofs"])==24,"independent scope")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R81_INDEPENDENT_PREUPLOAD_PASS" if ok else "R81_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R81_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R81_INDEPENDENT_PASS" if ok else "R81_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
