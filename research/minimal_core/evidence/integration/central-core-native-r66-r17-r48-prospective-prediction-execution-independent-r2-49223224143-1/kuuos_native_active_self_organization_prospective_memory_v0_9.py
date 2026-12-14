"""R48: prospectively frozen prediction, scoped diagnostic and future-only feedback.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
A model comparison is not dispatch authority. One actual runner cluster is one observation.
"""
import hashlib,json
from fractions import Fraction as Q
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
PARENT="3f815f5092314646c1315a43acffa9755cc275e4b162af3b2bd37ddcfa05aaff"
INPUT_SHA="512a5880a7080ebf700175e5ceda4f7822616642877d0661c32b1dde097d5340"
REPORT_SHA="4896f22c50cd44107a8ad5076e7692922f42a92be725a94d9ed2c9c711d0d77a"
CERTS=["e1e3710940ce959ac5ba5db401b16cba039b198c","bd99f6d7c112d65f314a161d8b43181920bca574"]
PINS=((49205418379,"2e805a12bf995abf283d5c6ac469eaffe15bfaf2ec08f14115d587bc5990a435","924e133445f3b0a1428d4ee6c0517871f00352e35cc712360655eeefa918dbdd","47d04dfc69d7359e17fd23e23a3858179fffe37b"),(49207228285,"2a4f8aab9d2f340a158901c780c65f8a9175ac3b18fb3556a161de85d011c348","1d1a7967658d0c08e47a8f5392ef13a8567b8187d85d00b89ad0306b22494fe0","0fd55e52d22e043f58dd6ce81c16bf5d133625a7"))
CFG=dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R48-memory:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def node(**x):return dict(x,head=digest(x))
def key(x):return (x["action"],x["profile"],x["mode"],x["allocation"])
def hexid(x):return type(x) is str and len(x)==64 and all(c in "0123456789abcdef" for c in x)
def join(packet,branches,previous):
    need(packet["root"]==ROOT and packet["next_cycle"]==7 and packet["prior_join_head"]==previous["head"]==PARENT and previous["cycle"]==6 and previous["unique_runner_clusters"]==12,"parent")
    need(len(branches)==2 and sorted(b["event"]["row"]["run_id"] for b in branches)==[p[0] for p in PINS],"siblings")
    bs=sorted(branches,key=lambda b:b["event"]["row"]["run_id"]);ns=[]
    for b,(run,ev,bh,rb) in zip(bs,PINS,strict=True):
        e=b["event"];r=e["row"]
        need(digest(e)==ev and e["parent_head"]==PARENT and e["final_ci_certified"] is False and r["cycle"]==6 and r["eligible_from"]==7,"immutable_event")
        need(b["receipt"]==dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,final_ci_certified=True),"final_receipt")
        branch=node(parent=PARENT,event_digest=ev,cycle=6,eligible_from=7,scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
        need(branch["head"]==bh,"branch_head")
        need(any(z["row"]==r and z["admission"]=="FINAL_PASS" and z["provenance_digest"]==digest(dict(event=e,branch_head=bh,final_receipt_blob=rb,final_ci_certified=True)) for z in packet["records"]),"packet_binding")
        ns.append(node(parent=bh,event_digest=ev,receipt_digest=digest(b["receipt"]),eligible_from=7,scope="FINAL_RECEIPT_STATUS_ONLY"))
    need(packet["certified_cycle6_branch_heads"]==[p[2] for p in PINS] and packet["cycle6_final_receipt_blobs"]==[p[3] for p in PINS] and len(packet["records"])==14,"fixed_history")
    j=node(parents=[n["head"] for n in ns],prior_head=PARENT,cycle=7,scope="CERTIFIED_CYCLE6_SIBLING_JOIN",packet_digest=digest(packet))
    return dict(schema="r48-checkpoint-v1",cycle=7,head=j["head"],join_node=j,receipt_nodes=ns,prior_checkpoint_digest=digest(previous),branches=bs,packet_digest=digest(packet),unique_runner_clusters=14,**FLAGS)
def freeze(packet,report,state,inner_plan,identity,run_id,m):
    m.valid(packet["records"])
    need(state["packet_digest"]==digest(packet) and state["cycle"]==7 and state["unique_runner_clusters"]==14 and report["packet_digest"]==digest(packet),"forecast_scope")
    need(report["status"]=="R47_RETROSPECTIVE_MODEL_COMPARISON" and report["model_calibrated"] is False and report["cycle7_executed"] is False and report["adoption"] is False,"R47_boundary")
    need(type(run_id) is int and run_id>0 and set(identity)=={"boot","runner"} and all(type(x) is str and x for x in identity.values()),"runner_identity")
    rows=[z["row"] for z in packet["records"]]
    need(identity["boot"] not in {r["boot"] for r in rows} and identity["runner"] not in {r.get("runner") for r in rows} and run_id not in {r.get("run_id") for r in rows},"fresh_runner")
    need(inner_plan["diagnostic_dispatch_supported"] is True and key(inner_plan["selected"])==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",CFG),"fixed_executor")
    allf=report["cycle7_forecast_candidates"];expected=[]
    for v in m.VIEWS:
        for model in m.MODELS:
            for profile in m.PROFILES:
                for mode in m.MODES:
                    expected.append(dict(view=v,**m.predict(model,m.training(packet["records"],7,v,profile,mode),7,profile,mode,packet["demand"])))
    need(allf==expected and len(allf)==48,"certified_forecasts_exact")
    chosen=[p for p in allf if p["profile"]=="COMPACT_TRIAL" and p["mode"]=="normal"]
    need(len(chosen)==12,"target_forecasts")
    choices=[dict(view=p["view"],model=p["model"],context_action="REQUEST_MODE_DIAGNOSTIC" if p["diagnostic_efe"]<p["no_change_efe"] else "NO_CHANGE") for p in chosen]
    return dict(schema="r48-prospective-plan-v1",cycle=7,memory_head=state["head"],checkpoint_digest=digest(state),packet_digest=digest(packet),certified_input_sha256=INPUT_SHA,certified_report_sha256=REPORT_SHA,certified_forecast_receipt_blobs=CERTS,all_forecast_digest=digest(allf),target_forecasts=chosen,context_model_choices=choices,identity=identity,run_id=run_id,protocol=dict(action="FIXED_RESEARCH_DIAGNOSTIC",profile="COMPACT_TRIAL",mode="normal",allocation=CFG,pairs=2,worker_trials=4,model_choice_not_dispatch_authority=True,preexisting_executor_required=True),inner_executor_plan_digest=digest(inner_plan),global_action="NO_CHANGE",prospective_outcomes_observed=0,model_adoption="HOLD",**FLAGS)
def score_and_update(packet,report,state,plan,event,m):
    e=json.loads(raw(event));r=e["row"]
    need(plan["checkpoint_digest"]==digest(state) and plan["memory_head"]==state["head"] and plan["cycle"]==7 and plan["packet_digest"]==digest(packet) and plan["all_forecast_digest"]==digest(report["cycle7_forecast_candidates"]),"frozen_plan")
    need(e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and e["final_ci_certified"] is False and e["raw_audit_rederived"] is True and e["parent_head"]==state["head"] and e["frozen_plan_digest"]==digest(plan),"event_binding")
    need(r["cycle"]==7 and r["eligible_from"]==8 and r["source"]=="R48_PROSPECTIVE_SCOPED_TRIAL" and r["plan_digest"]==digest(plan) and r["profile"]=="COMPACT_TRIAL" and r["mode"]=="normal" and r["allocation"]==CFG and r["boot"]==plan["identity"]["boot"] and r["runner"]==plan["identity"]["runner"] and r["run_id"]==plan["run_id"],"scope")
    need(r["semantic_exact"] is True and r["resource_checks_passed"] is True and r["full_coverage"] is False and set(r["pairs"])=={"normal-1","normal-2"} and all(hexid(x) for x in (r["evidence_sha256"],e["inner_observation_sha256"],e["inner_audit_sha256"])),"raw_scope")
    rows=[z["row"] for z in packet["records"]]
    need(r["boot"] not in {z["boot"] for z in rows} and r["runner"] not in {z.get("runner") for z in rows} and r["run_id"] not in {z.get("run_id") for z in rows} and r["evidence_sha256"] not in {z["evidence_sha256"] for z in rows} and e["inner_observation_sha256"] not in {z["evidence_sha256"] for z in rows} and r["evidence_sha256"]!=e["inner_observation_sha256"],"duplicate")
    for y in r["pairs"].values():
        a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"raw_margin")
    pending=dict(row=r,admission="LOCAL_RAW_AUDITED_PENDING_FINAL",provenance_digest=digest(e))
    k=m.count(pending,"normal")
    target=plan["target_forecasts"]
    need(target==[p for p in report["cycle7_forecast_candidates"] if p["profile"]=="COMPACT_TRIAL" and p["mode"]=="normal"],"frozen_target")
    scores=[]
    for p in target:
        need(r["evidence_sha256"] not in p["training_ids"],"same_cycle_leak")
        loss=m.brier(p,k);scores.append(dict(view=p["view"],model=p["model"],observed_count=k,forecast_digest=digest(p),probability_of_observed_count=p["outcome_probabilities"][k],brier=str(loss),brier_decimal=round(float(loss),12)))
    forecasts=[];affected=0;retained=0
    for p in report["cycle7_forecast_candidates"]:
        v,model,profile,mode=(p[a] for a in ("view","model","profile","mode"))
        train=m.training(packet["records"],8,v,profile,mode)
        include=v=="ALL_RAW" and profile=="COMPACT_TRIAL" and mode=="normal"
        if include:train=train+[pending]
        f=dict(view=v,**m.predict(model,train,8,profile,mode,packet["demand"]))
        if include:
            need(f["training_count"]==p["training_count"]+1 and r["evidence_sha256"] in f["training_ids"],"future_append")
            affected+=1
        else:
            need({a:b for a,b in f.items() if a!="cycle"}=={a:b for a,b in p.items() if a!="cycle"},"noninterference")
            retained+=1
        forecasts.append(f)
    need(affected==4 and retained==44 and len(scores)==12,"single_observation")
    n=node(parent=state["head"],event_digest=digest(e),cycle=7,eligible_from=8,scope="PROSPECTIVE_MODEL_OBSERVATION",admission=e["admission"])
    nxt=dict(schema="r48-pending-checkpoint-v1",cycle=8,head=n["head"],prior_checkpoint=state,event=e,node=n,unique_runner_clusters=15,**FLAGS)
    future=dict(schema="r48-future-model-candidates-v1",cycle=8,memory_head=n["head"],checkpoint_digest=digest(nxt),prior_forecast_digest=plan["all_forecast_digest"],forecast_candidates=forecasts,eligible_pending_view="ALL_RAW_ONLY",pending_final_certificate=False,prospective_evaluation_clusters=1,model_adoption="HOLD_MORE_PROSPECTIVE_EVIDENCE_AND_INDEPENDENT_CI",global_action="NO_CHANGE",**FLAGS)
    return nxt,future,dict(status="R48_PROSPECTIVE_CYCLE7_SCORED",initial_memory_head=state["head"],new_memory_head=n["head"],event_digest=digest(e),frozen_plan_digest=digest(plan),actual_worker_trials=4,semantic_members=424,prospective_observation_clusters=1,prospective_scores=scores,observed_count=k,unique_runner_clusters=15,updated_forecasts=affected,retained_forecasts=retained,cycle7_executed=True,cycle8_executed=False,raw_inner_observation_used_once=True,forecast_adoption="HOLD",execution_policy_changed=False,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
