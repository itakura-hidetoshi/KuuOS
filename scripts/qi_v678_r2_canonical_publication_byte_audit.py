#!/usr/bin/env python3
"""Audit a downloaded post-merge v6.78 R2 canonical project cache locally.

The cache transports a successful KuuOSFormal build. It does not itself grant
proof authority or verify the full transitive proof dependency closure. No
download, GitHub operation, or extraction of the large build tar is performed.
"""
import argparse
from collections import Counter
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import sys
import tarfile
import time
import zipfile
import zlib

ROOT = Path(__file__).resolve().parent
REPO = "itakura-hidetoshi/KuuOS"
REPO_ID = 1235298309
PLANNED_TREE = "1e1b27a4f8c9247da373980b7b47c6919230492b"
FORMAL_TREE = "3a2ec67b5a7e84372ff8a6537b5a2ec8f37bedcc"
LEAN_TREE = "e96df2a7e90a22bdfbea790e46bef4bad4d3eede"
PUBLISHER = ".github/workflows/lean-certified-project-cache-v1.yml"
SCHEMA = "kuuos.verified-main-lean-project-cache.v1"
ARTIFACT_PREFIX = "kuuos-verified-lean-project-v1-"
JOB_NAME = "Build and publish certified canonical Lean project"
STEPS = ["Compile full strict Lean project", "Verify exact source and pack certified overlay",
         "Publish canonical project artifact"]
STRICT = ["lake", "-KleanArgs=-DwarningAsError=true", "-KleanArgs=-DsorryAsError=true", "build", "KuuOSFormal"]
TOOLCHAIN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
ENTRIES = {
    "formal": ["040000", "tree", FORMAL_TREE],
    "lean": ["040000", "tree", LEAN_TREE],
    "lakefile.toml": ["100644", "blob", "947bac41f9535a7ba2ef03a93081cdfbc1b946f7"],
    "lake-manifest.json": ["100644", "blob", "4b795033645fd37e42e67014abc3e0d5925a227c"],
    "lean-toolchain": ["100644", "blob", "6c7e31fffe3e03be3e0d7021acd9cd848e44db26"],
    "scripts/bootstrap_pinned_lean_ci.sh": ["100644", "blob", "434dae14bd0be17f16c0e61f7dd3c97db0cf0d4e"],
    "scripts/build_lean4.sh": ["100644", "blob", "1c486a631000c9e7fb542cfb8aee0af2ed961395"],
    "scripts/ci_verified_lean_project_cache_v1.py": ["100644", "blob", "c24aa71855ae15ed2f7a72a1fbd31d50f49f05be"],
    PUBLISHER: ["100644", "blob", "4bc374b690d7b10e99eae39bcf01a5d2c19e93cf"],
}
UNCHANGED_ROOT_TREES = {
    "scripts": "f9ff020545c257350ed96c6d96f8d2657a14e7e2",
    ".github": "872092053447f46e2a862551ccddb4a171342acb",
}
SENTINEL = "lib/lean/KuuOSFormal.olean"
V678_LEAF = "lib/lean/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityObstructionV6_78.olean"
PAYLOAD = {"manifest.json", "build.tar.gz", "strict.log"}
MAX_ZIP = 3 * 1024**3
MAX_LOG = 100 * 1024**2
MAX_TAR_FILES = 12 * 1024**3
MAX_TAR_MEMBERS = 150000
MAX_TAR_STREAM = MAX_TAR_FILES + 512 * 1024**2
CHUNK = 1024**2
NO_AUTHORITY = dict(proof_authority=False, novelty_certified=False, execution_authority=False,
                    merge_authority=False, full_transitive_proof_dependencies_verified=False)


def need(ok, why):
    if not ok:
        raise RuntimeError(why)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def digest(value):
    return sha(json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode())


def save(path, value):
    with path.open("x", encoding="utf-8") as stream:
        json.dump(value, stream, ensure_ascii=False, sort_keys=True, indent=2)
        stream.write("\n")


def exact_scope():
    return dict(schema=SCHEMA, repository=REPO, runner="ubuntu-24.04/Linux/X64",
                strict_command=STRICT, entries={name: ENTRIES[name] for name in sorted(ENTRIES)})


def git_tree_hash(rows):
    """Reconstruct the top-level Git tree from a complete GitHub tree response."""
    seen = set()
    values = []
    for row in rows:
        name, mode, kind, object_sha = (row[k] for k in ("path", "mode", "type", "sha"))
        need(isinstance(name, str) and name and "/" not in name and "\0" not in name
             and name not in seen and re.fullmatch(r"[0-9a-f]{40}", object_sha), "SOURCE_TREE_ENTRY")
        seen.add(name)
        need((mode, kind) in {("040000", "tree"), ("100644", "blob"), ("100755", "blob"),
                              ("120000", "blob"), ("160000", "commit")}, "SOURCE_TREE_MODE")
        raw_name = name.encode("utf-8")
        key = raw_name + (b"/" if kind == "tree" else b"")
        body = format(int(mode, 8), "o").encode() + b" " + raw_name + b"\0" + bytes.fromhex(object_sha)
        values.append((key, body))
    raw = b"".join(value for _, value in sorted(values))
    return hashlib.sha1(b"tree " + str(len(raw)).encode() + b"\0" + raw).hexdigest()


def audit_source(meta):
    commit, source_tree = meta["source_commit"], meta["source_tree"]
    head = commit["sha"]
    need(isinstance(head, str) and re.fullmatch(r"[0-9a-f]{40}", head)
         and commit["tree"]["sha"] == source_tree["sha"] == PLANNED_TREE
         and source_tree["truncated"] is False, "EXACT_NEW_CANONICAL_COMMIT_AND_TREE")
    rows = source_tree["tree"]
    need(len(rows) == len({row["path"] for row in rows}), "COMPLETE_SOURCE_TREE_PATHS")
    top = [row for row in rows if "/" not in row["path"]]
    need(git_tree_hash(top) == PLANNED_TREE, "SOURCE_TREE_ACTUAL_GIT_HASH")
    by_path = {row["path"]: row for row in rows}
    need("lakefile.lean" not in by_path, "NO_ALTERNATE_LAKE_CONFIGURATION")
    for name in ("formal", "lean", "lakefile.toml", "lake-manifest.json", "lean-toolchain"):
        row = by_path[name]
        need([row["mode"], row["type"], row["sha"]] == ENTRIES[name], "FIXED_ROOT_SOURCE_ENTRY:" + name)
    for name, expected_sha in UNCHANGED_ROOT_TREES.items():
        row = by_path[name]
        need((row["mode"], row["type"], row["sha"]) == ("040000", "tree", expected_sha),
             "UNCHANGED_SCRIPT_OR_WORKFLOW_TREE:" + name)
    # Accept either a complete root tree or a complete recursive tree. Nested
    # pinned files are bound by the unchanged parent trees; when present in a
    # recursive response, their individual identities must also match.
    for name, expected in ENTRIES.items():
        if "/" in name and name in by_path:
            row = by_path[name]
            need([row["mode"], row["type"], row["sha"]] == expected, "FIXED_NESTED_SOURCE_ENTRY:" + name)
    return head, exact_scope()


def audit_metadata(meta, head, scope):
    run, jobs, artifact = (meta[name] for name in ("run", "jobs", "artifact"))
    need(type(run["id"]) is int and run["id"] > 0 and type(run["run_attempt"]) is int and run["run_attempt"] > 0
         and run["head_sha"] == head and run["head_branch"] == "main"
         and run["event"] in ("push", "workflow_dispatch")
         and run["repository"]["id"] == run["head_repository"]["id"] == REPO_ID
         and run["status"] == "completed" and run["conclusion"] == "success"
         and run["path"].split("@", 1)[0] == PUBLISHER
         and type(run["workflow_id"]) is int and run["workflow_id"] > 0, "EXACT_SUCCESSFUL_MAIN_PUBLISHER")
    need(jobs["total_count"] == len(jobs["jobs"]) == 1, "COMPLETE_PUBLISHER_JOB_INVENTORY")
    job = jobs["jobs"][0]
    need(job["name"] == JOB_NAME and job["run_id"] == run["id"] and job["run_attempt"] == run["run_attempt"]
         and job["head_sha"] == head and job["status"] == "completed" and job["conclusion"] == "success"
         and type(job["id"]) is int and job["id"] > 0
         and type(job["runner_id"]) is int and job["runner_id"] > 0, "SUCCESSFUL_PUBLISHER_JOB")
    for name in STEPS:
        matching = [step for step in job["steps"] if step["name"] == name]
        need(len(matching) == 1 and matching[0]["status"] == "completed"
             and matching[0]["conclusion"] == "success", "SUCCESSFUL_REQUIRED_PUBLISHER_STEP:" + name)
    origin = artifact["workflow_run"]
    need(type(artifact["id"]) is int and artifact["id"] > 0
         and type(artifact["size_in_bytes"]) is int and 0 < artifact["size_in_bytes"] <= MAX_ZIP
         and artifact["name"] == ARTIFACT_PREFIX + digest(scope) and artifact["expired"] is False
         and re.fullmatch(r"sha256:[0-9a-f]{64}", artifact["digest"])
         and origin["repository_id"] == origin["head_repository_id"] == REPO_ID
         and origin["head_branch"] == "main" and origin["head_sha"] == head and origin["id"] == run["id"],
         "EXACT_CANONICAL_ARTIFACT_METADATA")
    need(datetime.fromisoformat(artifact["expires_at"].replace("Z", "+00:00")) > datetime.now(timezone.utc),
         "UNEXPIRED_ARTIFACT")
    return run, job, artifact


class ObservedReader:
    """Count a stream; optionally hash its exact bytes and compute CRC32."""
    def __init__(self, source, cap, with_hash):
        self.source, self.cap, self.with_hash = source, cap, with_hash
        self.bytes, self.crc32 = 0, 0
        self.hash = hashlib.sha256() if with_hash else None

    def read(self, size=-1):
        raw = self.source.read(size)
        self.bytes += len(raw)
        need(self.bytes <= self.cap, "STREAM_SIZE_BOUND")
        if self.with_hash:
            self.hash.update(raw)
            self.crc32 = zlib.crc32(raw, self.crc32)
        return raw

    def readinto(self, target):
        raw = self.read(len(target))
        target[:len(raw)] = raw
        return len(raw)

    def tell(self):
        return self.bytes

    def readable(self):
        return True

    def seekable(self):
        return False


def audit_build_tar(source, compressed_size):
    """Verify every header and regular-file body while draining gzip to EOF."""
    compressed = ObservedReader(source, MAX_ZIP, True)
    inventory, counts = {}, Counter()
    declared_bytes = 0
    last_progress = time.monotonic()
    with gzip.GzipFile(fileobj=compressed, mode="rb") as inflated:
        tar_stream = ObservedReader(inflated, MAX_TAR_STREAM, False)
        with tarfile.open(fileobj=tar_stream, mode="r|", bufsize=512) as archive:
            for member in archive:
                name = member.name
                need(name and not PurePosixPath(name).is_absolute() and "\\" not in name and "\0" not in name
                     and all(piece not in ("", ".", "..") for piece in name.split("/")), "SAFE_TAR_PATH")
                need(name not in inventory and (member.isfile() or member.isdir()) and not member.issparse()
                     and not (member.mode & 0o7000) and member.size >= 0, "SAFE_UNIQUE_TAR_MEMBER")
                need(len(inventory) < MAX_TAR_MEMBERS, "TAR_INVENTORY_BOUND")
                declared_bytes += member.size
                need(declared_bytes <= MAX_TAR_FILES, "EXPANDED_FILE_SIZE_BOUND")
                row = dict(type="file" if member.isfile() else "directory", mode=format(member.mode, "o"),
                           bytes=member.size, header_offset=member.offset, data_offset=member.offset_data)
                if member.isfile():
                    file_hash, observed_size = hashlib.sha256(), 0
                    body = archive.extractfile(member)
                    need(body is not None, "TAR_REGULAR_FILE_STREAM")
                    with body:
                        for raw in iter(lambda: body.read(CHUNK), b""):
                            file_hash.update(raw)
                            observed_size += len(raw)
                    need(observed_size == member.size, "TAR_FILE_BODY_SIZE")
                    row["sha256"] = file_hash.hexdigest()
                else:
                    need(member.size == 0, "DIRECTORY_WITH_DATA")
                inventory[name] = row
                counts[row["type"]] += 1
                if time.monotonic() - last_progress >= 30:
                    print("CANONICAL_CACHE_TAR_PROGRESS", len(inventory), declared_bytes, flush=True)
                    last_progress = time.monotonic()
            # tarfile validates each header checksum. Continue through its
            # buffered stream after the first end block, requiring the second
            # zero block and only zero padding. This also forces gzip trailer
            # CRC/ISIZE verification, rather than stopping at the tar sentinel.
            padding = 0
            for raw in iter(lambda: archive.fileobj.read(CHUNK), b""):
                need(not any(raw), "NONZERO_TAR_TRAILING_DATA")
                padding += len(raw)
            need(padding >= 512 and padding % 512 == 0, "COMPLETE_TAR_END_BLOCKS")
        inflated_size = tar_stream.bytes
    need(compressed.bytes == compressed_size, "COMPLETE_GZIP_COMPRESSED_STREAM")
    need(0 < len(inventory) <= MAX_TAR_MEMBERS and SENTINEL in inventory
         and inventory[SENTINEL]["type"] == "file" and inventory[SENTINEL]["bytes"] > 0,
         "REQUIRED_KUUOSFORMAL_ROOT_OLEAN")
    if V678_LEAF in inventory:
        need(inventory[V678_LEAF]["type"] == "file" and inventory[V678_LEAF]["bytes"] > 0,
             "V678_LEAF_MUST_BE_REGULAR_NONEMPTY_IF_PRESENT")
    summary = dict(header_checksums_verified=True, safe_paths_and_types_verified=True,
                   gzip_crc_and_isize_verified=True, complete_zero_end_blocks_verified=True,
                   members=len(inventory), regular_files=counts["file"], directories=counts["directory"],
                   expanded_file_bytes=declared_bytes, tar_stream_bytes=inflated_size,
                   root_olean=dict(path=SENTINEL, **inventory[SENTINEL]),
                   v678_leaf_present=V678_LEAF in inventory,
                   v678_leaf=dict(path=V678_LEAF, **inventory[V678_LEAF]) if V678_LEAF in inventory else None,
                   v678_leaf_absence_is_not_a_new_proof_failure=True,
                   full_archive_extracted=False)
    return compressed, inventory, summary


def audit_strict_log(raw):
    need(0 < len(raw) <= MAX_LOG, "STRICT_LOG_SIZE")
    log = raw.decode("utf-8")
    lines = log.splitlines()
    markers = [line.strip() for line in lines if re.fullmatch(r"Build completed successfully \(\d+ jobs\)\.", line.strip())]
    need(markers, "STRICT_SUCCESS_MARKER")
    need("KuuOS Lean 4 build" in lines
         and any(re.fullmatch(r"\s*toolchain:\s*" + re.escape(TOOLCHAIN), line) for line in lines)
         and any(re.fullmatch(r"\s*target:\s*KuuOSFormal", line) for line in lines)
         and any(re.fullmatch(r"\s*strict:\s*true", line) for line in lines), "ACTUAL_PINNED_STRICT_BUILD_BANNER")
    known, unexpected = [], []
    for line in lines:
        if "PANIC at " in line:
            if re.search(r"PANIC at _private\.Lean\.LibrarySuggestions\.(SymbolFrequency|SineQuaNon)\.", line):
                known.append(line)
            else:
                unexpected.append(line)
    need(not unexpected, "UNEXPECTED_LEAN_PANIC")
    return dict(success_markers=markers, strict=True, target="KuuOSFormal", toolchain=TOOLCHAIN,
                known_auxiliary_library_suggestion_panics=known, unexpected_panics=[],
                rule="Pinned publisher strict_log_ok plus the actual strict build banner")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--zip", type=Path, default=ROOT / "evidence/v678-r2-canonical-cache.zip")
    parser.add_argument("--metadata", type=Path, default=ROOT / "evidence/v678-r2-canonical-cache-metadata.json")
    parser.add_argument("--out", type=Path, default=ROOT / "evidence/v678-r2-canonical-cache-audit")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=False)
    (out / "text").mkdir()
    report = dict(status="HOLD", canonical_cache_bytes_audited=False, **NO_AUTHORITY)
    zip_inventory, tar_inventory = {}, {}
    exit_code = 2
    try:
        metadata_raw = args.metadata.read_bytes()
        meta = json.loads(metadata_raw)
        head, scope = audit_source(meta)
        run, job, artifact = audit_metadata(meta, head, scope)
        with args.zip.open("rb") as stream:
            zip_sha = hashlib.file_digest(stream, "sha256").hexdigest()
        need(args.zip.stat().st_size == artifact["size_in_bytes"]
             and artifact["digest"] == "sha256:" + zip_sha, "ACTUAL_ZIP_SIZE_AND_SHA256")
        report.update(source_commit=head, source_tree=PLANNED_TREE, formal_subtree=FORMAL_TREE,
                      lean_subtree=LEAN_TREE, run=run["id"], run_attempt=run["run_attempt"],
                      job=job["id"], runner=job["runner_id"], artifact=artifact["id"],
                      artifact_name=artifact["name"], size=artifact["size_in_bytes"], sha256=zip_sha,
                      source_scope=scope, source_scope_digest=digest(scope), metadata_sha256=sha(metadata_raw),
                      strict_command=STRICT, toolchain=TOOLCHAIN, mathlib_commit=MATHLIB)
        with zipfile.ZipFile(args.zip) as archive:
            infos = archive.infolist()
            need(len(infos) == len({item.filename for item in infos}) == 3
                 and {item.filename for item in infos} == PAYLOAD, "EXACT_THREE_ZIP_ENTRIES")
            small = {}
            for name in ("manifest.json", "strict.log"):
                info = archive.getinfo(name)
                cap = 256 * 1024 if name == "manifest.json" else MAX_LOG
                need(not info.is_dir() and not (info.flag_bits & 1) and 0 < info.file_size <= cap, "SMALL_ZIP_MEMBER_BOUND")
                raw = archive.read(info)
                need(len(raw) == info.file_size and zlib.crc32(raw) == info.CRC, "SMALL_ZIP_MEMBER_CRC")
                small[name] = raw
                zip_inventory[name] = dict(bytes=len(raw), sha256=sha(raw), crc32=f"{info.CRC:08x}")
                with (out / "text" / name).open("xb") as stream:
                    stream.write(raw)
            manifest = json.loads(small["manifest.json"])
            need(manifest["schema"] == SCHEMA and manifest["scope"] == scope
                 and manifest["scope_digest"] == digest(scope)
                 and manifest["source_head"] == head and manifest["run_id"] == run["id"]
                 and manifest["run_attempt"] == run["run_attempt"] and manifest["strict_command"] == STRICT
                 and manifest["proof_authority"] is False, "EXACT_MANIFEST_SOURCE_RUN_SCOPE_AND_AUTHORITY")
            need(manifest["strict_log_sha256"] == zip_inventory["strict.log"]["sha256"], "STRICT_LOG_HASH")
            strict = audit_strict_log(small["strict.log"])
            info = archive.getinfo("build.tar.gz")
            need(not info.is_dir() and not (info.flag_bits & 1)
                 and type(manifest["archive_size"]) is int
                 and 0 < info.file_size == manifest["archive_size"] <= MAX_ZIP
                 and re.fullmatch(r"[0-9a-f]{64}", manifest["archive_sha256"]), "BUILD_TAR_SIZE")
            with archive.open(info) as source:
                observed, tar_inventory, tar_summary = audit_build_tar(source, info.file_size)
            need(observed.crc32 == info.CRC and observed.hash.hexdigest() == manifest["archive_sha256"],
                 "BUILD_TAR_ACTUAL_SHA256_AND_ZIP_CRC")
            zip_inventory["build.tar.gz"] = dict(bytes=observed.bytes, sha256=observed.hash.hexdigest(),
                                                  crc32=f"{observed.crc32:08x}")
        report.update(status="QI_V678_R2_CANONICAL_CACHE_PUBLICATION_BYTES_AUDITED",
                      canonical_cache_bytes_audited=True, zip_entries=3, all_zip_crc_verified=True,
                      zip_crc_failures=0, manifest=manifest, strict_log=strict, tar=tar_summary,
                      root_target="KuuOSFormal", v678_leaf_present=tar_summary["v678_leaf_present"],
                      all_qi_leaf_oleans_included=None, new_lean_proof_execution_performed=False,
                      cache_is_proof_authority=False,
                      scope_note="Successful pinned main KuuOSFormal build transport and exact archive bytes. The presence or absence of the v6.78 leaf is reported separately; no full transitive proof re-verification is claimed.")
        exit_code = 0
    except Exception as exc:
        report.update(status="QI_V678_R2_CANONICAL_CACHE_AUDIT_HOLD", obstruction=repr(exc),
                      canonical_cache_bytes_audited=False)
    finally:
        save(out / "zip-member-manifest.json", zip_inventory)
        save(out / "tar-member-manifest.json", tar_inventory)
        save(out / "byte-audit.json", report)
        print(json.dumps(report, ensure_ascii=False, sort_keys=True, indent=2))
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
