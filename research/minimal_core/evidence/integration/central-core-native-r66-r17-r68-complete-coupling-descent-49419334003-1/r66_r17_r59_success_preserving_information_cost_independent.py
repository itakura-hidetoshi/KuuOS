"""R59 independent audit using normalized scalar risk reduction recursion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No R59 runtime import: additive conditional Brier/variance gains and direct
mutual information, followed by fixed-policy conditional replay. Synthetic only.
"""
import hashlib,importlib.util,itertools,json,math,os,sys,zipfile,copy
from fractions import Fraction as Q
from functools import lru_cache
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r59-success-preserving-information-cost-r2-49277632992-1"
OLD_RUN=49277632992;OLD_HEAD="b91ed674a6ee3e48a344e85a0b254e4886c5c754"
OLD_RUNNER="GitHub Actions 1000449707";OLD_BOOT="ec77e6e3-126f-47c2-8ffc-a8df5cf41815"
ZIP="6e9e1a4dcf0fedefb90f6a5a046466430cb085571a27b9e7f317c34a8622b17e"
INPUT="3b3a6c63d392eeeb91e600bc6e8bf846f80f85e88b4a076a60f4563408daaf3b"
REPORT="b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa"
PINPUT="c83b4980bd91a7f68e50536a808901c60929c7c3daebf9afbeb2edd7add896c2"
PARENT="9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700"
GRAPH="1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37"
R57="0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab"
IR="5466cf3fcbe76d18d045d89ed0382f48c780246c1f99b638e06af9a8d69f6092"
AGREEMENT="9fd6d20fd8a5052621b59dcc5ef6ccc45a984a31605f3056ab89ee1b7867c707"
OBSTRUCTION="cea88a19cc882687344317bd1da104c8c8401fa197a5aaa1a7e1690221522556"
FAILED="feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE")
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT","R59_POLICY","R59_RESTORE","R59_INDEPENDENT")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2);EXT=(True,True,True,False,False,False,False,True,True)
MODES=(("R58_BASELINE",0),("COST_FIRST_INFORMATION",0),("WEIGHTED_1",1),("WEIGHTED_4",4),("WEIGHTED_16",16),("WEIGHTED_64",64),("WEIGHTED_256",256))
PRIORS=(Q(1,4),Q(1,2),Q(3,4));BUDGETS=(13,14,16,18);ALL=511
def need(ok,label):
    if not ok:raise ValueError("R59-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def oracle():
    p=HERE.with_name("r66_r17_r58_robust_acquisition_policy_independent.py")
    need(blob(p.read_bytes())=="55ac808a61b68069c246dcc99a80967ce9e31dba","parent_oracle_pin")
    s=importlib.util.spec_from_file_location("r59_independent_a58",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def check(a,b,label="report"):
    if isinstance(b,dict):
        need(isinstance(a,dict) and set(a)==set(b),label+":fields")
        for k,v in b.items():check(a[k],v,label+"."+k)
    elif isinstance(b,list):
        need(isinstance(a,list) and len(a)==len(b),label+":length")
        for x,y in zip(a,b,strict=True):check(x,y,label+"[]")
    elif isinstance(b,float):
        need(type(a) in (int,float) and math.isfinite(a) and abs(a-b)<=2e-12,label+":numerical")
    else:need(type(a)==type(b) and a==b,label)
def dot(p,v):return sum((x*y for x,y in zip(p,v,strict=True)),Q())
def ss(v):return list(map(str,v))
def grid():
    return [(l,q,((1-l)*(1-q),(1-l)*q,l*(1-q),l*q)) for l,q in itertools.product(PRIORS,PRIORS)]
def graph(g):
    tasks=g["obligation_graph"]["tasks"]
    need(tuple(t["id"] for t in tasks)==NAMES and tuple(tuple(NAMES.index(a) for a in t["requires"]) for t in tasks)==PRE,"graph_tasks")
    # Build reachable ideals by traversing enabled tasks, rather than testing all masks.
    states={};todo=[0]
    while todo:
        m=todo.pop()
        if m in states:continue
        enabled=tuple(i for i,req in enumerate(PRE) if not m>>i&1 and all(m>>j&1 for j in req))
        states[m]=enabled;todo.extend(m|1<<i for i in enabled)
    observed={}
    for t in g["obligation_graph"]["closed_states"]:
        m=sum(1<<NAMES.index(x) for x in t["synthetic_completed"])
        need(m not in observed and t["synthetic_only"] is True and t["execution_permission"] is False and t["request_review_completed"]==bool(m&256),"graph_record")
        observed[m]=tuple(NAMES.index(a) for a in t["next_evidence_obligations"])
    need(states==observed and len(states)==47 and sum(map(len,states.values()))==104 and ALL in states,"graph")
    need(g["obligation_graph"]["actual_completed"]==[] and g["obligation_graph"]["actual_dispatch_allowed"] is g["obligation_graph"]["actual_request_ready"] is False,"graph_actual")
    return states
def solver(frontier,K):
    floor={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    # Exact completion mass from independent convolution of retry counts.
    @lru_cache(None)
    def convolution(rem,b,h):
        if b<0:return Q()
        if not rem:return Q(1)
        i=(rem&-rem).bit_length()-1;s,n,_=K[i][h]
        return sum((s*n**k*convolution(rem^(1<<i),b-(k+1)*COST[i],h) for k in range(b//COST[i])),Q())
    @lru_cache(None)
    def channel(i,p):
        rows=[]
        for k in range(3):
            weights=tuple(p[h]*K[i][h][k] for h in range(4));v=sum(weights)
            if v:rows.append((k,v,tuple(w/v for w in weights)))
        need(sum(v for k,v,t in rows)==1 and tuple(sum(v*t[h] for k,v,t in rows) for h in range(4))==p,"posterior_martingale")
        # Law of total variance, expressed as conditional squared deviations.
        j=sum((v*sum((x-y)**2 for x,y in zip(t,p,strict=True)) for k,v,t in rows),Q())
        m=sum((v*((t[2]+t[3])-(p[2]+p[3]))**2 for k,v,t in rows),Q())
        z=sum((v*((t[1]+t[3])-(p[1]+p[3]))**2 for k,v,t in rows),Q())
        mi=math.fsum(float(v*t[h])*math.log(float(t[h]/p[h])) for k,v,t in rows for h in range(4) if t[h])
        need(min(j,m,z)>=0 and mi>=-2e-12,"local_gain")
        return tuple(rows),(j,m,z,mi)
    def score(v,mode):
        suc,c,g,_,_,_,_=v
        if mode==0:return suc,-c
        if mode==1:return suc,-c,g
        return suc,MODES[mode][1]*g-c,-c
    # Value = success, spend, joint gain, model gain, readiness gain, Shannon gain, ties.
    def terminal(done):return (Q(int(done)),Q(),Q(),Q(),Q(),0.,())
    @lru_cache(None)
    def values(m,b,p):
        need(m in frontier and b>=0 and sum(p)==1 and min(p)>0,"state")
        if m==ALL or b<floor[m]:
            return (terminal(m==ALL),)*len(MODES)
        options=[]
        target=dot(p,tuple(convolution(ALL^m,b,h) for h in range(4)))
        for i in frontier[m]:
            if COST[i]>b:continue
            rows,g=channel(i,p)
            children=[]
            for k,a,t in rows:
                child=(terminal(False),)*len(MODES) if k==2 else values(m|1<<i if k==0 else m,b-COST[i],t)
                children.append((a,child))
            results=[]
            for j in range(len(MODES)):
                weighted=tuple(sum((a*u[j][k] for a,u in children),Q()) for k in range(5))
                p0,c,joint,model,ready=weighted
                mi=math.fsum([g[3]]+[float(a)*u[j][5] for a,u in children])
                need(p0==target and 0<p0<=1 and 0<=c+COST[i]<=b,"every_action_completion")
                results.append((p0,c+COST[i],joint+g[0],model+g[1],ready+g[2],mi,(i,)))
            options.append(tuple(results))
        need(bool(options),"enabled")
        selected=[]
        for j in range(len(MODES)):
            rows=[r[j] for r in options];high=max(score(v,j) for v in rows)
            equal=[v for v in rows if score(v,j)==high]
            ties=tuple(sorted(v[6][0] for v in equal))
            winner=min(equal,key=lambda v:v[6][0])
            selected.append(winner[:6]+(ties,))
        return tuple(selected)
    @lru_cache(None)
    def fixed(m,b,p,j):
        # Replay the chosen scalar policy as a vector of four latent-state outcomes.
        v=values(m,b,p)[j]
        if not v[6]:return (Q(int(m==ALL)),)*4,(Q(),)*4
        i=v[6][0];rows,_=channel(i,p)
        cv=[Q()]*4;cc=[Q(COST[i])]*4
        for k,a,t in rows:
            if k==2:continue
            z,c=fixed(m|1<<i if k==0 else m,b-COST[i],t,j)
            for h in range(4):
                cv[h]+=K[i][h][k]*z[h];cc[h]+=K[i][h][k]*c[h]
        need(tuple(cv)==tuple(convolution(ALL^m,b,h) for h in range(4)) and all(0<=u<=b for u in cc) and dot(p,cv)==v[0] and dot(p,cc)==v[1],"fixed_conditional")
        return tuple(cv),tuple(cc)
    return values,fixed,convolution,channel,score
def derive(inp,r,g,ir,p57,report):
    need(inp==dict(schema="r59-success-preserving-information-cost-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r),parent_summary_digest=dig(ir["fresh"]),parent_input_sha256=PINPUT,parent_report_sha256=PARENT,parent_graph_report_sha256=GRAPH,parent_independent_result_sha256=IR,parent_final_receipt_blob="476dd16808d0f45199a081f13b3e8f41fd9966ff",prior_git_archives=46,raw_failure_artifacts=1),"input")
    need(r["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and ir["status"]=="R58_INDEPENDENT_ROBUST_ACQUISITION_PASS" and p57["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and ir["sandbox"]==ir["fresh"] and r["model_revealed_bound_equal_cases"]==ir["fresh"]["model_revealed_bound_equal_cases"]==36 and ir["fresh"]["zero_grid_maximin_gap_cases"]==4 and ir["fresh"]["conditional_convolution_root_checks"]==144,"parent")
    for t in (r,ir,ir["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"parent_scope")
    need(r["memory_head"]==g["memory_head"]==ir["fresh"]["memory_head"]==JOIN and r["checkpoint_digest"]==g["checkpoint_digest"]==ir["fresh"]["checkpoint_digest"]==CHECKPOINT,"memory")
    need(p57["task_costs"]==dict(zip(NAMES,COST)) and p57["task_external"]==dict(zip(NAMES,EXT)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"] and [m["id"] for m in p57["models"]]==["BASE_SYNTHETIC","CONSERVATIVE_SYNTHETIC"],"parent_kernel")
    K=tuple(tuple(tuple(map(Q,m[("external" if EXT[i] else "evidence")+"_"+z])) for m in p57["models"] for z in ("low","high")) for i in range(9))
    need(all(sum(row)==1 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    frontier=graph(g);pri=grid();values,fixed,conv,channel,score=solver(frontier,K)
    baseline={(t["budget"],t["policy_id"]):t for t in r["policy_results"]}
    conditional={t["budget"]:tuple(map(Q,t["conditional_success"])) for t in ir["fresh"]["convolution_rows"]}
    need(len(baseline)==36 and set(conditional)==set(BUDGETS),"parent_tables")
    plans=[];groups=[];cross=[];robust=[];free=0;trade=0;changed=0;monotone=0
    for b in BUDGETS:
        catalogue=[]
        need(tuple(conv(ALL,b,h) for h in range(4))==conditional[b],"root_convolution")
        for j,(l,q,p) in enumerate(pri):
            vals=values(0,b,p);old=baseline[b,j];base=vals[0];costfirst=vals[1]
            s0,c0=fixed(0,b,p,0)
            need(base[0]==Q(old["review_probability"]) and base[1]==Q(old["expected_spend"]) and ss(s0)==old["conditional_review_probability"] and ss(c0)==old["conditional_expected_spend"] and [NAMES[i] for i in base[6]]==old["optimal_first_tasks"] and (NAMES[base[6][0]] if base[6] else None)==old["deterministic_first_task"],"baseline")
            need(costfirst[1]==base[1] and costfirst[2]>=base[2],"cost_first")
            free+=int(costfirst[2]>base[2]);prev=costfirst;rows=[]
            for k,((name,lam),v) in enumerate(zip(MODES,vals,strict=True)):
                prob,cost,G,M,Z,mi,ties=v;sv,cv=fixed(0,b,p,k)
                need(sv==conditional[b] and dot(p,sv)==prob==base[0] and dot(p,cv)==cost>=base[1],"success_preservation")
                need(0<=G<=1-dot(p,p) and 0<=M<=l*(1-l) and 0<=Z<=q*(1-q) and -2e-12<=mi<=-math.fsum(float(x)*math.log(float(x)) for x in p)+2e-12,"info_bounds")
                if k>=2:
                    need(G>=prev[2] and cost>=prev[1] and all(lam*G-cost>=lam*u[2]-u[1] for u in vals),"weight_order");prev=v;monotone+=1
                    trade+=int(G>costfirst[2] and cost>base[1])
                first=ties[0] if ties else None
                changed+=int(k>0 and first!=(base[6][0] if base[6] else None))
                row=dict(budget=b,prior_id=j,conservative_prior=str(l),readiness_prior=str(q),joint_prior=ss(p),mode=name,weight=str(lam),review_probability=str(prob),conditional_review_probability=ss(sv),expected_spend=str(cost),conditional_expected_spend=ss(cv),joint_brier_reduction=str(G),model_variance_reduction=str(M),readiness_variance_reduction=str(Z),shannon_information_nats=round(max(0.,mi),15),extra_cost_vs_r58=str(cost-base[1]),extra_joint_gain_vs_r58=str(G-base[2]),first_task=NAMES[first] if first is not None else None,optimal_first_tasks=[NAMES[i] for i in ties],synthetic_only=True,execution_permission=False)
                rows.append(row);plans.append(row);catalogue.append((j,k,sv,cv))
            points=[(Q(t["expected_spend"]),Q(t["joint_brier_reduction"])) for t in rows]
            # Pareto comparison over the sampled modes, keeping duplicate ties.
            nondom=[rows[i]["mode"] for i,(c,x) in enumerate(points) if not any(d<=c and y>=x and (d,y)!=(c,x) for d,y in points)]
            groups.append(dict(budget=b,prior_id=j,pareto_sampled_modes=nondom,distinct_cost_gain_points=len(set(points)),cost_first_strict_information_improvement=costfirst[2]>base[2],synthetic_only=True,execution_permission=False))
        scores=[]
        for j,k,sv,cv in catalogue:
            spends=[];regrets=[]
            for e,(l,q,p) in enumerate(pri):
                prob=dot(p,sv);cost=dot(p,cv);old=baseline[b,e];reg=cost-Q(old["expected_spend"])
                need(prob==Q(old["review_probability"]) and 0<=reg and cost<=b,"common_policy")
                cross.append(dict(budget=b,policy_prior_id=j,mode=MODES[k][0],evaluation_prior_id=e,review_probability=str(prob),expected_spend=str(cost),cost_regret_vs_prior_optimum=str(reg)))
                spends.append(cost);regrets.append(reg)
            scores.append(dict(policy_prior_id=j,mode=MODES[k][0],worst_grid_spend=str(max(spends)),worst_grid_cost_regret=str(max(regrets))))
        best=min(Q(x["worst_grid_spend"]) for x in scores);reg=min(Q(x["worst_grid_cost_regret"]) for x in scores)
        robust.append(dict(budget=b,sampled_policy_scores=scores,min_worst_grid_spend=str(best),min_worst_grid_cost_regret=str(reg),min_worst_grid_spend_policies=[dict(policy_prior_id=x["policy_prior_id"],mode=x["mode"]) for x in scores if Q(x["worst_grid_spend"])==best],min_worst_grid_regret_policies=[dict(policy_prior_id=x["policy_prior_id"],mode=x["mode"]) for x in scores if Q(x["worst_grid_cost_regret"])==reg],scope="SAMPLED_COMMON_POLICIES_ONLY_NOT_UNRESTRICTED_COST_MINIMAX",execution_permission=False))
    need((len(plans),len(groups),len(cross),len(robust),monotone,free,trade,changed)==(252,36,2268,4,180,0,81,35),"coverage")
    expected=dict(schema="r59-success-preserving-information-cost-v1",status="R59_CONDITIONAL_SUCCESS_PRESERVING_INFORMATION_COST",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=46,raw_failure_artifacts=1,model_scope=r["model_scope"],prior_scope=r["prior_scope"],retry_scope=r["retry_scope"],cost_scope=r["cost_scope"],stopping_scope="STOP_ON_COMPLETION_DECLINED_OR_IMPOSSIBLE_REMAINING_COST_FLOOR_NO_POST_FAILURE_EXPLORATION",objective_scope="PRIMARY_COMPLETION_EXACT_THEN_COST_OR_EXACT_JOINT_BRIER_GAIN_WEIGHTED_MINUS_COST",shannon_scope="NUMERICAL_MEASUREMENT_NOT_EXACT_SELECTION",weight_scope="SYNTHETIC_SENSITIVITY_NOT_AUTHORIZED_PREFERENCE",modes=[dict(id=n,weight=str(w)) for n,w in MODES],policy_cases=252,group_cases=36,cross_prior_cost_cases=2268,robust_cost_budget_cases=4,baseline_exact_cases=36,conditional_success_vector_checks=252,weighted_monotonicity_checks=180,cost_first_information_improvement_cases=free,strict_cost_information_tradeoff_cases=trade,first_task_changed_cases=changed,policy_cache_states=values.cache_info().currsize,policy_results=plans,group_results=groups,cross_prior_cost_results=cross,robust_cost_results=robust,actual_frontier=r["actual_frontier"],dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**SCOPE,**FLAGS)
    check(report,expected)
    summary=dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,policy_cases_checked=252,baseline_cases_checked=36,conditional_success_vector_checks=252,cross_prior_cost_cases_checked=2268,group_cases_checked=36,robust_cost_budget_cases_checked=4,weighted_monotonicity_checks=180,cost_first_information_improvement_cases=free,strict_cost_information_tradeoff_cases=trade,first_task_changed_cases=changed,scalar_cache_states=values.cache_info().currsize,fixed_cache_states=fixed.cache_info().currsize,convolution_cache_states=conv.cache_info().currsize,channel_cache_states=channel.cache_info().currsize,independent_method="NORMALIZED_SCALAR_ADDITIVE_RISK_REDUCTION_DIRECT_KL_AND_FIXED_POLICY_REPLAY",**SCOPE,**FLAGS)
    values.cache_clear();fixed.cache_clear();conv.cache_clear();channel.cache_clear()
    return summary,expected
def compare(z,out):
    pre=oracle().parent_oracle().archive_oracle().archive(z,2289010,259,ZIP,"937df6375e717645afd209457df06aae4fbb88fb")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="3dd4e1b68d54bb93c3aa52ff05169448fdce015c" and blob(ap.read_bytes())=="13f9e170283a2eddd5bb4d966bd1f222580819d1" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49277632992-zip-audit.json"),"receipts")
    need(pre["status"]=="R59_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["status"]=="R59_INFORMATION_COST_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["artifact_id"]=="16747505611" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="9d861bc8a0be6c1faed8cbecd5b2c25bc761a4cb" and fr["evidence_tree"]=="34b8c95934a9b4947f628b96d33ff2a14d9ebf5a" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_gate")
    api=read(out/"49277632992-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    files={"r59-input.json":INPUT,"r59-normal.json":REPORT,"r59-optimized.json":REPORT,"r58-normal.json":PARENT,"r56-normal.json":GRAPH,"r57-normal.json":R57,"r59-r1-replay-agreement.json":AGREEMENT,"r59-r1-git-obstruction.json":OBSTRUCTION,"r58-independent-r1-failure.zip":FAILED}
    with zipfile.ZipFile(z) as f:
        data={name:f.read(name) for name in files}
        for name,digest in files.items():need(sha(data[name])==digest and pre["files"][name]==digest and data[name]==(out/name).read_bytes(),"exact:"+name)
        oldir=json.loads(f.read("r58-independent-result.json"))
        newir=read(out/"r58-independent-result.json")
        omit=("run_id","runner","boot")
        need({k:v for k,v in oldir.items() if k not in omit}=={k:v for k,v in newir.items() if k not in omit},"parent_independent_replay")
        oldplan=json.loads(f.read("r51-frozen-plan.json"));need(oldplan["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and oldplan["run_id"]==OLD_RUN and f.testzip() is None,"sandbox_identity")
    need(json.loads(data["r59-r1-git-obstruction.json"])["manifest_hashes_verified"]==251 and json.loads(data["r59-r1-replay-agreement.json"])["original_final_certificate"] is False,"r1_obstruction")
    order=("r59-input.json","r58-normal.json","r56-normal.json")
    old,expected=derive(*(json.loads(data[n]) for n in order),oldir,json.loads(data["r57-normal.json"]),json.loads(data["r59-normal.json"]))
    fresh,expected2=derive(*(read(out/n) for n in order),newir,read(out/"r57-normal.json"),read(out/"r59-normal.json"))
    need(old==fresh,"independent_summary");check(expected,expected2,"independent_replay")
    # Negative evidence: alter one field in each independent comparison layer.
    for label,section,key,value in (("success","policy_results","review_probability","1"),("cost","policy_results","expected_spend","1"),("brier","policy_results","joint_brier_reduction","1"),("shannon","policy_results","shannon_information_nats",1.),("cross","cross_prior_cost_results","cost_regret_vs_prior_optimum","1"),("robust","robust_cost_results","min_worst_grid_cost_regret","1")):
        bad=copy.deepcopy(expected[section]);bad[0][key]=value
        try:check(bad,expected[section],label)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    for key,value in (("authority",True),("actual_probability_model","CALIBRATED"),("objective_weight_authorized",True)):
        correct=expected[key]
        try:check(value,correct,key)
        except ValueError:pass
        else:need(False,"tamper:"+key)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r59-independent-result.json",dict(status="R59_INDEPENDENT_INFORMATION_COST_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_git_archives_reaudited=47,raw_failure_artifacts=1,r1_git_manifest_hashes_verified=251,policy_cases_checked=504,baseline_cases_checked=72,conditional_success_vector_checks=504,cross_prior_cost_cases_checked=4536,group_cases_checked=72,robust_cost_budget_cases_checked=8,weighted_monotonicity_checks=360,independent_tamper_refusals=True,**SCOPE,**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r59-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R59_INDEPENDENT_INFORMATION_COST_PASS" and r.get("policy_cases_checked")==504 and r.get("cross_prior_cost_cases_checked")==4536 and r.get("weighted_monotonicity_checks")==360 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R59_INDEPENDENT_PREUPLOAD_PASS" if ok else "R59_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R59_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r59-independent-result.json"]==sha(rb) and pre["files"]["r59-input.json"]==INPUT and pre["files"]["r59-normal.json"]==pre["files"]["r59-optimized.json"]==REPORT and pre["files"]["r59-r1-replay-agreement.json"]==AGREEMENT and pre["files"]["r59-r1-git-obstruction.json"]==OBSTRUCTION and pre["files"]["r58-independent-r1-failure.zip"]==FAILED,"binding")
    r=json.loads(rb)
    need(r["status"]=="R59_INDEPENDENT_INFORMATION_COST_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox_runner"]==OLD_RUNNER and r["sandbox_boot"]==OLD_BOOT and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    required=dict(prior_git_archives_reaudited=47,raw_failure_artifacts=1,r1_git_manifest_hashes_verified=251,policy_cases_checked=504,baseline_cases_checked=72,conditional_success_vector_checks=504,cross_prior_cost_cases_checked=4536,group_cases_checked=72,robust_cost_budget_cases_checked=8,weighted_monotonicity_checks=360,independent_tamper_refusals=True)
    need(all(r[k]==v for k,v in required.items()),"coverage")
    for t in (r,r["fresh"],r["sandbox"]):need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"no_authority")
    f=r["fresh"];need(f["cost_first_information_improvement_cases"]==0 and f["strict_cost_information_tradeoff_cases"]==81 and f["first_task_changed_cases"]==35 and f["policy_cases_checked"]==252 and f["cross_prior_cost_cases_checked"]==2268 and f["weighted_monotonicity_checks"]==180,"numeric")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r59-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for bs,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,bs,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R59_INFORMATION_COST_INDEPENDENT_PASS" if ok else "R59_INFORMATION_COST_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
