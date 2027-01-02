"""Regression tests for bounded PR cache transport; not Lean certification."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

from scripts import ci_verified_pr_lineage_overlay_v1 as m
from scripts import ci_verified_additive_lineage_overlay_v1 as lineage
from scripts.select_impacted_checks import load_registry, select

ROOT=Path(__file__).resolve().parents[1]
GATE=ROOT/".github/workflows/pr-governance-gate.yml"
CONTROL=(
    "scripts/ci_verified_additive_lineage_overlay_v1.py",
    "scripts/test_ci_verified_additive_lineage_overlay_v1.py",
    "scripts/ci_verified_pr_lineage_overlay_v1.py",
    "tests/test_ci_verified_pr_lineage_overlay_v1.py",
    "ci/check_registry.d/verified_pr_lineage_overlay_v1.json",
    ".github/workflows/pr-governance-gate.yml",
)

class LocalGit(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)/"repo";self.root.mkdir()
        self.g("init","-q","-b","main");self.g("config","user.name","Fixture")
        self.g("config","user.email","fixture@example.invalid")
        self.put("formal/Base.lean","def base := 0\n")
        self.put("lean/Base.lean","def x := 0\n")
        for p in m.cache.PATHS:
            if p not in ("formal","lean"):
                self.put(p,"fixture "+p+"\n")
        self.anchor=self.commit("anchor")
        fixed={p:lineage.rev(self.root,self.anchor+":"+p) for p in m.cache.FIXED}
        self.patcher=patch.object(m.cache,"FIXED",fixed)
        self.patcher.start();self.addCleanup(self.patcher.stop)
    def g(self,*args):
        return subprocess.check_output(["git","-C",str(self.root),*args])
    def put(self,p,s):
        f=self.root/p;f.parent.mkdir(parents=True,exist_ok=True);f.write_text(s)
    def commit(self,name):
        self.g("add","-A");self.g("commit","-qm",name);return lineage.rev(self.root,"HEAD")
    def add(self,name):
        self.put("formal/"+name+".lean","def "+name+" := 1\n");return self.commit(name)
    def merge(self,change):
        base=lineage.rev(self.root,"HEAD")
        self.g("checkout","-qb","feature");change();head=self.commit("feature")
        self.g("checkout","-q","main");self.g("merge","--no-ff","-qm","merge","feature")
        return base,head,lineage.rev(self.root,"HEAD")
    def test_two_additive_hops(self):
        a=self.add("A");b=self.add("B")
        c=m.chain_between(self.root,self.anchor,b)
        self.assertEqual([h["tip"] for h in c],[a,b])
        self.assertEqual([h["kind"] for h in c],["STRICT_ADDITIVE_LEAN"]*2)
    def test_control_only_hop_preserves_exact_scope(self):
        self.add("A")
        base,head,merge=self.merge(lambda:self.put(".github/workflows/pr-governance-gate.yml","fixture\n"))
        c=m.chain_between(self.root,self.anchor,merge)
        self.assertEqual([h["kind"] for h in c],["STRICT_ADDITIVE_LEAN","EXACT_SCOPE_EQUAL"])
        self.assertEqual(c[-1]["new_lean_paths"],[])
        self.assertEqual(m.base_overlay.check_merge_identity(self.root,base,head,merge),c[-1]["tree"])
        with patch.object(m.cache,"local_scope",return_value=m.scope_at(self.root,merge)), \
             patch.object(m.cache,"find_artifact",side_effect=[m.cache.Miss("fixture"),{"fixture":True}]):
            _,_,anchor,_,_,evidence,misses=m.choose(self.root,base,head,merge)
        self.assertEqual(anchor,self.anchor);self.assertEqual(evidence,{"fixture":True})
        self.assertEqual(len(misses),1)
    def test_scope_equal_intermediate_then_add(self):
        self.add("A");self.put("README.md","docs\n");self.commit("docs");tip=self.add("B")
        c=m.chain_between(self.root,self.anchor,tip)
        self.assertEqual([h["kind"] for h in c],
                         ["STRICT_ADDITIVE_LEAN","EXACT_SCOPE_EQUAL","STRICT_ADDITIVE_LEAN"])
    def test_mixed_addition_refused(self):
        self.put("README.md","mixed\n");self.put("formal/A.lean","def A := 1\n")
        with self.assertRaises(lineage.Hold):m.chain_between(self.root,self.anchor,self.commit("mixed"))
    def test_modify_source_refused(self):
        self.add("A");self.put("formal/A.lean","def A := 2\n")
        with self.assertRaises(lineage.Hold):m.chain_between(self.root,self.anchor,self.commit("modify"))
    def test_publisher_or_verifier_change_refused(self):
        self.put(m.cache.PUBLISHER,"changed publisher\n")
        with self.assertRaises(lineage.Hold):m.chain_between(self.root,self.anchor,self.commit("publisher"))
    def test_alternate_lake_refused(self):
        self.put("lakefile.lean","alternate\n")
        with self.assertRaises(lineage.Hold):m.chain_between(self.root,self.anchor,self.commit("alternate"))
    def test_bound_refused(self):
        for i in range(m.MAX_HOPS):tip=self.add("Unit"+str(i))
        self.assertEqual(len(m.chain_between(self.root,self.anchor,tip)),m.MAX_HOPS)
        tip=self.add("Excess")
        with self.assertRaises(lineage.Hold):m.chain_between(self.root,self.anchor,tip)
    def test_find_certified_anchor_after_six_additions(self):
        for i in range(6):self.add("Proof"+str(i))
        base,head,merge=self.merge(lambda:self.put("formal/Candidate.lean","def candidate := 1\n"))
        def find(api,scope,sha):
            if sha!=self.anchor:raise m.cache.Miss("pending")
            self.assertEqual(scope,m.scope_at(self.root,self.anchor))
            return {"fixture":True}
        with patch.object(m.cache,"local_scope",return_value=m.scope_at(self.root,merge)), \
             patch.object(m.cache,"find_artifact",side_effect=find):
            _,_,anchor,chain,_,_,misses=m.choose(self.root,base,head,merge)
        self.assertEqual((anchor,len(chain),len(misses)),(self.anchor,7,6))
    def test_deep_modified_source_refused(self):
        self.put("formal/Base.lean","def base := 2\n")
        self.commit("modify")
        for i in range(6):tip=self.add("Proof"+str(i))
        with self.assertRaises(lineage.Hold):m.chain_between(self.root,self.anchor,tip)
    def test_wrong_event_parents_refused(self):
        base,head,merge=self.merge(lambda:self.put("formal/A.lean","def A := 1\n"))
        with self.assertRaises(m.base_overlay.Hold):m.choose(self.root,head,base,merge)

class Wiring(unittest.TestCase):
    def test_original_lineage_contracts(self):
        subprocess.run([sys.executable,str(ROOT/"scripts/test_ci_verified_additive_lineage_overlay_v1.py")],
                       cwd=ROOT,check=True)
    def test_control_surface_requires_full_audit(self):
        registry=load_registry(ROOT/"ci/check_registry.yaml")
        for path in CONTROL:
            with self.subTest(path=path):
                x=select(registry,[path],None)
                self.assertTrue(x["full_audit_required"])
                self.assertIn(path,x["full_audit_trigger_paths"])
                self.assertTrue(x["lean_required"])
                self.assertEqual(x["lean_targets"],["KuuOSFormal"])
                self.assertIn("verified-pr-lineage-overlay-v1",{r["id"] for r in x["python_matrix"]})
    def test_fallback_does_not_replace_strict(self):
        job=GATE.read_text().split("\n  lean-formal:\n",1)[1].split("\n  governance-gate:\n",1)[0]
        a=job.index("      - name: Restore verified base overlay for additive Lean PR\n")
        b=job.index("      - name: Restore bounded verified PR lineage overlay\n")
        c=job.index("      - name: Run selected Lean check\n")
        self.assertLess(a,b);self.assertLess(b,c)
        self.assertIn("steps.canonical-project-artifact.outputs.restored != 'true'",job[b:c])
        self.assertIn("steps.additive-pr-base.outputs.restored != 'true'",job[b:c])
        self.assertIn("github.event.pull_request.head.repo.full_name == github.repository",job[b:c])
        self.assertIn(f"git fetch --no-tags --depth={m.MAX_HOPS+2} origin",job[b:c])
        self.assertIn("scripts/ci_verified_pr_lineage_overlay_v1.py",job[b:c])
        strict=job[c:job.index("      # Save only the local project build",c)]
        for token in ("-KleanArgs=-DwarningAsError=true","-KleanArgs=-DsorryAsError=true",
                      "scripts/run_ci_check.py","--check-id lean-formal"):
            self.assertIn(token,strict)
        self.assertNotIn("        if:",strict)
        self.assertNotIn("continue-on-error:",strict)
        self.assertNotIn("lineage-overlay.json",strict)

if __name__=="__main__":
    unittest.main(verbosity=2)
