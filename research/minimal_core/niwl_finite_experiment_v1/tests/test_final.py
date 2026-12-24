import unittest
from common import Geometry,make_record,apply_ops,ROOT,CERTIFICATE
from learner import Learner
from evaluator import HiddenWorld

class TestBridge(unittest.TestCase):
    def test_roles_bind_actual_flags(self):
        g=Geometry()
        self.assertEqual(len(g.sites),60)
        self.assertEqual(len(g.groups),12)
        for s in g.sites:
            self.assertEqual(len(g.peers(s)),4)
            self.assertEqual(len(g.roles[s]),3)
            for n,e,faces in g.roles[s]:
                self.assertEqual(set(g.physical.edges[e]),{s,n})
                self.assertEqual(tuple(faces),g.physical.edge_faces[e])
    def test_binding_and_no_fake_proof(self):
        g=Geometry(); s=g.sites[0];r=make_record(g,"w",1,"GENESIS",s,0,[],1)
        self.assertEqual(r["root"],ROOT)
        self.assertEqual(r["receipt"],CERTIFICATE)
        self.assertEqual(r["physical_support_status"],"CHECKED_FINITE")
        self.assertEqual(r["genuine_cell_status"],"UNINSTANTIATED")
        self.assertFalse(r["authority"])
        l=Learner("D","w",0)
        bad=dict(r,root="wrong")
        with self.assertRaises(ValueError):l.learn(bad)
        l.learn(r)
        with self.assertRaises(ValueError):l.learn(r)
    def test_missing_no_false(self):
        g=Geometry();s=g.sites[0];m=make_record(g,"w",1,"GENESIS",s,0,[],None)
        l=Learner("D","w",0);l.learn(m)
        self.assertEqual(l.predict(s,0)["p"],.5)
        self.assertEqual(len(l.history),1)
    def test_local_conflict_preserves_others(self):
        g=Geometry();s,u=g.sites[:2];l=Learner("D","w",0);prev="GENESIS"
        for i,(site,p,v) in enumerate(((s,0,1),(u,1,0),(s,0,0),(s,0,0)),1):
            rec=make_record(g,"w",i,prev,site,p,[],v);l.learn(rec);prev=rec["digest"]
            if i==3:self.assertEqual(l.predict(s,0)["status"],"CONFLICT")
        self.assertEqual(l.predict(s,0)["decision"],0)
        self.assertEqual(l.predict(u,1)["decision"],0)
        self.assertEqual(l.resets,1);self.assertEqual(len(l.history),4)
    def test_pooled_inference_candidate(self):
        g=Geometry();s=g.sites[0];peer=g.peers(s)[0]
        d=Learner("D","w",0);a=Learner("A","w",0)
        rec=make_record(g,"w",1,"GENESIS",peer,3,[],1)
        for l in (a,d):l.learn(rec)
        self.assertEqual(a.predict(s,3)["p"],.5)
        self.assertEqual(d.predict(s,3)["status"],"PEER_CANDIDATE")
        self.assertNotEqual(d.predict(s,3)["p"],.5)
    def test_order_preserved(self):
        self.assertEqual(apply_ops(0,[[0,"set1"],[0,"flip"]]),0)
        self.assertEqual(apply_ops(0,[[0,"flip"],[0,"set1"]]),1)
    def test_world_repeatability_and_scope(self):
        a,b=HiddenWorld(77),HiddenWorld(77)
        s=a.geo.sites[0]
        self.assertEqual(a.observe(1,s,3,[]),b.observe(1,s,3,[]))
        self.assertNotEqual(a.world_id,HiddenWorld(78).world_id)
    def test_shadow_intervention_not_deletion(self):
        g=Geometry();s=g.sites[0];l=Learner("D","w",0)
        l.learn(make_record(g,"w",1,"GENESIS",s,0,[],1))
        self.assertEqual(l.meta_truth(s,0,s),1)
        self.assertEqual(l.predict(s,0)["decision"],1)
        self.assertEqual(len(l.history),1)
    def test_frozen_and_random_controls(self):
        g=Geometry();s=g.sites[0];l=Learner("F","w",0)
        l.learn(make_record(g,"w",1,"GENESIS",s,0,[],1))
        self.assertEqual(l.predict(s,0)["p"],.5)
        r=Learner("R","w",0)
        self.assertTrue(all(0<=r.choose(s,[])<8 for _ in range(100)))

if __name__=="__main__":unittest.main()
