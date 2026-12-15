"""R84 independent adaptive marginal computation reconstruction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Neither R84 runtime nor R84 Sandbox driver is imported.
Cost interval recurrence instead of savings bounds; independently replay
observed-prefix decisions; exact score audit uses pinned R83 independent model.
"""
import ast,inspect,hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from collections import Counter
from itertools import permutations
ROOT=Path(__file__).resolve().parents[3]
MAIN="e6030110e0e0df48a6e774256c605d713c5c85d9"
HIST="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="4044f602a58f7f5635d93f24ccf07c06feaf3b7c"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,
 native_whole_cycle_executed=False,performance_certified=False,production_activation=False,current_main_certified=False,
 structure_update_applied=False)
RATIOS=(1,2,4,8,16,32)
HORIZONS=(1,2,4,8)
MODES=("FIXED_1","GLOBAL","SIZE_STRATIFIED") # R80 archive domain
NEW_MODES=("INTERVAL_EXACT","INTERVAL_COST_STOP")
LAMBDAS=tuple(map(F,("0","1/1000","1/400","1/10")))
BASES=("R80_FIXED_1","R80_GLOBAL","R80_SIZE_STRATIFIED","DIRECT","METACOST_GLOBAL","GUARDED_GLOBAL","JOINT_GLOBAL","JOINT_SIZE_STRATIFIED","NET_MYOPIC","NET_PREDICTIVE")
def ck(x,s):
    if not x:raise ValueError("R84-driver:"+s)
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
    ck(tuple(sig.parameters)==("z","d","digest","size","count","prepin","finalpin","result","respin","status","main") and len(nodes)==19,"archive call count/interface")
    for x in nodes:sig.bind(*([None]*len(x.args)),**{k.arg:None for k in x.keywords})
    return len(nodes)


from functools import lru_cache
def keys(x):return list(map(str,x))
def group(s,t):return int(s[0]!=t[0])+2*int(s[1]!=t[1])+4*int(s[2]!=t[2])
@lru_cache(maxsize=262144)
def expense_interval(n,k,a,b,A,c):
    ck(0<=k<=n and a>=1 and b>=1 and A>=1 and c>=0,"expense interval domain")
    if n==0:return F(0),F(0)
    # Bounds on expected COST, rather than bounds on savings. A feasible
    # fixed policy gives the upper bound; a clairvoyant relaxation gives
    # the lower bound via the endpoint chord of the Bernoulli saving.
    if k==0:
        lower=n*(A-F(a,a+b)*max(F(0),A-1-c))
        upper=n*min(F(A),1+c+F(b,a+b)*A)
        ck(lower<=upper,"base cost bounds")
        return lower,upper
    dl,du=expense_interval(n-1,k-1,a,b,A,c)
    hl,hu=expense_interval(n-1,k-1,a+1,b,A,c)
    fl,fu=expense_interval(n-1,k-1,a,b+1,A,c)
    ql=1+c+(b*A+a*hl+b*fl)/(a+b)
    qu=1+c+(b*A+a*hu+b*fu)/(a+b)
    return min(A+dl,ql),min(A+du,qu)
@lru_cache(maxsize=262144)
def score_interval(n,k,a,b,A,c):
    ck(n>=1 and 0<=k<n,"score depth")
    dl,du=expense_interval(n-1,k,a,b,A,c)
    hl,hu=expense_interval(n-1,k,a+1,b,A,c)
    fl,fu=expense_interval(n-1,k,a,b+1,A,c)
    ql=1+c+(b*A+a*hl+b*fl)/(a+b)
    qu=1+c+(b*A+a*hu+b*fu)/(a+b)
    return A+dl-qu,A+du-ql
def select_round(n,A,lam,mode,history,pool,t):
    ck(n>=1 and mode in NEW_MODES and bool(pool),"round domain")
    M=len(pool);c=lam*n*M
    depths=(0,) if n==1 else (0,1) if n==2 else (0,1,n-1)
    stages=[];previous=None
    for pos,k in enumerate(depths):
        intervals=[];rows=[]
        for s in pool:
            axis=group(s,t);ck(1<=axis<=7,"axis")
            past=history.get(axis,[]);a=1+sum(past);b=1+len(past)-sum(past)
            l,u=score_interval(n,k,a,b,A,c)
            ck(l<=u,"interval order")
            if previous is not None:
                pl,pu=previous[s];ck(pl<=l<=u<=pu,"nested cost projection")
            intervals.append((l,u))
            rows.append(dict(source=keys(s),group=axis,a=a,b=b,lower=str(l),upper=str(u)))
        previous=dict(zip(pool,intervals,strict=True))
        lo=max([F(0)]+[v[0] for v in intervals]);hi=max([F(0)]+[v[1] for v in intervals])
        # Direct acquisition wins a nonpositive lower-bound tie; otherwise
        # newest admitted source with maximal lower bound wins.
        selected=None if lo==0 else next(s for s in reversed(pool) if previous[s][0]==lo)
        gap=hi-lo;work=(k+1)*M
        nxt=lam*(depths[pos+1]+1)*M if pos+1<len(depths) else None
        if gap==0:decision="CERTIFIED"
        elif mode=="INTERVAL_COST_STOP" and nxt is not None and gap<=nxt:decision="MARGINAL_COST"
        else:decision="REFINE"
        stages.append(dict(depth=k,work=work,charge=str(lam*work),rows=rows,selected=keys(selected) if selected is not None else None,
            best_lower=str(lo),best_upper=str(hi),regret_bound=str(gap),next_charge=None if nxt is None else str(nxt),decision=decision))
        if decision!="REFINE":
            return selected,dict(horizon=n,pool_size=M,frozen_model_charge=str(c),stages=stages,
                selected=keys(selected) if selected is not None else None,regret_bound=str(gap),decision=decision,work=sum(z["work"] for z in stages))
    raise ValueError("independent refinement failed to terminate")
def replay(order,A,mode,lam,R,C,S,classify):
    ck(mode in NEW_MODES and A>=1 and lam>=0 and len(set(order))==len(order),"replay domain")
    mem=[];history={};journal=[]
    for i,t in enumerate(order):
        M=len(mem);ck(t not in mem,"causal target exclusion")
        h=min(4,len(order)-i);pool=mem.copy();attempts=[];rounds=[];selected=None;guard=None
        reason="EMPTY" if not M else "EXHAUSTED"
        while pool:
            c=lam*h*len(pool);upper=h*(A-1)-c
            if upper<=0:
                guard=dict(horizon=h,pool_size=len(pool),frozen_model_charge=str(c),net_gain_upper_bound=str(upper))
                reason="BOUND_STOP";break
            s,r=select_round(h,A,lam,mode,history,pool,t);rounds.append(r)
            if s is None:
                r["action"]="STOP";reason="COST_STOP";break
            ck(s in mem and s!=t,"admitted source")
            axis=group(s,t);past=history.setdefault(axis,[]);pre=[sum(past),len(past)-sum(past)]
            state,detail=classify(R[s,t],*C[t]);hit=state=="BOTH_PRESERVED"
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"classification")
            past.append(hit);post=[sum(past),len(past)-sum(past)]
            attempts.append(dict(source=keys(s),group=axis,before=pre,after=post,result=state,detail=detail))
            r.update(action="QUERY",result=state);pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        V,X,O=C[t]
        if selected is None:
            cert=S[t];ck(F(cert["parent_value"])==V and F(cert["minimum_exposure"])==X and max(map(F,cert["candidate_risk"]))==V,"fallback certificate")
            mem.append(t)
        else:ck(classify(R[selected,t],V,X,O)[0]=="BOTH_PRESERVED","reuse certificate")
        work=sum(z["work"] for r in rounds for z in r["stages"])
        charge=F(len(attempts)+A*int(selected is None))+lam*work
        journal.append(dict(target=keys(t),memory_before=M,horizon=h,chosen=h if work else 0,reason=reason,guard=guard,
            attempts=attempts,rounds=rounds,selected=keys(selected if selected is not None else t),memory_after=len(mem),
            obstruction=str(O),planning_work=work,charge=str(charge),execution_permission=False))
    # Reconstruct aggregate counters from the finished independent journal.
    chosen=[e["chosen"] for e in journal];rr=[r for e in journal for r in e["rounds"]]
    counts=dict(events=len(journal),reused=sum(e["reason"]=="CERTIFIED_REUSE" for e in journal),acquired=len(mem),
        probes=sum(len(e["attempts"]) for e in journal),undefined_probes=sum(a["result"]=="NO_DATA" for e in journal for a in e["attempts"]),
        cost_stops=sum(e["reason"]=="COST_STOP" for e in journal),bound_stops=sum(e["reason"]=="BOUND_STOP" for e in journal),
        unsearched_retained=sum(e["memory_before"]-len(e["attempts"]) for e in journal),
        obstructed_target=sum(F(e["obstruction"])>0 for e in journal),obstructed_reuse=sum(F(e["obstruction"])>0 and e["reason"]=="CERTIFIED_REUSE" for e in journal),
        unranked_direct=chosen.count(0),ranking_rounds=len(rr),refinement_stages=sum(len(r["stages"]) for r in rr),
        extra_refinements=sum(len(r["stages"])-1 for r in rr),certified_rounds=sum(r["decision"]=="CERTIFIED" for r in rr),
        budget_rounds=sum(r["decision"]=="MARGINAL_COST" for r in rr),budget_direct_rounds=sum(r["decision"]=="MARGINAL_COST" and r["action"]=="STOP" for r in rr),
        nonzero_gap_rounds=sum(F(r["regret_bound"])>0 for r in rr))
    work=sum(e["planning_work"] for e in journal);total=sum((F(e["charge"]) for e in journal),F(0))
    ck(counts["events"]==counts["reused"]+counts["acquired"]==len(order) and counts["probes"]==sum(map(len,history.values())),"memory and observation")
    ck(counts["ranking_rounds"]==counts["certified_rounds"]+counts["budget_rounds"] and counts["nonzero_gap_rounds"]==counts["budget_rounds"] and counts["refinement_stages"]==counts["ranking_rounds"]+counts["extra_refinements"],"refinement conservation")
    ck(total==cost(counts,A,work,lam),"all stages charged")
    return dict(mode=mode,ratio=A,lam=str(lam),counts=counts,action_counts={str(h):chosen.count(h) for h in (0,1,2,3,4)},planning_work_proxy=work,augmented_cost=str(total),
        posterior={str(g):[sum(v),len(v)-sum(v)] for g,v in sorted(history.items())},acquired=[keys(t) for t in mem],journal=journal)
def selftest(prior):
    cases=checks=0
    for A in RATIOS:
        for a in range(1,5):
            for b in range(1,5):
                for c in (F(0),F(1,10),F(2),F(20)):
                    for n in range(1,5):
                        d,q=prior.alternatives(n,a,b,A,c);gain=d-q
                        last=None
                        for k in range(n):
                            l,u=score_interval(n,k,a,b,A,c)
                            ck(l<=gain<=u,"independent exact score enclosure")
                            if last is not None:ck(last[0]<=l<=u<=last[1],"nested")
                            last=l,u;checks+=1
                        ck(last==(gain,gain),"terminal exact");cases+=1
    s=(F(0),F(0),F(0));t=(F(1),F(0),F(0))
    for mode in NEW_MODES:
        _,r=select_round(4,2,F(0),mode,{},[s],t)
        ck(r["decision"]=="CERTIFIED" and F(r["regret_bound"])==0,"zero charge exact")
        # Synthetic all-direct certificate, no transport classification permitted.
        C={s:(F(0),F(0),F(0)),t:(F(0),F(0),F(0))}
        S={v:dict(parent_value="0",minimum_exposure="0",candidate_risk=["0"]) for v in C}
        def forbidden(*args):raise ValueError("unexpected probe")
        x=replay([s,t],1,mode,F(0),{},C,S,forbidden)
        ck(x["planning_work_proxy"]==0 and x["counts"]["probes"]==0 and x["augmented_cost"]=="2","unit direct")
    return dict(model_cases=cases,gain_interval_checks=checks,terminal_exact=True,nested=True,zero_charge_exact=True,unit_direct=True,cost_representation=True)

def solve(out,r71s,r71i,r75s,r75i,r76s,r76i,r77s,r77i,r78s,r78i,r79s,r79i,r80s,r80i,r81s,r81i,r82s,r82i,r83s,r83i,r84s):
    p=load("research/minimal_core/integration/r66_r17_r78_resource_aware_adaptive_memory_r2_independent.py","r81_parent_reader","9b45f63c4e9cd6f1471adc942c721f31fe9daf09");j=p.reader();a=j.parent_reader()
    par=load("research/minimal_core/integration/r66_r17_r80_adaptive_predictive_horizon_r2_independent.py","r81_r80_independent","2fc10d834a5799c22c0e6986efea173e67242377");interface=par.interface_check(a.archive)
    calls=bound_calls(a.archive)
    prior=load("research/minimal_core/integration/r66_r17_r83_expected_net_computation_independent.py","r84_independent_cost_model","9cb5619afe501f5dc34138692e9062bfb98c60f0");tests=selftest(prior)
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
    V82,_=a.archive(z=r82i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r82-cost-aware-joint-meta-policy-independent-49491255484-1",digest="1c53eac3a5deb481c716a721fc095ab0f0169e3350c67c76ac7477005a848542",size=311445,count=98,prepin="77f603616c997eda1a16e9ae8483f0ed1c55c69a",finalpin="35a8a3ce1e95e854c806551333968e16da8a443b",result="r82-independent-normal.json",respin="122929ed1d448e0df1ff968fbfb18f0d555eb9a37b7d0c60682cba65b548a085",status="R82_INDEPENDENT_PASS",main=MAIN)
    a.flags(Z82);ck(Z82["status"]=="R82_COST_AWARE_JOINT_META_POLICY_RESEARCH" and V82["status"]=="R82_INDEPENDENT_JOINT_META_POLICY_PASS" and V82["sandbox_result_sha256"]=="ed8022100d1ee0c623d3c7ff64899fb86436eaa563f58fd221ed55cce553a591","R82 scope")
    ck(V82["exact_journal_events"]==373248 and V82["exact_full_journal_hashes"]==13824 and V82["paired_cost_comparisons"]==82944 and V82["exact_direct_actions"]==90568 and V82["selected_feedback_events"]==282680 and len(V82["scenario_proofs"])==24,"R82 independent coverage")
    ck(all(Z82[k]==V82[k] for k in ("counts","action_counts","planning_work_proxy_counts","hypothetical_augmented_costs","paired_cost_outcomes","strict_improvement_regimes","first_direct","first_feedback_direct")) and V82["strict_improvement_regimes"]=={"JOINT_GLOBAL":0,"JOINT_SIZE_STRATIFIED":0},"retain R82 negative result")
    Z83,_=a.archive(z=r83s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r83-expected-net-computation-49492633342-1",digest="486a67ec7c2007524be3b82450c1d378eca40c82ba5d125dcc48bab225902560",size=3966769,count=152,prepin="f8283dd80a3e8441580c868fa946b0f10969dd8f",finalpin="2ea24410be9d6a56ed38975bb5fdd96de6ff5b4a",result="r83-normal.json",respin="d099f86dbb34680176ce0aecce24b421b95bbd4edfd91702ba053180157999ca",status="R83_SANDBOX_PASS",main=MAIN)
    V83,_=a.archive(z=r83i,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r83-expected-net-computation-independent-49503835842-1",digest="b66fd3bda295c38e9aa78f7f3962efd8839ba02f5710687948b8d61b43b664b1",size=361830,count=109,prepin="6725b96fc266269f4f7f5fd2fcdc2b461bce0fed",finalpin="f8f1c9cd1c76251ae1620d4c3b2f1f7969ca2cc1",result="r83-independent-normal.json",respin="d70ee7e6908ffaa0b5a88f606e750d380956effa9f894a06f0ba17d825ddda2f",status="R83_INDEPENDENT_PASS",main=MAIN)
    a.flags(Z83);ck(Z83["status"]=="R83_EXPECTED_NET_COMPUTATION_RESEARCH" and V83["status"]=="R83_INDEPENDENT_EXPECTED_NET_COMPUTATION_PASS" and V83["sandbox_result_sha256"]=="d099f86dbb34680176ce0aecce24b421b95bbd4edfd91702ba053180157999ca","R83 scope")
    ck(V83["exact_journal_events"]==373248 and V83["exact_full_journal_hashes"]==13824 and V83["paired_cost_comparisons"]==110592 and V83["exact_nonmyopic_probes"]==13198 and V83["exact_nonmyopic_hits"]==3757 and V83["exact_bound_stops"]==69696 and V83["charged_negative_rankings"]==47460 and len(V83["scenario_proofs"])==24,"R83 independent coverage")
    ck(all(Z83[k]==V83[k] for k in ("counts","action_counts","planning_work_proxy_counts","hypothetical_augmented_costs","paired_cost_outcomes","strict_improvement_regimes","first_guard","first_nonmyopic","first_cost_stop")) and V83["strict_improvement_regimes"]=={"NET_MYOPIC":0,"NET_PREDICTIVE":2},"retain R83 outcomes")
    Z84,_=a.archive(z=r84s,d="research/minimal_core/evidence/integration/central-core-native-r66-r17-r84-adaptive-marginal-computation-49505932789-1",digest="b43d6e36787d0c89a58b92d7aba6dedc7e6ccca5f6cc62f691f4d220bd5ee9d9",size=3521606,count=163,prepin="e7dc61004d1e6648e75532122e1356800410aed6",finalpin="56dc51575066345d079de9d4ee80bf47b731668d",result="r84-normal.json",respin="9b20adc051c50a0a05e2ac73f4320ab5cc3192afc048ae0ef8552a7a296e04c4",status="R84_SANDBOX_PASS",main=MAIN)
    a.flags(Z84);ck(Z84["status"]=="R84_ADAPTIVE_MARGINAL_COMPUTATION_RESEARCH" and Z84["event_count"]==373248 and Z84["full_journal_hashes"]==13824 and Z84["paired_cost_comparisons"]==138240 and Z84["archive_signature_calls_bound"]==18 and len(Z84["case_index"])==24,"R84 scope")
    ck(Z84["bounds"]=="ALL_DIRECT_OR_ALWAYS_QUERY_LOWER_AND_CLAIRVOYANT_CHORD_UPPER" and Z84["refinement"]=="DEPTH_0_1_TERMINAL_FIXED_HORIZON_AT_MOST_4" and Z84["marginal_stop"]=="UPPER_BOUND_ON_LOCAL_SCORE_IMPROVEMENT_LE_NEXT_STAGE_CHARGE" and Z84["all_stages_charged"] is True and Z84["exact_audit_after_replay"] is True and Z84["local_regret_not_global"] is True and Z84["guard_scope"]=="MODEL_ONLY_NOT_IMPOSSIBILITY" and Z84["actual_multigroup_bellman_optimality"] is False and Z84["pure_computation_value_claimed"] is False and Z84["unselected_outcomes_used"] is False and Z84["future_outcomes_used"] is False and Z84["retrospective_comparators_used_in_selection"] is False and Z84["unqueried_is_not_impossible"] is True and Z84["selector_overhead_charged"] is False,"R84 scope and limitations")
    names=[(mode,A0,lam) for mode in NEW_MODES for A0 in RATIOS for lam in LAMBDAS]
    agg={n:Counter() for n in names};actions={n:Counter() for n in names};wins={n:Counter() for n in names};proxy=Counter();totals={n:F(0) for n in names}
    base_totals={(r,l,k):F(0) for r in RATIOS for l in LAMBDAS for k in BASES}
    index=[];first_guard=None;first_budget=None;first_nonzero_regret=None;hashes=0;interval_checks=0;round_checks=0;tamper=Counter();regret_totals={n:F(0) for n in names};max_regret={n:F(0) for n in names}
    with zipfile.ZipFile(r83s) as zz,zipfile.ZipFile(r84s) as z84:
        for i,(row,c,b,zi,vi) in enumerate(zip(rows,A["support_certificates"],B["scenarios"],Z83["case_index"],V83["scenario_proofs"],strict=True)):
            raw=zz.read("r83-normal-case-%02d.json"%i)
            ck(raw==zz.read("r83-optimized-case-%02d.json"%i) and sha(raw)==zi["sha256"]==vi["case_sha256"] and zi["index"]==vi["index"]==i,"R83 case bytes")
            prev=json.loads(raw)
            raw2=z84.read("r84-normal-case-%02d.json"%i);saved=json.loads(raw2)
            ck(raw2==z84.read("r84-optimized-case-%02d.json"%i) and sha(raw2)==Z84["case_index"][i]["sha256"] and Z84["case_index"][i]["index"]==i and saved["scenario_id"]==row["scenario_id"],"R84 case bytes")
            ck(len({row["scenario_id"],c["scenario_id"],b["scenario_id"],zi["scenario_id"],vi["scenario_id"],prev["scenario_id"]})==1,"scenario")
            ck(j.h(b["transitions"])==I["case_hashes"][i] and [j.h(o) for o in prev["orders"]]==vi["order_hashes"],"certified rows")
            C=j.certificate_grid(c);S=a.keyed(row);R={(j.k(x["source"]),j.k(x["target"])):x for x in b["transitions"]}
            ck(S.keys()==C.keys() and set(R)=={(s,t) for s in C for t in C if s!=t},"relation")
            specs=[(ax,rev) for ax in permutations(range(3)) for rev in (False,True)];ck(len(prev["orders"])==len(saved["orders"])==12,"order coverage")
            orders=[]
            for (ax,rev),old,cur in zip(specs,prev["orders"],saved["orders"],strict=True):
                ck(old["axes"]==cur["axes"]==list(ax) and old["reverse"]==cur["reverse"]==rev,"order")
                order=sorted(C,key=lambda t:tuple(t[k] for k in ax),reverse=rev)
                results={};replays={}
                # Run every causal policy before any exact-score audit or retrospective comparator.
                for mode,A0,lam in names:
                    replays[mode,A0,lam]=replay(order,A0,mode,lam,R,C,S,p.classify)
                for mode,A0,lam in names:
                    n=(mode,A0,lam);x=replays.pop(n);cnt=x["counts"];w=x["planning_work_proxy"];v=cost(cnt,A0,w,lam)
                    ck(F(x["augmented_cost"])==v and sum(F(e["charge"]) for e in x["journal"])==v and sum(x["action_counts"].values())==27,"charge/action conservation")
                    ck(sum(e["planning_work"] for e in x["journal"])==w and all(e["execution_permission"] is False for e in x["journal"]),"work and authority")
                    if A0==1:ck(x["action_counts"]["0"]==27 and w==cnt["probes"]==0 and v==27,"unit direct")
                    agg[n].update(cnt);actions[n].update(x["action_counts"]);proxy[n]+=w;totals[n]+=v;hashes+=1
                    run_regret=F(0);run_max=F(0);run_intervals=0;gw=None;bw=None;rw=None
                    for e in x["journal"]:
                        if e["guard"] is not None:
                            ck(F(e["guard"]["net_gain_upper_bound"])<=0,"model guard")
                            if gw is None:gw=e
                        ck(e["planning_work"]==sum(r["work"] for r in e["rounds"]),"actual work")
                        for r in e["rounds"]:
                            h=r["horizon"];M0=r["pool_size"];c0=F(r["frozen_model_charge"]);ck(c0==lam*h*M0,"fixed surrogate")
                            ck(r["work"]==sum(z["work"] for z in r["stages"]),"all stages charged")
                            last=None;exact=None
                            for z in r["stages"]:
                                ck(z["work"]==(z["depth"]+1)*M0 and F(z["charge"])==lam*z["work"] and len(z["rows"])==M0,"stage charge")
                                current={};actual={}
                                for a0 in z["rows"]:
                                    s=tuple(a0["source"]);l,u=F(a0["lower"]),F(a0["upper"]);d0,q0=prior.alternatives(h,a0["a"],a0["b"],A0,c0);g=d0-q0
                                    ck(l<=g<=u,"post-replay exact score enclosure")
                                    if last is not None:ck(last[s][0]<=l<=u<=last[s][1],"nested intervals")
                                    current[s]=(l,u);actual[s]=g;run_intervals+=1
                                lower=max([F(0)]+[v0[0] for v0 in current.values()]);upper=max([F(0)]+[v0[1] for v0 in current.values()])
                                choice=None if z["selected"] is None else tuple(z["selected"])
                                ck((lower==0 if choice is None else current[choice][0]==lower and lower>0) and F(z["best_lower"])==lower and F(z["best_upper"])==upper and F(z["regret_bound"])==upper-lower,"stage choice and bound")
                                if z["decision"]=="REFINE":ck(F(z["regret_bound"])>0 and z["next_charge"] is not None and (mode=="INTERVAL_EXACT" or F(z["regret_bound"])>F(z["next_charge"])),"refinement decision")
                                last=current;exact=actual
                            z=r["stages"][-1];chosen=None if r["selected"] is None else tuple(r["selected"])
                            ck(r["decision"]==z["decision"] and r["selected"]==z["selected"] and r["regret_bound"]==z["regret_bound"] and (chosen is None)==(r["action"]=="STOP"),"terminal decision")
                            regret=max([F(0)]+list(exact.values()))-(F(0) if chosen is None else exact[chosen]);gap=F(r["regret_bound"])
                            ck(0<=regret<=gap,"local regret bound")
                            if r["decision"]=="CERTIFIED":ck(regret==gap==0,"exact optimal score")
                            else:
                                ck(mode=="INTERVAL_COST_STOP" and r["decision"]=="MARGINAL_COST" and 0<gap<=F(z["next_charge"]),"marginal stop")
                                if bw is None:bw=dict(event=e,round_index=e["rounds"].index(r),exact_local_regret=str(regret))
                            if regret>0 and rw is None:rw=dict(event=e,round_index=e["rounds"].index(r),exact_local_regret=str(regret))
                            run_regret+=regret;run_max=max(run_max,regret);round_checks+=1
                    interval_checks+=run_intervals;regret_totals[n]+=run_regret;max_regret[n]=max(max_regret[n],run_max)
                    def witness(e):return dict(scenario_id=row["scenario_id"],axes=list(ax),reverse=rev,mode=mode,ratio=A0,lam=str(lam),witness=e)
                    if first_guard is None and gw is not None:first_guard=witness(gw)
                    if first_budget is None and bw is not None:first_budget=witness(bw)
                    if first_nonzero_regret is None and rw is not None:first_nonzero_regret=witness(rw)
                    key=mode+":"+str(A0)+":"+str(lam)
                    results[key]=dict(counts=cnt,action_counts=x["action_counts"],augmented_cost=str(v),planning_work_proxy=w,full_journal_sha256=j.h(x),
                        interval_checks=run_intervals,exact_local_regret_sum=str(run_regret),exact_local_regret_max=str(run_max),first_guard=gw,first_budget=bw,first_nonzero_regret=rw)
                bases={}
                for A0 in RATIOS:
                    for lam in LAMBDAS:
                        prev1=old["runs"]["NET_MYOPIC:"+str(A0)+":"+str(lam)]
                        prev2=old["runs"]["NET_PREDICTIVE:"+str(A0)+":"+str(lam)]
                        d={k:F(v) for k,v in prev1["retrospective_augmented_costs"].items()}
                        ck(d=={k:F(v) for k,v in prev2["retrospective_augmented_costs"].items()},"parent comparators")
                        d.update(NET_MYOPIC=F(prev1["augmented_cost"]),NET_PREDICTIVE=F(prev2["augmented_cost"]))
                        ck(set(d)==set(BASES),"baseline domain")
                        bases[A0,lam]=d
                        for k,v in d.items():base_totals[A0,lam,k]+=v
                for n in names:
                    mode,A0,lam=n;k=mode+":"+str(A0)+":"+str(lam);v=F(results[k]["augmented_cost"]);d=bases[A0,lam]
                    results[k]["retrospective_augmented_costs"]={k:str(y) for k,y in d.items()}
                    for bname,y in d.items():wins[n][bname+"|"+("WIN" if v<y else "LOSS" if v>y else "TIE")]+=1
                ck(results==cur["runs"],"R84 exact per-run transcript and comparator equality")
                k="INTERVAL_COST_STOP:8:1/10"
                for field,value in (("full_journal_sha256","0"*64),("planning_work_proxy",-1),("action_counts",{"0":-1}),("exact_local_regret_max","-1"),("interval_checks",-1)):
                    ck(dict(results[k],**{field:value})!=cur["runs"][k],"tamper rejection");tamper[field]+=1
                orders.append(dict(axes=list(ax),reverse=rev,runs=results))
            expected=dict(scenario_id=row["scenario_id"],orders=orders);ck(expected==saved,"complete case equality");index.append(dict(index=i,scenario_id=row["scenario_id"],case_sha256=sha(raw2),order_hashes=[j.h(o) for o in orders]))
    ck(hashes==13824 and sum(c["events"] for c in agg.values())==373248 and all(c["events"]==c["acquired"]+c["reused"]==7776 and c["obstructed_target"]==1740 for c in agg.values()),"event coverage")
    ck(all(sum(actions[n].values())==7776 and sum(wins[n].values())==2880 and totals[n]==cost(agg[n],n[1],proxy[n],n[2]) for n in names),"cost coverage")
    ck(round_checks==sum(c["ranking_rounds"] for c in agg.values()) and interval_checks>=round_checks and all(regret_totals[n]==0 for n in names if n[0]=="INTERVAL_EXACT"),"post-replay audit coverage")
    ck(all(agg["INTERVAL_EXACT",r,F(0)]==agg["INTERVAL_COST_STOP",r,F(0)] and proxy["INTERVAL_EXACT",r,F(0)]==proxy["INTERVAL_COST_STOP",r,F(0)] for r in RATIOS),"zero charge mode limit")
    table={str(r)+":"+str(l):{**{b:str(base_totals[r,l,b]) for b in BASES},**{m0:str(totals[m0,r,l]) for m0 in NEW_MODES}} for r in RATIOS for l in LAMBDAS}
    ck(all(table[k][b]==row[b] for k,row in Z83["hypothetical_augmented_costs"].items() for b in BASES),"parent aggregate equality")
    key=lambda n:n[0]+":"+str(n[1])+":"+str(n[2])
    comparisons=sum(sum(c.values()) for c in wins.values());ck(comparisons==138240,"comparison coverage")
    improvements={m0:sum(F(row[m0])<min(F(row[b]) for b in BASES) for row in table.values()) for m0 in NEW_MODES}
    actual=dict(counts={key(n):dict(c) for n,c in agg.items()},action_counts={key(n):dict(c) for n,c in actions.items()},planning_work_proxy_counts={key(n):proxy[n] for n in names},
        hypothetical_augmented_costs=table,paired_cost_outcomes={key(n):dict(c) for n,c in wins.items()},strict_improvement_regimes=improvements,
        first_guard=first_guard,first_budget=first_budget,first_nonzero_regret=first_nonzero_regret,
        exact_local_regret_totals={key(n):str(regret_totals[n]) for n in names},exact_local_regret_maxima={key(n):str(max_regret[n]) for n in names},
        post_replay_interval_checks=interval_checks,post_replay_round_checks=round_checks)
    ck(all(Z84[k]==v for k,v in actual.items()),"R84 aggregate equality")
    budget=sum(c["budget_rounds"] for c in agg.values());budget_direct=sum(c["budget_direct_rounds"] for c in agg.values())
    certified=sum(c["certified_rounds"] for c in agg.values());stages=sum(c["refinement_stages"] for c in agg.values())
    ck(interval_checks==7192623 and round_checks==592156 and budget==3101 and budget_direct==2529 and certified==589055 and stages==1667677,"exact coverage")
    ck(improvements=={"INTERVAL_EXACT":0,"INTERVAL_COST_STOP":0} and first_budget is not None and first_nonzero_regret is not None and max(max_regret.values())==F(5,3) and all(v==288 for v in tamper.values()),"retain positive and negative results")
    ck(all(F(table[str(r)+":1/10"]["INTERVAL_COST_STOP"])<F(table[str(r)+":1/10"]["INTERVAL_EXACT"]) for r in (2,4,8,16,32)),"cost reduction in fixed high-cost scope")
    ck(all(F(table[k]["INTERVAL_COST_STOP"])>=min(F(table[k][b]) for b in BASES) for k in table),"no strict overall improvement")
    put(out,dict(status="R84_INDEPENDENT_ADAPTIVE_MARGINAL_COMPUTATION_PASS",observed_main=MAIN,historical_main=HIST,parent=PARENT,
        exact_journal_events=373248,exact_full_journal_hashes=hashes,paired_cost_comparisons=comparisons,
        exact_budget_stops=budget,exact_budget_direct_rounds=budget_direct,exact_certified_rounds=certified,exact_refinement_stages=stages,
        sandbox_zip_members=163,scenario_proofs=index,sandbox_result_sha256="9b20adc051c50a0a05e2ac73f4320ab5cc3192afc048ae0ef8552a7a296e04c4",
        archive_signature_calls_bound=calls,selftest=tests,tamper_rejected=dict(tamper),independent_core_import=False,independent_driver_import=False,
        independent_runner_certified=False,all_stages_charged=True,exact_audit_after_replay=True,local_regret_not_global=True,guard_scope="MODEL_ONLY_NOT_IMPOSSIBILITY",
        unqueried_is_not_impossible=True,selector_overhead_charged=False,real_cost_calibration="NO_DATA",regret_theorem_claimed=False,
        actual_memory_state_bellman_optimality=False,actual_multigroup_bellman_optimality=False,pure_computation_value_claimed=False,**actual,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ.get("OBSERVED_MAIN","NO_DATA"),historical_main=HIST)
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in ("BIND","SOLVE","RESTORE")}
    ok=False;why=None;digest=None
    try:
        ck(sc["observed_main"]==MAIN and st==dict.fromkeys(st,"success"),"stages/main")
        b=(out/"r84-independent-normal.json").read_bytes();ck(b==(out/"r84-independent-optimized.json").read_bytes(),"process equality")
        x=json.loads(b);ck(x["status"]=="R84_INDEPENDENT_ADAPTIVE_MARGINAL_COMPUTATION_PASS" and x["exact_journal_events"]==373248 and x["exact_full_journal_hashes"]==13824,"result")
        ck(x["paired_cost_comparisons"]==138240 and x["archive_signature_calls_bound"]==19 and len(x["scenario_proofs"])==24 and x["selftest"]["model_cases"]==1536 and x["selftest"]["gain_interval_checks"]==3840 and x["post_replay_interval_checks"]==7192623 and x["post_replay_round_checks"]==592156 and x["exact_budget_stops"]==3101 and x["strict_improvement_regimes"]=={"INTERVAL_EXACT":0,"INTERVAL_COST_STOP":0},"scope")
        digest=sha(b);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R84_INDEPENDENT_PREUPLOAD_PASS" if ok else "R84_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,obstruction=why,independent_result_sha256=digest,files=files(out),independent_runner_certified=False,**sc,**FLAGS))
def final(out):
    d=Path(os.environ["DIRECTORY"]);p=rd(d/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c,t,h=os.environ["COMMIT"],os.environ["TREE"],os.environ["DIGEST"]
    ok=False;why=None
    try:
        ck(p["status"]=="R84_INDEPENDENT_PREUPLOAD_PASS" and st==dict.fromkeys(st,"success") and all(p[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final stages/scope")
        a=rd(out/"final-zip-audit.json")
        ck(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==h and a["exact_member_count"]==len(p["files"])+1,"final ZIP")
        ck(files(d)==dict(p["files"],**{"receipt.json":sha((d/"receipt.json").read_bytes())}),"persisted bytes")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R84_INDEPENDENT_PASS" if ok else "R84_INDEPENDENT_FAILURE",steps=st,obstruction=why,independent_result_sha256=p["independent_result_sha256"],artifact_id=os.environ["ARTIFACT"],artifact_digest=h,evidence_commit=c,evidence_tree=t,files=files(out),independent_runner_certified=ok,**sc,**FLAGS))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    ck(op in ("solve","preupload","final"),"command")
    globals()[op](*(Path(x).resolve() for x in args))
