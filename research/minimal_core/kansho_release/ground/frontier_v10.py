"""Finite refinement. Failure to find a split in this bank is only HOLD."""
from ladder_v10 import words,obs,reach
from itertools import product
import json
base=list(words)
samples=[''.join(s) for i in range(9) for s in product('01',repeat=i)]
states=list(dict.fromkeys(map(reach,samples)))
names=dict(zip(map(reach,samples),samples))
def test(q):return tuple(obs(s,q) for s in states)
table={w:test(w) for w in base}
def groups():
    ids={}
    for i in range(len(states)):
        key=tuple(col[i] for col in table.values())
        ids.setdefault(key,[]).append(i)
    return list(ids.values())
start=len(groups())
rows=[]
tried=set()
order=list(base)
for q in order:
    for bit in '01':
        w=bit+q
        if w in table or w in tried:continue
        tried.add(w)
        col=test(w)
        blocks=groups()
        hit=next(((b[0],i) for b in blocks for i in b if col[i]!=col[b[0]]),None)
        if hit is not None:
            i,j=hit
            assert all(c[i]==c[j] for c in table.values()) and col[i]!=col[j]
            rows.append([names[states[i]],names[states[j]],w])
            table[w]=col
            order.append(w)
            assert len(groups())>len(blocks)
print('ADAPT',json.dumps(dict(histories=len(samples),states=len(states),before=start,
    after=len(groups()),added=len(rows),tested=len(tried),rows=rows,global_status='HOLD'),sort_keys=True))
