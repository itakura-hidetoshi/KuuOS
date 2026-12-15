"""Post-hoc conditional expectation audit. Copyright Hidetoshi Itakura. Apache-2.0."""
from fractions import Fraction as F
from functools import lru_cache
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
import r85ie2_holdout as E
D=E.D
q=D.factors()

def score(w,v,edges,depth):
    if not depth:
        return F(0)
    o,i=D.pick(w,edges,q)
    rest=tuple(x for x in edges if x[0]!=o)
    return sum(F(sum(u),4*sum(v))*(int(y>0)+score(D.branch(w,q['Y',i],y),u,rest,depth-1))
               for y in D.SIGNS for u in [D.branch(v,q['Y',i],y)])

@lru_cache(None)
def realized(p,m):
    w=D.initial(p)
    v=tuple(int(i==m) for i in (1,0,-1) for _ in range(8))
    base=score(w,v,D.ORD,3)
    D.need(base==F(51,32),"base")
    return sum(F(sum(u),4*sum(v))*score(D.branch(w,q['X',0],x),u,D.ORD,3)
               for x in D.SIGNS for u in [D.branch(v,q['X',0],x)])-base

def assess(T,c,mode):
    tab,opt=E.table(T,6,c)
    @lru_cache(None)
    def go(n,a):
        p=(5**a*3**(n-a),4**n,3**a*5**(n-a))
        if not tab[n,a]:
            if E.gain(p)<=c:
                return F(0)
            return sum(realized(p,mode(t))-c for t in range(n,T))
        r=F(4+mode(n),8)
        return -c+r*go(n+1,a+1)+(1-r)*go(n+1,a)
    return go(0,0)

for T,c in [(26,E.C),(27,E.C),(64,E.C),(64,E.C/2),(64,E.C*2)]:
    v=[assess(T,c,lambda t:m) for m in (1,0,-1)]
    opt=E.table(T,6,c)[1]
    D.need(sum(v)/3==opt,"prior average")
    print(T,c,[float(x) for x in v],float(opt),float(assess(T,c,lambda t:1 if t<T//2 else -1)))
