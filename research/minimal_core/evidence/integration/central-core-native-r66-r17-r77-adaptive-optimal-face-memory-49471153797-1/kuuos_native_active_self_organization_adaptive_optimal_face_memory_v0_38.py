"""R77 adaptive finite-context memory; exact lexicographic retrieval.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The target certificate is read only after ranking admitted witnesses.
"""
from fractions import Fraction as F
from collections import Counter
def ck(x,s):
    if not x:raise ValueError("R77:"+s)
def key(k):return list(map(str,k))
def classify(sc,V,B):
    if sc is None:return "NO_DATA"
    v,x=sc;ck(v>=V,"primary lower bound")
    if v>V:return "PRIMARY_LOST"
    ck(x>=B,"secondary lower bound")
    return "SECONDARY_LOST" if x>B else "BOTH_PRESERVED"
def rank(available,target,score):
    trials=[]
    for s in available:
        ck(s!=target,"target exclusion")
        sc,detail=score(s,target)
        trials.append((s,sc,detail))
    eligible=[(sc[0],sc[1],s) for s,sc,_ in trials if sc is not None]
    winner=min(eligible)[2] if eligible else None
    return winner,trials
def cycle(order,mode,score,certificate,acquire):
    ck(mode in ("ARCHIVE","LAST_ACQUIRED") and len(order)==len(set(order)),"order/mode")
    memory=[];journal=[];counts=Counter()
    for t in order:
        available=tuple(memory if mode=="ARCHIVE" else memory[-1:])
        winner,trials=rank(available,t,score)
        # Neither target witness nor target optimum is used for the ranking.
        V,B,ob=certificate(t)
        states={s:classify(sc,V,B) for s,sc,_ in trials}
        state="EMPTY" if not available else "NO_DATA" if winner is None else states[winner]
        ck((state=="BOTH_PRESERVED")==any(z=="BOTH_PRESERVED" for z in states.values()),"lexicographic hit iff available hit")
        before=len(memory);hit=state=="BOTH_PRESERVED"
        latest=states.get(memory[-1]) if memory else None
        if hit:
            selected=winner
        else:
            acquire(t,V,B)
            memory.append(t);selected=t
        counts["events"]+=1;counts[state]+=1
        counts["reused"]+=int(hit);counts["acquired"]+=int(not hit)
        counts["probes"]+=len(trials);counts["undefined_probes"]+=sum(sc is None for _,sc,_ in trials)
        counts["archive_rescue"]+=int(hit and latest not in (None,"BOTH_PRESERVED"))
        counts["obstructed_target"]+=int(ob>0);counts["obstructed_reuse"]+=int(ob>0 and hit)
        counts["acquired_obstructed"]+=int(ob>0 and not hit)
        journal.append(dict(target=key(t),available=[key(s) for s in available],
          trials=[dict(source=key(s),score=None if sc is None else key(sc),detail=detail,state=states[s]) for s,sc,detail in trials],
          proposed=None if winner is None else key(winner),selected=key(selected),decision=state,
          primary=str(V),secondary=str(B),target_obstruction=str(ob),
          memory_size_before=before,memory_size_after=len(memory),target_witness_acquired=not hit,
          latest_state=latest,execution_permission=False))
    ck(counts["events"]==len(order)==counts["reused"]+counts["acquired"] and len(memory)==counts["acquired"],"journal coverage")
    return dict(mode=mode,counts=dict(counts),acquired_sources=[key(s) for s in memory],journal=journal)
def selftest():
    calls=[]
    def score(s,t):
        calls.append(("score",s,t))
        return ({"a":(F(0),F(9)),"b":(F(1),F(0))}[s],None)
    w,x=rank(("a","b"),"c",score)
    ck(w=="a" and len(calls)==2,"primary before secondary")
    w,x=rank(("a","b"),"c",lambda s,t:(None,["undefined"]))
    ck(w is None and len(x)==2,"missing support")
    try:rank(("a",),"a",score)
    except ValueError:pass
    else:raise ValueError("target leakage")
    return dict(primary_precedes_secondary=True,missing_support_retained=True,target_leakage_rejected=True)
