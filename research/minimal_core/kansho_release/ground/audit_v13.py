"""Post-hoc accounting only. Never feed test labels back to the frozen method."""
from ladder_v10 import reach,move,exact
from pathlib import Path
from functools import lru_cache
import json
z=json.loads(Path('bank12.json').read_text())
s=json.loads(Path('short13.json').read_text())
t=json.loads(Path('bridge13.json').read_text())
X=list(map(reach,z['names']))
held={X[i] for a,b,_,_ in s['test'] for i in (a,b)}
shifted={reach(h) for a,b,_ in t['rows'] for h in (a,b)}
qs=s['order']+[r[2] for r in t['rows']]
gate=lru_cache(120000)(exact)
@lru_cache(None)
def code(i):
    m=0
    for j,w in enumerate(qs):
        x=X[i]
        for b in w:x=move(x,b,gate(x))
        if gate(x):m|=1<<j
    return m
base=list(map(lambda x:int(x,16),z['codes']))
from collections import defaultdict
def signatures(mask):
    sub=defaultdict(set)
    for i,j,*_ in s['train']+s['test']:
        sub[base[i]].update([code(i)&mask,code(j)&mask])
    return len(set(base))+sum(len(v)-1 for v in sub.values())
M=(1<<len(qs))-1
short=(1<<24)-1
targets=[code(i)^code(j) for i,j,*_ in s['train']+s['test'] if code(i)!=code(j)]
def shrink(order):
    m=M
    for j in order:
        u=m^(1<<j)
        if all(u&v for v in targets):m=u
    assert signatures(m)==signatures(M)
    return [j for j in range(len(qs)) if m>>j&1]
a=shrink(sorted(range(len(qs)),key=lambda i:-len(qs[i])))
row=dict(overlap=len(held&shifted),new_anchors=len(shifted),classes=[signatures(m) for m in [0,short,M^short,M]],
         posthoc=a,posthoc_bits=sum(len(qs[i]) for i in a))
def residual(mask):
    trials=solved=0
    for i,j,_,_ in s['test']:
        if X[i] in shifted or X[j] in shifted:continue
        trials+=1
        solved+=int(bool((code(i)^code(j))&mask))
    return [trials,solved]
row['excluded_replay']=[residual(m) for m in [short,M^short,M]]
print(row['excluded_replay'])
Path('audit13.json').write_text(json.dumps(row,sort_keys=True)+'\n')
