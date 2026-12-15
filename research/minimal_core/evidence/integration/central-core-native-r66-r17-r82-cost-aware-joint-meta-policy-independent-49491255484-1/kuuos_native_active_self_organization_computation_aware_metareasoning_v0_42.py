"""R81 computation-aware metareasoning on the R79/R80 predictive proxy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Exact rational hypothetical charges; no measured runtime or global optimality.
Horizon learning uses only the augmented cost of the action actually selected.
The guard excludes unaffordable immediate queries, not impossible policies.
"""
from fractions import Fraction as F
from collections import Counter
HORIZONS=(1,2,4,8)
MODES=("METACOST_GLOBAL","GUARDED_GLOBAL")
COUNT_KEYS=("events","reused","acquired","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","probes","undefined_probes")
def ck(x,s):
    if not x:raise ValueError("R81:"+s)
def keys(x):return list(map(str,x))
def serial(x):
    q=F(x);return q.numerator if q.denominator==1 else str(q)
def choose(mode,size,remaining,learned,A,lam):
    ck(mode in MODES and size>=0 and remaining>=1 and A>=1 and lam>=0,"selector domain")
    if not size:return 1,"EMPTY",[],[]
    rows=[];excluded=[]
    for h in HORIZONS:
        if h>remaining:continue
        lower=1+lam*h*size
        if mode=="GUARDED_GLOBAL" and lam>0 and lower>=A:
            excluded.append(dict(horizon=h,lower_bound=str(lower),acquire_cost=A,reason="IMMEDIATE_COST_BOUND"))
            continue
        count,total=learned.get(("ALL",h),(0,F(0)))
        ck(count>=0 and total>=count,"feedback domain")
        rows.append(dict(horizon=h,count=count,total_cost=serial(total),index=str(total/(count+1))))
    if not rows:
        ck(mode=="GUARDED_GLOBAL" and lam>0 and excluded,"direct fallback")
        return 0,"COMPUTE_GUARD",[],excluded
    chosen=min(rows,key=lambda x:(F(x["index"]),x["horizon"]))["horizon"]
    return chosen,"ALL",rows,excluded
def update(learned,g,h,charged):
    ck(g=="ALL" and h in HORIZONS and isinstance(charged,F) and charged>=1,"selected observation")
    n,z=learned.get((g,h),(0,F(0)));learned[g,h]=(n+1,z+charged)
    return [n+1,serial(z+charged)]
def run(order,A,mode,lam,probe,acquire,bellman):
    ck(mode in MODES and A>0 and type(A) is int and isinstance(lam,F) and lam>=0 and len(order)==len(set(order)),"order")
    memory=[];stats={};journal=[];extra=[];cnt=Counter(dict.fromkeys(COUNT_KEYS,0))
    learned={};selection=[];choices=Counter(dict.fromkeys(HORIZONS,0));planning=0;switches=0;previous=None
    meta=[];direct=0;rejected=0;charged_total=F(0)
    look=Counter(dict.fromkeys(("nonmyopic_probes","nonmyopic_hits","nonmyopic_misses","positive_future_value_probes","horizon_truncated_events"),0))
    for i,t in enumerate(order):
        ck(t not in memory,"target leakage")
        before=len(memory);H,g,arms,excluded=choose(mode,before,len(order)-i,learned,A,lam);n=H;pool=memory[:] if H else [];attempts=[];forecast=[]
        work_before=planning;direct+=int(H==0);rejected+=len(excluded)
        choices[H]+=1;switches+=int(previous is not None and previous!=H);previous=H
        selected=None;reason="EMPTY" if not memory else "COMPUTE_GUARD" if H==0 else "EXHAUSTED";stop=None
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
        event_work=planning-work_before;charged=F(event_cost)+lam*event_work;charged_total+=charged
        feedback=None if not before or H==0 else update(learned,g,H,charged)
        ck(H!=0 or (event_work==0 and not attempts and not hit and excluded),"guard accounting")
        meta.append(dict(target=keys(t),planning_work=event_work,augmented_cost=str(charged),excluded=excluded,direct_acquisition=H==0,execution_permission=False))
        selection.append(dict(target=keys(t),bucket=g,eligible=arms,chosen=H,
            observed_cost=event_cost,feedback=feedback,execution_permission=False))
    ck(cnt["events"]==len(order)==cnt["acquired"]+cnt["reused"] and len(memory)==cnt["acquired"],"memory conservation")
    ck(cnt["probes"]==sum(sum(x) for x in stats.values())==sum(len(e["probes"]) for e in journal),"probe conservation")
    ck(look["nonmyopic_probes"]==look["nonmyopic_hits"]+look["nonmyopic_misses"],"nonmyopic coverage")
    ck(charged_total==cnt["probes"]+A*cnt["acquired"]+lam*planning and sum(choices.values())==len(order),"augmented cost and horizon accounting")
    ck(sum(v[0] for v in learned.values())==len(order)-1-direct,"selected feedback coverage")
    ck(sum((v[1] for v in learned.values()),F(0))==charged_total-A*(1+direct),"selected cost coverage")
    return dict(mode="ADAPTIVE",ratio=str(A),counts=dict(cnt),acquired=[keys(s) for s in memory],posterior={str(g):list(v) for g,v in sorted(stats.items())},journal=journal,
        horizon=None,lookahead_counts=dict(look),forecast=extra,
        selector_mode="GLOBAL",horizon_journal=selection,horizon_counts={str(h):choices[h] for h in HORIZONS},
        feedback_table=[dict(bucket=g,horizon=h,count=v[0],total_cost=serial(v[1])) for (g,h),v in sorted(learned.items())],
        horizon_switches=switches,planning_work_proxy=planning,
        meta_mode=mode,meta_lambda=str(lam),meta_journal=meta,guarded_acquisitions=direct,excluded_horizon_count=rejected,augmented_total_cost=str(charged_total))
def r80_projection(x):
    remove=("meta_mode","meta_lambda","meta_journal","guarded_acquisitions","excluded_horizon_count","augmented_total_cost")
    return {k:v for k,v in x.items() if k not in remove}
def selftest(bellman,prior):
    lam=F(1,10)
    ck(choose("GUARDED_GLOBAL",0,27,{},1,lam)==(1,"EMPTY",[],[]),"empty")
    h,g,rows,excluded=choose("GUARDED_GLOBAL",10,27,{},2,lam)
    ck(h==0 and g=="COMPUTE_GUARD" and not rows and len(excluded)==4,"strict immediate bound")
    h,g,rows,excluded=choose("GUARDED_GLOBAL",2,27,{},2,lam)
    ck(h==1 and [r["horizon"] for r in rows]==[1,2,4] and [r["horizon"] for r in excluded]==[8],"partial guard")
    learned={};update(learned,"ALL",1,F(11,10))
    ck(choose("METACOST_GLOBAL",2,27,learned,2,lam)[0]==2 and len(learned)==1,"selected augmented feedback")
    ck(choose("METACOST_GLOBAL",2,1,learned,2,lam)[0]==1,"remaining horizon")
    order=[(F(0),F(0),F(0)),(F(1),F(0),F(0)),(F(1),F(1),F(0))]
    def miss(s,t):return "NO_DATA",["unseen"]
    def acquire(t,s):return F(0)
    for mode in MODES:
        x=run(order,4,mode,F(0),miss,acquire,bellman)
        ck(r80_projection(x)==prior.run(order,4,"GLOBAL",miss,acquire,bellman),"zero charge exact projection")
        ck(x["counts"]["undefined_probes"]>0,"undefined retained")
    def forbidden(s,t):raise ValueError("guard must not query")
    x=run(order,1,"GUARDED_GLOBAL",lam,forbidden,acquire,bellman)
    ck(x["guarded_acquisitions"]==2 and x["counts"]["probes"]==0 and x["planning_work_proxy"]==0 and x["augmented_total_cost"]=="3" and not x["feedback_table"],"direct zero planning")
    return dict(exact_zero_charge_projection=True,partial_guard=True,strict_immediate_bound=True,
        selected_augmented_feedback=True,undefined_retained=True,direct_zero_planning=True)
