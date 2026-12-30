"""Deterministic experiment, standard library only. No model or network."""
from dataclasses import replace
from itertools import combinations
from random import Random
import json
from grounded import (Rule, replay, retract, frontier, packet, learn, admit,
                      solve, select, axes, Method, digest)
from recall_di import REV


def subsets(xs):
    xs = sorted(xs)
    for k in range(len(xs)+1):
        yield from map(frozenset, combinations(xs,k))


def oracle(rules, inputs, atoms):
    # Independent: intersection of all closed supersets, no forward chaining.
    return frozenset.intersection(*(s for s in subsets(atoms) if s >= inputs
        and all(r.head in s or not s.issuperset(r.body) for r in rules)))


def check(rules, allowed, targets):
    atoms = set(allowed) | set(targets) | {r.head for r in rules}
    ref = {s: oracle(rules,s,atoms) for s in subsets(allowed)}
    stats = dict(states=len(ref),deletions=0,stale=0,frontiers=0)
    for b,ans in ref.items():
        old = replay(rules,b)
        assert old.keys() == ans
        for x in b:
            stats['deletions'] += 1
            remaining = b-{x}
            expected = ref[remaining]
            naive = set(old)
            while True:
                smaller = remaining | {r.head for r in rules if naive.issuperset(r.body)}
                if smaller == naive:
                    break
                naive = smaller
            stats['stale'] += int(any(q in naive-expected for q in targets))
            got = retract(rules,b,old,{x})
            assert got.keys() == expected
        for q in targets:
            good = {s for s in subsets(allowed-b) if q in ref[b|s]}
            assert frontier(rules,b,q,allowed) == {s for s in good if not any(t<s for t in good)}
            stats['frontiers'] += 1
    return stats


def observe():
    # Label = supported by the actual program, not presence of a cycle.
    data = []
    for length in range(2,11):
        for roots in range(4):
            rs = [Rule(str(i),str(i),(str((i+1)%length),)) for i in range(length)]
            b = {str(100+j) for j in range(roots)}
            rs.extend(Rule('entry'+p,'1',(p,)) for p in sorted(b))
            data.append(((length,roots),'0' in replay(rs,b)))
    train, test = data[:16],data[16:]
    def fit(rows):
        tests, residual = axes(rows)
        def code(x):
            return tuple(x[i] >= k for i,k in tests)
        def predict(x):
            labels = {a for z,a in rows if code(z)==code(x)}
            return next(iter(labels)) if len(labels)==1 else None
        return tests,residual,predict
    _,miss,old = fit([((x[0],),a) for x,a in train])
    new,left,judge = fit(train)
    assert miss and not left and all(judge(x)==a for x,a in test)
    return dict(tests=new,held=len(test),old_hold=sum(old((x[0],)) is None for x,a in test),
                majority_hits=sum(a for x,a in test),new_hits=sum(judge(x)==a for x,a in test))


def methods():
    # Transfer a learned proof shape via source-bound rule replay in a new program.
    # Position zero is the recursive premise. Other inputs are side conditions.
    def make(n):
        rs = [Rule('step'+str(j),'p'+str(j),('p'+str(j-1),'b'+str(j))) for j in range(1,n+1)]
        return rs,{'p0'} | {'b'+str(j) for j in range(1,n+1)}, 'p'+str(n)
    rs,b,q = make(4)
    m, = learn('train',rs,[(b|{noise},q) for noise in ('i','j')])
    assert admit('train',rs,m)
    assert not admit('train',rs,replace(m,body=m.body[1:]))
    assert not admit('train',rs[:-1],m) and not admit('revoked',rs,m)
    # Infer a repeated arity and prior-output slot from this successful trace.
    arity, = {len(r.body) for r in m.proof}
    slot, = {j for r in m.proof for j,p in enumerate(r.body)
             if p in {a.head for a in m.proof}}
    def propose(prog,goal):
        todo = goal
        used,need = [],set()
        while True:
            options = [r for r in prog if r.head==todo and len(r.body)==arity]
            if len(options)!=1 or options[0] in used:
                break
            r, = options
            used.append(r)
            need.update(p for j,p in enumerate(r.body) if j!=slot)
            todo = r.body[slot]
        need.add(todo)
        return Method('test',digest(prog),goal,tuple(sorted(need)),tuple(used))
    rng = Random(812)
    counts = dict(pairs=0,baseline=0,learned=0,false_positive=0,scans_old=0,scans_new=0,
                  negative_regressions=0,guarded_regressions=0,guarded_hits=0,guarded_errors=0,negative_scans_old=0,negative_scans_new=0)
    for length in range(5,13):
        for _ in range(32):
            prog,b,q = make(length)
            rng.shuffle(prog)
            candidate = propose(prog,q)
            assert admit('test',prog,candidate)
            for case in (b, b-{rng.choice(sorted(b))}):
                positive = case == b
                base,n = solve('test',prog,case,q,[],len(prog))
                new,k = solve('test',prog,case,q,[candidate],len(prog))
                guarded = solve('test',prog,case,q,select(prog,q,[candidate]),len(prog))[0]
                counts['guarded_errors'] += int(guarded and not positive)
                counts['guarded_hits'] += int(guarded and positive)
                assert (q in replay(prog,case)) == positive
                if positive:
                    counts['pairs'] += 1
                    counts['baseline'] += int(base)
                    counts['learned'] += int(new)
                    counts['scans_old'] += n
                    counts['scans_new'] += k
                else:
                    counts['false_positive'] += int(base or new)
                    counts['negative_scans_old'] += n
                    counts['negative_scans_new'] += k
                # Interference control: a one-step alternative on the last scan.
            alt = prog+[Rule('shortcut',q,('other',))]
            cand = propose(alt,q)
            assert admit('test',alt,cand)
            cases = {'other'}
            a = solve('test',alt,cases,q,[],len(alt))[0]
            d = solve('test',alt,cases,q,[cand],len(alt))[0]
            safe = solve('test',alt,cases,q,select(alt,q,[cand]),len(alt))[0]
            counts['guarded_regressions'] += int(a and not safe)
            counts['negative_regressions'] += int(a and not d)
    assert counts['guarded_hits']==counts['pairs']
    assert not counts['guarded_regressions'] and not counts['guarded_errors']
    return counts


def main():
    rs = [Rule('force.cross','L',('F','C')),Rule('force.live','C',('F','L')),
          Rule('anchor','L',('M','A')),Rule('escape','L',('E',)),Rule('live','E',('L',))]
    di = check(rs,set('FCMAE'),['L'])
    assert di['stale']==21
    assert packet(rs,[], 'L',set('FMA'),REV)['missing']==[['A','M']]
    assert packet(rs,[], 'L',set('F'),REV)['status']=='HOLD'
    rng = Random(391)
    random_stats = []
    for _ in range(100):
        r = [Rule(str(i),rng.choice('abcd'),tuple(rng.sample('abcdxyz',rng.randrange(4)))) for i in range(12)]
        random_stats.append(check(r,set('xyz'),list('abcd')))
    print(json.dumps(dict(di=di,random={k:sum(d[k] for d in random_stats) for k in di},
                          observe=observe(),methods=methods()),sort_keys=True,indent=2))


if __name__=='__main__':
    main()
