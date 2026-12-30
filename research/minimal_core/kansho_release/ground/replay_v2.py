"""Rehearsal on finite dependency DAGs. No model call or external effects.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from collections import defaultdict
from itertools import product
import json
from pathlib import Path
import random
import runpy
import sys


def read_edges(rows):
    """Keep the two relations separate. Missing members are relative to a bank."""
    nodes, refs = set(), defaultdict(set)
    for row in rows:
        kind,x,*rest = row.split()
        if kind=='NODE':
            assert not rest and x not in nodes
            nodes.add(x)
        elif kind in ('TYPEEDGE','PROOFEDGE'):
            y, = rest
            refs[kind,x].add(y)
        else:
            raise ValueError('unknown edge type')
    assert nodes and all(x in nodes for _,x in refs)
    return nodes,refs


def extract(nodes, refs, target, bank):
    # A recorded proof is one route. Other proofs may use different premises.
    todo, found, holes, types = [target],{},set(),set()
    while todo:
        q = todo.pop()
        if q in found or q in bank:
            continue
        if q not in nodes:
            holes.add(q)
            continue
        found[q] = set(refs['PROOFEDGE',q])
        types.update(refs['TYPEEDGE',q])
        todo.extend(found[q])
    return found,holes,types-bank


def local_graph(path=None):
    k = runpy.run_path(str(path or Path(__file__).resolve().parents[2]/'integration/kansho_k2.py'))
    def build(edges):
        g = {i:set() for i in range(32)}
        for x,y in edges:
            g[x].add(y)
            g[y].add(x)
        return g
    g = build(k['physical']())
    assert g==build(k['triangles']()) and sum(map(len,g.values()))==180
    return g


def rooted(g, root):
    d = {root:0}
    queue = [root]
    for x in queue:
        for y in sorted(g[x]):
            if y not in d:
                d[y] = d[x]+1
                queue.append(y)
    assert len(d)==len(g)
    # Derived acyclic scheduling problem. Do not modify the source incidence.
    return {x:{y for y in g[x] if d[y]<d[x]} for x in g}


def cut(graph,target):
    seen, todo = set(),[target]
    while todo:
        x = todo.pop()
        if x not in seen:
            seen.add(x)
            todo.extend(graph[x])
    return {x:graph[x] for x in sorted(seen)}


def measure(g, order):
    # One unit per rule checked, all antecedents tested as a single set.
    known, times = set(),{}
    for i,x in enumerate(order,1):
        if x not in known and g[x]<=known:
            times[x] = i
            known.add(x)
    return times


def dominate(base, trial, fee):
    # All target/all budget criterion on this immutable input.
    if fee<0:
        raise ValueError('negative fee')
    return all(x in trial and trial[x]+fee<=k for x,k in base.items())


def features(g):
    # Expressions generated from two neighborhood operators, no solution labels.
    rev = {x:set() for x in g}
    for x,ps in g.items():
        for p in ps:
            rev[p].add(x)
    views = {'':{x:{x} for x in g}}
    for length in range(1,5):
        for w in product('PC',repeat=length):
            op = g if w[-1]=='P' else rev
            key = ''.join(w)
            views[key] = {x:set().union(*(op[y] for y in ys)) for x,ys in views[key[:-1]].items()}
    return {k:{x:len(ys) for x,ys in v.items()} for k,v in views.items() if k}


def permutations_for(g, seed):
    order = sorted(g)
    random.Random(seed).shuffle(order)
    yield 'base', order
    for term,values in features(g).items():
        for sign in (1,-1):
            yield ('+' if sign>0 else '-')+term, sorted(order,key=lambda x:sign*values[x])


def fit(cases):
    scores = defaultdict(int)
    for g,s in cases:
        for name,order in permutations_for(g,s):
            scores[name] += len(measure(g,order))
    return min(scores,key=lambda name:(-scores[name],len(name),name))


def compare(cases, method):
    out = defaultdict(int)
    for g,s in cases:
        orders = dict(permutations_for(g,s))
        base = measure(g,orders['base'])
        trial = measure(g,orders[method])
        ready = set()
        # Strong reference with free planning and known prerequisites.
        while True:
            more = {x for x,ps in g.items() if ps<=ready}-ready
            if not more:
                break
            ready |= more
        out['cases']+=1
        out['base']+=len(base)
        out['learned']+=len(trial)
        out['topological']+=len(ready)
        out['lost_at_end']+=len(base.keys()-trial.keys())
        out['early_regressions']+=sum(trial.get(x,len(g)+1)>t for x,t in base.items())
        for fee in (0,1):
            candidate = trial if dominate(base,trial,fee) else base
            charge = fee if candidate is trial else 0
            out['accepted_'+str(fee)] += candidate is trial
            out['protected_'+str(fee)] += sum(t+charge<=len(g) for t in candidate.values())
            for b in range(len(g)+1):
                assert all(x in candidate and candidate[x]+charge<=b for x,k in base.items() if k<=b)
                out['budget_checks']+=1
    return dict(out)


def main(path, data):
    g = local_graph(path)
    method = fit([(rooted(g,i),31+i) for i in range(12)])
    results = {'frozen':method}
    # Six-bit local order with five cyclic offsets. Each trial keeps its origin.
    assert len({(i%5,i%64) for i in range(320)})==320
    results['C60'] = compare([(rooted(g,12+i%20),64*(i%5)+i%64) for i in range(320)],method)
    nodes,refs = read_edges(Path(data).read_text().splitlines())
    full = {x:refs['PROOFEDGE',x]&nodes for x in nodes}
    groups = sorted({x.split('.')[2] for x in nodes})
    summary = {}
    for group in groups:
        subset = sorted(x for x in nodes if x.split('.')[2]==group)
        tasks = [cut(full,x) for x in subset if full[x]]
        summary[group] = dict(theorems=len(subset), **compare([(q,i) for i,q in enumerate(tasks)],method))
    results['Lean']=summary
    # Leave one direct dependency out, with every other original reference available.
    hits = total = 0
    for x in sorted(nodes):
        for y in sorted(refs['PROOFEDGE',x]):
            if x==y:
                continue
            bank = refs['PROOFEDGE',x]-{y,x}
            _,missing,_ = extract({x},refs,x,bank)
            total+=1
            hits+=missing=={y}
    assert hits==total and total>0
    results['masked']=hits
    results['proof_only']=sum(len(refs['PROOFEDGE',x]-refs['TYPEEDGE',x]) for x in nodes)
    print(json.dumps(results,sort_keys=True,indent=2))


if __name__=='__main__':
    main(*sys.argv[1:])
