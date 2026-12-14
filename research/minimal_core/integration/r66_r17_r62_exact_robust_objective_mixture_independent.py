"""R62 distinct-runner certification using normalized posterior loss recursion.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The finite LP witnesses are verified by weak duality, not by the source
vertex enumerator. Pricing is independently recomputed over every action
using normalized Bayes posteriors and perfect-information opportunity loss.
"""
import copy,hashlib,importlib.util,itertools,json,math,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache

HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r62-exact-robust-objective-mixture-49292565478-1"
RUN=49292565478;HEAD="ed5eeb300e7cc232d99d3fae129e278904dd6221"
RUNNER="GitHub Actions 1000449747";BOOT="8158236b-7875-4b12-ba85-3bb340fbf172"
ZIP="012b7604cd359487296b469d456357428706813ba2427ba360ce02691c327ce6"
PRE="ac357fe98d1acba58ae1158db4970f59e7fd6671";FINAL="f432454c70c8d360a62203b1dc174809151a8af6";AUDIT="3c3d8b9f449655c41d3a242e8c5e1b9a18a44d81"
REPORT="9905edea7bd5ca29cbb801869258a62189a82f996f22239d6f91cd40e7a8eb1d"
INPUT="45a760d82ebecd74d5c402ccdbf20c6f120d6f1a99364883aaedaebd9ca839e5"
CERT="d50bcc1487964a68f30d6b76d31e20cb66e86b7ffb007182ba1e20c6474129e9"
NAMES=("objective_spec","criterion_spec","conditional_model_scope","executor_binding","current_evidence_binding","total_resource_bound","objective_recheck","resource_grant","request_review")
PREDEPS=((),(0,),(0,),(),(),(3,),(0,1,2),(0,5),(6,7,3,4))
COST=(2,2,2,1,1,1,1,2,2)
EXT=(True,True,True,False,False,False,False,True,True)
REWARDS=(32,128,512)
MODES=("R58_BASELINE","FIXED_REWARD_32","FIXED_REWARD_128","FIXED_REWARD_512","REVEALED_UNIFORM","REVEALED_LOW_HEAVY","REVEALED_MID_HEAVY","REVEALED_HIGH_HEAVY","HIDDEN_UNIFORM","HIDDEN_LOW_HEAVY","HIDDEN_MID_HEAVY","HIDDEN_HIGH_HEAVY")
BUDGETS=(13,14,16,18);PRIORS=(F(1,4),F(1,2),F(3,4))
ZERO=(F(0),)*4;ALL=frozenset(range(9))

def need(ok,msg):
    if not ok:raise ValueError("R62-independent:"+msg)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def vec(x):return tuple(map(F,x))
def dot(a,b):return sum((x*y for x,y in zip(a,b,strict=True)),F())
def strings(x):return list(map(str,x))
def driver():
    p=REPO/"research/minimal_core/integration/r66_r17_r62_exact_robust_objective_mixture.py"
    need(blob(p.read_bytes())=="d0d636836d3fbe17aec2f83ed5682b037c73c00a","driver_pin")
    s=importlib.util.spec_from_file_location("r62_fixed_driver",p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def all_steps(d,a):return d.steps(a)+("R62_INDEPENDENT",)

def model(r60,r58,p57,g):
    tasks=g["obligation_graph"]["tasks"]
    need(tuple(t["id"] for t in tasks)==NAMES and tuple(tuple(NAMES.index(v) for v in t["requires"]) for t in tasks)==PREDEPS,"task_graph")
    need(p57["task_costs"]==dict(zip(NAMES,COST)) and p57["task_external"]==dict(zip(NAMES,EXT)) and p57["outcome_order"]==["SYNTHETIC_COMPLETED","NO_DATA","DECLINED"],"model")
    need([m["id"] for m in p57["models"]]==["BASE_SYNTHETIC","CONSERVATIVE_SYNTHETIC"],"model_ids")
    K=tuple(tuple(vec(m[("external" if ext else "evidence")+"_"+z]) for m in p57["models"] for z in ("low","high")) for ext in EXT)
    need(all(len(row)==3 and sum(row)==1 and min(row)>=0 and min(row[:2])>0 for L in K for row in L),"kernel")
    @lru_cache(None)
    def enabled(M):
        return tuple(i for i in range(9) if i not in M and set(PREDEPS[i])<=M)
    frontier={};todo=[frozenset()]
    while todo:
        M=todo.pop()
        if M in frontier:continue
        frontier[M]=enabled(M);todo.extend(M|{i} for i in enabled(M))
    recorded={frozenset(NAMES.index(n) for n in t["synthetic_completed"]):tuple(NAMES.index(n) for n in t["next_evidence_obligations"]) for t in g["obligation_graph"]["closed_states"]}
    need(recorded==frontier and len(frontier)==47 and sum(map(len,frontier.values()))==104 and g["obligation_graph"]["actual_completed"]==[] and g["obligation_graph"]["actual_request_ready"] is g["obligation_graph"]["actual_dispatch_allowed"] is False,"reachable_graph")
    def stop(M,b):return M==ALL or b<sum(COST[i] for i in ALL-M)
    @lru_cache(None)
    def success(M,b):
        if stop(M,b):return (F(int(M==ALL)),)*4
        options=[]
        for i in enabled(M):
            need(COST[i]<=b,"feasible")
            Y=success(M|{i},b-COST[i]);N=success(M,b-COST[i])
            options.append(tuple(K[i][h][0]*Y[h]+K[i][h][1]*N[h] for h in range(4)))
        need(bool(options) and all(s==options[0] for s in options),"all_action_success_invariance")
        return options[0]
    roots={(r["budget"],r["policy_id"]):r for r in r58["policy_results"]}
    need(len(roots)==36 and r60["rewards"]==list(REWARDS),"root_table")
    downstream=[(ZERO,ZERO)]
    for b in (14,16,18):
        s=vec(roots[b,4]["conditional_review_probability"]);c=vec(roots[b,4]["conditional_expected_spend"])
        need(s==success(frozenset(),b) and all(0<=v<=b for v in c),"downstream_frozen")
        downstream.append((s,c))
    acts=("ABSTAIN","FROZEN_BUDGET_14","FROZEN_BUDGET_16","FROZEN_BUDGET_18")
    need(r60["downstream_actions"]==[dict(action=a,conditional_completion=strings(s),conditional_cost=strings(c),design_prior_id=None if i==0 else 4) for i,(a,(s,c)) in enumerate(zip(acts,downstream,strict=True))],"downstream_table")
    U=tuple(tuple(tuple(R*s[h]-c[h] for h in range(4)) for s,c in downstream) for R in REWARDS)
    need(r60["downstream_utilities"]==[dict(reward=R,actions=[dict(action=a,conditional_utility=strings(v)) for a,v in zip(acts,u,strict=True)]) for R,u in zip(REWARDS,U,strict=True)],"payoff_table")
    P=tuple(tuple(max(a[h] for a in u) for h in range(4)) for u in U)
    @lru_cache(None)
    def terminal(p):
        r=tuple(dot(p,v)-max(dot(p,a) for a in u) for v,u in zip(P,U,strict=True))
        need(min(r)>=0,"terminal_loss");return r
    @lru_cache(None)
    def branches(i,p):
        out=[]
        for k in range(3):
            raw=tuple(p[h]*K[i][h][k] for h in range(4));q=sum(raw)
            if q:out.append((k,q,tuple(x/q for x in raw)))
        need(sum(q for k,q,x in out)==1 and tuple(sum(q*x[h] for k,q,x in out) for h in range(4))==p,"posterior_martingale")
        return tuple(out)
    def price(b,j,p,w,known):
        need(min(w)>=0 and sum(w)==1 and sum(p)==1,"weights")
        root=frozenset()
        # Expected opportunity loss plus cost is minimized, not net reward
        # maximized. The perfect-information linear term is a martingale.
        @lru_cache(None)
        def opt(M,left,belief):
            if stop(M,left):return terminal(belief),F(0),None
            candidates=[]
            for i in enabled(M):
                z=[F(0)]*3;c=F(COST[i])
                for k,q,p1 in branches(i,belief):
                    rr,cc,_=(terminal(p1),F(0),None) if k==2 else opt(M|{i} if k==0 else M,left-COST[i],p1)
                    for r in range(3):z[r]+=q*rr[r]
                    c+=q*cc
                candidates.append((tuple(z),c,i))
            need(bool(candidates),"actions")
            return min(candidates,key=lambda v:(dot(w,v[0])+v[1],v[1],v[2]))
        r,c,first=opt(root,b,p)
        trace={}
        @lru_cache(None)
        def replay(M,left,belief):
            if stop(M,left):return (F(int(M==ALL)),)*4,ZERO
            i=opt(M,left,belief)[2];need(i in enabled(M),"choice")
            L=math.lcm(*(v.denominator for v in belief));a=tuple(int(v*L) for v in belief);d=math.gcd(*a);mass=tuple(v//d for v in a)
            trace[(sum(1<<x for x in M),left,mass)]=i
            s=[F(0)]*4;z=[F(COST[i])]*4
            for k,q,p1 in branches(i,belief):
                y,t=(ZERO,ZERO) if k==2 else replay(M|{i} if k==0 else M,left-COST[i],p1)
                for h in range(4):s[h]+=K[i][h][k]*y[h];z[h]+=K[i][h][k]*t[h]
            need(tuple(s)==success(M,left) and all(0<=x<=left for x in z),"replay_success")
            return tuple(s),tuple(z)
        s,z=replay(root,b,p)
        d=tuple(k-u+v+c for k,u,v in zip(known,terminal(p),r,strict=True))
        need(s==vec(roots[b,j]["conditional_review_probability"]) and dot(p,s)==F(roots[b,j]["review_probability"]) and dot(p,z)==c and min(d)>=0,"root")
        trace_bytes=(json.dumps([[m,l,list(v),i] for (m,l,v),i in sorted(trace.items())],sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
        result=dict(weights=strings(w),regrets=strings(d),weighted_regret=str(dot(w,d)),conditional_success=strings(s),conditional_cost=strings(z),expected_cost=str(c),first_task=None if first is None else NAMES[first],policy_digest=sha(trace_bytes),policy_states=len(trace),bellman_states=opt.cache_info().currsize,execution_permission=False)
        opt.cache_clear();replay.cache_clear();return result
    def clear():
        for f in (enabled,success,terminal,branches):f.cache_clear()
    return price,clear

def derive(report,r61,r60,r58,p57,g,a):
    need(report["status"]=="R62_CONDITIONAL_EXACT_ROBUST_OBJECTIVE_MIXTURE" and report["schema"]=="r62-exact-robust-objective-mixture-v1" and report["memory_head"]==a.JOIN and report["checkpoint_digest"]==a.CHECKPOINT,"report")
    need(report["objective_scope"]=="R61_REVEALED_FUTURE_FIXED_SYNTHETIC_REWARDS_ONLY" and report["mixture_scope"]=="ROOT_RANDOMIZATION_INDEPENDENT_OF_LATENT_STATE_AND_UNOBSERVED_OBJECTIVE" and report["policy_scope"]=="R61_FIXED_HORIZON_SUCCESS_PRESERVING_FORCED_CONTINUATION_CLASS","scope")
    for t in (report,r61,r60):need(all(t[k]==v for k,v in a.FLAGS.items()) and all(t[k]==v for k,v in a.SCOPE.items()),"no_authority")
    need(report["prior_git_archives"]==52 and report["raw_failure_artifacts"]==1 and report["pricing_limit"]==64,"history")
    price,clear=model(r60,r58,p57,g)
    pr={(x["budget"],x["prior_id"],x["mode"]):x for x in r61["policy_results"]}
    pg={(x["budget"],x["prior_id"]):x for x in r61["group_results"]}
    known={(x["reward"],x["budget"],x["prior_id"],x["mode"]):x for x in r60["policy_results"]}
    grid=[((1-l)*(1-q),(1-l)*q,l*(1-q),l*q) for l,q in itertools.product(PRIORS,PRIORS)]
    need(len(pr)==432 and len(pg)==36 and len(known)==972,"parent_coverage")
    seen=set();hist=[];add=0;prices=0;pure=0;mix=0;support_counts={};new=[]
    for group in report["groups"]:
        b,j=group["budget"],group["prior_id"];key=b,j
        need(key in pg and key not in seen and group["execution_permission"] is False,"group");seen.add(key)
        p=grid[j];need(vec(group["joint_prior"])==p,"prior")
        vstar=tuple(F(known[R,b,j,"FUTURE_VALUE_MINUS_COST"]["net_decision_value_minus_current_cost"]) for R in REWARDS)
        cols={}
        need([m["id"] for m in group["initial_columns"]]==list(MODES),"catalogue_ids")
        for m in group["initial_columns"]:
            rr=pr[b,j,m["id"]]["reward_evaluations"]
            d=tuple(v-F(x["net_decision_value"]) for v,x in zip(vstar,rr,strict=True))
            need(min(d)>=0 and d==vec(m["regrets"])==tuple(F(x["regret_vs_known_objective"]) for x in rr),"catalogue")
            cols[m["id"]]=d
        old=pg[key];ol=F(old["unrestricted_common_policy_minimax_regret_lower"]);ou=F(old["catalogue_minimax_regret_upper"])
        need(0<=ol<=ou==min(max(d) for d in cols.values()) and (F(group["old_lower"]),F(group["old_upper"]),F(group["old_gap"]))==(ol,ou,ou-ol) and group["historical_obstruction_preserved"]==(ol<ou),"old_bounds")
        rounds=group["rounds"];added=group["added_columns"];cursor=0
        need(1<=len(rounds)<=64,"round_count")
        for n,rr in enumerate(rounds):
            need(rr["round"]==n,"round_index")
            w=vec(rr["dual_weights"]);t=F(rr["restricted_value"])
            need(len(w)==3 and min(w)>=0 and sum(w)==1 and min(dot(w,d) for d in cols.values())==t,"dual_feasibility")
            mu=rr["restricted_mixture"];ids=[x["id"] for x in mu];probs=[F(x["probability"]) for x in mu]
            need(1<=len(mu)<=3 and len(ids)==len(set(ids)) and min(probs)>0 and sum(probs)==1 and all(i in cols for i in ids),"primal_feasibility")
            need(all(vec(x["regrets"])==cols[x["id"]] and dot(w,cols[x["id"]])==t for x in mu),"support")
            expected=tuple(sum(z*cols[i][r] for z,i in zip(probs,ids,strict=True)) for r in range(3))
            need(expected==vec(rr["restricted_expected_regret"]) and max(expected)==dot(w,expected)==t and all(w[r]==0 or expected[r]==t for r in range(3)),"weak_duality_equality")
            actual=price(b,j,p,w,vstar);need(actual==rr["pricing"],"normalized_pricing:"+str(key)+":"+str(n));prices+=1
            d=vec(actual["regrets"]);lo=dot(w,d)
            need(lo<=t and rr["strict_violation"]==(lo<t),"separation")
            if n+1<len(rounds):
                need(lo<t and d not in cols.values() and cursor<len(added) and added[cursor]==dict(id="PRICE_"+str(n),**actual),"new_policy")
                cols[added[cursor]["id"]]=d;cursor+=1;new.append(dict(budget=b,prior_id=j,policy_digest=actual["policy_digest"],regrets=strings(d)))
            else:need(lo==t,"full_class_global_certificate")
        need(cursor==len(added),"added_coverage")
        L=max(ol,lo);U=t;pu=min(max(d) for d in cols.values())
        need(ol<=L==U<=pu<=ou and F(group["lower"])==F(group["upper"])==L and F(group["gap"])==0 and F(group["pricing_lower"])==lo and group["dual_weights"]==rr["dual_weights"] and group["mixture"]==mu and vec(group["expected_regret"])==expected,"global_minimax")
        need(F(group["deterministic_lower"])==L and F(group["deterministic_upper"])==pu and group["mixed_status"]=="EXACT_FULL_STATED_FINITE_CLASS" and group["deterministic_status"]==("EXACT_BOUNDS_MEET" if L==pu else "BOUNDED_NOT_CERTIFIED_OPTIMAL"),"separate_deterministic")
        mix+=1;pure+=int(L==pu);add+=cursor
        support_counts[str(len(mu))]=support_counts.get(str(len(mu)),0)+1
        if ol<ou:hist.append(dict(budget=b,prior_id=j,old_gap=str(ou-ol),mixed_value=str(L),deterministic_gap=str(pu-L),new_columns=cursor))
    clear()
    need(seen==set(pg) and (mix,pure,add,prices,len(hist))==(36,30,1,37,6) and {(h["budget"],h["prior_id"]) for h in hist}=={(16,0),(16,2),(18,0),(18,2),(18,3),(18,6)} and all(F(h["deterministic_gap"])>0 for h in hist) and len(new)==1 and (new[0]["budget"],new[0]["prior_id"])==(18,3),"observed_counts")
    need(tuple(report[k] for k in ("group_cases","catalogue_rows","mixed_exact_cases","deterministic_exact_cases","historical_mixed_closed","historical_obstructions","pricing_rounds","new_columns"))==(36,432,36,30,6,6,37,1),"report_counts")
    return dict(group_cases=36,catalogue_rows=432,mixed_exact_cases=mix,deterministic_exact_cases=pure,historical_mixed_closed=len(hist),pricing_rounds=prices,new_columns=add,mixture_support_counts=support_counts,remaining_deterministic_obstructions=hist,new_policies=new,method="NORMALIZED_BAYES_PERFECT_INFORMATION_LOSS_FULL_ACTION_BELLMAN_AND_WEAK_DUALITY_WITNESSES",**a.SCOPE,**a.FLAGS)

def compare(z,out):
    d=driver();a=d.oracle();fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())==FINAL and blob(ap.read_bytes())==AUDIT and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49292565478-zip-audit.json"),"old_receipts")
    need(fr["status"]=="R62_EXACT_ROBUST_MIXTURE_SANDBOX_PASS" and fr["run_id"]==str(RUN) and fr["tested_head"]==HEAD and fr["runner"]==RUNNER and fr["artifact_id"]=="16751779771" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="7b4743703ddef11cc824c7036701b435e9b9066d" and fr["evidence_tree"]=="7dc9ec19f6339910928c9eb497af13adf7f3715b" and fr["result_sha256"]==REPORT and fr["independent_runner_certified"] is False and fr["final_gate_tamper_checks_passed"] is True,"old_final")
    api=read(out/"49292565478-run.json");need(api["id"]==RUN and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="success","old_run")
    need(z.stat().st_size==2851022 and sha(z.read_bytes())==ZIP,"old_zip")
    order=("r62-normal.json","r61-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==307 and f.testzip() is None and blob(pb)==PRE and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"old_members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"old_bytes:"+n)
        rb=f.read("r62-normal.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        d.final_gate(pre,rb,aa,fr["steps"],scope,D,a)
        for n,h in dict(d.FILES,**{"r62-input.json":INPUT,"r62-normal.json":REPORT,"r62-optimized.json":REPORT,"r62-certificate-audit.json":CERT}).items():
            need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fresh_fixed:"+n)
        plan=json.loads(f.read("r51-frozen-plan.json"));need(plan["identity"]==dict(boot=BOOT,runner=RUNNER) and plan["run_id"]==RUN,"sandbox_identity")
        old=derive(*(json.loads(f.read(n)) for n in order),a)
    fresh=derive(*(read(out/n) for n in order),a);need(old==fresh,"independent_reproduction")
    # Tamper refusals at the exact certificate boundary; no further solver
    # invocations needed for mutations of the first (zero-regret) group.
    report=read(out/"r62-normal.json")
    for label,mut in (("authority",lambda t:t.update(authority=True)),("dual",lambda t:t["groups"][0]["rounds"][0].update(dual_weights=["1","1","0"])),("primal",lambda t:t["groups"][0]["rounds"][0]["restricted_mixture"][0].update(probability="2")),("pricing",lambda t:t["groups"][0]["rounds"][0]["pricing"].update(weighted_regret="1"))):
        bad=copy.deepcopy(report);mut(bad)
        try:derive(bad,*(read(out/n) for n in order[1:]),a)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    run=int(os.environ["GITHUB_RUN_ID"]);runner=os.environ["RUNNER_NAME"];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();plan=read(out/"r51-frozen-plan.json")
    need(run!=RUN and runner!=RUNNER and boot!=BOOT and plan["identity"]==dict(boot=boot,runner=runner) and plan["run_id"]==run,"distinct_runner")
    ctx=a.oracle().context();need(ctx==read(out/"r60-main-context.json"),"context")
    put(out/"r62-independent-result.json",dict(status="R62_INDEPENDENT_EXACT_ROBUST_MIXTURE_PASS",sandbox=old,fresh=fresh,sandbox_run=RUN,sandbox_runner=RUNNER,sandbox_boot=BOOT,run_id=run,runner=runner,boot=boot,input_sha256=INPUT,report_sha256=REPORT,prior_git_archives_reaudited=53,raw_failure_artifacts=1,group_cases_checked=72,catalogue_rows_checked=864,pricing_rounds_checked=74,mixed_exact_checks=72,deterministic_exact_checks=60,historical_mixed_closed_checks=12,new_column_checks=2,independent_tamper_refusals=True,main_context=ctx,current_main_certified=False,**a.SCOPE,**a.FLAGS))

def valid(r,a,scope):
    need(r["status"]=="R62_INDEPENDENT_EXACT_ROBUST_MIXTURE_PASS" and r["sandbox"]==r["fresh"] and r["sandbox_run"]==RUN and r["sandbox_runner"]==RUNNER and r["sandbox_boot"]==BOOT and r["run_id"]==int(scope["run_id"])!=RUN and r["runner"]==scope["runner"]!=RUNNER and r["boot"]!=BOOT and r["input_sha256"]==INPUT and r["report_sha256"]==REPORT,"identity")
    req=dict(prior_git_archives_reaudited=53,raw_failure_artifacts=1,group_cases_checked=72,catalogue_rows_checked=864,pricing_rounds_checked=74,mixed_exact_checks=72,deterministic_exact_checks=60,historical_mixed_closed_checks=12,new_column_checks=2,independent_tamper_refusals=True,current_main_certified=False)
    need(all(r[k]==v for k,v in req.items()) and r["main_context"]==a.oracle().context(),"coverage")
    for t in (r,r["fresh"],r["sandbox"]):need(all(t[k]==v for k,v in a.FLAGS.items()) and all(t[k]==v for k,v in a.SCOPE.items()),"no_authority")
    f=r["fresh"];need(tuple(f[k] for k in ("group_cases","catalogue_rows","mixed_exact_cases","deterministic_exact_cases","historical_mixed_closed","pricing_rounds","new_columns"))==(36,432,36,30,6,37,1) and len(f["remaining_deterministic_obstructions"])==6 and all(F(x["deterministic_gap"])>0 for x in f["remaining_deterministic_obstructions"]),"summary")

def preupload(out):
    d=driver();a=d.oracle();st={k:os.environ[k] for k in all_steps(d,a)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==d.MAIN,"steps")
        r=read(out/"r62-independent-result.json");valid(r,a,dict(run_id=os.environ["GITHUB_RUN_ID"],runner=os.environ["RUNNER_NAME"]))
        need(sha((out/"r62-normal.json").read_bytes())==REPORT and (out/"r62-normal.json").read_bytes()==(out/"r62-optimized.json").read_bytes() and sha((out/"r62-input.json").read_bytes())==INPUT,"fixed")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R62_INDEPENDENT_PREUPLOAD_PASS" if ok else "R62_INDEPENDENT_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=d.HISTORICAL,current_main_certified=False,independent_runner_certified=False,obstruction=why,**a.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))

def final_gate(pre,rb,aa,st,scope,d,a):
    need(pre["status"]=="R62_INDEPENDENT_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(all_steps(d,a),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==d.MAIN and pre["historical_main"]==d.HISTORICAL and pre["current_main_certified"] is pre["independent_runner_certified"] is False,"scope")
    need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==scope["evidence_commit"] and aa["git_subtree"]==scope["evidence_tree"] and aa["zip_sha256"]==scope["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r62-independent-result.json"]==sha(rb) and pre["files"]["r62-normal.json"]==pre["files"]["r62-optimized.json"]==REPORT and pre["files"]["r62-input.json"]==INPUT and pre["files"]["r62-certificate-audit.json"]==CERT and all(pre["files"][n]==h for n,h in d.FILES.items()),"binding")
    valid(json.loads(rb),a,scope)

def final(f):
    d=driver();a=d.oracle();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        rb=(p/"r62-independent-result.json").read_bytes();aa=read(f/"final-zip-audit.json");final_gate(pre,rb,aa,st,scope,d,a)
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        need(read(p/"r60-main-context.json")==a.oracle().context(),"context")
        for bs,zz,ss in ((rb+b" ",aa,scope),(rb,dict(aa,git_subtree="0"*40),scope),(rb,dict(aa,zip_sha256="0"*64),scope),(rb,aa,dict(scope,observed_main=d.HISTORICAL))):
            try:final_gate(pre,bs,zz,st,ss,d,a)
            except ValueError:pass
            else:need(False,"tamper")
        ok=True;h=sha(rb)
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R62_EXACT_ROBUST_MIXTURE_INDEPENDENT_PASS" if ok else "R62_EXACT_ROBUST_MIXTURE_INDEPENDENT_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=d.HISTORICAL,current_main_certified=False,independent_result_sha256=h,independent_runner_certified=ok,final_gate_tamper_checks_passed=ok,obstruction=why,**a.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))

if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("compare","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
