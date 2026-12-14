"""R60 independent audit: likelihood-mass regret minimization, terminal moments.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
R59 runtime reconstructs the seven fixed reference policies; R60 runtime is
not imported by this oracle. All new decision values are independently
computed as reductions of perfect-information regret. Synthetic only.
"""
import hashlib,importlib.util,itertools,json,math,os,subprocess,sys,zipfile,copy
from pathlib import Path
from fractions import Fraction as Q
from functools import lru_cache
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
OLD_MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
ADDED="formal/KUOS/Architecture/QiC60GenuineHigherIncidenceDescentV6_85.lean"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r60-prospective-decision-value-49281908144-1"
OLD_RUN=49281908144;OLD_HEAD="eff02ea5bed63e56f5b05bafc264f401d61bfa18"
OLD_RUNNER="GitHub Actions 1000449719";OLD_BOOT="24817165-f683-4e2f-884f-f2194168fbf8"
ZIP="d4b478c022956ab6321f847f4c7c02f4fd459b4a9771780f48db7f382540b51a"
INPUT="c5a643a3f3b50290862290b88cbe0d290ce19ecc0c3877d720f1c77583a27647"
REPORT="f789cb59126ffd761e70b446bef9d235fefe775e25a6278ea2cd1149cf37d36e"
IR="5227eaa8958ef1f90521ecb17a5244b7b4dccca7aa272ff8609b251a18e6f138"
FILES={"r59-input.json":"3b3a6c63d392eeeb91e600bc6e8bf846f80f85e88b4a076a60f4563408daaf3b","r59-normal.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r59-optimized.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r58-normal.json":"9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700","r57-normal.json":"0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab","r56-normal.json":"1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37","r59-r1-replay-agreement.json":"9fd6d20fd8a5052621b59dcc5ef6ccc45a984a31605f3056ab89ee1b7867c707","r59-r1-git-obstruction.json":"cea88a19cc882687344317bd1da104c8c8401fa197a5aaa1a7e1690221522556","r58-independent-r1-failure.zip":"feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"}
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
SCOPE=dict(actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_review_ready=False,actual_dispatch_allowed=False,objective_weight_authorized=False,total_cpu_budget_authorized=False,dependence_identified=False,stochastic_independence_certified=False,unrestricted_dependence_bounds_retained=True,unique_runner_clusters=19,new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,global_action="NO_CHANGE",actual_future_review_executed=False)
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT","R59_POLICY","R59_RESTORE","R59_INDEPENDENT","R60_POLICY","R60_RESTORE","R60_INDEPENDENT")
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PRE=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2);EXT=(True,True,True,False,False,False,False,True,True)
MODES=("R58_BASELINE","COST_FIRST_INFORMATION","WEIGHTED_1","WEIGHTED_4","WEIGHTED_16","WEIGHTED_64","WEIGHTED_256","COST_FIRST_FUTURE_VALUE","FUTURE_VALUE_MINUS_COST")
ACTS=("ABSTAIN","FROZEN_BUDGET_14","FROZEN_BUDGET_16","FROZEN_BUDGET_18")
REWARDS=(32,128,512);BUDGETS=(13,14,16,18);PRIORS=(Q(1,4),Q(1,2),Q(3,4));ALL=511
ZERO=(Q(),)*4
def need(ok,label):
    if not ok:raise ValueError("R60-independent:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def dig(x):return sha((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode())
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def git(*args):return subprocess.check_output(["git","-C",str(REPO),*args],text=True).strip()
def context():
    need(git("rev-parse",OLD_MAIN+"^{tree}")=="0f5fb44102f6ed4df85e562731b8658907be680a" and git("rev-parse",MAIN+"^{tree}")=="fa7121b00e960cc65cb8240ebe30a23e985cde9b","main_trees")
    need(git("rev-parse",MAIN+"^1")==OLD_MAIN and git("rev-parse",MAIN+"^2")=="81b43a237ea90297579b0d63e8c05543c1ef1326","main_parents")
    need(git("diff","--no-renames","--name-status",OLD_MAIN,MAIN)=="A\t"+ADDED and git("diff","--numstat",OLD_MAIN,MAIN)=="491\t0\t"+ADDED and git("rev-parse",MAIN+":"+ADDED)=="a9dc969008027760b79c7bab875bbd0b72a047c8","main_delta")
    need(git("rev-parse","78697db8eae1471c7291e5d3c8d204175c529a73^{tree}")=="f2d111b66287503712e4722eb736583a3f1213d7","fixed_native")
    return dict(status="R60_EXACT_MAIN_CONTEXT_TRANSITION",historical_main=OLD_MAIN,observed_main=MAIN,old_main_tree="0f5fb44102f6ed4df85e562731b8658907be680a",new_main_tree="fa7121b00e960cc65cb8240ebe30a23e985cde9b",added_path=ADDED,added_blob="a9dc969008027760b79c7bab875bbd0b72a047c8",added_lines=491,existing_files_changed=0,existing_files_deleted=0,fixed_native_root="78697db8eae1471c7291e5d3c8d204175c529a73",fixed_native_root_tree="f2d111b66287503712e4722eb736583a3f1213d7",scope="EXACT_SOURCE_ONLY_ADDITION_FIXED_NATIVE_ROOT_UNCHANGED",historical_main_pins_retained=True,current_main_certified=False,**FLAGS)
def load(path,pin,name):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r59_success_preserving_information_cost_independent.py","fa66a08d9da2522e1bf87cca47990acb655c11a3","r60_a59")
def reference():return load("runtime/kuuos_native_active_self_organization_information_cost_v0_20.py","6f4d59eb4f16a2aa51a16d0d5c3435cfedc15b48","r60_reference59")
def check(a,b,label="report"):
    if isinstance(b,dict):
        need(isinstance(a,dict) and set(a)==set(b),label+":fields")
        for k,v in b.items():check(a[k],v,label+"."+k)
    elif isinstance(b,list):
        need(isinstance(a,list) and len(a)==len(b),label+":length")
        for x,y in zip(a,b,strict=True):check(x,y,label+"[]")
    else:need(type(a)==type(b) and a==b,label)
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),Q())
def ss(v):return list(map(str,v))
def primitive(w):
    d=math.gcd(*w);need(d>0 and min(w)>0,"positive_mass")
    return tuple(x//d for x in w),d
def mass(p):
    d=math.lcm(*(x.denominator for x in p));return primitive(tuple(int(x*d) for x in p))[0]
def graph(g):
    tasks=g["obligation_graph"]["tasks"]
    need(tuple(t["id"] for t in tasks)==NAMES and tuple(tuple(NAMES.index(a) for a in t["requires"]) for t in tasks)==PRE,"tasks")
    states={};todo=[0]
    while todo:
        m=todo.pop()
        if m in states:continue
        f=tuple(i for i,req in enumerate(PRE) if not m>>i&1 and all(m>>j&1 for j in req))
        states[m]=f;todo.extend(m|1<<i for i in f)
    recorded={sum(1<<NAMES.index(x) for x in t["synthetic_completed"]):tuple(NAMES.index(x) for x in t["next_evidence_obligations"]) for t in g["obligation_graph"]["closed_states"]}
    need(states==recorded and len(states)==47 and sum(map(len,states.values()))==104,"graph")
    need(g["obligation_graph"]["actual_completed"]==[] and g["obligation_graph"]["actual_request_ready"] is g["obligation_graph"]["actual_dispatch_allowed"] is False,"actual_graph")
    return states
def polynomial_oracle(K):
    # Coefficients of the truncated product of task retry-cost distributions.
    @lru_cache(None)
    def poly(rem,h):
        a=[Q(1)]+[Q()]*18
        for i in range(9):
            if not rem>>i&1:continue
            s,n,_=(Q(v,8) for v in K[i][h]);c=COST[i];z=[Q()]*19
            for t,x in enumerate(a):
                if not x:continue
                for k in range(1,(18-t)//c+1):z[t+k*c]+=x*s*n**(k-1)
            a=z
        return tuple(a)
    @lru_cache(None)
    def complete(rem,b,h):
        need(0<=b<=18,"budget")
        return sum(poly(rem,h)[:b+1],Q())
    return complete,poly
def solver(frontier,K,payoff,reference_solve,complete):
    floors={m:sum(COST[i] for i in range(9) if not m>>i&1) for m in frontier}
    perfect=tuple(max(v[h] for v in payoff) for h in range(4))
    def stop(m,b):return m==ALL or b<floors[m]
    @lru_cache(None)
    def decision(w):
        u=[dot(w,v) for v in payoff];v=max(u);return v,u.index(v),dot(w,perfect)-v
    def terminal_opt(w,done):return Q(sum(w)*int(done)),Q(),decision(w)[2],()
    def outcomes(i,w):
        for k in range(3):
            v=tuple(w[h]*K[i][h][k] for h in range(4))
            if any(v):yield k,v
    @lru_cache(None)
    def opt(m,b,w):
        need(m in frontier and b>=0 and primitive(w)[0]==w,"mass_state")
        if stop(m,b):
            t=terminal_opt(w,m==ALL);return t,t
        target=dot(w,tuple(complete(ALL^m,b,h) for h in range(4)))
        options=[]
        for i in frontier[m]:
            if COST[i]>b:continue
            totals=[[Q(),Q(sum(w)*COST[i]),Q()] for j in range(2)]
            for k,raw in outcomes(i,w):
                ww,d=primitive(raw)
                rows=(terminal_opt(ww,False),)*2 if k==2 else opt(m|1<<i if k==0 else m,b-COST[i],ww)
                for j,v in enumerate(rows):
                    for n in range(3):totals[j][n]+=Q(d,8)*v[n]
            need(all(x[0]==target and 0<x[0]<=sum(w) and 0<=x[1]<=b*sum(w) and x[2]>=0 for x in totals),"every_action_mass")
            options.append(tuple(tuple(x)+(i,) for x in totals))
        need(bool(options),"enabled")
        result=[]
        for j in range(2):
            def key(x):return (-x[0],x[1],x[2]) if j==0 else (-x[0],x[1]+x[2],x[1])
            a=[x[j] for x in options];val=min(map(key,a));ties=tuple(sorted(x[3] for x in a if key(x)==val));best=min((x for x in a if key(x)==val),key=lambda x:x[3])
            result.append(best[:3]+(ties,))
        return tuple(result)
    def selected(m,b,w,k):
        return reference_solve(m,b,w)[k].ties if k<7 else opt(m,b,w)[k-7][3]
    def terminal(w,done):
        total=sum(w);_,i,reg=decision(w)
        return Q(total*int(done)),Q(),reg,Q(sum(x*x for x in w),total),tuple(Q(total*int(i==j)) for j in range(4)),tuple(map(Q,w))
    @lru_cache(None)
    def measure(m,b,w,k):
        if stop(m,b):return terminal(w,m==ALL)
        ties=selected(m,b,w,k);need(bool(ties),"selected")
        i=ties[0];a=[Q(),Q(sum(w)*COST[i]),Q(),Q()];dist=[Q()]*4;mean=[Q()]*4
        for y,raw in outcomes(i,w):
            ww,d=primitive(raw);v=terminal(ww,False) if y==2 else measure(m|1<<i if y==0 else m,b-COST[i],ww,k)
            q=Q(d,8)
            for n in range(4):a[n]+=q*v[n]
            for h in range(4):dist[h]+=q*v[4][h];mean[h]+=q*v[5][h]
        need(tuple(mean)==w and sum(dist)==sum(w) and a[0]==dot(w,tuple(complete(ALL^m,b,h) for h in range(4))) and 0<=a[1]<=b*sum(w) and a[2]>=0,"terminal_mass")
        return tuple(a)+(tuple(dist),tuple(mean))
    return opt,measure,decision,selected,perfect
def derive(inp,r59,r58,p57,g,ir,report):
    need(inp==dict(schema="r60-prospective-decision-value-input-v1",memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r59),parent_summary_digest=dig(ir["fresh"]),parent_file_sha256=FILES,parent_independent_result_sha256=IR,parent_final_receipt_blob="b937ce0f184bdb17265f968f832f9f7e1d6a7c7b",prior_git_archives=48,raw_failure_artifacts=1),"input")
    need(r59["status"]=="R59_CONDITIONAL_SUCCESS_PRESERVING_INFORMATION_COST" and r58["status"]=="R58_CONDITIONAL_ROBUST_ACQUISITION" and p57["status"]=="R57_CONDITIONAL_EVIDENCE_ACQUISITION" and g["status"]=="R56_CONDITIONAL_OBSTRUCTION_PLANNING" and ir["status"]=="R59_INDEPENDENT_INFORMATION_COST_PASS" and ir["sandbox"]==ir["fresh"] and ir["policy_cases_checked"]==504 and ir["cross_prior_cost_cases_checked"]==4536,"parent")
    for t in (r59,r58,ir,ir["fresh"]):
        need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items() if k!="actual_future_review_executed"),"scope")
    need(r59["memory_head"]==r58["memory_head"]==g["memory_head"]==ir["fresh"]["memory_head"]==JOIN and r59["checkpoint_digest"]==r58["checkpoint_digest"]==g["checkpoint_digest"]==ir["fresh"]["checkpoint_digest"]==CHECKPOINT,"memory")
    need(p57["task_costs"]==dict(zip(NAMES,COST)) and p57["task_external"]==dict(zip(NAMES,EXT)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"] and [m["id"] for m in p57["models"]]==["BASE_SYNTHETIC","CONSERVATIVE_SYNTHETIC"],"parent_kernel")
    K=tuple(tuple(tuple(int(Q(x)*8) for x in m[("external" if EXT[i] else "evidence")+"_"+z]) for m in p57["models"] for z in ("low","high")) for i in range(9))
    need(all(sum(row)==8 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    f=graph(g);ref=reference()
    need(ref.NAMES==NAMES and ref.COST==COST and ref.EXT==EXT and tuple(n for n,w in ref.MODES)==MODES[:7] and all(K[i]==(ref.EXTERNAL if EXT[i] else ref.INTERNAL) for i in range(9)),"reference")
    rv,rt=ref.make_solver(f);complete,poly=polynomial_oracle(K)
    roots={(t["budget"],t["policy_id"]):t for t in r58["policy_results"]}
    old={(t["budget"],t["prior_id"],t["mode"]):t for t in r59["policy_results"]}
    need(len(roots)==36 and len(old)==252,"parent_tables")
    downstream=[(ZERO,ZERO)]
    for b in (14,16,18):
        row=roots[b,4];sv=tuple(map(Q,row["conditional_review_probability"]));cc=tuple(map(Q,row["conditional_expected_spend"]))
        v=rv(0,b,(1,1,1,1))[0]
        need(sv==v.conditional_success==tuple(complete(ALL,b,h) for h in range(4)) and cc==v.conditional_cost,"frozen_action")
        downstream.append((sv,cc))
    drows=[dict(action=a,conditional_completion=ss(s),conditional_cost=ss(c),design_prior_id=None if i==0 else 4) for i,(a,(s,c)) in enumerate(zip(ACTS,downstream,strict=True))]
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(PRIORS,PRIORS)]
    plans=[];groups=[];utilities=[];caches=[];ref_checks=new_checks=zero=positive=free=netgain=weakcount=reversecount=0
    for R in REWARDS:
        payoff=tuple(tuple(R*s[h]-c[h] for h in range(4)) for s,c in downstream)
        utilities.append(dict(reward=R,actions=[dict(action=a,conditional_utility=ss(v)) for a,v in zip(ACTS,payoff,strict=True)]))
        opt,measure,decision,selected,perfect=solver(f,K,payoff,rv,complete)
        for b in BUDGETS:
            for j,p in enumerate(grid):
                w=mass(p);W=sum(w);best,idx,prior_reg=decision(w);u0=best/W;upper=dot(p,perfect)
                need(upper-u0==prior_reg/W,"prior_regret")
                rows=[];baseline=None
                for k,name in enumerate(MODES):
                    sm,cm,rm,m2,dist,mean=measure(0,b,w,k);s=sm/W;c=cm/W;v=upper-rm/W;G=m2/W-dot(p,p);ds=tuple(x/W for x in dist)
                    ties=selected(0,b,w,k)
                    need(tuple(x/W for x in mean)==p and sum(ds)==1 and s==Q(roots[b,j]["review_probability"]) and u0<=v<=upper and 0<=G<=1-dot(p,p),"root_bounds")
                    evsi=prior_reg/W-rm/W;need(evsi==v-u0 and evsi>=0,"regret_identity")
                    net=evsi-c
                    if k<7:
                        t=old[b,j,name]
                        need(s==Q(t["review_probability"]) and c==Q(t["expected_spend"]) and G==Q(t["joint_brier_reduction"]) and [NAMES[i] for i in ties]==t["optimal_first_tasks"],"reference_replay");ref_checks+=1
                    else:
                        need(opt(0,b,w)[k-7][:3]==(sm,cm,rm),"new_policy_replay");new_checks+=1
                    if k==0:baseline=(c,v,G,net)
                    if k==7:
                        need(c==baseline[0] and v>=baseline[1],"cost_first");free+=int(v>baseline[1])
                    if k==8:
                        need(net>=max(Q(t["net_decision_value_minus_current_cost"]) for t in rows),"net_optimum");netgain+=int(net>baseline[3])
                    zero+=int(evsi==0);positive+=int(evsi>0)
                    row=dict(reward=R,budget=b,prior_id=j,joint_prior=ss(p),mode=name,review_probability=str(s),expected_current_cost=str(c),joint_brier_reduction=str(G),future_prior_optimum=str(u0),future_prior_action=ACTS[idx],future_posterior_optimum_expectation=str(v),future_perfect_information_upper=str(upper),future_decision_value=str(evsi),net_decision_value_minus_current_cost=str(net),future_action_distribution=dict(zip(ACTS,ss(ds),strict=True)),future_action_switch_probability=str(1-ds[idx]),extra_cost_vs_r58=str(c-baseline[0]),extra_future_value_vs_r58=str(v-baseline[1]),extra_net_value_vs_r58=str(net-baseline[3]),optimal_first_tasks=[NAMES[i] for i in ties],synthetic_only=True,execution_permission=False)
                    rows.append(row);plans.append(row)
                weak=[];strict=[]
                for a,z in itertools.permutations(rows[:7],2):
                    if Q(a["joint_brier_reduction"])>Q(z["joint_brier_reduction"]) and Q(a["future_decision_value"])<=Q(z["future_decision_value"]):
                        weak.append([a["mode"],z["mode"]])
                        if Q(a["future_decision_value"])<Q(z["future_decision_value"]):strict.append([a["mode"],z["mode"]])
                weakcount+=len(weak);reversecount+=len(strict)
                groups.append(dict(reward=R,budget=b,prior_id=j,strict_brier_nonimproving_decision_pairs=weak,strict_reversal_pairs=strict,distinct_future_values=len({x["future_decision_value"] for x in rows}),cost_first_improves_future_value=Q(rows[7]["extra_future_value_vs_r58"])>0,net_optimal_improves_net_value=Q(rows[8]["extra_net_value_vs_r58"])>0,execution_permission=False))
        caches.append(dict(reward=R,regret_states=opt.cache_info().currsize,terminal_moment_states=measure.cache_info().currsize,decision_states=decision.cache_info().currsize))
        opt.cache_clear();measure.cache_clear();decision.cache_clear()
    need((len(plans),len(groups),ref_checks,new_checks,zero,positive,free,netgain,weakcount,reversecount)==(972,108,756,216,446,526,0,8,583,10),"coverage")
    # Original cache counters are source-specific diagnostics, not mathematical
    # invariants. Compare all other report fields exactly.
    origcache=report["cache_states"];origref=report["reference_cache_states"]
    need(origref==10062 and len(origcache)==3 and [x["reward"] for x in origcache]==list(REWARDS) and all(set(x)=={"reward","optimization_states","replay_states","downstream_beliefs"} and all(type(v) is int and v>0 for v in x.values()) for x in origcache),"source_cache_metadata")
    expected=dict(schema="r60-prospective-decision-value-v1",status="R60_CONDITIONAL_PROSPECTIVE_DECISION_VALUE",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r59),parent_summary_digest=dig(ir["fresh"]),prior_git_archives=48,raw_failure_artifacts=1,model_scope=r59["model_scope"],cost_scope=r59["cost_scope"],prior_scope=r59["prior_scope"],retry_scope=r59["retry_scope"],current_stopping_scope=r59["stopping_scope"],future_scope="SEPARATE_HYPOTHETICAL_FUTURE_REVIEW_SHARED_FIXED_LATENT_STATE_CONDITIONAL_INDEPENDENCE_ASSUMED_NOT_ACTUAL_RETRY",future_catalogue_scope="FOUR_FROZEN_COMMON_ACTIONS_NOT_UNRESTRICTED_FUTURE_POLICY_OPTIMUM",utility_scope="SYNTHETIC_COMPLETION_REWARD_MINUS_ABSTRACT_COST_NOT_AUTHORIZED",objective_scope="CURRENT_SUCCESS_FIRST_THEN_COST_FIRST_FUTURE_VALUE_OR_FUTURE_VALUE_MINUS_CURRENT_COST",rewards=list(REWARDS),modes=list(MODES),downstream_actions=drows,downstream_utilities=utilities,policy_cases=972,group_cases=108,reference_policy_checks=756,new_policy_checks=216,zero_decision_value_cases=zero,positive_decision_value_cases=positive,free_future_value_improvements=free,net_value_improvements=netgain,strict_brier_nonimproving_decision_pairs=weakcount,strict_brier_decision_reversal_pairs=reversecount,policy_results=plans,group_results=groups,actual_frontier=r59["actual_frontier"],dispatch_decision="HOLD_NO_CALIBRATED_ACQUISITION_MODEL_OR_AUTHORITY",**SCOPE,**FLAGS)
    check({k:v for k,v in report.items() if k not in ("cache_states","reference_cache_states")},expected)
    summary=dict(memory_head=JOIN,checkpoint_digest=CHECKPOINT,policy_cases_checked=972,group_cases_checked=108,reference_policy_checks=756,new_policy_checks=216,posterior_mass_and_evsi_checks=972,zero_decision_value_cases=zero,positive_decision_value_cases=positive,free_future_value_improvements=free,net_value_improvements=netgain,strict_brier_nonimproving_decision_pairs=weakcount,strict_brier_decision_reversal_pairs=reversecount,reference_cache_states=rv.cache_info().currsize,polynomial_states=poly.cache_info().currsize,completion_states=complete.cache_info().currsize,independent_cache_states=caches,source_cache_metadata_exactly_replayed_separately=True,independent_method="UNNORMALIZED_LIKELIHOOD_MASS_REGRET_AND_TERMINAL_MOMENTS_TRUNCATED_RETRY_POLYNOMIALS",**SCOPE,**FLAGS)
    rv.cache_clear();rt.cache_clear();ref.distribution.cache_clear();complete.cache_clear();poly.cache_clear()
    return summary,expected
def compare(z,out):
    a=oracle();pre=a.oracle().parent_oracle().archive_oracle().archive(z,2548133,274,ZIP,"679018781121f7e0933bcdd270194c9cc2b06215")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="d8cc7ffe4d4a19f06fc7c6d36a15a36be357c373" and blob(ap.read_bytes())=="18cb1eee94211aab8bb4b04543e40aef2e6339b6" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49281908144-zip-audit.json"),"receipts")
    need(pre["status"]=="R60_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS[:-1],"success") and fr["status"]=="R60_PROSPECTIVE_VALUE_SANDBOX_PASS" and fr["steps"]==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and fr["run_id"]==pre["run_id"]==str(OLD_RUN) and fr["tested_head"]==pre["tested_head"]==OLD_HEAD and fr["runner"]==pre["runner"]==OLD_RUNNER and fr["observed_main"]==pre["observed_main"]==OLD_MAIN and fr["artifact_id"]=="16747589785" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="ec5aea8db5e1b304b7b27ebccf05dc769589a596" and fr["evidence_tree"]=="89ef0b4ae07e36653cf6272fcfe3c226da01b756" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"sandbox_gate")
    api=read(out/"49281908144-run.json");need(api["id"]==OLD_RUN and api["head_sha"]==OLD_HEAD and api["status"]=="completed" and api["conclusion"]=="success","sandbox_run")
    files=dict(FILES,**{"r60-input.json":INPUT,"r60-normal.json":REPORT,"r60-optimized.json":REPORT})
    with zipfile.ZipFile(z) as f:
        data={n:f.read(n) for n in files}
        for n,h in files.items():need(sha(data[n])==h and pre["files"][n]==h and data[n]==(out/n).read_bytes(),"exact:"+n)
        oldir=json.loads(f.read("r59-independent-result.json"));newir=read(out/"r59-independent-result.json");omit=("run_id","runner","boot")
        need({k:v for k,v in oldir.items() if k not in omit}=={k:v for k,v in newir.items() if k not in omit},"parent_replay")
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=OLD_BOOT,runner=OLD_RUNNER) and plan["run_id"]==OLD_RUN and f.testzip() is None,"sandbox_identity")
    order=("r60-input.json","r59-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
    old,expected=derive(*(json.loads(data[n]) for n in order),oldir,json.loads(data["r60-normal.json"]))
    fresh,expected2=derive(*(read(out/n) for n in order),newir,read(out/"r60-normal.json"))
    need(old==fresh,"independent_summary");check(expected,expected2,"independent_replay")
    for section,key,value in (("policy_results","future_decision_value","1"),("policy_results","future_action_switch_probability","1"),("policy_results","joint_brier_reduction","1"),("policy_results","expected_current_cost","1"),("group_results","strict_reversal_pairs",[["x","y"]])):
        bad=copy.deepcopy(expected[section]);bad[0][key]=value
        try:check(bad,expected[section],key)
        except ValueError:pass
        else:need(False,"tamper:"+key)
    for key,value in (("authority",True),("actual_future_review_executed",True),("objective_weight_authorized",True)):
        try:check(value,expected[key],key)
        except ValueError:pass
        else:need(False,"tamper:"+key)
    ctx=context();need(read(out/"r60-main-context.json")==ctx,"main_context")
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();ip=read(out/"r51-frozen-plan.json")
    need(ip["identity"]==dict(boot=boot,runner=runner) and ip["run_id"]==run and run!=OLD_RUN and runner!=OLD_RUNNER and boot!=OLD_BOOT,"separate_runner")
    put(out/"r60-independent-result.json",dict(status="R60_INDEPENDENT_PROSPECTIVE_VALUE_PASS",sandbox=old,fresh=fresh,sandbox_run=OLD_RUN,sandbox_runner=OLD_RUNNER,sandbox_boot=OLD_BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_git_archives_reaudited=49,raw_failure_artifacts=1,r1_git_manifest_hashes_verified=251,policy_cases_checked=1944,group_cases_checked=216,reference_policy_checks=1512,new_policy_checks=432,posterior_mass_and_evsi_checks=1944,strict_reversal_pairs_checked=20,independent_tamper_refusals=True,main_context=ctx,current_main_certified=False,**SCOPE,**FLAGS))
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r60-independent-result.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R60_INDEPENDENT_PROSPECTIVE_VALUE_PASS" and r.get("policy_cases_checked")==1944 and r.get("posterior_mass_and_evsi_checks")==1944 and r.get("main_context")==context() and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R60_INDEPENDENT_PREUPLOAD_PASS" if ok else "R60_INDEPENDENT_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=OLD_MAIN,independent_runner_certified=False,current_main_certified=False,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R60_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False and pre["current_main_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["historical_main"]==OLD_MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r60-independent-result.json"]==sha(rb) and pre["files"]["r60-input.json"]==INPUT and pre["files"]["r60-normal.json"]==pre["files"]["r60-optimized.json"]==REPORT and all(pre["files"][n]==h for n,h in FILES.items()),"binding")
    r=json.loads(rb);need(r["status"]=="R60_INDEPENDENT_PROSPECTIVE_VALUE_PASS" and r["run_id"]==int(scope["run_id"])!=OLD_RUN and r["runner"]==scope["runner"]!=OLD_RUNNER and r["boot"]!=OLD_BOOT and r["sandbox_run"]==OLD_RUN and r["sandbox_runner"]==OLD_RUNNER and r["sandbox_boot"]==OLD_BOOT and r["sandbox"]==r["fresh"] and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    required=dict(prior_git_archives_reaudited=49,raw_failure_artifacts=1,r1_git_manifest_hashes_verified=251,policy_cases_checked=1944,group_cases_checked=216,reference_policy_checks=1512,new_policy_checks=432,posterior_mass_and_evsi_checks=1944,strict_reversal_pairs_checked=20,independent_tamper_refusals=True)
    need(all(r[k]==v for k,v in required.items()) and r["main_context"]==context() and r["current_main_certified"] is False,"coverage")
    for t in (r,r["fresh"],r["sandbox"]):need(all(t[k]==v for k,v in FLAGS.items()) and all(t[k]==v for k,v in SCOPE.items()),"no_authority")
    f=r["fresh"];need(f["policy_cases_checked"]==972 and f["zero_decision_value_cases"]==446 and f["positive_decision_value_cases"]==526 and f["free_future_value_improvements"]==0 and f["net_value_improvements"]==8 and f["strict_brier_nonimproving_decision_pairs"]==583 and f["strict_brier_decision_reversal_pairs"]==10,"numeric")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r60-independent-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        need(read(d/"r60-main-context.json")==context(),"persisted_main_context")
        for bs,aa,ss0 in ((rb+b" ",a,scope),(rb,dict(a,git_subtree="0"*40),scope),(rb,dict(a,zip_sha256="0"*64),scope),(rb,a,dict(scope,observed_main=OLD_MAIN))):
            try:final_gate(pre,bs,aa,steps,ss0)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError,subprocess.CalledProcessError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R60_PROSPECTIVE_VALUE_INDEPENDENT_PASS" if ok else "R60_PROSPECTIVE_VALUE_INDEPENDENT_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=OLD_MAIN,current_main_certified=False,independent_result_sha256=h,independent_runner_certified=ok,main_context_transition_verified=ok,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op=="context":put(Path(args[0]).resolve(),context())
    elif op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
