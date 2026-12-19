import unittest
import bench
from common import *
class Limits(unittest.TestCase):
 def test_tokens(self):
  receipt=dict(model='pinned',input_tokens=4096,output_tokens=512,prediction=0,calls=1,fresh_context=True)
  bench.accounting(receipt,'pinned')
  for k,v in [('model','changed'),('input_tokens',4097),('output_tokens',513),('prediction',None),('calls',2),('fresh_context',False)]:
   with self.subTest(field=k),self.assertRaises(ValueError):bench.accounting(dict(receipt,**{k:v}),'pinned')
 def test_fixture_does_not_pass_as_live_cycle(self):
  bench.verify_ref=verify_pins()
  full=json.loads(Path('out/full_reentry.json').read_text())['previous_cycle_receipt']
  pub,y,_=next(cases())
  token=sha('test');old={};state=dict(core={},full_tip=full['native_full_cycle_receipt_digest'])
  evidence=dict(base=bench.verify_ref,arm='C',core_input=sha([pub,y,token,sha(old)]),core_output=sha({}),full=full)
  post=dict(prior=sha(old),commit=token,state=state,native=evidence,transition=sha([sha(old),pub,y,token,state]))
  with self.assertRaisesRegex(ValueError,'fixture or unrelated receipt'):bench.native_check('C',post,old,pub,y,token)
 def test_limits(self):
  with self.assertRaises(ValueError):bounded('a'*BUDGET['state_bytes'])
  with self.assertRaises(ValueError):bench.seal({'t':1},{})
 def test_permutations(self):
  for i in range(1,1001):self.assertEqual(sorted(bench.order(i)),list('ABC'))
if __name__=='__main__':unittest.main()
