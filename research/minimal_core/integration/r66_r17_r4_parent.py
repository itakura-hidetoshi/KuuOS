"""R17 R4: retain the real R3 CPU-limit failure and bind its saved profile.

The pinned R3 parent replays its earlier historical audits on the exact R3
and R2 candidate worktrees. R3's 820-file archive is then checked separately.
Selected saved profile facts authorize a new finite boundary experiment only;
they neither complete R3's failed optimized cycle nor certify a Native gain.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import sys

HERE = Path(__file__).resolve()
PARENT = "20716fb842c51112423aaed2f2b908239162fed5"
PARENT_TREE = "4f1d32f73c0a89e81093c54883415ffd892433e0"
R3_AUDITOR = "r66_r17_r3_parent.py"
R3_AUDITOR_BLOB = "13639194f8ed951061fcf849274c7163e5d890bf"
R3_CANDIDATE = "c312d93e6cec3b4fe25fa726c852fb2cdcb2ec5e"
R2_CANDIDATE = "c17d4c40e5cdbc42b5b14404a0672cc909915d4b"
R4_MAIN = "r66_r17_r4_native_child_restoration.py"
R4_MAIN_BLOB = "d88b61774cd719a68415b7deb0de940546b6d12e"
SELECTOR = "r66_r17_r4_child_selection.py"
SELECTOR_BLOB = "f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r3-native-child-restoration-48990336797-1/"
SUBTREE = "ca1a69f9cbc9505de02f43cf66d08839d7366b8b"
RECEIPT = "9dde924abc26d2c4afded83afe3f666e89b2a78a"
RECEIPT_SHA = "c9c9609d66aa445fc25ec692d5cb596c0719d55cdd774faad33f316853af9d4a"
ZIP_SHA = "fc3bb76bcb3bded0fb56974b7557b62f44710310292dfb1996b71e0d615f35ee"
ZIP_BYTES = 3946043
MEMBERS = 820
BOOT = "f3faae34-2d2a-4686-9f8b-59aed36e642d"
RUNNER = "GitHub Actions 1000449234"
PLAN_SHA = "774f53078a9d3654ce38c9c5c69ed25a7a4c0ec4f849e2651fedbcef6b64ff68"
FROZEN_SHA = "e7e355141048167775a07ab1e2c65ca8c0aca8b4d04f2b01d49c674e2074220d"
PROFILE_FILE = "r66-r17-r4-profile-binding.json"
PROFILE_SHA = "73079b4e44ab3c48cb96ed532aa19834267a0b40104bf1a2bebddc49cba3388e"


def need(value, reason):
    if not value:
        raise ValueError("r66r17r4_parent:" + reason)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def source(name, expected):
    path = HERE.parent / name
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == expected, "fixed_source:" + name)
    return path


def fixed(name, expected):
    path = source(name, expected)
    spec = importlib.util.spec_from_file_location("r17r4_parent_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def failure_audit(retained, prior):
    """Inspect real saved R3 bytes without using the current boot's clock."""
    selector = fixed(SELECTOR, SELECTOR_BLOB)
    profile = selector.verify_prior_profile(prior)
    need(h(retained.raw(profile)) == PROFILE_SHA
         and selector.raw(profile) == retained.raw(profile)
         and profile["evidence_commit"] == PARENT and profile["evidence_subtree"] == SUBTREE
         and profile["profile_boot"] == BOOT and profile["artifact_members"] == MEMBERS
         and profile["receipt_blob"] == RECEIPT and profile["receipt_sha256"] == RECEIPT_SHA,
         "exact_profile_binding")
    control = prior / "r17-control-evidence"
    plan_path = prior / "r66-r17-child-live-plan.json"
    plan = retained.read(plan_path)
    frozen_path = prior / "r66-r17-child-frozen.json"
    frozen = retained.read(frozen_path)
    need(h(plan_path.read_bytes()) == PLAN_SHA and h(frozen_path.read_bytes()) == FROZEN_SHA
         and plan["frozen_sha256"] == FROZEN_SHA
         and (control / plan_path.name).read_bytes() == plan_path.read_bytes()
         and plan["boot"] == frozen["boot"] == BOOT
         and plan["runner"] == frozen["runner"] == RUNNER
         and plan["root"] == frozen["root"] == retained.MAIN
         and plan["tree"] == frozen["tree"] == retained.TREE
         and plan["status"] == frozen["status"] == "NO_CHANGE"
         and plan["selected"] is plan["provisional"] is plan["selected_config"] is None
         and frozen["selected"] is frozen["selected_config"] is None
         and plan["full_native_trace_observed"] is plan["whole_cycle_comparison_performed"] is False
         and plan["budget"]["child_bytes"] == plan["budget"]["child_entries"] == 0,
         "R3_startup_NO_CHANGE_preserved")
    cycles = {}
    for mode in ("normal", "optimized"):
        c = retained.read(control / ("r65-cycle-" + mode + ".json"))
        optimized = mode == "optimized"
        need(c["boot"] == BOOT and c["mode"] == mode
             and c["scope"] == "inclusive_cycle_cgroup_plus_external_monitor"
             and c["limits"] == dict(cpu_usec=180000000, wall_ns=240000000000)
             and c["total_cpu_usec"] == c["cgroup_cpu"]["usage_usec"] + c["monitor_cpu_usec"]
             and c["total_cpu_usec"] == (180035550 if optimized else 172437396)
             and c["elapsed_ns"] == c["end_ns"] - c["start_ns"]
             and c["elapsed_ns"] == (174868892090 if optimized else 172548227064)
             and c["refusal"] == ("CPU_BUDGET" if optimized else None)
             and c["exit_code"] == (-9 if optimized else 0)
             and c["drained"] is True and c["kill_issued"] is optimized
             and all(group["populated"] == 0 for group in c["remaining_child_groups"].values())
             and c["authority"] is c["execution_permission"] is c["production_activation"] is False
             and c["current_native_execution_eligibility"] == "HOLD",
             "saved_cycle_failure_scope:" + mode)
        need((c["total_cpu_usec"] >= c["limits"]["cpu_usec"]) is optimized
             and c["elapsed_ns"] < c["limits"]["wall_ns"], "unchanged_resource_limit:" + mode)
        cycles[mode] = dict(cpu_usec=c["total_cpu_usec"], elapsed_ns=c["elapsed_ns"],
                            refusal=c["refusal"], exit_code=c["exit_code"],
                            kill_issued=c["kill_issued"], drained=c["drained"])
    log = (control / "reexecution/replay/optimized.log").read_text()
    need("ValueError: whole_cycle_result:CPU_BUDGET" in log
         and "snapshot_record_limit" not in log, "real_CPU_failure_preserved")
    summary = retained.read(prior / "r66-r17-summary.json")
    need(summary["result_present"] is summary["qualification_certified"] is False
         and summary["control_evidence_saved"] is summary["missing_results_retained"] is True
         and not (control / "r66-r17-trial-audit.json").exists()
         and not (prior / "r66-r17-result.json").exists(), "unreached_final_oracle_preserved")
    streams = {}
    for name, expected in selector.PROFILE_STREAMS.items():
        rows = [json.loads(line) for line in (prior / expected["path"]).read_bytes().splitlines()]
        first = rows[0]
        for index, row in enumerate(rows):
            need(row["identity"] == first["identity"] and row["identity"]["boot_id"] == BOOT
                 and row["plan_sha256"] == PLAN_SHA and row["prefix_only"] is True
                 and row["complete_lifetime_claimed"] is False
                 and row["archive"]["calls"] == row["archive"]["bypasses"]
                 and row["archive"]["hits"] == row["archive"]["misses"] == 0
                 and row["archive"]["entries"] == row["archive"]["peak_accounted_cache_bytes"] == 0,
                 "saved_original_child_identity:" + name)
            if index:
                previous = rows[index - 1]
                need(row["monotonic_ns"] >= previous["monotonic_ns"]
                     and row["process_cpu_ns"] >= previous["process_cpu_ns"]
                     and row["archive"]["calls"] >= previous["archive"]["calls"],
                     "saved_same_boot_prefix_order:" + name)
        streams[name] = dict(records=len(rows), final_archive_calls=expected["calls"],
            observed_hot_calls=expected["hot_calls"], original_cpu_ns=expected["original_cpu_ns"],
            terminal_record_present=expected["terminal"], complete_lifetime_claimed=False)
    result = dict(schema="r66-r17-r4-prior-failure-audit-v1", run_id=48990336797,
        artifact_id=16623753533, artifact_bytes=ZIP_BYTES, artifact_members=MEMBERS,
        archive_sha256=ZIP_SHA, evidence_commit=PARENT, evidence_subtree=SUBTREE,
        receipt_blob=RECEIPT, receipt_sha256=RECEIPT_SHA, exact_git_bytes=True,
        failure_preserved=True, cycle_refusal="CPU_BUDGET", cycles=cycles,
        historical_boot=BOOT, historical_runner=RUNNER,
        historical_and_current_clocks_compared=False, historical_context_mutated=False,
        R3_full_native_oracle_rederived=False, complete_normal_and_optimized_cycles=False,
        whole_cycle_speedup_certified=False, startup_NO_CHANGE_preserved=True,
        source_derived_53_calls_are_not_complete_native_workload=True,
        saved_streams=streams, profile_binding_sha256=PROFILE_SHA,
        minimum_observed_hot_calls=profile["minimum_observed_hot_calls"],
        new_pilot_repetitions=profile["pilot_repetitions"],
        new_pilot_is_synthetic_schedule_with_exact_R23_bytes=True,
        new_heldout_repetition_observed_in_native=False,
        fresh_experiment_and_full_native_validation_required=True, **retained.FLAGS)
    return result, profile


def parent(repo, r3_fixed_repo, r2_fixed_repo, native_root, out,
           r16zip, r1zip, r2zip, r3zip):
    auditor = fixed(R3_AUDITOR, R3_AUDITOR_BLOB)
    r2 = auditor.fixed(auditor.R2_AUDITOR, auditor.R2_AUDITOR_BLOB)
    retained = r2.fixed(r2.R1_SOURCE, r2.R1_BLOB)
    r = retained.r15_at().r10_at().r9_at()
    # Verify the current main's bytes without importing it into this parent.
    source(R4_MAIN, R4_MAIN_BLOB)
    need(r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(repo, "HEAD") == os.environ["GITHUB_SHA"]
         and r.rev(r3_fixed_repo, "HEAD") == R3_CANDIDATE
         and r.rev(r2_fixed_repo, "HEAD") == R2_CANDIDATE, "candidate_parent")
    need(r.rev(repo, "HEAD:" + retained.D + R4_MAIN) == R4_MAIN_BLOB,
         "current_main_git_binding")
    need(all(r.rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE for ref in (PARENT, "HEAD")),
         "R3_failure_subtree_retained")
    auditor.parent(r3_fixed_repo, r2_fixed_repo, native_root, out, r16zip, r1zip, r2zip)
    need(r3zip.is_file() and not r3zip.is_symlink() and r3zip.stat().st_size == ZIP_BYTES,
         "R3_archive_size")
    loader = r.load(native_root / retained.D / r.R62, r.R62_BLOB, "r17r4_failure_archive")
    receipt = loader.archive(repo, r3zip, REL, PARENT, RECEIPT, ZIP_SHA, MEMBERS)
    prior = repo / REL
    need(h((prior / "receipt.json").read_bytes()) == RECEIPT_SHA
         and receipt["status"] == "R66_R17_HOLD" and receipt["r17_revision"] == 3
         and receipt["tested_head"] == R3_CANDIDATE and str(receipt["run_id"]) == "48990336797"
         and receipt["runner"] == RUNNER and receipt["verification_step_outcome"] == "skipped"
         and receipt["fixed_execution_root"] == retained.MAIN
         and receipt["observed_main_at_publication"] == retained.OBSERVED_MAIN
         and receipt["current_native_execution_eligibility"] == "HOLD"
         and all(receipt[name] is False for name in ("authority", "execution_permission",
             "production_activation", "current_main_certified", "independent_runner_certified",
             "canonical_scoped_live_reexecution_certified", "canonical_scoped_qualification_observed"))
         and retained.boot() != BOOT and os.environ["RUNNER_NAME"] != RUNNER,
         "failed_R3_receipt_and_fresh_context")
    result, profile = failure_audit(retained, prior)
    retained.put(out / PROFILE_FILE, profile)
    need(h((out / PROFILE_FILE).read_bytes()) == PROFILE_SHA, "written_profile_binding")
    retained.put(out / "r66-r17-r4-prior-failure-audit.json", result)
    retained.put(out / "r66-r17-r4-parent-audit.json", dict(schema="r66-r17-r4-parent-audit-v1",
        R1_failure_reaudited=True, R2_failure_reaudited=True, R3_failure_reaudited=True,
        R16_R2_diagnostic_reaudited=True, R3_full_native_oracle_rederived=False,
        historical_parent_source_blob=R3_AUDITOR_BLOB, historical_candidate=R3_CANDIDATE,
        historical_R2_candidate=R2_CANDIDATE, live_source_blob=R4_MAIN_BLOB,
        selector_source_blob=SELECTOR_BLOB, parent_source_blob=blob(HERE.read_bytes()),
        profile_binding_sha256=PROFILE_SHA, child_cache_unchanged=True,
        new_finite_experiment_required=True, historical_and_current_clocks_compared=False,
        fixed_execution_root=retained.MAIN, fixed_execution_tree=retained.TREE,
        observed_main=retained.OBSERVED_MAIN, observed_main_tree=retained.OBSERVED_MAIN_TREE,
        verification_head=os.environ["GITHUB_SHA"], current_boot=retained.boot(),
        current_runner=os.environ["RUNNER_NAME"], **retained.FLAGS))


if __name__ == "__main__":
    need(len(sys.argv) == 11 and sys.argv[1] == "parent", "parent_arguments")
    parent(*(Path(value).resolve() for value in sys.argv[2:]))
