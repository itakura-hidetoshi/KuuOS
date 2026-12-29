"""Conservative grammar induction on native shadow observations. Apache-2.0.
Copyright Hidetoshi Itakura / 板倉英俊. No executor or production switches.
"""
from collections import defaultdict
from dataclasses import dataclass, field
from itertools import chain

from .blind import Observer, inspect_pair, invent, uncover
from .blind_session import Session


@dataclass(frozen=True, order=True)
class Production:
    # G -> count(column, minimum, G). The child is an open grammar slot.
    column: int
    minimum: int

    def __post_init__(self):
        if self.column < 0 or self.minimum < 1:
            raise ValueError("invalid production")


@dataclass(frozen=True, order=True)
class Term:
    width: int
    code: tuple

    def __post_init__(self):
        if not self.code or self.width < 1 or any(p.column >= self.width for p in self.code):
            raise ValueError("ill-typed program")
        if len({p.column for p in self.code}) != len(self.code):
            raise ValueError("each descent must consume a fresh column")

    def test(self, words):
        return holds(tuple(w for w in words if len(w) == self.width), self.code)


def groups(words, col):
    parts = defaultdict(list)
    for w in words:
        parts[w[col]].append(w)
    return parts.values()


def count(words, col, child):
    return sum(holds(part, child) for part in groups(words, col))


def holds(words, code):
    if not code:
        return bool(words)
    root = code[0]
    return count(words, root.column, code[1:]) >= root.minimum


def induce(a, b, grammar, depth):
    """Synthesize constructors from unequal counts, including within subgroups.
    Compose with previously learned productions without enumerating an axis catalog.
    """
    for width in sorted({len(w) for w in a | b}):
        sides = [tuple(w for w in side if len(w) == width) for side in (a, b)]
        if not all(sides):
            continue
        # Width and column zero are constant in this simulator's paired probes.
        cols = [i for i in range(width) if len({w[i] for w in chain(*sides)}) > 1]
        tails = {()}
        for _ in range(min(depth, len(cols))):
            expanded = set()
            for tail in tails:
                for col in cols:
                    if any(p.column == col for p in tail):
                        continue
                    left, right = (count(s, col, tail) for s in sides)
                    if left != right:
                        yield Term(width, (Production(col, min(left, right)+1),) + tail)
                    if len(tail)+1 >= depth:
                        continue
                    # Learn inner cut points from partitions even if total counts tie.
                    cuts = {p.minimum for p in grammar if p.column == col}
                    for parent in cols:
                        if parent == col or any(p.column == parent for p in tail):
                            continue
                        levels = {count(g, col, tail) for side in sides
                                  for g in groups(side, parent)}
                        cuts.update(k+1 for k in levels if k < max(levels))
                    expanded.update((Production(col, k),)+tail for k in cuts)
            tails = expanded
            if not tails:
                break


@dataclass(frozen=True)
class Language:
    original: Observer
    additions: tuple = ()
    terms: tuple = ()
    grammar: frozenset = frozenset()

    def __post_init__(self):
        if any(p not in self.grammar for t in self.terms for p in t.code):
            raise ValueError("unlicensed production")

    @property
    def bank(self):
        return self.original.bank + self.additions

    def size(self):
        return len(self.bank) + len(self.terms)

    def witnesses(self, pair):
        if pair is None:
            return ()
        a, b = pair
        old = tuple(("word", r.width, r.positions, v)
                    for r, v in inspect_pair(self.bank, pair)[1])
        new = tuple(("count", t.width, tuple((p.column, p.minimum) for p in t.code))
                    for t in self.terms if t.test(a) != t.test(b))
        return old + new

    def cycle(self, tag, pair, observe):
        evidence = self.witnesses(pair)
        state = observe(tag, evidence, pair is not None)
        if any(state["non_authority"].values()):
            raise RuntimeError("unexpected authority")
        return "DISTINCT" if evidence else "HOLD", evidence, state

    def grow(self, pairs, slots, depth, freeze=False):
        """depth=0 uses only V1 tests, depth=1 forbids nesting. Slots include originals."""
        if slots < self.size() or depth < 0:
            raise ValueError("insufficient space for protected state")
        blind = {i: p for i, p in enumerate(pairs)
                 if p is not None and p[0] != p[1] and not self.witnesses(p)}
        if self.size() == slots or not blind:
            return self, dict(blind=len(blind), residual=len(blind), candidates=0)
        programs, projections = set(), set(self.original.rules)
        for a, b in blind.values():
            for w in a ^ b:
                projections.update(invent(w, b if w in a else a))
            if depth:
                programs.update(induce(a, b, self.grammar, depth))
        if freeze:
            programs = {t for t in programs if set(t.code) <= self.grammar}
        cover = defaultdict(set)
        for i, (a, b) in blind.items():
            for axis in uncover((a, b), projections):
                cover[(1, axis)].add(i)
            for t in programs:
                if t.test(a) != t.test(b):
                    cover[(0, t)].add(i)
        remain = set(blind)
        words, terms = [], []
        while remain and self.size()+len(words)+len(terms) < slots:
            # Prefer compositional tests to literal constants on equal gain.
            active = [k for k, ids in cover.items() if not ids.isdisjoint(remain)]
            if not active:
                break
            key = min(active, key=lambda k: (-len(cover[k] & remain), k[0],
                      len(k[1].code) if not k[0] else len(k[1][1]), k[1]))
            (words if key[0] else terms).append(key[1])
            remain.difference_update(cover[key])
        grammar = self.grammar.union(p for t in terms for p in t.code)
        result = Language(self.original, self.additions+tuple(words),
                          self.terms+tuple(terms), grammar)
        return result, dict(blind=len(blind), residual=len(remain),
                            candidates=len(cover), new_rules=len(grammar-self.grammar),
                            new_terms=len(terms), new_words=len(words))


@dataclass
class LanguageSession(Session):
    model: Language = field(default_factory=lambda: Language(Observer()))

    def ingest(self, key, pairs, observe, probe):
        def stable(i, request):
            p = probe(i, request)
            if p is not None and p != pairs[i]:
                raise ValueError("different episode evidence")
            return p
        super().ingest(key, pairs, observe, stable)

    def revise(self, slots=16, depth=3, freeze=False):
        """Keep the V1 native request gate. A blocked budget leaves the state intact."""
        grown, audit = self.model.grow(list(chain.from_iterable(self.blocks)), slots, depth, freeze)
        self.model = grown
        self.blocks.clear()
        return audit
