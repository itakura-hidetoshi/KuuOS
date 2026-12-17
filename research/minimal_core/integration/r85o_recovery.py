"""Exact path masses. Only the selected sign is exposed."""
from functools import cache
from fractions import Fraction
from itertools import permutations
import sys,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85n_loop import prefixes,select,advance,Filters

@cache
def loss(w,h):
    f=Filters()
    f.axes[0]=w
    n,d=f.forecast(0,1)[2]
    return round(Fraction(10**12*((4+h)*(d-n)**2+(4-h)*n*n),8*d*d))

@cache
def score(x,laws):
    v=[loss(a,b) for a,b in zip(x,laws)]
    return sum(v),v[0],int(x[0][0]<x[0][2])

def compute(hist,pre,laws,k,arm):
    rows=[[0]*4 for _ in range(7)]
    damage=[0]*3
    recovery=[0]*6
    def walk(x,guide,t,m,eligible,last,hits):
        total,first,negative=score(x,laws)
        full=m*8**(6-t)
        v=rows[t]
        v[0]+=full*total
        v[1]+=full*first
        v[2]+=full*negative
        v[3]+=full*hits
        good=total<=target
        if eligible and good and last:
            recovery[t-2]+=full
            eligible=False
        if t==6:
            if eligible:recovery[-1]+=m
            return
        i=p[t%3] if arm=='C' else select(guide if arm=='R' else x,k,p)[1]
        for y in (-1,1):
            walk(advance(x,i,y),advance(guide,i,y) if arm=='R' else None,
                 t+1,m*(4+y*laws[i]),eligible,good,hits+(i==0))
    for w,n in hist.items():
        mass=n
        for a,b,c in w:
            mass*=a if pre else b
        target=score(w,laws)[0]
        start=w if arm=='B' else ((1,1,1),*w[1:])
        diff=score(start,laws)[0]-target
        damage[1+(diff>0)-(diff<0)]+=mass*6*8**6
        for p in permutations(range(3)):
            walk(start,w,0,mass,diff>0,False,0)
    if sum(damage)!=6*8**15 or sum(recovery)!=damage[2]:
        raise ValueError('mass')
    return dict(rows=rows,damage=damage,recovery=recovery)

if __name__=='__main__':
    hist=prefixes()
    out={}
    for env,pre,laws in [('stable',1,(1,1,1)),('flip',1,(-1,1,1)),('null',0,(0,0,0))]:
        for k,rule in enumerate(('law','state')):
            for arm in 'BFRC':
                out['/'.join((env,rule,arm))]=compute(hist,pre,laws,k,arm)
    print(json.dumps(out,sort_keys=True))
