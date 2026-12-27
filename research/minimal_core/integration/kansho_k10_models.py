"""K10 finite checks of the research models. No external actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
mix,require=k['mix'],k['require']
ref=sys.argv[1]=='reference'
g=k['graph'](ref)
stats=Counter()
digest=hashlib.sha256()
def record(v):
    digest.update(repr(v).encode())


from itertools import product
def sym(k,t):
    for _ in range(k):t=('sym',t)
    return t
def tree(i,j,k):return sym(k,('compose',sym(i,('exchange',)),sym(j,('exchange',))))
def decode(t):
    if t[0]=='sym':return [not x for x in decode(t[1])[::-1]]
    if t[0]=='exchange':return [True]
    return decode(t[1])+decode(t[2])
# Constrained constructor vocabulary, fixed root and observed physical trace.
catalog=[tree(i,j,k) for i,j,k in product(range(4),range(4),range(2))]
plans=[decode(t) for t in catalog]
require(len(set(catalog))==32 and len(set(map(tuple,plans)))==4)
for root in range(32):
    tri=sorted((root,a,b) for a in g[root] for b in g[root]&g[a])
    for a,b in product(tri,repeat=2):
        for ix,t in enumerate(catalog):
            code=catalog.index(t) if ref else ix
            restored=catalog[code] if ref else tree(code//8,code//2%4,code%2)
            require(restored==t and code<32)
            orig=[w if f else (w[0],w[2],w[1]) for w,f in zip((a,b),plans[ix])]
            require(all(w in tri for w in orig))
            record((a,b,code));stats['roundtrip']+=1
        stats['fibers']+=1
# All systems of three possible worlds and three actions.
for row in product(range(8),repeat=3):
    if ref:
        viable=all(any(mask&(1<<j) for j in range(3)) for mask in row)
        shared=any(all(mask&(1<<j) for mask in row) for j in range(3))
    else:
        viable=all(row);shared=bool(row[0]&row[1]&row[2])
    tag='reuse' if shared else 'ask' if viable else 'obstacle'
    stats[tag]+=1;record(tag)
    if tag=='ask' and all(x&y for x,y in [(row[0],row[1]),(row[1],row[2]),(row[2],row[0])]):
        stats['pairwiseFails']+=1
# Single slot with separate input stream. Incoming countdown pair provides the current identity.
for n in range(1024):
    question=(n+1,n)
    require(question[0]>=n+1>question[1])
    stats['births']+=1;record(question)
    del question
# Compare live version checks with blind retention. All replies in one tick refer to its snapshot.
def reach(adj,root):
    z={root}
    while True:
        w=z.union(*(adj[x] for x in z))
        if w==z:return w
        z=w
for seed in range(32):
    root=seed
    for mode in ('delay','cut'):
        cache={};version={};last=None
        for t in range(80):
            epoch=min(t//8,6)
            graph=[{b for b in g[a] if mix(seed+epoch*32,a,b)%100>=54} for a in range(32)]
            exact=reach(graph,root)
            pending={root};seen=set();stale=set()
            while pending:
                x=min(pending) if ref else max(pending)
                pending.remove(x)
                seen.add(x)
                if (mode=='cut' and x==(root if seed%2 else (root+3)%32)) or mix(seed+100,x,t)%100<7:
                    stale.add(x);continue
                if version.get(x)!=epoch:
                    cache[x]=graph[x];version[x]=epoch
                pending.update(cache[x]-seen)
            require(seen<=exact)
            if stale:stats[mode+'_hold']+=1
            else:
                require(seen==exact)
                stats[mode+'_cert']+=1
                if last is not None and last!=seen:stats[mode+'_revision']+=1
                last=seen
            blind=reach([cache.get(x,set()) for x in range(32)],root)
            stats[mode+'_blindFalse']+=blind!=exact
            record((sorted(seen),bool(stale),sorted(blind)))
# Compatible pair-support restrictions and irreversible strict extension.
for seed in range(64):
    edges={x:{y for y in g[x] if mix(seed,x,y)%4} for x in range(32)}
    need={(x,y) for x in edges for y in edges if x==y or (len(edges[x])==len(edges[y]) and edges[x]!=edges[y])}
    support={q for q in need if mix(seed,*q)%2}
    charts=[{q for q in need if len(edges[q[0]])==d} for d in range(7)]
    family=[support&c for c in charts]
    glued={q for q in need if any(q in a for a in family)} if ref else set.union(*family)
    require(glued==support and not need<=support)
    stats['descent']+=1;record(sorted(glued))
# Costs for every horizon via value iteration and threshold enumeration.
cert=runpy.run_path(str(Path(__file__).with_name('kansho_k10_cert_r1.py')))
c=cert['find'](ref);fee=cert['fee']
v=[0,0]
for n in range(1,257):
    def value(x):
        if ref:
            return next(b for b in range(14*n+1) if all(any(fee(x,r,p)+v[p]<=b for p in range(2)) for r in range(2)))
        return max(min(fee(x,r,p)+v[p] for p in range(2)) for r in range(2))
    v=list(map(value,range(2)))
    for x in range(2):require(n*c['gain']+c['bias'][x]-max(c['bias'])<=v[x]<=n*c['gain']+c['bias'][x])
    record(v)
print(json.dumps(dict(stats=stats,certificate=c,prefix256=v,digest=digest.hexdigest()),sort_keys=True))
