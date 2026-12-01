#!/usr/bin/env python3
"""Verified base-scope overlay transport for append-only Lean PRs.

The existing canonical artifact admission and strict build are unchanged.
This is a dependency-cache optimization, not a theorem or CI receipt.
Never treat the PR tree as the certified base. No mutation of Git refs.
"""
from __future__ import annotations
import argparse
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import sys
import tempfile

HEX = re.compile(r"[0-9a-f]{40}\Z")
class Hold(RuntimeError):
    pass

def need(ok, reason):
    if not ok:
        raise Hold(reason)

def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args])

def rev(root, ref):
    return git(root, "rev-parse", "--verify", ref).decode().strip()

def check_merge_identity(root, base, head, merge):
    need(all(HEX.fullmatch(x) for x in (base, head, merge)), "invalid commit identity")
    need(rev(root, "HEAD") == merge, "checkout head mismatch")
    # Read actual commit objects; no inferred parent from branch names.
    raw = git(root, "cat-file", "-p", merge).decode("utf-8")
    header = raw.split("\n\n", 1)[0]
    parents = [x.removeprefix("parent ") for x in header.splitlines() if x.startswith("parent ")]
    need(parents == [base, head], "test merge parents differ from event")
    need(rev(root, base+"^{commit}") == base and rev(root, head+"^{commit}") == head,
         "base/head objects unavailable")
    return rev(root, merge+"^{tree}")

def classify(root, base, head, merge):
    tree = check_merge_identity(root, base, head, merge)
    # This version admits ONLY additions of ordinary Lean files. Any existing
    # file modification, rename, deletion, mode change or mixed PR is a miss.
    raw = git(root, "diff", "--name-status", "--no-renames", "-z", base, merge, "--")
    fields = raw.split(b"\0")
    need(fields[-1:] == [b""] and len(fields) > 1 and (len(fields)-1)%2 == 0, "empty or malformed diff")
    paths=[]
    for status, p in zip(fields[:-1:2], fields[1:-1:2], strict=True):
        path=p.decode("utf-8")
        q=PurePosixPath(path)
        need(status==b"A" and path.startswith("formal/") and path.endswith(".lean")
             and all(x not in ("",".","..") for x in q.parts)
             and not q.is_absolute() and "\\" not in path, "non-additive Lean delta: "+path)
        row=git(root,"ls-tree",merge,"--",path).decode().rstrip("\n")
        meta,sep,name=row.partition("\t")
        need(sep and name==path and meta.startswith("100644 blob "), "unsafe added source: "+path)
        need(not git(root,"ls-tree",base,"--",path), "existing source: "+path)
        paths.append(path)
    need(len(paths)==len(set(paths)), "duplicate changed path")
    return tree,paths

def install_overlay(root, source, temporary):
    lake=root/".lake"
    need(not lake.is_symlink() and (not lake.exists() or lake.is_dir()), "unsafe Lake directory")
    lake.mkdir(exist_ok=True)
    build=lake/"build"
    need(not build.is_symlink() and (not build.exists() or build.is_dir()), "unsafe build directory")
    need(source.is_dir() and not source.is_symlink(), "missing verified overlay")
    old=temporary/"previous-build"
    need(not old.exists() and not old.is_symlink(), "backup exists")
    # Preserve existing project cache until the fully verified replacement is ready.
    if build.exists():
        build.rename(old)
    try:
        source.rename(build)
    except BaseException:
        if old.exists():
            old.rename(build)
        raise

def restore(root, base, head, merge, *, report):
    root=root.resolve()
    tree,paths=classify(root,base,head,merge)
    # The existing verifier code is unchanged between base and test merge,
    # as classify admits only newly added formal/*.lean files.
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    need(not git(root,"status","--porcelain","--untracked-files=all","--",*cache.PATHS),
         "dirty proof inputs before restore")
    with tempfile.TemporaryDirectory(prefix="kuuos-base-overlay-",dir=root.parent) as td:
        temp=Path(td); checkout=temp/"base"
        subprocess.run(["git","-C",str(root),"worktree","add","--detach",str(checkout),base],check=True)
        try:
            scope=cache.local_scope(checkout,base)
            evidence=cache.find_artifact(cache.api,scope,base)
            cache.restore(checkout,scope,evidence)
            need((checkout/".lake/build"/cache.SENTINEL).is_file(), "missing certified base root")
            need(cache.local_scope(checkout,base)==scope, "base scope drift")
            need(classify(root,base,head,merge)==(tree,paths), "PR tree or delta drift")
            need(not git(root,"status","--porcelain","--untracked-files=all","--",*cache.PATHS),
                 "dirty PR proof inputs")
            install_overlay(root,checkout/".lake/build",temp)
            need((root/".lake/build"/cache.SENTINEL).is_file(),"installed base sentinel missing")
            result={"status":"VERIFIED_BASE_OVERLAY_RESTORED","base":base,"head":head,"merge":merge,
                    "merge_tree":tree,"new_lean_paths":paths,"scope_digest":cache.digest(scope),
                    "evidence":evidence,"strict_lean_still_required":True,
                    "proof_authority":False,"ci_authority":False}
            report.write_text(json.dumps(result,sort_keys=True)+"\n")
            print("KUUOS_VERIFIED_BASE_OVERLAY_RESTORED",json.dumps(result,sort_keys=True),flush=True)
        finally:
            # Remove only the disposable detached worktree, not any branch.
            subprocess.run(["git","-C",str(root),"worktree","remove","--force",str(checkout)],check=True)
    need(classify(root,base,head,merge)==(tree,paths),"final PR identity drift")
    return result

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",required=True,type=Path)
    p.add_argument("--base",required=True);p.add_argument("--head",required=True)
    p.add_argument("--merge",required=True);p.add_argument("--report",required=True,type=Path)
    a=p.parse_args()
    # In a real pull_request job, the event's merge SHA must agree with
    # the checkout. Explicit sandbox mode instead supplies frozen PR refs.
    try:
        restore(a.root,a.base,a.head,a.merge,report=a.report)
    except (Hold,OSError,ValueError,KeyError,subprocess.SubprocessError) as exc:
        print("KUUOS_VERIFIED_BASE_OVERLAY_MISS",type(exc).__name__,str(exc)[:400],flush=True)
        return 1
    return 0

if __name__=="__main__":
    raise SystemExit(main())
