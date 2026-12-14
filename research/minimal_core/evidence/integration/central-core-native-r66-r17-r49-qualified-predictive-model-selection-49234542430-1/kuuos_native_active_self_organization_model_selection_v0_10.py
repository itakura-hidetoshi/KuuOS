"""R49: qualified prospective sibling join and shadow model/structure comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
All model rankings are conditional preferences; no calibration, adoption or dispatch authority.
"""
import hashlib,json,math
from fractions import Fraction as Q
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
PARENT="1c747ade6746ace12bf62c46a2cd00b4b39885305b01ac99caf6d8949ca7317a"
PINS=(
(49220014765,"0206f2b5802916afd4834426898c6d673af7a20ddc815c0453c72cd3832a29f9","32b566adbe1f5fa47002c6090787b62fb11f7eff3ed17b51fd445521acb39a52","75ea39ca52584d5da77914b86284a5fde08a9e3b","FINAL_PASS",True),
(49221836292,"e43df1f7ad3599aeb44eea5748d7c1ce6752d0814df4a10d0754b9b5b8e0508e","247dff2883b5fed753e7a136c0791411a0ffe983482c1a28a45246d5ece7be59","7f2e8ff8938260381c00af38f95f5c513c3211e8","R48_FINAL_GATE_FAILED_RAW_REAUDITED",False),
(49223224143,"2dba4abb1d1cf81ac39a0cdbf8eda6628906a8652fafd0de551ae5445cbacaf7","f73556a4f5235ea49851450e1651d40e3d8afbf78d94976b7939c3e14be8c508","bb8b75c7fd57a515b53ae1bc15ef02dd4fb2f48b","FINAL_PASS",True))
VIEWS=("ALL_RAW","R48_FINAL_PASS_INHERITED_RAW","R45_R48_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
OLD_VIEWS=("ALL_RAW","ALL_RAW","R45_FINAL_PASS_INHERITED_RAW","INHERITED_STRICT")
BANNED=((),("R48_FINAL_GATE_FAILED_RAW_REAUDITED",),("R48_FINAL_GATE_FAILED_RAW_REAUDITED","R45_FINAL_GATE_FAILED_RAW_REAUDITED"),("R48_FINAL_GATE_FAILED_RAW_REAUDITED","R45_FINAL_GATE_FAILED_RAW_REAUDITED","R42_FINAL_GATE_FAILED"))
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True,model_calibrated=False)
def need(ok,label):
    if not ok:raise ValueError("R49-memory:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def node(**x):return dict(x,head=digest(x))
def admitted(rs,v):
    need(v in VIEWS,"view")
    return [z for z in rs if z["admission"] not in BANNED[VIEWS.index(v)]]
def local(rs,v,profile,mode,m):
    return [z for z in m.canonical(admitted(rs,v)) if m.local(z,profile,mode) and z["row"]["cycle"]<8 and z["row"]["eligible_from"]<=8]
def join(inp,m):
    p=inp["packet"];previous=inp["prior_checkpoint"];r47=inp["report"]
    m.valid(p["records"])
    need(p["root"]==ROOT and p["next_cycle"]==7 and previous["head"]==PARENT and previous["cycle"]==7 and previous["unique_runner_clusters"]==14 and previous["packet_digest"]==digest(p)==r47["packet_digest"],"parent")
    need(len(inp["branches"])==3 and sorted(b["event"]["row"]["run_id"] for b in inp["branches"])==[z[0] for z in PINS],"branch_domain")
    bs=sorted(inp["branches"],key=lambda b:b["event"]["row"]["run_id"]);rs=list(p["records"]);ns=[];summaries=[]
    target=[f for f in r47["cycle7_forecast_candidates"] if (f["profile"],f["mode"])==("COMPACT_TRIAL","normal")]
    need(len(target)==12,"target")
    for b,(run,ev,bh,rb,status,ok) in zip(bs,PINS,strict=True):
        e,cert,s=b["event"],b["receipt"],b["summary"];r=e["row"]
        need(digest(e)==ev and e["parent_head"]==PARENT and e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and e["final_ci_certified"] is False and e["raw_audit_rederived"] is True and r["cycle"]==7 and r["eligible_from"]==8 and r["source"]=="R48_PROSPECTIVE_SCOPED_TRIAL","event")
        need(cert==dict(run_id=run,event_digest=ev,branch_head=bh,final_receipt_blob=rb,admission=status,final_ci_certified=ok),"certificate")
        need(node(parent=PARENT,event_digest=ev,cycle=7,eligible_from=8,scope="PROSPECTIVE_MODEL_OBSERVATION",admission=e["admission"])["head"]==bh,"branch_head")
        need(s["run_id"]==run and s["event_digest"]==ev and s["next_head"]==bh and s["initial_head"]==PARENT and s["forecast_digest"]==digest(r47["cycle7_forecast_candidates"]) and s["target_forecast_digest"]==digest(target) and s["frozen_plan_digest"]==e["frozen_plan_digest"]==r["plan_digest"] and s["observation_sha256"]==r["evidence_sha256"] and s["inner_observation_sha256"]==e["inner_observation_sha256"] and s["pairs"]==r["pairs"] and s["boot"]==r["boot"] and s["runner"]==r["runner"],"raw_binding")
        need(r["profile"]=="COMPACT_TRIAL" and r["mode"]=="normal" and r["semantic_exact"] is True and r["resource_checks_passed"] is True and r["full_coverage"] is False and set(r["pairs"])=={"normal-1","normal-2"},"scope")
        for y in r["pairs"].values():
            a,c=y["baseline_cpu_usec"],y["candidate_cpu_usec"];need(type(a) is int and type(c) is int and 0<a<=180000000 and 0<c<=180000000 and y["pass_margin"] is (100*c<=95*a),"margin")
        k=m.count(dict(row=r),"normal");need(k==s["observed_count"],"count")
        scores=[]
        for f in target:
            loss=m.brier(f,k)
            scores.append(dict(view=f["view"],model=f["model"],observed_count=k,forecast_digest=digest(f),probability_of_observed_count=f["outcome_probabilities"][k],brier=str(loss),brier_decimal=round(float(loss),12)))
        need(s["scores"]==scores,"prospective_scores_exact")
        rs.append(dict(row=r,admission=status,provenance_digest=digest(dict(event=e,receipt=cert))))
        ns.append(node(parent=bh,event_digest=ev,receipt_digest=digest(cert),eligible_from=8,scope="FINAL_RECEIPT_STATUS_ONLY",final_ci_certified=ok))
        summaries.append(s)
    rows=[z["row"] for z in rs];names=[r["runner"] for r in rows if r.get("runner") is not None]
    need(len(rows)==len({r["boot"] for r in rows})==len({r["evidence_sha256"] for r in rows})==17 and len(set(names))==len(names) and len({s["inner_observation_sha256"] for s in summaries})==3,"unique")
    need([s["observed_count"] for s in summaries]==[0,1,0] and [len(admitted(rs,v)) for v in VIEWS]==[17,16,15,14],"admission_counts")
    rs=m.canonical(rs);j=node(parents=[n["head"] for n in ns],prior_head=PARENT,cycle=8,scope="PROSPECTIVE_SIBLING_JOIN_WITH_FINAL_STATUS",records_digest=digest(rs))
    return dict(schema="r49-qualified-checkpoint-v1",cycle=8,head=j["head"],join_node=j,receipt_nodes=ns,prior_checkpoint_digest=digest(previous),prior_packet_digest=digest(p),records=rs,branches=bs,unique_runner_clusters=17,**FLAGS)
def compare(inp,m):
    s=join(inp,m);p=inp["packet"];rs=s["records"];r47=inp["report"]
    summaries=[b["summary"] for b in s["branches"]];forecast=[];scores=[];rank=[]
    for v,oldv in zip(VIEWS,OLD_VIEWS,strict=True):
        for model in m.MODELS:
            retro=next(x for x in r47["scores"] if x["view"]==oldv and x["model"]==model)
            a=[Q(next(t["brier"] for t in b["scores"] if t["view"]==oldv and t["model"]==model)) for b in summaries]
            cert=(a[0]+a[2])/2;allraw=sum(a,Q())/3
            scores.append(dict(view=v,model=model,prior_training_view=oldv,retrospective_mean_brier=retro["mean_brier_all"],retrospective_final_target_mean_brier=retro["mean_brier_final_pass"],prospective_final_clusters=2,prospective_raw_clusters=3,prospective_final_mean_brier=str(cert),prospective_all_raw_mean_brier=str(allraw)))
            for profile in m.PROFILES:
                for mode in m.MODES:
                    tr=local(rs,v,profile,mode,m)
                    forecast.append(dict(view=v,**m.predict(model,tr,8,profile,mode,p["demand"])))
    need(len(forecast)==64 and len(scores)==16,"forecast_coverage")
    metrics=("retrospective_mean_brier","retrospective_final_target_mean_brier","prospective_final_mean_brier","prospective_all_raw_mean_brier")
    for model in m.MODELS:
        dominates=[]
        for other in m.MODELS:
            if other==model:continue
            comparisons=[Q(a[k])<Q(b[k]) for v in VIEWS for a,b in [(next(t for t in scores if t["view"]==v and t["model"]==model),next(t for t in scores if t["view"]==v and t["model"]==other))] for k in metrics]
            if all(comparisons):dominates.append(other)
        rank.append(dict(model=model,strictly_dominates_all_observed_score_views=dominates))
    winners=[r["model"] for r in rank if len(r["strictly_dominates_all_observed_score_views"])==len(m.MODELS)-1]
    shadow=winners[0] if len(winners)==1 else None
    # Compare candidate structure and mode jointly, using worst-case EFE across
    # qualification views and the rho variants within the inherited family.
    families=[]
    for family,models in (("INHERITED_ROBUST",m.MODELS[:3]),("DIRICHLET_SHADOW",(m.MODELS[3],))):
        options=[dict(action="NO_CHANGE",profile=None,mode=None,allocation=None,worst_efe=round(-math.log(.25),12),training_counts=[],new_structure_observed=False)]
        for profile in m.PROFILES:
            for mode in m.MODES:
                f=[t for t in forecast if t["model"] in models and t["profile"]==profile and t["mode"]==mode]
                need(len(f)==4*len(models) and all(t["allocation"]==f[0]["allocation"] for t in f),"family_scope")
                options.append(dict(action="REQUEST_MODE_DIAGNOSTIC",profile=profile,mode=mode,allocation=f[0]["allocation"],worst_efe=max(t["diagnostic_efe"] for t in f),training_counts=[t["training_count"] for t in f],new_structure_observed=False))
        ordered=sorted(options,key=lambda t:(t["worst_efe"],t["action"],t["profile"] or "",t["mode"] or ""))
        gap=ordered[1]["worst_efe"]-ordered[0]["worst_efe"]
        families.append(dict(family=family,options=options,selected=ordered[0] if gap>1e-12 else None,ranking_gap=round(gap,12),scope="CONDITIONAL_MODEL_PREFERENCE_ONLY"))
    def key(t):return None if t is None else (t["action"],t["profile"],t["mode"],t["allocation"])
    agree=key(families[0]["selected"])==key(families[1]["selected"]) and families[0]["selected"] is not None
    return s,dict(schema="r49-qualified-predictive-comparison-v1",status="R49_QUALIFIED_SHADOW_MODEL_COMPARISON",cycle=8,memory_head=s["head"],checkpoint_digest=digest(s),view_cluster_counts={v:len(admitted(rs,v)) for v in VIEWS},scores=scores,model_dominance=rank,shadow_candidate=shadow,shadow_candidate_basis="OBSERVED_STRICT_SCORE_DOMINANCE_NOT_CALIBRATION",cycle8_forecasts=forecast,structure_mode_families=families,model_preferences_agree=agree,model_adoption="HOLD_MORE_PROSPECTIVE_WAVES_AND_INDEPENDENT_CI",dispatch_decision="HOLD_RESEARCH_ONLY" if agree else "HOLD_MODEL_PREFERENCE_DISAGREEMENT",global_action="NO_CHANGE",execution_policy_changed=False,cycle8_executed=False,prospective_final_clusters=2,prospective_raw_clusters=3,prospective_waves=1,new_native_worker_trials=0,new_structure_executed=False,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
