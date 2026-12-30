"""Exact selection in a finite dictionary; test labels used only after freezing
train-only choices and for a separate post-hoc all-bank certificate."""
import json
from pathlib import Path
from functools import lru_cache
from collections import Counter
d=json.loads(Path('extended14.json').read_text())
q=d['q']
a,b=[[int(x,16) for x in d[k]] for k in ('train','test')]
clean=sum(1<<i for i in d['clean'])
def union(xs):
    v=0
    for x in xs:v|=x
    return v
def bits(v):
    while v:
        t=v&-v
        yield t.bit_length()-1
        v-=t
def metrics(ids):
    x=union(a[i] for i in ids)
    y=union(b[i] for i in ids)
    return [len(ids),sum(len(q[i]) for i in ids),x.bit_count(),y.bit_count(),(y&clean).bit_count()]
def minimum(cols,closure):
    # For generator closure include each missing suffix as a paid node.
    base=set(json.loads(Path('bank12.json').read_text())['Q'])
    need=[]
    for w in q[:len(cols)]:
        t={w}
        if closure:
            while w[1:] not in base:
                w=w[1:]
                t.add(w)
        need.append(t)
    edges={sum(1<<i for i,v in enumerate(cols) if v>>j&1) for j in bits(union(cols))}
    edges=[u for u in sorted(edges,key=lambda x:(x.bit_count(),x)) if not any(v!=u and v&u==v for v in edges)]
    forced={next(bits(x)) for x in edges if x.bit_count()==1}
    print('ROOT',len(cols),closure,len(edges),len(forced),flush=True)
    def wordset(ids):return set().union(*(need[i] for i in ids))
    def key(t):return len(t),sum(map(len,t))
    # Memoize only paid words which can be used by remaining choices.
    @lru_cache(None)
    def future(rem):
        return frozenset(wordset(bits(union(rem))))
    @lru_cache(None)
    def solve(rem,paid):
        if not rem:return (0,0,())
        def choice(i):
            other=tuple(e for e in rem if not(e>>i&1))
            n,c,path=solve(other,(paid|need[i])&future(other))
            t=need[i]-paid
            return (n+len(t),c+sum(map(len,t)),(i,)+path)
        return min(choice(i) for i in bits(rem[0]))
    n,c,path=solve(tuple(edges),frozenset())
    best=set(path)
    cost=(n,c)
    nodes=solve.cache_info().currsize
    assert key(wordset(best))==cost
    assert union(cols[i] for i in best)==union(cols)
    return dict(indices=sorted(best),nodes=nodes,cost=cost,score=metrics(sorted(best)),forced=len(forced),
                auxiliary=sorted(wordset(best)-{q[i] for i in best}))
if __name__=='__main__':
    p=[metrics(range(n)) for n in d['phases']]
    print(p)
    fits=[minimum(a[:n],False) for n in d['phases']]
    joint=[x|(y<<363) for x,y in zip(a,b)]
    result=dict(phases=p,training=fits,posthoc=[minimum(joint[:n],c) for n in [83,len(q)] for c in (False,True)])
    Path('reduce14.json').write_text(json.dumps(result,sort_keys=True)+'\n')
