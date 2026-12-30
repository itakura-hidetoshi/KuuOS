"""Variable arity rules, local coverage and bounded plan memory.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from itertools import combinations, product
from collections import Counter,OrderedDict
from statistics import median
from time import process_time_ns
from pathlib import Path
import sys,json
from replay_v2 import local_graph,rooted,cut,read_edges,measure
from switch_v4 import streams
from adaptive_v3 import cases_of
from pair_contract import tasks
from splice_v2 import compile_order
from reuse_v4 import rank,accept
from scope_v3 import observed,scopes


def prepare(g):
    child={x:set() for x in g}
    for x,ps in g.items():
        for p in ps:
            child[p].add(x)
    return g,child,{x:list(v) for x,v in streams(g).items()}


def lift(state,rule):
    g,child,v=state
    side,mode,cols,mask=rule
    w=[g,child][side]
    bit={x:(mask>>sum(v[x][i]<<j for j,i in enumerate(cols)))&1 for x in g}
    for x in g:
        k=sum(bit[y] for y in w[x])
        lifted=(k>0,k==len(w[x]) and k>0,k%2,k>=2)[mode]
        v[x].extend((bit[x],int(lifted)))


def learner(train,maxarity=3):
    states=[prepare(g) for g in train]
    grammar=[]
    trace=[]
    def unresolved():
        return [(v[x],v[y]) for g,_,v in states for x in g for y in g[x]
                if v[x][5::2]==v[y][5::2]]
    for _ in range(6):
        rows=unresolved()
        if not rows:
            break
        counts=Counter((tuple(x),tuple(y)) for x,y in rows)
        def find(hist,size):
            best=None
            for arity in range(1,maxarity+1):
                for cols in combinations(range(size),arity):
                    def key(x):
                        return sum(x[i]<<j for j,i in enumerate(cols))
                    diff=Counter()
                    edges=[]
                    for (x,y),n in hist.items():
                        a,b=key(x),key(y)
                        edges.append((a,b,n))
                        diff[a]+=n
                        diff[b]-=n
                    mask=sum(1<<i for i in diff if diff[i]>0)
                    err=sum(n for a,b,n in edges if (mask>>b)&1 and not (mask>>a)&1)
                    candidate=(-sum(max(0,d) for d in diff.values()),err,arity,cols,mask)
                    if best is None or candidate<best:
                        best=candidate
            return best
        gain,bad,arity,cols,mask=find(counts,len(rows[0][0]))
        if gain>=0:
            break
        # Score the next available split under each generated channel.
        options=[]
        for side,mode in product(range(2),range(4)):
            rule=(side,mode,cols,mask)
            for st in states:
                lift(st,rule)
            left=unresolved()
            def next_gain(i):
                return abs(sum(a[i]-b[i] for a,b in left))
            options.append((-next_gain(-1),rule))
            for _,_,v in states:
                for x in v:
                    del v[x][-2:]
        rule=min(options)[1]
        for st in states:
            lift(st,rule)
        grammar.append(rule)
        trace.append((len(unresolved()),bad))
    return grammar,trace


def propose(g,b,rules):
    st=prepare(g)
    for r in rules:
        lift(st,r)
    return sorted(b,key=lambda x:st[2][x][5::2])


def diagnostic(proofs):
    z=Counter()
    for q,g in proofs:
        names=sorted(set(g)-{q})
        table={bits:observed(g,q,names,bits) for bits in product([0,1],repeat=len(names))}
        diagonal={x:v for x,v in table.items() if len(set(x))<=1}
        old,new=scopes(diagonal),scopes(table)
        z['changed']+=int(old!=new)
        for s in old:
            model={tuple(x[i] for i in s):v for x,v in diagonal.items()}
            invalid=any(model.get(tuple(x[i] for i in s))!=v for x,v in table.items())
            z['stale']+=int(invalid)
            z['examined']+=1
            if not invalid:
                assert any(set(a)<=set(s) for a in new)
    return dict(z)


def exercise(items,rounds,capacity,rules,shift=False):
    adapt=capacity<0
    capacity=abs(capacity)
    store=OrderedDict()
    protected=set()
    misses=0
    z=Counter()
    for iteration in range(rounds):
        for i,(g,b) in enumerate(items):
            if shift and iteration>=rounds//2:
                i+=len(items)
            # Context index routes to a proposal. Every hit must be rechecked.
            row=store.pop(i,None)
            if row and accept(g,row[1],row[2]):
                plan=row[0]
                z['hits']+=1
                misses=0
            else:
                misses+=1
                if adapt and protected and misses>=3*capacity:
                    protected.clear()
                    z['thaw']+=1
                    misses=0
                if adapt and not protected and misses>=2*capacity:
                    protected=set(list(store)[1:])
                    z['freeze']+=1
                    misses=0
                p=propose(g,b,rules) if rules else b
                plan=compile_order(g,b,p)[0]
                z['built']+=1
                if capacity:
                    assert sorted(plan)==b
                    row=(plan,rank(b),rank(plan))
            if capacity:
                store[i]=row
                if len(store)>capacity:
                    del store[next(k for k in store if k not in protected)]
                    z['evict']+=1
            assert len(measure(g,plan))==len(g)
    return dict(z)


def main(path,data,timing):
    g=local_graph(path)
    train=[rooted(g,i) for i in range(12)]
    tests=[(t['graph'],sorted(t['graph'])) for t in tasks(path) if t['arm']=='before']
    rules,trace=learner(train)
    if timing:
        result={}
        for n in (1,16,128):
            for cap,learn in [(0,False),(8,False),(-8,False),(20,False),(20,True)]:
                key=f'{n}/{cap}/{int(learn)}'
                samples=[]
                for _ in range(7):
                    start=process_time_ns()
                    exercise(tests,n,cap,learner(train)[0] if learn else [])
                    samples.append(process_time_ns()-start)
                result[key]=median(samples)
        return result
    nodes,r=read_edges(Path(data).read_text().splitlines())
    graph={x:r['PROOFEDGE',x]&nodes for x in nodes}
    proofs=[(x,cut(graph,x)) for x in sorted(nodes) if graph[x]]
    def compare(items):
        z=Counter()
        for q,b in items:
            baseline=measure(q,b)
            z['base']+=len(baseline)
            z['nodes']+=len(q)
            for label,prog in [('unary',unary),('binary',binary),('variable',rules)]:
                p=propose(q,b,prog)
                h=measure(q,p)
                z[label]+=len(h)
                z[label+'_delay']+=sum(h.get(x,len(q)+1)>k for x,k in baseline.items())
                t=measure(q,compile_order(q,b,p)[0])
                assert all(t[x]<=k for x,k in baseline.items())
                z[label+'_guard']+=len(t)
        return dict(z)
    unary=learner(train,1)[0]
    binary=learner(train,2)[0]
    # Finite partition coverage and missed singleton controls.
    local=Counter()
    for groups in product(range(2),repeat=4):
        blocks=[{i for i in range(4) if groups[i]==b} for b in range(2)]
        seed={min(A) for A in blocks if A}
        assert len(seed)<=2 and all(not A or A&seed for A in blocks)
        for x in range(4):
            local['covered']+=1
            assert all(x not in A or A&seed for A in blocks)
            local['singleton_misses']+=int(x not in seed)
    return dict(rules=rules,trace=trace,local=local,protection=diagnostic(proofs),
        c60=compare(tests),proof=compare(cases_of([q for _,q in proofs])),
        shift=exercise(tests,16,-8,rules,True),cache={str(k):exercise(tests,16,k,rules) for k in (0,8,-8,20)},gpt='NO_DATA')


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:3],len(sys.argv)>3),sort_keys=True,indent=2))
