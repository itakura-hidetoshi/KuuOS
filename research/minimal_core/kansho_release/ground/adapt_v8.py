"""Independent feedback, multi-route exact planning and paid replay.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from itertools import combinations,product,permutations
from collections import Counter
from pathlib import Path
import sys,json
from grounded import Rule,replay
from plan_v7 import plan,check
from replay_v2 import local_graph,rooted,measure,read_edges,cut
from pair_contract import tasks
from select_v6 import portfolios
from adaptive_v3 import cases_of


def minimum():
    # All directed singleton edges on three vertices, six two-parent or
    # separately grounded choices, including unsupported cycles.
    atoms=range(3)
    rules=[Rule(str((a,b)),a,(b,)) for a,b in permutations(atoms,2)]
    rules.extend(Rule('pair'+str(a),a,tuple(x for x in atoms if x!=a)) for a in atoms)
    rules.extend(Rule('base'+str(a),a,('root',)) for a in atoms)
    stats=Counter()
    for mask in range(1<<len(rules)):
        bank=[r for i,r in enumerate(rules) if mask>>i&1]
        goals={0,1}
        start={'root'}
        seq=plan(bank,start,goals)
        # Independently enumerate allowed supports, close each using V1.
        sizes=[len(s) for s in (goals,goals|{2}) if goals<=replay(
            [r for r in bank if r.head in s],start).keys()]
        assert (seq is None)==(not sizes)
        stats['banks']+=1
        if seq is None:
            stats['blocked']+=1
            continue
        check(start,seq,goals)
        assert len(seq)==min(sizes)
        stats['length_'+str(len(seq))]+=1
        # Compare retaining only the first rule for each goal.
        first={}
        for r in bank:
            first.setdefault(r.head,r)
        one=plan(tuple(first.values()),start,goals)
        if one is None:
            stats['first_blocked']+=1
        elif len(one)>len(seq):
            stats['first_longer']+=1
    return stats


def independent(rows,fee):
    # Explicit deadlines. A previously attained target remains mandatory.
    return all(t is not None and fee+t<=b for b,t in rows)


def evaluate(c,rows,fee):
    lost,charge,mode=c
    d=[t+charge*fee-b for b,t in rows if t is not None]
    if lost and len(d)!=len(rows):
        return False
    if mode=='sum':
        return sum(d)<=0
    if mode=='peak':
        return max(d,default=0)<=0
    return sum(abs(x)+x for x in d)<=0


def learn():
    # Start with total elapsed change only. Add observables on a counterexample.
    # Externally generated labels use the old protected ledger.
    pool=list(product((0,1),(0,1),('sum','peak','absolute')))
    universe=[(list(zip((2,4),t)),fee) for t in product((1,2,3,4,5,None),repeat=2)
              for fee in (0,1,2)]
    trace=[]
    while pool:
        c=pool[0]
        fail=next(((r,f) for r,f in universe if evaluate(c,r,f)!=independent(r,f)),None)
        if fail is None:
            return c,trace
        r,f=fail
        label=independent(r,f)
        trace.append(dict(candidate=c,rows=r,fee=f,expected=label))
        pool=[p for p in pool if evaluate(p,r,f)==label]
    raise ValueError('HOLD')


def assess(c,items,bank):
    z=Counter()
    for g,b in items:
        baseline=measure(g,b)
        for f in bank.values():
            proposal=f(g,b)
            trial=measure(g,proposal)
            rows=[(v,trial.get(x)) for x,v in baseline.items()]
            for fee in (0,1,2):
                label=independent(rows,fee)
                fresh=evaluate(c,rows,fee)
                assert fresh==label
                z['total']+=1
                z['new_accept']+=int(fresh)
                # Evaluate gross totals on survivors. The candidate can
                # falsely improve its score by removing inconvenient rows.
                z['survivor_false']+=int(evaluate((0,1,'sum'),rows,fee) and not label)
                z['omit_fee_false']+=int(evaluate((1,0,'peak'),rows,fee) and not label)
                z['total_false']+=int(evaluate((1,1,'sum'),rows,fee) and not label)
                # Arbitrary new preference may restrict but cannot override safety.
                for policy in (len(trial)>=len(baseline),True,False):
                    assert not (policy and fresh) or label
                    z['joint']+=1
    return z


def exhaustive(c,bank):
    edges=list(combinations(range(4),2))
    for mask in range(64):
        g={x:set() for x in range(4)}
        for k,(x,y) in enumerate(edges):
            if mask>>k&1:
                g[y].add(x)
        for o in permutations(range(4)):
            yield g,list(o)


def main(path,data):
    g=local_graph(path)
    bank=portfolios([rooted(g,i) for i in range(12)])
    tests=[(t['graph'],sorted(t['graph'])) for t in tasks(path) if t['arm']=='before']
    nodes,r=read_edges(Path(data).read_text().splitlines())
    full={x:r['PROOFEDGE',x]&nodes for x in nodes}
    proofs=cases_of([cut(full,x) for x in sorted(nodes) if full[x]])
    c,trace=learn()
    return dict(candidate=c,failures=trace,plans=minimum(),c60=assess(c,tests,bank),
        proofs=assess(c,proofs,bank),stress=assess(c,exhaustive(c,bank),bank),live_gpt='NO_DATA')


if __name__=='__main__':
    print(json.dumps(main(*sys.argv[1:]),indent=2,sort_keys=True))
