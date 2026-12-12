"""R66 R17 R7: exact retained failures and a separately bound current main.

R5 remains an actual CPU-censored failure. R6 stopped before its Native trials;
its absent cycle and function-cost observations remain NO_DATA. Historical
parent() entry points are never called, and no environment or clock is spoofed.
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
PARENT = "0e404878f3109b4baaac88cc835f4e6c91c89f75"
PARENT_TREE = "1e7976db35c52c1f8207f0115e98fc4b0fea8605"
MAIN = "78697db8eae1471c7291e5d3c8d204175c529a73"
TREE = "f2d111b66287503712e4722eb736583a3f1213d7"
OBSERVED_MAIN = "6ba7288aae9eec6727efaa905d28cbab7125fe8a"
OBSERVED_MAIN_TREE = "f0baa0e62b510d38c47a91c415c259fd613aab38"
OLD_MAIN = "0f1bc92f4460aec84d1265eb9a298633069d36a9"
OLD_MAIN_TREE = "d1f9303f564da69af3b3d9681952a47230fe4779"
R6_CANDIDATE = "4babc2a089628f7d981329090b6ee9c2cadab445"
R6_TREE = "28e3227256f44f887249d6941167595c13cf33ab"
R6_PARENT = "r66_r17_r6_parent.py"
R6_PARENT_BLOB = "440aa7c6a9b0a03c6bad24361e33dc3ff683f9b8"
R6_MAIN = "r66_r17_r6_native_child_restoration.py"
R6_MAIN_BLOB = "3d522460841c54e8b7ae68dc0218b79f99f5065c"
R7_MAIN = "r66_r17_r7_native_child_restoration.py"
R6_WORKFLOW = ".github/workflows/central-core-native-r66-r17-r6-native-cost-observation.yml"
R6_WORKFLOW_BLOB = "cba653f4268d04f4a75771b13ac8199823796b26"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r6-native-cost-observation-49002350942-1/"
SUBTREE = "b798acdfcadcc8dea83c1e7cc03f903b1034ab44"
RECEIPT_BLOB = "c21e70ccce06d1d3719eee8b258226f560b38e4d"
RECEIPT_SHA = "fc1048108df9d53a59b9e492ae8341885adf8307f0ff4e3c626e13d50a89e26d"
ZIP_SHA = "9db3a296dfe056c3653c78d332116db946ce61d67c59307c620ee11652794f9b"
ZIP_BYTES, MEMBERS, ARTIFACT = 2669055, 235, 16628579516
OLD_BOOT = "99bdddef-7256-49ef-b8c3-9f97f908ccb2"
OLD_RUNNER = "GitHub Actions 1000449261"
R5_AUDIT_SHA = "642bbb730fdb56b2b98d15d5ddeaee9f92b7197945227b9a1d58f23e87f25e02"
OBSERVERS = {
    "r66_r17_r6_native_cost_observer.py": "202762dc3d1fa631422ada8c67b22dbbc55b0573",
    "r66_r17_r6_wrapper_cost_observer.py": "c02bc6922d7f239222a530db69f79b89da12a563",
    "r66_r17_r6_parent_cost_checkpoints.py": "73f68be98be07d60aae416100ccd74b2646b5c5d",
}
ADDITIONS = {
    "formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean": "972d8fb9dce5e53b85ab293ad2bfef8a5e0318cc",
    "formal/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.lean": "2cdb1c975919eca35df1d7a5cb74a96a6f5d1b45",
}
COMMON_TREES = {
    "runtime": "4abfa196829d7a6788bb80690e3f9eec07426c92",
    "research": "20a5ffce9df5079cd5ae844b19be911448657368",
    "scripts": "f9ff020545c257350ed96c6d96f8d2657a14e7e2",
    ".github": "872092053447f46e2a862551ccddb4a171342acb",
}
FLAGS = dict(authority=False, execution_permission=False, production_activation=False,
    current_main_certified=False, independent_runner_certified=False,
    candidate_certified=False, full_original_native_oracle_completed=False,
    performance_certified=False, current_native_execution_eligibility="HOLD")
KW = dict(sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def need(ok, reason):
    if not ok:
        raise ValueError("r66r17r7_parent:" + reason)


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
    spec = importlib.util.spec_from_file_location("r17r7_parent_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def retained(source_dir=None):
    return fixed(HERE.parent if source_dir is None else source_dir, R6_PARENT, R6_PARENT_BLOB)


def inspect_receipt(receipt):
    need(receipt["status"] == "R66_R17_R6_NOT_COMPLETED"
         and receipt["tested_head"] == R6_CANDIDATE
         and str(receipt["run_id"]) == "49002350942" and str(receipt["attempt"]) == "1"
         and receipt["runner"] == OLD_RUNNER and receipt["r17_revision"] == 6
         and receipt["fixed_execution_root"] == MAIN
         and receipt["observed_main_at_publication"] == OBSERVED_MAIN
         and receipt["observed_main_lease_matches"] is False
         and receipt["current_base_matches"] is False
         and receipt["verification_step_outcome"] == "skipped"
         and receipt["current_native_execution_eligibility"] == "HOLD"
         and all(receipt[key] is False for key in (
             "authority", "execution_permission", "production_activation",
             "canonical_scoped_live_reexecution_certified", "canonical_scoped_qualification_observed",
             "current_main_certified", "independent_runner_certified"))
         and "boot" not in receipt and "fixed_execution_tree" not in receipt
         and len(receipt["files"]) == MEMBERS, "R6_unstarted_receipt_not_promoted")
    return receipt


def receipt_from_bytes(data):
    need(h(data) == RECEIPT_SHA and blob(data) == RECEIPT_BLOB, "exact_R6_receipt")
    return inspect_receipt(json.loads(data))


def inspect_parent(row, old):
    need(row["verification_head"] == R6_CANDIDATE
         and row["current_boot"] == OLD_BOOT and row["current_runner"] == OLD_RUNNER
         and row["observed_main"] == OLD_MAIN and row["observed_main_tree"] == OLD_MAIN_TREE
         and row["fixed_execution_root"] == MAIN and row["fixed_execution_tree"] == TREE
         and row["live_source_blob"] == R6_MAIN_BLOB and row["parent_source_blob"] == R6_PARENT_BLOB
         and row["source_pins"] == old.SOURCE_PINS
         and row["prior_failure_audit_sha256"] == R5_AUDIT_SHA
         and row["historical_target_GITHUB_SHA"] == old.R5_CANDIDATE
         and row["historical_target_tree"] == old.R5_TREE
         and row["all_R5_artifact_bytes_checked"] is row["R5_failure_reaudited"] is True
         and row["artifact_members"] == old.MEMBERS and row["archive_sha256"] == old.ZIP_SHA
         and row["evidence_commit"] == old.EVIDENCE and row["evidence_subtree"] == old.SUBTREE
         and row["receipt_blob"] == old.RECEIPT_BLOB
         and row["historical_GITHUB_SHA_substituted"] is False
         and row["historical_and_current_clocks_compared"] is False
         and row["earlier_historical_parent_reexecuted"] is False
         and row["new_native_oracle_executed"] is False
         and row["current_environment_unchanged"] is True
         and row["margin_or_resource_limits_relaxed"] is False
         and all(row[key] == value for key, value in FLAGS.items()), "saved_R6_parent_context")


def inspect_unstarted(names):
    names = set(names)
    absent = []
    for prefix in ("", "r17-control-evidence/"):
        for name in ("r65-cycle-normal.json", "r65-cycle-optimized.json", "r66-r17-result.json",
                     "r66-r17-r4-trial-outcomes.json", "r66-r17-r6-cost-audit.json"):
            absent.append(prefix + name)
    need(not names.intersection(absent), "R6_actual_cycle_or_result_would_not_be_unstarted")
    forbidden = ("r66-r17-r4-before-", "r66-r17-r4-cycle-", "r66-r17-r4-after-",
                 "r66-r17-r6-parent-cost-", "r66-r17-child-normal-", "r66-r17-child-optimized-")
    need(not any(Path(name).name.startswith(forbidden) for name in names), "R6_actual_trial_prefix_would_not_be_unstarted")
    return absent


def failure_audit(prior, receipt_bytes, source_dir=None):
    """Pure historical R6 audit; its saved boot is never made the live boot."""
    source_dir = HERE.parent if source_dir is None else source_dir
    before = dict(os.environ)
    old = retained(source_dir)
    receipt = receipt_from_bytes(receipt_bytes)
    absent = inspect_unstarted(receipt["files"])
    checked = {}

    def get(name):
        data = exact_file(prior / name)
        need(name in receipt["files"] and h(data) == receipt["files"][name], "saved_R6_document:" + name)
        checked[name] = h(data)
        value = json.loads(data)
        need(type(value) is dict, "saved_R6_object:" + name)
        return value

    historical = get("r66-r17-r6-parent-audit.json")
    inspect_parent(historical, old)
    r5_saved = get("r66-r17-r6-prior-failure-audit.json")
    need(checked["r66-r17-r6-prior-failure-audit.json"] == R5_AUDIT_SHA
         and r5_saved["saved_status"] == "R66_R17_R5_CANDIDATE_NATIVE_FAILURE"
         and r5_saved["historical_boot"] == old.OLD_BOOT
         and r5_saved["failure_preserved"] is True, "R5_failure_retained_inside_R6")
    profile = exact_file(prior / old.PROFILE)
    need(h(profile) == receipt["files"][old.PROFILE] == old.PROFILE_SHA,
         "same_stable_R3_profile")
    parse_auditor = old.fixed(source_dir, old.PARSE, old.SOURCE_PINS[old.PARSE])
    parse = parse_auditor.audit_saved(prior, expected_boot=OLD_BOOT, expected_runner=OLD_RUNNER)
    admission = get("r66-r17-r5-parse-choice-admission.json")
    need(parse["status"] == "ADMITTED_FOR_BOUNDED_LIVE_TRIAL"
         and parse["selected"] == admission["selected"] == "capacity16_min4096"
         and admission["selected_config"] == dict(max_entries=16, min_input_bytes=4096)
         and admission["original_plan_sha256"] == parse["original_plan_sha256"]
         and admission["status"] == "PARSE_CANDIDATE_RETAINED"
         and admission["boot"] == OLD_BOOT and admission["runner"] == OLD_RUNNER
         and admission["parse_enabled_for_future_trial"] is True
         and admission["margin_relaxed"] is admission["original_plan_modified"] is False
         and admission["full_original_native_oracle_completed"] is False,
         "R6_local_parse_not_actual_cycle")
    frozen, plan = get("r66-r17-child-frozen.json"), get("r66-r17-child-live-plan.json")
    need(plan["frozen_sha256"] == checked["r66-r17-child-frozen.json"]
         and plan["status"] == "ADMITTED_FOR_BOUNDED_NATIVE_TRIAL"
         and frozen["selected"] == plan["selected"] == "child_4mib_32entries"
         and frozen["selected_config"] == plan["selected_config"] == old.CHILD_CONFIG
         and frozen["boot"] == plan["boot"] == OLD_BOOT
         and frozen["runner"] == plan["runner"] == OLD_RUNNER
         and plan["root"] == MAIN and plan["tree"] == TREE
         and plan["profile_binding_sha256"] == old.PROFILE_SHA
         and plan["local_boundary_gain_only"] is True
         and plan["joint_native_speedup_certified"] is False
         and plan["whole_cycle_comparison_performed"] is False
         and plan["workload"]["synthetic_workload_schedule"] is True
         and plan["workload"]["actual_chronological_trace"] is False
         and plan["workload"]["substitute_fixture"] is False,
         "R6_local_child_not_actual_cycle")
    comparisons = {}
    for mode in ("normal", "optimized"):
        held_name = "r66-r17-heldout-" + mode + ".json"
        held = get(held_name)
        need(plan["heldout_receipts"][mode] == checked[held_name]
             and held["frozen_sha256"] == plan["frozen_sha256"]
             and held["boot"] == OLD_BOOT and held["runner"] == OLD_RUNNER
             and held["events"] == 279 and held["heldout_warmed_before_freeze"] is False
             and set(held["train_keys"]).isdisjoint(held["heldout_keys"]), "R6_heldout_scope")
        for order in ("observed", "reversed"):
            measured = held["observations"][order]
            need(set(measured) == {"original", "child_4mib_32entries"}, "R6_heldout_domain")
            medians = {}
            for policy, row in measured.items():
                times = [sample["cpu_ns"] for sample in row["trials"]]
                need(len(times) == 5 and all(type(t) is int and t > 0 for t in times)
                     and all(sample["exact_results"] == 279 for sample in row["trials"])
                     and row["median_cpu_ns"] == sorted(times)[2], "R6_actual_heldout_median")
                medians[policy] = sorted(times)[2]
            baseline, candidate = medians["original"], medians["child_4mib_32entries"]
            comparisons[mode + "-" + order] = dict(original_cpu_ns=baseline,
                candidate_cpu_ns=candidate, retained_with_margin=candidate * 100 <= baseline * 95)
    need(comparisons == plan["comparisons"] and all(x["retained_with_margin"] for x in comparisons.values()),
         "R6_local_heldout_rederived")
    budget = plan["budget"]
    need(sum(budget[k] for k in ("child_bytes", "parse_bytes", "restore_bytes", "shared_bytes")) == 67108864
         and sum(budget[k] for k in ("child_entries", "parse_entries", "restore_entries", "shared_entries")) == 512
         and budget["child_bytes"] == 4194304 and budget["child_entries"] == 32
         and budget["parse_bytes"] == 8388608 and budget["parse_entries"] == 16, "R6_common_resource_budget")
    for trial, prefix in (("candidate", ""), ("control", "r17-control-evidence/")):
        marker = get(prefix + "r66-r17-trial.json")
        need(marker["trial"] == trial and marker["boot"] == OLD_BOOT
             and marker["source_root"] == MAIN and marker["source_tree"] == TREE
             and marker["plan_sha256"] == checked["r66-r17-child-live-plan.json"]
             and marker["authority"] is marker["execution_permission"] is False,
             "R6_prepared_namespace_only")
    need(dict(os.environ) == before, "saved_audit_environment_unchanged")
    return dict(schema="r66-r17-r7-R6-prior-failure-audit-v1", saved_status=receipt["status"],
        classification="NO_DATA_NOT_STARTED", historical_run_id=49002350942,
        historical_target=R6_CANDIDATE, historical_boot_from_parent=OLD_BOOT, historical_runner=OLD_RUNNER,
        receipt_absent_fields=["boot", "fixed_execution_tree"], receipt_context_fabricated=False,
        historical_parent_main=OLD_MAIN, historical_parent_main_tree=OLD_MAIN_TREE,
        historical_parent_main_observation_scope="checkout remote-tracking ref, not fresh live-trial observation",
        historical_publication_main=receipt["observed_main_at_publication"],
        historical_publication_lease_matches=False, main_lease_obstruction_preserved=True,
        verification_step_outcome="skipped", actual_native_CPU_failure=False,
        actual_native_cycles="NO_DATA_NOT_STARTED", actual_function_cost_observations="NO_DATA",
        actual_cycle_and_prefix_files_absent=absent, local_child_configuration=old.CHILD_CONFIG,
        local_child_heldout=comparisons, local_parse_admission=admission,
        local_parse_raw_audit=parse, local_selection_is_full_native_certification=False,
        shared_budget=budget, profile_sha256=old.PROFILE_SHA, R5_saved_failure_audit_sha256=R5_AUDIT_SHA,
        artifact_id=ARTIFACT, archive_sha256=ZIP_SHA, artifact_bytes=ZIP_BYTES,
        artifact_members=MEMBERS, receipt_blob=RECEIPT_BLOB, receipt_sha256=RECEIPT_SHA,
        evidence_commit=PARENT, evidence_subtree=SUBTREE, saved_documents=checked,
        historical_parent_reexecuted=False, historical_GITHUB_SHA_substituted=False,
        historical_and_current_clocks_compared=False, current_environment_unchanged=True,
        original_resource_limits_relaxed=False, **FLAGS)


def archive(repo, native_root, archive_path, old):
    archive_bytes = exact_file(archive_path)
    need(len(archive_bytes) == ZIP_BYTES and h(archive_bytes) == ZIP_SHA, "exact_R6_archive")
    prior = repo / REL
    receipt_bytes = exact_file(prior / "receipt.json")
    receipt = receipt_from_bytes(receipt_bytes)
    for ref in (PARENT, "HEAD"):
        need(rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE, "R6_subtree_retained:" + ref)
    rows = subprocess.check_output(["git", "-C", str(repo), "ls-tree", "-rz", PARENT + ":" + REL.rstrip("/")])
    entries = {}
    for row in rows.split(b"\0"):
        if row:
            metadata, name = row.split(b"\t", 1)
            mode, kind, oid = metadata.decode().split()
            need(mode == "100644" and kind == "blob" and name.decode() not in entries, "R6_regular_git_domain")
            entries[name.decode()] = oid
    need(set(entries) == set(receipt["files"]) | {"receipt.json"}
         and len(entries) == MEMBERS + 1 and entries["receipt.json"] == RECEIPT_BLOB,
         "R6_Git_receipt_domain")
    need(all(not p.is_symlink() for p in prior.rglob("*"))
         and {p.relative_to(prior).as_posix() for p in prior.rglob("*") if p.is_file()} == set(entries),
         "R6_checkout_exact_domain")
    loader = old.fixed(native_root / D, old.R62, old.R62_BLOB)
    observed = loader.archive(repo, archive_path, REL, PARENT, RECEIPT_BLOB, ZIP_SHA, MEMBERS)
    need(observed == receipt, "R6_original_R62_archive_audit")
    for name, oid in entries.items():
        need(blob(exact_file(prior / name)) == oid, "R6_actual_Git_blob:" + name)
    return receipt_bytes


def main_compatibility(repo):
    rows = subprocess.check_output(["git", "-C", str(repo), "diff", "--name-status", "--no-renames", MAIN, OBSERVED_MAIN]).decode().splitlines()
    need(sorted(rows) == sorted("A\t" + name for name in ADDITIONS), "fixed_root_to_current_main_exact_additions")
    previous = subprocess.check_output(["git", "-C", str(repo), "diff", "--name-status", "--no-renames", OLD_MAIN, OBSERVED_MAIN]).decode().splitlines()
    new_name = "formal/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.lean"
    need(previous == ["A\t" + new_name], "previous_main_to_current_main_exact_addition")
    for name, expected in ADDITIONS.items():
        need(rev(repo, OBSERVED_MAIN + ":" + name) == expected, "current_formal_addition_blob")
    for name, expected in COMMON_TREES.items():
        need(rev(repo, MAIN + ":" + name) == rev(repo, OLD_MAIN + ":" + name)
             == rev(repo, OBSERVED_MAIN + ":" + name) == expected, "unchanged_Native_source_subtree:" + name)
    return dict(fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        previous_main=OLD_MAIN, previous_main_tree=OLD_MAIN_TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        exact_added_formal_blobs=ADDITIONS, unchanged_subtrees=COMMON_TREES,
        Native_source_compatibility_verified=True, current_Native_qualification_constructed=False,
        same_source_is_same_root=False, original_resource_limits_relaxed=False)


def parent(repo, r5fixed, r6fixed, native_root, out, r5zip, r6zip):
    environment = dict(os.environ)
    current_boot = Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    current_sha, current_runner = environment["GITHUB_SHA"], environment["RUNNER_NAME"]
    old = retained(r6fixed / D)
    need(rev(repo, "HEAD") == current_sha and rev(repo, "HEAD^") == PARENT
         and rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and rev(r5fixed, "HEAD") == old.R5_CANDIDATE and rev(r5fixed, "HEAD^{tree}") == old.R5_TREE
         and rev(r6fixed, "HEAD") == R6_CANDIDATE and rev(r6fixed, "HEAD^{tree}") == R6_TREE
         and rev(native_root, "HEAD") == MAIN and rev(native_root, "HEAD^{tree}") == TREE
         and rev(repo, "refs/remotes/origin/main") == OBSERVED_MAIN
         and rev(repo, OBSERVED_MAIN + "^{tree}") == OBSERVED_MAIN_TREE
         and rev(repo, OLD_MAIN + "^{tree}") == OLD_MAIN_TREE
         and current_sha not in (old.R5_CANDIDATE, R6_CANDIDATE)
         and current_boot not in (old.OLD_BOOT, OLD_BOOT)
         and current_runner not in (old.OLD_RUNNER, OLD_RUNNER), "current_and_historical_roots")
    r5pins = dict(old.SOURCE_PINS, **{old.R5_MAIN: old.R5_MAIN_BLOB,
        old.R5_PARENT: old.R5_PARENT_BLOB, old.R9: old.R9_BLOB})
    for name, expected in r5pins.items():
        need(rev(r5fixed, "HEAD:" + D + name) == blob(exact_file(r5fixed / D / name)) == expected,
             "R5_fixed_source:" + name)
    r6pins = dict(old.SOURCE_PINS, **OBSERVERS, **{R6_PARENT: R6_PARENT_BLOB, R6_MAIN: R6_MAIN_BLOB})
    for name, expected in r6pins.items():
        need(rev(r6fixed, "HEAD:" + D + name) == blob(exact_file(r6fixed / D / name)) == expected,
             "R6_fixed_source:" + name)
    need(rev(r6fixed, "HEAD:" + R6_WORKFLOW) == blob(exact_file(r6fixed / R6_WORKFLOW)) == R6_WORKFLOW_BLOB,
         "R6_pretrial_guard_workflow")
    for name, expected in OBSERVERS.items():
        need(rev(repo, "HEAD:" + D + name) == blob(exact_file(repo / D / name)) == expected,
             "unchanged_current_cost_observer:" + name)
    main_blob = blob(exact_file(repo / D / R7_MAIN))
    need(rev(repo, "HEAD:" + D + R7_MAIN) == main_blob
         and HERE == repo / D / HERE.name
         and rev(repo, "HEAD:" + D + HERE.name) == blob(exact_file(HERE)), "current_committed_sources")
    compatibility = main_compatibility(repo)
    r9 = old.fixed(r5fixed / D, old.R9, old.R9_BLOB)
    r9.candidate_check(native_root)
    r9.fixture_check(native_root, out / "reexecution")
    r5receipt = old.archive(repo, native_root, r5zip)
    r5audit = old.failure_audit(repo / old.REL, r5receipt, r5fixed / D)
    need(h(old.raw(r5audit)) == R5_AUDIT_SHA, "R5_failure_rederived_unchanged")
    r6receipt = archive(repo, native_root, r6zip, old)
    r6audit = failure_audit(repo / REL, r6receipt, r6fixed / D)
    need(exact_file(repo / REL / "r66-r17-r6-prior-failure-audit.json") == old.raw(r5audit),
         "R6_retained_R5_failure_matches_fresh_byte_reaudit")
    profile = exact_file(repo / old.REL / old.PROFILE)
    need(profile == exact_file(repo / REL / old.PROFILE) and h(profile) == old.PROFILE_SHA,
         "stable_profile_same_actual_bytes")
    need(dict(os.environ) == environment
         and Path("/proc/sys/kernel/random/boot_id").read_text().strip() == current_boot,
         "current_environment_unchanged")
    put(out / old.PROFILE, profile)
    prior = dict(schema="r66-r17-r7-prior-failure-audit-v1", R5=r5audit, R6=r6audit,
        R5_actual_CPU_failures_preserved=True, R6_unstarted_scope_preserved=True,
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        current_environment_unchanged=True, **FLAGS)
    put(out / "r66-r17-r7-prior-failure-audit.json", prior)
    report = dict(schema="r66-r17-r7-parent-audit-v1", verification_head=current_sha,
        current_boot=current_boot, current_runner=current_runner,
        fixed_execution_root=MAIN, fixed_execution_tree=TREE,
        observed_main=OBSERVED_MAIN, observed_main_tree=OBSERVED_MAIN_TREE,
        historical_R5_target=old.R5_CANDIDATE, historical_R6_target=R6_CANDIDATE,
        historical_R5_boot=old.OLD_BOOT, historical_R6_boot=OLD_BOOT,
        all_R5_artifact_bytes_checked=True, R5_artifact_members=old.MEMBERS,
        all_R6_artifact_bytes_checked=True, R6_artifact_members=MEMBERS,
        R6_evidence_commit=PARENT, R6_evidence_subtree=SUBTREE, R6_receipt_blob=RECEIPT_BLOB,
        R6_archive_sha256=ZIP_SHA, reused_pure_auditor_blob=R6_PARENT_BLOB,
        pure_archive_auditor_blob=old.R62_BLOB, R5_source_pins=r5pins, R6_source_pins=r6pins,
        historical_guard_workflow_blob=R6_WORKFLOW_BLOB, unchanged_cost_observers=OBSERVERS,
        current_main_source_compatibility=compatibility, live_source_blob=main_blob,
        parent_source_blob=blob(exact_file(HERE)),
        prior_failure_audit_sha256=h((out / "r66-r17-r7-prior-failure-audit.json").read_bytes()),
        restored_profile=dict(path=old.PROFILE, sha256=old.PROFILE_SHA, historical_scope_only=True),
        historical_parent_called=False, historical_GITHUB_SHA_substituted=False,
        historical_and_current_clocks_compared=False, current_environment_unchanged=True,
        earlier_current_preflights_required=True, fresh_admission_required=True,
        new_native_oracle_executed=False, margin_or_resource_limits_relaxed=False, **FLAGS)
    put(out / "r66-r17-r7-parent-audit.json", report)
    return report


def selftest(prior, receipt_path, archive_path):
    before = dict(os.environ)
    old = retained()
    receipt_bytes = exact_file(receipt_path)
    receipt = receipt_from_bytes(receipt_bytes)
    archive_bytes = exact_file(archive_path)
    need(len(archive_bytes) == ZIP_BYTES and h(archive_bytes) == ZIP_SHA, "selftest_exact_R6_archive")
    with zipfile.ZipFile(archive_path) as saved:
        names = [row.filename for row in saved.infolist() if not row.is_dir()]
        need(len(names) == len(set(names)) == MEMBERS and set(names) == set(receipt["files"])
             and saved.testzip() is None, "selftest_R6_archive_domain")
        for name in names:
            data = saved.read(name)
            need(h(data) == receipt["files"][name] and data == exact_file(prior / name), "selftest_R6_member")
    result = failure_audit(prior, receipt_bytes)
    actual_parent = json.loads(exact_file(prior / "r66-r17-r6-parent-audit.json"))
    rejected = []

    def negative(name, function):
        try:
            function()
        except (ValueError, KeyError, TypeError):
            rejected.append(name)
        else:
            need(False, "negative_accepted:" + name)

    for key, value in (("status", "CPU_BUDGET"), ("observed_main_at_publication", OLD_MAIN),
                       ("observed_main_lease_matches", True), ("current_main_certified", True),
                       ("verification_step_outcome", "success"), ("boot", "fabricated-current-boot"),
                       ("fixed_execution_tree", TREE)):
        changed = copy.deepcopy(receipt)
        changed[key] = value
        negative("receipt_" + key, lambda changed=changed: inspect_receipt(changed))
    for key, value in (("current_boot", "different-current-boot"), ("current_runner", "different-current-runner"),
                       ("observed_main", OBSERVED_MAIN), ("fixed_execution_root", OBSERVED_MAIN),
                       ("new_native_oracle_executed", True), ("parent_source_blob", "0" * 40)):
        changed = copy.deepcopy(actual_parent)
        changed[key] = value
        negative("saved_parent_" + key, lambda changed=changed: inspect_parent(changed, old))
    for name in ("r65-cycle-normal.json", "r17-control-evidence/r65-cycle-optimized.json",
                 "r66-r17-r4-before-control-normal.json", "r66-r17-r6-parent-cost-normal-1.jsonl",
                 "r66-r17-child-normal-1.jsonl"):
        negative("unexpected_live_file:" + name,
            lambda name=name: inspect_unstarted(set(receipt["files"]) | {name}))
    negative("changed_receipt_bytes", lambda: receipt_from_bytes(receipt_bytes + b" "))
    need(dict(os.environ) == before, "selftest_environment_unchanged")
    return dict(schema="r66-r17-r7-parent-selftest-v1", status="PASS",
        mode="optimized" if sys.flags.optimize else "normal", actual_R6_members_verified=MEMBERS,
        archive_sha256=ZIP_SHA, receipt_blob=RECEIPT_BLOB, saved_boot_used=OLD_BOOT,
        actual_R6_state="NO_DATA_NOT_STARTED", actual_R6_CPU_failure=False,
        pure_failure_audit_sha256=h(raw(result)), negative_cases_rejected=rejected,
        current_environment_unchanged=True, historical_parent_called=False,
        historical_GITHUB_SHA_substituted=False, native_execution_performed=False,
        Git_archive_binding_executed_here=False, current_main_compatibility_executed_here=False, **FLAGS)


if __name__ == "__main__":
    need(len(sys.argv) > 1, "command_required")
    if sys.argv[1] == "parent":
        need(len(sys.argv) == 9, "parent_arguments")
        parent(*(Path(value).resolve() for value in sys.argv[2:]))
    elif sys.argv[1] == "selftest":
        need(len(sys.argv) == 5, "selftest_arguments")
        sys.stdout.buffer.write(raw(selftest(*(Path(value).resolve() for value in sys.argv[2:]))))
    else:
        need(False, "unknown_command")
