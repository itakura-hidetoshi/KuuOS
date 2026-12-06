"""KuuOS Minimal Core v0.1: checked commits to existing native OS stores.

One opt-in entry for the six original pure transition kernels. No new
database, process supervisor, role issuer, host dispatch, or authority.
The trusted local host chooses the native store and independently retains
its expected tip; the generator supplies a candidate event only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from __future__ import annotations

from dataclasses import dataclass
from hashlib import sha256
from importlib import import_module
import os
from pathlib import Path
from types import MappingProxyType
from typing import Any

from runtime.kuuos_lean_python_checked_transition_v0_10 import (
    BLOCKED, NO_DATA, CheckedTransitionError, checked_apply_event,
)
from runtime.kuuos_lean_python_os_path_composition_v0_6 import _finite_json

VERSION = "kuuos_minimal_core_v0_1"
_STEMS = MappingProxyType({
    "DecisionOS": "decision", "PlanOS": "plan", "ActOS": "act",
    "ObserveOS": "observe", "VerifyOS": "verify", "LearnOS": "learn",
})


@dataclass(frozen=True)
class NativeTip:
    os_name: str
    root: str
    genesis_sha256: str
    ledger_sha256: str
    commit_digest: str
    state_digest: str
    commit_count: int


@dataclass(frozen=True)
class NativeObservation:
    tip: NativeTip
    state: dict[str, Any]


@dataclass(frozen=True)
class NativeCommit:
    tip: NativeTip
    result: dict[str, Any]


def _fail(issue: str, status: str = BLOCKED):
    raise CheckedTransitionError(status, (issue,))


def _hash(raw: bytes) -> str:
    return sha256(raw).hexdigest()


def _binding(os_name: str, root: str | Path):
    if type(os_name) is not str or os_name not in _STEMS:
        _fail("unsupported_native_os")
    stem = _STEMS[os_name]
    try:
        path = Path(root).resolve(strict=True)
        if not path.is_dir():
            _fail("native_store_missing", NO_DATA)
    except (OSError, TypeError, ValueError) as exc:
        raise CheckedTransitionError(NO_DATA, ("native_store_unavailable",)) from exc
    # Imports depend only on the fixed internal map, not candidate data.
    try:
        store_module = import_module(f"runtime.kuuos_{stem}_os_store_v0_1")
        types = import_module(f"runtime.kuuos_{stem}_os_types_v0_1")
        store = getattr(store_module, stem.capitalize() + "Store")(path)
        digest = getattr(types, "plan_store_commit_digest" if stem == "plan" else "store_commit_digest")
        serialize = store_module.canonical_json
    except (ImportError, AttributeError) as exc:
        raise CheckedTransitionError(NO_DATA, ("native_store_binding_unavailable",)) from exc
    for f in (store.genesis_path, store.ledger_path, store.snapshot_path):
        if not f.is_file():
            _fail("native_store_file_missing:" + f.name, NO_DATA)
    return store, stem, types.STORE_COMMIT_VERSION, digest, serialize


def _bytes(serialize, value) -> bytes:
    return serialize(value).encode("utf-8") + b"\n"


def _observe_locked(os_name, store, stem, serialize):
    """Call the existing native replay under its own stable store lock."""
    state_key = stem + "_state_digest"
    commit_key = stem + "_store_commit_digest"
    try:
        state, commits = store._recover_unlocked()
        genesis = store._read_json(store.genesis_path)
        genesis_bytes = store.genesis_path.read_bytes()
        raw = store.ledger_path.read_bytes()
        snapshot = store.snapshot_path.read_bytes()
        state = _finite_json(state)
        if genesis_bytes != _bytes(serialize, genesis):
            _fail("native_genesis_encoding")
        if any(type(row.get("commit_index")) is not int or row["commit_index"] != i
               for i, row in enumerate(commits, 1)):
            _fail("native_commit_index")
        if raw != b"".join(_bytes(serialize, row) for row in commits):
            _fail("native_ledger_encoding")
        if snapshot != _bytes(serialize, state):
            _fail("native_snapshot_mismatch")
        tip = NativeTip(os_name, str(store.root), _hash(genesis_bytes), _hash(raw),
                        commits[-1][commit_key] if commits else "",
                        state[state_key], len(commits))
        return NativeObservation(tip, state), commits, raw
    except CheckedTransitionError:
        raise
    except FileNotFoundError as exc:
        raise CheckedTransitionError(NO_DATA, ("native_store_file_missing",)) from exc
    except (OSError, ValueError, TypeError, KeyError, RuntimeError) as exc:
        raise CheckedTransitionError(BLOCKED, ("native_store_replay:" + type(exc).__name__ + ":" + str(exc),)) from exc


def observe_native(os_name: str, root: str | Path) -> NativeObservation:
    """Observe bytes and native replay; this does not mint a trusted tip."""
    store, stem, _, _, serialize = _binding(os_name, root)
    with store._locked():
        observed, _, _ = _observe_locked(os_name, store, stem, serialize)
        return observed


def commit_native(os_name: str, root: str | Path, event: Any, *,
                  expected_tip: NativeTip | None) -> NativeCommit:
    """Compare retained tip, check original transition, append original row.

    No auto-initialization, snapshot repair, retry, host invocation, or
    cross-OS activation. Native REJECTED/REPLAYED results stay unchanged.
    A write whose outcome is not confirmed raises NO_DATA; the caller must
    reconcile separately with the original store, not refresh and retry.
    """
    if expected_tip is None:
        _fail("retained_tip_required", NO_DATA)
    if type(expected_tip) is not NativeTip:
        _fail("retained_tip_schema")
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
        result = checked_apply_event(os_name, observed.state, candidate)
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
                    after.state != result["state"]):
                raise ValueError("post_commit_observation_mismatch")
        except Exception as exc:
            # The native row may already exist. Never erase it or retry.
            raise CheckedTransitionError(NO_DATA, (
                "native_commit_outcome_unresolved:" + type(exc).__name__,
            )) from exc
        return NativeCommit(after.tip, result)
