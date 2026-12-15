"""R83 expected net value of computation plus observation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Exact finite one-group Bayesian savings model with frozen ranking charge.
The actual multi-group memory process is a receding-horizon heuristic.
Ranking work is charged even on STOP. No calibrated CPU or global optimality.
"""
from fractions import Fraction as F
from functools import lru_cache
from collections import Counter
MODES=("NET_MYOPIC","NET_PREDICTIVE")
HORIZON={"NET_MYOPIC":1,"NET_PREDICTIVE":4}
COUNT_KEYS=("events","reused","acquired","probes","undefined_probes","cost_stops","bound_stops","unsearched_retained","obstructed_target","obstructed_reuse","nonmyopic_probes","nonmyopic_hits","ranking_rounds","unranked_direct")
def ck(x,s):
    if not x:raise ValueError("R83:"+s)
def keys(x):return list(map(str,x))
def group(s,t):return sum(1<<i for i,(x,y) in enumerate(zip(s,t,strict=True)) if x!=y)
@lru_cache(maxsize=262144)
def saving(n,a,b,A,c):
    if n==0:return F(0)
    stay,query,_,_=options(n,a,b,A,c)
    return max(stay,query)
@lru_cache(maxsize=262144)
def options(n,a,b,A,c):
    ck(n>=1 and a>=1 and b>=1 and A>=1 and c>=0,"model domain")
    p=F(a,a+b);stay=saving(n-1,a,b,A,c)
    immediate=p*A-1-c
    continuation=p*saving(n-1,a+1,b,A,c)+(1-p)*saving(n-1,a,b+1,A,c)
    return stay,immediate+continuation,p,immediate
def score(n,A,c,stats,s,t):
    g=group(s,t);ck(1<=g<=7,"group")
    u,v=stats.get(g,(0,0))
    stay,query,p,immediate=options(n,u+1,v+1,A,c)
    return query-stay,p,immediate,query-stay-immediate,stay,query
def run(order,A,mode,lam,probe,acquire):
    ck(type(A) is int and A>=1 and mode in MODES and isinstance(lam,F) and lam>=0 and len(set(order))==len(order),"order/domain")
    mem=[];stats={};journal=[];cnt=Counter(dict.fromkeys(COUNT_KEYS,0))
    choices=Counter(dict.fromkeys((0,1,2,3,4),0));work=0;total=F(0)
    for i,t in enumerate(order):
        ck(t not in mem,"target leakage")
        n=min(HORIZON[mode],len(order)-i);before=len(mem);pool=mem.copy();attempts=[];forecasts=[];guard=None;selected=None;event_work=0
        reason="EMPTY" if not pool else "EXHAUSTED"
        while pool:
            ranking_work=n*len(pool);c=lam*ranking_work
            # S_k lies in [0,k(A-1)] in this model. Hence the net
            # first query gain is at most n(A-1)-c. A nonpositive
            # upper bound excludes ranking as an immediate policy, not a proof
            # of impossibility in the real memory system.
            upper=n*(A-1)-c
            if upper<=0:
                guard=dict(horizon=n,pool_size=len(pool),ranking_charge=str(c),net_gain_upper_bound=str(upper))
                reason="BOUND_STOP";break
            event_work+=ranking_work
            ranked=[(score(n,A,c,stats,s,t),j,s) for j,s in enumerate(pool)]
            (gain,p,immediate,future,stay,query),_,s=max(ranked,key=lambda x:(x[0][0],x[1]))
            ck(gain<=upper and gain==immediate+future and s in mem and s!=t,"model bound")
            item=dict(source=keys(s),horizon=n,pool_size=len(pool),probability=str(p),ranking_charge=str(c),
                stay_savings=str(stay),query_savings=str(query),net_gain=str(gain),immediate_net_gain=str(immediate),continuation_gain=str(future))
            if gain<=0:
                reason="COST_STOP";forecasts.append(dict(item,action="STOP"));break
            axis=group(s,t);pre=stats.get(axis,(0,0));state,detail=probe(s,t)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"observed state")
            hit=state=="BOTH_PRESERVED";post=(pre[0]+int(hit),pre[1]+int(not hit));stats[axis]=post
            attempts.append(dict(source=keys(s),group=axis,before=list(pre),after=list(post),result=state,detail=detail))
            forecasts.append(dict(item,action="QUERY",result=state));pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        O=acquire(t,selected);hit=selected is not None
        if not hit:mem.append(t)
        charge=F(len(attempts)+A*int(not hit))+lam*event_work
        action=n if event_work else 0;choices[action]+=1
        non=[f for f in forecasts if f["action"]=="QUERY" and F(f["immediate_net_gain"])<=0]
        cnt.update(dict(events=1,reused=int(hit),acquired=int(not hit),probes=len(attempts),
            undefined_probes=sum(a["result"]=="NO_DATA" for a in attempts),cost_stops=int(reason=="COST_STOP"),bound_stops=int(reason=="BOUND_STOP"),
            unsearched_retained=before-len(attempts),obstructed_target=int(O>0),obstructed_reuse=int(O>0 and hit),
            nonmyopic_probes=len(non),nonmyopic_hits=sum(f["result"]=="BOTH_PRESERVED" for f in non),ranking_rounds=len(forecasts),unranked_direct=int(action==0)))
        work+=event_work;total+=charge
        ck(event_work==sum(f["horizon"]*f["pool_size"] for f in forecasts),"ranking charge including stop")
        journal.append(dict(target=keys(t),memory_before=before,horizon=n,chosen=action,reason=reason,guard=guard,
            attempts=attempts,forecasts=forecasts,selected=keys(selected if hit else t),memory_after=len(mem),obstruction=str(O),
            planning_work=event_work,charge=str(charge),execution_permission=False))
    ck(cnt["events"]==cnt["acquired"]+cnt["reused"]==len(order) and len(mem)==cnt["acquired"],"memory")
    ck(cnt["probes"]==sum(sum(v) for v in stats.values()) and sum(choices.values())==len(order),"observations")
    ck(total==cnt["probes"]+A*cnt["acquired"]+lam*work and choices[0]==cnt["unranked_direct"],"cost")
    return dict(mode=mode,ratio=A,lam=str(lam),counts=dict(cnt),action_counts={str(h):choices[h] for h in (0,1,2,3,4)},planning_work_proxy=work,augmented_cost=str(total),
        posterior={str(g):list(v) for g,v in sorted(stats.items())},acquired=[keys(t) for t in mem],journal=journal)
def selftest(prior):
    def brute(n,a,b,A,c):
        if not n:return F(0)
        p=F(a,a+b)
        return max(brute(n-1,a,b,A,c),p*A-1-c+p*brute(n-1,a+1,b,A,c)+(1-p)*brute(n-1,a,b+1,A,c))
    checks=0;limits=0
    for A in (1,2,4,8,16,32):
        for a in range(1,5):
            for b in range(1,5):
                for c in (F(0),F(1,10),F(2),F(20)):
                    for n in range(1,5):
                        stay,q,p,imm=options(n,a,b,A,c)
                        ck(saving(n,a,b,A,c)==brute(n,a,b,A,c) and 0<=saving(n,a,b,A,c)<=n*(A-1) and q-stay<=n*(A-1)-c,"tree and bound")
                        if n==1:ck(q-stay==p*A-1-c,"myopic exact")
                        if c==0:
                            q0,q1=prior.options(n,a,b,A)
                            ck(q-stay==q0-q1 and saving(n,a,b,A,c)==n*A-prior.value(n,a,b,A),"R79 zero-charge model limit");limits+=1
                        checks+=1
    stay,q,_,imm=options(2,1,1,2,F(0));ck(q-stay==F(1,6) and imm==0,"positive future learning")
    order=[(F(0),F(0),F(0)),(F(1),F(0),F(0)),(F(1),F(1),F(0))]
    def forbidden(s,t):raise ValueError("unexpected probe")
    def acq(t,s):return F(0)
    for mode in MODES:
        x=run(order,1,mode,F(0),forbidden,acq);ck(x["planning_work_proxy"]==0 and x["counts"]["probes"]==0 and x["augmented_cost"]=="3","unit direct")
    x=run(order,2,"NET_MYOPIC",F(1,10),forbidden,acq)
    ck(x["counts"]["cost_stops"]==2 and x["planning_work_proxy"]==3 and F(x["augmented_cost"])==F(63,10),"charged negative ranking")
    y=run(order,8,"NET_MYOPIC",F(0),lambda s,t:("NO_DATA",["unseen"]),acq)
    ck(y["counts"]["undefined_probes"]>0,"NO_DATA retained")
    return dict(exact_tree_checks=checks,zero_charge_R79_model_checks=limits,unit_direct=True,charged_negative_ranking=True,positive_future_learning=True,undefined_retained=True)
