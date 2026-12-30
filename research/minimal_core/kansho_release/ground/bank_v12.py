"""Joint truth table with witnessed transitions. Invoke from ground/."""
from ladder_v10 import words,move,exact
from pathlib import Path
import json
from functools import lru_cache
from collections import defaultdict
base=words+[r[2] for r in json.loads(Path('frontier10.json').read_text())['rows']]
z=json.loads(Path('edge11.json').read_text())
A=base+[r[2] for s in z['inc'] for r in s['added']]
B=base+[r[2] for r in z['fixed']['added']]
Q=list(dict.fromkeys(A+B))
assert (len(A),len(B),len(Q))==(326,329,428)
@lru_cache(80000)
def gate(s):return exact(s)
def advance(s,b,g):
    a,y,c,k=s
    if g:
        if b=='1':c*=3
        else:a*=3
        y*=2
    m=a+y+c
    v=21*a+m,21*y+m,21*c+m,0 if g else k+1
    return v
states=[(1,1,1,0)]
ids={states[0]:0}
names=['']
edges=[]
for i,s in enumerate(states):
    if len(names[i])>12:break
    row=[]
    for b in '01':
        v=advance(s,b,gate(s))
        assert v==move(s,b,gate(s))
        if v not in ids:
            ids[v]=len(states)
            states.append(v)
            names.append(names[i]+b)
        row.append(ids[v])
    edges.append(row)
trie={}
for j,w in enumerate(Q):
    t=trie
    for b in w:t=t.setdefault(b,{})
    t['end']=1<<j
def signature(s,t):
    g=(s[3]==3 if s[3] else gate(s))
    v=t.get('end',0) if g else 0
    for b in '01':
        if b in t:v|=signature(advance(s,b,g),t[b])
    return v
codes=[]
for i,s in enumerate(states):
    codes.append(signature(s,trie))
    if i%250==0:print('STATE',i,flush=True)
assert len(edges)==1213
def check(ql):
    mask=sum(1<<Q.index(w) for w in ql)
    table={}
    for i,(u,v) in enumerate(edges):
        pair=(codes[u]&mask,codes[v]&mask)
        assert table.setdefault(codes[i]&mask,pair)==pair
    return len(table)
counts=[check(x) for x in (A,B,Q)]
assert counts[:2]==[1025,1030]
# Record a table entry contradicted by a newly reached state.
def extend():
    seen={}
    for i,s in enumerate(states):
        j=seen.setdefault(codes[i],i)
        if j==i or j>=len(edges):continue
        for b in '01':
            y=advance(s,b,gate(s))
            diff=codes[edges[j][int(b)]]^signature(y,trie)
            if diff:
                k=(diff&-diff).bit_length()-1
                assert b+Q[k] not in Q
                return [names[j],names[i],b,Q[k]]
    return None
witness=extend()
print('JOINT',counts,witness,flush=True)
Path('bank12.json').write_text(json.dumps(dict(Q=Q,B=[Q.index(q) for q in B],names=names,
    codes=[hex(c) for c in codes],edges=edges,counts=counts,witness=witness),separators=(',',':'))+'\n')
