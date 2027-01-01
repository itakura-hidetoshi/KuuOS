"""Paired prequential replay. No model calls or mission effects."""
import json
from random import Random
from .blind_trial import sim, k
from .language_trial import reference
from .induction import Induction, extend, infer
from .deadline import risk, encode


def sample(seed,kind,j,ref):
    graph = sim["skeleton"](k["graph"](ref),seed,kind)
    bags = sim["world"](graph,seed,j,kind,ref)
    rng = Random(seed*100+j)
    # Uniform sample within each reading, before seeing any distinction.
    return [frozenset(w) for group in bags for w in rng.sample(group,min(5,len(group))) if w]


def independent(tests,words):
    return tuple(reference(t,words) if kind=="count" else any(
        len(w)==t[0].width and tuple(w[i] for i in t[0].positions)==t[1]
        for w in words) for kind,t in tests)


def replay(seed):
    engine = Induction()
    def step(kind,j,budget):
        bags = sample(seed,kind,j,False)
        ref = sample(seed,kind,j,True)
        assert bags == ref
        snap = engine.learn(f"ind-{seed}-{j}",bags,lambda i,req:ref[i],budget=budget)
        assert snap is not None
        # Independent incidence and judgement reference from raw prefixes.
        expected = [(w[0],w[1],frozenset((u[1],tuple(u[2:])) for u in words if len(u)<=3))
                    for words in ref for w in sorted(words) if len(w)==2]
        assert expected == [(r.view,r.successor,r.goal) for r in snap.rows]
        return snap
    warm = step("C60",0,2)
    fixed = extend((),warm.dictionary,warm.rows,4)[0]
    for j,kind in enumerate(("grid","tree","irregular","return"),1):
        before = engine.versions[-1]
        snap = step(kind,j,4)
        assert before.tests == snap.tests[:len(before.tests)]
        assert set(before.dictionary)<=set(snap.dictionary)
        rows = snap.rows
        pairs = risk(rows)
        assert set(pairs)=={(i,h) for i,a in enumerate(rows) for h,b in enumerate(rows)
                            if i<h and (a.view,a.successor)==(b.view,b.successor) and a.goal!=b.goal}
        free = extend((),snap.dictionary,rows,4)[0]
        arms = dict(base=warm.tests,fixed=fixed,prior=before.tests,
                    replace=free,stable=snap.tests,archive=snap.dictionary)
        hits = {}
        for name,tests in arms.items():
            codes = [independent(tests,r.words) for r in rows]
            assert all(code==encode(tests,r.words) for code,r in zip(codes,rows))
            hits[name] = {(i,h) for i,h in pairs if codes[i]!=codes[h]}
        assert hits["base"]<=hits["prior"]<=hits["stable"]<=hits["archive"]
        assert set(pairs)-hits["stable"] == set(snap.pending)
        tokens = [snap.packed(r.words) for r in rows]
        hits["packed"] = {(i,h) for i,h in pairs if tokens[i]!=tokens[h]}
        assert hits["stable"]<=hits["packed"]<=hits["archive"]
        assert max(len(t[-1]) for t in tokens)<=4
        recovered = packed_ok = 0
        for i,r in enumerate(rows):
            packed = snap.unpack(tokens[i],r.successor,observed=True)
            if packed is not None:
                assert packed==r.goal
                packed_ok += 1
            assert before.read(r.words).items() <= snap.read(r.words).items()
            result = snap.decode(snap.capture(r.words),r.successor,observed=True)
            if result is not None:
                assert r.goal==result
                recovered += 1
            else:
                assert any(i in p for p in snap.pending)
        # Independent new graph instance. No fitting, no previous bags reused.
        fresh = sample(seed+9000,kind,j+20,False)
        assert fresh==sample(seed+9000,kind,j+20,True)
        seen = {r.words for p in engine.versions for r in p.rows}
        fresh = [w for w in fresh if w not in seen]
        blind = [(w,v,n,g) for w in fresh for v,ns,g in [infer(w)] for n in sorted(ns)]
        for w in fresh:
            assert snap.packed(w) is None
            assert before.read(w).items() <= snap.read(w).items()
        test = [(w,z) for i,(w,v,n,g) in enumerate(blind)
                for z,u,m,h in blind[i+1:] if (v,n)==(u,m) and g!=h]
        def score(tests):
            return {i for i,(w,z) in enumerate(test) if independent(tests,w)!=independent(tests,z)}
        prev,new = score(before.dictionary),score(snap.dictionary)
        assert prev<=new and score(before.tests)<=score(snap.tests)
        yield dict(held=len(test),held_old=len(prev),held_new=len(new),
                   held_fixed=len(score(fixed)),held_stable=len(score(snap.tests)),
                   held_prior=len(score(before.tests)),held_replace=len(score(free)),
                   held_replaced_loss=len(score(before.tests)-score(free)),
                   seed=seed,env=kind,questions=len(snap.questions),edges=len(rows),pairs=len(pairs),
                   packed_ok=packed_ok,packed_bits=sum(len(t[-1]) for t in tokens),
                   packed_loss=len(hits["prior"]-hits["packed"]),recovered=recovered,
                   stable_loss=len(hits["prior"]-hits["stable"]),
                   replace_loss=len(hits["prior"]-hits["replace"]),
                   replace_base_loss=len(hits["base"]-hits["replace"]),
                   fixed_loss=len(hits["fixed"]-hits["stable"]),
                   **{n:len(h) for n,h in hits.items()},
                   widths={n:len(t) for n,t in arms.items()})


if __name__ == "__main__":
    print(json.dumps([row for seed in range(701,709) for row in replay(seed)],sort_keys=True))
