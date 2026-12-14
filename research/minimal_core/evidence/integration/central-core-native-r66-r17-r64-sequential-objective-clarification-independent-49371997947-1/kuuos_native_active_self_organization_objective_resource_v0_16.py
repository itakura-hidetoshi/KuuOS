"""R55: interval objective uncertainty, regret, resource reservation and eligibility.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Exact arithmetic on certified recorded rounded proxies; no log enclosure.
Illustrative objectives, budgets and gate tokens are not grants.
No runtime execution or learning rows are created.
"""
import hashlib,itertools,json
from fractions import Fraction as Q
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
CHECKPOINT="57f2a52bfadca6433daa5ff3c29669d17d2373270abb9815543918fb1b662bf8"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
BANDS=("central","lower","upper")
GATES=("objective_scope","resource_grant","executor_qualification","current_evidence_scope")
STATES=("MISSING","DENIED","VERIFIED")
def need(ok,label):
    if not ok:raise ValueError("R55-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def line(a,x):return (1-x)*a[0]+x*a[1]
def envval(e,x):
    vs=[a+b*x for l,h,a,b in e if l<=x<=h]
    need(bool(vs) and len(set(vs))==1,"envelope_continuity")
    return vs[0]
def extrema(samples,f):
    pairs=[(f(x),x) for x in samples]
    return min(pairs),max(pairs)
def triplet(a):return dict(lower=str(a[0]),central=str(a[1]),upper=str(a[2]))
def regret_choice(a,b):
    if a[2]<b[0]:return 1
    if b[2]<a[0]:return 2
    return "HOLD_REGRET_BANDS_OVERLAP"
def gate_state(tokens):
    need(set(tokens)==set(GATES) and all(t in STATES for t in tokens.values()),"gate_domain")
    if any(t=="DENIED" for t in tokens.values()):return "NOT_ELIGIBLE_DECLARED_DENIAL"
    if any(t=="MISSING" for t in tokens.values()):return "HOLD_MISSING_QUALIFICATION"
    return "CONDITIONAL_PRECONDITIONS_SATISFIED_NOT_DISPATCH"
def evaluate(inp,r,prior):
    need(inp["schema"]=="r55-objective-resource-input-v1" and inp["memory_head"]==r["memory_head"]==JOIN and inp["checkpoint_digest"]==r["checkpoint_digest"]==CHECKPOINT and inp["parent_report_digest"]==dig(r) and inp["prior_archive_count"]==36 and r["status"]=="R54_CONDITIONAL_OBJECTIVE_REGIONS" and r["cycle"]==9 and r["unique_runner_clusters"]==19 and r["cycle9_executed"] is False and r["objective_weight_authorized"] is False and r["total_cpu_budget_authorized"] is False and r["dependence_identified"] is False and r["stochastic_independence_certified"] is False and r["unrestricted_dependence_bounds_retained"] is True,"fixed_parent")
    need(prior["memory_head"]==JOIN and prior["checkpoint_digest"]==CHECKPOINT and len(prior["cases"])==len(r["scenario_tradeoffs"])==36,"scenario_domain")
    env={}
    for v in r["envelopes"]:
        k=v["clusters"],v["band"];need(k not in env,"duplicate_envelope")
        env[k]=[tuple(Q(t[a]) for a in ("lo","hi","intercept","slope")) for t in v["segments"]]
    need(set(env)==set(itertools.product((1,2),BANDS)) and sum(map(len,env.values()))==30,"envelopes")
    for e in env.values():
        need(e[0][0]==0 and e[-1][1]==1 and all(a[1]==b[0] for a,b in zip(e,e[1:])),"envelope_cover")
    points=sorted({Q(t["weight"]) for t in r["weight_points"]}|{Q(1,4),Q(1,2),Q(3,4)})
    need(len(points)==24 and points[0]==0 and points[-1]==1,"weight_domain")
    knots=sorted({x for e in env.values() for l,h,_,_ in e for x in (l,h)})
    D=Q(r["normalizers"]["dependence_rate"]);J=Q(r["normalizers"]["joint_rate"]);eps=Q(r["audit_sensitivity_nats"])
    need(D>0 and J>0 and eps==Q(1,500000000000),"scales")
    raw={};costs={1:[],2:[]}
    for i,(t,old) in enumerate(zip(prior["cases"],r["scenario_tradeoffs"],strict=True)):
        need(all(t[k]==old[k] for k in ("view","dirichlet_family_prior","shared_dependence_prior")) and len(t["future_options"])==2,"aligned_scenario")
        for n,opt in enumerate(t["future_options"],1):
            sec=Q(opt["expected_cpu_usec"])/1000000;v=opt["predictive"]["information_nats"]
            d=Q(str(v["dependence"]));j=Q(str(v["joint"]));need(opt["clusters"]==n and opt["worker_trials"]==4*n and opt["new_observation"] is False and 0<sec<=720*n and 0<d<=j,"option")
            need(sec==Q(old["historical_mean_cpu_seconds"][n-1]) and d/sec/D==Q(old["normalized_dependence_rate"][n-1]) and j/sec/J==Q(old["normalized_joint_rate"][n-1]),"recorded_proxy")
            costs[n].append(sec)
            for band,sgn in (("central",0),("lower",-1),("upper",1)):
                raw[n,band,i]=(max(Q(),j+sgn*eps)/sec/J,max(Q(),d+sgn*eps)/sec/D)
    # Check each affine envelope against the directly reconstructed scenario lines
    # at all relevant knots. Affinity between knots gives the interval check.
    for n,band in env:
        for x in knots:
            need(envval(env[n,band],x)==min(line(raw[n,band,i],x) for i in range(36)),"parent_envelope")
    def diff(n,k,band,x):
        a,b=("lower","upper") if band=="lower" else ("upper","lower") if band=="upper" else ("central","central")
        return envval(env[k,a],x)-envval(env[n,b],x)
    def localdiff(n,k,band,i,x):
        a,b=("lower","upper") if band=="lower" else ("upper","lower") if band=="upper" else ("central","central")
        return line(raw[k,a,i],x)-line(raw[n,b,i],x)
    # Precompute exact point values, keeping paired scenario provenance.
    grid=sorted(set(points)|set(knots))
    ep={(n,b,x):diff(n,3-n,b,x) for n in (1,2) for b in BANDS for x in grid}
    local={(n,b,x):max(localdiff(n,3-n,b,i,x) for i in range(36)) for n in (1,2) for b in BANDS for x in points}
    results=[];counts=dict(dominance_1=0,dominance_2=0,dominance_hold=0,robust_regret_1=0,robust_regret_2=0,robust_regret_hold=0,scenario_regret_1=0,scenario_regret_2=0,scenario_regret_hold=0,regret_preference_disagreements=0)
    for lo,hi in itertools.combinations_with_replacement(points,2):
        xs=[x for x in grid if lo<=x<=hi];need(xs[0]==lo and xs[-1]==hi,"interval_cover")
        robust={};paired={};witnesses={}
        for n in (1,2):
            a=[];b=[];w=[]
            for band in ("lower","central","upper"):
                v,x=max((ep[n,band,x],x) for x in xs);a.append(max(Q(),v))
                q,y=max((local[n,band,x],x) for x in {lo,hi});b.append(max(Q(),q))
                w.append(dict(band=band,envelope_worst_weight=str(x),scenario_worst_weight=str(y)))
            need(0<=a[0]<=a[1]<=a[2] and 0<=b[0]<=b[1]<=b[2] and a[1]<=b[1],"regret_order")
            robust[n]=a;paired[n]=b;witnesses[str(n)]=w
        dom=1 if max(ep[1,"upper",x] for x in xs)<0 else 2 if max(ep[2,"upper",x] for x in xs)<0 else "HOLD_NO_INTERVAL_DOMINANCE"
        rr=regret_choice(robust[1],robust[2]);sr=regret_choice(paired[1],paired[2])
        for key,v in (("dominance",dom),("robust_regret",rr),("scenario_regret",sr)):
            counts[key+("_"+str(v) if v in (1,2) else "_hold")]+=1
        counts["regret_preference_disagreements"]+=int(rr!=sr)
        results.append(dict(lo=str(lo),hi=str(hi),interval_dominance=dom,envelope_regret={str(n):triplet(robust[n]) for n in (1,2)},paired_scenario_regret={str(n):triplet(paired[n]) for n in (1,2)},envelope_minimax_preference=rr,paired_scenario_minimax_preference=sr,worst_weight_witnesses=witnesses))
    need(len(results)==300 and all(sum(counts[k+"_"+s] for s in ("1","2","hold"))==300 for k in ("dominance","robust_regret","scenario_regret")),"interval_counts")
    budget_rows=[]
    for B in map(Q,(0,360,700,719,720,1439,1440)):
        proxy=[n for n in (1,2) if max(costs[n])<=B]
        # 180 CPU seconds per worker from the established diagnostic bound.
        # This is a conservative illustrative reservation for worker CPU alone,
        # not a grant, measured aggregate cost, or proof of total feasibility.
        reserved=[n for n in (1,2) if Q(180*4*n)<=B]
        need(set(reserved)<=set(proxy),"reservation_implies_proxy")
        budget_rows.append(dict(illustrative_total_worker_cpu_budget=str(B),historical_mean_proxy_candidates=proxy,worker_cpu_cap_reservation_candidates=reserved,proxy_only_candidates=[n for n in proxy if n not in reserved],actual_total_feasibility="NO_DATA",grant_present=False))
    gate_rows=[]
    for ts in itertools.product(STATES,repeat=len(GATES)):
        tokens=dict(zip(GATES,ts,strict=True))
        gate_rows.append(dict(synthetic_tokens=tokens,conditional_status=gate_state(tokens),synthetic_only=True,execution_permission=False))
    gc={k:sum(t["conditional_status"]==k for t in gate_rows) for k in ("NOT_ELIGIBLE_DECLARED_DENIAL","HOLD_MISSING_QUALIFICATION","CONDITIONAL_PRECONDITIONS_SATISFIED_NOT_DISPATCH")}
    need(gc==dict(NOT_ELIGIBLE_DECLARED_DENIAL=65,HOLD_MISSING_QUALIFICATION=15,CONDITIONAL_PRECONDITIONS_SATISFIED_NOT_DISPATCH=1),"gate_truth_table")
    actual=dict.fromkeys(GATES,"MISSING")
    full=next(t for t in results if t["lo"]=="0" and t["hi"]=="1")
    return dict(schema="r55-objective-resource-eligibility-v1",status="R55_CONDITIONAL_OBJECTIVE_RESOURCE_ELIGIBILITY",cycle=9,memory_head=JOIN,checkpoint_digest=CHECKPOINT,parent_report_digest=dig(r),prior_archive_count=36,unique_runner_clusters=19,objective_interval_scope="ALL_300_CLOSED_INTERVALS_WITH_ENDPOINTS_IN_FIXED_24_POINT_SET",regret_scope="ENVELOPE_RELATIVE_AND_PAIRED_SCENARIO_RELATIVE_RECORDED_PROXIES_DISTINCT",arithmetic_scope=r["arithmetic_scope"],audit_sensitivity_nats=str(eps),scenario_count=36,weight_endpoints=list(map(str,points)),interval_count=300,interval_counts=counts,interval_results=results,full_objective_uncertainty=full,illustrative_budget_scope="WORKER_CPU_ONLY_HISTORICAL_MEAN_VERSUS_180_SECOND_PER_WORKER_CAP_NO_GRANT",budget_cases=budget_rows,synthetic_gate_cases=gate_rows,synthetic_gate_counts=gc,actual_gate_status=dict(tokens=actual,status=gate_state(actual),execution_permission=False),objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_NO_BOUND_OBJECTIVE_RESOURCE_EXECUTOR_OR_CURRENT_SCOPE_GRANT",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS)
