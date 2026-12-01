"""Production routing regression; not Lean certification."""
from pathlib import Path
import subprocess
import sys
import unittest

from scripts.select_impacted_checks import load_registry, select

ROOT=Path(__file__).resolve().parents[1]
GATE=ROOT/".github/workflows/pr-governance-gate.yml"
CONTROL=(
    "scripts/ci_verified_pr_base_overlay_v1.py",
    "scripts/test_ci_verified_pr_base_overlay_v1.py",
    "tests/test_ci_verified_pr_base_overlay_wiring_v1.py",
    "ci/check_registry.d/verified_pr_base_overlay_v1.json",
    ".github/workflows/pr-governance-gate.yml",
)

class Wiring(unittest.TestCase):
    def test_real_git_and_cache_contract_suite(self):
        subprocess.run([sys.executable, str(ROOT/"scripts/test_ci_verified_pr_base_overlay_v1.py")],
                       cwd=ROOT, check=True)

    def test_control_surface_keeps_full_audit(self):
        registry=load_registry(ROOT/"ci/check_registry.yaml")
        for path in CONTROL:
            with self.subTest(path=path):
                selected=select(registry,[path],None)
                self.assertTrue(selected["full_audit_required"])
                self.assertIn(path,selected["full_audit_trigger_paths"])
                self.assertTrue(selected["lean_required"])
                self.assertEqual(selected["lean_targets"],["KuuOSFormal"])
                self.assertIn("verified-pr-base-overlay-v1",{x["id"] for x in selected["python_matrix"]})

    def test_transport_never_replaces_strict_or_receipts(self):
        gate=GATE.read_text(encoding="utf-8")
        job=gate.split("\n  lean-formal:\n",1)[1].split("\n  governance-gate:\n",1)[0]
        self.assertEqual(job.count("      - name: Run selected Lean check\n"),1)
        self.assertIn("      - name: Check out repository\n        uses: actions/checkout@v6\n        with:\n          fetch-depth: 2\n",job)
        old=job.index("      - name: Restore verified canonical Lean project artifact\n")
        overlay=job.index("      - name: Restore verified base overlay for additive Lean PR\n")
        strict=job.index("      - name: Run selected Lean check\n")
        self.assertLess(old,overlay)
        self.assertLess(overlay,strict)
        self.assertIn("steps.lean-pr-build-cache.outputs.cache-matched-key == ''",job[old:overlay])
        step=job[overlay:job.index("      # Keep the exact pinned Lean/Lake release",overlay)]
        for marker in ("github.event.pull_request.base.ref == 'main'",
                       "github.event.pull_request.head.repo.full_name == github.repository",
                       "KUUOS_ACTUAL_PR_BASE:", "KUUOS_ACTUAL_PR_HEAD:",
                       "KUUOS_ACTUAL_TEST_MERGE:", "scripts/ci_verified_pr_base_overlay_v1.py",
                       "base-overlay.json", "Strict Lean fallback"):
            self.assertIn(marker,step)
        self.assertNotIn("continue-on-error:",step)
        strict_step=job[strict:job.index("      # Save only the local project build",strict)]
        self.assertIn("-KleanArgs=-DwarningAsError=true",strict_step)
        self.assertIn("-KleanArgs=-DsorryAsError=true",strict_step)
        self.assertIn("scripts/run_ci_check.py",strict_step)
        self.assertIn("--check-id lean-formal",strict_step)
        self.assertIn("timeout --signal=TERM --kill-after=30s 75m",strict_step)
        self.assertNotIn("        if:",strict_step)
        self.assertNotIn("continue-on-error:",strict_step)
        self.assertNotIn("base-overlay.json",strict_step)
        self.assertIn("Save PR-local Lean build overlay",job[strict:])

if __name__=="__main__":
    unittest.main(verbosity=2)
