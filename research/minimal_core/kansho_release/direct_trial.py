"""Isolated paired replay, no model calls. Use python3 -m research.minimal_core.kansho_release.direct_trial."""
import json
from collections import Counter
from random import Random
from .induction import Induction
from .induction_trial import sample, independent
from .deadline import risk
from .direct import ProtectedBook, Book, components, rebuild, project, ticket, join


def replay(seed):
    engine = Induction()
    previous = None
    for j, env in enumerate(("C60","grid","tree","irregular","return")):
        bags = sample(seed,env,j,False)
        ref = sample(seed,env,j,True)
        assert bags == ref
        snap = engine.learn(f"direct-{seed}-{j}",bags,lambda i,req:ref[i],budget=2 if not j else 4)
        assert snap is not None
        book = Book.learn(snap,snap.budget)
        protected = ProtectedBook.learn(snap)
        codes = []
        width = len(snap.dictionary)
        order = tuple(Random(100*seed+j).sample(range(width),width))
        out = Counter()
        raw, stored, legacy, reduced = [],[],[],[]
        for chart in book.charts:
            out["tables"] += 1
            out["profiles"] += len(chart.profiles)
            out["all_axes"] += width
            out["kept_axes"] += len(chart.axes)
            assert len({project(p,chart.axes) for p in chart.profiles}) == len(chart.profiles)
            for a in chart.axes:
                sub = tuple(i for i in chart.axes if i != a)
                assert len({project(p,sub) for p in chart.profiles}) < len(chart.profiles)
            for i,p in enumerate(chart.profiles):
                assert chart.locate(p) == i
                assert rebuild(width,tuple(components(p))) == p
                if len(chart.axes) < width:
                    k = next(j for j in range(width) if j not in chart.axes)
                    bad = p[:k]+(not p[k],)+p[k+1:]
                    assert project(bad,chart.axes)==project(p,chart.axes)
                    assert chart.locate(bad) is None
                    out["projection_alias_rejected"] += 1
        for r in snap.rows:
            expect = independent(snap.dictionary,r.words)
            token = book.capture(r.words,order)
            code = protected.issue(r.words,order)
            assert code is not None and 0 <= code[2] < 1<<snap.budget
            codes.append(code)
            g = protected.goal(code,r.successor,observed=True)
            if g is not None:
                assert g==r.goal
                out["safe_goals"] += 1
            assert protected.goal(code,r.successor) is None
            raw.append(expect)
            stored.append(token)
            reduced.append(independent(snap.tests,r.words))
            legacy.append(snap.packed(r.words))
            out["rows"] += 1
            if token is None:
                out["deferred"] += 1
                continue
            assert 0 <= token[-1] < 2**snap.budget
            assert book.restore(token)==expect
            out["exact"] += 1
            goal = book.goal(token,r.successor,observed=True)
            if goal is not None:
                assert goal == r.goal
                out["goals"] += 1
            assert book.goal(token,r.successor) is None
        for i,k in risk(snap.rows):
            assert legacy[i]==legacy[k] or codes[i]!=codes[k]
            out["protected"] += codes[i]!=codes[k]
            out["risk"] += 1
            out["full"] += raw[i] != raw[k]
            out["fixed_axes"] += reduced[i] != reduced[k]
            out["packed"] += legacy[i] != legacy[k]
            out["direct"] += stored[i] is not None and stored[k] is not None and stored[i]!=stored[k]
            for x,y in zip(raw[i],raw[k]):
                assert join(ticket(x-y))==x-y
                out["odd"] += (x-y)%2
        seen = {r.words for v in engine.versions for r in v.rows}
        for w in sample(seed+1000,env,j+11,False):
            if w in seen:
                continue
            assert book.capture(w,order) is None
            assert protected.issue(w,order) is None
            out["unregistered_held"] += 1
            c = book.chart(next(iter(w))[0])
            if c and c.locate(independent(snap.dictionary,w)) is not None:
                out["unregistered_alias"] += 1
        if previous is not None:
            prior, tokens, expected = previous
            for t,x in zip(tokens,expected):
                if t is not None:
                    assert prior.restore(t)==x
                    out["prior_replayed"] += 1
        previous = book,stored,raw
        yield dict(out,seed=seed,env=env,width=width,bits=snap.budget)


if __name__=="__main__":
    rows=[r for seed in range(701,709) for r in replay(seed)]
    print(json.dumps(rows,sort_keys=True))
    print(json.dumps({k:sum(r.get(k,0) for r in rows) for k in set().union(*(r.keys() for r in rows))
                      if k not in ("env","seed","width","bits")},sort_keys=True))
