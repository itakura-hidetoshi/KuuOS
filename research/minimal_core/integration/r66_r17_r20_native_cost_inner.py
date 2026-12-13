"""R66 R17 R20: R8 observation with explicit exact R19 typed-check contract.

Install after the original R8 import and before R8.serve. This module does
not import missing application modules, cache results, retain inputs, or do
per-call I/O. Every invocation still executes its original callable. Bare
memory_image.unpack/render and the existing ChildRestoreMemo contract remain
untouched. Saved reports are owner-thread prefixes, not completed workloads.
Replay, step, authenticate and seal always execute their originals. The seal
aliases in lifecycle_common and typed_handoff_adapter share one wrapper;
run_common's copied seal stays original and is explicitly outside that target.
Exact repeated-input counts and prospective cache gains remain NO_DATA.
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
SCHEMA = "r66-r17-r20-inner-native-cost-v1"
TYPE_WALK_FILE = "r66_r17_r20_type_walk_contract.py"
TYPE_WALK_BLOB = "d052421392bfa53ed9f4f014d249bab2a2fae0b5"

def type_walk_module():
    path = HERE.with_name(TYPE_WALK_FILE)
    data = _checked_bytes(path, TYPE_WALK_BLOB)
    spec = importlib.util.spec_from_file_location("r20_type_walk_bound", path)
    module = importlib.util.module_from_spec(spec)
    exec(compile(data, str(path), "exec", dont_inherit=True, optimize=sys.flags.optimize), vars(module))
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
    "run_common_copied_seal_original", "typed_json_module", "typed_type_check_contract_verified",
    "seal_json_contract_unchanged")
FLAGS = dict(input_or_output_retained=False, argument_values_recorded=False, keys_recorded=False,
    result_cache_created=False, original_function_results_reused=False,
    current_reads_skipped=False, qualification_results_cached=False,
    authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False)


def need(value, reason):
    if not value:
        raise ValueError("r66r17r8_native_cost:" + reason)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def sha(data):
    return hashlib.sha256(data).hexdigest()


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
    def __init__(self, root):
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
        self._type_walk = None
        self._typed_seal_original = None
        self._json_contract = None
        self._seal_fast_contract = None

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
        return ((module._json_type is fn if self._type_walk is None else self._type_walk.intact())
            and fn.__code__ is code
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
            "typed_type_check_contract_verified": (typed, self._typed_type_check,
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
        # Bind only closure state: no private keyword parameter may consume a
        # caller keyword that the original callable would receive or reject.
        def wrapper(*args, **kwargs):
            return self._invoke(label, slot, args, kwargs)
        wrapper.__name__ = "r66_r17_r8_observe_" + label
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
        need(typed is not None and self._modules.get("lifecycle_common") is not None, "R20_typed_and_core_required")
        self._type_walk = type_walk_module().TypeWalk(self.root, typed)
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
        # All original checks complete before the explicit new binding.
        self._type_walk.install()
        try:
            for slot in self._slots.values():
                if slot is not None:
                    for module, attribute in slot["bindings"]:
                        setattr(module, attribute, slot["wrapper"])
        except BaseException:
            for slot in self._slots.values():
                if slot is not None:
                    for module, attribute in slot["bindings"]:
                        if vars(module).get(attribute) is slot["wrapper"]:
                            setattr(module, attribute, slot["original"])
            self._type_walk.close()
            raise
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

    def _invoke(self, label, slot, args, kwargs):
        original, counters = slot["original"], slot["counters"]
        if os.getpid() != self.owner_pid or not self._active:
            return original(*args, **kwargs)
        if threading.get_ident() != self.owner_thread:
            self._add(counters, "foreign_thread_calls")
            return original(*args, **kwargs)
        self._add(counters, "calls")
        self._add(counters, "original_calls")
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
        failed = True
        try:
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

    def _audit(self):
        if self._type_walk is None or not self._type_walk.audit():
            self._obstruct("R20_type_walk_contract")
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
            original_functions_always_called=True, per_call_io=False,
            type_walk_contract=None if foreign or self._type_walk is None else self._type_walk.report(),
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
            seal_observation_scope=copy.deepcopy(SEAL_SCOPE),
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
        restored = self._type_walk.close() and restored if self._type_walk is not None else False
        self._active = False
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
    need(report["original_functions_always_called"] is True and report["per_call_io"] is False
         and report["outer_cycle_meters_all_observer_cost"] is True
         and report["per_call_reporting_bookkeeping_timed"] is False
         and report["complete_lifetime_claimed"] is False
         and all(report[key] is value for key, value in FLAGS.items()), "report_nonreuse_scope")
    need(set(report["targets"]) == set(TARGETS) and set(report["module_aliases"]) == set(ALIASES)
         and all(value in ("VERIFIED", "NO_DATA_NOT_IMPORTED") for value in report["module_aliases"].values())
         and type(report["source_files_checked"]) is list
         and report["source_files_checked"] == sorted(set(report["source_files_checked"]))
         and set(report["source_files_checked"]) <= set(SOURCE_PINS), "bounded_report_domain")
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
            need(counters["calls"] == counters["original_calls"]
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
    need(report["seal_observation_scope"] == SEAL_SCOPE
         and report["replay_measurement_depths"] == dict(replay_rows=0, step=0, authenticate=0),
         "bounded_replay_context_and_nonreuse_scope")
    seal = report["targets"]["seal"]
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
    type_walk_module().validate_report(report["type_walk_contract"], identity, report["installed"],
        None if previous is None else previous["type_walk_contract"])
    return dict(available_targets=available, no_data_targets=missing, scope_complete=report["scope_complete"],
        root_inclusive_cpu_ns=report["root_inclusive_cpu_ns"], summed_inclusive_cpu_ns=measured_total,
        summed_self_cpu_ns=self_total, inclusive_sum_is_not_disjoint=True,
        seal_context_partition_validated=True,
        exact_repeated_input_count=None, prospective_seal_cache_gain=None,
        original_native_oracle_executed=False, complete_lifetime_claimed=False)

