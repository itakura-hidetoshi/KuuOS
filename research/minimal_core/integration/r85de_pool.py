"""Unbounded interface, bounded search per call. Empty output is a hold."""
from pathlib import Path
import sys,json
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
from functools import lru_cache
from itertools import product
from math import gcd
independent=sys.argv[1]=='reference'
gate=slow if independent else exact
def norm(s):
    a,b,c,k=s
    g=gcd(a,b,c)
    return (a//g,b//g,c//g,k)
@lru_cache(None)
def obs(s):return bool(gate(s))
@lru_cache(None)
def step(s,i):return norm(move(s,str(i),obs(s)))
def domain(limit):
    seen={(1,1,1,0):''}
    front=list(seen)
    for _ in range(limit):
        nxt=[]
        for x in front:
            for i in (0,1):
                y=step(x,i)
                if y not in seen:
                    seen[y]=seen[x]+str(i)
                    nxt.append(y)
        front=nxt
    return seen
labels={}
@lru_cache(None)
def signature(x,d):
    if d<0:return -1
    if not d:return int(obs(x))
    a,b=(step(x,i) for i in (0,1))
    if independent:
        r=signature(b,d-1)
        l=signature(a,d-1)
    else:
        l=signature(a,d-1)
        r=signature(b,d-1)
    k=(d,obs(x),l,r)
    return labels.setdefault(k,len(labels)+2)
def separator(x,y,d):
    if d==0:
        assert obs(x)!=obs(y)
        return ''
    assert obs(x)==obs(y)
    for i in (0,1):
        a,b=step(x,i),step(y,i)
        if signature(a,d-1)!=signature(b,d-1):
            return str(i)+separator(a,b,d-1)
    raise ValueError('missing branch')
def search(states,d):
    bank={}
    for y in states:
        x=bank.setdefault(signature(y,d-1),y)
        if signature(x,d)!=signature(y,d):
            w=separator(x,y,d)
            assert len(w)==d
            if independent:
                # Direct raw replay of all strictly shorter words, including inert choices
                for j in range(d):
                    for t in product('01',repeat=j):
                        a,b=x,y
                        for i in t:
                            a,b=move(a,i,slow(a)),move(b,i,slow(b))
                        assert slow(a)==slow(b)
            return [states[x],states[y],w]
    return None
budget=int(sys.argv[2])
states=domain(budget)
records=[search(states,d) for d in range(int(sys.argv[3])+1)]
print(json.dumps(dict(budget=budget,states=len(states),witnesses=records),sort_keys=True))
