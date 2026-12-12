"""R66 R17 R2: pure saved-child context-domain audit repair.

The original R17 live entry and integration stay byte-identical. The killed
old Service has two original qualification contexts; the fresh Service has
three. Require that exact kind-specific domain, retain all original child
source, identity, call-count, byte-budget and prefix checks. Never create a
third historical context or replace the original qualification oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
from pathlib import Path
import sys
import types

INTEGRATION_NAME = "r66_r17_native_child_integration.py"
INTEGRATION_BLOB = "91ab2dc8cfd66aca4162e2d98e80ab5e861731c3"
MAIN_NAME = "r66_r17_native_child_restoration.py"
MAIN_BLOB = "e563217cc3f92642edc717bee9998c5345dee07c"
CACHE_NAME = "r66_r17_child_exact_restore_cache.py"
CACHE_BLOB = "15518ad69a54263d999828bc5b0b674406c334d5"


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r2_child_audit:" + reason)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def context_scope(out, mode, kind):
    need(mode in ("normal", "optimized") and kind in ("old", "fresh"), "scope_domain")
    directory = Path(out) / ("r53-" + mode)
    count = 2 if kind == "old" else 3
    expected = ["context-" + str(i) + ".json" for i in range(count)]
    actual = sorted(path.name for path in directory.glob("context-*.json"))
    need(actual == expected, "exact_original_context_domain:" + kind + ":" + mode)
    contexts = [json.loads((directory / name).read_bytes()) for name in expected]
    scopes = [row["scope"] for row in contexts]
    need(all(scope == scopes[0] for scope in scopes), "oracle_same_native_scope")
    return scopes[0]


def audit_prefixes(original, out, mode, kind, plan_sha256, configuration, trial="candidate"):
    """Bind child records to the original qualification oracle's live PID."""
    need, sha, blob = original.need, original.sha, original.blob
    HERE, CACHE_FILE = original.HERE, original.CACHE_FILE
    SOURCE_PINS, ROOT_SHA, ROOT_TREE, FLAGS = original.SOURCE_PINS, original.ROOT_SHA, original.ROOT_TREE, original.FLAGS
    out = Path(out)
    configuration = dict(configuration)
    configuration.setdefault("audit_every", 16)
    scope = context_scope(out, mode, kind)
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


def repair(module):
    """Change only this fresh imported module's saved-prefix audit callable."""
    need(type(module) is types.ModuleType, "original_module_type")
    path = Path(module.__file__).resolve()
    need(path.name == INTEGRATION_NAME and module.HERE == path and
         path.is_file() and not path.is_symlink(), "original_module_path")
    data = path.read_bytes()
    need(blob(data) == INTEGRATION_BLOB, "original_integration_pin")
    for name, expected in ((MAIN_NAME, MAIN_BLOB), (CACHE_NAME, CACHE_BLOB)):
        source = path.parent / name
        need(source.is_file() and not source.is_symlink() and
             blob(source.read_bytes()) == expected, "original_live_source_pin:" + name)
    compiled = compile(data, str(path), "exec", dont_inherit=True, optimize=sys.flags.optimize)
    codes = {value.co_name: value for value in compiled.co_consts
             if type(value) is types.CodeType}
    for name in ("audit_prefixes", "audit_child_reports"):
        function = getattr(module, name)
        need(type(function) is types.FunctionType and function.__globals__ is module.__dict__
             and function.__code__ == codes[name] and function.__closure__ is None,
             "unmodified_original_auditor:" + name)
    original_children = module.audit_child_reports
    def repaired(out, mode, kind, plan_sha256, configuration, trial="candidate"):
        return audit_prefixes(module, out, mode, kind, plan_sha256, configuration, trial)
    before = dict(module.__dict__)
    module.audit_prefixes = repaired
    need(module.audit_child_reports is original_children and
         {name for name in before if module.__dict__.get(name) is not before[name]} == {"audit_prefixes"},
         "only_saved_prefix_auditor_changed")
    return module


def context_selftest(actual_saved_evidence):
    """Read real R16 R2 contexts; this does not fabricate or certify Native rows."""
    base = Path(actual_saved_evidence).resolve()
    checked = []
    refused = []
    for kind, subdirectory in (("old", "crash"), ("fresh", "fresh")):
        directory = base / "reexecution/replay" / subdirectory
        for mode in ("normal", "optimized"):
            scope = context_scope(directory, mode, kind)
            need(scope["worker_identity"]["pid"] != scope["root_identity"]["pid"], "distinct_saved_worker")
            checked.append({"kind": kind, "mode": mode, "contexts": 2 if kind == "old" else 3,
                            "worker_pid": scope["worker_identity"]["pid"]})
            wrong_kind = "fresh" if kind == "old" else "old"
            try:
                context_scope(directory, mode, wrong_kind)
            except ValueError as exc:
                need("exact_original_context_domain" in str(exc), "expected_context_rejection")
                refused.append({"actual_kind": kind, "requested_kind": wrong_kind, "mode": mode})
            else:
                raise ValueError("r66r17r2_child_audit:wrong_context_domain_accepted")
    return dict(status="SAVED_CONTEXT_DOMAIN_SELFTEST_PASS", original_cases=checked,
                wrong_domain_refusals=refused, original_files_modified=False,
                fabricated_contexts=False, synthetic_child_rows_created=False,
                live_native_reexecuted=False, native_certification=False,
                authority=False, execution_permission=False)


if __name__ == "__main__":
    need(len(sys.argv) == 3 and sys.argv[1] == "context-selftest", "usage")
    print(json.dumps(context_selftest(sys.argv[2]), sort_keys=True, separators=(",", ":")))
