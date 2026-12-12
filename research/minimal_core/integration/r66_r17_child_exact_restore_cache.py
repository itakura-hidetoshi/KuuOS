"""R66 R17: child-local, exact immutable Archive.restore reuse.

The cache boundary is only Archive.restore. Construction, member/source reads,
current Gate/owner/SQLite checks and all effects remain original. An allocation
must be carved from the existing joint 64 MiB / 512-entry budget by the caller.
This helper grants no qualification, execution authority or production access.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
import sys
import threading
import time
import types
import weakref
from collections import OrderedDict
from pathlib import Path

BOUND_BLOB = "d7d6f9d57e137c7df95295cef59a5a909a850bc2"
CODEC_BLOB = "558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
MAX_BYTES = 64 * 1024 * 1024
MAX_ENTRIES = 512
METADATA_RESERVE = 256 * 1024
SAMPLE_LIMIT = 128
KEY_STAT_LIMIT = 32
_COUNTER_MAX = (1 << 63) - 1
_MEMOS = weakref.WeakSet()
_ABSENT = object()


def need(ok, why):
    if not ok:
        raise ValueError("r66r17_child:" + why)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def _output_fingerprint(data):
    # An integrity check only. Cache lookup NEVER uses this fingerprint.
    return hashlib.sha256(data).digest()


def _shape(value, depth=0):
    """Bounded snapshots of mutable settings; identities for opaque objects."""
    if depth > 8:
        return ("depth", id(value))
    t = type(value)
    if t in (type(None), bool, int, str, bytes):
        return (t, value)
    if t is float:
        return (t, value.hex())
    if t in (tuple, list):
        return (t, tuple(_shape(x, depth + 1) for x in value))
    if t is dict:
        return (t, tuple((_shape(k, depth + 1), _shape(v, depth + 1))
                         for k, v in value.items()))
    return (t, id(value))


def _function_signature(fn):
    if type(fn) is not types.FunctionType:
        return (id(fn),)
    return (id(fn), id(fn.__code__), id(fn.__globals__), id(fn.__builtins__),
            _shape(fn.__defaults__), _shape(fn.__kwdefaults__))


def _object_signature(value):
    if type(value) is types.FunctionType:
        return _function_signature(value)
    if type(value) in (dict, list, tuple):
        return (id(value), _shape(value))
    return (id(value),)


def _module_contract(module, names):
    return tuple((name, _object_signature(getattr(module, name))) for name in names)


def _code_map(data, filename):
    found = {}
    def visit(code):
        found[code.co_qualname] = code
        for value in code.co_consts:
            if type(value) is types.CodeType:
                visit(value)
    visit(compile(data, filename, "exec", dont_inherit=True, optimize=sys.flags.optimize))
    return found


def _after_fork():
    # One global weak registry avoids retaining each training memo indefinitely.
    # Inherited entries are erased before child code can request a cached result.
    for memo in tuple(_MEMOS):
        memo._foreign = True
        memo.clear()


if hasattr(os, "register_at_fork"):
    os.register_at_fork(after_in_child=_after_fork)


class CacheMismatch(ValueError):
    pass


class ChildRestoreMemo:
    """Exact byte-key cache owned by the PID/thread which constructs it.

    ``memo(archive, key)`` and ``memo.restore(archive, key)`` are equivalent.
    ``install`` optionally patches only the pinned Archive.restore method.
    Counter/sample retention is bounded; no input or restored bytes are reported.
    """
    def __init__(self, bound_archive_module, codec_module, *, cap_bytes,
                 max_entries, audit_every=16):
        need(type(cap_bytes) is int and METADATA_RESERVE <= cap_bytes <= MAX_BYTES,
             "cap_bytes")
        need(type(max_entries) is int and 1 <= max_entries <= MAX_ENTRIES, "max_entries")
        need(type(audit_every) is int and 1 <= audit_every <= 16, "audit_every")
        need(type(bound_archive_module) is types.ModuleType and
             type(codec_module) is types.ModuleType, "module_type")
        self.bound = bound_archive_module
        self.codec = codec_module
        self.archive_type = self.bound.Archive
        self.original = self.archive_type.restore
        self.owner_pid = os.getpid()
        self.owner_thread = threading.get_ident()
        self.cap_bytes = cap_bytes
        self.max_entries = max_entries
        self.audit_every = audit_every
        self._foreign = False
        self._installed = False
        self._cache = OrderedDict()
        self._bytes = METADATA_RESERVE
        self._peak = self._bytes
        self._samples = []
        self._by_key = {}
        self._stats = {name: 0 for name in (
            "calls", "hits", "misses", "bypasses", "original_calls", "original_cpu_ns",
            "recheck_calls", "recheck_cpu_ns", "total_cpu_ns", "guard_cpu_ns",
            "exceptions", "evictions", "overflows", "integrity_failures",
            "input_bytes_total", "output_bytes_total", "source_guard_failures")}
        self._source_paths = []
        self._source_bytes = []
        for module, expected in ((self.bound, BOUND_BLOB), (self.codec, CODEC_BLOB)):
            path = Path(module.__file__)
            need(path.is_file() and not path.is_symlink(), "source_file")
            data = path.read_bytes()
            need(blob(data) == expected, "source_pin")
            self._source_paths.append(path.resolve())
            self._source_bytes.append(data)
        need(self.bound.json is json and self.codec.json is json and
             self.bound.hashlib is hashlib and self.codec.sha256 is hashlib.sha256,
             "json_hash_modules")
        self._verify_original_code()
        self._bound_names = ("json", "hashlib", "Missing", "Conflict", "need", "sha", "git_blob",
                             "seal", "digest", "read_file", "IMAGE", "INVENTORY", "CODEC_BLOB")
        self._codec_names = ("MARK", "Missing", "Conflict", "need", "seal", "h", "sha256",
                             "canonical", "render", "pack", "unpack", "json")
        self._bound_contract = _module_contract(self.bound, self._bound_names)
        self._codec_contract = _module_contract(self.codec, self._codec_names)
        self._class_contract = self._class_snapshot()
        self._json_contract = self._json_snapshot()
        self._builtins = tuple((name, getattr(__import__("builtins"), name)) for name in
                               ("bytes", "dict", "list", "set", "str", "type", "isinstance",
                                "len", "all", "sorted", "ValueError", "KeyError"))
        def wrapper(archive, key):
            return self(archive, key)
        self._wrapper = wrapper
        _MEMOS.add(self)

    def _verify_original_code(self):
        for module, data, names in (
            (self.bound, self._source_bytes[0], ("Archive.restore", "Archive.inventory",
                                               "need", "sha", "seal", "digest")),
            (self.codec, self._source_bytes[1], ("unpack", "need", "seal", "h", "render"))):
            for name in names:
                value = module
                for part in name.split("."):
                    value = getattr(value, part)
                need(type(value) is types.FunctionType, "original_function_type")
                need(value.__globals__ is vars(module) and value.__closure__ is None and
                     value.__builtins__ is vars(__import__("builtins")), "original_function_globals")
                need(Path(value.__code__.co_filename).resolve() == Path(module.__file__).resolve(),
                     "function_source_path")
                expected = _code_map(data, value.__code__.co_filename)[name]
                need(value.__code__ == expected and value.__defaults__ is None and
                     value.__kwdefaults__ is None, "original_function_code:" + name)

    def _class_snapshot(self):
        rows = []
        for name, value in vars(self.archive_type).items():
            if name == "restore" and self._installed and value is self._wrapper:
                value = self.original
            rows.append((name, _object_signature(value)))
        return tuple(rows)

    def _json_snapshot(self):
        names = ("loads", "dumps", "load", "dump", "JSONDecoder", "JSONEncoder",
                 "JSONDecodeError", "_default_decoder", "_default_encoder", "decoder",
                 "encoder", "scanner")
        decoder_names = ("JSONDecoder", "JSONDecodeError", "JSONObject", "JSONArray",
                         "scanstring", "py_scanstring", "_CONSTANTS", "WHITESPACE",
                         "WHITESPACE_STR", "STRINGCHUNK", "BACKSLASH")
        encoder_names = ("JSONEncoder", "encode_basestring", "encode_basestring_ascii",
                         "c_make_encoder", "_make_iterencode", "ESCAPE", "ESCAPE_ASCII",
                         "ESCAPE_DCT", "INFINITY")
        scanner_names = ("make_scanner", "py_make_scanner", "c_make_scanner", "NUMBER_RE")
        classes = tuple((id(c), tuple((n, _object_signature(v)) for n, v in vars(c).items()))
                        for c in (json.JSONDecoder, json.JSONEncoder))
        defaults = tuple((id(x), _shape(vars(x))) for x in
                         (json._default_decoder, json._default_encoder))
        return (_module_contract(json, names), _module_contract(json.decoder, decoder_names),
                _module_contract(json.encoder, encoder_names),
                _module_contract(json.scanner, scanner_names), classes, defaults)

    def _source_valid(self):
        for module, path, data in zip((self.bound, self.codec),
                                      self._source_paths, self._source_bytes):
            current = Path(module.__file__)
            if current.is_symlink() or current.resolve() != path or current.read_bytes() != data:
                return False
        return True

    def _active(self, archive, key):
        if (self._foreign or os.getpid() != self.owner_pid or
                threading.get_ident() != self.owner_thread or threading.active_count() != 1):
            return False
        if (self.bound.Archive is not self.archive_type or type(archive) is not self.archive_type or
                self.archive_type.__getattribute__ is not object.__getattribute__ or
                "inventory" in vars(archive) or "restore" in vars(archive) or
                type(key) is not str or type(getattr(archive, "_image_bytes", None)) is not bytes or
                type(getattr(archive, "_inventory_bytes", None)) is not bytes or
                archive.codec is not self.codec):
            return False
        expected = self._wrapper if self._installed else self.original
        if self.archive_type.restore is not expected:
            return False
        try:
            if not self._source_valid():
                self._inc("source_guard_failures")
                return False
            builtins_module = __import__("builtins")
            return (self._class_snapshot() == self._class_contract and
                    _module_contract(self.bound, self._bound_names) == self._bound_contract and
                    _module_contract(self.codec, self._codec_names) == self._codec_contract and
                    self._json_snapshot() == self._json_contract and
                    all(getattr(builtins_module, name) is value for name, value in self._builtins))
        except (AttributeError, OSError, TypeError, ValueError):
            return False

    def _inc(self, name, amount=1):
        self._stats[name] = min(_COUNTER_MAX, self._stats[name] + amount)

    def _run_original(self, archive, key, recheck=False):
        start = time.process_time_ns()
        self._inc("original_calls")
        if recheck:
            self._inc("recheck_calls")
        try:
            return self.original(archive, key)
        finally:
            elapsed = max(0, time.process_time_ns() - start)
            self._inc("original_cpu_ns", elapsed)
            if recheck:
                self._inc("recheck_cpu_ns", elapsed)

    def _fail(self, reason):
        self._inc("integrity_failures")
        self.clear()
        raise CacheMismatch("r66r17_child:" + reason)

    def _call(self, archive, key):
        start = time.process_time_ns()
        active = self._active(archive, key)
        self._inc("guard_cpu_ns", max(0, time.process_time_ns() - start))
        if not active:
            self._inc("bypasses")
            if self._foreign or os.getpid() != self.owner_pid:
                self.clear()
            return self._run_original(archive, key), "bypass"
        image = archive._image_bytes
        inventory = archive._inventory_bytes
        self._inc("input_bytes_total", len(image) + len(inventory) +
                  len(key.encode("utf-8", errors="surrogatepass")))
        minimum = sum(sys.getsizeof(x) for x in (image, inventory, key)) + 1024
        if minimum + METADATA_RESERVE > self.cap_bytes:
            self._inc("overflows")
            return self._run_original(archive, key), "overflow"
        exact_key = (image, inventory, key)
        entry = self._cache.get(exact_key, _ABSENT)
        if entry is not _ABSENT:
            self._inc("hits")
            self._cache.move_to_end(exact_key)
            if type(entry) is not tuple or len(entry) != 3:
                self._fail("cached_entry_schema")
            value, fingerprint, cost = entry
            if (type(value) is not bytes or type(fingerprint) is not bytes or
                    type(cost) is not int or cost != minimum + sys.getsizeof(value) or
                    _output_fingerprint(value) != fingerprint):
                self._fail("cached_output_integrity")
            if self._stats["hits"] == 1 or self._stats["hits"] % self.audit_every == 0:
                try:
                    actual = self._run_original(archive, key, recheck=True)
                except BaseException:
                    self.clear()
                    raise
                if type(actual) is not bytes or actual != value:
                    self._fail("original_restore_mismatch")
            return value, "hit"
        self._inc("misses")
        value = self._run_original(archive, key)
        if type(value) is not bytes:
            self._inc("bypasses")
            return value, "unsupported_result"
        cost = sum(sys.getsizeof(x) for x in (image, inventory, key, value)) + 1024
        if cost + METADATA_RESERVE > self.cap_bytes:
            self._inc("overflows")
            return value, "overflow"
        while self._cache and (len(self._cache) >= self.max_entries or self._bytes + cost > self.cap_bytes):
            _, old = self._cache.popitem(last=False)
            self._bytes -= old[2]
            self._inc("evictions")
        self._cache[exact_key] = (value, _output_fingerprint(value), cost)
        self._bytes += cost
        self._peak = max(self._peak, self._bytes)
        return value, "miss"

    def __call__(self, archive, key):
        start = time.process_time_ns()
        self._inc("calls")
        before_original = self._stats["original_cpu_ns"]
        before_guard = self._stats["guard_cpu_ns"]
        outcome = "exception"
        try:
            value, outcome = self._call(archive, key)
            if type(value) is bytes:
                self._inc("output_bytes_total", len(value))
            return value
        except BaseException:
            self._inc("exceptions")
            raise
        finally:
            elapsed = max(0, time.process_time_ns() - start)
            self._inc("total_cpu_ns", elapsed)
            label = key if type(key) is str and len(key) <= 256 else "UNSUPPORTED_OR_LONG_KEY"
            if label in self._by_key or len(self._by_key) < KEY_STAT_LIMIT:
                row = self._by_key.setdefault(label, {"calls": 0, "cpu_ns": 0,
                                                      "original_cpu_ns": 0, "hits": 0})
                row["calls"] = min(_COUNTER_MAX, row["calls"] + 1)
                row["cpu_ns"] = min(_COUNTER_MAX, row["cpu_ns"] + elapsed)
                row["original_cpu_ns"] = min(_COUNTER_MAX, row["original_cpu_ns"] +
                                             self._stats["original_cpu_ns"] - before_original)
                row["hits"] = min(_COUNTER_MAX, row["hits"] + int(outcome == "hit"))
            if len(self._samples) < SAMPLE_LIMIT:
                self._samples.append({"call": self._stats["calls"], "key": label,
                                      "outcome": outcome, "cpu_ns": elapsed,
                                      "original_cpu_ns": self._stats["original_cpu_ns"] - before_original,
                                      "guard_cpu_ns": self._stats["guard_cpu_ns"] - before_guard})

    restore = __call__

    def install(self):
        need(not self._foreign and os.getpid() == self.owner_pid and
             threading.get_ident() == self.owner_thread, "install_owner")
        if self._installed:
            need(self.archive_type.restore is self._wrapper, "installed_method_drift")
            return self
        need(self.archive_type.restore is self.original and self._source_valid() and
             self._class_snapshot() == self._class_contract, "install_contract")
        self.archive_type.restore = self._wrapper
        self._installed = True
        return self

    def uninstall(self):
        restored = False
        if self._installed and self.archive_type.restore is self._wrapper:
            self.archive_type.restore = self.original
            restored = True
        self._installed = False
        self.clear()
        return restored

    close = uninstall

    def clear(self):
        self._cache.clear()
        self._bytes = METADATA_RESERVE

    def report(self):
        if os.getpid() != self.owner_pid:
            self._foreign = True
            self.clear()
        return dict(self._stats, schema="r66_r17_child_exact_restore_memo_v1",
                    owner_pid=self.owner_pid, owner_thread=self.owner_thread,
                    caller_pid=os.getpid(), caller_thread=threading.get_ident(),
                    foreign_owner=self._foreign, cap_bytes=self.cap_bytes,
                    max_entries=self.max_entries, audit_every=self.audit_every,
                    entries=len(self._cache), accounted_cache_bytes=self._bytes,
                    peak_accounted_cache_bytes=self._peak,
                    metadata_reserve_bytes=METADATA_RESERVE,
                    metadata_samples_limit=SAMPLE_LIMIT, metadata_keys_limit=KEY_STAT_LIMIT,
                    timing_scope="process CPU through call body; final bounded reporting bookkeeping excluded; outer cycle must meter all overhead",
                    samples=[dict(x) for x in self._samples],
                    by_key={k: dict(v) for k, v in self._by_key.items()},
                    key_uses_exact_bytes=True, key_uses_digest_equality=False,
                    output_immutable_bytes=True, inherited_cache_reuse=False,
                    current_reads_skipped=False, qualification_results_cached=False,
                    original_source_pins={"bound_archive": BOUND_BLOB, "memory_image": CODEC_BLOB},
                    authority=False, execution_permission=False, production_activation=False)

    def __enter__(self):
        return self.install()

    def __exit__(self, *unused):
        self.uninstall()


def _load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def selftest(originals):
    """Exercise guards against exact R23 originals; no substitute fixtures."""
    originals = Path(originals)
    bound = _load("r66r17_test_bound", originals / "bound_archive.py")
    codec = _load("r66r17_test_codec", originals / "memory_image.py")
    evidence = (originals / "r23-independent-evidence.json").read_bytes()
    archive = bound.Archive(originals / "artifact", codec, evidence)
    keys = sorted(archive.inventory())
    baseline = {k: archive.restore(k) for k in keys}
    need(len(keys) == 25, "test_original_domain")
    checks = {}
    def fresh(**kw):
        return ChildRestoreMemo(bound, codec, cap_bytes=kw.get("cap_bytes", 8 * 1024 * 1024),
                                max_entries=kw.get("max_entries", 32), audit_every=16)
    memo = fresh()
    for _ in range(3):
        for key in keys:
            need(memo(archive, key) == baseline[key], "test_all_roots")
    need(memo.report()["hits"] == 50 and memo.report()["misses"] == 25 and
         memo.report()["recheck_calls"] == 4, "test_actual_hits")
    checks["all_25_roots_exact_and_periodic_original_checks"] = True
    stats = memo.report()
    memo.install()
    need(archive.restore(keys[0]) == baseline[keys[0]], "test_installed")
    need(memo.uninstall() and bound.Archive.restore is memo.original, "test_uninstall")
    checks["installed_method_restored"] = True
    def outcome(fn, obj, key):
        try:
            return ("value", fn(obj, key))
        except Exception as exc:
            return ("error", type(exc), str(exc))
    def equal(obj, key, m=None):
        m = m or fresh()
        need(outcome(bound.Archive.restore, obj, key) == outcome(m, obj, key), "test_fallback_equivalence")
        return m
    m = fresh()
    equal(archive, "R17_UNKNOWN_KEY", m)
    equal(archive, "R17_UNKNOWN_KEY", m)
    need(m.report()["entries"] == 0 and m.report()["exceptions"] == 2, "test_exception_cache")
    checks["unknown_key_same_exception_not_cached"] = True
    class StrChild(str):
        pass
    for key in (StrChild(keys[0]), keys[0].encode(), None):
        need(equal(archive, key).report()["bypasses"] == 1, "test_unsupported_key")
    equal(archive, "\ud800")
    old = archive._image_bytes
    archive._image_bytes = bytearray(old)
    need(equal(archive, keys[0]).report()["bypasses"] == 1, "test_mutable_input")
    archive._image_bytes = old
    checks["unsupported_and_mutable_inputs_fall_back"] = True
    m = fresh()
    need(m(archive, keys[0]) == baseline[keys[0]], "test_input_original")
    archive._image_bytes = old + b" "
    need(m(archive, keys[0]) == baseline[keys[0]], "test_image_bytes")
    archive._image_bytes = old
    old_inv = archive._inventory_bytes
    archive._inventory_bytes = old_inv + b" "
    need(m(archive, keys[0]) == baseline[keys[0]], "test_inventory_bytes")
    archive._inventory_bytes = old_inv
    need(m.report()["misses"] == 3, "test_full_input_keys")
    checks["both_full_input_bytes_distinguished"] = True
    m = fresh()
    original_inventory = bound.Archive.inventory
    archive.inventory = lambda: {}
    equal(archive, keys[0], m)
    del archive.inventory
    need(m.report()["bypasses"] == 1, "test_instance_shadow")
    m = fresh()
    old_code = original_inventory.__code__
    try:
        original_inventory.__code__ = (lambda self: {}).__code__
        equal(archive, keys[0], m)
    finally:
        original_inventory.__code__ = old_code
    need(m.report()["bypasses"] == 1, "test_code_drift")
    m = fresh()
    original_inventory.__defaults__ = ()
    try:
        equal(archive, keys[0], m)
    finally:
        original_inventory.__defaults__ = None
    need(m.report()["bypasses"] == 1, "test_default_drift")
    checks["instance_shadow_code_and_defaults_drift_fall_back"] = True
    m = fresh()
    old_unpack = codec.unpack
    codec.unpack = lambda *args: b"changed original codec contract"
    try:
        equal(archive, keys[0], m)
    finally:
        codec.unpack = old_unpack
    need(m.report()["bypasses"] == 1 and m.report()["entries"] == 0, "test_codec_drift")
    m = fresh()
    old_strict = json._default_decoder.strict
    json._default_decoder.strict = not old_strict
    try:
        equal(archive, keys[0], m)
    finally:
        json._default_decoder.strict = old_strict
    need(m.report()["bypasses"] == 1, "test_json_setting_drift")
    checks["codec_and_json_settings_drift_fall_back"] = True
    import tempfile
    with tempfile.TemporaryDirectory(prefix="r17-source-guard-") as tmp:
        tmp = Path(tmp)
        (tmp / "bound_archive.py").write_bytes((originals / "bound_archive.py").read_bytes())
        (tmp / "memory_image.py").write_bytes((originals / "memory_image.py").read_bytes())
        b2 = _load("r66r17_test_source_bound", tmp / "bound_archive.py")
        c2 = _load("r66r17_test_source_codec", tmp / "memory_image.py")
        a2 = b2.Archive(originals / "artifact", c2, evidence)
        m2 = ChildRestoreMemo(b2, c2, cap_bytes=4 * 1024 * 1024, max_entries=8)
        (tmp / "memory_image.py").write_bytes((tmp / "memory_image.py").read_bytes() + b"\n# source drift\n")
        need(m2(a2, keys[0]) == baseline[keys[0]] and m2.report()["bypasses"] == 1 and
             m2.report()["source_guard_failures"] == 1, "test_source_drift")
    checks["source_bytes_drift_falls_back"] = True
    m = fresh()
    need(m(archive, keys[0]) == baseline[keys[0]], "test_thread_setup")
    results = []
    th = threading.Thread(target=lambda: results.append(m(archive, keys[0]) == baseline[keys[0]]))
    th.start()
    th.join()
    need(results == [True] and m.report()["bypasses"] == 1 and m.report()["hits"] == 0,
         "test_thread_owner")
    checks["foreign_thread_original_only"] = True
    if hasattr(os, "fork"):
        readfd, writefd = os.pipe()
        pid = os.fork()
        if pid == 0:
            os.close(readfd)
            try:
                initial = m.report()["entries"]
                good = m(archive, keys[0]) == baseline[keys[0]]
                report = m.report()
                packet = json.dumps({"cleared": initial == 0, "exact": good,
                                     "hits": report["hits"], "foreign": report["foreign_owner"]}).encode()
                os.write(writefd, packet)
            finally:
                os.close(writefd)
                os._exit(0)
        os.close(writefd)
        packet = os.read(readfd, 4096)
        os.close(readfd)
        _, status = os.waitpid(pid, 0)
        child = json.loads(packet)
        need(status == 0 and child == {"cleared": True, "exact": True, "hits": 0, "foreign": True},
             "test_pid_owner")
        checks["fork_erases_inherited_entries_original_only"] = True
    m = fresh(cap_bytes=METADATA_RESERVE)
    equal(archive, keys[0], m)
    equal(archive, keys[0], m)
    need(m.report()["entries"] == 0 and m.report()["overflows"] == 2, "test_capacity")
    checks["capacity_overflow_original_only"] = True
    global _output_fingerprint
    old_fingerprint = _output_fingerprint
    try:
        _output_fingerprint = lambda data: b"forced-fingerprint-collision"
        m = fresh()
        need(baseline[keys[0]] != baseline[keys[1]], "test_distinct_values")
        for key in keys[:2] * 2:
            need(m(archive, key) == baseline[key], "test_collision")
        need(m.report()["misses"] == 2 and m.report()["hits"] == 2, "test_collision_keys")
    finally:
        _output_fingerprint = old_fingerprint
    checks["forced_fingerprint_collision_cannot_alias_exact_keys"] = True
    m = fresh()
    m(archive, keys[0])
    cache_key = next(iter(m._cache))
    entry = m._cache[cache_key]
    m._cache[cache_key] = (b"corrupt cached result", entry[1], entry[2])
    try:
        m(archive, keys[0])
    except CacheMismatch:
        pass
    else:
        raise ValueError("r66r17_child:test_corruption_not_detected")
    need(m.report()["entries"] == 0 and m.report()["integrity_failures"] == 1, "test_corruption_clear")
    checks["corrupt_entry_refused_and_cleared"] = True
    result = dict(schema="r66_r17_child_exact_restore_selftest_v1", status="PASS",
                  original_roots=25, original_bytes=sum(map(len, baseline.values())), checks=checks,
                  original_pins={"bound_archive": BOUND_BLOB, "memory_image": CODEC_BLOB},
                  semantic_counts={k: stats[k] for k in ("calls", "hits", "misses", "recheck_calls")},
                  source_or_fixture_replaced=False, native_service_started=False,
                  authority=False, execution_permission=False, production_activation=False)
    return result


if __name__ == "__main__":
    need(len(sys.argv) == 3 and sys.argv[1] == "selftest", "usage_selftest_originals_dir")
    print(json.dumps(selftest(sys.argv[2]), sort_keys=True, separators=(",", ":")))
