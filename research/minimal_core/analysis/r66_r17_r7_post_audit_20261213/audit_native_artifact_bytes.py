#!/usr/bin/env python3
"""Audit retained Native artifact bytes against saved GitHub MCP observations.

No network access and no repository mutation. Usage: --spec audit-spec.json.
The spec supplies immutable pins, paths to saved MCP observations, and an empty
or already exact extraction directory. A PASS concerns bytes and metadata only.
"""

import argparse
import datetime
import hashlib
import io
import json
import os
from pathlib import Path
import re
import stat
import sys
import urllib.parse
import zipfile


class AuditFailure(Exception):
    pass


def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise AuditFailure("duplicate JSON key: " + key)
        result[key] = value
    return result


def parse(data):
    return json.loads(data, object_pairs_hook=unique_object)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git_object(kind, data):
    return hashlib.sha1(kind.encode() + b" " + str(len(data)).encode() + b"\0" + data).hexdigest()


def blob(data):
    return git_object("blob", data)


def need(condition, label):
    if not condition:
        raise AuditFailure(label)


def hexpin(value, count, label):
    need(type(value) is str and re.fullmatch("[0-9a-f]{%d}" % count, value) is not None, label)
    return value


def safe_name(value):
    need(type(value) is str and value and "\\" not in value and "\0" not in value, "unsafe member name")
    need(not value.startswith("/") and all(part not in ("", ".", "..") for part in value.split("/")), "unsafe member path: " + value)
    value.encode("utf-8", "strict")
    return value


def regular_bytes(path):
    need(not path.is_symlink() and path.is_file(), "input is not a regular file: " + str(path))
    return path.read_bytes()


def tree_hash(entries):
    ordered = sorted(entries, key=lambda entry: entry["path"].encode("utf-8") + (b"/" if entry["type"] == "tree" else b""))
    payload = b"".join((b"40000" if entry["type"] == "tree" else b"100644") + b" " + entry["path"].encode("utf-8") + b"\0" + bytes.fromhex(entry["sha"]) for entry in ordered)
    return git_object("tree", payload)


def checked_tree(value, expected_sha, recursive):
    """Verify every listed tree object, not just the leaves' advertised SHA."""
    need(type(value) is dict and value.get("truncated") is False, "Git tree missing or truncated")
    need(value.get("sha") == expected_sha, "Git tree root SHA mismatch")
    need(type(value.get("tree")) is list, "Git tree entries missing")
    entries = {}
    for entry in value["tree"]:
        name = safe_name(entry["path"])
        need(recursive or "/" not in name, "nonrecursive tree contains nested path")
        need(name not in entries, "duplicate Git path: " + name)
        kind = entry.get("type")
        need((kind, entry.get("mode")) in (("tree", "040000"), ("blob", "100644")), "unsupported Git mode: " + name)
        hexpin(entry.get("sha"), 40, "invalid Git object ID")
        if kind == "blob":
            need(type(entry.get("size")) is int and entry["size"] >= 0, "Git blob size missing: " + name)
        entries[name] = entry
    children = {"": []}
    for name, entry in entries.items():
        if entry["type"] == "tree" and recursive:
            children[name] = []
    for name, entry in entries.items():
        parent, _, leaf = name.rpartition("/")
        need(parent in children, "missing Git parent tree: " + name)
        children[parent].append(dict(entry, path=leaf))
    for name, direct in children.items():
        advertised = expected_sha if name == "" else entries[name]["sha"]
        need(tree_hash(direct) == advertised, "recomputed Git tree mismatch: " + (name or "/"))
    return entries


def evidence_tree(bundle, fixed, pins):
    direct = checked_tree(fixed["evidence_root_tree"], pins["evidence_subtree"], False)
    recursive = bundle["subtrees"]
    need(type(recursive) is dict, "subtree observations missing")
    need(set(recursive) == {name for name, entry in direct.items() if entry["type"] == "tree"}, "Git immediate subtree observation domain mismatch")
    files = {}
    for name, entry in direct.items():
        if entry["type"] == "blob":
            files[name] = entry
        else:
            descendants = checked_tree(recursive[name], entry["sha"], True)
            for relative, child in descendants.items():
                if child["type"] == "blob":
                    files[name + "/" + relative] = child
    contents = bundle["contents"]
    need(type(contents) is list, "pinned GitHub Contents observation missing")
    indexed = {}
    prefix = pins["evidence_prefix"]
    repository = pins["repository"]
    for item in contents:
        name = safe_name(item["name"])
        need("/" not in name and name not in indexed, "invalid Contents domain")
        indexed[name] = item
        need(item.get("path") == prefix + "/" + name, "Contents prefix mismatch")
        url = urllib.parse.urlparse(item["url"])
        need(url.scheme == "https" and url.netloc == "api.github.com", "Contents observation source mismatch")
        need(urllib.parse.unquote(url.path) == "/repos/" + repository + "/contents/" + prefix + "/" + name, "Contents URL path mismatch")
        need(urllib.parse.parse_qs(url.query) == {"ref": [pins["evidence_commit"]]}, "Contents observation not pinned to saved commit")
    need(set(indexed) == set(direct), "Contents/Git tree immediate domain mismatch")
    for name, entry in direct.items():
        item = indexed[name]
        need(item["sha"] == entry["sha"] and item["type"] == ("dir" if entry["type"] == "tree" else "file"), "Contents/Git object mismatch: " + name)
        if entry["type"] == "blob":
            need(item["size"] == entry["size"], "Contents/Git size mismatch: " + name)
    return files


def check_observation_metadata(bundle, fixed, pins):
    need(bundle["repository"] == pins["repository"] and int(bundle["run_id"]) == pins["run_id"], "MCP bundle repository/run mismatch")
    run = bundle["run"]
    need(run["id"] == pins["run_id"] and run["run_attempt"] == pins["attempt"], "run/attempt mismatch")
    need(run["head_sha"] == pins["tested_head"] and run["repository"]["full_name"] == pins["repository"], "run candidate/repository mismatch")
    need(run["path"] == pins["workflow_path"], "workflow path mismatch")
    saved = bundle["saved_commit"]
    need(saved["sha"] == pins["evidence_commit"] and saved["tree"]["sha"] == pins["evidence_tree"], "saved evidence commit/tree mismatch")
    need([parent["sha"] for parent in saved["parents"]] == [pins["tested_head"]], "saved evidence commit is not direct child of tested candidate")
    candidate = fixed["candidate_commit"]
    need(candidate["sha"] == pins["tested_head"] and candidate["tree"]["sha"] == pins["tested_tree"], "tested candidate commit/tree mismatch")
    artifact_matches = [item for item in bundle["artifacts"] if item.get("id") == pins["artifact_id"]]
    need(len(artifact_matches) == 1, "expected artifact metadata must occur exactly once")
    artifact = artifact_matches[0]
    need(artifact["name"] == pins["artifact_name"] and artifact["size_in_bytes"] == pins["zip_bytes"], "artifact name/size mismatch")
    need(artifact["digest"] == "sha256:" + pins["zip_sha256"], "artifact advertised digest mismatch")
    need(artifact["workflow_run"]["id"] == pins["run_id"] and artifact["workflow_run"]["head_sha"] == pins["tested_head"], "artifact run/candidate mismatch")
    job = bundle.get("job")
    if job is not None:
        need(job["run_id"] == pins["run_id"] and job["head_sha"] == pins["tested_head"], "job run/candidate mismatch")
    return run, artifact, job


def extraction_domain(root):
    need(not root.is_symlink() and root.is_dir(), "extraction root is not a directory")
    files = set()
    for current, directories, names in os.walk(root, followlinks=False):
        for name in directories:
            child = Path(current) / name
            need(not child.is_symlink(), "symlink in extraction directory")
        for name in names:
            child = Path(current) / name
            need(not child.is_symlink() and stat.S_ISREG(child.stat().st_mode), "nonregular extracted file")
            files.add(safe_name(child.relative_to(root).as_posix()))
    return files


def verify_or_extract(zipped, infos, destination, members):
    # A nonempty destination must already have the complete exact domain. Never
    # repair, delete, or overwrite an existing extraction in this byte audit.
    for parent in [destination] + list(destination.parents):
        need(not parent.is_symlink(), "symlink in extraction ancestry")
    if destination.exists():
        existing = extraction_domain(destination)
        need(existing in (set(), set(members)), "existing extraction domain mismatch")
    else:
        destination.mkdir(parents=True)
        existing = set()
    for name in sorted(members):
        target = destination.joinpath(*name.split("/"))
        if name in existing:
            data = regular_bytes(target)
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            data = zipped.read(infos[name])
            with target.open("xb") as stream:
                stream.write(data)
        entry = members[name]
        need(len(data) == entry["bytes"] and sha(data) == entry["sha256"] and blob(data) == entry["git_blob"], "extracted bytes mismatch: " + name)
    need(extraction_domain(destination) == set(members), "final extraction domain mismatch")


def audit(spec, spec_path):
    need(spec.get("schema") == "native-artifact-byte-audit-input-v1", "unknown audit input schema")
    pins = spec["pins"]
    for key in ("tested_head", "tested_tree", "evidence_commit", "evidence_tree", "evidence_subtree", "receipt_git_blob", "fixed_execution_root", "observed_main"):
        hexpin(pins.get(key), 40, "missing or invalid pin: " + key)
    for key in ("zip_sha256", "receipt_sha256"):
        hexpin(pins.get(key), 64, "missing or invalid pin: " + key)
    for key in ("run_id", "attempt", "artifact_id", "zip_bytes", "artifact_files"):
        need(type(pins.get(key)) is int and pins[key] > 0, "missing or invalid integer pin: " + key)
    safe_name(pins["evidence_prefix"])
    paths = {key: (spec_path.parent / value).absolute() for key, value in spec["paths"].items()}
    raw = {key: regular_bytes(paths[key]) for key in ("mcp_bundle", "fixed_bindings", "receipt", "zip")}
    need(len(raw["zip"]) == pins["zip_bytes"] and sha(raw["zip"]) == pins["zip_sha256"], "ZIP raw bytes/digest mismatch")
    need(blob(raw["receipt"]) == pins["receipt_git_blob"] and sha(raw["receipt"]) == pins["receipt_sha256"], "receipt raw bytes/digest mismatch")
    bundle, fixed, receipt = (parse(raw[key]) for key in ("mcp_bundle", "fixed_bindings", "receipt"))
    run, artifact, job = check_observation_metadata(bundle, fixed, pins)
    need(bundle["receipt_blob"] == pins["receipt_git_blob"] and bundle["receipt_content"].encode("utf-8") == raw["receipt"], "receipt is not exact MCP blob bytes")
    need(int(receipt["run_id"]) == pins["run_id"] and int(receipt["attempt"]) == pins["attempt"], "receipt run/attempt mismatch")
    need(receipt["tested_head"] == pins["tested_head"], "receipt candidate mismatch")
    need(receipt["fixed_execution_root"] == pins["fixed_execution_root"], "receipt Native execution root mismatch")
    need(receipt["observed_main_at_publication"] == pins["observed_main"], "receipt publication main mismatch")
    if "verification_head" in receipt:
        need(receipt["verification_head"] == pins["tested_head"], "receipt verification head mismatch")
    if job is not None:
        need(job["runner_name"] == receipt["runner"], "receipt/job runner mismatch")
    git_files = evidence_tree(bundle, fixed, pins)
    need("receipt.json" in git_files and git_files["receipt.json"]["sha"] == pins["receipt_git_blob"] and git_files["receipt.json"]["size"] == len(raw["receipt"]), "receipt Git binding mismatch")
    need(type(receipt["files"]) is dict and len(receipt["files"]) == pins["artifact_files"], "receipt file count mismatch")
    for name, digest in receipt["files"].items():
        safe_name(name)
        hexpin(digest, 64, "invalid receipt member SHA256")
    expected_names = set(receipt["files"])
    need(set(git_files) == expected_names | {"receipt.json"} and "receipt.json" not in expected_names, "receipt/Git exact file domain mismatch")
    members = {}
    result = None
    with zipfile.ZipFile(io.BytesIO(raw["zip"])) as zipped:
        infos, seen = {}, set()
        for info in zipped.infolist():
            name = safe_name(info.filename.rstrip("/") if info.is_dir() else info.filename)
            need(name not in seen, "duplicate ZIP file/directory path")
            seen.add(name)
            need(not info.flag_bits & 1, "encrypted ZIP member")
            mode = stat.S_IFMT(info.external_attr >> 16)
            need(mode in (0, stat.S_IFREG, stat.S_IFDIR), "unsupported ZIP member mode")
            need(mode != stat.S_IFDIR or info.is_dir(), "ZIP file marked as directory")
            if info.is_dir():
                need(info.file_size == 0, "nonempty ZIP directory")
            else:
                infos[name] = info
        need(set(infos) == expected_names, "ZIP/receipt exact file domain mismatch")
        # Bound expanded size to the pinned Git sizes, before decompression.
        need(all(infos[name].file_size == git_files[name]["size"] for name in infos), "ZIP/Git member size mismatch")
        need(sum(info.file_size for info in infos.values()) <= spec.get("max_expanded_bytes", 2 * 1024**3), "expanded archive exceeds local audit limit")
        need(zipped.testzip() is None, "ZIP CRC failure")
        for name in sorted(infos):
            data = zipped.read(infos[name])
            digest, git_blob = sha(data), blob(data)
            need(digest == receipt["files"][name], "member SHA256 mismatch: " + name)
            need(git_blob == git_files[name]["sha"], "member Git blob mismatch: " + name)
            members[name] = {"bytes": len(data), "sha256": digest, "git_blob": git_blob}
            if name == "r66-r17-result.json":
                result = parse(data)
                if bundle.get("result_content") is not None:
                    need(data == bundle["result_content"].encode("utf-8") and git_blob == bundle["result_blob"], "result exact MCP blob mismatch")
        verify_or_extract(zipped, infos, paths["extract"], members)
    if result is not None:
        for key in ("status", "verification_head", "main_blob", "boot", "source_pins", "candidate_config", "cycle_records", "outcomes_sha256", "outcome_audit_sha256", "parse_plan_sha256", "child_plan_sha256"):
            if key in result:
                need(key in receipt and receipt[key] == result[key], "receipt/result mismatch: " + key)
    preserved = {key: receipt[key] for key in ("status", "verification_step_outcome", "boot", "runner", "obstructions", "candidate_config", "candidate_live_executed", "full_original_native_oracle_completed", "candidate_original_native_oracle_completed", "control_original_native_oracle_completed", "performance_certified", "candidate_certified", "current_main_certified", "independent_runner_certified", "current_native_execution_eligibility", "full_adoption_gate_satisfied", "execution_permission", "authority") if key in receipt}
    return {
        "schema": "native-artifact-byte-audit-v1",
        "status": "PASS",
        "scope": "Saved GitHub MCP metadata, immutable archive, receipt, Git objects and extracted bytes only; no Native reexecution or qualification performed by this audit.",
        "pins": pins,
        "CI_status": run["status"], "CI_conclusion": run["conclusion"],
        "job_id": job.get("id") if job else None,
        "job_status": job.get("status") if job else "NO_DATA",
        "job_conclusion": job.get("conclusion") if job else "NO_DATA",
        "artifact_metadata_digest_match": True,
        "receipt_exact_mcp_bytes_match": True,
        "CRC": "PASS", "artifact_files": len(members),
        "git_files_including_receipt": len(git_files),
        "sha256_matches": len(members), "git_blob_matches": len(members),
        "extracted_byte_matches": len(members), "exact_domains_match": True,
        "all_observed_tree_objects_recomputed": True,
        "git_file_modes": ["100644"], "mcp_git_subtree_truncated": False,
        "evidence_status_preserved": preserved,
        "result_present": result is not None,
        "result_status": result.get("status") if result is not None else "NO_DATA",
        "source_input_sha256": {key: sha(data) for key, data in raw.items()},
        "mcp_current_state_reobserved_by_this_script": False,
        "native_reexecution_performed": False,
        "native_qualification_certified_by_this_audit": False,
        "independent_runner_certified_by_this_audit": False,
        "current_main_certified_by_this_audit": False,
        "execution_permission_granted_by_this_audit": False,
        "members": members,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--spec", required=True, type=Path)
    args = parser.parse_args()
    spec_path = args.spec.absolute()
    spec_raw = regular_bytes(spec_path)
    spec = parse(spec_raw)
    output = (spec_path.parent / spec["paths"]["output"]).absolute()
    need(not output.exists() and not output.is_symlink(), "audit output already exists; overwrite forbidden")
    try:
        result = audit(spec, spec_path)
        code = 0
    except Exception as exc:
        result = {"schema": "native-artifact-byte-audit-v1", "status": "FAILURE", "error_type": type(exc).__name__, "failed_check": str(exc), "native_qualification_certified_by_this_audit": False, "execution_permission_granted_by_this_audit": False}
        code = 2
    result.update(audit_time_UTC=datetime.datetime.now(datetime.timezone.utc).isoformat(), spec_sha256=sha(spec_raw), auditor_sha256=sha(Path(__file__).read_bytes()), auditor_git_blob=blob(Path(__file__).read_bytes()))
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("x", encoding="utf-8") as stream:
        json.dump(result, stream, ensure_ascii=False, sort_keys=True, indent=2)
        stream.write("\n")
    print(json.dumps({key: result[key] for key in ("status", "artifact_files", "git_files_including_receipt", "CRC", "result_status", "failed_check") if key in result}, sort_keys=True))
    return code


if __name__ == "__main__":
    sys.exit(main())
