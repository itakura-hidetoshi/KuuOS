#!/usr/bin/env python3
"""Fresh v6.78 authored-candidate admission through all original research gates.

The completed preflight remains a no-candidate receipt. This helper creates a
new, linked intent and request, invokes the reviewed v0.6 -> v0.3 -> v0.2 -> v0.1
entry, and checks the original CodeAI-generated ADD patch against the authored
bytes. Admission is not Lean, axiom, independent-CI, novelty, or merge authority.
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


def admit(root, proposal, candidate, out, gate_zip, preflight_zip, metadata):
    """Return admitted_content only after actual research gates and exact patch replay.

    The caller must separately reobserve live main/PR and run the mandatory
    Lean/MCP/axiom audit. The fixed canonical checkout remains unchanged here.
    metadata contains raw run/jobs/artifact records under gate and preflight.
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
                              proposal / "research/qi/v678-r1/source-observation.json",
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
    now = int(time.time()); session = "qi-v678-candidate-r1-" + os.environ.get("GITHUB_RUN_ID", "local") + "-" + uuid.uuid4().hex
    intent = {"intent_id": "qi-v678-zero-weight-candidate-generation", "source_actor_id": old_intent["source_actor_id"],
        "source_channel": "user-authorized continuing KuuOS development after audited preflight; new authored-candidate request",
        "intent_revision": "r1", "requirements": [preflight["target"], "Add exactly one Lean file and the necessary typed generator helper"],
        "assumptions": list(old_intent["assumptions"]), "unresolved_questions": [],
        "preserved_invariants": list(old_intent["preserved_invariants"]),
        "forbidden_changes": ["modify protected PR #1558 or historical evidence", "change the existing native grammar or quotient relations",
            "add the deferred IsIso iff proposition to this candidate", "weaken assumptions or add sorry/admit/new axiom/native_decide",
            "treat an admitted candidate as Lean-certified or merge-ready"],
        "success_criteria": ["Fresh actual prior-proof gates accept the single reviewed target",
            "Original CodeAI emits one ADD patch whose applied bytes equal the authored source",
            "Subsequent real Lean MCP, direct Lean, Lake and axiom audits remain mandatory"],
        "authority_owner_id": old_intent["authority_owner_id"], "intent_created_epoch": now,
        "prior_intent_digests": [old_intent[envelope.INTENT_DIGEST_FIELD]], "intent_provenance_confirmed": True}
    intent = seal(intent, envelope.INTENT_DIGEST_FIELD)
    source_input = copy.deepcopy(old_observation)
    source_input.update(observation_started_epoch=now, observation_completed_epoch=now, session_id=session,
        nonce_digest=sha(os.urandom(32)), prior_session_ids=[old_observation["session_id"]],
        prior_nonce_digests=[old_observation["nonce_digest"]],
        prior_observation_digests=[old_observation[envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD]],
        baseline_check_digests=[digest(gate_audit), digest(preflight_audit), preflight["catalog_digest"], digest(old_review)],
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
        "New generation request following audited no-candidate preflight " + PREFLIGHT["receipt_digest"] + ".",
        "Emit the one authored ADD candidate and its necessary typed helper; defer IsIso iff.",
        "Authored Lean bytes are unverified candidate material. Real Lean MCP, direct Lean, Lake, axiom audit and independent CI remain pending.",
        "Candidate source SHA-256: " + sha(candidate), "Prior actual review digest: " + digest(old_review),
        gate.current_kernel_context_text(observer)])
    request = seal({"request_id": session, "request_revision": "r1", "intent_text": text,
        "candidate_count": 1, "request_created_epoch": now,
        "requirement_trace_ids": ["qi-v678-zero-weight-eqToHom", "necessary-generator-helper", "unchanged-native-v675-root"],
        "test_plan_ids": ["real-Lean-MCP", "direct-Lean-Lake-and-standard-axioms", "separate-runner-independent-CI"],
        "risk_labels": ["formal_proof"], "unresolved_candidate_questions": [],
        "prior_candidate_digests": [], "prior_producer_session_ids": [old_observation["session_id"]]}, REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"] = digest(request)
    candidate_policy = json.loads(prior["candidate-policy.json"])
    candidate_policy.update(expected_source_observation_receipt_digest=source_receipt[SOURCE_RECEIPT_DIGEST_FIELD],
                            evaluation_epoch=now)
    candidate_policy = seal(candidate_policy, CANDIDATE_POLICY)
    need(candidate_policy["allowed_path_prefixes"] == [TARGET_PATH] and candidate_policy["maximum_changed_paths"] == 1
         and candidate_policy["allow_deletions"] is False and candidate_policy["allow_evidence_degradation"] is False,
         "single-file immutable candidate policy")
    proposal_obj = {"proposal_id": "qi-v678-zero-weight-r1", "candidate_revision": "r1",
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
        provider_adapters=[ProviderAdapter("qi-v678-authored-r1", "local_model", "authored-exact-Lean-bytes", authored_provider)],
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
    for name, value in (("parent-publication-audits.json", {"gate": gate_audit, "preflight": preflight_audit}),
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
            "old_preflight_unchanged": True, "new_stage": "authored single-target candidate generation",
            "source_observation_mode": "read_only only for source observation; candidate generation is a separate proposal stage"})):
        save(out, name, value)
    receipt = {"status": "QI_V678_CODEAI_ADMITTED_NOT_CERTIFIED", "target": preflight["target"], "target_count": 1,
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
