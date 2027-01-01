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


def assign(size, limit, edges, old, nodes=50000):
    """Keep every previously separated protected pair. Bounded search, safe incumbent."""
    if size <= limit:
        return tuple(range(size))
    if len(old)!=size or any(not 0 <= x < limit for x in old):
        raise ValueError("bad incumbent")
    must = [(i,j) for i,j in edges if old[i]!=old[j]]
    best = tuple(old)
    score = len(must)
    order = sorted(range(size),key=lambda i:-sum(i in e for e in edges))
    labels = [-1]*size

    def visit(depth, used):
        nonlocal nodes, best, score
        if nodes<=0 or score==len(edges):
            return
        nodes -= 1
        if any(labels[i]>=0 and labels[i]==labels[j] for i,j in must):
            return
        possible = sum(labels[i]<0 or labels[i]!=labels[j] for i,j in edges)
        if possible <= score:
            return
        if depth==size:
            best,score=tuple(labels),possible
            return
        if depth >= 128:
            return
        i=order[depth]
        for label in range(min(limit,used+1)):
            labels[i]=label
            visit(depth+1,max(used,label+1))
            labels[i]=-1
            if nodes<=0 or score==len(edges):
                break
    visit(0,0)
    return best


@dataclass(frozen=True)
class ProtectedBook:
    """A goal may be decoded even if the complete profile exceeds the budget."""
    book: Book
    labels: tuple

    @classmethod
    def learn(cls, snapshot):
        from .deadline import risk
        book = Book.learn(snapshot,snapshot.budget)
        labels = []
        for c in book.charts:
            rows = [r for r in snapshot.rows if r.view==c.view]
            idx = [c.locate(encode(snapshot.dictionary,r.words)) for r in rows]
            old = [0]*len(c.profiles)
            for k,r in zip(idx,rows):
                bits = snapshot.packed(r.words)[2]
                old[k] = sum(int(b)<<j for j,b in enumerate(bits))
            edges = [(idx[i],idx[j]) for i,j in risk(rows)]
            choice = assign(len(c.profiles),1<<book.bits,edges,old)
            if any(old[i]!=old[j] and choice[i]==choice[j] for i,j in edges):
                raise RuntimeError("lost protected distinction")
            labels.append(choice)
        return cls(book,tuple(labels))

    def issue(self, words, order):
        snap = self.book.snapshot
        if not words:
            return None
        words = frozenset(words)
        row = next((r for r in snap.rows if r.words==words),None)
        if row is None:
            return None
        c = self.book.chart(row.view)
        t = Transport(snap)
        merged = t.assemble({0:0,1:0},{0:t.issue(words,order),1:t.issue(words,order[::-1])})
        if merged is None:
            return None
        i = c.locate(merged[0])
        if i is None:
            return None
        return (snap.key,"protected-v5",self.book.bits),row.view,self.labels[self.book.charts.index(c)][i]

    def goal(self, token, successor, *, observed=False):
        if not observed or token is None:
            return None
        snap = self.book.snapshot
        key,view,label = token
        if key!=(snap.key,"protected-v5",self.book.bits):
            raise ValueError("stale scope")
        c = self.book.chart(view)
        if c is None or type(label) is not int or not 0<=label<1<<self.book.bits:
            return None
        tags = self.labels[self.book.charts.index(c)]
        answers = {r.goal for r in snap.rows if r.view==view and r.successor==successor
                   and tags[c.locate(encode(snap.dictionary,r.words))]==label}
        return next(iter(answers)) if len(answers)==1 else None
