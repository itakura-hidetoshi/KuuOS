"""R66 R17 R6: bounded observation of the original Wrapper serialization.

Install only after the unchanged R8 selftest.  The original Shared class,
cache algorithm, JSON globals, outputs and exceptions remain authoritative.
This module keeps scalar counters, not cached function results or inputs.
Its report is separate from the original Shared.report.  Timing hooks do no
file I/O; an explicitly requested report validates sources.  A caller may
request and persist reports sparsely through the optional progress callback.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import pickle
import copy
import statistics
import sys
import threading
import time
import types

HERE = Path(__file__).resolve()
R8_BLOB = "569462266c2f0b9c665366a324bb8e5bc404bdcf"
R6_BLOB = "bb303d47f3c80d37e4bef189d1d7df483e088b41"
R9_BLOB = "4fdd3f143792d888e8890eb8bfdddd77e3a97079"
SOURCE_PINS = {"R8": R8_BLOB, "R6": R6_BLOB, "R9": R9_BLOB}
SOURCE_SHA256 = {
    "R8": "7f8b4d786fff873147a54548a11c688fbe6744e64dd68ff1600f0e8a4ab6653e",
    "R6": "60ff8ddbb2d5e3f17c56d5b97019eec131cf48e36c960980ac20dc511cf4cb70",
    "R9": "248f70c8af1bd5fdd38f3cf4c7eec27273bb7477282788b90cb2a71a62fe0013",
}
SOURCE_BYTES = {"R8": 19235, "R6": 36100, "R9": 66004}
SITES = ("research/minimal_core/r23/memory_image.py",
         "research/minimal_core/r3/typed_handoff_adapter.py",
         "research/minimal_core/r33_r3/bound_archive.py")
SLOTS = ("shared_encode_inclusive", "fast_key_shared_first",
         "fast_key_shared_mutation_recheck", "fast_key_outside_shared",
         "encoder_shared_miss", "encoder_shared_bypass")
NESTED = (1, 2, 4, 5)
LIMIT = (1 << 63) - 1
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, why):
    if not ok:
        raise ValueError("r66r17r6_wrapper_cost:" + why)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def _source(path, expected):
    path = Path(path)
    need(path.is_absolute() and path.resolve() == path and path.is_file()
         and not path.is_symlink() and path.stat().st_size <= 1024 * 1024,
         "source_path")
    data = path.read_bytes()
    need(blob(data) == expected, "source_blob:" + path.name)
    return dict(path=str(path), blob=expected, sha256=hashlib.sha256(data).hexdigest(),
                bytes=len(data)), data


def _codes(code):
    yield code
    for value in code.co_consts:
        if isinstance(value, types.CodeType):
            yield from _codes(value)


def _compiled(data, path):
    return {code.co_qualname: code for code in _codes(
        compile(data, str(path), "exec", dont_inherit=True, optimize=sys.flags.optimize))}


def _function(fn, code, namespace):
    return (type(fn) is types.FunctionType and fn.__code__ == code
            and fn.__globals__ is namespace and fn.__defaults__ is None
            and fn.__kwdefaults__ is None and fn.__closure__ is None)


class SharedCostObserver:
    """Observe one original Shared instance on this PID and thread only."""

    def __init__(self, r8, r6, *, progress_callback=None, progress_every=1024):
        need(progress_callback is None or callable(progress_callback), "progress_callback")
        need(type(progress_every) is int and 1 <= progress_every <= 1048576, "progress_every")
        self.r8, self.r6 = r8, r6
        self.pid, self.thread = os.getpid(), threading.get_ident()
        self.clock = time.process_time_ns
        self.started_cpu_ns = self.clock()
        self.progress_callback, self.progress_every = progress_callback, progress_every
        self.progress_calls = self.progress_errors = self.progress_cpu_ns = 0
        self.progress_pending = False
        self.last_progress_error = None
        self.rows = [[0, 0, 0] for _ in SLOTS]  # calls, errors, original-call interval
        self.sites = {site: [0, 0, 0] for site in SITES}
        self.obstructions = set()
        self.constructor_calls = self.constructor_errors = 0
        self.recursive_calls_unobserved = 0
        self.memo = None
        self.current = None
        self.key_ordinal = 0
        self.misses_before = 0
        self.installed = self.closed = False
        self.setup_cpu_ns = None
        self.original_class = r8.Shared
        self.original_key = r6.fast_key
        self.methods = {name: getattr(self.original_class, name)
                        for name in ("__init__", "encode", "report")}
        self.method_codes = {name: fn.__code__ for name, fn in self.methods.items()}
        self.key_code = self.original_key.__code__
        self.original_dumps = json.dumps
        self.encoder_type = json.JSONEncoder
        self.encoder_encode = json.JSONEncoder.encode
        self.c_encoder = json.encoder.c_make_encoder
        self.original_json_view = r8.json
        self.minimum = self.view = None
        self.original_encoder_call = self.encode_hook = self.encoder_hook = None
        self.cap, self.entries = r8.CAP, r8.ENTRIES
        self.source_bindings = {}
        self.source_bindings["R8"], r8_data = _source(Path(r8.__file__).resolve(), R8_BLOB)
        self.source_bindings["R6"], r6_data = _source(Path(r6.__file__).resolve(), R6_BLOB)
        r9_path = HERE.with_name("r66_r9_selected_overlap_native.py")
        self.source_bindings["R9"], r9_data = _source(r9_path, R9_BLOB)
        r8_codes, r6_codes, r9_codes = (_compiled(data, binding["path"])
            for data, binding in ((r8_data, self.source_bindings["R8"]),
                                  (r6_data, self.source_bindings["R6"]),
                                  (r9_data, self.source_bindings["R9"])))
        need(type(self.original_class) is type and self.original_class.__bases__ == (object,)
             and all(_function(fn, r8_codes["Shared." + name], r8.__dict__)
                     for name, fn in self.methods.items()), "original_Shared_code")
        need(_function(self.original_key, r6_codes["fast_key"], r6.__dict__)
             and _function(r6.StrictPickler.reducer_override,
                           r6_codes["StrictPickler.reducer_override"], r6.__dict__)
             and issubclass(r6.StrictPickler, pickle.Pickler), "original_fast_key_code")
        self.pickler = r6.StrictPickler
        self.reducer = self.pickler.reducer_override
        self.reducer_code = self.reducer.__code__
        self.bytes_io, self.pickle_type = io.BytesIO, pickle.Pickler
        self.dispatch_code = r9_codes["seal_worker.<locals>.dispatch"]
        self.view_codes = {name: r9_codes["JsonView." + name]
                           for name in ("__init__", "__getattr__")}
        need(r8.json is json and r6.io is io and r6.pickle is pickle
             and r8.KW == KW and type(self.cap) is int and 0 < self.cap <= 64 * 1024 * 1024
             and type(self.entries) is int and 0 < self.entries <= 512,
             "initial_original_contract")
        own = HERE.read_bytes()
        self.observer_blob = blob(own)
        self.observer_sha256 = hashlib.sha256(own).hexdigest()

    def _owner(self):
        return os.getpid() == self.pid and threading.get_ident() == self.thread

    def _obstruct(self, name):
        if len(self.obstructions) < 16:
            self.obstructions.add(name)

    def _timed(self, index, fn, *args, **kwargs):
        row = self.rows[index]
        row[0] += 1
        start = self.clock()
        try:
            return fn(*args, **kwargs)
        except BaseException:
            row[1] += 1
            raise
        finally:
            row[2] += self.clock() - start

    def _view_ok(self, value):
        if value is self.original_json_view:
            return value is json
        cls = type(value)
        return (value.dumps is self.original_dumps
                and all(type(getattr(cls, name, None)) is types.FunctionType
                        and getattr(cls, name).__code__ == code
                        for name, code in self.view_codes.items())
                and value.JSONEncoder is self.encoder_type
                and value.encoder.c_make_encoder is self.c_encoder)

    def install(self):
        need(self._owner() and not self.installed and not self.closed
             and self.r8.Shared is self.original_class and self.r6.fast_key is self.original_key,
             "install_identity")
        observer = self

        def fast_key(*args, **kwargs):
            if not observer._owner() or observer.closed:
                return observer.original_key(*args, **kwargs)
            if observer.current is None:
                index = 3
            else:
                observer.key_ordinal += 1
                index = 1 if observer.key_ordinal == 1 else 2
            return observer._timed(index, observer.original_key, *args, **kwargs)

        def factory(*args, **kwargs):
            if not observer._owner() or observer.closed:
                return observer.original_class(*args, **kwargs)
            observer.constructor_calls += 1
            try:
                memo = observer.original_class(*args, **kwargs)
            except BaseException:
                observer.constructor_errors += 1
                raise
            if observer.memo is not None:
                observer._obstruct("additional_Shared_instance_unobserved")
                return memo
            try:
                observer._attach(memo)
            except Exception:
                # Observation refusal cannot replace the original constructor.
                observer._obstruct("instance_attachment_refused")
            return memo

        self.key_hook, self.factory = fast_key, factory
        self.key_hook_code, self.factory_code = fast_key.__code__, factory.__code__
        self.r6.fast_key, self.r8.Shared = fast_key, factory
        self.installed = True
        now = self.clock()
        self.setup_cpu_ns, self.started_cpu_ns = now-self.started_cpu_ns, now
        return self

    def _attach(self, memo):
        need(type(memo) is self.original_class and memo.r6 is self.r6
             and memo.owner == (self.pid, self.thread) and type(memo.minimum) is int
             and memo.minimum >= 0 and self._view_ok(self.r8.json)
             and memo.original is self.original_dumps
             and type(memo.encoder) is self.encoder_type
             and memo.encoder_type is self.encoder_type and memo.c_encoder is self.c_encoder
             and "encode" not in memo.__dict__ and "encode" not in memo.encoder.__dict__,
             "instance_contract")
        original_encoder = memo.encoder.encode
        need(original_encoder.__self__ is memo.encoder
             and original_encoder.__func__ is self.encoder_encode, "encoder_contract")
        observer = self

        def encoder(*args, **kwargs):
            if not observer._owner() or observer.closed:
                return original_encoder(*args, **kwargs)
            if observer.current is not memo:
                observer._obstruct("encoder_outside_Shared_unobserved")
                return original_encoder(*args, **kwargs)
            index = 4 if memo.misses > observer.misses_before else 5
            return observer._timed(index, original_encoder, *args, **kwargs)

        def encode(*args, **kwargs):
            if not observer._owner() or observer.closed:
                return observer.methods["encode"](memo, *args, **kwargs)
            if observer.current is not None:
                observer.recursive_calls_unobserved += 1
                observer._obstruct("recursive_Shared_call_unobserved")
                return observer.methods["encode"](memo, *args, **kwargs)
            site = args[0] if args else kwargs.get("site")
            site_row = observer.sites.get(site) if type(site) is str else None
            if site_row is None:
                observer._obstruct("unknown_site")
            observer.current, observer.key_ordinal = memo, 0
            observer.misses_before = memo.misses
            row = observer.rows[0]
            row[0] += 1
            if site_row is not None:
                site_row[0] += 1
            start = observer.clock()
            try:
                return observer.methods["encode"](memo, *args, **kwargs)
            except BaseException:
                row[1] += 1
                if site_row is not None:
                    site_row[1] += 1
                raise
            finally:
                elapsed = observer.clock() - start
                row[2] += elapsed
                if site_row is not None:
                    site_row[2] += elapsed
                observer.current, observer.key_ordinal = None, 0
                observer._progress()

        self.memo, self.minimum, self.view = memo, memo.minimum, self.r8.json
        self.original_encoder_call = original_encoder
        self.encoder_hook, self.encode_hook = encoder, encode
        self.encoder_hook_code, self.encode_hook_code = encoder.__code__, encode.__code__
        memo.encoder.encode, memo.encode = encoder, encode

    def _progress(self):
        if (self.progress_callback is None or self.progress_pending
                or self.rows[0][0] % self.progress_every):
            return
        self.progress_calls += 1
        self.progress_pending = True
        start = self.clock()
        try:
            self.progress_callback()
        except BaseException as exc:
            self.progress_errors += 1
            self.last_progress_error = type(exc).__name__[:128]
            self._obstruct("progress_callback_failed")
            self.progress_callback = None
        finally:
            self.progress_cpu_ns += self.clock() - start
            self.progress_pending = False

    def _guard(self):
        need(self.r8.Shared is (self.original_class if self.closed else self.factory)
             and self.r6.fast_key is (self.original_key if self.closed else self.key_hook),
             "installed_identity")
        need(self.key_hook.__code__ is self.key_hook_code
             and self.factory.__code__ is self.factory_code, "observer_hook_code")
        need(all(getattr(self.original_class, name) is fn
                 and fn.__code__ is self.method_codes[name] for name, fn in self.methods.items())
             and self.original_key.__code__ is self.key_code
             and self.r6.StrictPickler is self.pickler
             and self.pickler.reducer_override is self.reducer
             and self.reducer.__code__ is self.reducer_code
             and self.r6.io is io and io.BytesIO is self.bytes_io
             and self.r6.pickle is pickle and pickle.Pickler is self.pickle_type,
             "original_functions_preserved")
        need(self.r8.KW == KW and (self.r8.CAP, self.r8.ENTRIES) == (self.cap, self.entries)
             and json.JSONEncoder is self.encoder_type
             and json.JSONEncoder.encode is self.encoder_encode
             and json.encoder.c_make_encoder is self.c_encoder and self._view_ok(self.r8.json),
             "JSON_and_budget_contract")
        if json.dumps is not self.original_dumps:
            dispatch = json.dumps
            need(type(dispatch) is types.FunctionType and dispatch.__code__ == self.dispatch_code
                 and dispatch.__closure__ is not None, "original_R9_dispatch")
            cells = dict(zip(dispatch.__code__.co_freevars,
                             (cell.cell_contents for cell in dispatch.__closure__)))
            need(cells["memo"] is self.memo and cells["original"] is self.original_dumps
                 and cells["owner"] == (self.pid, self.thread)
                 and cells["dispatch"] is dispatch
                 and cells["encoder"] is self.encoder_type
                 and cells["c_encoder"] is self.c_encoder, "R9_dispatch_binding")
        if self.memo is not None:
            need(self.r8.json is self.view and self.memo.r6 is self.r6
                 and self.memo.owner == (self.pid, self.thread)
                 and self.memo.original is self.original_dumps
                 and self.memo.minimum == self.minimum, "instance_identity")
            if self.closed:
                need("encode" not in self.memo.__dict__
                     and "encode" not in self.memo.encoder.__dict__, "instance_restored")
            else:
                need(self.memo.encode is self.encode_hook
                     and self.memo.encoder.encode is self.encoder_hook
                     and self.encode_hook.__code__ is self.encode_hook_code
                     and self.encoder_hook.__code__ is self.encoder_hook_code, "instance_hooks")
        for binding in self.source_bindings.values():
            current, _ = _source(Path(binding["path"]), binding["blob"])
            need(current == binding, "source_bytes_preserved")
        own = HERE.read_bytes()
        need(blob(own) == self.observer_blob
             and hashlib.sha256(own).hexdigest() == self.observer_sha256,
             "observer_source_preserved")

    def report(self):
        need(self._owner() and self.installed and self.current is None, "report_owner_and_boundary")
        try:
            self._guard()
            guards = True
        except Exception:
            guards = False
            self._obstruct("source_or_runtime_guard_failed")
        metrics = {name: dict(calls=row[0], errors=row[1], cpu_ns=row[2])
                   for name, row in zip(SLOTS, self.rows)}
        nested = sum(self.rows[index][2] for index in NESTED)
        shared = self.rows[0][2]
        original_stats = None if self.memo is None else self.methods["report"](self.memo)
        return dict(schema="r66-r17-r6-Wrapper-cost-v1", pid=self.pid, thread=self.thread,
            mode="optimized" if sys.flags.optimize else "normal", source_pins=dict(SOURCE_PINS),
            source_bindings={key: dict(value) for key, value in self.source_bindings.items()}, observer_blob=self.observer_blob,
            observer_sha256=self.observer_sha256, installed=self.installed,
            closed=self.closed, guard_checks_passed=guards,
            obstructions=sorted(self.obstructions), constructor_calls=self.constructor_calls,
            constructor_errors=self.constructor_errors, instances_observed=int(self.memo is not None),
            recursive_calls_unobserved=self.recursive_calls_unobserved,
            metrics=metrics, sites={name: dict(calls=row[0], errors=row[1], cpu_ns=row[2])
                                   for name, row in self.sites.items()},
            original_shared_stats=original_stats,
            shared_cap_bytes=self.cap, shared_entry_limit=self.entries,
            shared_nested_original_cpu_ns=nested, shared_inclusive_minus_nested_ns=shared-nested,
            subtraction_is_exclusive_original_CPU=False,
            subtraction_includes_cache_bookkeeping_and_observer_overhead=True,
            progress_every=self.progress_every, progress_calls=self.progress_calls,
            progress_errors=self.progress_errors, progress_cpu_ns=self.progress_cpu_ns,
            progress_pending=self.progress_pending, progress_last_error_type=self.last_progress_error,
            progress_CPU_excluded_from_shared_inclusive=True,
            progress_CPU_included_in_outer_envelope=True,
            setup_cpu_ns=self.setup_cpu_ns,
            process_cpu_since_install_ns=self.clock()-self.started_cpu_ns,
            timer_scope="process CPU while the captured original callable executes; Shared inclusive includes nested observer costs",
            other_observer_overhead_cpu_ns=None, other_observer_overhead_status="INCLUDED_IN_OUTER_ENVELOPE_NOT_SEPARATELY_IDENTIFIED",
            foreign_PID_thread_calls="ORIGINAL_CALLABLE_ONLY_NOT_COUNTED",
            data_storage="fixed scalar slots and three fixed sites; no inputs, outputs, per-key cache or per-call records",
            parser_cpu_ns=None, copy_cpu_ns=None, parser_copy_status="NO_DATA_NOT_INSTRUMENTED",
            per_call_IO=False, JSON_globals_replaced_by_observer=False,
            original_Shared_class_modified=False, original_shared_report_modified=False,
            new_result_cache_entries=0, new_result_cache_bytes=0,
            authority=False, execution_permission=False, production_activation=False,
            performance_certified=False, current_reads_skipped=False,
            qualification_results_cached=False)

    def close(self):
        need(self._owner(), "close_owner")
        if not self.closed:
            if self.r8.Shared is self.factory:
                self.r8.Shared = self.original_class
            else:
                self._obstruct("factory_identity_changed")
            if self.r6.fast_key is self.key_hook:
                self.r6.fast_key = self.original_key
            else:
                self._obstruct("key_identity_changed")
            if self.memo is not None:
                if self.memo.__dict__.get("encode") is self.encode_hook:
                    del self.memo.__dict__["encode"]
                else:
                    self._obstruct("encode_identity_changed")
                if self.memo.encoder.__dict__.get("encode") is self.encoder_hook:
                    del self.memo.encoder.__dict__["encode"]
                else:
                    self._obstruct("encoder_identity_changed")
            self.closed = True
        return self.report()


def validate_report(report, expected_pid, expected_thread=None, previous=None,
                    expected_observer_blob=None):
    """Pure saved-report shape/identity/counter audit; no current boot replacement."""
    need(type(report) is dict and report["schema"] == "r66-r17-r6-Wrapper-cost-v1"
         and type(expected_pid) is int and report["pid"] == expected_pid
         and type(report["thread"]) is int and report["thread"] > 0
         and report["mode"] in ("normal", "optimized")
         and (expected_thread is None or report["thread"] == expected_thread), "report_identity")
    need(report["source_pins"] == SOURCE_PINS and set(report["source_bindings"]) == set(SOURCE_PINS)
         and all(report["source_bindings"][name]["blob"] == pin
                 and report["source_bindings"][name]["sha256"] == SOURCE_SHA256[name]
                 and report["source_bindings"][name]["bytes"] == SOURCE_BYTES[name]
                 for name,pin in SOURCE_PINS.items())
         and (expected_observer_blob is None or report["observer_blob"] == expected_observer_blob),
         "report_source_binding")
    need(report["guard_checks_passed"] is True and report["obstructions"] == []
         and report["installed"] is True and type(report["closed"]) is bool
         and report["instances_observed"] in (0, 1)
         and report["constructor_calls"] == report["instances_observed"]
         and report["constructor_errors"] == report["recursive_calls_unobserved"] == 0,
         "report_observer_scope")
    need(set(report["metrics"]) == set(SLOTS) and set(report["sites"]) == set(SITES), "bounded_slots")
    for row in list(report["metrics"].values()) + list(report["sites"].values()):
        need(set(row) == {"calls", "errors", "cpu_ns"}
             and all(type(x) is int and 0 <= x <= LIMIT for x in row.values())
             and row["errors"] <= row["calls"] and (row["calls"] > 0 or row["cpu_ns"] == 0),
             "metric_counter")
    total = report["metrics"][SLOTS[0]]
    need(all(sum(row[name] for row in report["sites"].values()) == total[name]
             for name in ("calls", "errors", "cpu_ns")), "site_reconciliation")
    nested = sum(report["metrics"][SLOTS[index]]["cpu_ns"] for index in NESTED)
    need(nested == report["shared_nested_original_cpu_ns"] <= total["cpu_ns"]
         and report["shared_inclusive_minus_nested_ns"] == total["cpu_ns"]-nested
         and report["subtraction_is_exclusive_original_CPU"] is False
         and report["subtraction_includes_cache_bookkeeping_and_observer_overhead"] is True,
         "inclusive_nested_scope")
    stats = report["original_shared_stats"]
    if report["instances_observed"] == 0:
        need(stats is None and total["calls"] == 0, "initial_empty")
    else:
        need(type(stats) is dict and stats["hits"]+stats["misses"]+stats["bypasses"] == total["calls"]
             and 0 <= stats["entries"] <= report["shared_entry_limit"] <= 512
             and 0 <= stats["accounted_cache_bytes"] <= stats["peak_accounted_cache_bytes"]
                <= report["shared_cap_bytes"] <= 64*1024*1024,
             "original_shared_counter_binding")
    need(type(report["progress_every"]) is int and 0 < report["progress_every"] <= 1048576
         and all(type(report[k]) is int and 0 <= report[k] <= LIMIT
                 for k in ("progress_calls", "progress_errors", "progress_cpu_ns", "process_cpu_since_install_ns", "setup_cpu_ns"))
         and report["progress_calls"] <= total["calls"] // report["progress_every"]
         and report["progress_errors"] == 0 and report["progress_last_error_type"] is None
         and type(report["progress_pending"]) is bool, "progress_scope")
    need(report["new_result_cache_entries"] == report["new_result_cache_bytes"] == 0
         and all(report[k] is False for k in ("per_call_IO", "JSON_globals_replaced_by_observer",
             "original_Shared_class_modified", "original_shared_report_modified", "authority",
             "execution_permission", "production_activation", "performance_certified",
             "current_reads_skipped", "qualification_results_cached"))
         and report["parser_cpu_ns"] is report["copy_cpu_ns"] is None,
         "observation_only")
    if previous is not None:
        for key in ("pid", "thread", "mode", "source_pins", "source_bindings", "observer_blob",
                    "observer_sha256", "shared_cap_bytes", "shared_entry_limit", "progress_every", "setup_cpu_ns"):
            need(report[key] == previous[key], "monotonic_identity:"+key)
        for group in ("metrics", "sites"):
            need(all(report[group][name][key] >= previous[group][name][key]
                     for name in report[group] for key in ("calls", "errors", "cpu_ns")),
                 "monotonic_counters:"+group)
        for key in ("instances_observed", "constructor_calls", "progress_calls", "progress_cpu_ns",
                    "process_cpu_since_install_ns"):
            need(report[key] >= previous[key], "monotonic_scalar:"+key)
        need(not previous["closed"] or report["closed"], "closed_lifecycle")
        if stats is not None and previous["original_shared_stats"] is not None:
            # cache.clear at the original worker's end reduces current entries.
            for key in ("hits", "misses", "bypasses", "evictions", "cross_site_hits",
                        "periodic_and_overlap_rechecks", "peak_accounted_cache_bytes"):
                need(stats[key] >= previous["original_shared_stats"][key], "monotonic_original:"+key)
    return dict(status="PASS", pid=report["pid"], thread=report["thread"],
                calls=total["calls"], source_pins=SOURCE_PINS,
                per_call_IO=False, original_native_oracle_executed=False,
                performance_certified=False)


INPUTS = {
    "memory-image.json": "9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96",
    "provenance-image.json": "7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e",
    "root-inventory.json": "f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526",
}


def _load(path, pin, name):
    _source(path, pin)
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _test_modules(root):
    root = Path(root).resolve()
    r8 = _load(HERE.with_name("r66_r8_overlap_aware_self_organization.py"), R8_BLOB,
               "r66r17r6_cost_test_R8")
    r6 = _load(root / "research/minimal_core/integration/r65_bounded_whole_cycle_native_r6.py",
               R6_BLOB, "r66r17r6_cost_test_R6")
    r9 = _load(HERE.with_name("r66_r9_selected_overlap_native.py"), R9_BLOB,
               "r66r17r6_cost_test_R9")
    # The unchanged original selftest precedes observer installation.
    tests = r8.selftest(r6)
    need(all(tests[name] is True for name in ("cross_site_exact", "typed_mutation_recomputed",
                                            "invalid_refusal_unchanged")), "original_R8_selftest")
    return r8, r6, r9


def _inputs(directory):
    values, pins = {}, {}
    directory = Path(directory).resolve()
    for name, expected in INPUTS.items():
        path = directory / name
        need(path.is_file() and not path.is_symlink() and path.stat().st_size <= 1024*1024,
             "exact_input_file")
        data = path.read_bytes()
        need(hashlib.sha256(data).hexdigest() == expected, "exact_R23_input:"+name)
        values[name] = json.loads(data)
        pins[name] = dict(bytes=len(data), sha256=expected)
    memory = values["memory-image.json"]
    sequence = [values[name] for name in INPUTS]
    sequence.extend(memory["objects"][key] for key in sorted(memory["objects"])[:29])
    need(len(sequence) == 32, "bounded_exact_probe_inputs")
    return sequence * 8, pins


def _dispatch(observer, r9, sites):
    """Instantiate the unchanged pinned R9 dispatch code for mechanism tests."""
    from collections import Counter
    values = dict(original=observer.original_dumps, encoder=observer.encoder_type,
                  c_encoder=observer.c_encoder, memo=observer.memo,
                  owner=(observer.pid, observer.thread), calls=Counter(), sites=sites, dispatch=None)
    cells = tuple((lambda value: lambda: value)(values[name]).__closure__[0]
                  for name in observer.dispatch_code.co_freevars)
    function = types.FunctionType(observer.dispatch_code, r9.__dict__, "dispatch", None, cells)
    cells[observer.dispatch_code.co_freevars.index("dispatch")].cell_contents = function
    return function


def _outcome(fn, *args):
    try:
        return ("return", fn(*args))
    except BaseException as exc:
        return ("raise", type(exc).__name__, str(exc))


def selftest(root, fixture_directory):
    """Deterministic semantics/guards; not a Native execution or cost adoption."""
    sequence, pins = _inputs(fixture_directory)
    r8, r6, r9 = _test_modules(root)
    original_class, original_key = r8.Shared, r6.fast_key
    original_methods = {name: getattr(original_class, name) for name in ("__init__", "encode", "report")}
    original_dumps, original_loads = json.dumps, json.loads
    baseline = original_class(r6, 128)
    expected = [baseline.encode(SITES[index % 3], value) for index, value in enumerate(sequence)]
    baseline_stats = baseline.report()
    snapshots = []
    observer = None

    def progress():
        report = observer.report()
        validate_report(report, observer.pid, observer.thread,
                        previous=snapshots[-1] if snapshots else None,
                        expected_observer_blob=blob(HERE.read_bytes()))
        snapshots.append(report)

    observer = SharedCostObserver(r8, r6, progress_callback=progress, progress_every=32).install()
    initial = observer.report()
    validate_report(initial, observer.pid)
    r8.json = r9.JsonView(original_dumps)
    memo = r8.Shared(r6, 128)
    actual = [memo.encode(SITES[index % 3], value) for index, value in enumerate(sequence)]
    need(actual == expected and memo.report() == baseline_stats, "exact_outputs_and_original_counters")
    ordinary = observer.report()
    validate_report(ordinary, observer.pid, previous=initial)
    need(len(snapshots) == len(sequence)//32 and ordinary["progress_calls"] == len(snapshots)
         and ordinary["progress_errors"] == 0, "report_from_progress_callback")
    # Fault inputs exercise refusal only; they are not replacement Native fixtures.
    faults = (float("nan"), {"x": {1, 2}}, {"x": object()})
    for value in faults:
        before = _outcome(original_class(r6, 128).encode, SITES[0], value)
        after = _outcome(memo.encode, SITES[0], value)
        need(before == after and before[0] == "raise", "original_exception_equivalence")
    # The actual original code and the actual codec seal route exercise the
    # R9 JsonView -> dispatcher -> Shared -> original-encoder contract.
    codec_path = Path(root).resolve()/"research/minimal_core/r23/memory_image.py"
    codec = _load(codec_path, "558ea0c5707d87ec90b36b8e6944f6f909f1cfce", "r66r17r6_cost_codec")
    dispatch = _dispatch(observer, r9, {str(codec_path): SITES[0]})
    try:
        json.dumps = dispatch
        need(codec.seal(sequence[0]) == original_dumps(sequence[0], **KW).encode(),
             "pinned_R9_dispatch_exact")
        validate_report(observer.report(), observer.pid)
    finally:
        json.dumps = original_dumps
    before_key = observer.report()["metrics"]["fast_key_outside_shared"]["calls"]
    need(r6.fast_key(sequence[1]) == original_key(sequence[1]), "outside_fast_key_exact")
    after_key = observer.report()["metrics"]["fast_key_outside_shared"]["calls"]
    need(after_key == before_key+1, "outside_fast_key_count")
    foreign = []
    thread = threading.Thread(target=lambda: foreign.append(r6.fast_key(sequence[1]) == original_key(sequence[1])))
    thread.start(); thread.join()
    need(foreign == [True] and observer.report()["metrics"]["fast_key_outside_shared"]["calls"] == after_key,
         "foreign_thread_unobserved_original")
    if hasattr(os, "fork"):
        child = os.fork()
        if child == 0:
            ok = r6.fast_key(sequence[1]) == original_key(sequence[1])
            try:
                observer.report()
            except ValueError:
                pass
            else:
                ok = False
            os._exit(0 if ok else 1)
        _, status = os.waitpid(child, 0)
        need(os.waitstatus_to_exitcode(status) == 0, "foreign_PID_no_report_or_counter_transfer")
    live = observer.report()
    validate_report(live, observer.pid, previous=ordinary)
    memo.cache.clear()
    cleared = observer.report()
    validate_report(cleared, observer.pid, previous=live)
    need(cleared["original_shared_stats"]["entries"] == 0, "original_cacheclear_allowed")
    final = observer.close()
    validate_report(final, observer.pid, previous=cleared)
    need(r8.Shared is original_class and r6.fast_key is original_key
         and all(getattr(original_class, name) is fn for name, fn in original_methods.items())
         and json.dumps is original_dumps and json.loads is original_loads,
         "all_original_identities_restored")
    rejected = []
    mutations = {
        "foreign_pid": lambda x: x.update(pid=x["pid"]+1),
        "source_pin": lambda x: x["source_pins"].update(R8="0"*40),
        "source_SHA256": lambda x: x["source_bindings"]["R8"].update(sha256="0"*64),
        "observer_pin": lambda x: x.update(observer_blob="0"*40),
        "guard_failure": lambda x: x.update(guard_checks_passed=False),
        "negative_CPU": lambda x: x["metrics"][SLOTS[0]].update(cpu_ns=-1),
        "unknown_slot": lambda x: x["metrics"].update(unknown=dict(calls=0, errors=0, cpu_ns=0)),
        "site_count": lambda x: x["sites"][SITES[0]].update(calls=x["sites"][SITES[0]]["calls"]+1),
        "exclusive_claim": lambda x: x.update(subtraction_is_exclusive_original_CPU=True),
        "callback_failure": lambda x: x.update(progress_errors=1),
        "new_cache": lambda x: x.update(new_result_cache_entries=1),
        "percall_IO": lambda x: x.update(per_call_IO=True),
        "original_count": lambda x: x["original_shared_stats"].update(misses=x["original_shared_stats"]["misses"]+1),
    }
    for label, mutate in mutations.items():
        changed = copy.deepcopy(final); mutate(changed)
        try:
            validate_report(changed, observer.pid, observer.thread,
                            expected_observer_blob=observer.observer_blob)
        except (ValueError, KeyError, TypeError):
            rejected.append(label)
        else:
            raise ValueError("observer_mutation_accepted:"+label)
    try:
        validate_report(initial, observer.pid, previous=final)
    except ValueError:
        rejected.append("counter_rollback")
    else:
        raise ValueError("observer_counter_rollback_accepted")
    r8a, r6a, r9a = _test_modules(root)
    original = r6a.fast_key
    r6a.fast_key = lambda value: b"changed"
    try:
        SharedCostObserver(r8a, r6a)
    except ValueError:
        rejected.append("changed_original_function")
    else:
        raise ValueError("changed_key_accepted")
    finally:
        r6a.fast_key = original
    sentinel = RuntimeError("observer_callback_test")
    def broken_progress():
        raise sentinel
    broken = SharedCostObserver(r8a, r6a, progress_callback=broken_progress, progress_every=1).install()
    r8a.json = r9a.JsonView(json.dumps)
    broken_memo = r8a.Shared(r6a, 128)
    need(broken_memo.encode(SITES[0], sequence[0]) == expected[0], "callback_failure_does_not_replace_result")
    failure = broken.report()
    need(failure["progress_errors"] == 1 and "progress_callback_failed" in failure["obstructions"],
         "callback_failure_retained")
    try:
        validate_report(failure, broken.pid)
    except ValueError:
        rejected.append("real_callback_failure")
    else:
        raise ValueError("observer_callback_failure_accepted")
    broken.close()
    return dict(schema="r66-r17-r6-Wrapper-cost-selftest-v1", status="PASS",
        exact_R23_inputs=pins, probe_calls=len(sequence), original_shared_stats=baseline_stats,
        original_outputs_exact=True, original_errors_exact=len(faults),
        original_Shared_class_unchanged=True, original_JSON_globals_unchanged=True,
        pinned_R9_dispatch_code_tested=True, original_cache_clear_tested=True,
        progress_snapshots=len(snapshots), progress_error_does_not_replace_original=True,
        foreign_thread_original_only=True, foreign_PID_original_only=hasattr(os, "fork"),
        rejected_mutations=rejected, counters_monotonic=True,
        native_executed=False, original_native_oracle_executed=False,
        fault_inputs_are_not_Native_fixture_replacements=True,
        timing_values_deliberately_not_semantic_output=True,
        source_pins=SOURCE_PINS, observer_blob=blob(HERE.read_bytes()),
        performance_certified=False, authority=False, execution_permission=False)


def cost_probe(root, fixture_directory):
    """Small actual-input cost trial; observer cost is not a speedup candidate."""
    sequence, pins = _inputs(fixture_directory)
    expected = [json.dumps(value, **KW) for value in sequence]
    measurements = {"original": [], "observed": []}
    for trial in range(3):
        for name in (("original", "observed") if trial%2 == 0 else ("observed", "original")):
            r8, r6, r9 = _test_modules(root)
            observer = SharedCostObserver(r8, r6).install() if name == "observed" else None
            r8.json = r9.JsonView(json.dumps)
            start = time.process_time_ns()
            memo = r8.Shared(r6, 128)
            values = [memo.encode(SITES[index%3], value) for index,value in enumerate(sequence)]
            elapsed = time.process_time_ns()-start
            stats = memo.report()
            report = observer.report() if observer else None
            need(values == expected, "probe_exact_results")
            if observer:
                validate_report(report, observer.pid)
                observer.close()
            measurements[name].append(dict(cpu_ns=elapsed, exact_results=len(values),
                                            original_stats=stats, observer=report))
    need(all(row["original_stats"] == measurements["original"][0]["original_stats"]
             for rows in measurements.values() for row in rows), "probe_original_counters_equal")
    medians = {name: int(statistics.median(row["cpu_ns"] for row in rows))
               for name,rows in measurements.items()}
    return dict(schema="r66-r17-r6-Wrapper-cost-probe-v1", mode="optimized" if sys.flags.optimize else "normal",
        exact_R23_inputs=pins, source_pins=SOURCE_PINS, original_input_values=True,
        events=len(sequence), repeats=3, timings=measurements, median_cpu_ns=medians,
        observed_minus_original_median_cpu_ns=medians["observed"]-medians["original"],
        schedule_is_bounded_mechanism_probe_not_observed_Native_chronology=True,
        timing_includes_observed_call_wrappers=True,
        setup_source_validation_and_report_cost_in_probe_cpu=False,
        whole_native_outer_envelope_must_include_all_observer_cost=True,
        causal_observer_overhead_certified=False, performance_adoption=False,
        original_native_oracle_executed=False, authority=False, execution_permission=False)


if __name__ == "__main__":
    need(len(sys.argv) == 4 and sys.argv[1] in ("selftest", "probe"), "CLI")
    function = selftest if sys.argv[1] == "selftest" else cost_probe
    print(json.dumps(function(Path(sys.argv[2]), Path(sys.argv[3])), **KW))
