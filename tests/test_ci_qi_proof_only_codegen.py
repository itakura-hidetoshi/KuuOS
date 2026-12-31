"""Regression for Lean 4.30.0-rc2 codegen panics in proof-only Qi maps."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import tempfile
import textwrap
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

    def test_focused_build_recompiles_targets_without_destroying_dependency_cache(self):
        workflow = (ROOT / ".github/workflows/qi-proof-only-codegen-regression.yml").read_text()
        step = workflow.split("      - name: Strictly build affected maps and current Qi frontier\n", 1)[1]
        body = textwrap.dedent(step.split("        run: |\n", 1)[1].split("      - name:", 1)[0])
        targets = ("QiC60KanV7_209", "QiC60KanV7_210", "QiC60KanV7_223")
        for replay in (False, True):
            with self.subTest(replay=replay), tempfile.TemporaryDirectory() as d:
                root = Path(d)
                formal = root / "formal/KUOS/Architecture"
                formal.mkdir(parents=True)
                lib = root / ".lake/build/lib/lean/KUOS/Architecture"
                lib.mkdir(parents=True)
                marker = lib / "UntouchedDependency.olean"
                marker.write_text("trusted dependency")
                for target in targets:
                    (formal / (target + ".lean")).write_text("-- fixture")
                    for ext in (".olean",".olean.private",".olean.server",".ilean",".trace"):
                        (lib / (target + ext)).write_text("stale")
                subprocess.run(["git", "init", "-q"], cwd=root, check=True)
                subprocess.run(["git", "add", "formal"], cwd=root, check=True)
                (root / "scripts").mkdir()
                (root / "scripts/build_lean4.sh").write_text("""#!/usr/bin/env bash
set -euo pipefail
target="${@: -1}"
stem=".lake/build/lib/lean/${target//./\\/}"
test -s ".lake/build/lib/lean/KUOS/Architecture/UntouchedDependency.olean"
for ext in .olean .olean.private .olean.server .ilean .trace; do
  test ! -e "$stem$ext"
done
printf result > "$stem.olean"
printf result > "$stem.trace"
if [[ "${REPLAY}" == yes ]]; then
  printf 'Replayed %s (1s)\\n' "$target"
else
  printf 'Built %s (1s)\\n' "$target"
fi
""")
                env = dict(os.environ, RUNNER_TEMP=d, REPLAY="yes" if replay else "no")
                r = subprocess.run(["bash", "-c", body], cwd=root, env=env,
                                   capture_output=True, text=True, timeout=60)
                if replay:
                    self.assertNotEqual(r.returncode, 0, r.stdout + r.stderr)
                    self.assertIn("Replayed", r.stdout)
                else:
                    self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
                    for target in targets:
                        self.assertIn("Built KUOS.Architecture." + target, r.stdout)
                self.assertEqual(marker.read_text(), "trusted dependency")
                self.assertNotIn("rm -rf .lake/build", workflow)
                self.assertNotIn("actions/cache/save", workflow)

    def test_qi_kan_governance_has_bounded_heavy_deadline(self):
        # Reproduce the exact workload shape of cancelled Governance run
        # 52923497660, not its wall-clock delay. Exercise the actual
        # workflow classifier with a selection receipt in a scratch root.
        import json
        import sys
        workflow = (ROOT / ".github/workflows/pr-governance-gate.yml").read_text()
        step = workflow.split("      - name: Classify certified one-file historical Lean fast path\n", 1)[1]
        body = textwrap.dedent(step.split("          python3 - <<'PY'\n", 1)[1].split("\n          PY", 1)[0])
        targets = [f"KUOS.Architecture.QiC60KanV7_{n}" for n in range(209, 226)]
        targets.insert(9, "KUOS.Architecture.QiC60KanV7_217Skeletal")
        for name, selected_targets, expected in (
            ("historical Qi fanout", targets, "true"),
            ("single Qi frontier", ["KUOS.Architecture.QiC60KanV7_226"], "true"),
            ("unrelated small Lean target", ["KUOS.Example"], "false"),
        ):
            with self.subTest(workload=name), tempfile.TemporaryDirectory() as d:
                root = Path(d)
                receipt = root / "artifacts/selection/selection.json"
                receipt.parent.mkdir(parents=True)
                selection = {"changed_paths": [], "lean_required": True,
                             "full_audit_required": False, "lean_targets": selected_targets,
                             "lean_execution_targets": selected_targets}
                receipt.write_text(json.dumps(selection))
                output = root / "outputs"
                result = subprocess.run([sys.executable, "-c", body], cwd=root,
                                        env=dict(os.environ, GITHUB_OUTPUT=str(output)),
                                        capture_output=True, text=True, timeout=30)
                self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
                values = dict(line.split("=", 1) for line in output.read_text().splitlines())
                self.assertEqual(values.get("lean_qi_kan_heavy"), expected)
                self.assertEqual(json.loads(receipt.read_text()), selection)
        self.assertIn("lean_qi_kan_heavy: ${{ steps.fastpath.outputs.lean_qi_kan_heavy }}", workflow)
        deadline = next(line for line in workflow.splitlines() if "timeout-minutes:" in line and "needs.select" in line)
        self.assertIn("needs.select.outputs.lean_qi_kan_heavy == 'true'", deadline)
        self.assertIn("&& 100 ||", deadline)
        step_guard = next(line for line in workflow.splitlines() if 'if [[' in line and 'needs.select.outputs.lean_f112_heavy' in line)
        self.assertIn('needs.select.outputs.lean_qi_kan_heavy', step_guard)
        self.assertIn("timeout --signal=TERM --kill-after=30s 75m", workflow)
        self.assertIn("-KleanArgs=-DwarningAsError=true", workflow)
        self.assertIn("-KleanArgs=-DsorryAsError=true", workflow)
        self.assertIn("if: always() && !cancelled()", workflow)

if __name__ == "__main__":
    unittest.main()
