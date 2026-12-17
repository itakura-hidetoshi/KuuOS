"""Repeated research composition of R85K axis updates and R85L choice."""
from functools import cache
from itertools import permutations,product
from collections import Counter
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85l_disclosure import Filters,signal,decision

@cache
def select(w,k,order):
    candidates=decision(list(map(signal,w)),k)
    return (tuple(candidates),next(i for i in order if i in candidates))

@cache
def advance(w,i,y):
    f=Filters()
    f.axes=list(w)
    f.forecast(i,1)
    f.observe(y)
    return tuple(f.axes)

def prefixes():
    c=Counter()
    for h in product((-1,1),repeat=9):
        f=Filters()
        for t,y in enumerate(h):
            f.forecast(t%3,1)
            f.observe(y)
        c[tuple(f.axes)]+=1
    return c

@cache
def diff(w,v,s):
    post=mean=False
    for j,(a,b) in enumerate(zip(w,v)):
        if j==s:continue
        post |= any(x*sum(b)!=y*sum(a) for x,y in zip(a,b))
        mean |= (a[0]-a[2])*sum(b)!=(b[0]-b[2])*sum(a)
    return post,mean

def run(prefix,k,s):
    cnt=[0]*16
    for w,n in prefix.items():
        reset=tuple((1,1,1) if i==s else a for i,a in enumerate(w))
        for p in permutations(range(3)):
            for table in product((-1,1),repeat=6):
                b,f,r=w,reset,reset
                same=True
                for t in range(3):
                    cb,ib=select(b,k,p)
                    cf,ip=select(f,k,p)
                    ir=select(r,k,p)[1]
                    cnt[3*t]+=n*(cb!=cf)
                    cnt[3*t+1]+=n*(ib!=ip)
                    cnt[3*t+2]+=n*(ip!=ir)
                    if t==2:break
                    same &= ib==ip
                    b=advance(b,ib,table[3*t+ib])
                    f=advance(f,ip,table[3*t+ip])
                    r=advance(r,ib,table[3*t+ib])
                    if diff(b,r,s)[0] or (same and f!=r):
                        raise ValueError('fixed action leakage')
                    post,mean=diff(f,r,s)
                    cnt[9+2*t]+=n*post
                    cnt[10+2*t]+=n*mean
                for j,(a,d) in enumerate(((f,r),(r,f))):
                    mix=tuple(a[i] if i==s else d[i] for i in range(3))
                    cnt[13+j]+=n*(select(a,k,p)[1]!=select(mix,k,p)[1])
                cnt[15]+=n
    if cnt[15]!=196608 or cnt[0]!=(488,344)[k]*384:
        raise ValueError('R85M mismatch')
    return cnt

if __name__=='__main__':
    histories=prefixes()
    print(json.dumps({name:[run(histories,k,s) for s in range(3)]
                      for k,name in enumerate(('law','state'))},sort_keys=True))
