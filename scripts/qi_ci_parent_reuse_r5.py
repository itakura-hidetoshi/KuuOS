#!/usr/bin/env python3
"""Cross-run reuse of exact R4B archived v6.50 evidence; no new Lean certification.
Uses only draft release assets for original bytes, never the expiring Actions archives.
"""
import argparse
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import time
import zipfile

REPO = "itakura-hidetoshi/KuuOS"
ARCHIVE_HEAD = "cea381a54db25dbccee7d1ed61dfac30cbae7b11"
ARCHIVE_RUN = 48052025895
INVENTORY = "ec2cff2fcdd797b93708ddcf6a39b2d39ee67205939db7d6db44bba1cda23910"
REGISTRY_BLOB = "afeb91d3c9c1fd106683dee5e5876c2a8af9ec61"
R1_BLOB = "6a759172d1f03f8a2687456af226cf2d5b7ca10c"
REG = Path("research/qi-ci/r5/archive-registry.json")
INV = Path("research/qi-ci/r4/inventory.json")
R1 = Path("research/qi-ci/r5/r1_original.py")
SOURCE = Path("formal/KUOS/Architecture/QiC60SharedEdgeNonStrictBicategoryV6_50.lean")
PICKS = {16156732728, 16156846555, 16157814080}
MAX_CHUNK = 256 * 1024 * 1024

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)

def sha(b):
    return hashlib.sha256(b).hexdigest()

def blob(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def digest(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def canonical(x):
    return json.dumps(x, sort_keys=True, separators=(",", ":")).encode()

def parse(b):
    def unique(pairs):
        d = {}
        for k,v in pairs:
            need(k not in d, "DUPLICATE_JSON")
            d[k] = v
        return d
    return json.loads(b, object_pairs_hook=unique)

def save(p,x):
    with p.open("xb") as f:
        f.write(canonical(x))

def gh(path):
    return parse(subprocess.check_output(["gh","api","--method","GET",path]))

def binary(asset, dst):
    need(type(asset["id"]) is int and asset["bytes"] > 0 and re.fullmatch("[0-9a-f]{64}",asset["sha256"]), "ASSET_PIN")
    with dst.open("xb") as f:
        subprocess.run(["gh","api","--method","GET","-H","Accept: application/octet-stream",
                        "repos/"+REPO+"/releases/assets/"+str(asset["id"])],stdout=f,check=True)
    need(dst.stat().st_size == asset["bytes"] and digest(dst)==asset["sha256"],"ASSET_BYTES")

def assetrow(a):
    need(a["state"]=="uploaded" and a["digest"].startswith("sha256:"),"ASSET_STATE")
    return dict(id=a["id"],name=a["name"],bytes=a["size"],sha256=a["digest"][7:])

def zipcheck(z):
    names=z.namelist()
    need(len(names)==len(set(names)) and z.testzip() is None,"ZIP_CRC")

def local():
    need(blob(REG.read_bytes())==REGISTRY_BLOB and blob(R1.read_bytes())==R1_BLOB and sha(INV.read_bytes())==INVENTORY,"LOCAL_FIXED")
    reg=parse(REG.read_bytes())
    inv=parse(INV.read_bytes())["entries"]
    need(reg["repository"]==REPO and reg["source_head"]==ARCHIVE_HEAD and reg["source_run"]==ARCHIVE_RUN and reg["source_attempt"]==1
         and reg["inventory_sha256"]==INVENTORY and reg["immutable_storage_verified"] is False
         and reg["lean_certification"] is False and reg["merge_authority"] is False,"REGISTRY_SCOPE")
    need(len(inv)==28 and len({r["artifact_id"] for r in inv})==28 and sum(r["bytes"] for r in inv)==18353894042,"INVENTORY_SCOPE")
    return reg,inv

def verify_manifest(m,s,inv):
    rr=s["restore_receipt"]
    ar=s["archive_receipt"]
    need(m["format"]=="qi-restricted-draft-archive-r4/v1" and m["inventory_sha256"]==INVENTORY and m["release_id"]==s["release_id"]
         and m["stage"]==s["stage"] and m["context"]==ar["context"] and m["context"]==rr["archive_context"]
         and m["public_release"] is False and m["lean_certification"] is False and m["merge_authority"] is False,"MANIFEST_SCOPE")
    need(m["context"]["head"]==ARCHIVE_HEAD and m["context"]["run"]==str(ARCHIVE_RUN) and m["context"]["attempt"]=="1"
         and rr["restore_context"]["runner"]!=m["context"]["runner"] and rr["original_artifacts_used_for_restore"] is False
         and rr["remote_draft_restore_verified"] is True and rr["immutable_storage_verified"] is False,"RESTORE_PROVENANCE")
    index={r["artifact_id"]:r for r in inv}
    expected=[dict((k,v) for k,v in row.items() if k not in ("crc","zip_entries")) for row in rr["verified"]]
    need([r["source"] for r in m["records"]]==expected and all(index[r["artifact_id"]]==r for r in expected),"SOURCE_ROWS")
    aset={a["id"]:a for a in s["assets"]}
    used={ar["manifest"]["id"]}
    need(aset[ar["manifest"]["id"]]==ar["manifest"],"MANIFEST_ASSET")
    for rec,ver in zip(m["records"],rr["verified"]):
        need(ver["crc"]=="PASS" and rec["zip_entries"]==ver["zip_entries"] and rec["chunks"] and sum(c["bytes"] for c in rec["chunks"])==rec["source"]["bytes"],"COVERAGE")
        for c in rec["chunks"]:
            need(c==aset[c["id"]] and 0<c["bytes"]<=MAX_CHUNK and c["name"]=="sha256-"+c["sha256"]+".part","CHUNK_BINDING")
            used.add(c["id"])
    need(used==set(aset) and len(used)==ar["unique_chunks"]+1,"EXACT_ASSET_SET")
    return m["records"]

def restore_record(rec,dst,dir):
    with dst.open("xb") as f:
        for c in rec["chunks"]:
            p=dir/c["name"]
            binary(c,p)
            with p.open("rb") as g:
                shutil.copyfileobj(g,f,1024*1024)
            p.unlink()
    source=rec["source"]
    need(dst.stat().st_size==source["bytes"] and digest(dst)==source["sha256"],"ORIGINAL_BYTES")
    with zipfile.ZipFile(dst) as z:
        zipcheck(z)
        need(len(z.namelist())==rec["zip_entries"],"ORIGINAL_ENTRIES")

def r1_module():
    spec=importlib.util.spec_from_file_location("qi_r1",R1)
    r=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(r)
    return r

def parent_audit(paths,out):
    r1=r1_module()
    with zipfile.ZipFile(paths[16156732728]) as p,zipfile.ZipFile(paths[16156846555]) as f,zipfile.ZipFile(paths[16157814080]) as a:
        for z in (p,f,a):
            zipcheck(z)
        r=parse(p.read("independent.json"))
        need(r["status"]=="QI_V650_R2_INDEPENDENT_LEAN_GREEN" and r["run_id"]==r1.RUN and r["head"]==r1.HEAD and r["tree"]==r1.TREE
             and r["canonical_head"]==r1.BASE and r["candidate_head"]==r1.CANDIDATE and r["source_blob"]==r1.BLOB
             and r["source_sha256"]==r1.SOURCE and r["sandbox_artifact_id"]==r1.SANDBOX[0]
             and r["sandbox_artifact_sha256"]==r1.SANDBOX[2] and r["merge_authority"] is False,"PARENT_RECEIPT")
        a1=parse(a.read("audit-receipt.json"))
        expected=parse(p.read("sandbox-nested-audit.json"))
        need(a1["status"]=="QI_CI_LIGHTWEIGHT_AUDIT_R1_GREEN" and a1["source_run"]==r1.RUN and a1["source_head"]==r1.HEAD
             and a1["legacy_path_rows"]==595 and a1["unique_content"]==23 and a1["fixed_byte_comparisons"]==15 and a1["structured_mcp_comparisons"]==6
             and parse(a.read("nested-paths.json"))==expected,"R1_RECEIPT")
        original=p.read("sandbox-original.zip")
        need(len(original)==r1.SANDBOX[1] and sha(original)==r1.SANDBOX[2],"SANDBOX_BYTES")
        with zipfile.ZipFile(io.BytesIO(original)) as old:
            zipcheck(old)
            for n in r1.FIXED:
                r1.equal_member(old,f,n)
            for n in r1.MCP:
                need(r1.structured(old.read(n))==r1.structured(f.read(n)),"MCP:"+n)
            src=f.read("candidate-source.lean")
            need(src==SOURCE.read_bytes() and sha(src)==r1.SOURCE and blob(src)==r1.BLOB,"CANONICAL_SOURCE")
            need(sha(f.read("module/candidate.olean"))==r["fresh_direct_olean"] and sha(p.read("fresh-import.olean"))==r["fresh_import_olean"],"OLEAN")
            scanner=r1.Scan()
            t=time.monotonic()
            x=scanner.archive(old)
            y=scanner.archive(f)
            elapsed=time.monotonic()-t
            need(x==expected==y and len(x)==595 and scanner.stats["crc_checks"]==23 and len(scanner.cache)==23,"ALL_PATHS")
        save(out/"nested-paths.json",x)
        # Preserve archived dependency snapshots without claiming the live environment matches.
        for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","external-mathlib-closure.json","module/declaration-observations.json"):
            dest=out/("parent-"+n.replace("/","-"))
            with dest.open("xb") as g:
                g.write(f.read(n))
        return dict(paths=595,unique_crc=23,fixed_members=len(r1.FIXED),structured_mcp=len(r1.MCP),scan_seconds=elapsed,
                    direct_olean=r["fresh_direct_olean"],import_olean=r["fresh_import_olean"],source_sha256=r1.SOURCE,source_blob=r1.BLOB)

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--out",type=Path,required=True)
    a=p.parse_args()
    a.out.mkdir(parents=True,exist_ok=False)
    start=time.monotonic()
    reg,inv=local()
    head=os.environ["GITHUB_SHA"]
    run=int(os.environ["GITHUB_RUN_ID"])
    need(os.environ["GITHUB_REPOSITORY"]==REPO and run!=ARCHIVE_RUN and subprocess.check_output(["git","rev-parse","HEAD"],text=True).strip()==head,"NEW_RUN")
    selected={}
    records=[]
    with tempfile.TemporaryDirectory(dir=os.environ["RUNNER_TEMP"]) as d:
        tmp=Path(d)
        for s in reg["stages"]:
            ident=s["release_id"]
            release=gh("repos/"+REPO+"/releases/"+str(ident))
            need(release["draft"] is True and release["tag_name"]==s["tag"] and release["target_commitish"]==ARCHIVE_HEAD,"RELEASE_BINDING")
            assets=gh("repos/"+REPO+"/releases/"+str(ident)+"/assets?per_page=100&page=1")
            need(len(assets)<100 and sorted(map(assetrow,assets),key=lambda x:x["id"])==s["assets"],"REMOTE_ASSET_SET")
            dst=tmp/("manifest-"+s["stage"]+".json")
            binary(s["archive_receipt"]["manifest"],dst)
            m=parse(dst.read_bytes())
            rows=verify_manifest(m,s,inv)
            records+=rows
            for rec in rows:
                aid=rec["source"]["artifact_id"]
                if aid in PICKS:
                    need(aid not in selected,"DUPLICATE_ORIGINAL")
                    path=tmp/(str(aid)+".zip")
                    restore_record(rec,path,tmp)
                    selected[aid]=path
        ids=[r["source"]["artifact_id"] for r in records]
        need(len(ids)==28 and len(set(ids))==28 and set(ids)=={r["artifact_id"] for r in inv} and set(selected)==PICKS,"GLOBAL_COVERAGE")
        audit=parent_audit(selected,a.out)
        receipt=dict(status="QI_R5_CROSS_RUN_PARENT_AUDIT_GREEN",head=head,run=run,attempt=os.environ["GITHUB_RUN_ATTEMPT"],
                     archive_head=ARCHIVE_HEAD,archive_run=ARCHIVE_RUN,registry_blob=REGISTRY_BLOB,inventory_sha256=INVENTORY,
                     remote_metadata_coverage=28,remote_asset_count=79,actual_originals_restored=sorted(selected),
                     restored_bytes=sum(p.stat().st_size for p in selected.values()),original_actions_archives_used=False,
                     parent_audit=audit,seconds=time.monotonic()-start,immutable_storage_verified=False,
                     live_dependency_match_verified=False,lean_certification=False,merge_authority=False)
        save(a.out/"receipt.json",receipt)
        print(canonical(receipt).decode(),flush=True)

if __name__=="__main__":
    main()
