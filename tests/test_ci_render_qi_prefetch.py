import os
from pathlib import Path
import subprocess
import tempfile
import unittest

from scripts.ci_render_qi_prefetch import render


class PrefetchTests(unittest.TestCase):
    def fixture(self):
        import hashlib
        step = "      - name: Example\n        env:\n          GH_TOKEN: example\n        run: |\n          set -euo pipefail\n"
        for i in (12, 13):
            digest = hashlib.sha256(f"{i}\n".encode()).hexdigest()
            step += (
                f'          gh api "repos/$GITHUB_REPOSITORY/actions/artifacts/{i}/zip" > "$RUNNER_TEMP/v{i}.zip"\n'
                f'          echo "{digest}  $RUNNER_TEMP/v{i}.zip" | sha256sum -c -\n'
            )
        return step

    def test_preserves_checks_and_stops_on_error(self):
        import textwrap
        step = render(self.fixture())
        self.assertEqual(step.count("sha256sum -c -"), 2)
        script = textwrap.dedent(step.split("run: |\n")[1])
        for mode in ("success", "missing", "corrupt"):
            with self.subTest(mode=mode), tempfile.TemporaryDirectory() as temp:
                fake = Path(temp) / "gh"
                fake.write_text('#!/bin/bash\ncase "$2" in\n*/12/zip) echo 12;;\n'
                                '*/13/zip) case "$MODE" in missing) exit 1;; corrupt) echo 14;; '
                                '*) echo 13;; esac;;\n*) exit 1;; esac\n')
                fake.chmod(0o700)
                env = dict(os.environ, PATH=temp + os.pathsep + os.environ["PATH"],
                           GITHUB_REPOSITORY="example/project", RUNNER_TEMP=temp, MODE=mode)
                result = subprocess.run(["bash", "-c", script], env=env, capture_output=True)
                self.assertEqual(result.returncode == 0, mode == "success", result.stderr)

    def test_rejects_missing_pins_duplicate_destinations_and_second_pass(self):
        src = self.fixture()
        for bad in (src.replace("GH_TOKEN:", "OTHER:"), src.replace("sha256sum", "other"),
                    src.replace("v13.zip", "v12.zip"), render(src)):
            with self.assertRaises(ValueError):
                render(bad)

    def test_dynamic_download_is_unchanged(self):
        src = self.fixture().replace("/12/zip", "/$id/zip")
        self.assertEqual(render(src), src)

    def test_shared_history_and_stable_listener_name(self):
        from scripts.ci_render_do_eta import CHECKOUT
        base = "a" * 40
        pair = CHECKOUT.format(base=base)
        src = "name: Qi example\njobs:\n  sandbox:\n" + pair + "  independent:\n" + pair
        out = render(src)
        self.assertTrue(out.startswith("name: KuuOS Qi validation\nrun-name: Qi example\n"))
        self.assertEqual(out.count("actions/checkout@v6"), 2)
        self.assertEqual(out.count("fetch-depth: 0"), 2)
        self.assertEqual(out.count("worktree add --detach"), 2)
        self.assertEqual(out.count("merge-base --is-ancestor " + base), 2)
        for bad in (src.replace(base, "b" * 40, 1), src.replace("fetch-depth: 0", "fetch-depth: 1", 1)):
            with self.assertRaises(ValueError):
                render(bad)
