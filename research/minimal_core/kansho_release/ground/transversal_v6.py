"""Minimum joint observations on derived C60 neighborhoods, not Kan fibres.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from itertools import combinations
from collections import Counter
from replay_v2 import local_graph
import sys,json


def minima(sets):
    # Any feasible continuation hits this pivot; split on the first hit.
    best=33
    answers=set()
    calls=0
    def visit(rows,picked,excluded):
        nonlocal calls,best
        calls+=1
        if not rows:
            if len(picked)<best:
                best=len(picked)
                answers.clear()
            if len(picked)==best:
                answers.add(tuple(sorted(picked)))
            return
        if len(picked)>=best:
            return
        available=sorted((tuple(sorted(r-excluded)) for r in rows),key=lambda a:(len(a),a))
        if not available[0]:
            return
        used=set()
        lower=0
        for r in available:
            if used.isdisjoint(r):
                lower+=1
                used.update(r)
        if len(picked)+lower>best:
            return
        for i in available[0]:
            visit([r for r in rows if i not in r],picked|{i},excluded)
            excluded=excluded|{i}
    visit(sets,set(),set())
    assert answers and all(all(set(a)&s for s in sets) for a in answers)
    return best,sorted(answers),calls



def binary(rows):
    # Independent include / exclude count on integer masks.
    from functools import lru_cache
    @lru_cache(None)
    def visit(f):
        if not f:
            return 0,1
        if 0 in f:
            return 100,0
        degrees=Counter(i for r in f for i in range(32) if r&(1<<i))
        pivot=min(f,key=lambda r:(r.bit_count(),r))
        bit=1<<max((i for i in range(32) if pivot&(1<<i)),key=lambda i:(degrees[i],i))
        yes,ny=visit(frozenset(r for r in f if not r&bit))
        no,nn=visit(frozenset(r&~bit for r in f))
        val=min(yes+1,no)
        return val,(ny if yes+1==val else 0)+(nn if no==val else 0)
    result=visit(frozenset(sum(1<<i for i in s) for s in rows))
    visit.cache_clear()
    return result


def solve(g,include,near):
    views={x:g[x]|({x} if include else set()) for x in g}
    pairs=[(i,j) for i,j in combinations(sorted(g),2)
           if (not near or j in g[i]) and views[i]&views[j]]
    rows=[views[i]&views[j] for i,j in pairs]
    n,sol,calls=minima(rows)
    assert binary(rows)==(n,len(sol))
    forced=set.intersection(*map(set,sol))
    # Degree-sum lower bound for the original family (can be weak).
    counts=Counter(x for s in rows for x in s)
    return dict(pairs=len(rows),sizes=dict(Counter(map(len,rows))),
                forced=sorted(forced),minimum=n,solutions=len(sol),one=sol[0],
                branches=calls,degree_lb=(len(rows)+max(counts.values())-1)//max(counts.values())),sol,rows


def run(path):
    g=local_graph(path)
    sets={}
    data={}
    families={}
    for inc in (False,True):
        for near in (True,False):
            k=('closed' if inc else 'open')+('_adjacent' if near else '_all')
            data[k],sets[k],families[k]=solve(g,inc,near)
    moves={}
    for a,b in [('closed_adjacent','open_adjacent'),('open_adjacent','closed_adjacent'),
                ('closed_adjacent','closed_all'),('open_adjacent','open_all'),
                ('open_all','closed_all'),('closed_all','open_all')]:
        ok=sum(all(set(x)&s for s in families[b]) for x in sets[a])
        moves[a+'->'+b]=dict(valid=ok,total=len(sets[a]))
    print(json.dumps(dict(views=data,moves=moves),sort_keys=True,indent=2))


if __name__=='__main__':
    run(sys.argv[1])
