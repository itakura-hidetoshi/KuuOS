"""R66 R17 R20: actual Native R14/R20 typed-check comparison.

The original R8 worker entry, archive reads, gates, channels and effects run
unchanged. A fresh spawned interpreter owns its own exact restoration memo.
This module transfers only a frozen configuration to that interpreter, never
parent memo contents or restored results. All instrumentation is in the
existing whole-cycle cgroup. Reports describe a durable observed prefix;
an intentionally killed child does not claim a completed lifetime report.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from contextlib import contextmanager
import hashlib
import importlib
import importlib.util
import json
import multiprocessing
import multiprocessing.context
import os
from pathlib import Path
import sys
import tempfile
import threading
import time
import types

ROOT_SHA = "78697db8eae1471c7291e5d3c8d204175c529a73"
ROOT_TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
R8_MODULE = "runtime.kuuos_minimal_core_reassembly_v9_r21_r8"
R8_PATH = "runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py"
DISTILL_MODULE = "research.minimal_core.memoryos.distill_history"
DISTILL_PATH = "research/minimal_core/memoryos/distill_history.py"
BOUND_PATH = "research/minimal_core/r33_r3/bound_archive.py"
TERMINAL_PATH = "research/minimal_core/r34/terminal_read.py"
CODEC_PATH = "research/minimal_core/r23/memory_image.py"
SOURCE_PINS = {
    R8_PATH: "a32c9ab9499f9bbbc27be0d8d4660684386f5af1",
    BOUND_PATH: "d7d6f9d57e137c7df95295cef59a5a909a850bc2",
    TERMINAL_PATH: "a98d3a45974c503e73422b000c701b77ae1f207c",
    CODEC_PATH: "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
    DISTILL_PATH: "92e5a0c41d56f3ebe910813ec6c2b3575ba1cb17",
    "research/minimal_core/memoryos/inputs.py": "aca97f457aeccb2146d19eecbfed83e73f67b1d2",
}
CACHE_FILE = "r66_r17_child_exact_restore_cache.py"
COST_FILE = "r66_r17_r14_native_cost_observer.py"
COST_BLOB = "ef6edc70f2fcd93abbe4be69d73b65902ef7b283"
COMPACT_COST_FILE = "r66_r17_r20_native_cost_observer.py"
COMPACT_COST_BLOB = "4199c09144918fc6292c8a12113ebe3ff66f2095"
HERE = Path(__file__).resolve()
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
FLAGS = dict(authority=False, execution_permission=False,
             production_activation=False, current_main_certified=False,
             independent_runner_certified=False)


def need(ok, message):
    if not ok:
        raise ValueError("r66r17child:" + message)


def sha(value):
    return hashlib.sha256(value).hexdigest()


def blob(value):
    return hashlib.sha1(b"blob " + str(len(value)).encode() + b"\0" + value).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()



def expected_observer_trial(trial):
    """Finite diagnostic arms; an observer choice never selects a serializer."""
    need(trial in ("control", "candidate"), "observer_trial_domain")
    filename, pin = COMPACT_COST_FILE, COMPACT_COST_BLOB
    return dict(schema="r66-r17-r20-observer-choice-v1", trial=trial,
        observer_file=filename, observer_blob=pin, serializer_choice="NO_CHANGE",
        type_walk_choice="EXACT_R19_GUARDED",
        root_reuse_choice="EXACT_IMAGE_GROUP" if trial == "candidate" else "ORIGINAL",
        root_reuse_bytes=8*1024*1024 if trial == "candidate" else 0,
        root_reuse_entries=64 if trial == "candidate" else 0,
        diagnostic_only=True, adoption_selected=False, authority=False,
        execution_permission=False, production_activation=False)


def validate_observer_trial(choice, trial):
    expected = expected_observer_trial(trial)
    # Canonical bytes also distinguish False from 0 and reject extra fields.
    need(type(choice) is dict and raw(choice) == raw(expected), "exact_observer_trial")
    return expected


def observer_marker(directory, trial, choice, expected_sha=None):
    """Join the finite choice to the actual sealed trial marker bytes."""
    choice = validate_observer_trial(choice, trial)
    path = Path(directory) / "r66-r17-trial.json"
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and path.stat().st_size <= 131072, "observer_trial_marker_path")
    data = path.read_bytes()
    marker = json.loads(data)
    need(type(marker) is dict and marker["trial"] == trial
         and marker["serializer_choice"] == "NO_CHANGE"
         and raw(marker["observer_trial"]) == raw(choice), "observer_trial_marker_binding")
    digest = sha(data)
    need(expected_sha is None or digest == expected_sha, "observer_trial_marker_bytes")
    return choice, digest


def pinned_sources(root):
    for name, expected in SOURCE_PINS.items():
        path = root / name
        need(path.is_file() and not path.is_symlink()
             and blob(path.read_bytes()) == expected, "source_pin:" + name)


def _original_function(function, path, name):
    """Compare an imported entry to the actual pinned compiled source."""
    need(type(function) is types.FunctionType and function.__defaults__ is None
         and function.__kwdefaults__ is None and function.__closure__ is None,
         "function_shape:" + name)
    compiled = compile(path.read_bytes(), str(path), "exec", optimize=sys.flags.optimize)
    expected = [x for x in compiled.co_consts
                if isinstance(x, types.CodeType) and x.co_name == name]
    need(len(expected) == 1 and function.__code__ == expected[0]
         and function.__code__.co_filename == str(path), "function_code:" + name)


def process_identity():
    text = Path("/proc/self/stat").read_text()
    tail = text[text.rfind(")") + 2:].split()
    return dict(pid=os.getpid(), parent_pid=os.getppid(), start_ticks=int(tail[19]),
                cgroup=Path("/proc/self/cgroup").read_text().strip(),
                boot_id=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),
                thread_id=threading.get_ident())


@contextmanager
def install_spawn_redirect(root, out, kind, mode, configuration, plan_sha256,
                           child_entry, trial="candidate", *, serializer_choice,
                           serializer_plan_sha256, parse_plan_sha256, observer_trial):
    """Route only the original, pinned R8 serve target in this wrapper.

    child_entry must be a top-level function in the actual R17 __main__ file
    and delegate to run_child. The original SpawnProcess class is retained;
    start method, pipes, arguments and process ownership remain unchanged.
    """
    root, out = Path(root).resolve(), Path(out).resolve()
    need(serializer_choice == "NO_CHANGE"
         and all(type(value) is str and len(value) == 64
                 and set(value) <= set("0123456789abcdef")
                 for value in (serializer_plan_sha256, parse_plan_sha256)),
         "serializer_launch_contract")
    need(kind in ("old", "fresh") and mode in ("normal", "optimized")
         and trial in ("control", "candidate")
         and bool(sys.flags.optimize) == (mode == "optimized")
         and os.geteuid() > 0 and threading.active_count() == 1,
         "parent_scope")
    need(type(configuration) is dict and set(configuration) in
         ({"cap_bytes", "max_entries"}, {"cap_bytes", "max_entries", "audit_every"}),
         "configuration_fields")
    configuration = dict(configuration)
    configuration.setdefault("audit_every", 16)
    need(all(type(configuration[k]) is int for k in configuration)
         and 0 <= configuration["cap_bytes"] <= 16 * 1024 * 1024
         and 0 <= configuration["max_entries"] <= 128
         and configuration["audit_every"] == 16, "configuration_limits")
    need((configuration["cap_bytes"] == 0) == (configuration["max_entries"] == 0),
         "no_change_zero_allocation")
    need(type(plan_sha256) is str and len(plan_sha256) == 64,
         "frozen_plan_digest")
    need(type(child_entry) is types.FunctionType
         and child_entry.__module__ == "__main__"
         and sys.modules["__main__"].__dict__.get(child_entry.__name__) is child_entry,
         "spawn_picklable_entry")
    main_path = Path(child_entry.__code__.co_filename).resolve()
    cache_path = HERE.parent / CACHE_FILE
    need(main_path.is_file() and not main_path.is_symlink()
         and cache_path.is_file() and not cache_path.is_symlink(), "candidate_files")
    pinned_sources(root)
    observer_trial, observer_marker_sha = observer_marker(out.parents[2], trial, observer_trial)
    cost_path = HERE.parent / observer_trial["observer_file"]
    cost_blob = observer_trial["observer_blob"]
    need(cost_path.is_file() and not cost_path.is_symlink()
         and cost_path.resolve() == cost_path
         and blob(cost_path.read_bytes()) == cost_blob, "native_cost_source")
    owner = (os.getpid(), threading.get_ident())
    original = multiprocessing.context.SpawnContext.Process
    observed = dict(targets=0, unrelated_processes=0, parent_pid=owner[0],
                    parent_thread=owner[1], kind=kind, mode=mode,
                    child_cache_transferred=False, original_spawn_class_retained=True)
    config = dict(schema="r66-r17-child-launch-v1", root=str(root), out=str(out),
                  kind=kind, mode=mode, trial=trial, configuration=dict(configuration),
                  plan_sha256=plan_sha256, parent_pid=owner[0],
                  serializer_choice=serializer_choice, serializer_plan_sha256=serializer_plan_sha256,
                  parse_plan_sha256=parse_plan_sha256,
                  main_path=str(main_path), main_blob=blob(main_path.read_bytes()),
                  helper_path=str(HERE), helper_blob=blob(HERE.read_bytes()),
                  cache_path=str(cache_path), cache_blob=blob(cache_path.read_bytes()),
                  native_cost_path=str(cost_path), native_cost_blob=cost_blob,
                  observer_trial=observer_trial, observer_trial_marker_sha256=observer_marker_sha,
                  fixed_execution_root=ROOT_SHA, fixed_execution_tree=ROOT_TREE)
    config_bytes = raw(config)
    config_digest = sha(config_bytes)

    def route(*arguments, **keywords):
        target = keywords.get("target", arguments[1] if len(arguments) > 1 else None)
        if (getattr(target, "__module__", None), getattr(target, "__name__", None)) != (R8_MODULE, "serve"):
            observed["unrelated_processes"] += 1
            return original(*arguments, **keywords)
        need((os.getpid(), threading.get_ident()) == owner
             and threading.active_count() == 1, "route_owner")
        need(not arguments and set(keywords) == {"target", "args"}, "original_R8_spawn_signature")
        args = keywords["args"]
        need(type(args) is tuple and len(args) == 8 and Path(args[0][0]).resolve() == root,
             "original_R8_spawn_arguments")
        _original_function(target, root / R8_PATH, "serve")
        need(Path(sys.modules[R8_MODULE].__file__).resolve() == root / R8_PATH,
             "original_R8_import")
        need(target.__globals__ is sys.modules[R8_MODULE].__dict__, "original_R8_globals")
        observed["targets"] += 1
        need(observed["targets"] == 1, "one_Native_child_per_wrapper")
        # Existing base and pipe arguments are forwarded exactly. This adds
        # only frozen candidate metadata and creates no parent restoration memo.
        return original(target=child_entry, args=(config_bytes, config_digest, args))

    multiprocessing.context.SpawnContext.Process = staticmethod(route)
    try:
        yield observed
    finally:
        need(multiprocessing.context.SpawnContext.Process is route, "spawn_factory_identity")
        multiprocessing.context.SpawnContext.Process = original


def intercept_spawns(*, entry, root, out, mode, kind, config, plan_sha256, trial,
                     serializer_choice, serializer_plan_sha256, parse_plan_sha256, observer_trial):
    return install_spawn_redirect(root, out, kind, mode, config, plan_sha256, entry, trial,
        serializer_choice=serializer_choice, serializer_plan_sha256=serializer_plan_sha256,
        parse_plan_sha256=parse_plan_sha256, observer_trial=observer_trial)


class OriginalArchiveObservation:
    """NO_CHANGE control: original return values, observation counters only."""
    def __init__(self, bound):
        self.bound = bound
        self.original = bound.Archive.restore
        self.owner = (os.getpid(), threading.get_ident())
        self.calls = self.original_cpu_ns = self.total_cpu_ns = self.exceptions = 0
        self.input_bytes_total = self.output_bytes_total = 0
        self.by_key = {}
        self.wrapper = None

    def __call__(self, archive, key):
        start = time.process_time_ns()
        self.calls += 1
        result = None
        original_start = time.process_time_ns()
        try:
            result = self.original(archive, key)
            return result
        except BaseException:
            self.exceptions += 1
            raise
        finally:
            self.original_cpu_ns += time.process_time_ns() - original_start
            self.total_cpu_ns += time.process_time_ns() - start
            if type(result) is bytes:
                self.output_bytes_total += len(result)
            if type(key) is str and (key in self.by_key or len(self.by_key) < 32):
                self.by_key[key] = self.by_key.get(key, 0) + 1
            if type(archive) is self.bound.Archive:
                attributes = object.__getattribute__(archive, "__dict__")
                image = attributes.get("_image_bytes")
                inventory = attributes.get("_inventory_bytes")
                if type(image) is type(inventory) is bytes:
                    self.input_bytes_total += len(image) + len(inventory)

    def install(self):
        def wrapper(archive, key):
            return self(archive, key)
        self.wrapper = wrapper
        self.bound.Archive.restore = wrapper
        return self

    def uninstall(self):
        if self.bound.Archive.restore is self.wrapper:
            self.bound.Archive.restore = self.original
            return True
        return False

    def clear(self):
        return None

    def report(self):
        return dict(calls=self.calls, hits=0, misses=0, bypasses=self.calls,
                    original_calls=self.calls, original_cpu_ns=self.original_cpu_ns,
                    total_cpu_ns=self.total_cpu_ns, exceptions=self.exceptions,
                    guard_cpu_ns=0, recheck_calls=0, recheck_cpu_ns=0, evictions=0,
                    entries=0, accounted_cache_bytes=0, peak_accounted_cache_bytes=0,
                    input_bytes_total=self.input_bytes_total, output_bytes_total=self.output_bytes_total,
                    by_key=dict(self.by_key), owner_pid=self.owner[0], owner_thread=self.owner[1],
                    no_change_original_only=True, results_cached=False,
                    observer_metadata_is_not_cache_allocation=True)


class DistillObservation:
    """Call the exact original function every time; retain no result objects."""
    def __init__(self, module):
        self.module = module
        self.original = module.restore
        self.owner = (os.getpid(), threading.get_ident())
        self.calls = self.original_cpu_ns = self.total_cpu_ns = self.errors = 0
        self.input_bytes = self.other_shapes = 0
        self.groups = {}
        self.overflow_groups = 0
        self.max_groups = 8

    def __call__(self, *arguments, **keywords):
        started = time.process_time_ns()
        self.calls += 1
        if len(arguments) == 3 and not keywords and type(arguments[0]) is bytes:
            self.input_bytes += len(arguments[0])
            digest = sha(arguments[0])
            if digest in self.groups:
                self.groups[digest]["calls"] += 1
            elif len(self.groups) < self.max_groups:
                self.groups[digest] = dict(calls=1, input_bytes=len(arguments[0]))
            else:
                self.overflow_groups += 1
        else:
            self.other_shapes += 1
        original_start = time.process_time_ns()
        try:
            return self.original(*arguments, **keywords)
        except BaseException:
            self.errors += 1
            raise
        finally:
            self.original_cpu_ns += time.process_time_ns() - original_start
            self.total_cpu_ns += time.process_time_ns() - started

    def report(self):
        return dict(calls=self.calls, original_calls=self.calls,
                    original_cpu_ns=self.original_cpu_ns, total_cpu_ns=self.total_cpu_ns,
                    exceptions=self.errors, input_bytes_total=self.input_bytes,
                    unsupported_shapes=self.other_shapes, digest_groups=dict(self.groups),
                    overflow_groups=self.overflow_groups, digest_group_cap=self.max_groups,
                    input_identity_by_digest_only=True, exact_reuse_count_certified=False,
                    output_objects_retained=False, results_cached=False,
                    input_bytes_retained=False, current_reads_skipped=False)


CHECKPOINT_INTERVAL_NS = 3_000_000_000
CHECKPOINT_POLICY = dict(minimum_interval_ns=CHECKPOINT_INTERVAL_NS,
    global_interval=True, first_admin_and_read_attempts_recorded=True,
    before_original_serve_recorded=True, terminal_attempted=True,
    snapshots_before_original_send=True, before_send_is_delivery_proof=False,
    limit_records=128, limit_bytes=2 * 1024 * 1024,
    reserved_obstruction_and_terminal_records=2, reserved_bytes=128 * 1024)


def _payload_view(value, arguments, keywords):
    """Inspect the same byte slice; never replace the forwarded arguments."""
    view = memoryview(value)
    if view.itemsize > 1:
        view = view.cast("B")
    offset = arguments[0] if arguments else keywords.get("offset", 0)
    size = arguments[1] if len(arguments) > 1 else keywords.get("size")
    if size is None:
        size = view.nbytes - offset
    return view[offset:offset + size]


class Checkpoints:
    """Low-density prefixes; capacity exhaustion never replaces real IPC.

    Every send attempt and every successfully returned original send is
    counted. Full snapshots occur only at initial/first-channel boundaries,
    then globally at least three seconds apart, and at termination. Two
    record slots and 128 KiB remain reserved for a compact obstruction and
    terminal row. Capacity exhaustion becomes a durable audit refusal;
    original send_bytes calls continue. Unrelated filesystem errors are not
    silently swallowed, because an unmarked failed logger could mislead the
    saved-prefix audit after a genuine kill.
    """
    def __init__(self, out, config, identity, archive, distill, *, native_cost=None, clock_ns=None):
        self.archive, self.distill = archive, distill
        self.native_cost = native_cost
        self.config, self.identity = config, identity
        self.clock_ns = time.monotonic_ns if clock_ns is None else clock_ns
        self.sequence = self.bytes = self.own_cpu_ns = 0
        self.truncated = False
        self.obstruction = None
        self.limit_records = CHECKPOINT_POLICY["limit_records"]
        self.limit_bytes = CHECKPOINT_POLICY["limit_bytes"]
        self.reserve_records = CHECKPOINT_POLICY["reserved_obstruction_and_terminal_records"]
        self.reserve_bytes = CHECKPOINT_POLICY["reserved_bytes"]
        self.last_snapshot_ns = None
        self.terminal_written = False
        self.original_entry_started = False
        self.ipc_attempted = dict(read=0, admin=0)
        self.ipc_forwarded = dict(read=0, admin=0)
        self.ipc_forwarded_bytes = dict(read=0, admin=0)
        self.ipc_failed = dict(read=0, admin=0)
        self.ipc_snapshot_records = self.sampling_skipped_records = self.obstruction_skipped_records = 0
        self.fsync_calls = 0
        self.path = Path(out) / ("r66-r17-child-" + config["mode"] + "-" + str(identity["pid"]) + ".jsonl")
        self.file = self.path.open("xb", buffering=0)

    def _record(self, event, payload, arguments, keywords, terminal, reason, now, compact=False):
        archive, distill = self.archive.report(), self.distill.report()
        if compact:
            # Keep every scalar consumed by the original exact-cache audit;
            # omit only detailed samples/key/group maps and arbitrary extras.
            keys = ("calls", "hits", "misses", "bypasses", "original_calls", "original_cpu_ns",
                "recheck_calls", "recheck_cpu_ns", "total_cpu_ns", "guard_cpu_ns", "exceptions",
                "evictions", "overflows", "entries", "accounted_cache_bytes", "peak_accounted_cache_bytes",
                "input_bytes_total", "output_bytes_total", "owner_pid", "owner_thread", "caller_pid",
                "caller_thread", "foreign_owner", "no_change_original_only", "results_cached",
                "key_uses_exact_bytes", "output_immutable_bytes", "key_uses_digest_equality",
                "inherited_cache_reuse", "current_reads_skipped", "qualification_results_cached")
            archive = {key: archive[key] for key in keys if key in archive}
            keys = ("calls", "original_calls", "original_cpu_ns", "total_cpu_ns", "exceptions",
                "input_bytes_total", "unsupported_shapes", "overflow_groups", "digest_group_cap",
                "input_identity_by_digest_only", "exact_reuse_count_certified", "output_objects_retained",
                "results_cached", "input_bytes_retained", "current_reads_skipped")
            distill = {key: distill[key] for key in keys if key in distill}
        digest = None
        if payload is not None and not compact:
            try:
                digest = sha(_payload_view(payload, arguments, keywords))
            except (TypeError, ValueError, BufferError, IndexError):
                # A rejected original call must retain its original error.
                # This fingerprint is not an argument-validation substitute.
                pass
        is_ipc = event in ("read_before_send", "admin_before_send")
        return dict(schema="r66-r17-r3-child-prefix-v1", sequence=self.sequence,
            event=event, terminal=terminal, identity=self.identity,
            kind=self.config["kind"], mode=self.config["mode"], trial=self.config["trial"],
            fixed_execution_root=ROOT_SHA, fixed_execution_tree=ROOT_TREE,
            plan_sha256=self.config["plan_sha256"], configuration=self.config["configuration"],
            serializer_choice=self.config.get("serializer_choice"),
            serializer_plan_sha256=self.config.get("serializer_plan_sha256"),
            parse_plan_sha256=self.config.get("parse_plan_sha256"),
            candidate_main_blob=self.config["main_blob"], candidate_helper_blob=self.config["helper_blob"],
            candidate_cache_blob=self.config["cache_blob"], source_pins=SOURCE_PINS,
            observer_trial=self.config["observer_trial"],
            observer_trial_marker_sha256=self.config["observer_trial_marker_sha256"],
            archive=archive, distill=distill,
            native_cost=None if self.native_cost is None else self.native_cost.report(),
            native_cost_observer_blob=self.config.get("native_cost_blob"),
            monotonic_ns=now, process_cpu_ns=time.process_time_ns(),
            checkpoint_cpu_ns_before=self.own_cpu_ns, ipc_payload_sha256=digest,
            checkpoint_policy=CHECKPOINT_POLICY, schedule_reason=reason,
            ipc_attempted=dict(self.ipc_attempted), ipc_forwarded=dict(self.ipc_forwarded),
            ipc_forwarded_bytes=dict(self.ipc_forwarded_bytes), ipc_failed=dict(self.ipc_failed),
            ipc_in_flight=sum(self.ipc_attempted.values()) - sum(self.ipc_forwarded.values()) - sum(self.ipc_failed.values()),
            ipc_snapshot_records=self.ipc_snapshot_records + int(is_ipc),
            sampling_skipped_records=self.sampling_skipped_records,
            obstruction_skipped_records=self.obstruction_skipped_records,
            forwarded_counts_require_original_return=True, pre_send_is_delivery_proof=False,
            prefix_only=True, complete_lifetime_claimed=False,
            cache_owner_is_native_child=True, parent_cache_inherited=False, restored_results_transferred=False,
            original_native_entry_called=self.original_entry_started,
            original_current_reads_retained=True, qualification_results_cached=False,
            snapshot_limit_records=self.limit_records, snapshot_limit_bytes=self.limit_bytes,
            snapshot_truncated=self.truncated, observation_obstruction=self.obstruction,
            snapshot_report_compact=compact, **FLAGS)

    def _write(self, record):
        value = raw(record)
        need(self.sequence < self.limit_records and self.bytes + len(value) <= self.limit_bytes,
             "reserved_snapshot_capacity_invariant")
        need(self.file.write(value) == len(value), "complete_snapshot_write")
        os.fsync(self.file.fileno())
        self.fsync_calls += 1
        self.bytes += len(value)
        self.sequence += 1
        self.last_snapshot_ns = record["monotonic_ns"]
        if record["event"] in ("read_before_send", "admin_before_send"):
            self.ipc_snapshot_records += 1
        if record["terminal"]:
            self.terminal_written = True

    def _obstruct(self, reason, now):
        if self.obstruction is not None:
            return
        self.truncated = True
        self.obstruction = reason
        record = self._record("observation_obstruction", None, (), {}, False, "obstruction", now, compact=True)
        # This fixed scalar-only schema is well below the reserved 128 KiB;
        # it retains identities, source pins, exact counters and purity flags.
        self._write(record)

    def append(self, event, payload=None, terminal=False, *, arguments=(), keywords=None,
               reason=None, now=None):
        started = time.process_time_ns()
        keywords = {} if keywords is None else keywords
        now = self.clock_ns() if now is None else now
        try:
            if terminal:
                if self.terminal_written:
                    return
                record = self._record(event, None, (), {}, True, "terminal", now, compact=self.truncated)
                if self.bytes + len(raw(record)) > self.limit_bytes:
                    self._obstruct("snapshot_terminal_byte_limit", now)
                    record = self._record(event, None, (), {}, True, "terminal", now, compact=True)
                self._write(record)
                return
            is_ipc = event in ("read_before_send", "admin_before_send")
            if self.obstruction is not None:
                if is_ipc:
                    self.obstruction_skipped_records += 1
                return
            if self.sequence >= self.limit_records - self.reserve_records:
                if is_ipc:
                    self.obstruction_skipped_records += 1
                self._obstruct("snapshot_record_limit", now)
                return
            record = self._record(event, payload, arguments, keywords, False,
                                  reason or "initial", now)
            if self.bytes + len(raw(record)) > self.limit_bytes - self.reserve_bytes:
                if is_ipc:
                    self.obstruction_skipped_records += 1
                self._obstruct("snapshot_byte_limit", now)
                return
            self._write(record)
        finally:
            self.own_cpu_ns += time.process_time_ns() - started

    def before_send(self, channel, value, arguments, keywords):
        self.ipc_attempted[channel] += 1
        if self.obstruction is not None:
            self.obstruction_skipped_records += 1
            return
        now = self.clock_ns()
        first = self.ipc_attempted[channel] == 1
        if first or self.last_snapshot_ns is None or now - self.last_snapshot_ns >= CHECKPOINT_INTERVAL_NS:
            self.append(channel + "_before_send", value, arguments=arguments, keywords=keywords,
                        reason="first_channel" if first else "interval", now=now)
        else:
            self.sampling_skipped_records += 1

    def send_returned(self, channel, value, arguments, keywords):
        self.ipc_forwarded[channel] += 1
        self.ipc_forwarded_bytes[channel] += _payload_view(value, arguments, keywords).nbytes
        if self.ipc_forwarded[channel] == 1 and hasattr(self, "active_inference"):
            self.active_inference.after_send(self, channel)

    def send_failed(self, channel):
        self.ipc_failed[channel] += 1

    def close(self):
        self.file.close()


class ObservedPipe:
    def __init__(self, original, checkpoints, channel):
        self.original, self.checkpoints, self.channel = original, checkpoints, channel

    def __getattr__(self, name):
        return getattr(self.original, name)

    def send_bytes(self, value, *arguments, **keywords):
        # Every original call receives the original object and exact optional
        # arguments. Sparse pre-send snapshots do not claim successful IPC.
        self.checkpoints.before_send(self.channel, value, arguments, keywords)
        try:
            result = self.original.send_bytes(value, *arguments, **keywords)
        except BaseException:
            self.checkpoints.send_failed(self.channel)
            raise
        self.checkpoints.send_returned(self.channel, value, arguments, keywords)
        return result


def run_child(config_bytes, config_digest, original_args=None):
    if original_args is None:
        need(type(config_digest) is tuple and len(config_digest) == 2,
             "entry_forwarding_signature")
        config_digest, original_args = config_digest
    need(type(config_bytes) is bytes and sha(config_bytes) == config_digest,
         "launch_configuration_bytes")
    config = json.loads(config_bytes)
    need(raw(config) == config_bytes and config["schema"] == "r66-r17-child-launch-v1",
         "launch_configuration_encoding")
    observer_trial, _ = observer_marker(Path(config["out"]).resolve().parents[2],
        config["trial"], config["observer_trial"], config["observer_trial_marker_sha256"])
    root = Path(config["root"]).resolve()
    identity = process_identity()
    need(os.getpid() != config["parent_pid"] and os.getppid() == config["parent_pid"]
         and os.geteuid() > 0 and threading.active_count() == 1
         and multiprocessing.get_start_method() == "spawn"
         and bool(sys.flags.optimize) == (config["mode"] == "optimized"),
         "fresh_spawn_owner")
    need(type(original_args) is tuple and len(original_args) == 8
         and Path(original_args[0][0]).resolve() == root, "child_original_arguments")
    for key in ("main", "helper", "cache", "native_cost"):
        path = Path(config[key + "_path"])
        need(path.is_file() and not path.is_symlink()
             and blob(path.read_bytes()) == config[key + "_blob"], "candidate_pin:" + key)
    need(Path(config["helper_path"]).resolve() == HERE, "candidate_helper_identity")
    pinned_sources(root)
    runtime = importlib.import_module(R8_MODULE)
    bound = importlib.import_module("bound_archive")
    terminal = importlib.import_module("terminal_read")
    distill_module = importlib.import_module(DISTILL_MODULE)
    for module, name in ((runtime, R8_PATH), (bound, BOUND_PATH),
                         (terminal, TERMINAL_PATH), (terminal.codec, CODEC_PATH),
                         (distill_module, DISTILL_PATH)):
        need(Path(module.__file__).resolve() == root / name, "child_module_identity:" + name)
    _original_function(runtime.serve, root / R8_PATH, "serve")
    _original_function(distill_module.restore, root / DISTILL_PATH, "restore")
    need(runtime.AuthenticatedArchive is terminal.AuthenticatedArchive
         and terminal.Archive is bound.Archive, "child_archive_aliases")
    cache_path = Path(config["cache_path"])
    spec = importlib.util.spec_from_file_location("r66_r17_child_exact_restore_cache", cache_path)
    cache_module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = cache_module
    spec.loader.exec_module(cache_module)
    if config["configuration"]["cap_bytes"] == 0:
        need(config["configuration"]["max_entries"] == 0, "no_change_entries")
        memo = OriginalArchiveObservation(bound)
    else:
        memo = cache_module.ChildRestoreMemo(bound, terminal.codec, **config["configuration"])
    cost_path = Path(config["native_cost_path"])
    need(cost_path.resolve() == HERE.parent / observer_trial["observer_file"]
         and config["native_cost_blob"] == observer_trial["observer_blob"], "native_cost_fixed_source")
    cost_bytes = cost_path.read_bytes()
    need(blob(cost_bytes) == observer_trial["observer_blob"], "selected_observer_exact_bytes")
    cost_spec = importlib.util.spec_from_file_location("r66_r17_r20_selected_native_observer", cost_path)
    cost_module = importlib.util.module_from_spec(cost_spec)
    sys.modules[cost_spec.name] = cost_module
    exec(compile(cost_bytes, str(cost_path), "exec", dont_inherit=True,
                 optimize=sys.flags.optimize), vars(cost_module))
    need(config["serializer_choice"] == "NO_CHANGE", "child_serializer_choice")
    context = dict(trial=config["trial"], kind=config["kind"], mode=config["mode"],
        serializer_plan_sha256=config["serializer_plan_sha256"],
        child_plan_sha256=config["plan_sha256"], parse_plan_sha256=config["parse_plan_sha256"])
    native_cost = cost_module.NativeCostObserver(root,
        serializer_choice=config["serializer_choice"], context=context).install()
    memo.install()
    observation = DistillObservation(distill_module)
    distill_module.restore = observation
    checkpoints = Checkpoints(config["out"], config, identity, memo, observation, native_cost=native_cost)
    active_path = HERE.parent / "r66_r17_r16_active_observation.py"
    active_bytes = active_path.read_bytes()
    need(active_path.is_file() and not active_path.is_symlink()
         and blob(active_bytes) == "64c5758873164c33aa6d7db165419c0f77dec724", "R16_active_source")
    spec_active = importlib.util.spec_from_file_location("r66_r17_r16_active", active_path)
    active = importlib.util.module_from_spec(spec_active)
    exec(compile(active_bytes, str(active_path), "exec", dont_inherit=True,
                 optimize=sys.flags.optimize), vars(active))
    checkpoints.active_inference = active.ActiveObservation(config, identity)
    args = list(original_args)
    args[6] = ObservedPipe(args[6], checkpoints, "read")
    args[7] = ObservedPipe(args[7], checkpoints, "admin")
    failed = True
    try:
        checkpoints.append("before_original_serve")
        checkpoints.original_entry_started = True
        result = runtime.serve(*args)
        failed = False
        return result
    finally:
        try:
            checkpoints.append("original_serve_exception" if failed else "original_serve_returned",
                               terminal=True)
        finally:
            if distill_module.restore is observation:
                distill_module.restore = observation.original
            try:
                native_cost.uninstall()
            finally:
                memo.uninstall()
                memo.clear()
                checkpoints.close()


def _validate_checkpoint_schedule(records, *, allow_obstruction=False):
    """Audit saved counters and scheduling; a pre-send row is not delivery."""
    seen_channels, previous, snapshots = set(), None, 0
    need(1 <= len(records) <= CHECKPOINT_POLICY["limit_records"], "checkpoint_record_bound")
    if not allow_obstruction:
        need(records[0]["event"] == "before_original_serve", "initial_checkpoint_retained")
    for index, row in enumerate(records):
        need(row["sequence"] == index and row["checkpoint_policy"] == CHECKPOINT_POLICY
             and row["snapshot_limit_records"] == CHECKPOINT_POLICY["limit_records"]
             and row["snapshot_limit_bytes"] == CHECKPOINT_POLICY["limit_bytes"]
             and row["forwarded_counts_require_original_return"] is True
             and row["pre_send_is_delivery_proof"] is False, "checkpoint_policy_binding")
        is_ipc = row["event"] in ("admin_before_send", "read_before_send")
        if is_ipc:
            snapshots += 1
        mappings = ("ipc_attempted", "ipc_forwarded", "ipc_forwarded_bytes", "ipc_failed")
        need(all(type(row[name]) is dict and set(row[name]) == {"admin", "read"}
                 and all(type(v) is int and v >= 0 for v in row[name].values()) for name in mappings),
             "ipc_counter_shape")
        counters = ("ipc_in_flight", "ipc_snapshot_records", "sampling_skipped_records", "obstruction_skipped_records")
        need(all(type(row[name]) is int and row[name] >= 0 for name in counters)
             and row["ipc_snapshot_records"] == snapshots
             and sum(row["ipc_attempted"].values()) == sum(row["ipc_forwarded"].values())
                 + sum(row["ipc_failed"].values()) + row["ipc_in_flight"]
             and sum(row["ipc_attempted"].values()) == snapshots + row["sampling_skipped_records"]
                 + row["obstruction_skipped_records"]
             and row["ipc_in_flight"] in (0, 1), "ipc_prefix_accounting")
        need(not row["terminal"] or index == len(records) - 1, "terminal_is_last_checkpoint")
        if is_ipc:
            channel = row["event"].split("_", 1)[0]
            need(row["ipc_in_flight"] == 1, "before_send_has_inflight_call")
            if row["schedule_reason"] == "first_channel":
                need(channel not in seen_channels and row["ipc_attempted"][channel] == 1,
                     "first_channel_checkpoint")
                seen_channels.add(channel)
            else:
                need(row["schedule_reason"] == "interval" and channel in seen_channels
                     and previous is not None and row["monotonic_ns"] - previous["monotonic_ns"]
                     >= CHECKPOINT_INTERVAL_NS, "global_checkpoint_interval")
        elif row["event"] == "before_original_serve":
            need(index == 0 and row["schedule_reason"] == "initial" and row["ipc_in_flight"] == 0
                 and sum(row["ipc_attempted"].values()) == 0, "initial_checkpoint_counters")
        elif row["terminal"]:
            need(row["schedule_reason"] == "terminal" and row["ipc_in_flight"] == 0
                 and row["event"] in ("original_serve_exception", "original_serve_returned"),
                 "terminal_checkpoint_counters")
        else:
            need(allow_obstruction and row["event"] == "observation_obstruction"
                 and row["schedule_reason"] == "obstruction", "unexpected_checkpoint_event")
        if not allow_obstruction:
            need(row["snapshot_truncated"] is False and row["observation_obstruction"] is None
                 and row["snapshot_report_compact"] is False and row["obstruction_skipped_records"] == 0,
                 "observation_obstruction_not_certified")
        if previous is not None:
            need(row["monotonic_ns"] >= previous["monotonic_ns"]
                 and all(row[name][channel] >= previous[name][channel]
                         for name in mappings for channel in ("admin", "read"))
                 and all(row[name] >= previous[name] for name in
                         ("ipc_snapshot_records", "sampling_skipped_records", "obstruction_skipped_records")),
                 "ipc_counter_monotonicity")
        previous = row


def audit_prefixes(out, mode, kind, plan_sha256, configuration, trial="candidate", *,
                   serializer_choice, serializer_plan_sha256, parse_plan_sha256):
    """Bind child records to the original qualification oracle's live PID."""
    out = Path(out)
    configuration = dict(configuration)
    configuration.setdefault("audit_every", 16)
    need(kind in ("old", "fresh") and mode in ("normal", "optimized"), "oracle_context_scope")
    observer_trial, observer_marker_sha = observer_marker(
        out.parents[2], trial, expected_observer_trial(trial))
    need(serializer_choice == "NO_CHANGE", "observer_experiment_original_serializer")
    context_directory = out / ("r53-" + mode)
    expected_contexts = ["context-" + str(i) + ".json" for i in range(2 if kind == "old" else 3)]
    need(sorted(path.name for path in context_directory.glob("context-*.json")) == expected_contexts,
         "exact_original_context_domain")
    contexts = [json.loads((context_directory / name).read_bytes()) for name in expected_contexts]
    scopes = [row["scope"] for row in contexts]
    need(all(scope == scopes[0] for scope in scopes), "oracle_same_native_scope")
    scope = scopes[0]
    worker = scope["worker_identity"]
    filename = "r66-r17-child-" + mode + "-" + str(worker["pid"]) + ".jsonl"
    paths = sorted(out.glob("r66-r17-child-" + mode + "-*.jsonl"))
    need([path.name for path in paths] == [filename], "one_expected_child_prefix")
    data = paths[0].read_bytes()
    need(data.endswith(b"\n"), "complete_snapshot_lines")
    records = [json.loads(line) for line in data.splitlines()]
    need(2 <= len(records) <= 128 and len(data) <= 2 * 1024 * 1024, "bounded_snapshot_file")
    _validate_checkpoint_schedule(records)
    current_candidate_blobs = {
        "candidate_helper_blob": blob(HERE.read_bytes()),
        "candidate_cache_blob": blob((HERE.parent / CACHE_FILE).read_bytes()),
        "candidate_main_blob": blob((HERE.parent / "r66_r17_r32_native_child_restoration.py").read_bytes()),
    }
    previous = None
    for index, row in enumerate(records):
        identity = row["identity"]
        need(row["schema"] == "r66-r17-r3-child-prefix-v1" and row["sequence"] == index
             and row["kind"] == kind and row["mode"] == mode
             and row["trial"] == trial
             and row["plan_sha256"] == plan_sha256 and row["configuration"] == configuration
             and row["serializer_choice"] == serializer_choice
             and row["serializer_plan_sha256"] == serializer_plan_sha256
             and row["parse_plan_sha256"] == parse_plan_sha256
             and row["source_pins"] == SOURCE_PINS
             and row["fixed_execution_root"] == ROOT_SHA and row["fixed_execution_tree"] == ROOT_TREE
             and identity["pid"] == worker["pid"]
             and identity["start_ticks"] == worker["start_ticks"]
             and identity["cgroup"] == worker["cgroup"]
             and identity["boot_id"] == scope["boot_id"]
             and identity["parent_pid"] == scope["root_identity"]["pid"], "native_prefix_binding")
        need(all(row[key] == expected for key, expected in current_candidate_blobs.items())
             and raw(row["observer_trial"]) == raw(observer_trial)
             and row["observer_trial_marker_sha256"] == observer_marker_sha
             and row["native_cost_observer_blob"] == observer_trial["observer_blob"]
             and row["native_cost"]["observer_blob"] == observer_trial["observer_blob"],
             "current_candidate_source_binding")
        need(all(row[key] == expected for key, expected in FLAGS.items())
             and row["cache_owner_is_native_child"] is row["original_current_reads_retained"] is True
             and row["parent_cache_inherited"] is row["restored_results_transferred"]
             is row["qualification_results_cached"] is row["snapshot_truncated"] is False,
             "native_prefix_scope")
        need(row["prefix_only"] is True and row["complete_lifetime_claimed"] is False,
             "saved_prefix_not_complete_lifetime")
        a = row["archive"]
        need(a["peak_accounted_cache_bytes"] <= configuration["cap_bytes"]
             and a["entries"] <= configuration["max_entries"], "child_cache_budget")
        counters = ("calls", "hits", "misses", "bypasses", "original_calls",
                    "recheck_calls", "exceptions", "entries", "accounted_cache_bytes",
                    "peak_accounted_cache_bytes")
        need(all(type(a[key]) is int and a[key] >= 0 for key in counters)
             and a["accounted_cache_bytes"] <= a["peak_accounted_cache_bytes"]
             and a["owner_pid"] == identity["pid"]
             and a["owner_thread"] == identity["thread_id"], "child_counter_and_owner_shape")
        if configuration["cap_bytes"] == 0:
            need(a["calls"] == a["bypasses"] == a["original_calls"]
                 and a["hits"] == a["misses"] == a["recheck_calls"]
                 == a["entries"] == a["accounted_cache_bytes"]
                 == a["peak_accounted_cache_bytes"] == 0
                 and a["no_change_original_only"] is True and a["results_cached"] is False,
                 "no_change_original_call_accounting")
        else:
            # Capacity bypasses can happen either before lookup or after a
            # miss. Do not double-count post-miss overflows as new calls.
            early_overflows = a["calls"] - a["hits"] - a["misses"] - a["bypasses"]
            need(type(a["overflows"]) is int and 0 <= early_overflows <= a["overflows"] <= a["calls"]
                 and a["original_calls"] == a["calls"] - a["hits"] + a["recheck_calls"]
                 and a["recheck_calls"] == (1 + a["hits"] // configuration["audit_every"]
                                             if a["hits"] else 0)
                 and a["key_uses_exact_bytes"] is a["output_immutable_bytes"] is True
                 and a["key_uses_digest_equality"] is a["inherited_cache_reuse"]
                 is a["current_reads_skipped"] is a["qualification_results_cached"] is False,
                 "exact_cache_call_accounting")
        need(row["distill"]["calls"] == row["distill"]["original_calls"]
             and row["distill"]["results_cached"] is False, "distill_observation_only")
        if previous is not None:
            need(row["monotonic_ns"] >= previous["monotonic_ns"]
                 and row["process_cpu_ns"] >= previous["process_cpu_ns"]
                 and a["calls"] >= previous["archive"]["calls"]
                 and row["distill"]["calls"] >= previous["distill"]["calls"],
                 "prefix_monotonicity")
        previous = row
    need(any(row["event"] == "admin_before_send" for row in records), "actual_native_admin_reply")
    last = records[-1]
    need(last["ipc_forwarded"]["admin"] >= 1 and last["ipc_forwarded"]["read"] >= 1,
         "original_ipc_success_observed_in_saved_prefix")
    need(last["archive"]["calls"] >= 53 and last["archive"]["original_calls"] >= 25,
         "actual_archive_constructor_calls")
    return dict(path=filename, sha256=sha(data), records=len(records), bytes=len(data),
                native_scope=scope, latest=last, qualification_oracle_pid_bound=True,
                peak_accounted_cache_bytes=max(row["archive"]["peak_accounted_cache_bytes"] for row in records),
                entries=max(row["archive"]["entries"] for row in records),
                archive_calls=last["archive"]["calls"], distill_calls=last["distill"]["calls"],
                saved_prefix_only=True, complete_lifetime_claimed=False,
                ipc_attempted=last["ipc_attempted"], ipc_forwarded=last["ipc_forwarded"],
                ipc_forwarded_bytes=last["ipc_forwarded_bytes"], ipc_failed=last["ipc_failed"],
                sampling_skipped_records=last["sampling_skipped_records"],
                checkpoint_policy=CHECKPOINT_POLICY,
                original_serve_terminal_observed=last["terminal"],
                **FLAGS)


def audit_child_reports(root, out, mode, kind, expected_config, expected_plan_sha,
                        expected_trial, parent_pid, *, serializer_choice,
                        serializer_plan_sha256, parse_plan_sha256):
    root = Path(root).resolve()
    pinned_sources(root)
    result = audit_prefixes(out, mode, kind, expected_plan_sha, expected_config, expected_trial,
        serializer_choice=serializer_choice, serializer_plan_sha256=serializer_plan_sha256,
        parse_plan_sha256=parse_plan_sha256)
    need(result["latest"]["identity"]["parent_pid"] == parent_pid,
         "expected_wrapper_pid")
    return result


def observer_choice_selftest():
    """Configuration refusal tests only; no Native run or qualification."""
    rejected = []
    for trial in ("control", "candidate"):
        choice = expected_observer_trial(trial)
        need(validate_observer_trial(choice, trial) == choice, "observer_choice_positive")
        for field, value in (("trial", "wrong"), ("observer_blob", "0" * 40),
                ("observer_file", "wrong.py"), ("serializer_choice", "SCOPED_FLAT_CHECKED"),
                ("diagnostic_only", False), ("adoption_selected", True),
                ("authority", 0), ("additional_field", False)):
            changed = dict(choice)
            changed[field] = value
            try:
                validate_observer_trial(changed, trial)
            except ValueError:
                rejected.append(trial + ":" + field)
            else:
                need(False, "altered_observer_choice_accepted")
        with tempfile.TemporaryDirectory(prefix="r18-observer-marker-test-") as temporary:
            directory = Path(temporary).resolve()
            path = directory / "r66-r17-trial.json"
            marker = dict(trial=trial, serializer_choice="NO_CHANGE", observer_trial=choice)
            path.write_bytes(raw(marker))
            observed, digest = observer_marker(directory, trial, choice)
            need(observed == choice and observer_marker(directory, trial, choice, digest)
                 == (choice, digest), "observer_marker_positive")
            marker["mechanism_test_change"] = True
            path.write_bytes(raw(marker))
            try:
                observer_marker(directory, trial, choice, digest)
            except ValueError:
                rejected.append(trial + ":marker_changed")
            else:
                need(False, "changed_marker_bytes_accepted")
    return dict(status="PASS", rejected_cases=rejected, mechanism_only=True,
        native_execution_performed=False, qualification_certified=False)


def observer_selftest():
    """Mechanism tests with actual Pipe I/O and an explicit test clock.

    The report providers below are instrumentation fixtures only. No Native
    archive, qualification result or Native certification is manufactured.
    """
    class Clock:
        def __init__(self):
            self.value = 1_000_000_000
        def __call__(self):
            return self.value

    class Report:
        def __init__(self, padding=0):
            self.padding = padding
            self.report_calls = 0
        def report(self):
            self.report_calls += 1
            return dict(calls=0, original_calls=0, results_cached=False,
                        mechanism_padding="x" * self.padding)

    def exercise(directory, label, count, step, padding=0, original_error=False):
        out = Path(directory) / label
        out.mkdir()
        clock = Clock()
        archive, distill = Report(padding), Report()
        identity = process_identity()
        configuration = dict(cap_bytes=0, max_entries=0, audit_every=16)
        config = dict(mode="normal", kind="old", trial="control", configuration=configuration,
                      plan_sha256="0" * 64, main_blob="0" * 40,
                      helper_blob=blob(HERE.read_bytes()), cache_blob="0" * 40,
                      observer_trial=expected_observer_trial("control"),
                      observer_trial_marker_sha256="0" * 64)
        snapshots = Checkpoints(out, config, identity, archive, distill, clock_ns=clock)
        channels = {name: multiprocessing.Pipe(duplex=False) for name in ("read", "admin")}
        pipes = {name: ObservedPipe(pair[1], snapshots, name) for name, pair in channels.items()}
        counts, byte_counts = dict(read=0, admin=0), dict(read=0, admin=0)
        original_return_values_equal = True
        snapshots.append("before_original_serve")
        snapshots.original_entry_started = True
        try:
            for index in range(count):
                clock.value += step
                channel = "admin" if index % 17 == 0 else "read"
                value = bytes(range(64))
                shape = index % 4
                arguments = () if shape == 0 else (5, 11) if shape == 1 else (7,) if shape == 2 else ()
                keywords = dict(offset=9, size=13) if shape == 3 else {}
                expected = bytes(_payload_view(value, arguments, keywords))
                result = pipes[channel].send_bytes(value, *arguments, **keywords)
                original_return_values_equal &= result is None
                actual = channels[channel][0].recv_bytes()
                need(actual == expected, "mechanism_forwarded_slice_unchanged")
                counts[channel] += 1
                byte_counts[channel] += len(actual)
            if original_error:
                try:
                    channels["read"][1].send_bytes(b"abc", -1)
                except Exception as exc:
                    expected_error = type(exc), str(exc)
                else:
                    raise ValueError("negative_offset_not_rejected_by_original")
                try:
                    pipes["read"].send_bytes(b"abc", -1)
                except Exception as exc:
                    need((type(exc), str(exc)) == expected_error, "mechanism_original_error_unchanged")
                else:
                    raise ValueError("observed_negative_offset_not_rejected")
            snapshots.append("original_serve_returned", terminal=True)
        finally:
            snapshots.close()
            for pair in channels.values():
                for pipe in pair:
                    pipe.close()
        data = snapshots.path.read_bytes()
        records = [json.loads(line) for line in data.splitlines()]
        _validate_checkpoint_schedule(records, allow_obstruction=snapshots.truncated)
        need(snapshots.ipc_forwarded == counts and snapshots.ipc_forwarded_bytes == byte_counts
             and snapshots.ipc_failed == dict(read=int(original_error), admin=0)
             and original_return_values_equal and len(records) <= 128 and len(data) <= 2 * 1024 * 1024
             and records[-1]["terminal"] is True and records[-1]["ipc_in_flight"] == 0
             and snapshots.fsync_calls == len(records), "mechanism_exact_forwarding_and_bounded_log")
        return snapshots, records, dict(actual_sends=count, original_return_values_equal=True,
            original_bytes_equal=True, forwarded_counts=counts, forwarded_bytes=byte_counts,
            original_error_preserved=original_error, log_records=len(records),
            fsync_calls=snapshots.fsync_calls, sampling_skipped_records=snapshots.sampling_skipped_records,
            obstruction_skipped_records=snapshots.obstruction_skipped_records,
            archive_report_calls=archive.report_calls, truncated=snapshots.truncated,
            obstruction=snapshots.obstruction)

    with tempfile.TemporaryDirectory(prefix="r66-r17-r3-observer-") as directory:
        sparse, sparse_records, sparse_report = exercise(directory, "sparse", 512, 10_000_000,
                                                        original_error=True)
        need(not sparse.truncated and len(sparse_records) < 10
             and sparse.sampling_skipped_records > 500
             and sparse_report["archive_report_calls"] == len(sparse_records),
             "mechanism_skips_do_not_build_or_fsync_reports")
        capped, cap_records, cap_report = exercise(directory, "record_cap", 200, CHECKPOINT_INTERVAL_NS)
        need(capped.truncated and capped.obstruction == "snapshot_record_limit"
             and len(cap_records) == 128 and cap_records[-2]["event"] == "observation_obstruction"
             and cap_records[-1]["snapshot_report_compact"] is True
             and capped.obstruction_skipped_records > 0, "mechanism_record_cap_preserves_original_ipc")
        byte_capped, byte_records, byte_report = exercise(directory, "byte_cap", 160, 10_000_000,
                                                         padding=2 * 1024 * 1024)
        need(byte_capped.truncated and byte_capped.obstruction == "snapshot_byte_limit"
             and len(byte_records) == 2 and byte_records[0]["event"] == "observation_obstruction"
             and byte_records[-1]["snapshot_report_compact"] is True,
             "mechanism_byte_cap_preserves_original_ipc")
        for records in (cap_records, byte_records):
            try:
                _validate_checkpoint_schedule(records)
            except ValueError:
                pass
            else:
                raise ValueError("r66r17child:truncated_mechanism_prefix_accepted")
        changed = json.loads(json.dumps(sparse_records))
        periodic = next(row for row in changed if row["schedule_reason"] == "interval")
        previous = changed[periodic["sequence"] - 1]
        periodic["monotonic_ns"] = previous["monotonic_ns"] + CHECKPOINT_INTERVAL_NS - 1
        try:
            _validate_checkpoint_schedule(changed)
        except ValueError as exc:
            need("global_checkpoint_interval" in str(exc), "mechanism_interval_rejection_reason")
        else:
            raise ValueError("r66r17child:dense_mechanism_prefix_accepted")
        changed = json.loads(json.dumps(sparse_records))
        changed[-1]["ipc_forwarded"]["read"] -= 1
        try:
            _validate_checkpoint_schedule(changed)
        except ValueError as exc:
            need("ipc_prefix_accounting" in str(exc), "mechanism_counter_rejection_reason")
        else:
            raise ValueError("r66r17child:wrong_mechanism_counter_accepted")
    return dict(schema="r66-r17-r3-observer-mechanism-selftest-v1", status="PASS",
        observer_choice_binding=observer_choice_selftest(),
        real_multiprocessing_pipe_used=True, controlled_test_clock_used=True,
        generated_native_fixture_used=False, native_execution_performed=False,
        native_qualification_certified=False, capacity_obstructions_rejected_by_audit=True,
        dense_interval_and_changed_counter_rejected=True,
        sparse=sparse_report, record_cap=cap_report, byte_cap=byte_report, **FLAGS)


if __name__ == "__main__":
    need(sys.argv[1:] == ["observer-selftest"], "usage:observer-selftest")
    print(json.dumps(observer_selftest(), **KW))
