import unittest
import world, learner
class WorldTests(unittest.TestCase):
 def test_geometry(self):
  w=world.World(7,1000)
  self.assertEqual(len(w.sites),60)
  self.assertEqual(len(w.targets),12)
  self.assertEqual(set(w.manifest(0)),{'id','root','physical_blob','receipt','n','targets','meta'})
  self.assertEqual(w.manifest(0)['meta'],{})
  self.assertEqual(len(w.manifest(1)['meta']),60)
  self.assertTrue(all(len(v)==3 for v in w.manifest(1)['meta'].values()))
  self.assertNotEqual(w.manifest(1)['meta'],w.manifest(2)['meta'])
 def test_order(self):
  self.assertEqual(world.apply(0,((0,1),(0,2))),0)
  self.assertEqual(world.apply(0,((0,2),(0,1))),1)
  self.assertEqual(world.apply(1,((0,0),)),0)
 def test_truth_and_support(self):
  w=world.World(7,1000);t=w.targets[0]
  for phase in range(3):
   self.assertTrue(w.support(t,phase))
   self.assertTrue(all(0<=i<60 for i in w.support(t,phase)))
 def test_manifest_no_truth(self):
  w=world.World(7,1000)
  self.assertNotIn('seed',w.manifest(2))
  self.assertNotIn('rules',w.manifest(2))
class LearnerTests(unittest.TestCase):
 def test_expression(self):
  e=(2,(0,0),(0,1))
  self.assertEqual([learner.evaluate(e,x) for x in range(4)],[0,1,1,0])
  self.assertEqual(learner.variables(e),{0,1})
 def test_induction(self):
  m=learner.Model(4,'A',(),None)
  for i in range(64):
   x=i%16;m.add(x,((x>>1)^(x>>2))&1)
  m.fit({})
  self.assertEqual(learner.variables(m.best),{1,2})
  self.assertTrue(all((m.prob(x)>.5)==bool(((x>>1)^(x>>2))&1) for x in range(16)))
 def test_no_data(self):
  m=learner.Model(4,'D',(),None)
  m.add(0,None)
  self.assertEqual(len(m.rows),0)
  self.assertEqual(m.prob(0),.5)
if __name__=='__main__':unittest.main()
