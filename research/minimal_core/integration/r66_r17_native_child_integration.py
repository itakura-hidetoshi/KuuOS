"""R66 R17: narrowly routed spawned Native child restoration experiment.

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
                           child_entry, trial="candidate"):
    """Route only the original, pinned R8 serve target in this wrapper.

    child_entry must be a top-level function in the actual R17 __main__ file
    and delegate to run_child. The original SpawnProcess class is retained;
    start method, pipes, arguments and process ownership remain unchanged.
    """
    root, out = Path(root).resolve(), Path(out).resolve()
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
    owner = (os.getpid(), threading.get_ident())
    original = multiprocessing.context.SpawnContext.Process
    observed = dict(targets=0, unrelated_processes=0, parent_pid=owner[0],
                    parent_thread=owner[1], kind=kind, mode=mode,
                    child_cache_transferred=False, original_spawn_class_retained=True)
    config = dict(schema="r66-r17-child-launch-v1", root=str(root), out=str(out),
                  kind=kind, mode=mode, trial=trial, configuration=dict(configuration),
                  plan_sha256=plan_sha256, parent_pid=owner[0],
                  main_path=str(main_path), main_blob=blob(main_path.read_bytes()),
                  helper_path=str(HERE), helper_blob=blob(HERE.read_bytes()),
                  cache_path=str(cache_path), cache_blob=blob(cache_path.read_bytes()),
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


def intercept_spawns(*, entry, root, out, mode, kind, config, plan_sha256, trial):
    return install_spawn_redirect(root, out, kind, mode, config, plan_sha256, entry, trial)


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


class Checkpoints:
    """Bounded append-only prefixes persisted before real pipe replies."""
    def __init__(self, out, config, identity, archive, distill):
        self.archive, self.distill = archive, distill
        self.config, self.identity = config, identity
        self.sequence = self.bytes = self.own_cpu_ns = 0
        self.truncated = False
        self.limit_records = 128
        self.limit_bytes = 2 * 1024 * 1024
        self.path = Path(out) / ("r66-r17-child-" + config["mode"] + "-" + str(identity["pid"]) + ".jsonl")
        self.file = self.path.open("xb", buffering=0)

    def append(self, event, payload=None, terminal=False):
        started = time.process_time_ns()
        if self.sequence >= self.limit_records:
            self.truncated = True
            raise ValueError("r66r17child:snapshot_record_limit")
        record = dict(schema="r66-r17-child-prefix-v1", sequence=self.sequence,
                      event=event, terminal=terminal, identity=self.identity,
                      kind=self.config["kind"], mode=self.config["mode"],
                      trial=self.config["trial"],
                      fixed_execution_root=ROOT_SHA, fixed_execution_tree=ROOT_TREE,
                      plan_sha256=self.config["plan_sha256"],
                      configuration=self.config["configuration"],
                      candidate_main_blob=self.config["main_blob"],
                      candidate_helper_blob=self.config["helper_blob"],
                      candidate_cache_blob=self.config["cache_blob"], source_pins=SOURCE_PINS,
                      archive=self.archive.report(), distill=self.distill.report(),
                      monotonic_ns=time.monotonic_ns(), process_cpu_ns=time.process_time_ns(),
                      checkpoint_cpu_ns_before=self.own_cpu_ns,
                      ipc_payload_sha256=None if payload is None else sha(payload),
                      prefix_only=True, complete_lifetime_claimed=False,
                      cache_owner_is_native_child=True, parent_cache_inherited=False,
                      restored_results_transferred=False,
                      original_native_entry_called=event != "before_original_serve",
                      original_current_reads_retained=True, qualification_results_cached=False,
                      snapshot_limit_records=self.limit_records,
                      snapshot_limit_bytes=self.limit_bytes, snapshot_truncated=self.truncated,
                      **FLAGS)
        value = raw(record)
        if self.bytes + len(value) > self.limit_bytes:
            self.truncated = True
            raise ValueError("r66r17child:snapshot_byte_limit")
        self.file.write(value)
        os.fsync(self.file.fileno())
        self.bytes += len(value)
        self.sequence += 1
        self.own_cpu_ns += time.process_time_ns() - started

    def close(self):
        self.file.close()


class ObservedPipe:
    def __init__(self, original, checkpoints, channel):
        self.original, self.checkpoints, self.channel = original, checkpoints, channel

    def __getattr__(self, name):
        return getattr(self.original, name)

    def send_bytes(self, value, *arguments):
        # Forward exactly the original byte sequence and optional bounds.
        self.checkpoints.append(self.channel + "_before_send", value)
        return self.original.send_bytes(value, *arguments)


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
    root = Path(config["root"]).resolve()
    identity = process_identity()
    need(os.getpid() != config["parent_pid"] and os.getppid() == config["parent_pid"]
         and os.geteuid() > 0 and threading.active_count() == 1
         and multiprocessing.get_start_method() == "spawn"
         and bool(sys.flags.optimize) == (config["mode"] == "optimized"),
         "fresh_spawn_owner")
    need(type(original_args) is tuple and len(original_args) == 8
         and Path(original_args[0][0]).resolve() == root, "child_original_arguments")
    for key in ("main", "helper", "cache"):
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
    memo.install()
    observation = DistillObservation(distill_module)
    distill_module.restore = observation
    checkpoints = Checkpoints(config["out"], config, identity, memo, observation)
    args = list(original_args)
    args[6] = ObservedPipe(args[6], checkpoints, "read")
    args[7] = ObservedPipe(args[7], checkpoints, "admin")
    failed = True
    try:
        checkpoints.append("before_original_serve")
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
            memo.uninstall()
            memo.clear()
            checkpoints.close()


def audit_prefixes(out, mode, kind, plan_sha256, configuration, trial="candidate"):
    """Bind child records to the original qualification oracle's live PID."""
    out = Path(out)
    configuration = dict(configuration)
    configuration.setdefault("audit_every", 16)
    contexts = [json.loads((out / ("r53-" + mode) / ("context-" + str(i) + ".json")).read_bytes())
                for i in range(3)]
    scopes = [row["scope"] for row in contexts]
    need(scopes[0] == scopes[1] == scopes[2], "oracle_same_native_scope")
    scope = scopes[0]
    worker = scope["worker_identity"]
    filename = "r66-r17-child-" + mode + "-" + str(worker["pid"]) + ".jsonl"
    paths = sorted(out.glob("r66-r17-child-" + mode + "-*.jsonl"))
    need([path.name for path in paths] == [filename], "one_expected_child_prefix")
    data = paths[0].read_bytes()
    need(data.endswith(b"\n"), "complete_snapshot_lines")
    records = [json.loads(line) for line in data.splitlines()]
    need(2 <= len(records) <= 128 and len(data) <= 2 * 1024 * 1024, "bounded_snapshot_file")
    current_candidate_blobs = {
        "candidate_helper_blob": blob(HERE.read_bytes()),
        "candidate_cache_blob": blob((HERE.parent / CACHE_FILE).read_bytes()),
        "candidate_main_blob": blob((HERE.parent / "r66_r17_native_child_restoration.py").read_bytes()),
    }
    previous = None
    for index, row in enumerate(records):
        identity = row["identity"]
        need(row["schema"] == "r66-r17-child-prefix-v1" and row["sequence"] == index
             and row["kind"] == kind and row["mode"] == mode
             and row["trial"] == trial
             and row["plan_sha256"] == plan_sha256 and row["configuration"] == configuration
             and row["source_pins"] == SOURCE_PINS
             and row["fixed_execution_root"] == ROOT_SHA and row["fixed_execution_tree"] == ROOT_TREE
             and identity["pid"] == worker["pid"]
             and identity["start_ticks"] == worker["start_ticks"]
             and identity["cgroup"] == worker["cgroup"]
             and identity["boot_id"] == scope["boot_id"]
             and identity["parent_pid"] == scope["root_identity"]["pid"], "native_prefix_binding")
        need(all(row[key] == expected for key, expected in current_candidate_blobs.items()),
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
    need(last["archive"]["calls"] >= 53 and last["archive"]["original_calls"] >= 25,
         "actual_archive_constructor_calls")
    return dict(path=filename, sha256=sha(data), records=len(records), bytes=len(data),
                native_scope=scope, latest=last, qualification_oracle_pid_bound=True,
                peak_accounted_cache_bytes=max(row["archive"]["peak_accounted_cache_bytes"] for row in records),
                entries=max(row["archive"]["entries"] for row in records),
                archive_calls=last["archive"]["calls"], distill_calls=last["distill"]["calls"],
                saved_prefix_only=True, complete_lifetime_claimed=False,
                original_serve_terminal_observed=last["terminal"],
                **FLAGS)


def audit_child_reports(root, out, mode, kind, expected_config, expected_plan_sha,
                        expected_trial, parent_pid):
    root = Path(root).resolve()
    pinned_sources(root)
    result = audit_prefixes(out, mode, kind, expected_plan_sha, expected_config, expected_trial)
    need(result["latest"]["identity"]["parent_pid"] == parent_pid,
         "expected_wrapper_pid")
    return result
