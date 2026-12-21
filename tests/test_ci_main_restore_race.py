"""Exercise the main cache race with isolated, deterministic producers."""
import os
from pathlib import Path
import subprocess
import tempfile
import textwrap
import unittest


class MainRestoreRace(unittest.TestCase):
    def run_case(self, scenario, expected, api_calls):
        workflow = (Path(__file__).resolve().parents[1] / ".github/workflows/lean-formal-validation.yml").read_text()
        start = workflow.index("          restore_exact()")
        end = workflow.index('          echo "$mode"', start)
        block = textwrap.dedent(workflow[start:end])
        with tempfile.TemporaryDirectory() as tmp:
            harness = r"""
set -euo pipefail
tip=aaa
out=$PWD
echo tree > tree
GITHUB_REPOSITORY=owner/repo
git() { echo bbb; }
python3() { [[ "$scenario" != nonadditive ]]; }
sleep() { SECONDS=$((SECONDS+400)); }
timeout() {
  shift
  if [[ "$1" == gh ]]; then
    echo call >> calls
    [[ "$scenario" != unavailable ]] || return 1
    phase=in_progress
    if [[ "$scenario" != stalled && $(wc -l < calls) -gt 1 ]]; then phase=success; fi
    if [[ "$scenario" == failed ]]; then phase=failure; fi
    if [[ "$scenario" == unrelated ]]; then echo '{"workflow_runs":[]}'; return; fi
    if [[ "$scenario" == parent ]]; then phase_parent=$phase; phase=in_progress; else phase_parent=$phase; fi
    printf '{"workflow_runs":[{"head_sha":"aaa","head_branch":"main","event":"push","status":"%s"},{"head_sha":"bbb","head_branch":"main","event":"push","status":"%s"}]}\n' "$phase" "$phase_parent"
    return
  fi
  mkdir -p .lake/build/lib/lean
  echo test > .lake/build/lib/lean/KuuOSFormal.olean
  if [[ "$2" == *lineage* ]]; then
    if [[ "$scenario" == warm_parent || ( ( "$scenario" == parent || "$scenario" == nonadditive ) && -f calls ) ]]; then
      echo '{"status":"VERIFIED_ADDITIVE_LINEAGE_OVERLAY_RESTORED","tip":"aaa","anchor":"bbb","tip_tree":"tree","strict_lean_still_required":true,"proof_authority":false,"ci_authority":false}' > parent.json
      return
    fi
    return 1
  fi
  if [[ "$scenario" == tip && ! -f calls ]]; then return 1; fi
  if [[ "$scenario" == warm_tip || ( "$scenario" == tip && -f calls ) ]]; then
    echo 'KUUOS_VERIFIED_LEAN_PROJECT_RESTORED artifact'
  fi
}
"""
            result = subprocess.run(["bash", "-c", harness + block + r"""
echo "$mode" > result
if [[ "$mode" == cold ]]; then test ! -e .lake/build; fi
"""], cwd=tmp, env=dict(os.environ, scenario=scenario), timeout=10, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual((Path(tmp)/"result").read_text().strip(), expected)
            calls = Path(tmp)/"calls"
            self.assertEqual(len(calls.read_text().splitlines()) if calls.exists() else 0, api_calls)

    def test_routes(self):
        for args in [("warm_tip","exact",0), ("warm_parent","additive",0),
                     ("tip","exact",2), ("parent","additive",2),
                     ("stalled","cold",2), ("failed","cold",1),
                     ("unrelated","cold",1), ("unavailable","cold",1),
                     ("nonadditive","cold",2), ("rejected","cold",2)]:
            with self.subTest(scenario=args[0]):
                self.run_case(*args)


if __name__ == "__main__":
    unittest.main()
