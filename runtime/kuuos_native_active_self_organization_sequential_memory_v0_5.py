"""R44: causal successor of the audited R43 sibling union.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
One observation per new runner; local raw audit is not final CI certification.
"""
import hashlib,json
UNION="05fd2130f8ab05768b5448e0f1d7d47d89d000cc09b689167580badd3284e0b2"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
def need(ok,label):
    if not ok:raise ValueError("R44-memory:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def hexid(x):return type(x) is str and len(x)==64 and all(k in "0123456789abcdef" for k in x)
def initial(packet,base,r43,c):
    need(packet["root"]==ROOT and base["cycle"]==4 and base["union_head"]==UNION and base["unique_runner_clusters"]==7 and r43.checkpoint(packet,base["branches"],4,c)==base,"base_restore")
    return dict(schema="r44-sequential-checkpoint-v1",cycle=4,base_union=UNION,base_checkpoint_digest=digest(base),packet_digest=digest(packet),events=[],nodes=[],head=UNION,unique_runner_clusters=7,**FLAGS)
def project(packet,base,state,c,r42,m):
    need(state["base_union"]==UNION and state["packet_digest"]==digest(packet) and state["base_checkpoint_digest"]==digest(base),"projection_scope")
    views=[]
    for label,include in (("ALL_RAW_AUDITED_MODEL_EVIDENCE",True),("R42_FINAL_PASS_ONLY_NO_NEW_PENDING",False)):
        rows=packet["rows"]+[b["row"] for b in base["branches"] if include or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        if include:rows=rows+[e["row"] for e in state["events"]]
        contexts=[]
        for profile in c.PROFILES:
            allocation=dict(digest_mib=4,digest_entries=32,shared_mib=32,shared_entries=352) if profile=="R39_WIDE" else c.structure(packet["demand"]["peak_bytes"],packet["demand"]["peak_entries"])
            for mode in c.MODES:
                local=[row for row in rows if row["profile"]==profile and row.get("mode",mode)==mode]
                contexts.extend(c.context(local,profile,mode,rho,m,allocation) for rho in (0.,.25,.5))
        opts,selected=r42.choose(contexts)
        views.append(dict(view=label,observations=len(rows),contexts=contexts,options=opts,selected=selected,**FLAGS))
    keys=[(v["selected"]["action"],v["selected"]["profile"],v["selected"]["mode"],v["selected"]["allocation"]) for v in views]
    agrees=keys[0]==keys[1]
    selected=views[0]["selected"] if agrees else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    # R44 reuses the exact R42/R40 compact-normal diagnostic executor only.
    dispatchable=agrees and selected["action"]=="REQUEST_MODE_DIAGNOSTIC" and selected["profile"]=="COMPACT_TRIAL" and selected["mode"]=="normal" and selected["allocation"]==dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382)
    return dict(schema="r44-successor-plan-v1",cycle=state["cycle"],memory_head=state["head"],checkpoint_digest=digest(state),views=views,selected=selected,views_agree=agrees,diagnostic_dispatch_supported=dispatchable,global_action="NO_CHANGE",global_performance_gate_observed=False,model_calibrated=False,conditional_runner_independence_assumed_not_certified=True,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
def extend(packet,base,state,event,c,r42,m):
    plan=project(packet,base,state,c,r42,m);s=plan["selected"];row=event["row"]
    need(plan["diagnostic_dispatch_supported"] is True,"unsupported_selection")
    need(event["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and event["raw_audit_rederived"] is True and event["final_ci_certified"] is False and event["parent_head"]==state["head"] and event["frozen_plan_digest"]==digest(plan),"event_scope")
    need(row["source"]=="R44_CAUSAL_SCOPED_PARENT_TRIAL" and row["profile"]==s["profile"] and row["mode"]==s["mode"] and row["allocation"]==s["allocation"] and row["cycle"]==state["cycle"] and row["eligible_from"]==state["cycle"]+1 and row["plan_digest"]==digest(plan),"causal_scope")
    need(type(row["run_id"]) is int and row["run_id"]>0 and type(row["boot"]) is str and bool(row["boot"]) and type(row["runner"]) is str and bool(row["runner"]) and hexid(row["evidence_sha256"]) and hexid(event["inner_observation_sha256"]) and hexid(event["inner_audit_sha256"]),"identity")
    rows=packet["rows"]+[b["row"] for b in base["branches"]]+[e["row"] for e in state["events"]]
    hashes={x["evidence_sha256"] for x in rows}|{e["inner_observation_sha256"] for e in state["events"]}
    runs={b["certificate"]["run_id"] for b in base["branches"]}|{e["row"]["run_id"] for e in state["events"]}
    runners={b["row"]["runner"] for b in base["branches"]}|{e["row"]["runner"] for e in state["events"]}
    need(row["boot"] not in {x["boot"] for x in rows} and row["runner"] not in runners and row["run_id"] not in runs and row["evidence_sha256"] not in hashes and event["inner_observation_sha256"] not in hashes and row["evidence_sha256"]!=event["inner_observation_sha256"],"duplicate_runner_or_evidence")
    need(row["semantic_exact"] is True and row["resource_checks_passed"] is True and row["full_coverage"] is False and set(row["pairs"])=={s["mode"]+"-1",s["mode"]+"-2"},"partial_scope")
    for v in row["pairs"].values():
        a,b=v["baseline_cpu_usec"],v["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and v["pass_margin"] is (100*b<=95*a),"raw_margin")
    node=dict(parent=state["head"],event_digest=digest(event),cycle=row["cycle"],eligible_from=row["eligible_from"],scope="SEQUENTIAL_MODE_ONLY",admission=event["admission"])
    head=digest(node)
    return dict(state,cycle=row["eligible_from"],events=state["events"]+[event],nodes=state["nodes"]+[dict(node,head=head)],head=head,unique_runner_clusters=state["unique_runner_clusters"]+1)
def restore(packet,base,events,r43,c,r42,m,prior=None):
    need(type(events) is list,"events")
    state=initial(packet,base,r43,c)
    if prior is not None:
        need(len(prior["events"])<=len(events) and events[:len(prior["events"])]==prior["events"],"restore_prefix")
    for e in events:state=extend(packet,base,state,e,c,r42,m)
    if prior is not None:
        check=restore(packet,base,prior["events"],r43,c,r42,m)
        need(check==prior and state["nodes"][:len(prior["nodes"])]==prior["nodes"],"restore_integrity")
    return state
