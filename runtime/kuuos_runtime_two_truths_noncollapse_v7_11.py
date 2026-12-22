#!/usr/bin/env python3
from __future__ import annotations

from dataclasses import asdict, dataclass
import hashlib
import itertools
import json
import os
import pathlib
import time
from typing import Any, Mapping

VERSION = "kuuos_runtime_two_truths_noncollapse_v7_11"
PLAN_VERSION = "kuuos_two_truths_noncollapse_plan_v7_11"
SAMVRTI_INPUT_VERSION = "kuuos_two_truths_samvrti_worlds_input_v7_11"
SOURCE_VERSION = "kuuos_runtime_invariant_projection_choice_independence_v7_10"

READY = "KUUOS_TWO_TRUTHS_NONCOLLAPSE_READY"
PARTIAL = "KUUOS_TWO_TRUTHS_NONCOLLAPSE_PARTIAL"
BLOCKED = "KUUOS_TWO_TRUTHS_NONCOLLAPSE_BLOCKED"

PARAMARTHA_STABLE = "paramartha_equivalence_available"
PARAMARTHA_HELD = "paramartha_equivalence_held"
PARAMARTHA_OBSTRUCTED = "paramartha_equivalence_obstructed"

SAMVRTI_OBSERVED = "observed"
SAMVRTI_HELD = "held"
SAMVRTI_UNAVAILABLE = "unavailable"

SAME_PARAMARTHA_SAME_SAMVRTI = "same_paramartha_same_samvrti_operation"
SAME_PARAMARTHA_DISTINCT_SAMVRTI = "same_paramartha_distinct_samvrti_worlds"
SAME_PARAMARTHA_SAMVRTI_UNRESOLVED = "same_paramartha_samvrti_unresolved"
DISTINCT_PARAMARTHA = "distinct_paramartha_meaning"

SOURCE_CHOICE_INVARIANT = "projection_choice_invariant"
SOURCE_CHOICE_HELD = "projection_choice_invariance_held"
SOURCE_CHOICE_OBSTRUCTED = "projection_choice_invariance_obstructed"


@dataclass(frozen=True)
class TwoTruthsNoncollapseResult:
    version: str
    status: str
    packet_id: str
    runtime_root: str
    semantic_subject_count: int
    stable_paramartha_subject_count: int
    held_paramartha_subject_count: int
    obstructed_paramartha_subject_count: int
    samvrti_world_count: int
    same_paramartha_pair_count: int
    same_paramartha_same_samvrti_count: int
    same_paramartha_distinct_samvrti_count: int
    unresolved_samvrti_pair_count: int
    output_path: str
    receipt_path: str
    audit_path: str
    output_written: bool
    blockers: list[str]
    warnings: list[str]

    def to_dict(self) -> dict[str, Any]:
        return asdict(self)


def _m(value: Any) -> Mapping[str, Any]:
    return value if isinstance(value, Mapping) else {}


def _sha(value: Any) -> str:
    return hashlib.sha256(
        json.dumps(
            value,
            ensure_ascii=False,
            sort_keys=True,
            separators=(",", ":"),
        ).encode("utf-8")
    ).hexdigest()


def _root(value: Any, blockers: list[str]) -> pathlib.Path:
    if not value:
        blockers.append("runtime_root_missing")
        return pathlib.Path(".").resolve()
    root = pathlib.Path(str(value)).expanduser().resolve()
    if root == pathlib.Path("/").resolve():
        blockers.append("runtime_root_forbidden")
    return root


def _read_json(path: pathlib.Path) -> dict[str, Any]:
    if not path.is_file():
        return {}
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeDecodeError, json.JSONDecodeError):
        return {}
    return value if isinstance(value, dict) else {}


def _write_json(path: pathlib.Path, value: Mapping[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + ".tmp")
    tmp.write_text(
        json.dumps(dict(value), ensure_ascii=False, sort_keys=True, indent=2) + "\n",
        encoding="utf-8",
    )
    os.replace(tmp, path)


def _append_jsonl(path: pathlib.Path, value: Mapping[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as handle:
        handle.write(json.dumps(dict(value), ensure_ascii=False, sort_keys=True) + "\n")


def _serialized_size(value: Any) -> int:
    return len(
        json.dumps(
            value,
            ensure_ascii=False,
            sort_keys=True,
            separators=(",", ":"),
        ).encode("utf-8")
    )


def _i(value: Any, default: int) -> int:
    if isinstance(value, bool):
        return default
    try:
        return int(value)
    except (TypeError, ValueError):
        return default


def _validate_plan(plan: Mapping[str, Any], blockers: list[str]) -> int:
    if plan.get("version") != PLAN_VERSION:
        blockers.append("plan_version_invalid")
    if plan.get("read_only") is not True:
        blockers.append("read_only_not_true")
    if plan.get("two_truths_noncollapse_required") is not True:
        blockers.append("two_truths_noncollapse_required_not_true")
    if plan.get("paramartha_equivalence_may_erase_samvrti_difference") is not False:
        blockers.append("paramartha_may_erase_samvrti_difference_must_be_false")
    if plan.get("samvrti_difference_is_error") is not False:
        blockers.append("samvrti_difference_is_error_must_be_false")
    if plan.get("conventional_substitution_requires_samvrti_equivalence") is not True:
        blockers.append("conventional_substitution_samvrti_equivalence_not_true")
    if plan.get("paramartha_carrier_is_ultimate_substance") is not False:
        blockers.append("paramartha_carrier_substance_must_be_false")
    if plan.get("source_authority_transfer_allowed") is not False:
        blockers.append("source_authority_transfer_must_be_false")

    max_value_bytes = _i(plan.get("max_samvrti_value_bytes"), 16384)
    if max_value_bytes < 128 or max_value_bytes > 131072:
        blockers.append("max_samvrti_value_bytes_out_of_bounds")
    return max_value_bytes


def _source_subjects(
    source: Mapping[str, Any],
    blockers: list[str],
) -> dict[str, dict[str, Any]]:
    raw = source.get("semantic_subjects", [])
    if not isinstance(raw, list):
        blockers.append("source_semantic_subjects_not_list")
        return {}

    result: dict[str, dict[str, Any]] = {}
    for index, item in enumerate(raw):
        if not isinstance(item, Mapping):
            blockers.append(f"source_subject_{index}_not_object")
            continue

        raw_subject = item.get("semantic_subject_id")
        subject_id = raw_subject.strip() if isinstance(raw_subject, str) else ""
        if not subject_id:
            blockers.append(f"source_subject_{index}_id_missing")
            continue
        if subject_id in result:
            blockers.append("duplicate_source_subject_id")
            continue

        source_status = str(item.get("projection_choice_status", "")).strip()
        raw_id = item.get("choice_independent_carrier_element_id")
        carrier_id = raw_id.strip() if isinstance(raw_id, str) else ""

        if source_status == SOURCE_CHOICE_INVARIANT:
            paramartha_state = PARAMARTHA_STABLE
            if not carrier_id:
                blockers.append(f"source_subject_{index}_stable_carrier_missing")
        elif source_status == SOURCE_CHOICE_HELD:
            paramartha_state = PARAMARTHA_HELD
        elif source_status == SOURCE_CHOICE_OBSTRUCTED:
            paramartha_state = PARAMARTHA_OBSTRUCTED
        else:
            blockers.append(f"source_subject_{index}_choice_status_invalid")
            paramartha_state = PARAMARTHA_HELD

        result[subject_id] = {
            "semantic_subject_id": subject_id,
            "paramartha_state": paramartha_state,
            "paramartha_carrier_element_id": carrier_id,
            "source_projection_choice_status": source_status,
        }

    return result


def _samvrti_rows(
    packet: Mapping[str, Any],
    source_subjects: Mapping[str, Mapping[str, Any]],
    *,
    max_value_bytes: int,
    blockers: list[str],
) -> dict[str, dict[str, Any]]:
    raw = packet.get("world_presentations", [])
    if not isinstance(raw, list):
        blockers.append("samvrti_world_presentations_not_list")
        return {}

    result: dict[str, dict[str, Any]] = {}

    for index, item in enumerate(raw):
        if not isinstance(item, Mapping):
            blockers.append(f"samvrti_world_{index}_not_object")
            continue

        raw_subject = item.get("semantic_subject_id")
        subject_id = raw_subject.strip() if isinstance(raw_subject, str) else ""
        world_id = str(item.get("samvrti_world_id", "")).strip()
        state = str(item.get("samvrti_state", "")).strip()

        if not subject_id:
            blockers.append(f"samvrti_world_{index}_subject_id_missing")
            continue
        if subject_id not in source_subjects:
            blockers.append(f"samvrti_world_{index}_unknown_subject_id")
        if subject_id in result:
            blockers.append("duplicate_samvrti_subject_id")
            continue
        if not world_id:
            blockers.append(f"samvrti_world_{index}_world_id_missing")
        if state not in {SAMVRTI_OBSERVED, SAMVRTI_HELD, SAMVRTI_UNAVAILABLE}:
            blockers.append(f"samvrti_world_{index}_state_invalid")

        conventional_present = "conventional_operational_value" in item
        conventional_value = item.get("conventional_operational_value")

        scope = item.get("scope")
        conditions = item.get("conditions")
        governance_boundary = item.get("governance_boundary")
        action_constraints = item.get("action_constraints")
        visible_residuals = item.get("visible_residuals")
        lineage_digest = str(item.get("lineage_digest", "")).strip()

        if state == SAMVRTI_OBSERVED:
            if not conventional_present:
                blockers.append(
                    f"samvrti_world_{index}_conventional_operational_value_missing"
                )
            for field_name, field_value in (
                ("conventional_operational_value", conventional_value),
                ("scope", scope),
                ("conditions", conditions),
                ("governance_boundary", governance_boundary),
                ("action_constraints", action_constraints),
                ("visible_residuals", visible_residuals),
            ):
                if _serialized_size(field_value) > max_value_bytes:
                    blockers.append(
                        f"samvrti_world_{index}_{field_name}_too_large"
                    )
            if not lineage_digest:
                blockers.append(f"samvrti_world_{index}_lineage_digest_missing")

            samvrti_signature = _sha(
                {
                    "conventional_operational_value": conventional_value,
                    "scope": scope,
                    "conditions": conditions,
                    "governance_boundary": governance_boundary,
                    "action_constraints": action_constraints,
                    "visible_residuals": visible_residuals,
                    "lineage_digest": lineage_digest,
                }
            )
        else:
            if conventional_present and conventional_value is not None:
                blockers.append(
                    f"samvrti_world_{index}_nonobserved_conventional_value_must_be_null"
                )
            samvrti_signature = ""

        result[subject_id] = {
            "semantic_subject_id": subject_id,
            "samvrti_world_id": world_id,
            "samvrti_state": state,
            "samvrti_operational_signature": samvrti_signature,
            "lineage_digest": lineage_digest,
        }

    return result


def _subject_records(
    source_subjects: Mapping[str, Mapping[str, Any]],
    samvrti: Mapping[str, Mapping[str, Any]],
) -> list[dict[str, Any]]:
    records: list[dict[str, Any]] = []
    for subject_id in sorted(source_subjects):
        source = source_subjects[subject_id]
        world = samvrti.get(subject_id)
        if world is None:
            world_state = SAMVRTI_HELD
            world_id = ""
            world_signature = ""
            lineage_digest = ""
        else:
            world_state = str(world.get("samvrti_state", SAMVRTI_HELD))
            world_id = str(world.get("samvrti_world_id", ""))
            world_signature = str(
                world.get("samvrti_operational_signature", "")
            )
            lineage_digest = str(world.get("lineage_digest", ""))

        records.append(
            {
                "semantic_subject_id": subject_id,
                "paramartha_state": source["paramartha_state"],
                "paramartha_carrier_element_id": source[
                    "paramartha_carrier_element_id"
                ],
                "samvrti_world_id": world_id,
                "samvrti_state": world_state,
                "samvrti_operational_signature": world_signature,
                "lineage_digest": lineage_digest,
                "paramartha_equivalence_erases_samvrti_world": False,
                "samvrti_world_is_ultimate_substance": False,
            }
        )
    return records


def _pair_records(subjects: list[dict[str, Any]]) -> list[dict[str, Any]]:
    pairs: list[dict[str, Any]] = []

    for left, right in itertools.combinations(subjects, 2):
        left_paramartha = left["paramartha_carrier_element_id"]
        right_paramartha = right["paramartha_carrier_element_id"]

        states = (left["paramartha_state"], right["paramartha_state"])
        # Only validated stable carriers admit a Boolean comparison.
        same_paramartha = None
        if states == (PARAMARTHA_STABLE, PARAMARTHA_STABLE):
            same_paramartha = left_paramartha == right_paramartha

        if same_paramartha is not True:
            if PARAMARTHA_OBSTRUCTED in states:
                relation = PARAMARTHA_OBSTRUCTED
            elif same_paramartha is None:
                relation = PARAMARTHA_HELD
            else:
                relation = DISTINCT_PARAMARTHA
            substitution_allowed = False
            distinction_required = True
        else:
            left_samvrti_observed = left["samvrti_state"] == SAMVRTI_OBSERVED
            right_samvrti_observed = right["samvrti_state"] == SAMVRTI_OBSERVED

            if not left_samvrti_observed or not right_samvrti_observed:
                relation = SAME_PARAMARTHA_SAMVRTI_UNRESOLVED
                substitution_allowed = False
                distinction_required = True
            elif (
                left["samvrti_operational_signature"]
                == right["samvrti_operational_signature"]
            ):
                relation = SAME_PARAMARTHA_SAME_SAMVRTI
                substitution_allowed = True
                distinction_required = False
            else:
                relation = SAME_PARAMARTHA_DISTINCT_SAMVRTI
                substitution_allowed = False
                distinction_required = True

        pairs.append(
            {
                "left_semantic_subject_id": left["semantic_subject_id"],
                "right_semantic_subject_id": right["semantic_subject_id"],
                "left_samvrti_world_id": left["samvrti_world_id"],
                "right_samvrti_world_id": right["samvrti_world_id"],
                "two_truths_relation": relation,
                "left_paramartha_state": states[0],
                "right_paramartha_state": states[1],
                "same_paramartha_meaning": same_paramartha,
                "conventional_substitution_allowed": substitution_allowed,
                "samvrti_distinction_required": distinction_required,
                "paramartha_equivalence_may_erase_samvrti_difference": False,
                "samvrti_difference_is_error": False,
            }
        )

    return pairs


def _descent_check(
    initial: Mapping[str, Any], current: Mapping[str, Any], targets: set[str],
) -> str:
    """Finite discrete descent for re-entry, not a Lean certification.

    DO eta v4/v31: restrict to charts, compare on overlaps, then check
    the diagonal against every chart. Transport is identity on the common
    normalized schema only. Local representatives need not coincide.
    """
    from runtime.kuuos_runtime_invariant_projection_choice_independence_v7_10 import (
        _diagnose_subject,
    )

    if not targets:
        return "not_required"
    charts = current.get("projection_presentations")
    observable = current.get("normalized_observable_id")
    schema = current.get("normalized_schema_digest")
    if not isinstance(charts, list) or len(charts) < 2 or not observable or not schema:
        return "missing_cover"
    keys = ("projection_id", "projection_schema_digest", "comparison_certificate_digest")
    cover = {}
    for chart in charts:
        if not isinstance(chart, dict) or any(
            not isinstance(chart.get(k), str) or not chart[k].strip() for k in keys
        ):
            return "invalid_chart"
        pid = chart["projection_id"]
        if pid in cover:
            return "duplicate_chart"
        cover[pid] = chart

    before = {row["semantic_subject_id"].strip(): row for row in initial["semantic_subjects"]}
    for item in current["semantic_subjects"]:
        sid = item["semantic_subject_id"].strip()
        if sid not in targets:
            continue
        restrictions = []
        for snapshot in (before[sid], item):
            rows = snapshot.get("projection_presentations")
            if not isinstance(rows, list) or len(rows) != len(cover):
                return "incomplete_cover"
            family = {}
            for row in rows:
                if not isinstance(row, dict):
                    return "invalid_restriction"
                pid = row.get("projection_id")
                if not isinstance(pid, str) or pid not in cover or pid in family:
                    return "invalid_restriction"
                if any(row.get(k) != cover[pid][k] for k in keys):
                    return "chart_binding_mismatch"
                if row.get("invariant_state") == "observed":
                    for field in ("normalized_observable_digest", "local_invariant_digest"):
                        digest = row.get(field)
                        if not isinstance(digest, str) or len(digest) != 64 or any(
                            c not in "0123456789abcdef" for c in digest
                        ):
                            return "invalid_local_digest"
                elif row.get("invariant_state") not in ("missing", "held", "unavailable"):
                    return "invalid_local_state"
                family[pid] = row
            restrictions.append(family)
        old, new = restrictions
        for pid, row in old.items():
            if row["invariant_state"] == "observed" and (
                new[pid]["invariant_state"] != "observed"
                or new[pid]["normalized_observable_digest"] != row["normalized_observable_digest"]
            ):
                return "temporal_overlap_conflict"
        if any(row["invariant_state"] != "observed" for row in new.values()):
            return "incomplete_cover"
        if len({row["normalized_observable_digest"] for row in new.values()}) != 1:
            return "overlap_conflict"
        derived, _ = _diagnose_subject(
            sid, [dict(chart, subjects={sid: new[pid]}) for pid, chart in cover.items()],
            normalized_observable_id=observable, normalized_schema_digest=schema,
        )
        if any(derived[k] != item.get(k) for k in (
            "projection_choice_status", "normalized_observable_digest",
            "choice_independent_carrier_element_id",
        )):
            return "global_reconstruction_mismatch"
    return "verified"


def _retry_scope(
    plan: Mapping[str, Any],
    source: Mapping[str, Any],
    subjects: list[dict[str, Any]],
    held_ids: set[str],
    world_ids: dict[str, str],
) -> str:
    """Freeze the comparison context and all non-target evidence."""
    return _sha({
        "policy": {k: v for k, v in plan.items() if k != "source_choice_packet_digest"},
        "observable": source.get("normalized_observable_id"),
        "schema": source.get("normalized_schema_digest"),
        "projections": source.get("projection_presentations"),
        "boundary": source.get("dependent_origination_boundary"),
        "subjects": [
            (
                s["semantic_subject_id"],
                None if s["semantic_subject_id"] in held_ids else (
                    s["paramartha_state"], s["paramartha_carrier_element_id"]
                ),
                None if s["semantic_subject_id"] in world_ids else (
                    s["samvrti_world_id"], s["samvrti_state"],
                    s["samvrti_operational_signature"], s["lineage_digest"]
                ),
            )
            for s in subjects
        ],
    })


def _observe(
    root: pathlib.Path, blockers: list[str], *,
    baseline: Mapping[str, Any] | None = None,
    focus: set[frozenset[str]] | None = None,
):
    """Shared read-only v7.11 pass. A focused caller must bind the first snapshot."""
    plan_path = root / "two_truths_noncollapse_plan_v7_11.json"
    source_path = root / "invariant_projection_choice_independence_packet_v7_10.json"
    samvrti_path = root / "two_truths_samvrti_worlds_input_v7_11.json"
    trace: dict[str, Any] = {"attempts": 0}
    if focus is not None and baseline is None:
        blockers.append("probe_baseline_missing")
    for attempt in range(2):
        if focus is not None and any(path.is_symlink() for path in (
            plan_path, source_path, samvrti_path
        )):
            blockers.append("probe_input_symlink")
        if blockers:
            plan, source, samvrti_packet = {}, {}, {}
            break
        plan = _read_json(plan_path)
        source = _read_json(source_path)
        samvrti_packet = _read_json(samvrti_path)

        max_value_bytes = 16384
        if not plan:
            blockers.append("two_truths_plan_missing_or_invalid")
        else:
            max_value_bytes = _validate_plan(plan, blockers)

        if not source:
            blockers.append("projection_choice_packet_missing_or_invalid")
        elif source.get("version") != SOURCE_VERSION:
            blockers.append("projection_choice_packet_version_invalid")

        if not samvrti_packet:
            blockers.append("samvrti_worlds_input_missing_or_invalid")
        elif samvrti_packet.get("version") != SAMVRTI_INPUT_VERSION:
            blockers.append("samvrti_worlds_input_version_invalid")

        if plan and source and samvrti_packet:
            source_digest = _sha(source)
            if str(plan.get("source_choice_packet_digest", "")) != source_digest:
                blockers.append("source_choice_packet_digest_mismatch")
            if (
                str(samvrti_packet.get("source_choice_packet_digest", ""))
                != source_digest
            ):
                blockers.append("samvrti_source_choice_packet_digest_mismatch")

            boundary = _m(source.get("dependent_origination_boundary"))
            if boundary.get("projection_choice_is_presentation") is not True:
                blockers.append("source_projection_choice_boundary_missing")
            if boundary.get("projection_id_defines_semantic_identity") is not False:
                blockers.append("source_projection_identity_boundary_invalid")
            if boundary.get("source_authority_transferred") is not False:
                blockers.append("source_authority_boundary_invalid")

        source_subjects = _source_subjects(source, blockers) if source else {}
        samvrti = (
            _samvrti_rows(
                samvrti_packet,
                source_subjects,
                max_value_bytes=max_value_bytes,
                blockers=blockers,
            )
            if samvrti_packet
            else {}
        )

        subjects = _subject_records(source_subjects, samvrti) if not blockers else []
        pairs = _pair_records(subjects) if not blockers else []

        if blockers:
            break
        if attempt:
            if _retry_scope(plan, source, subjects, held_ids, world_ids) != scope:
                blockers.append("reobservation_scope_changed")
            if any(s["samvrti_world_id"] != world_ids[s["semantic_subject_id"]]
                   for s in subjects if world_ids.get(s["semantic_subject_id"])):
                blockers.append("reobservation_world_changed")
            if not blockers:
                # Reconstruct both sides of every newly decidable comparison.
                targets = {
                    s["semantic_subject_id"] for s in subjects
                    if s["paramartha_state"] == PARAMARTHA_STABLE and (
                        s["semantic_subject_id"] in held_ids or
                        (s["semantic_subject_id"] in world_ids
                         and s["samvrti_state"] == SAMVRTI_OBSERVED)
                    )
                }
                endpoints = set(targets)
                for pair in pairs:
                    left = pair["left_semantic_subject_id"]
                    right = pair["right_semantic_subject_id"]
                    if pair["same_paramartha_meaning"] is not None and (
                        left in targets or right in targets
                    ):
                        endpoints.update((left, right))
                descent = _descent_check(initial_source, source, endpoints)
                trace["descent"] = descent
                trace["descent_subject_count"] = len(endpoints)
                if descent not in ("not_required", "verified"):
                    blockers.append("reobservation_descent_" + descent)
            break

        if baseline is not None and (
            baseline.get("source_choice_packet_digest") != _sha(source)
            or baseline.get("semantic_subjects") != subjects
            or baseline.get("two_truths_relations") != pairs
        ):
            blockers.append("probe_baseline_changed")
            break

        held_ids = {s["semantic_subject_id"] for s in subjects
                    if s["paramartha_state"] == PARAMARTHA_HELD}
        # Do not turn an unrelated unresolved comparison into permission
        # to retry a refuted pair. A singleton requests only its own row.
        unresolved = set()
        for pair in pairs:
            if pair["two_truths_relation"] != SAME_PARAMARTHA_SAMVRTI_UNRESOLVED:
                continue
            ids = frozenset((pair["left_semantic_subject_id"], pair["right_semantic_subject_id"]))
            if focus is None or ids in focus:
                unresolved.update(ids)
            else:
                unresolved.update(s for s in ids if frozenset((s,)) in focus)
        if focus is not None:
            held_ids.intersection_update(set().union(*focus))
        eligible = unresolved | held_ids
        world_ids = {
            s["semantic_subject_id"]: s["samvrti_world_id"] for s in subjects
            if s["samvrti_state"] == SAMVRTI_HELD
            and s["semantic_subject_id"] in eligible
        }
        if not held_ids and not world_ids:
            break

        initial_source = source
        scope = _retry_scope(plan, source, subjects, held_ids, world_ids)
        trace.update({
            "attempts": 1,
            "held_subject_count": len(held_ids),
            "held_world_count": len(world_ids),
            "initial_source_digest": _sha(source),
            "initial_worlds_digest": _sha(samvrti_packet),
            "initial_pairs_digest": _sha(pairs),
        })
        # One bounded refresh per invocation. Only upstream writers publish inputs.
        time.sleep(0.25)

    if trace["attempts"]:
        trace.update({
            "final_source_digest": _sha(source),
            "final_worlds_digest": _sha(samvrti_packet),
            "final_pairs_digest": None if blockers else _sha(pairs),
            "outcome": "blocked" if blockers else (
                "unchanged" if _sha(pairs) == trace["initial_pairs_digest"] else "changed"
            ),
        })
    if blockers:
        subjects, pairs, samvrti = [], [], {}

    return plan, source, samvrti_packet, subjects, pairs, samvrti, trace


def build_two_truths_noncollapse(
    *,
    runtime_context: Mapping[str, Any],
    authority_packet: Mapping[str, Any],
) -> TwoTruthsNoncollapseResult:
    ctx = _m(runtime_context)
    authority = _m(authority_packet)
    blockers: list[str] = []
    warnings: list[str] = []

    root = _root(ctx.get("runtime_root"), blockers)
    output_path = root / "two_truths_noncollapse_packet_v7_11.json"
    receipt_path = root / "two_truths_noncollapse_receipt_v7_11.json"
    audit_path = root / "two_truths_noncollapse_audit_v7_11.jsonl"

    if ctx.get("two_truths_noncollapse_enabled") is not True:
        blockers.append("two_truths_noncollapse_enabled_not_true")
    if ctx.get("apply_two_truths_noncollapse") is not True:
        blockers.append("apply_two_truths_noncollapse_not_true")
    if authority.get("authority_status") != "KUUOS_TWO_TRUTHS_NONCOLLAPSE_AUTHORITY_READY":
        blockers.append("two_truths_noncollapse_authority_not_ready")

    for field in (
        "plan_read_allowed",
        "source_choice_packet_read_allowed",
        "samvrti_input_read_allowed",
        "output_write_allowed",
        "receipt_write_allowed",
        "audit_append_allowed",
    ):
        if authority.get(field) is not True:
            blockers.append(field.replace("_allowed", "_not_allowed"))

    plan, source, samvrti_packet, subjects, pairs, samvrti, trace = _observe(root, blockers)

    counts = {
        "paramartha_stable": sum(
            1 for s in subjects if s["paramartha_state"] == PARAMARTHA_STABLE
        ),
        "paramartha_held": sum(
            1 for s in subjects if s["paramartha_state"] == PARAMARTHA_HELD
        ),
        "paramartha_obstructed": sum(
            1 for s in subjects if s["paramartha_state"] == PARAMARTHA_OBSTRUCTED
        ),
        "same_paramartha": sum(
            1 for p in pairs if p["same_paramartha_meaning"]
        ),
        "same_samvrti": sum(
            1 for p in pairs
            if p["two_truths_relation"] == SAME_PARAMARTHA_SAME_SAMVRTI
        ),
        "distinct_samvrti": sum(
            1 for p in pairs
            if p["two_truths_relation"] == SAME_PARAMARTHA_DISTINCT_SAMVRTI
        ),
        "unresolved_samvrti": sum(
            1 for p in pairs
            if p["two_truths_relation"] == SAME_PARAMARTHA_SAMVRTI_UNRESOLVED
        ),
    }

    output: dict[str, Any] = {}
    output_written = False

    if not blockers:
        if (counts["paramartha_held"] or counts["paramartha_obstructed"]
                or counts["unresolved_samvrti"]):
            status = PARTIAL
        else:
            status = READY

        output = {
            "version": VERSION,
            "status": status,
            "source_choice_packet_digest": _sha(source),
            "semantic_subjects": subjects,
            "two_truths_relations": pairs,
            "summary": {
                "semantic_subject_count": len(subjects),
                "stable_paramartha_subject_count": counts["paramartha_stable"],
                "held_paramartha_subject_count": counts["paramartha_held"],
                "obstructed_paramartha_subject_count": counts[
                    "paramartha_obstructed"
                ],
                "samvrti_world_count": len(samvrti),
                "same_paramartha_pair_count": counts["same_paramartha"],
                "same_paramartha_same_samvrti_count": counts["same_samvrti"],
                "same_paramartha_distinct_samvrti_count": counts[
                    "distinct_samvrti"
                ],
                "unresolved_samvrti_pair_count": counts["unresolved_samvrti"],
            },
            "two_truths_boundary": {
                "paramartha_and_samvrti_are_separate_surfaces": True,
                "paramartha_equivalence_may_erase_samvrti_difference": False,
                "same_paramartha_does_not_imply_conventional_substitutability": True,
                "samvrti_difference_is_error": False,
                "samvrti_difference_can_be_operationally_required": True,
                "conventional_substitution_requires_samvrti_equivalence": True,
                "nihilistic_collapse_into_paramartha_allowed": False,
                "reification_of_samvrti_allowed": False,
                "paramartha_carrier_is_ultimate_substance": False,
                "samvrti_world_is_ultimate_substance": False,
                "world_id_defines_paramartha_identity": False,
                "raw_conventional_operational_values_persisted": False,
                "source_authority_transferred": False,
            },
            "middle_way_note": {
                "non_reification": "paramartha equivalence does not turn the carrier into substance",
                "non_nihilism": "paramartha equivalence does not erase conventional responsibility, scope, action constraints, lineage, or residuals",
                "operational_rule": "preserve samvrti distinctions whenever conventional operational signatures differ",
            },
            "epoch": int(time.time()),
        }
        _write_json(output_path, output)
        output_written = True
    else:
        status = BLOCKED

    packet_id = "kuuos-two-truths-noncollapse-" + _sha(
        {
            "plan": plan,
            "source_digest": _sha(source),
            "samvrti_input_digest": _sha(samvrti_packet),
            "output": output,
            "blockers": sorted(set(blockers)),
        }
    )[:16]

    receipt = {
        "version": VERSION,
        "status": status,
        "packet_id": packet_id,
        "semantic_subject_count": len(subjects),
        "stable_paramartha_subject_count": counts["paramartha_stable"],
        "held_paramartha_subject_count": counts["paramartha_held"],
        "obstructed_paramartha_subject_count": counts["paramartha_obstructed"],
        "samvrti_world_count": len(samvrti),
        "same_paramartha_pair_count": counts["same_paramartha"],
        "same_paramartha_same_samvrti_count": counts["same_samvrti"],
        "same_paramartha_distinct_samvrti_count": counts["distinct_samvrti"],
        "unresolved_samvrti_pair_count": counts["unresolved_samvrti"],
        "output_written": output_written,
        "reobservation": trace,
        "output_digest": _sha(output),
        "paramartha_equivalence_may_erase_samvrti_difference": False,
        "same_paramartha_does_not_imply_conventional_substitutability": True,
        "samvrti_difference_is_error": False,
        "raw_conventional_operational_values_persisted": False,
        "source_authority_transferred": False,
        "blockers": sorted(set(blockers)),
        "warnings": warnings,
        "epoch": int(time.time()),
    }

    if authority.get("receipt_write_allowed") is True:
        _write_json(receipt_path, receipt)
    if authority.get("audit_append_allowed") is True:
        _append_jsonl(audit_path, {**receipt, "record_digest": _sha(receipt)})

    return TwoTruthsNoncollapseResult(
        VERSION,
        status,
        packet_id,
        str(root),
        len(subjects),
        counts["paramartha_stable"],
        counts["paramartha_held"],
        counts["paramartha_obstructed"],
        len(samvrti),
        counts["same_paramartha"],
        counts["same_samvrti"],
        counts["distinct_samvrti"],
        counts["unresolved_samvrti"],
        str(output_path),
        str(receipt_path),
        str(audit_path),
        output_written,
        sorted(set(blockers)),
        warnings,
    )
