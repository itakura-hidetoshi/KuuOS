#!/usr/bin/env python3
"""Synthetic Git and stale artifact rejection regression, not Lean evidence."""
from pathlib import Path
import subprocess
import tempfile
import unittest

import ci_verified_additive_lineage_overlay_v1 as m

class Contract(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)/"repo";self.root.mkdir()
        self.g("init","-q","-b","main")
        self.g("config","user.name","Fixture")
        self.g("config","user.email","fixture@example.invalid")
        self.put("formal/Base.lean","def base := 0\n")
        self.put("lean-toolchain","pin\n")
        self.anchor=self.commit("anchor")
    def g(self,*args):
        return subprocess.check_output(["git","-C",str(self.root),*args])
    def put(self,name,content):
        p=self.root/name;p.parent.mkdir(parents=True,exist_ok=True);p.write_text(content)
    def commit(self,name):
        self.g("add","-A");self.g("commit","-qm",name);return m.rev(self.root,"HEAD")
    def add(self,name):
        self.put("formal/"+name+".lean","def "+name+" := 1\n")
        return self.commit(name)
    def check(self,tip,n=2):
        return m.lineage(self.root,self.anchor,tip,n)
    def test_two_additions(self):
        a=self.add("A");b=self.add("B")
        chain=self.check(b)
        self.assertEqual([x["tip"] for x in chain],[a,b])
        self.assertEqual([x["new_lean_paths"] for x in chain],[["formal/A.lean"],["formal/B.lean"]])
    def test_merge_then_add(self):
        self.g("checkout","-qb","feature")
        h=self.add("A");self.g("checkout","-q","main")
        self.g("merge","--no-ff","-qm","merge","feature")
        a=m.rev(self.root,"HEAD");b=self.add("B")
        self.assertEqual(self.check(b)[0]["parents"],[self.anchor,h])
        self.assertEqual(self.check(b)[0]["tip"],a)
    def test_exceeds_bound(self):
        self.add("A");self.add("B");c=self.add("C")
        with self.assertRaises(m.Hold):self.check(c)
    def test_modify_existing(self):
        self.add("A");self.put("formal/Base.lean","def base := 2\n")
        with self.assertRaises(m.Hold):self.check(self.commit("change"))
    def test_modify_new_from_prior_hop(self):
        self.add("A");self.put("formal/A.lean","def A := 2\n")
        with self.assertRaises(m.Hold):self.check(self.commit("change"))
    def test_delete(self):
        self.add("A");(self.root/"formal/A.lean").unlink()
        with self.assertRaises(m.Hold):self.check(self.commit("delete"))
    def test_mixed_or_pin(self):
        self.add("A");self.put("lean-toolchain","other\n");self.put("formal/B.lean","def B := 1\n")
        with self.assertRaises(m.Hold):self.check(self.commit("mixed"))
    def test_symlink(self):
        self.add("A");(self.root/"formal/B.lean").symlink_to("A.lean")
        with self.assertRaises(m.Hold):self.check(self.commit("link"))
    def test_executable_mode(self):
        self.add("A");self.put("formal/B.lean","def B := 1\n")
        (self.root/"formal/B.lean").chmod(0o755)
        with self.assertRaises(m.Hold):self.check(self.commit("mode"))
    def test_not_first_parent_anchor(self):
        self.g("checkout","-qb","other")
        other=self.add("Other")
        self.g("checkout","-q","main")
        a=self.add("A");b=self.add("B")
        with self.assertRaises(m.Hold):m.lineage(self.root,other,b,4)
    def test_stale_new_artifact(self):
        build=Path(self.tmp.name)/"build"
        path=build/"lib/lean/A.olean";path.parent.mkdir(parents=True);path.write_bytes(b"fixture")
        with self.assertRaises(m.Hold):m.reject_stale_new_artifacts(build,["formal/A.lean"])
        m.reject_stale_new_artifacts(build,["formal/B.lean"])

if __name__=="__main__":
    unittest.main(verbosity=2)
