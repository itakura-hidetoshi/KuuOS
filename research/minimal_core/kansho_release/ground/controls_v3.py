"""Finite ablations. No paid inference or model claims."""
from adaptive_v3 import scores, cases_of, learn, priority, local_graph, rooted
from pair_contract import tasks, score, canonical
from replay_v2 import measure
from splice_v2 import compile_order
from collections import Counter
from time import process_time_ns
from statistics import median
import json
import sys


def transfer(path):
    graph=local_graph(path)
    bank=learn(cases_of([rooted(graph,i) for i in range(12)]),8)
    pairs=list(tasks(path))
    results=Counter()
    for x,y in zip(pairs[::2],pairs[1::2]):
        assert x['task']==y['task'] and x['graph']==y['graph']
        g=x['graph']
        order=sorted(g)
        learned=order
        for r in reversed(bank):
            learned=priority(g,learned,r['meaning'])
        baseline=measure(g,order)
        results['cases']+=1
        for name,seq in [('empty',order),('fixed',priority(g,order,'-CCPC')),('grown',learned)]:
            steps=measure(g,seq)
            assert score(x,canonical(seq))==score(y,canonical(seq))==len(steps)
            results[name]+=len(steps)
            results[name+'_late']+=sum(steps.get(q,33)>k for q,k in baseline.items())
            safe,charge=compile_order(g,order,seq)
            hits=measure(g,safe)
            assert all(hits[q]<=k for q,k in baseline.items())
            results[name+'_compiled']+=len(hits)
            results[name+'_planning']+=charge
    return dict(results)


def grammar():
    chain={i:{i-1} if i else set() for i in range(17)}
    # Compare identical induction with and without names born after round one.
    a=learn(cases_of([chain]),8)
    text={'P':'P','C':'C'}
    for r in a:
        x,y=r['rhs']
        assert r['name'] not in text and text[x]+text[y]==r['meaning'][1:]
        text[r['name']]=text[x]+text[y]
    assert any('R' in ''.join(t['rhs']) for t in a)
    assert not learn(cases_of([{0:{1},1:{0}}]),8)
    flat=[scores(chain,w) for w in ['PP','PC','CP','CC']]
    unresolved=sum(all(f[x]==f[x-1] for f in flat) for x in range(1,17))
    return dict(learned=a,flat_unresolved=unresolved,extended_unresolved=a[-1]['residual'])


def removal():
    # Nonmonotone exception. Updating only positive inputs leaves stale decisions.
    count=stale=0
    for before in range(16):
        for after in range(16):
            def check(mask):
                allowed=bool(mask&1) and not mask&2
                return allowed, bool(mask&4) or allowed, bool(mask&8)
            prev=check(before)
            actual=check(after)
            delta=before^after
            wrong=tuple(a or b for a,b in zip(prev,actual))
            stale+=wrong!=actual
            recomputed=tuple(actual[i] if delta&bits else prev[i]
                             for i,bits in enumerate([3,7,8]))
            assert recomputed==actual
            count+=1
    return dict(total=count,stale=stale)


def timed(path):
    graph=local_graph(path)
    train=cases_of([rooted(graph,i) for i in range(12)])
    observations=cases_of([rooted(graph,i) for i in range(12,32)])
    def clock(f):
        xs=[]
        for _ in range(11):
            t=process_time_ns()
            f()
            xs.append(process_time_ns()-t)
        return median(xs)
    bank=learn(train,8)
    def run(mode):
        for g,o in observations:
            order=o
            if mode=='fixed':
                order=priority(g,o,'-CCPC')
            if mode=='grown':
                for r in reversed(bank):
                    order=priority(g,order,r['meaning'])
            seq,_=compile_order(g,o,order)
            assert len(measure(g,seq))==len(g)
    return {'fit_ns':clock(lambda:learn(train,8)),
            **{m:clock(lambda:run(m)) for m in ['plain','fixed','grown']}}


if __name__=='__main__':
    path=sys.argv[1]
    if len(sys.argv)>2:
        print(json.dumps(timed(path)))
    else:
        print(json.dumps(dict(frozen=transfer(path),extended=grammar(),
                               revision=removal(),GPT='NO_DATA'),indent=2,sort_keys=True))
