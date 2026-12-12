"""R66 R17 R6: retain exact R5 failure bytes before new cost observation.

The R5 historical parent is checked as saved evidence, not executed under a
new GITHUB_SHA. Only the stable, historical R3 profile is restored to the new
output directory. Earlier R65--R16 workflow stages remain responsible for
their current preflights. This module does not execute a Native oracle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import zipfile

HERE = Path(__file__).resolve()
D = "research/minimal_core/integration/"
PARENT = "29cdb3f10e5486f864349691d753b878cb345695"
PARENT_TREE = "38dc268c4ad04af70478adf82f698eedcc452e8f"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OBSERVED_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
R5_CANDIDATE = "2d5356fa3f686c67b374b08c60cc7aaddc0a63f0"
R5_TREE = "c86be6735403ecf002b766a6e83d7c7084dcf951"
EVIDENCE = "60b233753bb7b6615de4f10df762193279b52af2"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r5-native-child-restoration-48995441556-1/"
SUBTREE = "5a00fb347288f365a796adfda1b4eb45e6fa66dd"
RECEIPT_BLOB = "2ddd57a59edfc38038ec56ddc9732d9d2ebedddb"
RECEIPT_SHA = "c72d26e6233528c6bcbb5c8356908f1f44bb8943e9bb63a7cbc33788a085ae30"
ZIP_SHA = "0cb717957858a3cd46816fa6a90f019ebe3954404889efb651f7a98a938e5e67"
ZIP_BYTES, MEMBERS, ARTIFACT = 6445370, 1338, 16625973096
OLD_BOOT = "d64f7edf-b415-4e34-9c84-8513634e8229"
OLD_RUNNER = "GitHub Actions 1000449238"
R6_MAIN = "r66_r17_r6_native_child_restoration.py"
R5_MAIN = "r66_r17_r5_native_child_restoration.py"
R5_MAIN_BLOB = "0cf44898cdafcadbb2dbd283384ea8f654a8a472"
R5_PARENT = "r66_r17_r5_parent.py"
R5_PARENT_BLOB = "ea8ad341b8513680194381be51b2e47c7031033f"
PARSE = "r66_r17_r5_parse_choice.py"
CYCLE = "r66_r17_r5_trial_audit.py"
R9 = "r66_r9_selected_overlap_native.py"
R9_BLOB = "4fdd3f143792d888e8890eb8bfdddd77e3a97079"
R62 = "r62_live_native_service_crash_reentry_independent.py"
R62_BLOB = "cfa1555b5237be26481845662cf686f54a658a47"
PROFILE = "r66-r17-r4-profile-binding.json"
PROFILE_SHA = "73079b4e44ab3c48cb96ed532aa19834267a0b40104bf1a2bebddc49cba3388e"
SOURCE_PINS = {
    "r66_r17_child_exact_restore_cache.py": "15518ad69a54263d999828bc5b0b674406c334d5",
    "r66_r17_r4_child_selection.py": "f48ec03f971ccb3bfebbcfb84a4345ac3a8b9b8f",
    "r66_r17_r5_native_child_integration.py": "d8a02cb6cc39de79d3168a2398962a5f382a0632",
    "r66_r17_r5_parent_worker_binding.py": "f4656cad7aac1143d3ac8dffe491dc392cb8026b",
    PARSE: "f7aa3e49425cc11030bc40dd467f40953b4ff749",
    CYCLE: "d2aab47bd8960c32e45251ff2b38c5bc2eadb3ea",
}
EXPECTED_CPU = {"control-normal": 180038381, "candidate-normal": 180023455,
    "candidate-optimized": 180026941, "control-optimized": 180028358}
ORDER = ["control-normal", "candidate-normal", "candidate-optimized", "control-optimized"]
CHILD_CONFIG = dict(audit_every=16, cap_bytes=4194304, max_entries=32)
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    candidate_certified=False, full_original_native_oracle_completed=False,
    performance_certified=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r6_parent:" + reason)


def h(data):
    return hashlib.sha256(data).hexdigest()


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def raw(value):
    return (json.dumps(value, **KW) + "\n").encode()


def exact_file(path):
    path = Path(path)
    need(path.is_file() and not path.is_symlink() and path.resolve() == path,
         "regular_exact_path:" + str(path))
    return path.read_bytes()


def put(path, value):
    with path.open("xb") as stream:
        stream.write(value if type(value) is bytes else raw(value))
        stream.flush()
        os.fsync(stream.fileno())


def rev(repo, reference):
    return subprocess.check_output(["git", "-C", str(repo), "rev-parse", reference]).decode().strip()


def fixed(directory, name, expected):
    path = directory / name
    need(blob(exact_file(path)) == expected, "fixed_source:" + name)
    spec = importlib.util.spec_from_file_location("r17r6_parent_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def receipt_from_bytes(data):
    need(h(data) == RECEIPT_SHA and blob(data) == RECEIPT_BLOB, "fixed_R5_receipt")
    receipt = json.loads(data)
    need(receipt["status"] == "R66_R17_R5_CANDIDATE_NATIVE_FAILURE"
         and receipt["tested_head"] == receipt["verification_head"] == R5_CANDIDATE
         and str(receipt["run_id"]) == "48995441556" and str(receipt["attempt"]) == "1"
         and receipt["boot"] == OLD_BOOT and receipt["runner"] == OLD_RUNNER
         and receipt["fixed_execution_root"] == MAIN and receipt["fixed_execution_tree"] == TREE
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and receipt["verification_step_outcome"] == "failure"
         and receipt["candidate_live_executed"] is receipt["local_candidate_selected"] is True
         and receipt["candidate_config"] == CHILD_CONFIG
         and receipt["rollback_required"] is True
         and receipt["full_cycle_comparisons"] is None
         and len(receipt["files"]) == MEMBERS
         and all(receipt[key] == value for key, value in FLAGS.items()), "failed_R5_receipt_scope")
    return receipt


def inspect_failure(auditor, cycle, trial, mode, launch_exit):
    """Original R5 cycle audit, evaluated only in its saved boot domain."""
    result = auditor.inspect_cycle(cycle, mode, OLD_BOOT, launch_exit)
    need(result["status"] == "CENSORED_CPU_BUDGET" and result["drained"] is True
         and result["total_cpu_usec"] == EXPECTED_CPU[trial + "-" + mode]
         and result["wall_within_limit"] is True and result["completed_workload_cpu"] is False
         and result["original_native_oracle_completed"] is False,
         "actual_R5_CPU_failure:" + trial + "-" + mode)
    return result


def failure_audit(prior, receipt_bytes, source_dir=None):
    """Pure saved metadata/CPU arithmetic, with no current clock substitution."""
    source_dir = HERE.parent if source_dir is None else source_dir
    receipt = receipt_from_bytes(receipt_bytes)
    checked = {}

    def get(name):
        data = exact_file(prior / name)
        need(name in receipt["files"] and h(data) == receipt["files"][name], "saved_document:" + name)
        checked[name] = h(data)
        value = json.loads(data)
        need(type(value) is dict, "saved_object:" + name)
        return value

    result, outcomes = get("r66-r17-result.json"), get("r66-r17-r4-trial-outcomes.json")
    need(result["status"] == receipt["status"] and result["verification_head"] == R5_CANDIDATE
         and result["main_blob"] == R5_MAIN_BLOB and result["source_pins"] == SOURCE_PINS
         and result["boot"] == outcomes["boot"] == OLD_BOOT
         and result["runner"] == outcomes["runner"] == OLD_RUNNER
         and result["measured_mode_order"] == outcomes["trial_order"] == ORDER
         and result["outcomes_sha256"] == checked["r66-r17-r4-trial-outcomes.json"]
         and result["obstructions"] == ["candidate_not_complete_under_original_limits"]
         and result["cycle_records"] == receipt["cycle_records"]
         and result["candidate_live_executed"] is result["local_candidate_selected"] is True
         and result["rollback_required"] is True and result["candidate_config"] == CHILD_CONFIG
         and result["headroom_target_usec"] == 135000000
         and result["full_cycle_comparisons"] is None
         and all(result[key] == value for key, value in FLAGS.items()), "R5_result_not_promoted")
    auditor = fixed(source_dir, CYCLE, SOURCE_PINS[CYCLE])
    cycles = {}
    for name in ORDER:
        trial, mode = name.split("-")
        prefix = "" if trial == "candidate" else "r17-control-evidence/"
        cycle_name = prefix + "r65-cycle-" + mode + ".json"
        attempt_name = "r66-r17-r4-cycle-" + name + ".json"
        cycle, attempt = get(cycle_name), get(attempt_name)
        need(attempt == outcomes["trials"][trial][mode]
             and attempt["cycle_sha256"] == checked[cycle_name]
             and attempt["verification_head"] == R5_CANDIDATE
             and attempt["boot"] == OLD_BOOT and attempt["runner"] == OLD_RUNNER
             and attempt["main_blob_before"] == attempt["main_blob_after"] == R5_MAIN_BLOB
             and attempt["helper_blobs_before"] == attempt["helper_blobs_after"] == SOURCE_PINS,
             "R5_attempt_binding:" + name)
        classified = inspect_failure(auditor, cycle, trial, mode, attempt["exit_code"])
        classified.update(cycle_sha256=checked[cycle_name], attempt_record_sha256=checked[attempt_name])
        need(classified == result["cycle_records"][trial][mode], "R5_cycle_record_rederived:" + name)
        cycles[name] = classified
    parse = fixed(source_dir, PARSE, SOURCE_PINS[PARSE]).audit_saved(
        prior, expected_boot=OLD_BOOT, expected_runner=OLD_RUNNER)
    admission = get("r66-r17-r5-parse-choice-admission.json")
    need(parse["status"] == "ROLLED_BACK" and parse["selected"] is parse["selected_config"] is None
         and parse["original_plan_sha256"] == result["parse_plan_sha256"]
         and admission["original_plan_sha256"] == parse["original_plan_sha256"]
         and admission["status"] == "ORIGINAL_PARSE_NO_CHANGE_RETAINED"
         and admission["boot"] == OLD_BOOT and admission["runner"] == OLD_RUNNER
         and admission["parse_enabled_for_future_trial"] is False
         and admission["reserved_cap_bytes"] == 8388608
         and admission["reserved_config"] == dict(max_entries=16, min_input_bytes=4096)
         and admission["reservation_retained_when_disabled"] is True
         and admission["original_plan_modified"] is admission["margin_relaxed"] is False
         and [name for name, row in parse["comparisons"].items() if not row["retained_with_margin"]]
             == ["optimized-reversed"], "R5_original_parse_NO_CHANGE")
    frozen, plan = get("r66-r17-child-frozen.json"), get("r66-r17-child-live-plan.json")
    need(plan["frozen_sha256"] == checked["r66-r17-child-frozen.json"]
         and result["child_plan_sha256"] == checked["r66-r17-child-live-plan.json"]
         and frozen["selected"] == plan["selected"] == "child_4mib_32entries"
         and frozen["selected_config"] == plan["selected_config"] == CHILD_CONFIG
         and frozen["boot"] == plan["boot"] == OLD_BOOT
         and frozen["runner"] == plan["runner"] == OLD_RUNNER
         and plan["status"] == "ADMITTED_FOR_BOUNDED_NATIVE_TRIAL"
         and plan["local_boundary_gain_only"] is True
         and plan["joint_native_speedup_certified"] is False
         and plan["whole_cycle_comparison_performed"] is False
         and plan["workload"]["synthetic_workload_schedule"] is True
         and plan["workload"]["actual_chronological_trace"] is False
         and plan["workload"]["substitute_fixture"] is False,
         "R5_local_selection_is_not_completed_native")
    comparisons = {}
    for mode in ("normal", "optimized"):
        train_name, held_name = "r66-r17-train-" + mode + ".json", "r66-r17-heldout-" + mode + ".json"
        train, held = get(train_name), get(held_name)
        need(frozen["training_receipts"][mode] == checked[train_name]
             and plan["heldout_receipts"][mode] == checked[held_name]
             and held["frozen_sha256"] == plan["frozen_sha256"]
             and train["boot"] == held["boot"] == OLD_BOOT
             and train["runner"] == held["runner"] == OLD_RUNNER
             and train["events"] == 286 and held["events"] == 279
             and len(train["train_keys"]) == 14 and len(held["heldout_keys"]) == 11
             and set(train["train_keys"]).isdisjoint(held["heldout_keys"])
             and held["heldout_warmed_before_freeze"] is False, "R5_heldout_binding:" + mode)
        for order in ("observed", "reversed"):
            measured = held["observations"][order]
            need(set(measured) == {"original", "child_4mib_32entries"}, "R5_frozen_heldout_domain")
            medians = {}
            for policy, row in measured.items():
                times = [sample["cpu_ns"] for sample in row["trials"]]
                need(len(times) == 5 and all(type(t) is int and t > 0 for t in times)
                     and all(sample["exact_results"] == 279 for sample in row["trials"])
                     and row["median_cpu_ns"] == sorted(times)[2], "R5_heldout_actual_median")
                medians[policy] = row["median_cpu_ns"]
            old, new = medians["original"], medians["child_4mib_32entries"]
            comparisons[mode + "-" + order] = dict(original_cpu_ns=old,
                candidate_cpu_ns=new, retained_with_margin=new * 100 <= old * 95)
    need(comparisons == plan["comparisons"] and all(x["retained_with_margin"] for x in comparisons.values()),
         "R5_local_heldout_margin_rederived")
    budget = plan["budget"]
    need(sum(budget[key] for key in ("child_bytes", "parse_bytes", "restore_bytes", "shared_bytes")) == 67108864
         and sum(budget[key] for key in ("child_entries", "parse_entries", "restore_entries", "shared_entries")) == 512
         and budget["child_bytes"] == 4194304 and budget["child_entries"] == 32
         and budget["parse_bytes"] == 8388608 and budget["parse_entries"] == 16,
         "R5_shared_resource_budget")
    historical = get("r66-r17-r5-parent-audit.json")
    invocation = get("r66-r17-r5-historical-parent-invocation.json")
    need(historical["verification_head"] == R5_CANDIDATE
         and historical["current_boot"] == OLD_BOOT and historical["current_runner"] == OLD_RUNNER
         and historical["parent_source_blob"] == R5_PARENT_BLOB
         and historical["historical_invocation_receipt_sha256"] == checked["r66-r17-r5-historical-parent-invocation.json"]
         and invocation["real_outer_GITHUB_SHA"] == R5_CANDIDATE
         and invocation["historical_target_GITHUB_SHA"] == "0705d925d8923806c2e64f466981a234f1cd4cf3"
         and invocation["fresh_boot"] == OLD_BOOT and invocation["fresh_runner"] == OLD_RUNNER
         and invocation["invocation_scope"] == "saved candidate parent re-audit only"
         and invocation["returncode"] == 0 and invocation["outer_environment_unchanged"] is True
         and invocation["historical_candidate_metadata_is_current_certification"] is False,
         "R5_saved_historical_target_domain")
    profile_bytes = exact_file(prior / PROFILE)
    need(h(profile_bytes) == receipt["files"][PROFILE] == PROFILE_SHA, "stable_R3_profile_bytes")
    return dict(schema="r66-r17-r6-prior-failure-audit-v1", historical_run_id=48995441556,
        historical_boot=OLD_BOOT, historical_runner=OLD_RUNNER, historical_target=R5_CANDIDATE,
        artifact_id=ARTIFACT, archive_sha256=ZIP_SHA, artifact_bytes=ZIP_BYTES,
        artifact_members=MEMBERS, receipt_blob=RECEIPT_BLOB, receipt_sha256=RECEIPT_SHA,
        evidence_commit=EVIDENCE, evidence_subtree=SUBTREE, failure_preserved=True,
        saved_status=result["status"], cycle_records=cycles, original_cycle_auditor_blob=SOURCE_PINS[CYCLE],
        parse_NO_CHANGE=parse, parse_reservation_bytes=8388608, parse_reservation_entries=16,
        local_child_configuration=CHILD_CONFIG, local_heldout_comparisons=comparisons,
        local_selection_is_full_native_certification=False, shared_budget=budget,
        prior_historical_parent_reexecuted=False, saved_historical_parent_scope_checked=True,
        earlier_failure_records_retained_in_exact_artifact=True, saved_documents=checked,
        profile_sha256=PROFILE_SHA, historical_and_current_clocks_compared=False,
        historical_context_mutated=False, current_main_qualification_constructed=False,
        margin_or_resource_limits_relaxed=False, **FLAGS)


def archive(repo, native_root, archive_path):
    need(len(exact_file(archive_path)) == ZIP_BYTES and h(archive_path.read_bytes()) == ZIP_SHA,
         "exact_R5_archive")
    prior = repo / REL
    receipt_bytes = exact_file(prior / "receipt.json")
    receipt = receipt_from_bytes(receipt_bytes)
    for ref in (EVIDENCE, PARENT, "HEAD"):
        need(rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE, "R5_subtree_retained:" + ref)
    listing = subprocess.check_output(["git", "-C", str(repo), "ls-tree", "-rz", EVIDENCE + ":" + REL.rstrip("/")])
    entries = {}
    for row in listing.split(b"\0"):
        if row:
            metadata, name = row.split(b"\t", 1)
            mode, kind, oid = metadata.decode().split()
            need(mode == "100644" and kind == "blob", "R5_regular_git_member")
            entries[name.decode()] = oid
    need(set(entries) == set(receipt["files"]) | {"receipt.json"}
         and len(entries) == MEMBERS + 1 and entries["receipt.json"] == RECEIPT_BLOB,
         "R5_git_receipt_exact_domain")
    loader = fixed(native_root / D, R62, R62_BLOB)
    observed = loader.archive(repo, archive_path, REL, EVIDENCE, RECEIPT_BLOB, ZIP_SHA, MEMBERS)
    need(observed == receipt and all(not p.is_symlink() for p in prior.rglob("*")), "R5_original_archive_audit")
    return receipt_bytes


def parent(repo, r5fixed, native_root, out, r5zip):
    environment = dict(os.environ)
    current_boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    current_sha, current_runner = environment["GITHUB_SHA"], environment["RUNNER_NAME"]
    need(rev(repo, "HEAD") == current_sha and rev(repo, "HEAD^") == PARENT
         and rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and rev(r5fixed, "HEAD") == R5_CANDIDATE and rev(r5fixed, "HEAD^{tree}") == R5_TREE
         and rev(native_root, "HEAD") == MAIN and rev(native_root, "HEAD^{tree}") == TREE
         and rev(repo, "refs/remotes/origin/main") == OBSERVED_MAIN
         and rev(repo, OBSERVED_MAIN + "^{tree}") == OBSERVED_MAIN_TREE
         and current_sha != R5_CANDIDATE and current_boot != OLD_BOOT and current_runner != OLD_RUNNER,
         "current_and_saved_roots")
    for name, expected in dict(SOURCE_PINS, **{R5_MAIN: R5_MAIN_BLOB, R5_PARENT: R5_PARENT_BLOB, R9: R9_BLOB}).items():
        need(rev(r5fixed, "HEAD:" + D + name) == expected
             and blob(exact_file(r5fixed / D / name)) == expected, "R5_source_git_binding:" + name)
    main_blob = blob(exact_file(repo / D / R6_MAIN))
    need(rev(repo, "HEAD:" + D + R6_MAIN) == main_blob
         and HERE == repo / D / HERE.name and rev(repo, "HEAD:" + D + HERE.name) == blob(exact_file(HERE)),
         "current_committed_sources")
    r9 = fixed(r5fixed / D, R9, R9_BLOB)
    r9.candidate_check(native_root)
    r9.fixture_check(native_root, out / "reexecution")
    receipt_bytes = archive(repo, native_root, r5zip)
    prior = repo / REL
    result = failure_audit(prior, receipt_bytes, r5fixed / D)
    need(dict(os.environ) == environment and Path("/proc/sys/kernel/random/boot_id").read_text().strip() == current_boot,
         "current_environment_unchanged")
    put(out / PROFILE, exact_file(prior / PROFILE))
    put(out / "r66-r17-r6-prior-failure-audit.json", result)
    report = dict(schema="r66-r17-r6-parent-audit-v1", R5_failure_reaudited=True,
        all_R5_artifact_bytes_checked=True, artifact_members=MEMBERS, archive_sha256=ZIP_SHA,
        evidence_commit=EVIDENCE, evidence_subtree=SUBTREE, receipt_blob=RECEIPT_BLOB,
        source_pins=SOURCE_PINS, historical_parent_source_blob=R5_PARENT_BLOB,
        historical_target_GITHUB_SHA=R5_CANDIDATE, historical_target_tree=R5_TREE,
        verification_head=current_sha, current_boot=current_boot, current_runner=current_runner,
        fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        live_source_blob=main_blob, parent_source_blob=blob(exact_file(HERE)),
        prior_failure_audit_sha256=h((out / "r66-r17-r6-prior-failure-audit.json").read_bytes()),
        restored_profile=dict(path=PROFILE, sha256=PROFILE_SHA, historical_scope_only=True),
        earlier_current_preflights_required=True, earlier_historical_parent_reexecuted=False,
        historical_GITHUB_SHA_substituted=False, historical_and_current_clocks_compared=False,
        current_environment_unchanged=True, new_native_oracle_executed=False,
        fresh_admission_required=True, margin_or_resource_limits_relaxed=False, **FLAGS)
    put(out / "r66-r17-r6-parent-audit.json", report)
    return report


def selftest(prior, receipt_path, archive_path):
    """Actual R5 saved bytes plus negative metadata tests; no Native rerun."""
    before = dict(os.environ)
    receipt_bytes = exact_file(receipt_path)
    receipt = receipt_from_bytes(receipt_bytes)
    need(len(exact_file(archive_path)) == ZIP_BYTES and h(archive_path.read_bytes()) == ZIP_SHA,
         "selftest_actual_archive")
    with zipfile.ZipFile(archive_path) as saved:
        names = [row.filename for row in saved.infolist() if not row.is_dir()]
        need(len(names) == len(set(names)) == MEMBERS and set(names) == set(receipt["files"])
             and saved.testzip() is None, "selftest_archive_domain")
        for name in names:
            data = saved.read(name)
            need(h(data) == receipt["files"][name] and data == exact_file(prior / name), "selftest_member:" + name)
    result = failure_audit(prior, receipt_bytes)
    auditor = fixed(HERE.parent, CYCLE, SOURCE_PINS[CYCLE])
    actual = json.loads(exact_file(prior / "r65-cycle-normal.json"))
    mutations = {
        "foreign_boot": lambda c: c.update(boot="different-observed-boot"),
        "relaxed_CPU_limit": lambda c: c["limits"].update(cpu_usec=181000000),
        "relaxed_wall_limit": lambda c: c["limits"].update(wall_ns=241000000000),
        "CPU_accounting_change": lambda c: c.update(total_cpu_usec=c["total_cpu_usec"] + 1),
        "missing_kill": lambda c: c.update(kill_issued=False),
        "undrained": lambda c: c.update(drained=False),
        "changed_terminal": lambda c: c.update(exit_code=0),
        "authority_promotion": lambda c: c.update(authority=True),
        "elapsed_clock_mismatch": lambda c: c.update(elapsed_ns=c["elapsed_ns"] + 1),
    }
    rejected = []
    for name, mutate in mutations.items():
        candidate = copy.deepcopy(actual)
        mutate(candidate)
        try:
            inspect_failure(auditor, candidate, "candidate", "normal", 1)
        except (ValueError, KeyError, TypeError):
            rejected.append(name)
        else:
            need(False, "negative_case_accepted:" + name)
    try:
        receipt_from_bytes(receipt_bytes + b" ")
    except ValueError:
        rejected.append("receipt_byte_change")
    else:
        need(False, "changed_receipt_accepted")
    need(dict(os.environ) == before, "selftest_environment_unchanged")
    return dict(schema="r66-r17-r6-parent-selftest-v1", status="PASS", mode="optimized" if sys.flags.optimize else "normal",
        actual_R5_members_verified=MEMBERS, archive_sha256=ZIP_SHA, receipt_blob=RECEIPT_BLOB,
        actual_four_failures_rederived=True, actual_parse_NO_CHANGE_rederived=True,
        actual_local_child_heldout_rederived=True, negative_cases_rejected=rejected,
        saved_boot_used=OLD_BOOT, current_environment_unchanged=True,
        pure_failure_audit_sha256=h(raw(result)), git_archive_binding_executed_here=False,
        native_execution_performed=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) > 1, "command_required")
    if sys.argv[1] == "parent":
        need(len(sys.argv) == 7, "parent_arguments")
        parent(*(Path(value).resolve() for value in sys.argv[2:]))
    elif sys.argv[1] == "selftest":
        need(len(sys.argv) == 5, "selftest_arguments")
        sys.stdout.buffer.write(raw(selftest(*(Path(value).resolve() for value in sys.argv[2:]))))
    else:
        need(False, "unknown_command")
