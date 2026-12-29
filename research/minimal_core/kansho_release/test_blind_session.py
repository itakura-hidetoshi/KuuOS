"""Boundary checks for the native review adapter."""
import unittest

from .blind_session import Session


def observe(tag, evidence, readable):
    req = dict(trigger_status="unknown", requested_relation="disambiguating_evidence",
               claim_id="separator", request_grants_execution=False)
    return dict(non_authority={"execute": False}, observation_requests=[req])


class SessionTests(unittest.TestCase):
    def test_spent_and_missing(self):
        s = Session()
        pair = ({(0, 1)}, {(0, 2)})
        s.ingest("a", [None, pair], observe, lambda i, request: None)
        self.assertEqual((s.probes, s.confirmed), (1, 0))
        with self.assertRaises(ValueError):
            s.ingest("a", [pair], observe, lambda i, request: pair)
        self.assertEqual(s.probes, 1)
        self.assertEqual(s.revise()["decision"], "HOLD")

    def test_bad_scope(self):
        def invalid(*args):
            state = observe(*args)
            state["observation_requests"][0]["request_grants_execution"] = True
            return state

        s = Session()
        with self.assertRaises(ValueError):
            s.ingest("b", [(set(), set())], invalid, lambda *args: self.fail())
        self.assertEqual(s.probes, 0)

    def test_request_to_new_axis(self):
        s = Session()
        pair = ({(0, 1)}, {(0, 2)})
        for key in ("a", "b"):
            s.ingest(key, [pair], observe, lambda i, request: pair)
        self.assertEqual(s.confirmed, 2)
        self.assertNotEqual(s.revise()["decision"], "HOLD")
        self.assertTrue(s.model.bank)
        s.ingest("c", [pair], observe, lambda *args: self.fail())
        self.assertEqual(s.probes, 2)
