#!/usr/bin/env python3
"""Research-only equivalence audit: deduplicate CRC by content, not provenance.
No Lean certification, merge authority, persistent cache, or archive deletion.
"""
import argparse
from collections import Counter
import hashlib
import io
import json
import os
from pathlib import Path
import time
import warnings
import zipfile

RUN, JOB = 48026256151, 147339542012
HEAD = "4e8ef6f43c6ec71ca7f9d9a5929943fb25d6d833"
TREE = "fdef5603ded24aa7ffa7d4313119f1136ec68f0d"
BASE = "58d5210b3f70e9b97f978aec1600d013f3ac3281"
CANDIDATE = "b441e24ec4f64b4749c29f1e189fc309feed06e9"
PROOF = (16156732728, 335882731, "8135c00f0397edd379fb337d765c5b7c320c76afa7616a83b3fa78d173bf22e8")
FRESH = (16156846555, 335732705, "c5bd222a9e3488869991ae78638daee2902337d27295adc25a5abef74670e14d")
SANDBOX = (16150037414, 335731450, "ddd526e2e2f2e35202ac7991478703efe79b0796d12a490b2558bc04aad08cc9")
SOURCE = "8527e62985c65dc577f70aa1504c06d0a040ea5e75b8e5e9395ec2d655a24b8a"
BLOB = "3046363ee10397157b80d640cfb2fcb3c54d3c9a"
FIXED = ("candidate-source.lean", "ParseImports.lean", "inventory.json",
         "inputs-before.json", "inputs-after-direct.json", "inputs-after-mcp.json",
         "external-mathlib-closure.json", "module/declaration-observations.json",
         "v649-source-before-switch.lean", "parent-independent-original.json",
         "canonical-switch.json", "r1-replay.json", "parent-proof.zip",
         "parent-fresh.zip", "r1-failure.zip")
MCP = ("module/mcp-diagnostics-full.json",) + tuple(
    f"module/mcp-verify-{i:02d}.json" for i in range(5))
MAX_DEPTH = 16

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)

def sha(data):
    return hashlib.sha256(data).hexdigest()

def check_zip(z, path):
    names = z.namelist()
    need(len(names) == len(set(names)), "DUPLICATE:" + path)
    need(z.testzip() is None, "CRC:" + path)
    return names

def row(path, size, digest, entries):
    return dict(path=path, bytes=size, sha256=digest, entries=entries)

class Scan:
    def __init__(self):
        self.cache = {}
        self.stats = Counter()

    def scan(self, data, path, depth=0):
        need(depth <= MAX_DEPTH, "DEPTH:" + path)
        digest = sha(data)
        key = (digest, len(data))
        self.stats["digest_bytes"] += len(data)
        if key in self.cache:
            self.stats["hits"] += 1
            rel = self.cache[key]
        else:
            self.stats["crc_checks"] += 1
            self.stats["crc_archive_bytes"] += len(data)
            with zipfile.ZipFile(io.BytesIO(data)) as z:
                names = check_zip(z, path)
                rel = [(0, "", len(data), digest, len(names))]
                for n in sorted(names):
                    if n.endswith(".zip"):
                        child = self.scan(z.read(n), n, depth + 1)
                        rel.extend((d+1, "/" + r, b, h, e) for d,r,b,h,e in child)
            self.cache[key] = rel
        need(all(depth+d <= MAX_DEPTH for d,_,_,_,_ in rel), "CACHED_DEPTH:" + path)
        return [(d, path+r, b, h, e) for d,r,b,h,e in rel]

    def archive(self, z):
        rows = []
        for n in sorted(z.namelist()):
            if n.endswith(".zip"):
                rows.extend(row(r,b,h,e) for _,r,b,h,e in self.scan(z.read(n),n))
        return rows

def legacy(data, path, depth=0):
    need(depth <= MAX_DEPTH, "DEPTH:" + path)
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        names = check_zip(z, path)
        rows = [row(path, len(data), sha(data), len(names))]
        for n in sorted(names):
            if n.endswith(".zip"):
                rows.extend(legacy(z.read(n), path+"/"+n, depth+1))
    return rows

def make_zip(items):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", compression=zipfile.ZIP_STORED) as z:
        for n,d in items:
            z.writestr(n,d)
    return buf.getvalue()

def reject(fn):
    try:
        fn()
    except (RuntimeError, zipfile.BadZipFile, EOFError):
        return
    raise RuntimeError("NEGATIVE_TEST_ACCEPTED")

def self_test():
    leaf = make_zip([("data", b"fixed-unique-content")])
    mid = make_zip([("x.zip",leaf),("y.zip",leaf)])
    root = make_zip([("a.zip",mid),("b.zip",mid)])
    s = Scan()
    rows = [row(r,b,h,e) for _,r,b,h,e in s.scan(root,"root")]
    need(rows == legacy(root,"root") and len(rows)==7 and
         s.stats["crc_checks"]==3, "SYNTHETIC_EQUIVALENCE")
    reject(lambda: s.scan(root,"too-deep",MAX_DEPTH))
    with warnings.catch_warnings():
        warnings.simplefilter("ignore", UserWarning)
        dup = make_zip([("dup",b"a"),("dup",b"b")])
    reject(lambda: Scan().scan(dup,"duplicate"))
    bad = leaf.replace(b"fixed-unique-content",b"fixed-unique-contenX",1)
    need(bad != leaf, "CORRUPTION_TEST_SETUP")
    reject(lambda: Scan().scan(bad,"corrupt"))
    reject(lambda: Scan().scan(b"not a zip","invalid"))
    return 5

def structured(data):
    r = json.loads(data)["result"]
    need(r["isError"] is False, "MCP_ERROR")
    value = r["structuredContent"]
    if set(value)=={"result"}:
        value = value["result"]
    t = [x["text"] for x in r["content"] if x["type"]=="text"]
    need(len(t)==1 and json.loads(t[0])==value, "MCP_SHAPES")
    return value

def load(path):
    return json.loads(path.read_text(encoding="utf-8"))

def check_pin(path, meta, pin, name):
    aid,size,digest = pin
    m = load(meta)
    need(m["id"]==aid and m["name"]==name and m["size_in_bytes"]==size
         and m["digest"]=="sha256:"+digest and m["expired"] is False
         and m["workflow_run"]["id"]==RUN and m["workflow_run"]["head_sha"]==HEAD,
         "ARTIFACT_METADATA:"+str(aid))
    need(isinstance(m.get("expires_at"),str), "EXPIRY_MISSING")
    need(path.stat().st_size==size, "ARTIFACT_SIZE")
    with path.open("rb") as f:
        need(hashlib.file_digest(f,"sha256").hexdigest()==digest, "ARTIFACT_DIGEST")
    return dict(id=aid,size=size,sha256=digest,expires_at=m["expires_at"],run=RUN,head=HEAD)

def equal_member(a,b,n):
    with a.open(n) as x,b.open(n) as y:
        while True:
            block=x.read(1024*1024)
            need(block==y.read(1024*1024),"FIXED_MEMBER:"+n)
            if not block:
                return

def save(path,value):
    with path.open("x",encoding="utf-8") as f:
        json.dump(value,f,sort_keys=True,separators=(",",":"))
        f.write("\n")

def main():
    ap=argparse.ArgumentParser()
    for n in ("proof","fresh","proof-meta","fresh-meta","run-meta","job-meta","out"):
        ap.add_argument("--"+n,type=Path,required=True)
    a=ap.parse_args()
    start=time.monotonic()
    tests=self_test()
    run,job=load(a.run_meta),load(a.job_meta)
    need(run["id"]==RUN and run["head_sha"]==HEAD and run["run_attempt"]==1
         and run["status"]=="completed" and run["conclusion"]=="success","RUN_BINDING")
    need(job["id"]==JOB and job["run_id"]==RUN and job["status"]=="completed"
         and job["conclusion"]=="success","JOB_BINDING")
    refs=[check_pin(a.proof,a.proof_meta,PROOF,"qi-v650-r2-independent-proof-48026256151-1"),
          check_pin(a.fresh,a.fresh_meta,FRESH,"qi-v650-r2-independent-fresh-48026256151-1")]
    with zipfile.ZipFile(a.proof) as p,zipfile.ZipFile(a.fresh) as f:
        check_zip(p,"proof")
        check_zip(f,"fresh")
        r=json.loads(p.read("independent.json"))
        need(r["status"]=="QI_V650_R2_INDEPENDENT_LEAN_GREEN"
             and r["run_id"]==RUN and r["head"]==HEAD and r["tree"]==TREE
             and r["canonical_head"]==BASE and r["candidate_head"]==CANDIDATE
             and r["source_blob"]==BLOB and r["source_sha256"]==SOURCE
             and r["sandbox_artifact_id"]==SANDBOX[0]
             and r["sandbox_artifact_sha256"]==SANDBOX[2]
             and r["merge_authority"] is False,"RECEIPT_BINDING")
        expected=json.loads(p.read("sandbox-nested-audit.json"))
        original=p.read("sandbox-original.zip")
        need(len(original)==SANDBOX[1] and sha(original)==SANDBOX[2],"SANDBOX_ORIGINAL")
        with zipfile.ZipFile(io.BytesIO(original)) as old:
            check_zip(old,"sandbox")
            for n in FIXED:
                equal_member(old,f,n)
            for n in MCP:
                need(structured(old.read(n))==structured(f.read(n)),"MCP_COMPARE:"+n)
            src=f.read("candidate-source.lean")
            need(sha(src)==SOURCE and
                 hashlib.sha1(b"blob "+str(len(src)).encode()+b"\0"+src).hexdigest()==BLOB,
                 "SOURCE_BINDING")
            need(sha(f.read("module/candidate.olean"))==r["fresh_direct_olean"]
                 and sha(p.read("fresh-import.olean"))==r["fresh_import_olean"],"OLEAN_BYTES")
            scanner=Scan()
            t=time.monotonic()
            rows=scanner.archive(old)
            need(rows==expected and len(rows)==595,"LEGACY_ROWS")
            again=scanner.archive(f)
            need(again==expected,"FRESH_ROWS")
            seconds=time.monotonic()-t
    unique={(r["sha256"],r["bytes"]) for r in rows}
    need(len(unique)==23 and scanner.stats["crc_checks"]==23
         and set(scanner.cache)==unique,"UNIQUE_COVERAGE")
    a.out.mkdir(parents=True,exist_ok=False)
    save(a.out/"nested-paths.json",rows)
    receipt=dict(status="QI_CI_LIGHTWEIGHT_AUDIT_R1_GREEN",
                 purpose="AUDIT_OPTIMIZATION_ONLY",source_run=RUN,source_job=JOB,
                 source_head=HEAD,source_tree=TREE,source_blob=BLOB,
                 original_refs=refs,sandbox_original=SANDBOX,
                 legacy_path_rows=len(rows),unique_content=len(unique),
                 fresh_path_rows=len(again),exact_legacy_rows=True,
                 fixed_byte_comparisons=len(FIXED),structured_mcp_comparisons=len(MCP),
                 stats=dict(scanner.stats),self_tests=tests,scan_seconds=seconds,
                 total_seconds=time.monotonic()-start,github_head=os.environ.get("GITHUB_SHA"),
                 github_run_id=os.environ.get("GITHUB_RUN_ID"),
                 github_run_attempt=os.environ.get("GITHUB_RUN_ATTEMPT"),
                 lean_certification=False,merge_authority=False,
                 durable_archive_verified=False,original_artifacts_retained=True)
    save(a.out/"audit-receipt.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    main()
