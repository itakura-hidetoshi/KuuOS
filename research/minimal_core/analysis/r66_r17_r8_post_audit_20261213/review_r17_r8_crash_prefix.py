"""Read only the byte-audited R8 crash prefix; not the complete Native oracle."""
import hashlib
import importlib.util
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def sha(value):
    return hashlib.sha256(value).hexdigest()


def blob(value):
    return hashlib.sha1(b"blob " + str(len(value)).encode() + b"\0" + value).hexdigest()


def need(value, reason):
    if not value:
        raise ValueError(reason)


def run():
    path = HERE / "audit_r17_r8_post_cycle_saved.py"
    need(blob(path.read_bytes()) == "2b5b7a8a774dc6d77ada8e3044ed13d67eb7b596", "scope_reader_source")
    spec = importlib.util.spec_from_file_location("r8_crash_prefix_scope", path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    e = m.Evidence(HERE / "r17-r8-result", HERE / "r17_r8_receipt.json", HERE / "r17_r8_artifact_byte_audit.json")
    checked_raw = {}

    def exact(name):
        need(e.present(name), "required_prefix_file:" + name)
        data = (e.directory / name).read_bytes()
        member = e.byte_audit["members"][name]
        need(sha(data) == e.receipt["files"][name] == member["sha256"]
             and blob(data) == member["git_blob"] and len(data) == member["bytes"], "prefix_bytes:" + name)
        checked_raw[name] = member
        return data

    rows = {}
    for trial, prefix in (("candidate", ""), ("control", "r17-control-evidence/")):
        for mode in ("normal", "optimized"):
            base = prefix + "reexecution/replay/crash/"
            old = base + "r62-old-service-" + mode + "/"
            new = base + "r62-new-service-" + mode + "/"
            d = e.get(base + "r62-" + mode + ".json")
            c = e.get(old + "r62-cut.json")
            t = e.get(base + "r2-old-terminal-" + mode + ".json")
            nt = e.get(base + "r2-new-terminal-" + mode + ".json")
            parent = e.get(base + "r66-r17-parent-" + mode + ".json")
            checkpoint = exact(old + "checkpoint.jsonl")
            journal = exact(old + "r60-execution.jsonl")
            intents = [json.loads(line) for line in journal.splitlines()]
            requests = [json.loads(line) for line in exact(new + "r60-requests.jsonl").splitlines()]
            verifies = [json.loads(line) for line in exact(new + "service.jsonl").splitlines()]
            need(d["boot"] == e.receipt["boot"] == c["boot_id"] == parent["boot"], "same_saved_boot")
            need(d["mode"] == mode and d["actual_service_sigkill"] is True
                 and d["old_service_exit"] == -9 and d["new_service_exit"] == 0
                 and d["completion_unconfirmed"] is True and d["redispatch_performed"] is False
                 and d["old_requests_refused"] is True, "intentional_crash_retained")
            need(c["cut"] == "AFTER_ACTUAL_READ_BEFORE_COMPLETION" and c["test_only_fault_observation"] is True
                 and c["completion_written"] is False and c["worker_reply_sent"] is False
                 and c["actual_read_result"] == {"bytes": len(checkpoint), "sha256": sha(checkpoint)}
                 and len(checkpoint.splitlines()) == 9, "actual_read_no_completion")
            need(len(intents) == 1 and intents[0] == c["intent"] and journal == raw(intents[0])
                 and intents[0]["kind"] == "INTENT_CONSUMED"
                 and intents[0]["sha256"] == sha(raw({k:v for k,v in intents[0].items() if k != "sha256"})),
                 "single_consumed_intent_only")
            need(t["exit"] == -9 and t["forced_cleanup"] is False
                 and t["service_pid"] == d["old_service_pid"] == c["service_pid"]
                 and nt["exit"] == 0 and nt["forced_cleanup"] is False
                 and nt["service_pid"] == d["new_service_pid"], "actual_service_exit")
            need(d["cgroup"]["refusal"] == "WORKER_NONZERO" and d["cgroup"]["exit_code"] == 1
                 and d["cgroup"]["drained"] is True and parent["kind"] == "old"
                 and parent["worker_exception"] is True and parent["audit_error"] is None
                 and parent["pid"] == d["cgroup"]["root_identity"]["pid"], "old_worker_failed_closed")
            need(len(requests) == 2 and all(x["request"] == c["request"]
                 and x["reply"]["reason"] == "HOLD:r60_no_current_observation" for x in requests)
                 and len(verifies) == 1 and verifies[0]["request_sha256"] == sha(raw(c["verify_request"]))
                 and verifies[0]["reply"]["reason"] == "HOLD:r57_peer_binding"
                 and d["client"]["private_uid_denials"] == [True, True], "fresh_empty_service_refusals")
            need(all(not e.present(new+n) for n in ("checkpoint.jsonl", "binding.json", "r60-execution.jsonl"))
                 and not e.present(base+"r53-"+mode+"/r60-execution-use.json"), "old_no_completion_or_inheritance")
            rows[trial+"-"+mode] = dict(actual_read_bytes=len(checkpoint), actual_read_sha256=sha(checkpoint),
                intentional_cut=c["cut"], old_service_exit=t["exit"], old_worker_exit=d["cgroup"]["exit_code"],
                old_worker_exception=parent["worker_exception"], worker_audit_error=parent["audit_error"],
                incomplete_old_operation_preserved=True, fresh_empty_service_refusals=3,
                completion_record_absent=True, original_full_Native_oracle_completed=False,
                interpretation="R57 receive failure belongs to the intentionally killed old service; it is distinct from the later outer CPU_BUDGET failure.")
    return dict(schema="r17-r8-crash-prefix-review-v1", status="PASS_LIMITED_CRASH_PREFIX_CROSSCHECK",
        candidate_commit=m.CANDIDATE, run_id=m.RUN_ID,
        receipt_sha256=sha(e.receipt_bytes), full_byte_audit_sha256=sha(e.byte_audit_bytes),
        rows=rows, checked_json=e.checked, checked_raw=checked_raw,
        complete_original_Native_oracle_reexecuted=False, partial_prefix_promoted_to_full_success=False,
        no_new_or_repaired_failure_claim=True, Native_reexecution_performed=False,
        authority=False, execution_permission=False, current_main_certified=False,
        independent_runner_certified=False)


if __name__ == "__main__":
    destination = HERE / "r17_r8_crash_prefix_review.json"
    need(not destination.exists(), "append_only_output")
    result = run()
    result["reader_sha256"] = sha(Path(__file__).read_bytes())
    result["reader_git_blob"] = blob(Path(__file__).read_bytes())
    with destination.open("xb") as stream:
        stream.write(raw(result))
    print(json.dumps(dict(status=result["status"], rows=len(result["rows"]))))
