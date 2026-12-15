"""R79 finite-horizon Bayesian value of information for resource-aware memory.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Exact one-group predictive Bellman model; deployment across actual groups is a
receding-horizon heuristic. No future context labels or outcomes are consulted.
"""
from fractions import Fraction as F
from functools import lru_cache
from collections import Counter
COUNT_KEYS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
def ck(x,s):
    if not x:raise ValueError("R79:"+s)
@lru_cache(maxsize=262144)
def value(n,a,b,A):
    if n==0:return F(0)
    q0,q1=options(n,a,b,A)
    return min(q0,q1)
def options(n,a,b,A):
    ck(n>=1 and a>=1 and b>=1 and A>0,"Bellman domain")
    p=F(a,a+b)
    acquire=F(A)+value(n-1,a,b,A)
    search=1+(1-p)*A+p*value(n-1,a+1,b,A)+(1-p)*value(n-1,a,b+1,A)
    return acquire,search
def group(s,t):
    return sum(1<<j for j,(x,y) in enumerate(zip(s,t,strict=True)) if x!=y)
def keys(x):return list(map(str,x))
def score(n,A,stats,s,t):
    g=group(s,t);ck(1<=g<=7,"changed axis")
    h,f=stats.get(g,(0,0));a,b=h+1,f+1
    q0,q1=options(n,a,b,A)
    return q0-q1,F(a,a+b),q0,q1
def best(n,A,stats,pool,t):
    ck(bool(pool),"candidate pool")
    # Rank only by predictive net saving; ties use reverse admission order.
    ranked=[(score(n,A,stats,s,t),i,s) for i,s in enumerate(pool)]
    v,_,s=max(ranked,key=lambda x:(x[0][0],x[1]))
    return s,v
def run(order,A,H,probe,acquire):
    ck(H>=1 and A>0 and len(order)==len(set(order)),"order")
    memory=[];stats={};journal=[];extra=[];cnt=Counter(dict.fromkeys(COUNT_KEYS,0))
    look=Counter(dict.fromkeys(("nonmyopic_probes","nonmyopic_hits","nonmyopic_misses","positive_future_value_probes","horizon_truncated_events"),0))
    for i,t in enumerate(order):
        ck(t not in memory,"target leakage")
        n=min(H,len(order)-i);before=len(memory);pool=memory[:];attempts=[];forecast=[]
        selected=None;reason="EMPTY" if not memory else "EXHAUSTED";stop=None
        look["horizon_truncated_events"]+=int(n<H)
        while pool:
            s,(gain,p,q0,q1)=best(n,A,stats,pool,t)
            immediate=p*A-1
            ck(s in memory and s!=t,"causal admission")
            item=dict(source=keys(s),horizon=n,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(immediate))
            if gain<=0:
                reason="COST_STOP";stop=str(p);forecast.append(dict(item,action="STOP"));break
            g=group(s,t);pre=stats.get(g,(0,0));state,detail=probe(s,t)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"observed result")
            hit=state=="BOTH_PRESERVED";post=(pre[0]+int(hit),pre[1]+int(not hit));stats[g]=post
            attempts.append(dict(source=keys(s),group=g,predicted=str(p),before=list(pre),after=list(post),result=state,detail=detail))
            forecast.append(dict(item,action="QUERY",result=state))
            cnt["probes"]+=1;cnt["undefined_probes"]+=int(state=="NO_DATA")
            look["nonmyopic_probes"]+=int(immediate<=0)
            look["nonmyopic_hits"]+=int(immediate<=0 and hit)
            look["nonmyopic_misses"]+=int(immediate<=0 and not hit)
            look["positive_future_value_probes"]+=int(gain>immediate)
            pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        ob=acquire(t,selected);hit=selected is not None
        if not hit:memory.append(t)
        cnt.update({"events":1,"reused":int(hit),"acquired":int(not hit),"cost_stops":int(reason=="COST_STOP"),
            "unsearched_retained":before-len(attempts),"obstructed_target":int(ob>0),"obstructed_reuse":int(ob>0 and hit)})
        journal.append(dict(target=keys(t),memory_before=before,probes=attempts,decision=reason,stop_prediction=stop,
            selected=keys(selected if hit else t),memory_after=len(memory),target_obstruction=str(ob),execution_permission=False))
        extra.append(forecast)
    ck(cnt["events"]==len(order)==cnt["acquired"]+cnt["reused"] and len(memory)==cnt["acquired"],"memory conservation")
    ck(cnt["probes"]==sum(sum(x) for x in stats.values())==sum(len(e["probes"]) for e in journal),"probe conservation")
    ck(look["nonmyopic_probes"]==look["nonmyopic_hits"]+look["nonmyopic_misses"],"nonmyopic coverage")
    return dict(mode="ADAPTIVE",ratio=str(A),counts=dict(cnt),acquired=[keys(s) for s in memory],posterior={str(g):list(v) for g,v in sorted(stats.items())},journal=journal,
        horizon=H,lookahead_counts=dict(look),forecast=extra)
def projection(res):
    return {k:v for k,v in res.items() if k not in ("horizon","lookahead_counts","forecast")}
def selftest():
    # Exact small-horizon tree enumeration with all contingent choices.
    def brute(n,a,b,A):
        if not n:return F(0)
        p=F(a,a+b)
        return min(A+brute(n-1,a,b,A),1+(1-p)*A+p*brute(n-1,a+1,b,A)+(1-p)*brute(n-1,a,b+1,A))
    count=0
    for A in (1,2,4,8,16,32):
        for a in range(1,5):
            for b in range(1,5):
                q0,q1=options(1,a,b,A)
                ck(q0-q1==F(a,a+b)*A-1,"R78 one-step limit")
                for n in range(1,5):
                    v=value(n,a,b,A);ck(v==brute(n,a,b,A) and 0<=v<=n*A,"finite Bellman recurrence");count+=1
    q0,q1=options(2,1,1,2);ck(q0==4 and q1==F(23,6),"strict learning example")
    ck(options(1,1,1,2)==(F(2),F(2)),"myopic tie")
    a,b=(F(0),F(0),F(0)),(F(1),F(0),F(0))
    def noquery(s,t):raise ValueError("unexpected query")
    z=run([a,b],1,8,noquery,lambda t,s:F(0))
    ck(z["counts"]["probes"]==0 and z["counts"]["acquired"]==2,"zero query")
    return dict(exact_tree_checks=count,one_step_limit=True,strict_learning_example=dict(horizon=2,ratio=2,acquire="4",search="23/6",gain="1/6"),zero_query=True)
