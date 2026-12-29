"""Run at repository root: python3 -m research.minimal_core.kansho_release.blind_trial"""
from collections import Counter, defaultdict
from dataclasses import asdict
from hashlib import sha256
from pathlib import Path
import json
import runpy

from .blind import Observer, inspect_pair
from .shadow import observe

sim = runpy.run_path(str(Path(__file__).resolve().parents[1] / "integration" /
                         "kansho_k10_counterfactual.py"))
k = sim["k"]
arms = ("frequency", "select", "exact", "fixed", "reuse", "learn")
targets = ("grid", "tree", "irregular")


def stream(seed, kind, size, ref):
    base = k["graph"](ref)
    graph = sim["skeleton"](base, seed, kind)
    for j in range(size):
        groups = sim["world"](graph, seed, j, kind, ref)
        for i, pair in enumerate(k["pairs"](groups, seed, j)):
            yield None if sim["mix"](seed, i, 99173+j) % 32 == 0 else pair


def confirm(bank, pair):
    if pair is None:
        return False
    def matches(words, rule, value):
        return any(len(w) == rule.width and
                   all(w[i] == a for i, a in zip(rule.positions, value))
                   for w in words)
    return any(matches(pair[0], r, v) != matches(pair[1], r, v) for r, v in bank)


def evaluate(observer, tests, tag):
    totals = Counter()
    hits = set()
    for i, p in enumerate(tests):
        if i % 16 == 0:
            verdict, evidence, state = observer.cycle(f"{tag}-{i}", p, observe)
            assert state["claims"]["separator"]["status"] == (
                "observed_positive" if evidence else "unknown")
            totals["native"] += 1
        else:
            verdict = inspect_pair(observer.bank, p)[0]
        positive = verdict == "DISTINCT"
        assert positive == confirm(observer.bank, p)
        if p is None:
            totals["missing"] += 1
            assert not positive
        elif p[0] == p[1]:
            totals["silent"] += 1
            assert not positive
        else:
            totals["eligible"] += 1
            if positive:
                hits.add(i)
    totals.update(hits=len(hits), slots=len(observer.bank),
                  projected=sum(len(v) < r.width for r, v in observer.bank),
                  coordinates=sum(len(v) for r, v in observer.bank))
    return totals, hits


def run(followup=False):
    rows = []
    total = defaultdict(Counter)
    digest = sha256()
    seeds = range(100, 112) if followup else range(12)
    for seed in seeds:
        train = list(stream(10000+seed, "C60", 16, False))
        warm, source = train[:128], train[128:]
        vocabulary, _ = Observer().review(warm, "frequency", 48)
        prior, _ = Observer().review(warm, "exact")
        trained = {}
        audits = {}
        for arm in arms:
            base = vocabulary if arm == "select" else prior
            mode = "learn" if arm == "reuse" else arm
            trained[arm], audits[arm] = base.review(source, mode)
        for n, kind in enumerate(targets):
            # Separate support and test seeds. No adaptation inside a test stream.
            key = 1000*n + seed
            support = list(stream(20000+key, kind, 4, False))
            adapted = {}
            logs = {}
            for arm in arms:
                base = vocabulary if arm == "select" else trained[arm]
                adapted[arm], logs[arm] = base.review(support, arm)
            assert trained["reuse"] == trained["learn"]
            assert adapted["reuse"].rules == trained["learn"].rules
            if followup:
                # Use only the four support worlds to choose the revision policy.
                adapted["guard"], logs["guard"] = trained["learn"].guarded(
                    [support[i:i+16] for i in range(0, 64, 16)])
            tests = list(stream(30000+key, kind, 16, False))
            reference = list(stream(30000+key, kind, 16, True))
            assert tests == reference
            digest.update(json.dumps([None if p is None else [sorted(a) for a in p]
                                      for p in tests]).encode())
            for stage, banks, info in (("frozen", trained, audits),
                                        ("adapt", adapted, logs)):
                if followup and stage == "frozen":
                    continue
                scores, hit = {}, {}
                for arm in banks:
                    observer = banks[arm]
                    assert len(observer.bank) <= 8 and len(observer.rules) <= 4
                    scores[arm], hit[arm] = evaluate(observer, tests,
                        f"blind-{key}-{stage}-{arm}")
                for arm in banks:
                    row = scores[arm]
                    row.update(wins=len(hit[arm]-hit["exact"]),
                               losses=len(hit["exact"]-hit[arm]))
                    if followup:
                        for ref in ("fixed", "learn", "reuse"):
                            row["wins_"+ref] = len(hit[arm]-hit[ref])
                            row["losses_"+ref] = len(hit[ref]-hit[arm])
                    total[f"{stage}/{kind}/{arm}"].update(row)
                    rows.append(dict(seed=seed, target=kind, stage=stage, arm=arm,
                                     test=row, review=info[arm], model=asdict(banks[arm])))
    return dict(totals=total, rows=rows, test_sha256=digest.hexdigest(),
                native_calls=sum(v["native"] for v in total.values()),
                production=False)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("checks must be enabled")
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--followup", action="store_true")
    print(json.dumps(run(parser.parse_args().followup), sort_keys=True, separators=(",", ":")))
