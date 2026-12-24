import unittest
from geometry import PhysicalC60
from strictcore import Normalizer, validate, pathkey, Learner, distribution, policy, run, structural_audit
class TestStrict(unittest.TestCase):
 def setUp(self):
  c=PhysicalC60(); self.a,self.b=next(iter(c.edges.values())); self.e=(self.a,self.b);self.c=Normalizer(0,'collision')
 def test_geometry(self):
  c=PhysicalC60();self.assertEqual((len(c.darts),len(c.edges),len(c.faces)),(60,90,32))
 def test_alias(self):
  self.assertEqual(self.c.key(self.e+(0,)),self.c.key(self.e+(1,)))
 def test_collision(self):
  self.assertNotEqual(self.c.key(self.e+(0,)),self.c.key(self.e+(2,)))
  self.assertEqual(self.c.display(self.e+(0,)),self.c.display(self.e+(2,)))
 def test_boundary(self):
  with self.assertRaises(ValueError):validate((self.e+(0,),self.e+(1,)))
 def test_changed_cert(self):
  n=Normalizer(1,'dynamic');self.assertNotEqual(n.key(self.e+(0,)),n.key(self.e+(1,)))
  self.assertEqual(n.key(self.e+(0,)),n.key(self.e+(2,)))
 def test_equivalent_implementations(self):
  for epoch in range(3):
   for kind in ('benign','collision','dynamic'):
    n=Normalizer(epoch,kind)
    for j in range(6):self.assertEqual(n.key(self.e+(j,)),n.other(self.e+(j,)))
 def test_path_order(self):
  f=self.e+(0,);g=(self.b,self.a,2)
  self.assertNotEqual(pathkey(self.c,(f,g)),pathkey(self.c,(g,f)))
 def test_transfer(self):
  l=Learner('E','collision');l.update(self.e+(0,),1,3)
  self.assertGreater(l.row(self.e+(1,),1)[3],.25)
  self.assertEqual(l.row(self.e+(2,),1),(.25,)*4)
 def test_fixed_equal(self):
  a=run(19,'collision','B','fixed',30);b=run(19,'collision','E','fixed',30)
  self.assertEqual(a['observation_digest'],b['observation_digest'])
 def test_exact_replay(self):
  a=run(19,'dynamic','E','dependent',30);b=run(19,'dynamic','F','dependent',30)
  self.assertEqual(a['trace_digest'],b['trace_digest'])
 def test_audit(self):
  self.assertEqual(structural_audit()['errors'],0)
if __name__=='__main__':unittest.main()
