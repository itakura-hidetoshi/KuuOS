#!/usr/bin/env python3
"""Fast Qi Kan verification on a pinned, disposable canonical worktree.

Before adding the candidate, run restore BASE [RECENT_MAIN ...]. After copying
candidate.lean to formal/KUOS/Architecture, use build VERSION EVIDENCE_DIR.
The sandbox keeps its direct source check. The independent job compiles with
Lake once, then runs Lean and MCP on the same compiled module. Neither job
publishes caches. Keep the external closure, pin, axiom and receipt gates.
"""
import argparse
import os
from pathlib import Path
import re
import subprocess
import sys


def require(ok, why):
    if not ok:
        raise SystemExit(why)


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


def restore(base, ancestors):
    require(git("rev-parse", "HEAD") == base, "canonical head mismatch")
    checker = "scripts/ci_verified_lean_project_cache_v1.py"
    for sha in dict.fromkeys([base, *ancestors]):
        require(re.fullmatch("[a-f0-9]{40}", sha), "invalid cache revision")
        if sha != base:
            if subprocess.run(["git", "merge-base", "--is-ancestor", sha, base]).returncode:
                continue
            # Only allow additive proof changes since a verified ancestor.
            changes = git("diff", "--name-status", "--no-renames", sha, base, "--",
                          "formal", "lean-toolchain", "lakefile.toml", "lakefile.lean",
                          "lake-manifest.json", checker)
            if any(not line.startswith("A\tformal/") or not line.endswith(".lean")
                   for line in changes.splitlines()):
                continue
            subprocess.run(["git", "switch", "--detach", sha], check=True)
        try:
            # Do not let a miss on an earlier attempt set this step's output.
            env = dict(os.environ, GITHUB_SHA=sha)
            env.pop("GITHUB_OUTPUT", None)
            result = subprocess.run([sys.executable, checker, "restore", "--base", sha],
                                    env=env, text=True, stdout=subprocess.PIPE, check=True)
            print(result.stdout, end="", flush=True)
            if any(line.startswith("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ")
                   for line in result.stdout.splitlines()):
                print("QI_VERIFIED_OVERLAY", sha, flush=True)
                return
        finally:
            if sha != base:
                subprocess.run(["git", "switch", "--detach", base], check=True)
            require(git("rev-parse", "HEAD") == base, "failed to return to base")
    raise SystemExit("No verified overlay available for the supplied revisions")


def build(version, out):
    require(re.fullmatch("[0-9]{3,}", version), "invalid Qi Kan version")
    module = "KUOS.Architecture.QiC60KanV7_" + version
    relative = Path(*module.split("."))
    target = Path("formal") / relative.with_suffix(".lean")
    compiled = Path(".lake/build/lib/lean") / relative.with_suffix(".olean")
    source = (out / "candidate.lean").read_bytes()
    require(target.read_bytes() == source, "wrong candidate")
    require(not compiled.exists(), "candidate must be freshly compiled")
    names = re.findall(r"^theorem (\w+)", source.decode(), re.M)
    require(names and len(names) == len(set(names)), "missing or duplicate theorem")
    require(names == re.findall(r"^#print axioms ([\w.]+)$", source.decode(), re.M),
            "axiom inventory mismatch")
    log = out / "mcp-build.log"
    with log.open("wb") as stream:
        rc = subprocess.run(["lake", "build", module], stdout=stream,
                            stderr=subprocess.STDOUT).returncode
    diagnostics = log.read_text(errors="replace")
    if rc or re.search(r"(?im)^.*(?:warning:|error:|error\().*" + re.escape(target.name),
                       diagnostics) or re.search(re.escape(target.name) +
                       r":\d+:\d+: (?:warning|error)", diagnostics):
        print(diagnostics[-12000:])
        raise SystemExit("candidate failed Lean diagnostics")
    require(target.read_bytes() == source, "candidate changed during compilation")
    image = compiled.read_bytes()
    require(image, "empty candidate module")
    (out / "candidate.olean").write_bytes(image)
    probe = out / "DirectAxioms.lean"
    probe.write_text("import " + module + "\n" + "".join(
        f"#print axioms KUOS.Architecture.QiC60KanV7{version}.{name}\n" for name in names))
    with (out / "direct-lean.log").open("wb") as stream:
        rc = subprocess.run(["lake", "env", "lean", "-DwarningAsError=true", str(probe)],
                            stdout=stream, stderr=subprocess.STDOUT).returncode
    print((out / "direct-lean.log").read_text())
    require(rc == 0 and compiled.read_bytes() == image, "direct inspection failed")
    require(target.read_bytes() == source, "candidate changed during inspection")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="mode", required=True)
    cache = sub.add_parser("restore")
    cache.add_argument("base")
    cache.add_argument("ancestors", nargs="*")
    verify = sub.add_parser("build")
    verify.add_argument("version")
    verify.add_argument("out", type=Path)
    args = parser.parse_args()
    if args.mode == "restore":
        restore(args.base, args.ancestors)
    else:
        build(args.version, args.out.resolve())
