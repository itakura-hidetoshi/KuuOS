"""Turn training successes into consecutive V10-compatible one-bit rounds."""
from pathlib import Path
from functools import lru_cache
import json
from ladder_v10 import move,exact,reach
z=json.loads(Path('bank12.json').read_text())
s=json.loads(Path('short13.json').read_text())
q0=sorted(z['Q'],key=lambda w:(len(w),w))
names=z['names']
cache={h:reach(h) for h in names}
initial=dict(zip(names,z['codes']))
@lru_cache(None)
def state(h):
    if h in cache:return cache[h]
    u=state(h[:-1])
    return move(u,h[-1],gate(u))
gate=lru_cache(100000)(exact)
@lru_cache(None)
def read(h,q):
    u=state(h)
    for c in q:u=move(u,c,gate(u))
    return gate(u)
added=[]
def diff(a,b):
    groups=[added]
    if a not in initial or b not in initial or initial[a]!=initial[b]:groups.append(q0)
    return next((q for group in groups for q in group if read(a,q)!=read(b,q)),None)
rows=[]
cases=[]
for w in s['order']:
    hits=[(names[i],names[j]) for i,j,_,_ in s['train'] if read(names[i],w)!=read(names[j],w)]
    for x,y in hits:
        if diff(x,y) is not None:continue
        start=len(rows)
        # Each step strictly decreases the first prefix at which signatures diverge.
        d=len(w)+1
        while diff(x,y) is None:
            for k in range(1,d):
                q=diff(x+w[:k],y+w[:k])
                if q is not None:break
            else:raise AssertionError('no progress')
            d=k
            a,b=x+w[:k-1],y+w[:k-1]
            r=w[k-1]+q
            assert diff(a,b) is None and r not in q0 and r not in added
            assert read(a,r)!=read(b,r) and r[1:] in q0+added
            rows.append([a,b,r])
            added.append(r)
        cases.append([x,y,w,start,len(rows)])
n=sum(diff(names[i],names[j]) is not None for i,j,_,_ in s['test'])
print('BRIDGED',len(cases),len(rows),n,flush=True)
eligible=set()
for i,j,_,_ in s['test']:
    if any(read(names[i],q)!=read(names[j],q) for q in s['order']):eligible.add((i,j))
def evaluate(qs):
    seen=set()
    calls=length=0
    for i,j,_,_ in s['test']:
        for q in qs:
            calls+=1
            length+=len(q)
            if read(names[i],q)!=read(names[j],q):
                seen.add((i,j))
                break
    return dict(solved=len(seen),novel=len(seen-eligible),retained=len(seen&eligible),calls=calls,bits=length)
out=dict(cases=cases,rows=rows,held=n,short=evaluate(s['order']),all=evaluate(added),
         first24=evaluate(added[:24]),both=evaluate(s['order']+added))
print('MEASURE',out['short'],out['all'],out['first24'],out['both'])
Path('bridge13.json').write_text(json.dumps(out,sort_keys=True)+'\n')
