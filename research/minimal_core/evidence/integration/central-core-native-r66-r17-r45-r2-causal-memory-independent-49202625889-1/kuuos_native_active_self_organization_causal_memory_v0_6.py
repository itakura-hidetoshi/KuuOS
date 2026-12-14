"""R45 R1: certified R44 sibling join and causal continuation, research only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Historical events are immutable; certificate nodes are distinct from observations.
"""
import hashlib,json
UNION="05fd2130f8ab05768b5448e0f1d7d47d89d000cc09b689167580badd3284e0b2"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
# run -> (event digest, branch head, final receipt blob, ZIP SHA256, final status)
PINS={
49189203166:("437f10871997d394b37f15ae036f27165860dfdfc7ee8b18df9a1b537ba27158","c4d7ded80c34ef74ae2c7abf872a338cb5f38be0a7a66d2d0c930ae8713df398","ee9d69c790db528c27f74cad2028f0c60ac8db81","50d2043bb453b4186975f17b6b82db3c489a6ab77f948876d9fd907d96ba97db","R44_SEQUENTIAL_MEMORY_SANDBOX_PASS"),
49190619479:("22e14205fd5e1532a125faf1808e8788da940044e7373784ddc7f9f491b38543","17bdbfc86e7c5b0d7e2c38d656477e2a1b1653c7cd89823d534107fa96a93bc2","61169fc9f3f21389d1db78424cd7b2ac347df059","2e1e5f7b5f2526785ed7395040351994a8eec1f9292221ed2861eb98bd6c2fe8","R44_SEQUENTIAL_MEMORY_INDEPENDENT_PASS")}
def need(ok,label):
    if not ok:raise ValueError("R45-memory:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def hexid(x):return type(x) is str and len(x)==64 and all(k in "0123456789abcdef" for k in x)
def key(s):return (s["action"],s["profile"],s["mode"],s["allocation"])
def snapshot(x):return json.loads(raw(x))
def base_rows(packet,base):return packet["rows"]+[b["row"] for b in base["branches"]]
def bind_certificate(packet,base,entry,k,r43,c,r42,m):
    e=entry["event"];cert=entry["certificate"];r=e["row"];run=r["run_id"]
    need(run in PINS,"unknown_historical_run")
    event,head,rb,z,st=PINS[run]
    need(digest(e)==event and cert==dict(run_id=run,event_digest=event,branch_head=head,receipt_blob=rb,zip_sha256=z,status=st,raw_oracle_reaudited=True),"fixed_certificate_binding")
    old=k.restore(packet,base,[e],r43,c,r42,m)
    need(old["head"]==head and e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and e["final_ci_certified"] is False and e["parent_head"]==UNION,"historical_event")
    node=dict(parent=head,event_digest=event,certificate_digest=digest(cert),eligible_from=5,scope="OBSERVATION_FINAL_RECEIPT_ONLY")
    return dict(node,head=digest(node))
def unique(rows,events,base):
    need(len({x["boot"] for x in rows})==len(rows) and len({x["evidence_sha256"] for x in rows})==len(rows),"duplicate_boot_or_evidence")
    named=[x["runner"] for x in rows if x.get("runner") is not None]
    need(len(named)==len(set(named)),"duplicate_known_runner")
    runs=[b["certificate"]["run_id"] for b in base["branches"]]+[x["row"]["run_id"] for x in events]
    need(len(runs)==len(set(runs)),"duplicate_run")
    outer={x["evidence_sha256"] for x in rows};inner=[x["inner_observation_sha256"] for x in events]
    need(len(inner)==len(set(inner)) and not outer.intersection(inner),"duplicate_inner_evidence")
def join_siblings(packet,base,entries,k,r43,c,r42,m):
    need(packet["root"]==ROOT and len(entries)==2 and {e["event"]["row"]["run_id"] for e in entries}==set(PINS),"join_scope")
    entries=sorted(snapshot(entries),key=lambda e:e["event"]["row"]["run_id"])
    nodes=[bind_certificate(packet,base,e,k,r43,c,r42,m) for e in entries]
    events=[e["event"] for e in entries]
    rows=base_rows(packet,base)+[e["row"] for e in events]
    unique(rows,events,base)
    need(len(rows)==9 and len({e["frozen_plan_digest"] for e in events})==1,"siblings")
    node=dict(parents=[n["head"] for n in nodes],base_union=UNION,cycle=5,scope="CERTIFIED_SIBLING_JOIN",event_digests=[digest(e) for e in events])
    return dict(schema="r45-causal-checkpoint-v1",cycle=5,base_union=UNION,packet_digest=digest(packet),base_checkpoint_digest=digest(base),entries=entries,certificate_nodes=nodes,join_node=dict(node,head=digest(node)),events=[],nodes=[],head=digest(node),unique_runner_clusters=len(rows),cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",**FLAGS)
def project(packet,base,state,c,r42,m):
    need(state["packet_digest"]==digest(packet) and state["base_checkpoint_digest"]==digest(base),"projection_scope")
    views=[]
    for label,all_raw in (("ALL_RAW_AUDITED_MODEL_EVIDENCE",True),("FINAL_PASS_ONLY_NO_NEW_PENDING",False)):
        rows=packet["rows"]+[b["row"] for b in base["branches"] if all_raw or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        rows += [e["event"]["row"] for e in state["entries"]]
        if all_raw:rows += [e["row"] for e in state["events"]]
        need(all(x["eligible_from"]<=state["cycle"] for x in rows),"future_leak")
        contexts=[]
        for profile in c.PROFILES:
            cfg=dict(digest_mib=4,digest_entries=32,shared_mib=32,shared_entries=352) if profile=="R39_WIDE" else c.structure(packet["demand"]["peak_bytes"],packet["demand"]["peak_entries"])
            for mode in c.MODES:
                local=[r for r in rows if r["profile"]==profile and r.get("mode",mode)==mode]
                contexts.extend(c.context(local,profile,mode,rho,m,cfg) for rho in (0.,.25,.5))
        opts,sel=r42.choose(contexts)
        views.append(dict(view=label,observations=len(rows),contexts=contexts,options=opts,selected=sel,**FLAGS))
    agree=key(views[0]["selected"])==key(views[1]["selected"])
    sel=views[0]["selected"] if agree else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    supported=agree and key(sel)==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382))
    return dict(schema="r45-successor-plan-v1",cycle=state["cycle"],memory_head=state["head"],checkpoint_digest=digest(state),views=views,selected=sel,views_agree=agree,diagnostic_dispatch_supported=supported,global_action="NO_CHANGE",global_performance_gate_observed=False,model_calibrated=False,conditional_runner_independence_assumed_not_certified=True,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
def extend_causal(packet,base,state,event,c,r42,m):
    plan=project(packet,base,state,c,r42,m);s=plan["selected"];e=snapshot(event);row=e["row"]
    need(plan["diagnostic_dispatch_supported"] is True,"unsupported_selection")
    need(e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and e["raw_audit_rederived"] is True and e["final_ci_certified"] is False and e["parent_head"]==state["head"] and e["frozen_plan_digest"]==digest(plan),"event_binding")
    need(row["source"]=="R45_CAUSAL_SCOPED_PARENT_TRIAL" and row["cycle"]==state["cycle"] and row["eligible_from"]==state["cycle"]+1 and row["plan_digest"]==digest(plan) and (row["profile"],row["mode"],row["allocation"])==(s["profile"],s["mode"],s["allocation"]),"causal_scope")
    need(type(row["run_id"]) is int and row["run_id"]>0 and type(row["boot"]) is str and bool(row["boot"]) and type(row["runner"]) is str and bool(row["runner"]) and all(hexid(x) for x in (row["evidence_sha256"],e["inner_observation_sha256"],e["inner_audit_sha256"])),"identity")
    need(row["semantic_exact"] is True and row["resource_checks_passed"] is True and row["full_coverage"] is False and set(row["pairs"])=={s["mode"]+"-1",s["mode"]+"-2"},"partial_scope")
    for y in row["pairs"].values():
        a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"raw_margin")
    events=[b["event"] for b in state["entries"]]+state["events"]+[e]
    rows=base_rows(packet,base)+[v["row"] for v in events];unique(rows,events,base)
    node=dict(parent=state["head"],event_digest=digest(e),cycle=row["cycle"],eligible_from=row["eligible_from"],scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
    return dict(state,cycle=row["eligible_from"],events=state["events"]+[e],nodes=state["nodes"]+[dict(node,head=digest(node))],head=digest(node),unique_runner_clusters=len(rows))
def restore(packet,base,entries,events,k,r43,c,r42,m,prior=None):
    state=join_siblings(packet,base,entries,k,r43,c,r42,m)
    if prior is not None:
        need(prior["entries"]==state["entries"] and events[:len(prior["events"])]==prior["events"],"append_only_prefix")
        need(restore(packet,base,entries,prior["events"],k,r43,c,r42,m)==prior,"restore_integrity")
    for e in events:state=extend_causal(packet,base,state,e,c,r42,m)
    return state
