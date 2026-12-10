"""Minimal Core v0.2: eight native stores and upper typed initialization.

Preserve v0.1 as a versioned historical API. Use its exact observation
and receipt types, one successor writer over the same native store format,
the original v0.10/v0.12 guards, and v0.3 typed handoff audit.
No additional persistence, issuer, process manager, or host invocation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

from dataclasses import dataclass
from importlib import import_module
from pathlib import Path
from types import MappingProxyType
from typing import Any
import os

from runtime import kuuos_minimal_core_v0_1 as prior
from runtime.kuuos_minimal_core_v0_1 import (
    NativeTip, NativeObservation, NativeCommit, CheckedTransitionError,
    BLOCKED, NO_DATA, _fail, _bytes, _observe_locked,
)
from runtime.kuuos_lean_python_checked_transition_v0_10 import checked_apply_event
from runtime.kuuos_lean_python_mediator_transition_v0_12 import (
    MediatorTransitionError, checked_apply_mediator_event,
)
from runtime.kuuos_lean_python_os_path_composition_v0_6 import _finite_json, _fingerprint
from runtime.kuuos_lean_python_decision_plan_handoff_v0_3 import audit_decision_plan_edge, PASSED
from runtime.kuuos_decision_os_plural_kernel_v0_2 import build_initial_plural_state
from runtime.kuuos_decision_os_wa_state_v0_3 import build_initial_wa_state
from runtime.kuuos_plan_os_state_v0_1 import build_initial_plan_state

VERSION = "kuuos_minimal_core_v0_2"
_MEDIATORS = MappingProxyType({
    "DecisionOSPlural": ("plural", "runtime.kuuos_decision_os_plural_store_v0_2",
                         "runtime.kuuos_decision_os_plural_types_v0_2",
                         "PluralDecisionStore", "store_commit_digest"),
    "DecisionOSWa": ("wa", "runtime.kuuos_decision_os_wa_store_v0_3",
                     "runtime.kuuos_decision_os_wa_types_v0_3",
                     "WaDecisionStore", "wa_store_commit_digest"),
})
NATIVE_OS = ("DecisionOS", "DecisionOSPlural", "DecisionOSWa", "PlanOS",
             "ActOS", "ObserveOS", "VerifyOS", "LearnOS")
_EDGES = MappingProxyType({
    ("DecisionOS", "DecisionOSPlural"): ("plural_id", "thresholds", "now_ms"),
    ("DecisionOSPlural", "DecisionOSWa"): ("wa_id", "weights", "thresholds", "now_ms"),
    ("DecisionOSWa", "PlanOS"): ("plan_id", "plan_budget", "maximum_step_risk", "now_ms"),
})


@dataclass(frozen=True)
class NativeHandoff:
    source_tip: NativeTip
    target: NativeObservation
    edge: tuple[str, str]


def _check_tip(tip: NativeTip | None):
    if tip is None:
        _fail("retained_tip_required", NO_DATA)
    if type(tip) is not NativeTip:
        _fail("retained_tip_schema")
    def hex64(v):
        return type(v) is str and len(v) == 64 and all(c in "0123456789abcdef" for c in v)
    if (type(tip.os_name) is not str or tip.os_name not in NATIVE_OS
            or type(tip.root) is not str or not tip.root
            or not all(hex64(v) for v in (tip.genesis_sha256, tip.ledger_sha256, tip.state_digest))
            or type(tip.commit_count) is not int or tip.commit_count < 0
            or (tip.commit_count == 0 and (type(tip.commit_digest) is not str or tip.commit_digest != ""))
            or (tip.commit_count > 0 and not hex64(tip.commit_digest))):
        _fail("retained_tip_schema")


def _new_store(os_name, path):
    # A trusted host selects the root; no caller-controlled module or callback.
    if type(os_name) is not str or os_name not in NATIVE_OS:
        _fail("unsupported_native_os")
    if os_name in _MEDIATORS:
        stem, store_module, types_module, cls, digest_name = _MEDIATORS[os_name]
    else:
        stem = prior._STEMS[os_name]
        store_module = f"runtime.kuuos_{stem}_os_store_v0_1"
        types_module = f"runtime.kuuos_{stem}_os_types_v0_1"
        cls = stem.capitalize() + "Store"
        digest_name = "plan_store_commit_digest" if stem == "plan" else "store_commit_digest"
    try:
        mod = import_module(store_module)
        types = import_module(types_module)
        store = getattr(mod, cls)(path)
        return store, stem, types.STORE_COMMIT_VERSION, getattr(types, digest_name), mod.canonical_json
    except (ImportError, AttributeError) as exc:
        raise CheckedTransitionError(NO_DATA, ("native_store_binding_unavailable",)) from exc


def _binding(os_name, root):
    if type(os_name) is not str or os_name not in NATIVE_OS:
        _fail("unsupported_native_os")
    try:
        path = Path(root).resolve(strict=True)
    except (OSError, ValueError, TypeError) as exc:
        raise CheckedTransitionError(NO_DATA, ("native_store_unavailable",)) from exc
    if not path.is_dir():
        _fail("native_store_missing", NO_DATA)
    binding = _new_store(os_name, path)
    store = binding[0]
    for p in (store.genesis_path, store.ledger_path, store.snapshot_path):
        if not p.is_file():
            _fail("native_store_file_missing:" + p.name, NO_DATA)
    return binding


def _checked_apply(os_name, state, event):
    if os_name in _MEDIATORS:
        try:
            return checked_apply_mediator_event(os_name, state, event)
        except MediatorTransitionError as exc:
            raise CheckedTransitionError(exc.status, exc.issues) from exc
    return checked_apply_event(os_name, state, event)


def observe_native(os_name: str, root: str | Path) -> NativeObservation:
    """Same v0.1 byte observation and native replay, now over eight stores."""
    store, stem, _, _, serialize = _binding(os_name, root)
    with store._locked():
        observed, _, _ = _observe_locked(os_name, store, stem, serialize)
        return observed


def commit_native(os_name: str, root: str | Path, event: Any, *,
                  expected_tip: NativeTip | None) -> NativeCommit:
    """Compare retained tip, check original transition, append original row.

    Eight fixed OS bindings. No auto-initialization, snapshot repair, retry, host invocation, or
    cross-OS activation. Native REJECTED/REPLAYED results stay unchanged.
    A write whose outcome is not confirmed raises NO_DATA; the caller must
    reconcile separately with the original store, not refresh and retry.
    """
    _check_tip(expected_tip)
    store, stem, version, digest, serialize = _binding(os_name, root)
    if event is None:
        _fail("candidate_event_missing", NO_DATA)
    try:
        candidate = _finite_json(event)
    except (ValueError, TypeError, OverflowError) as exc:
        raise CheckedTransitionError(BLOCKED, ("candidate_event_not_finite_json",)) from exc
    if type(candidate) is not dict:
        _fail("candidate_event_object_required")
    state_key = stem + "_state_digest"
    commit_key = stem + "_store_commit_digest"
    with store._locked():
        observed, commits, old_bytes = _observe_locked(os_name, store, stem, serialize)
        if observed.tip != expected_tip:
            _fail("retained_tip_mismatch")
        result = _checked_apply(os_name, observed.state, candidate)
        if result["status"] != "APPLIED":
            return NativeCommit(observed.tip, result)
        # Same native row format, digest, lock and snapshot implementation.
        # No shadow ledger, replacement state machine or additional issuer.
        row = {
            "version": version,
            "commit_index": len(commits) + 1,
            "predecessor_commit_digest": observed.tip.commit_digest,
            "predecessor_" + state_key: observed.tip.state_digest,
            "result_" + state_key: result["state"][state_key],
            "event": candidate,
            commit_key: "",
        }
        row[commit_key] = digest(row)
        encoded = _bytes(serialize, row)
        try:
            with store.ledger_path.open("r+b") as handle:
                if handle.read() != old_bytes:
                    _fail("native_ledger_changed_before_append")
                handle.seek(0, os.SEEK_END)
                if handle.write(encoded) != len(encoded):
                    raise OSError("short_native_append")
                handle.flush()
                os.fsync(handle.fileno())
            store._write_atomic(store.snapshot_path, result["state"])
            after, _, exact = _observe_locked(os_name, store, stem, serialize)
            if (exact != old_bytes + encoded or
                    after.tip.genesis_sha256 != observed.tip.genesis_sha256 or
                    after.tip.commit_digest != row[commit_key] or
                    _fingerprint(after.state) != _fingerprint(result["state"])):
                raise ValueError("post_commit_observation_mismatch")
        except Exception as exc:
            # The native row may already exist. Never erase it or retry.
            raise CheckedTransitionError(NO_DATA, (
                "native_commit_outcome_unresolved:" + type(exc).__name__,
            )) from exc
        return NativeCommit(after.tip, result)


def _json_object(v, label):
    if v is None:
        _fail(label + "_missing", NO_DATA)
    try:
        q = _finite_json(v)
    except (ValueError, TypeError, OverflowError) as exc:
        raise CheckedTransitionError(BLOCKED, (label + "_not_finite_json",)) from exc
    if type(q) is not dict:
        _fail(label + "_object_required")
    return q


def initialize_successor(source_os: str, source_root: str | Path,
                         target_os: str, target_root: str | Path, *,
                         expected_source_tip: NativeTip | None,
                         config: Any, replan_activation_receipt: Any = None) -> NativeHandoff:
    """Construct and persist one existing typed upper handoff.

    A trusted host provides the two roots, retained source tip and native
    configuration. Source state is recovered under its own store lock;
    the caller cannot substitute it. The original constructor and v0.3
    audit must pass before target initialization. The supplied Wa receipt
    is checked, never issued by this core. The source lock stays held
    through native target initialization and exact post-observation.
    This is a cooperating local writer contract, not a cross-store atomic
    transaction or global one-use receipt reservation.
    """
    if type(source_os) is not str or type(target_os) is not str:
        _fail("unsupported_handoff")
    edge = (source_os, target_os)
    if edge not in _EDGES:
        _fail("unsupported_handoff")
    _check_tip(expected_source_tip)
    q = _json_object(config, "handoff_config")
    if set(q) != set(_EDGES[edge]):
        _fail("handoff_config_fields")
    if type(q["now_ms"]) is not int or q["now_ms"] < 0:
        _fail("handoff_time")
    if target_os == "PlanOS":
        receipt = _json_object(replan_activation_receipt, "replan_activation_receipt")
    elif replan_activation_receipt is not None:
        _fail("unexpected_replan_activation_receipt")
    else:
        receipt = None
    source, stem, _, _, serialize = _binding(source_os, source_root)
    try:
        target_path = Path(target_root).resolve()
    except (OSError, ValueError, TypeError) as exc:
        raise CheckedTransitionError(BLOCKED, ("target_root_invalid",)) from exc
    if (target_path == source.root or target_path in source.root.parents
            or source.root in target_path.parents):
        _fail("source_target_root_overlap")
    if target_path.exists() and not target_path.is_dir():
        _fail("target_root_invalid")
    target, target_stem, _, _, target_serialize = _new_store(target_os, target_path)
    with source._locked():
        observed, _, _ = _observe_locked(source_os, source, stem, serialize)
        if observed.tip != expected_source_tip:
            _fail("retained_tip_mismatch")
        state = observed.state
        if state.get("current_phase") != "commit":
            _fail("source_not_committed")
        if any(p.exists() or p.is_symlink() for p in
               (target.genesis_path, target.ledger_path, target.snapshot_path)):
            _fail("target_store_already_initialized")
        try:
            if target_os == "DecisionOSPlural":
                initial = build_initial_plural_state(
                    source_decision_state=state, lineage_id=state["lineage_id"], **q)
            elif target_os == "DecisionOSWa":
                initial = build_initial_wa_state(source_plural_state=state, **q)
            else:
                initial = build_initial_plan_state(
                    source_wa_state=state, replan_activation_receipt=receipt, **q)
            initial = _finite_json(initial)
            audit = audit_decision_plan_edge(source_os, target_os, state, initial,
                                            replan_activation_receipt=receipt)
        except (ValueError, TypeError, KeyError, OverflowError, RuntimeError) as exc:
            raise CheckedTransitionError(BLOCKED, ("native_handoff_constructor:" + type(exc).__name__ + ":" + str(exc),)) from exc
        if audit.status != PASSED or audit.issues:
            raise CheckedTransitionError(NO_DATA if audit.status == NO_DATA else BLOCKED,
                                         tuple("handoff:" + item for item in audit.issues)
                                         or ("handoff_audit_not_passed",))
        if (audit.execution_authority_granted is not False
                or audit.lean_python_refinement_proved is not False
                or initial["event_index"] != 0):
            _fail("handoff_scope")
        try:
            initialized = target.initialize(initial)
            if _fingerprint(initialized) != _fingerprint(initial):
                raise ValueError("native_initialization_result_mismatch")
            with target._locked():
                result, _, raw = _observe_locked(target_os, target, target_stem, target_serialize)
            if (raw or result.tip.commit_count != 0
                    or _fingerprint(result.state) != _fingerprint(initial)):
                raise ValueError("native_initialization_observation_mismatch")
            reread, _, _ = _observe_locked(source_os, source, stem, serialize)
            if reread.tip != observed.tip:
                raise ValueError("handoff_source_changed")
        except Exception as exc:
            # Original initialization may already have written some files.
            # Preserve them. Do not retry, erase, or silently repair.
            raise CheckedTransitionError(NO_DATA, ("native_handoff_outcome_unresolved:" + type(exc).__name__,)) from exc
        return NativeHandoff(observed.tip, result, edge)
