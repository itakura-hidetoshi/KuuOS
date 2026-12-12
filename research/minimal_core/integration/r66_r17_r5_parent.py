"""R17 R5: retain R4's pre-Native R15 rollback and all earlier failures.

The exact R4 parent runs in a separate process against its real fixed target;
only that process's GITHUB_SHA names that historical target. Current boot and
runner stay current. The R4 archive is audited separately and its heldout
medians are recomputed from saved samples. No Native cycle ran in R4, and its
unreached worker-binding defect is distinct from the observed R15 rollback.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve()
PARENT = "668046f29e18d8bf39c50eeaf49cf340547e22ff"
PARENT_TREE = "636abd0a86971d791679a8a40cc07680280a4407"
R4_AUDITOR = "r66_r17_r4_parent.py"
R4_AUDITOR_BLOB = "35a9ce7b7e2f4b00800cc261dbcf6d774305ad03"
R4_CANDIDATE = "0705d925d8923806c2e64f466981a234f1cd4cf3"
R4_CANDIDATE_TREE = "7ac0bfb487e046748782a7710660708d00dce5f0"
R3_CANDIDATE = "c312d93e6cec3b4fe25fa726c852fb2cdcb2ec5e"
R2_CANDIDATE = "c17d4c40e5cdbc42b5b14404a0672cc909915d4b"
R5_MAIN = "r66_r17_r5_native_child_restoration.py"
R5_MAIN_BLOB = "0cf44898cdafcadbb2dbd283384ea8f654a8a472"
REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-r4-native-child-restoration-48993327349-1/"
SUBTREE = "926d8943c18620808542f98abad81dc179728944"
RECEIPT = "2414e431ae9f50e767e88e469b9f439bd14c587b"
RECEIPT_SHA = "ecc33968a94ac8c04fe2438d7666474d2ca5b88330274f868dd7b10b49d09d77"
ZIP_SHA = "4e84d4bcb6faeaafa412244b6b4133fae20e98e17e613a050e424e91bbf07b68"
ZIP_BYTES = 967862
MEMBERS = 80
BOOT = "efd16a2e-26ce-4f63-8dd7-46b140e9c749"
RUNNER = "GitHub Actions 1000449235"
DOCUMENT_SHA = {
    "r66-r15-frozen.json": "78edb142459b4a2e030dfe9534fb4f3b9ab172b13c16f635ae4e72d18939f1ca",
    "r66-r15-live-plan.json": "d65e9d81cb7a9ed249d5ecf879a8047fc268466ad724feb85b4f8921846b103e",
    "r66-r15-train-normal.json": "55a3dc114c895f0922d4974dfa0950677990478e1b5cf7ed91f54fe991617a21",
    "r66-r15-train-optimized.json": "8f6b4a6aa3714561fcc400e2757d25f305035eed0d2f5e1cb53b60b897dc50aa",
    "r66-r15-heldout-normal.json": "41be498442054f713ba789e4ebd379f41e14c0d6bb740ffd741cb3151f1386c6",
    "r66-r15-heldout-optimized.json": "e8fb0322e14c5cb6ebfb97d89478c97a06ebfb806ace7db7ab381113644b82f3",
    "r66-r17-summary.json": "d76bb22311a084ded9b33a481e2a5abc3cf5cb54cc211fc7970eeae5fa0df233",
}
EXPECTED_MEDIANS = {
    "normal-observed": (11947000, 10910956, 10844453),
    "normal-reversed": (11663053, 10915081, 11093167),
    "optimized-observed": (11615744, 10935162, 10858666),
    "optimized-reversed": (11613433, 11096021, 11057793),
}


def need(value, reason):
    if not value:
        raise ValueError("r66r17r5_parent:" + reason)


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
    spec = importlib.util.spec_from_file_location("r17r5_parent_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def failure_audit(retained, prior):
    """Pure saved-byte arithmetic; no historical/current clock substitution."""
    p = retained.r15_at()
    documents = {}
    for name, expected in DOCUMENT_SHA.items():
        path = prior / name
        need(path.is_file() and not path.is_symlink() and h(path.read_bytes()) == expected,
             "exact_R4_document:" + name)
        documents[name] = retained.read(path)
    frozen, plan = (documents[name] for name in ("r66-r15-frozen.json", "r66-r15-live-plan.json"))
    chosen, configuration = "capacity16_min4096", dict(max_entries=16, min_input_bytes=4096)
    need(frozen["boot"] == plan["boot"] == BOOT and frozen["runner"] == plan["runner"] == RUNNER
         and frozen["status"] == "PROVISIONAL" and frozen["selected"] == chosen
         and frozen["selected_config"] == configuration and frozen["rollback_performed"] is False
         and plan["provisional"] == chosen and plan["provisional_config"] == configuration
         and plan["status"] == "ROLLED_BACK" and plan["selected"] is plan["selected_config"] is None
         and plan["budget"] is None and plan["rollback_performed"] is True
         and plan["frozen_sha256"] == DOCUMENT_SHA["r66-r15-frozen.json"]
         and plan["original_margin_percent"] == frozen["original_margin_percent"] == 5
         and plan["configuration_matrix"] == frozen["configuration_matrix"] == p._r15_matrix()
         and plan["resource_contract"] == frozen["resource_contract"] == p._R15_RESOURCE_CONTRACT
         and plan["parse_sources"] == frozen["parse_sources"] == p.PARSE_SOURCES
         and chosen in p._R15_SELECTABLE and plan["selected"] not in p._R15_SELECTABLE,
         "actual_R15_rollback_not_native_failure")
    comparisons, controls, medians, samples = {}, {}, {}, {}
    for mode in ("normal", "optimized"):
        train_name, held_name = "r66-r15-train-" + mode + ".json", "r66-r15-heldout-" + mode + ".json"
        train, held = documents[train_name], documents[held_name]
        need(frozen["training_receipts"][mode] == DOCUMENT_SHA[train_name]
             and plan["heldout_receipts"][mode] == DOCUMENT_SHA[held_name]
             and held["frozen_plan_sha256"] == DOCUMENT_SHA["r66-r15-frozen.json"]
             and train["boot"] == held["boot"] == BOOT
             and train["runner"] == held["runner"] == RUNNER
             and train["mode"] == held["mode"] == mode
             and train["phase"] == "train" and held["phase"] == "heldout"
             and train["root"] == held["root"] == retained.MAIN
             and train["tree"] == held["tree"] == retained.TREE
             and train["training_pin"] == held["training_pin"]
             and train["trace"]["trace_sha256"] == held["trace"]["trace_sha256"]
             and train["selected_sites"] == held["selected_sites"] == frozen["accepted_sites"]
             and held["parse_sources"] == p.PARSE_SOURCES
             and held["original_margin_percent"] == 5
             and held["observed_events"] == held["candidate_observed_events"] == held["heldout_events"] == 701
             and held["heldout_event_split_only"] is True
             and held["heldout_input_disjoint"] is held["full_live_workload_observed"] is False
             and set(held["observations"]) == {"observed", "reversed"}, "saved_heldout_binding:" + mode)
        for order, measured in held["observations"].items():
            coordinate = mode + "-" + order
            need(set(measured) == {"original", "capacity64_min4096", chosen}, "saved_policy_domain")
            medians[coordinate], samples[coordinate] = {}, {}
            for name, row in measured.items():
                trials = row["trials"]
                need(len(trials) == 5 and all(type(t["cpu_ns"]) is int and t["cpu_ns"] > 0
                     and t["exact_results"] == t["mutable_outputs_checked"] == 701
                     and t["timing_batches"] > 0 and t["untrained_site_bypasses"] == 0 for t in trials),
                     "five_actual_heldout_samples:" + coordinate + ":" + name)
                values = [t["cpu_ns"] for t in trials]
                median = sorted(values)[2]
                need(row["median_cpu_ns"] == median, "saved_median_rederived")
                expected_config = None if name == "original" else dict(
                    max_entries=16 if name == chosen else 64, min_input_bytes=4096)
                need(row["configuration"] == expected_config and row["selectable"] is (name == chosen),
                     "saved_configuration")
                for trial in trials:
                    stats = trial["stats"]
                    if expected_config is None:
                        need(stats is None, "original_policy_uncached")
                    else:
                        need(stats["calls"] == 701 == stats["hits"] + stats["misses"] + stats["bypasses"]
                             and stats["failures"] == stats["guard_bypasses"] == stats["unknown_site_calls"] == 0
                             and stats["entries"] <= stats["max_entries"] == expected_config["max_entries"]
                             and stats["min_input_bytes"] == 4096 and stats["cap_bytes"] == 8388608
                             and stats["peak_accounted_cache_bytes"] <= stats["cap_bytes"]
                             and stats["exact_immutable_input"] is stats["fresh_mutable_output"]
                             is stats["type_distinct_keys"] is stats["default_json_only"] is True
                             and stats["external_pickle_loaded"] is stats["failed_parse_results_cached"]
                             is stats["qualification_results_cached"] is False, "heldout_semantics_and_bounds")
                medians[coordinate][name], samples[coordinate][name] = median, values
            original, candidate, control = (medians[coordinate][name]
                for name in ("original", chosen, "capacity64_min4096"))
            need((original, candidate, control) == EXPECTED_MEDIANS[coordinate], "fixed_R4_medians")
            comparisons[coordinate] = dict(original_cpu_ns=original, candidate_cpu_ns=candidate,
                                            retained_with_margin=candidate * 100 <= original * 95)
            controls[coordinate] = dict(original_cpu_ns=original, capacity64_min4096_cpu_ns=control)
    failed = sorted(name for name, row in comparisons.items() if not row["retained_with_margin"])
    need(comparisons == plan["comparisons"] and controls == plan["control_comparisons"]
         and failed == ["optimized-reversed"], "four_context_rollback_rederived")
    summary = documents["r66-r17-summary.json"]
    need(summary["result_present"] is summary["control_evidence_saved"]
         is summary["qualification_certified"] is False
         and summary["missing_results_retained"] is True, "native_unreached_summary")
    absent = ("r17-control-evidence", "r66-r17-result.json", "r66-r17-child-frozen.json",
        "r66-r17-child-live-plan.json", "r66-r17-train-normal.json", "r66-r17-train-optimized.json",
        "r66-r17-r4-trial-outcomes.json", "r65-cycle-normal.json", "r65-cycle-optimized.json")
    need(all(not (prior / name).exists() for name in absent)
         and not list(prior.glob("reexecution/replay/**/r66-r17-parent-*.json"))
         and not list(prior.glob("reexecution/replay/**/r66-r17-child-*.jsonl")),
         "no_R17_native_or_child_experiment_artifacts")
    return dict(schema="r66-r17-r5-prior-failure-audit-v1", run_id=48993327349,
        artifact_id=16624209974, artifact_bytes=ZIP_BYTES, artifact_members=MEMBERS,
        archive_sha256=ZIP_SHA, evidence_commit=PARENT, evidence_subtree=SUBTREE,
        receipt_blob=RECEIPT, receipt_sha256=RECEIPT_SHA, exact_git_bytes=True,
        historical_boot=BOOT, historical_runner=RUNNER, failure_preserved=True,
        failure_stage="R15_admission_before_R17_child_experiment", original_error="r15_live_selected",
        frozen_parse_candidate=chosen, frozen_parse_configuration=configuration,
        saved_parse_status="ROLLED_BACK", failed_contexts=failed, original_margin_percent=5,
        samples=samples, rederived_medians=medians, rederived_comparisons=comparisons,
        rederived_control_comparisons=controls, exact_saved_documents=DOCUMENT_SHA,
        median_rule="third_order_statistic_of_five_actual_samples",
        event_split_only=True, input_disjoint=False, whole_native_workload_observed=False,
        R17_child_experiment_executed=False, native_trial_executed=False,
        original_full_native_oracle_executed=False, current_main_qualification_constructed=False,
        latent_worker_exception_predicate_reached=False,
        latent_worker_exception_repair_is_separate_from_observed_failure=True,
        historical_and_current_clocks_compared=False, historical_context_mutated=False,
        margin_or_resource_limits_relaxed=False, missing_artifacts_preserved=list(absent), **retained.FLAGS)


def historical_parent(retained, r, r4fixed, r3fixed, r2fixed, root, out,
                      r16zip, r1zip, r2zip, r3zip):
    """Run the exact R4 auditor under its explicit saved-candidate target."""
    source_path = source(R4_AUDITOR, R4_AUDITOR_BLOB)
    actual_head = r.rev(r4fixed, "HEAD")
    need(actual_head == R4_CANDIDATE and r.rev(r4fixed, "HEAD^{tree}") == R4_CANDIDATE_TREE,
         "historical_candidate_exact_root")
    current_env, current_boot = dict(os.environ), retained.boot()
    outer_sha, runner = current_env["GITHUB_SHA"], current_env["RUNNER_NAME"]
    need(outer_sha != actual_head, "historical_target_distinct_from_current_candidate")
    child_env = dict(current_env)
    child_env["GITHUB_SHA"] = actual_head
    stdout_path, stderr_path = (out / ("r66-r17-r5-historical-parent-" + name + ".log")
                                for name in ("stdout", "stderr"))
    argv = [sys.executable, "-I", "-B", str(source_path), "parent"] + [str(path) for path in
            (r4fixed, r3fixed, r2fixed, root, out, r16zip, r1zip, r2zip, r3zip)]
    with stdout_path.open("xb") as stdout, stderr_path.open("xb") as stderr:
        completed = subprocess.run(argv, env=child_env, stdout=stdout, stderr=stderr, check=False)
    need(dict(os.environ) == current_env and retained.boot() == current_boot,
         "outer_environment_and_boot_unchanged")
    invocation = dict(schema="r66-r17-r5-historical-parent-invocation-v1",
        invocation_scope="saved candidate parent re-audit only", auditor_blob=R4_AUDITOR_BLOB,
        historical_target_GITHUB_SHA=actual_head, historical_target_tree=R4_CANDIDATE_TREE,
        real_outer_GITHUB_SHA=outer_sha, fresh_boot=current_boot, fresh_runner=runner,
        separate_subprocess=True, only_child_GITHUB_SHA_overridden=True,
        outer_environment_unchanged=True, current_boot_and_runner_preserved=True,
        historical_candidate_metadata_is_current_certification=False,
        returncode=completed.returncode, stdout_sha256=h(stdout_path.read_bytes()),
        stderr_sha256=h(stderr_path.read_bytes()), native_execution_requested=False, **retained.FLAGS)
    retained.put(out / "r66-r17-r5-historical-parent-invocation.json", invocation)
    need(completed.returncode == 0, "pinned_historical_parent_subprocess")
    saved = retained.read(out / "r66-r17-r4-parent-audit.json")
    need(saved["verification_head"] == actual_head and saved["current_boot"] == current_boot
         and saved["current_runner"] == runner
         and saved["authority"] is saved["execution_permission"] is saved["current_main_certified"] is False,
         "historical_subprocess_result_scope")
    return invocation


def parent(repo, r4fixed, r3fixed, r2fixed, root, out,
           r16zip, r1zip, r2zip, r3zip, r4zip):
    auditor = fixed(R4_AUDITOR, R4_AUDITOR_BLOB)
    r3 = auditor.fixed(auditor.R3_AUDITOR, auditor.R3_AUDITOR_BLOB)
    r2 = r3.fixed(r3.R2_AUDITOR, r3.R2_AUDITOR_BLOB)
    retained = r2.fixed(r2.R1_SOURCE, r2.R1_BLOB)
    r = retained.r15_at().r10_at().r9_at()
    source(R5_MAIN, R5_MAIN_BLOB)
    need(r.rev(repo, "HEAD^") == PARENT and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE
         and r.rev(repo, "HEAD") == os.environ["GITHUB_SHA"]
         and r.rev(r4fixed, "HEAD") == R4_CANDIDATE
         and r.rev(r4fixed, "HEAD^{tree}") == R4_CANDIDATE_TREE
         and r.rev(r3fixed, "HEAD") == R3_CANDIDATE and r.rev(r2fixed, "HEAD") == R2_CANDIDATE,
         "candidate_parent")
    need(r.rev(repo, "HEAD:" + retained.D + R5_MAIN) == R5_MAIN_BLOB, "current_main_git_binding")
    need(all(r.rev(repo, ref + ":" + REL.rstrip("/")) == SUBTREE for ref in (PARENT, "HEAD")),
         "R4_failure_subtree_retained")
    invocation = historical_parent(retained, r, r4fixed, r3fixed, r2fixed, root, out,
                                   r16zip, r1zip, r2zip, r3zip)
    need(r4zip.is_file() and not r4zip.is_symlink() and r4zip.stat().st_size == ZIP_BYTES,
         "R4_archive_size")
    loader = r.load(root / retained.D / r.R62, r.R62_BLOB, "r17r5_failure_archive")
    receipt = loader.archive(repo, r4zip, REL, PARENT, RECEIPT, ZIP_SHA, MEMBERS)
    prior = repo / REL
    need(h((prior / "receipt.json").read_bytes()) == RECEIPT_SHA
         and receipt["status"] == "R66_R17_HOLD" and receipt["r17_revision"] == 4
         and receipt["tested_head"] == R4_CANDIDATE and str(receipt["run_id"]) == "48993327349"
         and receipt["runner"] == RUNNER and receipt["verification_step_outcome"] == "skipped"
         and receipt["fixed_execution_root"] == retained.MAIN
         and receipt["observed_main_at_publication"] == retained.OBSERVED_MAIN
         and receipt["current_native_execution_eligibility"] == "HOLD"
         and all(receipt[name] is False for name in ("authority", "execution_permission",
             "production_activation", "current_main_certified", "independent_runner_certified",
             "canonical_scoped_live_reexecution_certified", "canonical_scoped_qualification_observed"))
         and retained.boot() != BOOT and os.environ["RUNNER_NAME"] != RUNNER,
         "failed_R4_receipt_and_fresh_context")
    result = failure_audit(retained, prior)
    retained.put(out / "r66-r17-r5-prior-failure-audit.json", result)
    retained.put(out / "r66-r17-r5-parent-audit.json", dict(schema="r66-r17-r5-parent-audit-v1",
        R1_failure_reaudited=True, R2_failure_reaudited=True, R3_failure_reaudited=True,
        R4_failure_reaudited=True, R16_R2_diagnostic_reaudited=True,
        R4_native_trial_reclassified_as_executed=False, R4_rollback_preserved=True,
        historical_parent_source_blob=R4_AUDITOR_BLOB,
        historical_target_GITHUB_SHA=invocation["historical_target_GITHUB_SHA"],
        invocation_scope=invocation["invocation_scope"],
        historical_invocation_receipt_sha256=h((out / "r66-r17-r5-historical-parent-invocation.json").read_bytes()),
        live_source_blob=R5_MAIN_BLOB, parent_source_blob=blob(HERE.read_bytes()),
        fixed_execution_root=retained.MAIN, fixed_execution_tree=retained.TREE,
        observed_main=retained.OBSERVED_MAIN, observed_main_tree=retained.OBSERVED_MAIN_TREE,
        verification_head=os.environ["GITHUB_SHA"], current_boot=retained.boot(),
        current_runner=os.environ["RUNNER_NAME"], historical_and_current_clocks_compared=False,
        fresh_admission_required=True, margin_or_resource_limits_relaxed=False, **retained.FLAGS))


if __name__ == "__main__":
    need(len(sys.argv) == 13 and sys.argv[1] == "parent", "parent_arguments")
    parent(*(Path(value).resolve() for value in sys.argv[2:]))
