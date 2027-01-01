"""Run from the KuuOS root using python3 -m research.minimal_core.kansho_release.cofinal_trial."""
from collections import Counter
from random import Random
import json

from .induction import Induction
from .induction_trial import sample, independent
from .deadline import risk
from .cofinal import Transport, paired, unpair


def run(seed):
    model = Induction()
    for j, env in enumerate(("C60","grid","tree","irregular","return")):
        bags = sample(seed, env, j, False)
        ref = sample(seed, env, j, True)
        assert bags == ref
        snapshot = model.learn(f"cofinal-{seed}-{j}", bags, lambda i, req: ref[i],
                               budget=2 if not j else 4)
        assert snapshot is not None
        adapter = Transport(snapshot)
        width = len(snapshot.dictionary)
        order = tuple(range(width))
        rng = Random(seed*100+j)
        alt = tuple(rng.sample(order, width))
        scope = {"north":0,"south":0}
        out = Counter()
        recovered = []
        raw = []
        expectations = []
        for row in snapshot.rows:
            a, b = (adapter.issue(row.words, perm) for perm in (order,alt))
            panels = {"north":a,"south":b}
            expected = tuple(map(int,independent(snapshot.dictionary,row.words)))
            expectations.append(expected)
            raw.append(a.sent)
            assert adapter.assemble(scope, {"north":a}) is None
            out["rows"] += 1
            out["raw_equal"] += a.sent == b.sent
            out["cap4"] += adapter.assemble(scope, panels, 4) is not None
            out["full_terms"] += 2*width
            out["adaptive_terms"] += adapter.read(a)[1]+adapter.read(b)[1]
            found = adapter.assemble(scope, panels)[0]
            assert found == expected
            recovered.append(found)
            out["exact"] += 1
        for i,k in risk(snapshot.rows):
            out["risk"] += 1
            out["prior_distinct"] += expectations[i] != expectations[k]
            out["retained"] += recovered[i] != recovered[k]
            out["raw_distinct"] += raw[i] != raw[k]
            for x,y in zip(recovered[i],recovered[k]):
                s,d = paired((x,y))
                assert (s,-d) == paired((y,x)) and unpair(s,d) == (x,y)
                out["odd"] += d%2
        assert out["prior_distinct"] == out["retained"]
        # Additional bags from disjoint generator seeds, without retraining.
        seen = {r.words for snap in model.versions for r in snap.rows}
        out["held"] = 0
        for words in sample(seed+1000, env, j+11, False):
            if words in seen:
                continue
            panels = {name:adapter.issue(words, perm) for name,perm in zip(scope,(order,alt))}
            assert adapter.assemble(scope, panels)[0] == independent(snapshot.dictionary,words)
            out["held"] += 1
        yield dict(out,seed=seed,env=env,width=width)


if __name__ == "__main__":
    results = [row for seed in range(701,709) for row in run(seed)]
    print(json.dumps(results, sort_keys=True))
    print(json.dumps({k:sum(r.get(k,0) for r in results) for k in sorted(set().union(*(r.keys() for r in results)))
                      if k not in ("seed","env","width")}, sort_keys=True))
