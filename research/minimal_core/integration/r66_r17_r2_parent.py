"""R17 R2: re-evaluate R16 R2 using its saved boot and monotonic clock.

The unchanged R17 live executable remains the spawn entry. This revision only
repairs historical evidence context and retains the first R17 failure.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import sys

HERE = Path(__file__).resolve()
PARENT = "903376a5e26df37e2f21a5349ecacc7357bc26d1"
PARENT_TREE = "00ca0da44a1951b95c3d3fffded30edfc6b3218a"
R1_SOURCE = "r66_r17_native_child_restoration.py"
R1_BLOB = "e563217cc3f92642edc717bee9998c5345dee07c"
HISTORICAL_SOURCE = "r66_r17_r2_historical_parent_audit.py"
HISTORICAL_BLOB = "972e2b644f0b6baae0ee7520addc64d7730668c7"
CHILD_AUDIT_SOURCE = "r66_r17_r2_child_report_audit.py"
CHILD_AUDIT_BLOB = "601b31044a8cb4991951068ca3f42e5caadf2a2f"
FAILED_REL = "research/minimal_core/evidence/integration/central-core-native-r66-r17-native-child-restoration-48987068478-1/"
FAILED_SUBTREE = "f8022b2a5f736b5d609558eeb57873b85526626c"
FAILED_RECEIPT = "775392aaa26d529b4e5460ac0c6af619c6844110"
FAILED_ZIP = "e63fe7fea0c4735108b1386d96b1fde5a69a437fbb1dfd6d99fa88460202d092"
FAILED_HEAD = "0e1dfd6e960ea07ea80fae4e4f6b07dd3eab4cc5"


def need(value, reason):
    if not value:
        raise ValueError("r66r17r2:" + reason)


def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()


def fixed(name, expected):
    path = HERE.parent / name
    need(path.is_file() and not path.is_symlink() and path.resolve() == path
         and blob(path.read_bytes()) == expected, "pinned_source:" + name)
    spec = importlib.util.spec_from_file_location("r17r2_" + name[:-3], path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def parent(repo, root, out, archive, failed_archive):
    retained = fixed(R1_SOURCE, R1_BLOB)
    historical = fixed(HISTORICAL_SOURCE, HISTORICAL_BLOB)
    previous = retained.fixed(retained.R16R2_SOURCE, retained.R16R2_BLOB)
    base = previous.load_prior()
    m = base.r10_at()
    r = m.r9_at()
    need(r.rev(repo, "HEAD^") == PARENT
         and r.rev(repo, PARENT + "^{tree}") == PARENT_TREE, "candidate_parent")
    need(all(r.rev(repo, ref + ":" + retained.REL.rstrip("/")) == retained.EVIDENCE_SUBTREE
             for ref in (PARENT, "HEAD", retained.EVIDENCE_COMMIT)), "R16R2_retained")
    need(all(r.rev(repo, ref + ":" + FAILED_REL.rstrip("/")) == FAILED_SUBTREE
             for ref in (PARENT, "HEAD")), "R17_failure_retained")
    need(retained.boot() != retained.OLD_BOOT
         and os.environ["RUNNER_NAME"] != retained.OLD_RUNNER, "fresh_runner")
    r.candidate_check(root)
    r.fixture_check(root, out / "reexecution")
    loader = r.load(root / retained.D / r.R62, r.R62_BLOB, "r17r2_exact_archives")
    failed = loader.archive(repo, failed_archive, FAILED_REL, PARENT,
                            FAILED_RECEIPT, FAILED_ZIP, 50)
    failed_path = repo / FAILED_REL
    need(failed["status"] == "R66_R17_HOLD"
         and failed["tested_head"] == FAILED_HEAD and str(failed["run_id"]) == "48987068478"
         and failed["verification_step_outcome"] == "skipped"
         and failed["current_main_certified"] is failed["independent_runner_certified"] is False
         and failed["observed_main_at_publication"] == retained.OBSERVED_MAIN
         and not (failed_path / "r66-r17-result.json").exists()
         and not (failed_path / "r66-r17-parent-audit.json").exists()
         and not (failed_path / "r66-r17-child-live-plan.json").exists(), "prior_failed_stage")
    summary = retained.read(failed_path / "r66-r17-summary.json")
    need(summary["result_present"] is summary["control_evidence_saved"] is False,
         "prior_live_unreached")
    retained.put(out / "r66-r17-r2-prior-failure-audit.json", dict(
        schema="r66-r17-r2-prior-failure-audit-v1", run_id=48987068478,
        artifact_id=16622401170, artifact_members=50, exact_git_bytes=True,
        archive_sha256=FAILED_ZIP, evidence_commit=PARENT, evidence_subtree=FAILED_SUBTREE,
        receipt_blob=FAILED_RECEIPT, failure_preserved=True, native_live_reached=False,
        original_error="r66r16:target_wait_and_native_cycle_binding",
        cause="Historical observation was incorrectly compared with current boot clock",
        related_source_obstruction="r16_role_audit reads the current boot for historical streams",
        live_executable_unchanged=True, retained_live_source_blob=R1_BLOB, **retained.FLAGS))
    receipt = loader.archive(repo, archive, retained.REL, retained.EVIDENCE_COMMIT,
                             retained.RECEIPT_BLOB, retained.ZIP_SHA256, 774)
    need(receipt["status"] == "R66_R16_R2_DIAGNOSTIC_COMPLETE"
         and receipt["runner"] == retained.OLD_RUNNER
         and receipt["tested_head"] == "806578133165d53aa2d3699a8f5408d69efe481b"
         and receipt["current_main_certified"] is receipt["independent_runner_certified"] is False,
         "diagnostic_parent_scope")
    prior = repo / retained.REL
    oracle = retained.fixed(retained.I_SOURCE, retained.I_BLOB).audit(
        m, r, root, prior, retained.OLD_BOOT, retained.OLD_RUNNER)
    saved = retained.read(prior / "r66-r15-cycle-audit.json")
    need(oracle == saved["raw_oracle"] and saved["headroom_observed"] is False,
         "parent_full_raw_oracle")
    audit = historical.audit_saved_r16_r2(base, root, prior)
    need(audit["roles"] == retained.read(prior / "r66-r16-role-cpu-audit.json"),
         "parent_role_audit")
    retained.put(out / "r66-r17-r2-historical-context-audit.json", audit)
    retained.put(out / "r66-r17-parent-audit.json", dict(schema="r66-r17-parent-audit-v2",
        revision=2, artifact_id=16621220513, archive_sha256=retained.ZIP_SHA256,
        archive_members=774, exact_git_bytes=True, raw_native_oracle_rederived=True,
        role_audit_rederived=True, prior_diagnostic_only=True, prior_headroom_observed=False,
        prior_inclusive_cpu_usec=audit["inclusive_cpu_usec"],
        historical_boot=retained.OLD_BOOT, historical_runner=retained.OLD_RUNNER,
        current_boot=retained.boot(), current_runner=os.environ["RUNNER_NAME"],
        historical_and_current_clocks_compared=False, historical_context_mutated=False,
        verification_head=os.environ["GITHUB_SHA"], fixed_execution_root=retained.MAIN,
        fixed_execution_tree=retained.TREE, observed_main=retained.OBSERVED_MAIN,
        observed_main_tree=retained.OBSERVED_MAIN_TREE, helper_source_blobs=retained.HELPER_PINS,
        historical_auditor_blob=HISTORICAL_BLOB, retained_live_source_blob=R1_BLOB,
        past_failures_preserved=True, **retained.FLAGS))


def finish(repo, ref, hist, root, out, control):
    retained = fixed(R1_SOURCE, R1_BLOB)
    auditor = fixed(CHILD_AUDIT_SOURCE, CHILD_AUDIT_BLOB)
    original = retained.integration

    def saved_context_integration():
        return auditor.repair(original())

    retained.integration = saved_context_integration
    error = None
    try:
        return retained.finish(repo, ref, hist, root, out, control)
    except BaseException as exc:
        error = repr(exc)
        raise
    finally:
        retained.integration = original
        retained.put(out / "r66-r17-r2-child-audit-context.json", dict(
            schema="r66-r17-r2-child-audit-context-v1",
            original_live_entry_blob=R1_BLOB,
            original_live_helper_blob=retained.HELPER_PINS["r66_r17_native_child_integration.py"],
            saved_report_auditor_blob=CHILD_AUDIT_BLOB,
            old_service_contexts=[0, 1], fresh_service_contexts=[0, 1, 2],
            absent_old_context_2_fabricated=False, live_executable_modified=False,
            original_raw_oracle_required=True, error=error, **retained.FLAGS))


if __name__ == "__main__":
    command = sys.argv[1]
    if command == "parent":
        need(len(sys.argv) == 7, "parent_arguments")
        parent(*(Path(value).resolve() for value in sys.argv[2:]))
    elif command == "finish":
        need(len(sys.argv) == 8, "finish_arguments")
        finish(*(Path(value).resolve() for value in sys.argv[2:]))
    else:
        need(False, "command")
