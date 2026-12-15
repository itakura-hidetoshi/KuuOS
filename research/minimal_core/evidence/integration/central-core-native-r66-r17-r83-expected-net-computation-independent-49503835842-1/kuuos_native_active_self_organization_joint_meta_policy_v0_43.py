"""R82 cost-aware joint meta-policy selection, finite offline experiment.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Direct acquisition is a known-cost action, not an exception after filtering.
Scores are heuristic indices, not calibrated expectations or global optima.
"""
from fractions import Fraction as F
from collections import Counter
HORIZONS=(1,2,4,8)
MODES=("JOINT_GLOBAL","JOINT_SIZE_STRATIFIED")
def ck(x,s):
    if not x:raise ValueError("R82:"+s)
def keys(x):return list(map(str,x))
def choose(mode,size,remaining,learned,A,lam):
    ck(mode in MODES and size>=0 and remaining>=1 and A>=1 and lam>=0,"domain")
    bucket="EMPTY" if size==0 else "ALL" if mode=="JOINT_GLOBAL" else "ONE" if size==1 else "TWO_TO_FOUR" if size<=4 else "FIVE_PLUS"
    arms=[dict(action=0,count=None,total=None,immediate_lower_bound=str(A),score=str(A),observed_cost_known=True)]
    if size:
        for h in HORIZONS:
            if h>remaining:continue
            n,z=learned.get((bucket,h),(0,F(0)))
            ck(n>=0 and z>=n,"feedback")
            lower=1+lam*h*size
            # A selected H incurs ranking work; a stop still pays acquisition.
            # The bound applies to this event, not its future learning value.
            index=z/(n+1);score=max(lower,index)
            arms.append(dict(action=h,count=n,total=str(z),immediate_lower_bound=str(lower),score=str(score),observed_cost_known=False))
    chosen=min(arms,key=lambda r:(F(r["score"]),r["action"]))["action"]
    return chosen,bucket,arms
def run(order,A,mode,lam,probe,acquire,bellman):
    ck(type(A) is int and A>=1 and isinstance(lam,F) and lam>=0 and len(set(order))==len(order),"order/domain")
    memory=[];stats={};learned={};journal=[];counts=Counter(dict.fromkeys(("events","reused","acquired","probes","undefined_probes","cost_stops","unsearched_retained","obstructed_target","obstructed_reuse","nonempty_direct","empty_direct","bound_not_preferred"),0))
    choices=Counter(dict.fromkeys((0,1,2,4,8),0));work=0;total=F(0)
    for i,t in enumerate(order):
        ck(t not in memory,"target leakage")
        before=len(memory);h,bucket,arms=choose(mode,before,len(order)-i,learned,A,lam)
        choices[h]+=1;pool=memory.copy() if h else [];event_work=0;attempts=[];forecasts=[];selected=None
        reason="EMPTY_DIRECT" if not before else "DIRECT_META" if not h else "EXHAUSTED"
        ck(h==0 or F(next(r["score"] for r in arms if r["action"]==h))<A,"direct comparator")
        while pool:
            event_work+=h*len(pool)
            s,(gain,p,q0,q1)=bellman.best(h,A,stats,pool,t)
            ck(s in memory and s!=t,"source")
            f=dict(source=keys(s),horizon=h,probability=str(p),acquire_value=str(q0),search_value=str(q1),gain=str(gain),immediate_gain=str(p*A-1))
            if gain<=0:
                reason="COST_STOP";forecasts.append(dict(f,action="STOP"));break
            axis=bellman.group(s,t);pre=stats.get(axis,(0,0));state,detail=probe(s,t)
            ck(state in ("BOTH_PRESERVED","PRIMARY_LOST","SECONDARY_LOST","NO_DATA"),"observed state")
            hit=state=="BOTH_PRESERVED";post=(pre[0]+int(hit),pre[1]+int(not hit));stats[axis]=post
            attempts.append(dict(source=keys(s),group=axis,before=list(pre),after=list(post),result=state,detail=detail))
            forecasts.append(dict(f,action="QUERY",result=state));pool.remove(s)
            if hit:selected=s;reason="CERTIFIED_REUSE";break
        obstruction=acquire(t,selected);hit=selected is not None
        if not hit:memory.append(t)
        charge=F(len(attempts)+A*int(not hit))+lam*event_work
        feedback=None
        if h:
            n,z=learned.get((bucket,h),(0,F(0)));learned[bucket,h]=(n+1,z+charge);feedback=[n+1,str(z+charge)]
        else:ck(not attempts and event_work==0 and not hit and charge==A,"direct cost")
        dominated=sum(r["action"]!=0 and F(r["immediate_lower_bound"])>=A for r in arms)
        counts.update(dict(events=1,reused=int(hit),acquired=int(not hit),probes=len(attempts),undefined_probes=sum(a["result"]=="NO_DATA" for a in attempts),
            cost_stops=int(reason=="COST_STOP"),unsearched_retained=before-len(attempts),obstructed_target=int(obstruction>0),obstructed_reuse=int(obstruction>0 and hit),
            nonempty_direct=int(before>0 and h==0),empty_direct=int(before==0 and h==0),bound_not_preferred=dominated))
        work+=event_work;total+=charge
        journal.append(dict(target=keys(t),memory_before=before,bucket=bucket,arms=arms,chosen=h,reason=reason,
            attempts=attempts,forecasts=forecasts,selected=keys(selected if hit else t),memory_after=len(memory),obstruction=str(obstruction),
            planning_work=event_work,charge=str(charge),feedback=feedback,execution_permission=False))
    ck(counts["events"]==counts["acquired"]+counts["reused"]==len(order) and len(memory)==counts["acquired"],"memory")
    ck(counts["probes"]==sum(sum(v) for v in stats.values()),"posterior")
    ck(total==counts["probes"]+A*counts["acquired"]+lam*work and sum(choices.values())==len(order),"cost")
    ck(choices[0]==counts["nonempty_direct"]+counts["empty_direct"] and sum(n for n,z in learned.values())==len(order)-choices[0],"action coverage")
    ck(sum((z for n,z in learned.values()),F(0))==total-A*choices[0],"selected feedback")
    return dict(mode=mode,ratio=A,lam=str(lam),counts=dict(counts),action_counts={str(h):choices[h] for h in (0,1,2,4,8)},planning_work_proxy=work,augmented_cost=str(total),
        posterior={str(g):list(v) for g,v in sorted(stats.items())},acquired=[keys(t) for t in memory],
        feedback_table=[dict(bucket=g,horizon=h,count=n,total=str(z)) for (g,h),(n,z) in sorted(learned.items())],journal=journal)
def selftest(bellman):
    ck(choose("JOINT_GLOBAL",0,27,{},2,F(0))[0]==0,"empty")
    ck(choose("JOINT_GLOBAL",1,27,{},1,F(0))[0]==0,"direct tie at zero charge")
    ck(choose("JOINT_GLOBAL",10,27,{},2,F(1,10))[0]==0,"bound dominance")
    ck(choose("JOINT_GLOBAL",1,27,{},8,F(0))[0]==1,"initial search")
    obs={("ALL",h):(1,F(6)) for h in HORIZONS}
    ck(choose("JOINT_GLOBAL",1,27,obs,2,F(0))[0]==0,"direct despite affordable search")
    ck(choose("JOINT_SIZE_STRATIFIED",1,27,obs,2,F(0))[0]==1,"bucket isolation")
    ck(choose("JOINT_GLOBAL",1,1,{},2,F(0))[2][-1]["action"]==1,"remaining boundary")
    order=[(F(0),F(0),F(0)),(F(1),F(0),F(0)),(F(1),F(1),F(0))]
    def forbidden(s,t):raise ValueError("direct queried")
    def miss(s,t):return "NO_DATA",["unseen"]
    def acq(t,s):return F(0)
    for mode in MODES:
        x=run(order,1,mode,F(0),forbidden,acq,bellman)
        ck(x["action_counts"]["0"]==3 and x["planning_work_proxy"]==0 and x["augmented_cost"]=="3" and not x["feedback_table"],"direct replay")
        y=run(order,4,mode,F(0),miss,acq,bellman)
        ck(y["counts"]["undefined_probes"]>0,"NO_DATA retained")
    return dict(direct_known=True,direct_tie=True,bound=True,learned_direct=True,causal_bucket=True,finite_horizon=True,undefined_retained=True)
