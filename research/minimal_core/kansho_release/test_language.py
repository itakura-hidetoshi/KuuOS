"""Regression checks for syntax, conservative semantics and the native boundary."""
import unittest
from itertools import combinations, product

from .blind import Observer
from .language import Language, LanguageSession, Production, Term, induce

A = {(0, 0), (0, 1), (1, 0), (1, 1)}
B = {(0, 0), (1, 1)}


class LanguageTests(unittest.TestCase):
    def test_induced_nested(self):
        self.assertFalse(list(induce(A, B, (), 1)))
        self.assertTrue(list(induce(A, B, (), 2)))
        m, _ = Language(Observer()).grow([(A, B)], 1, 2)
        self.assertEqual(len(m.terms[0].code), 2)
        self.assertTrue(m.witnesses((A, B)))
        self.assertEqual(len(m.grammar), 2)
        locked, _ = Language(Observer()).grow([(A, B)], 1, 2, True)
        self.assertFalse(locked.terms)

    def test_permutation_and_arity(self):
        term = Term(2, (Production(0, 2), Production(1, 2)))
        for side in (A, B):
            self.assertEqual(term.test(side), term.test({(8-y, x+3) for x, y in side}))
        self.assertFalse(term.test({(1, 1, 1)}))
        with self.assertRaises(ValueError):
            Term(2, (Production(1, 2), Production(1, 1)))
        with self.assertRaises(ValueError):
            Language(Observer(), terms=(term,))

    def test_new_constructor_can_wrap_different_children(self):
        g = frozenset((Production(0, 2), Production(1, 2)))
        first = Term(2, (Production(0, 2),))
        deeper = Term(2, (Production(0, 2), Production(1, 2)))
        m = Language(Observer(), terms=(first, deeper), grammar=g)
        self.assertTrue(first.test(B))
        self.assertFalse(deeper.test(B))
        self.assertTrue(m.witnesses((A, B)))

    def test_budget_missing_and_collision(self):
        m = Language(Observer())
        for pair in (None, (A, A)):
            self.assertIs(m.grow([pair], 2, 3)[0], m)
            self.assertFalse(m.witnesses(pair))
        self.assertIs(m.grow([(A, B)], 0, 2)[0], m)
        updated, _ = m.grow([(A, B)], 1, 2)
        with self.assertRaises(ValueError):
            updated.grow([], 0, 2)

    def test_all_finite_pairs(self):
        alphabet = list(product(range(2), repeat=2))
        sides = [set(c) for k in range(5) for c in combinations(alphabet, k)]
        pairs = list(combinations(sides, 2))
        m = Language(Observer())
        for budget in range(1, 6):
            grown, _ = m.grow(pairs, budget, 2)
            for pair in pairs:
                self.assertTrue(set(m.witnesses(pair)) <= set(grown.witnesses(pair)))
            m = grown
        self.assertTrue(all(m.witnesses(p) for p in pairs))

    def test_stale_response(self):
        def observe(*args):
            return dict(non_authority={}, observation_requests=[dict(
                claim_id="separator", trigger_status="unknown",
                requested_relation="disambiguating_evidence", request_grants_execution=False)])
        session = LanguageSession()
        with self.assertRaises(ValueError):
            session.ingest("a", [(A, B)], observe, lambda *_: (B, A))
        with self.assertRaises(ValueError):
            session.ingest("a", [(A, B)], observe, lambda *_: (A, B))
        self.assertFalse(session.blocks)
