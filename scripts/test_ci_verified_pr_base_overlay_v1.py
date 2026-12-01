#!/usr/bin/env python3
"""Synthetic Git topology/transport tests; not Lean certification."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import ci_verified_pr_base_overlay_v1 as m

class Contract(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)/"repo";self.root.mkdir()
        self.g("init","-q","-b","main")
        self.g("config","user.email","fixture@example.invalid")
        self.g("config","user.name","Fixture")
        self.put("formal/A.lean","def a := 1\n")
        self.put("lean-toolchain","pinned\n")
        self.g("add",".");self.g("commit","-qm","base")
        self.base=m.rev(self.root,"HEAD")
    def g(self,*a):
        return subprocess.check_output(["git","-C",str(self.root),*a])
    def put(self,path,content):
        p=self.root/path;p.parent.mkdir(parents=True,exist_ok=True);p.write_text(content)
    def merge(self,change):
        self.g("checkout","-qb","candidate")
        change();self.g("add","-A");self.g("commit","-qm","candidate")
        head=m.rev(self.root,"HEAD")
        self.g("checkout","-q","main")
        self.g("merge","--no-ff","-qm","test merge","candidate")
        return head,m.rev(self.root,"HEAD")
    def test_additive_exact(self):
        h,c=self.merge(lambda:self.put("formal/New.lean","def b := 2\n"))
        tree,paths=m.classify(self.root,self.base,h,c)
        self.assertEqual(paths,["formal/New.lean"])
        self.assertEqual(tree,m.rev(self.root,c+"^{tree}"))
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,self.base,c)
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,h)
    def test_modify(self):
        h,c=self.merge(lambda:self.put("formal/A.lean","def a := 2\n"))
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,c)
    def test_delete(self):
        h,c=self.merge(lambda:(self.root/"formal/A.lean").unlink())
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,c)
    def test_mixed(self):
        def f():
            self.put("formal/New.lean","def b := 2\n");self.put("README.md","mixed\n")
        h,c=self.merge(f)
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,c)
    def test_pin_change(self):
        h,c=self.merge(lambda:self.put("lean-toolchain","different\n"))
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,c)
    def test_symlink(self):
        h,c=self.merge(lambda:(self.root/"formal/Fake.lean").symlink_to("A.lean"))
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,c)
    def test_mode(self):
        def f():
            self.put("formal/New.lean","def b := 2\n")
            (self.root/"formal/New.lean").chmod(0o755)
        h,c=self.merge(f)
        with self.assertRaises(m.Hold):m.classify(self.root,self.base,h,c)
    def test_overlay_replace_and_rollback(self):
        temp=Path(self.tmp.name)/"transport";temp.mkdir()
        old=self.root/".lake/build";old.mkdir(parents=True)
        (old/"old").write_text("old")
        source=temp/"new";source.mkdir();(source/"fresh").write_text("new")
        original=Path.rename
        def fail(src,dst):
            if src==source:raise OSError("synthetic transfer failure")
            return original(src,dst)
        with patch.object(Path,"rename",fail):
            with self.assertRaises(OSError):m.install_overlay(self.root,source,temp)
        self.assertEqual((old/"old").read_text(),"old")
        m.install_overlay(self.root,source,temp)
        self.assertEqual((old/"fresh").read_text(),"new")
        self.assertEqual((temp/"previous-build/old").read_text(),"old")
    def test_destination_symlink(self):
        temp=Path(self.tmp.name)/"transport";temp.mkdir()
        source=temp/"new";source.mkdir()
        (self.root/".lake").symlink_to(temp,target_is_directory=True)
        with self.assertRaises(m.Hold):m.install_overlay(self.root,source,temp)

if __name__=="__main__":
    unittest.main(verbosity=2)
