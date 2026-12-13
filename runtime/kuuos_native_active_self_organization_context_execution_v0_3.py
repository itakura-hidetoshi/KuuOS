"""R42 scoped diagnostic policy and future-only partial observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Local experiment selection is never production or full-coverage authority.
"""
import hashlib,json,math
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,performance_certified=False,native_whole_cycle_executed=False,active_now=False,future_only=True)
PROFILES=("R39_WIDE","COMPACT_TRIAL")
MODES=("normal","optimized")
RHOS=(0.,.25,.5)
def need(ok,label):
    if not ok:raise ValueError("R42-context:"+label)
def digest(x):
    return hashlib.sha256((json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()).hexdigest()
def base_plan(packet,c,m):
    rows=packet["rows"];demand=packet["demand"]
    need(len(rows)==4 and packet["root"]==c.ROOT,"historical_domain")
    b=c.plan(rows,2,m,demand)
    need(b["journal"]["head"]==packet["base_journal_head"]=="dce47eaa8f6389be2f55f031c185887887db6ec2f5bf2602b7494292893f8db4" and b["global_action"]=="NO_CHANGE" and b["global_performance_gate_observed"] is False,"base_journal")
    need(digest(b)==packet["base_plan_digest"],"base_plan")
    return b
def choose(contexts):
    groups={}
    for x in contexts:
        need(x["status"]=="MODEL_ONLY" and x["model_calibrated"] is False,"model_scope")
        k=(x["profile"],x["mode"]);groups.setdefault(k,[]).append(x)
    opts=[dict(action="NO_CHANGE",score=-math.log(.25),profile=None,mode=None,allocation=None)]
    need(set(groups)=={(p,m) for p in PROFILES for m in MODES},"coverage")
    for (p,m),g in sorted(groups.items()):
        need(len(g)==3 and {x["rho"] for x in g}==set(RHOS) and all(x["allocation"]==g[0]["allocation"] for x in g),"sensitivity")
        s=max(x["scores"]["REQUEST_MODE_DIAGNOSTIC"] for x in g)
        need(math.isfinite(s) and all(x["selected"] in ("REQUEST_MODE_DIAGNOSTIC","NO_CHANGE") for x in g),"score")
        opts.append(dict(action="REQUEST_MODE_DIAGNOSTIC",profile=p,mode=m,allocation=g[0]["allocation"],score=s))
    return opts,min(opts,key=lambda x:(x["score"],x["action"],x["profile"] or "",x["mode"] or ""))
def initial(packet,c,m):
    b=base_plan(packet,c,m)
    opts,sel=choose(b["contexts"])
    return dict(schema="r42-context-plan-v1",cycle=3,packet_digest=digest(packet),journal_head=b["journal"]["head"],contexts=b["contexts"],options=opts,selected=sel,global_action="NO_CHANGE",model_calibrated=False,**FLAGS)
def validate_scoped(packet,frozen,row):
    s=frozen["selected"]
    need(s["action"]=="REQUEST_MODE_DIAGNOSTIC" and row["profile"]==s["profile"] and row["mode"]==s["mode"] and row["allocation"]==s["allocation"],"selected_scope")
    need(row["cycle"]==3 and row["eligible_from"]==4 and row["source"]=="R42_ACTUAL_SCOPED_PARENT_TRIAL" and row["plan_digest"]==digest(frozen),"future_binding")
    need(row["boot"]==packet["current_identity"]["boot"] and row["runner"]==packet["current_identity"]["runner"] and row["boot"] not in {x["boot"] for x in packet["rows"]},"runner")
    h=row["evidence_sha256"];need(type(h) is str and len(h)==64 and all(x in "0123456789abcdef" for x in h) and h not in {x["evidence_sha256"] for x in packet["rows"]},"evidence_identity")
    need(row["semantic_exact"] is True and row["resource_checks_passed"] is True and row["full_coverage"] is False,"partial_only")
    pairs=row["pairs"];need(set(pairs)=={s["mode"]+"-1",s["mode"]+"-2"},"pair_scope")
    for y in pairs.values():
        a,b=y["baseline_cpu_usec"],y["candidate_cpu_usec"]
        need(type(a) is int and type(b) is int and 0<a<=180000000 and 0<b<=180000000 and y["pass_margin"] is (100*b<=95*a),"margin")
def complete(packet,frozen,row,c,m):
    need(initial(packet,c,m)==frozen,"frozen_plan")
    validate_scoped(packet,frozen,row)
    result=[];changed=[];retained=[]
    for old in frozen["contexts"]:
        key=(old["profile"],old["mode"])
        if key==(row["profile"],row["mode"]):
            v=c.context(packet["rows"]+[row],*key,old["rho"],m,old["allocation"])
            need(len(v["runner_pass_counts"])==len(old["runner_pass_counts"])+1 and v["runner_pass_counts"][:-1]==old["runner_pass_counts"],"scope_append")
            result.append(v);changed.append(dict(profile=key[0],mode=key[1],rho=old["rho"],before=old["belief"],after=v["belief"]))
        else:
            result.append(old);retained.append(dict(profile=key[0],mode=key[1],rho=old["rho"],digest=digest(old)))
    need(len(changed)==3 and len(retained)==9,"context_noninterference")
    node=dict(parent=frozen["journal_head"],row_digest=digest(row),eligible_from=4,scope="MODE_ONLY")
    opts,sel=choose(result)
    return dict(status="R42_SCOPED_FEEDBACK_COMPLETE",cycle=4,scoped_row=row,journal_extension=dict(node,head=digest(node)),prior_journal_head=frozen["journal_head"],contexts=result,updated_contexts=changed,retained_contexts=retained,options=opts,selected=sel,global_action="NO_CHANGE",global_performance_gate_observed=False,model_calibrated=False,full_coverage_observed=False,same_cycle_learning_applied=False,**FLAGS)
