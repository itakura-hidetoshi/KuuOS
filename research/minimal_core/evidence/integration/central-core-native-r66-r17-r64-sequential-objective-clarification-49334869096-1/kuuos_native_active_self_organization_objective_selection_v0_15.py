"""R54: exact conditional preference regions on recorded information/cost proxies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Arithmetic is exact over recorded rounded information values and rational costs,
not a rigorous enclosure of transcendental mutual information. The tolerance
is a declared audit sensitivity band, not statistical confidence.
No objective weights, resource authority, calibration or execution are inferred.
"""
import hashlib,json,itertools
from fractions import Fraction as Q
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
PRIORS=("1/4","1/2","3/4")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
JOIN="795dd7a4e7ba51add415a45ba5cc7a24784a2895cfcaf7e3c45fb76ad66d339a"
EPS=Q("0.000000000002")
def need(ok,label):
    if not ok:raise ValueError("R54-core:"+label)
def dig(x):return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def val(line,x):return line[0]+line[1]*x
def line(j,d):return j,d-j
def cross(a,b):
    return (b[0]-a[0])/(a[1]-b[1]) if a[1]!=b[1] else None
def envelope(lines):
    ls=sorted(set(lines));need(bool(ls),"nonempty_lines");cuts={Q(),Q(1)}
    for a,b in itertools.combinations(ls,2):
        z=cross(a,b)
        if z is not None and 0<z<1:cuts.add(z)
    cuts=sorted(cuts);segments=[]
    for lo,hi in zip(cuts,cuts[1:]):
        mid=(lo+hi)/2;chosen=min(ls,key=lambda a:(val(a,mid),a))
        need(all(val(chosen,x)==min(val(a,x) for a in ls) for x in (lo,mid,hi)),"lower_envelope")
        if segments and segments[-1][2]==chosen:segments[-1]=(segments[-1][0],hi,chosen)
        else:segments.append((lo,hi,chosen))
    need(segments[0][0]==0 and segments[-1][1]==1 and all(a[1]==b[0] for a,b in zip(segments,segments[1:])),"envelope_cover")
    return segments
def at(env,x):
    return next(a for lo,hi,a in env if lo<=x<=hi)
def score(env,x):return val(at(env,x),x)
def save_env(env):
    return [dict(lo=str(lo),hi=str(hi),intercept=str(a),slope=str(b)) for lo,hi,(a,b) in env]
def decision(env,x):
    lo1=score(env[1,"lower"],x);hi1=score(env[1,"upper"],x)
    lo2=score(env[2,"lower"],x);hi2=score(env[2,"upper"],x)
    need(lo1<=hi1 and lo2<=hi2,"band_order")
    a=score(env[1,"central"],x);b=score(env[2,"central"],x)
    need(lo1<=a<=hi1 and lo2<=b<=hi2,"center_in_band")
    return dict(conditional_preference=1 if lo1>hi2 else 2 if lo2>hi1 else "HOLD_AUDIT_BAND_OVERLAP",nominal_preference=1 if a>b else 2 if b>a else "TIE")
def partition(env):
    cuts=sorted({x for e in env.values() for lo,hi,_ in e for x in (lo,hi)})
    extra=set()
    for lo,hi in zip(cuts,cuts[1:]):
        mid=(lo+hi)/2
        for a,b in (((1,"lower"),(2,"upper")),((2,"lower"),(1,"upper")),((1,"central"),(2,"central"))):
            z=cross(at(env[a],mid),at(env[b],mid))
            if z is not None and lo<z<hi:extra.add(z)
    cuts=sorted(set(cuts)|extra)
    points=[dict(weight=str(x),**decision(env,x)) for x in cuts]
    intervals=[]
    for lo,hi in zip(cuts,cuts[1:]):
        m=(lo+hi)/2;d=decision(env,m)
        need(d==decision(env,(2*lo+hi)/3)==decision(env,(lo+2*hi)/3),"interval_classification")
        intervals.append(dict(lo=str(lo),hi=str(hi),**d))
    need(points[0]["conditional_preference"]==1 and points[-1]["conditional_preference"]==2,"endpoint_objectives")
    return points,intervals
def evaluate(inp,r):
    need(inp["schema"]=="r54-objective-input-v1" and inp["memory_head"]==r["memory_head"]==JOIN and inp["parent_report_digest"]==dig(r) and inp["prior_archive_count"]==34 and r["status"]=="R53_CONDITIONAL_MODEL_AND_DEPENDENCE_LEARNING" and r["cycle"]==9 and r["unique_runner_clusters"]==19 and r["cycle9_executed"] is False and r["dependence_identified"] is False and r["stochastic_independence_certified"] is False and r["unrestricted_dependence_bounds"]=="ALL_MODEL_COORDINATES_0_TO_1_RETAINED","fixed_parent")
    cases=r["cases"];need(len(cases)==36,"scenario_count")
    data=[];raw={1:[],2:[]}
    expected=list(itertools.product(VIEWS,PRIORS,PRIORS))
    for t,key in zip(cases,expected,strict=True):
        need((t["view"],t["dirichlet_family_prior"],t["shared_dependence_prior"])==key and len(t["future_options"])==2,"scenario_domain")
        row=[]
        for n,a in enumerate(t["future_options"],1):
            cost=Q(a["expected_cpu_usec"])/1000000;v=a["predictive"]["information_nats"]
            d=Q(str(v["dependence"]));j=Q(str(v["joint"]))
            need(a["clusters"]==n and a["worker_trials"]==4*n and a["new_observation"] is False and 0<cost<=720*n and 0<d<=j and abs(float(d/cost)-a["dependence_information_per_cpu_second"])<=2e-15 and abs(float(j/cost)-a["joint_information_per_cpu_second"])<=2e-15,"recorded_rates")
            raw[n].append((cost,d,j));row.append((cost,d,j))
        need(row[1][0]==2*row[0][0],"paired_cost")
        data.append((key,row))
    D=max(d/c for a in raw.values() for c,d,j in a);J=max(j/c for a in raw.values() for c,d,j in a)
    need(D>0 and J>0,"scale")
    lines={};scenarios=[];front=[]
    for n in (1,2):
        a=raw[n];lines[n,"central"]=[line(j/c/J,d/c/D) for c,d,j in a]
        lines[n,"lower"]=[line(max(Q(),j-EPS)/c/J,max(Q(),d-EPS)/c/D) for c,d,j in a]
        lines[n,"upper"]=[line((j+EPS)/c/J,(d+EPS)/c/D) for c,d,j in a]
        rd=min(d/c for c,d,j in a);rj=min(j/c for c,d,j in a)
        saved=r["options"][n-1]
        need(abs(float(rd)-saved["worst_dependence_information_per_cpu_second"])<=2e-15 and abs(float(rj)-saved["worst_joint_information_per_cpu_second"])<=2e-15,"R53_min_rates")
        front.append(dict(clusters=n,worker_trials=4*n,worst_dependence_rate=str(rd),worst_joint_rate=str(rj),min_historical_mean_cpu_seconds=str(min(c for c,d,j in a)),max_historical_mean_cpu_seconds=str(max(c for c,d,j in a))))
    need(Q(front[0]["worst_dependence_rate"])<Q(front[1]["worst_dependence_rate"]) and Q(front[0]["worst_joint_rate"])>Q(front[1]["worst_joint_rate"]),"nondominated")
    env={k:envelope(v) for k,v in lines.items()};points,intervals=partition(env)
    for i,(key,row) in enumerate(data):
        a,b=lines[1,"central"][i],lines[2,"central"][i];z=cross(a,b)
        scenarios.append(dict(view=key[0],dirichlet_family_prior=key[1],shared_dependence_prior=key[2],historical_mean_cpu_seconds=[str(t[0]) for t in row],normalized_joint_rate=[str(val(a,0)),str(val(b,0))],normalized_dependence_rate=[str(val(a,1)),str(val(b,1))],nominal_crossing=str(z) if z is not None and 0<=z<=1 else None))
    # Robust minimum of the same scenario's weighted score, not the weighted sum
    # of separately minimized axes. Verify the latter is a lower bound.
    for n in (1,2):
        e=env[n,"central"];j=min(val(a,0) for a in lines[n,"central"]);d=min(val(a,1) for a in lines[n,"central"])
        for lo,hi,a in e:
            need(all(val(a,x)>=val(line(j,d),x) for x in (lo,hi)),"separate_minimum_lower_bound")
    budgets=[]
    for B in (Q(0),Q(360),Q(720),Q(1440)):
        feasible=[n for n in (1,2) if max(t[0] for t in raw[n])<=B]
        budgets.append(dict(example_total_cpu_seconds=str(B),proxy_feasible_clusters=feasible,conditional_choice=("HOLD_NO_PROXY_FEASIBLE_EXPERIMENT" if not feasible else feasible[0] if len(feasible)==1 else "USE_OBJECTIVE_WEIGHT_REGION"),actual_execution_feasibility="NO_DATA"))
    return dict(schema="r54-objective-conditioned-selection-v1",status="R54_CONDITIONAL_OBJECTIVE_REGIONS",cycle=9,memory_head=JOIN,checkpoint_digest=r["checkpoint_digest"],parent_report_digest=dig(r),prior_archive_count=34,unique_runner_clusters=19,scenario_count=36,alternative_clusters=[1,2],objective_weight_scope="ALPHA_ON_NORMALIZED_DEPENDENCE_RATE_ONE_MINUS_ALPHA_ON_NORMALIZED_JOINT_RATE_NOT_AUTHORIZED",normalization_scope="MAX_RECORDED_RATE_ACROSS_72_SCENARIO_OPTIONS_FIXED_NOT_VALUE_AUTHORITY",normalizers=dict(dependence_rate=str(D),joint_rate=str(J)),audit_sensitivity_nats=str(EPS),arithmetic_scope="EXACT_RATIONAL_ON_ROUNDED_INFORMATION_NOT_RIGOROUS_LOG_ENCLOSURE",robust_score="MIN_OVER_36_COMMON_SCENARIO_WEIGHTED_RATES",pareto_front=front,pareto_nondominated_clusters=[1,2],envelopes=[dict(clusters=n,band=b,segments=save_env(env[n,b])) for n in (1,2) for b in ("central","lower","upper")],weight_points=points,open_weight_intervals=intervals,scenario_tradeoffs=scenarios,illustrative_budget_sensitivity=budgets,performance_objective="NO_DATA_CERTIFIED_IMPROVEMENT_HOLD",objective_weight_authorized=False,total_cpu_budget_authorized=False,unrestricted_dependence_bounds_retained=True,dependence_identified=False,stochastic_independence_certified=False,dispatch_decision="HOLD_OBJECTIVE_AUTHORITY_AND_DEPENDENCE_UNRESOLVED",global_action="NO_CHANGE",new_native_workers=0,new_observation_clusters=0,cycle9_executed=False,**FLAGS)
