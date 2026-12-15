"""R80 adaptive predictive horizon with causal selected-arm feedback.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Reuse the pinned R79 Bellman proxy. This finite offline heuristic does not
assert stationary rewards, calibrated probabilities, or a regret theorem.
"""
from fractions import Fraction as F
from collections import Counter
HORIZONS=(1,2,4,8)
MODES=("FIXED_1","GLOBAL","SIZE_STRATIFIED")
COUNT_KEYS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
def ck(x,s):
    if not x:raise ValueError("R80:"+s)
def keys(x):return list(map(str,x))
def bucket(mode,size):
    if mode!="SIZE_STRATIFIED":return "ALL"
    return "ONE" if size==1 else "TWO_TO_FOUR" if size<=4 else "FIVE_PLUS"
def choose(mode,size,remaining,learned):
    ck(mode in MODES and size>=0 and remaining>=1,"selector domain")
    if not size:
        return 1,"EMPTY",[]
    g=bucket(mode,size)
    arms=[1] if mode=="FIXED_1" else [h for h in HORIZONS if h<=remaining]
    rows=[]
    for h in arms:
        count,total=learned.get((g,h),(0,0))
        # Optimistic one zero-cost pseudocount. Only costs of actually chosen
        # arms enter this empirical score; it is not a confidence interval.
        ck(count>=0 and total>=count,"feedback domain")
        rows.append(dict(horizon=h,count=count,total_cost=total,index=str(F(total,count+1))))
    chosen=min(rows,key=lambda x:(F(x["index"]),x["horizon"]))["horizon"]
    return chosen,g,rows
def update(learned,g,h,cost):
    ck(g!="EMPTY" and h in HORIZONS and type(cost) is int and cost>=1,"observed cost")
    n,z=learned.get((g,h),(0,0));learned[g,h]=(n+1,z+cost)
    return [n+1,z+cost]
def run(order,A,mode,probe,acquire,bellman):
    ck(mode in MODES and A>0 and type(A) is int and len(order)==len(set(order)),"order")
    memory=[];stats={};journal=[];extra=[];cnt=Counter(dict.fromkeys(COUNT_KEYS,0))
    learned={};selection=[];choices=Counter(dict.fromkeys(HORIZONS,0));planning=0;switches=0;previous=None
    look=Counter(dict.fromkeys(("nonmyopic_probes","nonmyopic_hits","nonmyopic_misses","positive_future_value_probes","horizon_truncated_events"),0))
    for i,t in enumerate(order):
        ck(t not in memory,"target leakage")
        before=len(memory);H,g,arms=choose(mode,before,len(order)-i,learned);n=H;pool=memory[:];attempts=[];forecast=[]
        choices[H]+=1;switches+=int(previous is not None and previous!=H);previous=H
        selected=None;reason="EMPTY" if not memory else "EXHAUSTED";stop=None
        look["horizon_truncated_events"]+=int(n<H)
        while pool:
            planning+=n*len(pool)
            s,(gain,p,q0,q1)=bellman.best(n,A,stats,pool,t)
            immediate=p*A-1
            ck(s in memory and s!=t,"causal admission")
            item=dict(source=keys(s),horizon=n,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(immediate))
            if gain<=0:
                reason="COST_STOP";stop=str(p);forecast.append(dict(item,action="STOP"));break
            axis=bellman.group(s,t);pre=stats.get(axis,(0,0));state,detail=probe(s,t)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"observed result")
            hit=state=="BOTH_PRESERVED";post=(pre[0]+int(hit),pre[1]+int(not hit));stats[axis]=post
            attempts.append(dict(source=keys(s),group=axis,predicted=str(p),before=list(pre),after=list(post),result=state,detail=detail))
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
        event_cost=len(attempts)+A*int(not hit)
        feedback=None if not before else update(learned,g,H,event_cost)
        selection.append(dict(target=keys(t),bucket=g,eligible=arms,chosen=H,
            observed_cost=event_cost,feedback=feedback,execution_permission=False))
    ck(cnt["events"]==len(order)==cnt["acquired"]+cnt["reused"] and len(memory)==cnt["acquired"],"memory conservation")
    ck(cnt["probes"]==sum(sum(x) for x in stats.values())==sum(len(e["probes"]) for e in journal),"probe conservation")
    ck(look["nonmyopic_probes"]==look["nonmyopic_hits"]+look["nonmyopic_misses"],"nonmyopic coverage")
    return dict(mode="ADAPTIVE",ratio=str(A),counts=dict(cnt),acquired=[keys(s) for s in memory],posterior={str(g):list(v) for g,v in sorted(stats.items())},journal=journal,
        horizon=1 if mode=="FIXED_1" else None,lookahead_counts=dict(look),forecast=extra,
        selector_mode=mode,horizon_journal=selection,horizon_counts={str(h):choices[h] for h in HORIZONS},
        feedback_table=[dict(bucket=g,horizon=h,count=v[0],total_cost=v[1]) for (g,h),v in sorted(learned.items())],
        horizon_switches=switches,planning_work_proxy=planning)
def r79_projection(x):
    fields=("selector_mode","horizon_journal","horizon_counts","feedback_table","horizon_switches","planning_work_proxy")
    return {k:v for k,v in x.items() if k not in fields}
def selftest(bellman):
    ck(choose("GLOBAL",0,27,{})==(1,"EMPTY",[]),"empty memory")
    ck(choose("GLOBAL",1,27,{})[0]==1,"first arm tie")
    d={};update(d,"ALL",1,8)
    ck(choose("GLOBAL",1,27,d)[0]==2 and ("ALL",2) not in d,"unseen arm remains unobserved")
    update(d,"ALL",2,1);update(d,"ALL",4,4);update(d,"ALL",8,9)
    ck(choose("GLOBAL",2,27,d)[0]==2,"realized cost feedback")
    ck(choose("GLOBAL",2,1,d)[0]==1,"finite horizon boundary")
    ck(choose("SIZE_STRATIFIED",1,27,{("FIVE_PLUS",1):(1,99)})[0]==1,"bucket isolation")
    order=[(F(0),F(0),F(0)),(F(1),F(0),F(0))]
    def missing(s,t):return "NO_DATA",["unseen"]
    def acquire(t,s):return F(0)
    x=run(order,4,"FIXED_1",missing,acquire,bellman)
    ck(r79_projection(x)==bellman.run(order,4,1,missing,acquire),"fixed limit and undefined support")
    ck(x["counts"]["undefined_probes"]==1 and x["horizon_journal"][1]["observed_cost"]==5,"actual cost")
    ck(x["feedback_table"]==[dict(bucket="ALL",horizon=1,count=1,total_cost=5)],"no counterfactual update")
    return dict(empty=True,unseen_retained=True,selected_feedback_only=True,horizon_boundary=True,
        bucket_isolation=True,fixed_limit=True,undefined_support=True)
