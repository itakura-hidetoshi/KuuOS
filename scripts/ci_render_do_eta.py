#!/usr/bin/env python3
"""Render new DO eta two-runner workflows, never edit historical evidence.

After binding the new draft's inputs and declarations, run
python3 scripts/ci_render_do_eta.py draft.yml > new.yml
Review the diff before committing. No runtime dependency on this generator.
Use a v20 R3 draft or the pinned PrimeDiagonal R3 two-runner layout.
For the latter, certify is the final gate. Require both proof jobs and certify.
This is a renderer,
not an authority for any digest, candidate, runner or proof.
"""
from pathlib import Path
import re
import sys

CHECKOUT = """      - uses: actions/checkout@v6
        with:
          ref: {base}
          path: canonical
          fetch-depth: 0
          persist-credentials: false
      - uses: actions/checkout@v6
        with:
          path: proposal
          fetch-depth: 0
          persist-credentials: false
"""
FAST = """      - uses: actions/checkout@v6
        with:
          path: proposal
          fetch-depth: 2
          persist-credentials: false
      - name: Materialize exact first parent without a second network checkout
        run: |
          set -euo pipefail
          test "$(git -C proposal rev-parse HEAD^)" = {base}
          git -C proposal worktree add --detach "$GITHUB_WORKSPACE/canonical" {base}
"""
PACKAGES = """      - name: Reuse dependencies only from the workspace cache
        run: |
          set -euo pipefail
          mkdir -p canonical/.lake
          if [[ -d .lake/packages && ! -L .lake/packages ]]; then
            test ! -e canonical/.lake/packages
            mv .lake/packages canonical/.lake/packages
          fi
          # The project build is supplied only by the verified main artifact.
"""
DEP = """      - name: Restore dependency workspace
        uses: actions/cache/restore@v5
        with:
          path: canonical/.lake
"""
INSTALL = "      - name: Install exact Lean\n"
START = r"""          printf '%s\n' targeted_lake_materialization > "$out/parent-materialization-mode.txt"
"""
IMPORT = '          lake env lean "$out/ImportProbe.lean" 2>&1 | tee "$out/import.log"\n'
TIME = r"""          printf 'build_and_import_seconds=%s\n' "$((SECONDS-start))" | tee "$out/parent-timing.txt"
"""



def stable_title(source):
    # The completion listener matches workflow names. Keep the version in the run title.
    if not source.startswith("name: "):
        return source
    title, sep, rest = source.partition("\n")
    if re.search(r"(?m)^run-name:", rest):
        raise ValueError("existing run title requires review")
    return "name: KuuOS DO eta validation\nrun-name: " + title[6:] + sep + rest

def render(text):
    parts = re.split(r"(?m)^(?=  (?:sandbox|independent):$)", text)
    if (len(parts) != 3 or not parts[1].startswith("  sandbox:\n")
            or not parts[2].startswith("  independent:\n    needs: sandbox\n")
            or re.findall(r"(?m)^  ([\w-]+):$", text.partition("jobs:\n")[2])
            != ["sandbox", "independent"]):
        raise ValueError("expected exactly sandbox then dependent independent job")
    pins = re.findall(r"(?m)^          ref: ([0-9a-f]{40})$", text)
    if len(pins) != 2 or pins[0] != pins[1]:
        raise ValueError("both jobs must use the same literal parent")
    base = pins[0]
    old = CHECKOUT.format(base=base)
    result = parts[0]
    for job in parts[1:]:
        offset = 0
        for marker in (old, f'test "$(git -C proposal rev-parse HEAD^)" = {base}',
                       DEP, INSTALL,
                       f'GITHUB_SHA={base} python3 scripts/ci_verified_lean_project_cache_v1.py restore --base {base} ',
                       'test "$RESTORED" = true', START,
                       'lake -KleanArgs=-DwarningAsError=true -KleanArgs=-DsorryAsError=true build ',
                       IMPORT):
            if job.find(marker, offset) < 0:
                raise ValueError("missing or reordered step: " + marker.splitlines()[0])
            offset = job.index(marker, offset) + len(marker)
        for before, after in ((old, FAST.format(base=base)),
                              (DEP, DEP.replace("canonical/.lake", ".lake")),
                              (INSTALL, PACKAGES + INSTALL),
                              (START, "          start=$SECONDS\n" + START),
                              (IMPORT, IMPORT + TIME)):
            if job.count(before) != 1:
                raise ValueError("ambiguous step: " + before.splitlines()[0])
            job = job.replace(before, after)
        result += job
    return stable_title(result)


def bounded_jobs(text):
    """Keep separate runners and every proof check. Overlap only disjoint restores."""
    parts = re.split(r"(?m)^(?=  (?:sandbox|independent):$)", text)
    if (len(parts) != 3 or not parts[2].startswith("  independent:\n    needs: sandbox\n")
            or re.findall(r"(?m)^  ([\w-]+):$", text.partition("jobs:\n")[2])
            != ["sandbox", "independent"]):
        raise ValueError("two ordered jobs required")
    parents = re.findall(r'git -C proposal rev-parse HEAD\^\)" = ([a-f0-9]{40})', text)
    if len(set(parents)) != 1:
        raise ValueError("parent mismatch")
    out = parts[0]
    for i, job in enumerate(parts[1:]):
        dep = "      - name: Restore dependency workspace\n"
        cache = "      - name: Restore verified current canonical cache\n"
        check = "      - name: Verify pins, materialize missing parent target, and check actual import\n"
        direct = '          lake env lean -DwarningAsError=true -o "$out/candidate.olean"'
        probe = '          lake env lean "$out/Probe.lean"'
        for marker in (FAST.format(base=parents[0]), dep, PACKAGES, INSTALL, cache, check, direct, probe,
                       '    timeout-minutes: 120\n', '          test "$RESTORED" = true',
                       '      - name: Preserve actual success or failure evidence\n'):
            if job.count(marker) != 1:
                raise ValueError("unrecognized DO eta step: " + marker.splitlines()[0])
        a,b,c = map(job.index,(dep,cache,check))
        if not a < job.index(PACKAGES) < job.index(INSTALL) < b < c < job.index(direct) < job.index(probe):
            raise ValueError("unsafe job order")
        if "          path: .lake\n" not in job[a:b] or "        id: cache\n" not in job[b:c]:
            raise ValueError("unexpected cache destinations")
        header, body = job[b:c].split("        run: |\n",1)
        if ("working-directory: canonical" not in header or
                f"GITHUB_SHA={parents[0]} python3 scripts/ci_verified_lean_project_cache_v1.py restore --base {parents[0]} " not in body
                or "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED" not in body):
            raise ValueError("missing verified parent restore")
        # The verified project lives in canonical/.lake/build. The Actions cache
        # restores into .lake and contributes only packages. Never reuse a step's
        # GITHUB_OUTPUT after it exits or trust output from the workspace cache.
        start = header.replace("        id: cache\n","") + """        run: |
          set -euo pipefail
          gate="$(mktemp -d "$RUNNER_TEMP/eta-restore.XXXXXXXX")"
          echo "ETA_RESTORE_GATE=$gate" >> "$GITHUB_ENV"
          (
            export GITHUB_OUTPUT="$gate/output"
            trap 'echo "$?" > "$gate/status.tmp"; mv "$gate/status.tmp" "$gate/status"' EXIT
""" + "".join("  "+line for line in body.splitlines(keepends=True)) + """          ) </dev/null >"$gate/restore.log" 2>&1 &
"""
        join = """      - name: Require verified cache before parent build
        id: cache
        timeout-minutes: 7
        run: |
          set -euo pipefail
          gate="$ETA_RESTORE_GATE"
          until test -f "$gate/status"; do sleep 1; done
          cat "$gate/restore.log"
          test "$(cat "$gate/status")" = 0
          grep -Fxq 'restored=true' "$gate/output"
          echo 'restored=true' >> "$GITHUB_OUTPUT"
"""
        job = job[:a]+start+job[a:b]+join+job[c:]
        job = job.replace("    timeout-minutes: 120\n", f"    timeout-minutes: {40 if i else 30}\n")
        job = job.replace(dep, dep+"        timeout-minutes: 8\n")
        job = job.replace(check, check+"        timeout-minutes: 10\n")
        # GNU timeout returns a failing status under the existing pipefail.
        # Leave the always() evidence upload outside all command deadlines.
        if "set -euo pipefail" not in job[job.rindex("      - name:",0,job.index(direct)):job.index(direct)]:
            raise ValueError("missing pipefail")
        for command, limit in ((direct,180),(probe,120)):
            job = job.replace(command, "          timeout -k 15s "+str(limit)+"s "+command.strip())
        job = re.sub(r"(?m)^(      - name: Verify .* with pinned Lean MCP)$",
                     r"\1\n        timeout-minutes: 10",job)
        job = job.replace('          lake -KleanArgs=', '          timeout -k 15s 480s lake -KleanArgs=')
        out += job
    return out


def parallel_eta(text):
    """Render the pinned two-runner DO eta layout. Only the receipt joins the jobs."""
    header, jobs = text.split("jobs:\n", 1)
    if re.findall(r"(?m)^  ([\w-]+):$", jobs) != ["sandbox", "independent"]:
        raise ValueError("unexpected job graph")
    first, second = jobs.split("  independent:\n    needs: sandbox\n")
    upload = "      - name: Preserve actual success or failure evidence\n"
    bind = "      - name: Bind distinct runner and compare independent records\n"
    runner, receipt = second.split(bind)
    compare, publish = receipt.split(upload)
    outputs = first.split("  sandbox:\n", 1)[1].split("    runs-on:", 1)[0]
    if outputs != ("    outputs:\n      digest: ${{ steps.evidence.outputs.artifact-digest }}\n"
                   "      artifact: ${{ steps.evidence.outputs.artifact-id }}\n"):
        raise ValueError("missing artifact outputs")
    evidence = upload + "        id: evidence\n" + publish
    if not first.endswith(evidence) or first != "  sandbox:\n" + outputs + runner + evidence:
        raise ValueError("verification jobs differ")
    for marker in ('a["conclusion"]=="success"', 'a["runner_id"]!=b["runner_id"]',
                   'h==os.environ["ZIP_DIGEST"]', 'z.read(n)==(out/n).read_bytes()',
                   'needs.sandbox.outputs.artifact', 'needs.sandbox.outputs.digest',
                   'assert axes(v["axioms"])', 'lake -KleanArgs=-DwarningAsError=true',
                   'grep -Fxq \'restored=true\'', 'uses: actions/upload-artifact@v7',
                   'github.run_attempt', 'github.job'):
        if marker not in text:
            raise ValueError("missing guard: " + marker)
    base, = re.findall(r'(?m)^          test "\$\(git -C proposal rev-parse HEAD\^\)" = ([a-f0-9]{40})$', runner)
    # A verified exact-parent build supersedes a historical additive overlay.
    # A miss must still execute the original pinned fallback, including its checks.
    hook = '            gh api "repos/$GITHUB_REPOSITORY/actions/runs/'
    if runner.count(hook) != 1 or 'export GITHUB_OUTPUT="$gate/output"' not in runner:
        raise ValueError("unexpected restore layout")
    exact = '''            if GITHUB_SHA=BASE GITHUB_OUTPUT="$gate/exact" \\
              python3 scripts/ci_verified_lean_project_cache_v1.py restore --base BASE \\
              >"$out/exact-parent.log" 2>&1 &&
              grep -Fxq 'restored=true' "$gate/exact" &&
              grep -Fq KUUOS_VERIFIED_LEAN_PROJECT_RESTORED "$out/exact-parent.log"; then
              cat "$out/exact-parent.log"
              cat "$gate/exact" > "$gate/output"
              echo "DO_ETA_EXACT_PARENT BASE"
              exit 0
            fi
            echo "DO_ETA_PINNED_FALLBACK"
            test ! -e .lake/build
'''.replace("BASE", base)
    runner = runner.replace(hook, exact + hook)
    # Compare in a fresh job after both successful uploads. Extract only the
    # evidence read by the existing comparison; never execute artifact contents.
    env = '''          INDEPENDENT_ID: ${{ needs.independent.outputs.artifact }}
          INDEPENDENT_DIGEST: ${{ needs.independent.outputs.digest }}
'''
    compare = compare.replace("        run: |\n", env + "        run: |\n", 1)
    jobs_api = '          gh api "repos/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/'
    if compare.count(jobs_api) != 1:
        raise ValueError("unexpected receipt layout")
    download = '''          mkdir -p "$out"
          gh api "repos/$GITHUB_REPOSITORY/actions/artifacts/$INDEPENDENT_ID/zip" > "$RUNNER_TEMP/verification.zip"
          python3 - <<'PY'
          import hashlib, os, zipfile
          from pathlib import Path
          root = Path(os.environ["RUNNER_TEMP"])
          path = root / "verification.zip"
          assert hashlib.sha256(path.read_bytes()).hexdigest() == os.environ["INDEPENDENT_DIGEST"].removeprefix("sha256:")
          with zipfile.ZipFile(path) as z:
              assert z.testzip() is None and len(z.namelist()) == len(set(z.namelist()))
              for name in "base.txt proposal.txt candidate-blob.txt candidate.lean parent.lean lean-version.log direct-axioms.json direct-receipt.json closure.txt mcp-axioms.json lake-replay-scope.json lake.olean candidate.olean parent-olean.sha256".split():
                  (root / "do-eta" / name).write_bytes(z.read(name))
          PY
'''
    compare = compare.replace(jobs_api, download + jobs_api)
    compare = compare.replace('a["conclusion"]=="success"', 'a["conclusion"]==b["conclusion"]=="success"')
    join = ("  certify:\n    needs: [sandbox, independent]\n    runs-on: ubuntu-24.04\n"
            "    permissions:\n      actions: read\n    timeout-minutes: 10\n    steps:\n")
    return (header + "jobs:\n" + "".join("  " + name + ":\n" + outputs + runner + evidence
                                         for name in ("sandbox", "independent"))
            + join + bind + compare + upload + publish)



def prepare(text):
    """Accept either the original draft or an already pinned two-checkout conversion."""
    if "ETA_RESTORE_GATE" in text and "ZIP_DIGEST:" in text:
        return parallel_eta(text)
    if "      - name: Materialize exact first parent" not in text:
        text = render(text)
    return bounded_jobs(text)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: ci_render_do_eta.py draft.yml > new.yml")
    sys.stdout.write(prepare(Path(sys.argv[1]).read_text(encoding="utf-8")))
