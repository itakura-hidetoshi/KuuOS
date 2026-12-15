"""R82 independent joint meta-policy reconstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R82 runtime or Sandbox driver import. Pinned R79 independent savings model.
All decisions reconstructed from selected prefix samples; comparators after replay.
"""
import ast,inspect,hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="84c4e30c3efb322e0faab549cd60521c921c5b6e"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,
 structure_update_applied=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
MODES=("FIXED_1","GLOBAL","SIZE_STRATIFIED") # R80 archive domain
NEW_MODES=("JOINT_GLOBAL","JOINT_SIZE_STRATIFIED")
LAMBDAS=tuple(map(F,("0","1/1000","1/400","1/10")))
BASES=("R80_FIXED_1","R80_GLOBAL","R80_SIZE_STRATIFIED","DIRECT","METACOST_GLOBAL","GUARDED_GLOBAL")
def ck(x,s):
    if not x:raise ValueError("R82-driver:"+s)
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
    ck(tuple(sig.parameters)==("z","d","digest","size","count","prepin","finalpin","result","respin","status","main") and len(nodes)==15,"archive call count/interface")
    for x in nodes:sig.bind(*([None]*len(x.args)),**{k.arg:None for k in x.keywords})
    return len(nodes)


def keys(x):return list(map(str,x))
def select(mode,M,remaining,samples,A,lam):
    ck(mode in NEW_MODES and M>=0 and remaining>=1 and A>=1 and lam>=0,"selection domain")
    g="EMPTY" if M==0 else "ALL" if mode=="JOINT_GLOBAL" else "ONE" if M==1 else "TWO_TO_FOUR" if M<=4 else "FIVE_PLUS"
    rows=[dict(action=0,count=None,total=None,immediate_lower_bound=str(A),score=str(A),observed_cost_known=True)]
    winner=0;best=F(A)
    for h in HORIZONS:
        if not M or h>remaining:continue
        observed=samples.get((g,h),[])
        ck(all(isinstance(v,F) and v>=1 for v in observed),"sample domain")
        z=sum(observed,F(0));n=len(observed);lower=F(1)+lam*h*M
        # Derive score from the prefix's list of actual selected charges.
        score=lower if z<=lower*(n+1) else z/(n+1)
        rows.append(dict(action=h,count=n,total=str(z),immediate_lower_bound=str(lower),score=str(score),observed_cost_known=False))
        if score<best:best=score;winner=h
    return winner,g,rows
def replay(order,A,mode,lam,R,C,S,model,classify):
    mem=[];history={};samples={};journal=[]
    for i,t in enumerate(order):
        M=len(mem);ck(t not in mem,"target exclusion")
        h,g,arms=select(mode,M,len(order)-i,samples,A,lam)
        selected=None;pool=mem.copy() if h else [];work=0;attempts=[];forecasts=[]
        reason="EMPTY_DIRECT" if not M else "DIRECT_META" if h==0 else "EXHAUSTED"
        while pool:
            work+=h*len(pool)
            s,(gain,p,q0,q1)=model.best(pool,t,history,h,A)
            ck(s in mem and s!=t,"source")
            f=dict(source=keys(s),horizon=h,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(p*A-1))
            if gain<=0:
                reason="COST_STOP";forecasts.append(dict(f,action="STOP"));break
            axis=model.group(s,t);ck(1<=axis<=7,"axis")
            past=history.setdefault(axis,[]);pre=[sum(past),len(past)-sum(past)]
            state,detail=classify(R[s,t],*C[t]);hit=state=="BOTH_PRESERVED";past.append(hit)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"classification")
            post=[sum(past),len(past)-sum(past)]
            attempts.append(dict(source=keys(s),group=axis,before=pre,after=post,result=state,detail=detail))
            forecasts.append(dict(f,action="QUERY",result=state));pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        V,X,O=C[t]
        if selected is None:
            w=S[t];ck(F(w["parent_value"])==V and F(w["minimum_exposure"])==X and max(map(F,w["candidate_risk"]))==V,"fallback certificate")
            mem.append(t)
        else:ck(classify(R[selected,t],V,X,O)[0]=="BOTH_PRESERVED","reuse certificate")
        charge=F(len(attempts)+A*int(selected is None))+lam*work
        feedback=None
        if h:
            past=samples.setdefault((g,h),[]);past.append(charge)
            feedback=[len(past),str(sum(past,F(0)))]
        else:ck(not attempts and work==0 and selected is None and charge==A,"direct cost")
        journal.append(dict(target=keys(t),memory_before=M,bucket=g,arms=arms,chosen=h,reason=reason,
            attempts=attempts,forecasts=forecasts,selected=keys(selected if selected is not None else t),memory_after=len(mem),obstruction=str(O),
            planning_work=work,charge=str(charge),feedback=feedback,execution_permission=False))
    # Derive all counters from the transcript, not the candidate's counters.
    chosen=[e["chosen"] for e in journal];work=sum(e["planning_work"] for e in journal)
    counts=dict(events=len(journal),reused=sum(e["reason"]=="CERTIFIED_REUSE" for e in journal),acquired=len(mem),
        probes=sum(len(e["attempts"]) for e in journal),undefined_probes=sum(a["result"]=="NO_DATA" for e in journal for a in e["attempts"]),
        cost_stops=sum(e["reason"]=="COST_STOP" for e in journal),unsearched_retained=sum(e["memory_before"]-len(e["attempts"]) for e in journal),
        obstructed_target=sum(F(e["obstruction"])>0 for e in journal),obstructed_reuse=sum(F(e["obstruction"])>0 and e["reason"]=="CERTIFIED_REUSE" for e in journal),
        nonempty_direct=sum(e["reason"]=="DIRECT_META" for e in journal),empty_direct=sum(e["reason"]=="EMPTY_DIRECT" for e in journal),
        bound_not_preferred=sum(a["action"]!=0 and F(a["immediate_lower_bound"])>=A for e in journal for a in e["arms"]))
    total=sum((F(e["charge"]) for e in journal),F(0))
    feedback_table=[dict(bucket=g,horizon=h,count=len(v),total=str(sum(v,F(0)))) for (g,h),v in sorted(samples.items())]
    ck(counts["events"]==counts["reused"]+counts["acquired"]==len(order) and counts["probes"]==sum(map(len,history.values())),"memory/posterior")
    ck(total==cost(counts,A,work,lam) and sum(v["count"] for v in feedback_table)==len(order)-chosen.count(0) and sum((F(v["total"]) for v in feedback_table),F(0))==total-A*chosen.count(0),"cost and feedback")
    return dict(mode=mode,ratio=A,lam=str(lam),counts=counts,action_counts={str(h):chosen.count(h) for h in (0,1,2,4,8)},planning_work_proxy=work,augmented_cost=str(total),
        posterior={str(g):[sum(v),len(v)-sum(v)] for g,v in sorted(history.items())},acquired=[keys(t) for t in mem],feedback_table=feedback_table,journal=journal)
def selftest():
    ck(select("JOINT_GLOBAL",0,27,{},2,F(0))[0]==0,"empty")
    ck(select("JOINT_GLOBAL",1,27,{},1,F(0))[0]==0,"direct tie")
    ck(select("JOINT_GLOBAL",10,27,{},2,F(1,10))[0]==0,"bound")
    ck(select("JOINT_GLOBAL",1,27,{},8,F(0))[0]==1,"initial")
    obs={("ALL",h):[F(6)] for h in HORIZONS}
    ck(select("JOINT_GLOBAL",1,27,obs,2,F(0))[0]==0,"learned direct")
    ck(select("JOINT_SIZE_STRATIFIED",1,27,obs,2,F(0))[0]==1,"bucket")
    ck(select("JOINT_GLOBAL",1,1,{},2,F(0))[2][-1]["action"]==1,"remaining")
    return dict(direct_known=True,direct_tie=True,bound=True,learned_direct=True,causal_bucket=True,finite_horizon=True)

def solve(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i,r79s,r79i,r80s,r80i,r81s,r81i,r82s):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r81_parent_reader","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
    par=load("research/minimal_core/integration/r66_r17_r80_adaptive_predictive_horizon_r2_independent.py","r81_r80_independent","2fc10d834a5799c22c0e6986efea173e67242377");interface=par.interface_check(a.archive)
    calls=bound_calls(a.archive)
    model=load("research/minimal_core/integration/r66_r17_r79_non_myopic_resource_aware_independent.py","r82_independent_bellman","68c0ba1341debb51df0bee88aed5c9d5c70ea0d4");tests=selftest()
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
    V,_=a.archive(z=r81i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r81-computation-aware-metareasoning-independent-49481434491-1",digest="848e8bb72ba58a07eb9e46dfabaeb1a14bfa21b312a444d38c02da689112c75b",size=262290,count=87,prepin="90655dadaf3a5eabcfb4c6b79dbdff31305edc03",finalpin="95670557b62961069aa805aa072d5b3bd2e32012",result="r81-independent-normal.json",respin="626c5b5ff6877f5515aaf78bf1a5d9fb3d45d374da0858302abe5fe742b95bf4",status="R81_INDEPENDENT_PASS",main=MAIN)
    ck(V["status"]=="R81_INDEPENDENT_COMPUTATION_AWARE_METAREASONING_PASS" and V["sandbox_result_sha256"]=="9bc98b882ffb8ca16f3e952eaf3a69b2acf9f80336c197fd0ed7203a07f1b2bd" and V["exact_journal_events"]==373248 and V["exact_full_journal_hashes"]==13824 and V["paired_cost_comparisons"]==55296 and V["exact_guarded_acquisitions"]==26205 and V["exact_excluded_horizons"]==104645 and len(V["scenario_proofs"])==24,"R81 independent binding")
    ck(all(Z[k]==V[k] for k in ("counts","horizon_counts","planning_work_proxy_counts","guarded_acquisitions","excluded_horizon_counts","horizon_switch_counts","hypothetical_augmented_costs","paired_cost_outcomes","first_guard")),"R81 independent equality")
    Z82,_=a.archive(z=r82s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r82-cost-aware-joint-meta-policy-49482275897-1",digest="448136f3aeb37d1d32edb1d168c6a36a349c4778d22de756510093d830b6a05b",size=3345279,count=141,prepin="974456f2d313abbfbf4ea9e9d1af239d44ce0322",finalpin="bc9d6031ca71e8884b914bc15873bd568051ae58",result="r82-normal.json",respin="ed8022100d1ee0c623d3c7ff64899fb86436eaa563f58fd221ed55cce553a591",status="R82_SANDBOX_PASS",main=MAIN)
    a.flags(Z82);ck(Z82["status"]=="R82_COST_AWARE_JOINT_META_POLICY_RESEARCH" and Z82["event_count"]==373248 and Z82["full_journal_hashes"]==13824 and Z82["paired_cost_comparisons"]==82944 and Z82["archive_signature_calls_bound"]==14 and len(Z82["case_index"])==24,"R82 scope")
    ck(Z82["direct_action_score"]=="KNOWN_ACQUISITION_COST" and Z82["horizon_score"]=="MAX_IMMEDIATE_BOUND_SELECTED_COST_OVER_COUNT_PLUS_ONE" and Z82["direct_tie_preferred"] is True and Z82["index_is_heuristic"] is True and Z82["unselected_outcomes_used"] is False and Z82["future_outcomes_used"] is False and Z82["retrospective_comparators_used_in_selection"] is False and Z82["unqueried_is_not_impossible"] is True and Z82["selector_overhead_charged"] is False,"R82 causal scope")
    names=[(mode,A0,lam) for mode in NEW_MODES for A0 in RATIOS for lam in LAMBDAS]
    agg={n:Counter() for n in names};actions={n:Counter() for n in names};wins={n:Counter() for n in names};proxy=Counter();totals={n:F(0) for n in names}
    base_totals={(r,l,k):F(0) for r in RATIOS for l in LAMBDAS for k in BASES}
    index=[];first_direct=None;first_feedback_direct=None;hashes=0;tamper=Counter();direct_count=0;feedback_count=0
    with zipfile.ZipFile(r81s) as zz,zipfile.ZipFile(r82s) as z82:
        for i,(row,c,b,zi,vi) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],Z["case_index"],V["scenario_proofs"],strict=True)):
            raw=zz.read("r81-normal-case-%02d.json"%i)
            ck(raw==zz.read("r81-optimized-case-%02d.json"%i) and sha(raw)==zi["sha256"]==vi["case_sha256"] and zi["index"]==vi["index"]==i,"R81 case bytes")
            prev=json.loads(raw)
            raw2=z82.read("r82-normal-case-%02d.json"%i);saved=json.loads(raw2)
            ck(raw2==z82.read("r82-optimized-case-%02d.json"%i) and sha(raw2)==Z82["case_index"][i]["sha256"] and Z82["case_index"][i]["index"]==i and saved["scenario_id"]==row["scenario_id"],"R82 case bytes")
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],zi["scenario_id"],vi["scenario_id"],prev["scenario_id"]})==1,"scenario")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in prev["orders"]]==vi["order_hashes"],"independently certified rows")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"relation")
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)];ck(len(prev["orders"])==len(saved["orders"])==12,"order coverage")
            orders=[]
            for (ax,rev),old,cur in zip(specs,prev["orders"],saved["orders"],strict=True):
                ck(old["axes"]==cur["axes"]==list(ax) and old["reverse"]==cur["reverse"]==rev,"order")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                results={}
                # No comparator is read by the policy; compare after all causal replays.
                for mode,A0,lam in names:
                    x=replay(order,A0,mode,lam,R,C,S,model,p.classify);cnt=x["counts"];w=x["planning_work_proxy"];v=cost(cnt,A0,w,lam);n=(mode,A0,lam)
                    ck(F(x["augmented_cost"])==v and sum(F(e["charge"]) for e in x["journal"])==v and sum(x["action_counts"].values())==27,"charge/action conservation")
                    ck(sum(e["planning_work"] for e in x["journal"])==w and all(e["execution_permission"] is False for e in x["journal"]),"work and authority")
                    ck(all(e["arms"][0]["action"]==0 and F(e["arms"][0]["score"])==A0 and e["chosen"]==min(e["arms"],key=lambda r:(F(r["score"]),r["action"]))["action"] for e in x["journal"]),"direct always compared")
                    ck(all(e["chosen"] or (e["planning_work"]==0 and not e["attempts"] and F(e["charge"])==A0 and e["feedback"] is None) for e in x["journal"]),"direct execution")
                    if A0==1:ck(x["action_counts"]["0"]==27 and w==cnt["probes"]==0 and v==27,"unit cost direct even at zero lambda")
                    agg[n].update(cnt);actions[n].update(x["action_counts"]);proxy[n]+=w;totals[n]+=v;hashes+=1
                    direct_count+=x["action_counts"]["0"];feedback_count+=sum(v["count"] for v in x["feedback_table"])
                    witness=next((e for e in x["journal"] if e["reason"]=="DIRECT_META"),None)
                    learned_witness=next((e for e in x["journal"] if e["reason"]=="DIRECT_META" and any(r["action"] and F(r["immediate_lower_bound"])<A0 for r in e["arms"])),None)
                    if first_direct is None and witness is not None:first_direct=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,mode=mode,ratio=A0,lam=str(lam),event=witness)
                    if first_feedback_direct is None and learned_witness is not None:first_feedback_direct=dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,mode=mode,ratio=A0,lam=str(lam),event=learned_witness)
                    key=mode+":"+str(A0)+":"+str(lam)
                    results[key]=dict(counts=cnt,action_counts=x["action_counts"],augmented_cost=str(v),planning_work_proxy=w,full_journal_sha256=j.h(x),feedback_table=x["feedback_table"],first_direct=witness,first_feedback_direct=learned_witness)
                bases={}
                for A0 in RATIOS:
                    for lam in LAMBDAS:
                        prev1=old["runs"]["METACOST_GLOBAL:"+str(A0)+":"+str(lam)]
                        prev2=old["runs"]["GUARDED_GLOBAL:"+str(A0)+":"+str(lam)]
                        d={k:F(v) for k,v in prev1["retrospective_augmented_costs"].items()}
                        ck(d=={k:F(v) for k,v in prev2["retrospective_augmented_costs"].items()},"parent comparators")
                        d.update(METACOST_GLOBAL=F(prev1["augmented_cost"]),GUARDED_GLOBAL=F(prev2["augmented_cost"]))
                        ck(set(d)==set(BASES),"baseline domain")
                        bases[A0,lam]=d
                        for k,v in d.items():base_totals[A0,lam,k]+=v
                for n in names:
                    mode,A0,lam=n;k=mode+":"+str(A0)+":"+str(lam);v=F(results[k]["augmented_cost"]);d=bases[A0,lam]
                    results[k]["retrospective_augmented_costs"]={k:str(y) for k,y in d.items()}
                    for bname,y in d.items():wins[n][bname+"|"+("WIN" if v<y else "LOSS" if v>y else "TIE")]+=1
                ck(results==cur["runs"],"R82 exact per-run transcript and comparator equality")
                k="JOINT_GLOBAL:8:1/10"
                for field,value in (("full_journal_sha256","0"*64),("feedback_table",[{"invented":True}]),("planning_work_proxy",-1),("action_counts",{"0":-1})):
                    ck(dict(results[k],**{field:value})!=cur["runs"][k],"tamper rejection");tamper[field]+=1
                orders.append(dict(axes=list(ax),reverse=rev,runs=results))
            expected=dict(scenario_id=row["scenario_id"],orders=orders);ck(expected==saved,"complete case equality");index.append(dict(index=i,scenario_id=row["scenario_id"],case_sha256=sha(raw2),order_hashes=[j.h(o) for o in orders]))
    ck(hashes==13824 and sum(c["events"] for c in agg.values())==373248 and all(c["events"]==c["acquired"]+c["reused"]==7776 and c["obstructed_target"]==1740 for c in agg.values()),"event coverage")
    ck(all(sum(actions[n].values())==7776 and sum(wins[n].values())==1728 and totals[n]==cost(agg[n],n[1],proxy[n],n[2]) for n in names),"cost coverage")
    table={str(r)+":"+str(l):{**{b:str(base_totals[r,l,b]) for b in BASES},**{m0:str(totals[m0,r,l]) for m0 in NEW_MODES}} for r in RATIOS for l in LAMBDAS}
    ck(all(table[k][b]==row[b] for k,row in Z["hypothetical_augmented_costs"].items() for b in BASES),"parent aggregate equality")
    key=lambda n:n[0]+":"+str(n[1])+":"+str(n[2])
    comparisons=sum(sum(c.values()) for c in wins.values());ck(comparisons==82944,"comparison coverage")
    improvements={m0:sum(F(row[m0])<min(F(row[b]) for b in BASES) for row in table.values()) for m0 in NEW_MODES}
    actual=dict(counts={key(n):dict(c) for n,c in agg.items()},action_counts={key(n):dict(c) for n,c in actions.items()},planning_work_proxy_counts={key(n):proxy[n] for n in names},
        hypothetical_augmented_costs=table,paired_cost_outcomes={key(n):dict(c) for n,c in wins.items()},strict_improvement_regimes=improvements,first_direct=first_direct,first_feedback_direct=first_feedback_direct)
    ck(all(Z82[k]==v for k,v in actual.items()),"R82 aggregate equality")
    ck(improvements==dict.fromkeys(NEW_MODES,0) and first_feedback_direct is not None and direct_count+feedback_count==373248 and all(v==288 for v in tamper.values()),"retain negative result and selected feedback coverage")
    put(out,dict(status="R82_INDEPENDENT_JOINT_META_POLICY_PASS",observed_main=MAIN,historical_main=HIST,parent=PARENT,
        exact_journal_events=373248,exact_full_journal_hashes=hashes,paired_cost_comparisons=comparisons,exact_direct_actions=direct_count,selected_feedback_events=feedback_count,
        sandbox_zip_members=141,scenario_proofs=index,sandbox_result_sha256="ed8022100d1ee0c623d3c7ff64899fb86436eaa563f58fd221ed55cce553a591",
        archive_signature_calls_bound=calls,selftest=tests,tamper_rejected=dict(tamper),independent_core_import=False,independent_driver_import=False,
        independent_runner_certified=False,index_is_heuristic=True,unqueried_is_not_impossible=True,selector_overhead_charged=False,real_cost_calibration="NO_DATA",
        regret_theorem_claimed=False,actual_memory_state_bellman_optimality=False,**actual,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r82-independent-normal.json").read_bytes();ck(b==(out/"r82-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R82_INDEPENDENT_JOINT_META_POLICY_PASS" and x["exact_journal_events"]==373248 and x["exact_full_journal_hashes"]==13824,"result")
        ck(x["paired_cost_comparisons"]==82944 and x["archive_signature_calls_bound"]==15 and len(x["scenario_proofs"])==24 and x["selftest"]["direct_known"] is True and x["strict_improvement_regimes"]==dict.fromkeys(NEW_MODES,0) and x["exact_direct_actions"]+x["selected_feedback_events"]==373248,"scope")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R82_INDEPENDENT_PREUPLOAD_PASS" if ok else "R82_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R82_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R82_INDEPENDENT_PASS" if ok else "R82_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
