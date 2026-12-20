#!/usr/bin/env python3
"""Render a new Qi validation workflow on stdout. Only for new candidates, before commit.

Usage: python3 scripts/ci_render_qi_prefetch.py draft.yml > new.yml
Review the generated diff before adding the workflow. Pinned literal ZIP downloads
are staged four at a time within the same authenticated step. Their consumers,
including all SHA, CRC, receipt and source checks, remain in their original order.
Dynamic IDs and cross-job evidence stay sequential. No dependency on this
generator is needed at run time. Never rewrite an archived validation branch."""
from pathlib import Path
import re
import sys

ZIP = re.compile(r'^          gh api "repos/\$GITHUB_REPOSITORY/actions/artifacts/([0-9]+)/zip" > "\$RUNNER_TEMP/([a-zA-Z0-9_.-]+\.zip)"$', re.M)


def batch(step):
    rows = ZIP.findall(step)
    if len(rows) < 2:
        return step
    if len(set(name for _, name in rows)) != len(rows):
        raise ValueError("repeated ZIP destination")
    before = step[:ZIP.search(step).start()]
    if "GH_TOKEN:" not in before or "set -euo pipefail" not in before:
        raise ValueError("authenticated fail-closed step required")
    for _, name in rows:
        digest = r'echo "[0-9a-f]{64}  \$RUNNER_TEMP/' + re.escape(name) + r'" \| sha256sum -c -'
        if not re.search(digest, step[step.index(f'/zip" > "$RUNNER_TEMP/{name}"'):]):
            raise ValueError(f"missing pinned digest for {name}")
    prefetch = '''          qi_stage=$(mktemp -d "$RUNNER_TEMP/qi-prefetch.XXXXXXXX")
          export qi_stage
          xargs -P 4 -n 2 bash -euc '
            gh api "repos/$GITHUB_REPOSITORY/actions/artifacts/$1/zip" > "$qi_stage/$2"
          ' fetch <<'QI_DOWNLOADS'
''' + "".join(f"          {artifact} {name}\n" for artifact, name in rows) + "          QI_DOWNLOADS\n"
    pos = ZIP.search(step).start()
    return step[:pos] + prefetch + ZIP.sub(
        lambda m: f'          mv "$qi_stage/{m[2]}" "$RUNNER_TEMP/{m[2]}"', step[pos:])


def render(source):
    if "qi-prefetch." in source:
        raise ValueError("already optimized")
    return "\n      - name: ".join(batch(s) for s in source.split("\n      - name: "))


if __name__ == "__main__":
    sys.stdout.write(render(Path(sys.argv[1]).read_text()))
