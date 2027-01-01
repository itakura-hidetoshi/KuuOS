"""Pre-update observation planner for the isolated KuuOS belief cycle.
Copyright Hidetoshi Itakura. Apache-2.0. No mission writes or execution grants.
"""
from dataclasses import dataclass, field
from itertools import combinations
from .blind import projected
from .language import LanguageSession


@dataclass(frozen=True)
class Candidate:
    # A local counterfactual. Only words are visible to axis generation.
    view: object
    successor: object
    goal: object
    words: frozenset | None


def risk(rows):
    return tuple((i, j) for i, j in combinations(range(len(rows)), 2)
                 if rows[i].view == rows[j].view
                 and rows[i].successor == rows[j].successor
                 and rows[i].goal != rows[j].goal)


def axes(model):
    return tuple(("word", p) for p in model.bank) + tuple(("count", t) for t in model.terms)


def encode(tests, words):
    if not tests:
        return ()
    if words is None:
        return None
    return tuple(t.test(words) if k == "count" else t in projected(words, t[0])
                 for k, t in tests)


@dataclass(frozen=True)
class Record:
    scope: str
    view: object
    successor: object
    bits: tuple


@dataclass(frozen=True)
class Plan:
    scope: str
    tests: tuple
    pending: tuple
    # Local decoding table, separate from the payload retained for a sample.
    table: tuple

    def blocked(self, view):
        return any(self.table[i][0] == view for i, _ in self.pending)

    def capture(self, view, words):
        bits = encode(self.tests, words)
        if self.blocked(view) or bits is None:
            return None
        return self.scope, view, bits

    def recover(self, record):
        if record.scope != self.scope or self.blocked(record.view):
            raise ValueError("unresolved or different context")
        matches = [g for v, n, b, g in self.table
                   if (v, n, b) == (record.view, record.successor, record.bits)]
        if not matches or any(g != matches[0] for g in matches):
            raise ValueError("missing or ambiguous evidence")
        return matches[0]


@dataclass
class Deadline:
    session: LanguageSession = field(default_factory=LanguageSession)

    def prepare(self, key, rows, probe, slots=16, bits=4, depth=3, observe=None, protect=None):
        """Use a fresh key for each finite context and proposed transition.
        probe receives two row indices and a scoped native refresh request.
        Only the caller knows whether its transition model is complete.
        """
        if observe is None:
            from .shadow import observe
        rows = tuple(rows)
        if not rows or not key or min(bits, depth) < 0 or slots < self.session.model.size():
            raise ValueError("invalid context or protected budget")
        if protect is not None:
            protect = tuple(protect)
            if bits > 4 or slots > 24 or len(protect) > bits:
                raise ValueError("protected search bound exceeded")
            if not set(protect) <= set(axes(self.session.model)):
                raise ValueError("unknown protected axis")
        if self.session.blocks:
            raise ValueError("unfinished observation batch")
        if any(x.view is None or x.successor is None or x.goal is None for x in rows):
            raise ValueError("incomplete transition model")
        pairs = risk(rows)
        samples = [None if rows[i].words is None or rows[j].words is None
                   else (rows[i].words, rows[j].words) for i, j in pairs]
        self.session.ingest(key, samples, observe, lambda k, req: probe(*pairs[k], req))
        confirmed = tuple(self.session.blocks[-1])
        self.session.revise(slots, depth)
        # Keep the complete language. Serialize only useful axes in this context.
        bank = axes(self.session.model)
        coverage = {}
        for test in bank:
            coverage[test] = {p for p, sample in zip(pairs, confirmed)
                              if sample is not None and
                              encode((test,), sample[0]) != encode((test,), sample[1])}
        todo, chosen = set(pairs), []
        while todo and len(chosen) < bits:
            active = [t for t in bank if coverage[t] & todo]
            if not active:
                break
            winner = max(active, key=lambda t: len(coverage[t] & todo))
            chosen.append(winner)
            todo -= coverage[winner]
        if protect is not None:
            # Bounded exact search with a feasible incumbent. Preserve every
            # currently witnessed distinction, then minimize remaining risk
            # and finally payload length. No promise on unseen contexts.
            required = set().union(*(coverage[t] for t in protect))
            chosen, todo = protect, set(pairs) - required
            useful = [t for t in bank if coverage[t]]
            for n in range(bits + 1):
                for subset in combinations(useful, n):
                    hits = set().union(*(coverage[t] for t in subset))
                    if required <= hits and (len(pairs)-len(hits), n) < (len(todo),len(chosen)):
                        chosen, todo = subset, set(pairs)-hits
                if not todo:
                    break
        for k, sample in enumerate(confirmed):
            evidence = tuple(j for j, t in enumerate(chosen) if pairs[k] in coverage[t])
            state = observe(f"{key}-retained-{k}", evidence, sample is not None)
            if any(state["non_authority"].values()):
                raise RuntimeError("unexpected authority")
            if bool(state["observation_requests"]) != (pairs[k] in todo):
                raise RuntimeError("belief and retained evidence disagree")
        tests = tuple(chosen)
        table = tuple((r.view, r.successor, encode(tests, r.words), r.goal) for r in rows)
        return Plan(key, tests, tuple(sorted(todo)), table)
