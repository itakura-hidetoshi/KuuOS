"""Pre-commit observation costs, distinguish recovery of outputs from operators."""
from retain_v10 import *
from collections import Counter

def protect():
    d=json.loads(Path('retain10.json').read_text())['cache']
    pool=sorted(set.union(*map(set,d['first'])))
    ns,r=read_edges(Path('trace.tsv').read_text().splitlines())
    g={x:r['PROOFEDGE',x]&ns for x in ns}
    cases=cases_of([cut(g,x) for x in sorted(g) if g[x]])
    def available(graph,order,cache):
        ab=[measure(graph,o) for o in (order,order[::-1])]
        due={x:min(a[x] for a in ab if x in a) for x in set.union(*(set(a) for a in ab))}
        got=set(cache)
        for t,x in enumerate(sorted(due.keys()-got,key=lambda x:(due[x],x)),1):
            if not graph[x]<=got or t>due[x]:return False
            got.add(x)
        return True
    def score(s):return sum(available(a,b,s) for a,b in cases)
    # A vertex cost is the number of downstream judgments that need
    # revalidation after a single withdrawal. Count shared work only once.
    costs={x:{y for y in ns if x in cut(g,y)} for x in pool}
    def ok(s):return all(s.intersection(t) for t in d['first'])
    minimal=[set(c) for c in combinations(pool,5) if ok(set(c))]
    assert len(minimal)==12 and all(score(c)==66 for c in minimal)
    def charge(s):return len(set.union(*(costs[x] for x in s)))
    def worst(s):return min(score(s-{x}) for x in s)
    def best(a):return min(a,key=lambda s:(-worst(s),charge(s),sorted(s)))
    top=best(minimal)
    trials=[]
    for k in range(5,len(pool)+1):
        m=[set(c) for c in combinations(pool,k) if ok(set(c))]
        w=best(m)
        trials.append([k,worst(w),charge(w)])
        if worst(w)==66:break
    assert trials[-1][0]==11
    return dict(front=trials,choice=sorted(top),one_loss=worst(top),
        affected=charge(top),baseline=worst(minimal[0]),baseline_affected=charge(minimal[0]))

def plan(mat,mode):
    counts=[]
    def tree(ids,qs,depth):
        if len(ids)==1:
            counts.append(depth)
            return
        if not qs:
            counts.extend([None]*len(ids))
            return
        def partition(q):
            out={}
            for i in ids:out.setdefault(mat[i][q],[]).append(i)
            return out
        def regret(q):
            sizes=list(map(len,partition(q).values()))
            return max(sizes),sum(x*x for x in sizes),q
        j=min(qs,key=regret) if mode=='adaptive' else qs[0]
        for chunk in partition(j).values():tree(chunk,[q for q in qs if q!=j],depth+1)
    tree(list(range(len(mat))),list(range(len(mat[0]))),0)
    return dict(trials=len(counts),depths=dict(Counter(map(str,counts))),solved=sum(c is not None for c in counts))

def recover(path):
    data=json.loads(Path('orbit9.json').read_text())
    group=symmetries(local_graph(path))
    seed=tuple(data['seed'])
    routes=[r['word'] for r in data['routes']]
    target={tuple(sorted(set(range(32))-set(r['omit']))) for r in data['routes']}
    def apply(pair,w):
        y=seed
        for i in w:y=move(pair[i],y)
        return y
    def compare(pairs,qs):
        mat=[[apply(p,w) for w in qs] for p in pairs]
        return dict(known=plan(mat,'fixed'),adaptive=plan(mat,'adaptive'),patterns=len(set(map(tuple,mat))))
    pairs=[(f,g) for f in group for g in group if f!=g and set(walk(seed,[f,g]))==target]
    assert len(pairs)==9120
    singles=[compare([p for p in pairs if p[i]==tuple(m)],routes) for i,m in enumerate(data['generators'])]
    both=compare(pairs,routes)
    # Enumerate one-step extensions only after freezing the original history.
    ext=sorted({tuple(w)+(i,) for w in routes for i in (0,1)}-set(map(tuple,routes)))
    ambiguous={}
    for p in pairs:ambiguous.setdefault(tuple(apply(p,w) for w in routes),[]).append(p)
    collisions=[c for c in ambiguous.values() if len(c)>1]
    remaining=sum(plan([[apply(p,w) for w in ext] for p in c],'adaptive')['solved'] for c in collisions)
    return dict(singles=singles,both=both,extra=len(ext),recovered=remaining)
if __name__=='__main__':
    print(json.dumps(dict(protect=protect(),c60=recover(sys.argv[1]),live_gpt='NO_DATA'),sort_keys=True,indent=2))
