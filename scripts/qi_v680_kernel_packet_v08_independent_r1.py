#!/usr/bin/env python3
"""Independent v0.8 construction-mechanism replay audit; no proof authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
import os
import subprocess
import sys
import zipfile
from pathlib import Path

BASE = "393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE = "fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
PROPOSAL = "1608017164336aa0db2b0275d3282d2f5cfb16c4"
PROPOSAL_TREE = "270dcbc630a1f9ff8b2fcd7c6b67042733d35112"
CATALOG = "0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
PACKET = "72b9ba15b07b4a9527de8e767c2cfd4a48976b2466ecd10509f997e2d5f5a6ba"
PREDECESSOR = "bbda8d33d1c98fc893c886f874ab9d568adc6862fc4a8a58a728d5511c088c71"
COMP = "ed23799c599b38d3fff923ea3c9712a9f24d4f1f10e00080c2d2ccb79e82d315"
CONSTRUCTION = "e8458dddbab2bdf46eeb7faeae6cd131cfd9a858ebf632486986214948fe43c7"
ZIP_SHA = "a2456347a2a77e550ff7b5984b562773e8d6dc122154bdee63c57109ace67b7b"
RUN, JOB, ARTIFACT = 49102333311, 151043084559, 16671007405
NO_AUTHORITY = {k: False for k in ("candidate_generated", "research_admission_granted",
    "proof_authority", "novelty_certified", "execution_authority", "merge_authority",
    "full_transitive_proof_dependencies_verified", "mathematical_review_complete",
    "external_model_called")}
T = Path(os.environ["RUNNER_TEMP"])
E = T / "qi-v680-packet-v08"
A = T / "qi-v680-packet-v08-independent"

def need(ok, why):
    if not ok:
        raise ValueError("HOLD: " + why)

def digest(obj):
    return hashlib.sha256(json.dumps(obj, sort_keys=True, ensure_ascii=False,
        separators=(",", ":")).encode()).hexdigest()

def hash_bytes(b):
    return hashlib.sha256(b).hexdigest()

def read(p):
    return json.loads(p.read_bytes())

def save(name, obj):
    with (A / name).open("x", encoding="utf-8") as f:
        json.dump(obj, f, sort_keys=True, ensure_ascii=False, indent=2)
        f.write("\n")

def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()

def receipt(obj, expected):
    need(obj["receipt_digest"] == expected ==
        digest({k: v for k, v in obj.items() if k != "receipt_digest"}), "receipt digest")

def audit(proposal, canonical, harness):
    need(git(proposal, "rev-parse", "HEAD") == PROPOSAL and
         git(proposal, "rev-parse", "HEAD^{tree}") == PROPOSAL_TREE and
         not git(proposal, "status", "--porcelain", "--untracked-files=no"), "fixed construction source")
    need(git(canonical, "rev-parse", "HEAD") == BASE and
         git(canonical, "rev-parse", "HEAD^{tree}") == TREE and
         not git(canonical, "status", "--porcelain", "--untracked-files=no"), "fixed canonical")
    own_sha = os.environ["GITHUB_SHA"]
    own_run, own_attempt = int(os.environ["GITHUB_RUN_ID"]), int(os.environ["GITHUB_RUN_ATTEMPT"])
    need(own_run != RUN and git(harness, "rev-parse", "HEAD") == own_sha, "fresh replay")
    run, art, job = (read(A / n) for n in ("construction-run.json", "construction-artifact.json", "construction-job.json"))
    need(run["id"] == RUN and run["head_sha"] == PROPOSAL and run["status"] == "completed" and
         run["conclusion"] == "success" and run["run_attempt"] == 1, "construction run")
    need(art["id"] == ARTIFACT and art["workflow_run"]["id"] == RUN and
         art["workflow_run"]["head_sha"] == PROPOSAL and art["size_in_bytes"] == 319133 and
         art["digest"] == "sha256:" + ZIP_SHA and not art["expired"], "construction artifact")
    need(job["id"] == JOB and job["run_id"] == RUN and job["head_sha"] == PROPOSAL and
         job["conclusion"] == "success" and job["run_attempt"] == 1, "construction job")
    jobs = read(A / "replay-jobs.json")["jobs"]
    own = [j for j in jobs if j["name"] == os.environ["GITHUB_JOB"] and
           j["run_id"] == own_run and j["head_sha"] == own_sha and j["run_attempt"] == own_attempt]
    need(len(own) == 1 and own[0]["status"] == "in_progress", "actual replay job")
    actual = own[0]
    need(isinstance(job["runner_id"], int) and isinstance(actual["runner_id"], int) and
         job["runner_id"] > 0 and actual["runner_id"] > 0 and
         actual["runner_id"] != job["runner_id"] and actual["id"] != JOB, "distinct actual runner")
    path = T / "qi-v680-packet-v08-original.zip"
    need(path.stat().st_size == 319133 and hash_bytes(path.read_bytes()) == ZIP_SHA, "original ZIP")
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        need(len(names) == len(set(names)) == 37 and z.testzip() is None, "37 CRC")
        need(set(names) == {p.name for p in E.iterdir() if p.is_file()}, "identical output inventory")
        J = lambda name: json.loads(z.read(name))
        p, c, i = (J(n) for n in ("current-kernel-packet-v0_8-r1.json",
                       "packet-construction-receipt.json", "independent-comparison.json"))
        need(digest(p) == PACKET and len(p["observations"]) == 38 and
             p["predecessor_packet_digest"] == PREDECESSOR and p["source_head"] == BASE and
             p["source_tree"] == TREE and p["catalog_digest"] == CATALOG and
             p["independent_comparison_digest"] == COMP, "original packet")
        receipt(c, CONSTRUCTION)
        receipt(i, COMP)
        need(c["status"] == "QI_V680_CURRENT_KERNEL_PACKET_V08_R1_GREEN" and
             c["packet_digest"] == PACKET and c["selected_count"] == 38 and
             c["old_count"] == 29 and c["new_count"] == 9 and c["subject_recall_count"] == 6 and
             c["refusal_count"] == len(c["refusals"]) == 11 and
             c["synthetic_provider_calls"] == 1 and c["synthetic_provider_candidate_count"] == 0 and
             c["packet_gate_independent_ci"] is False and
             all(c[k] is False for k in NO_AUTHORITY), "original mechanism boundaries")
        meta = {"main-ref.json": ("ref", "object")}
        for n in ("sandbox", "independent", "predecessor", "catalog"):
            meta[n + "-run.json"] = ("id", "head_sha", "status", "conclusion", "run_attempt")
            meta[n + "-artifact.json"] = ("id", "digest", "size_in_bytes", "workflow_run", "expired")
        for n in ("sandbox", "independent"):
            meta[n + "-job.json"] = ("id", "run_id", "head_sha", "run_attempt", "runner_id", "conclusion")
        need(len(meta) == 11 and set(meta) <= set(names), "metadata inventory")
        exact = {}
        for n in names:
            if n in meta:
                old, new = J(n), read(E / n)
                need(all(old[k] == new[k] for k in meta[n]), "stable API identity " + n)
            else:
                old, new = z.read(n), (E / n).read_bytes()
                need(old == new, "deterministic output bytes " + n)
                exact[n] = hash_bytes(new)
        need(len(exact) == 26, "26 exact outputs")
        need(J("subject-current-recall-4.json")["status"] == "HOLD_LEXICAL_RECALL",
             "hyperdescent unresolved")
        result = dict(status="QI_V680_V08_CONSTRUCTION_MECHANISM_INDEPENDENT_GREEN",
            source_head=BASE, source_tree=TREE, proposal_head=PROPOSAL, proposal_tree=PROPOSAL_TREE,
            replay_head=own_sha, replay_tree=git(harness, "rev-parse", "HEAD^{tree}"),
            catalog_digest=CATALOG, packet_digest=PACKET, predecessor_packet_digest=PREDECESSOR,
            original_construction_receipt_digest=CONSTRUCTION, kernel_independent_receipt_digest=COMP,
            original_zip_sha256=ZIP_SHA, original_zip_crc_count=37, exact_output_count=len(exact),
            exact_output_sha256=exact, stable_api_identity_count=len(meta), stable_api_fields=meta,
            construction_run=RUN, construction_job=JOB, construction_runner=job["runner_id"],
            replay_run=own_run, replay_job=actual["id"], replay_runner=actual["runner_id"],
            replay_attempt=own_attempt, packet_gate_independent_ci=True, selected_count=38,
            old_count=29, new_count=9, subject_recall_count=6, refusal_count=11,
            synthetic_provider_calls=1, synthetic_provider_candidate_count=0, **NO_AUTHORITY)
        result["receipt_digest"] = digest(result)
        save("mechanism-independent-receipt.json", result)
        print("QI_V680_V08_INDEPENDENT", json.dumps(result, sort_keys=True), flush=True)

if __name__ == "__main__":
    try:
        audit(*(Path(x).resolve() for x in sys.argv[1:4]))
    except Exception as exc:
        save("mechanism-independent-failure.json", {"status": "HOLD", "obstruction": repr(exc), **NO_AUTHORITY})
        raise
