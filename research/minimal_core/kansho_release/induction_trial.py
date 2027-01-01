"""Paired prequential replay. No model calls or mission effects."""
import json
from random import Random
from .blind_trial import sim, k
from .language_trial import reference
from .induction import Induction, extend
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
        recovered = 0
        for i,r in enumerate(rows):
            result = snap.decode(snap.capture(r.words),r.successor,observed=True)
            if result is not None:
                assert r.goal==result
                recovered += 1
            else:
                assert any(i in p for p in snap.pending)
        yield dict(seed=seed,env=kind,edges=len(rows),pairs=len(pairs),
                   probes=engine.planner.session.probes,recovered=recovered,
                   stable_loss=len(hits["prior"]-hits["stable"]),
                   replace_loss=len(hits["prior"]-hits["replace"]),
                   replace_base_loss=len(hits["base"]-hits["replace"]),
                   fixed_loss=len(hits["fixed"]-hits["stable"]),
                   **{n:len(h) for n,h in hits.items()},
                   widths={n:len(t) for n,t in arms.items()})


if __name__ == "__main__":
    print(json.dumps([row for seed in range(701,709) for row in replay(seed)],sort_keys=True))
