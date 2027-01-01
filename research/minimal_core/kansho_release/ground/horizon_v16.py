"""Freeze the length-15 holdout. Refine the entire parent relation, including old layers."""
from horizon_v15 import get,project,advance,groups,reach,move,exact,trie,signature
from hashlib import sha256
from functools import lru_cache
from pathlib import Path
import json

def layer():
    z=get('bank12')
    extra=get('extended14')['q']+[r[2] for r in get('close14')['repair']['rounds']]
    Q=z['Q']+extra+[r[2] for r in get('horizon15')['rounds']]
    assert len(set(Q))==len(Q)==693
    X=[(1,1,1,0)]
    ids={X[0]:0}
    names=['']
    edges=[]
    for i,x in enumerate(X):
        if len(names[i])>14:break
        row=[]
        for b in '01':
            y=advance(x,b,exact(x))
            assert y==move(x,b,exact(x))
            if y not in ids:
                ids[y]=len(X)
                X.append(y)
                names.append(names[i]+b)
            row.append(ids[y])
        edges.append(row)
    n=len(edges)
    assert n==3504 and names[:2060]==z['names']
    excluded=set(map(project,X[:n]))
    excluded.update(project(reach(h)) for a,b,_ in get('bridge13')['rows'] for h in (a,b))
    fresh=[i for i in range(n,len(X)) if project(X[i]) not in excluded]
    print('BOUNDARY',n,len(X),len(fresh),flush=True)
    # Extend to the suffix closure. Compute the fringe directly. Within
    # the known graph each bit is just a copy from a child at its suffix.
    words=list(dict.fromkeys(Q+[w[i:] for w in Q for i in range(1,len(w)+1)]))
    delta=[(int(w[0]),words.index(w[1:]),1<<j) for j,w in enumerate(words) if w]
    root=trie(words)
    C=[0]*len(X)
    assert words[0]==''
    for i in range(n,len(X)):
        C[i]=signature(X[i],root)
        if i%400==0:print('FRINGE',i,flush=True)
    for i in reversed(range(n)):
        assert min(edges[i])>i
        kids=[C[k] for k in edges[i]]
        C[i]=int(exact(X[i]))+sum(flag for b,k,flag in delta if kids[b]>>k&1)
    C=[v&((1<<693)-1) for v in C]
    assert len(set(C[:n]))==2683
    assert sha256(str(C[:n]).encode()).hexdigest()==get('horizon15')['digest']
    old=[v&((1<<428)-1) for v in C]
    held=[[names[i],names[j],hex((C[i]^C[j])>>428&((1<<111)-1))]
          for i,j in groups(old,fresh) if project(X[i])!=project(X[j])]
    return X,names,edges,Q,C,held

def refine(X,names,E,Q,C,held):
    n=len(E)
    @lru_cache(150000)
    def gate(x):return exact(x)
    def read(x,w):
        for b in w:x=advance(x,b,gate(x))
        return gate(x)
    def scan():
        return {(i,j,b) for i,j in groups(C,range(n)) for b in [0,1] if C[E[i][b]]!=C[E[j][b]]}
    def choose(edge):
        i,j,b=edge
        m=C[E[i][b]]^C[E[j][b]]
        w=Q[(m&-m).bit_length()-1]
        return len(w)+1,str(b)+w,i,j
    before=scan()
    assert all(j>=2060 for i,j,_ in before)
    out=dict(bank=len(X),parents=n,held=held,initial=len(set(C)),initial_conflicts=sorted(before))
    print('FIRST',len(held),len(before),out['initial'],flush=True)
    rows=[]
    pending=before
    seen=set(pending)
    calls=0
    while pending:
        _,w,i,j=min(map(choose,pending))
        assert w not in Q and C[i]==C[j] and read(X[i],w)!=read(X[j],w)
        # A singleton stays separate. Missing later bits there are never used
        # as witnesses since choose() consults the first differing bit.
        affected=sorted({i for p in groups(C,range(len(C))) for i in p})
        start=len(set(C))
        for k in affected:C[k]|=int(read(X[k],w))<<len(Q)
        calls+=len(affected)
        Q.append(w)
        assert C[i]!=C[j] and len(set(C))>start
        nxt=scan()
        assert not nxt&(seen-pending)
        new=nxt-seen
        rows.append([names[i],names[j],w,len(pending),len(nxt),len(new),
                     sum(j<2060 for i,j,b in new),len(set(C))])
        seen.update(nxt)
        pending=nxt
        if len(rows)%50==0:print('ROUND',len(rows),len(nxt),flush=True)
    table={}
    for i,(x,y) in enumerate(E):
        assert table.setdefault(C[i],(C[x],C[y]))==(C[x],C[y])
    out.update(rounds=rows,remaining=len(pending),unique_conflicts=len(seen),
               finish=len(set(C)),reads=calls,full=len(X)*len(rows))
    print('DONE',len(rows),len(seen),len(Q),len(set(C)),calls,len(X)*len(rows))
    Path('horizon16.json').write_text(json.dumps(out,sort_keys=True)+'\n')

if __name__=='__main__':refine(*layer())
