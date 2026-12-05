from itertools import product
import unittest
from admission_frontier import *

class FrontierTests(unittest.TestCase):
    def test_exhaustive_seven_invariant_status_vectors(self):
        names=tuple(f'K{i}' for i in range(1,8))
        counts={s:0 for s in ('RUNTIME_CHECK_PASSED','BLOCKED','NO_DATA')}
        for xs in product(Check,repeat=7):
            out=aggregate(names,dict(zip(names,xs)))
            counts[out.status]+=1
            # independently define sound acceptance and blocked/hold separation
            self.assertEqual(out.status=='RUNTIME_CHECK_PASSED',all(x is Check.SATISFIED for x in xs))
            self.assertEqual(out.status=='BLOCKED',any(x is Check.VIOLATED for x in xs))
            self.assertEqual(out.status=='NO_DATA',Check.UNKNOWN in xs and Check.VIOLATED not in xs)
            self.assertEqual(out.obstructions,tuple(k for k,x in zip(names,xs) if x is Check.VIOLATED))
            self.assertEqual(out.missing,tuple(k for k,x in zip(names,xs) if x is Check.UNKNOWN))
        self.assertEqual(counts,{'RUNTIME_CHECK_PASSED':1,'BLOCKED':2059,'NO_DATA':127})
    def test_all_unknown_completions(self):
        names=('a','b','c','d')
        # Exhaust every partial vector and its complete extensions; known violations
        # survive, and a hold admits at least one safe completion.
        count=0
        for xs in product(Check,repeat=4):
            base=aggregate(names,dict(zip(names,xs)))
            completions=list(product(*[(Check.SATISFIED,Check.VIOLATED) if x is Check.UNKNOWN else (x,) for x in xs]))
            results=[aggregate(names,dict(zip(names,ys))).status for ys in completions]
            count+=len(results)
            self.assertEqual('RUNTIME_CHECK_PASSED' in results,base.status!='BLOCKED')
            if base.status=='RUNTIME_CHECK_PASSED': self.assertEqual(results,['RUNTIME_CHECK_PASSED'])
        self.assertEqual(count,256)
    def test_unsupported_and_missing(self):
        self.assertEqual(aggregate(None,{}).status,'NO_DATA')
        self.assertEqual(aggregate(('a',),{}).missing,('a',))
    def test_both_conflict_and_missing_preserved(self):
        a=aggregate(('a','b'),{'a':Check.VIOLATED})
        self.assertEqual((a.status,a.obstructions,a.missing),('BLOCKED',('a',),('b',)))
    def test_no_score_or_extra_condition(self):
        with self.assertRaises(ValueError): aggregate(('a',),{'a':Check.SATISFIED,'score':1.0})
        with self.assertRaises(ValueError): aggregate(('a',),{'a':True})
        with self.assertRaises(ValueError): aggregate((),{})

if __name__=='__main__': unittest.main(verbosity=2)
