"""Response-only queries after hidden losses in the pinned proof dependency graph."""
from select_v11 import plan,cases_of,measure
from functools import lru_cache
from retain_v10 import read_edges,cut
from pathlib import Path
from itertools import combinations
import json
d=json.loads(Path('retain10.json').read_text())['cache']
pool=sorted(set.union(*map(set,d['first'])))
ns,r=read_edges(Path('trace.tsv').read_text().splitlines())
graph={x:r['PROOFEDGE',x]&ns for x in ns}
tests=[x for x in sorted(ns) if graph[x]]
anc=[set(cut(graph,x))&set(pool) for x in tests]
assert len(tests)==66
# Only pre-existing proof goals are observable. Leaf identities are hidden.
def test(k):
    lost=list(combinations(pool,k))
    sig=[tuple(not s.intersection(l) for s in anc) for l in lost]
    unique=list(dict.fromkeys(sig))
    return dict(cases=len(lost),classes=len(unique),
        fixed=plan(sig,'fixed'),adaptive=plan(sig,'adaptive'),
        effects_fixed=plan(unique,'fixed'),effects_active=plan(unique,'adaptive'))
work=[]
for g,b in cases_of([cut(graph,x) for x in tests]):
    u,v=measure(g,b),measure(g,b[::-1])
    due={x:min(a[x] for a in (u,v) if x in a) for x in u.keys()|v.keys()}
    work.append((g,sorted(due,key=lambda x:(due[x],x)),due))
@lru_cache(None)
def fail(z):
    misses=0
    for g,order,due in work:
        hit=set(z)
        t=0
        for x in order:
            if x in hit:continue
            t+=1
            if not g[x]<=hit or t>due[x]:
                misses+=1
                break
            hit.add(x)
    return misses
def cache():
    # Optimize size, worst deadline failures, then cumulative missed
    # declarations, then cumulative number of raw leaf acquisitions for repair.
    a=[]
    for n in range(5,12):
        rows=[]
        for c in combinations(pool,n):
            s=frozenset(c)
            if fail(s):continue
            # Shared cache loss is sampled from all pairs in the same pool,
            # keeping the denominator and tested pair identities fixed.
            bad=[]
            after=[]
            repair=[]
            for l in combinations(pool,2):
                t=s-set(l)

                bad.append(fail(t))
                # One repair before any deadline. Choose the lost item
                # restoring most deadlines.
                after.append(min(fail(t|{x}) for x in l))
                repair.append(len(s.intersection(l)))
            rows.append((max(bad),sum(bad),max(after),sum(after),sum(repair),c))
        best=min(rows)
        a.append([n,*best])
    return a
def augment():
    losses=[frozenset(c) for k in (1,2) for c in combinations(pool,k)]
    impacts=[tuple(bool(l&s) for s in anc) for l in losses]
    diff=sorted({tuple(sorted(a^b)) for i,a in enumerate(losses) for j,b in enumerate(losses[:i]) if impacts[i]==impacts[j]})
    for k in range(12):
        good=[c for c in combinations(pool,k) if all(set(c)&set(t) for t in diff)]
        if good:break
    sig=[v+tuple(x in l for x in good[0]) for v,l in zip(impacts,losses)]
    assert len(set(sig))==66
    return dict(clauses=[[pool.index(x) for x in t] for t in diff],pool=pool,initial=len(set(impacts)),minimum=k,
        solutions=len(good),chosen=good[0],fixed=plan(sig,'fixed'),adaptive=plan(sig,'adaptive'))
print(json.dumps(dict(augment=augment(),single=test(1),double=test(2),risk=cache()),sort_keys=True,indent=2))
