"""R41 contextual, runner-clustered policy memory. Research only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No performance/adoption/authority inference from a local posterior.
"""
import hashlib,json,math
MIB=1048576
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
MODES=("normal","optimized")
PROFILES=("R39_WIDE","COMPACT_TRIAL")
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
def need(ok,why):
    if not ok:raise ValueError("R41:"+why)
def digest(x):
    return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def row_valid(x):
    need(x["profile"] in PROFILES and type(x["boot"]) is str and bool(x["boot"]) and type(x["source"]) is str and bool(x["source"]),"identity")
    need(type(x["evidence_sha256"]) is str and len(x["evidence_sha256"])==64 and all(c in "0123456789abcdef" for c in x["evidence_sha256"]),"digest")
    need(type(x["cycle"]) is int and type(x["eligible_from"]) is int and 0<=x["cycle"]<x["eligible_from"],"eligibility")
    need(x["semantic_exact"] is True and x["resource_checks_passed"] is True,"scope")
    p=x["pairs"];need(set(p)=={m+"-"+str(i) for m in MODES for i in (1,2)},"four_pairs")
    for y in p.values():
        a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"raw_margin")
def journal(rows,cycle,prior=None):
    need(type(cycle) is int and cycle>=1 and type(rows) is list,"journal")
    boots=set();hashes=set();chain=[];prev="0"*64;last=-1
    for row in rows:
        row_valid(row)
        need(row["boot"] not in boots and row["evidence_sha256"] not in hashes and last<=row["eligible_from"]<=cycle,"duplicate_future_or_order")
        boots.add(row["boot"]);hashes.add(row["evidence_sha256"]);last=row["eligible_from"]
        item=dict(parent=prev,row_digest=digest(row),eligible_from=last)
        prev=digest(item);chain.append(dict(**item,head=prev))
    if prior is not None:
        need(cycle>=prior["cycle"] and len(chain)>=len(prior["chain"]) and chain[:len(prior["chain"])]==prior["chain"],"history_rewritten")
    return dict(cycle=cycle,chain=chain,head=prev,rows=len(rows),runner_clusters=len(boots))
def count_likelihood(p,rho):
    return ((1-p)**2+rho*p*(1-p),2*(1-rho)*p*(1-p),p*p+rho*p*(1-p))
def structure(peak_bytes,peak_entries):
    need(type(peak_bytes) is int and type(peak_entries) is int and peak_bytes>0 and peak_entries>0,"demand")
    m=(peak_bytes+MIB-1)//MIB;n=peak_entries
    if m>4 or n>32:return None
    a=dict(digest_mib=m,digest_entries=n,shared_mib=36-m,shared_entries=384-n)
    need(m+a["shared_mib"]+28==64 and n+a["shared_entries"]+128==512,"reservation")
    return a
def context(rows,profile,mode,rho,model,allocation):
    need(profile in PROFILES and mode in MODES and rho in (0.,.25,.5),"context")
    clusters=[x for x in rows if x["profile"]==profile]
    if not clusters:return dict(status="NO_DATA",profile=profile,mode=mode)
    lh=[count_likelihood(p,rho) for p in (.8,.2)]
    q=(.5,.5);counts=[];cost=[]
    for x in clusters:
        p=[x["pairs"][mode+"-"+str(i)] for i in (1,2)]
        k=sum(y["pass_margin"] for y in p);counts.append(k)
        q,_=model.bayes_update(q,[v[k] for v in lh])
        cost.append(sum(y["baseline_cpu_usec"]+y["candidate_cpu_usec"] for y in p))
    binary=[(v[2],v[0]+v[1],0.) for v in lh]
    prefs=(.65,.10,.25)
    info=model.information_metrics(q,binary,prefs)
    neutral=model.information_metrics(q,((0.,0.,1.),(0.,0.,1.)),prefs)
    # CPU budget here is the sum of four separately bounded diagnostic workers.
    predicted=round(sum(cost)/len(cost))
    penalty=.05*predicted/(4*180000000)+.05*(allocation["digest_mib"]/64+allocation["digest_entries"]/512)
    scores=dict(REQUEST_MODE_DIAGNOSTIC=info["efe_risk_plus_ambiguity_nats"]+penalty,NO_CHANGE=neutral["efe_risk_plus_ambiguity_nats"])
    return dict(status="MODEL_ONLY",profile=profile,mode=mode,rho=rho,runner_pass_counts=counts,
        belief=list(q),pass_two_prediction=info["predictive_probabilities"][0],metrics=info,
        predicted_cpu_usec=predicted,cost_penalty=penalty,scores=scores,selected=min(scores,key=lambda k:(scores[k],k)),
        model_calibrated=False,allocation=allocation,**FLAGS)
def demand_gate(previous,current,cycle):
    need(type(cycle) is int and cycle>=1,"cycle")
    for x in (previous,current):
        need(x["root"]==ROOT and type(x["signature"]) is str and len(x["signature"])==64 and all(c in "0123456789abcdef" for c in x["signature"]),"demand_identity")
        need(type(x["cycle"]) is int and 0<=x["cycle"]<cycle,"future_only_demand")
        need(x["origin"] in ("AUDITED_R40","SYNTHETIC_ONLY"),"origin")
    a=structure(current["peak_bytes"],current["peak_entries"])
    if a is None:action="HOLD_OUTSIDE_DOMAIN"
    elif any(previous[k]!=current[k] for k in ("signature","peak_bytes","peak_entries")):action="REQUEST_CONTEXT_OBSERVATION"
    else:action="NO_CHANGE"
    return dict(action=action,proposed_allocation=a,context_changed=action=="REQUEST_CONTEXT_OBSERVATION",synthetic_only=current["origin"]=="SYNTHETIC_ONLY",**FLAGS)
def plan(rows,cycle,model,demand,prior=None):
    j=journal(rows,cycle,prior)
    a=structure(demand["peak_bytes"],demand["peak_entries"]);need(a is not None,"known_demand")
    need(demand["origin"]=="AUDITED_R40" and demand["root"]==ROOT and demand["cycle"]<cycle,"demand_scope")
    opts=[]
    for p in PROFILES:
        alloc=dict(digest_mib=4,digest_entries=32,shared_mib=32,shared_entries=352) if p=="R39_WIDE" else a
        for mode in MODES:
            opts.extend(context(rows,p,mode,rho,model,alloc) for rho in (0.,.25,.5))
    global_rows=[x for x in rows if x["profile"]=="COMPACT_TRIAL"]
    all_pass=[all(v["pass_margin"] for v in x["pairs"].values()) for x in global_rows]
    # Local marginal policy cannot grant full-coverage performance authority.
    return dict(status="R41_CONTEXT_REPLAY_COMPLETE",journal=j,demand=demand,contexts=opts,
        compact_runner_all_pass=all_pass,global_performance_gate_observed=bool(all_pass) and all(all_pass),
        global_action="NO_CHANGE",local_requests_are_diagnostic_only=True,
        full_resident_accounting="NO_DATA",model_calibrated=False,**FLAGS)
