#!/usr/bin/env python3
"""Bounded additive first-parent dependency cache inheritance, pilot only.

The existing canonical cache validator authenticates an exact older base.
Every intervening committed tree delta must be ordinary new formal Lean
files only; no existing path, mode, pin, workflow or verifier may change.
The receiver's own unchanged Strict Lean command still has to run.
"""
from __future__ import annotations
import argparse
import json
from pathlib import Path, PurePosixPath
import re
import subprocess
import sys
import tempfile

HEX = re.compile(r"[0-9a-f]{40}\Z")
class Hold(RuntimeError):
    pass

def need(ok, why):
    if not ok:
        raise Hold(why)

def git(root,*args):
    return subprocess.check_output(["git","-C",str(root),*args])

def rev(root, ref):
    return git(root,"rev-parse","--verify",ref).decode().strip()

def parents(root, commit):
    need(HEX.fullmatch(commit),"invalid commit")
    header=git(root,"cat-file","-p",commit).decode("utf-8").split("\n\n",1)[0]
    out=[l.removeprefix("parent ") for l in header.splitlines() if l.startswith("parent ")]
    need(len(out) in (1,2) and len(set(out))==len(out) and all(HEX.fullmatch(x) for x in out),
         "invalid additive lineage parents")
    return out

def additions(root, base, tip):
    raw=git(root,"diff","--name-status","--no-renames","-z",base,tip,"--").split(b"\0")
    need(raw[-1:]==[b""] and len(raw)>1 and (len(raw)-1)%2==0,"empty or malformed delta")
    paths=[]
    for status, encoded in zip(raw[:-1:2],raw[1:-1:2],strict=True):
        p=encoded.decode("utf-8")
        q=PurePosixPath(p)
        need(status==b"A" and p.startswith("formal/") and p.endswith(".lean")
             and not q.is_absolute() and "\\" not in p
             and all(x not in ("",".","..") for x in q.parts),"non-additive delta: "+p)
        row=git(root,"ls-tree",tip,"--",p).decode().rstrip("\n")
        meta,sep,name=row.partition("\t")
        need(sep and name==p and meta.startswith("100644 blob "), "nonregular added source: "+p)
        need(not git(root,"ls-tree",base,"--",p),"existing source: "+p)
        paths.append(p)
    need(len(set(paths))==len(paths),"duplicate paths")
    return paths

def lineage(root, anchor, tip, max_hops):
    need(HEX.fullmatch(anchor) and HEX.fullmatch(tip) and anchor!=tip,"invalid anchor/tip")
    need(type(max_hops) is int and 1<=max_hops<=4,"bounded hops required")
    need(rev(root,"HEAD")==tip and rev(root,anchor+"^{commit}")==anchor,"checkout identity")
    chain=[];seen=set();current=tip
    while current!=anchor:
        need(len(chain)<max_hops and current not in seen,"anchor outside bounded first-parent chain")
        seen.add(current)
        pp=parents(root,current)
        for p in pp:
            need(rev(root,p+"^{commit}")==p,"parent object unavailable")
        changed=additions(root,pp[0],current)
        chain.append({"base":pp[0],"tip":current,"parents":pp,
                      "tree":rev(root,current+"^{tree}"),"new_lean_paths":changed})
        current=pp[0]
    chain.reverse()
    paths=[p for hop in chain for p in hop["new_lean_paths"]]
    need(len(paths)==len(set(paths)) and set(paths)==set(additions(root,anchor,tip)),
         "aggregate additive delta differs from per-hop inventory")
    return chain

def reject_stale_new_artifacts(build, paths):
    for path in paths:
        module=PurePosixPath(path).relative_to("formal").with_suffix("")
        for prefix in ("lib/lean","ir"):
            stem=build/prefix/Path(*module.parts)
            need(not list(stem.parent.glob(stem.name+".*")), "anchor cache contains a future module: "+path)

def restore(root, anchor, tip, max_hops, report):
    root=root.resolve()
    chain=lineage(root,anchor,tip,max_hops)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    from scripts.ci_verified_pr_base_overlay_v1 import install_overlay
    need(not git(root,"status","--porcelain","--untracked-files=all","--",*cache.PATHS),
         "dirty receiver proof inputs")
    # The per-hop + aggregate all-file checks also bind the verifier/publisher
    # code to the anchor, without changing the canonical scope definition.
    with tempfile.TemporaryDirectory(prefix="kuuos-lineage-overlay-",dir=root.parent) as td:
        temp=Path(td);checkout=temp/"anchor"
        subprocess.run(["git","-C",str(root),"worktree","add","--detach",str(checkout),anchor],check=True)
        try:
            scope=cache.local_scope(checkout,anchor)
            evidence=cache.find_artifact(cache.api,scope,anchor)
            cache.restore(checkout,scope,evidence)
            build=checkout/".lake/build"
            need((build/cache.SENTINEL).is_file(),"missing anchor sentinel")
            need(cache.local_scope(checkout,anchor)==scope,"anchor scope drift")
            need(lineage(root,anchor,tip,max_hops)==chain,"lineage drift")
            need(not git(root,"status","--porcelain","--untracked-files=all","--",*cache.PATHS),
                 "dirty receiver proof inputs")
            paths=[p for h in chain for p in h["new_lean_paths"]]
            reject_stale_new_artifacts(build,paths)
            install_overlay(root,build,temp)
            need((root/".lake/build"/cache.SENTINEL).is_file(),"missing installed sentinel")
            result={"status":"VERIFIED_ADDITIVE_LINEAGE_OVERLAY_RESTORED",
                    "anchor":anchor,"tip":tip,"tip_tree":rev(root,tip+"^{tree}"),
                    "chain":chain,"evidence":evidence,"strict_lean_still_required":True,
                    "proof_authority":False,"ci_authority":False}
            report.write_text(json.dumps(result,sort_keys=True)+"\n")
            print("KUUOS_VERIFIED_ADDITIVE_LINEAGE_OVERLAY_RESTORED",
                  json.dumps(result,sort_keys=True),flush=True)
        finally:
            subprocess.run(["git","-C",str(root),"worktree","remove","--force",str(checkout)],check=True)
    need(lineage(root,anchor,tip,max_hops)==chain,"final lineage drift")
    return result

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",required=True,type=Path)
    p.add_argument("--anchor",required=True);p.add_argument("--tip",required=True)
    p.add_argument("--max-hops",type=int,default=2)
    p.add_argument("--report",required=True,type=Path)
    a=p.parse_args()
    try:
        restore(a.root,a.anchor,a.tip,a.max_hops,a.report)
    except (Hold,OSError,ValueError,KeyError,subprocess.SubprocessError) as e:
        print("KUUOS_VERIFIED_ADDITIVE_LINEAGE_MISS",type(e).__name__,str(e)[:300],flush=True)
        return 1
    return 0

if __name__=="__main__":
    raise SystemExit(main())
