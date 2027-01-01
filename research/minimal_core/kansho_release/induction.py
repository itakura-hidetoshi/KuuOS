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


def questions(rows):
    """Generate a distinguishing question for every real overlap. Reuse the
    question covering most residual obligations; stop as soon as all are met.
    """
    residual = set(risk(rows))
    chosen = []
    while residual:
        cover = {}
        for i,j in sorted(residual):
            for q in rows[i].goal ^ rows[j].goal:
                cover.setdefault(q,set()).add((i,j))
        best = min(cover,key=lambda q:(-len(cover[q]),len(q[1]),q))
        chosen.append(best)
        residual -= cover[best]
    return tuple(chosen)


@dataclass(frozen=True)
class Snapshot:
    key: str
    tests: tuple
    dictionary: tuple
    questions: tuple
    rows: tuple
    pending: tuple
    missing: tuple

    budget: int

    def read(self, words):
        """Uncompressed observation path, including novel readable inputs."""
        return {t:encode((t,),words)[0] for t in self.dictionary} if words else None

    def packed(self, words):
        """Only known profiles can use this local table. Width is per payload."""
        if not words or not any(r.words==words for r in self.rows):
            return None
        view = next(iter(words))[0]
        values = self.codes(view)
        if len(values)>2**self.budget:
            # Keep previous protected readings on overflow. Never wrap ranks.
            return (self.key,"packed"),view,encode(self.tests,words)
        rank = values.index(encode(self.dictionary,words))
        return (self.key,"packed"),view,tuple(bool(rank & (1<<i)) for i in range((len(values)-1).bit_length()))

    def codes(self, view):
        return sorted({encode(self.dictionary,r.words) for r in self.rows if r.view==view})

    def unpack(self, token, successor, *, observed=False):
        if token is None or not observed:
            return None
        key,view,bits = token
        if key != (self.key,"packed"):
            raise ValueError("stale scope")
        values = self.codes(view)
        if len(values)>2**self.budget:
            return self.decode((self.key,view,bits),successor,observed=observed)
        if not values or len(bits)!=(len(values)-1).bit_length():
            return None
        rank = sum(1<<i for i,b in enumerate(bits) if b)
        if rank>=len(values):
            return None
        goals = {r.goal for r in self.rows if r.view==view and r.successor==successor
                 and encode(self.dictionary,r.words)==values[rank]}
        return next(iter(goals)) if len(goals)==1 else None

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
        if type(key) is not str or not key or type(budget) is not int or not len(prior)<=budget<=4:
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

        # Only commit questions needed to separate empirical overlaps.
        prompts = questions(rows)
        targets = [Candidate(r.view,r.successor,tuple(q in r.goal for q in prompts),
                             r.words) for r in rows]
        if risk(targets)!=risk(rows):
            raise RuntimeError("generated questions missed an overlap")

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
        stage.prepare(key,targets,check,slots=24,bits=budget,observe=observe)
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
        snap = Snapshot(key,tests,bank,prompts,tuple(rows),pending,tuple(missing),budget)
        coded = [snap.packed(r.words)[2] for r in rows]
        for k,(i,j) in enumerate(risk(rows)):
            changes = tuple(q for q,(a,b) in enumerate(zip(coded[i],coded[j])) if a!=b)
            result = observe(f"{key}-packed-{k}",changes,True)
            if any(result["non_authority"].values()) or (
                    bool(result["observation_requests"]) != (not changes)):
                raise RuntimeError("invalid compressed observation")
        session.model = stage.session.model
        session.probes += stage.session.probes
        session.confirmed += stage.session.confirmed
        self.versions += (snap,)
        return snap
