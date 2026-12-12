"""R17 R3: retain the failed dense observer before a bounded sparse trial.

The R16 R2 historical context repair and R17 R1 failure audit are replayed
through their exact R2 source. R2's real child prefix remains a failed prefix,
not a completed Native cycle or evidence of a whole-cycle optimization.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import sys

HERE = Path(__file__).resolve()
PARENT = "6357826b93cfe7d4c4343a6334a9951afdb4736e"
PARENT_TREE = "ef213b44247dcd38d51c86567e7136adc8930648"
R2_AUDITOR = "r66_r17_r2_parent.py"
R2_AUDITOR_BLOB = "56d52347f4e789f22c4ae26c9e33863e4fb49e06"
R2_CANDIDATE = "c17d4c40e5cdbc42b5b14404a0672cc909915d4b"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r2-native-child-restoration-48988529010-1/"
SUBTREE = "fa0ead10416aa3c08abea306fff330bbc013fe35"
RECEIPT = "371a3bab9aeb5745f9e934e2055dda560659d584"
ZIP_SHA = "61a7a85f4ea02d9b141a02ccc4baa9b7d79b7140ef1b8386d3e5b207130faa62"
BOOT = "b3ffa273-27f0-44c0-a466-1d9f4f86e295"
RUNNER = "GitHub Actions 1000449233"
R3_MAIN = "r66_r17_r3_native_child_restoration.py"
R3_MAIN_BLOB = "d2a95f2b6860558edef4d3de92d1fef5d8352fdc"
PREFIX_NAME = "reexecution/replay/crash/r66-r17-child-normal-24536.jsonl"
FROZEN_SHA = "e462fafcdd0c1e291721736138d574cf64b7d03678e67cfd4a10ed937d67bb29"
PLAN_SHA = "eb70d9926a7fcae630e26c4633a4b31812c086dfc032e2e6725cdc7d44ce0c21"


def need(value, reason):
    if not value:
        raise ValueError("r66r17r3:" + reason)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def fixed(name, expected):
    path = HERE.parent / name
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == expected, "fixed_source:" + name)
    spec = importlib.util.spec_from_file_location("r17r3_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def failure_audit(retained, prior):
    control = prior / "r17-control-evidence"
    plan_path = prior / "r66-r17-child-live-plan.json"
    plan = retained.read(plan_path)
    need(h(plan_path.read_bytes()) == PLAN_SHA and plan["boot"] == BOOT and plan["runner"] == RUNNER
         and plan["status"] == "NO_CHANGE" and plan["selected"] is plan["provisional"] is None
         and plan["selected_config"] is None and plan["frozen_sha256"] == FROZEN_SHA
         and plan["full_native_trace_observed"] is plan["whole_cycle_comparison_performed"] is False,
         "failed_NO_CHANGE_plan")
    need((control / "r66-r17-child-live-plan.json").read_bytes() == plan_path.read_bytes(),
         "failed_control_plan")
    cycle = retained.read(control / "r65-cycle-normal.json")
    need(cycle["boot"] == BOOT and cycle["mode"] == "normal"
         and cycle["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
         and cycle["refusal"] == "WORKER_NONZERO" and cycle["exit_code"] == 1
         and cycle["total_cpu_usec"] == 3986121 == cycle["cgroup_cpu"]["usage_usec"] + cycle["monitor_cpu_usec"]
         and cycle["elapsed_ns"] == cycle["end_ns"] - cycle["start_ns"] == 5698300345
         and cycle["drained"] is True and cycle["kill_issued"] is False
         and cycle["remaining_child_groups"] == {}, "failed_cycle_not_CPU_limit")
    data = (control / PREFIX_NAME).read_bytes()
    need(len(data) == 458615 and data.endswith(b"\n"), "failed_prefix_bytes")
    rows = [json.loads(line) for line in data.splitlines()]
    need(len(rows) == 128 and rows[0]["event"] == "before_original_serve"
         and rows[1]["event"] == "admin_before_send"
         and all(row["event"] == "read_before_send" for row in rows[2:]), "dense_observation_count")
    first, startup, last = rows[0], rows[1], rows[-1]
    for index, row in enumerate(rows):
        a = row["archive"]
        need(row["sequence"] == index and row["identity"] == first["identity"]
             and row["identity"]["pid"] == 24536 and row["identity"]["parent_pid"] == 24534
             and row["identity"]["boot_id"] == BOOT and row["trial"] == "control"
             and row["kind"] == "old" and row["mode"] == "normal"
             and row["candidate_main_blob"] == "e563217cc3f92642edc717bee9998c5345dee07c"
             and row["candidate_helper_blob"] == "91ab2dc8cfd66aca4162e2d98e80ab5e861731c3"
             and row["candidate_cache_blob"] == "15518ad69a54263d999828bc5b0b674406c334d5"
             and row["plan_sha256"] == PLAN_SHA
             and row["configuration"] == dict(audit_every=16, cap_bytes=0, max_entries=0)
             and row["snapshot_limit_records"] == 128 and row["snapshot_limit_bytes"] == 2097152
             and row["prefix_only"] is True and row["complete_lifetime_claimed"] is False
             and row["snapshot_truncated"] is False and row["terminal"] is False
             and a["calls"] == a["original_calls"] == a["bypasses"]
             and a["hits"] == a["misses"] == a["entries"] == a["peak_accounted_cache_bytes"] == 0
             and a["no_change_original_only"] is True and a["results_cached"] is False
             and row["distill"]["calls"] == row["distill"]["original_calls"] == 0,
             "failed_original_child_prefix")
        if index:
            before = rows[index - 1]
            need(row["monotonic_ns"] >= before["monotonic_ns"]
                 and row["process_cpu_ns"] >= before["process_cpu_ns"]
                 and a["calls"] >= before["archive"]["calls"], "failed_prefix_order")
    need(startup["archive"]["calls"] == 53 and startup["archive"]["original_cpu_ns"] == 75296118
         and last["archive"]["calls"] == 134 and last["archive"]["original_cpu_ns"] == 150352166
         and last["archive"]["by_key"]["r18-initial/memorial"] == 84
         and startup["archive"]["by_key"]["r18-initial/memorial"] == 3, "observed_repeated_key")
    deltas = {key:last["archive"]["by_key"][key] - startup["archive"]["by_key"].get(key, 0)
              for key in last["archive"]["by_key"]}
    need({key:value for key,value in deltas.items() if value} == {"r18-initial/memorial":81},
         "exact_counter_delta")
    parent = retained.read(control / "reexecution/replay/crash/r66-r17-parent-normal.json")
    need(parent["pid"] == first["identity"]["parent_pid"] and parent["boot"] == BOOT
         and parent["worker_exception"] is True and parent["audit_error"] is None, "failed_parent")
    log = (control / "reexecution/replay/normal.log").read_text()
    need("ValueError: r66r17child:snapshot_record_limit" in log
         and "ValueError: whole_cycle_result:WORKER_NONZERO" in log,
         "saved_observer_failure_log")
    need(not (control / "r65-cycle-optimized.json").exists()
         and not (control / "r66-r17-trial-audit.json").exists()
         and not (prior / "r66-r17-result.json").exists(), "unreached_steps_remain_absent")
    return dict(schema="r66-r17-r3-prior-failure-audit-v1", run_id=48988529010,
        artifact_id=16623111135, artifact_members=305, archive_sha256=ZIP_SHA,
        evidence_commit=PARENT, evidence_subtree=SUBTREE, receipt_blob=RECEIPT,
        exact_git_bytes=True, failure_preserved=True, original_error="snapshot_record_limit",
        cycle_refusal="WORKER_NONZERO", cycle_cpu_usec=cycle["total_cpu_usec"],
        cycle_elapsed_ns=cycle["elapsed_ns"], prefix_sha256=h(data), prefix_records=128,
        prefix_bytes=len(data), prefix_events=dict(initial=1, admin_before_send=1, read_before_send=126),
        successful_delivery_count_certified=False, complete_native_cycle=False,
        startup_archive_calls=53, final_prefix_archive_calls=134,
        additional_restore_calls=81, additional_key="r18-initial/memorial",
        startup_archive_cpu_ns=75296118, final_prefix_archive_cpu_ns=150352166,
        additional_archive_cpu_ns=75056048, distill_calls_observed=0,
        previous_NO_CHANGE_workload="source-derived initial 53 restores only",
        full_native_reuse_not_rejected=True, fresh_experiment_required_for_new_workload=True,
        observer_repair_changes_sampling_only=True, **retained.FLAGS)


def parent(repo, historical_candidate, root, out, r16_archive, r1_archive, r2_archive):
    auditor = fixed(R2_AUDITOR, R2_AUDITOR_BLOB)
    retained = auditor.fixed(auditor.R1_SOURCE, auditor.R1_BLOB)
    current = fixed(R3_MAIN, R3_MAIN_BLOB)
    r = retained.r15_at().r10_at().r9_at()
    need(r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(historical_candidate, "HEAD") == R2_CANDIDATE, "candidate_parent")
    need(all(r.rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE for ref in (PARENT, "HEAD")),
         "prior_failure_subtree_retained")
    auditor.parent(historical_candidate, root, out, r16_archive, r1_archive)
    loader = r.load(root / retained.D / r.R62, r.R62_BLOB, "r17r3_failure_archive")
    receipt = loader.archive(repo, r2_archive, REL, PARENT, RECEIPT, ZIP_SHA, 305)
    need(receipt["status"] == "R66_R17_HOLD" and receipt["r17_revision"] == 2
         and receipt["tested_head"] == R2_CANDIDATE and str(receipt["run_id"]) == "48988529010"
         and receipt["runner"] == RUNNER and receipt["verification_step_outcome"] == "skipped"
         and receipt["current_main_certified"] is receipt["independent_runner_certified"] is False
         and retained.boot() != BOOT and os.environ["RUNNER_NAME"] != RUNNER,
         "failed_R2_receipt_and_fresh_context")
    result = failure_audit(retained, repo / REL)
    retained.put(out / "r66-r17-r3-prior-failure-audit.json", result)
    retained.put(out / "r66-r17-r3-parent-audit.json", dict(schema="r66-r17-r3-parent-audit-v1",
        R1_failure_reaudited=True, R2_failure_reaudited=True, R16_R2_diagnostic_reaudited=True,
        live_source_blob=R3_MAIN_BLOB, live_helper_blobs=current.HELPER_PINS,
        child_cache_unchanged=True, self_organization_evaluator_unchanged=True,
        fixed_execution_root=current.MAIN, fixed_execution_tree=current.TREE,
        observed_main=current.OBSERVED_MAIN, verification_head=os.environ["GITHUB_SHA"],
        current_boot=retained.boot(), current_runner=os.environ["RUNNER_NAME"], **current.FLAGS))


if __name__ == "__main__":
    need(len(sys.argv) == 9 and sys.argv[1] == "parent", "parent_arguments")
    parent(*(Path(value).resolve() for value in sys.argv[2:]))
