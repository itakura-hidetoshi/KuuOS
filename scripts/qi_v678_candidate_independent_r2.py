#!/usr/bin/env python3
"""Reobserve the exact admitted Qi v6.78 R2 repair on a distinct CI runner.

Sandbox publication pins are filled only after its successful artifact has
been downloaded and audited. The independent job has its own source/run/job
binding. Olean output equality is informational; exact public axiom equality,
source equality and certified input stability are mandatory.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import zipfile


SANDBOX = {
    "run": 49055515441,
    "attempt": 1,
    "head": "5c087911c3fb384d29169fd35b99bd400973fd1f",
    "job": 150894494853,
    "runner": 1000449325,
    "tree": "822569e84bb5db68f559d5b915b25654ddff16c8",
    "artifact": 16651359869,
    "size": 21275283,
    "sha256": "13900804dca93e9b8ddf6bb1ec0107acaa894c01bd6388c71ee797f09fe9c6fa",
    # Fixed after external download, actual SHA/size check and all 211 CRCs.
    "count": 211,
}
SANDBOX_PREFIX = "qi-v678-candidate-sandbox-r2/"
SOURCE_SHA = "b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e"
SOURCE_BLOB = "06faea4dacd4f35b34f03eab377892f483ed316d"
R1_SCRIPT_BLOB = "5992a104c6a90a22fcb176ac2d50e6d2d2e811d9"
ADMISSION_SCRIPT_BLOB = "6bbe1930a0b781a589b5e66075e546c7af420171"
R2_SCRIPT_BLOB = "9b3d1f89299549dbea3cdbb9523065acc616a0b0"
PAYLOAD = Path("research/qi/v678-r2/candidate-source.lean")
ADDITIONS = {
    "scripts/qi_v678_candidate_independent_r2.py",
    ".github/workflows/qi-v678-candidate-independent-r2.yml",
    "research/qi/v678-r2/sandbox-publication-audit.json",
}


def need(ok, why):
    if not ok:
        raise RuntimeError(why)


def raw_sha(raw):
    return hashlib.sha256(raw).hexdigest()


def raw_blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()


def load_fixed(name, path, expected_blob):
    need(raw_blob(path.read_bytes()) == expected_blob, "FIXED_SCRIPT:" + name)
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


def publication_bindings_ready():
    need(all(type(SANDBOX[k]) is int and SANDBOX[k] > 0
             for k in ("run", "attempt", "job", "runner", "artifact", "size", "count"))
         and isinstance(SANDBOX["sha256"], str)
         and re.fullmatch(r"[0-9a-f]{64}", SANDBOX["sha256"])
         and isinstance(SANDBOX["tree"], str)
         and re.fullmatch(r"[0-9a-f]{40}", SANDBOX["tree"]),
         "SANDBOX_SUCCESSFUL_PUBLICATION_BINDINGS_PENDING")


def current_identity(s, root, proposal, evidence, out):
    head = s.cmd(proposal, "git", "rev-parse", "HEAD")
    tree = s.cmd(proposal, "git", "rev-parse", "HEAD^{tree}")
    run_id = int(os.environ["GITHUB_RUN_ID"])
    attempt = int(os.environ["GITHUB_RUN_ATTEMPT"])
    need(head == os.environ["GITHUB_SHA"] and head != SANDBOX["head"]
         and s.cmd(proposal, "git", "rev-parse", "HEAD^") == SANDBOX["head"]
         and s.cmd(proposal, "git", "rev-parse", SANDBOX["head"] + "^{tree}") == SANDBOX["tree"],
         "INDEPENDENT_PROPOSAL_ANCESTRY")
    need(set(s.cmd(proposal, "git", "diff", "--name-status", SANDBOX["head"], head).splitlines())
         == {"A\t" + p for p in ADDITIONS}, "INDEPENDENT_APPEND_ONLY_SCOPE")
    need(s.cmd(root, "git", "rev-parse", "HEAD") == s.BASE
         and s.cmd(root, "git", "rev-parse", "HEAD^{tree}") == s.TREE
         and s.cmd(root, "git", "rev-parse", "HEAD:formal") == s.FORMAL
         and s.cmd(root, "git", "rev-parse", "HEAD:lean") == s.LEAN
         and not s.cmd(root, "git", "status", "--porcelain", "--untracked-files=no"),
         "EXACT_CLEAN_CANONICAL_SOURCE")
    for name in ("main-ref.json", "protected-pr.json", "current-run.json", "current-jobs.json"):
        s.write(out / name, (evidence / name).read_bytes())
    need(s.read(evidence / "main-ref.json")["object"]["sha"] == s.BASE, "CURRENT_MAIN")
    pr = s.read(evidence / "protected-pr.json")
    need(pr["state"] == "open" and pr["draft"] is True and pr["head"]["sha"] == s.PROTECTED,
         "CURRENT_PROTECTED_PR")
    run = s.read(evidence / "current-run.json")
    jobs = s.read(evidence / "current-jobs.json")
    need(run["id"] == run_id and run["head_sha"] == head and run["run_attempt"] == attempt
         and run_id != SANDBOX["run"] and jobs["total_count"] == len(jobs["jobs"]) == 1,
         "INDEPENDENT_RUN_IDENTITY")
    job = jobs["jobs"][0]
    need(job["run_id"] == run_id and job["head_sha"] == head and job["run_attempt"] == attempt
         and job["name"] == "independent" and type(job["runner_id"]) is int
         and job["runner_id"] > 0 and job["runner_id"] != SANDBOX["runner"]
         and job["id"] != SANDBOX["job"], "DISTINCT_ACTUAL_RUNNER")
    binding = dict(sandbox_run=SANDBOX["run"], sandbox_job=SANDBOX["job"],
                   sandbox_runner=SANDBOX["runner"], independent_run=run_id,
                   independent_attempt=attempt, independent_head=head,
                   independent_job=job["id"], independent_runner=job["runner_id"],
                   independent_runner_name=job["runner_name"], distinct=True)
    s.save(out / "runner-binding.json", binding)
    return head, tree, binding


def exact_saved_patch(s, patch, raw, out):
    """Replay the published patch before invoking the fresh admission gate."""
    s.write(out / "sandbox-candidate.patch", patch)
    with tempfile.TemporaryDirectory(prefix="qi-v678-independent-patch-") as directory:
        work = Path(directory)
        subprocess.run(["git", "init", "-q", str(work)], check=True)
        subprocess.run(["git", "-C", str(work), "apply", "--check", str(out / "sandbox-candidate.patch")], check=True)
        subprocess.run(["git", "-C", str(work), "apply", str(out / "sandbox-candidate.patch")], check=True)
        files = {str(p.relative_to(work)) for p in work.rglob("*")
                 if p.is_file() and ".git" not in p.relative_to(work).parts}
        need(files == {str(s.SOURCE)} and (work / s.SOURCE).read_bytes() == raw,
             "SANDBOX_PATCH_EXACT_SINGLE_ADD")


def audit_sandbox(s, r2, root, proposal, evidence, out):
    archive = s.retrieve("sandbox", SANDBOX, evidence, out)
    run = s.read(evidence / "sandbox-run.json")
    need(run["run_attempt"] == SANDBOX["attempt"], "SANDBOX_ATTEMPT")
    jobs_path = evidence / "sandbox-jobs.json"
    if not jobs_path.exists():
        s.api(f"actions/runs/{SANDBOX['run']}/attempts/{SANDBOX['attempt']}/jobs?per_page=100", jobs_path)
    jobs = s.read(jobs_path)
    need(jobs["total_count"] == len(jobs["jobs"]) == 1, "SANDBOX_JOB_INVENTORY")
    job = jobs["jobs"][0]
    need(job["id"] == SANDBOX["job"] and job["run_id"] == SANDBOX["run"]
         and job["head_sha"] == SANDBOX["head"] and job["run_attempt"] == SANDBOX["attempt"]
         and job["runner_id"] == SANDBOX["runner"] and job["status"] == "completed"
         and job["conclusion"] == "success", "SANDBOX_COMPLETED_JOB")
    s.write(out / "sandbox-jobs.json", jobs_path.read_bytes())
    with s.checked_zip(archive, SANDBOX, "published-sandbox") as z:
        b = lambda name: z.read(SANDBOX_PREFIX + name)
        q = lambda name: json.loads(b(name))
        certificate = q("sandbox.json")
        need(certificate["status"] == "QI_V678_ZERO_WEIGHT_R2_SANDBOX_GREEN"
             and certificate["revision"] == "R2" and certificate["new_mathematical_proposition"] is False
             and certificate["r1_failure_reobserved"] is True
             and certificate["r1_failure_archive_sha256"] == r2.R1["sha256"]
             and certificate["old_candidate_failed_axioms_reused_as_certified"] is False
             and certificate["candidate_origin"] == "bounded_single_line_repair_after_actual_R1_MCP_failure"
             and certificate["base"] == s.BASE and certificate["base_tree"] == s.TREE
             and certificate["head"] == SANDBOX["head"] and certificate["tree"] == SANDBOX["tree"]
             and certificate["run"] == SANDBOX["run"] and certificate["runner"]["job"] == SANDBOX["job"]
             and certificate["runner"]["runner"] == SANDBOX["runner"]
             and certificate["source_sha256"] == SOURCE_SHA and certificate["source_blob"] == SOURCE_BLOB
             and certificate["codeai_admitted"] is True and certificate["input_stable"] is True
             and certificate["declarations"] == certificate["theorems"] == 2
             and certificate["independent_ci"] is False
             and all(certificate[k] is False for k in ("proof_authority", "novelty_certified", "merge_authority",
                                                       "full_transitive_proof_dependencies_verified")),
             "SANDBOX_CERTIFICATE_SCOPE")
        raw = b("candidate-source.lean")
        need(raw == b("authored-proposal.lean") == b("codeai/admitted-candidate.lean")
             == (proposal / PAYLOAD).read_bytes() and len(raw) == 5472
             and raw_sha(raw) == SOURCE_SHA and raw_blob(raw) == SOURCE_BLOB,
             "EXACT_ARCHIVED_CANDIDATE")
        inventory = s.inventory(raw.decode("utf-8"), root)
        need(inventory == q("inventory.json"), "ARCHIVED_DECLARATION_INVENTORY")
        mp, direct, lake, individual = [q(n) for n in ("mcp.json", "direct.json", "lake.json", "mcp-import.json")]
        axes = mp["axioms"]
        need(certificate["mcp"] == mp and certificate["direct"] == direct
             and certificate["lake"] == lake and certificate["mcp_import"] == individual
             and all(r["passed"] for r in (mp, direct, lake, individual))
             and not mp["errors"] and not individual["errors"]
             and axes == direct["axioms"] == lake["axioms"] == mp["theorems"] == individual["theorems"]
             and set(axes) == set(s.NAMES) and all(set(xs) <= s.AX for xs in axes.values())
             and not lake["inherited_rebuilds"] and individual["stable"], "SANDBOX_AXIOM_PHASES")
        full = s.structured(q("mcp-full.json"))
        aa, issues = s.audit("\n".join(x["message"] for x in full["items"]), s.NS, s.NAMES)
        need(aa == axes and s.good(issues) and full["success"] is True and full["partial"] is False
             and full["timed_out"] is False and full["failed_dependencies"] == []
             and all(x["severity"] not in ("error", "warning") for x in full["items"]),
             "SANDBOX_RAW_FULL_MCP")
        source_mcp = q("mcp-source.json")
        need(source_mcp["passed"] and source_mcp["axioms"] == axes and not source_mcp["errors"],
             "SANDBOX_SOURCE_MCP_RECEIPT")
        observations = q("source-declaration-observations.json")
        need([r["name"] for r in observations] == s.NAMES
             and all(r["state"] == "standard_axioms_observed" and r["print_observed"]
                     and r["local_diagnostics"] == [] for r in observations), "SANDBOX_SOURCE_COVERAGE")
        diag = s.structured(q("mcp-import-diagnostics.json"))
        need(diag["success"] and not diag["partial"] and not diag["timed_out"]
             and not diag["failed_dependencies"]
             and all(x["severity"] not in ("error", "warning") for x in diag["items"]),
             "SANDBOX_IMPORT_DIAGNOSTICS")
        for index, name in enumerate(s.NAMES):
            item = s.structured(q(f"mcp-theorem-{index:02d}.json"))
            need(item["warnings"] == [] and s.h.normalized(item["axioms"]) == axes[name],
                 "SANDBOX_INDIVIDUAL_AXIOMS:" + name)
        for filename in ("direct.log", "lake-import.log"):
            log = b(filename).decode("utf-8")
            aa, issues = s.audit(log, s.NS, s.NAMES)
            need(aa == axes and s.good(issues) and not s.h.BAD.search(log), "SANDBOX_RAW_LOG:" + filename)
        need(not s.h.BAD.search(b("lake-build.log").decode("utf-8")), "SANDBOX_LAKE_BUILD_LOG")
        need(raw_sha(b("candidate.olean")) == direct["olean_sha256"]
             and raw_sha(b("import.olean")) == lake["olean_sha256"] == individual["import_olean_sha256"],
             "SANDBOX_OUTPUT_BYTE_BINDINGS")
        expected = q("certified-input-bindings.json")
        need(raw_sha(b("certified-input-bindings.json")) == s.INPUTS_SHA
             and expected == q("inputs-before.json") == q("inputs-after-mcp.json") == q("inputs-after-direct.json")
             and q("after-mcp-differences.json") == q("after-direct-differences.json") == []
             and {k: len(v) for k, v in expected.items()} == dict(local=1024, external=121,
                 mathlib_sources=361, mathlib_oleans=530, mathlib_blobs=7, pins=3), "SANDBOX_FULL_INPUT_MAP")
        parent = q("parent-audit.json")
        parent_axes = {ns: row["axioms"] for ns, row in parent["results"].items()}
        need(parent["passed"] and parent["declarations"] == 552 and parent["processes"] == 1
             and sum(map(len, parent_axes.values())) == 552
             and all(row["passed"] and s.good(row["issues"]) for row in parent["results"].values()),
             "SANDBOX_PARENT_552_AXIOMS")
        parent_log = b("parent-all.log").decode("utf-8")
        for ns, expected_axes in parent_axes.items():
            aa, issues = s.audit(parent_log, ns, list(expected_axes))
            need(aa == expected_axes and s.good(issues) and not s.h.BAD.search(parent_log),
                 "SANDBOX_RAW_PARENT_AXIOMS:" + ns)
        admission = q("codeai/candidate-admission-receipt.json")
        patch = b("codeai/candidate.patch")
        need(admission["status"] == "QI_V678_R2_CODEAI_ADMITTED_NOT_CERTIFIED"
             and admission["candidate_revision"] == "r2" and admission["r1_failure_unchanged"] is True
             and admission["theorem_statements_preserved"] is True
             and admission["r1_failure_publication"]["sha256"] == r2.R1["sha256"]
             and admission["source_sha256"] == SOURCE_SHA and admission["source_blob"] == SOURCE_BLOB
             and admission["source_head"] == s.BASE and admission["source_tree"] == s.TREE
             and admission["saved_patch_reapplied_exactly"] and admission["canonical_source_unchanged"]
             and admission["provider_calls"] == 1 and admission["research_candidate_admission"]
             and raw_sha(patch) == admission["patch_sha256"] and admission["proof_certified"] is False,
             "SANDBOX_ACTUAL_CODEAI_ADMISSION")
        repair = q("repair-scope.json")
        need(repair == certificate["repair_scope"] == q("codeai/statement-preservation.json"),
             "SANDBOX_EXACT_R2_REPAIR_SCOPE")
        exact_saved_patch(s, patch, raw, out)
        routes = q("certified-capsule-routes.json")
        historical_metadata = q("historical-artifact-provenance.json")
        recovery = q("dependency-recovery.json")
        need(recovery["still_missing"] == [] and recovery["overwrites"] == recovery["rebuilds_invoked"] == 0,
             "SANDBOX_RECOVERY_SCOPE")
        need(recovery["initial_absent"] == sorted(recovery["restored"]) and len(routes) == 73,
             "SANDBOX_COMPLETE_RECOVERY_INVENTORY")
        capsules = {}
        for module, row in recovery["restored"].items():
            member = "dependency-capsule/" + str(s.module_path(module))
            need(row["output_member"] == member and module in expected["local"]
                 and row["source_sha256"] == expected["local"][module]["source"]
                 and row["sha256"] == expected["local"][module]["olean"]
                 and module in routes and all(row[k] == routes[module][k] for k in ("archive", "member", "sha256")),
                 "FLAT_CAPSULE_ROUTE:" + module)
            capsule = b(member)
            need(raw_sha(capsule) == row["sha256"] and len(capsule) == row["bytes"],
                 "FLAT_CAPSULE_ACTUAL_BYTES:" + module)
            capsules[module] = dict(row)
        hashes = {}
        for name in z.namelist():
            with z.open(name) as stream:
                hashes[name] = hashlib.file_digest(stream, "sha256").hexdigest()
    s.save(out / "sandbox-full-member-audit.json", dict(publication=SANDBOX, member_sha256=hashes,
           all_crc_verified=True, exact_patch_reapplied=True, raw_mcp_and_logs_reaudited=True))
    s.save(out / "historical-sandbox.json", certificate)
    s.save(out / "certified-input-bindings.json", expected)
    s.save(out / "certified-capsule-routes.json", routes)
    s.save(out / "historical-artifact-provenance.json", historical_metadata)
    return dict(archive=archive, certificate=certificate, raw=raw, inventory=inventory,
                expected=expected, parent=parent, parent_axes=parent_axes, capsules=capsules,
                routes=routes, historical_metadata=historical_metadata, patch=patch, repair=repair)


def replay_r1_and_bind_repair(s, r2, admission, root, evidence, out, historical):
    """Reuse the fixed R2 functions without executing its CI main or old Lean failure."""
    history_out = out / "r1-history"
    history_out.mkdir()
    archive, metadata = r2.retrieve_failure(s, evidence, history_out)
    failure_out = history_out / "failure-audit"
    failure_out.mkdir()
    failure = admission.audit_r1_failure(archive, metadata, failure_out)
    original = r2.dependency_contract(s, archive, root, history_out, failure)
    repair = admission.statement_preserving_repair(failure["source"], historical["raw"])
    need(repair == historical["repair"]
         and original["expected"] == historical["expected"]
         and original["parent"]["results"] == historical["parent"]["results"]
         and original["parent_axes"] == historical["parent_axes"]
         and original["routes"] == historical["routes"], "R1_R2_EXACT_REPAIR_AND_CERTIFIED_INPUT_LINEAGE")
    # These remain the originally certified dependency bytes; the R1 failed
    # candidate and its sorryAx observations never become cache authority.
    s.save(out / "repair-scope.json", repair)
    summary = dict(r1_failure_publication=r2.R1, r1_source_sha256=admission.R1_SOURCE_SHA,
                   r2_source_sha256=SOURCE_SHA, failure_reobserved=True,
                   old_failure_reexecuted=False, failed_candidate_certified=False,
                   failed_candidate_axioms_used_as_certified=False,
                   source_statements_preserved=True, canonical_input_map_sha256=s.INPUTS_SHA,
                   proof_authority=False, novelty_certified=False, merge_authority=False,
                   full_transitive_proof_dependencies_verified=False)
    s.save(out / "r1-failure-and-repair-binding.json", summary)
    return archive, metadata, original


def compare_evaluation(s, r2, root, out, historical, current, receipt):
    result = r2.evaluate(s, root, out, historical, current, receipt)
    expected = historical["certificate"]["mcp"]["axioms"]
    need(result["mcp"]["axioms"] == result["mcp"]["theorems"]
         == result["direct"]["axioms"] == result["lake"]["axioms"]
         == result["mcp_import"]["theorems"] == expected,
         "INDEPENDENT_R2_ALL_AXIOM_SETS_EQUAL_PUBLISHED_SANDBOX")
    comparison = dict(required=False, axiom_set_equality_required=True,
        direct_olean_equal=result["direct"]["olean_sha256"] == historical["certificate"]["direct"]["olean_sha256"],
        import_olean_equal=result["lake"]["olean_sha256"] == historical["certificate"]["lake"]["olean_sha256"],
        independent_direct_sha256=result["direct"]["olean_sha256"],
        independent_import_sha256=result["lake"]["olean_sha256"],
        sandbox_direct_sha256=historical["certificate"]["direct"]["olean_sha256"],
        sandbox_import_sha256=historical["certificate"]["lake"]["olean_sha256"])
    s.save(out / "compiler-output-comparison.json", comparison)
    result["compiler_output_comparison"] = comparison
    return result








def main():
    ap = argparse.ArgumentParser()
    for name in ("root", "proposal", "inputs", "out"):
        ap.add_argument("--" + name, type=Path, required=True)
    args = ap.parse_args()
    root, proposal, evidence, out = [getattr(args, name).resolve() for name in ("root", "proposal", "inputs", "out")]
    out.mkdir(parents=True, exist_ok=False)
    receipt = dict(status="HOLD", revision="R2", independent_ci=False, source_sha256=SOURCE_SHA,
                   source_blob=SOURCE_BLOB, mathematical_source_regenerated=False,
                   fresh_codeai_envelope_generated=False, proof_authority=False,
                   novelty_certified=False, execution_authority=False, merge_authority=False,
                   full_transitive_proof_dependencies_verified=False)
    try:
        publication_bindings_ready()
        helpers = Path(os.environ["RUNNER_TEMP"]) / "qi-v678-fixed-helpers"
        need(raw_blob((helpers / "qi_v657_r4_codeai_sandbox.py").read_bytes()) == "7263ad0af7e5143feb5c15518a8086d27648c65e"
             and raw_blob((helpers / "original-v663.py").read_bytes()) == "5f66e7d39ef9495dfe9566c6ebd8f3149a985f1b",
             "FIXED_PURE_HELPERS")
        expected_helper = (helpers / "original-v663.py").read_text().replace("V663", "V678").replace("v663", "v678")
        need((helpers / "qi_v678_mcp_helper.py").read_text() == expected_helper, "EXACT_MCP_HELPER_RENAME")
        s = load_fixed("qi_v678_independent_fixed_r1", proposal / "scripts/qi_v678_candidate_sandbox_r1.py", R1_SCRIPT_BLOB)
        r2 = load_fixed("qi_v678_independent_fixed_r2", proposal / "scripts/qi_v678_candidate_sandbox_r2.py", R2_SCRIPT_BLOB)
        admission = load_fixed("qi_v678_independent_r2_admission", proposal / "scripts/qi_v678_candidate_admission_r2.py",
                               ADMISSION_SCRIPT_BLOB)
        head, tree, runner = current_identity(s, root, proposal, evidence, out)
        receipt.update(head=head, tree=tree, base=s.BASE, base_tree=s.TREE,
                       run=int(os.environ["GITHUB_RUN_ID"]), runner=runner)
        historical = audit_sandbox(s, r2, root, proposal, evidence, out)
        s.save(out / "inventory.json", historical["inventory"])
        s.write(out / "authored-proposal.lean", historical["raw"])
        failure_archive, failure_metadata, original = replay_r1_and_bind_repair(
            s, r2, admission, root, evidence, out, historical)
        receipt.update(repair_scope=historical["repair"], r1_failure_reobserved=True,
                       r1_failure_archive_sha256=r2.R1["sha256"],
                       old_candidate_failed_axioms_reused_as_certified=False)
        # Reuse the R2 recovery function against its original R1 input capsule,
        # which contains all 73 fixed routes. Its rows have no added origin key.
        # The R2 published capsule was separately byte-audited above. Both maps
        # have the same fixed original digest; no new sidecar/cache scope exists.
        current = r2.recover_dependencies(s, root, evidence, out, original)
        s.parent_batch(root, out, historical["parent_axes"])
        parent = s.read(out / "parent-audit.json")
        need(parent["results"] == historical["parent"]["results"], "INDEPENDENT_PARENT_AXIOM_SET_EQUALITY")
        s.save(out / "inputs-before.json", current)
        admitted = r2.fresh_admission(s, admission, root, proposal, evidence, out,
                                     historical["raw"], failure_archive, failure_metadata)
        need(admitted["source_blob"] == SOURCE_BLOB
             and (out / "codeai/candidate.patch").read_bytes() == historical["patch"],
             "INDEPENDENT_R2_EXACT_REPAIRED_SOURCE_AND_PATCH")
        receipt.update(codeai_admitted=True, research_candidate_admission=True,
                       fresh_codeai_envelope_generated=True, source_authoring_reexecuted=False,
                       codeai_receipt_path=str(Path(admitted["receipt_path"]).relative_to(out)))
        receipt.update(compare_evaluation(s, r2, root, out, historical, current, receipt))
        checks = dict(published_sandbox_actual_bytes=True, distinct_actual_runner=runner["distinct"],
                      exact_authored_source=True, saved_patch_reapplied=True, full_certified_input_map=True,
                      parent_552_axiom_sets_equal=parent["results"] == historical["parent"]["results"],
                      actual_r1_failure_and_exact_repair_reobserved=True,
                      fresh_original_codeai_admission=True, real_full_source_mcp=receipt["mcp"]["passed"],
                      direct_lean=receipt["direct"]["passed"], lake_and_import=receipt["lake"]["passed"],
                      two_individual_mcp_axiom_sets_equal=receipt["mcp_import"]["passed"],
                      input_bytes_unchanged=receipt["input_stable"])
        need(all(checks.values()), "ALL_INDEPENDENT_REQUIRED_CHECKS")
        receipt.update(status="QI_V678_ZERO_WEIGHT_R2_INDEPENDENT_LEAN_GREEN", independent_ci=True,
                       independent_checks=checks, declarations=2, theorems=2,
                       old_v05_gate_status="HOLD_REOBSERVE_KERNEL")
    except Exception as exc:
        receipt["obstruction"] = repr(exc)
        print("QI_V678_INDEPENDENT_HOLD", repr(exc), flush=True)
    finally:
        with (out / "independent.json").open("x", encoding="utf-8") as stream:
            json.dump(receipt, stream, ensure_ascii=False, sort_keys=True)
            stream.write("\n")
        print(json.dumps(receipt, ensure_ascii=False, sort_keys=True), flush=True)
    return 0 if receipt["status"] == "QI_V678_ZERO_WEIGHT_R2_INDEPENDENT_LEAN_GREEN" else 2


if __name__ == "__main__":
    sys.exit(main())
