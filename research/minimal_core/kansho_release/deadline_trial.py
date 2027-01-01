"""Run from repository root as a module. Native isolated observations only."""
from itertools import islice
import json
from .blind_trial import stream
from .language_trial import reference
from .deadline import Candidate, Deadline, Record, risk, axes, encode
from .test_deadline import six


def check(tests, words):
    return tuple(reference(t, words) if k == "count" else
                 any(len(w)==t[0].width and tuple(w[i] for i in t[0].positions)==t[1]
                     for w in words) for k,t in tests)


def run():
    out = []
    core = Deadline()
    for step in [False,True]:
        rows = six(step)
        independent = six(step)
        plan = core.prepare(f"six-{int(step)}",rows,
                            lambda i,j,r:(independent[i].words,independent[j].words),
                            slots=1,bits=1)
        assert not plan.pending and len(plan.tests)==1
        for x in rows:
            key,v,b = plan.capture(x.view,x.words)
            assert b == check(plan.tests,x.words)
            assert plan.recover(Record(key,v,x.successor,b)) == x.goal
    # An unreadable counterfactual must leave a native request outstanding.
    missing = (Candidate(3,0,"none",None),)+rows[1:]
    assert core.prepare("missing",missing,lambda *_:None).pending == ((0,4),)
    assert core.session.probes == 1
    # Controlled join: two different goals per pair and the same retained
    # view and future within each pair. Graph words come from the existing simulator.
    for kind in ("grid","tree","irregular"):
        d = Deadline()
        fixed = previous = None
        matched = Deadline()
        guarded = Deadline()
        stable = ()
        for seed in range(220,226):
            pairs = list(islice(stream(seed,kind,1,False),16))
            ref = list(islice(stream(seed,kind,1,True),16))
            assert pairs == ref and len(pairs)==16
            rows = [Candidate(i,0,side,None if p is None else frozenset(p[side]))
                    for i,p in enumerate(pairs) for side in (0,1)]
            def refresh(i,j,request):
                assert i//2==j//2 and not request["request_grants_execution"]
                return ref[i//2]
            old = axes(d.session.model)
            plan = d.prepare(f"{kind}-{seed}",rows,refresh,slots=24,bits=4)
            bank = axes(d.session.model)
            assert set(old)<=set(bank) and len(plan.tests)<=4
            assert len(risk(rows))==16
            if fixed is None:
                fixed = plan.tests
            matched_plan = matched.prepare(f"matched-{kind}-{seed}",rows,refresh,
                                           slots=24,bits=len(fixed))
            assert len(matched_plan.tests)<=len(fixed)
            safe = guarded.prepare(f"guard-{kind}-{seed}",rows,refresh,slots=24,
                                   bits=len(fixed),protect=stable)
            if seed == 220:
                stable = fixed
            def distinct(tests, p):
                if p is None:
                    return False
                for w in p:
                    assert encode(tests,w)==check(tests,w)
                return check(tests,p[0])!=check(tests,p[1])
            scores = [set(i for i,p in enumerate(pairs) if distinct(t,p))
                      for t in (fixed,plan.tests,bank,matched_plan.tests,previous or ())]
            a,b,c,m,h = scores
            previous = matched_plan.tests
            safe_hits = {i for i,p in enumerate(pairs) if distinct(safe.tests,p)}
            assert a <= safe_hits and len(safe.tests)<=len(fixed)
            assert {i//2 for i,j in safe.pending}==set(range(16))-safe_hits
            recovered = 0
            for row in rows:
                token = safe.capture(row.view,row.words)
                if row.view not in safe_hits:
                    assert token is None
                    continue
                key,v,payload = token
                assert safe.recover(Record(key,v,row.successor,payload)) == row.goal
                recovered += 1
            assert recovered == 2*len(safe_hits)
            assert b<=c and a<=c
            assert {i//2 for i,j in plan.pending}==set(range(16))-b
            assert all(not distinct(plan.tests,(p[0],p[0])) for p in pairs if p is not None)
            out.append(dict(environment=kind,seed=seed,eligible=sum(
                p is not None and p[0]!=p[1] for p in pairs),missing=pairs.count(None),
                recovered=recovered,guarded=len(safe_hits),guard_bits=len(safe.tests),guard_complete=not safe.pending,
                fixed=len(a),matched=len(m),matched_gain=len(m-a),matched_loss=len(a-m),
                previous=len(h),previous_gain=len(h-a),previous_loss=len(a-h),
                matched_bits=len(matched_plan.tests),adaptive=len(b),all_axes=len(c),gain=len(b-a),loss=len(a-b),
                retained=len(plan.tests),fixed_bits=len(fixed),bank=len(bank),
                hold=len(plan.pending),whole_plan=not plan.pending,probes=d.session.probes))
    return dict(six_recovered=12,six_delayed_ambiguous_pairs=2,
                six_probe_count=core.session.probes,production_activation=False,rows=out)


if __name__ == "__main__":
    print(json.dumps(run(), sort_keys=True))
