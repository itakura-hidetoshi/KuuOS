"""Differential tests on the original eight stores and three typed handoffs."""
from concurrent.futures import ThreadPoolExecutor
from copy import deepcopy
from dataclasses import replace
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

from runtime.kuuos_minimal_core_v0_2 import (
    NATIVE_OS, NativeTip, CheckedTransitionError,
    observe_native, commit_native, initialize_successor, _new_store,
)
from runtime.kuuos_qi_world_native_full_cycle_v1_3 import build_native_full_cycle_receipt
from runtime.kuuos_decision_os_wa_kernel_v0_3 import build_replan_wa_activation_receipt
from runtime.kuuos_decision_os_wa_types_v0_3 import wa_activation_receipt_digest
from runtime.kuuos_decision_os_plural_store_v0_2 import PluralDecisionStore
from runtime import kuuos_decision_os_plural_kernel_v0_2 as plural_kernel

STEMS = ("decision", "plural", "wa", "plan", "act", "observe", "verify", "learn")
EDGES = tuple(zip(NATIVE_OS[:3], NATIVE_OS[1:4]))
CONFIGS = {
    "DecisionOSPlural": ("plural_id", "thresholds", "now_ms"),
    "DecisionOSWa": ("wa_id", "weights", "thresholds", "now_ms"),
    "PlanOS": ("plan_id", "plan_budget", "maximum_step_risk", "now_ms"),
}


def files(store):
    return tuple(p.read_bytes() for p in (store.genesis_path, store.ledger_path, store.snapshot_path))


class MinimalCoreHandoffTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        fixture = tempfile.TemporaryDirectory(prefix="kuuos-minimal-v02-native-")
        cls.addClassCleanup(fixture.cleanup)
        cls.fixture = Path(fixture.name)
        cls.original_receipt = build_native_full_cycle_receipt(cls.fixture)
        cls.original = {}
        for name, stem in zip(NATIVE_OS, STEMS):
            path = cls.fixture / stem if stem in STEMS[:5] else cls.fixture / "downstream" / stem
            cls.original[name] = _new_store(name, path)[0]
        plan = cls.genesis("PlanOS")
        cls.receipt = build_replan_wa_activation_receipt(
            state=cls.original["DecisionOSWa"].recover(),
            mission_cycle_phase="replan",
            mission_cycle_state_digest=plan["mission_cycle_state_digest"],
            replan_receipt_digest=plan["replan_receipt_digest"],
            next_plan_basis_digest=plan["next_plan_basis_digest"],
            now_ms=50_000,
        )
        if cls.receipt["wa_activation_receipt_digest"] != plan["replan_activation_receipt_digest"]:
            raise RuntimeError("original fixture Wa receipt reconstruction mismatch")

    @classmethod
    def genesis(cls, name):
        return json.loads(cls.original[name].genesis_path.read_bytes())

    @classmethod
    def config(cls, name):
        g = cls.genesis(name)
        return {k: g["updated_at_ms" if k == "now_ms" else k] for k in CONFIGS[name]}

    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="kuuos-minimal-v02-")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def clone(self, name, path):
        store = _new_store(name, path)[0]
        store.initialize(self.genesis(name))
        return store

    def fails(self, fn, status, reason):
        with self.assertRaises(CheckedTransitionError) as caught:
            fn()
        self.assertEqual(caught.exception.status, status, str(caught.exception))
        self.assertIn(reason, str(caught.exception))

    def initialize(self, source, target, *, dest=None, tip=None, config=None, receipt=None):
        src = self.original[source]
        target_root = self.root / "new" if dest is None else dest
        expected = observe_native(source, src.root).tip if tip is None else tip
        return initialize_successor(source, src.root, target, target_root,
            expected_source_tip=expected, config=self.config(target) if config is None else config,
            replan_activation_receipt=receipt)

    def test_eight_full_native_ledgers_and_three_actual_initializations(self):
        counts = {}
        prior = None
        handoffs = []
        for name, stem in zip(NATIVE_OS, STEMS):
            original = self.original[name]
            dst = _new_store(name, self.root / stem)[0]
            if name in CONFIGS:
                source_name, source_store, source_tip = prior
                previous = files(source_store)
                linked = initialize_successor(source_name, source_store.root, name, dst.root,
                    expected_source_tip=source_tip, config=self.config(name),
                    replan_activation_receipt=self.receipt if name == "PlanOS" else None)
                self.assertEqual(linked.source_tip, source_tip)
                self.assertEqual(linked.edge, (source_name, name))
                self.assertEqual(linked.target.tip.commit_count, 0)
                self.assertEqual(linked.target.state, self.genesis(name))
                self.assertEqual(files(source_store), previous)
                self.assertEqual(dst.genesis_path.read_bytes(), original.genesis_path.read_bytes())
                handoffs.append(linked.edge)
            else:
                dst.initialize(self.genesis(name))
            obs = observe_native(name, dst.root)
            rows = [json.loads(r) for r in original.ledger_path.read_bytes().splitlines()]
            self.assertGreater(len(rows), 1)
            for row in rows:
                result = commit_native(name, dst.root, row["event"], expected_tip=obs.tip)
                self.assertEqual(result.result["status"], "APPLIED")
                self.assertEqual(result.tip.commit_digest, row[stem + "_store_commit_digest"])
                obs = observe_native(name, dst.root)
                self.assertEqual(obs.tip, result.tip)
            self.assertEqual(files(dst), files(original))
            self.assertEqual(dst.recover(), original.recover())
            before = files(dst)
            replay = commit_native(name, dst.root, rows[0]["event"], expected_tip=obs.tip)
            self.assertEqual(replay.result["status"], "REPLAYED")
            refused = commit_native(name, dst.root, {}, expected_tip=obs.tip)
            self.assertEqual(refused.result["status"], "REJECTED")
            self.assertEqual(replay.tip, obs.tip)
            self.assertEqual(refused.tip, obs.tip)
            self.assertEqual(files(dst), before)
            counts[name] = len(rows)
            prior = (name, dst, obs.tip)
        self.assertEqual(tuple(handoffs), EDGES)
        print("minimal_core_v02_native_counts=" + json.dumps(counts, sort_keys=True))
        print("minimal_core_v02_handoffs=" + json.dumps(handoffs, separators=(",", ":")))

    def test_direct_decision_plan_shortcut_is_refused(self):
        self.fails(lambda: self.initialize("DecisionOS", "PlanOS", receipt=self.receipt),
                   "BLOCKED", "unsupported_handoff")
        self.assertFalse((self.root / "new").exists())

    def test_source_or_lineage_injection_cannot_replace_observed_source(self):
        for key, value in (("lineage_id", "other"), ("source_decision_state", {}), ("module", "arbitrary")):
            cfg = dict(self.config("DecisionOSPlural"), **{key: value})
            self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural", config=cfg),
                       "BLOCKED", "handoff_config_fields")
        self.assertFalse((self.root / "new").exists())

    def test_missing_or_wrong_retained_tip_fails_before_initialization(self):
        src = self.original["DecisionOS"]
        self.fails(lambda: initialize_successor("DecisionOS", src.root, "DecisionOSPlural",
            self.root / "new", expected_source_tip=None, config=self.config("DecisionOSPlural")),
            "NO_DATA", "retained_tip_required")
        obs = observe_native("DecisionOS", src.root)
        self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural",
                   tip=replace(obs.tip, ledger_sha256="0"*64)),
                   "BLOCKED", "retained_tip_mismatch")
        self.assertFalse((self.root / "new").exists())

    def test_actual_uncommitted_source_and_stale_tip_are_refused(self):
        src = self.clone("DecisionOS", self.root / "source")
        first = observe_native("DecisionOS", src.root)
        args = dict(config=self.config("DecisionOSPlural"))
        def invoke(tip):
            return initialize_successor("DecisionOS", src.root, "DecisionOSPlural", self.root / "new",
                expected_source_tip=tip, **args)
        self.fails(lambda: invoke(first.tip), "BLOCKED", "source_not_committed")
        event = json.loads(self.original["DecisionOS"].ledger_path.read_bytes().splitlines()[0])["event"]
        commit_native("DecisionOS", src.root, event, expected_tip=first.tip)
        self.fails(lambda: invoke(first.tip), "BLOCKED", "retained_tip_mismatch")
        self.assertFalse((self.root / "new").exists())

    def test_wa_receipt_must_be_supplied_and_remain_non_authority(self):
        self.fails(lambda: self.initialize("DecisionOSWa", "PlanOS"),
                   "NO_DATA", "replan_activation_receipt_missing")
        altered = deepcopy(self.receipt)
        altered["host_license_granted"] = True
        altered["wa_activation_receipt_digest"] = wa_activation_receipt_digest(altered)
        self.fails(lambda: self.initialize("DecisionOSWa", "PlanOS", receipt=altered),
                   "BLOCKED", "host_license")
        wrong = deepcopy(self.receipt)
        wrong["wa_state_digest"] = "0"*64
        wrong["wa_activation_receipt_digest"] = wa_activation_receipt_digest(wrong)
        self.fails(lambda: self.initialize("DecisionOSWa", "PlanOS", receipt=wrong),
                   "BLOCKED", "wa_state_mismatch")
        self.assertFalse((self.root / "new").exists())

    def test_source_target_overlap_and_existing_target_fail_closed(self):
        src = self.original["DecisionOS"]
        self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural", dest=src.root),
                   "BLOCKED", "source_target_root_overlap")
        dst = self.clone("DecisionOSPlural", self.root / "new")
        before = files(dst)
        self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural"),
                   "BLOCKED", "target_store_already_initialized")
        self.assertEqual(files(dst), before)

    def test_handoff_time_order_and_exact_natural(self):
        for now in (True, -1, 0):
            cfg = dict(self.config("DecisionOSPlural"), now_ms=now)
            self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural", config=cfg),
                       "BLOCKED", "handoff")
        self.assertFalse((self.root / "new").exists())

    def test_mediator_invalid_kernel_result_cannot_persist(self):
        dst = self.clone("DecisionOSPlural", self.root / "plural")
        obs = observe_native("DecisionOSPlural", dst.root)
        event = json.loads(self.original["DecisionOSPlural"].ledger_path.read_bytes().splitlines()[0])["event"]
        forged = plural_kernel.apply_plural_event(obs.state, event)
        forged["status"] = "UNKNOWN"
        before = files(dst)
        with patch.object(plural_kernel, "apply_plural_event", return_value=forged):
            self.fails(lambda: commit_native("DecisionOSPlural", dst.root, event, expected_tip=obs.tip),
                       "BLOCKED", "status")
        self.assertEqual(files(dst), before)

    def test_competing_mediator_writers_share_one_native_lock(self):
        dst = self.clone("DecisionOSPlural", self.root / "plural")
        obs = observe_native("DecisionOSPlural", dst.root)
        event = json.loads(self.original["DecisionOSPlural"].ledger_path.read_bytes().splitlines()[0])["event"]
        def invoke(_):
            try:
                return commit_native("DecisionOSPlural", dst.root, event, expected_tip=obs.tip).result["status"]
            except CheckedTransitionError as exc:
                return exc.status + ":" + ";".join(exc.issues)
        with ThreadPoolExecutor(max_workers=2) as pool:
            outcomes = list(pool.map(invoke, range(2)))
        self.assertCountEqual(outcomes, ["APPLIED", "BLOCKED:retained_tip_mismatch"])
        self.assertEqual(dst.ledger_commit_count(), 1)

    def test_tip_boolean_count_cannot_alias_integer(self):
        dst = self.clone("DecisionOSPlural", self.root / "plural")
        obs = observe_native("DecisionOSPlural", dst.root)
        event = json.loads(self.original["DecisionOSPlural"].ledger_path.read_bytes().splitlines()[0])["event"]
        committed = commit_native("DecisionOSPlural", dst.root, event, expected_tip=obs.tip)
        self.fails(lambda: commit_native("DecisionOSPlural", dst.root, event,
                    expected_tip=replace(committed.tip, commit_count=True)),
                   "BLOCKED", "retained_tip_schema")
        self.assertEqual(dst.ledger_commit_count(), 1)

    def test_partial_original_initialization_is_preserved_not_retried(self):
        original_write = PluralDecisionStore._write_atomic
        def interrupted(path, value):
            if path.name == "plural-snapshot.json":
                raise OSError("injected target snapshot failure")
            return original_write(path, value)
        source_before = files(self.original["DecisionOS"])
        with patch.object(PluralDecisionStore, "_write_atomic", staticmethod(interrupted)):
            self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural"),
                       "NO_DATA", "native_handoff_outcome_unresolved")
        dst = PluralDecisionStore(self.root / "new")
        self.assertTrue(dst.genesis_path.is_file())
        self.assertEqual(dst.ledger_path.read_bytes(), b"")
        self.assertFalse(dst.snapshot_path.exists())
        self.fails(lambda: self.initialize("DecisionOS", "DecisionOSPlural"),
                   "BLOCKED", "target_store_already_initialized")
        self.assertEqual(files(self.original["DecisionOS"]), source_before)


if __name__ == "__main__":
    unittest.main()
