#!/usr/bin/env python3
"""Independent v0.9 construction-mechanism replay audit; no proof authority.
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
PROPOSAL = "5da6c4359dd0206263a409af53451fd003b604e9"
SOURCE_BLOBS = {
    "scripts/qi_v681_current_kernel_packet_v09_r1.py": "be8146379a6f9face7bcbfa9393715ea8e67e4f9",
    "runtime/kuuos_codeai_prior_proof_kernel_memory_v0_9.py": "754d44813f5ca1ef78fbe1c018b79f7609e811ee",
    "runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_9.py": "bf8b2cd76e3058d529e276afe5463215c6254a8f",
    ".github/workflows/qi-v681-current-kernel-packet-v09-r1.yml": "76dbf9bdfb8b9119feb86c6515fe39b3a8dd1272",
}
EXACT_MAP = "b4d3dd5f80c36711323908441d7daa04e1d9c97938f2b2af43df8fe172d460e3"
META_MAP = "ac7ce57dc4f88f88ab5d7f18b6b091f4058647cbd8e817fdc71f7f17927bc6cf"
ALL_MAP = "ed9588e5e9d03b0ca6c4f41e39210ea92af08581a13214eff4bcdb4ea5785f79"
CATALOG = "0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
PACKET = "f4edff15c5d1e5de6e0c44b9925049f9b3874467fab36b14038f4b8af97f3877"
PREDECESSOR = "72b9ba15b07b4a9527de8e767c2cfd4a48976b2466ecd10509f997e2d5f5a6ba"
COMP = "286bef3dd42c383788e8b6edfd704c428761d1140a305d2343eb0ec1ac1de827"
CONSTRUCTION = "8939d2aa761944a9743cb2585f19004a61a5e4fffa9ea315ebd08a8c8df6960f"
ZIP_SHA = "4736aefc6a8e508fae3468557a5774966273505164fa6d811ba290c1f86ff6f0"
RUN, JOB, ARTIFACT = 49118870036, 151095322373, 16678396821
NO_AUTHORITY = {k: False for k in ("candidate_generated", "research_admission_granted",
    "proof_authority", "novelty_certified", "execution_authority", "merge_authority",
    "full_transitive_proof_dependencies_verified", "mathematical_review_complete",
    "external_model_called")}
T = Path(os.environ["RUNNER_TEMP"])
E = T / "qi-v681-packet-v09"
A = T / "qi-v681-packet-v09-independent"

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
    commit = read(A / "construction-git-commit.json")
    proposal_tree = git(proposal, "rev-parse", "HEAD^{tree}")
    need(commit["sha"] == PROPOSAL and commit["tree"]["sha"] == proposal_tree,
         "authoritative Git object tree binding")
    need(all(git(proposal, "rev-parse", "HEAD:"+p) == h and
             git(proposal, "hash-object", p) == h for p,h in SOURCE_BLOBS.items()),
         "fixed source blobs and actual bytes")
    need(git(proposal, "rev-parse", "HEAD") == PROPOSAL and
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
         art["workflow_run"]["head_sha"] == PROPOSAL and art["size_in_bytes"] == 363139 and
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
    path = T / "qi-v681-packet-v09-original.zip"
    need(path.stat().st_size == 363139 and hash_bytes(path.read_bytes()) == ZIP_SHA, "original ZIP")
    with zipfile.ZipFile(path) as z:
        names = z.namelist()
        need(len(names) == len(set(names)) == 47 and z.testzip() is None, "47 CRC")
        need(digest({n:hash_bytes(z.read(n)) for n in names}) == ALL_MAP, "all member map")
        need(set(names) == {p.name for p in E.iterdir() if p.is_file()}, "identical output inventory")
        J = lambda name: json.loads(z.read(name))
        p, c, i = (J(n) for n in ("current-kernel-packet-v0_9-r1.json",
                       "packet-construction-receipt.json", "independent-comparison.json"))
        need(digest(p) == PACKET and len(p["observations"]) == 52 and
             p["predecessor_packet_digest"] == PREDECESSOR and p["source_head"] == BASE and
             p["source_tree"] == TREE and p["catalog_digest"] == CATALOG and
             p["independent_comparison_digest"] == COMP, "original packet")
        receipt(c, CONSTRUCTION)
        receipt(i, COMP)
        need(c["status"] == "QI_V681_CURRENT_KERNEL_PACKET_V09_R1_GREEN" and
             c["packet_digest"] == PACKET and c["selected_count"] == 52 and
             c["old_count"] == 38 and c["new_count"] == 14 and c["subject_recall_count"] == 6 and
             c["refusal_count"] == len(c["refusals"]) == 11 and
             c["synthetic_provider_calls"] == 1 and c["synthetic_provider_candidate_count"] == 0 and
             c["packet_gate_independent_ci"] is False and
             all(c[k] is False for k in NO_AUTHORITY), "original mechanism boundaries")
        meta = {"main-ref.json": ("ref", "object")}
        for n in ("sandbox", "independent", "predecessor", "predecessor_mechanism", "catalog"):
            meta[n + "-run.json"] = ("id", "head_sha", "status", "conclusion", "run_attempt")
            meta[n + "-artifact.json"] = ("id", "digest", "size_in_bytes", "workflow_run", "expired")
        for n in ("sandbox", "independent", "predecessor", "predecessor_mechanism"):
            meta[n + "-job.json"] = ("id", "run_id", "head_sha", "run_attempt", "runner_id", "conclusion")
        need(len(meta) == 15 and set(meta) <= set(names), "metadata inventory")
        exact = {}
        for n in names:
            if n in meta:
                old, new = J(n), read(E / n)
                need(all(old[k] == new[k] for k in meta[n]), "stable API identity " + n)
            else:
                old, new = z.read(n), (E / n).read_bytes()
                need(old == new, "deterministic output bytes " + n)
                exact[n] = hash_bytes(new)
        need(len(exact) == 32 and digest(exact) == EXACT_MAP, "32 exact outputs and fixed map")
        need(digest({n:{k:J(n)[k] for k in fields} for n,fields in meta.items()}) == META_MAP,
             "15 fixed API identity map")
        need(J("subject-current-recall-4.json")["status"] == "HOLD_LEXICAL_RECALL",
             "hyperdescent unresolved")
        result = dict(status="QI_V681_V09_CONSTRUCTION_MECHANISM_INDEPENDENT_GREEN",
            source_head=BASE, source_tree=TREE, proposal_head=PROPOSAL, proposal_tree=proposal_tree,
            replay_head=own_sha, replay_tree=git(harness, "rev-parse", "HEAD^{tree}"),
            catalog_digest=CATALOG, packet_digest=PACKET, predecessor_packet_digest=PREDECESSOR,
            original_construction_receipt_digest=CONSTRUCTION, kernel_independent_receipt_digest=COMP,
            original_zip_sha256=ZIP_SHA, original_zip_crc_count=47, exact_output_count=len(exact),
            exact_output_map_digest=EXACT_MAP, stable_api_identity_digest=META_MAP,
            source_blob_pins=SOURCE_BLOBS,
            exact_output_sha256=exact, stable_api_identity_count=len(meta), stable_api_fields=meta,
            construction_run=RUN, construction_job=JOB, construction_runner=job["runner_id"],
            replay_run=own_run, replay_job=actual["id"], replay_runner=actual["runner_id"],
            replay_attempt=own_attempt, packet_gate_independent_ci=True, selected_count=52,
            old_count=38, new_count=14, subject_recall_count=6, refusal_count=11,
            synthetic_provider_calls=1, synthetic_provider_candidate_count=0, **NO_AUTHORITY)
        result["receipt_digest"] = digest(result)
        save("mechanism-independent-receipt.json", result)
        print("QI_V681_V09_INDEPENDENT", json.dumps(result, sort_keys=True), flush=True)

if __name__ == "__main__":
    try:
        audit(*(Path(x).resolve() for x in sys.argv[1:4]))
    except Exception as exc:
        save("mechanism-independent-failure.json", {"status": "HOLD", "obstruction": repr(exc), **NO_AUTHORITY})
        raise
