"""Group split before learning. The bank is pinned by the enclosing workflow."""
import json,sys
from pathlib import Path
from collections import defaultdict,Counter
from itertools import combinations
from functools import lru_cache
from ladder_v10 import reach,move,exact
z=json.loads(Path('bank12.json').read_text())
S=list(map(reach,z['names']))
G=lru_cache(90000)(exact)
def run(i,q):
    x=S[i]
    for b in q:x=move(x,b,G(x))
    return G(x)

def shortest(i,j,lim):
    layer=[(S[i],S[j],'')]
    cost=0
    for d in range(lim+1):
        nxt=[]
        for a,b,w in layer:
            cost+=1
            g=G(a)
            if g!=G(b):return w,cost
            if d<lim:
                for t in ('01' if g else '0'):
                    nxt.append((move(a,t,g),move(b,t,g),w+t))
        layer=nxt
    return None,cost

groups=defaultdict(list)
for i,s in enumerate(z['codes']):groups[s].append(i)
train,test=[],[]
a,b,t,q=z['witness']
force=z['codes'][z['names'].index(a)]
for n,k in enumerate(sorted(k for k in groups if len(groups[k])>1)):
    (test if k==force or n%2 else train).extend(combinations(groups[k],2))
assert not set(sum(map(list,train),[]))&set(sum(map(list,test),[]))
def discover(pairs):
    return [(i,j,*shortest(i,j,12)) for i,j in pairs]
learn=discover(train)
def dictionary(rows):
    candidates=sorted({w for i,j,w,c in rows if w is not None},key=lambda q:(len(q),q))
    rem=set(range(len(rows)))
    coverage={}
    for w in candidates:
        coverage[w]={r for r,(i,j,q,_) in enumerate(rows) if q is not None and run(i,w)!=run(j,w)}
    order=[]
    while rem and candidates:
        w=max(candidates,key=lambda x:len(coverage[x]&rem))
        if not coverage[w]&rem:break
        order.append(w)
        rem-=coverage[w]
        candidates.remove(w)
    return order
order=dictionary(learn)
print('FROZEN',len(train),len(test),len(order),flush=True)
held=discover(test)
def measure(rows,qs):
    scores=Counter()
    for i,j,w,c in rows:
        for r,q in enumerate(qs,1):
            if run(i,q)!=run(j,q):
                assert w is not None and len(q)>=len(w)
                scores.update(hits=1,shortest=int(len(w)==len(q)),calls=r)
                break
        else:scores.update(calls=len(qs))
    return scores
# Matched query counts and lengths. Only permute bits within each probe.
controls=[s[::-1] for s in order]
compare=[]
for k in sorted({min(len(order),x) for x in [8,32,len(order)]}):
    compare.append(dict(k=k,trained=measure(held,order[:k]),reverse=measure(held,controls[:k])))
def hist(rows):return dict(Counter(str(len(w)) if w is not None else 'HOLD' for i,j,w,c in rows))
# Compare one-bit extension with exhaustive short-word search on a held-out subset.
new=sorted({bit+w for bit in '01' for w in z['Q']}-set(z['Q']),key=lambda q:(len(q),q))
long=[]
for i,j,w,c in [r for r in held if r[2] is not None][:24]:
    first=next((u for u in new if run(i,u)!=run(j,u)),None)
    assert first is None or len(first)>=len(w)
    long.append([i,j,w,first])
out=dict(train=learn,test=held,order=order,train_hist=hist(learn),test_hist=hist(held),compare=compare,extension=long)
Path('short13.json').write_text(json.dumps(out,sort_keys=True,separators=(',',':'))+'\n')
print('SUMMARY',out['train_hist'],out['test_hist'],compare,flush=True)
