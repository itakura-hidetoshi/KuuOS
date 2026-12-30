"""Finite positive Horn replay. Names must include scope and instantiation.
The caller supplies checked rules and independent inputs, never stale closure.
A missing proof is not negation. No permission or world effect here.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import dataclass
from itertools import product
from collections import Counter
from hashlib import sha256
import json


@dataclass(frozen=True)
class Rule:
    source: str
    head: str
    body: tuple


def replay(rules, inputs):
    """Keep first derivation for execution. All alternatives remain in rules."""
    known = dict.fromkeys(sorted(inputs))
    while True:
        batch = {}
        for r in rules:
            if r.head not in known and all(x in known for x in r.body):
                batch.setdefault(r.head, r)
        if not batch:
            return known
        known.update(batch)


def retract(rules, inputs, old, removed):
    """Fixed program, deletion only. Invalidate the entire downstream cone."""
    if not set(removed) <= set(inputs):
        raise ValueError("not input")
    affected = set(removed)
    while True:
        more = {r.head for r in rules if affected.intersection(r.body)} - affected
        if not more:
            break
        affected.update(more)
    frozen = {q: w for q, w in old.items() if q not in affected}
    patch = replay([r for r in rules if r.head in affected],
                   (set(inputs) - set(removed)) | frozen.keys())
    return {**patch, **frozen}


def frontier(rules, inputs, target, allowed):
    """Antichain of all minimal extra input sets. Exponential worst case."""
    pool = {}
    for x in set(allowed) | set(inputs):
        pool[x] = {frozenset() if x in inputs else frozenset([x])}
    while True:
        changed = False
        for r in rules:
            for parts in product(*(pool.get(x, ()) for x in r.body)):
                need = frozenset().union(*parts)
                have = pool.setdefault(r.head, set())
                if not any(s <= need for s in have):
                    pool[r.head] = {s for s in have if not need < s} | {need}
                    changed = True
        if not changed:
            return pool.get(target, set())


def packet(rules, inputs, goal, allowed, revision):
    """Only hypotheses in allowed can be requested. Bind to full original."""
    assert revision and goal not in allowed
    known = replay(rules, inputs)
    residual = {}
    todo = [goal]
    while todo:
        x = todo.pop()
        if x in known or x in residual:
            continue
        residual[x] = []
        for r in rules:
            if r.head == x:
                missing = [p for p in r.body if p not in known]
                residual[x].append([r.source, missing])
                todo.extend(missing)
    need = frontier(rules, inputs, goal, allowed)
    return dict(revision=revision, goal=goal, alternatives=residual,
                status='derived' if goal in known else 'open' if need else 'HOLD',
                missing=sorted(sorted(s) for s in need))


def trace(known, q):
    # Parents always predate their conclusion. No self-support.
    used, leaves, todo = set(), set(), [q]
    while todo:
        x = todo.pop()
        r = known[x]
        if r is None:
            leaves.add(x)
        elif r not in used:
            used.add(r)
            todo.extend(r.body)
    return tuple(sorted(leaves)), tuple(sorted(used, key=repr))


def digest(rules):
    return sha256(json.dumps([vars(r) for r in rules], sort_keys=True).encode()).hexdigest()


@dataclass(frozen=True)
class Method:
    revision: str
    fingerprint: str
    head: str
    body: tuple
    proof: tuple


def learn(revision, rules, cases):
    """Extract repeated successful proof fragments. Ignore failed proposals."""
    counts = Counter()
    for inputs, q in cases:
        known = replay(rules, inputs)
        if q in known and known[q] is not None:
            leaves, proof = trace(known, q)
            if len(proof) > 1:
                counts[Method(revision, digest(rules), q, leaves, proof)] += 1
    return [m for m, n in counts.items() if n >= 2]


def admit(revision, rules, method):
    # Rebuild from the explicit boundary only, including after version changes.
    return (method.revision == revision and method.fingerprint == digest(rules)
            and method.head not in method.body and set(method.proof) <= set(rules)
            and method.head in replay(method.proof, method.body))


def select(prog, goal, bank):
    """Offline guard. Require an unambiguous root and no recursive side input.
    On all other programs preserve the old schedule verbatim.
    """
    if sum(r.head == goal for r in prog) != 1:
        return []
    heads = {r.head for r in prog}
    return [m for m in bank if m.head == goal and not heads.intersection(m.body)][:1]


def solve(revision, rules, inputs, goal, bank, budget):
    """Bank pre-admitted for this exact immutable program. Count predicate scans."""
    if not all(admit(revision, rules, m) for m in bank):
        raise ValueError("unverified bank")
    known = set(inputs)
    cost = 0
    while goal not in known:
        before = len(known)
        for r in (*bank, *rules):
            if cost == budget:
                return False, cost
            cost += 1
            if known.issuperset(r.body):
                known.add(r.head)
                if goal in known:
                    return True, cost
        if len(known) == before:
            break
    return goal in known, cost


def axes(examples):
    """Derive threshold tests separating positive/negative observations."""
    pairs = {(x, y) for x, a in examples for y, b in examples if a != b}
    chosen = []
    while pairs:
        options = {(j, max(a, b)) for x, y in pairs
                   for j, (a, b) in enumerate(zip(x, y)) if a != b}
        if not options:
            break
        def same(t):
            i, k = t
            return {(x,y) for x,y in pairs if (x[i] >= k) == (y[i] >= k)}
        t = min(options, key=lambda z: (len(same(z)), z))
        chosen.append(t)
        pairs = same(t)
    return chosen, len(pairs)


def review(revision, rules, proposal):
    """Accept only declarative GPT suggestions. Bind rule IDs to local originals.
    No proposal can supply its own observations or executable code.
    """
    if not isinstance(proposal, dict) or set(proposal) != {'revision','head','body','sources'}:
        return None
    if not revision or proposal['revision'] != revision or not isinstance(proposal['head'], str):
        return None
    ids = {r.source:r for r in rules}
    if len(ids)!=len(rules):
        return None
    for k in ('body','sources'):
        a = proposal[k]
        if type(a) is not list or not all(isinstance(x,str) for x in a) or len(set(a))!=len(a):
            return None
    if not set(proposal['sources']) <= ids.keys():
        return None
    m = Method(revision,digest(rules),proposal['head'],tuple(proposal['body']),
               tuple(ids[i] for i in proposal['sources']))
    return m if admit(revision,rules,m) else None


def schedule(revision, rules, m):
    """Derive a permutation from a replayed proof. Retain every old rule."""
    if not admit(revision,rules,m) or len(set(rules)) != len(rules):
        raise ValueError('not a version-bound proof')
    known = replay(m.proof,m.body)
    # replay inserts a batch only after all preceding batches have finished.
    order = [r for r in known.values() if r is not None]
    used = set(order)
    return order+[r for r in rules if r not in used]
