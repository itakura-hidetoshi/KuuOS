from itertools import product
import unittest
from .direct import ticket,join,Chart,components,rebuild,Book
from .deadline import Candidate
from .induction import Snapshot


class DirectTests(unittest.TestCase):
    def test_signed(self):
        for a,b in product(range(-8,9),repeat=2):
            q,r=ticket(a)
            p,s=ticket(b)
            self.assertEqual(join((q,r)),a)
            self.assertEqual(ticket(a+b),(q+p+(r+s)//2,(r+s)%2))
        with self.assertRaises(ValueError):
            join((1,2))

    def test_block(self):
        for x in product((0,1),repeat=8):
            self.assertEqual(rebuild(len(x),tuple(components(x))),x)
        for t in [((0,(1,)),(1,(1,))),((0,(0,)),),((2,(1,1)),)]:
            with self.assertRaises(ValueError):
                rebuild(3,t)

    def test_image(self):
        c = Chart.build(0,[(0,0),(1,1),(1,1)])
        self.assertEqual(c.axes,(0,))
        self.assertIsNone(c.locate((1,0)))
        self.assertEqual(c.locate((1,1)),1)

    def test_version(self):
        words = frozenset({(1,2)})
        row = Candidate(1,2,3,words)
        snap = Snapshot("a",(),(),(),(row,),(),(),1)
        book = Book.learn(snap,1)
        t=book.capture(words,())
        self.assertEqual(book.goal(t,2,observed=True),3)
        self.assertIsNone(book.goal(t,2))
        self.assertIsNone(book.capture(frozenset({(1,3)}),()))
        self.assertIsNone(book.restore((t[0],1,1)))
        with self.assertRaises(ValueError):
            book.restore((("b",1),1,0))
        with self.assertRaises(ValueError):
            Book.learn(snap,2)

    def test_incumbent(self):
        from .direct import assign
        edges=[(0,1),(1,2)]
        self.assertEqual(assign(3,2,edges,(0,1,1),0),(0,1,1))
        c=assign(3,2,edges,(0,1,1))
        self.assertNotEqual(c[0],c[1])
        self.assertNotEqual(c[1],c[2])
