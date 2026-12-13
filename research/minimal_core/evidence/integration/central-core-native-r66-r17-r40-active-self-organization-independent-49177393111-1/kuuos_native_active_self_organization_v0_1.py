"""Evidence-bound Active Inference / self-organization core, research v0.1.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Pure policy and structure transition. A caller binds actual receipts and
executes only an authorized diagnostic. No production authority.
"""
import hashlib,json,math
MIB=1024*1024
BASE=dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
PROTECTED=dict(total_mib=64,total_entries=512,group_mib=8,group_entries=64,
 other_mib=20,other_entries=64,worker_cpu_usec=175000000,monitor_cpu_usec=5000000,
 wall_ns=240000000000,headroom_cpu_usec=135000000,checks_preserved=1,margin_percent=5)
PREFERENCES=(.65,.10,.25) # pass, fail, stop; declared research preference
LIKELIHOOD=((.8,.2,0.),(.2,.8,0.)) # reliable / unreliable hypothesis
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
 adoption=False,performance_certified=False,current_main_certified=False,
 native_whole_cycle_executed=False,current_reads_skipped=False,qualification_results_cached=False,
 active_now=False,future_only=True)
def need(ok,label):
    if not ok:raise ValueError("native_active_selforg:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def copy(x):return json.loads(raw(x))
def pairs(x):return tuple(sorted((k,float(v)) for k,v in x.items()))
def allocation(v):
    need(all(v[k]==int(v[k]) for k in ("digest_mib","digest_entries")),"integer_slots")
    m,n=int(v["digest_mib"]),int(v["digest_entries"])
    need(0<=m<=4 and 0<=n<=32 and (m==0)==(n==0),"bounded_profile")
    a=dict(digest_mib=m,digest_entries=n,shared_mib=36-m,shared_entries=384-n)
    need(a["digest_mib"]+a["shared_mib"]+28==64 and a["digest_entries"]+a["shared_entries"]+128==512,"conservation")
    return a
def rederive_observation(o):
    need(type(o["cycle"]) is int and o["cycle"]>=0 and type(o["eligible_from"]) is int
         and o["eligible_from"]>o["cycle"] and type(o["source"]) is str and bool(o["source"])
         and type(o["evidence_sha256"]) is str and len(o["evidence_sha256"])==64
         and type(o["boot"]) is str and bool(o["boot"]),"observation_identity")
    need(o["profile"] in ("R39_WIDE","COMPACT_TRIAL") and o["semantic_exact"] is True
         and o["resource_checks_passed"] is True,"actual_observation_scope")
    q=o["pairs"];need(set(q)=={"normal-1","normal-2","optimized-1","optimized-2"},"four_conditions")
    for x in q.values():
        a,b=x["baseline_cpu_usec"],x["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000,"CPU_domain")
        need(x["pass_margin"] is (b*100<=a*95),"margin_rederived")
    return all(x["pass_margin"] for x in q.values())
def plan(history,peak_bytes,peak_entries,cycle,engine,types,model):
    """A single state couples beliefs, candidate construction and action scores.
    Only complete paired runner outcomes update once; no current-cycle learning.
    """
    need(type(cycle) is int and cycle>=1 and type(peak_bytes) is int and type(peak_entries) is int
         and 0<peak_bytes<=4*MIB and 0<peak_entries<=32,"plan_domain")
    need(type(history) is list and 2<=len(history)<=3,"history_domain")
    seen=set();belief=(.5,.5);updates=[];costs=[]
    for o in history:
        ok=rederive_observation(o)
        ident=(o["source"],o["evidence_sha256"],o["boot"])
        need(ident not in seen and o["eligible_from"]<=cycle,"duplicate_or_future_evidence")
        need(all(o["boot"]!=x[2] for x in seen),"runner_boot_not_independent")
        seen.add(ident)
        before=belief;idx=0 if ok else 1
        belief,mass=model.bayes_update(belief,[row[idx] for row in LIKELIHOOD])
        costs.append(sum(x["baseline_cpu_usec"]+x["candidate_cpu_usec"] for x in o["pairs"].values()))
        updates.append(dict(evidence_sha256=o["evidence_sha256"],source=o["source"],pass_all=ok,
             prior=list(before),posterior=list(belief),predictive_mass=mass,eligible_from=o["eligible_from"]))
    # Estimate the smallest whole-MiB reservation with the actual observed
    # high-water entry count. Not a global resident-memory proof.
    target_mib=(peak_bytes+MIB-1)//MIB;target_entries=peak_entries
    initial=dict(digest_mib=0,digest_entries=0,**PROTECTED)
    target=dict(initial,digest_mib=target_mib,digest_entries=target_entries)
    protected=tuple(sorted(PROTECTED))
    state=types.StructureState(0,pairs(initial),protected)
    context=types.ObservationContext("observed-demand-fit",pairs(target),pairs({k:1 for k in target}))
    obs=engine.observe_structure(state,context)
    diagnosis=engine.diagnose_structure(state,obs,context)
    policy=types.SelfOrganizationPolicy(max_candidates=8,max_changed_coordinates=2,step_fractions=(1.,))
    candidates=engine.generate_finite_candidates(state,diagnosis,policy)
    evaluated=engine.evaluate_finite_candidates(state,candidates,(context,),policy)
    neutral=model.information_metrics(belief,((0.,0.,1.),(0.,0.,1.)),PREFERENCES)
    options=[dict(action="NO_CHANGE",structure=state.to_dict(),structure_digest=state.digest,
        allocation=allocation(state.values),score=neutral["efe_risk_plus_ambiguity_nats"],metrics=neutral,
        predicted_cpu_usec=0,admissible=True)]
    prediction=round(sum(costs)/len(costs))
    for provisional,candidate,assessment in evaluated:
        a=allocation(provisional.values) if set(dict(candidate.changes))=={"digest_mib","digest_entries"} else None
        if a is None or not assessment.admissible or a["digest_mib"]!=target_mib or a["digest_entries"]!=target_entries:continue
        need(all(provisional.values[k]==state.values[k] for k in protected),"protected")
        metrics=model.information_metrics(belief,LIKELIHOOD,PREFERENCES)
        # One declared cost penalty; EIG is already included once in EFE.
        penalty=.05*prediction/(8*180000000)+.05*(a["digest_mib"]/64+a["digest_entries"]/512)
        options.append(dict(action="TEST_COMPACT",structure=provisional.to_dict(),structure_digest=provisional.digest,
            candidate=candidate.to_dict(),candidate_digest=candidate.digest,assessment=assessment.to_dict(),
            allocation=a,metrics=metrics,score=metrics["efe_risk_plus_ambiguity_nats"]+penalty,
            cost_penalty=penalty,predicted_cpu_usec=prediction,admissible=True))
    need(len(options)==2,"atomic_resource_candidate")
    selected=min(options,key=lambda x:(x["score"],x["action"]))
    return copy(dict(schema="native-active-selforg-plan-v1",cycle=cycle,history_digest=digest(history),
        belief=list(belief),belief_updates=updates,prior_model=list(LIKELIHOOD),preferences=list(PREFERENCES),
        model_calibrated=False,shared_family_transfer_hypothesis=True,
        original_structure=state.to_dict(),original_structure_digest=state.digest,
        demand_observation=obs.to_dict(),diagnosis=diagnosis.to_dict(),
        generated_candidates=[c.to_dict() for c in candidates],options=options,selected=selected,
        committed_structure=state.to_dict(),committed_structure_digest=state.digest,
        resource_model="named_reservations_only_private_R6_accounting_NO_DATA",
        shadow_score_is_capacity_fit_not_measured_performance=True,
        current_structure_changed=False,experimental_action_only=True,**FLAGS))
def complete(history,frozen,actual,peak_bytes,peak_entries,engine,types,model):
    need(frozen==plan(history,peak_bytes,peak_entries,frozen["cycle"],engine,types,model),"frozen_plan_binding")
    need(frozen["selected"]["action"]=="TEST_COMPACT" and actual["profile"]=="COMPACT_TRIAL"
         and actual["cycle"]==frozen["cycle"] and actual["eligible_from"]==frozen["cycle"]+1
         and actual["plan_sha256"]==digest(frozen),"actual_plan_binding")
    passed=rederive_observation(actual)
    after=history+[actual]
    future=plan(after,peak_bytes,peak_entries,frozen["cycle"]+1,engine,types,model)
    return copy(dict(status="FUTURE_CANDIDATE_ONLY" if passed else "NO_CHANGE",
        original_plan_sha256=digest(frozen),observation=actual,previous_belief=frozen["belief"],
        future_belief=future["belief"],future_plan=future,history=after,
        committed_structure=frozen["committed_structure"],
        independent_verification_required=True,independent_performance_not_certified=True,
        same_cycle_learning_applied=False,**FLAGS))
