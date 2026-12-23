"""Verify an isolated extension's independent evidence against this integration tree.

A PR link only locates evidence. Never execute files from an evidence archive.
Unknown templates, changed inputs and unavailable evidence require normal Lake.
"""
import base64
import hashlib
import io
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time
import zipfile

import ci_verified_lean_project_cache_v1 as cache
from ci_verified_lean_project_cache_v1 import api, need, REPO, REPO_ID

ROOT = Path.cwd()
MAIN = ".github/workflows/lean-formal-validation.yml"
LEAF = r"formal/KUOS/Architecture/(QiC60[A-Za-z0-9]+V7_\d+|DependentOriginationEtaV\d+)\.lean"
MEMBERS = set(("base.txt proposal.txt candidate-blob.txt candidate.lean parent.lean "
               "locked-dependencies.json lean-version.log direct-axioms.json "
               "direct-receipt.json closure.txt").split())
# Reviewed producer programs at e84a3bc4 (Qi) and e1f59a7f (DO).
# Fingerprints cover both jobs, not just step names or self-reported status.
TEMPLATES = {"qi": "e9567b76d02947a1effdfd54faab693b65a5fafebcd5a6b34ac2d8ce778d5062", "do": "7f0eabd0cb8c9d041989ced4d73a5d3a24e4f1763539f6d7bcf75a5897067760"}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    return cache.git(ROOT, *args)


def fingerprint(program):
    """Mask bounded data fields, preserving executable control flow and flags."""
    substitutions = [
        (r"^run-name: [a-zA-Z0-9 ._-]+$", "run-name: title"),
        (r"^      - validation/[a-z0-9-]+$", "      - validation/branch"),
        (r"^      - name: [a-zA-Z0-9 ._-]+$", "      - name: step"),
        (r"(?<![a-zA-Z0-9])(?:[a-f0-9]{64}|[a-f0-9]{40})(?![a-zA-Z0-9])", "HEX"),
        (r"\b[0-9]{7,13}\b", "NUMBER"),
        (r"QiC60[A-Za-z0-9]+V7_\d+", "QiModule"),
        (r"(?:DependentOriginationEta|VerifyDOEta)V\d+", "DoModule"),
        (r"(?:QI_V|DO_ETA_V)\d+_R\d+", "VERSION"),
        (r"(?<=QI_V)\d+", "PARENT"),
        (r"(?<=[vV])\d{2,4}\b", "VERSION"),
        (r"(?<=-r)\d+(?=-)", "REV"),
        (r"\b[a-z][a-z_]+_direct_lean(?=\x22:True)", "result_direct_lean"),
        (r"(?<=let mut pending : List Name := )\[`[\w.]+(?:, `[\w.]+)*\]", "[declarations]"),
        (r'(?<=assert names==)\["[\w.]+"(?:, ?"[\w.]+")*\]', "[names]"),
        (r"(?<=len\(set\(names\)\) == )\d+|(?<=len\(m\)==)\d+|(?<=\"all_declarations\":)\d+", "COUNT"),
        (r"(?<=#check KUOS.Architecture.DoModule\.)\w+", "theorem"),
    ]
    for pattern, replacement in substitutions:
        program = re.sub(pattern, replacement, program, flags=re.M)
    return sha(program.rstrip().encode())


def producer(run, base, path, blob, family):
    head = run["head_sha"]
    wf = run["path"]
    need(re.fullmatch(r"\.github/workflows/[a-z0-9-]+\.yml", wf), "producer path")
    commit = api("commits/" + head)
    need([p["sha"] for p in commit["parents"]] == [base], "producer parent")
    files = commit["files"]
    need(len(files) == 2 and all(f["status"] == "added" for f in files)
         and {f["filename"] for f in files} == {path, wf}, "producer delta")
    blobs = {f["filename"]: f["sha"] for f in files}
    need(blobs[path] == blob, "producer source")
    spec = api("git/blobs/" + blobs[wf])
    program = base64.b64decode(spec["content"]).decode()
    need(fingerprint(program) == TEMPLATES[family], "unreviewed validation workflow")
    need(program.count('target="' + path + '"') == 2 and
         program.count('cp "proposal/' + path + '" "$out/candidate.lean"') == 2 and
         program.count('worktree add --detach "$GITHUB_WORKSPACE/canonical" ' + base + '\n') == 2,
         "validation input binding")
    return blobs[wf]


def read_zip(data):
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        entries = z.infolist()
        need(len(entries) == len(set(z.namelist())) <= 1024 and
             sum(i.file_size for i in entries) <= 96 * 1024**2, "archive bounds")
        return {k: z.read(k) for k in z.namelist() if k in MEMBERS or
                k in {"independent-receipt.json", "mcp-axioms.json", "sandbox.zip", "parents.json"}}


def verify_bytes(data, sandbox_hash, source, blob, head, runners, family):
    files = read_zip(data)
    r = json.loads(files["independent-receipt.json"])
    digest = r.pop("receipt_digest")
    need(sha(json.dumps(r, sort_keys=True, separators=(",", ":")).encode()) == digest,
         "receipt digest")
    pattern = r"QI_V\d+" if family == "qi" else r"DO_ETA_V\d+_R\d+"
    need(re.fullmatch(pattern + "_INDEPENDENT_GREEN", r["status"])
         and r["actual_mcp_evaluation"] is True and r["independent_ci"] is True,
         "independent status")
    need(0 < runners[0] != runners[1] > 0 and
         [r["sandbox_runner"], r["independent_runner"]] == runners, "runner identity")
    need(sha(files["sandbox.zip"]) == sandbox_hash == r["sandbox_zip_sha256"], "sandbox binding")
    sandbox = read_zip(files["sandbox.zip"])
    compared = r["exact_compared_members"]
    need(set(compared) == MEMBERS | ({"parents.json"} if family == "do" else set()), "coverage")
    for k, h in compared.items():
        need(files[k] == sandbox[k] and sha(files[k]) == h, "member " + k)
    base = r["base"]
    need(cache.HEX40.fullmatch(base) and files["base.txt"].decode().strip() == base and
         files["proposal.txt"].decode().strip() == head == r["candidate_head"] and
         files["candidate-blob.txt"].decode().strip() == blob == r["candidate_blob"] and
         source == files["candidate.lean"] and sha(source) == r["source_sha256"], "source binding")
    pins = json.loads(Path("lake-manifest.json").read_bytes())["packages"]
    need(json.loads(files["locked-dependencies.json"]) ==
         {p["name"]: p["rev"] for p in pins if p["type"] == "git"} and
         b"4.30.0-rc2" in files["lean-version.log"], "pins")
    axes, mcp = r["axioms"], r["mcp_axioms"]
    names = re.findall(r"^#print axioms ([\w.']+)[ \t]*$", source.decode(), re.M)
    thms = re.findall(r"^[ \t]*(?:theorem|lemma)\s+([\w.']+)", source.decode(), re.M)
    need(len(names) == len(axes) == r["all_declarations"] and set(names) == set(axes)
         and axes == json.loads(files["direct-axioms.json"])
         and all(set(v) <= {"propext", "Classical.choice", "Quot.sound"} for v in axes.values())
         and mcp and mcp == json.loads(files["mcp-axioms.json"])
         and set(thms) == set(mcp) and all(axes[k] == v for k, v in mcp.items()), "axiom audit")
    closure = files["closure.txt"]
    need(closure.startswith(b"DEP ") and not re.search(rb"Gray|GradedThreeCell|F51|F77|PhaseRecon|sorryAx|native_decide", closure, re.I), "dependency audit")
    need(not re.search(rb"\b(sorry|admit|axiom|native_decide|sorryAx)\b", source), "proof hole")
    return base, digest


def successful(run, head, branch):
    need(run["repository"]["id"] == run["head_repository"]["id"] == REPO_ID
         and run["head_sha"] == head and run["head_branch"] == branch
         and run["event"] == "push" and run["status"] == "completed"
         and run["conclusion"] == "success", "run provenance")


def evidence(run_id, path, parent):
    run = api(f"actions/runs/{run_id}")
    head, branch = run["head_sha"], run["head_branch"]
    successful(run, head, branch)
    need(run["id"] == run_id and run["run_attempt"] == 1 and
         branch.startswith("validation/"), "validation attempt")
    jobs = api(f"actions/runs/{run_id}/attempts/1/jobs")
    by_name = {j["name"]: j for j in jobs["jobs"]}
    need(jobs["total_count"] == 2 and set(by_name) == {"sandbox", "independent"}
         and all(j["head_sha"] == head and j["conclusion"] == "success"
                 for j in by_name.values()), "two successful jobs")
    artifacts = api(f"actions/runs/{run_id}/artifacts")
    need(artifacts["total_count"] == 2, "artifact count")
    def artifact(job):
        item, = [a for a in artifacts["artifacts"] if
                 a["name"].endswith(f"-{job}-{run_id}-1")]
        need(item["expired"] is False and item["workflow_run"]["id"] == run_id
             and item["workflow_run"]["head_sha"] == head
             and re.fullmatch(r"sha256:[0-9a-f]{64}", item["digest"])
             and 0 < item["size_in_bytes"] <= 24 * 1024**2, "artifact metadata")
        return item
    a, b = artifact("sandbox"), artifact("independent")
    with tempfile.TemporaryDirectory() as tmp:
        archive = Path(tmp) / "receipt.zip"
        cache.download_zip(dict(artifact_id=b["id"], artifact_size=b["size_in_bytes"],
                                artifact_digest=b["digest"][7:]), archive)
        blob = git("rev-parse", "HEAD:" + path)
        family = "qi" if Path(path).name.startswith("Qi") else "do"
        base, digest = verify_bytes(archive.read_bytes(), a["digest"][7:],
                                    Path(path).read_bytes(), blob, head,
                                    [by_name[k]["runner_id"] for k in ("sandbox", "independent")],
                                    family)
    workflow_blob = producer(run, base, path, blob, family)
    if base != parent:
        diff = api(f"compare/{base}...{parent}?per_page=1")
        need(diff["status"] == "ahead" and diff["merge_base_commit"]["sha"] == base
             and len(diff["files"]) == 1 and diff["files"][0]["filename"] == cache.PUBLISHER
             and diff["files"][0]["status"] == "modified", "changed input scope")
    return dict(validation_run=run_id, validation_head=head, validation_base=base,
                workflow_blob=workflow_blob, candidate_blob=blob, receipt_digest=digest,
                artifact=b["id"], source=path, parent=parent)


def leaf(parent, selection=None):
    delta = git("diff", "--no-renames", "--name-status", parent, "HEAD")
    match = re.fullmatch("A\t(" + LEAF + ")", delta)
    need(match, "not one added extension")
    path, stem = match.groups()
    need(git("ls-tree", "HEAD", "--", path).startswith("100644 blob "), "file mode")
    if selection is not None:
        target = ["KUOS.Architecture." + stem]
        need(selection["full_audit_required"] is False and selection["lean_required"] is True
             and selection["lean_targets"] == target
             and selection.get("lean_execution_targets", target) == target, "target scope")
    # The pre-existing proof tree must not name the new extension anywhere.
    proc = subprocess.run(["git", "grep", "-q", "-F", stem, parent, "--",
                           "formal", "lean", "lakefile.toml"])
    need(proc.returncode == 1, "public or existing reference")
    return path


def public_parent(parent, validation_base):
    runs = api(f"actions/workflows/lean-formal-validation.yml/runs?event=push&branch=main&head_sha={parent}")
    # evidence() permits a different base only for a cache-publisher-only
    # delta. That workflow does not itself trigger the main Lean job.
    if runs["total_count"] == 0 and parent != validation_base:
        parent = validation_base
        runs = api(f"actions/workflows/lean-formal-validation.yml/runs?event=push&branch=main&head_sha={parent}")
    run, = runs["workflow_runs"]
    successful(run, parent, "main")
    need(run["path"] == MAIN, "parent validation workflow")
    jobs = api(f"actions/runs/{run['id']}/attempts/{run['run_attempt']}/jobs")
    job, = jobs["jobs"]
    need(job["conclusion"] == "success" and job["head_sha"] == parent, "parent main job")
    passed = {s["name"] for s in job["steps"] if s["conclusion"] == "success"}
    # Induction over direct parents. Each reuse requires this same workflow,
    # a single unreferenced addition and a verified parent, down to a real build.
    built = {"Compile pinned Lean 4 target without rewriting dependencies",
             "Verify complete public root outputs and record frontier duration"} <= passed
    need(built or "Confirm verified public root reuse" in passed, "parent root evidence")
    roots = json.loads(subprocess.check_output(["python3", "scripts/check_public_proof_roots.py"]))
    need(roots["ok"] is True and roots["published_roots"] == 107, "public roots")
    return run["id"]


def locate(body):
    links = re.findall(r"https://github\.com/itakura-hidetoshi/KuuOS/actions/runs/(\d+)\b", body)
    need(links, "no evidence link")
    return int(links[-1])


def verify():
    started = time.monotonic()
    event = json.loads(Path(os.environ["GITHUB_EVENT_PATH"]).read_bytes())
    tip = os.environ["GITHUB_SHA"]
    need(os.environ["GITHUB_REPOSITORY"] == REPO, "repository")
    parent, child = git("show", "-s", "--format=%P", tip).split()
    main = os.environ["GITHUB_EVENT_NAME"] == "push"
    if main:
        need(event["before"] == parent and event["ref"] == "refs/heads/main", "main delta")
        number = re.match(r"Merge pull request #(\d+) ", git("log", "-1", "--format=%s"))[1]
        pr = api("pulls/" + number)
        need(pr["merged"] and pr["merge_commit_sha"] == tip, "published PR")
        selection = None
    else:
        need(os.environ["GITHUB_EVENT_NAME"] == "pull_request", "event")
        pr = event["pull_request"]
        need(pr["base"]["sha"] == parent and pr["head"]["sha"] == child, "test merge")
        selection = json.loads(Path("artifacts/selection/selection.json").read_bytes())
    need(pr["base"]["ref"] == "main" and pr["head"]["repo"]["id"] == REPO_ID, "branch")
    path = leaf(parent, selection)
    scope = cache.local_scope(ROOT, tip)
    record = evidence(locate(pr["body"]), path, parent)
    if main:
        record["public_parent_run"] = public_parent(parent, record["validation_base"])
    record.update(integration_sha=tip, scope=cache.digest(scope),
                  elapsed_seconds=round(time.monotonic() - started, 3),
                  mode="verified-independent-reuse", lean_recompiled=False)
    if selection is not None:
        record["selection_digest"] = sha(Path("artifacts/selection/selection.json").read_bytes())
    return record


def confirm():
    """Bind the checked bytes to the exact selected job, independently of caches."""
    raw = Path(os.environ["REUSE_RECORD"]).read_bytes()
    need(sha(raw) == os.environ["RECORD_DIGEST"], "evidence changed")
    r = json.loads(raw)
    selection = Path(os.environ["KUUOS_CI_SELECTION"]).read_bytes()
    need(r["mode"] == "verified-independent-reuse" and r["lean_recompiled"] is False
         and r["selection_digest"] == sha(selection), "selection changed")
    tip = os.environ["GITHUB_SHA"]
    need(tip == r["integration_sha"] and git("rev-parse", "HEAD^1") == r["parent"]
         and cache.digest(cache.local_scope(ROOT, tip)) == r["scope"], "integration changed")
    path = leaf(r["parent"], json.loads(selection))
    need(path == r["source"] and git("rev-parse", "HEAD:" + path) == r["candidate_blob"],
         "target changed")
    print(json.dumps(r, sort_keys=True))


if __name__ == "__main__":
    if sys.argv[1:] == ["--confirm"]:
        confirm()
        raise SystemExit(0)
    try:
        result = verify()
    except Exception as exc:
        print("Lake required:", type(exc).__name__, str(exc) if isinstance(exc, cache.Miss) else "")
        raise SystemExit(1) from None
    print(json.dumps(result, sort_keys=True))
    Path(os.environ["REUSE_RECORD"]).write_text(json.dumps(result, sort_keys=True))
