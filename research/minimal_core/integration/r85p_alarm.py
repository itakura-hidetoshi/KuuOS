"""First passage + suffix counts. No clock or law input to detector."""
from collections import Counter
from fractions import Fraction
from functools import cache
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85k_model import Filters

M=8**40
def detector(s,y):
    return max(0,s-y)

def first(probs,h):
    live=Counter({(0,0):1})
    hit=Counter()
    for t,p in enumerate(probs,1):
        nxt=Counter()
        for (s,a),m in live.items():
            for y,v in ((1,p),(-1,8-p)):
                r=detector(s,y)
                n=a+int(y==1)
                if r>=h:hit[t,n]+=m*v
                else:nxt[r,n]+=m*v
        live=nxt
    for (_,n),m in live.items():hit[0,n]+=m
    return hit

@cache
def grow(w,a,b):
    f=Filters()
    f.axes[0]=w
    for y in [1]*a+[-1]*b:
        f.forecast(0,1)
        f.observe(y)
    return f.axes[0]

@cache
def forecasts(t,n,a,b):
    prior=(1,1,1)
    w=grow(prior,n,(t or 40)-n)
    blend=tuple(3*x+sum(w) for x in w)
    out=[]
    for v in (w,blend,prior) if t else (w,w,w):
        f=Filters()
        f.axes[0]=grow(v,a,b)
        out.append(f.forecast(0,1)[2])
    return out

@cache
def suffix(ps):
    d=Counter({0:1})
    for p in ps:
        e=Counter()
        for a,m in d.items():
            e[a+1]+=p*m
            e[a]+=(8-p)*m
        d=e
    return d

def evaluate(ps,c,h):
    times=[0]*41
    groups={}
    p=ps[-1]
    for (t,n),m in first(ps,h).items():
        tail=ps[t:] if t else ()
        times[t]+=m*8**len(tail)
        key='none' if not t else 'early' if not c or t<c else 'detected'
        row=groups.setdefault(key,[0]*7)
        for a,v in suffix(tail).items():
            mass=m*v
            row[0]+=mass
            for j,(x,d) in enumerate(forecasts(t,n,a,len(tail)-a)):
                risk=Fraction(p*(d-x)**2+(8-p)*x*x,8*d*d)
                row[1+j]+=mass*round(10**12*risk)
                if c and 2*x<d and risk<Fraction(1,4):row[4+j]+=mass
    if sum(times)!=M or sum(g[0] for g in groups.values())!=M:raise ValueError('mass')
    if len(set(groups["none"][1:4]))!=1 or len(set(groups["none"][4:7]))!=1:raise ValueError("no alarm divergence")
    waits=None
    if c:
        den=M-sum(times[1:c])
        positive=sum(times[c:])
        total=sum((i-c+1)*times[i] for i in range(c,41))
        waits=[den,positive,sum(times[c:c+8]),total,total+(41-c)*times[0]]
    return dict(times=times,groups=groups,waits=waits)

if __name__=='__main__':
    budget=[]
    for h in range(1,42):
        fa=sum(m*8**(40-t) for (t,n),m in first((5,)*40,h).items() if t)
        budget.append(fa)
        if 20*fa<=M:break
    out={str(c):evaluate(tuple(3 if c and i>=c else 5 for i in range(1,41)),c,h) for c in [0,9,21,33]}
    out['null']=evaluate((4,)*40,0,h)
    print(json.dumps(dict(budget=budget,cells=out),sort_keys=True))
