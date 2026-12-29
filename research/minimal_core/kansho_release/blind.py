"""Read-only observation synthesis. No execution authority. Copyright Hidetoshi Itakura."""
from collections import Counter, defaultdict
from dataclasses import dataclass
from itertools import combinations


@dataclass(frozen=True, order=True)
class Rule:
    width: int
    positions: tuple

    def __post_init__(self):
        if not self.positions or tuple(sorted(set(self.positions))) != self.positions:
            raise ValueError("nonempty ordered positions required")
        if min(self.positions) < 0 or max(self.positions) >= self.width:
            raise ValueError("projection outside token")

    def emit(self, word):
        if len(word) != self.width:
            raise ValueError("wrong width")
        return self, tuple(word[i] for i in self.positions)


def exact(w):
    return Rule(len(w), tuple(range(len(w))))


def invent(word, other):
    """Find all minimal sets of positions distinguishing word from every rival."""
    rivals = [v for v in other if len(v) == len(word)]
    differences = [{i for i, a in enumerate(word) if a != v[i]} for v in rivals]
    if not differences or not all(differences):
        return
    minima = []
    for size in range(1, len(word)):
        for pos in combinations(range(len(word)), size):
            if any(previous.issubset(pos) for previous in minima):
                continue
            if all(not d.isdisjoint(pos) for d in differences):
                minima.append(set(pos))
                yield Rule(len(word), pos)


def projected(words, rule):
    return {rule.emit(w) for w in words if len(w) == rule.width}


def inspect_pair(bank, pair):
    if pair is None:
        return "HOLD", ()
    a, b = pair
    hits = []
    for rule in sorted({r for r, _ in bank}):
        hits.extend(sorted((projected(a, rule) ^ projected(b, rule)) & set(bank)))
    return ("DISTINCT", tuple(hits)) if hits else ("HOLD", ())


def uncover(pair, rules):
    a, b = pair
    return {exact(w).emit(w) for w in a ^ b} | set().union(
        *(projected(a, r) ^ projected(b, r) for r in rules))


def select(coverage, remaining, slots, frequency=False):
    chosen = []
    while remaining and len(chosen) < slots:
        if frequency:
            pool = [(len(ids), axis) for axis, ids in coverage.items() if axis not in chosen]
        else:
            pool = [(len(ids & remaining), axis) for axis, ids in coverage.items()
                    if not remaining.isdisjoint(ids)]
        if not pool:
            break
        _, axis = min(pool, key=lambda z: (-z[0], len(z[1][1]), z[1]))
        chosen.append(axis)
        remaining = remaining - coverage[axis]
    return tuple(chosen), remaining


@dataclass(frozen=True)
class Observer:
    bank: tuple = ()
    rules: tuple = ()

    def review(self, pairs, mode="learn", slots=8, rule_slots=4):
        """Batch repair. Preserve old witnesses within a batch, replace across batches."""
        if mode not in {"frequency", "select", "exact", "learn", "reuse", "fixed"}:
            raise ValueError(mode)
        if slots < 0 or rule_slots < 0:
            raise ValueError("negative budget")
        readable = {i: p for i, p in enumerate(pairs) if p is not None}
        residual = {i for i, (a, b) in readable.items() if a != b}
        blind = {i for i in residual if inspect_pair(self.bank, readable[i])[0] == "HOLD"}
        # A frozen vocabulary baseline may only choose from the original bank.
        pool = defaultdict(set)
        votes = Counter()
        for i in sorted(blind if mode == "learn" else ()):
            a, b = readable[i]
            proposed = set()
            for w in a ^ b:
                proposed.update(invent(w, b if w in a else a))
            votes.update(proposed)
        rules = self.rules[:rule_slots] if mode == "reuse" else ()
        if mode == "learn":
            rules = tuple(sorted(votes, key=lambda r: (-votes[r], r))[:rule_slots])
        if mode == "fixed":
            rules = tuple(Rule(n, (n-1,)) for n in (2, 3, 4))[:rule_slots]
        for i in sorted(residual):
            axes = uncover(readable[i], rules)
            if mode == "select":
                axes.intersection_update(self.bank)
            for axis in axes:
                pool[axis].add(i)
        bank, left = select(pool, residual, slots, mode == "frequency")
        return Observer(bank, rules), dict(
            blind=len(blind), unavailable=len(pairs)-len(readable),
            silent=len(readable)-len(residual), residual=len(left),
            lost=sum(i in left for i in residual-blind),
            repaired=len(blind-left), new_axes=len(set(bank)-set(self.bank)),
            new_rules=len(set(rules)-set(self.rules)), candidates=len(pool),
            proposed=len(votes), selected=len(bank))

    def guarded(self, batches):
        """Choose a rule update on held-out support blocks, then refit with all support."""
        pairs = [p for block in batches for p in block]
        if len(batches) < 2:
            return self, {"decision": "HOLD"}
        scores = {}
        for mode in ("reuse", "fixed", "learn"):
            gain = 0
            for i, block in enumerate(batches):
                train = [p for j, other in enumerate(batches) if i != j for p in other]
                model, _ = self.review(train, mode)
                gain += sum(inspect_pair(model.bank, p)[0] == "DISTINCT" for p in block)
            scores[mode] = gain
        incumbent = sum(inspect_pair(self.bank, p)[0] == "DISTINCT" for p in pairs)
        best = max(scores, key=scores.get)
        record = dict(scores=scores, incumbent=incumbent)
        if scores[best] <= incumbent:
            return self, dict(record, decision="HOLD")
        model, audit = self.review(pairs, best)
        return model, dict(record, decision=best, **audit)

    def cycle(self, tag, pair, observe):
        """Adapter to the native observation -> verify -> learn -> replan shadow route."""
        verdict, witnesses = inspect_pair(self.bank, pair)
        evidence = [(r.width, r.positions, value) for r, value in witnesses]
        state = observe(tag, evidence, pair is not None)
        if any(state["non_authority"].values()):
            raise RuntimeError("unexpected authority")
        return verdict, evidence, state
