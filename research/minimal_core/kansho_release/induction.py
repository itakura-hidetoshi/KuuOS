"""Induce finite observation plans from raw local paths. Isolated KuuOS only.
Copyright Hidetoshi Itakura. Apache-2.0.
"""
from dataclasses import dataclass, field
from itertools import combinations
from .deadline import Candidate, Deadline, axes, encode, risk


def infer(paths, horizon=2):
    """One bag per replayable source. Only measured paths are positive evidence.
    Return the view, empirical transitions and their continuation questions.
    """
    if paths is None or not paths:
        return None
    if horizon < 1 or any(len(w)<2 or any(type(s) is not int or s < 0 for s in w)
                          for w in paths):
        raise ValueError("expected local natural readings and at least one step")
    roots = {w[0] for w in paths}
    if len(roots) != 1:
        raise ValueError("mixed source views")
    profile = frozenset((w[1],w[2:j]) for w in paths
                        for j in range(2,min(len(w),horizon+1)+1))
    return next(iter(roots)), frozenset(n for n,_ in profile), profile


@dataclass(frozen=True)
class Snapshot:
    key: str
    tests: tuple
    dictionary: tuple
    rows: tuple
    pending: tuple
    missing: tuple

    def capture(self, words):
        if not words:
            return None
        words = frozenset(words)
        # No extrapolated decoding from an unsupported history.
        if not any(r.words == words for r in self.rows):
            return None
        return self.key, next(iter(words))[0], encode(self.tests,words)

    def decode(self, token, successor, *, observed=False):
        """Only decode observed incidences. Caller checks transition provenance.
        Never infer a negative fact from an absent edge.
        """
        if token is None or not observed:
            return None
        key,view,bits = token
        if key != self.key:
            raise ValueError("stale scope")
        values = {r.goal for r in self.rows if r.view == view and r.successor == successor
                  and encode(self.tests,r.words) == bits}
        return next(iter(values)) if len(values)==1 else None


def extend(prior, bank, rows, budget):
    """Bounded exhaustive choice. Require the old payload as a literal prefix."""
    pairs = risk(rows)
    coverage = {t:{(i,j) for i,j in pairs if
                   encode((t,),rows[i].words) != encode((t,),rows[j].words)}
                for t in bank}
    residual = set(pairs).difference(*(coverage[t] for t in prior))
    pool = [t for t in bank if t not in prior and coverage[t] & residual]
    best,miss = (),residual
    for size in range(1,min(len(pool),budget-len(prior))+1):
        if not miss:
            break
        for extra in combinations(pool,size):
            left = residual.difference(*(coverage[t] for t in extra))
            if len(left)<len(miss):
                best,miss = extra,left
    return prior+best, tuple(sorted(miss))


@dataclass
class Induction:
    planner: Deadline = field(default_factory=Deadline)
    versions: tuple = ()

    def learn(self,key,streams,replay,*,budget=4,observe=None):
        """No goal, state id, graph adjacency or candidate transition input.
        replay(index, request) returns a fresh reading of one source.
        """
        if observe is None:
            from .shadow import observe
        prior = self.versions[-1].tests if self.versions else ()
        if not key or type(budget) is not int or not len(prior)<=budget<=4:
            raise ValueError("protected payload cannot shrink")
        if key in self.planner.session.seen:
            raise ValueError("spent scope")
        rows,owners,missing = [],[],[]
        for i,stream in enumerate(streams):
            paths = frozenset(stream) if stream is not None else None
            data = infer(paths)
            if data is None:
                missing.append(i)
                continue
            view,transitions,goal = data
            for n in sorted(transitions):
                rows.append(Candidate(view,n,goal,paths))
                owners.append(i)
        if not rows:
            self.planner.session.seen.add(key)
            return None

        def check(i,j,req):
            a,b = replay(owners[i],req),replay(owners[j],req)
            if a is None or b is None:
                return None
            return frozenset(a),frozenset(b)

        # Stage grammar changes. Do not learn from unconfirmed observations.
        from .language import LanguageSession
        session = self.planner.session
        session.seen.add(key)
        stage = Deadline(LanguageSession(session.model))
        stage.prepare(key,rows,check,slots=24,bits=budget,observe=observe)
        if stage.session.confirmed != stage.session.probes:
            return None
        bank = axes(stage.session.model)
        if not set(prior)<=set(bank):
            raise RuntimeError("missing prior test")
        tests,pending = extend(prior,bank,rows,budget)
        for k,(i,j) in enumerate(risk(rows)):
            a,b = (encode(tests,rows[t].words) for t in (i,j))
            witness = tuple(q for q in range(len(tests)) if a[q]!=b[q])
            state = observe(f"{key}-protected-{k}",witness,True)
            if any(state["non_authority"].values()) or (
                    bool(state["observation_requests"]) != ((i,j) in pending)):
                raise RuntimeError("invalid protected observation")
        snap = Snapshot(key,tests,bank,tuple(rows),pending,tuple(missing))
        session.model = stage.session.model
        session.probes += stage.session.probes
        session.confirmed += stage.session.confirmed
        self.versions += (snap,)
        return snap
