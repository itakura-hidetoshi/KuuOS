#!/usr/bin/env python3
from __future__ import annotations

import hashlib
import json
import pathlib
import sys
import tempfile
from typing import Any

REPOSITORY_ROOT = pathlib.Path(__file__).resolve().parents[1]
if str(REPOSITORY_ROOT) not in sys.path:
    sys.path.insert(0, str(REPOSITORY_ROOT))

from runtime.kuuos_runtime_two_truths_noncollapse_v7_11 import (
    BLOCKED,
    DISTINCT_PARAMARTHA,
    PARAMARTHA_HELD,
    PARAMARTHA_OBSTRUCTED,
    PARAMARTHA_STABLE,
    SOURCE_CHOICE_HELD,
    SOURCE_CHOICE_INVARIANT,
    SOURCE_CHOICE_OBSTRUCTED,
    PARTIAL,
    READY,
    SAME_PARAMARTHA_DISTINCT_SAMVRTI,
    SAME_PARAMARTHA_SAME_SAMVRTI,
    SAME_PARAMARTHA_SAMVRTI_UNRESOLVED,
    build_two_truths_noncollapse,
)

PLAN = "two_truths_noncollapse_plan_v7_11.json"
SOURCE = "invariant_projection_choice_independence_packet_v7_10.json"
SAMVRTI = "two_truths_samvrti_worlds_input_v7_11.json"
OUTPUT = "two_truths_noncollapse_packet_v7_11.json"


def sha(value: Any) -> str:
    return hashlib.sha256(
        json.dumps(
            value,
            ensure_ascii=False,
            sort_keys=True,
            separators=(",", ":"),
        ).encode("utf-8")
    ).hexdigest()


def authority() -> dict[str, Any]:
    return {
        "authority_status": "KUUOS_TWO_TRUTHS_NONCOLLAPSE_AUTHORITY_READY",
        "plan_read_allowed": True,
        "source_choice_packet_read_allowed": True,
        "samvrti_input_read_allowed": True,
        "output_write_allowed": True,
        "receipt_write_allowed": True,
        "audit_append_allowed": True,
    }


def ctx(root: pathlib.Path) -> dict[str, Any]:
    return {
        "runtime_root": str(root),
        "two_truths_noncollapse_enabled": True,
        "apply_two_truths_noncollapse": True,
    }


def source_packet() -> dict[str, Any]:
    return {
        "version": "kuuos_runtime_invariant_projection_choice_independence_v7_10",
        "status": "KUUOS_INVARIANT_PROJECTION_CHOICE_INDEPENDENCE_READY",
        "normalized_observable_id": "kuuos-normalized-meaning-v1",
        "normalized_schema_digest": "a" * 64,
        "projection_presentations": [],
        "semantic_subjects": [
            {
                "semantic_subject_id": "subject-A",
                "projection_choice_status": "projection_choice_invariant",
                "projection_presentations": [],
                "projection_count": 2,
                "distinct_local_invariant_digest_count": 2,
                "local_invariants_may_differ": True,
                "normalized_observable_digest": "1" * 64,
                "choice_independent_carrier_element_id": "paramartha-shared",
                "projection_id_defines_semantic_identity": False,
                "local_invariant_equality_required": False,
                "normalized_observable_defines_choice_independent_meaning": True,
            },
            {
                "semantic_subject_id": "subject-B",
                "projection_choice_status": "projection_choice_invariant",
                "projection_presentations": [],
                "projection_count": 2,
                "distinct_local_invariant_digest_count": 2,
                "local_invariants_may_differ": True,
                "normalized_observable_digest": "1" * 64,
                "choice_independent_carrier_element_id": "paramartha-shared",
                "projection_id_defines_semantic_identity": False,
                "local_invariant_equality_required": False,
                "normalized_observable_defines_choice_independent_meaning": True,
            },
            {
                "semantic_subject_id": "subject-C",
                "projection_choice_status": "projection_choice_invariant",
                "projection_presentations": [],
                "projection_count": 2,
                "distinct_local_invariant_digest_count": 1,
                "local_invariants_may_differ": True,
                "normalized_observable_digest": "2" * 64,
                "choice_independent_carrier_element_id": "paramartha-other",
                "projection_id_defines_semantic_identity": False,
                "local_invariant_equality_required": False,
                "normalized_observable_defines_choice_independent_meaning": True,
            },
        ],
        "choice_independent_carrier_element_ids": [
            "paramartha-other",
            "paramartha-shared",
        ],
        "obstruction_witnesses": [],
        "summary": {},
        "dependent_origination_boundary": {
            "projection_choice_is_presentation": True,
            "projection_id_defines_semantic_identity": False,
            "local_invariant_equality_required": False,
            "different_local_invariants_may_share_normalized_meaning": True,
            "normalized_observable_defines_choice_independent_meaning": True,
            "choice_independent_carrier_identity_ignores_projection_id": True,
            "normalization_choice_is_substance": False,
            "normalized_observable_is_ultimate_truth": False,
            "formal_normalization_equivalence_claimed": False,
            "source_authority_transferred": False,
            "python_formal_theorem_authority": False,
            "formal_v1_28_normalization_choice_theorem_replaced": False,
        },
    }


def world(
    subject_id: str,
    world_id: str,
    conventional_value: Any = None,
    *,
    state: str = "observed",
    scope: Any = None,
    conditions: Any = None,
    governance_boundary: Any = None,
    action_constraints: Any = None,
    visible_residuals: Any = None,
    lineage_char: str = "b",
) -> dict[str, Any]:
    return {
        "semantic_subject_id": subject_id,
        "samvrti_world_id": world_id,
        "samvrti_state": state,
        "conventional_operational_value": (
            conventional_value if state == "observed" else None
        ),
        "scope": scope,
        "conditions": conditions,
        "governance_boundary": governance_boundary,
        "action_constraints": action_constraints,
        "visible_residuals": visible_residuals,
        "lineage_digest": lineage_char * 64 if state == "observed" else "",
    }


def samvrti_packet(
    source: dict[str, Any],
    worlds: list[dict[str, Any]],
) -> dict[str, Any]:
    return {
        "version": "kuuos_two_truths_samvrti_worlds_input_v7_11",
        "source_choice_packet_digest": sha(source),
        "world_presentations": worlds,
    }


def plan(source: dict[str, Any]) -> dict[str, Any]:
    return {
        "version": "kuuos_two_truths_noncollapse_plan_v7_11",
        "source_choice_packet_digest": sha(source),
        "read_only": True,
        "two_truths_noncollapse_required": True,
        "paramartha_equivalence_may_erase_samvrti_difference": False,
        "samvrti_difference_is_error": False,
        "conventional_substitution_requires_samvrti_equivalence": True,
        "paramartha_carrier_is_ultimate_substance": False,
        "source_authority_transfer_allowed": False,
        "max_samvrti_value_bytes": 16384,
    }


def write_case(
    root: pathlib.Path,
    source: dict[str, Any],
    samvrti: dict[str, Any],
    *,
    override_plan: dict[str, Any] | None = None,
) -> None:
    (root / SOURCE).write_text(json.dumps(source), encoding="utf-8")
    (root / SAMVRTI).write_text(json.dumps(samvrti), encoding="utf-8")
    (root / PLAN).write_text(
        json.dumps(override_plan or plan(source)),
        encoding="utf-8",
    )


def test_same_paramartha_distinct_samvrti_is_valid_noncollapse() -> None:
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        source = source_packet()

        worlds = samvrti_packet(
            source,
            [
                world(
                    "subject-A",
                    "clinical-world",
                    {"action": "treat"},
                    scope={"domain": "clinical"},
                    conditions=["patient-present"],
                    governance_boundary={"authority": "clinical"},
                    action_constraints=["consent-required"],
                    visible_residuals=["uncertainty"],
                    lineage_char="c",
                ),
                world(
                    "subject-B",
                    "research-world",
                    {"action": "analyze"},
                    scope={"domain": "research"},
                    conditions=["dataset-present"],
                    governance_boundary={"authority": "research"},
                    action_constraints=["no-direct-care"],
                    visible_residuals=["external-validity"],
                    lineage_char="d",
                ),
                world(
                    "subject-C",
                    "other-world",
                    {"action": "observe"},
                    scope={"domain": "other"},
                    conditions=["other"],
                    governance_boundary={"authority": "other"},
                    action_constraints=["other"],
                    visible_residuals=["other"],
                    lineage_char="e",
                ),
            ],
        )
        write_case(root, source, worlds)

        result = build_two_truths_noncollapse(
            runtime_context=ctx(root),
            authority_packet=authority(),
        )
        assert result.status == READY, result.to_dict()
        assert result.same_paramartha_distinct_samvrti_count == 1

        out = json.loads((root / OUTPUT).read_text())
        pair = next(
            p
            for p in out["two_truths_relations"]
            if {
                p["left_semantic_subject_id"],
                p["right_semantic_subject_id"],
            }
            == {"subject-A", "subject-B"}
        )
        assert pair["two_truths_relation"] == SAME_PARAMARTHA_DISTINCT_SAMVRTI
        assert pair["same_paramartha_meaning"] is True
        assert pair["conventional_substitution_allowed"] is False
        assert pair["samvrti_distinction_required"] is True
        assert pair["samvrti_difference_is_error"] is False
        assert out["two_truths_boundary"]["same_paramartha_does_not_imply_conventional_substitutability"] is True


def test_same_paramartha_same_samvrti_allows_conventional_substitution() -> None:
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        source = source_packet()
        common = {
            "action": "observe",
            "state": "stable",
        }
        common_scope = {"domain": "shared"}
        common_conditions = ["same-condition"]
        common_governance = {"authority": "same"}
        common_constraints = ["same-constraint"]
        common_residuals = ["same-residual"]

        worlds = samvrti_packet(
            source,
            [
                world(
                    "subject-A",
                    "world-label-A",
                    common,
                    scope=common_scope,
                    conditions=common_conditions,
                    governance_boundary=common_governance,
                    action_constraints=common_constraints,
                    visible_residuals=common_residuals,
                    lineage_char="f",
                ),
                world(
                    "subject-B",
                    "world-label-B",
                    common,
                    scope=common_scope,
                    conditions=common_conditions,
                    governance_boundary=common_governance,
                    action_constraints=common_constraints,
                    visible_residuals=common_residuals,
                    lineage_char="f",
                ),
                world(
                    "subject-C",
                    "other-world",
                    {"action": "other"},
                    scope={"domain": "other"},
                    conditions=["other"],
                    governance_boundary={"authority": "other"},
                    action_constraints=["other"],
                    visible_residuals=["other"],
                    lineage_char="1",
                ),
            ],
        )
        write_case(root, source, worlds)

        result = build_two_truths_noncollapse(
            runtime_context=ctx(root),
            authority_packet=authority(),
        )
        assert result.status == READY, result.to_dict()
        assert result.same_paramartha_same_samvrti_count == 1

        out = json.loads((root / OUTPUT).read_text())
        pair = next(
            p
            for p in out["two_truths_relations"]
            if {
                p["left_semantic_subject_id"],
                p["right_semantic_subject_id"],
            }
            == {"subject-A", "subject-B"}
        )
        assert pair["two_truths_relation"] == SAME_PARAMARTHA_SAME_SAMVRTI
        assert pair["conventional_substitution_allowed"] is True
        assert pair["samvrti_distinction_required"] is False


def test_same_paramartha_missing_samvrti_is_partial_not_collapse() -> None:
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        source = source_packet()
        worlds = samvrti_packet(
            source,
            [
                world(
                    "subject-A",
                    "world-A",
                    {"action": "observe"},
                    scope={"domain": "shared"},
                    conditions=["condition"],
                    governance_boundary={"authority": "shared"},
                    action_constraints=["constraint"],
                    visible_residuals=["residual"],
                    lineage_char="2",
                ),
                world(
                    "subject-B",
                    "world-B",
                    state="held",
                ),
                world(
                    "subject-C",
                    "world-C",
                    {"action": "other"},
                    scope={"domain": "other"},
                    conditions=["other"],
                    governance_boundary={"authority": "other"},
                    action_constraints=["other"],
                    visible_residuals=["other"],
                    lineage_char="3",
                ),
            ],
        )
        write_case(root, source, worlds)

        result = build_two_truths_noncollapse(
            runtime_context=ctx(root),
            authority_packet=authority(),
        )
        assert result.status == PARTIAL, result.to_dict()
        assert result.unresolved_samvrti_pair_count == 1

        out = json.loads((root / OUTPUT).read_text())
        pair = next(
            p
            for p in out["two_truths_relations"]
            if {
                p["left_semantic_subject_id"],
                p["right_semantic_subject_id"],
            }
            == {"subject-A", "subject-B"}
        )
        assert pair["two_truths_relation"] == SAME_PARAMARTHA_SAMVRTI_UNRESOLVED
        assert pair["conventional_substitution_allowed"] is False


def test_world_label_alone_does_not_define_conventional_difference() -> None:
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        source = source_packet()
        common_kwargs = dict(
            conventional_value={"action": "same"},
            scope={"domain": "same"},
            conditions=["same"],
            governance_boundary={"authority": "same"},
            action_constraints=["same"],
            visible_residuals=["same"],
            lineage_char="4",
        )
        worlds = samvrti_packet(
            source,
            [
                world("subject-A", "label-one", **common_kwargs),
                world("subject-B", "label-two", **common_kwargs),
                world(
                    "subject-C",
                    "other",
                    {"action": "other"},
                    scope={"domain": "other"},
                    conditions=["other"],
                    governance_boundary={"authority": "other"},
                    action_constraints=["other"],
                    visible_residuals=["other"],
                    lineage_char="5",
                ),
            ],
        )
        write_case(root, source, worlds)

        result = build_two_truths_noncollapse(
            runtime_context=ctx(root),
            authority_packet=authority(),
        )
        assert result.status == READY

        out = json.loads((root / OUTPUT).read_text())
        pair = next(
            p
            for p in out["two_truths_relations"]
            if {
                p["left_semantic_subject_id"],
                p["right_semantic_subject_id"],
            }
            == {"subject-A", "subject-B"}
        )
        assert pair["two_truths_relation"] == SAME_PARAMARTHA_SAME_SAMVRTI


def test_raw_conventional_values_not_persisted() -> None:
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        source = source_packet()
        marker = "RAW-CONVENTIONAL-MUST-NOT-PERSIST"
        worlds = samvrti_packet(
            source,
            [
                world(
                    "subject-A",
                    "world-A",
                    {"marker": marker},
                    scope={"domain": "A"},
                    conditions=["A"],
                    governance_boundary={"authority": "A"},
                    action_constraints=["A"],
                    visible_residuals=["A"],
                    lineage_char="6",
                ),
                world(
                    "subject-B",
                    "world-B",
                    {"marker": marker},
                    scope={"domain": "A"},
                    conditions=["A"],
                    governance_boundary={"authority": "A"},
                    action_constraints=["A"],
                    visible_residuals=["A"],
                    lineage_char="6",
                ),
                world(
                    "subject-C",
                    "world-C",
                    {"other": True},
                    scope={"domain": "C"},
                    conditions=["C"],
                    governance_boundary={"authority": "C"},
                    action_constraints=["C"],
                    visible_residuals=["C"],
                    lineage_char="7",
                ),
            ],
        )
        write_case(root, source, worlds)
        result = build_two_truths_noncollapse(
            runtime_context=ctx(root),
            authority_packet=authority(),
        )
        assert result.status == READY
        assert marker not in (root / OUTPUT).read_text()


def test_stale_source_binding_blocks() -> None:
    with tempfile.TemporaryDirectory() as td:
        root = pathlib.Path(td)
        source = source_packet()
        worlds = samvrti_packet(source, [])
        worlds["source_choice_packet_digest"] = "0" * 64
        write_case(root, source, worlds)

        result = build_two_truths_noncollapse(
            runtime_context=ctx(root),
            authority_packet=authority(),
        )
        assert result.status == BLOCKED, result.to_dict()
        assert "samvrti_source_choice_packet_digest_mismatch" in result.blockers
        assert not (root / OUTPUT).exists()


def test_pair_evidence_and_substitution() -> None:
    states = {
        SOURCE_CHOICE_INVARIANT: PARAMARTHA_STABLE,
        SOURCE_CHOICE_HELD: PARAMARTHA_HELD,
        SOURCE_CHOICE_OBSTRUCTED: PARAMARTHA_OBSTRUCTED,
    }
    for a in states:
        for b in states:
            for equal_ids in (True, False):
                source = source_packet()
                left, right = source["semantic_subjects"][:2]
                left["projection_choice_status"] = a
                right["projection_choice_status"] = b
                if not equal_ids:
                    right["choice_independent_carrier_element_id"] = "paramartha-other"
                worlds = samvrti_packet(source, [
                    world(f"subject-{key}", key, {"action": "same"},
                          scope={"domain": "same"}, conditions=["same"],
                          governance_boundary={"authority": "same"},
                          action_constraints=["same"], visible_residuals=["same"])
                    for key in "ABC"
                ])
                with tempfile.TemporaryDirectory() as td:
                    root = pathlib.Path(td)
                    write_case(root, source, worlds)
                    result = build_two_truths_noncollapse(
                        runtime_context=ctx(root), authority_packet=authority(),
                    )
                    out = json.loads((root / OUTPUT).read_text())
                pair = next(p for p in out["two_truths_relations"]
                            if p["left_semantic_subject_id"] == "subject-A"
                            and p["right_semantic_subject_id"] == "subject-B")
                if SOURCE_CHOICE_OBSTRUCTED in (a, b):
                    expected = PARAMARTHA_OBSTRUCTED
                elif SOURCE_CHOICE_HELD in (a, b):
                    expected = PARAMARTHA_HELD
                else:
                    expected = SAME_PARAMARTHA_SAME_SAMVRTI if equal_ids else DISTINCT_PARAMARTHA
                stable = a == b == SOURCE_CHOICE_INVARIANT
                assert pair["two_truths_relation"] == expected, (a, b, pair)
                assert pair["left_paramartha_state"] == states[a]
                assert pair["right_paramartha_state"] == states[b]
                assert pair["same_paramartha_meaning"] is (equal_ids if stable else None)
                assert pair["conventional_substitution_allowed"] is (stable and equal_ids)
                assert pair["samvrti_distinction_required"] is not (stable and equal_ids)
                assert result.status == (READY if stable else PARTIAL)


def test_invalid_stable_carrier_blocks_comparison() -> None:
    for value in (None, 1, "  "):
        with tempfile.TemporaryDirectory() as td:
            root = pathlib.Path(td)
            source = source_packet()
            source["semantic_subjects"][0]["choice_independent_carrier_element_id"] = value
            write_case(root, source, samvrti_packet(source, []))
            result = build_two_truths_noncollapse(
                runtime_context=ctx(root), authority_packet=authority(),
            )
            assert result.status == BLOCKED
            assert "source_subject_0_stable_carrier_missing" in result.blockers


def descent_source(case: str, *, refreshed: bool) -> dict[str, Any]:
    from runtime.kuuos_runtime_invariant_projection_choice_independence_v7_10 import (
        _diagnose_subject,
    )
    source = source_packet()
    charts = [
        dict(projection_id=k, projection_schema_digest=sha(k),
             comparison_certificate_digest=sha(["certificate", k]))
        for k in ("north", "south")
    ]
    source["projection_presentations"] = charts
    for i, sid in enumerate(("subject-A", "subject-B", "subject-C")):
        projections = []
        for index, chart in enumerate(charts):
            state = "observed"
            if i == 0 and index and not refreshed and case not in (
                "world", "world_swap", "stable_only", "obstruction_only",
            ):
                state = "held"
            value = "other" if i == 2 or (i == 0 and case == "distinct") else "shared"
            if index and ((i == 0 and case == "obstructed" and refreshed)
                          or (i == 1 and case in ("obstruction_only", "mixed"))):
                value = "conflict"
            row = dict(invariant_state=state,
                       local_invariant_digest=sha([sid, index]) if state == "observed" else "",
                       normalized_observable_digest=sha(value) if state == "observed" else "")
            projections.append(dict(chart, subjects={sid: row}))
        subject, _ = _diagnose_subject(
            sid, projections, normalized_observable_id=source["normalized_observable_id"],
            normalized_schema_digest=source["normalized_schema_digest"],
        )
        source["semantic_subjects"][i] = subject
    if case == "empty_cover":
        source["projection_presentations"] = []
    return source


def test_automatic_reobservation() -> None:
    from unittest.mock import patch

    rejected = {
        "empty_cover": "missing_cover", "forged": "global_reconstruction_mismatch",
        "drift": "temporal_overlap_conflict", "disagree": "overlap_conflict",
        "missing": "incomplete_cover", "duplicate": "invalid_restriction",
        "wrong_chart": "chart_binding_mismatch", "peer": "global_reconstruction_mismatch",
    }
    for case in ("same", "distinct", "obstructed", "unchanged", "world", "world_swap",
                 "stale", "schema", "policy", "other_subject", "denied",
                 "stable_only", "obstruction_only", "mixed", *rejected):
        with tempfile.TemporaryDirectory() as td:
            root = pathlib.Path(td)
            source = descent_source(case, refreshed=False)
            rows = [world("subject-" + k, k, "private-value") for k in "ABC"]
            if case in ("world", "world_swap"):
                rows[0] = world("subject-A", "A", state="held")
            write_case(root, source, samvrti_packet(source, rows))
            initial_digest = sha(source)

            def publish_update(delay: float) -> None:
                assert 0 < delay <= 1
                if case == "unchanged":
                    return
                source.update(descent_source(case, refreshed=True))
                a, b, c = source["semantic_subjects"]
                local = a["projection_presentations"]
                if case == "forged":
                    a["choice_independent_carrier_element_id"] = "forged"
                elif case == "peer":
                    b["normalized_observable_digest"] = sha("fake")
                elif case == "drift":
                    local[0]["normalized_observable_digest"] = sha("revised")
                elif case == "disagree":
                    local[1]["normalized_observable_digest"] = sha("different")
                elif case == "missing":
                    local.pop()
                elif case == "duplicate":
                    local[1] = local[0]
                elif case == "wrong_chart":
                    local[1]["comparison_certificate_digest"] = sha("wrong")
                elif case == "same":
                    local.reverse()
                elif case in ("world", "world_swap"):
                    rows[0] = world("subject-A", "A" if case == "world" else "Z", "private-value")
                elif case == "schema":
                    source["normalized_schema_digest"] = "f" * 64
                elif case == "other_subject":
                    c["choice_independent_carrier_element_id"] = "paramartha-shared"
                updated = plan(source)
                if case == "policy":
                    updated["max_samvrti_value_bytes"] = 4096
                if case == "stale":
                    updated["source_choice_packet_digest"] = initial_digest
                write_case(root, source, samvrti_packet(source, rows), override_plan=updated)

            permissions = authority()
            if case == "denied":
                permissions["source_choice_packet_read_allowed"] = False
            with patch("time.sleep", side_effect=publish_update) as wait:
                result = build_two_truths_noncollapse(
                    runtime_context=ctx(root), authority_packet=permissions,
                )
            expected = int(case not in ("stable_only", "obstruction_only", "denied"))
            assert wait.call_count == expected, case
            audit = pathlib.Path(result.audit_path).read_text().splitlines()
            assert len(audit) == 1 and "private-value" not in audit[0]
            trace = json.loads(audit[0])["reobservation"]
            assert trace["attempts"] == expected
            if expected:
                assert trace["initial_source_digest"] == initial_digest
                assert trace["final_source_digest"] == sha(source)
            if case in rejected:
                assert trace["descent"] == rejected[case], case
                assert result.status == BLOCKED and not (root / OUTPUT).exists()
                continue
            if case in ("same", "distinct", "world", "mixed"):
                assert trace["descent"] == "verified", case
            if case in ("denied", "world_swap", "stale", "schema", "other_subject", "policy"):
                assert result.status == BLOCKED and not (root / OUTPUT).exists(), case
                continue
            out = json.loads((root / OUTPUT).read_text())
            assert out["source_choice_packet_digest"] == sha(source)
            pair = out["two_truths_relations"][0]
            if case in ("mixed", "obstruction_only", "obstructed"):
                relation = PARAMARTHA_OBSTRUCTED
            elif case == "unchanged":
                relation = PARAMARTHA_HELD
            elif case == "distinct":
                relation = DISTINCT_PARAMARTHA
            else:
                relation = SAME_PARAMARTHA_SAME_SAMVRTI
            assert pair["two_truths_relation"] == relation, case
            assert pair["conventional_substitution_allowed"] is (relation == SAME_PARAMARTHA_SAME_SAMVRTI)
            assert result.status == (PARTIAL if relation in (PARAMARTHA_OBSTRUCTED, PARAMARTHA_HELD) else READY)


def main() -> int:
    test_automatic_reobservation()
    test_invalid_stable_carrier_blocks_comparison()
    test_pair_evidence_and_substitution()
    test_same_paramartha_distinct_samvrti_is_valid_noncollapse()
    test_same_paramartha_same_samvrti_allows_conventional_substitution()
    test_same_paramartha_missing_samvrti_is_partial_not_collapse()
    test_world_label_alone_does_not_define_conventional_difference()
    test_raw_conventional_values_not_persisted()
    test_stale_source_binding_blocks()
    print("PASS: KuuOS Two Truths Non-collapse v7.11")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
