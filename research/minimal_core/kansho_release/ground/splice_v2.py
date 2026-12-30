"""Offline compiler for one immutable graph. Preserve every baseline deadline."""
from collections import Counter
from pathlib import Path
import json
import sys
from replay_v2 import cut, fit, local_graph, measure, permutations_for, read_edges, rooted


def compile_order(g, base, priority):
    # A useful base slot is never displaced. Fill blocked or duplicate slots.
    assert len(g)==len(base)==len(priority) and set(base)==set(priority)==set(g)
    known, actions, tested = set(), [], 0
    for x in base:
        for y in [x]+priority:
            tested += 1
            if y not in known and g[y]<=known:
                actions.append(y)
                known.add(y)
                break
        else:
            actions.append(x)
    return actions,tested


def trial(items,method):
    out=Counter()
    for g,i in items:
        options=dict(permutations_for(g,i))
        base=options['base']
        b=measure(g,base)
        out.update(graphs=1,before=len(b),nodes=len(g))
        for label,priority in [('plain',base),('learned',options[method])]:
            alt,fee=compile_order(g,base,priority)
            a=measure(g,alt)
            out[label]+=len(a)
            out[label+'_precompute']+=fee
            out[label+'_completion_sum']+=sum(a.values())
            for k in range(len(g)+1):
                assert {x for x in b if b[x]<=k} <= {x for x in a if a[x]<=k}
                out['checked']+=1
    return dict(out)


def main(path,data):
    g=local_graph(path)
    method=fit([(rooted(g,i),31+i) for i in range(12)])
    nodes,refs=read_edges(Path(data).read_text().splitlines())
    full={x:refs['PROOFEDGE',x]&nodes for x in nodes}
    tasks=[(cut(full,x),i+271) for i,x in enumerate(sorted(nodes)) if full[x]]
    print(json.dumps(dict(method=method,Lean=trial(tasks,method),
                          C60=trial([(rooted(g,i),71+i) for i in range(12,32)],method)),
                     sort_keys=True,indent=2))


if __name__=='__main__':
    main(*sys.argv[1:])
