#!/usr/bin/env python3
"""Independently replay fixed v0.6 lookup and test the additive research boundary.

The CodeAI exercise is a synthetic review fixture whose deterministic provider
returns HOLD.  It is not mathematical research admission or a Lean candidate.
The fixed source, historical packets, and construction evidence stay immutable.
"""
from __future__ import annotations

import argparse
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import traceback
from unittest.mock import patch
import zipfile

BASE = "dac30d758687068bb4b3816d3847077323d26aa1"
TREE = "57741fbcd5075cad151a5a8b3700e6e0305bccf0"
LOOKUP_BLOB = "c08ca756a95909063fa88cd72b3a7adffec6e8ee"
OBSERVATION_BLOB = "6f9e8981da88de6925f0bfab1de66a54a687dfbe"
PACKET_DIGEST = "2ba490addcc322542a267681f811232a4cfe73dcf688848bb40f5e80f43d1e35"
PUBLICATION = {
    "run": 49047260475, "attempt": 1, "job": 150867576289,
    "runner": 1000449305, "head": "0108034e650cd4a172f5653cd5f06519ec71c24f",
    "artifact": 16647926737, "size": 111889,
    "sha256": "4bed862e52643d55470fdfde40a1859520a3ff1f86d6b7c7fbc65da4982dc3ed",
    "crc_count": 19,
}
QUERIES = ("observer", "inverse-weight", "isiso-weight", "zero-weight",
           "native-assoc", "native-unit", "strict-inverse", "strict-isomorphism")
PUBLIC_QUERIES = ("observer", "inverse-weight")
NO_AUTHORITY = {
    "actual_mathematical_research_admission": False,
    "research_admission_granted": False, "candidate_generated": False,
    "proof_authority": False, "novelty_certified": False,
    "execution_authority": False, "merge_authority": False,
    "full_transitive_proof_dependencies_verified": False,
}


def need(ok, reason):
    if not ok:
        raise ValueError(reason)


def digest(obj):
    return hashlib.sha256(json.dumps(obj, sort_keys=True, ensure_ascii=False,
                                     separators=(",", ":")).encode()).hexdigest()


def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def save(out, name, value):
    with (out / name).open("x", encoding="utf-8") as stream:
        json.dump(value, stream, sort_keys=True, ensure_ascii=False, indent=2)
        stream.write("\n")


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()


def verify_publication(inputs, out):
    run, jobs, artifact = (read(inputs / ("packet-" + n + ".json"))
                           for n in ("run", "jobs", "artifact"))
    p = PUBLICATION
    need(run["id"] == p["run"] and run["head_sha"] == p["head"]
         and run["run_attempt"] == p["attempt"] and run["status"] == "completed"
         and run["conclusion"] == "success", "published construction run")
    need(len(jobs["jobs"]) == 1, "published construction job inventory")
    job = jobs["jobs"][0]
    need(job["id"] == p["job"] and job["runner_id"] == p["runner"]
         and job["run_id"] == p["run"] and job["run_attempt"] == p["attempt"]
         and job["head_sha"] == p["head"] and job["status"] == "completed"
         and job["conclusion"] == "success", "published construction runner")
    need(artifact["id"] == p["artifact"] and artifact["size_in_bytes"] == p["size"]
         and artifact["digest"] == "sha256:" + p["sha256"]
         and artifact["workflow_run"]["id"] == p["run"]
         and artifact["workflow_run"]["head_sha"] == p["head"]
         and artifact["expired"] is False, "published construction artifact metadata")
    raw = (inputs / "packet.zip").read_bytes()
    need(len(raw) == p["size"] and hashlib.sha256(raw).hexdigest() == p["sha256"],
         "published construction actual ZIP bytes")
    with zipfile.ZipFile(inputs / "packet.zip") as archive:
        names = archive.namelist()
        need(len(names) == len(set(names)) == p["crc_count"]
             and archive.testzip() is None, "published construction full CRC")
        need(all(not Path(n).is_absolute() and ".." not in Path(n).parts
                 for n in names), "published artifact paths")
        members = {n: archive.read(n) for n in names}
    packet = json.loads(members["current-kernel-packet-v0_6-r1.json"])
    receipt = json.loads(members["packet-construction-receipt.json"])
    need(digest(packet) == PACKET_DIGEST == receipt["packet_digest"]
         and receipt["status"] == "QI_V678_CURRENT_SCOPE_PACKET_R1_GREEN"
         and receipt["selected_count"] == 27 and receipt["current_count"] == 14
         and receipt["historical_count"] == 13, "fixed construction packet and receipt")
    for key in ("candidate_generated", "research_admission_granted", "proof_authority",
                "novelty_certified", "execution_authority", "merge_authority",
                "full_transitive_proof_dependencies_verified"):
        need(receipt[key] is False and packet[key] is False, "publication boundary:" + key)
    for name in ("packet-run.json", "packet-jobs.json", "packet-artifact.json"):
        shutil.copyfile(inputs / name, out / name)
    (out / "current-kernel-packet-v0_6-r1.json").write_bytes(
        members["current-kernel-packet-v0_6-r1.json"])
    save(out, "construction-byte-audit.json", {
        "publication": p, "zip_sha256_verified": True, "full_crc_verified": True,
        "packet_digest": PACKET_DIGEST,
        "member_sha256": {n: hashlib.sha256(raw).hexdigest() for n, raw in members.items()},
        **NO_AUTHORITY,
    })
    return packet, members


def verify_current_runner(inputs, out, proposal):
    run, jobs = (read(inputs / ("current-" + n + ".json")) for n in ("run", "jobs"))
    run_id, attempt, sha = int(os.environ["GITHUB_RUN_ID"]), int(os.environ["GITHUB_RUN_ATTEMPT"]), os.environ["GITHUB_SHA"]
    need(run["id"] == run_id and run["run_attempt"] == attempt
         and run["head_sha"] == sha == git(proposal, "rev-parse", "HEAD")
         and run["repository"]["full_name"] == "itakura-hidetoshi/KuuOS"
         and run["status"] == "in_progress", "current live run binding")
    need(len(jobs["jobs"]) == 1, "current independent job inventory")
    job = jobs["jobs"][0]
    need(job["run_id"] == run_id and job["run_attempt"] == attempt
         and job["head_sha"] == sha and job["status"] == "in_progress"
         and isinstance(job["runner_id"], int) and job["runner_id"] > 0
         and job["runner_id"] not in (PUBLICATION["runner"], 1000449288, 1000449300)
         and job["runner_name"] == os.environ["RUNNER_NAME"], "distinct current runner")
    for name in ("current-run.json", "current-jobs.json"):
        shutil.copyfile(inputs / name, out / name)
    return {"run": run_id, "attempt": attempt, "head": sha, "job": job["id"],
            "runner": job["runner_id"], "construction_runner": PUBLICATION["runner"],
            "distinct_from_construction_and_both_Lean_runners": True}


def exercise_behavior(root, proposal, lookup_path, observation_path, packet, members, out):
    """May also run locally; results alone do not assert CI/runner certification."""
    need(git(root, "rev-parse", "HEAD") == BASE
         and git(root, "rev-parse", "HEAD^{tree}") == TREE
         and not git(root, "status", "--porcelain", "--untracked-files=no"), "fixed canonical checkout")
    need(blob(lookup_path.read_bytes()) == LOOKUP_BLOB, "immutable published lookup source")
    need(blob(observation_path.read_bytes()) == OBSERVATION_BLOB, "fixed current observation source")
    observation = read(observation_path)
    sys.path.insert(0, str(root))
    sys.dont_write_bytecode = True
    lookup = load_module("runtime.kuuos_codeai_prior_proof_kernel_memory_v0_6", lookup_path)
    gate = load_module("runtime.kuuos_codeai_prior_proof_kernel_research_gate_v0_6",
                       proposal / "runtime/kuuos_codeai_prior_proof_kernel_research_gate_v0_6.py")
    from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_catalog
    from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_5 import load_packets, join_kernel_memory
    need(gate.CERTIFIED_PACKET_DIGEST == PACKET_DIGEST and gate.PACKET_PUBLICATION == PUBLICATION,
         "research wrapper immutable external evidence pin")
    checked = []
    negatives = []
    catalog = build_catalog(root, observation)
    old4, old5 = load_packets(root)
    fresh_receipts = {}
    for name in QUERIES:
        saved = json.loads(members["current-recall-" + name + ".json"])
        lexical = saved["lexical_receipt"]
        if name in PUBLIC_QUERIES:
            fresh = lookup.recall_current_kernel(root, observation, packet,
                expected_packet_digest=PACKET_DIGEST, query=lexical["query"],
                terms=lexical["terms"], mode=lexical["mode"], limit=lexical["limit"])
            method = "public_fresh_recall"
        else:
            # The observer public entry has already bound every packet row to
            # actual source. Reuse that verified inventory for other queries,
            # while join_verified itself recomputes each lexical search.
            fresh = lookup.join_verified(catalog, lexical,
                {r["lexical_id"]: r for r in packet["observations"]}, PACKET_DIGEST)
            method = "joined_verified_inventory"
        need(fresh == saved, "lookup exact replay:" + name)
        need(join_kernel_memory(root, observation, catalog, lexical, old4, old5)["status"]
             == "HOLD_REOBSERVE_KERNEL", "historical HOLD retained:" + name)
        need(len(fresh["matched_observations"]) + len(fresh["without_kernel_observation"])
             == len(lexical["hits"]), "explicit hit partition:" + name)
        fresh_receipts[name] = fresh
        checked.append(method + "_and_historical_hold:" + name)
        save(out, "replayed-recall-" + name + ".json", fresh)

    def rejected(name, function, expected_message):
        try:
            function()
        except ValueError as exc:
            need(expected_message in str(exc), "unexpected negative path:" + name + ":" + str(exc))
            negatives.append({"case": name, "rejected_by": str(exc)})
        else:
            raise ValueError("negative accepted:" + name)

    mutations = [
        ("source_head", lambda p: p.update(source_head="0" * 40), "exact current source scope"),
        ("source_tree", lambda p: p.update(source_tree="0" * 40), "exact current source scope"),
        ("catalog_digest", lambda p: p.update(catalog_digest="0" * 64), "exact current source scope"),
        ("proof_authority", lambda p: p.update(proof_authority=True), "authority and old HOLD boundary"),
        ("old_gate_status", lambda p: p.update(old_v05_gate_status="GREEN"), "authority and old HOLD boundary"),
        ("missing_row", lambda p: p["observations"].pop(), "selected inventory"),
        ("wrong_source_blob", lambda p: p["observations"][0].update(blob="0" * 40), "source binding"),
        ("unapproved_axiom", lambda p: p["observations"][0].update(axioms=["Unapproved.axiom"]), "kernel inventory"),
        ("absent_expected_reference", lambda p: p["observations"][0].update(expected_direct_refs=["Absent.reference"]), "kernel inventory"),
        ("historical_type_drift", lambda p: next(r for r in p["observations"] if r["historical"]).update(type_expr_sha256="0" * 64), "historical observation drift"),
    ]
    for name, mutate, reason in mutations:
        bad = copy.deepcopy(packet)
        mutate(bad)
        # Deliberately recompute only the low-level test pin, to reach semantic
        # checks after the digest guard. The public research wrapper never
        # accepts this test pin as trusted evidence.
        rejected("rehash_semantic:" + name,
                 lambda bad=bad: lookup.bind_packet(root, observation, catalog, bad,
                                                    expected_packet_digest=digest(bad)), reason)
    bad = copy.deepcopy(packet)
    bad["observations"][0]["type_expr_sha256"] = "0" * 64
    rejected("fixed_pin_rejects_tampered_current_observation",
             lambda: lookup.bind_packet(root, observation, catalog, bad,
                                        expected_packet_digest=PACKET_DIGEST), "externally pinned packet digest")

    # Exercise physical source drift in a disposable copy, never in canonical.
    with tempfile.TemporaryDirectory(prefix="v678-source-drift-", dir=out.parent) as directory:
        altered = Path(directory)
        for name in ("formal", "lean"):
            shutil.copytree(root / name, altered / name)
        for name in ("lean-toolchain", "lake-manifest.json", "lakefile.toml"):
            shutil.copy2(root / name, altered / name)
        target = altered / packet["observations"][0]["path"]
        target.write_bytes(target.read_bytes() + b"\n-- synthetic source-drift rejection fixture\n")
        lexical = fresh_receipts["observer"]["lexical_receipt"]
        rejected("actual_source_bytes_changed",
                 lambda: lookup.recall_current_kernel(altered, observation, packet,
                   expected_packet_digest=PACKET_DIGEST, query=lexical["query"],
                   terms=lexical["terms"], mode=lexical["mode"], limit=lexical["limit"]),
                 "materialized source tree differs")

    # Exercise v0.6 -> v0.3 -> v0.2 -> v0.1 -> original CodeAI using
    # mechanically generated synthetic review assertions and a HOLD provider.
    # No assertion below purports to be a mathematical comparison/admission.
    from runtime.kuuos_codeai_prior_proof_subject_gate_v0_2 import recall_subject
    from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
        seal, SOURCE_RECEIPT_DIGEST_FIELD, POLICY_DIGEST_FIELD as CANDIDATE_POLICY_DIGEST_FIELD)
    from runtime.kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 import (
        ProviderAdapter, REQUEST_DIGEST_FIELD, BOUNDARY_HOLD)
    helpers = load_module("v678_original_synthesis_fixture_helpers",
                         root / "tests/test_kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py")
    receipt = fresh_receipts["observer"]
    lexical = receipt["lexical_receipt"]
    subject = recall_subject(root, BASE, lexical["query"])
    need(subject["status"] == "REVIEW_REQUIRED" and subject["direct_topics"], "actual subject recall fixture")
    legacy = subject["lexical_receipt"]
    target = "Synthetic context propagation fixture; no mathematical claim"
    assumptions = "The fixture tests exact scope and review bindings only"
    delta = "No new proof; exercise the existing deterministic HOLD callback"
    consumer = "Synthetic fixture for the unchanged original CodeAI provider boundary"
    review = {
        "request": "bridge", "target": target, "assumptions": assumptions,
        "delta": delta, "consumer": consumer, "reviewer": "synthetic independent gate test only",
        "receipt_digest": legacy["receipt_digest"], "subject_receipt_digest": subject["receipt_digest"],
        "library_receipt_digest": lexical["receipt_digest"], "kernel_receipt_digest": receipt["receipt_digest"],
        "packet_digest": PACKET_DIGEST, "unobserved_kernel_hit_ids": receipt["without_kernel_observation"],
        "parse_gap_reviews": [{"path": g["path"], "blob": g["blob"],
            "disposition": "reviewed_irrelevant", "reason": "synthetic fixture only"}
            for g in lexical["parse_gaps"]],
        "comparisons": [{"path": h["path"], "blob": h["blob"], "line": h["matches"][0]["line"],
            "declaration": "synthetic context reference", "relation": "prerequisite",
            "reason": "synthetic test assertion; no mathematical comparison"} for h in legacy["hits"]],
        "anchor_comparisons": [{"path": a["path"], "declaration": a["declaration"],
            "blob": a["blob"], "line": a["line"], "relation": "prerequisite",
            "reason": "synthetic test assertion", "assumptions_comparison": "fixture only",
            "conclusion_comparison": "fixture only"} for a in subject["anchors"]],
        "library_comparisons": [{"id": h["id"], "source_blob": h["source_blob"],
            "signature_digest": h["signature_digest"], "relation": "prerequisite",
            "reason": "synthetic test assertion", "assumptions_comparison": "fixture only",
            "conclusion_comparison": "fixture only"} for h in lexical["hits"]],
        "kernel_comparisons": [{"id": r["lexical_id"], "relation": "prerequisite",
            "observation_digest": r["observation_digest"],
            "type_expr_sha256": r["observation"]["type_expr_sha256"],
            "type_assumptions_comparison": "fixture only", "type_conclusion_comparison": "fixture only",
            "proof_reference_review": "fixture only"} for r in receipt["matched_observations"]],
    }
    paths = {h["path"] for h in lexical["hits"]} | {h["path"] for h in legacy["hits"]}
    paths.update(a["path"] for a in subject["anchors"])
    files = {p: (root / p).read_bytes().decode("utf-8") for p in sorted(paths)}
    intent = "\n".join([target, assumptions, delta, consumer, gate.current_kernel_context_text(receipt)])
    request = seal(dict(helpers.request(1), intent_text=intent), REQUEST_DIGEST_FIELD)
    review["synthesis_request_binding"] = digest(request)
    source, candidate_policy = helpers.source_and_candidate_policy()
    source = seal(dict(source, source_commit_sha=BASE, resulting_commit_sha=BASE,
                       tree_digest=TREE, observed_path_count=len(files), declared_path_count=len(files)),
                  SOURCE_RECEIPT_DIGEST_FIELD)
    candidate_policy = seal(dict(candidate_policy, expected_source_commit_sha=BASE,
        expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD]),
        CANDIDATE_POLICY_DIGEST_FIELD)
    synthesis_policy = helpers.policy(allowed_provider_ids=["local_model"],
        allowed_repository_path_prefixes=["formal", "lean"], maximum_provider_calls=1, maximum_proposals=1,
        maximum_intent_bytes=len(intent.encode("utf-8")) + 1024,
        maximum_repository_snapshot_bytes=len(json.dumps(files, ensure_ascii=False,
            sort_keys=True, separators=(",", ":")).encode("utf-8")) + 1024)
    calls = []
    def hold_provider(prompt):
        calls.append(prompt)
        return helpers.response(evidence_missing=True)
    kwargs = dict(root=root, observation=observation, packet=packet,
        kernel_receipt=receipt, mathematical_review=review, recall_receipt=legacy,
        subject_receipt=subject, source_observation_receipt=source,
        repository_files=files, synthesis_request=request,
        provider_adapters=[ProviderAdapter("v678-independent-fixture", "local_model", "deterministic-hold", hold_provider)],
        synthesis_policy=synthesis_policy, candidate_policy=candidate_policy)
    result = gate.build_current_kernel_research_synthesis(**kwargs)
    need(result["status"] == "FORWARDED_TO_ORIGINAL_CODEAI" and result["provider_forwarded"] is True,
         "original CodeAI fixture not forwarded:" + repr(result))
    synthesis = result["synthesis"]
    need(len(calls) == 1 and calls[0]["intent_text"] == intent and calls[0]["repository_files"] == files,
         "exact actual original provider context")
    need(len(synthesis.attempts) == 1 and synthesis.attempts[0].boundary_status == BOUNDARY_HOLD
         and len(synthesis.candidates) == 0 and not synthesis.receipt["repository_mutation_performed"]
         and not synthesis.receipt["execution_authority_granted"], "synthetic provider must HOLD without candidate")
    need(result["kernel_review"]["research_admission_granted"] is False, "fixture admission boundary")
    checked.append("actual_v06_v03_v02_v01_original_CodeAI_synthetic_HOLD")
    save(out, "synthetic-provider-boundary.json", {
        "status": result["status"], "provider_calls": len(calls), "candidate_count": 0,
        "boundary_status": synthesis.attempts[0].boundary_status,
        "synthetic_review_assertions": True, "external_model_called": False,
        "source_head": BASE, "source_tree": TREE, "source_scope_relabelled": False,
        "provider_context_path_count": len(files), "subject_anchor_count": len(subject["anchors"]),
        "kernel_review": result["kernel_review"], "library_review": result["downstream"]["library_review"],
        "subject_review": result["downstream"]["downstream"]["subject_review"],
        "legacy_review": result["downstream"]["downstream"]["downstream"]["recall_review"],
        **NO_AUTHORITY,
    })

    def blocked(name, *, actual_fresh=False, fixture_receipt=None, **changes):
        before = len(calls)
        if actual_fresh:
            response = gate.build_current_kernel_research_synthesis(**dict(kwargs, **changes))
            test_scope = "actual_public_fresh_recall"
        else:
            # Review-contract fixtures isolate negative review cases using a
            # previously actually replayed receipt. Lower gates stay real.
            # These cases are never reported as additional public recalls.
            with patch.object(gate, "recall_current_kernel",
                              return_value=receipt if fixture_receipt is None else fixture_receipt):
                response = gate.build_current_kernel_research_synthesis(**dict(kwargs, **changes))
            test_scope = "synthetic_review_contract_cached_recall_fixture"
        need(response["status"] == "HOLD_RESEARCH_RECALL" and response["synthesis"] is None
             and response["provider_forwarded"] is False and len(calls) == before,
             "negative research boundary accepted:" + name)
        negatives.append({"case": name, "test_scope": test_scope, "result": response})

    blocked("missing_review", mathematical_review={})
    stale = copy.deepcopy(receipt); stale["receipt_digest"] = "0" * 64
    blocked("stale_recall", kernel_receipt=stale)
    no_unknowns = copy.deepcopy(review); no_unknowns["unobserved_kernel_hit_ids"] = []
    blocked("unacknowledged_unknown_hit", mathematical_review=no_unknowns)
    incomplete = copy.deepcopy(review); incomplete["kernel_comparisons"].pop()
    blocked("incomplete_kernel_review", mathematical_review=incomplete)
    wrong_type = copy.deepcopy(review); wrong_type["kernel_comparisons"][0]["type_expr_sha256"] = "0" * 64
    blocked("mismatched_type_review", mathematical_review=wrong_type)
    wrong_observation = copy.deepcopy(review); wrong_observation["kernel_comparisons"][0]["observation_digest"] = "0" * 64
    blocked("mismatched_observation_review", mathematical_review=wrong_observation)
    duplicate = copy.deepcopy(review); duplicate["request"] = "new"
    identity = duplicate["kernel_comparisons"][0]["id"]
    duplicate["kernel_comparisons"][0]["relation"] = "equivalent"
    next(r for r in duplicate["library_comparisons"] if r["id"] == identity)["relation"] = "equivalent"
    blocked("duplicate_NEW", mathematical_review=duplicate)
    blocked("tampered_packet_fixed_pin", actual_fresh=True, packet=bad)
    altered_context = dict(files); altered_context[receipt["matched_observations"][0]["observation"]["path"]] += "\n-- false context\n"
    blocked("changed_provider_source", repository_files=altered_context)
    no_intent = seal(dict(request, intent_text="fixture without current packet context"), REQUEST_DIGEST_FIELD)
    bound_no_intent = dict(review, synthesis_request_binding=digest(no_intent))
    blocked("missing_current_provider_context", synthesis_request=no_intent, mathematical_review=bound_no_intent)
    blocked("missing_subject_gate", subject_receipt=None)
    missing_delta = copy.deepcopy(review); missing_delta["delta"] = ""
    blocked("missing_residual_delta_in_original_gate", mathematical_review=missing_delta)
    incomplete_library = copy.deepcopy(review); incomplete_library["library_comparisons"] = [
        r for r in incomplete_library["library_comparisons"] if r["id"] != receipt["without_kernel_observation"][0]]
    blocked("unreviewed_lexical_only_hit_in_original_gate", mathematical_review=incomplete_library)
    zero_receipt = fresh_receipts["isiso-weight"]
    zero_request = seal(dict(request, intent_text="\n".join([
        target, assumptions, delta, consumer, gate.current_kernel_context_text(zero_receipt)])), REQUEST_DIGEST_FIELD)
    zero_review = dict(review, kernel_receipt_digest=zero_receipt["receipt_digest"],
        library_receipt_digest=zero_receipt["lexical_receipt"]["receipt_digest"],
        library_comparisons=[], kernel_comparisons=[], unobserved_kernel_hit_ids=[],
        synthesis_request_binding=digest(zero_request))
    blocked("zero_hit_not_admission", fixture_receipt=zero_receipt, kernel_receipt=zero_receipt,
            mathematical_review=zero_review, synthesis_request=zero_request)

    need(not git(root, "status", "--porcelain", "--untracked-files=no"), "canonical unchanged after tests")
    final4, final5 = load_packets(root)
    need(final4 == old4 and final5 == old5, "historical packets unchanged after tests")
    summary = {"source_head": BASE, "source_tree": TREE, "packet_digest": PACKET_DIGEST,
        "catalog_digest": catalog["catalog_digest"], "selected_count": 27,
        "public_recall_cases": len(PUBLIC_QUERIES), "verified_query_cases": len(QUERIES),
        "positive_checks": checked,
        "rejection_case_count": len(negatives), "rejections": negatives,
        "old_v05_gate_status": "HOLD_REOBSERVE_KERNEL", "canonical_tracked_files_unchanged": True,
        "historical_packets_unchanged": True, "synthetic_provider_calls": len(calls),
        "synthetic_provider_candidate_count": 0, **NO_AUTHORITY}
    save(out, "behavior-tests.json", summary)
    return summary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("canonical", "proposal", "lookup", "observation", "inputs", "out"):
        parser.add_argument("--" + name, type=Path, required=True)
    args = parser.parse_args()
    out = args.out.resolve(); out.mkdir(parents=True, exist_ok=True)
    try:
        packet, members = verify_publication(args.inputs.resolve(), out)
        runner = verify_current_runner(args.inputs.resolve(), out, args.proposal.resolve())
        result = exercise_behavior(args.canonical.resolve(), args.proposal.resolve(),
                                   args.lookup.resolve(), args.observation.resolve(), packet, members, out)
        receipt = {"status": "QI_V678_CURRENT_SCOPE_LOOKUP_INDEPENDENT_GREEN",
            "runner": runner, "packet_publication": PUBLICATION, "packet_digest": PACKET_DIGEST,
            "source_head": BASE, "source_tree": TREE, "catalog_digest": result["catalog_digest"],
            "public_recall_cases": result["public_recall_cases"], "selected_count": 27,
            "verified_query_cases": result["verified_query_cases"],
            "rejection_case_count": result["rejection_case_count"],
            "published_lookup_independently_replayed": True,
            "new_research_wrapper_synthetic_tests_passed": True,
            "actual_mathematical_review_performed_by_this_script": False,
            "old_v05_gate_status": "HOLD_REOBSERVE_KERNEL",
            "artifact_publication_verified": False, "behavior_receipt_digest": digest(result),
            **NO_AUTHORITY}
        save(out, "independent-gate-receipt.json", receipt)
        print("QI_V678_CURRENT_SCOPE_LOOKUP_INDEPENDENT_GREEN", json.dumps(receipt, sort_keys=True), flush=True)
    except Exception as exc:
        save(out, "independent-gate-failure.json", {"status": "HOLD", "obstruction": repr(exc),
             "traceback": traceback.format_exc(), **NO_AUTHORITY})
        raise


if __name__ == "__main__":
    main()
