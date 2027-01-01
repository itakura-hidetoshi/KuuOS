import unittest
from itertools import product
from .induction import Induction, infer, extend
from .deadline import encode, risk
from .test_deadline import fake


def episode(d,key,data,budget=4):
    return d.learn(key,data,lambda i,_:data[i],observe=fake,budget=budget)


class InductionTests(unittest.TestCase):
    def test_overlap(self):
        a,b = {(2,0,9),(2,1,3)}, {(2,0,7),(2,3,2)}
        d = Induction()
        p = episode(d,"A",[a,b,None],1)
        self.assertEqual(p.missing,(2,))
        self.assertEqual(len(p.rows),4)
        self.assertEqual(len(p.questions),1)
        self.assertEqual(len(risk(p.rows)),1)
        self.assertEqual(len(p.tests),1)
        self.assertFalse(p.pending)
        for w in [a,b]:
            token = p.capture(w)
            self.assertIsNone(p.decode(token,0))
            self.assertEqual(p.decode(token,0,observed=True),infer(w)[2])
            self.assertIsNone(p.decode(token,44,observed=True))
        self.assertIsNone(p.capture({(2,0,6)}))
        with self.assertRaises(ValueError):
            episode(d,"A",[a,b])
        with self.assertRaises(ValueError):
            episode(d,"bad",[a,b],0)

    def test_rollback(self):
        d = Induction()
        w = [{(1,2,3)}, {(1,2,4)}]
        self.assertIsNone(d.learn("X",w,lambda *_:None,observe=fake))
        self.assertFalse(d.versions)
        with self.assertRaises(ValueError):
            d.learn("Y",w,lambda *_:{(1,2,5)},observe=fake)
        self.assertFalse(d.versions)
        self.assertIsNone(episode(d,"Z",[None]))
        with self.assertRaises(ValueError):
            episode(d,"X",w)
        self.assertEqual(len(episode(d,"good",w).tests),1)

    def test_no_guess(self):
        p = episode(Induction(),"A",[{(1,2,3)}, {(1,2,4)}, {(1,3,5)}],0)
        self.assertTrue(p.pending)
        self.assertIsNone(p.decode(p.capture({(1,2,3)}),2,observed=True))
        self.assertIsNotNone(p.decode(p.capture({(1,3,5)}),3,observed=True))
        with self.assertRaises(ValueError):
            infer({(1,0),(2,0)})

    def test_prefix_and_version(self):
        d = Induction()
        a = [{(1,1,0)}, {(1,1,1)}]
        first = episode(d,"a",a,1)
        token = first.capture(a[0])
        second = episode(d,"b",[{(1,1,1),(1,1,0)}, {(1,1,3)}],2)
        self.assertEqual(first.tests,second.tests[:len(first.tests)])
        for path in product(range(5),repeat=3):
            self.assertEqual(encode(first.tests,{path}),
                             encode(second.tests,{path})[:len(first.tests)])
        with self.assertRaises(ValueError):
            second.decode(token,1,observed=True)
        self.assertEqual(first.decode(token,1,observed=True),infer(a[0])[2])

    def test_inferred_edges(self):
        paths = list(product([0],range(2),range(3)))
        for mask in range(1,64):
            bag = {w for i,w in enumerate(paths) if mask & (1<<i)}
            v,n,g = infer(bag)
            self.assertEqual(n,{w[1] for w in bag})
            self.assertEqual(g,{(w[1],()) for w in bag}|{(w[1],(w[2],)) for w in bag})

    def test_overflow(self):
        d = Induction()
        bags = [{(1,2,j)} for j in range(17)]
        p = episode(d,"limit",bags,4)
        self.assertGreater(len(p.codes(1)),16)
        for w in bags:
            token = p.packed(w)
            self.assertLessEqual(len(token[-1]),4)
            self.assertIn(p.unpack(token,2,observed=True),(None,infer(w)[2]))
            with self.assertRaises(ValueError):
                p.decode(token,2,observed=True)
        self.assertIsNone(p.packed({(1,2,60)}))
        self.assertIsNotNone(p.read({(1,2,60)}))
