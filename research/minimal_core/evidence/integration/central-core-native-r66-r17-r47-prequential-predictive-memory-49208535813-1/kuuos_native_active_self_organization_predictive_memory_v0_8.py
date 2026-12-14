"""R47: future-only contextual count prediction and retrospective model comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Research-only forecasts. No calibration/adoption/execution authority is inferred.
"""
import hashlib,json,math
from fractions import Fraction as F
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
MODELS=("TWO_HYPOTHESIS_RHO_0","TWO_HYPOTHESIS_RHO_1_4","TWO_HYPOTHESIS_RHO_1_2","DIRICHLET_COUNT_111")
RHOS=dict(zip(MODELS[:3],(F(0),F(1,4),F(1,2))))
VIEWS=("ALL_RAW","R45_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
PROFILES=("R39_WIDE","COMPACT_TRIAL")
MODES=("normal","optimized")
def need(ok,label):
    if not ok:raise ValueError("R47-predictive:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def hexid(x):return type(x) is str and len(x)==64 and all(k in "0123456789abcdef" for k in x)
def canonical(records):return sorted(records,key=lambda z:(z["row"]["cycle"],z["row"]["evidence_sha256"]))
def valid(records):
    need(type(records) is list and len(records)>0,"records")
    rows=[z["row"] for z in records]
    need(len({r["boot"] for r in rows})==len({r["evidence_sha256"] for r in rows})==len(rows),"unique_cluster")
    names=[r["runner"] for r in rows if r.get("runner") is not None]
    need(len(set(names))==len(names),"unique_known_runner")
    for z in records:
        r=z["row"]
        need(z["admission"] in ("LEGACY_RAW","FINAL_PASS","R42_FINAL_GATE_FAILED","R45_FINAL_GATE_FAILED_RAW_REAUDITED") and hexid(z["provenance_digest"]),"admission")
        need(r["profile"] in PROFILES and type(r["cycle"]) is int and type(r["eligible_from"]) is int and r["cycle"]<r["eligible_from"] and hexid(r["evidence_sha256"]) and r["semantic_exact"] is True and r["resource_checks_passed"] is True,"row_scope")
        modes=MODES if r.get("mode") is None else (r["mode"],)
        need(all(m in MODES for m in modes) and set(r["pairs"])=={m+"-"+str(i) for m in modes for i in (1,2)},"pair_domain")
        for y in r["pairs"].values():
            a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
            need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"margin_exact")
def admitted(z,view):
    need(view in VIEWS,"view")
    a=z["admission"]
    return view=="ALL_RAW" or (a!="R45_FINAL_GATE_FAILED_RAW_REAUDITED" and (view!="INHERITED_STRICT" or a!="R42_FINAL_GATE_FAILED"))
def local(z,profile,mode):
    r=z["row"];return r["profile"]==profile and r.get("mode",mode)==mode
def count(z,mode):
    return sum(int(z["row"]["pairs"][mode+"-"+str(i)]["pass_margin"]) for i in (1,2))
def cpu(z,mode):
    return sum(z["row"]["pairs"][mode+"-"+str(i)][a+"_cpu_usec"] for i in (1,2) for a in ("baseline","candidate"))
def training(records,cycle,view,profile,mode):
    return [z for z in canonical(records) if admitted(z,view) and local(z,profile,mode) and z["row"]["cycle"]<cycle and z["row"]["eligible_from"]<=cycle]
def likelihood(p,rho):
    return ((1-p)**2+rho*p*(1-p),2*(1-rho)*p*(1-p),p*p+rho*p*(1-p))
def entropy(p):
    x=float(p);return -sum(t*math.log(t) for t in (x,1-x) if t)
def harmonic(n):return sum((F(1,i) for i in range(1,n+1)),F(0))
def distribution(model,counts):
    need(model in MODELS and all(type(k) is int and 0<=k<=2 for k in counts),"count_model")
    if model in RHOS:
        a,b=likelihood(F(4,5),RHOS[model]),likelihood(F(1,5),RHOS[model]);odds=F(1)
        for k in counts:odds*=a[k]/b[k]
        q=odds/(1+odds);p=tuple(q*x+(1-q)*y for x,y in zip(a,b,strict=True))
        ambiguity=float(q)*entropy(a[2])+float(1-q)*entropy(b[2])
        posterior=dict(kind="TWO_HYPOTHESIS",high_latent_weight=str(q),rho=str(RHOS[model]))
    else:
        a=[1+counts.count(k) for k in range(3)];n=sum(a);p=tuple(F(v,n) for v in a)
        # Binary coarse-graining P(count=2) is Beta(a2,a0+a1).
        # E[H(theta)] = H_n - (a2 H_a2 + (a0+a1) H_(a0+a1))/n.
        b=a[0]+a[1]
        ambiguity=float(harmonic(n)-(a[2]*harmonic(a[2])+b*harmonic(b))/n)
        posterior=dict(kind="DIRICHLET_COUNT",alpha=a)
    need(sum(p)==1 and all(0<v<1 for v in p),"probability")
    mi=entropy(p[2])-ambiguity
    need(mi>=-1e-12,"information_nonnegative")
    return p,posterior,ambiguity,max(0.,mi)
def allocation(profile,demand):
    if profile=="R39_WIDE":return dict(digest_mib=4,digest_entries=32,shared_mib=32,shared_entries=352)
    m=(demand["peak_bytes"]+1048575)//1048576;n=demand["peak_entries"]
    need(0<m<=4 and 0<n<=32,"demand_scope")
    return dict(digest_mib=m,digest_entries=n,shared_mib=36-m,shared_entries=384-n)
def predict(model,train,cycle,profile,mode,demand):
    need(all(local(z,profile,mode) and z["row"]["cycle"]<cycle and z["row"]["eligible_from"]<=cycle for z in train),"future_or_wrong_context")
    need(len(train)>0,"no_context_data")
    train=canonical(train);counts=[count(z,mode) for z in train];p,posterior,ambiguity,mi=distribution(model,counts)
    cost=F(sum(cpu(z,mode) for z in train),len(train));cfg=allocation(profile,demand)
    penalty=.05*float(cost)/720000000+.05*(cfg["digest_mib"]/64+cfg["digest_entries"]/512)
    ce=-float(p[2])*math.log(.65)-float(1-p[2])*math.log(.10)
    # Same coarse outcome preferences as the inherited model; no double subtraction of information.
    score=ce-mi+penalty
    return dict(model=model,cycle=cycle,profile=profile,mode=mode,training_count=len(train),training_ids=[z["row"]["evidence_sha256"] for z in train],training_digest=digest(train),outcome_probabilities=[str(v) for v in p],probabilities_decimal=[round(float(v),12) for v in p],both_pass_probability=str(p[2]),posterior=posterior,expected_cpu_usec=str(cost),allocation=cfg,ambiguity_nats=round(ambiguity,12),expected_information_gain_nats=round(mi,12),preference_cross_entropy_nats=round(ce,12),cost_penalty=round(penalty,12),diagnostic_efe=round(score,12),no_change_efe=round(-math.log(.25),12))
def brier(pred,k):
    return sum((F(p)-int(j==k))**2 for j,p in enumerate(pred["outcome_probabilities"]))
def report(packet):
    records=packet["records"];valid(records);records=canonical(records)
    need(packet["root"]==ROOT and packet["next_cycle"]==7 and len(records)==14 and packet["demand"]["root"]==ROOT,"fixed_packet")
    # Common target set across all training views; certification-filtered score is also reported.
    targets=[z for z in records if z["row"]["cycle"] in (4,5,6)]
    need(len(targets)==7 and all(local(z,"COMPACT_TRIAL","normal") for z in targets),"fixed_targets")
    results=[];scores=[]
    for view in VIEWS:
        for model in MODELS:
            all_scores=[];final_scores=[]
            for cycle in (4,5,6):
                train=training(records,cycle,view,"COMPACT_TRIAL","normal")
                pred=predict(model,train,cycle,"COMPACT_TRIAL","normal",packet["demand"])
                wave=[z for z in targets if z["row"]["cycle"]==cycle]
                need(not set(pred["training_ids"]).intersection(z["row"]["evidence_sha256"] for z in wave),"sibling_leak")
                for z in wave:
                    k=count(z,"normal");loss=brier(pred,k);all_scores.append(loss)
                    if z["admission"]=="FINAL_PASS":final_scores.append(loss)
                    results.append(dict(view=view,model=model,cycle=cycle,forecast=pred,target_evidence=z["row"]["evidence_sha256"],target_admission=z["admission"],observed_count=k,brier=str(loss),probability_of_observed_count=pred["outcome_probabilities"][k]))
            need(len(all_scores)==7 and len(final_scores)==6,"score_domain")
            a=sum(all_scores,F(0))/7;b=sum(final_scores,F(0))/6
            scores.append(dict(view=view,model=model,all_targets=7,final_pass_targets=6,mean_brier_all=str(a),mean_brier_all_decimal=round(float(a),12),mean_brier_final_pass=str(b),mean_brier_final_pass_decimal=round(float(b),12)))
    forecasts=[]
    for view in VIEWS:
        for model in MODELS:
            for profile in PROFILES:
                for mode in MODES:
                    tr=training(records,7,view,profile,mode)
                    forecasts.append(dict(view=view,**predict(model,tr,7,profile,mode,packet["demand"])))
    # A score comparison is not an execution decision. Keep all candidates and abstain.
    return dict(schema="r47-prequential-predictive-memory-v1",status="R47_RETROSPECTIVE_MODEL_COMPARISON",packet_digest=digest(dict(packet,records=records)),target_waves=[4,5,6],historical_forecasts_retrospective=True,model_candidates_chosen_after_historical_observations=True,prospective_outcomes_observed=0,calibration_status="NOT_ESTABLISHED",cluster_independence="ASSUMED_NOT_CERTIFIED",score_convention="MULTICLASS_BRIER_SUM",history=results,scores=scores,cycle7_forecast_candidates=forecasts,cycle7_executed=False,global_action="NO_CHANGE",model_adoption="HOLD_PROSPECTIVE_EVIDENCE_AND_INDEPENDENT_CI",execution_policy_changed=False,new_native_worker_trials=0,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
