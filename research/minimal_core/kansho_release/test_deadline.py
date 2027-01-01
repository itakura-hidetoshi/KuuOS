import unittest
from .deadline import Candidate, Deadline, Record, risk


def fake(tag, evidence, readable):
    return dict(non_authority={}, observation_requests=[] if evidence else [
        dict(claim_id="separator", trigger_status="unknown",
             requested_relation="disambiguating_evidence", request_grants_execution=False)])


def plan(d, key, rows, **kwargs):
    return d.prepare(key, rows, lambda i,j,r: (rows[i].words, rows[j].words),
                     observe=fake, **kwargs)


def six(i):
    # PhaseMemoryV7_127: none reads 3. Each feature is an observed token set.
    def row(x):
        p = 3 if x is None else x
        n = "none" if i and p == 1 else (p + 1 + int(i)) % 5
        w = {(p,0)}
        if x is not None:
            w.add((p,1))
        return Candidate(p, n, "none" if x is None else x, frozenset(w))
    return tuple(map(row, [None,0,1,2,3,4]))


class Tests(unittest.TestCase):
    def test_retain(self):
        d = Deadline()
        for i in [False, True]:
            rows = six(i)
            self.assertEqual(risk(rows), ((0,4),))
            p = plan(d, str(i), rows, bits=1)
            self.assertFalse(p.pending)
            self.assertEqual(len(p.tests), 1)
            for x in rows:
                key,v,b = p.capture(x.view, x.words)
                self.assertEqual(p.recover(Record(key,v,x.successor,b)), x.goal)
            with self.assertRaises(ValueError):
                p.recover(Record("foreign",v,x.successor,b))
        self.assertEqual(d.session.probes,1)
        with self.assertRaises(ValueError):
            plan(d,"True",rows)
        with self.assertRaises(ValueError):
            plan(d,"small",rows,slots=0)

    def test_hold(self):
        rows = six(True)
        for x in [None,rows[4].words]:
            bad = (Candidate(3,0,"none",x),)+rows[1:]
            p = plan(Deadline(),"test",bad)
            self.assertTrue(p.pending)
            self.assertIsNone(p.capture(3,x))
        for kw in [dict(bits=0),dict(slots=0)]:
            self.assertTrue(plan(Deadline(),"test",rows,**kw).pending)
        p = Deadline().prepare("no",rows,lambda *_:None,observe=fake)
        self.assertTrue(p.pending)
        with self.assertRaises(ValueError):
            Deadline().prepare("wrong",rows,lambda *_:(frozenset(),frozenset()),observe=fake)

    def test_avoid_unneeded(self):
        for other in [Candidate(1,2,4,None),Candidate(1,1,3,None)]:
            p = plan(Deadline(),"safe",[Candidate(1,1,3,None),other])
            self.assertEqual((p.tests,p.pending),((),()))

    def test_exhaustive(self):
        from itertools import product
        for j,labels in enumerate(product(range(3),repeat=4)):
            rows = [Candidate(0,0,i,frozenset({(v,)})) for i,v in enumerate(labels)]
            p = plan(Deadline(),str(j),rows)
            self.assertEqual(set(p.pending),{(a,b) for a,b in risk(rows) if labels[a]==labels[b]})

    def test_guard(self):
        d = Deadline()
        rows = six(False)
        p = plan(d,"first",rows,bits=1)
        with self.assertRaises(ValueError):
            plan(d,"blocked",rows,bits=0,protect=p.tests)
        q = plan(d,"again",rows,bits=1,protect=p.tests)
        self.assertFalse(q.pending)
        self.assertEqual(p.tests,q.tests)

    def test_local_hold(self):
        rows = six(True)
        rows = (Candidate(3,0,"none",None),)+rows[1:]
        p = plan(Deadline(),"mixed",rows)
        self.assertIsNone(p.capture(3,rows[4].words))
        key,v,b = p.capture(0,rows[1].words)
        self.assertEqual(p.recover(Record(key,v,rows[1].successor,b)),0)
        with self.assertRaises(ValueError):
            p.recover(Record(key,3,0,b))
