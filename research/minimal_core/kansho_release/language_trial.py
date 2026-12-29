"""LLM-free conservative-language trial. Run as a module from the repository root."""
from concurrent.futures import ProcessPoolExecutor
from dataclasses import asdict
import hashlib
import json
from .blind import Observer
from .blind_trial import confirm, observe, stream, targets
from .language import Language, LanguageSession


def reference(term, words):
    # Independent relational evaluation with distinct tuples of ancestor keys.
    live = {tuple(w[op.column] for op in term.code) for w in words if len(w) == term.width}
    for op in reversed(term.code):
        counts = {}
        for key in live:
            counts[key[:-1]] = counts.get(key[:-1], 0)+1
        live = {k for k, v in counts.items() if v >= op.minimum}
    return bool(live)


def fit(start, key, env, depth, limit, tag, freeze=False):
    data = list(stream(key, env, 4, False))
    ref = list(stream(key, env, 4, True))
    assert data == ref
    session = LanguageSession(start)
    for j in range(0, 64, 16):
        session.ingest(f"{tag}-{key}-{j}", data[j:j+16], observe, lambda i, _: ref[j+i])
    audit = session.revise(limit, depth, freeze)
    model = session.model
    assert model.size() <= limit
    assert model.bank[:len(start.bank)] == start.bank
    assert model.terms[:len(start.terms)] == start.terms
    assert start.grammar <= model.grammar
    assert not freeze or start.grammar == model.grammar
    return model, dict(audit, probes=session.probes, confirmed=session.confirmed)


def evaluate(models, tests, key):
    positives = {name: set() for name in models}
    eligibility = set()
    for i, pair in enumerate(tests):
        if pair is not None and pair[0] != pair[1]:
            eligibility.add(i)
        cache = {}
        for name, model in models.items():
            hit = bool(model.witnesses(pair))
            if i % 16 == 0:
                status, _, state = model.cycle(f"v2-{name}-{key}-{i}", pair, observe)
                assert (status == "DISTINCT") == hit
                assert len(state["observation_requests"]) == int(not hit)
            if pair is not None:
                for term in model.terms:
                    if term not in cache:
                        values = [reference(term, side) for side in pair]
                        assert values == [term.test(side) for side in pair]
                        cache[term] = values[0] != values[1]
            assert hit == (confirm(model.bank, pair) or any(cache.get(t, False) for t in model.terms))
            if hit:
                assert i in eligibility
                positives[name].add(i)
    return positives, len(eligibility)


def fingerprint(model):
    return dict(words=[(r.width, r.positions, v) for r, v in model.bank],
                grammar=[asdict(p) for p in sorted(model.grammar)],
                programs=[asdict(t) for t in model.terms])


def run_seed(seed):
    warm = list(stream(10000+seed, "C60", 16, False))
    prior, _ = Observer().review(warm[:128], "exact")
    old, _ = prior.review(warm[128:])
    base = Language(old)
    # Up to four new probes on source and four more on the target.
    depths = {"words": 0, "flat": 1, "grow": 3}
    source, traces = {}, {}
    for name, depth in depths.items():
        source[name], traces[name] = fit(base, 40000+seed, "C60", depth, 12, name)
    rows = []
    for n, kind in enumerate(targets):
        key = n*1000+seed
        models = dict(old=base, zero=source["grow"])
        log = {}
        for name, depth in dict(depths, locked=3).items():
            start = source["grow" if name == "locked" else name]
            models[name], log[name] = fit(start, 20000+key, kind, depth, 16,
                                          name, name == "locked")
        # No held-out pair reaches fit. All arms face the same future worlds.
        tests = list(stream(30000+key, kind, 16, False))
        assert tests == list(stream(30000+key, kind, 16, True))
        hits, eligible = evaluate(models, tests, key)
        assert all(hits["old"] <= v for v in hits.values())
        assert hits["zero"] <= hits["grow"] and hits["zero"] <= hits["locked"]
        digest = hashlib.sha256(json.dumps([None if p is None else [sorted(a) for a in p]
                                             for p in tests]).encode()).hexdigest()
        for name, m in models.items():
            h = hits[name]
            rows.append(dict(seed=seed, env=kind, arm=name, eligible=eligible, hits=len(h),
                missing=tests.count(None), lost=len(hits["old"]-h),
                wins_words=len(h-hits["words"]), losses_words=len(hits["words"]-h),
                wins_locked=len(h-hits["locked"]), losses_locked=len(hits["locked"]-h),
                nested=sum(len(t.code)>1 for t in m.terms), size=m.size(),
                audit=log.get(name), model=fingerprint(m), test_sha256=digest))
    return dict(source=traces, rows=rows)


def replay(seed):
    # Repeat the exact V1 transfer cases. Keep the union of its previous bank and revision.
    data = list(stream(10000+seed, "C60", 16, False))
    prior, _ = Observer().review(data[:128], "exact")
    old, _ = prior.review(data[128:])
    rows = []
    for n, env in enumerate(targets):
        key = seed+1000*n
        src = list(stream(20000+key, env, 4, False))
        revised, _ = old.guarded([src[i:i+16] for i in range(0, 64, 16)])
        merged = Language(old, tuple(a for a in revised.bank if a not in old.bank))
        assert merged.size() <= 16
        data = list(stream(30000+key, env, 16, False))
        def detected(bank):
            return {i for i, p in enumerate(data) if confirm(bank, p)}
        a, b = detected(old.bank), detected(revised.bank)
        union = {i for i, p in enumerate(data) if merged.witnesses(p)}
        assert union == a | b
        rows.append([seed, env, len(a), len(b), len(a-b), len(union), merged.size()])
    return rows


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions required")
    with ProcessPoolExecutor(max_workers=3) as pool:
        runs = list(pool.map(run_seed, range(200, 212)))
        history = list(pool.map(replay, range(100, 112)))
    print(json.dumps(dict(runs=runs, replay=history, production=False,
                          native_calls=12*(3*64+3*(4*64+6*16))), sort_keys=True, separators=(",", ":")))
