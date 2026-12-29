"""Exploratory symbol-transport stress test on disjoint seeds.
Only labels change. This deliberately favors label-invariant programs.
"""
from concurrent.futures import ProcessPoolExecutor
import json
from random import Random

from .blind import Observer
from .language import Language
from .language_trial import evaluate, fit, stream, targets


def relabel(data, key):
    # Unknown bijection with disjoint image. All probes see the same map.
    labels = sorted({x for p in data if p for side in p for w in side for x in w})
    fresh = list(range(max(labels)+100, max(labels)+100+len(labels)))
    Random(key).shuffle(fresh)
    mapping = dict(zip(labels, fresh))

    def apply(p):
        if p is None:
            return None
        return tuple({tuple(mapping[x] for x in w) for w in side} for side in p)

    return list(map(apply, data))


def one(seed):
    warm = list(stream(10000+seed, "C60", 16, False))
    prior, _ = Observer().review(warm[:128], "exact")
    old, _ = prior.review(warm[128:])
    base = Language(old)
    depths = {"words": 0, "flat": 1, "grow": 3}
    source = {n: fit(base, 40000+seed, "C60", d, 12, n)[0] for n, d in depths.items()}
    rows = []
    for j, env in enumerate(targets):
        key = 1000*j + seed
        models = dict(old=base, zero=source["grow"])
        for n, d in dict(depths, locked=3).items():
            models[n] = fit(source["grow" if n == "locked" else n], 20000+key, env,
                            d, 16, n, n == "locked")[0]
        data = list(stream(30000+key, env, 16, False))
        assert data == list(stream(30000+key, env, 16, True))
        changed = relabel(data, key)
        before, eligible = evaluate(models, data, key)
        after, denominator = evaluate(models, changed, key+5000)
        assert eligible == denominator
        for n, m in models.items():
            assert before["old"] <= before[n] and after["old"] <= after[n]
            structure = {i for i, p in enumerate(data) if p and
                         any(t.test(p[0]) != t.test(p[1]) for t in m.terms)}
            assert after[n] == structure
            rows.append([env, seed, n, eligible, len(before[n]), len(after[n]),
                         len(after[n]-after["locked"]), len(after["locked"]-after[n])])
    return rows


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions required")
    with ProcessPoolExecutor(max_workers=3) as pool:
        rows = sum(pool.map(one, range(300, 312)), [])
    print(json.dumps(dict(rows=rows, native_calls=12*(3*64+3*(4*64+6*32)),
                          fields="env seed arm eligible original relabeled wins_locked losses_locked",
                          production=False), sort_keys=True, separators=(",", ":")))
