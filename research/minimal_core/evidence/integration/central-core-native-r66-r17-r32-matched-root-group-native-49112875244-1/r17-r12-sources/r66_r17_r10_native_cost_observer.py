"""R66 R17 R10: source-bound acceptance-only serialization with exact accounting.

All original replay, authentication and state-transition functions remain intact.
Only the fixed replay_rows acceptance seal call may use checked scalar encoding.
The NO_CHANGE arm keeps the original serializer. There is no result cache.
Timing filters retain only explicitly supplied immutable diagnostic input keys;
Native cycles supply no such keys. Saved reports are observed prefixes only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import builtins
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
import time
import types

HERE = Path(__file__).resolve()
ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
SCHEMA = "r66-r17-r10-native-cost-v1"
ACCEPTANCE_FILE = "r66_r17_r10_acceptance_serialization.py"
ACCEPTANCE_BLOB = "221528f7f25975945047eba0e6bf8cd0031310d8"
SERIALIZER_CHOICES = ("NO_CHANGE", "SCOPED_FLAT_CHECKED")
SERIALIZER_COUNTERS = ("target_calls", "fast_calls", "original_calls", "eligible_calls",
    "measured_calls", "dispatch_cpu_ns", "exceptions", "guard_bypass_calls", "checked_exception_calls")


def acceptance_module():
    path = HERE.parent / ACCEPTANCE_FILE
    _checked_bytes(path, ACCEPTANCE_BLOB)
    name = "r66_r17_r10_bound_acceptance"
    # Compile pinned bytes afresh. A mutated cached export is not a new baseline.
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    need(Path(module.__file__).resolve() == path, "acceptance_module_path")
    return module

MAX_COUNT = 2**63 - 1
MAX_DEPTH = 16
MAX_OBSTRUCTIONS = 32
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
MODULES = {
    "lifecycle_common": ("research/minimal_core/r22/lifecycle_common.py", "2724d61bf605936d6fed48715a5c9215791dc265"),
    "run_common": ("research/minimal_core/r22/run_common.py", "35a6230a7609af6a41a752a23166ef67fa2016f9"),
    "terminal_read": ("research/minimal_core/r34/terminal_read.py", "a98d3a45974c503e73422b000c701b77ae1f207c"),
    "typed_handoff_adapter": ("research/minimal_core/r3/typed_handoff_adapter.py", "2bb836f8c4970adc56c27d18b465452046af6093"),
    "memory_image": ("research/minimal_core/r23/memory_image.py", "558ea0c5707d87ec90b36b8e6944f6f909f1cfce"),
    "research.minimal_core.r23.memory_image": ("research/minimal_core/r23/memory_image.py", "558ea0c5707d87ec90b36b8e6944f6f909f1cfce"),
    "research.minimal_core.memoryos.lazy_history": ("research/minimal_core/memoryos/lazy_history.py", "a73a88d9d6f903c9b5265b49eaa284440d904eb0"),
    "research.minimal_core.memoryos.dependency_residency": ("research/minimal_core/memoryos/dependency_residency.py", "0e2eff6e6292e8ae0f19dc4cc8f067fdfae9c51a"),
    "runtime.kuuos_minimal_core_reassembly_v9_r20": ("runtime/kuuos_minimal_core_reassembly_v9_r20.py", "392206ff8913e4c0e98ab80d0e16b4bd101ce356"),
    "runtime.kuuos_minimal_core_reassembly_v9_r21_r8": ("runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py", "a32c9ab9499f9bbbc27be0d8d4660684386f5af1"),
}
SOURCE_PINS = {path: pin for path, pin in MODULES.values()}
TARGETS = {
    "replay_rows": ("lifecycle_common", "replay_rows", (None,)),
    "qualified_unpack": ("research.minimal_core.r23.memory_image", "unpack", None),
    "bare_affected": ("memory_image", "affected", None),
    "qualified_affected": ("research.minimal_core.r23.memory_image", "affected", None),
    "step": ("lifecycle_common", "step", (None,)),
    "authenticate": ("lifecycle_common", "authenticate", None),
    "seal": ("typed_handoff_adapter", "seal", None),
}
COUNTERS = ("calls", "original_calls", "completed_calls", "exception_calls", "measured_calls",
    "inclusive_cpu_ns", "self_cpu_ns", "nested_measured_cpu_ns", "foreign_thread_calls",
    "guard_bypass_calls", "depth_overflow_calls", "clock_bypass_calls")
SEAL_CONTEXTS = ("outside_replay", "replay_direct", "replay_step", "replay_authenticate")
CONTEXT_COUNTERS = ("calls", "completed_calls", "exception_calls", "measured_calls",
    "inclusive_cpu_ns", "self_cpu_ns", "nested_measured_cpu_ns")
SEAL_SCOPE = dict(
    configured_aliases=["typed_handoff_adapter.seal", "lifecycle_common.seal"],
    copied_aliases_left_original=["run_common.seal"],
    other_copied_aliases_observed=False,
    copied_alias_execution_count=None,
    copied_alias_execution_count_status="NO_DATA",
    context_rule="owner-thread enclosing measured replay_rows; authenticate, then step, then direct; otherwise outside_replay",
    complete_replay_callee_coverage=False,
    exact_repeated_input_count=None,
    exact_repeated_input_status="NO_DATA_NOT_OBSERVED",
    input_comparison_or_fingerprinting_performed=False,
    extra_result_cache_bytes=0, extra_result_cache_entries=0,
    prospective_seal_cache_gain=None,
    prospective_seal_cache_admitted=False)
ALIASES = ("terminal_core", "run_common_core", "terminal_run_common", "replay_archive",
    "core_codec", "core_seal", "terminal_bare_codec", "runtime_qualified_codec",
    "lazy_qualified_codec", "inherited_history_restore", "runtime_authenticated_archive",
    "bare_qualified_distinct", "bare_unpack_unchanged", "bare_render_unchanged",
    "run_common_copied_seal_original", "typed_json_module", "typed_type_check_unchanged",
    "seal_json_contract_unchanged")
FLAGS = dict(argument_values_recorded=False, keys_recorded=False,
    result_cache_created=False, original_function_results_reused=False,
    current_reads_skipped=False, qualification_results_cached=False,
    authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False)


def need(value, reason):
    if not value:
        raise ValueError("r66r17r10_native_cost:" + reason)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def seal_scope(diagnostic_filter):
    result = copy.deepcopy(SEAL_SCOPE)
    result["input_comparison_or_fingerprinting_performed"] = diagnostic_filter
    result["comparison_scope"] = "explicit finite diagnostic measurement-key membership" if diagnostic_filter else None
    result["acceptance_domain_checks_performed"] = True
    result["acceptance_only_original_or_checked_dispatch"] = True
    return result


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def _checked_bytes(path, expected):
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "source_path:" + path.name)
    data = path.read_bytes()
    need(blob(data) == expected, "source_blob:" + path.name)
    return data


def _function(function, module, path, data, name, defaults):
    need(type(function) is types.FunctionType and function.__globals__ is vars(module)
         and function.__builtins__ is vars(builtins) and function.__closure__ is None
         and function.__defaults__ == defaults and function.__kwdefaults__ is None
         and function.__module__ == module.__name__, "callable_shape:" + name)
    compiled = compile(data, str(path), "exec", optimize=sys.flags.optimize)
    expected = [x for x in compiled.co_consts if isinstance(x, types.CodeType) and x.co_name == name]
    need(len(expected) == 1 and function.__code__ == expected[0]
         and Path(function.__code__.co_filename) == path, "callable_code:" + name)


class NativeCostObserver:
    """Seven fixed targets and four scalar seal contexts; no input/result cache."""
    def __init__(self, root, serializer_choice="NO_CHANGE", context=None, measurement_keys=None):
        self.root = Path(root).resolve()
        self.owner_pid, self.owner_thread = os.getpid(), threading.get_ident()
        self._clock = time.thread_time_ns
        self._modules, self._sources, self._slots = {}, {}, {}
        self._stack, self._obstructions = [], set()
        self._active = self._installed = self._saturated = False
        self._observer_bytes = HERE.read_bytes()
        self._observer_blob = blob(self._observer_bytes)
        self._bare_protected = None
        self._bare_protected_state = None
        self._root_cpu = self._install_cpu = self._report_cpu = self._uninstall_cpu = 0
        self._report_calls = 0
        self._depths = {name: 0 for name in ("replay_rows", "step", "authenticate")}
        self._seal_contexts = {name: {key: 0 for key in CONTEXT_COUNTERS} for name in SEAL_CONTEXTS}
        self._typed_type_check = self._typed_type_check_state = None
        self._typed_seal_original = None
        self._json_contract = None
        self._seal_fast_contract = None
        need(serializer_choice in SERIALIZER_CHOICES, "serializer_choice")
        self._serializer_choice = serializer_choice
        self._serializer_context = {} if context is None else copy.deepcopy(context)
        need(type(self._serializer_context) is dict, "serializer_context")
        self._serializer_helper = None
        self._serializer_last_report = None
        self._serializer_stats = {k: 0 for k in SERIALIZER_COUNTERS}
        self._filtered_stats = {k: 0 for k in SERIALIZER_COUNTERS}
        self._measurement_keys = None
        if measurement_keys is not None:
            need(type(measurement_keys) in (list, tuple, set, frozenset)
                 and 0 < len(measurement_keys) <= 128, "diagnostic_key_bound")
            helper = acceptance_module()
            need(all(type(k) in (tuple, list) and helper.eligible(list(k)) for k in measurement_keys),
                 "diagnostic_key_domain")
            self._measurement_keys = frozenset(tuple(k) for k in measurement_keys)

    @staticmethod
    def _json_state():
        """Bounded identities/settings only, checked at sparse audit boundaries.

        No application input, output, key, or decoded JSON document is retained.
        Per-call source-file/JSON-class scans are deliberately absent.
        """
        def function(value):
            if type(value) is types.FunctionType:
                return (id(value), id(value.__code__), id(value.__globals__),
                    repr(value.__defaults__), repr(value.__kwdefaults__))
            return (id(value),)
        modules = ((json, ("dumps", "loads", "JSONEncoder", "JSONDecoder", "encoder", "decoder")),
            (json.encoder, ("encode_basestring", "encode_basestring_ascii", "c_make_encoder",
                "_make_iterencode", "ESCAPE", "ESCAPE_ASCII", "INFINITY")))
        functions = tuple((id(module), name, function(getattr(module, name)))
                          for module, names in modules for name in names)
        methods = tuple((name, function(value)) for name, value in vars(json.JSONEncoder).items())
        # These are stdlib escape/settings tables, never workload arguments.
        escapes = tuple(sorted(json.encoder.ESCAPE_DCT.items()))
        defaults = tuple(sorted(vars(json._default_encoder).items()))
        return (functions, methods, escapes, defaults)

    def _typed_intact(self):
        module = self._modules.get("typed_handoff_adapter")
        if module is None or self._typed_type_check is None:
            return False
        fn = self._typed_type_check
        code, defaults, kwdefaults = self._typed_type_check_state
        return (module._json_type is fn and fn.__code__ is code
            and fn.__defaults__ is defaults and fn.__kwdefaults__ is kwdefaults
            and fn.__globals__ is vars(module))

    def _seal_context(self):
        if not self._depths["replay_rows"]:
            return "outside_replay"
        if self._depths["authenticate"]:
            return "replay_authenticate"
        if self._depths["step"]:
            return "replay_step"
        return "replay_direct"

    def _obstruct(self, label):
        if len(self._obstructions) < MAX_OBSTRUCTIONS:
            self._obstructions.add(label)
        else:
            self._saturated = True

    def _add(self, counters, key, amount=1):
        value = counters[key] + amount
        if value > MAX_COUNT:
            self._saturated = True
        counters[key] = min(MAX_COUNT, value)

    def _aliases(self):
        m = self._modules
        core, run, terminal = (m.get(x) for x in ("lifecycle_common", "run_common", "terminal_read"))
        typed, bare = m.get("typed_handoff_adapter"), m.get("memory_image")
        qualified = m.get("research.minimal_core.r23.memory_image")
        lazy = m.get("research.minimal_core.memoryos.lazy_history")
        dep = m.get("research.minimal_core.memoryos.dependency_residency")
        r20 = m.get("runtime.kuuos_minimal_core_reassembly_v9_r20")
        r8 = m.get("runtime.kuuos_minimal_core_reassembly_v9_r21_r8")
        checks = {
            "terminal_core": (terminal, core, lambda: terminal.core is core),
            "run_common_core": (run, core, lambda: run.core is core),
            "terminal_run_common": (terminal, run, lambda: terminal.r22 is run),
            "replay_archive": (run, core, lambda: run.replay_archive is core.replay_archive
                and run.replay_archive.__globals__ is vars(core)),
            "core_codec": (core, typed, lambda: core.codec is typed),
            "core_seal": (core, typed, lambda: core.seal is typed.seal),
            "terminal_bare_codec": (terminal, bare, lambda: terminal.codec is bare),
            "runtime_qualified_codec": (r20, qualified, lambda: r20.codec is qualified),
            "lazy_qualified_codec": (lazy, qualified, lambda: lazy.codec is qualified),
            "inherited_history_restore": (dep, lazy, lambda: dep.History.restore is lazy.History.restore),
            "runtime_authenticated_archive": (r8, terminal, lambda: r8.AuthenticatedArchive is terminal.AuthenticatedArchive),
            "bare_qualified_distinct": (bare, qualified, lambda: bare is not qualified),
            "bare_unpack_unchanged": (bare, self._bare_protected,
                lambda: self._protected_intact(bare, "unpack", 0)),
            "bare_render_unchanged": (bare, self._bare_protected,
                lambda: self._protected_intact(bare, "render", 1)),
            "run_common_copied_seal_original": (run, typed,
                lambda: run.seal is self._typed_seal_original),
            "typed_json_module": (typed, json,
                lambda: typed.json is json and sys.modules.get("json") is json),
            "typed_type_check_unchanged": (typed, self._typed_type_check,
                self._typed_intact),
            "seal_json_contract_unchanged": (typed, self._json_contract,
                lambda: self._json_state() == self._json_contract),
        }
        result = {}
        for label, (left, right, check) in checks.items():
            if left is None or right is None:
                result[label] = "NO_DATA_NOT_IMPORTED"
            else:
                try:
                    result[label] = "VERIFIED" if check() else "MISMATCH"
                except (AttributeError, TypeError, ValueError):
                    result[label] = "MISMATCH"
        return result

    def _protected_intact(self, module, attribute, index):
        original = self._bare_protected[index]
        code, defaults, kwdefaults = self._bare_protected_state[index]
        return (vars(module).get(attribute) is original and original.__code__ is code
            and original.__defaults__ is defaults and original.__kwdefaults__ is kwdefaults
            and original.__globals__ is vars(module))

    def _wrapper(self, label, slot):
        if label == "seal":
            def wrapper(*args, **kwargs):
                try:
                    started = self._clock()
                except (OSError, RuntimeError):
                    started = None
                caller = sys._getframe(1)
                try:
                    return self._invoke(label, slot, args, kwargs, caller, started)
                finally:
                    del caller
        else:
            def wrapper(*args, **kwargs):
                return self._invoke(label, slot, args, kwargs)
        wrapper.__name__ = "r66_r17_r10_observe_" + label
        return wrapper

    def install(self):
        need(not self._installed and os.getpid() == self.owner_pid
             and threading.get_ident() == self.owner_thread, "install_owner_or_repeated")
        start = self._clock()
        # Observe the modules imported by the original path; never eagerly
        # import a target that the Native entry has not yet used.
        for name, (relative, pin) in MODULES.items():
            module = sys.modules.get(name)
            if module is None:
                continue
            path = self.root / relative
            need(type(module) is types.ModuleType and module.__name__ == name
                 and Path(module.__file__) == path and not Path(module.__file__).is_symlink()
                 and Path(module.__file__).resolve() == path, "module_identity:" + name)
            if relative not in self._sources:
                self._sources[relative] = _checked_bytes(path, pin)
            self._modules[name] = module
        bare = self._modules.get("memory_image")
        typed = self._modules.get("typed_handoff_adapter")
        if typed is not None:
            relative, _ = MODULES["typed_handoff_adapter"]
            _function(typed._json_type, typed, self.root / relative,
                      self._sources[relative], "_json_type", None)
            self._typed_type_check = typed._json_type
            self._typed_type_check_state = (typed._json_type.__code__, typed._json_type.__defaults__,
                                          typed._json_type.__kwdefaults__)
            self._typed_seal_original = typed.seal
            need(typed.json is json and sys.modules.get("json") is json, "original_typed_json_module")
            self._json_contract = self._json_state()
            self._seal_fast_contract = (json.dumps, json.dumps.__code__, json.JSONEncoder,
                                        json.JSONEncoder.encode, json.JSONEncoder.iterencode)
        if bare is not None:
            self._bare_protected = (bare.unpack, bare.render)
            self._bare_protected_state = tuple((fn.__code__, fn.__defaults__, fn.__kwdefaults__)
                for fn in self._bare_protected)
            for name in ("unpack", "render"):
                relative, _ = MODULES["memory_image"]
                _function(getattr(bare, name), bare, self.root / relative,
                          self._sources[relative], name, None)
        aliases = self._aliases()
        need("MISMATCH" not in aliases.values(), "initial_module_alias_mismatch")
        for label, (name, attribute, defaults) in TARGETS.items():
            module = self._modules.get(name)
            if module is None:
                self._slots[label] = None
                continue
            relative, _ = MODULES[name]
            original = getattr(module, attribute)
            _function(original, module, self.root / relative, self._sources[relative], attribute, defaults)
            slot = dict(module=module, module_name=name, attribute=attribute, original=original,
                code=original.__code__, defaults=original.__defaults__, kwdefaults=original.__kwdefaults__,
                counters={key: 0 for key in COUNTERS}, bindings=[(module, attribute)])
            if label == "seal":
                core = self._modules.get("lifecycle_common")
                if core is not None:
                    need(core.seal is original, "original_core_typed_seal_alias")
                    slot["bindings"].append((core, "seal"))
            # No input, output, or exception object is captured by the wrapper.
            slot["wrapper"] = self._wrapper(label, slot)
            self._slots[label] = slot
        core, typed = self._modules.get("lifecycle_common"), self._modules.get("typed_handoff_adapter")
        if core is not None and typed is not None:
            self._serializer_helper = acceptance_module().AcceptanceSerialization(self.root, core, typed)
        need(self._serializer_choice == "NO_CHANGE" or self._serializer_helper is not None,
             "selected_serializer_requires_original_modules")
        # All code/source/alias checks complete before the first mutation.
        for slot in self._slots.values():
            if slot is not None:
                for module, attribute in slot["bindings"]:
                    setattr(module, attribute, slot["wrapper"])
        if self._serializer_helper is not None:
            self._serializer_helper.bind_aliases(core.seal, typed.seal, core.replay_rows)
        self._active = self._installed = True
        self._install_cpu = max(0, self._clock() - start)
        return self

    def _intact(self, slot):
        original = slot["original"]
        try:
            return (sys.modules.get(slot["module_name"]) is slot["module"]
                and all(vars(module).get(attribute) is slot["wrapper"] for module, attribute in slot["bindings"])
                and original.__code__ is slot["code"] and original.__defaults__ is slot["defaults"]
                and original.__kwdefaults__ is slot["kwdefaults"]
                and original.__globals__ is vars(slot["module"])
                and (slot["attribute"] != "seal" or (self._typed_intact()
                    and slot["module"].json is json
                    and (json.dumps, json.dumps.__code__, json.JSONEncoder,
                         json.JSONEncoder.encode, json.JSONEncoder.iterencode) == self._seal_fast_contract)))
        except (AttributeError, TypeError):
            return False

    def _invoke(self, label, slot, args, kwargs, caller=None, dispatch_started=None):
        original, counters = slot["original"], slot["counters"]
        if os.getpid() != self.owner_pid or not self._active:
            return original(*args, **kwargs)
        if threading.get_ident() != self.owner_thread:
            self._add(counters, "foreign_thread_calls")
            return original(*args, **kwargs)
        self._add(counters, "calls")
        context = self._seal_contexts[self._seal_context()] if label == "seal" else None
        if context is not None:
            self._add(context, "calls")
        timed, frame, start = True, None, None
        if not self._intact(slot):
            self._add(counters, "guard_bypass_calls"); self._obstruct("callable_drift:" + label); timed = False
        elif len(self._stack) >= MAX_DEPTH:
            self._add(counters, "depth_overflow_calls"); self._obstruct("depth_limit"); timed = False
        if timed:
            try:
                start = self._clock()
                frame = [0]
                self._stack.append(frame)
                if label in self._depths:
                    self._depths[label] += 1
            except (OSError, RuntimeError):
                self._add(counters, "clock_bypass_calls"); self._obstruct("clock_failure"); timed = False
        helper = self._serializer_helper if label == "seal" else None
        target = eligible = filtered = fast = checked_exception = False
        failed = True
        try:
            try:
                target = helper is not None and helper.is_target(caller, args, kwargs)
                eligible = target and helper.eligible(args[0])
                filtered = eligible and (self._measurement_keys is None or tuple(args[0]) in self._measurement_keys)
            except Exception:
                self._obstruct("serializer_classification_failure")
                target = eligible = filtered = False
            if timed and target and self._serializer_choice == "SCOPED_FLAT_CHECKED":
                try:
                    fast, result = helper.try_encode(args, kwargs, caller)
                except Exception:
                    checked_exception = True
                    self._obstruct("serializer_checked_exception")
                    raise
            if not fast:
                self._add(counters, "original_calls")
                result = original(*args, **kwargs)
            failed = False
            return result
        finally:
            if timed:
                try:
                    elapsed = max(0, self._clock() - start)
                except (OSError, RuntimeError):
                    elapsed = None
                    self._add(counters, "clock_bypass_calls"); self._obstruct("clock_failure")
                self._stack.pop()
                if label in self._depths:
                    self._depths[label] -= 1
                if elapsed is not None:
                    nested = frame[0]
                    if nested > elapsed:
                        self._obstruct("nested_clock_inconsistency")
                    self._add(counters, "measured_calls")
                    self._add(counters, "inclusive_cpu_ns", elapsed)
                    self._add(counters, "nested_measured_cpu_ns", min(nested, elapsed))
                    self._add(counters, "self_cpu_ns", max(0, elapsed - nested))
                    if context is not None:
                        self._add(context, "measured_calls")
                        self._add(context, "inclusive_cpu_ns", elapsed)
                        self._add(context, "nested_measured_cpu_ns", min(nested, elapsed))
                        self._add(context, "self_cpu_ns", max(0, elapsed - nested))
                    if self._stack:
                        self._stack[-1][0] += elapsed
                    else:
                        self._root_cpu = min(MAX_COUNT, self._root_cpu + elapsed)
            self._add(counters, "exception_calls" if failed else "completed_calls")
            if context is not None:
                self._add(context, "exception_calls" if failed else "completed_calls")
            if target:
                try:
                    dispatch_elapsed = None if dispatch_started is None else max(0, self._clock() - dispatch_started)
                except (OSError, RuntimeError):
                    dispatch_elapsed = None
                for stats in (self._serializer_stats, self._filtered_stats) if filtered else (self._serializer_stats,):
                    self._add(stats, "target_calls")
                    self._add(stats, "checked_exception_calls" if checked_exception else "fast_calls" if fast else "original_calls")
                    if eligible:
                        self._add(stats, "eligible_calls")
                    if failed:
                        self._add(stats, "exceptions")
                    if not timed:
                        self._add(stats, "guard_bypass_calls")
                    if dispatch_elapsed is not None:
                        self._add(stats, "measured_calls")
                        self._add(stats, "dispatch_cpu_ns", dispatch_elapsed)
                    else:
                        self._obstruct("serializer_clock_failure")

    def _audit(self):
        if self._serializer_helper is not None:
            self._serializer_last_report = self._serializer_helper.report()
            for obstruction in self._serializer_last_report["obstructions"]:
                self._obstruct("serializer:" + obstruction)
        for relative, expected in self._sources.items():
            path = self.root / relative
            try:
                if path.is_symlink() or path.resolve() != path or path.read_bytes() != expected:
                    self._obstruct("source_drift:" + relative)
            except OSError:
                self._obstruct("source_unavailable:" + relative)
        for name, module in self._modules.items():
            if sys.modules.get(name) is not module:
                self._obstruct("module_drift:" + name)
            try:
                current_path = Path(module.__file__)
                if (module.__name__ != name or current_path != self.root / MODULES[name][0]
                        or current_path.is_symlink() or current_path.resolve() != current_path):
                    self._obstruct("module_path_drift:" + name)
            except (AttributeError, TypeError, OSError):
                self._obstruct("module_path_unavailable:" + name)
        for label, slot in self._slots.items():
            if slot is not None and self._active and not self._intact(slot):
                self._obstruct("callable_drift:" + label)
        aliases = self._aliases()
        for name, status in aliases.items():
            if status == "MISMATCH":
                self._obstruct("alias_drift:" + name)
        try:
            if HERE.is_symlink() or HERE.read_bytes() != self._observer_bytes:
                self._obstruct("observer_source_drift")
        except OSError:
            self._obstruct("observer_source_unavailable")
        return aliases

    def report(self):
        foreign = os.getpid() != self.owner_pid or threading.get_ident() != self.owner_thread
        start = self._clock()
        aliases = {name: "NO_DATA_FOREIGN_OWNER" for name in ALIASES} if foreign else self._audit()
        helper_report = None if foreign else copy.deepcopy(self._serializer_last_report)
        targets = {}
        for label, (name, attribute, _) in TARGETS.items():
            slot = self._slots.get(label)
            counters = None if foreign or slot is None else dict(slot["counters"])
            targets[label] = dict(module=name, function=attribute, source_path=MODULES[name][0],
                source_blob=MODULES[name][1], availability="NO_DATA" if counters is None else "BOUND",
                observed_state="NO_DATA" if counters is None else "UNUSED" if counters["calls"] == 0 else "OBSERVED",
                no_data_reason="FOREIGN_OWNER" if foreign else "NOT_IMPORTED_AT_INSTALL" if slot is None else None,
                counters=counters)
        if not foreign:
            self._report_calls = min(MAX_COUNT, self._report_calls + 1)
            self._report_cpu = min(MAX_COUNT, self._report_cpu + max(0, self._clock() - start))
        scope_complete = not foreign and all(x["availability"] == "BOUND" for x in targets.values()) and all(x == "VERIFIED" for x in aliases.values())
        return dict(schema=SCHEMA, fixed_execution_root=ROOT, fixed_execution_tree=TREE,
            observer_blob=self._observer_blob, owner_pid=self.owner_pid, owner_thread=self.owner_thread,
            reporter_pid=os.getpid(), reporter_thread=threading.get_ident(), cpu_clock="thread_time_ns",
            measurement_scope="owner PID/thread, after install through this prefix",
            self_cpu_definition="inclusive CPU minus nested measured boundaries only; includes unobserved callees",
            source_check_schedule="install and sparse report and uninstall; no per-call file reads",
            original_functions_always_called=(self._serializer_stats["fast_calls"] == 0
                and self._serializer_stats["checked_exception_calls"] == 0),
            original_nonseal_functions_always_called=True,
            serializer_choice=self._serializer_choice,
            serializer_context=copy.deepcopy(self._serializer_context),
            serializer=None if foreign else dict(self._serializer_stats),
            heldout_boundary=None if foreign else dict(self._filtered_stats),
            serializer_helper=helper_report,
            serializer_helper_blob=ACCEPTANCE_BLOB,
            diagnostic_measurement_filter=self._measurement_keys is not None,
            diagnostic_measurement_key_count=0 if self._measurement_keys is None else len(self._measurement_keys),
            input_or_output_retained=self._measurement_keys is not None,
            dispatch_timing_scope="seal wrapper entry through original-or-checked call and ordinary observer bookkeeping; final serializer counter updates excluded",
            per_call_io=False,
            per_call_reporting_bookkeeping_timed=False, outer_cycle_meters_all_observer_cost=True,
            source_pins=SOURCE_PINS, source_files_checked=[] if foreign else sorted(self._sources),
            module_aliases=aliases, targets=targets, scope_complete=scope_complete,
            source_contract_ok=not foreign and not self._obstructions,
            installed=self._active, foreign_owner=foreign,
            obstructions=[] if foreign else sorted(self._obstructions), counter_saturated=self._saturated,
            active_depth=None if foreign else len(self._stack), maximum_depth=MAX_DEPTH,
            root_inclusive_cpu_ns=None if foreign else self._root_cpu,
            install_cpu_ns=None if foreign else self._install_cpu,
            report_cpu_ns=None if foreign else self._report_cpu,
            uninstall_cpu_ns=None if foreign else self._uninstall_cpu,
            report_calls=None if foreign else self._report_calls,
            seal_contexts=None if foreign or self._slots.get("seal") is None else {
                name: dict(counters) for name, counters in self._seal_contexts.items()},
            seal_observation_scope=seal_scope(self._measurement_keys is not None),
            seal_bound_aliases=[] if foreign or self._slots.get("seal") is None else [
                module.__name__ + "." + attribute for module, attribute in self._slots["seal"]["bindings"]],
            replay_measurement_depths=None if foreign else dict(self._depths),
            complete_lifetime_claimed=False, **FLAGS)

    def uninstall(self):
        if os.getpid() != self.owner_pid or threading.get_ident() != self.owner_thread:
            return False
        start = self._clock()
        self._audit()
        restored = True
        for slot in self._slots.values():
            if slot is None:
                continue
            for module, attribute in slot["bindings"]:
                current = vars(module).get(attribute)
                if current is slot["wrapper"]:
                    setattr(module, attribute, slot["original"])
                elif current is not slot["original"]:
                    restored = False
        self._active = False
        if self._serializer_helper is not None:
            self._serializer_helper.deactivate()
        self._uninstall_cpu = min(MAX_COUNT, self._uninstall_cpu + max(0, self._clock() - start))
        return restored


def validate_report(report, identity, previous=None):
    """Saved-prefix validation; no host boot substitution or Native oracle claim."""
    need(type(report) is dict and report["schema"] == SCHEMA
         and report["fixed_execution_root"] == ROOT and report["fixed_execution_tree"] == TREE
         and report["observer_blob"] == blob(HERE.read_bytes()) and report["source_pins"] == SOURCE_PINS,
         "report_source_binding")
    need(report["owner_pid"] == report["reporter_pid"] == identity["pid"]
         and report["owner_thread"] == report["reporter_thread"] == identity["thread_id"]
         and report["foreign_owner"] is False and report["cpu_clock"] == "thread_time_ns"
         and report["source_contract_ok"] is True and report["obstructions"] == []
         and report["counter_saturated"] is False and report["active_depth"] == 0
         and report["maximum_depth"] == MAX_DEPTH, "report_owner_and_scope")
    need(report["serializer_choice"] in SERIALIZER_CHOICES
         and report["serializer_helper_blob"] == ACCEPTANCE_BLOB
         and report["original_functions_always_called"] is (report["serializer"]["fast_calls"] == 0
             and report["serializer"]["checked_exception_calls"] == 0)
         and report["original_nonseal_functions_always_called"] is True
         and report["per_call_io"] is False
         and report["outer_cycle_meters_all_observer_cost"] is True
         and report["per_call_reporting_bookkeeping_timed"] is False
         and report["complete_lifetime_claimed"] is False
         and all(report[key] is value for key, value in FLAGS.items()), "report_nonreuse_scope")
    need(set(report["targets"]) == set(TARGETS) and set(report["module_aliases"]) == set(ALIASES)
         and all(value in ("VERIFIED", "NO_DATA_NOT_IMPORTED") for value in report["module_aliases"].values())
         and type(report["source_files_checked"]) is list
         and report["source_files_checked"] == sorted(set(report["source_files_checked"]))
         and set(report["source_files_checked"]) <= set(SOURCE_PINS), "bounded_report_domain")
    for name in ("serializer", "heldout_boundary"):
        stats = report[name]
        need(type(stats) is dict and set(stats) == set(SERIALIZER_COUNTERS)
             and all(type(v) is int and 0 <= v <= MAX_COUNT for v in stats.values())
             and stats["target_calls"] == stats["fast_calls"] + stats["original_calls"] + stats["checked_exception_calls"]
             == stats["measured_calls"] and stats["fast_calls"] <= stats["eligible_calls"] <= stats["target_calls"]
             and stats["guard_bypass_calls"] == stats["checked_exception_calls"] == 0
             and stats["exceptions"] <= stats["target_calls"],
             "serializer_accounting:" + name)
        if report["serializer_choice"] == "NO_CHANGE":
            need(stats["fast_calls"] == 0, "NO_CHANGE_original_serializer")
        if previous is not None:
            need(all(stats[key] >= previous[name][key] for key in SERIALIZER_COUNTERS),
                 "serializer_monotone:" + name)
    need(all(report["heldout_boundary"][key] <= report["serializer"][key] for key in SERIALIZER_COUNTERS),
         "filtered_boundary_subset")
    if report["serializer_helper"] is not None:
        helper = report["serializer_helper"]
        need(helper["obstructions"] == [] and helper["source_contract_ok"] is True
             and helper["schema"] == "r66-r17-r10-acceptance-serialization-v1"
             and helper["helper_blob"] == ACCEPTANCE_BLOB
             and helper["fixed_execution_root"] == ROOT
             and helper["owner_pid"] == report["owner_pid"]
             and helper["owner_thread"] == report["owner_thread"]
             and helper["fast_calls"] == report["serializer"]["fast_calls"]
             and helper["new_cache_created"] is False and helper["result_cache_entries"] == 0,
             "serializer_helper_obstructions")
    if not report["diagnostic_measurement_filter"]:
        need(report["diagnostic_measurement_key_count"] == 0
             and report["input_or_output_retained"] is False, "live_no_input_key_retention")
    else:
        need(type(report["diagnostic_measurement_key_count"]) is int
             and 0 < report["diagnostic_measurement_key_count"] <= 128
             and report["input_or_output_retained"] is True, "explicit_diagnostic_key_retention")
    if previous is not None:
        need(report["serializer_choice"] == previous["serializer_choice"]
             and report["serializer_context"] == previous["serializer_context"]
             and report["diagnostic_measurement_filter"] == previous["diagnostic_measurement_filter"]
             and report["diagnostic_measurement_key_count"] == previous["diagnostic_measurement_key_count"],
             "fixed_serializer_plan")
    available, missing, measured_total, self_total = [], [], 0, 0
    for label, (name, attribute, _) in TARGETS.items():
        row = report["targets"][label]
        need(row["module"] == name and row["function"] == attribute
             and row["source_path"] == MODULES[name][0] and row["source_blob"] == MODULES[name][1],
             "target_source:" + label)
        counters = row["counters"]
        if row["availability"] == "NO_DATA":
            need(counters is None and row["observed_state"] == "NO_DATA"
                 and row["no_data_reason"] == "NOT_IMPORTED_AT_INSTALL", "missing_is_not_zero")
            missing.append(label)
        else:
            need(row["availability"] == "BOUND" and row["no_data_reason"] is None
                 and row["source_path"] in report["source_files_checked"]
                 and type(counters) is dict and set(counters) == set(COUNTERS)
                 and all(type(v) is int and 0 <= v <= MAX_COUNT for v in counters.values()),
                 "target_counter_shape:" + label)
            fast_calls = (report["serializer"]["fast_calls"] + report["serializer"]["checked_exception_calls"]) if label == "seal" else 0
            need(counters["calls"] == counters["original_calls"] + fast_calls
                 == counters["completed_calls"] + counters["exception_calls"]
                 == counters["measured_calls"]
                 and counters["guard_bypass_calls"] == counters["depth_overflow_calls"]
                 == counters["clock_bypass_calls"] == 0
                 and counters["inclusive_cpu_ns"] == counters["self_cpu_ns"] + counters["nested_measured_cpu_ns"]
                 and row["observed_state"] == ("UNUSED" if counters["calls"] == 0 else "OBSERVED"),
                 "target_counter_accounting:" + label)
            if counters["calls"] == 0:
                need(counters["inclusive_cpu_ns"] == counters["self_cpu_ns"]
                     == counters["nested_measured_cpu_ns"] == 0, "unused_timing_zero")
            available.append(label); measured_total += counters["inclusive_cpu_ns"]; self_total += counters["self_cpu_ns"]
        if previous is not None:
            prior = previous["targets"][label]
            need(row["availability"] == prior["availability"], "fixed_install_domain")
            if counters is not None:
                need(all(counters[key] >= prior["counters"][key] for key in COUNTERS), "monotone_target_counters")
    for key in ("root_inclusive_cpu_ns", "install_cpu_ns", "report_cpu_ns", "uninstall_cpu_ns", "report_calls"):
        need(type(report[key]) is int and 0 <= report[key] <= MAX_COUNT, "aggregate_counter_shape")
        if previous is not None:
            need(report[key] >= previous[key], "monotone_aggregate_counters")
    need(report["root_inclusive_cpu_ns"] == self_total
         and report["scope_complete"] is (not missing and all(v == "VERIFIED" for v in report["module_aliases"].values())),
         "nonoverlapping_observed_span_accounting")
    need(report["seal_observation_scope"] == seal_scope(report["diagnostic_measurement_filter"])
         and report["replay_measurement_depths"] == dict(replay_rows=0, step=0, authenticate=0),
         "bounded_replay_context_and_nonreuse_scope")
    seal = report["targets"]["seal"]
    if seal["availability"] == "BOUND":
        need(report["serializer"]["target_calls"] <= seal["counters"]["calls"]
             and report["serializer"]["original_calls"] <= seal["counters"]["original_calls"],
             "serializer_is_subset_of_seal")
    context_rows = report["seal_contexts"]
    if seal["availability"] == "NO_DATA":
        need(context_rows is None and report["seal_bound_aliases"] == [], "seal_NO_DATA_contexts")
    else:
        expected_aliases = ["typed_handoff_adapter.seal"]
        if report["targets"]["replay_rows"]["availability"] == "BOUND":
            expected_aliases.append("lifecycle_common.seal")
        need(report["seal_bound_aliases"] == expected_aliases
             and type(context_rows) is dict and set(context_rows) == set(SEAL_CONTEXTS),
             "seal_aliases_and_finite_contexts")
        for name, counters in context_rows.items():
            need(type(counters) is dict and set(counters) == set(CONTEXT_COUNTERS)
                 and all(type(v) is int and 0 <= v <= MAX_COUNT for v in counters.values())
                 and counters["calls"] == counters["completed_calls"] + counters["exception_calls"]
                 == counters["measured_calls"]
                 and counters["inclusive_cpu_ns"] == counters["self_cpu_ns"] + counters["nested_measured_cpu_ns"],
                 "seal_context_accounting:" + name)
            if counters["calls"] == 0:
                need(counters["inclusive_cpu_ns"] == counters["self_cpu_ns"]
                     == counters["nested_measured_cpu_ns"] == 0, "unused_seal_context")
            if previous is not None:
                need(all(counters[key] >= previous["seal_contexts"][name][key] for key in CONTEXT_COUNTERS),
                     "monotone_seal_context:" + name)
        need(all(sum(row[key] for row in context_rows.values()) == seal["counters"][key]
                 for key in CONTEXT_COUNTERS), "seal_context_partition")
    if previous is not None:
        need(previous["owner_pid"] == report["owner_pid"] and previous["owner_thread"] == report["owner_thread"]
             and previous["observer_blob"] == report["observer_blob"]
             and previous["source_files_checked"] == report["source_files_checked"]
             and previous["module_aliases"] == report["module_aliases"]
             and previous["seal_bound_aliases"] == report["seal_bound_aliases"], "same_observer_prefix")
    return dict(available_targets=available, no_data_targets=missing, scope_complete=report["scope_complete"],
        root_inclusive_cpu_ns=report["root_inclusive_cpu_ns"], summed_inclusive_cpu_ns=measured_total,
        summed_self_cpu_ns=self_total, inclusive_sum_is_not_disjoint=True,
        seal_context_partition_validated=True,
        exact_repeated_input_count=None, prospective_seal_cache_gain=None,
        serializer_accounting_validated=True,
        serializer_choice=report["serializer_choice"],
        fast_calls=report["serializer"]["fast_calls"],
        original_native_oracle_executed=False, complete_lifetime_claimed=False)


R23_INPUTS = {
    "memory-image.json": "9f8287b34f42b3b8bbe21fed1efcd20d6eecb1d7f85048561d97e28542701e96",
    "provenance-image.json": "7f355b201c8f21baa22559d1ab893d0b1ac4bfd29c965e407919a745ae7ebc3e",
    "root-inventory.json": "f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526",
}
CACHE_BLOB = "15518ad69a54263d999828bc5b0b674406c334d5"


def selftest(root, originals):
    """Original R23 data and actual fixed functions; mechanism, not Native CI."""
    root, originals = Path(root).resolve(), Path(originals).resolve()
    source_before = {path: _checked_bytes(root / path, pin) for path, pin in SOURCE_PINS.items()}
    inputs = {name: (originals / name).read_bytes() for name in R23_INPUTS}
    need(all(sha(inputs[name]) == pin for name, pin in R23_INPUTS.items()), "selftest_exact_R23")
    image, graph, inventory = (json.loads(inputs[name]) for name in R23_INPUTS)
    paths_before = list(sys.path)
    stdlib_before = (json.loads, json.dumps, json.JSONEncoder, json.JSONDecoder)
    sys.path[:0] = [str(root), *(str(root / "research/minimal_core" / sub) for sub in ("r34", "r33_r3", "r23", "r22", "r3"))]
    observer = memo = None
    try:
        terminal = importlib.import_module("terminal_read")
        r20 = importlib.import_module("runtime.kuuos_minimal_core_reassembly_v9_r20")
        bare, core, run, qualified = terminal.codec, terminal.core, terminal.r22, r20.codec
        typed = sys.modules["typed_handoff_adapter"]
        bound = importlib.import_module("bound_archive")
        distill = importlib.import_module("research.minimal_core.memoryos.distill_history")
        lazy = importlib.import_module("research.minimal_core.memoryos.lazy_history")
        baseline = {key: qualified.unpack(image, key, record["sha256"]) for key, record in inventory.items()}
        need(all(sha(value) == inventory[key]["sha256"] for key, value in baseline.items()), "baseline_exact_roots")
        basis = json.loads(baseline["r18-initial/basis"])
        journal = [json.loads(line) for line in baseline["r18-initial/journal"].splitlines()]
        rows = [(x["seq"], x["ref"], core.seal(x["body"]), x["tag"], x["accepted_at"], x["acceptance_tag"]) for x in journal]
        profile, policy, keys, tip = core.profile_for(basis, "r18"), journal[0]["body"]["policy"], run.keys("r18 fixture "), journal[-1]["ref"]
        expected = core.replay_rows(basis, profile, policy, keys, rows, tip)
        arguments_before = copy.deepcopy((basis, profile, keys, rows))
        graph_expected = {False: bare.affected(graph, set()), True: bare.affected(graph, {next(iter(graph))})}
        capsule, _ = distill.distill(inputs["memory-image.json"], inventory)
        history = lazy.History(capsule, sha(capsule), inventory, budget=0)
        protected = (bare.unpack, bare.render, bound.Archive.restore)
        replay_originals = {name: getattr(core, name) for name in ("replay_rows", "step", "authenticate", "seal")}
        typed_type_check = typed._json_type
        need(core.seal is typed.seal is run.seal, "original_seal_aliases")
        observer = NativeCostObserver(root).install()
        identity = dict(pid=os.getpid(), thread_id=threading.get_ident())
        initial = observer.report(); validate_report(initial, identity)
        need(all(row["observed_state"] == "UNUSED" for row in initial["targets"].values()), "initial_bound_zero")
        need((bare.unpack, bare.render, bound.Archive.restore) == protected, "protected_functions_unchanged")
        need(core.seal is typed.seal and run.seal is replay_originals["seal"]
             and typed._json_type is typed_type_check, "scoped_seal_alias_installation")
        expected_seal = replay_originals["seal"](basis)
        need(core.seal(basis) == typed.seal(basis) == expected_seal, "direct_seal_exact_bytes")
        seal_count = observer._slots["seal"]["counters"]["calls"]
        need(run.seal(basis) == expected_seal
             and observer._slots["seal"]["counters"]["calls"] == seal_count,
             "copied_alias_left_original_and_unmeasured")
        seal_faults = 0
        for invalid in ({1: "non_string_key"}, {"invalid": object()}, {"nan": float("nan")}):
            try:
                replay_originals["seal"](invalid)
            except Exception as exc:
                original_failure = (type(exc), exc.args)
            else:
                raise ValueError("invalid_seal_fixture_accepted_by_original")
            try:
                core.seal(invalid)
            except Exception as exc:
                need((type(exc), exc.args) == original_failure, "seal_exception_type_and_arguments")
                seal_faults += 1
            else:
                raise ValueError("observed_seal_exception_suppressed")
        try:
            core.authenticate(policy, keys, rows[0][2], "0" * 64)
        except ValueError as exc:
            need(exc.args == ("role_authentication",), "original_authentication_failure")
        else:
            raise ValueError("observed_authentication_bypassed")
        for key, record in inventory.items():
            need(qualified.unpack(image, key, record["sha256"]) == baseline[key]
                 and history.restore(key) == baseline[key], "observed_exact_codec_and_lazy_route")
        for revoked in (set(), {next(iter(graph))}):
            need(bare.affected(graph, revoked) == qualified.affected(graph, revoked)
                 == graph_expected[bool(revoked)], "observed_dependency_closure")
        mutable = core.replay_rows(basis, profile, policy, keys, rows, tip)
        need(mutable == expected, "observed_replay_result")
        mutable[0]["observer_test_mutation"] = True
        need(core.replay_rows(basis, profile, policy, keys, rows, tip) == expected, "fresh_mutable_result")
        class NestedRows:
            def __iter__(self):
                qualified.affected(graph, set())
                return iter(rows)
        need(core.replay_rows(basis, profile, policy, keys, NestedRows(), tip) == expected, "nested_original_call")
        sentinel = ValueError("mechanism-only-iterator-fault")
        class FaultRows:
            def __iter__(self):
                raise sentinel
        try:
            core.replay_rows(basis, profile, policy, keys, FaultRows(), tip)
        except ValueError as exc:
            need(exc is sentinel, "same_exception_object")
        else:
            raise ValueError("fault_was_not_forwarded")
        try:
            qualified.unpack(image, "r18-initial/basis", "0" * 64)
        except qualified.Conflict:
            pass
        else:
            raise ValueError("original_codec_fault_accepted")
        try:
            bare.affected(graph, set(), _label="caller_keyword_must_reach_original")
        except TypeError:
            pass
        else:
            raise ValueError("caller_keyword_was_consumed_by_observer")
        foreign = []
        def foreign_calls():
            foreign.append((bare.affected(graph, set()), core.seal(basis)))
        thread = threading.Thread(target=foreign_calls)
        thread.start(); thread.join()
        need(foreign == [(graph_expected[False], expected_seal)], "foreign_thread_original_result")
        after = observer.report(); validate_report(after, identity, initial)
        need(after["targets"]["replay_rows"]["counters"]["nested_measured_cpu_ns"] > 0
             and after["targets"]["step"]["counters"]["nested_measured_cpu_ns"] > 0
             and after["targets"]["authenticate"]["counters"]["nested_measured_cpu_ns"] > 0
             and after["targets"]["bare_affected"]["counters"]["foreign_thread_calls"] == 1
             and after["targets"]["seal"]["counters"]["foreign_thread_calls"] == 1
             and all(row["calls"] > 0 for row in after["seal_contexts"].values()),
             "nested_and_foreign_thread_accounting")
        # Observer-first installation is the production integration order.
        cache_path = HERE.with_name("r66_r17_child_exact_restore_cache.py")
        _checked_bytes(cache_path, CACHE_BLOB)
        spec = importlib.util.spec_from_file_location("r66_r17_r8_selftest_cache", cache_path)
        cache = importlib.util.module_from_spec(spec); sys.modules[spec.name] = cache; spec.loader.exec_module(cache)
        archive = bound.Archive(originals, bare)
        memo = cache.ChildRestoreMemo(bound, bare, cap_bytes=4194304, max_entries=32, audit_every=16).install()
        for _ in range(40):
            need(archive.restore("r18-initial/memorial") == baseline["r18-initial/memorial"], "combined_cache_exact")
        stats = memo.report()
        need(stats["hits"] == 39 and stats["recheck_calls"] == 3
             and stats["bypasses"] == stats["source_guard_failures"] == stats["integrity_failures"] == 0,
             "bare_affected_does_not_break_cache_guard")
        memo.uninstall(); memo.clear(); memo = None
        # A real fork verifies that inherited counters are never reported as
        # the child's observations. This is an isolated mechanism check.
        rd, wr = os.pipe(); child = os.fork()
        if child == 0:
            os.close(rd)
            try:
                ok = bare.affected(graph, set()) == graph_expected[False]
                ok = ok and core.seal(basis) == expected_seal
                rep = observer.report()
                ok = ok and rep["foreign_owner"] is True and rep["seal_contexts"] is None
                ok = ok and all(x["counters"] is None for x in rep["targets"].values())
                os.write(wr, b"PASS" if ok else b"FAIL")
            finally:
                os.close(wr); os._exit(0)
        os.close(wr); answer = os.read(rd, 32); os.close(rd); _, status = os.waitpid(child, 0)
        need(answer == b"PASS" and os.waitstatus_to_exitcode(status) == 0, "foreign_process_no_inherited_measurements")
        final = observer.report(); validate_report(final, identity, after)
        need((basis, profile, keys, rows) == arguments_before
             and image == json.loads(inputs["memory-image.json"])
             and graph == json.loads(inputs["provenance-image.json"]), "original_inputs_not_mutated")
        # Validator adversarial checks do not alter any observed source.
        refused = []
        mutations = (("wrong_owner", ("owner_pid",), os.getpid() + 1),
            ("wrong_source", ("observer_blob",), "0" * 40),
            ("fake_zero_for_missing", ("targets", "replay_rows", "availability"), "NO_DATA"),
            ("counter_mismatch", ("targets", "replay_rows", "counters", "calls"), 0),
            ("observer_obstruction", ("obstructions",), ["injected"]),
            ("overflow", ("counter_saturated",), True),
            ("input_retention", ("argument_values_recorded",), True),
            ("seal_context_mismatch", ("seal_contexts", "outside_replay", "calls"), 0),
            ("seal_repetition_invented", ("seal_observation_scope", "exact_repeated_input_count"), 1),
            ("seal_alias_scope_widened", ("seal_bound_aliases",), ["typed_handoff_adapter.seal", "lifecycle_common.seal", "run_common.seal"]),
            ("active_replay_depth", ("replay_measurement_depths", "replay_rows"), 1))
        for label, path, value in mutations:
            changed = copy.deepcopy(final); target = changed
            for part in path[:-1]: target = target[part]
            target[path[-1]] = value
            try: validate_report(changed, identity, after)
            except (ValueError, TypeError, KeyError): refused.append(label)
            else: raise ValueError("report_mutation_accepted:" + label)
        # Explicit source-byte fault on a disposable copy; originals untouched.
        with tempfile.TemporaryDirectory(prefix="r17r8-native-cost-source-fault-") as tmp:
            bad = Path(tmp).resolve() / "changed.py"
            bad.write_bytes(source_before["research/minimal_core/r23/memory_image.py"] + b"\n# changed\n")
            try: _checked_bytes(bad, SOURCE_PINS["research/minimal_core/r23/memory_image.py"])
            except ValueError: refused.append("changed_source_bytes")
            else: raise ValueError("changed_source_accepted")
        need(observer.uninstall(), "uninstall_own_wrappers")
        observer = None
        need((bare.unpack, bare.render, bound.Archive.restore) == protected, "protected_final_identity")
        need(all(getattr(core, name) is fn for name, fn in replay_originals.items())
             and typed.seal is run.seal is replay_originals["seal"]
             and typed._json_type is typed_type_check, "original_replay_and_seal_aliases_restored")
        # Module-path drift and replacement by another observer are retained
        # as obstructions. They must not suppress the underlying original or
        # cause uninstall to overwrite somebody else's replacement.
        observer = NativeCostObserver(root).install()
        old_path = qualified.__file__
        try:
            qualified.__file__ = str(Path(old_path).with_name("not_the_imported_source.py"))
            drifted = observer.report()
            try: validate_report(drifted, identity)
            except ValueError: refused.append("module_file_path_drift")
            else: raise ValueError("module_file_path_drift_accepted")
        finally:
            qualified.__file__ = old_path
            observer.uninstall(); observer = None
        observer = NativeCostObserver(root).install()
        affected_original = observer._slots["bare_affected"]["original"]
        affected_wrapper = bare.affected
        def replacement(*args, **kwargs):
            raise ValueError("replacement_must_never_run_in_this_test")
        try:
            bare.affected = replacement
            need(affected_wrapper(graph, set()) == graph_expected[False], "drift_original_still_forwarded")
            drifted = observer.report()
            try: validate_report(drifted, identity)
            except ValueError: refused.append("callable_replacement_drift")
            else: raise ValueError("callable_replacement_drift_accepted")
            need(observer.uninstall() is False and bare.affected is replacement,
                 "uninstall_preserves_foreign_replacement")
        finally:
            bare.affected = affected_original
            observer.uninstall(); observer = None
        observer = NativeCostObserver(root).install()
        observed_seal = core.seal
        try:
            core.seal = replacement
            need(observed_seal(basis) == expected_seal, "seal_alias_drift_original_forwarded")
            drifted = observer.report()
            try: validate_report(drifted, identity)
            except ValueError: refused.append("seal_alias_replacement_drift")
            else: raise ValueError("seal_alias_drift_accepted")
            need(observer.uninstall() is False and core.seal is replacement
                 and typed.seal is replay_originals["seal"], "seal_alias_uninstall_preserves_foreign_replacement")
        finally:
            core.seal = replay_originals["seal"]
            observer.uninstall(); observer = None
        observer = NativeCostObserver(root).install()
        try:
            typed._json_type = replacement
            drifted = observer.report()
            try: validate_report(drifted, identity)
            except ValueError: refused.append("typed_validation_dependency_drift")
            else: raise ValueError("typed_validation_drift_accepted")
        finally:
            typed._json_type = typed_type_check
            observer.uninstall(); observer = None
        # A missing module stays NO_DATA and is not eagerly imported. No
        # function executes during this isolated availability check.
        qualified_name = "research.minimal_core.r23.memory_image"
        removed = sys.modules.pop(qualified_name)
        missing = None
        try:
            missing = NativeCostObserver(root).install()
            no_data = missing.report(); validate_report(no_data, identity)
            need(no_data["targets"]["qualified_unpack"]["counters"] is None
                 and no_data["targets"]["qualified_unpack"]["observed_state"] == "NO_DATA"
                 and qualified_name not in sys.modules, "missing_module_not_zero_or_imported")
        finally:
            if missing is not None: missing.uninstall()
            sys.modules[qualified_name] = removed
        need(all((root / path).read_bytes() == data for path, data in source_before.items()), "sources_unchanged")
        need((json.loads, json.dumps, json.JSONEncoder, json.JSONDecoder) == stdlib_before, "stdlib_identity_unchanged")
        return dict(schema="r66-r17-r10-native-cost-selftest-v1", status="PASS",
            fixed_execution_root=ROOT, source_pins=SOURCE_PINS, exact_R23_input_pins=R23_INPUTS,
            exact_roots_compared=len(baseline), observed_lazy_restore_exact=True,
            signed_replay_exact=True, mutable_results_not_reused=True,
            original_seal_exact_bytes=True, seal_original_exception_cases=seal_faults,
            original_authentication_checks_always_executed=True,
            scoped_seal_aliases_preserved=True, copied_run_common_alias_left_original=True,
            seven_target_nested_accounting=True, four_seal_contexts_partitioned=True,
            seal_context_names=list(SEAL_CONTEXTS),
            exact_input_repetition_not_observed=True, new_cache_created=False,
            original_exception_object_preserved=True, nested_self_accounting=True,
            arbitrary_keyword_arguments_forwarded=True, observed_module_path_drift_rejected=True,
            callable_drift_forwarded_and_obstructed=True, uninstall_preserves_other_replacements=True,
            foreign_thread_original_forwarded=True, foreign_process_measurements_not_inherited=True,
            observer_then_child_memo_guard_compatible=True, combined_cache_hits=stats["hits"],
            combined_original_rechecks=stats["recheck_calls"], no_data_distinct_from_unused_zero=True,
            source_and_input_nonmutation=True, stdlib_and_bare_codec_identity_preserved=True,
            refused_mutations=refused, function_timing_values_not_used_as_performance_certification=True,
            native_execution_performed=False, original_native_oracle_executed=False,
            mechanism_only=True, **FLAGS)
    finally:
        if memo is not None:
            memo.uninstall(); memo.clear()
        if observer is not None:
            observer.uninstall()
        sys.path[:] = paths_before


if __name__ == "__main__":
    need(len(sys.argv) == 4 and sys.argv[1] == "selftest", "usage:selftest FIXED_SOURCE_ROOT R23_ORIGINALS")
    print(json.dumps(selftest(Path(sys.argv[2]), Path(sys.argv[3])), **KW))

