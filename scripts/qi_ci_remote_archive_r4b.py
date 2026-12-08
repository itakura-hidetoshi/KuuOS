#!/usr/bin/env python3
"""Qi R4: fixed-source, restricted draft-release archive and independent restore.
No public release, no overwrite/deletion, no Lean certification or merge authority.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import zipfile

REPO = "itakura-hidetoshi/KuuOS"
ROOT = "ec2cff2fcdd797b93708ddcf6a39b2d39ee67205939db7d6db44bba1cda23910"
INV = Path("research/qi-ci/r4/inventory.json")
PILOT = {16155638103, 16156217203, 16156391938, 16156651377,
         16156732728, 16156846555, 16157814080}
CHUNK = 256 * 1024 * 1024
RUNS = {48016116544: 13, 48026256151: 14, 48041092277: 1}

def need(ok, why):
    if not ok:
        raise RuntimeError(why)

def canonical(x):
    return json.dumps(x, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode()

def digest(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def bytes_digest(b):
    return hashlib.sha256(b).hexdigest()

def load_json(b):
    def pairs(xs):
        out = {}
        for k, v in xs:
            need(k not in out, "DUPLICATE_JSON_KEY")
            out[k] = v
        return out
    return json.loads(b, object_pairs_hook=pairs)

def save(p, obj):
    with p.open("xb") as f:
        f.write(canonical(obj))

def event(out, **v):
    with (out / "events.jsonl").open("a", encoding="utf-8") as f:
        f.write(canonical(v).decode() + "\n")

def gh(path, method="GET", payload=None):
    args = ["gh", "api", "--method", method, path]
    if payload is not None:
        args += ["--input", "-"]
    return load_json(subprocess.check_output(args, input=canonical(payload) if payload is not None else None))

def fetch(path, p, expected_size, expected_sha, binary=False):
    need(not p.exists(), "OUTPUT_EXISTS")
    args = ["gh", "api", "--method", "GET", path]
    if binary:
        args += ["-H", "Accept: application/octet-stream"]
    with p.open("xb") as f:
        subprocess.run(args, stdout=f, check=True)
    need(p.stat().st_size == expected_size and digest(p) == expected_sha, "DOWNLOAD_PIN:" + path)

def zip_check(p):
    with zipfile.ZipFile(p) as z:
        names = z.namelist()
        need(len(names) == len(set(names)), "DUPLICATE_ZIP_NAMES")
        need(z.testzip() is None, "ZIP_CRC")
        return len(names)

def inventory(stage):
    raw = INV.read_bytes()
    need(bytes_digest(raw) == ROOT, "INVENTORY_ROOT")
    j = load_json(raw)
    e = j["entries"]
    need(j["repository"] == REPO and j["format"] == "qi-ci-evidence-inventory-r3/v1"
         and len(e) == 28 and len({r["artifact_id"] for r in e}) == 28
         and sum(r["bytes"] for r in e) == 18353894042, "INVENTORY_SCOPE")
    need({run: sum(r["run_id"] == run for r in e) for run in RUNS} == RUNS, "RUN_COUNTS")
    need(PILOT <= {r["artifact_id"] for r in e}, "PILOT_SCOPE")
    return [r for r in e if (r["artifact_id"] in PILOT) == (stage == "pilot")]

def env():
    need(os.environ["GITHUB_REPOSITORY"] == REPO, "REPOSITORY")
    head = os.environ["GITHUB_SHA"]
    need(subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip() == head, "CHECKOUT_HEAD")
    return dict(head=head, run=os.environ["GITHUB_RUN_ID"], attempt=os.environ["GITHUB_RUN_ATTEMPT"],
                job=os.environ["GITHUB_JOB"], runner=os.environ.get("RUNNER_NAME"))

def prefix():
    return "repos/" + REPO

def check_source(r):
    a = gh(prefix() + "/actions/artifacts/" + str(r["artifact_id"]))
    need(a["id"] == r["artifact_id"] and a["size_in_bytes"] == r["bytes"]
         and a["digest"] == "sha256:" + r["sha256"] and not a["expired"]
         and a["expires_at"] == r["expires_at"] and a["workflow_run"]["id"] == r["run_id"]
         and a["workflow_run"]["head_sha"] == r["head"], "SOURCE_METADATA")
    return a["name"]

def check_release(release, ident, stage, context):
    need(release["id"] == ident and release["draft"] is True
         and release["tag_name"] == tag(stage, context)
         and release["target_commitish"] == context["head"], "DRAFT_RELEASE_BINDING")

def tag(stage, context):
    return "qi-evidence-r4b-" + context["run"] + "-" + context["attempt"] + "-" + stage

def upload(release, p, name, sha):
    need(p.is_file() and p.stat().st_size <= CHUNK and digest(p) == sha, "UPLOAD_PIN")
    # Token is restricted to this GitHub-hosted job; never log it, or publish the draft.
    url = "https://uploads.github.com/repos/" + REPO + "/releases/" + str(release["id"]) + "/assets?name=" + name
    a = load_json(subprocess.check_output([
        "curl", "--silent", "--show-error", "--fail", "--request", "POST",
        "--header", "Authorization: Bearer " + os.environ["GH_TOKEN"],
        "--header", "Accept: application/vnd.github+json",
        "--header", "Content-Type: application/octet-stream",
        "--data-binary", "@" + str(p), url]))
    need(a["name"] == name and a["size"] == p.stat().st_size and a["state"] == "uploaded"
         and type(a["id"]) is int, "UPLOAD_RECEIPT")
    if a.get("digest"):
        need(a["digest"] == "sha256:" + sha, "UPLOAD_DIGEST")
    return dict(id=a["id"], name=name, bytes=a["size"], sha256=sha)

def output(**kw):
    with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as f:
        for k,v in kw.items():
            f.write(str(k) + "=" + str(v) + "\n")

def split_file(p, step=CHUNK):
    with p.open("rb") as f:
        while True:
            block = f.read(step)
            if not block:
                return
            yield block

def archive(stage, out):
    ctx = env()
    rows = inventory(stage)
    start = time.monotonic()
    # Verify all source metadata before creating a draft. Do not publish any raw archive.
    names = {r["artifact_id"]: check_source(r) for r in rows}
    release = gh(prefix() + "/releases", "POST", dict(
        tag_name=tag(stage,ctx), target_commitish=ctx["head"], name=tag(stage,ctx),
        body="Restricted research archive; draft only. No proof or merge authority. Inventory SHA-256: " + ROOT,
        draft=True, prerelease=False, generate_release_notes=False))
    ident = release["id"]
    check_release(release, ident, stage, ctx)
    event(out, stage=stage, action="created_draft", release_id=ident, context=ctx)
    stored = {}
    records = []
    with tempfile.TemporaryDirectory(dir=os.environ["RUNNER_TEMP"]) as tmp:
        temp = Path(tmp)
        for r in rows:
            need(shutil.disk_usage(temp).free > r["bytes"] + 2 * CHUNK, "DISK_CAPACITY")
            aid = r["artifact_id"]
            p = temp / ("source-" + str(aid) + ".zip")
            fetch(prefix() + "/actions/artifacts/" + str(aid) + "/zip", p, r["bytes"], r["sha256"])
            count = zip_check(p)
            event(out, action="source_verified", artifact_id=aid, sha256=r["sha256"], bytes=r["bytes"], entries=count)
            chunks = []
            for block in split_file(p):
                h = bytes_digest(block)
                key = (h, len(block))
                if key not in stored:
                    part = temp / ("sha256-" + h + ".part")
                    with part.open("xb") as f:
                        f.write(block)
                    stored[key] = upload(release, part, part.name, h)
                    event(out, action="chunk_uploaded", asset=stored[key])
                    part.unlink()
                chunks.append(stored[key])
            need(sum(x["bytes"] for x in chunks) == r["bytes"], "CHUNK_COVERAGE")
            records.append(dict(source=r, source_name=names[aid], zip_entries=count, chunks=chunks))
            p.unlink()
    manifest = dict(format="qi-restricted-draft-archive-r4/v1", inventory_sha256=ROOT,
                    release_id=ident, stage=stage, context=ctx, records=records,
                    public_release=False, lean_certification=False, merge_authority=False)
    mp = out / "manifest.json"
    save(mp, manifest)
    mh = digest(mp)
    asset = upload(release, mp, "manifest-" + mh + ".json", mh)
    check_release(gh(prefix()+"/releases/"+str(ident)), ident, stage, ctx)
    receipt = dict(status="DRAFT_ARCHIVE_WRITTEN_NOT_INDEPENDENTLY_RESTORED",
                   stage=stage, context=ctx, release_id=ident, manifest=asset,
                   source_count=len(records), source_bytes=sum(r["bytes"] for r in rows),
                   unique_chunks=len(stored), seconds=time.monotonic()-start,
                   durable_archive_verified=False, public_release=False, lean_certification=False, merge_authority=False)
    save(out / "archive-receipt.json", receipt)
    output(release_id=ident, manifest_asset=asset["id"], manifest_bytes=asset["bytes"], manifest_sha=mh)
    print(canonical(receipt).decode(), flush=True)

def restore(stage, out, ident, manifest_asset, manifest_bytes, manifest_sha):
    ctx = env()
    rows = inventory(stage)
    start = time.monotonic()
    release = gh(prefix()+"/releases/"+str(ident))
    check_release(release, ident, stage, ctx)
    mp = out / "manifest.json"
    fetch(prefix()+"/releases/assets/"+str(manifest_asset), mp, manifest_bytes, manifest_sha, True)
    m = load_json(mp.read_bytes())
    need(m["format"] == "qi-restricted-draft-archive-r4/v1" and m["inventory_sha256"] == ROOT
         and m["release_id"] == ident and m["stage"] == stage and m["public_release"] is False
         and m["lean_certification"] is False and m["merge_authority"] is False, "MANIFEST_SCOPE")
    parent = m["context"]
    need(all(parent[k] == ctx[k] for k in ("run","attempt","head")) and parent["job"] != ctx["job"], "JOB_BINDING")
    need([rec["source"] for rec in m["records"]] == rows, "EXACT_SOURCE_INVENTORY")
    expected = {manifest_asset: ("manifest-"+manifest_sha+".json", manifest_bytes)}
    for rec in m["records"]:
        need(rec["chunks"] and sum(x["bytes"] for x in rec["chunks"]) == rec["source"]["bytes"], "CHUNK_COVERAGE")
        for c in rec["chunks"]:
            need(c["name"] == "sha256-"+c["sha256"]+".part" and 0 < c["bytes"] <= CHUNK
                 and len(c["sha256"]) == 64, "CHUNK_SCHEMA")
            pair = (c["name"], c["bytes"])
            need(c["id"] not in expected or expected[c["id"]] == pair, "ASSET_ALIAS_CONFLICT")
            expected[c["id"]] = pair
    observed = {}
    page = 1
    while True:
        assets = gh(prefix()+"/releases/"+str(ident)+"/assets?per_page=100&page="+str(page))
        for a in assets:
            need(a["id"] not in observed and a["state"] == "uploaded", "ASSET_LIST")
            observed[a["id"]] = (a["name"], a["size"])
        if len(assets) < 100:
            break
        page += 1
    need(expected == observed, "EXACT_REMOTE_ASSET_SET")
    results = []
    with tempfile.TemporaryDirectory(dir=os.environ["RUNNER_TEMP"]) as tmp:
        temp = Path(tmp)
        for rec in m["records"]:
            r = rec["source"]
            need(shutil.disk_usage(temp).free > r["bytes"] + 2 * CHUNK, "RESTORE_DISK_CAPACITY")
            dest = temp / ("restored-"+str(r["artifact_id"])+".zip")
            with dest.open("xb") as f:
                for c in rec["chunks"]:
                    part = temp / c["name"]
                    fetch(prefix()+"/releases/assets/"+str(c["id"]), part, c["bytes"], c["sha256"], True)
                    with part.open("rb") as source:
                        shutil.copyfileobj(source, f, length=1024*1024)
                    part.unlink()
            need(dest.stat().st_size == r["bytes"] and digest(dest) == r["sha256"], "RESTORE_ROOT")
            need(zip_check(dest) == rec["zip_entries"], "RESTORE_ZIP")
            result = dict(r, crc="PASS", zip_entries=rec["zip_entries"])
            results.append(result)
            event(out, action="independent_restore", **result)
            dest.unlink()
    check_release(gh(prefix()+"/releases/"+str(ident)), ident, stage, ctx)
    receipt = dict(status="QI_R4_DRAFT_ARCHIVE_INDEPENDENT_RESTORE_GREEN", stage=stage,
                   inventory_sha256=ROOT, release_id=ident, manifest_sha256=manifest_sha,
                   archive_context=parent, restore_context=ctx, verified=results,
                   source_count=len(results), source_bytes=sum(r["bytes"] for r in rows),
                   original_artifacts_used_for_restore=False, public_release=False,
                   remote_draft_restore_verified=True, immutable_storage_verified=False,
                   lean_certification=False, merge_authority=False, seconds=time.monotonic()-start)
    save(out / "restore-receipt.json", receipt)
    output(verified_count=len(results), verified_bytes=receipt["source_bytes"], release_id=ident,
           manifest_sha=manifest_sha)
    print(canonical(receipt).decode(), flush=True)

def self_test(out):
    p = inventory("pilot")
    f = inventory("full")
    need(len(p) == 7 and len(f) == 21 and not ({r["artifact_id"] for r in p} & {r["artifact_id"] for r in f}), "PARTITION")
    with tempfile.TemporaryDirectory() as t:
        x = Path(t)/"test.zip"
        with zipfile.ZipFile(x, "w", compression=zipfile.ZIP_STORED) as z:
            z.writestr("data", b"fixed-data")
        need(zip_check(x)==1 and b"".join(split_file(x,7))==x.read_bytes(),"ROUND_TRIP")
        bad = Path(t)/"bad.zip"
        bad.write_bytes(x.read_bytes().replace(b"fixed-data", b"fixed-datX"))
        try:
            zip_check(bad)
        except (RuntimeError, zipfile.BadZipFile):
            pass
        else:
            raise RuntimeError("CORRUPT_ACCEPTED")
        try:
            load_json(b'{"x":1,"x":2}')
        except RuntimeError:
            pass
        else:
            raise RuntimeError("DUPLICATE_JSON_ACCEPTED")
    save(out/"self-test.json",dict(status="PASS", inventory_sha256=ROOT, pilot=7, full=21,
                                   tests=["partition","round-trip","corrupt-rejected","duplicate-json-rejected"],
                                   lean_certification=False,merge_authority=False))

def main():
    a = argparse.ArgumentParser()
    a.add_argument("mode", choices=["self-test","archive","restore"])
    a.add_argument("--stage", choices=["pilot","full"])
    a.add_argument("--out", type=Path, required=True)
    a.add_argument("--release-id", type=int)
    a.add_argument("--manifest-asset", type=int)
    a.add_argument("--manifest-bytes", type=int)
    a.add_argument("--manifest-sha")
    x = a.parse_args()
    x.out.mkdir(parents=True, exist_ok=False)
    if x.mode=="self-test":
        self_test(x.out)
    else:
        need(x.stage is not None, "STAGE_REQUIRED")
        if x.mode=="archive":
            archive(x.stage,x.out)
        else:
            need(all((x.release_id,x.manifest_asset,x.manifest_bytes,x.manifest_sha)), "RESTORE_INPUTS")
            restore(x.stage,x.out,x.release_id,x.manifest_asset,x.manifest_bytes,x.manifest_sha)

if __name__=="__main__":
    main()
