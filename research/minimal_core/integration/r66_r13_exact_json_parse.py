"""R66 R13: finite, measured exact JSON parse reuse.

Reuses the existing canonical self-organization evaluator and the R10 Native
worker. Only a successful default parse of identical immutable bytes or str
may be reused. All current reads, canonical checks, hashes, lineages and
qualification decisions still execute. A constructor shadow is only a
selection experiment; the complete Native oracle is a separate gate.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
import statistics
import sys
import time
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
E = "research/minimal_core/evidence/integration/"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OBSERVED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
MAIN_ADDITION = "formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean"
MAIN_ADDITION_BLOB = "972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc"
PARENT = "0f9a92112642df5be66bdad8929df89e3b6638cb"
PARENT_TREE = "086f0f302cd9f816a9d4b65873ea0e8479768287"
R12_TESTED = "b3eff22b852d828752e20dd24a44916e2a1bd1ec"
R12_SOURCE = "r66_r12_native_cost_observation.py"
R12_BLOB = "3d72e94be2b5222a65122998c99d5b436ac21f08"
R12_REL = E + "central-core-native-r66-r12-native-cost-observation-48967929590-1/"
R12_RECEIPT = "2eef77732018b4d84a774aa342c9aa3f0195c78b"
R12_RESULT = "065d6e7f72d992a284e82ddc2f0058c36052b524"
R12_ZIP = "a96fdd683f740de87e1ecf750258797daa54f265cb2461fbe8612c159e940bfc"
R12_BOOT = "55603951-2eac-439a-a538-0229b3a97b1d"
R12_RUNNER = "GitHub Actions 1000449179"
R10_SOURCE = "r66_r10_exact_memory_restoration.py"
R10_BLOB = "70f8937d069d157c716ca61b987e2ba46099f273"
I_SOURCE = "r66_r10_exact_memory_restoration_independent.py"
I_BLOB = "8817bcef0e29eaa54227319ee943b61d009f30d9"
R3_SOURCE = "r66_canonical_root_bound_native_qualification_r3.py"
R3_BLOB = "65352ccc69a8326c9bfb7294064e9cd7aa00e2b7"
MODES = ("normal", "optimized")
PARSE_CAP = 8 * 1024 * 1024
HEADROOM_TARGET = 135000000
FLAGS = dict(authority=False, execution_permission=False,
             production_activation=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)
PARSE_SOURCES = {
    "runtime/kuuos_minimal_core_reassembly_v9_r16.py": "6b303bd11fc80d44c106da664204677c442d54d4",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r9.py": "f408431172fb1a479fe1a533442d57fc65ac8db8",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r5.py": "ba3506b644f1a5b7d805d5a6d5fd2d301649b1ca",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r19_r2.py": "eb94134d45a1403461e99b516174ee0657941646",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r11.py": "211c09e35a1d7aba4e291ae03a673cef8fc86ca7",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r16.py": "a7dde00384758269927166724dc8602bea1c3c93",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r8.py": "a32c9ab9499f9bbbc27be0d8d4660684386f5af1",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r28.py": "bd096a9d9d852edbe662a0bff2dce80e0b9bf2a2",
    "runtime/kuuos_minimal_core_reassembly_v9_r21_r12.py": "557b640368dd8449191c50ba9f50492822442e48",
    "research/minimal_core/r33_r3/bound_archive.py": "d7d6f9d57e137c7df95295cef59a5a909a850bc2",
    "research/minimal_core/r34/terminal_read.py": "a98d3a45974c503e73422b000c701b77ae1f207c",
    "research/minimal_core/r22/run_common.py": "35a6230a7609af6a41a752a23166ef67fa2016f9",
    "research/minimal_core/r35/monotone_read.py": "c54738ecbd8490dd2c77a9e8419da982fe65f20c",
    "research/minimal_core/r45/restart_service.py": "31f6cb977b2730a1392fe4340975ea18f4976ad6",
    "research/minimal_core/r3/typed_handoff_adapter.py": "2bb836f8c4970adc56c27d18b465452046af6093",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
}


def need(ok, why):
    if not ok:
        raise ValueError("r66r13:" + why)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def read(path):
    return json.loads(path.read_bytes())


def put(path, value):
    with path.open("xb") as stream:
        stream.write(raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def boot():
    return Path("/proc/sys/kernel/random/boot_id").read_text().strip()


def fixed(name, oid):
    path = HERE.parent / name
    need(path.is_file() and not path.is_symlink() and blob(path.read_bytes()) == oid,
         "source:" + name)
    spec = importlib.util.spec_from_file_location("r66r13_fixed_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def r10_at():
    return fixed(R10_SOURCE, R10_BLOB)


def parse_sites(root):
    sites = {}
    for name, oid in PARSE_SOURCES.items():
        path = root / name
        need(path.is_file() and not path.is_symlink()
             and path.resolve() == path and blob(path.read_bytes()) == oid,
             "parse_source:" + name)
        sites[str(path)] = name
    return sites


def parent(repo, root, out, archive):
    m = r10_at()
    r = m.r9_at()
    need(r.rev(repo, "HEAD^") == PARENT
         and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(repo, PARENT + "^") == R12_TESTED, "lineage")
    need(r.rev(repo, OBSERVED_MAIN + "^{tree}") == OBSERVED_MAIN_TREE
         and r.rev(repo, OBSERVED_MAIN + "^") == MAIN
         and r.git(repo, "diff", "--no-renames", "--name-status", MAIN,
                   OBSERVED_MAIN).decode().splitlines() == ["A\t" + MAIN_ADDITION]
         and r.git(repo, "ls-tree", OBSERVED_MAIN, "--", MAIN_ADDITION).decode().strip()
         == "100644 blob " + MAIN_ADDITION_BLOB + "\t" + MAIN_ADDITION,
         "exact_observed_main_change_scope")
    put(out / "r66-r13-main-change-scope.json", dict(
        fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        old_root_is_first_parent=True,
        only_added_path=MAIN_ADDITION, added_git_blob=MAIN_ADDITION_BLOB,
        added_mode="100644", tracked_native_and_self_organization_sources_unchanged=True,
        change_scope_checked=True, formal_compatibility_bridge_certified=False,
        current_base_matches=False, current_main_certified=False, **FLAGS))
    for name, oid in ((R12_SOURCE, R12_BLOB), (R10_SOURCE, R10_BLOB),
                      (I_SOURCE, I_BLOB), (R3_SOURCE, R3_BLOB)):
        need(r.rev(repo, "HEAD:" + D + name) == oid, "retained_source:" + name)
    need(boot() != R12_BOOT and os.environ["RUNNER_NAME"] != R12_RUNNER,
         "distinct_R12_runner")
    r.candidate_check(root)
    r.fixture_check(root, out / "reexecution")
    parse_sites(root)
    arc = r.load(root / D / r.R62, r.R62_BLOB, "r66r13_R12_archive")
    receipt = arc.archive(repo, archive, R12_REL, PARENT, R12_RECEIPT, R12_ZIP, 338)
    prior = repo / R12_REL
    result_path = prior / "r66-r12-result.json"
    result = read(result_path)
    need(blob(result_path.read_bytes()) == R12_RESULT
         and receipt["status"] == result["status"] == "R66_R12_BOUNDED_NATIVE_COST_OBSERVED"
         and receipt["tested_head"] == R12_TESTED
         and receipt["run_id"] == "48967929590"
         and receipt["runner"] == R12_RUNNER
         and receipt["current_base_matches"] is True
         and receipt["observed_main_at_publication"] == MAIN, "R12_receipt")
    need(result["diagnostic_observation_complete"] is True
         and result["probe_step_outcome"] == "failure"
         and result["new_candidate_selected"] is None
         and result["prior_R11_outcome"] == "NO_CHANGE"
         and all(result[k] is False for k in (
             "optimization_speedup_certified", "canonical_scoped_live_reexecution_certified",
             "canonical_scoped_qualification_observed", "independent_runner_certified",
             "resource_contract_changed", "raw_inputs_or_keys_recorded", "full_event_trace_captured")),
         "diagnostic_not_qualification")
    source_pins = {D + R10_SOURCE: R10_BLOB, D + R3_SOURCE: R3_BLOB,
                   D + R12_SOURCE: R12_BLOB}
    need(result["source_pins"] == source_pins, "R12_sources")
    observation = fixed(R12_SOURCE, R12_BLOB)
    # Reconstruct historical streams under their explicit historical boot.
    # This expected-boot binding is not a claim about this process's boot.
    observation.boot = lambda: R12_BOOT
    streams = {}
    for kind, sub in (("old", "crash"), ("fresh", "fresh")):
        path = prior / "reexecution/replay" / sub
        profile = observation.profile_audit(path / "r66-r12-profile-normal.jsonl", kind, source_pins)
        cost = observation.cost_audit(path / "r66-r12-shared-cost-normal.jsonl", kind, source_pins)
        saved_profile = result["profiles"][kind]
        need({k: v for k, v in profile.items() if k not in ("top_leaf", "top_inclusive")}
             == {k: v for k, v in saved_profile.items() if k not in ("top_leaf", "top_inclusive")},
             "historical_profile_metadata:" + kind)
        rows, _ = observation.read_stream(path / "r66-r12-profile-normal.jsonl",
                                          observation._STACK_BYTES, observation._MAX_SAMPLES + 2)
        leaves, inclusive = Counter(), Counter()
        for row in rows:
            if row["type"] == "sample":
                keys = [frame[0] + ":" + frame[1] for frame in row["stack"]]
                leaves[keys[0]] += 1
                inclusive.update(set(keys))
        # Tied rankings may have a different insertion order across processes.
        # Validate saved counts and the top-25 cutoff against complete raw counts.
        r.rank_audit(leaves, saved_profile["top_leaf"], 25)
        r.rank_audit(inclusive, saved_profile["top_inclusive"], 25)
        need(cost == result["call_costs"][kind]
             and profile["header"]["pid"] == cost["header"]["pid"],
             "historical_cost_reconstruction:" + kind)
        need(profile["partial"] is cost["partial"] is (kind == "fresh"),
             "historical_completion_scope:" + kind)
        streams[kind] = dict(samples=profile["samples"], calls=cost["observed_calls"],
                             pressure_windows=cost["pressure_windows"],
                             partial=cost["partial"], profile_sha256=profile["sha256"],
                             cost_sha256=cost["sha256"], sites=cost["sites"])
    cycle_path = prior / "r65-cycle-normal.json"
    cycle = read(cycle_path)
    need(h(cycle_path.read_bytes()) == result["cycle_sha256"]
         and cycle == result["cycle_observation"] and cycle["boot"] == R12_BOOT
         and cycle["total_cpu_usec"] == 180039137
         and cycle["total_cpu_usec"] == cycle["cgroup_cpu"]["usage_usec"] + cycle["monitor_cpu_usec"]
         and cycle["refusal"] == "CPU_BUDGET" and cycle["exit_code"] == -9
         and cycle["kill_issued"] is cycle["drained"] is True
         and cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
         and cycle["poll_interval_ms"] == 20, "historical_whole_cycle")
    need((streams["old"]["calls"], streams["old"]["samples"],
          streams["fresh"]["calls"], streams["fresh"]["samples"])
         == (671626, 136, 420864, 89), "historical_scope")
    old = read(out / "r66-r12-parent-audit.json")
    need(old["exact_git_bytes"] is old["prior_R10_independent_remains_failed"] is True
         and old["normalized_prior_self_organization_outcome"] == "NO_CHANGE"
         and old["rollback_performed"] is False, "prior_failures_retained")
    put(out / "r66-r13-parent-audit.json", dict(
        archive_members=338, archive_sha256=R12_ZIP, receipt_blob=R12_RECEIPT,
        result_blob=R12_RESULT, exact_git_bytes=True, expected_historical_boot=R12_BOOT,
        current_boot=boot(), current_runner=os.environ["RUNNER_NAME"],
        raw_streams_reconstructed=True, historical_streams=streams,
        prior_whole_cycle_cpu_usec=cycle["total_cpu_usec"],
        prior_R12_diagnostic_success_preserved=True, prior_R12_native_failure_preserved=True,
        prior_R10_independent_failure_preserved=True, prior_R11_outcome="NO_CHANGE",
        prior_audit_sha256=h((out / "r66-r12-parent-audit.json").read_bytes()),
        R12_raw_parse_input_trace_available=False, **FLAGS))

"""R13 pure JSON parse reuse for explicitly pinned caller sites.

Only successful default json.loads results are retained, under complete
immutable input equality. Mutable outputs are reconstructed privately on
every hit. No file, checkpoint, qualification, or permission is cached.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import io
import json
import os
import pickle
import sys
import threading
from collections import OrderedDict

_STDLIB_LOADS = json.loads
_PICKLE_LOADS = pickle.loads
_PICKLER = pickle.Pickler
_CAP = 8 * 1024 * 1024
_ENTRY_OPTIONS = (16, 32, 64)
_SCANNER_FIELDS = ("object_hook", "object_pairs_hook", "parse_int",
                   "parse_float", "parse_constant", "strict")


def _parse_need(ok, why):
    if not ok:
        raise ValueError("r66r13_parse:" + why)


class _JsonResultPickler(_PICKLER):
    # Exact builtin containers/scalars take the C path. Reject custom objects
    # before any user reducer is invoked. Only an internal result is pickled.
    def reducer_override(self, obj):
        raise TypeError("r66r13_parse:non_builtin_result:" + type(obj).__name__)


def _result_payload(value):
    stream = io.BytesIO()
    writer = _JsonResultPickler(stream, protocol=4)
    # Preserve the original decoder's internal alias structure, including
    # repeated object-key strings. R10 audits pickle bytes of restored images.
    writer.dump(value)
    return stream.getvalue()


def _site_counts():
    return dict(calls=0, hits=0, misses=0, bypasses=0, failures=0,
                original_rechecks=0, cross_site_hits=0)


def _parse_function_stamp(function):
    code = getattr(function, "__code__", None)
    defaults = getattr(function, "__defaults__", None)
    keywords = getattr(function, "__kwdefaults__", None)
    if code is None:
        return None
    if keywords is None:
        items = None
    elif (type(keywords) is dict and len(keywords) <= 16
          and all(type(key) is str and len(key) <= 128 for key in keywords)):
        items = tuple(keywords.items())
    else:
        return None
    return code, defaults, items


def _parse_function_unchanged(function, stamp):
    if stamp is None:
        return False
    code, defaults, items = stamp
    if function.__code__ is not code or function.__defaults__ is not defaults:
        return False
    keywords = function.__kwdefaults__
    if items is None:
        return keywords is None
    return (type(keywords) is dict and len(keywords) == len(items)
            and all(key in keywords and keywords[key] is value for key, value in items))


class PureJsonParseMemo:
    def __init__(self, original_loads, *, sites, cap_bytes=_CAP,
                 max_entries=32, min_input_bytes=256, recheck_every=128):
        _parse_need(original_loads is _STDLIB_LOADS, "original_loads")
        _parse_need(cap_bytes == _CAP and max_entries in _ENTRY_OPTIONS, "budget")
        _parse_need(type(min_input_bytes) is int and 0 <= min_input_bytes <= _CAP,
                    "minimum_input")
        _parse_need(recheck_every == 128, "recheck_interval")
        sites = tuple(sites)
        _parse_need(0 < len(sites) <= 16 and len(set(sites)) == len(sites)
                    and all(type(s) is str and s and len(s.encode("utf-8")) <= 1024
                            for s in sites), "site_domain")
        self.original = original_loads
        self.expected_dispatch = original_loads
        self.sites = frozenset(sites)
        self.by_site = {s: _site_counts() for s in sorted(sites)}
        self.cap_bytes = cap_bytes
        self.max_entries = max_entries
        self.minimum = min_input_bytes
        self.recheck_every = recheck_every
        self.owner = (os.getpid(), threading.get_ident())
        self.decoder = json._default_decoder
        self.decoder_type = json.JSONDecoder
        self.decoder_state = dict(vars(self.decoder))
        self.decoder_keys = frozenset(self.decoder_state)
        self.scanner = getattr(self.decoder, "scan_once", None)
        self.scanner_state = {n: getattr(self.scanner, n, object()) for n in _SCANNER_FIELDS}
        self.decode_method = self.decoder_type.decode
        self.raw_decode_method = self.decoder_type.raw_decode
        self.detect_encoding = json.detect_encoding
        # Four bounded snapshots cover in-place function changes after this
        # memo is constructed. This is not a claim to guard arbitrary globals.
        self.function_stamps = tuple((function, _parse_function_stamp(function))
                                     for function in (self.original, self.decode_method,
                                                      self.raw_decode_method, self.detect_encoding))
        self.json_error = json.JSONDecodeError
        self.constants = json.decoder._CONSTANTS
        self.constant_values = dict(self.constants)
        self.int_limit = sys.get_int_max_str_digits()
        self.recursion_limit = sys.getrecursionlimit()
        self.primitive_parse_int = int
        self.primitive_parse_float = float
        self.cache = OrderedDict()
        # Include bounded metadata and possible source-pair observations.
        self.metadata_bytes = (4096 + 1024 * len(sites) + 512 * len(sites) ** 2
                               + sum(sys.getsizeof(site) for site in sites)
                               + 512 * len(self.function_stamps)
                               + sum(sys.getsizeof(key) + 64
                                     for _, stamp in self.function_stamps if stamp is not None
                                     for key, _ in (stamp[2] or ())))
        self.bytes = self.metadata_bytes
        self.peak = self.bytes
        self.calls = self.hits = self.misses = self.bypasses = 0
        self.failures = self.evictions = self.rechecks = self.invalidations = 0
        self.guard_bypasses = self.unsupported_bypasses = 0
        self.small_or_large_bypasses = self.uncacheable_results = 0
        self.unknown_site_calls = self.cross_hits = 0
        self.checked_pairs = set()
        self.source_pairs = {}
        d = self.decoder
        constant_parser = getattr(d, "parse_constant", None)
        # A preexisting custom decoder is not adopted as a trusted baseline.
        self.default_contract = (
            type(d) is self.decoder_type
            and self.decoder_type is json.decoder.JSONDecoder
            and d.object_hook is None and d.object_pairs_hook is None
            and d.parse_int is int and d.parse_float is float and d.strict is True
            and getattr(constant_parser, "__self__", None) is self.constants
            and getattr(constant_parser, "__name__", None) == "__getitem__"
            and set(self.constants) == {"NaN", "Infinity", "-Infinity"}
            and all(type(v) is float for v in self.constants.values())
            and type(d.scan_once).__module__ == "_json"
            and type(d.scan_once).__name__ == "Scanner"
            and all(self.scanner_state[n] is getattr(d, n) for n in _SCANNER_FIELDS)
            and "decode" not in self.decoder_state
            and "raw_decode" not in self.decoder_state
            and type(d.memo) is dict and not d.memo
            and all(stamp is not None for _, stamp in self.function_stamps)
        )

    def bind_dispatch(self, dispatch):
        _parse_need(callable(dispatch) and self.calls == 0, "dispatch_binding")
        self.expected_dispatch = dispatch

    def active(self):
        if (not self.default_contract
                or (os.getpid(), threading.get_ident()) != self.owner
                or threading.active_count() != 1
                or json.loads is not self.expected_dispatch
                or json._default_decoder is not self.decoder
                or json.JSONDecoder is not self.decoder_type
                or json.decoder.JSONDecoder is not self.decoder_type
                or self.decoder_type.decode is not self.decode_method
                or self.decoder_type.raw_decode is not self.raw_decode_method
                or json.detect_encoding is not self.detect_encoding
                or json.JSONDecodeError is not self.json_error
                or json.decoder.JSONDecodeError is not self.json_error
                or pickle.loads is not _PICKLE_LOADS
                or pickle.Pickler is not _PICKLER
                or sys.get_int_max_str_digits() != self.int_limit
                or sys.getrecursionlimit() != self.recursion_limit
                or json.decoder._CONSTANTS is not self.constants
                or not all(_parse_function_unchanged(function, stamp)
                           for function, stamp in self.function_stamps)):
            return False
        state = vars(self.decoder)
        return (state.keys() == self.decoder_keys
                and all(state[k] is v for k, v in self.decoder_state.items())
                and all(getattr(self.scanner, n, None) is v
                        for n, v in self.scanner_state.items())
                and not self.decoder.memo
                and self.constants.keys() == self.constant_values.keys()
                and all(self.constants[k] is v for k, v in self.constant_values.items()))

    def _original(self, site_row, value):
        try:
            return self.original(value)
        except BaseException:
            self.failures += 1
            if site_row is not None:
                site_row["failures"] += 1
            raise

    def _bypass(self, row, value):
        self.bypasses += 1
        if row is not None:
            row["bypasses"] += 1
        return self._original(row, value)

    def _remove(self, key):
        entry = self.cache.pop(key, None)
        if entry is not None:
            self.bytes -= entry[1]
            self.invalidations += 1

    def parse(self, site, value):
        self.calls += 1
        if type(site) is not str or site not in self.sites:
            self.unknown_site_calls += 1
            return self._bypass(None, value)
        row = self.by_site[site]
        row["calls"] += 1
        if type(value) not in (bytes, str):
            self.unsupported_bypasses += 1
            return self._bypass(row, value)
        if len(value) < self.minimum or len(value) > self.cap_bytes:
            self.small_or_large_bypasses += 1
            return self._bypass(row, value)
        if not self.active():
            self.guard_bypasses += 1
            return self._bypass(row, value)
        # Full equality of the actual immutable input; the type tag prevents
        # bytes and str representations from being identified.
        key = (0 if type(value) is bytes else 1, value)
        entry = self.cache.get(key)
        if entry is not None:
            self.hits += 1
            row["hits"] += 1
            self.cache.move_to_end(key)
            payload, cost, origin = entry
            cross = origin != site
            pair = (origin, site)
            if cross:
                self.cross_hits += 1
                row["cross_site_hits"] += 1
                self.source_pairs[pair] = self.source_pairs.get(pair, 0) + 1
            recheck = (self.hits == 1 or self.hits % self.recheck_every == 0
                       or (cross and pair not in self.checked_pairs))
            if recheck:
                try:
                    expected = self._original(row, value)
                    _parse_need(_result_payload(expected) == payload, "original_parse_mismatch")
                except BaseException:
                    self._remove(key)
                    raise
                self.rechecks += 1
                row["original_rechecks"] += 1
                if cross:
                    self.checked_pairs.add(pair)
            return _PICKLE_LOADS(payload)
        self.misses += 1
        row["misses"] += 1
        result = self._original(row, value)
        # The raw input is immutable. A default parse returns only builtin
        # JSON values; the strict pickler additionally refuses custom reducers.
        try:
            payload = _result_payload(result)
        except (TypeError, ValueError, pickle.PicklingError, RecursionError, OverflowError):
            self.uncacheable_results += 1
            return result
        cost = sys.getsizeof(value) + sys.getsizeof(payload) + sys.getsizeof(site) + 256
        if cost <= self.cap_bytes - self.metadata_bytes:
            while self.cache and (len(self.cache) >= self.max_entries
                                  or self.bytes + cost > self.cap_bytes):
                _, (_, old_cost, _) = self.cache.popitem(last=False)
                self.bytes -= old_cost
                self.evictions += 1
            self.cache[key] = (payload, cost, site)
            self.bytes += cost
            self.peak = max(self.peak, self.bytes)
        else:
            self.uncacheable_results += 1
        return result

    def report(self):
        _parse_need(self.calls == self.hits + self.misses + self.bypasses, "call_accounting")
        _parse_need(self.bytes == self.metadata_bytes + sum(v[1] for v in self.cache.values())
                    and self.bytes <= self.peak <= self.cap_bytes
                    and len(self.cache) <= self.max_entries, "cache_accounting")
        return dict(
            calls=self.calls, hits=self.hits, misses=self.misses, bypasses=self.bypasses,
            failures=self.failures, evictions=self.evictions, original_rechecks=self.rechecks,
            invalidations=self.invalidations, guard_bypasses=self.guard_bypasses,
            unsupported_bypasses=self.unsupported_bypasses,
            small_or_large_bypasses=self.small_or_large_bypasses,
            uncacheable_results=self.uncacheable_results,
            unknown_site_calls=self.unknown_site_calls, cross_site_hits=self.cross_hits,
            source_pairs=[[a, b, n] for (a, b), n in sorted(self.source_pairs.items())],
            checked_source_pairs=[list(p) for p in sorted(self.checked_pairs)],
            by_site={s: dict(v) for s, v in self.by_site.items()},
            entries=len(self.cache), max_entries=self.max_entries,
            accounted_cache_bytes=self.bytes, peak_accounted_cache_bytes=self.peak,
            metadata_reserved_bytes=self.metadata_bytes, cap_bytes=self.cap_bytes,
            resident_cache_only=True, transient_allocations_included=False,
            min_input_bytes=self.minimum, exact_immutable_input=True,
            type_distinct_keys=True, fresh_mutable_output=True,
            default_json_only=True, external_pickle_loaded=False,
            failed_parse_results_cached=False, source_input_recorded=False,
            qualification_results_cached=False,
        )

    def clear(self):
        self.cache.clear()
        self.bytes = self.metadata_bytes

def parse_memo_selftest():
    """Adversarial default-parser and return-isolation checks; no I/O.

    Run before installing a live dispatcher. Temporary stdlib decoder and
    process-limit changes are restored even when a check fails.
    """
    _parse_need(json.loads is _STDLIB_LOADS, "selftest_before_dispatch")
    original_decoder = json._default_decoder
    original_int_limit = sys.get_int_max_str_digits()
    original_recursion_limit = sys.getrecursionlimit()
    constants = json.decoder._CONSTANTS
    original_nan = constants["NaN"]
    # Preserve the function objects and the contents of mutable keyword
    # defaults, not just their identities, across adversarial checks.
    function_state = [
        (fn, fn.__code__, fn.__defaults__, fn.__kwdefaults__,
         dict(fn.__kwdefaults__) if fn.__kwdefaults__ is not None else None)
        for fn in (_STDLIB_LOADS, json.JSONDecoder.decode)
    ]
    sites = ("fixture/A", "fixture/B")

    def make():
        return PureJsonParseMemo(_STDLIB_LOADS, sites=sites,
                                 max_entries=32, min_input_bytes=0)

    def captured(fn, value):
        try:
            return ("ok", _result_payload(fn(value)))
        except (ValueError, TypeError, UnicodeError, RecursionError,
                OverflowError) as exc:
            return ("error", type(exc).__name__, str(exc))

    valid = (
        b'{"a":true,"b":1,"c":1.0,"d":-0.0,"e":null}',
        b'{"duplicate":1,"between":2,"duplicate":3}',
        '[NaN,Infinity,-Infinity,1e400,-1e400,-0.0]',
        '"\\ud800"',
        '{"unicode":"日本語😀","escape":"\\u0000"}',
        b'\xef\xbb\xbf{"bom":1}',
        '{"utf16":"値"}'.encode("utf-16"),
        '{"utf32":"値"}'.encode("utf-32"),
        '[[],{},[{},[]],{"x":[1,2,{"y":3}]}]',
        '1234567890123456789012345678901234567890',
        '"immutable_scalar"',
        ' true \n',
    )
    invalid = (
        b'{', b'{"a":1,}', b'[1] trailing', b'"\x01"',
        b'\xff', '\ufeff{}', b'{"n":01}', b'{"n":+1}',
        b'\xff\xfe{', [], memoryview(b'{}'), None,
    )
    try:
        memo = make()
        _parse_need(memo.default_contract and memo.active(), "default_guard_active")
        for value in valid:
            expected = captured(_STDLIB_LOADS, value)
            _parse_need(expected[0] == "ok", "valid_fixture")
            for site in sites:
                _parse_need(captured(lambda raw: memo.parse(site, raw), value)
                            == expected, "default_value_bits_order_or_refusal")
        for value in invalid:
            expected = captured(_STDLIB_LOADS, value)
            _parse_need(expected[0] == "error", "invalid_fixture")
            before = len(memo.cache)
            for _ in range(2):
                _parse_need(captured(lambda raw: memo.parse(sites[0], raw), value)
                            == expected and len(memo.cache) == before,
                            "failure_not_cached")
        measured = memo.report()
        _parse_need(measured["cross_site_hits"] > 0
                    and measured["checked_source_pairs"] == [[sites[0], sites[1]]],
                    "cross_site_original_recheck")

        raw = b'{"root":[{"x":[1,2,3]}],"other":{"v":true}}'
        isolated = make()
        first = isolated.parse(sites[0], raw)
        second = isolated.parse(sites[0], raw)
        _parse_need(first is not second and first["root"] is not second["root"]
                    and first["root"][0] is not second["root"][0]
                    and first["root"][0]["x"] is not second["root"][0]["x"],
                    "fresh_nested_containers")
        first["root"][0]["x"].append(99)
        second["other"].clear()
        _parse_need(_result_payload(isolated.parse(sites[0], raw))
                    == _result_payload(_STDLIB_LOADS(raw)), "return_mutation_isolated")

        # Default JSON scanners share repeated dictionary-key strings inside
        # a result graph. Preserve that topology for original consumers that
        # serialize the parsed value again with protocol 5 (R10 restoration).
        alias_raw = (b'[{"repeated_long_key":1},{"repeated_long_key":2},'
                     b'{"nested":{"repeated_long_key":3}}]')
        aliased = make()
        alias_original = _STDLIB_LOADS(alias_raw)
        aliased.parse(sites[0], alias_raw)
        alias_hit = aliased.parse(sites[0], alias_raw)
        _parse_need(next(iter(alias_original[0])) is next(iter(alias_original[1]))
                    and next(iter(alias_hit[0])) is next(iter(alias_hit[1]))
                    and pickle.dumps(alias_original, protocol=5)
                    == pickle.dumps(alias_hit, protocol=5),
                    "internal_key_alias_and_R10_pickle_preserved")

        tagged = make()
        tagged.parse(sites[0], b'{"v":1}')
        tagged.parse(sites[0], '{"v":1}')
        _parse_need(tagged.misses == 2 and len(tagged.cache) == 2,
                    "bytes_str_not_identified")
        mutable = bytearray(b'{"v":1}')
        bypass = make()
        _parse_need(bypass.parse(sites[0], mutable) == {"v": 1}, "bytearray_first")
        mutable[-2] = ord("2")
        _parse_need(bypass.parse(sites[0], mutable) == {"v": 2}
                    and not bypass.cache and bypass.unsupported_bypasses == 2,
                    "mutable_input_bypassed")

        changed_limit = make()
        changed_limit.parse(sites[0], raw)
        sys.set_int_max_str_digits(640 if original_int_limit != 640 else 641)
        _parse_need(not changed_limit.active()
                    and captured(lambda value: changed_limit.parse(sites[0], value), raw)
                    == captured(_STDLIB_LOADS, raw), "integer_limit_bypass")
        digits = "1" * (sys.get_int_max_str_digits() + 1)
        _parse_need(captured(lambda value: changed_limit.parse(sites[0], value), digits)
                    == captured(_STDLIB_LOADS, digits), "integer_limit_refusal")
        sys.set_int_max_str_digits(original_int_limit)

        changed_depth = make()
        changed_depth.parse(sites[0], raw)
        sys.setrecursionlimit(original_recursion_limit + 1)
        _parse_need(not changed_depth.active()
                    and captured(lambda value: changed_depth.parse(sites[0], value), raw)
                    == captured(_STDLIB_LOADS, raw), "recursion_limit_bypass")
        sys.setrecursionlimit(original_recursion_limit)

        changed_constant = make()
        changed_constant.parse(sites[0], '[NaN]')
        constants["NaN"] = 0.0
        _parse_need(not changed_constant.active()
                    and changed_constant.parse(sites[0], '[NaN]') == [0.0],
                    "constant_mutation_bypass")
        constants["NaN"] = original_nan

        changed_code = make()
        changed_code.parse(sites[0], raw)
        decode_function = json.JSONDecoder.decode
        original_code = decode_function.__code__
        def altered_decode(self, value, _w=None):
            return {"changed_function_code": True}
        try:
            decode_function.__code__ = altered_decode.__code__
            _parse_need(not changed_code.active()
                        and changed_code.parse(sites[0], raw)
                        == _STDLIB_LOADS(raw) == {"changed_function_code": True}
                        and changed_code.hits == 0 and changed_code.guard_bypasses == 1,
                        "function_code_mutation_bypass")
        finally:
            decode_function.__code__ = original_code

        changed_defaults = make()
        changed_defaults.parse(sites[0], raw)
        original_defaults = decode_function.__defaults__
        def altered_whitespace(value, offset=0):
            raise ValueError("selftest_changed_decode_default")
        try:
            decode_function.__defaults__ = (altered_whitespace,)
            expected = captured(_STDLIB_LOADS, raw)
            _parse_need(not changed_defaults.active() and expected[0] == "error"
                        and captured(lambda value: changed_defaults.parse(sites[0], value), raw)
                        == expected and changed_defaults.hits == 0
                        and changed_defaults.guard_bypasses == 1,
                        "function_defaults_mutation_bypass")
        finally:
            decode_function.__defaults__ = original_defaults

        changed_kwdefaults = make()
        changed_kwdefaults.parse(sites[0], raw)
        keyword_defaults = _STDLIB_LOADS.__kwdefaults__
        original_hook = keyword_defaults["object_hook"]
        def altered_keyword_hook(value):
            return dict(value, changed_keyword_default=True)
        try:
            # In-place mutation retains the keyword-default dict identity.
            keyword_defaults["object_hook"] = altered_keyword_hook
            _parse_need(not changed_kwdefaults.active()
                        and captured(lambda value: changed_kwdefaults.parse(sites[0], value), raw)
                        == captured(_STDLIB_LOADS, raw)
                        and changed_kwdefaults.hits == 0
                        and changed_kwdefaults.guard_bypasses == 1,
                        "function_kwdefaults_mutation_bypass")
        finally:
            keyword_defaults["object_hook"] = original_hook

        # C scanners retain their construction-time callbacks even if the
        # public decoder attributes are later reset to apparent defaults.
        callback_count = [0]
        def hidden_hook(value):
            callback_count[0] += 1
            return dict(value, callback_count=callback_count[0])
        decoder = json.JSONDecoder(object_hook=hidden_hook)
        decoder.object_hook = None
        json._default_decoder = decoder
        hidden = make()
        _parse_need(not hidden.default_contract and not hidden.active(),
                    "hidden_scanner_hook_rejected")
        _parse_need(hidden.parse(sites[0], '{"v":1}') == {"v": 1, "callback_count": 1}
                    and hidden.parse(sites[0], '{"v":1}') == {"v": 1, "callback_count": 2}
                    and not hidden.cache and hidden.hits == 0 and callback_count[0] == 2,
                    "hidden_hook_original_behavior")
        json._default_decoder = original_decoder

        callback_count[0] = 0
        def hidden_integer(value):
            callback_count[0] += 1
            return int(value) + callback_count[0]
        decoder = json.JSONDecoder(parse_int=hidden_integer)
        decoder.parse_int = int
        json._default_decoder = decoder
        hidden_int = make()
        _parse_need(not hidden_int.default_contract and not hidden_int.active(),
                    "hidden_scanner_integer_rejected")
        _parse_need(hidden_int.parse(sites[0], '{"v":1}') == {"v": 2}
                    and hidden_int.parse(sites[0], '{"v":1}') == {"v": 3}
                    and not hidden_int.cache and hidden_int.hits == 0
                    and callback_count[0] == 2, "hidden_integer_original_behavior")
        json._default_decoder = original_decoder

        reducer_calls = []
        class CustomResult:
            def __reduce__(self):
                reducer_calls.append(True)
                raise RuntimeError("must_not_call_user_reducer")
        class DictSubclass(dict):
            def __reduce__(self):
                reducer_calls.append(True)
                raise RuntimeError("must_not_call_user_reducer")
        for value in (CustomResult(), DictSubclass(a=1)):
            try:
                _result_payload(value)
            except TypeError:
                pass
            else:
                raise ValueError("r66r13_parse:selftest_custom_result_pickled")
        _parse_need(not reducer_calls, "custom_reducer_not_called")
        _parse_need(make().active(), "default_guard_restored")
        return dict(default_value_fixtures=len(valid), exact_refusal_fixtures=len(invalid),
                    default_value_order_float_bits=True, fresh_nested_containers=True,
                    returned_mutation_isolated=True, mutable_input_bypassed=True,
                    nested_key_alias_preserved=True, original_protocol5_bytes_preserved=True,
                    bytes_str_distinct=True, cross_site_original_recheck=True,
                    changed_integer_limit_bypassed=True,
                    changed_recursion_limit_bypassed=True, changed_constant_bypassed=True,
                    changed_function_code_bypassed=True,
                    changed_function_defaults_bypassed=True,
                    changed_function_kwdefaults_bypassed=True,
                    hidden_scanner_hook_bypassed=True, hidden_scanner_integer_bypassed=True,
                    custom_reducers_refused=2, no_live_state_or_authority_cached=True)
    finally:
        for fn, code, defaults, kwdefaults, kwvalues in function_state:
            fn.__code__ = code
            fn.__defaults__ = defaults
            fn.__kwdefaults__ = kwdefaults
            if kwdefaults is not None:
                kwdefaults.clear()
                kwdefaults.update(kwvalues)
        json._default_decoder = original_decoder
        constants["NaN"] = original_nan
        sys.set_int_max_str_digits(original_int_limit)
        sys.setrecursionlimit(original_recursion_limit)

"""Finite R13 parse candidates on actual pinned constructor observations.

Root supplies parse_sites, canonical setup/pins, persistence helpers, and
PureJsonParseMemo. This bounded fixture trace is not a full Native trace.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
import os
import pickle
import statistics
import sys
import tempfile
import time
from collections import Counter
from pathlib import Path

_R13_MODES = ("normal", "optimized")
_R13_ORDERS = ("observed", "reversed")
_R13_POLICIES = ("original", "parse16", "parse32", "parse64")
_R13_TRIALS = 5
_R13_PARSE_CAP = 8 * 1024 * 1024
_R13_MAX_EVENTS = 100000
_R13_TRACE_BYTES = 64 * 1024 * 1024
_R13_BATCH_BYTES = 4 * 1024 * 1024
_R13_BATCH_EVENTS = 64


def r13_setup(repo, root, out):
    m = r10_at()
    r8 = m.r9_at().r8_at()
    return m, r8, r8.setup(repo, root, out)


def _r13_input_fingerprint(site, value, payload):
    label = site.encode()
    data = value if type(value) is bytes else value.encode("utf-8", "surrogatepass")
    digest = hashlib.sha256()
    for item in (label, b"bytes" if type(value) is bytes else b"str", data, payload):
        digest.update(len(item).to_bytes(8, "big"))
        digest.update(item)
    return digest.hexdigest()


def r13_trace_pin(events, values):
    digest = hashlib.sha256()
    # Each unique full input/output was hashed once at capture. The event
    # sequence uses canonical IDs; no duplicate input bytes are retained.
    for event in events:
        data = raw([event[0], event[1], values[event][3]])
        digest.update(len(data).to_bytes(8, "big") + data)
    return digest.hexdigest()


def r13_capture(root, r6):
    sites = parse_sites(root)
    original = json.loads
    need(original is _STDLIB_LOADS, "r13_capture_original_parser")
    values, identities, events = {}, {}, []
    observed, skipped, failures = Counter(), Counter(), Counter()
    cost = 0

    def dispatch(value, *args, **kwargs):
        nonlocal cost
        frame = sys._getframe(1)
        try:
            site = sites.get(frame.f_code.co_filename)
        finally:
            del frame
        if site is None or args or kwargs:
            return original(value, *args, **kwargs)
        observed[site] += 1
        try:
            result = original(value)
        except BaseException as exc:
            failures[type(exc).__name__] += 1
            raise
        if type(value) not in (bytes, str):
            skipped["unsupported_input"] += 1
            return result
        if len(events) >= _R13_MAX_EVENTS:
            skipped["event_limit"] += 1
            return result
        try:
            payload = _result_payload(result)
        except (TypeError, ValueError, pickle.PicklingError, RecursionError, OverflowError):
            skipped["unsupported_result"] += 1
            return result
        if len(payload) > _R13_BATCH_BYTES:
            skipped["individual_result_limit"] += 1
            return result
        key = (site, 0 if type(value) is bytes else 1, value)
        event = identities.get(key)
        if event is None:
            amount = sys.getsizeof(value) + sys.getsizeof(payload) + sys.getsizeof(site) + 256
            if cost + amount > _R13_TRACE_BYTES:
                skipped["unique_payload_limit"] += 1
                return result
            event = (site, len(values))
            identities[key] = event
            values[event] = (value, payload, amount, _r13_input_fingerprint(site, value, payload))
            cost += amount
        else:
            need(values[event][1] == payload, "r13_original_parse_inconsistent")
        events.append(event)
        return result

    json.loads = dispatch
    try:
        with tempfile.TemporaryDirectory(prefix="r66-r13-constructor-") as directory:
            path = Path(directory)
            r6.archive_preflight(root, path)
            preflight = read(path / "r65-r6-archive-preflight.json")
    finally:
        dispatcher_unchanged = json.loads is dispatch
        json.loads = original
        need(dispatcher_unchanged, "r13_capture_dispatcher_changed")
    need(preflight["exact_projection"] is preflight["all_prefix_read_sequences_equal"]
         is preflight["altered_file_refused"] is True, "r13_constructor_oracle")
    parse_sites(root)
    need(len(events) >= 30 and len(values) >= 2, "r13_observed_trace_domain")
    need(len(events) <= _R13_MAX_EVENTS and cost <= _R13_TRACE_BYTES,
         "r13_observation_budget")
    trace = dict(
        observed_sites=dict(observed), captured_events=len(events),
        unique_site_inputs=len(values), accounted_payload_bytes=cost,
        skipped=dict(skipped), original_failures=dict(failures),
        trace_sha256=r13_trace_pin(events, values), archive_preflight=preflight,
        max_events=_R13_MAX_EVENTS, unique_payload_cap=_R13_TRACE_BYTES,
        individual_result_cap=_R13_BATCH_BYTES,
        actual_constructor_observation=True, full_live_workload_observed=False,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        raw_inputs_persisted=False,
    )
    return events, values, trace


def _r13_batches(events, values):
    batch, size = [], 0
    for event in events:
        amount = len(values[event][1])
        if batch and (len(batch) == _R13_BATCH_EVENTS or size + amount > _R13_BATCH_BYTES):
            yield batch
            batch, size = [], 0
        batch.append(event)
        size += amount
    if batch:
        yield batch


def _r13_measure_once(events, values, policy, sites):
    need(policy in _R13_POLICIES, "r13_policy")
    original = json.loads
    need(original is _STDLIB_LOADS, "r13_measure_original_parser")
    memo = None if policy == "original" else PureJsonParseMemo(
        original, sites=sites, cap_bytes=_R13_PARSE_CAP,
        max_entries=int(policy[5:]), min_input_bytes=256, recheck_every=128,
    )
    elapsed = exact = mutable = batches = 0
    try:
        for batch in _r13_batches(events, values):
            start = time.process_time_ns()
            if memo is None:
                outputs = [original(values[event][0]) for event in batch]
            else:
                outputs = [memo.parse(event[0], values[event][0]) if event[0] in memo.sites
                           else original(values[event][0]) for event in batch]
            elapsed += time.process_time_ns() - start
            # Output verification and bounded retention are outside timing.
            ids = [id(value) for value in outputs if type(value) in (dict, list)]
            need(len(ids) == len(set(ids)), "r13_mutable_output_alias")
            mutable += len(ids)
            for event, output in zip(batch, outputs, strict=True):
                need(_result_payload(output) == values[event][1], "r13_exact_parse_result")
            exact += len(batch)
            batches += 1
            del outputs
        stats = memo.report() if memo is not None else None
        if stats is not None:
            need(stats["calls"] == sum(event[0] in memo.sites for event in events)
                 and stats["failures"] == 0
                 and stats["unknown_site_calls"] == 0
                 and stats["entries"] <= int(policy[5:])
                 and stats["peak_accounted_cache_bytes"] <= _R13_PARSE_CAP,
                 "r13_measured_parse_contract")
        need(elapsed > 0 and exact == len(events), "r13_measurement")
        return dict(cpu_ns=elapsed, exact_results=exact,
                    mutable_outputs_checked=mutable, timing_batches=batches,
                    untrained_site_bypasses=sum(event[0] not in sites for event in events),
                    output_batch_cap_bytes=_R13_BATCH_BYTES, stats=stats)
    finally:
        if memo is not None:
            memo.clear()


def r13_measure(events, values, policies, sites=None):
    sites = tuple(sorted({event[0] for event in events})) if sites is None else tuple(sites)
    need(sites and len(sites) <= 16 and set(sites) <= set(PARSE_SOURCES), "r13_measured_sites")
    rows = {policy: [] for policy in policies}
    for trial in range(_R13_TRIALS):
        order = policies[trial % len(policies):] + policies[:trial % len(policies)]
        if trial % 2:
            order = tuple(reversed(order))
        for policy in order:
            rows[policy].append(_r13_measure_once(events, values, policy, sites))
    return {policy: dict(trials=trials,
                         median_cpu_ns=int(statistics.median(x["cpu_ns"] for x in trials)))
            for policy, trials in rows.items()}


def r13_observe(repo, root, out, mode, phase):
    need(mode in _R13_MODES and bool(sys.flags.optimize) == (mode == "optimized")
         and phase in ("train", "heldout"), "r13_observe_scope")
    m, r8, modules = r13_setup(repo, root, out)
    r7, adapter, r5, r6, cycle, types = modules
    events, values, trace = r13_capture(root, r6)
    train, heldout, counts = r7.split(events)
    pin = r13_trace_pin(train, values)
    need(train and heldout, "r13_split_domain")
    frozen = None
    if phase == "train":
        selected_events, policies = train, _R13_POLICIES
        accepted_sites = sorted({event[0] for event in train})
    else:
        frozen_path = out / "r66-r13-frozen.json"
        frozen = read(frozen_path)
        prior_path = out / ("r66-r13-train-" + mode + ".json")
        prior = read(prior_path)
        need(frozen["training_receipts"][mode] == h(prior_path.read_bytes())
             and prior["training_pin"] == pin
             and prior["heldout_events"] == len(heldout)
             and prior["site_counts"] == dict(counts)
             and prior["trace"]["trace_sha256"] == trace["trace_sha256"]
             and prior["selected_sites"] == frozen["accepted_sites"]
             and frozen["active_now"] is False and frozen["future_only"] is True,
             "r13_heldout_binding")
        chosen = frozen["selected"]
        need(chosen is None or chosen in _R13_POLICIES[1:], "r13_frozen_candidate")
        selected_events = heldout
        policies = ("original", chosen) if chosen else ("original",)
        accepted_sites = frozen["accepted_sites"]
    observations = {}
    for order in _R13_ORDERS:
        sequence = selected_events if order == "observed" else list(reversed(selected_events))
        observations[order] = r13_measure(sequence, values, policies, accepted_sites)
    put(out / ("r66-r13-" + phase + "-" + mode + ".json"), dict(
        mode=mode, phase=phase, boot=boot(), runner=os.environ["RUNNER_NAME"],
        root=MAIN, tree=TREE, parse_sources=PARSE_SOURCES,
        selected_sites=accepted_sites, observed_sites=sorted({event[0] for event in selected_events}),
        candidate_observed_events=sum(event[0] in accepted_sites for event in selected_events),
        captured_sites=sorted(counts), training_pin=pin,
        heldout_events=len(heldout), site_counts=dict(counts), trace=trace,
        observed_events=len(selected_events), observations=observations,
        frozen_plan_sha256=h(frozen_path.read_bytes()) if frozen is not None else None,
        active_now=False, full_live_workload_observed=False,
        heldout_event_split_only=True, heldout_input_disjoint=False, **FLAGS))


def r13_reports(out, phase, policies):
    result = {}
    for mode in _R13_MODES:
        report = read(out / ("r66-r13-" + phase + "-" + mode + ".json"))
        need(report["mode"] == mode and report["phase"] == phase
             and report["boot"] == boot() and report["runner"] == os.environ["RUNNER_NAME"]
             and report["root"] == MAIN and report["tree"] == TREE
             and report["parse_sources"] == PARSE_SOURCES
             and set(report["observations"]) == set(_R13_ORDERS)
             and set(report["selected_sites"]) <= set(PARSE_SOURCES)
             and report["trace"]["actual_constructor_observation"] is True
             and report["trace"]["full_live_workload_observed"] is False
             and report["active_now"] is False
             and all(report[k] == value for k, value in FLAGS.items()), "r13_report_scope")
        for candidates in report["observations"].values():
            need(set(candidates) == set(policies), "r13_report_candidates")
            for policy, measured in candidates.items():
                trials = measured["trials"]
                need(len(trials) == _R13_TRIALS
                     and measured["median_cpu_ns"] == int(statistics.median(x["cpu_ns"] for x in trials))
                     and all(x["cpu_ns"] > 0 and x["exact_results"] == report["observed_events"]
                             and x["timing_batches"] > 0 for x in trials), "r13_report_trials")
                if policy != "original":
                    need(all(x["stats"]["calls"] == report["candidate_observed_events"]
                             and x["untrained_site_bypasses"] + x["stats"]["calls"] == report["observed_events"]
                             and x["stats"]["failures"] == 0
                             and x["stats"]["entries"] <= int(policy[5:])
                             and x["stats"]["peak_accounted_cache_bytes"] <= _R13_PARSE_CAP
                             for x in trials), "r13_report_cache")
        result[mode] = report
    return result


def r13_freeze(repo, root, out):
    m, r8, modules = r13_setup(repo, root, out)
    cycle, types = modules[-2:]
    reports = r13_reports(out, "train", _R13_POLICIES)
    need(reports["normal"]["training_pin"] == reports["optimized"]["training_pin"]
         and reports["normal"]["site_counts"] == reports["optimized"]["site_counts"]
         and reports["normal"]["selected_sites"] == reports["optimized"]["selected_sites"],
         "r13_two_mode_training")
    coordinates = tuple(mode + "-" + order for mode in _R13_MODES for order in _R13_ORDERS)
    protected = ("cpu_limit", "wall_limit", "exact_checks", "combined_cache_bytes",
                 "combined_cache_entries", "current_observation", "restoration_checks")
    names = coordinates + protected
    state = types.StructureState(0, tuple(sorted((name, 1.0) for name in names)),
                                 tuple(sorted(protected)))
    contexts = tuple(types.ObservationContext(
        coordinate,
        tuple(sorted((name, 0.0 if name in coordinates else 1.0) for name in names)),
        tuple(sorted((name, 1.0 if name == coordinate or name in protected else 0.0) for name in names)),
    ) for coordinate in coordinates)
    policy = types.SelfOrganizationPolicy(
        max_candidates=3, max_changed_coordinates=len(coordinates),
        require_shadow_nonworsening=True, require_strict_shadow_improvement=True,
        require_reobservation_nonworsening=True,
    )
    diagnosis = cycle.diagnose_structure(state, cycle.observe_structure(state, contexts[0]), contexts[0])
    candidates, ratios, reasons = [], {}, {}
    for name in _R13_POLICIES[1:]:
        row = {mode + "-" + order:
               report["observations"][order][name]["median_cpu_ns"] /
               report["observations"][order]["original"]["median_cpu_ns"]
               for mode, report in reports.items() for order in _R13_ORDERS}
        ratios[name] = row
        eligible = all(report["observations"][order][name]["median_cpu_ns"] * 100 <=
                       report["observations"][order]["original"]["median_cpu_ns"] * 95
                       for report in reports.values() for order in _R13_ORDERS)
        if eligible:
            candidates.append(types.FiniteStructureCandidate(
                name, state.digest, tuple(sorted((key, value - 1.0) for key, value in row.items())),
                diagnosis.digest))
        else:
            reasons[name] = "NO_COMMON_FIVE_PERCENT_MARGIN"
    need(len(candidates) <= 3, "r13_finite_candidates")
    evaluated = cycle.evaluate_finite_candidates(state, tuple(candidates), contexts, policy)
    chosen = cycle.select_internal_candidate(evaluated)
    plan = dict(
        selected=chosen[1].candidate_id if chosen else None,
        training_receipts={mode: h((out / ("r66-r13-train-" + mode + ".json")).read_bytes())
                           for mode in _R13_MODES}, ratios=ratios, reasons=reasons,
        evaluated=[dict(candidate=c.to_dict(), assessment=a.to_dict(), state=s.to_dict())
                   for s, c, a in evaluated],
        source_state=state.to_dict(), policy=policy.to_dict(), diagnosis=diagnosis.to_dict(),
        finite_executable_candidates=list(_R13_POLICIES[1:]),
        status="PROVISIONAL" if chosen else "NO_CHANGE", rollback_performed=False,
        accepted_sites=reports["normal"]["selected_sites"],
        parse_sources=PARSE_SOURCES, active_now=False, future_only=True,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        full_live_workload_observed=False, **FLAGS)
    put(out / "r66-r13-frozen.json", plan)
    return plan


def r13_qualify(out):
    frozen_path = out / "r66-r13-frozen.json"
    frozen = read(frozen_path)
    chosen = frozen["selected"]
    need(chosen is None or chosen in _R13_POLICIES[1:], "r13_selected_candidate")
    reports = r13_reports(out, "heldout", ("original", chosen) if chosen else ("original",))
    comparisons = {}
    accepted = chosen is not None
    for mode, report in reports.items():
        need(report["frozen_plan_sha256"] == h(frozen_path.read_bytes())
             and report["selected_sites"] == frozen["accepted_sites"], "r13_heldout_plan")
        for order, measured in report["observations"].items():
            old = measured["original"]["median_cpu_ns"]
            new = measured[chosen]["median_cpu_ns"] if chosen else None
            good = new is not None and new * 100 <= old * 95
            accepted = accepted and good
            comparisons[mode + "-" + order] = dict(original_cpu_ns=old, candidate_cpu_ns=new,
                                                     retained_with_margin=good)
    m = r10_at()
    entries = int(chosen[5:]) if accepted else None
    budget = (dict(parse_bytes=_R13_PARSE_CAP, parse_entries=entries,
                   restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                   shared_bytes=m.SHARED_CAP - _R13_PARSE_CAP,
                   shared_entries=m.SHARED_ENTRIES - entries)
              if accepted else None)
    if budget is not None:
        need(budget["parse_bytes"] + budget["restore_bytes"] + budget["shared_bytes"] == m.TOTAL
             and budget["parse_entries"] + budget["restore_entries"] + budget["shared_entries"] == 512,
             "r13_combined_budget")
    result = dict(
        selected=chosen if accepted else None, provisional=chosen,
        status="ADMITTED_FOR_BOUNDED_LIVE_TRIAL" if accepted else "NO_CHANGE" if chosen is None else "ROLLED_BACK",
        rollback_performed=chosen is not None and not accepted,
        comparisons=comparisons, frozen_sha256=h(frozen_path.read_bytes()),
        heldout_receipts={mode: h((out / ("r66-r13-heldout-" + mode + ".json")).read_bytes())
                          for mode in _R13_MODES},
        budget=budget, parse_sources=PARSE_SOURCES, min_input_bytes=256,
        accepted_sites=frozen["accepted_sites"],
        active_now=False, future_only=True, full_live_workload_observed=False,
        heldout_event_split_only=True, heldout_input_disjoint=False,
        canonical_scoped_live_reexecution_certified=False,
        independent_runner_certified=False, **FLAGS)
    put(out / "r66-r13-live-plan.json", result)
    return result


def r13_live(out):
    path = out / "r66-r13-live-plan.json"
    plan = read(path)
    frozen = read(out / "r66-r13-frozen.json")
    need(plan["selected"] in _R13_POLICIES[1:] and plan["selected"] == plan["provisional"]
         and plan["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"
         and plan["rollback_performed"] is plan["active_now"] is False
         and plan["future_only"] is True and plan["parse_sources"] == PARSE_SOURCES
         and plan["accepted_sites"] == frozen["accepted_sites"]
         and 0 < len(plan["accepted_sites"]) <= 16
         and len(set(plan["accepted_sites"])) == len(plan["accepted_sites"])
         and set(plan["accepted_sites"]) <= set(PARSE_SOURCES)
         and plan["frozen_sha256"] == h((out / "r66-r13-frozen.json").read_bytes())
         and all(row["retained_with_margin"] is True for row in plan["comparisons"].values()),
         "r13_live_admission")
    for mode in _R13_MODES:
        need(plan["heldout_receipts"][mode] == h((out / ("r66-r13-heldout-" + mode + ".json")).read_bytes())
             and frozen["training_receipts"][mode] == h((out / ("r66-r13-train-" + mode + ".json")).read_bytes()),
             "r13_live_observation_bindings")
    m = r10_at()
    entries = int(plan["selected"][5:])
    need(plan["budget"] == dict(parse_bytes=_R13_PARSE_CAP, parse_entries=entries,
                                restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                                shared_bytes=m.SHARED_CAP - _R13_PARSE_CAP,
                                shared_entries=m.SHARED_ENTRIES - entries)
         and plan["min_input_bytes"] == 256, "r13_live_partition")
    return plan, h(path.read_bytes())

def parse_entries(policy):
    need(policy in ("parse16", "parse32", "parse64"), "parse_policy")
    return int(policy[5:])


def worker(kind, repo, root, out, mode, *args):
    need(kind in ("old", "fresh") and mode in MODES and repo == root
         and os.geteuid() > 0 and bool(sys.flags.optimize) == (mode == "optimized"),
         "worker_scope")
    plan_document, plan_sha = r13_live(out.parents[2])
    plan = plan_document["selected"]
    entries = parse_entries(plan)
    sites = {filename: site for filename, site in parse_sites(root).items()
             if site in plan_document["accepted_sites"]}
    original = json.loads
    memo = PureJsonParseMemo(original, sites=plan_document["accepted_sites"],
                             cap_bytes=PARSE_CAP, max_entries=entries)

    def dispatch(value, *positional, **keywords):
        if not positional and not keywords:
            frame = sys._getframe(1)
            try:
                site = sites.get(frame.f_code.co_filename)
            finally:
                del frame
            if site is not None:
                return memo.parse(site, value)
        return original(value, *positional, **keywords)

    memo.bind_dispatch(dispatch)
    m = r10_at()
    m.HERE = HERE
    old_r9 = m.r9_at
    shared_cap = m.SHARED_CAP - PARSE_CAP
    shared_entries = m.SHARED_ENTRIES - entries
    need(m.RESTORE_CAP + shared_cap + PARSE_CAP == m.TOTAL
         and m.RESTORE_ENTRIES + shared_entries + entries == 512,
         "unchanged_total_budget")

    def wrapped_r9():
        r = old_r9()
        original_worker = r.seal_worker

        def wrapped_worker(*worker_args):
            # R10 installs its partition before calling this function.
            prior = r.r8_at

            def repartitioned_r8():
                module = prior()
                need((module.CAP, module.ENTRIES) == (m.SHARED_CAP, m.SHARED_ENTRIES),
                     "retained_R10_partition")
                module.CAP = shared_cap
                module.ENTRIES = shared_entries
                return module

            r.r8_at = repartitioned_r8
            try:
                return original_worker(*worker_args)
            finally:
                r.r8_at = prior

        r.seal_worker = wrapped_worker
        return r

    m.r9_at = wrapped_r9
    failed = False
    error = None
    start = time.process_time_ns()
    # Installed before the R10 RestoreMemo captures json.loads identity.
    json.loads = dispatch
    try:
        m.worker(kind, repo, root, out, mode, *args)
    except BaseException:
        failed = True
        raise
    finally:
        stats = None
        try:
            stats = memo.report()
            need(json.loads is dispatch and memo.active(), "parse_dispatch_identity")
            parse_sites(root)
            need(stats["hits"] > 0 and stats["original_rechecks"] > 0
                 and stats["entries"] <= entries
                 and stats["peak_accounted_cache_bytes"] <= PARSE_CAP
                 and stats["cross_site_hits"] == sum(x[2] for x in stats["source_pairs"])
                 and stats["checked_source_pairs"] == [x[:2] for x in stats["source_pairs"]],
                 "actual_parse_reuse")
        except BaseException as exc:
            error = repr(exc)
            if not failed:
                raise
        finally:
            json.loads = original
            try:
                put(out / ("r66-r13-parse-" + mode + ".json"), dict(
                    schema="r66-r13-exact-json-parse-worker-v1", kind=kind, mode=mode,
                    boot=boot(), pid=os.getpid(), root_head=MAIN, root_tree=TREE,
                    plan=plan, plan_sha256=plan_sha, source_pins=PARSE_SOURCES,
                    selected_sites=plan_document["accepted_sites"],
                    worker_exception=failed, worker_cpu_ns=time.process_time_ns() - start,
                    stats=stats, audit_error=error, parse_bytes=PARSE_CAP,
                    parse_entries=entries, shared_bytes=shared_cap, shared_entries=shared_entries,
                    restore_bytes=m.RESTORE_CAP, restore_entries=m.RESTORE_ENTRIES,
                    combined_cache_bytes=m.TOTAL, combined_cache_entries=512,
                    cache_process_local=True, current_read_checks_skipped=False,
                    canonical_checks_skipped=False, qualification_results_cached=False,
                    unsupported_sites_original=True, full_native_oracle_required=True, **FLAGS))
            finally:
                memo.clear()


def finish(repo, ref, hist, root, out):
    plan_document, plan_sha = r13_live(out)
    plan = plan_document["selected"]
    entries = parse_entries(plan)
    m = r10_at()
    # Retain exact historical verifier outputs. Their legacy "canonical"
    # labels apply only to MAIN/TREE; they cannot certify OBSERVED_MAIN.
    scope_path = out / "r66-r13-oracle-scope.json"
    try:
        m.finish(repo, ref, hist, root, out)
    finally:
        legacy = {}
        for name in ("r66-result.json", "r66-r10-result.json"):
            path = out / name
            if path.is_file():
                document = read(path)
                legacy[name] = dict(sha256=h(path.read_bytes()),
                                    status=document.get("status"),
                                    fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                                    legacy_certification_labels_apply_to_fixed_root_only=True)
        put(scope_path, dict(fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                             observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
                             legacy_verifier_outputs=legacy, legacy_bytes_unchanged=True,
                             current_base_matches=False, current_main_certified=False,
                             canonical_scoped_live_reexecution_certified=False,
                             canonical_scoped_qualification_observed=False, **FLAGS))
    independent_oracle = fixed(I_SOURCE, I_BLOB)
    r = m.r9_at()
    current = independent_oracle.audit(m, r, root, out, boot(), os.environ["RUNNER_NAME"])
    prior = read(out / "r66-r10-independent-prior-audit.json")["prior"]
    need(current["oracle"]["raw"]["projection"] == prior["oracle"]["raw"]["projection"]
         and current["oracle"]["history"] == prior["oracle"]["history"],
         "retained_R10_semantic_projection")
    need(current["restored"] == prior["restored"], "retained_restore_observations")
    fresh_fields = ("old_request_sha256", "fresh_request_sha256", "old_intent_sha256",
                    "new_intent_sha256", "new_completion_sha256", "old_read_sha256",
                    "new_read_sha256", "raw_wire_sha256")
    for mode in MODES:
        need(all(current["fresh_raw"][mode][key] != prior["fresh_raw"][mode][key]
                 for key in fresh_fields), "fresh_actual_wire:" + mode)
    rows, cpus = {}, {}
    for mode in MODES:
        cycle = read(out / ("r65-cycle-" + mode + ".json"))
        cpus[mode] = cycle["total_cpu_usec"]
        need(cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
             and cycle["poll_interval_ms"] == 20 and 0 < cpus[mode] <= 180000000,
             "unchanged_whole_cycle_contract")
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            directory = out / "reexecution/replay" / sub
            path = directory / ("r66-r13-parse-" + mode + ".json")
            result = read(path)
            shared = read(directory / ("r66-r9-shared-" + mode + ".json"))
            restored = read(directory / ("r66-r10-restore-" + mode + ".json"))
            need(result["kind"] == kind and result["mode"] == mode
                 and result["boot"] == shared["boot"] == restored["boot"] == boot()
                 and result["pid"] == shared["pid"] == restored["pid"]
                 and result["root_head"] == MAIN and result["root_tree"] == TREE
                 and result["plan"] == plan and result["plan_sha256"] == plan_sha
                 and result["source_pins"] == PARSE_SOURCES
                 and result["selected_sites"] == plan_document["accepted_sites"]
                 and result["worker_exception"] == shared["worker_exception"] == restored["worker_exception"]
                 and result["audit_error"] is None
                 and result["current_read_checks_skipped"] is result["canonical_checks_skipped"]
                 is result["qualification_results_cached"] is False
                 and all(result[k] == v for k, v in FLAGS.items()), "worker_evidence_binding")
            st, sh, re = result["stats"], shared["stats"], restored["stats"]
            need(st["calls"] == st["hits"] + st["misses"] + st["bypasses"]
                 and st["hits"] > 0 and st["original_rechecks"] > 0
                 and st["exact_immutable_input"] is st["fresh_mutable_output"]
                 is st["type_distinct_keys"] is st["default_json_only"] is True
                 and st["external_pickle_loaded"] is st["failed_parse_results_cached"]
                 is st["source_input_recorded"] is False, "parse_semantics")
            need(result["parse_bytes"] == PARSE_CAP
                 and result["parse_entries"] == st["max_entries"] == entries
                 and result["shared_bytes"] == m.SHARED_CAP - PARSE_CAP
                 and result["shared_entries"] == m.SHARED_ENTRIES - entries
                 and result["restore_bytes"] == m.RESTORE_CAP
                 and result["restore_entries"] == m.RESTORE_ENTRIES
                 and result["combined_cache_bytes"] == m.TOTAL
                 and result["combined_cache_entries"] == 512
                 and st["peak_accounted_cache_bytes"] <= PARSE_CAP
                 and sh["peak_accounted_cache_bytes"] <= m.SHARED_CAP - PARSE_CAP
                 and sh["entries"] <= m.SHARED_ENTRIES - entries
                 and st["entries"] <= entries
                 and sum(x["peak_accounted_cache_bytes"] for x in (st, sh, re)) <= m.TOTAL
                 and sum(x["entries"] for x in (st, sh, re)) <= 512, "combined_budget")
            rows[kind + "-" + mode] = dict(report_sha256=h(path.read_bytes()), stats=st,
                                           shared_peak=sh["peak_accounted_cache_bytes"],
                                           restored_peak=re["peak_accounted_cache_bytes"])
    parent_audit = read(out / "r66-r13-parent-audit.json")
    need(parent_audit["exact_git_bytes"] is parent_audit["raw_streams_reconstructed"]
         is parent_audit["prior_R12_native_failure_preserved"] is True,
         "prior_obstructions_preserved")
    # Preserve the R11 additional research margin, separately from the hard
    # R65 resource contract. Passing one gate cannot stand in for the other.
    headroom = all(cpu <= HEADROOM_TARGET for cpu in cpus.values())
    audit_path = out / "r66-r13-cycle-audit.json"
    put(audit_path, dict(cpus_usec=cpus, headroom_target_usec=HEADROOM_TARGET,
                        headroom_observed=headroom, native_oracle_completed=True,
                        exact_R10_semantic_projection=True, exact_R10_restore_observations=True,
                        parse_reports=rows, raw_oracle=current, **FLAGS))
    need(headroom, "insufficient_cycle_headroom")
    # Construct the new result explicitly. Do not copy legacy certification
    # booleans into a record produced after main has advanced.
    result = dict(status="R66_R13_EXACT_JSON_PARSE_FIXED_ROOT_LIVE_PASS",
                  fixed_execution_root=MAIN, fixed_execution_tree=TREE,
                  observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
                  boot=boot(), runner=os.environ["RUNNER_NAME"],
                  selected_parse_policy=plan, parse_plan_sha256=plan_sha,
                  selected_parse_sites=plan_document["accepted_sites"],
                  prior_R12_native_failure_retained=True, prior_R12_failure_members=338,
                  actual_parse_reports=rows, cycle_headroom_target_usec=HEADROOM_TARGET,
                  cycle_headroom_observed=True, whole_cycle_cpu_usec=cpus,
                  cycle_audit_sha256=h(audit_path.read_bytes()),
                  legacy_oracle_scope_sha256=h(scope_path.read_bytes()),
                  legacy_R10_result_sha256=h((out / "r66-r10-result.json").read_bytes()),
                  main_change_scope_sha256=h((out / "r66-r13-main-change-scope.json").read_bytes()),
                  fixed_root_live_reexecution_certified=True,
                  fixed_root_whole_cycle_budget_certified=True,
                  fixed_root_normal_optimized_semantics_exact=True,
                  fixed_root_scoped_operations_completed=2,
                  fixed_root_stale_request_refusals=2, fixed_root_nested_fault_refusals=3,
                  combined_cache_bytes=m.TOTAL, combined_cache_entries=512,
                  constructor_shadow_is_not_native_qualification=True,
                  heldout_event_split_only=True, heldout_input_disjoint=False,
                  current_base_matches=False, current_main_certified=False,
                  formal_compatibility_bridge_certified=False,
                  canonical_scoped_live_reexecution_certified=False,
                  canonical_scoped_qualification_observed=False,
                  independent_runner_certified=False, universal_speedup_certified=False,
                  active_now=False, future_only=True, resource_contract_changed=False, **FLAGS)
    put(out / "r66-r13-result.json", result)


def summary(out):
    m = r10_at()
    m.summary(out)
    rows = {}
    for mode in MODES:
        for kind, sub in (("old", "crash"), ("fresh", "fresh")):
            path = out / "reexecution/replay" / sub / ("r66-r13-parse-" + mode + ".json")
            rows[kind + "-" + mode] = dict(sha256=h(path.read_bytes()), report=read(path)) if path.is_file() else None
    put(out / "r66-r13-summary.json", dict(reports=rows, missing_reports_retained=True,
                                          canonical_scoped_live_reexecution_certified=False, **FLAGS))


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "parent":
        parent(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command in ("train", "heldout"):
        r13_observe(*(Path(x).resolve() for x in sys.argv[2:5]), sys.argv[5], command)
    elif command == "freeze":
        r13_freeze(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "qualify":
        r13_qualify(Path(sys.argv[2]).resolve())
    elif command == "admit":
        r13_live(Path(sys.argv[2]).resolve())
    elif command in ("outer", "inner"):
        out = Path(sys.argv[4]).resolve()
        r13_live(out)
        m = r10_at()
        m.live_plan(out)
        m.HERE = HERE
        m.r9_at().cycle(command, *(Path(x).resolve() for x in sys.argv[2:5]),
                        sys.argv[5], int(sys.argv[6]), int(sys.argv[7]), *sys.argv[8:])
    elif command == "seal-worker":
        worker(sys.argv[2], *(Path(x).resolve() for x in sys.argv[3:6]), *sys.argv[6:])
    elif command == "finish":
        finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif command == "summary":
        summary(Path(sys.argv[2]).resolve())
    elif command == "selftest":
        print(json.dumps(parse_memo_selftest(), **KW))
    else:
        raise ValueError("command")
