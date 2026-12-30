"""Intrinsic support for a replay diagnostic on imported proof graphs.
Availability bits indicate trusted cached declarations. A cache hit bypasses
its own prerequisites. Leaf misses are unresolved in this restricted model.
No kernel truth or permission is inferred from a bit.
"""
from itertools import combinations,product
from pathlib import Path
from collections import Counter
import sys,json
from replay_v2 import read_edges,cut
from adaptive_v3 import support


def scopes(table):
    """In a restricted domain keep all inclusion-minimal sufficient tests."""
    if not table:
        raise ValueError('HOLD')
    width=len(next(iter(table)))
    assert all(len(x)==width for x in table)
    keep=[]
    for k in range(width+1):
        for cols in combinations(range(width),k):
            if any(set(s)<=set(cols) for s in keep):
                continue
            answers={}
            for x,v in table.items():
                proj=tuple(x[i] for i in cols)
                if proj in answers and answers[proj]!=v:
                    break
                answers[proj]=v
            else:
                keep.append(cols)
    return keep


def observed(g, goal, order, mask):
    known={x for x,b in zip(order,mask) if b}
    while True:
        more={x for x,ps in g.items() if ps and ps<=known}-known
        if not more:
            return goal in known
        known.update(more)


def main(path):
    n,r=read_edges(Path(path).read_text().splitlines())
    g={x:r['PROOFEDGE',x]&n for x in n}
    totals=Counter()
    for q in sorted(n):
        if not g[q]:
            continue
        graph=cut(g,q)
        order=sorted(set(graph)-{q})
        table={bits:observed(graph,q,order,bits) for bits in product([0,1],repeat=len(order))}
        w=support(table)
        assert scopes(table)==[tuple(sorted(w))]
        totals.update(cubes=1,worlds=len(table),candidates=len(order),required=len(w))
        for i,(a,b) in w.items():
            assert a[i]!=b[i] and table[a]!=table[b]
        # Declared restricted domain: co-located records available or lost together.
        # This is a separate model, not extrapolation from incomplete observations.
        diagonal={x:v for x,v in table.items() if len(set(x))==1}
        if len(scopes(diagonal))>1:
            totals['multiple_scopes']+=1
    assert scopes({(0,0):False,(1,1):True})==[(0,),(1,)]
    print(json.dumps(totals,sort_keys=True,indent=2))


if __name__=='__main__':
    main(sys.argv[1])
