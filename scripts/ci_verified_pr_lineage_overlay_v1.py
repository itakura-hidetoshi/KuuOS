#!/usr/bin/env python3
"""Bounded prior-canonical-scope transport for exact same-repository PRs.

This is a fallback *cache* route. Every first-parent hop must either have
exactly equal canonical proof scope, or add only ordinary formal Lean
files. Mixed Lean/control changes are rejected. The original canonical
artifact admission, required Strict Lean, and receipts are not changed.
"""
from __future__ import annotations
import argparse
from functools import lru_cache
import json
from pathlib import Path
import subprocess
import sys
import tempfile

sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from scripts import ci_verified_additive_lineage_overlay_v1 as lineage
from scripts import ci_verified_lean_project_cache_v1 as cache
from scripts import ci_verified_pr_base_overlay_v1 as base_overlay

need,git,rev=lineage.need,lineage.git,lineage.rev
MAX_HOPS=24

def scope_at(root,commit):
    need(rev(root,commit+"^{commit}")==commit,"commit identity")
    need(not git(root,"ls-tree",commit,"--","lakefile.lean"),"alternate Lake configuration")
    entries={}
    for path in cache.PATHS:
        row=git(root,"ls-tree",commit,"--",path).decode().rstrip("\n")
        meta,sep,name=row.partition("\t")
        need(sep and name==path and "\n" not in row,"incomplete scope: "+path)
        entries[path]=tuple(meta.split())
    return cache.make_scope(entries)

def classify_hop(root,older,newer,scope_reader=scope_at):
    before=scope_reader(root,older)
    after=scope_reader(root,newer)
    if before==after:
        # The existing cache authority already regards these exact scope
        # identities as equivalent. No Lean input or publisher is changed.
        return {"base":older,"tip":newer,"kind":"EXACT_SCOPE_EQUAL",
                "new_lean_paths":[],"scope_before":cache.digest(before),
                "scope_after":cache.digest(after),"tree":rev(root,newer+"^{tree}")}
    unchanged_before={k:v for k,v in before["entries"].items() if k!="formal"}
    unchanged_after={k:v for k,v in after["entries"].items() if k!="formal"}
    need(unchanged_before==unchanged_after,"non-formal scope change")
    need({k:v for k,v in before.items() if k!="entries"}==
         {k:v for k,v in after.items() if k!="entries"},"scope metadata change")
    changed=lineage.additions(root,older,newer)
    return {"base":older,"tip":newer,"kind":"STRICT_ADDITIVE_LEAN",
            "new_lean_paths":changed,"scope_before":cache.digest(before),
            "scope_after":cache.digest(after),"tree":rev(root,newer+"^{tree}")}

def chain_between(root,anchor,tip,scope_reader=scope_at):
    need(lineage.HEX.fullmatch(anchor) and lineage.HEX.fullmatch(tip) and anchor!=tip,
         "invalid anchor/tip")
    hops=[];current=tip;seen=set()
    while current!=anchor:
        need(len(hops)<MAX_HOPS and current not in seen,"bounded first-parent chain exhausted")
        seen.add(current);pp=lineage.parents(root,current)
        for p in pp:need(rev(root,p+"^{commit}")==p,"missing parent object")
        hop=classify_hop(root,pp[0],current,scope_reader);hop["parents"]=pp
        hops.append(hop);current=pp[0]
    hops.reverse()
    paths=[p for h in hops for p in h["new_lean_paths"]]
    need(len(paths)==len(set(paths)),"duplicate inherited source")
    # Aggregate formal delta must match each admitted additive hop.
    # Scope-equal operational hops contribute zero proof-source changes.
    raw=git(root,"diff","--name-status","--no-renames","-z",anchor,tip,"--","formal").split(b"\0")
    need(raw[-1:]==[b""] and (len(raw)-1)%2==0,"invalid aggregate formal delta")
    actual=[]
    for status,p in zip(raw[:-1:2],raw[1:-1:2],strict=True):
        need(status==b"A","non-additive aggregate proof source")
        actual.append(p.decode("utf-8"))
    need(len(actual)==len(set(actual)) and set(actual)==set(paths),"aggregate lineage mismatch")
    return hops

def choose(root,base,head,merge):
    tree=base_overlay.check_merge_identity(root,base,head,merge)
    receiving_scope=cache.local_scope(root,merge)
    need(scope_at(root,merge)==receiving_scope,"receiving proof scope drift")
    # The anchor is always on the observed PR BASE first-parent lineage.
    # Never seek a cache produced by the PR head or test merge.
    # Memoize immutable objects only during discovery, never across restore.
    read_scope=lru_cache(maxsize=MAX_HOPS+1)(scope_at)
    current=base;misses=[]
    for _ in range(MAX_HOPS):
        newer=merge if not misses else misses[-1]["anchor"]
        need(lineage.parents(root,newer)[0]==current,"not first parent")
        classify_hop(root,current,newer,read_scope)
        scope=read_scope(root,current)
        try:
            # A negative lookup can only skip a cache. Hits still require full admission.
            if len(misses)>=4 and cache.api("actions/artifacts?per_page=1&name="+
                                           cache.PREFIX+cache.digest(scope))["total_count"]==0:
                raise cache.Miss("absent artifact")
            evidence=cache.find_artifact(cache.api,scope,current)
        except (cache.Miss,OSError,ValueError,KeyError) as exc:
            misses.append({"anchor":current,"reason":type(exc).__name__})
        else:
            chain=chain_between(root,current,merge,read_scope)
            return tree,receiving_scope,current,chain,scope,evidence,misses
        if len(misses)>=MAX_HOPS:break
        pp=lineage.parents(root,current)
        current=pp[0]
    raise lineage.Hold("no admissible certified anchor within bounded lineage")

def restore(root,base,head,merge,report):
    root=root.resolve()
    tree,receiver,anchor,chain,scope,evidence,misses=choose(root,base,head,merge)
    need(not git(root,"status","--porcelain","--untracked-files=all","--",*cache.PATHS),
         "dirty receiving proof inputs")
    with tempfile.TemporaryDirectory(prefix="kuuos-pr-lineage-",dir=root.parent) as td:
        temp=Path(td);checkout=temp/"anchor"
        subprocess.run(["git","-C",str(root),"worktree","add","--detach",str(checkout),anchor],check=True)
        try:
            need(cache.local_scope(checkout,anchor)==scope,"anchor local/remote scope mismatch")
            cache.restore(checkout,scope,evidence)
            build=checkout/".lake/build"
            need((build/cache.SENTINEL).is_file(),"missing canonical sentinel")
            need(cache.local_scope(checkout,anchor)==scope,"anchor scope drift")
            need(base_overlay.check_merge_identity(root,base,head,merge)==tree,"merge identity drift")
            need(chain_between(root,anchor,merge)==chain and
                 cache.local_scope(root,merge)==receiver,"receiver lineage/scope drift")
            paths=[p for h in chain for p in h["new_lean_paths"]]
            lineage.reject_stale_new_artifacts(build,paths)
            base_overlay.install_overlay(root,build,temp)
            need((root/".lake/build"/cache.SENTINEL).is_file(),"installed sentinel missing")
            result={"status":"VERIFIED_PR_LINEAGE_OVERLAY_RESTORED","base":base,"head":head,
                    "merge":merge,"merge_tree":tree,"anchor":anchor,"chain":chain,
                    "evidence":evidence,"misses":misses,"strict_lean_still_required":True,
                    "proof_authority":False,"ci_authority":False}
            report.write_text(json.dumps(result,sort_keys=True)+"\n")
            print("KUUOS_VERIFIED_PR_LINEAGE_OVERLAY_RESTORED",
                  json.dumps(result,sort_keys=True),flush=True)
        finally:
            subprocess.run(["git","-C",str(root),"worktree","remove","--force",str(checkout)],check=True)
    need(base_overlay.check_merge_identity(root,base,head,merge)==tree and
         chain_between(root,anchor,merge)==chain,"final lineage drift")
    return result

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",required=True,type=Path)
    p.add_argument("--base",required=True);p.add_argument("--head",required=True)
    p.add_argument("--merge",required=True);p.add_argument("--report",required=True,type=Path)
    a=p.parse_args()
    try:
        restore(a.root,a.base,a.head,a.merge,a.report)
    except (lineage.Hold,base_overlay.Hold,OSError,ValueError,KeyError,subprocess.SubprocessError) as exc:
        print("KUUOS_VERIFIED_PR_LINEAGE_OVERLAY_MISS",type(exc).__name__,str(exc)[:300],flush=True)
        return 1
    return 0

if __name__=="__main__":
    raise SystemExit(main())
