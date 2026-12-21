import os
from pathlib import Path
import subprocess
import tempfile
import textwrap
import unittest

from scripts import ci_render_do_eta as ci


def draft(base):
    job = (
        "    steps:\n" + ci.CHECKOUT.format(base=base)
        + '      - run: |\n          test "$(git -C proposal rev-parse HEAD^)" = ' + base + "\n"
        + ci.DEP + ci.INSTALL + "        run: |\n"
        + f"          GITHUB_SHA={base} python3 scripts/ci_verified_lean_project_cache_v1.py restore --base {base} 2>&1\n"
        + '          test "$RESTORED" = true\n' + ci.START
        + "          lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build Parent\n"
        + ci.IMPORT + "      - run: echo keep-audit\n"
    )
    return "jobs:\n  sandbox:\n" + job + "  independent:\n    needs: sandbox\n" + job


class EtaRendererTests(unittest.TestCase):
    def test_completion_listener_keeps_version(self):
        out = ci.render("name: DO eta example\n" + draft("a" * 40))
        self.assertTrue(out.startswith("name: KuuOS DO eta validation\nrun-name: DO eta example\n"))

    def test_both_jobs_and_checks(self):
        base = "a" * 40
        out = ci.render(draft(base))
        for token in ("path: .lake\n", "fetch-depth: 2", "keep-audit", ci.IMPORT,
                      ci.TIME, "restore --base " + base, "sorryAsError=true"):
            self.assertEqual(out.count(token), 2)
        self.assertNotIn("path: canonical/.lake", out)
        with self.assertRaises(ValueError):
            ci.render(out)

    def test_reject_drift(self):
        src = draft("a" * 40)
        for old, new in (("a" * 40, "b" * 40), ("needs: sandbox", "needs: other"),
                         (ci.IMPORT, ""), (ci.DEP, ci.DEP), (ci.START, ""),
                         ('test "$RESTORED" = true', "true"),
                         ("-DsorryAsError=true", "-DsorryAsError=false")):
            with self.subTest(old=old), self.assertRaises(ValueError):
                ci.render(src.replace(old, new, 1) if old != new else src + ci.DEP)

    def test_workspace_cache_is_not_project_cache(self):
        script = textwrap.dedent(ci.PACKAGES.split("run: |\n")[1])
        for state in ("cold", "hit", "symlink"):
            with self.subTest(state=state), tempfile.TemporaryDirectory() as tmp:
                root = Path(tmp)
                (root / ".lake/build").mkdir(parents=True)
                packages = root / ".lake/packages"
                if state == "hit":
                    packages.mkdir()
                if state == "symlink":
                    packages.symlink_to(root / ".lake/build")
                subprocess.run(["bash", "-c", script], cwd=root, check=True)
                self.assertFalse((root / "canonical/.lake/build").exists())
                self.assertEqual((root / "canonical/.lake/packages").exists(), state == "hit")

    def test_real_shallow_checkout(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            repo = root / "repo"

            def git(*args):
                return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

            git("init", "-q", "repo")
            for version in ("old", "base", "candidate"):
                (repo / "input").write_text(version)
                git("-C", "repo", "add", "input")
                git("-C", "repo", "-c", "user.name=Test", "-c", "user.email=t@example.invalid",
                    "commit", "-qm", version)
            base = git("-C", "repo", "rev-parse", "HEAD^")
            git("clone", "-q", "--depth=2", repo.as_uri(), "proposal")
            for pin in ("0" * 40, base):
                script = textwrap.dedent(ci.FAST.format(base=pin).split("run: |\n")[1])
                run = subprocess.run(["bash", "-c", script], cwd=root,
                                     env=dict(os.environ, GITHUB_WORKSPACE=tmp), capture_output=True)
                self.assertEqual(run.returncode == 0, pin == base, run.stderr)
            self.assertEqual((root / "canonical/input").read_text(), "base")
            self.assertEqual((root / "proposal/input").read_text(), "candidate")


class BoundedEtaTests(unittest.TestCase):
    def fixture(self):
        base = "a" * 40
        job = ("    timeout-minutes: 120\n    steps:\n" + ci.FAST.format(base=base)
               + ci.DEP.replace("canonical/.lake", ".lake") + ci.PACKAGES + ci.INSTALL
               + """        run: true
      - name: Restore verified current canonical cache
        id: cache
        working-directory: canonical
        run: |
          set -euo pipefail
          GITHUB_SHA=BASE python3 scripts/ci_verified_lean_project_cache_v1.py restore --base BASE 2>&1
          echo KUUOS_VERIFIED_LEAN_PROJECT_RESTORED
      - name: Verify pins, materialize missing parent target, and check actual import
        run: |
          test "$RESTORED" = true
      - name: Direct
        run: |
          set -euo pipefail
          lake env lean -DwarningAsError=true -o "$out/candidate.olean" "$target" | tee "$out/log"
          lake env lean "$out/Probe.lean"
      - name: Preserve actual success or failure evidence
        if: always()
""".replace("BASE",base))
        return "jobs:\n  sandbox:\n"+job+"  independent:\n    needs: sandbox\n"+job

    def test_limits_and_order(self):
        template = self.fixture()
        fast = ci.prepare(template)
        self.assertEqual(fast.count("timeout -k 15s 180s lake env lean"),2)
        self.assertEqual(fast.count("timeout -k 15s 120s lake env lean"),2)
        self.assertEqual(fast.count("if: always()"),2)
        for job in fast.split("    needs: sandbox"):
            self.assertLess(job.index("Restore verified"),job.index("Restore dependency"))
            self.assertLess(job.index("Restore dependency"),job.index("Require verified"))
            self.assertLess(job.index("Require verified"),job.index("Verify pins"))
        for bad in (fast,template.replace("needs: sandbox","needs: other"),
                    template.replace("path: .lake","path: canonical/.lake"),
                    template.replace("set -euo pipefail","true"),
                    template.replace("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED","skip")):
            with self.assertRaises(ValueError):
                ci.prepare(bad)

    def test_background_failure_or_missing_output_blocks_build(self):
        fast = ci.prepare(self.fixture())
        start = fast.split("working-directory: canonical\n        run: |\n",1)[1].split("      - name:",1)[0]
        join = fast.split("Require verified cache before parent build",1)[1].split("run: |\n",1)[1].split("      - name:",1)[0]
        for command,ok in (("echo restored=true >> \"$GITHUB_OUTPUT\"",True),
                           ("echo restored=false >> \"$GITHUB_OUTPUT\"",False),
                           ("echo restored=true >> \"$GITHUB_OUTPUT\"; exit 5",False)):
            with self.subTest(command=command),tempfile.TemporaryDirectory() as root:
                shell = "set -euo pipefail\n"+textwrap.dedent(start)+"\nsource \"$GITHUB_ENV\"\n"+textwrap.dedent(join)
                env = dict(os.environ, RUNNER_TEMP=root, GITHUB_ENV=root+"/env", GITHUB_OUTPUT=root+"/out")
                script = Path(root)/"scripts"
                script.mkdir()
                (script/"ci_verified_lean_project_cache_v1.py").write_text(
                    "import subprocess,sys\nsys.exit(subprocess.call("+repr(command)+",shell=True))\n")
                run = subprocess.run(["bash","-c",shell],env=env,cwd=root,timeout=8,capture_output=True)
                self.assertEqual(run.returncode==0,ok,run.stderr)
                self.assertEqual(Path(root,"out").exists(),ok)
