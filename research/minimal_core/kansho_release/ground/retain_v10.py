"""Single shared, preloaded leaf bank. Count preloading separately."""
from watch_v9 import read_edges,measure,cut,cases_of,Watch,Rule
from orbit_v9 import walk,move,symmetries,local_graph
from itertools import combinations
from pathlib import Path
import sys,json

def conflict():
    ns,r=read_edges(Path('trace.tsv').read_text().splitlines())
    graph={x:r['PROOFEDGE',x]&ns for x in ns}
    cases=cases_of([cut(graph,x) for x in sorted(graph) if graph[x]])
    tests=[]
    for g,b in cases:
        a,c=measure(g,b),measure(g,b[::-1])
        due={x:min(z[x] for z in (a,c) if x in z) for x in a.keys()|c.keys()}
        tests.append((g,due))
    def good(g,due,cache):
        known=set(cache)
        for i,x in enumerate(sorted(due.keys()-known,key=lambda x:(due[x],x)),1):
            if not (i<=due[x] and g[x]<=known):return False
            known.add(x)
        return True
    bad=[(g,due) for g,due in tests if not good(g,due,())]
    first=[]
    for g,d in bad:
        t=next(t for t in sorted(d.values()) if sum(v<=t for v in d.values())>t)
        first.append({x for x in d if d[x]<=t})
    assert len(bad)==10 and sorted(map(len,first))==[2]*9+[3]
    pool=sorted(set.union(*first))
    assert all(not graph[x] for x in pool)
    result=[]
    for k in range(len(pool)+1):
        scores=[]
        best=[]
        for c in combinations(pool,k):
            n=sum(good(g,d,c) for g,d in tests)
            scores.append(n)
            if n==len(tests):best.append(c)
        result.append(max(scores))
        if best:break
    assert best
    assert not any(all(set(c)&s for s in first) for c in combinations(pool,k-1))
    # Recheck invalidation and reacquisition, only from the current ground.
    w=Watch()
    for x in sorted(ns):
        w.event(Rule(x,x,tuple(sorted(graph[x]))) if graph[x] else x,True)
    drops=[]
    for x in best[0]:
        w.event(x,False)
        drops.append([x,len(ns-w.have),sum(good(g,d,w.have&set(best[0])) for g,d in tests)])
        w.event(x,True)
        assert w.have==ns
    return dict(choices=len(pool),minimum=k,solutions=len(best),passed=result,drop=drops,first=[sorted(s) for s in first])

def recover(path):
    data=json.loads(Path('orbit9.json').read_text())
    f,g=[tuple(p) for p in data['generators']]
    seed=tuple(data['seed'])
    target={tuple(sorted(set(range(32))-set(r['omit']))) for r in data['routes']}
    group=symmetries(local_graph(path))
    assert len(target)==20
    trials=[]
    for slot,m in enumerate((f,g)):
        # One missing generator. Reconstruct all admissible alternatives
        # from incidence and retained endpoints, without picking a canonical lift.
        words=walk(seed,[m])
        options=[p for p in group if p!=m and set(walk(seed,[m,p]))==target]
        hist=[]
        for k in range(0,21):
            known=data['routes'][:k]
            def agrees(p):
                for item in known:
                    y=seed
                    for i in item['word']:y=move((m,p)[i^slot],y)
                    if sorted(set(range(32))-set(y))!=item['omit']:return False
                return True
            hist.append(sum(agrees(p) for p in options))
        assert hist[-1]>=1
        trials.append(dict(single=len(words),counts=hist,unique=next((i for i,x in enumerate(hist) if x==1),None)))
    return trials
if __name__=='__main__':
    print(json.dumps(dict(cache=conflict(),recovery=recover(sys.argv[1]),gpt='NO_DATA'),indent=2,sort_keys=True))
