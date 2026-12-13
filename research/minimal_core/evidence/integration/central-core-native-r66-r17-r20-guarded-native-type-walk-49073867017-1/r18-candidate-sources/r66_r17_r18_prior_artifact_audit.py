"""R18 input audit: exact R17 bytes and retained R16 partial-cost scope.

This is an input/evidence audit, not an independent Native certification.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import json
from pathlib import Path
import statistics
import subprocess
import sys
import zipfile

ROOT = "78697db8eae1471c7291e5d3c8d204175c529a73"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r17-source-reuse-49068347508-1"
ANALYSIS = "research/minimal_core/analysis/"
ZIP_SHA = "62cdab923754616558ff4395140de7b099df345d3ac4c2bd018f74e7801b2257"
ZIP_BYTES = 25446


def need(value, reason):
    if not value:
        raise ValueError("r18_prior:" + reason)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def file_bytes(path):
    need(path.is_file() and not path.is_symlink() and path.resolve() == path, "file_path")
    return path.read_bytes()


def audit(repo, archive, output):
    data = file_bytes(archive)
    need(len(data) == ZIP_BYTES and sha(data) == ZIP_SHA, "exact_R17_archive")
    saved = json.loads(file_bytes(repo / ANALYSIS / "r66_r17_r17_scoped_source_reuse_post_audit_20261213.json"))
    rows = {row["name"]: row for row in saved["files"]}
    need(len(rows) == 11, "R17_inventory_count")
    with zipfile.ZipFile(archive) as z:
        names = z.namelist()
        need(z.testzip() is None and len(names) == len(set(names)) == 11
             and set(names) == set(rows), "R17_CRC_and_members")
        for name in names:
            need(Path(name).name == name, "R17_member_path")
            b = z.read(name)
            p = repo / REL / name
            git_blob = subprocess.check_output(["git", "-C", str(repo), "rev-parse", "HEAD:" + REL + "/" + name], text=True).strip()
            need(file_bytes(p) == b and blob(b) == rows[name]["git_blob"] == git_blob
                 and len(b) == rows[name]["bytes"] and sha(b) == rows[name]["sha256"], "R17_exact_Git_bytes:" + name)
        receipt = json.loads(z.read("workflow-receipt.json"))
        need(receipt["status"] == "R17_DIAGNOSTIC_COMPLETE"
             and receipt["tested_head"] == "c2815a7c96a7396ab30206de9261977ad795cddc"
             and receipt["fixed_execution_root"] == ROOT
             and all(value == "success" for value in receipt["steps"].values())
             and set(receipt["files"]) == set(names) - {"workflow-receipt.json"}, "R17_receipt")
        for name, expected in receipt["files"].items():
            need(sha(z.read(name)) == expected, "R17_receipt_hash:" + name)
        result = json.loads(z.read("result.json"))
        need(result == receipt["result"] and result["full_original_native_oracle_completed"] is False
             and result["new_native_cycles_executed"] is False
             and result["observer_adopted_for_native"] is False, "R17_limited_scope")
        stats = {}
        for mode in ("normal", "optimized"):
            m = json.loads(z.read("measurement-" + mode + ".json"))
            rr = m["rows"]
            need(len(rr) == 24 and m["all_validation_outputs_identical"] is True
                 and m["validated_reports_per_arm"] == 48, "R17_measured_batch_count")
            for i, row in enumerate(rr):
                need(row["arm_order"] == (["baseline", "candidate"] if i % 2 == 0 else ["candidate", "baseline"]), "R17_order")
                c = row["counts"]
                need([c[k] for k in ("source_reads", "compiles", "fresh_module_executions", "code_hits", "code_entries_after_close", "persistent_result_cache_entries")] == [2, 1, 2, 1, 0, 0], "R17_accounting")
            before = statistics.median(row["baseline_cpu_ns"] for row in rr)
            after = statistics.median(row["candidate_cpu_ns"] for row in rr)
            expected = result["mode_stats"][mode]
            need(before == expected["baseline_median_cpu_ns"] and after == expected["candidate_median_cpu_ns"]
                 and 1 - after / before == expected["reduction_fraction"], "R17_exact_statistics")
            stats[mode] = dict(baseline_cpu_ns=before, candidate_cpu_ns=after, reduction_fraction=1-after/before)

    review = json.loads(file_bytes(repo / ANALYSIS / "r66_r17_r17_active_cost_scope_review_20261213.json"))
    costs = []
    for row in review["worker_costs"]:
        b = file_bytes(repo / row["path"])
        need(blob(b) == row["sha"], "R16_exact_sidecar")
        records = [json.loads(line) for line in b.splitlines()]
        need(len(records) == 4 and records[0]["phase"] == records[2]["phase"] == "plan"
             and records[1]["phase"] == records[3]["phase"] == "outcome", "R16_exact_pairs")
        admin, read = records[0]["context"], records[2]["context"]
        need(admin["channel"] == "admin" and read["channel"] == "read"
             and admin["identity"] == read["identity"]
             and admin["prior_cpu_ns"] == row["admin_start_prior"] == 0
             and read["prior_cpu_ns"] == row["read_prior_cpu_ns"] == row["admin_near_full_cpu_ns"]
             and records[1]["measured_optional_cpu_ns_before_write"] == row["admin_partial_ns"]
             and records[3]["measured_optional_cpu_ns_before_write"] == row["read_partial_ns"]
             and row["admin_near_full_cpu_ns"] - row["admin_partial_ns"] == row["admin_write_and_remaining_ns"], "R16_partial_and_following_CPU")
        costs.append(dict(worker=row["key"], partial_ns=row["admin_partial_ns"], following_prior_ns=row["read_prior_cpu_ns"], read_total_status="NO_DATA"))
    report = dict(status="PASS",R17_artifact_sha256=ZIP_SHA,R17_exact_Git_files=11,R17_stats=stats,
        R17_scope="post-cycle saved-report validation only",R16_partial_cost_reobservations=costs,
        cold_warm_cost_confound_preserved=True,active_R16_controller_changed=False,
        historical_failure_preserved=True,new_native_cycles_executed_here=False,
        independent_runner_certified=False,performance_certified=False,
        authority=False,execution_permission=False,production_activation=False)
    with output.open("xb") as f:
        f.write((json.dumps(report,sort_keys=True,indent=2,allow_nan=False)+"\n").encode())
    return report


if __name__ == "__main__":
    need(len(sys.argv) == 4, "usage REPO ZIP OUTPUT")
    print(json.dumps(audit(*(Path(x).resolve() for x in sys.argv[1:])), sort_keys=True))
