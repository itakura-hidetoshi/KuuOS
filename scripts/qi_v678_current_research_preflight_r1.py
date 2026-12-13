#!/usr/bin/env python3
"""Actual source-bound research review preflight; provider generation is deferred.

The unchanged CodeAI stack receives the reviewed single zero-weight target and
actual source texts. A prepared deterministic HOLD response prevents candidate
generation. This run does not certify a theorem, novelty, or research admission.
"""
from __future__ import annotations

import argparse
from dataclasses import asdict
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time
import traceback
import uuid
import zipfile

BASE = "dac30d758687068bb4b3816d3847077323d26aa1"
TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
LOOKUP_BLOB = "c08ca756a95909063fa88cd72b3a7adffec6e8ee"
WRAPPER_BLOB = "da012283d9d8f76e394741fdc4c28f3a185cca43"
OBSERVATION_BLOB = "6f9e8981da88de6925f0bfab1de66a54a687dfbe"
PACKET_DIGEST = "2ba490addcc322542a267681f811232a4cfe73dcf688848bb40f5e80f43d1e35"
MATH_SHA = "2ed4d8972c9a77df8143306c1a9ced4dfe46df940d808a58f448978b27dd75ec"
SUBJECT_SHA = "73580a4e608dc443f808f0e1063bfd16755212dbe66f1e2406abcd026775b0e5"
GATE = {"run": 49049792262, "attempt": 1,
    "head": "a0c3ee00403f10c9b9e1834cd6ddbfbb116f04bf",
    "job": 150875830212, "runner": 1000449312, "artifact": 16649011058,
    "size": 114316, "sha256": "7331b9061f33c5208185f4dbdff1cb7cce051786b8db1b536a55696484fb1eaa",
    "crc_count": 19, "behavior_digest": "6e8a7256cee65c2ca9e966236edcdfb2c87d2ea530a0ffea399aa1fb5492ecd7"}
QUERIES = ("observer", "inverse-weight", "isiso-weight", "zero-weight",
           "native-assoc", "native-unit", "strict-inverse", "strict-isomorphism")
CORE_CONTEXT = (
    "formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean",
    "formal/KUOS/Architecture/QiC60StrictKuuHigherWitnessPathCoherenceV6_73.lean",
    "formal/Kuu/Strict.lean", "formal/Kuu/Presentation.lean",
)
NO_AUTHORITY = {"candidate_generated": False, "research_admission_granted": False,
    "proof_authority": False, "novelty_certified": False, "execution_authority": False,
    "merge_authority": False, "full_transitive_proof_dependencies_verified": False}


def need(ok, why):
    if not ok:
        raise ValueError("HOLD: " + why)


def sha(raw):
    return hashlib.sha256(raw).hexdigest()


def digest(obj):
    return sha(json.dumps(obj, sort_keys=True, ensure_ascii=False, separators=(",", ":")).encode())


def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def save(out, name, obj):
    with (out / name).open("x", encoding="utf-8") as stream:
        json.dump(obj, stream, ensure_ascii=False, sort_keys=True, indent=2)
        stream.write("\n")


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def verify_gate_publication(inputs, out):
    run, jobs, art = (read(inputs / ("gate-" + n + ".json")) for n in ("run", "jobs", "artifact"))
    need(run["id"] == GATE["run"] and run["run_attempt"] == 1 and run["head_sha"] == GATE["head"]
         and run["status"] == "completed" and run["conclusion"] == "success", "published gate run")
    need(len(jobs["jobs"]) == 1, "published gate job inventory")
    job = jobs["jobs"][0]
    need(job["id"] == GATE["job"] and job["runner_id"] == GATE["runner"]
         and job["run_id"] == GATE["run"] and job["run_attempt"] == 1
         and job["head_sha"] == GATE["head"] and job["conclusion"] == "success", "published gate runner")
    need(art["id"] == GATE["artifact"] and art["size_in_bytes"] == GATE["size"]
         and art["digest"] == "sha256:" + GATE["sha256"] and art["expired"] is False
         and art["workflow_run"]["id"] == GATE["run"]
         and art["workflow_run"]["head_sha"] == GATE["head"], "published gate metadata")
    raw = (inputs / "gate.zip").read_bytes()
    need(len(raw) == GATE["size"] and sha(raw) == GATE["sha256"], "published gate actual archive bytes")
    with zipfile.ZipFile(inputs / "gate.zip") as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == GATE["crc_count"] and archive.testzip() is None, "gate full CRC")
        need(all(not Path(n).is_absolute() and ".." not in Path(n).parts for n in names), "gate artifact paths")
        members = {n: archive.read(n) for n in names}
    receipt = json.loads(members["independent-gate-receipt.json"])
    behavior = json.loads(members["behavior-tests.json"])
    packet = json.loads(members["current-kernel-packet-v0_6-r1.json"])
    need(receipt["status"] == "QI_V678_CURRENT_SCOPE_LOOKUP_INDEPENDENT_GREEN"
         and receipt["packet_digest"] == PACKET_DIGEST == digest(packet)
         and receipt["behavior_receipt_digest"] == GATE["behavior_digest"] == digest(behavior)
         and receipt["selected_count"] == 27 and receipt["rejection_case_count"] == 26
         and receipt["published_lookup_independently_replayed"] is True
         and receipt["new_research_wrapper_synthetic_tests_passed"] is True
         and receipt["runner"]["runner"] == GATE["runner"]
         and receipt["old_v05_gate_status"] == "HOLD_REOBSERVE_KERNEL"
         and all(receipt[k] is False for k in NO_AUTHORITY), "published gate receipt and boundaries")
    audit = {"publication": GATE, "completed_run_success_verified": True,
        "actual_archive_sha256_verified": True, "all_crc_verified": True,
        "publication_verified_externally": True, "original_receipt_unchanged": True,
        "packet_digest": PACKET_DIGEST, "member_sha256": {n: sha(b) for n, b in members.items()},
        **NO_AUTHORITY}
    for n in ("gate-run.json", "gate-jobs.json", "gate-artifact.json"):
        shutil.copyfile(inputs / n, out / n)
    save(out, "gate-publication-audit.json", audit)
    return packet, members, audit


def verify_live(inputs, proposal, out):
    main = read(inputs / "main-ref.json")
    protected = read(inputs / "protected-pr.json")
    need(main["object"]["sha"] == BASE, "canonical main changed")
    need(protected["number"] == 1558 and protected["state"] == "open" and protected["draft"] is True
         and protected["head"]["sha"] == "3a09839782ea82661ddbf8e13a0fd08e893079b4", "protected PR drift")
    run, jobs = (read(inputs / ("current-" + n + ".json")) for n in ("run", "jobs"))
    rid, attempt, head = int(os.environ["GITHUB_RUN_ID"]), int(os.environ["GITHUB_RUN_ATTEMPT"]), os.environ["GITHUB_SHA"]
    need(run["id"] == rid and run["run_attempt"] == attempt and run["head_sha"] == head
         and head == git(proposal, "rev-parse", "HEAD") and run["status"] == "in_progress"
         and run["repository"]["full_name"] == "itakura-hidetoshi/KuuOS", "current preflight run binding")
    need(len(jobs["jobs"]) == 1, "current preflight job inventory")
    j = jobs["jobs"][0]
    need(j["run_id"] == rid and j["run_attempt"] == attempt and j["head_sha"] == head
         and j["status"] == "in_progress" and j["runner_id"] > 0
         and j["runner_name"] == os.environ["RUNNER_NAME"], "actual preflight runner")
    for n in ("main-ref.json", "protected-pr.json", "current-run.json", "current-jobs.json"):
        shutil.copyfile(inputs / n, out / n)
    return {"run": rid, "attempt": attempt, "head": head, "job": j["id"], "runner": j["runner_id"],
            "scope": "actual review preflight; not independent certification of a new theorem"}


def exercise_preflight(root, proposal, observation_path, packet, members, publication_audit, out):
    started = int(time.time())
    need(git(root, "rev-parse", "HEAD") == BASE and git(root, "rev-parse", "HEAD^{tree}") == TREE
         and not git(root, "status", "--porcelain", "--untracked-files=no"), "fixed canonical source")
    lookup_path = proposal / "runtime/kuuos_codeai_prior_proof_kernel_memory_v0_6.py"
    wrapper_path = proposal / "runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_6.py"
    need(blob(lookup_path.read_bytes()) == LOOKUP_BLOB and blob(wrapper_path.read_bytes()) == WRAPPER_BLOB,
         "certified current-scope implementation bytes")
    need(blob(observation_path.read_bytes()) == OBSERVATION_BLOB, "fixed current source observation")
    observation = read(observation_path)
    math_path = proposal / "research/qi/v678-zero-weight-prior-proof-comparison-r1.json"
    subject_path = proposal / "research/qi/v678-subject-and-legacy-comparisons-r1.json"
    need(sha(math_path.read_bytes()) == MATH_SHA and sha(subject_path.read_bytes()) == SUBJECT_SHA,
         "fixed actual mathematical review bytes")
    broad, reviewed = read(math_path), read(subject_path)
    need(broad["source_head"] == reviewed["source_head"] == BASE
         and broad["source_tree"] == reviewed["source_tree"] == TREE
         and reviewed["request"] == "new" and reviewed["review_assertions_only"] is True,
         "actual review source and scope")
    need(all(v[k] is False for v in (broad, reviewed) for k in
         ("candidate_generated", "research_admission_granted", "proof_authority", "merge_authority")),
         "actual review authority boundary")
    need(reviewed["review_digest"] == digest({k: v for k, v in reviewed.items() if k != "review_digest"}),
         "subject review digest")
    sys.path.insert(0, str(root)); sys.dont_write_bytecode = True
    lookup = load("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_6", lookup_path)
    gate = load("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_6", wrapper_path)
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog, assess_library
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets, join_kernel_memory
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject, assess_subject
    from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import assess, RELATIONS, DUPLICATE
    catalog = build_catalog(root, observation)
    need(catalog["catalog_digest"] == packet["catalog_digest"] and digest(packet) == PACKET_DIGEST,
         "current catalog and packet pin")
    old4, old5 = load_packets(root)
    current_rows = {r["lexical_id"]: r for r in packet["observations"]}
    all_declarations = {d["id"]: d for f in catalog["files"] for d in f["declarations"]}
    comparisons = {c["id"]: c for c in broad["library_comparisons"]}
    need(len(comparisons) == len(broad["library_comparisons"]) == 162, "complete broad comparison inventory")
    source_cache = {}
    def source(path):
        if path not in source_cache:
            p = root / path
            need(not Path(path).is_absolute() and ".." not in Path(path).parts and p.is_file()
                 and not p.is_symlink() and p.resolve().is_relative_to(root.resolve()), "review source path:" + path)
            source_cache[path] = p.read_bytes()
        return source_cache[path]
    def span(raw, start, end, expected):
        lines = raw.decode("utf-8").splitlines(keepends=True)
        need(1 <= start <= end <= len(lines) + 1
             and sha("".join(lines[start-1:end]).encode("utf-8")) == expected, "review source block hash")
    for c in comparisons.values():
        actual = all_declarations[c["id"]]
        need(all(c[k] == actual[k] for k in ("path", "source_blob", "line", "kind", "name_lexical",
             "signature_digest", "signature_preview", "lexical_block_end_line")), "exact reviewed declaration:" + c["id"])
        raw = source(c["path"])
        need(blob(raw) == c["source_blob"] and c["relation"] in RELATIONS - {"unresolved"}
             and c["relation"] not in DUPLICATE, "unresolved or duplicate residual comparison:" + c["id"])
        span(raw, c["line"], c["lexical_block_end_line"], c["source_block_sha256"])
        need(c["included_in_selected_current_kernel_packet"] == (c["id"] in current_rows)
             and c["source_level_review_only"] == (c["id"] not in current_rows), "observed versus source-only scope")
    for s in broad["sources"] + reviewed["sources"]:
        raw = source(s["path"])
        need(blob(raw) == s["blob"] and sha(raw) == s["sha256"] and len(raw) == s["bytes"], "reviewed file bytes")
        for block in s.get("reviewed_enclosing_declaration_spans", []):
            span(raw, block["start_line"], block["end_line"], block["sha256"])
    for c in reviewed["anchor_comparisons"]:
        raw = source(c["path"]); block = c["reviewed_declaration_span"]
        need(blob(raw) == c["blob"] and sha(raw) == c["source_sha256"], "anchor source bytes")
        span(raw, block["start_line"], block["end_line"], block["sha256"])
    for c in reviewed["comparisons"]:
        need(blob(source(c["path"])) == c["blob"] and sha(source(c["path"])) == c["source_sha256"],
             "v0.1 source comparison bytes")
    fresh = {}; library_checks = {}; union = set()
    for name in QUERIES:
        r = json.loads(members["replayed-recall-" + name + ".json"]); lexical = r["lexical_receipt"]
        need(lookup.join_verified(catalog, lexical, current_rows, PACKET_DIGEST) == r, "current broad recall:" + name)
        need(join_kernel_memory(root, observation, catalog, lexical, old4, old5)["status"] == "HOLD_REOBSERVE_KERNEL",
             "historical HOLD:" + name)
        q = broad["queries"][name]
        need(q["receipt_digest"] == r["receipt_digest"] and q["library_receipt_digest"] == lexical["receipt_digest"]
             and q["hits"] == len(lexical["hits"]) and q["source_comparison_count"] == len(lexical["hits"])
             and q["unobserved_kernel_hit_ids"] == r["without_kernel_observation"], "query review binding:" + name)
        rows = [comparisons[h["id"]] for h in lexical["hits"]]; union.update(h["id"] for h in lexical["hits"])
        query_review = dict(reviewed, library_receipt_digest=lexical["receipt_digest"],
                            library_comparisons=rows, parse_gap_reviews=[])
        check = assess_library(root, observation, lexical, query_review)
        if lexical["hits"]:
            need(check["candidate_generation_hint"] is True and not check["issues"], "nonempty library review:" + name)
        else:
            need(check["candidate_generation_hint"] is False and lexical["status"] == "HOLD_NO_DATA"
                 and q["search_miss_is_not_novelty"] is True, "zero-hit uncertainty retained:" + name)
        fresh[name] = r; library_checks[name] = check
    need(union == set(comparisons), "complete union of all eight prior searches")
    observer = fresh["observer"]; lexical = observer["lexical_receipt"]
    subject = recall_subject(root, BASE, lexical["query"]); legacy = subject["lexical_receipt"]
    need(subject["status"] == "REVIEW_REQUIRED" and subject["receipt_digest"] == reviewed["subject_receipt_digest"]
         and legacy["receipt_digest"] == reviewed["receipt_digest"]
         and len(subject["anchors"]) == 67 and len(legacy["hits"]) == 30, "actual subject and legacy replay")
    subject_check = assess_subject(root, BASE, subject, reviewed)
    legacy_check = assess(root, BASE, legacy, reviewed)
    need(subject_check["candidate_generation_hint"] and legacy_check["candidate_generation_hint"]
         and not subject_check["issues"] and not legacy_check["issues"], "actual subject/legacy mathematical review")
    review = dict(reviewed, packet_digest=PACKET_DIGEST, kernel_receipt_digest=observer["receipt_digest"],
        library_receipt_digest=lexical["receipt_digest"],
        library_comparisons=[comparisons[h["id"]] for h in lexical["hits"]], parse_gap_reviews=[],
        unobserved_kernel_hit_ids=observer["without_kernel_observation"],
        kernel_comparisons=[{"id": r["lexical_id"], "relation": comparisons[r["lexical_id"]]["relation"],
            "observation_digest": r["observation_digest"], "type_expr_sha256": r["observation"]["type_expr_sha256"],
            "type_assumptions_comparison": comparisons[r["lexical_id"]]["assumptions_comparison"],
            "type_conclusion_comparison": comparisons[r["lexical_id"]]["conclusion_comparison"],
            "proof_reference_review": comparisons[r["lexical_id"]]["proof_reference_review"]}
            for r in observer["matched_observations"]])
    review.pop("review_digest", None)
    catalog_files = {f["path"]: f for f in catalog["files"]}
    for path in CORE_CONTEXT:
        need(blob(source(path)) == catalog_files[path]["blob"], "supplementary actual definition context")
    paths = set(source_cache) | {r["observation"]["path"] for r in observer["matched_observations"]}
    files = {path: source(path).decode("utf-8") for path in sorted(paths)}
    now = int(time.time()); session = "qi-v678-preflight-" + os.environ.get("GITHUB_RUN_ID", "local") + "-" + uuid.uuid4().hex
    invariants = ["same genuine native root and v6.75 contextual quotient", "append-only immutable historical evidence",
                  "No sorry/admit/new axiom/native_decide/assumption weakening", "standard axiom set only",
                  "source review is not proof, novelty or merge authority"]
    forbidden = ["modify protected PR #1558", "enlarge the quotient by the observer kernel",
                 "identify reverse witnesses with categorical inverses", "generate a candidate during this preflight"]
    from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as envelope
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, POLICY_DIGEST_FIELD as SYNTHESIS_POLICY, BOUNDARY_HOLD)
    intent = seal({"intent_id": "qi-v678-single-zero-weight-preflight", "source_actor_id": "itakura-hidetoshi",
        "source_channel": "user-authorized continuing KuuOS development; current exact-source preflight",
        "intent_revision": "r1", "requirements": [review["target"], "Complete actual prior-proof review before a new Lean candidate"],
        "assumptions": [review["assumptions"]], "unresolved_questions": [], "preserved_invariants": invariants,
        "forbidden_changes": forbidden, "success_criteria": ["All source-bound review gates pass", "Prepared provider DEFER yields no candidate"],
        "authority_owner_id": "itakura-hidetoshi", "intent_created_epoch": now, "prior_intent_digests": [],
        "intent_provenance_confirmed": True}, envelope.INTENT_DIGEST_FIELD)
    toolchain = sha((root / "lean-toolchain").read_bytes())
    repo_observation = {"repository_full_name": "itakura-hidetoshi/KuuOS", "source_commit_sha": BASE,
        "source_branch": "main", "tree_digest": TREE, "dependency_lock_digest": sha((root / "lake-manifest.json").read_bytes()),
        "toolchain_digest": toolchain, "toolchain_supported": True, "observed_paths": sorted(files), "unavailable_paths": [],
        "declared_path_count": len(files), "baseline_check_digests": [digest(publication_audit), catalog["catalog_digest"], MATH_SHA, SUBJECT_SHA],
        "baseline_checks_complete": True, "code_owner_scope_digest": digest({"repository": "itakura-hidetoshi/KuuOS",
            "owner": "itakura-hidetoshi", "scope": "authorized source-review preflight", "paths": sorted(files)}),
        "crosses_unowned_boundary": False, "observation_started_epoch": started, "observation_completed_epoch": now,
        "session_id": session, "nonce_digest": sha(os.urandom(32)), "prior_session_ids": [], "prior_nonce_digests": [],
        "prior_observation_digests": [], "observation_collected_by_kernel": False}
    for key in envelope._MUTATION_FIELDS + envelope._AUTHORITY_FIELDS:
        repo_observation[key] = False
    repo_observation = seal(repo_observation, envelope.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    observation_policy = seal({"expected_repository_full_name": "itakura-hidetoshi/KuuOS", "expected_source_commit_sha": BASE,
        "allowed_source_branches": ["main"], "supported_toolchain_digests": [toolchain], "maximum_observed_paths": len(files),
        "maximum_observation_duration": 3600, "require_complete_baseline": True, "require_code_owner_scope": True,
        "allow_partial_observation": False}, envelope.POLICY_DIGEST_FIELD)
    observed = envelope.build_codeai_intent_repository_observation_envelope(intent_packet=intent,
        repository_observation=repo_observation, observation_policy=observation_policy)
    need(observed.status == "ready" and not observed.issues and observed.receipt
         and observed.receipt["codeai_disposition"] == "intent_repository_observation_supported", "original source observation envelope")
    source_receipt = observed.receipt
    text = "\n".join([review["target"], review["assumptions"], review["delta"],
        "This is actual source review of one unproved proposition. Candidate generation is deferred in this preflight.",
        "Broad review digest: " + MATH_SHA, "Subject and legacy review digest: " + SUBJECT_SHA,
        json.dumps({"eight_prior_queries": broad["queries"], "direct_reuse": broad["direct_derivation_separate_target"],
            "unproved_obligations": broad["residual"]}, ensure_ascii=False, sort_keys=True),
        gate.current_kernel_context_text(observer)])
    request = seal({"request_id": session, "request_revision": "r1", "intent_text": text, "candidate_count": 1,
        "request_created_epoch": now, "requirement_trace_ids": ["qi-v678-zero-weight-eqToHom", "preserve-native-v675-root"],
        "test_plan_ids": ["exact-source-review-preflight", "real-MCP-direct-Lean-independent-CI-after-candidate"],
        "risk_labels": ["formal_proof"], "unresolved_candidate_questions": list(broad["residual"]["required_work"]),
        "prior_candidate_digests": [], "prior_producer_session_ids": []}, REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"] = digest(request)
    candidate_policy = seal({"expected_source_observation_receipt_digest": source_receipt[SOURCE_RECEIPT_DIGEST_FIELD],
        "expected_repository_full_name": "itakura-hidetoshi/KuuOS", "expected_source_commit_sha": BASE,
        "allowed_patch_formats": ["unified_diff"], "maximum_patch_bytes": 262144, "maximum_changed_paths": 1,
        "allowed_path_prefixes": ["formal/KUOS/Architecture/QiC60StrictKuuHigherInvertibilityObstructionV6_78.lean"],
        "forbidden_path_prefixes": ["AGENTS.md", ".github", "memoryos"], "allow_deletions": False, "allow_renames": False,
        "allow_binary_patches": False, "allow_submodule_patches": False, "allow_mode_changes": False,
        "require_requirement_trace": True, "require_test_plan": True, "allow_evidence_degradation": False,
        "known_risk_labels": ["formal_proof"], "handover_risk_labels": [], "evaluation_epoch": now,
        "maximum_candidate_age": 3600}, CANDIDATE_POLICY)
    need(len(text.encode()) <= 1048576 and len(json.dumps(files, ensure_ascii=False, sort_keys=True,
         separators=(",", ":")).encode()) <= 8388608, "fixed preflight context budgets")
    synthesis_policy = seal({"allowed_provider_ids": ["local_preflight_defer"], "maximum_provider_calls": 1,
        "maximum_raw_output_bytes": 1024, "maximum_intent_bytes": 1048576, "maximum_repository_snapshot_bytes": 8388608,
        "maximum_proposals": 1, "evaluation_epoch": now, "maximum_response_age": 3600, "maximum_request_age": 3600,
        "allowed_repository_path_prefixes": ["formal", "lean"], "forbidden_repository_path_prefixes": []}, SYNTHESIS_POLICY)
    # The response envelope is really created now. The later callback merely
    # returns it; invocation time is recorded separately. No future clock or
    # fictional model-response timestamp is used.
    prepared = {"provider_response_id": session + "-defer", "producer_session_id": session,
        "response_created_epoch": now, "raw_output": "", "claims_authority": False, "hides_uncertainty": False,
        "bypasses_governance": False, "evidence_missing": True}
    calls = []
    def defer(prompt):
        need(prompt["intent_text"] == text and prompt["repository_files"] == files, "actual original provider context")
        calls.append({"callback_invoked_epoch": int(time.time()), "prompt_digest": digest(prompt),
                      "prepared_response_digest": digest(prepared)})
        return prepared
    result = gate.build_current_kernel_research_synthesis(root=root, observation=observation, packet=packet,
        kernel_receipt=observer, mathematical_review=review, recall_receipt=legacy, subject_receipt=subject,
        source_observation_receipt=source_receipt, repository_files=files, synthesis_request=request,
        provider_adapters=[ProviderAdapter("qi-v678-actual-review-defer", "local_preflight_defer", "prepared-no-candidate", defer)],
        synthesis_policy=synthesis_policy, candidate_policy=candidate_policy)
    need(result["status"] == "FORWARDED_TO_ORIGINAL_CODEAI" and result["provider_forwarded"] is True,
         "actual reviewed target did not reach original CodeAI:" + repr(result))
    synthesis = result["synthesis"]
    need(len(calls) == 1 and len(synthesis.attempts) == 1 and len(synthesis.candidates) == 0
         and synthesis.attempts[0].boundary_status == BOUNDARY_HOLD
         and synthesis.attempts[0].route_reason == "evidence_missing" and synthesis.attempts[0].raw_output_size_bytes == 0
         and synthesis.receipt["repository_mutation_performed"] is False, "prepared DEFER without candidate")
    need(not git(root, "status", "--porcelain", "--untracked-files=no") and load_packets(root) == (old4, old5),
         "canonical and historical packets unchanged")
    for name, value in (("actual-bound-review.json", review), ("actual-library-assessments.json", library_checks),
        ("actual-subject-recall.json", subject), ("actual-subject-assessment.json", subject_check),
        ("actual-legacy-assessment.json", legacy_check), ("actual-kernel-assessment.json", result["kernel_review"]),
        ("intent-packet.json", intent), ("source-observation-input.json", repo_observation),
        ("source-observation-policy.json", observation_policy), ("source-observation-receipt.json", source_receipt),
        ("synthesis-request.json", request), ("synthesis-policy.json", synthesis_policy), ("candidate-policy.json", candidate_policy),
        ("original-codeai-synthesis-receipt.json", synthesis.receipt),
        ("prepared-defer-response.json", prepared), ("provider-callback-trace.json", calls)):
        save(out, name, value)
    context = {p: {"blob": blob(source(p)), "sha256": sha(source(p)), "bytes": len(source(p))} for p in files}
    context_manifest = {"repository_snapshot_digest": digest(files), "paths": context,
        "source_review_scope": "actual declared source texts, not transitive proof certification"}
    save(out, "provider-context-manifest.json", context_manifest)
    summary = {"status": "QI_V678_ACTUAL_RESEARCH_PREFLIGHT_PASSED_PROVIDER_DEFERRED",
        "target": review["target"], "target_count": 1, "source_head": BASE, "source_tree": TREE,
        "packet_digest": PACKET_DIGEST, "catalog_digest": catalog["catalog_digest"],
        "actual_mathematical_review_assertions": True, "synthetic_mathematical_review": False,
        "broad_unique_declarations_reviewed": 162, "subject_anchor_reviews": 67, "legacy_source_file_reviews": 30,
        "nonempty_library_reviews_passed": sum(c["candidate_generation_hint"] for c in library_checks.values()),
        "zero_hit_queries_retained_no_data": [n for n in QUERIES if not fresh[n]["lexical_receipt"]["hits"]],
        "matched_kernel_reviews": len(review["kernel_comparisons"]),
        "supplementary_definition_context_paths": list(CORE_CONTEXT),
        "unobserved_observer_hits_acknowledged": len(review["unobserved_kernel_hit_ids"]),
        "target_bound_review_hint": result["kernel_review"]["candidate_generation_hint"],
        "all_prior_review_gates_satisfied": True, "provider_generation_deferred": True,
        "original_codeai_provider_calls": len(calls), "external_model_called": False,
        "candidate_count": 0, "prepared_response_created_epoch": now,
        "provider_callback_invoked_epoch": calls[0]["callback_invoked_epoch"],
        "old_v05_gate_status": "HOLD_REOBSERVE_KERNEL", "review_digest": digest(review),
        "synthesis_request_digest": digest(request), "context_manifest_digest": digest(context_manifest),
        "baseline_scope": "published current-scope gate, exact source/catalog, and actual review ledgers",
        "next_step": "new separately bound candidate-generation request after this preflight evidence is audited",
        **NO_AUTHORITY}
    save(out, "actual-preflight-receipt.json", summary)
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("canonical", "proposal", "observation", "inputs", "out"):
        parser.add_argument("--" + name, type=Path, required=True)
    args = parser.parse_args(); out = args.out.resolve(); out.mkdir(parents=True, exist_ok=True)
    try:
        packet, members, audit = verify_gate_publication(args.inputs.resolve(), out)
        run = verify_live(args.inputs.resolve(), args.proposal.resolve(), out)
        result = exercise_preflight(args.canonical.resolve(), args.proposal.resolve(), args.observation.resolve(),
                                    packet, members, audit, out)
        save(out, "preflight-ci-binding.json", {"run": run, "actual_preflight_receipt_digest": digest(result),
             "artifact_publication_verified": False, **NO_AUTHORITY})
        print(result["status"], json.dumps(result, sort_keys=True), flush=True)
    except Exception as exc:
        save(out, "actual-preflight-failure.json", {"status": "HOLD", "obstruction": repr(exc),
             "traceback": traceback.format_exc(), **NO_AUTHORITY})
        raise


if __name__ == "__main__":
    main()
