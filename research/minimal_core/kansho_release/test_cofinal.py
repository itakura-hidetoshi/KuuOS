from dataclasses import replace
from itertools import product
import unittest
from .cofinal import Transport, paired, unpair, shift, recover


class Echo:
    key = "frozen"
    dictionary = (0,1,2)

    def read(self, words):
        return dict(enumerate(words)) if words else None


class CofinalTests(unittest.TestCase):
    def test_all_words(self):
        for n in range(10):
            for x in product((0,1),repeat=n):
                y = tuple(a+b for a,b in zip(x,shift(x)))
                z,d = recover(y)
                self.assertEqual(z,x)
                if d:
                    self.assertIsNone(recover(y,d-1))
                self.assertEqual(recover(y,d)[0],x)

    def test_sheet(self):
        for x in product(range(-4,5),repeat=2):
            self.assertEqual(unpair(*paired(x)),x)
        with self.assertRaises(ValueError):
            unpair(0,1)

    def test_routes(self):
        t = Transport(Echo())
        a = t.issue((1,0,0),(0,1,2))
        b = t.issue((1,0,0),(2,1,0))
        self.assertNotEqual(a.sent,b.sent)
        required = {0:"a",1:"a",2:"b",3:"b"}
        self.assertEqual(t.assemble(required,{0:a,1:b,2:b,3:a}),{"a":(1,0,0),"b":(1,0,0)})
        self.assertIsNone(t.assemble(required,{0:a,1:b,2:b}))
        self.assertIsNone(t.assemble(required,{0:a,1:b,2:b,3:None}))
        with self.assertRaises(ValueError):
            t.assemble({0:0,1:0},{0:a,1:t.issue((0,0,0),(0,1,2))})
        for bad in [replace(a,key="old"),replace(a,order=(0,1,1)),replace(a,sent=(3,0,0)),
                    replace(a,sent=(0,)),replace(a,axes=(1,0,2))]:
            with self.assertRaises(ValueError):
                t.read(bad)
