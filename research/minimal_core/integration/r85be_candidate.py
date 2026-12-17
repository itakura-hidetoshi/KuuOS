"""Frozen R85BE immediate failure experiments."""
from collections import Counter
from itertools import product, combinations
from pathlib import Path
from time import process_time_ns as cpu
import sys, json, hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85bd_candidate as bd
bb, check = bd.bb, bd.check

def plans(edges):
    n=len(edges)
    def visit(g,used):
        if len(g)==n:
            yield g
            return
        yield from visit(g+(n,),used)
        for p in edges[len(g)]:
            if p not in used:
                yield from visit(g+(p,),used|{p})
    return visit((),set())

def response(g,n):
    singles=tuple(bd.survivors(g,p) for p in range(n))
    return (bb.people(g),)+singles+tuple(a&b for a,b in combinations(singles,2))

def digest(x):
    return hashlib.sha256(json.dumps(x,separators=(',',':')).encode()).hexdigest()

def stats(keys):
    sizes = Counter(keys)
    return dict(classes=len(sizes),bits=(len(sizes)-1).bit_length(),
                pairs=sum(v*(v-1)//2 for v in sizes.values()),
                histogram=sorted(Counter(sizes.values()).items()))

def panel(n,h):
    t=cpu()
    universe=set()
    for phase,d,f in product(range(4),range(1<<n),range(-1,n)):
        universe.update(plans(bb.graph(n,h,phase,d,f)))
    witnesses=[(1,6,3,4,6,6),(5,6,1,4,6,6)] if (n,h)==(6,0) else []
    prior=[g in universe for g in witnesses]
    rows=sorted(universe.union(witnesses))
    u=cpu()
    table=[response(g,n) for g in rows]
    v=cpu()
    for g,r in zip(rows,table):
        for i in range(n):
            lost=[p for p in range(n) if (r[0]&~r[p+1])>>i&1]
            check(lost==([] if g[i]==n else [g[i]]))
    for g,m in zip(witnesses,[12,9]):
        check(bb.people(g)==13 and bb.price(g,h)==3 and response(g,n)[2]==m)
    obs=[]
    for g in rows:
        m=bb.people(g)
        used=sum(1<<p for p in g if p<n)
        obs.append((m.bit_count(),m,(m,bb.price(g,h)),(m,bb.price(g,h),used),g))
    summaries=[stats(k) for k in zip(*obs)]
    levels=[stats(r[:j] for r in table) for j in range(1,n+2)]
    levels.append(stats(table))
    for seq in (summaries,levels):
        check(all(a['classes']<=b['classes'] for a,b in zip(seq,seq[1:])))
    check(levels[-2]['classes']==levels[-1]['classes']==len(rows))
    result=dict(states=len(rows),prior=prior,universe=digest(rows),responses=digest(table),
                observations=summaries,probes=levels)
    return result,[u-t,v-u,cpu()-v]

if __name__=='__main__':
    start=cpu()
    results,costs={},{}
    for n,h in product((4,6,8),range(2)):
        k=str(n)+'UH'[h]
        results[k],costs[k]=panel(n,h)
    print(json.dumps(results,sort_keys=True))
    Path(sys.argv[1]).write_text(json.dumps(dict(evaluator_ns=cpu()-start,panel_ns=costs)))
