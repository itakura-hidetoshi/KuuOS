"""One frozen GPT-authored candidate menu, two memory states.
This is offline policy replay, never a live provider measurement.
"""
from pathlib import Path
from collections import Counter
from itertools import combinations

import json
import sys
from grounded import Rule, replay, retract
from replay_v2 import (fit, local_graph, measure,
                       permutations_for, rooted, read_edges, cut)


def paired(cases, method):
    counts = Counter()
    for g,seed in cases:
        options = dict(permutations_for(g,seed))
        # Both receive the same candidates, graph, scan metric and horizon.
        a = measure(g, options['base'])
        b = measure(g, options[method])
        for budget in range(len(g)+1):
            # Only outcomes within this budget can be compared. Offline gate.
            av = {x for x,k in a.items() if k<=budget}
            bv = {x for x,k in b.items() if k<=budget}
            guarded = bv if av<=bv else av
            counts.update(pairs=1,before=len(av),after=len(bv),guarded=len(guarded),
                          gains=len(bv-av),losses=len(av-bv),guard_losses=len(av-guarded))
    assert not counts['guard_losses']
    return dict(counts)


def simultaneous():
    rules=[Rule(str(i),x,tuple(y)) for i,(x,y) in enumerate(
        [('L','FC'),('C','FL'),('L','MA'),('L','E'),('E','L'),('Z','L'),('J','I')])]
    n=0
    for mask in range(64):
        b={x for i,x in enumerate('FCMAEI') if mask>>i&1}
        old=replay(rules,b)
        for k in range(len(b)+1):
            for rm in combinations(sorted(b),k):
                assert retract(rules,b,old,rm).keys()==replay(rules,b-set(rm)).keys()
                n+=1
    return n


def main(path,data):
    g=local_graph(path)
    method=fit([(rooted(g,i),31+i) for i in range(12)])
    nodes,refs=read_edges(Path(data).read_text().splitlines())
    full={x:refs['PROOFEDGE',x]&nodes for x in nodes}
    tasks=[(cut(full,x),i+271) for i,x in enumerate(sorted(nodes)) if full[x]]
    print(json.dumps(dict(method=method,withdrawal=simultaneous(),
                          paired=paired(tasks,method),live_gpt='NO_DATA'),sort_keys=True,indent=2))


if __name__=='__main__':
    main(*sys.argv[1:])
