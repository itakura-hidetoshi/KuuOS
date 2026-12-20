#!/usr/bin/env python3
"""Render new DO eta two-runner workflows, never edit historical evidence.

After binding the new draft's inputs and declarations, run
python3 scripts/ci_render_do_eta.py draft.yml > new.yml
Review the diff before committing. No runtime dependency on this generator.
The input must follow the DO eta v20 R3 workflow layout. This is a renderer,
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


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("usage: ci_render_do_eta.py draft.yml > new.yml")
    sys.stdout.write(render(Path(sys.argv[1]).read_text(encoding="utf-8")))
