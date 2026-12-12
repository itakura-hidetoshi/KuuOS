"""R66 R17 R5: bind wrapper outcomes to the original crash/recovery protocol.

The fixed old Service is killed after an actual read and before completion;
its wrapper therefore reports an exception. The fresh wrapper must complete
without an exception. This saved-byte audit requires agreement with original
R6/R9/R10 reports and the actual R62 cut or fresh cgroup evidence. It does not
execute or replace the original whole Native oracle. The caller must retain
that oracle before invoking this helper; arbitrary worker failures are not
admitted by treating an exception flag as optional.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import json
from pathlib import Path
import sys

ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
R6_BLOB = "bb303d47f3c80d37e4bef189d1d7df483e088b41"
R8_BLOB = "569462266c2f0b9c665366a324bb8e5bc404bdcf"
R6_SCOPE = "pinned_R40_key_and_exact_read_historical_archive_suffix"
LIMITS = dict(cpu_usec=180000000, wall_ns=240000000000)
SHARED_PINS = {
    "research/minimal_core/r33_r3/bound_archive.py": "d7d6f9d57e137c7df95295cef59a5a909a850bc2",
    "runtime/kuuos_minimal_core_reassembly_v9.py": "716af346ec734defa72e6e9942c2d2b99824f1d7",
    "runtime/kuuos_minimal_core_reassembly_v9_r20.py": "392206ff8913e4c0e98ab80d0e16b4bd101ce356",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
    "research/minimal_core/r3/typed_handoff_adapter.py": "2bb836f8c4970adc56c27d18b465452046af6093",
    "research/minimal_core/memoryos/inputs.py": "aca97f457aeccb2146d19eecbfed83e73f67b1d2",
}
RESTORE_PINS = {
    "research/minimal_core/memoryos/distill_history.py": "92e5a0c41d56f3ebe910813ec6c2b3575ba1cb17",
    "research/minimal_core/r23/memory_image.py": "558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
    "research/minimal_core/memoryos/inputs.py": "aca97f457aeccb2146d19eecbfed83e73f67b1d2",
}
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_native_execution_eligibility="HOLD", current_main_certified=False,
    independent_runner_certified=False, qualification_certified=False)


def need(value, reason):
    if not value:
        raise ValueError("r66r17r5_parent_binding:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def _raw_file(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and path.stat().st_size <= 16 * 1024 * 1024, "bounded_exact_file:" + path.name)
    return path.read_bytes()


def _documents(directory, kind, mode):
    directory = Path(directory).resolve()
    names = dict(parent="r66-r17-parent-" + mode + ".json",
        shared="r66-r9-shared-" + mode + ".json",
        restored="r66-r10-restore-" + mode + ".json",
        history="r65-r6-history-" + mode + ".json")
    if kind == "old":
        names.update(protocol="r62-" + mode + ".json",
            cut="r62-old-service-" + mode + "/r62-cut.json",
            checkpoint="r62-old-service-" + mode + "/checkpoint.jsonl",
            journal="r62-old-service-" + mode + "/r60-execution.jsonl")
    else:
        names["protocol"] = "cgroup-" + mode + ".json"
    documents, bindings = {}, {}
    for key, name in names.items():
        data = _raw_file(directory / name)
        bindings[key] = dict(path=name, sha256=sha(data), bytes=len(data))
        if key == "checkpoint":
            documents[key] = dict(sha256=sha(data), bytes=len(data))
        elif key == "journal":
            need(data.endswith(b"\n"), "complete_old_intent_lines")
            documents[key] = [json.loads(line) for line in data.splitlines()]
        else:
            documents[key] = json.loads(data)
            need(type(documents[key]) is dict, "document_object:" + key)
    return documents, bindings


def _flags(document, label):
    need(all(document[name] is False for name in
             ("authority", "execution_permission", "production_activation"))
         and document["current_native_execution_eligibility"] == "HOLD", "authority_scope:" + label)


def _audit_documents(documents, bindings, kind, mode, expected_boot, parent_pid):
    need(kind in ("old", "fresh") and mode in ("normal", "optimized")
         and type(expected_boot) is str and bool(expected_boot)
         and type(parent_pid) is int and parent_pid > 0, "expected_scope")
    expected_exception = kind == "old"
    parent, shared, restored, history = (documents[k] for k in ("parent", "shared", "restored", "history"))
    for label, document in (("parent", parent), ("shared", shared), ("restored", restored), ("history", history)):
        need(document["kind"] == kind and document["mode"] == mode
             and document["boot"] == expected_boot and document["pid"] == parent_pid,
             "same_worker_identity:" + label)
        _flags(document, label)
    need(parent["schema"] == "r66-r17-parent-worker-v1"
         and shared["schema"] == "r66-r9-shared-native-worker-v1", "original_report_schemas")
    for label, document in (("parent", parent), ("shared", shared), ("restored", restored)):
        need(document["root_head"] == ROOT and document["root_tree"] == TREE
             and document["audit_error"] is None
             and document["worker_exception"] is expected_exception
             and document["current_read_checks_skipped"] is False
             and document["qualification_results_cached"] is False,
             "original_kind_specific_worker_outcome:" + label)
    need(shared["R6_blob"] == history["candidate_blob"] == R6_BLOB
         and shared["R8_source_blob"] == R8_BLOB
         and shared["source_pins"] == SHARED_PINS and restored["source_pins"] == RESTORE_PINS,
         "original_source_contracts")
    need(history["scope"] == R6_SCOPE and history["audit_passed"] is True
         and history["original_worker_exception"] is expected_exception
         and all(history[k] is False for k in ("canonical_source_modified",
             "current_sqlite_reads_locks_meta_cached", "current_worker_clock_resource_authority_cached",
             "cache_shared_across_invocations")), "original_R6_audit")
    records = history["records"]
    need(type(records) is list and len(records) == 1, "one_original_R6_record")
    record = records[0]
    need(record["audit_passed"] is True and record["original_worker_exception"] is expected_exception
         and record["actual"]["label"] == record["audit"]["label"] == "terminal_read.replay_record"
         and record["actual"]["hits"] > 0
         and all(record["archive"][key] is True for key in
             ("fresh_prefix_every_reuse", "full_bytes_key", "immutable_fields_isolated", "original_suffix_recomputed"))
         and record["archive"]["fresh_prefix_calls"] == record["archive"]["calls"] > 0,
         "original_R6_record_agreement")
    protocol = documents["protocol"]
    _flags(protocol, "original_protocol")
    if kind == "old":
        group, cut = protocol["cgroup"], documents["cut"]
        _flags(cut, "actual_read_cut")
        need(protocol["boot"] == expected_boot and protocol["mode"] == mode
             and protocol["actual_service_sigkill"] is True and protocol["old_service_exit"] == -9
             and protocol["completion_unconfirmed"] is True and protocol["old_journal_retained"] is True
             and protocol["old_requests_refused"] is True and protocol["new_service_started"] is True
             and protocol["new_service_exit"] == 0
             and protocol["redispatch_performed"] is False
             and protocol["fresh_native_qualification_constructed"] is False,
             "original_old_service_kill_protocol")
        need(cut["schema"] == "r62-test-only-read-cut-v1" and cut["boot_id"] == expected_boot
             and cut["cut"] == "AFTER_ACTUAL_READ_BEFORE_COMPLETION"
             and cut["test_only_fault_observation"] is True
             and cut["completion_written"] is cut["worker_reply_sent"] is False
             and cut["service_pid"] == protocol["old_service_pid"]
             and cut["service_start_ticks"] == protocol["old_service_start_ticks"]
             and cut["supervisor_pid"] == protocol["supervisor_pid"] == group["root_identity"]["ppid"]
             and type(cut["read_start_ns"]) is int and type(cut["read_end_ns"]) is int
             and 0 < cut["read_start_ns"] <= cut["read_end_ns"]
             and cut["actual_read_result"] == documents["checkpoint"], "exact_actual_read_before_kill")
        journal = documents["journal"]
        need(len(journal) == 1 and journal[0] == cut["intent"]
             and journal[0]["kind"] == "INTENT_CONSUMED", "old_intent_without_completion")
        inventory = protocol["old_private_inventory"]
        for label, name in (("cut", "r62-cut.json"), ("checkpoint", "checkpoint.jsonl"),
                            ("journal", "r60-execution.jsonl")):
            need(inventory[name]["sha256"] == bindings[label]["sha256"]
                 and inventory[name]["bytes"] == bindings[label]["bytes"], "old_retained_exact_bytes:" + label)
        need(group["result"] == "HOLD" and group["refusal"] == "WORKER_NONZERO"
             and group["exit_code"] == 1, "expected_old_wrapper_refusal")
    else:
        group = protocol
        need(group["mode"] == mode and group["result"] == "OBSERVED_RESEARCH_ONLY"
             and group["refusal"] is None and group["exit_code"] == 0,
             "fresh_wrapper_completed_without_exception")
    _flags(group, "original_cgroup")
    need(group["schema"] == "kuuos-r37-cgroup-observation-v1"
         and group["scope"] == "dedicated_cgroup_v2_invocation_including_descendants"
         and group["boot_id"] == expected_boot and group["root_identity"]["pid"] == parent_pid
         and group["limits"] == LIMITS and group["drained"] is True
         and group["hard_preemption"] is False, "original_wrapper_cgroup_binding")
    return dict(schema="r66-r17-r5-parent-worker-binding-v1", kind=kind, mode=mode,
        boot=expected_boot, wrapper_pid=parent_pid, expected_worker_exception=expected_exception,
        observed_worker_exception=parent["worker_exception"], original_R6_audit_passed=True,
        R6_R9_R10_parent_exception_agreement=True, original_protocol_bound=True,
        fixed_execution_root=ROOT, fixed_execution_tree=TREE, original_R6_blob=R6_BLOB,
        original_R8_blob=R8_BLOB, source_files=bindings,
        original_full_native_oracle_required=True, original_full_native_oracle_executed_here=False,
        old_exception_is_protocol_specific=expected_exception, arbitrary_worker_exception_admitted=False,
        current_reads_skipped=False, historical_result_promoted=False, **FLAGS)


def audit_parent_worker(directory, kind, mode, expected_boot, parent_pid):
    """Pure supplemental binding; call after the unchanged whole Native oracle."""
    need(kind in ("old", "fresh") and mode in ("normal", "optimized"), "document_scope")
    documents, bindings = _documents(directory, kind, mode)
    return _audit_documents(documents, bindings, kind, mode, expected_boot, parent_pid)


def selftest(actual_r3_evidence):
    """Real R3 worker evidence plus in-memory negative mutations only."""
    base = Path(actual_r3_evidence).resolve() / "r17-control-evidence/reexecution/replay"
    expected_boot = "f3faae34-2d2a-4686-9f8b-59aed36e642d"
    parents = {
        "old-normal": "52bb2a08b41a869d8c994aa4c888e7602400c61761d7d1a80a31f773c6c5f900",
        "old-optimized": "fb19afdd1159561422d6a131068165a133c3f17b5ef452833150e5d77b8425d4",
        "fresh-normal": "09584c58fbb5966aded9a8ff6583d9df4c1e8e919e0f2cf802f1d78b7f64017f",
    }
    observations, refusals = {}, {}
    for name, expected_sha in parents.items():
        kind, mode = name.split("-", 1)
        directory = base / ("crash" if kind == "old" else "fresh")
        documents, bindings = _documents(directory, kind, mode)
        need(bindings["parent"]["sha256"] == expected_sha, "actual_R3_parent_bytes:" + name)
        pid = documents["parent"]["pid"]
        observations[name] = _audit_documents(documents, bindings, kind, mode, expected_boot, pid)
        mutations = {
            "parent_exception": ("parent", ("worker_exception",), kind != "old"),
            "shared_exception": ("shared", ("worker_exception",), kind != "old"),
            "restore_exception": ("restored", ("worker_exception",), kind != "old"),
            "R6_exception": ("history", ("original_worker_exception",), kind != "old"),
            "R6_audit": ("history", ("audit_passed",), False),
            "R6_record_audit": ("history", ("records", 0, "audit_passed"), False),
            "wrong_pid": ("shared", ("pid",), pid + 1),
            "wrong_boot": ("restored", ("boot",), "other-boot"),
            "wrong_kind": ("parent", ("kind",), "fresh" if kind == "old" else "old"),
            "cache_audit_error": ("parent", ("audit_error",), "injected_failure"),
        }
        if kind == "old":
            mutations.update(no_service_kill=("protocol", ("actual_service_sigkill",), False),
                wrong_refusal=("protocol", ("cgroup", "refusal"), "CPU_BUDGET"),
                completion_written=("cut", ("completion_written",), True),
                reply_sent=("cut", ("worker_reply_sent",), True),
                changed_actual_read=("cut", ("actual_read_result", "sha256"), "0" * 64),
                appended_completion=("journal", (), documents["journal"] + [dict(kind="COMPLETED")]))
        else:
            mutations["fresh_nonzero"] = ("protocol", ("exit_code",), 1)
        for label, (document, keys, value) in mutations.items():
            altered = copy.deepcopy(documents)
            if not keys:
                altered[document] = value
            else:
                target = altered[document]
                for key in keys[:-1]:
                    target = target[key]
                target[keys[-1]] = value
            try:
                _audit_documents(altered, bindings, kind, mode, expected_boot, pid)
            except ValueError as exc:
                refusals[name + ":" + label] = str(exc)
            else:
                raise ValueError("r66r17r5_parent_binding:mutation_accepted:" + name + ":" + label)
    need(not (base / "fresh/r66-r17-parent-optimized.json").exists(), "R3_optimized_missing_report_retained")
    return dict(schema="r66-r17-r5-parent-worker-binding-selftest-v1", status="PASS",
        actual_R3_saved_reports_used=True, fabricated_native_fixture_used=False,
        original_native_oracle_executed=False, current_boot_substitution=False,
        observed_cases=observations, rejected_mutations=refusals,
        optimized_fresh_missing_preserved=True, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) == 3 and sys.argv[1] == "selftest", "usage:selftest ACTUAL_R3_EVIDENCE")
    print(json.dumps(selftest(Path(sys.argv[2])), sort_keys=True, separators=(",", ":"), ensure_ascii=False))
