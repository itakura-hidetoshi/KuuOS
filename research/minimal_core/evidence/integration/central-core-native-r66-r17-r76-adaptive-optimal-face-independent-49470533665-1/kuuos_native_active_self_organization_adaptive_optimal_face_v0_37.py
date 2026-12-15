"""R76 finite-context optimal-face witness transport.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Direct authorship; no action/adoption authority. Exact rational arithmetic.
"""
from fractions import Fraction as F

FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False,
    independent_runner_certified=False,structure_update_applied=False)
class MissingSupport(Exception):
    pass
def ck(ok,s):
    if not ok:raise ValueError("R76:"+s)
def total(xs):return sum(xs,F(0))
def ss(xs):return list(map(str,xs))
def branch(g,e,j,p):
    jj,f,z=p
    ck(jj==j and type(f) is int and -1<=f<4 and f!=e,"branch identity")
    if f==-1:
        ck(type(z) is int and 0<=z<len(g.L),"stop label")
        return (g.stop[e,j][z],)*2
    labels=dict(z)
    ck(len(labels)==len(z) and all(type(a) is int and 0<=a<len(g.L) for a in labels.values()),"leaf labels")
    support=g.E.union.get((e,j,f),[])
    missing=sorted(set(support)-set(labels))
    if missing:raise MissingSupport(("second",e,j,f,missing))
    return tuple(g.fee*sum(g.E.first[e,j])+total(g.leaf[m][e,j,f,k][labels[k]] for k in support) for m in range(2))
def replay(g,policy):
    ck(policy and len({p["edge"] for p in policy})==len(policy),"root domain")
    ck(all(F(p["weight"])>0 for p in policy) and total(F(p["weight"]) for p in policy)==1,"root weights")
    risk=[F(0),F(0)]; exposure=F(0)
    for p in policy:
        e,w=p["edge"],F(p["weight"])
        ck(type(e) is int and -1<=e<4,"root edge")
        if e==-1:
            a=p["label"];ck(type(a) is int and 0<=a<len(g.root),"root label")
            rr=(g.root[a],)*2;ex=g.root[a]
        else:
            by={b["cell"]:b for b in p["branches"]}
            ck(len(by)==len(p["branches"]),"duplicate first cell")
            target=sorted(j for u,j in g.E.first if u==e)
            missing=sorted(set(target)-set(by))
            if missing:raise MissingSupport(("first",e,missing))
            rr=[g.fee,g.fee];ex=g.fee
            for j in target:
                b=by[j];t=F(b["upper_weight"])
                ck(0<=t<=1,"branch weights")
                a=(F(0),F(0)) if t==1 else branch(g,e,j,b["lower_policy"])
                z=(F(0),F(0)) if t==0 else branch(g,e,j,b["upper_policy"])
                br=tuple((1-t)*a[m]+t*z[m] for m in range(2))
                ex+=max(br)
                for m in range(2):rr[m]+=br[m]
        exposure+=w*ex
        for m in range(2):risk[m]+=w*rr[m]
    ck(exposure>=max(risk),"rectangular exposure bound")
    return tuple(risk),exposure
def classify(g,source,V,B):
    try:r,x=replay(g,source)
    except MissingSupport as e:
        return dict(state="NO_DATA",missing=e.args[0],risk=None,exposure=None,primary_gap=None,secondary_gap=None)
    gap=max(r)-V
    ck(gap>=0,"target primary lower bound")
    sec=x-B if gap==0 else None
    ck(sec is None or sec>=0,"target conditional secondary lower bound")
    state="PRIMARY_LOST" if gap else "SECONDARY_LOST" if sec else "BOTH_PRESERVED"
    return dict(state=state,risk=ss(r),exposure=str(x),primary_gap=str(gap),
        secondary_gap=None if sec is None else str(sec))
def obstruction(a,b):
    ck(a>=0 and b>=0,"nonnegative obstruction")
    return ("PERSISTS" if b else "RESOLVED") if a else ("EMERGES" if b else "ABSENT")
