"""R78 R2 resource-aware finite-context memory, one-step predictive search.
R2 repairs zero-count serialization only; the R1 search rule is unchanged.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The beta-binomial rule is a heuristic, not a calibrated generative model.
Unqueried witnesses and undefined support remain distinct from impossibility.
"""
from fractions import Fraction as F
from collections import Counter
def ck(x,s):
    if not x:raise ValueError("R78:"+s)
def mask(s,t):
    return sum(1<<j for j,(a,b) in enumerate(zip(s,t,strict=True)) if a!=b)
def prob(stats,g):
    h,f=stats.get(g,(0,0));return F(h+1,h+f+2)
def next_probe(pool,t,stats,ratio):
    if not pool:return None,None
    # Reverse acquisition order is the deterministic tie break.
    s=max(enumerate(pool),key=lambda x:(prob(stats,mask(x[1],t)),x[0]))[1]
    p=prob(stats,mask(s,t))
    return (s,p) if p*ratio>1 else (None,p)
def keys(xs):return [list(map(str,x)) for x in xs]
def run(order,mode,ratio,probe,acquire):
    ck(mode in ("ADAPTIVE","EARLY_ARCHIVE","LAST","ACQUIRE_ONLY"),"mode")
    ck(ratio>0 and len(order)==len(set(order)),"context order")
    memory=[];stats={};journal=[];cnt=Counter(dict.fromkeys(("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes"),0))
    for t in order:
        ck(t not in memory,"target leakage")
        before=len(memory)
        pool=memory[:] if mode in ("ADAPTIVE","EARLY_ARCHIVE") else memory[-1:] if mode=="LAST" else []
        attempts=[];selected=None;reason="EMPTY" if not memory else "ACQUIRE_ONLY" if mode=="ACQUIRE_ONLY" else "EXHAUSTED"
        stop_prob=None
        while pool:
            if mode=="ADAPTIVE":
                s,p=next_probe(pool,t,stats,ratio)
                if s is None:
                    reason="COST_STOP";stop_prob=str(p);break
            else:s,p=pool[-1],None
            ck(s in memory and s!=t,"admitted source")
            g=mask(s,t);ck(g>0,"different context")
            pre=stats.get(g,(0,0));state,detail=probe(s,t)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"probe result")
            hit=state=="BOTH_PRESERVED"
            post=(pre[0]+int(hit),pre[1]+int(not hit))
            stats[g]=post
            attempts.append(dict(source=list(map(str,s)),group=g,predicted=None if p is None else str(p),
                 before=list(pre),after=list(post),result=state,detail=detail))
            cnt["probes"]+=1;cnt["undefined_probes"]+=int(state=="NO_DATA")
            pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        # Certificate/target witness may be used only after the search decision.
        ob=acquire(t,selected)
        hit=selected is not None
        if not hit:memory.append(t)
        cnt.update({"events":1,"reused":int(hit),"acquired":int(not hit),
            "cost_stops":int(reason=="COST_STOP"),"unsearched_retained":before-len(attempts),
            "obstructed_target":int(ob>0),"obstructed_reuse":int(ob>0 and hit)})
        journal.append(dict(target=list(map(str,t)),memory_before=before,probes=attempts,
            decision=reason,stop_prediction=stop_prob,selected=list(map(str,selected if hit else t)),
            memory_after=len(memory),target_obstruction=str(ob),execution_permission=False))
    ck(len(memory)==cnt["acquired"] and cnt["events"]==len(order)==cnt["reused"]+cnt["acquired"],"memory conservation")
    ck(cnt["probes"]==sum(sum(x) for x in stats.values())==sum(len(j["probes"]) for j in journal),"posterior and journal probe conservation")
    ck(cnt["undefined_probes"]==sum(p["result"]=="NO_DATA" for j in journal for p in j["probes"]),"undefined probe conservation")
    return dict(mode=mode,ratio=str(ratio) if mode=="ADAPTIVE" else None,counts=dict(cnt),
        acquired=keys(memory),posterior={str(g):list(v) for g,v in sorted(stats.items())},journal=journal)
def selftest():
    a,b,t=(F(0),F(0),F(0)),(F(1),F(0),F(0)),(F(1),F(1),F(0))
    ck(next_probe([a,b],t,{},F(2))==(None,F(1,2)),"tie stops")
    ck(next_probe([a,b],t,{},F(3))==(b,F(1,2)),"recency")
    ck(next_probe([a,b],t,{mask(a,t):(3,0)},F(2))==(a,F(4,5)),"history adaptation")
    ck(next_probe([a,b],t,{mask(a,t):(0,3),mask(b,t):(0,3)},F(4))==(None,F(1,5)),"negative history stop")
    # Synthetic undefined query stays visible; it grants no authority.
    q=run([a,b],"ADAPTIVE",F(4),lambda s,t:("NO_DATA",["unseen"]),lambda t,s:F(0))
    ck(q["counts"]["undefined_probes"]==1 and q["counts"]["acquired"]==2 and q["journal"][1]["probes"][0]["detail"]==["unseen"],"missing support")
    def forbidden(s,t):raise ValueError("unexpected probe")
    for mode,ratio in (("ACQUIRE_ONLY",F(1)),("ADAPTIVE",F(1)),("ADAPTIVE",F(2))):
        z=run([a,b,t],mode,ratio,forbidden,lambda t,s:F(0))
        ck(z["counts"]["probes"]==z["counts"]["undefined_probes"]==z["counts"]["reused"]==0,"explicit zero counters")
        ck(z["counts"]["acquired"]==3 and z["counts"]["events"]==3 and not z["posterior"],"zero-query acquisition")
        ck(z["counts"]["probes"]+ratio*z["counts"]["acquired"]==3*ratio,"zero-query cost")
    z=run([a],"LAST",F(1),forbidden,lambda t,s:F(0))
    ck(z["counts"]["probes"]==0 and z["counts"]["undefined_probes"]==0,"single context")
    return dict(strict_threshold=True,recency_tie=True,history_adaptation=True,undefined_retained=True,explicit_zero_probe_cases=4)
