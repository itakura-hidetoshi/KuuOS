"""Finite R14 observer fault checks; no benchmarks or Native execution.

CLI: python [-O] this_file.py FIXED_ROOT
The temporary copies contain exact pinned observer/helper bytes. Only those
disposable copies are changed by source-drift tests. Normal/-O stdout is equal.
Whole signed-journal equivalence and CPU comparisons belong to the selector.
"""

import copy
import hashlib
import importlib
import importlib.util
import json
import os
from pathlib import Path
import sys
import tempfile
import threading


HERE = Path(__file__).resolve()
OBSERVER_FILE = "r66_r17_r14_native_cost_observer.py"
OBSERVER_BLOB = "ef6edc70f2fcd93abbe4be69d73b65902ef7b283"
RETAINED_FILE = "r66_r17_r8_native_cost_observer.py"
RETAINED_BLOB = "cb5e1c96714b44ead615cd34a3f14cdc9de6a8e0"
HELPER_FILE = "r66_r17_r10_acceptance_serialization.py"
HELPER_BLOB = "221528f7f25975945047eba0e6bf8cd0031310d8"


def need(value, reason):
    if not value:
        raise ValueError("r66r17r14_observer_probe:" + reason)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def _load(path):
    data = path.read_bytes()
    need(blob(data) == OBSERVER_BLOB, "observer_source_blob")
    spec = importlib.util.spec_from_file_location("r66_r17_r14_probe_observer", path)
    module = importlib.util.module_from_spec(spec)
    exec(compile(data, str(path), "exec", optimize=sys.flags.optimize), vars(module))
    return module


def _outcome(call):
    try:
        return ("return", call())
    except Exception as error:
        return ("raise", type(error).__name__, str(error))


def run(root):
    root = Path(root).resolve()
    source = {}
    for name, pin in ((OBSERVER_FILE, OBSERVER_BLOB), (RETAINED_FILE, RETAINED_BLOB),
                      (HELPER_FILE, HELPER_BLOB)):
        path = HERE.parent / name
        need(path.is_file() and not path.is_symlink(), "source_path:" + name)
        source[name] = path.read_bytes()
        need(blob(source[name]) == pin, "source_blob:" + name)
    sys.path[:0] = [str(root / "research/minimal_core/r22"), str(root / "research/minimal_core/r3")]
    core = importlib.import_module("lifecycle_common")
    typed = importlib.import_module("typed_handoff_adapter")
    original_seal, original_replay = typed.seal, core.replay_rows
    identity = dict(pid=os.getpid(), thread_id=threading.get_ident())
    cases = []
    with tempfile.TemporaryDirectory(prefix="r14-observer-probe-") as temporary:
        directory = Path(temporary).resolve()
        for name, data in source.items():
            (directory / name).write_bytes(data)
        module = _load(directory / OBSERVER_FILE)

        def rejected(report):
            try:
                module.validate_report(report, identity)
            except ValueError:
                return
            raise ValueError("r66r17r14_observer_probe:invalid_report_accepted")

        values = [None, {"unicode": "空", "values": [True, 1, 1.0, -3, None]},
                  ["a" * 64, 1, "b" * 64, 2]]
        expected = [original_seal(value) for value in values]
        bad = [((1,), {}), (float("nan"), {}), (1, {"private_label": "x"})]
        expected_errors = [_outcome(lambda value=value, kwargs=kwargs: original_seal(value, **kwargs))
                           for value, kwargs in bad]
        basis = {"old_head": "old", "successor_head": "next"}
        replay_args = (basis, {}, "unused", {}, [], None)
        expected_replay = original_replay(*replay_args)
        observer = module.NativeCostObserver(root, context={"probe": "finite"}).install()
        saved_wrapper = typed.seal
        try:
            need([typed.seal(value) for value in values] == expected, "original_bytes")
            need([_outcome(lambda value=value, kwargs=kwargs: core.seal(value, **kwargs))
                  for value, kwargs in bad] == expected_errors, "original_exception_type_message")
            result = core.replay_rows(*replay_args)
            need(result == expected_replay and result is not expected_replay, "fresh_original_replay")
            result[0]["phase"] = "MUTATED_RETURN"
            need(core.replay_rows(*replay_args) == expected_replay, "fresh_mutable_result")
            report = observer.report()
            module.validate_report(report, identity)
            nested = report["retained_observer_report"]
            need(nested["targets"]["replay_rows"]["counters"]["calls"] == 2
                 and nested["targets"]["seal"]["counters"]["calls"] == 8
                 and nested["targets"]["seal"]["counters"]["exception_calls"] == 3,
                 "actual_original_call_accounting")
            cases.extend(("exact_original_bytes", "original_exception_type_and_message",
                          "fresh_original_replay_result", "exact_retained_counts"))
            calls = [0]
            original_audit = observer._helper.audit
            def counted_audit():
                calls[0] += 1
                return original_audit()
            observer._helper.audit = counted_audit
            try:
                observer.report()
                need(calls == [1], "one_helper_audit_per_report")
            finally:
                observer._helper.audit = original_audit
            cases.append("one_helper_audit_per_report")
            for key, wrong in (("serializer", {}), ("heldout_boundary", {}),
                               ("dispatch_cpu_ns", 0), ("observer_blob", "0" * 40),
                               ("acceptance_domain_checks_performed", True)):
                invalid = copy.deepcopy(report)
                invalid[key] = wrong
                rejected(invalid)
                cases.append("reject_report_" + key)
            thread_results = []
            def foreign_thread():
                thread_results.append((typed.seal(values[1]), observer.report(), observer.uninstall()))
            worker = threading.Thread(target=foreign_thread)
            worker.start(); worker.join(timeout=10)
            need(not worker.is_alive() and len(thread_results) == 1, "foreign_thread_completed")
            value, foreign, restored = thread_results[0]
            need(value == expected[1] and restored is False and foreign["foreign_owner"] is True
                 and foreign["serializer_helper"] is None
                 and all(row["counters"] is None for row in
                         foreign["retained_observer_report"]["targets"].values()), "foreign_thread_scope")
            rejected(foreign)
            module.validate_report(observer.report(), identity, report)
            cases.append("foreign_thread_original_call_NO_DATA_report")
        finally:
            need(observer.uninstall(), "positive_uninstall")
        after = observer.report()
        module.validate_report(after, identity)
        before_counts = copy.deepcopy(after["retained_observer_report"]["targets"])
        need(saved_wrapper(values[0]) == expected[0], "inactive_wrapper_original")
        need(observer.report()["retained_observer_report"]["targets"] == before_counts,
             "inactive_wrapper_unmeasured")
        need(core.seal is typed.seal is original_seal and core.replay_rows is original_replay,
             "exact_alias_restoration")
        cases.append("inactive_wrapper_and_exact_alias_restoration")

        # Each fault gets a fresh owner-bound observer and a sticky refusal.
        for fault in ("helper_callable", "core_alias", "typed_type_checker", "json_defaults",
                      "helper_source", "adapter_source"):
            observer = module.NativeCostObserver(root).install()
            restore = None
            try:
                if fault == "helper_callable":
                    function = observer._helper_module.eligible
                    old = function.__code__
                    def replacement(value):
                        return False
                    function.__code__ = replacement.__code__
                    restore = lambda: setattr(function, "__code__", old)
                elif fault == "core_alias":
                    old = core.seal
                    core.seal = original_seal
                    restore = lambda: setattr(core, "seal", old)
                elif fault == "typed_type_checker":
                    function, old = typed._json_type, typed._json_type.__code__
                    def replacement(value):
                        return None
                    function.__code__ = replacement.__code__
                    restore = lambda: setattr(function, "__code__", old)
                elif fault == "json_defaults":
                    defaults = json.dumps.__kwdefaults__
                    old = defaults["ensure_ascii"]
                    defaults["ensure_ascii"] = not old
                    restore = lambda: defaults.__setitem__("ensure_ascii", old)
                else:
                    path = directory / (HELPER_FILE if fault == "helper_source" else OBSERVER_FILE)
                    old = path.read_bytes()
                    path.write_bytes(old + b"\n# disposable source drift\n")
                    restore = lambda: path.write_bytes(old)
                need(typed.seal(values[1]) == expected[1], "fault_keeps_original_call:" + fault)
                invalid = observer.report()
                need(invalid["source_contract_ok"] is False, "fault_contract_obstruction:" + fault)
                restore(); restore = None
                rejected(invalid)
                rejected(observer.report())
                cases.append("reject_sticky_" + fault)
            finally:
                if restore is not None:
                    restore()
                need(observer.uninstall(), "fault_alias_restoration:" + fault)
        for choice, keys in (("SCOPED_FLAT_CHECKED", None), ("NO_CHANGE", [])):
            outcome = _outcome(lambda: module.NativeCostObserver(root, serializer_choice=choice,
                                                                 measurement_keys=keys))
            need(outcome[0:2] == ("raise", "ValueError"), "compact_configuration_refusal")
        cases.append("compact_configuration_refusals")
        need(core.seal is typed.seal is original_seal and core.replay_rows is original_replay,
             "final_original_aliases")
    return dict(schema="r66-r17-r14-native-cost-probe-v1", status="PASS", cases=cases,
        case_count=len(cases), observer_blob=OBSERVER_BLOB, retained_observer_blob=RETAINED_BLOB,
        helper_blob=HELPER_BLOB, normal_optimized_stdout_comparable=True,
        workload_sources_unchanged=True, signed_journal_benchmark_executed=False,
        original_native_oracle_executed=False, performance_adoption_certified=False,
        authority=False)


if __name__ == "__main__":
    need(len(sys.argv) == 2, "usage_FIXED_ROOT")
    print(json.dumps(run(sys.argv[1]), sort_keys=True, separators=(",", ":")))
