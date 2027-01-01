"""Incremental refinement on histories, without collapsing their witnesses."""
from ladder_v10 import words,reach,move,exact
from pathlib import Path
from functools import lru_cache
from collections import Counter
import json,sys
Q0=words+[row[2] for row in json.loads(Path('frontier10.json').read_text())['rows']]
assert len(set(Q0))==107 and '' in Q0
cached=lru_cache(160000)(exact)
def gate(s):return s[3]==3 if s[3] else cached(s)
def read(s,q):
    for b in q:s=move(s,b,gate(s))
    return gate(s)

states=[(1,1,1,0)]
names=['']
index={states[0]:0}
edges=[]
def expand(depth):
    while len(edges)<len(states) and len(names[len(edges)])<=depth:
        i=len(edges)
        pair=[]
        for b in '01':
            v=move(states[i],b,gate(states[i]))
            if v not in index:
                index[v]=len(states)
                states.append(v)
                names.append(names[i]+b)
            pair.append(index[v])
        edges.append(pair)

Q=Q0.copy()
codes=[]
def update():
    for s in states[len(codes):]:
        codes.append(sum(int(read(s,q))<<j for j,q in enumerate(Q)))

def scan(n):
    seen={}
    bad=[]
    for i in range(n):
        key=codes[i]
        k=seen.setdefault(key,i)
        if k==i:continue
        for b in (0,1):
            d=codes[edges[k][b]]^codes[edges[i][b]]
            if d:
                j=(d&-d).bit_length()-1
                bad.append((str(b)+Q[j],k,i))
    return bad,len(seen)

def refine(depth,mode):
    expand(depth)
    update()
    n=len(edges)
    old,base=scan(n)
    added=[]
    while True:
        bad,count=scan(n)
        if not bad:break
        freq=Counter(r[0] for r in bad)
        q,k,i=bad[0] if mode=='first' else max(bad,key=lambda z:(freq[z[0]],-len(z[0])))
        assert q not in Q and q[1:] in Q and codes[k]==codes[i]
        assert read(states[k],q)!=read(states[i],q)
        added.append([names[k],names[i],q])
        for t,s in enumerate(states):codes[t]|=int(read(s,q))<<len(Q)
        Q.append(q)
    return dict(depth=depth,n=n,before=base,after=count,conflicts=len(old),added=added,total=len(Q))

limit=int(sys.argv[4])
inc=[refine(i,'freq') for i in range(8,limit+1)]
base_codes=[c & ((1<<len(Q0))-1) for c in codes]
Q=Q0.copy()
codes=base_codes
fixed=refine(limit,'first')
print('RESULT',json.dumps(dict(inc=inc,fixed=fixed,global_status='HOLD'),sort_keys=True))
