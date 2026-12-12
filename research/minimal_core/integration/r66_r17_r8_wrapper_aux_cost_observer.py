"""R66 R17 R8: bounded observation of existing Wrapper parse/restore memos.

The pinned R15/R10 implementations remain the computation and cache policy.
Only a parse instance method and an R10 module-local constructor are wrapped.
No JSON/pickle global or original class method is changed.  Two scalar timer
slots retain no arguments, results, keys or per-call records.  Sparse reports
may be requested inside a memo call; unfinished intervals remain explicit.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import pickle
import sys
import threading
import time
import types

HERE = Path(__file__).resolve()
R15_BLOB = "5fcbecba09bdc4c777ce155e0117c4acd2a4559a"
R10_BLOB = "70f8937d069d157c716ca61b987e2ba46099f273"
R9_BLOB = "4fdd3f143792d888e8890eb8bfdddd77e3a97079"
SOURCE_PINS = {"R15": R15_BLOB, "R10": R10_BLOB, "R9": R9_BLOB}
SOURCE_META = {
    "R15": (117209, "a3275a9985942bd71a2f65dea51b5d9c319a90fd281463ae113b10658693165a"),
    "R10": (22634, "281a7fb9bfb7630e74b2de7229cec6348a69dcf5dffaff474039277225a86016"),
    "R9": (66004, "248f70c8af1bd5fdd38f3cf4c7eec27273bb7477282788b90cb2a71a62fe0013"),
}
MEMORY_PINS = {
    "research/minimal_core/memoryos/distill_history.py": "92e5a0c41d56f3ebe910813ec6c2b3575ba1cb17",
    "research/minimal_core/memoryos/inputs.py": "aca97f457aeccb2146d19eecbfed83e73f67b1d2",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
}
MEMORY_META = {
    "research/minimal_core/memoryos/distill_history.py": (4497, "3da4cc3e4983a68d94e417c9395ca25ca9d78ac46717a68ff3141dffe322500c"),
    "research/minimal_core/memoryos/inputs.py": (1772, "d45158dcdc83261aa7507102d5fbd1163d1e0bd36757d5a38e6a41a51f3c97ae"),
    "research/minimal_core/r23/memory_image.py": (4090, "adaa7be971e5f6568350376b95be32b37a3c25be63ed7743090633a5f059c3e5"),
}
SLOTS = ("parse_memo", "restore_memo")
PARSE_METHODS = ("__init__", "bind_dispatch", "active", "_original", "_bypass",
                 "_remove", "parse", "report", "clear")
RESTORE_METHODS = ("__init__", "active", "__call__", "report")
LIMIT = (1 << 63) - 1
MAX_DEPTH = 16
FALSE_FLAGS = ("per_call_IO", "JSON_globals_replaced_by_observer",
    "pickle_globals_replaced_by_observer", "original_classes_modified",
    "original_memo_reports_modified", "current_reads_skipped",
    "qualification_results_cached", "performance_certified", "authority",
    "execution_permission", "production_activation", "exclusive_original_CPU",
    "Shared_observer_overlap_subtracted", "all_Wrapper_CPU_attributed")
TIMING_SCOPE = ("process CPU while the captured original memo callable executes; "
    "completed intervals only; self subtracts directly nested auxiliary intervals; "
    "Shared overlap and uninstrumented callees remain inside these intervals")


def need(ok, why):
    if not ok:
        raise ValueError("r66r17r8_wrapper_aux:" + why)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def _source(path, pin):
    path = Path(path)
    need(path.is_absolute() and path.resolve() == path and path.is_file()
         and not path.is_symlink() and path.stat().st_size <= 1024 * 1024,
         "source_path")
    data = path.read_bytes()
    need(blob(data) == pin, "source_blob:" + path.name)
    return dict(path=str(path), blob=pin, bytes=len(data),
                sha256=hashlib.sha256(data).hexdigest()), data


def _codes(code):
    yield code
    for value in code.co_consts:
        if type(value) is types.CodeType:
            yield from _codes(value)


def _compiled(data, path):
    return {code.co_qualname: code for code in _codes(
        compile(data, str(path), "exec", dont_inherit=True, optimize=sys.flags.optimize))}


def _stamp(fn, code, namespace):
    need(type(fn) is types.FunctionType and fn.__code__ == code
         and fn.__globals__ is namespace and fn.__closure__ is None, "original_function_code")
    keywords = fn.__kwdefaults__
    need(keywords is None or type(keywords) is dict and len(keywords) <= 16,
         "bounded_function_defaults")
    return (fn, fn.__code__, fn.__defaults__,
            None if keywords is None else tuple(keywords.items()), namespace)


def _unchanged(stamp):
    fn, code, defaults, keywords, namespace = stamp
    current = fn.__kwdefaults__
    return (fn.__code__ is code and fn.__defaults__ is defaults
            and fn.__globals__ is namespace and fn.__closure__ is None
            and (current is None if keywords is None else
                 type(current) is dict and len(current) == len(keywords)
                 and all(key in current and current[key] is value for key, value in keywords)))


class _RestoreProxy:
    """Preserve the R10 worker's object identity and delegate its attributes."""
    __slots__ = ("_observer", "_memo")

    def __init__(self, observer, memo):
        self._observer, self._memo = observer, memo

    def __call__(self, *args, **kwargs):
        observer = self._observer
        if not observer._owner() or observer.closed:
            return self._memo(*args, **kwargs)
        return observer._timed(1, self._memo, *args, **kwargs)

    def __getattr__(self, name):
        return getattr(self._memo, name)


class WrapperAuxCostObserver:
    """Observe the existing admitted memos; create no new result cache."""
    def __init__(self, r15_module, r10_module, *, parse_memo=None, parse_enabled=False):
        self.pid, self.thread = os.getpid(), threading.get_ident()
        self.clock = time.process_time_ns
        self.started_cpu_ns = self.clock()
        need(type(parse_enabled) is bool and (parse_memo is not None) == parse_enabled,
             "parse_choice")
        self.r15, self.r10 = r15_module, r10_module
        self.parse_enabled, self.parse_memo = parse_enabled, parse_memo
        self.parse_class, self.restore_class = self.r15.PureJsonParseMemo, self.r10.RestoreMemo
        self.parse_methods = {name: getattr(self.parse_class, name) for name in PARSE_METHODS}
        self.restore_methods = {name: getattr(self.restore_class, name) for name in RESTORE_METHODS}
        self.original_loads, self.original_dumps = json.loads, json.dumps
        self.json_encoder, self.c_encoder = json.JSONEncoder, json.encoder.c_make_encoder
        self.pickle_loads, self.pickle_dumps, self.pickler = pickle.loads, pickle.dumps, pickle.Pickler
        need(self.original_loads is self.r15._STDLIB_LOADS
             and self.pickler is self.r15._PICKLER
             and self.pickle_loads is self.r15._PICKLE_LOADS,
             "before_original_dispatch")
        self.expected_dispatch = parse_memo.expected_dispatch if parse_enabled else self.original_loads
        self.parse_original = parse_memo.parse if parse_enabled else None
        if parse_enabled:
            need(type(parse_memo) is self.parse_class and "parse" not in vars(parse_memo)
                 and parse_memo.owner == (self.pid, self.thread) and parse_memo.calls == 0
                 and parse_memo.original is self.original_loads and parse_memo.default_contract
                 and callable(self.expected_dispatch), "original_parse_instance")
            self.parse_budget = (parse_memo.cap_bytes, parse_memo.max_entries,
                                 parse_memo.minimum, parse_memo.recheck_every)
        else:
            self.parse_budget = None
        self.source_bindings, self.memory_source_bindings = {}, {}
        codes = {}
        for name, module, pin in (("R15", self.r15, R15_BLOB), ("R10", self.r10, R10_BLOB)):
            binding, data = _source(Path(module.__file__).resolve(), pin)
            self.source_bindings[name] = binding
            codes[name] = _compiled(data, binding["path"])
        binding, data = _source(HERE.with_name("r66_r9_selected_overlap_native.py"), R9_BLOB)
        self.source_bindings["R9"] = binding
        self.r9_dispatch_code = _compiled(data, binding["path"])["seal_worker.<locals>.dispatch"]
        need(type(self.parse_class) is type and self.parse_class.__bases__ == (object,)
             and type(self.restore_class) is type and self.restore_class.__bases__ == (object,),
             "original_classes")
        self.stamps = [_stamp(fn, codes["R15"]["PureJsonParseMemo." + name], self.r15.__dict__)
                       for name, fn in self.parse_methods.items()]
        self.stamps.extend(_stamp(fn, codes["R10"]["RestoreMemo." + name], self.r10.__dict__)
                           for name, fn in self.restore_methods.items())
        need(self.parse_methods["__init__"].__kwdefaults__ == dict(
             cap_bytes=8*1024*1024, max_entries=32, min_input_bytes=256, recheck_every=128),
             "original_parse_defaults")
        need(all(fn.__defaults__ is None for fn in self.parse_methods.values())
             and all(fn.__defaults__ is fn.__kwdefaults__ is None for fn in self.restore_methods.values())
             and all(fn.__kwdefaults__ is None for name, fn in self.parse_methods.items() if name != "__init__"),
             "original_method_defaults")
        self.restore_budget = (self.r10.RESTORE_CAP, self.r10.RESTORE_ENTRIES)
        need(self.restore_budget == (8*1024*1024, 16) and self.r10.PINS == MEMORY_PINS,
             "original_restore_contract")
        self.memory_stamps = []
        self.restore_memo = self.restore_proxy = self.memory = None
        self.restore_original = self.restore_globals = None
        self.parse_hook = self.factory = None
        # calls, returned, errors, inclusive, directly nested, self.
        self.rows = [[0] * 6 for _ in SLOTS]
        self.stack = []  # at most MAX_DEPTH pairs: slot, completed child interval
        self.max_depth_seen = 0
        self.completed_outer_cpu_ns = 0
        self.obstructions = set()
        self.constructor_calls = self.constructor_errors = 0
        self.report_calls = self.report_cpu_ns = 0
        self.setup_cpu_ns = None
        self.installed = self.closed = False
        own = HERE.read_bytes()
        self.observer_blob, self.observer_sha256 = blob(own), hashlib.sha256(own).hexdigest()

    def _owner(self):
        return os.getpid() == self.pid and threading.get_ident() == self.thread

    def _obstruct(self, name):
        if len(self.obstructions) < 16:
            self.obstructions.add(name)

    def _timed(self, index, fn, *args, **kwargs):
        if len(self.stack) >= MAX_DEPTH:
            self._obstruct("nested_depth_exceeded_unobserved")
            return fn(*args, **kwargs)
        row = self.rows[index]
        row[0] += 1
        frame = [index, 0]
        self.stack.append(frame)
        self.max_depth_seen = max(self.max_depth_seen, len(self.stack))
        start = self.clock()
        try:
            result = fn(*args, **kwargs)
        except BaseException:
            row[2] += 1
            raise
        else:
            row[1] += 1
            return result
        finally:
            elapsed = self.clock() - start
            row[3] += elapsed
            row[4] += frame[1]
            row[5] += elapsed - frame[1]
            self.stack.pop()
            if self.stack:
                self.stack[-1][1] += elapsed
            else:
                self.completed_outer_cpu_ns += elapsed

    def _attach_restore(self, memo):
        need(type(memo) is self.restore_class and memo.owner == (self.pid, self.thread)
             and memo.calls == 0, "original_restore_instance")
        memory = memo.m
        path = Path(memory.__file__).resolve()
        need(path.parts[-4:] == ("research", "minimal_core", "memoryos", "distill_history.py"),
             "memory_path")
        root = path.parents[3]
        codes = {}
        for name, pin in MEMORY_PINS.items():
            binding, data = _source(root / name, pin)
            self.memory_source_bindings[name] = binding
            codes[name] = _compiled(data, binding["path"])
        distill = "research/minimal_core/memoryos/distill_history.py"
        inputs = "research/minimal_core/memoryos/inputs.py"
        need(Path(memory.mi.__file__).resolve() == root / "research/minimal_core/r23/memory_image.py",
             "memory_codec_path")
        stamps = [_stamp(getattr(memory, name), codes[distill][name], memory.__dict__)
                  for name in ("restore", "raw", "walk", "at")]
        for name in ("h", "need"):
            function = getattr(memory, name)
            need(Path(function.__code__.co_filename).resolve() == root / inputs, "inputs_function_path")
            stamps.append(_stamp(function, codes[inputs][name], function.__globals__))
        need(memo.original is memory.restore and memo.loads is json.loads and memo.dumps is json.dumps
             and memo.encoder is self.json_encoder and memory.json is json,
             "restore_original_bindings")
        self.memory_stamps, self.memory = stamps, memory
        self.restore_original = memory.restore
        self.restore_globals = (memo.loads, memo.dumps, memo.encoder, memo.marker, tuple(memo.guards))
        self.restore_memo = memo
        self.restore_proxy = _RestoreProxy(self, memo)
        return self.restore_proxy

    def install(self):
        need(self._owner() and not self.installed and not self.closed
             and self.r10.RestoreMemo is self.restore_class, "install_scope")
        observer = self

        def parse(*args, **kwargs):
            if not observer._owner() or observer.closed:
                return observer.parse_original(*args, **kwargs)
            return observer._timed(0, observer.parse_original, *args, **kwargs)

        def factory(*args, **kwargs):
            if not observer._owner() or observer.closed:
                return observer.restore_class(*args, **kwargs)
            observer.constructor_calls += 1
            try:
                memo = observer.restore_class(*args, **kwargs)
            except BaseException:
                observer.constructor_errors += 1
                raise
            if observer.restore_memo is not None:
                observer._obstruct("additional_restore_instance_unobserved")
                return memo
            try:
                return observer._attach_restore(memo)
            except Exception:
                observer._obstruct("restore_attachment_refused")
                return memo

        self.parse_hook, self.factory = parse, factory
        self.hook_codes = (parse.__code__, factory.__code__, _RestoreProxy.__call__.__code__)
        if self.parse_enabled:
            need("parse" not in vars(self.parse_memo), "parse_instance_slot")
            self.parse_memo.parse = parse
        self.r10.RestoreMemo = factory
        self.installed = True
        self.setup_cpu_ns = self.clock() - self.started_cpu_ns
        return self

    def _dumps_ok(self, value):
        if value is self.original_dumps:
            return True
        if type(value) is not types.FunctionType or value.__code__ != self.r9_dispatch_code or value.__closure__ is None:
            return False
        cells = dict(zip(value.__code__.co_freevars, (cell.cell_contents for cell in value.__closure__)))
        return (cells.get("original") is self.original_dumps and cells.get("dispatch") is value
                and cells.get("owner") == (self.pid, self.thread)
                and cells.get("encoder") is self.json_encoder and cells.get("c_encoder") is self.c_encoder)

    def _guard(self):
        need(self.r15.PureJsonParseMemo is self.parse_class
             and self.r10.RestoreMemo is (self.restore_class if self.closed else self.factory)
             and all(getattr(self.parse_class, name) is fn for name, fn in self.parse_methods.items())
             and all(getattr(self.restore_class, name) is fn for name, fn in self.restore_methods.items())
             and all(_unchanged(stamp) for stamp in self.stamps + self.memory_stamps),
             "original_functions_preserved")
        need((self.parse_hook.__code__, self.factory.__code__, _RestoreProxy.__call__.__code__) == self.hook_codes
             and self.r15.json is self.r10.json is json and self.r15.pickle is self.r10.pickle is pickle
             and json.loads in (self.original_loads, self.expected_dispatch)
             and self._dumps_ok(json.dumps)
             and json.JSONEncoder is self.json_encoder and json.encoder.c_make_encoder is self.c_encoder
             and pickle.loads is self.pickle_loads and pickle.dumps is self.pickle_dumps
             and pickle.Pickler is self.pickler, "original_global_contract")
        need((self.r10.RESTORE_CAP, self.r10.RESTORE_ENTRIES) == self.restore_budget
             and self.r10.PINS == MEMORY_PINS, "restore_budget_contract")
        if self.parse_enabled:
            memo = self.parse_memo
            need(type(memo) is self.parse_class and memo.owner == (self.pid, self.thread)
                 and memo.original is self.original_loads and memo.expected_dispatch is self.expected_dispatch
                 and (memo.cap_bytes, memo.max_entries, memo.minimum, memo.recheck_every) == self.parse_budget,
                 "parse_instance_contract")
            need(("parse" not in vars(memo)) if self.closed else memo.parse is self.parse_hook,
                 "parse_hook_identity")
            need(all(self.r15._parse_function_unchanged(fn, stamp) for fn, stamp in memo.function_stamps),
                 "original_JSON_function_stamps")
        if self.restore_memo is not None:
            memo = self.restore_memo
            loads, dumps, encoder, marker, guards = self.restore_globals
            need(type(memo) is self.restore_class and memo.owner == (self.pid, self.thread)
                 and memo.m is self.memory and memo.original is self.restore_original
                 and memo.loads is loads and memo.dumps is dumps and memo.encoder is encoder
                 and memo.marker == marker and self.memory.mi.MARK == marker
                 and all(getattr(self.memory, name) is value for name, value in guards)
                 and all(name0 == name1 and value0 is value1 for (name0, value0), (name1, value1)
                         in zip(memo.guards, guards, strict=True))
                 and self.memory.restore in (self.restore_proxy, self.restore_original)
                 and self._dumps_ok(dumps), "restore_instance_contract")
        for binding in list(self.source_bindings.values()) + list(self.memory_source_bindings.values()):
            current, _ = _source(Path(binding["path"]), binding["blob"])
            need(current == binding, "source_bytes_preserved")
        own = HERE.read_bytes()
        need(blob(own) == self.observer_blob and hashlib.sha256(own).hexdigest() == self.observer_sha256,
             "observer_source_preserved")

    def _original_scalars(self, memo, parse):
        if memo is None:
            return None
        result = {key: getattr(memo, key) for key in ("calls", "hits", "misses", "bypasses", "evictions")}
        result.update(entries=len(memo.cache), accounted_cache_bytes=memo.bytes,
                      peak_accounted_cache_bytes=memo.peak, original_rechecks=memo.rechecks)
        if parse:
            result.update(failures=memo.failures, guard_bypasses=memo.guard_bypasses,
                          small_or_large_bypasses=memo.small_or_large_bypasses)
        return result

    def report(self):
        need(self._owner() and self.installed, "report_owner")
        start = self.clock()
        try:
            self._guard()
            guarded = True
        except Exception:
            guarded = False
            self._obstruct("source_or_runtime_guard_failed")
        metrics = {}
        for index, (name, row) in enumerate(zip(SLOTS, self.rows)):
            enabled = self.parse_enabled if index == 0 else True
            metrics[name] = dict(enabled=enabled,
                status="DISABLED_NO_CHANGE" if not enabled else
                       "OBSERVED_CALLS" if row[0] else "NO_CALLS_IN_OBSERVED_PREFIX",
                calls=row[0], returned=row[1], errors=row[2], pending=row[0]-row[1]-row[2],
                inclusive_cpu_ns=row[3] if enabled else None,
                nested_cpu_ns=row[4] if enabled else None,
                self_cpu_ns=row[5] if enabled else None)
        pending = len(self.stack)
        result = dict(schema="r66-r17-r8-Wrapper-aux-cost-v1", pid=self.pid, thread=self.thread,
            mode="optimized" if sys.flags.optimize else "normal", installed=self.installed,
            closed=self.closed, parse_enabled=self.parse_enabled, parse_memo_count=int(self.parse_enabled),
            restore_instances_observed=int(self.restore_memo is not None),
            constructor_calls=self.constructor_calls, constructor_errors=self.constructor_errors,
            source_pins=dict(SOURCE_PINS), memory_source_pins=dict(MEMORY_PINS),
            source_bindings=copy.deepcopy(self.source_bindings),
            memory_source_bindings=copy.deepcopy(self.memory_source_bindings),
            observer_blob=self.observer_blob, observer_sha256=self.observer_sha256,
            guard_checks_passed=guarded, obstructions=sorted(self.obstructions),
            metrics=metrics, pending_calls=pending, max_depth_seen=self.max_depth_seen,
            max_depth_limit=MAX_DEPTH, pending_CPU_status="NOT_YET_COMPLETED" if pending else "NO_PENDING_CALLS",
            pending_nested_completed_cpu_ns=sum(frame[1] for frame in self.stack),
            completed_outer_cpu_ns=self.completed_outer_cpu_ns,
            completed_self_union_cpu_ns=sum(row[5] for row in self.rows),
            original_parse_scalars=self._original_scalars(self.parse_memo, True),
            original_restore_scalars=self._original_scalars(self.restore_memo, False),
            parse_budget=None if self.parse_budget is None else list(self.parse_budget),
            restore_budget=list(self.restore_budget), setup_cpu_ns=self.setup_cpu_ns,
            timer_scope=TIMING_SCOPE, pending_intervals_included=False,
            self_includes_uninstrumented_callees_and_observer_overhead=True,
            Shared_overlap_status="NO_CROSS_OBSERVER_SUBTRACTION_DO_NOT_ADD",
            dispatch_outside_memos_cpu_ns=None, direct_parser_copy_cpu_ns=None,
            unassigned_Wrapper_cpu_ns=None,
            unmeasured_components_status="NO_DATA_NOT_ATTRIBUTED",
            report_CPU_can_overlap_in_flight_memo=True,
            other_observer_overhead_cpu_ns=None,
            other_observer_overhead_status="INCLUDED_IN_OUTER_ENVELOPE_NOT_SEPARATELY_IDENTIFIED",
            foreign_PID_thread_calls="ORIGINAL_CALLABLE_ONLY_NOT_COUNTED",
            data_storage="two fixed scalar slots, bounded depth; no inputs, outputs, keys or per-call records",
            new_result_cache_entries=0, new_result_cache_bytes=0,
            **{name: False for name in FALSE_FLAGS})
        self.report_calls += 1
        self.report_cpu_ns += self.clock() - start
        result.update(report_calls=self.report_calls, report_cpu_ns=self.report_cpu_ns,
                      process_cpu_since_install_ns=self.clock()-self.started_cpu_ns)
        return result

    def close(self):
        need(self._owner() and self.installed and not self.stack, "close_owner_and_boundary")
        if not self.closed:
            if self.r10.RestoreMemo is self.factory:
                self.r10.RestoreMemo = self.restore_class
            else:
                self._obstruct("factory_identity_changed")
            if self.parse_enabled:
                if vars(self.parse_memo).get("parse") is self.parse_hook:
                    del vars(self.parse_memo)["parse"]
                else:
                    self._obstruct("parse_hook_identity_changed")
            self.closed = True
        return self.report()


def _binding_check(bindings, pins, meta):
    need(type(bindings) is dict and set(bindings) == set(pins), "source_domain")
    for name, pin in pins.items():
        item = bindings[name]
        path = item["path"]
        need(type(path) is str and Path(path).is_absolute() and ".." not in Path(path).parts
             and item["blob"] == pin and (item["bytes"], item["sha256"]) == meta[name],
             "source_binding:"+name)


def validate_report(report, expected_pid, expected_thread=None, previous=None,
                    expected_observer_blob=None):
    """Pure saved-record audit. Caller supplies boot/context and terminal gates."""
    need(type(report) is dict and report["schema"] == "r66-r17-r8-Wrapper-aux-cost-v1"
         and type(expected_pid) is int and report["pid"] == expected_pid
         and type(report["thread"]) is int and report["thread"] > 0
         and (expected_thread is None or report["thread"] == expected_thread)
         and report["mode"] in ("normal", "optimized"), "report_identity")
    need(report["source_pins"] == SOURCE_PINS and report["memory_source_pins"] == MEMORY_PINS
         and (expected_observer_blob is None or report["observer_blob"] == expected_observer_blob),
         "report_pins")
    _binding_check(report["source_bindings"], SOURCE_PINS, SOURCE_META)
    need(report["installed"] is report["guard_checks_passed"] is True
         and type(report["closed"]) is bool and report["obstructions"] == []
         and type(report["parse_enabled"]) is bool
         and report["parse_memo_count"] == int(report["parse_enabled"])
         and report["restore_instances_observed"] in (0, 1)
         and report["constructor_calls"] == report["restore_instances_observed"]
         and report["constructor_errors"] == 0, "report_observer_scope")
    if report["restore_instances_observed"]:
        _binding_check(report["memory_source_bindings"], MEMORY_PINS, MEMORY_META)
    else:
        need(report["memory_source_bindings"] == {} and report["original_restore_scalars"] is None,
             "restore_not_instantiated")
    need(set(report["metrics"]) == set(SLOTS), "metric_domain")
    fields = {"enabled", "status", "calls", "returned", "errors", "pending",
              "inclusive_cpu_ns", "nested_cpu_ns", "self_cpu_ns"}
    for index, name in enumerate(SLOTS):
        row = report["metrics"][name]
        enabled = report["parse_enabled"] if index == 0 else True
        need(set(row) == fields and row["enabled"] is enabled
             and all(type(row[key]) is int and 0 <= row[key] <= LIMIT
                     for key in ("calls", "returned", "errors", "pending"))
             and row["calls"] == row["returned"]+row["errors"]+row["pending"], "metric_counts")
        if enabled:
            need(all(type(row[key]) is int and 0 <= row[key] <= LIMIT
                     for key in ("inclusive_cpu_ns", "nested_cpu_ns", "self_cpu_ns"))
                 and row["inclusive_cpu_ns"] == row["nested_cpu_ns"] + row["self_cpu_ns"]
                 and row["status"] == ("OBSERVED_CALLS" if row["calls"] else "NO_CALLS_IN_OBSERVED_PREFIX")
                 and (row["returned"]+row["errors"] > 0 or row["inclusive_cpu_ns"] == 0),
                 "metric_cpu")
        else:
            need(row["status"] == "DISABLED_NO_CHANGE" and row["calls"] == 0
                 and row["inclusive_cpu_ns"] is row["nested_cpu_ns"] is row["self_cpu_ns"] is None,
                 "disabled_parse_NO_DATA")
    for key in ("pending_calls", "max_depth_seen", "pending_nested_completed_cpu_ns",
                "completed_outer_cpu_ns", "completed_self_union_cpu_ns", "setup_cpu_ns",
                "report_calls", "report_cpu_ns", "process_cpu_since_install_ns"):
        need(type(report[key]) is int and 0 <= report[key] <= LIMIT, "scalar_counter:"+key)
    pending = report["pending_calls"]
    need(pending == sum(row["pending"] for row in report["metrics"].values())
         and pending <= report["max_depth_seen"] <= report["max_depth_limit"] == MAX_DEPTH
         and report["completed_self_union_cpu_ns"] == sum(row["self_cpu_ns"] or 0 for row in report["metrics"].values())
         and report["completed_self_union_cpu_ns"] == report["completed_outer_cpu_ns"] + report["pending_nested_completed_cpu_ns"]
         and report["pending_CPU_status"] == ("NOT_YET_COMPLETED" if pending else "NO_PENDING_CALLS")
         and (pending > 0 or report["pending_nested_completed_cpu_ns"] == 0)
         and (not report["closed"] or pending == 0), "nested_union_scope")
    need(report["timer_scope"] == TIMING_SCOPE and report["pending_intervals_included"] is False
         and report["self_includes_uninstrumented_callees_and_observer_overhead"] is True
         and report["Shared_overlap_status"] == "NO_CROSS_OBSERVER_SUBTRACTION_DO_NOT_ADD"
         and report["dispatch_outside_memos_cpu_ns"] is report["direct_parser_copy_cpu_ns"] is report["unassigned_Wrapper_cpu_ns"] is None
         and report["unmeasured_components_status"] == "NO_DATA_NOT_ATTRIBUTED"
         and report["new_result_cache_entries"] == report["new_result_cache_bytes"] == 0
         and all(report[name] is False for name in FALSE_FLAGS), "observation_only")
    need(report["restore_budget"] == [8*1024*1024, 16], "restore_budget")
    if report["parse_enabled"]:
        budget = report["parse_budget"]
        need(type(budget) is list and len(budget) == 4 and budget[0] == 8*1024*1024
             and budget[1] in (8, 16, 32, 64) and type(budget[2]) is int
             and 0 <= budget[2] <= budget[0] and budget[3] == 128
             and type(report["original_parse_scalars"]) is dict, "parse_budget")
    else:
        need(report["parse_budget"] is report["original_parse_scalars"] is None, "parse_NO_CHANGE")
    for name, cap, entries in (("original_parse_scalars", 8*1024*1024, 64),
                              ("original_restore_scalars", 8*1024*1024, 16)):
        stats = report[name]
        if stats is not None:
            need(type(stats) is dict and all(type(value) is int and 0 <= value <= LIMIT for value in stats.values())
                 and stats["entries"] <= entries
                 and stats["accounted_cache_bytes"] <= stats["peak_accounted_cache_bytes"] <= cap,
                 "original_scalar_stats")
    if previous is not None:
        for key in ("pid", "thread", "mode", "source_pins", "memory_source_pins", "source_bindings",
                    "observer_blob", "observer_sha256", "parse_enabled", "parse_memo_count",
                    "parse_budget", "restore_budget", "setup_cpu_ns", "max_depth_limit"):
            need(report[key] == previous[key], "monotonic_identity:"+key)
        for name in SLOTS:
            for key in ("calls", "returned", "errors", "inclusive_cpu_ns", "nested_cpu_ns", "self_cpu_ns"):
                current, prior = report["metrics"][name][key], previous["metrics"][name][key]
                need(current is prior is None or type(current) is int and type(prior) is int and current >= prior,
                     "monotonic_metric:"+name+":"+key)
        for key in ("restore_instances_observed", "constructor_calls", "max_depth_seen", "completed_outer_cpu_ns",
                    "completed_self_union_cpu_ns", "report_calls", "report_cpu_ns", "process_cpu_since_install_ns"):
            need(report[key] >= previous[key], "monotonic_scalar:"+key)
        if previous["memory_source_bindings"]:
            need(report["memory_source_bindings"] == previous["memory_source_bindings"], "memory_source_stable")
        need(not previous["closed"] or report["closed"], "closed_lifecycle")
        for name in ("original_parse_scalars", "original_restore_scalars"):
            if previous[name] is not None:
                need(type(report[name]) is dict and all(report[name][key] >= value for key, value in previous[name].items()
                     if key not in ("entries", "accounted_cache_bytes")), "monotonic_original_scalar")
    return dict(status="PASS", pid=report["pid"], thread=report["thread"],
                parse_enabled=report["parse_enabled"], pending_calls=pending,
                completed_self_union_cpu_ns=report["completed_self_union_cpu_ns"],
                original_native_oracle_executed=False, performance_certified=False)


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


def _outcome(fn, *args):
    try:
        return ("return", pickle.dumps(fn(*args), protocol=5))
    except BaseException as exc:
        return ("raise", type(exc).__name__, str(exc))


def selftest(root, fixture_directory):
    """Exact R23 inputs and original distill route; not a Native certification."""
    root, fixture_directory = Path(root).resolve(), Path(fixture_directory).resolve()
    inputs, bindings = {}, {}
    for name, pin in INPUTS.items():
        path = fixture_directory/name
        need(path.is_file() and not path.is_symlink(), "original_input_file")
        data = path.read_bytes()
        need(hashlib.sha256(data).hexdigest() == pin, "original_R23_input:"+name)
        inputs[name] = data
        bindings[name] = dict(bytes=len(data), sha256=pin)
    r15 = _load(HERE.with_name("r66_r15_parse_slot_rebalance.py"), R15_BLOB, "r66r17r8_aux_test_R15")
    r10 = _load(HERE.with_name("r66_r10_exact_memory_restoration.py"), R10_BLOB, "r66r17r8_aux_test_R10")
    memory = r10.memory_at(root)
    memory_original = memory.restore
    # This is the original exact construction path, not a guessed fixture or
    # a claim to have obtained the distinct historical R21 capsule files.
    capsule, distillation = memory.distill(inputs["memory-image.json"], json.loads(inputs["root-inventory.json"]))
    args = (capsule, memory.h(capsule), INPUTS["memory-image.json"])
    expected = _outcome(memory_original, *args)
    original_loads, original_dumps = json.loads, json.dumps
    original_pickle = (pickle.loads, pickle.dumps, pickle.Pickler)
    original_class = r10.RestoreMemo
    site = "research/minimal_core/memoryos/distill_history.py"
    parse_memo = r15.PureJsonParseMemo(original_loads, sites=(site,), max_entries=16, min_input_bytes=4096)
    snapshots = []
    snapshot_requested = False
    observer = None

    def dispatch(value, *positional, **keywords):
        nonlocal snapshot_requested
        if not positional and not keywords:
            result = parse_memo.parse(site, value)
            if snapshot_requested:
                snapshot_requested = False
                snapshots.append(observer.report())
            return result
        return original_loads(value, *positional, **keywords)

    parse_memo.bind_dispatch(dispatch)
    observer = WrapperAuxCostObserver(r15, r10, parse_memo=parse_memo, parse_enabled=True)
    observer.install()
    initial = observer.report()
    validate_report(initial, os.getpid(), expected_observer_blob=observer.observer_blob)
    tests = {}
    try:
        json.loads = dispatch
        memo = r10.RestoreMemo(memory)
        need(type(memo) is _RestoreProxy and type(memo._memo) is original_class, "test_factory")
        memory.restore = memo
        snapshot_requested = True
        first = memo(*args)
        second = memo(*args)
        need(pickle.dumps(first, protocol=5) == pickle.dumps(second, protocol=5) == expected[1]
             and first is not second, "exact_fresh_results")
        first["roots"].clear()
        need(_outcome(memo, *args) == expected, "mutation_isolation")
        for _ in range(8):
            need(_outcome(memo, *args) == expected, "repeated_restore")
        for name, data in inputs.items():
            need(_outcome(parse_memo.parse, site, data) == _outcome(original_loads, data), "exact_parse:"+name)
            need(_outcome(parse_memo.parse, site, data) == _outcome(original_loads, data), "exact_parse_hit:"+name)
        bad = ((args[0]+b" ", args[1], args[2]), (args[0], "0"*64, args[2]), (args[0], args[1], "0"*64))
        for value in bad:
            # Compare outside the observer but through the same admitted JSON dispatcher.
            need(_outcome(memory_original, *value) == _outcome(memo, *value), "original_restore_errors")
        need(_outcome(parse_memo.parse, site, b"{") == _outcome(original_loads, b"{"), "original_parse_error")
        current = observer.report()
        validate_report(current, os.getpid(), previous=initial, expected_observer_blob=observer.observer_blob)
        need(snapshots and snapshots[0]["pending_calls"] == 1
             and snapshots[0]["metrics"]["restore_memo"]["pending"] == 1
             and snapshots[0]["pending_nested_completed_cpu_ns"] > 0, "in_flight_snapshot")
        validate_report(snapshots[0], os.getpid(), previous=initial)
        validate_report(current, os.getpid(), previous=snapshots[0])
        need(current["metrics"]["restore_memo"]["nested_cpu_ns"] > 0
             and current["completed_outer_cpu_ns"] == current["completed_self_union_cpu_ns"]
             and current["pending_calls"] == 0, "nested_completion")
        need(parse_memo.active() and memo.active() and memory.restore is memo,
             "original_identity_guards")
        tests.update(exact_original_inputs=True, original_distill_route=True,
            fresh_results_and_mutation_isolation=True, original_parse_restore_errors=True,
            original_active_guards_preserved=True, in_flight_completed_only_snapshot=True,
            nested_auxiliary_subtraction=True)
        before = copy.deepcopy(observer.rows)
        foreign_results = []
        def foreign():
            foreign_results.append(_outcome(memo, *args))
            foreign_results.append(_outcome(parse_memo.parse, site, inputs["memory-image.json"]))
        worker = threading.Thread(target=foreign)
        worker.start(); worker.join()
        need(observer.rows == before and foreign_results[0] == expected
             and foreign_results[1] == _outcome(original_loads, inputs["memory-image.json"]),
             "foreign_thread_original_only")
        tests["foreign_thread_original_only"] = True
        read_fd, write_fd = os.pipe()
        child_pid = os.fork()
        if child_pid == 0:
            os.close(read_fd)
            try:
                child_before = copy.deepcopy(observer.rows)
                ok = _outcome(memo, *args) == expected and observer.rows == child_before
                os.write(write_fd, b"1" if ok else b"0")
            except BaseException:
                os.write(write_fd, b"0")
            finally:
                os.close(write_fd)
                os._exit(0)
        os.close(write_fd)
        result = os.read(read_fd, 1); os.close(read_fd)
        _, status = os.waitpid(child_pid, 0)
        need(result == b"1" and status == 0 and observer.rows == before, "foreign_PID_original_only")
        tests["foreign_PID_original_only"] = True
        current = observer.report()
        validate_report(current, os.getpid(), previous=initial)
        # Reject damaged saved records without modifying original data or code.
        mutations = {
            "PID": lambda x: x.update(pid=x["pid"]+1),
            "source": lambda x: x["source_bindings"]["R10"].update(sha256="0"*64),
            "guard": lambda x: x.update(guard_checks_passed=False),
            "pending": lambda x: x.update(pending_calls=1),
            "nested": lambda x: x["metrics"]["restore_memo"].update(nested_cpu_ns=x["metrics"]["restore_memo"]["inclusive_cpu_ns"]+1),
            "union": lambda x: x.update(completed_self_union_cpu_ns=x["completed_self_union_cpu_ns"]+1),
            "cross_observer": lambda x: x.update(Shared_observer_overlap_subtracted=True),
            "new_cache": lambda x: x.update(new_result_cache_entries=1),
            "parse_choice": lambda x: x.update(parse_enabled=False),
            "counter_rewind": lambda x: x.update(report_cpu_ns=0),
        }
        refused = []
        for name, mutation in mutations.items():
            damaged = copy.deepcopy(current); mutation(damaged)
            try:
                validate_report(damaged, os.getpid(), previous=current, expected_observer_blob=observer.observer_blob)
            except (ValueError, KeyError, TypeError):
                refused.append(name)
            else:
                raise ValueError("unrefused_saved_record:"+name)
        tests["saved_record_negative_cases"] = sorted(refused)
        # Runtime mutations must invalidate observation, then are restored.
        original_call = original_class.__call__
        original_class.__call__ = lambda *a, **k: None
        try:
            damaged = observer.report()
            need(not damaged["guard_checks_passed"], "runtime_class_mutation_rejected")
        finally:
            original_class.__call__ = original_call
        tests["runtime_function_mutation_rejected"] = True
    finally:
        memory.restore = memory_original
        json.loads = original_loads
        memo.cache.clear() if observer.restore_memo is not None else None
        observer.close()
        parse_memo.clear()
    need(r10.RestoreMemo is original_class and "parse" not in vars(parse_memo)
         and json.loads is original_loads and json.dumps is original_dumps
         and (pickle.loads, pickle.dumps, pickle.Pickler) == original_pickle, "owned_hooks_restored")
    # NO_CHANGE uses the same existing R10 class, without any parser memo/hook.
    off = WrapperAuxCostObserver(r15, r10, parse_memo=None, parse_enabled=False).install()
    try:
        off_memo = r10.RestoreMemo(memory)
        memory.restore = off_memo
        need(_outcome(off_memo, *args) == expected and _outcome(off_memo, *args) == expected,
             "NO_CHANGE_original_restore")
        off_report = off.report()
        validate_report(off_report, os.getpid())
        need(off_report["metrics"]["parse_memo"]["inclusive_cpu_ns"] is None
             and off_report["parse_enabled"] is False and json.loads is original_loads,
             "NO_CHANGE_disabled_NO_DATA")
    finally:
        memory.restore = memory_original
        off_memo.cache.clear()
        closed = off.close()
        validate_report(closed, os.getpid(), previous=off_report)
    tests.update(owned_hooks_restored=True, NO_CHANGE_disabled_NO_DATA=True,
                 original_JSON_pickle_globals_retained=True, no_new_result_cache=True,
                 sparse_reports_only=True)
    return dict(schema="r66-r17-r8-Wrapper-aux-selftest-v1", status="PASS", inputs=bindings,
        source_pins=SOURCE_PINS, memory_source_pins=MEMORY_PINS,
        capsule=dict(bytes=len(capsule), sha256=memory.h(capsule),
                     original_image_sha256=args[2], selected=distillation["selected"]),
        tests=tests, actual_historical_R21_capsule_obtained=False,
        fixture_scope="exact R23 originals through original fixed distill construction",
        original_native_oracle_executed=False, performance_certified=False)


if __name__ == "__main__":
    need(len(sys.argv) == 4 and sys.argv[1] == "selftest", "usage:selftest ROOT FIXTURE_DIRECTORY")
    print(json.dumps(selftest(Path(sys.argv[2]), Path(sys.argv[3])), sort_keys=True, separators=(",", ":")))
