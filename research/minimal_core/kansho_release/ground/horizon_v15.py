"""First unseen layer of V14. Evaluate BEFORE using the new bank for repair."""
from ladder_v10 import reach, move, exact
from pathlib import Path
from itertools import combinations
from collections import defaultdict
from functools import lru_cache
from hashlib import sha256
from math import gcd
import json

def get(n):
    return json.loads(Path(n+'.json').read_text())

def project(s):
    a,b,c,k=s
    h=gcd(a,b,c)
    return a//h,b//h,c//h,k

def advance(s,b,g):
    a,y,c,k=s
    if g:
        if b=='1':c*=3
        else:a*=3
        y*=2
    m=a+y+c
    return 21*a+m,21*y+m,21*c+m,0 if g else k+1

def trie(words):
    t={}
    for j,w in enumerate(words):
        r=t
        for b in w:r=r.setdefault(b,{})
        r[2]=1<<j
    return t

def signature(s,t):
    g=exact(s)
    v=t.get(2,0) if g else 0
    for b in '01':
        if b in t:v|=signature(advance(s,b,g),t[b])
    return v

def groups(codes,indices):
    by=defaultdict(list)
    for i in indices:by[codes[i]].append(i)
    return [p for v in by.values() for p in combinations(v,2)]

def build():
    z=get('bank12')
    names=z['names'].copy()
    n=len(names)
    states=list(map(reach,names))
    index={x:i for i,x in enumerate(states)}
    assert len(index)==n==2060
    edges=[]
    for i in range(n):
        s=states[i]
        row=[]
        for b in '01':
            v=move(s,b,exact(s))
            assert v==advance(s,b,exact(s))
            if v not in index:
                index[v]=len(states)
                states.append(v)
                names.append(names[i]+b)
            row.append(index[v])
        edges.append(row)
    assert edges[:1213]==z['edges']
    old=z['Q']
    extra=get('extended14')['q']+[r[2] for r in get('close14')['repair']['rounds']]
    Q=old+extra
    assert len(Q)==len(set(Q))==556
    codes=[int(v,16) for v in z['codes']]
    root=trie(old)
    for i in range(n,len(states)):
        codes.append(signature(states[i],root))
        if i%250==0:print('LAYER',i,flush=True)
    excluded=set(map(project,states[:n]))
    excluded.update(project(reach(h)) for a,b,_ in get('bridge13')['rows'] for h in (a,b))
    fresh=[i for i in range(n,len(states)) if project(states[i]) not in excluded]
    held=[(i,j) for i,j in groups(codes,fresh) if project(states[i])!=project(states[j])]
    ext=trie(extra)
    for i,s in enumerate(states):codes[i]|=signature(s,ext)<<len(old)
    assert len(set(codes[:n]))==1668
    return states,names,edges,Q,codes,held

def repair(states,names,edges,Q,codes,held):
    n=len(edges)
    def scan():
        return {(i,j,b) for i,j in groups(codes,range(n)) for b in (0,1)
                if codes[edges[i][b]]!=codes[edges[j][b]]}
    def choose(t):
        i,j,b=t
        mask=codes[edges[i][b]]^codes[edges[j][b]]
        q=min((w for k,w in enumerate(Q) if mask>>k&1),key=lambda w:(len(w),w))
        return (len(q)+1,str(b)+q,i,j)
    @lru_cache(140000)
    def gate(x):return exact(x)
    def read(x,w):
        for b in w:x=advance(x,b,gate(x))
        return gate(x)
    before=scan()
    assert all(j>=1213 for i,j,_ in before)
    result=dict(bank=len(states),parents=n,initial=len(set(codes)),initial_conflicts=sorted(before),
                held=[[names[i],names[j],hex((codes[i]^codes[j])>>428)] for i,j in held])
    print('BEFORE',len(before),len(held),result['initial'],flush=True)
    rows=[]
    active=before
    seen=set(before)
    while active:
        _,w,i,j=min(map(choose,active))
        assert w not in Q and w[1:] in Q and codes[i]==codes[j]
        start=len(set(codes))
        for k,s in enumerate(states):codes[k]|=int(read(s,w))<<len(Q)
        assert codes[i]!=codes[j] and len(set(codes))>start
        Q.append(w)
        nxt=scan()
        new=nxt-seen
        assert not (nxt & (seen-active))
        seen.update(nxt)
        rows.append([names[i],names[j],w,len(active),len(nxt),len(new),
                     sum(j<1213 for i,j,b in new),len(set(codes))])
        active=nxt
        if len(rows)%25==0:print('ROUND',len(rows),len(nxt),flush=True)
    check={}
    for i,(l,r) in enumerate(edges):
        pair=codes[l],codes[r]
        assert check.setdefault(codes[i],pair)==pair
    result.update(rounds=rows,unique_conflicts=len(seen),finish=len(set(codes)),remaining=len(active),
                  digest=sha256(str(codes).encode()).hexdigest())
    print('FINAL',len(Q),len(rows),len(seen),result['finish'],flush=True)
    Path('horizon15.json').write_text(json.dumps(result,sort_keys=True)+'\n')

if __name__=='__main__':repair(*build())
