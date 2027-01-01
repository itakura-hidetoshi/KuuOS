"""Local finite observation dictionaries for isolated Kansho snapshots.
Copyright Hidetoshi Itakura. Apache-2.0. No mission writes or execution grants.
Only the rank is payload. Version, view and immutable tables are side data.
"""
from dataclasses import dataclass
from .deadline import encode
from .induction import Snapshot
from .cofinal import Transport


def ticket(z):
    if type(z) is not int:
        raise ValueError("nonintegral coefficient")
    return divmod(z, 2)


def join(t):
    a, r = t
    if type(a) is not int or type(r) is not int or r not in (0, 1):
        raise ValueError("invalid parity witness")
    return 2*a + r


def project(x, axes):
    return tuple(x[i] for i in axes)


def components(x):
    """Disjoint maximal nonzero intervals with original offsets."""
    start = None
    for i, value in enumerate(x + (0,)):
        if value and start is None:
            start = i
        if not value and start is not None:
            yield start, x[start:i]
            start = None


def rebuild(width, terms):
    if type(width) is not int or width < 0:
        raise ValueError("invalid width")
    result = [0]*width
    last = -1
    for start, block in terms:
        if (type(start) is not int or start <= last or not block or not all(block)
                or start + len(block) > width):
            raise ValueError("noncanonical component")
        last = start + len(block)
        result[start:last] = block
    return tuple(result)


@dataclass(frozen=True)
class Chart:
    view: object
    axes: tuple
    profiles: tuple

    @classmethod
    def build(cls, view, rows):
        profiles = tuple(sorted(set(rows)))
        if not profiles or any(len(p) != len(profiles[0]) for p in profiles):
            raise ValueError("empty or ragged profiles")
        # Delete redundant tests, preferring earlier dictionary entries.
        # Minimal by inclusion, not necessarily by cardinality.
        axes = tuple(range(len(profiles[0])))
        for i in reversed(axes):
            rest = tuple(j for j in axes if j != i)
            if len({project(p, rest) for p in profiles}) == len(profiles):
                axes = rest
        return cls(view, axes, tuple(sorted(profiles, key=lambda p: project(p, axes))))

    def locate(self, profile):
        if profile is None or len(profile) != len(self.profiles[0]):
            return None
        key = project(profile, self.axes)
        for i, p in enumerate(self.profiles):
            if project(p, self.axes) == key:
                # Replay the full observation; a projected coincidence is insufficient.
                return i if p == profile else None
        return None


@dataclass(frozen=True)
class Book:
    snapshot: Snapshot
    charts: tuple
    bits: int

    @classmethod
    def learn(cls, snapshot, bits=4):
        if type(bits) is not int or not 0 <= bits <= min(4, snapshot.budget):
            raise ValueError("out of scope budget")
        by_view = {}
        for row in snapshot.rows:
            by_view.setdefault(row.view, set()).add(encode(snapshot.dictionary, row.words))
        return cls(snapshot, tuple(Chart.build(v, bag) for v, bag in by_view.items()), bits)

    def chart(self, view):
        return next((c for c in self.charts if c.view == view), None)

    def capture(self, words, order):
        if not words:
            return None
        words = frozenset(words)
        row = next((r for r in self.snapshot.rows if r.words == words), None)
        if row is None:
            return None
        chart = self.chart(row.view)
        if chart is None or len(chart.profiles) > 1 << self.bits:
            return None
        transport = Transport(self.snapshot)
        panels = {0:transport.issue(words, order), 1:transport.issue(words, order[::-1])}
        combined = transport.assemble({0:0,1:0}, panels)
        if combined is None:
            return None
        rank = chart.locate(combined[0])
        if rank is None:
            return None
        return (self.snapshot.key,self.bits),row.view,rank

    def restore(self, token):
        if token is None:
            return None
        scope, view, rank = token
        if scope != (self.snapshot.key,self.bits):
            raise ValueError("stale observation scope")
        chart = self.chart(view)
        if (chart is None or type(rank) is not int or len(chart.profiles) > 1 << self.bits
                or not 0 <= rank < len(chart.profiles)):
            return None
        return chart.profiles[rank]

    def goal(self, token, successor, *, observed=False):
        if not observed:
            return None
        profile = self.restore(token)
        if profile is None:
            return None
        candidates = {r.goal for r in self.snapshot.rows
                      if r.view == token[1] and r.successor == successor and
                      encode(self.snapshot.dictionary,r.words) == profile}
        return next(iter(candidates)) if len(candidates)==1 else None
