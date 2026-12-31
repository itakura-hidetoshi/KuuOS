"""Regression for Lean 4.30.0-rc2 codegen panics in proof-only Qi maps."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
MAPS = {
    "QiC60KanV7_209.lean": ("proj209",),
    "QiC60KanV7_210.lean": ("sign210", "realized210"),
}

class QiProofOnlyCodegenTests(unittest.TestCase):
    def test_proof_only_maps_are_explicitly_noncomputable(self):
        """A noncomputable section alone still allows code generation."""
        for file, names in MAPS.items():
            text = (ROOT / "formal/KUOS/Architecture" / file).read_text()
            for name in names:
                with self.subTest(name=name):
                    self.assertIsNotNone(re.search(rf"(?m)^noncomputable def {name}\b", text),
                                         f"{name} must be explicitly noncomputable")

    @unittest.skipUnless(shutil.which("lean"), "requires pinned Lean CLI")
    def test_explicit_modifier_avoids_codegen_without_changing_kernel_term(self):
        # The wrapper reproduces the compiler panic without Mathlib.
        # It is an analogue of the proof-only map, not a Qi theorem.
        text = """noncomputable section
structure Box where
  sz : SizeOf Unit
noncomputable def proofOnly : Box := ⟨inferInstance⟩
example : proofOnly = ⟨inferInstance⟩ := rfl
#print axioms proofOnly
"""
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "Fixture.lean"
            path.write_text(text)
            env = dict(os.environ)
            env.pop("LEAN_ABORT_ON_PANIC", None)
            run = subprocess.run(
                ["lean", "-DwarningAsError=true", "-Dweak.sorryAsError=true", str(path)],
                capture_output=True, text=True, env=env, timeout=60,
            )
        self.assertEqual(run.returncode, 0, run.stdout + run.stderr)
        self.assertNotIn("PANIC at ", run.stdout + run.stderr)
        self.assertIn("does not depend on any axioms", run.stdout)

if __name__ == "__main__":
    unittest.main()
