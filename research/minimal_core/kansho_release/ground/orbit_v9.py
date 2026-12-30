"""Compute physical symmetries from incidence; never identify witnesses.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from itertools import combinations
from collections import Counter,deque
from replay_v2 import local_graph
from transversal_v6 import solve
import sys,json


def symmetries(g):
    p=[x for x in sorted(g) if len(g[x])==5]
    h={tuple(sorted(g[x]&set(p))):x for x in g if x not in p}
    assert p==list(range(12)) and len(h)==20
    def extend(a):
        x=len(a)
        if x==12:
            b=list(a)+[h[tuple(sorted(a[y] for y in sorted(g[z]) if y<12))] for z in range(12,32)]
            assert sorted(b)==list(range(32)) and all({b[y] for y in g[z]}==g[b[z]] for z in g)
            yield tuple(b)
            return
        for u in p:
            if u not in a and all(len(g[x]&g[y])==len(g[u]&g[v]) for y,v in enumerate(a)):
                yield from extend(a+[u])
    return sorted(extend([]))


def move(f,x):
    return tuple(sorted(f[i] for i in x))


def walk(start,gens):
    paths={start:()}
    q=deque([start])
    while q:
        x=q.popleft()
        for k,f in enumerate(gens):
            y=move(f,x)
            if y not in paths:
                paths[y]=paths[x]+(k,)
                q.append(y)
    return paths


def run(path):
    graph=local_graph(path)
    group=symmetries(graph)
    assert len(set(group))==120
    s=set(group)
    assert all(tuple(g[f[i]] for i in range(32)) in s for f in group for g in group)
    meta,models,rows=solve(graph,False,False)
    root=models[0]
    assert len(root)==29 and len(models)==20
    orbit={move(f,root) for f in group}
    assert orbit==set(models)
    stabilizer=[f for f in group if move(f,root)==root]
    assert len(stabilizer)*len(orbit)==len(group)
    single=max(len(walk(root,[f])) for f in group)
    best=None
    count=0
    for f,g in combinations(group,2):
        routes=walk(root,[f,g])
        if set(routes)==orbit:
            count+=1
            opt=(max(map(len,routes.values())),sum(map(len,routes.values())),f,g)
            if best is None or opt<best:
                best=opt
    depth,total,f,g=best
    routes=walk(root,[f,g])
    for target,word in routes.items():
        x=root
        for i in word:
            x=move((f,g)[i],x)
        assert x==target and all(set(x)&r for r in rows)
    # Decode independently with just two permutations of the pentagons.
    # Both the physical graph and the breadth-first interpreter are shared.
    omitted=tuple(sorted(set(range(32))-set(root)))
    small=walk(omitted,[f[:12],g[:12]])
    assert {tuple(sorted(set(range(32))-set(a))) for a in small}==orbit
    assert max(map(len,small.values()))==depth
    # Do not erase distinct provenance when the endpoint is the same.
    multiplicities=Counter(move(k,root) for k in group)
    assert set(multiplicities.values())=={6}
    # Count fixed-width numeric entries only. Paths may be regenerated.
    return dict(order=len(group),solutions=len(models),stabilizer=len(stabilizer),
        max_single=single,transitive_pairs=count,depth=depth,total_steps=total,
        distance_histogram=dict(Counter(map(len,routes.values()))),
        generators=[f,g],seed=root,slots=dict(expanded=29*20,missing=3*20,
            two_maps_plus_seed=2*32+29,restricted_maps_plus_omissions=2*12+3),
        routes=[dict(omit=sorted(set(graph)-set(x)),word=w) for x,w in sorted(routes.items())])


if __name__=='__main__':
    print(json.dumps(run(sys.argv[1]),indent=2,sort_keys=True))
