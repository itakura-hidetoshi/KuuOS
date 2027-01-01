"""Preserve stalled syntax as candidates, never as certified improvements."""
from ladder_v10 import reach,move,exact
from pathlib import Path
from functools import lru_cache
import json
from itertools import product
z,s,m=[json.loads(Path(n+'.json').read_text()) for n in ('bank12','short13','matrix14')]
X=list(map(reach,z['names']))
gate=lru_cache(140000)(exact)
@lru_cache(12000)
def read(i,q):
    x=X[i]
    for b in q:x=move(x,b,gate(x))
    return gate(x)
def split(which,w,mask):
    return sum(1<<k for k,(i,j,*_) in enumerate(s[which]) if (mask>>k)&1 and read(i,w)!=read(j,w))
Q=m['q'].copy()
def full(which):return (1<<len(s[which]))-1
tr=list(map(lambda x:int(x,16),m['train']))
left=full('train')
for x in tr:left&=~x
starts=sorted({c+w for w,h in zip(Q,tr) if h and len(w)<16 for c in '01'}-set(Q)-set(z['Q']))
assert len(starts)==48 and all(not split('train',w,left) for w in starts)
history=[]
frozen=set(Q)|set(z['Q'])|set(starts)
# A failed one-step probe may still be useful as the suffix of a successful word.
for depth in (1,2,3):
    candidates=sorted({''.join(p)+w for p in product('01',repeat=depth) for w in starts}-frozen,key=lambda w:(len(w),w))
    frozen.update(candidates)
    scores={w:split('train',w,left) for w in candidates}
    before=left.bit_count()
    start=len(Q)
    while scores:
        w=max(scores,key=lambda u:((scores[u]&left).bit_count(),-len(u)))
        if not scores[w]&left:break
        left&=~scores.pop(w)
        Q.append(w)
        tr.append(split('train',w,full('train')))
    history.append([depth,len(candidates),len(Q)-start,before-left.bit_count()])
    m['phases'].append(len(Q))
print('LOCK',history,flush=True)
m['test']+=[hex(split('test',w,full('test'))) for w in Q[len(m['q']):]]
m.update(train=list(map(hex,tr)),q=Q,history=history)
Path('extended14.json').write_text(json.dumps(m,sort_keys=True)+'\n')
