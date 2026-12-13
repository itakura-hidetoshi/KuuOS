#!/usr/bin/env python3
"""Fresh v6.78 R2 repair admission through all original research gates.

The completed preflight and actual R1 Lean MCP failure remain unchanged.
This helper verifies their archived bytes, creates a new R2 repair intent,
and invokes the reviewed v0.6 -> v0.3 -> v0.2 -> v0.1 entry. The repair has
the same theorem statements and is not Lean-certified by CodeAI admission.
"""
from __future__ import annotations

import copy
from dataclasses import asdict
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time
import uuid
import zipfile

BASE = "dac30d758687068bb4b3816d3847077323d26aa1"
TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
LOOKUP_BLOB = "c08ca756a95909063fa88cd72b3a7adffec6e8ee"
WRAPPER_BLOB = "da012283d9d8f76e394741fdc4c28f3a185cca43"
OBSERVATION_BLOB = "6f9e8981da88de6925f0bfab1de66a54a687dfbe"
OBSERVATION_DIGEST = "a7ad5c920be8f303dcc0d7a62b51e9670bcb6aad919745765f3ebacd4e1cfcef"
PACKET_DIGEST = "2ba490addcc322542a267681f811232a4cfe73dcf688848bb40f5e80f43d1e35"
TARGET_PATH = "formal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityObstructionV6_78.lean"
NAMESPACE = "KUOS.Architecture.QiC60SharedEdgeV678"
SHORT_NAMES = ["selectedV678ZeroWeightStep", "selectedV678ZeroWeightEqToHom"]
GATE = {"run": 49049792262, "attempt": 1, "head": "a0c3ee00403f10c9b9e1834cd6ddbfbb116f04bf",
    "job": 150875830212, "runner": 1000449312, "artifact": 16649011058,
    "size": 114316, "sha256": "7331b9061f33c5208185f4dbdff1cb7cce051786b8db1b536a55696484fb1eaa", "crc_count": 19}
PREFLIGHT = {"run": 49051155452, "attempt": 1, "head": "75e4a7dd0cd2d4f9e6d5a9a86651ba34ed3ae13e",
    "job": 150880299734, "runner": 1000449317, "artifact": 16648534826,
    "size": 107893, "sha256": "6e17dcb8b194a16e8a53233ab219b609bf0ea2e69e9ec02d91dfb7dbea2f13d0", "crc_count": 28,
    "receipt_digest": "13be84c1642063c029efc15afc6548450a5bf9c02ed13f7cdb5489da950df17d"}
R1_FAILURE = {"run": 49052905217, "attempt": 1, "head": "dd799b213f181f773e228eb3cf780f1bc08936f6",
    "tree": "27ddaf219858546bb2417a390386387651a4e327", "job": 150885917708, "runner": 1000449322,
    "artifact": 16650314218, "size": 20005185,
    "sha256": "9d366b5b7dfea4d5d3505a9761a5c7d3064b8518e6d187b465598521fa2b5bcd", "crc_count": 226}
R1_SOURCE_SHA = "63c0516574eac4041196b9f51a1bb5076d5ea20930a13bcc3f8ef3b1789311cd"
R1_SOURCE_BLOB = "1386d134ac4a180208896e62d51b1d18a2e7a50d"
R1_PREFIX = "qi-v678-candidate-sandbox/"
R2_SOURCE_SHA = "b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e"
NO_AUTHORITY = {"proof_authority": False, "novelty_certified": False,
    "execution_authority": False, "merge_authority": False,
    "full_transitive_proof_dependencies_verified": False}


def need(ok, why):
    if not ok:
        raise ValueError("HOLD: " + why)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def digest(obj):
    return sha(json.dumps(obj, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode())


def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()


def save(out, name, obj):
    with (out / name).open("x", encoding="utf-8") as stream:
        json.dump(obj, stream, sort_keys=True, ensure_ascii=False, indent=2); stream.write("\n")


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec); sys.modules[name] = module; spec.loader.exec_module(module)
    return module


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()


def audit_archive(path, pin, meta):
    run, jobs, art = (meta[k] for k in ("run", "jobs", "artifact"))
    need(run["id"] == pin["run"] and run["run_attempt"] == pin["attempt"] and run["head_sha"] == pin["head"]
         and run["status"] == "completed" and run["conclusion"] == "success", "published parent run")
    need(len(jobs["jobs"]) == 1, "published parent job inventory")
    job = jobs["jobs"][0]
    need(job["id"] == pin["job"] and job["runner_id"] == pin["runner"] and job["run_id"] == pin["run"]
         and job["run_attempt"] == pin["attempt"] and job["head_sha"] == pin["head"]
         and job["status"] == "completed" and job["conclusion"] == "success", "published parent runner")
    need(art["id"] == pin["artifact"] and art["size_in_bytes"] == pin["size"]
         and art["digest"] == "sha256:" + pin["sha256"] and art["expired"] is False
         and art["workflow_run"]["id"] == pin["run"] and art["workflow_run"]["head_sha"] == pin["head"],
         "published parent artifact metadata")
    raw = Path(path).read_bytes()
    need(len(raw) == pin["size"] and sha(raw) == pin["sha256"], "published parent actual ZIP bytes")
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == pin["crc_count"] and archive.testzip() is None, "parent full CRC")
        need(all(not Path(n).is_absolute() and ".." not in Path(n).parts for n in names), "parent archive paths")
        members = {n: archive.read(n) for n in names}
    return members, {"publication": pin, "completed_run_success_verified": True,
        "actual_archive_sha256_verified": True, "all_crc_verified": True,
        "member_sha256": {n: sha(raw) for n, raw in members.items()}}


def audit_r1_failure(path, metadata, out):
    """The expected failure is evidence, never a successful proof certificate."""
    pin = R1_FAILURE
    run, jobs, art = (metadata[k] for k in ("run", "jobs", "artifact"))
    need(run["id"] == pin["run"] and run["head_sha"] == pin["head"] and run["run_attempt"] == pin["attempt"]
         and run["status"] == "completed" and run["conclusion"] == "failure", "actual R1 failed run")
    need(jobs["total_count"] == len(jobs["jobs"]) == 1, "actual R1 job inventory")
    job = jobs["jobs"][0]
    need(job["id"] == pin["job"] and job["run_id"] == pin["run"] and job["head_sha"] == pin["head"]
         and job["run_attempt"] == pin["attempt"] and job["runner_id"] == pin["runner"]
         and job["status"] == "completed" and job["conclusion"] == "failure", "actual R1 failed job")
    need(art["id"] == pin["artifact"] and art["size_in_bytes"] == pin["size"]
         and art["digest"] == "sha256:" + pin["sha256"] and art["expired"] is False
         and art["workflow_run"]["id"] == pin["run"] and art["workflow_run"]["head_sha"] == pin["head"],
         "actual R1 failure artifact metadata")
    raw = Path(path).read_bytes()
    need(len(raw) == pin["size"] and sha(raw) == pin["sha256"], "actual R1 failure ZIP bytes")
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == pin["crc_count"] and archive.testzip() is None
             and all(not Path(n).is_absolute() and ".." not in Path(n).parts and "\\" not in n for n in names),
             "actual R1 full CRC and archive paths")
        members = {n: archive.read(n) for n in names}
    b = lambda name: members[R1_PREFIX + name]
    q = lambda name: json.loads(b(name))
    sandbox = q("sandbox.json")
    need(sandbox["status"] == "HOLD" and sandbox["obstruction"] == "RuntimeError('FULL_SOURCE_REAL_MCP')"
         and sandbox["base"] == BASE and sandbox["base_tree"] == TREE
         and sandbox["head"] == pin["head"] and sandbox["tree"] == pin["tree"]
         and sandbox["run"] == pin["run"] and sandbox["runner"]["job"] == pin["job"]
         and sandbox["runner"]["runner"] == pin["runner"] and sandbox["codeai_admitted"] is True
         and sandbox["independent_ci"] is False and sandbox["source_sha256"] == R1_SOURCE_SHA
         and sandbox["source_blob"] == R1_SOURCE_BLOB
         and all(sandbox[k] is False for k in ("proof_authority", "novelty_certified", "merge_authority",
                                               "full_transitive_proof_dependencies_verified")), "actual R1 failure scope")
    source = b("candidate-source.lean")
    need(source == b("authored-proposal.lean") == b("codeai/admitted-candidate.lean")
         and len(source) == 5431 and sha(source) == R1_SOURCE_SHA and blob(source) == R1_SOURCE_BLOB,
         "actual R1 failed source bytes")
    response = q("mcp-full.json")["result"]
    need(response["isError"] is False, "actual R1 MCP transport")
    mcp = response["structuredContent"]
    if set(mcp) == {"result"}:
        mcp = mcp["result"]
    text = [x["text"] for x in response["content"] if x["type"] == "text"]
    need(len(text) == 1 and json.loads(text[0]) == mcp and mcp["success"] is False
         and mcp["partial"] is False and mcp["timed_out"] is False and mcp["failed_dependencies"] == [],
         "actual R1 complete failing MCP response")
    diagnostics = [{k: item[k] for k in ("severity", "message", "line", "column")}
                   for item in mcp["items"] if item["severity"] in ("error", "warning")]
    need(diagnostics == [{"severity": "error", "message": "Unknown identifier `k`", "line": 82, "column": 23}],
         "actual R1 precise repair diagnostic")
    failed_axes = {name: ["Classical.choice", "Quot.sound", "propext", "sorryAx"] for name in SHORT_NAMES}
    need(sandbox["mcp"]["axioms"] == failed_axes and sandbox["mcp"]["passed"] is False
         and sandbox["mcp"]["errors"] == [["full", "MCP_DIAGNOSTICS_OR_AXIOMS"]]
         and not sandbox["mcp"]["theorems"], "actual R1 failed axiom evidence retained")
    observations = q("source-declaration-observations.json")
    need([v["name"] for v in observations] == SHORT_NAMES
         and [v["state"] for v in observations] == ["diagnostic_observed", "blocked_observed"]
         and all(v["print_observed"] for v in observations), "actual R1 helper error and dependent blockage")
    need(not any(R1_PREFIX + name in members for name in ("direct.json", "lake.json", "mcp-import.json",
                                                         "candidate.olean", "import.olean")),
         "R1 later Lean phases were not executed")
    admission = q("codeai/candidate-admission-receipt.json")
    prior_intent = q("codeai/generation-intent.json")
    prior_source_input = q("codeai/generation-source-input.json")
    prior_request = q("codeai/generation-request.json")
    prior_candidate = q("codeai/codeai-admitted-candidate.json")["patch_candidate"]
    need(admission["status"] == "QI_V678_CODEAI_ADMITTED_NOT_CERTIFIED"
         and admission["source_sha256"] == R1_SOURCE_SHA and admission["proof_certified"] is False
         and admission["research_candidate_admission"] is True and admission["provider_calls"] == 1
         and admission["preflight_receipt_digest"] == PREFLIGHT["receipt_digest"]
         and admission["packet_digest"] == PACKET_DIGEST
         and admission["new_intent_digest"] == prior_intent["codeai_intent_packet_digest"]
         and admission["generation_request_digest"] == digest(prior_request)
         and admission["patch_sha256"] == sha(b("codeai/candidate.patch")),
         "actual R1 admitted candidate and request lineage")
    for obj, field in ((prior_intent, "codeai_intent_packet_digest"),
                       (prior_source_input, "codeai_repository_observation_digest"),
                       (prior_request, "codeai_autonomous_structured_edit_synthesis_request_digest"),
                       (prior_candidate, "codeai_candidate_patch_digest")):
        need(obj[field] == digest({k: v for k, v in obj.items() if k != field}), "R1 original sealed lineage:" + field)
    need(prior_candidate["producer_session_id"] == prior_source_input["session_id"]
         and prior_candidate["intent_packet_digest"] == prior_intent["codeai_intent_packet_digest"]
         and prior_candidate["patch_artifact_digest"] == admission["patch_sha256"]
         and prior_candidate["changed_paths"] == prior_candidate["added_paths"] == [TARGET_PATH]
         and prior_candidate["modified_paths"] == prior_candidate["deleted_paths"] == [],
         "R1 original single ADD lineage")
    archive_audit = {"publication": pin, "expected_conclusion": "failure", "actual_archive_sha256_verified": True,
        "all_crc_verified": True, "crc_count": len(members), "member_sha256": {n: sha(v) for n, v in members.items()},
        "precise_diagnostics": diagnostics, "historical_failed_axioms": failed_axes,
        "source_sha256": R1_SOURCE_SHA, "source_blob": R1_SOURCE_BLOB,
        "codeai_candidate_digest": prior_candidate["codeai_candidate_patch_digest"],
        "generation_request_digest": admission["generation_request_digest"],
        "independent_ci": False, "old_failure_unchanged": True, **NO_AUTHORITY}
    history = out / "r1-failure"
    history.mkdir(exist_ok=False)
    for name, value in members.items():
        if not name.startswith(R1_PREFIX):
            continue
        relative = name.removeprefix(R1_PREFIX)
        preserve = relative.startswith("codeai/") or relative in {
            "candidate-source.lean", "authored-proposal.lean", "sandbox.json", "mcp-full.json", "mcp-source.json",
            "source-declaration-observations.json", "inventory.json"}
        if preserve:
            target = history / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            with target.open("xb") as stream:
                stream.write(value)
    save(history, "failure-archive-audit.json", archive_audit)
    return {"source": source, "sandbox": sandbox, "admission": admission, "intent": prior_intent,
            "source_input": prior_source_input, "request": prior_request, "candidate": prior_candidate,
            "audit": archive_audit}


def statement_preserving_repair(old, candidate):
    """Only the separately reviewed local proof repair is admissible here."""
    old_text, new_text = old.decode("utf-8"), candidate.decode("utf-8")
    before = "  case pre k u ihu =>\n"
    after = "  case pre pre_r pre_s pre_t k pre_f pre_g alpha beta u ihu =>\n"
    need(sha(old) == R1_SOURCE_SHA and sha(candidate) == R2_SOURCE_SHA and len(candidate) == 5472
         and old_text.count(before) == 1 and old_text.replace(before, after, 1) == new_text,
         "R2 sole reviewed pre-case telescope binder edit")
    old_declarations = re.findall(r"(?ms)^theorem\s+(selectedV678\w+)\b(.*?) := by\n", old_text)
    new_declarations = re.findall(r"(?ms)^theorem\s+(selectedV678\w+)\b(.*?) := by\n", new_text)
    need([name for name, _ in old_declarations] == SHORT_NAMES and old_declarations == new_declarations,
         "R2 exact theorem statements preserved")
    first = "theorem " + SHORT_NAMES[0]
    main = "theorem " + SHORT_NAMES[1]
    need(old_text.split(first, 1)[0] == new_text.split(first, 1)[0]
         and old_text.split(main, 1)[1] == new_text.split(main, 1)[1],
         "R2 exact prelude and main theorem proof preserved")
    need(old != candidate, "R2 requires an actual authored proof repair")
    return {"status": "EXACT_R1_STATEMENTS_PRELUDE_AND_MAIN_PROOF_RETAINED",
            "r1_source_sha256": sha(old), "r2_source_sha256": sha(candidate),
            "declarations": SHORT_NAMES, "target_count": 1,
            "theorem_statements_identical": True, "prelude_identical": True, "main_theorem_proof_identical": True,
            "only_changed_line": 76, "old_line": before.rstrip("\n"), "new_line": after.rstrip("\n"),
            "declaration_header_sha256": {m.group(1): sha(m.group(0)[:-1].encode())
                for m in re.finditer(r"(?ms)^theorem\s+(selectedV678\w+)\b(.*?) := by\n", old_text)},
            "header_serialization": "Exact theorem header through := by, excluding its terminating newline",
            "new_mathematical_target": False, "axiom_or_relation_change_authorized": False,
            "proof_certified": False, **NO_AUTHORITY}


def admit(root, proposal, candidate, out, gate_zip, preflight_zip, metadata, *, failure_zip):
    """Return admitted_content only after actual research gates and exact patch replay.

    The caller must separately reobserve live main/PR and run the mandatory
    Lean/MCP/axiom audit. The fixed canonical checkout remains unchanged here.
    metadata contains raw run/jobs/artifact records under gate, preflight,
    and r1_failure. The latter is explicitly expected to be a failed run.
    """
    root, proposal, out = Path(root).resolve(), Path(proposal).resolve(), Path(out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    need(type(candidate) is bytes and candidate and len(candidate) <= 262144, "bounded authored candidate bytes")
    content = candidate.decode("utf-8")
    need(content.endswith("\n") and "\r" not in content and "\0" not in content, "canonical candidate text")
    need(git(root, "rev-parse", "HEAD") == BASE and git(root, "rev-parse", "HEAD^{tree}") == TREE
         and not git(root, "status", "--porcelain", "--untracked-files=no")
         and not (root / TARGET_PATH).exists(), "pristine fixed source and absent ADD target")
    gate_members, gate_audit = audit_archive(gate_zip, GATE, metadata["gate"])
    prior, preflight_audit = audit_archive(preflight_zip, PREFLIGHT, metadata["preflight"])
    failure = audit_r1_failure(failure_zip, metadata["r1_failure"], out)
    repair = statement_preserving_repair(failure["source"], candidate)
    save(out, "statement-preservation.json", repair)
    packet = json.loads(gate_members["current-kernel-packet-v0_6-r1.json"])
    gate_receipt = json.loads(gate_members["independent-gate-receipt.json"])
    preflight = json.loads(prior["actual-preflight-receipt.json"])
    need(digest(packet) == PACKET_DIGEST == preflight["packet_digest"] == gate_receipt["packet_digest"]
         and gate_receipt["status"] == "QI_V678_CURRENT_SCOPE_LOOKUP_INDEPENDENT_GREEN"
         and digest(preflight) == PREFLIGHT["receipt_digest"]
         and preflight["status"] == "QI_V678_ACTUAL_RESEARCH_PREFLIGHT_PASSED_PROVIDER_DEFERRED"
         and preflight["source_head"] == BASE and preflight["source_tree"] == TREE
         and preflight["all_prior_review_gates_satisfied"] is True and preflight["target_bound_review_hint"] is True
         and preflight["synthetic_mathematical_review"] is False and preflight["target_count"] == 1
         and preflight["provider_generation_deferred"] is True and preflight["candidate_count"] == 0
         and preflight["candidate_generated"] is False and preflight["research_admission_granted"] is False
         and all(preflight[k] is False for k in NO_AUTHORITY), "actual prior preflight and authority boundary")
    # This is a new authorization stage. The immutable old intent continues to
    # forbid generation during its own preflight and is not edited or reused.
    old_intent = json.loads(prior["intent-packet.json"])
    old_observation = json.loads(prior["source-observation-input.json"])
    old_source_receipt = json.loads(prior["source-observation-receipt.json"])
    old_review = json.loads(prior["actual-bound-review.json"])
    context_manifest = json.loads(prior["provider-context-manifest.json"])
    subject = json.loads(prior["actual-subject-recall.json"])
    legacy = subject["lexical_receipt"]
    need(digest(old_review) == preflight["review_digest"]
         and digest(context_manifest) == preflight["context_manifest_digest"]
         and len(context_manifest["paths"]) == 90 and old_review["target"] == preflight["target"],
         "exact prior target, review and 90-source context")
    files = {}
    for path, expected in context_manifest["paths"].items():
        p = root / path
        need(not Path(path).is_absolute() and ".." not in Path(path).parts and p.is_file()
             and not p.is_symlink() and p.resolve().is_relative_to(root), "actual prior source path")
        raw = p.read_bytes()
        need(blob(raw) == expected["blob"] and sha(raw) == expected["sha256"] and len(raw) == expected["bytes"],
             "actual source context bytes:" + path)
        files[path] = raw.decode("utf-8")
    need(digest(files) == context_manifest["repository_snapshot_digest"] and TARGET_PATH not in files,
         "unchanged original source snapshot")
    lookup_path = proposal / "runtime/kuuos_codeai_prior_proof_kernel_memory_v0_6.py"
    wrapper_path = proposal / "runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_6.py"
    need(blob(lookup_path.read_bytes()) == LOOKUP_BLOB and blob(wrapper_path.read_bytes()) == WRAPPER_BLOB,
         "certified current-scope implementation bytes")
    sys.path.insert(0, str(root)); sys.dont_write_bytecode = True
    lookup = load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_6", lookup_path)
    gate = load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_6", wrapper_path)
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as envelope
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, POLICY_DIGEST_FIELD as SYNTHESIS_POLICY, BOUNDARY_CANDIDATE)
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_mcp_fullsource_v1 import DECL
    masked = without_comments_strings(content)
    declarations = [m.groups()[:2] for line in masked.splitlines() if (m := DECL.match(line))]
    need(declarations == [("theorem", n) for n in SHORT_NAMES], "one target and its necessary typed generator helper")
    need(re.findall(r"(?m)^\s*namespace\s+(\S+)\s*$", masked) == [NAMESPACE], "candidate namespace")
    need(not re.search(r"\b(sorry|admit|axiom|native_decide)\b", masked), "forbidden proof shortcut")
    need(re.findall(r"(?m)^\s*import\s+(.+)$", masked) ==
         ["KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77"], "fixed parent import")
    observer = json.loads(gate_members["replayed-recall-observer.json"])
    # The exact root entries are carried by the immutable current source
    # observation in the proposal's inherited scope-refresh source or input.
    observation_candidates = [proposal / "research/qi/v678-scope-refresh-r1-observation.json",
                              proposal / "research/qi/v678-r2/source-observation.json",
                              out.parent / "observation.json"]
    observation_path = next((p for p in observation_candidates if p.is_file()
                             and blob(p.read_bytes()) == OBSERVATION_BLOB), None)
    if observation_path is None:
        # A caller may explicitly supply its fetched observation without
        # changing any pin or granting source authority through metadata.
        supplied = metadata.get("observation")
        need(isinstance(supplied, dict) and digest(supplied) == OBSERVATION_DIGEST and supplied["source_head"] == BASE
             and supplied["source_tree"] == TREE and supplied["scope"] == "canonical_main",
             "fixed current observation input is required")
        observation = supplied
    else:
        observation = json.loads(observation_path.read_text())
    now = int(time.time()); session = "qi-v678-candidate-r2-" + os.environ.get("GITHUB_RUN_ID", "local") + "-" + uuid.uuid4().hex
    intent = {"intent_id": "qi-v678-zero-weight-candidate-bounded-repair", "source_actor_id": old_intent["source_actor_id"],
        "source_channel": "user-authorized continuing KuuOS development; R2 proof repair after exact archived R1 Lean MCP failure",
        "intent_revision": "r2", "requirements": [preflight["target"], "Add exactly one Lean file and the necessary typed generator helper",
            "Preserve both R1 theorem statements and all bytes except the reviewed pre-case telescope binder line"],
        "assumptions": list(old_intent["assumptions"]), "unresolved_questions": [],
        "preserved_invariants": list(old_intent["preserved_invariants"]),
        "forbidden_changes": ["modify protected PR #1558 or historical evidence", "change the existing native grammar or quotient relations",
            "add the deferred IsIso iff proposition to this candidate", "weaken assumptions or add sorry/admit/new axiom/native_decide",
            "treat an admitted candidate as Lean-certified or merge-ready", "rewrite or relabel the actual R1 failure as success"],
        "success_criteria": ["Fresh actual prior-proof gates accept the single reviewed target",
            "Original CodeAI emits one ADD patch whose applied bytes equal the authored source",
            "Subsequent real Lean MCP, direct Lean, Lake and axiom audits remain mandatory"],
        "authority_owner_id": old_intent["authority_owner_id"], "intent_created_epoch": now,
        "prior_intent_digests": [old_intent[envelope.INTENT_DIGEST_FIELD], failure["intent"][envelope.INTENT_DIGEST_FIELD]],
        "intent_provenance_confirmed": True}
    intent = seal(intent, envelope.INTENT_DIGEST_FIELD)
    source_input = copy.deepcopy(old_observation)
    source_input.update(observation_started_epoch=now, observation_completed_epoch=now, session_id=session,
        nonce_digest=sha(os.urandom(32)), prior_session_ids=[old_observation["session_id"], failure["source_input"]["session_id"]],
        prior_nonce_digests=[old_observation["nonce_digest"], failure["source_input"]["nonce_digest"]],
        prior_observation_digests=[old_observation[envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD],
                                  failure["source_input"][envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD]],
        baseline_check_digests=[digest(gate_audit), digest(preflight_audit), preflight["catalog_digest"], digest(old_review),
                                digest(failure["audit"]), digest(repair)],
        observation_collected_by_kernel=False)
    for key in envelope._MUTATION_FIELDS + envelope._AUTHORITY_FIELDS:
        source_input[key] = False
    source_input = seal(source_input, envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    source_policy = json.loads(prior["source-observation-policy.json"])
    source_policy = seal(source_policy, envelope.POLICY_DIGEST_FIELD)
    observed = envelope.build_codeai_intent_repository_observation_envelope(intent_packet=intent,
        repository_observation=source_input, observation_policy=source_policy)
    need(observed.status == "ready" and not observed.issues and observed.receipt
         and observed.receipt["codeai_disposition"] == "intent_repository_observation_supported", "fresh original source observation envelope")
    source_receipt = observed.receipt
    review = copy.deepcopy(old_review)
    text = "\n".join([review["target"], review["assumptions"], review["delta"],
        "New R2 proof-repair request following audited no-candidate preflight " + PREFLIGHT["receipt_digest"] + ".",
        "R1 actual Lean MCP reported Unknown identifier `k` at line 82, column 23; the helper failed and its dependent target was blocked. Both historical print-axiom observations contain sorryAx and remain failures.",
        "The only authored change is the full pre-case telescope binder at line 76. Preserve both exact theorem statements, the main proof and every other source byte; defer IsIso iff.",
        "Emit the one authored R2 ADD candidate through the same original prior-proof research gates.",
        "Prior failed source SHA-256: " + R1_SOURCE_SHA,
        "Prior actual failed CodeAI request digest: " + failure["admission"]["generation_request_digest"],
        "Prior candidate envelope digest: " + failure["candidate"]["codeai_candidate_patch_digest"],
        "Fixed R1 failure archive SHA-256: " + R1_FAILURE["sha256"],
        "Authored Lean bytes are unverified candidate material. Real Lean MCP, direct Lean, Lake, axiom audit and independent CI remain pending.",
        "Candidate source SHA-256: " + sha(candidate), "Prior actual review digest: " + digest(old_review),
        gate.current_kernel_context_text(observer)])
    request = seal({"request_id": session, "request_revision": "r2", "intent_text": text,
        "candidate_count": 1, "request_created_epoch": now,
        "requirement_trace_ids": ["qi-v678-zero-weight-eqToHom", "necessary-generator-helper", "unchanged-native-v675-root"],
        "test_plan_ids": ["real-Lean-MCP", "direct-Lean-Lake-and-standard-axioms", "separate-runner-independent-CI"],
        "risk_labels": ["formal_proof"], "unresolved_candidate_questions": [],
        "prior_candidate_digests": [failure["candidate"]["codeai_candidate_patch_digest"]],
        "prior_producer_session_ids": [old_observation["session_id"], failure["source_input"]["session_id"]]}, REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"] = digest(request)
    candidate_policy = json.loads(prior["candidate-policy.json"])
    candidate_policy.update(expected_source_observation_receipt_digest=source_receipt[SOURCE_RECEIPT_DIGEST_FIELD],
                            evaluation_epoch=now)
    candidate_policy = seal(candidate_policy, CANDIDATE_POLICY)
    need(candidate_policy["allowed_path_prefixes"] == [TARGET_PATH] and candidate_policy["maximum_changed_paths"] == 1
         and candidate_policy["allow_deletions"] is False and candidate_policy["allow_evidence_degradation"] is False,
         "single-file immutable candidate policy")
    proposal_obj = {"proposal_id": "qi-v678-zero-weight-r2", "candidate_revision": "r2",
        "edits": [{"path": TARGET_PATH, "operation": "add", "new_content": content}],
        "risk_labels": ["formal_proof"], "unresolved_candidate_questions": []}
    raw_output = json.dumps(proposal_obj, sort_keys=True, ensure_ascii=False, separators=(",", ":"))
    prepared = {"provider_response_id": session + "-authored", "producer_session_id": session,
        "response_created_epoch": now, "raw_output": raw_output, "claims_authority": False,
        "hides_uncertainty": False, "bypasses_governance": False, "evidence_missing": False}
    synthesis_policy = json.loads(prior["synthesis-policy.json"])
    synthesis_policy.update(allowed_provider_ids=["local_model"], maximum_raw_output_bytes=1048576, evaluation_epoch=now)
    synthesis_policy = seal(synthesis_policy, SYNTHESIS_POLICY)
    calls = []
    def authored_provider(prompt):
        need(prompt["intent_text"] == text and prompt["repository_files"] == files, "exact authored provider source context")
        calls.append({"callback_invoked_epoch": int(time.time()), "prompt_digest": digest(prompt),
                      "prepared_response_digest": digest(prepared)})
        return prepared
    result = gate.build_current_kernel_research_synthesis(root=root, observation=observation, packet=packet,
        kernel_receipt=observer, mathematical_review=review, recall_receipt=legacy, subject_receipt=subject,
        source_observation_receipt=source_receipt, repository_files=files, synthesis_request=request,
        provider_adapters=[ProviderAdapter("qi-v678-authored-r2", "local_model", "authored-bounded-R1-proof-repair", authored_provider)],
        synthesis_policy=synthesis_policy, candidate_policy=candidate_policy)
    need(result["status"] == "FORWARDED_TO_ORIGINAL_CODEAI" and result["provider_forwarded"] is True,
         "fresh actual research admission route:" + repr(result))
    synthesis = result["synthesis"]
    need(synthesis.status == "ready" and not synthesis.issues and len(calls) == 1 and len(synthesis.attempts) == 1
         and synthesis.attempts[0].boundary_status == BOUNDARY_CANDIDATE and len(synthesis.candidates) == 1,
         "original CodeAI candidate admission:" + repr(synthesis))
    admitted = synthesis.candidates[0]
    need(admitted.candidate_receipt["codeai_disposition"] == "candidate_patch_supported"
         and admitted.patch_candidate["changed_paths"] == [TARGET_PATH]
         and admitted.patch_candidate["added_paths"] == [TARGET_PATH]
         and admitted.patch_candidate["modified_paths"] == admitted.patch_candidate["deleted_paths"] == [],
         "single ADD candidate envelope")
    patch_path = out / "candidate.patch"
    with patch_path.open("x", encoding="utf-8") as stream:
        stream.write(admitted.patch_artifact)
    with tempfile.TemporaryDirectory(prefix="qi-v678-admitted-patch-", dir=out.parent) as directory:
        work = Path(directory)
        subprocess.run(["git", "-C", str(work), "init", "-q"], check=True, capture_output=True)
        subprocess.run(["git", "-C", str(work), "apply", "--check", str(patch_path)], check=True, capture_output=True)
        subprocess.run(["git", "-C", str(work), "apply", str(patch_path)], check=True, capture_output=True)
        touched = [p.relative_to(work).as_posix() for p in work.rglob("*") if p.is_file() and ".git" not in p.relative_to(work).parts]
        reproduced = (work / TARGET_PATH).read_bytes()
        need(touched == [TARGET_PATH] and reproduced == candidate, "saved CodeAI patch exact reapplication bytes")
    need(not (root / TARGET_PATH).exists() and not git(root, "status", "--porcelain", "--untracked-files=no"),
         "canonical unchanged during admission")
    with (out / "admitted-candidate.lean").open("xb") as stream:
        stream.write(reproduced)
    for name, value in (("parent-publication-audits.json", {"gate": gate_audit, "preflight": preflight_audit,
                                                          "r1_failure": failure["audit"]}),
        ("generation-intent.json", intent), ("generation-source-input.json", source_input),
        ("generation-source-policy.json", source_policy), ("generation-source-receipt.json", source_receipt),
        ("generation-mathematical-review.json", review), ("generation-request.json", request),
        ("generation-synthesis-policy.json", synthesis_policy), ("generation-candidate-policy.json", candidate_policy),
        ("authored-response.json", prepared), ("provider-callback-trace.json", calls),
        ("codeai-synthesis-receipt.json", synthesis.receipt), ("codeai-admitted-candidate.json", asdict(admitted)),
        ("current-kernel-review.json", result["kernel_review"]),
        ("generation-lineage.json", {"old_intent_digest": old_intent[envelope.INTENT_DIGEST_FIELD],
            "new_intent_digest": intent[envelope.INTENT_DIGEST_FIELD], "preflight_receipt_digest": PREFLIGHT["receipt_digest"],
            "old_preflight_candidate_generated": False, "old_preflight_research_admission_granted": False,
            "old_preflight_unchanged": True, "new_stage": "R2 exact limited proof repair after actual R1 MCP failure",
            "r1_failure_publication": R1_FAILURE, "r1_failure_unchanged": True,
            "r1_failed_source_sha256": R1_SOURCE_SHA, "r1_failed_candidate_proof_certified": False,
            "r1_intent_digest": failure["intent"][envelope.INTENT_DIGEST_FIELD],
            "r1_request_digest": failure["admission"]["generation_request_digest"],
            "r1_candidate_digest": failure["candidate"]["codeai_candidate_patch_digest"],
            "r1_source_observation_digest": failure["source_input"][envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD],
            "statement_preservation_digest": digest(repair),
            "source_observation_mode": "read_only only for source observation; candidate generation is a separate proposal stage"})):
        save(out, name, value)
    receipt = {"status": "QI_V678_R2_CODEAI_ADMITTED_NOT_CERTIFIED", "target": preflight["target"], "target_count": 1,
        "candidate_revision": "r2", "repair_kind": "single pre-case telescope binder line after actual R1 MCP diagnostic",
        "r1_failure_publication": R1_FAILURE, "r1_failed_source_sha256": R1_SOURCE_SHA,
        "r1_failure_unchanged": True, "theorem_statements_preserved": True, "statement_preservation_digest": digest(repair),
        "prior_failed_candidate_digest": failure["candidate"]["codeai_candidate_patch_digest"],
        "prior_failed_request_digest": failure["admission"]["generation_request_digest"],
        "source_head": BASE, "source_tree": TREE, "candidate_path": TARGET_PATH, "source_sha256": sha(candidate),
        "source_blob": blob(candidate), "candidate_bytes": len(candidate), "patch_sha256": sha(admitted.patch_artifact.encode()),
        "declarations": [NAMESPACE + "." + n for n in SHORT_NAMES], "typed_helper_count": 1,
        "candidate_generated": True, "research_candidate_admission": True, "proof_certified": False,
        "candidate_provider": "authored exact source response through original CodeAI; not a live external model",
        "provider_calls": len(calls), "prepared_response_created_epoch": now,
        "provider_callback_invoked_epoch": calls[0]["callback_invoked_epoch"], "external_model_called": False,
        "saved_patch_reapplied_exactly": True, "canonical_source_unchanged": True,
        "preflight_receipt_digest": PREFLIGHT["receipt_digest"], "packet_digest": PACKET_DIGEST,
        "new_intent_digest": intent[envelope.INTENT_DIGEST_FIELD], "new_source_receipt_digest": source_receipt[SOURCE_RECEIPT_DIGEST_FIELD],
        "generation_request_digest": digest(request), "old_v05_gate_status": "HOLD_REOBSERVE_KERNEL",
        "required_next": "real Lean MCP, direct Lean/Lake, axiom audit, separate-runner independent CI, governance",
        **NO_AUTHORITY}
    receipt_path = out / "candidate-admission-receipt.json"
    save(out, receipt_path.name, receipt)
    return {"admitted_content": reproduced, "source_sha256": sha(candidate), "source_blob": blob(candidate),
        "declarations": [NAMESPACE + "." + n for n in SHORT_NAMES], "declaration_short_names": list(SHORT_NAMES),
        "receipt_path": str(receipt_path), "patch_path": str(patch_path), "receipt": receipt}
