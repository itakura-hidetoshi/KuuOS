"""Acquire short probes from residual training pairs. Evaluation uses frozen batches."""
from ladder_v10 import reach,move,exact
import json
from pathlib import Path
from functools import lru_cache
from collections import Counter
z,s,b=[json.loads(Path(n+'.json').read_text()) for n in ('bank12','short13','bridge13')]
X=list(map(reach,z['names']))
shifted={reach(h) for a,c,_ in b['rows'] for h in (a,c)}
train=[(i,j) for i,j,*_ in s['train']]
test=[(i,j) for i,j,*_ in s['test']]
assert not set(sum(train,()))&set(sum(test,()))
clean=[k for k,(i,j) in enumerate(test) if X[i] not in shifted and X[j] not in shifted]
gate=lru_cache(120000)(exact)
@lru_cache(None)
def read(i,q):
    x=X[i]
    for c in q:x=move(x,c,gate(x))
    return gate(x)
def split(rows,q):
    return sum(1<<k for k,(i,j) in enumerate(rows) if read(i,q)!=read(j,q))
qs=s['order']+[r[2] for r in b['rows']]
assert len(set(qs))==83
cols=[split(train,q) for q in qs]
def union(v):
    a=0
    for t in v:a|=t
    return a
phases=[24,83]
trials=[]
# No test labels drive candidate generation or the stopping rule.
for step in range(4):
    old=union(cols)
    todo=[k for k in range(len(train)) if not old>>k&1]
    candidates=sorted({m+q for q,t in zip(qs,cols) if t and len(q)<16 for m in '01'}-set(qs)-set(z['Q']),key=lambda q:(len(q),q))
    block=[train[k] for k in todo]
    add=[(q,split(block,q)) for q in candidates]
    gains=union(v for q,v in add)
    trials.append([len(candidates),len(block),gains.bit_count()])
    if not gains:break
    while gains:
        q,v=max(add,key=lambda p:((p[1]&gains).bit_count(),-len(p[0])))
        gains&=~v
        qs.append(q)
        cols.append(split(train,q))
    assert union(cols)!=old
    phases.append(len(cols))
print('FROZEN',phases,trials,flush=True)
hold=[split(test,q) for q in qs]
out=dict(q=qs,train=list(map(hex,cols)),test=list(map(hex,hold)),clean=clean,phases=phases,trials=trials)
Path('matrix14.json').write_text(json.dumps(out,sort_keys=True)+'\n')
print('PHASES',[(n,union(cols[:n]).bit_count(),union(hold[:n]).bit_count()) for n in phases])
