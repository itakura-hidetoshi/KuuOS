"""R46: final-receipt-aware causal continuation from three R45 siblings.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
A failed final gate is evidence, not a successful certificate; no historical rewrite.
"""
import hashlib,json
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
JOIN45="c3c51ccf6d061aba9166c8c7a960d3e900ef7bedd2eadc871338e30a0761065e"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
# run -> event digest, R45 branch head, receipt blob, ZIP digest, scope, final pass
PINS={
49194833667:("86e33fca47676beb12c49c2eb76f2082b29434b0dbd314671664a477da9cfb8e","44768a07fcd63dde8c1d73a17d0bb46b3feac5ed52e3fe4fb58a2f7c20208a57","6e3cefeeff7dc2b64035e17e6f40238ac4624cd8","b1a1bb09a6bc8a0a9858365919d0ed4db3be02d1b2f8a440e66d941bf55b3a7f","FINAL_SANDBOX_PASS",True),
49202625889:("4ed73b086f1185301c9039e2caea73f29ceb7c52860b6f69fd21ca6c7c8e6283","92e7b8debededb2aea636b737f88331e3c46eb93a7269ff32c04d345b502d35a","31d200d3188da3ebfc25d99324327298bc2e3a92","df24167541e67bd58352ce187f7606bdeff0747f9745a2f5b9c510ee51bdbdb6","FINAL_GATE_FAILED_RAW_REAUDITED",False),
49204042665:("c4d780492feaae20572f6176686fb3743758ea68c78aefceb145c8e1395e7b23","fd7c680e11aa44f1425af985d1b3f3733112d5e2c8503990b772bc35db395516","918b63ffe38c03a2bafa1331d4aa894f20c11cdb","3e1d80be278d3cb38b80b5a560baf7760fe75b5272af8f53cdc0da326091e6ec","FINAL_INDEPENDENT_PASS",True)}
def need(ok,label):
    if not ok:raise ValueError("R46-memory:"+label)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def digest(x):return hashlib.sha256(raw(x)).hexdigest()
def snapshot(x):return json.loads(raw(x))
def key(s):return (s["action"],s["profile"],s["mode"],s["allocation"])
def hexid(x):return type(x) is str and len(x)==64 and all(v in "0123456789abcdef" for v in x)
def node(**kw):return dict(kw,head=digest(kw))
def historical_rows(packet,base,entries44):return packet["rows"]+[b["row"] for b in base["branches"]]+[b["event"]["row"] for b in entries44]
def join_siblings(packet,base,entries44,entries45,u,k,r43,c,r42,m):
    prior=u.restore(packet,base,entries44,[],k,r43,c,r42,m)
    need(packet["root"]==ROOT and prior["head"]==JOIN45 and prior["cycle"]==5 and prior["unique_runner_clusters"]==9,"R45_parent")
    need(len(entries45)==3 and {b["event"]["row"]["run_id"] for b in entries45}==set(PINS),"sibling_domain")
    entries45=sorted(snapshot(entries45),key=lambda b:b["event"]["row"]["run_id"])
    annotations=[]
    plan=u.project(packet,base,prior,c,r42,m)
    for b in entries45:
        e=b["event"];r=e["row"];run=r["run_id"];ev,head,rb,z,st,ok=PINS[run]
        cert=dict(run_id=run,event_digest=ev,branch_head=head,receipt_blob=rb,zip_sha256=z,status=st,final_ci_certified=ok,raw_oracle_reaudited=True)
        need(b["receipt"]==cert and digest(e)==ev and e["final_ci_certified"] is False and e["parent_head"]==prior["head"] and e["frozen_plan_digest"]==digest(plan) and r["cycle"]==5 and r["eligible_from"]==6,"receipt_binding")
        branch=u.restore(packet,base,entries44,[e],k,r43,c,r42,m,prior)
        need(branch["head"]==head and branch["cycle"]==6,"R45_branch_restore")
        annotations.append(node(parent=head,event_digest=ev,receipt_digest=digest(cert),eligible_from=6,scope="FINAL_RECEIPT_STATUS_ONLY",final_ci_certified=ok))
    events=[b["event"] for b in entries44]+[b["event"] for b in entries45]
    rows=historical_rows(packet,base,entries44)+[b["event"]["row"] for b in entries45]
    u.unique(rows,events,base)
    need(len(rows)==12 and [b["receipt"]["final_ci_certified"] for b in entries45]==[True,False,True],"observation_qualification")
    join=node(parents=[a["head"] for a in annotations],prior_head=prior["head"],cycle=6,scope="SIBLING_JOIN_WITH_FINAL_STATUS",event_digests=[digest(b["event"]) for b in entries45])
    return dict(schema="r46-causal-checkpoint-v1",cycle=6,packet_digest=digest(packet),base_checkpoint_digest=digest(base),prior_r45_checkpoint=prior,entries45=entries45,receipt_nodes=annotations,join_node=join,events=[],nodes=[],head=join["head"],unique_runner_clusters=12,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",**FLAGS)
def project(packet,base,state,c,r42,m):
    need(state["packet_digest"]==digest(packet) and state["base_checkpoint_digest"]==digest(base),"projection_scope")
    views=[]
    for label,strict,raw in (("ALL_RAW_AUDITED_MODEL_EVIDENCE",False,True),("R45_FINAL_PASS_ONLY_INHERITED_RAW",False,False),("INHERITED_STRICT_AND_R45_FINAL_PASS_ONLY",True,False)):
        rows=packet["rows"]+[b["row"] for b in base["branches"] if not strict or b["certificate"]["state"]!="OBSERVED_MAIN_GATE_FAILED"]
        rows += [b["event"]["row"] for b in state["prior_r45_checkpoint"]["entries"]]
        rows += [b["event"]["row"] for b in state["entries45"] if raw or b["receipt"]["final_ci_certified"]]
        if raw:rows += [e["row"] for e in state["events"]]
        need(all(r["eligible_from"]<=state["cycle"] for r in rows),"future_leak")
        contexts=[]
        for profile in c.PROFILES:
            cfg=dict(digest_mib=4,digest_entries=32,shared_mib=32,shared_entries=352) if profile=="R39_WIDE" else c.structure(packet["demand"]["peak_bytes"],packet["demand"]["peak_entries"])
            for mode in c.MODES:
                local=[r for r in rows if r["profile"]==profile and r.get("mode",mode)==mode]
                contexts.extend(c.context(local,profile,mode,rho,m,cfg) for rho in (0.,.25,.5))
        opts,sel=r42.choose(contexts)
        views.append(dict(view=label,observations=len(rows),contexts=contexts,options=opts,selected=sel,**FLAGS))
    agree=all(key(v["selected"])==key(views[0]["selected"]) for v in views)
    sel=views[0]["selected"] if agree else dict(action="HOLD_VIEW_DISAGREEMENT",profile=None,mode=None,allocation=None,score=None)
    support=agree and key(sel)==("REQUEST_MODE_DIAGNOSTIC","COMPACT_TRIAL","normal",dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382))
    return dict(schema="r46-successor-plan-v1",cycle=state["cycle"],memory_head=state["head"],checkpoint_digest=digest(state),views=views,selected=sel,views_agree=agree,diagnostic_dispatch_supported=support,global_action="NO_CHANGE",global_performance_gate_observed=False,model_calibrated=False,conditional_runner_independence_assumed_not_certified=True,full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**FLAGS)
def extend_causal(packet,base,state,event,u,c,r42,m):
    plan=project(packet,base,state,c,r42,m);s=plan["selected"];e=snapshot(event);r=e["row"]
    need(plan["diagnostic_dispatch_supported"] is True,"unsupported_executor")
    need(e["admission"]=="LOCAL_RAW_AUDITED_PENDING_FINAL" and e["raw_audit_rederived"] is True and e["final_ci_certified"] is False and e["parent_head"]==state["head"] and e["frozen_plan_digest"]==digest(plan),"event_binding")
    need(r["source"]=="R46_CAUSAL_SCOPED_PARENT_TRIAL" and r["cycle"]==state["cycle"] and r["eligible_from"]==state["cycle"]+1 and r["plan_digest"]==digest(plan) and (r["profile"],r["mode"],r["allocation"])==(s["profile"],s["mode"],s["allocation"]),"causal_scope")
    need(type(r["run_id"]) is int and r["run_id"]>0 and type(r["boot"]) is str and bool(r["boot"]) and type(r["runner"]) is str and bool(r["runner"]) and all(hexid(v) for v in (r["evidence_sha256"],e["inner_observation_sha256"],e["inner_audit_sha256"])),"identity")
    need(r["semantic_exact"] is True and r["resource_checks_passed"] is True and r["full_coverage"] is False and set(r["pairs"])=={s["mode"]+"-1",s["mode"]+"-2"},"partial_scope")
    for y in r["pairs"].values():
        a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"raw_margin")
    entries44=state["prior_r45_checkpoint"]["entries"]
    events=[b["event"] for b in entries44]+[b["event"] for b in state["entries45"]]+state["events"]+[e]
    rows=packet["rows"]+[b["row"] for b in base["branches"]]+[v["row"] for v in events]
    u.unique(rows,events,base)
    n=node(parent=state["head"],event_digest=digest(e),cycle=r["cycle"],eligible_from=r["eligible_from"],scope="SEQUENTIAL_MODE_ONLY",admission=e["admission"])
    return dict(state,cycle=r["eligible_from"],events=state["events"]+[e],nodes=state["nodes"]+[n],head=n["head"],unique_runner_clusters=len(rows))
def restore(packet,base,entries44,entries45,events,u,k,r43,c,r42,m,prior=None):
    state=join_siblings(packet,base,entries44,entries45,u,k,r43,c,r42,m)
    if prior is not None:
        need(prior["entries45"]==state["entries45"] and prior["prior_r45_checkpoint"]==state["prior_r45_checkpoint"] and events[:len(prior["events"])]==prior["events"],"append_only_prefix")
        need(restore(packet,base,entries44,entries45,prior["events"],u,k,r43,c,r42,m)==prior,"restore_integrity")
    for e in events:state=extend_causal(packet,base,state,e,u,c,r42,m)
    return state
