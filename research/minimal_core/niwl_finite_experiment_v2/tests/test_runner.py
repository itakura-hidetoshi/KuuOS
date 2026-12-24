import unittest,tempfile
from pathlib import Path
from runner import run,Client,measure
from world import World
class RunnerTests(unittest.TestCase):
 def test_replay(self):
  with tempfile.TemporaryDirectory() as a,tempfile.TemporaryDirectory() as b:
   x=run(41,'D',0,24,Path(a));y=run(41,'D',0,24,Path(b))
   self.assertEqual(x,y)
   self.assertEqual(x['cycles'],24)
   self.assertEqual(x['observations'],24)
 def test_worker_rejects_oracle(self):
  with Client(World(5,24).manifest(0),'A') as c:
   with self.assertRaises(RuntimeError):c.call('truth',target=0)
if __name__=='__main__':unittest.main()
