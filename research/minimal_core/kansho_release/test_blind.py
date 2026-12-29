"""Independent finite checks of rule synthesis and blind residual bookkeeping."""
from itertools import combinations, product
import unittest

from .blind import Observer, Rule, inspect_pair, invent


class BlindTests(unittest.TestCase):
    def test_minimal(self):
        words = list(product(range(2), repeat=3))
        for w in words:
            for size in (1, 2, 3):
                for rivals in combinations(words, size):
                    candidates = set()
                    for n in (1, 2):
                        for pos in combinations(range(3), n):
                            if all(any(v[i] != w[i] for i in pos) for v in rivals):
                                candidates.add(pos)
                    minimal = {p for p in candidates
                               if not any(set(q) < set(p) for q in candidates)}
                    self.assertEqual({r.positions for r in invent(w, rivals)}, minimal)

    def test_no_data(self):
        obs = Observer()
        for p in (None, (set(), set()), ({(1, 1)}, {(1, 1)})):
            self.assertEqual(inspect_pair(obs.bank, p), ("HOLD", ()))
            self.assertEqual(obs.review([p])[0], obs)

    def test_repair_and_reinstantiate(self):
        old = [({(2, 0, 1)}, {(2, 1, 1)})]
        obs, audit = Observer().review(old)
        self.assertEqual(audit["repaired"], 1)
        self.assertEqual(obs.rules, (Rule(3, (1,)),))
        new = [({(4, 5, 2)}, {(4, 6, 2)})]
        self.assertEqual(inspect_pair(obs.bank, new[0])[0], "HOLD")
        again, audit = obs.review(new, "reuse")
        self.assertEqual(audit["new_rules"], 0)
        self.assertEqual(again.rules, obs.rules)
        self.assertNotEqual(again.bank, obs.bank)
        self.assertEqual(inspect_pair(again.bank, new[0])[0], "DISTINCT")

    def test_budget(self):
        pairs = [({(0, i)}, {(0, i+1)}) for i in range(0, 12, 2)]
        model, audit = Observer().review(pairs, slots=2)
        self.assertEqual(len(model.bank), 2)
        self.assertEqual(audit["residual"], 4)
        self.assertEqual(audit["repaired"], 2)
        self.assertEqual(audit["lost"], 0)

    def test_ambiguous_projection(self):
        a = {(2, 3), (3, 2)}
        b = {(2, 2), (3, 3)}
        obs, audit = Observer().review([(a, b)])
        self.assertFalse(obs.rules)
        self.assertEqual(audit["repaired"], 1)
        self.assertEqual(obs.bank[0][0].positions, (0, 1))

    def test_guard(self):
        obs, _ = Observer().review([({(1, 2)}, {(1, 3)})])
        for blocks in ([], [[None], [None]], [[(set(), set())], [None]]):
            kept, log = obs.guarded(blocks)
            self.assertIs(kept, obs)
            self.assertEqual(log["decision"], "HOLD")
        p = ({(2, 4)}, {(2, 5)})
        fitted, log = obs.guarded([[p], [p]])
        self.assertEqual(log["decision"], "reuse")
        self.assertEqual(inspect_pair(fitted.bank, p)[0], "DISTINCT")
