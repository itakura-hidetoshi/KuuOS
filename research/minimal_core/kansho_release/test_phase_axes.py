"""Finite subject pairs and the native v0.22 shadow boundary."""
from itertools import product
import unittest
from research.minimal_core.kansho_release.phase_axes import PhaseBank


class PhaseTests(unittest.TestCase):
    def test_stop_resume(self):
        b = PhaseBank()
        x, y = (0,0,0), (0,1,3)
        r = b.compare(x, y, budget=1)
        self.assertEqual((r.status,r.added), ("HOLD",(1,)))
        r = b.compare(x, y, budget=1)
        self.assertEqual((r.status,r.added), ("SEPARATED",(2,)))
        self.assertEqual(b.compare(x, y, budget=0).added, ())
        for bad in [None, (0,None,3)]:
            self.assertEqual(b.compare(x, bad).status, "NO_DATA")
        self.assertEqual(b.compare(x, (0,)).status, "HOLD")
        with self.assertRaises(ValueError):
            b.compare(x,(0,1,5))
        self.assertEqual(b.axes, (1,2))

    def test_exhaustion_and_order(self):
        b = PhaseBank()
        r = b.compare([0]*11,[1]*11)
        self.assertEqual((r.status,r.axes), ("HOLD",(1,2,3,4)))
        self.assertEqual(b.compare((1,0),(0,1)).status, "HOLD")
        c = PhaseBank(ordered=True)
        r = c.compare((1,0),(0,1))
        self.assertEqual((r.status,r.axes[-1]), ("SEPARATED","order"))
        self.assertEqual(c.compare((),()).status, "HOLD")

    def test_all_triples(self):
        b = PhaseBank()
        rows = list(product(range(5), repeat=3))
        for x,y in product(rows,repeat=2):
            self.assertEqual(b.compare(x,y).status == "SEPARATED",sorted(x)!=sorted(y))

    def test_transfer(self):
        b = PhaseBank()
        b.compare((0,0,0),(0,1,3))
        for n in (4,5):
            seen = {}
            for x in product(range(5),repeat=n):
                sig = tuple(b._read(x,i) for i in b.axes)
                y = seen.setdefault(sig,x)
                if sorted(x) != sorted(y):
                    self.assertEqual(b.compare(x,y).status,"SEPARATED")
                    break
        self.assertEqual(b.axes, (1,2,3))

    def test_native(self):
        b = PhaseBank()
        for i,(x,y,expected) in enumerate([
                ((0,0,0),(0,1,3),"SEPARATED"),
                (None,(0,1,3),"NO_DATA"), ((1,2),(2,1),"HOLD")]):
            r,state = b.observe(i,x,y)
            self.assertEqual(r.status,expected)
            self.assertEqual(len(state["observation_requests"]),int(expected!="SEPARATED"))
            self.assertEqual(state["claims"]["separator"]["status"],
                             "observed_positive" if expected=="SEPARATED" else "unknown")


if __name__ == "__main__":
    unittest.main()
