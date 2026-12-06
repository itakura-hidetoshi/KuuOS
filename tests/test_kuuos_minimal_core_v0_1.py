"""Main integration regression against the original six native stores."""
from copy import deepcopy
from concurrent.futures import ThreadPoolExecutor
from dataclasses import replace
from importlib import import_module
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from runtime.kuuos_minimal_core_v0_1 import (
    NativeTip, observe_native, commit_native, CheckedTransitionError,
)
from runtime.kuuos_qi_world_native_full_cycle_v1_3 import build_native_full_cycle_receipt
from runtime.kuuos_decision_os_store_v0_1 import DecisionStore
from runtime import kuuos_decision_os_kernel_v0_1 as decision
from runtime import kuuos_decision_os_types_v0_1 as decision_types
from runtime.v01_decision_os_relational_deliberation import _initial, _event, _option

NAMES = ("DecisionOS", "PlanOS", "ActOS", "ObserveOS", "VerifyOS", "LearnOS")
STEMS = ("decision", "plan", "act", "observe", "verify", "learn")


def files(store):
    return tuple(p.read_bytes() for p in (store.genesis_path, store.ledger_path, store.snapshot_path))


class MinimalCoreTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="kuuos-minimal-core-v01-")
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.store = DecisionStore(self.root / "decision")
        self.initial = self.store.initialize(_initial("minimal-core-v01"))
        self.event = _event(self.initial, "generate", {
            "options": [_option(option_id="observe-a", action_class="observe",
                                positive=(0.5, 0.6), negative=(0.1, 0.2))]
        }, 1)
        self.tip = observe_native("DecisionOS", self.store.root).tip

    def commit(self, event=None, tip=None):
        return commit_native("DecisionOS", self.store.root,
            self.event if event is None else event,
            expected_tip=self.tip if tip is None else tip)

    def fails(self, fn, status, reason):
        with self.assertRaises(CheckedTransitionError) as caught:
            fn()
        self.assertEqual(caught.exception.status, status, str(caught.exception))
        self.assertIn(reason, str(caught.exception))

    def test_real_six_native_full_ledgers_byte_identical(self):
        native = self.root / "native"
        build_native_full_cycle_receipt(native)
        counts = []
        for name, stem in zip(NAMES, STEMS):
            with self.subTest(os=name):
                module = import_module(f"runtime.kuuos_{stem}_os_store_v0_1")
                Store = getattr(module, stem.capitalize() + "Store")
                src = Store(native / stem if stem in ("decision","plan","act") else native / "downstream" / stem)
                dst = Store(self.root / ("guarded-" + stem))
                dst.initialize(json.loads(src.genesis_path.read_bytes()))
                obs = observe_native(name, dst.root)
                rows = [json.loads(v) for v in src.ledger_path.read_bytes().splitlines()]
                self.assertGreater(len(rows), 1)
                if name == "PlanOS":
                    self.fails(lambda: commit_native(name, dst.root, rows[0]["event"], expected_tip=self.tip),
                               "BLOCKED", "retained_tip_mismatch")
                    self.assertEqual(dst.ledger_commit_count(), 0)
                for row in rows:
                    result = commit_native(name, dst.root, row["event"], expected_tip=obs.tip)
                    self.assertEqual(result.result["status"], "APPLIED")
                    self.assertEqual(result.tip.commit_digest, row[stem + "_store_commit_digest"])
                    obs = observe_native(name, dst.root)
                    self.assertEqual(obs.tip, result.tip)
                self.assertEqual(files(src), files(dst))
                self.assertEqual(src.recover(), dst.recover())
                self.assertEqual(obs.state["current_phase"], "commit")
                before = files(dst)
                replay = commit_native(name, dst.root, rows[0]["event"], expected_tip=obs.tip)
                self.assertEqual(replay.result["status"], "REPLAYED")
                self.assertEqual(replay.tip, obs.tip)
                self.assertEqual(files(dst), before)
                refused = commit_native(name, dst.root, {}, expected_tip=obs.tip)
                self.assertEqual(refused.result["status"], "REJECTED")
                self.assertEqual(refused.tip, obs.tip)
                self.assertEqual(files(dst), before)
                counts.append(len(rows))
        print("minimal_core_native_commit_counts=" + json.dumps(dict(zip(NAMES, counts)),sort_keys=True))

    def test_actual_native_writer_and_guarded_writer_share_the_format(self):
        r = self.commit()
        self.assertEqual(r.result["status"], "APPLIED")
        self.assertEqual(self.store.recover(), r.result["state"])
        event2 = _event(r.result["state"], "constrain", {"constraint_receipt_digest": "a"*64}, 2)
        original = self.store.apply(event2)
        self.assertEqual(original["status"], "APPLIED")
        self.assertEqual(observe_native("DecisionOS", self.store.root).state, original["state"])

    def test_missing_tip_does_not_adopt_current(self):
        before = files(self.store)
        self.fails(lambda: commit_native("DecisionOS", self.store.root, self.event, expected_tip=None),
                   "NO_DATA", "retained_tip_required")
        self.assertEqual(files(self.store), before)

    def test_stale_head_and_stale_replay_do_not_append(self):
        r = self.commit()
        before = files(self.store)
        self.fails(lambda: self.commit(), "BLOCKED", "retained_tip_mismatch")
        replay = self.commit(tip=r.tip)
        self.assertEqual(replay.result["status"], "REPLAYED")
        self.assertEqual(replay.tip, r.tip)
        self.assertEqual(files(self.store), before)

    def test_root_and_genesis_binding(self):
        clone = DecisionStore(self.root / "clone")
        clone.initialize(self.initial)
        self.fails(lambda: commit_native("DecisionOS", clone.root, self.event, expected_tip=self.tip),
                   "BLOCKED", "retained_tip_mismatch")
        self.fails(lambda: self.commit(tip=replace(self.tip, genesis_sha256="0"*64)),
                   "BLOCKED", "retained_tip_mismatch")
        self.assertEqual(clone.ledger_commit_count(), 0)

    def test_rollback_with_valid_native_prefix_is_detected(self):
        self.commit()
        latest = observe_native("DecisionOS", self.store.root).tip
        self.store.ledger_path.write_bytes(b"")
        self.store._write_atomic(self.store.snapshot_path, self.initial)
        self.assertEqual(self.store.recover(), self.initial)
        before = files(self.store)
        self.fails(lambda: self.commit(tip=latest), "BLOCKED", "retained_tip_mismatch")
        self.assertEqual(files(self.store), before)

    def test_missing_store_is_no_data_not_created(self):
        target = self.root / "missing"
        self.fails(lambda: commit_native("DecisionOS", target, self.event, expected_tip=self.tip),
                   "NO_DATA", "native_store")
        self.assertFalse(target.exists())

    def test_missing_and_inconsistent_snapshot_not_repaired(self):
        original = self.store.snapshot_path.read_bytes()
        self.store.snapshot_path.unlink()
        self.fails(lambda: self.commit(), "NO_DATA", "native_store_file_missing")
        self.assertFalse(self.store.snapshot_path.exists())
        bad = json.loads(original)
        bad["updated_at_ms"] += 1
        self.store._write_atomic(self.store.snapshot_path, bad)
        before = files(self.store)
        self.fails(lambda: self.commit(), "BLOCKED", "native_snapshot_mismatch")
        self.assertEqual(files(self.store), before)

    def test_native_rejection_is_preserved(self):
        before = files(self.store)
        event = deepcopy(self.event)
        event["target_phase"] = "commit"
        event["decision_event_digest"] = decision_types.event_digest(event)
        r = self.commit(event)
        self.assertEqual(r.result, decision.apply_decision_event(self.initial, event))
        self.assertEqual(r.result["status"], "REJECTED")
        self.assertEqual(r.tip, self.tip)
        self.assertEqual(files(self.store), before)

    def test_corrupt_kernel_result_blocked_before_persistence(self):
        forged = decision.apply_decision_event(self.initial, self.event)
        forged["status"] = "UNKNOWN"
        before = files(self.store)
        with patch.object(decision, "apply_decision_event", return_value=forged):
            self.fails(lambda: self.commit(), "BLOCKED", "status")
        self.assertEqual(files(self.store), before)

    def test_snapshot_write_interruption_retains_native_append(self):
        before = files(self.store)
        with patch.object(DecisionStore, "_write_atomic", side_effect=OSError("injected snapshot failure")):
            self.fails(lambda: self.commit(), "NO_DATA", "native_commit_outcome_unresolved")
        self.assertEqual(self.store.genesis_path.read_bytes(), before[0])
        self.assertEqual(self.store.snapshot_path.read_bytes(), before[2])
        self.assertEqual(self.store.ledger_commit_count(), 1)
        self.fails(lambda: self.commit(), "BLOCKED", "native_snapshot_mismatch")
        # Explicit original repair, not performed by the core.
        self.store.repair_snapshot()
        latest = observe_native("DecisionOS", self.store.root)
        self.assertEqual(latest.tip.commit_count, 1)
        self.fails(lambda: self.commit(), "BLOCKED", "retained_tip_mismatch")
        self.assertEqual(self.commit(tip=latest.tip).result["status"], "REPLAYED")
        self.assertEqual(self.store.ledger_commit_count(), 1)

    def test_two_competing_commits_with_same_retained_tip(self):
        def invoke():
            try:
                return self.commit().result["status"]
            except CheckedTransitionError as ex:
                return ex.status + ":" + ";".join(ex.issues)
        with ThreadPoolExecutor(max_workers=2) as pool:
            results = list(pool.map(lambda _: invoke(), range(2)))
        self.assertCountEqual(results, ["APPLIED", "BLOCKED:retained_tip_mismatch"])
        self.assertEqual(self.store.ledger_commit_count(), 1)

    def test_no_direct_decision_to_plan_or_arbitrary_module(self):
        before = files(self.store)
        for name in ("DecisionOSPlural", "DecisionOSWa", "runtime.arbitrary"):
            self.fails(lambda: commit_native(name,self.store.root,self.event,expected_tip=self.tip),
                       "BLOCKED", "unsupported_native_os")
        self.assertEqual(files(self.store), before)


if __name__ == "__main__":
    unittest.main()
