"""R84 progressive interval metareasoning for the R83 fixed surrogate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
All refinement levels bound the SAME one-group finite-horizon score.
Stop if certified optimal in that surrogate, or if the upper bound on
remaining decision improvement cannot exceed the next refinement charge.
This is a scope-local model certificate, not actual memory/global optimality.
Every evaluated level pays its full hypothetical work; no free reuse assumed.
"""
from fractions import Fraction as F
from functools import lru_cache
from collections import Counter
MODES=("INTERVAL_EXACT","INTERVAL_COST_STOP")
COUNT_KEYS=("events","reused","acquired","probes","undefined_probes","cost_stops","bound_stops","unsearched_retained","obstructed_target","obstructed_reuse","unranked_direct","ranking_rounds","refinement_stages","extra_refinements","certified_rounds","budget_rounds","budget_direct_rounds","nonzero_gap_rounds")
def ck(x,s):
    if not x:raise ValueError("R84:"+s)
def keys(x):return list(map(str,x))
def group(s,t):return sum(1<<i for i,(x,y) in enumerate(zip(s,t,strict=True)) if x!=y)
@lru_cache(maxsize=262144)
def bounds(n,k,a,b,A,c):
    ck(0<=k<=n and a>=1 and b>=1 and A>=1 and c>=0,"bound domain")
    if n==0:return F(0),F(0)
    p=F(a,a+b);imm=p*A-1-c
    if k==0:
        # Lower: choose all-direct or always-query. Upper: even with known
        # Bernoulli parameter theta, max(A*theta-1-c,0) <= theta*(A-1-c)_+.
        return n*max(F(0),imm),n*p*max(F(0),A-1-c)
    l0,u0=bounds(n-1,k-1,a,b,A,c)
    l1,u1=bounds(n-1,k-1,a+1,b,A,c)
    l2,u2=bounds(n-1,k-1,a,b+1,A,c)
    return max(l0,imm+p*l1+(1-p)*l2),max(u0,imm+p*u1+(1-p)*u2)
@lru_cache(maxsize=262144)
def gain_interval(n,k,a,b,A,c):
    ck(n>=1 and 0<=k<n,"gain depth")
    p=F(a,a+b);imm=p*A-1-c
    l0,u0=bounds(n-1,k,a,b,A,c);l1,u1=bounds(n-1,k,a+1,b,A,c);l2,u2=bounds(n-1,k,a,b+1,A,c)
    return imm+p*l1+(1-p)*l2-u0,imm+p*u1+(1-p)*u2-l0
def rank(n,A,lam,mode,stats,pool,t):
    ck(bool(pool) and n>=1 and mode in MODES,"rank domain")
    M=len(pool);c=lam*n*M;depths=sorted({0,min(1,n-1),n-1});stages=[];previous=None
    for i,k in enumerate(depths):
        rows=[];winner=None;best=F(0);upper=F(0)
        for s in pool:
            g=group(s,t);ck(1<=g<=7,"group");u,v=stats.get(g,(0,0));a,b=u+1,v+1
            l,z=gain_interval(n,k,a,b,A,c);ck(l<=z,"interval")
            if previous is not None:
                pl,pu=previous[s];ck(pl<=l<=z<=pu,"nested refinement")
            rows.append(dict(source=keys(s),group=g,a=a,b=b,lower=str(l),upper=str(z)))
            if l>0 and l>=best:winner=s;best=l
            upper=max(upper,z)
        previous={s:(F(r["lower"]),F(r["upper"])) for s,r in zip(pool,rows,strict=True)}
        gap=upper-best;ck(gap>=0,"regret bound")
        work=(k+1)*M;next_charge=lam*(depths[i+1]+1)*M if i+1<len(depths) else None
        stop="CERTIFIED" if gap==0 else "MARGINAL_COST" if mode=="INTERVAL_COST_STOP" and next_charge is not None and gap<=next_charge else "REFINE"
        ck(i+1<len(depths) or stop=="CERTIFIED","terminal exact")
        stages.append(dict(depth=k,work=work,charge=str(lam*work),rows=rows,selected=keys(winner) if winner is not None else None,
            best_lower=str(best),best_upper=str(upper),regret_bound=str(gap),next_charge=None if next_charge is None else str(next_charge),decision=stop))
        if stop!="REFINE":
            return winner,dict(horizon=n,pool_size=M,frozen_model_charge=str(c),stages=stages,selected=keys(winner) if winner is not None else None,
                regret_bound=str(gap),decision=stop,work=sum(x["work"] for x in stages))
    raise ValueError("R84:unreachable terminal")
def run(order,A,mode,lam,probe,acquire):
    ck(type(A) is int and A>=1 and mode in MODES and isinstance(lam,F) and lam>=0 and len(set(order))==len(order),"run domain")
    mem=[];stats={};journal=[];cnt=Counter(dict.fromkeys(COUNT_KEYS,0));choices=Counter(dict.fromkeys((0,1,2,3,4),0));work=0;total=F(0)
    for i,t in enumerate(order):
        ck(t not in mem,"target leakage")
        n=min(4,len(order)-i);before=len(mem);pool=mem.copy();attempts=[];rounds=[];guard=None;selected=None
        reason="EMPTY" if not pool else "EXHAUSTED"
        while pool:
            c=lam*n*len(pool);upper=n*(A-1)-c
            if upper<=0:
                guard=dict(horizon=n,pool_size=len(pool),frozen_model_charge=str(c),net_gain_upper_bound=str(upper));reason="BOUND_STOP";break
            s,r=rank(n,A,lam,mode,stats,pool,t);rounds.append(r)
            if s is None:reason="COST_STOP";r["action"]="STOP";break
            ck(s in mem and s!=t,"source admission")
            axis=group(s,t);pre=stats.get(axis,(0,0));state,detail=probe(s,t)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"observed state")
            hit=state=="BOTH_PRESERVED";post=(pre[0]+int(hit),pre[1]+int(not hit));stats[axis]=post
            attempts.append(dict(source=keys(s),group=axis,before=list(pre),after=list(post),result=state,detail=detail))
            r.update(action="QUERY",result=state);pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        O=acquire(t,selected);hit=selected is not None
        if not hit:mem.append(t)
        event_work=sum(r["work"] for r in rounds);charge=F(len(attempts)+A*int(not hit))+lam*event_work
        action=n if event_work else 0;choices[action]+=1
        cnt.update(dict(events=1,reused=int(hit),acquired=int(not hit),probes=len(attempts),undefined_probes=sum(a["result"]=="NO_DATA" for a in attempts),
            cost_stops=int(reason=="COST_STOP"),bound_stops=int(reason=="BOUND_STOP"),unsearched_retained=before-len(attempts),obstructed_target=int(O>0),obstructed_reuse=int(O>0 and hit),
            unranked_direct=int(action==0),ranking_rounds=len(rounds),refinement_stages=sum(len(r["stages"]) for r in rounds),
            extra_refinements=sum(len(r["stages"])-1 for r in rounds),certified_rounds=sum(r["decision"]=="CERTIFIED" for r in rounds),
            budget_rounds=sum(r["decision"]=="MARGINAL_COST" for r in rounds),budget_direct_rounds=sum(r["decision"]=="MARGINAL_COST" and r["action"]=="STOP" for r in rounds),
            nonzero_gap_rounds=sum(F(r["regret_bound"])>0 for r in rounds)))
        work+=event_work;total+=charge
        journal.append(dict(target=keys(t),memory_before=before,horizon=n,chosen=action,reason=reason,guard=guard,
            attempts=attempts,rounds=rounds,selected=keys(selected if hit else t),memory_after=len(mem),obstruction=str(O),
            planning_work=event_work,charge=str(charge),execution_permission=False))
    ck(cnt["events"]==cnt["reused"]+cnt["acquired"]==len(order) and len(mem)==cnt["acquired"],"memory conservation")
    ck(cnt["probes"]==sum(sum(v) for v in stats.values()) and sum(choices.values())==len(order),"observation conservation")
    ck(cnt["ranking_rounds"]==cnt["certified_rounds"]+cnt["budget_rounds"] and cnt["nonzero_gap_rounds"]==cnt["budget_rounds"] and cnt["refinement_stages"]==cnt["ranking_rounds"]+cnt["extra_refinements"],"refinement conservation")
    ck(total==cnt["probes"]+A*cnt["acquired"]+lam*work and choices[0]==cnt["unranked_direct"],"cost")
    return dict(mode=mode,ratio=A,lam=str(lam),counts=dict(cnt),action_counts={str(h):choices[h] for h in (0,1,2,3,4)},planning_work_proxy=work,augmented_cost=str(total),
        posterior={str(g):list(v) for g,v in sorted(stats.items())},acquired=[keys(t) for t in mem],journal=journal)
def selftest(prior):
    cases=checks=0
    for A in (1,2,4,8,16,32):
        for a in range(1,5):
            for b in range(1,5):
                for c in (F(0),F(1,10),F(2),F(20)):
                    for n in range(1,5):
                        stay,query,_,_=prior.options(n,a,b,A,c);g=query-stay
                        last=None
                        for k in range(n):
                            l,u=gain_interval(n,k,a,b,A,c);ck(l<=g<=u,"exact gain enclosure")
                            if last is not None:ck(last[0]<=l<=u<=last[1],"nesting")
                            last=l,u;checks+=1
                        ck(last==(g,g),"exact terminal");cases+=1
    s=(F(0),F(0),F(0));t=(F(1),F(0),F(0))
    for mode in MODES:
        _,r=rank(4,2,F(0),mode,{},[s],t);ck(r["decision"]=="CERTIFIED" and F(r["regret_bound"])==0,"zero charge exact")
        def forbidden(s,t):raise ValueError("unexpected query")
        x=run([s,t],1,mode,F(0),forbidden,lambda t,s:F(0))
        ck(x["planning_work_proxy"]==0 and x["counts"]["probes"]==0 and x["augmented_cost"]=="2","unit direct")
    return dict(model_cases=cases,gain_interval_checks=checks,terminal_exact=True,nested=True,zero_charge_exact=True,unit_direct=True)
