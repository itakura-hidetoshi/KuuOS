"""Offline, finite evidence only. Independent scope and policy selection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from itertools import product
from collections import Counter
import json
from pathlib import Path
import sys
from replay_v2 import local_graph, rooted, cut, read_edges, measure, permutations_for
from splice_v2 import compile_order


def support(outcomes):
    """Field names are external decisions; their support is inferred."""
    n = len(next(iter(outcomes)))
    if set(outcomes) != set(product((0,1),repeat=n)):
        raise ValueError('HOLD: incomplete cube')
    reasons = {}
    for x,answer in outcomes.items():
        for i in range(n):
            y=x[:i]+(1-x[i],)+x[i+1:]
            if answer != outcomes[y]:
                reasons.setdefault(i,(x,y))
    return reasons


def influence():
    # Nonmonotone change of live input; retain all snapshots separately.
    rows = list(product((0,1),repeat=6))
    def judge(x):
        ready,valid,permit,override,watch,stale=x
        return (ready and valid and (permit or override),watch and not stale)
    tables=[{x:judge(x)[i] for x in rows} for i in range(2)]
    witnesses=[support(t) for t in tables]
    assert set(witnesses[0])=={0,1,2,3} and set(witnesses[1])=={4,5}
    joint = support({x:judge(x) for x in rows})
    assert joint.keys()==witnesses[0].keys()|witnesses[1].keys()
    checked=0
    for x,y in product(rows,repeat=2):
        dirty={i for i in range(6) if x[i]!=y[i]}
        partial=tuple(t[y] if dirty&w.keys() else t[x] for t,w in zip(tables,witnesses))
        assert partial==judge(y)
        checked+=1
    try:
        support({x:judge(x) for x in rows[1:]})
    except ValueError:
        pass
    else:
        raise AssertionError('accepted missing data')
    return dict(pair_checks=checked,scope=[sorted(s) for s in witnesses],joint=sorted(joint))


def expand(g,word):
    rev={x:set() for x in g}
    for x in g:
        for y in g[x]:
            rev[y].add(x)
    result={x:{x} for x in g}
    for symbol in word:
        if symbol not in ('P','C'):
            raise ValueError('unknown operator')
        r=g if symbol=='P' else rev
        result={x:set().union(*(r[y] for y in ys)) for x,ys in result.items()}
    return result


def scores(g,word):
    return {x:len(ys) for x,ys in expand(g,word).items()}


def priority(g,order,w):
    return sorted(order,key=scores(g,w[1:]).get,reverse=w[0]=='-')


def learn(cases, rounds):
    # Binary macro grammar; invent a symbol from existing definitions only.
    # Rank by additional ordered dependency pairs resolved over existing tests.
    grammar={'P':'P','C':'C'}
    pending={(i,x,p) for i,(g,_) in enumerate(cases) for x in g for p in g[x]}
    traces=[]
    seen=set()
    for _ in range(rounds):
        items={}
        for left,right in product(grammar,repeat=2):
            w=grammar[left]+grammar[right]
            if w in seen or len(w)>12:
                continue
            if w not in items:
                items[w]=(left,right)
        if not pending or not items:
            break
        def loss(w):
            fs=[scores(g,w) for g,_ in cases]
            return {(i,x,p) for i,x,p in pending if fs[i][x]==fs[i][p]}
        candidates=[(len(loss(w)),len(w),w) for w in items]
        n,_,word=min(candidates)
        if n>=len(pending):
            break
        sign=min('+-', key=lambda s:-sum(len(measure(g,priority(g,o,s+word))) for g,o in cases))
        name='R'+str(len(traces))
        traces.append(dict(name=name,rhs=items[word],meaning=sign+word,
                           gain=len(pending)-n,residual=n))
        seen.add(word)
        grammar[name]=word
        pending=loss(word)
    return traces


def cases_of(gs):
    return [(g,next(permutations_for(g,57+i))[1]) for i,g in enumerate(gs)]


def evaluate(cases,bank):
    z=Counter()
    for g,order in cases:
        base=measure(g,order)
        frozen=priority(g,order,'-CCPC')
        adaptive=order
        for rule in reversed(bank):
            adaptive=priority(g,adaptive,rule['meaning'])
        after=measure(g,adaptive)
        z.update(cases=1,size=len(g),before=len(base),fixed=len(measure(g,frozen)),
                 after=len(after),late=sum(after.get(x,len(g)+1)>t for x,t in base.items()))
        for name,p in [('plain',order),('fixed_fill',frozen),('adaptive_fill',adaptive)]:
            schedule,fee=compile_order(g,order,p)
            d=measure(g,schedule)
            assert all(d[x]<=t for x,t in base.items())
            z[name]+=len(d)
            z[name+'_tests']+=fee
        z['full_checks']+=len(g)+1
    return dict(z)


def main(path,data):
    g=local_graph(path)
    examples=cases_of([rooted(g,i) for i in range(12)])
    bank=learn(examples,8)
    nodes,refs=read_edges(Path(data).read_text().splitlines())
    allrules={x:refs['PROOFEDGE',x]&nodes for x in nodes}
    gs=[cut(allrules,x) for x in sorted(nodes) if allrules[x]]
    return dict(protection=influence(),grammar=bank,
        C60=evaluate(cases_of([rooted(g,i) for i in range(12,32)]),bank),
        proof=evaluate(cases_of(gs),bank))


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:]),sort_keys=True,indent=2))
