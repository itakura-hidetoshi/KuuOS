"""Retain an order across graph changes only with a checked certificate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pair_contract import tasks
from replay_v2 import measure
from splice_v2 import compile_order
from statistics import median
from time import process_time_ns
from collections import Counter
import sys,json


def accept(g,base,order):
    # Base and order are immutable permutations checked at insertion.
    if g.keys()!=base.keys():
        return False
    known=set()
    for x in base:
        parents=g[x]
        if any(p not in order or order[p]>=order[x] for p in parents):
            return False
        if parents<=known:
            if order[x]>base[x]:
                return False
            known.add(x)
    return True


def rank(s):
    return {x:i for i,x in enumerate(s)}


def main(path):
    old=[]
    stats={}
    for t in tasks(path):
        if t['arm']!='before':
            continue
        g=t['graph']
        b=sorted(g)
        q=compile_order(g,b,b)[0]
        assert sorted(q)==b
        old.append((g,b,q,rank(b),rank(q)))
    def check(label,h,b,q,u,v):
        s=stats.setdefault(label,Counter())
        ok=accept(h,u,v)
        r=measure(h,q)
        safe=len(r)==len(h) and all(r[x]<=k for x,k in measure(h,b).items())
        assert not ok or safe
        s['n']+=1
        s['reuse']+=int(ok)
        s['unsafe_unchecked']+=int(not safe)
        s['safe_missed']+=int(safe and not ok)
    for g,b,q,u,v in old:
        check('repeat',g,b,q,u,v)
        for x in b:
            for y in b:
                if x==y:
                    continue
                h={**g,x:g[x]^{y}}
                check('drop' if y in g[x] else 'add',h,b,q,u,v)
    print(json.dumps(stats,sort_keys=True))
    def bench(test):
        samples=[]
        for _ in range(21):
            start=process_time_ns()
            for g,b,q,u,v in old:
                if test:
                    assert accept(g,u,v)
                    plan=q
                else:
                    plan=compile_order(g,b,b)[0]
                assert len(measure(g,plan))==len(g)
            samples.append(process_time_ns()-start)
        return median(samples)
    print(json.dumps(dict(plain_ns=bench(False),checked_ns=bench(True))))


if __name__=='__main__':
    main(sys.argv[1])
