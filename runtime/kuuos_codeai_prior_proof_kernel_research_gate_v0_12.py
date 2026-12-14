"""Reviewed current-scope evidence before the existing CodeAI research gates.

This is an additive entry for the fixed v6.86 current-source scope, not a replacement for
v0.5 or a proof/novelty certificate.  The packet pin is provisional, reconstructed from fixed independent evaluation and repair archives; CI must reproduce it.  Callers cannot
substitute their own trusted digest.  Actual source is rebuilt by the public
v0.12 recall function before any review can reach the unchanged lower gates.
"""
from __future__ import annotations

from collections.abc import Mapping
import json
from pathlib import Path
from typing import Any

from runtime.kuuos_codeai_prior_proof_kernel_memory_v0_12 import recall_current_kernel
from runtime.kuuos_codeai_prior_proof_library_index_v0_3 import build_library_research_synthesis
from runtime.kuuos_codeai_prior_proof_recall_gate_v0_1 import digest, DUPLICATE, RELATIONS


CANDIDATE_PACKET_DIGEST = "5dd25e14bc69a9d7ef5cfe6b30c234c2d5d79f1e8ccfb6b5e3f9bdf0529db890"
PACKET_PROVENANCE = {"catalog":{"artifact":16749057627,"members":6,"sha256":"c9af843018d515805275d36a7e8f736f09680753686af7c569e816fef92f935e","zip_bytes":5100203},"comparison_audit":{"artifact":16799695490,"members":10,"sha256":"f14c3cb6e15c90d3648c82c62db47382a3fee1a820468ac0bffd5796073e920a","zip_bytes":92992},"independent_evaluation":{"artifact":16784587794,"members":512,"sha256":"dc2fc6ebef04365c46bf55cb6fc4f1c61e16a553016d60722caa33eb9a8f4cb8","zip_bytes":63376706},"predecessor_mechanism":{"artifact":16732770576,"members":54,"sha256":"4030d98f8a43810f2849edc33f398caa52bd32af044cd54c744262f4267a1fe8","zip_bytes":303871},"sandbox":{"artifact":16762845087,"members":509,"sha256":"555cc6fa4b2eae71f2e789a7033738571b42b52569c1e6373ee8bd96596e41da","zip_bytes":63332294}}

NO_AUTHORITY = {
    "proof_authority": False,
    "novelty_certified": False,
    "execution_authority": False,
    "merge_authority": False,
    "full_transitive_proof_dependencies_verified": False,
}


def current_kernel_context_text(receipt: Mapping) -> str:
    """Bind the exact selected observations and explicit unknowns to intent."""
    context = {
        "schema": "kuuos.codeai.current_kernel_provider_context.v0.12.r1",
        "kernel_receipt_digest": receipt["receipt_digest"],
        "packet_digest": receipt["packet_digest"],
        "packet_source_archives": PACKET_PROVENANCE,
        "source_head": receipt["source_head"],
        "source_tree": receipt["source_tree"],
        "catalog_digest": receipt["catalog_digest"],
        "lexical_receipt_digest": receipt["lexical_receipt"]["receipt_digest"],
        "status": receipt["status"],
        "matched_observations": receipt["matched_observations"],
        "without_kernel_observation": receipt["without_kernel_observation"],
        "old_v05_gate_status": receipt["old_v05_gate_status"],
        "comparison_repair_receipt_digest": receipt["comparison_repair_receipt_digest"],
        "packet_gate_independent_ci": False,
        "original_independent_workflow_conclusion": "failure",
        **NO_AUTHORITY,
    }
    return ("KuuOS selected current-scope kernel evidence; unobserved hits remain unknown:\n"
            + json.dumps(context, sort_keys=True, ensure_ascii=False, separators=(",", ":")))


def _assess_current_kernel_research(root: Path, observation: Mapping, packet: Mapping,
                                    receipt: Mapping, review: Mapping, *,
                                    synthesis_request: Any, repository_files: Any) -> dict:
    lexical = receipt["lexical_receipt"]
    fresh = recall_current_kernel(
        root, observation, packet, expected_packet_digest=CANDIDATE_PACKET_DIGEST,
        query=lexical["query"], terms=lexical["terms"],
        mode=lexical["mode"], limit=lexical["limit"],
    )
    issues = []
    if observation["scope"] != "canonical_main":
        issues.append("noncanonical_current_kernel_scope")
    if fresh != receipt or review.get("kernel_receipt_digest") != fresh["receipt_digest"]:
        issues.append("stale_or_unbound_current_kernel_recall")
    if fresh["status"] not in ("CURRENT_KERNEL_REVIEW_REQUIRED", "NO_DATA_KERNEL_LEXICAL_REVIEW_ONLY"):
        issues.append(fresh["status"])
    if fresh["lexical_receipt"]["status"] != "REVIEW_REQUIRED":
        issues.append("incomplete_lexical_recall")
    if (fresh["packet_digest"] != CANDIDATE_PACKET_DIGEST or
            review.get("packet_digest") != CANDIDATE_PACKET_DIGEST):
        issues.append("unbound_certified_current_packet")
    if fresh["old_v05_gate_status"] != "HOLD_REOBSERVE_KERNEL":
        issues.append("historical_gate_status_changed")
    if review.get("library_receipt_digest") != fresh["lexical_receipt"]["receipt_digest"]:
        issues.append("unbound_underlying_library_review")

    comparisons = review.get("library_comparisons")
    if not isinstance(comparisons, list):
        comparisons = []
        issues.append("missing_underlying_library_comparisons")
    library_rows = {}
    for comparison in comparisons:
        if (not isinstance(comparison, Mapping) or not isinstance(comparison.get("id"), str)
                or comparison["id"] in library_rows):
            issues.append("invalid_underlying_library_comparison")
            continue
        library_rows[comparison["id"]] = comparison

    expected = {row["lexical_id"]: row for row in fresh["matched_observations"]}
    rows = review.get("kernel_comparisons")
    if not isinstance(rows, list):
        rows = []
        issues.append("missing_current_kernel_comparisons")
    seen = set()
    duplicate = False
    for comparison in rows:
        if not isinstance(comparison, Mapping) or not isinstance(comparison.get("id"), str):
            issues.append("invalid_current_kernel_comparison")
            continue
        identity = comparison["id"]
        matched = expected.get(identity)
        if matched is None or identity in seen:
            issues.append("unknown_or_duplicate_current_kernel_comparison")
            continue
        seen.add(identity)
        row = matched["observation"]
        relation = comparison.get("relation")
        if (comparison.get("observation_digest") != matched["observation_digest"]
                or matched["observation_digest"] != digest(row)
                or comparison.get("type_expr_sha256") != row["type_expr_sha256"]
                or not isinstance(relation, str) or relation not in RELATIONS
                or relation == "unresolved"
                or relation != library_rows.get(identity, {}).get("relation")
                or any(not isinstance(comparison.get(key), str) or not comparison[key].strip()
                       for key in ("type_assumptions_comparison", "type_conclusion_comparison",
                                   "proof_reference_review"))):
            issues.append("unresolved_or_unbound_current_kernel_comparison:" + identity)
            continue
        duplicate |= relation in DUPLICATE
    if seen != set(expected):
        issues.append("unreviewed_current_kernel_observations")
    if fresh["without_kernel_observation"]:
        issues.append("unobserved_current_kernel_scope_HOLD")
    if review.get("unobserved_kernel_hit_ids") != fresh["without_kernel_observation"]:
        issues.append("unobserved_current_kernel_scope_not_acknowledged")

    if (not isinstance(synthesis_request, Mapping)
            or review.get("synthesis_request_binding") != digest(dict(synthesis_request))):
        issues.append("unbound_current_kernel_synthesis_request")
    else:
        intent = synthesis_request.get("intent_text")
        if not isinstance(intent, str) or current_kernel_context_text(fresh) not in intent:
            issues.append("current_kernel_context_missing_from_provider_intent")
    if not isinstance(repository_files, Mapping):
        issues.append("current_kernel_source_context_missing")
    else:
        for matched in expected.values():
            path = matched["observation"]["path"]
            local = root / path
            content = repository_files.get(path)
            if (not isinstance(content, str) or local.is_symlink()
                    or not local.resolve().is_relative_to(root.resolve())
                    or local.read_bytes() != content.encode("utf-8")):
                issues.append("current_kernel_source_context_mismatch:" + path)

    status = "HOLD_RESEARCH_RECALL"
    if not issues:
        if duplicate and review.get("request") == "new":
            status = "HOLD_DUPLICATE_REUSE_REQUIRED"
        elif duplicate and review.get("request") == "reuse":
            status = "REUSE_EXISTING"
        elif review.get("request") in ("bridge", "new"):
            status = "CURRENT_KERNEL_REVIEW_HINT_ONLY"
        else:
            issues.append("unsupported_research_request")
    return {
        "schema": "kuuos.codeai.current_kernel_review.v0.12.r1",
        "status": status,
        "issues": issues,
        "source_head": fresh["source_head"],
        "source_tree": fresh["source_tree"],
        "catalog_digest": fresh["catalog_digest"],
        "packet_digest": CANDIDATE_PACKET_DIGEST,
        "kernel_receipt_digest": fresh["receipt_digest"],
        "review_digest": digest(review),
        "matched_observation_count": len(expected),
        "unobserved_hit_count": len(fresh["without_kernel_observation"]),
        "old_v05_gate_status": fresh["old_v05_gate_status"],
        "candidate_generation_hint": status == "CURRENT_KERNEL_REVIEW_HINT_ONLY",
        "review_assertions_only": True,
        "research_admission_granted": False,
        **NO_AUTHORITY,
    }


def assess_current_kernel_research(root: Path, observation: Mapping, packet: Mapping,
                                   receipt: Mapping, review: Mapping, *,
                                   synthesis_request: Any, repository_files: Any) -> dict:
    """A request-bound review hint; downstream CodeAI checks are still required."""
    try:
        return _assess_current_kernel_research(
            root, observation, packet, receipt, review,
            synthesis_request=synthesis_request, repository_files=repository_files,
        )
    except (ValueError, TypeError, KeyError, OSError, AttributeError, RuntimeError) as exc:
        return {
            "schema": "kuuos.codeai.current_kernel_review.v0.12.r1",
            "status": "HOLD_RESEARCH_RECALL",
            "issues": [type(exc).__name__, str(exc)],
            "candidate_generation_hint": False,
            "research_admission_granted": False,
            "review_assertions_only": True,
            **NO_AUTHORITY,
        }


def build_current_kernel_research_synthesis(*, root: Path, observation: Mapping,
                                           packet: Mapping, kernel_receipt: Mapping,
                                           mathematical_review: Mapping,
                                           recall_receipt: dict,
                                           subject_receipt: dict | None = None,
                                           **kwargs: Any) -> dict:
    """Forward only a fully reviewed residual through the unchanged v0.3 gate.

    A successful handoff means only that the original CodeAI provider was
    reached.  Its returned synthesis and subsequent Lean/CI certificates
    determine candidate and proof status.  No caller-supplied packet pin is
    accepted, and no historical HOLD or old packet is changed.
    """
    try:
        check = assess_current_kernel_research(
            root, observation, packet, kernel_receipt, mathematical_review,
            synthesis_request=kwargs.get("synthesis_request"),
            repository_files=kwargs.get("repository_files"),
        )
        if not check["candidate_generation_hint"]:
            return {"status": "HOLD_RESEARCH_RECALL", "kernel_review": check,
                    "provider_forwarded": False, "synthesis": None, **NO_AUTHORITY}
        # R1 is an isolated construction candidate, not an independently certified mechanism.
        # Even a complete review hint cannot confer authority or reach a live provider.
        return {"status": "HOLD_PACKET_MECHANISM_UNCERTIFIED", "kernel_review": check,
                "provider_forwarded": False, "synthesis": None, **NO_AUTHORITY}
    except (ValueError, TypeError, KeyError, OSError, AttributeError, RuntimeError) as exc:
        return {"status": "HOLD_RESEARCH_RECALL", "issues": [type(exc).__name__, str(exc)],
                "provider_forwarded": False, "synthesis": None, **NO_AUTHORITY}
