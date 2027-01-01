"""Finite observation policies. Rule-comparison units, never joules or tokens."""
from collections import Counter
from itertools import product, combinations
from pathlib import Path
from time import process_time_ns
from statistics import median
import json
import sys
from replay_v2 import local_graph, rooted, read_edges, cut, measure
from adaptive_v3 import cases_of
from splice_v2 import compile_order
from scope_v3 import scopes
from pair_contract import tasks


def streams(g):
    # Sensors bind an ordered pair of outstanding operations. No target rank.
    children=Counter(p for body in g.values() for p in body)
    return {x:(int(not g[x]),int(not children[x]),int(len(g[x])>1),
               int(children[x]>1),int(len(g[x])>children[x])) for x in g}


def induce(cases, recursive=True):
    # Learn a new Boolean table and both operands together. Keep every prior.
    grammar=[]
    def rebuild():
        out=[]
        for g,_ in cases:
            bits=columns(g,grammar)
            out.extend((bits[x],bits[y]) for x in g for y in sorted(g[x]) if bits[x][5::3]==bits[y][5::3])
        return out
    rows=[]
    for g,_ in cases:
        bits=streams(g)
        rows.extend((list(bits[x]),list(bits[y])) for x in g for y in sorted(g[x]))
    original=len(rows)
    progress=[]
    for _ in range(6):
        rows=rebuild()
        if not rows:
            break
        size=len(rows[0][0]) if recursive else 5
        options=[]
        for a,b in combinations(range(size),2):
            hist=Counter((2*x[a]+x[b],2*y[a]+y[b]) for x,y in rows)
            for t in range(16):
                # Positive score when a prerequisite is placed before a dependent.
                good=sum(n for (i,j),n in hist.items() if (t>>i)&1 and not (t>>j)&1)
                bad=sum(n for (i,j),n in hist.items() if not (t>>i)&1 and (t>>j)&1)
                options.append((bad-good,bad,a,b,t))
        net,bad,a,b,t=min(options)
        if net>=0:
            break
        grammar.append((a,b,t))
        progress.append(dict(remaining=len(rebuild()),wrong=bad))
    return grammar,progress,original


def columns(g,grammar):
    v={x:list(b) for x,b in streams(g).items()}
    for a,b,t in grammar:
        if not (0 <= a < b < len(next(iter(v.values()))) and 0 <= t < 16):
            raise ValueError('unbound instruction')
        op={x:(t>>(2*bits[a]+bits[b]))&1 for x,bits in v.items()}
        children={p for x,ps in g.items() if op[x] for p in ps}
        for x,ps in g.items():
            v[x].extend([op[x],int(any(op[p] for p in ps)),int(x in children)])
    return v


def policy(g,order,grammar):
    v=columns(g,grammar)
    return sorted(order,key=lambda x:v[x][5::3])


def compare(examples,grammar):
    totals=Counter()
    for g,order in examples:
        after=policy(g,order,grammar)
        prior=measure(g,order)
        for arm,seq in [('base',order),('learned',after)]:
            hits=measure(g,seq)
            totals[arm]+=len(hits)
            totals[arm+'_late']+=sum(hits.get(x,len(g)+1)>k for x,k in prior.items())
            schedule,n=compile_order(g,order,seq)
            protected=measure(g,schedule)
            assert all(protected[x]<=k for x,k in prior.items())
            totals[arm+'_full']+=len(protected)
            totals[arm+'_tests']+=n
        totals['graphs']+=1
    return dict(totals)


def account(trace, mode, opening):
    # Every quote includes the status probe. Old schedule has zero monitoring.
    # Credits are real unused units of earlier allocations in this finite model.
    funds=opening
    state=False
    z=Counter()
    for old,new,probe,restart,compile_fee in trace:
        fee=probe+(0 if state else restart+compile_fee)
        if mode=='never':
            run=False
        elif mode=='always':
            run=True
        else:
            # A non-free probe needs a reserve before its result is available.
            if funds<probe:
                state=False
                z['held']+=1
                z['total']+=old
                continue
            run=(new+fee<=old)
        if run and not state:
            z['starts']+=1
        if state and not run:
            z['suspensions']+=1
        state=run
        if run:
            z['active']+=1
        paid=new+fee if run else old+(probe if mode=='guard' else 0)
        funds+=old-paid
        z['total']+=paid
        z['missed']+=int(funds<0)
        if mode=='guard':
            assert funds>=0
    z['balance']=funds
    return dict(z)


def handoff():
    # Two charts are sufficient on the diagonal, not on the full cube.
    worlds=list(product([0,1],repeat=2))
    diag={x:x[0] for x in worlds if x[0]==x[1]}
    assert scopes(diag)==[(0,),(1,)]
    assert scopes({x:x[0] for x in worlds})==[(0,)]
    z=Counter()
    for x,y in product(worlds,repeat=2):
        if x not in diag:
            continue
        z['trials']+=1
        z['unconditional_errors']+=int(x[0]!=y[1])
        ok=y in diag and any(x[0]==m[0] and m[1]==y[1] for m in diag)
        z['reuse' if ok else 'reobserve']+=1
        if ok:
            assert diag[x]==diag[y]
    return dict(z)


def main(path,data,timing=False):
    g=local_graph(path)
    train=cases_of([rooted(g,i) for i in range(12)])
    grammar,progress,n=induce(train)
    tests=[(t['graph'],sorted(t['graph'])) for t in tasks(path) if t['arm']=='before']
    assert len(tests)==20
    if timing:
        def bench(f):
            v=[]
            for _ in range(11):
                t=process_time_ns()
                f()
                v.append(process_time_ns()-t)
            return median(v)
        def schedule(active):
            for q,order in tests:
                p=policy(q,order,grammar) if active else order
                plan,_=compile_order(q,order,p)
                assert len(measure(q,plan))==len(q)
        return dict(fit=bench(lambda:induce(train)),plain=bench(lambda:schedule(False)),
                    grown=bench(lambda:schedule(True)))
    nodes,refs=read_edges(Path(data).read_text().splitlines())
    full={x:refs['PROOFEDGE',x]&nodes for x in nodes}
    cases=cases_of([cut(full,x) for x in sorted(nodes) if full[x]])
    traces=[]
    for q,o in tests+cases:
        old=compile_order(q,o,o)[1]
        new=compile_order(q,o,policy(q,o,grammar))[1]
        # Explicit synthetic fees for sensitivity testing.
        traces.append((old,new,1,3,len(grammar)*len(q)))
    primitive,_,_=induce(train,False)
    assert len(primitive)<len(grammar)
    for q,_ in tests+cases:
        v=columns(q,grammar)
        for i in range(len(grammar)):
            earlier=columns(q,grammar[:i])
            assert all(earlier[x]==v[x][:5+3*i] for x in q)
    results={str(reserve):{mode:account(traces,mode,reserve)
        for mode in ['always','never','guard']} for reserve in [0,4,32]}
    return dict(grammar=grammar,progress=progress,training_pairs=n,
                primitive=compare(tests,primitive),matched=compare(tests,grammar),proof=compare(cases,grammar),
                switch=handoff(),ledger=results,repeat=account(traces*2,'guard',32),live_gpt='NO_DATA')


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:3],len(sys.argv)>3),sort_keys=True,indent=2))
