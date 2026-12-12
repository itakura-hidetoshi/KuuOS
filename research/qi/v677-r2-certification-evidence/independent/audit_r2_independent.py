"""Read-only local audit of Qi v6.77 R2 independent evidence ZIP.

Requires fresh externally obtained GitHub metadata plus explicit expected
run/head/job/runner pins. Never fetches, dispatches, regenerates, or runs Lean.
"""
import argparse
import hashlib
import importlib.util
import json
import re
import subprocess
import zipfile
from pathlib import Path, PurePosixPath

from audit_r2_sandbox import (
    HEAD as SB_HEAD, TREE as SB_TREE, RUN as SB_RUN, JOB as SB_JOB, RUNNER as SB_RUNNER,
    BASE, BASE_TREE, SRC, BLOB, PATH, NS, MOD, LABEL, AX, BAD,
    require, sha, git_blob, save, write, mcp, axiom_sets, normalize_axioms,
    audit_parent_raw, r1_bound_provenance,
)

SB_ARTIFACT = 16626871283
SB_SIZE = 3189234
SB_DIGEST = "fdc943e11d7a840be9580bc054befd37fdc3a8669a4143279ebd0a286e3c67b4"
SB_CRC = 305
SB_DIRECT = "054a2a9edee59bb096272d6870eb06b8ccb3b297807c713155ff02b1bc14cb98"
SB_IMPORT = "676e2b2155f9529110e264a20dc48be44995e555d6c1151098baa41906e50081"
PATCH = "596a30aaa620f03f57d85887acf303ebb341f373f3a060d8f2b9339963c5dfc8"
FIXED_KEYS = [
    "sandbox.json", "candidate-source.lean", "authored-proposal.lean", "inventory.json",
    "mcp-full.json", "mcp-source.json", "mcp.json", "parent-audit.json", "inputs-before.json",
    "inputs-after-mcp.json", "inputs-after-direct.json", "after-mcp-differences.json",
    "after-direct-differences.json", "source-declaration-observations.json", "direct.json",
    "direct.log", "lake.json", "lake-build.log", "lake-import.log", "mcp-import.json",
    "mcp-import-init.json", "mcp-import-diagnostics.json", "repair-scope.json",
    "r1-failure-replay/audit.json", "codeai/portfolio.json", "codeai/synthesis-receipt.json",
    "codeai/synthesis-input.json", "codeai/" + LABEL + "/candidate.diff",
    "codeai/" + LABEL + "/candidate.json", "codeai/" + LABEL + "/candidate-receipt.json",
    "candidate.olean", "import.olean",
] + [f"mcp-theorem-{i:02d}.json" for i in range(11)]
CHECK_KEYS = {
    "axioms_equal", "individual_axioms_equal", "exact_inputs", "distinct_runner",
    "historical_parent_reobserved", "exact_source_reused", "archived_patch_replayed",
    "r1_failure_replayed", "exact_statements_retained", "r1_clean_six_axioms_retained",
    "forbidden_axioms_cleared",
}


def safe_zip(z, expected_count=None):
    names = z.namelist()
    require(len(names) == len(set(names)) and z.testzip() is None, "INDEPENDENT_ZIP_CRC")
    if expected_count is not None:
        require(len(names) == expected_count, "INDEPENDENT_ZIP_COUNT")
    require(all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts for n in names),
            "INDEPENDENT_ZIP_PATHS")
    return names


def eval_bytes(z, cert_name, raw_out):
    """Check actual source/MCP/theorem/direct/import/parent bytes in one archive."""
    b = lambda n: z.read("qi-v677/" + n)
    q = lambda n: json.loads(b(n))
    c = q(cert_name)
    raw = b("candidate-source.lean")
    txt = raw.decode()
    require(len(raw) == 8302 and len(txt.splitlines()) == 177 and sha(raw) == SRC and git_blob(raw) == BLOB,
            "INDEPENDENT_SOURCE")
    ds = [dict(kind=m.group(1), name=m.group(2), line=txt.count("\n", 0, m.start()) + 1)
          for m in re.finditer(r"(?m)^(def|theorem) (selectedV677\w+)\b", txt)]
    names = [d["name"] for d in ds]
    th = [d["name"] for d in ds if d["kind"] == "theorem"]
    require(len(ds) == 12 and len(th) == 11 and ds == q("inventory.json")
            and names == re.findall(r"(?m)^#print axioms (selectedV677\w+)\s*$", txt), "INDEPENDENT_INVENTORY")
    require(c["base"] == BASE and c["base_tree"] == BASE_TREE and c["source_sha256"] == SRC
            and c["source_blob"] == BLOB and c["declarations"] == 12 and c["theorems"] == 11
            and c["input_stable"] and not c["merge_authority"], "INDEPENDENT_COMMON_CERTIFICATE")
    mp, im = q("mcp.json"), q("mcp-import.json")
    axes = mp["axioms"]
    full = mcp(q("mcp-full.json"))
    require(full["success"] and not full["partial"] and not full["timed_out"]
            and not full["failed_dependencies"] and full.get("still_elaborating_lines") is None
            and all(i["severity"] not in ("error", "warning") for i in full["items"]), "INDEPENDENT_RAW_MCP")
    raw_axes = axiom_sets("\n".join(x["message"] for x in full["items"]))
    require(set(axes) == set(names) and raw_axes == {NS + n: a for n, a in axes.items()}, "INDEPENDENT_RAW_AXIOMS")
    require(c["mcp"] == mp and mp["passed"] and not mp["errors"] and set(mp["theorems"]) == set(th)
            and c["mcp_import"] == im and im["passed"] and not im["errors"] and im["stable"]
            and im["source_sha256"] == SRC, "INDEPENDENT_MCP_RECEIPTS")
    source_mcp = q("mcp-source.json")
    require(source_mcp["passed"] and not source_mcp["errors"] and source_mcp["axioms"] == axes,
            "INDEPENDENT_SOURCE_MCP_RECEIPT")
    for init in ("mcp-init.json", "mcp-import-init.json"):
        require(q(init)["result"]["serverInfo"] == {"name": "Lean LSP", "version": "0.30.0"},
                "INDEPENDENT_MCP_SERVER_VERSION")
    import_full = mcp(q("mcp-import-diagnostics.json"))
    require(import_full["success"] and not import_full["partial"] and not import_full["timed_out"]
            and not import_full["failed_dependencies"]
            and all(i["severity"] not in ("error", "warning") for i in import_full["items"]),
            "INDEPENDENT_IMPORT_DIAGNOSTICS")
    term = q("source-declaration-observations.json")
    require([x["name"] for x in term] == names and all(x["state"] == "standard_axioms_observed"
            and x["print_observed"] and not x["local_diagnostics"] for x in term), "INDEPENDENT_DECLARATION_DIAGNOSTICS")
    theorem_members = []
    for i, n in enumerate(th):
        member = f"mcp-theorem-{i:02d}.json"
        v = mcp(q(member))
        require(v["warnings"] == [] and normalize_axioms(v["axioms"]) == axes[n]
                == mp["theorems"][n] == im["theorems"][n], "INDEPENDENT_THEOREM:" + n)
        theorem_members.append(member)
    for file, key in [("direct.json", "direct"), ("lake.json", "lake")]:
        d = q(file)
        require(c[key] == d and d["passed"] and d["axioms"] == axes
                and all(not v for v in d["issues"].values()), "INDEPENDENT_DIRECT_LAKE_RECEIPT")
    require(c["direct"]["exit_code"] == c["lake"]["build_exit"] == c["lake"]["import_exit"] == 0
            and not c["lake"]["inherited_rebuilds"], "INDEPENDENT_DIRECT_LAKE_STATUS")
    for file in ("direct.log", "lake-import.log"):
        log = b(file).decode()
        require(not BAD.search(log) and axiom_sets(log) == raw_axes, "INDEPENDENT_RAW_LOG:" + file)
    build_log = b("lake-build.log").decode()
    require(not BAD.search(build_log) and MOD in re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)", build_log),
            "INDEPENDENT_LAKE_BUILD_LOG")
    direct, imported = sha(b("candidate.olean")), sha(b("import.olean"))
    require(direct == c["direct"]["olean_sha256"] and imported == c["lake"]["olean_sha256"]
            == im["import_olean_sha256"], "INDEPENDENT_OLEAN_HASHES")
    inputs = q("inputs-before.json")
    require(inputs == q("inputs-after-mcp.json") == q("inputs-after-direct.json")
            and q("after-mcp-differences.json") == q("after-direct-differences.json") == []
            and len(inputs["local"]) == 1023 and len(inputs["external"]) == 121, "INDEPENDENT_INPUTS")
    pa = q("parent-audit.json")
    parent_axes = {ns + n: a for ns, d in pa["results"].items() for n, a in d["axioms"].items()}
    require(pa["declarations"] == len(parent_axes) == 540 and all(v["passed"] for v in pa["results"].values()),
            "INDEPENDENT_PARENT_RECEIPT")
    parent_raw, parent_logs = audit_parent_raw(z, parent_axes)
    logs = ["mcp-full.json", "mcp-source.json", "mcp.json", "mcp-import.json", "mcp-init.json",
            "mcp-import-init.json", "mcp-import-diagnostics.json", "direct.log", "lake-build.log",
            "lake-import.log"] + theorem_members
    for member in logs:
        write(raw_out / member, b(member))
    for member in parent_logs:
        write(raw_out / member, z.read(member))
    return dict(cert=c, source=raw, ds=ds, axes=axes, theorems=mp["theorems"], inputs=inputs,
                parent_results=pa["results"], parent_raw=parent_raw, parent_logs=parent_logs,
                direct=direct, imported=imported)


def audit_independent(archive, run_meta, artifact_meta, jobs_meta, commit_meta, binding,
                      out, sandbox_archive, r1_archive, r1_run, r1_artifact):
    out = Path(out)
    require(not out.exists(), "INDEPENDENT_OUTPUT_EXISTS")
    require(set(binding) == {"head", "tree", "run", "job", "runner"}, "INDEPENDENT_PIN_KEYS")
    head, tree, run_id, job_id, runner_id = (binding[k] for k in ("head", "tree", "run", "job", "runner"))
    require(re.fullmatch(r"[0-9a-f]{40}", head) and re.fullmatch(r"[0-9a-f]{40}", tree)
            and all(isinstance(v, int) and v > 0 for v in (run_id, job_id, runner_id))
            and run_id != SB_RUN and job_id != SB_JOB and runner_id != SB_RUNNER, "INDEPENDENT_PINS")
    require(run_meta["id"] == run_id and run_meta["head_sha"] == head and run_meta["status"] == "completed"
            and run_meta["conclusion"] == "success" and run_meta["run_attempt"] == 1
            and run_meta["path"] == ".github/workflows/qi-v677-r2-independent.yml", "INDEPENDENT_RUN")
    jobs = [j for j in jobs_meta["jobs"] if j["id"] == job_id]
    require(len(jobs) == 1, "INDEPENDENT_JOB_COUNT")
    job = jobs[0]
    require(job["run_id"] == run_id and job["head_sha"] == head and job["runner_id"] == runner_id
            and job["name"] == "independent" and job["status"] == "completed"
            and job["conclusion"] == "success", "INDEPENDENT_JOB")
    require(commit_meta["sha"] == head and commit_meta["commit"]["tree"]["sha"] == tree
            and [p["sha"] for p in commit_meta["parents"]] == [SB_HEAD], "INDEPENDENT_GIT_ANCESTRY")
    changes = {(f["status"], f["filename"]) for f in commit_meta["files"]}
    require(changes == {("added", "scripts/qi_v677_r2_independent.py"),
                        ("added", ".github/workflows/qi-v677-r2-independent.yml")}
            and len(commit_meta["files"]) == 2, "INDEPENDENT_GIT_SCOPE")
    require(artifact_meta["workflow_run"]["id"] == run_id
            and artifact_meta["workflow_run"]["head_sha"] == head and not artifact_meta["expired"],
            "INDEPENDENT_ARTIFACT_META")
    archive = Path(archive)
    archive_bytes = archive.read_bytes()
    archive_sha = sha(archive_bytes)
    require(len(archive_bytes) == artifact_meta["size_in_bytes"]
            and artifact_meta["digest"] == "sha256:" + archive_sha, "INDEPENDENT_ARCHIVE_BYTES")
    sb_bytes = Path(sandbox_archive).read_bytes()
    require(len(sb_bytes) == SB_SIZE and sha(sb_bytes) == SB_DIGEST, "INDEPENDENT_SANDBOX_BYTES")
    out.mkdir(parents=True)
    with zipfile.ZipFile(sandbox_archive) as sz, zipfile.ZipFile(archive) as z:
        sb_names = safe_zip(sz, SB_CRC)
        independent_names = safe_zip(z)
        sb_b = lambda n: sz.read("qi-v677/" + n)
        b = lambda n: z.read("qi-v677/" + n)
        q = lambda n: json.loads(b(n))
        sb = eval_bytes(sz, "sandbox.json", out / "sandbox-raw")
        current = eval_bytes(z, "independent.json", out / "independent-raw")
        c, sc = current["cert"], sb["cert"]
        require(sc["status"] == "QI_V677_R2_SANDBOX_GREEN" and sc["head"] == SB_HEAD
                and sc["tree"] == SB_TREE and sc["run"] == SB_RUN and not sc["independent_ci"], "INDEPENDENT_SANDBOX_CERT")
        require(sb["direct"] == SB_DIRECT and sb["imported"] == SB_IMPORT, "INDEPENDENT_SANDBOX_OLEANS")
        require(c["status"] == "QI_V677_R2_INDEPENDENT_LEAN_GREEN" and c["head"] == head
                and c["tree"] == tree and c["run"] == run_id and c["independent_ci"]
                and c["codeai_admitted"] and c["codeai_reexecuted"] is False
                and c["candidate_regenerated"] is False and not c["new_mathematical_proposition"]
                and not c["novelty_claimed"] and not c["prior_proof_recall_execution_claimed"], "INDEPENDENT_CERT")
        runner = dict(sandbox_run=SB_RUN, sandbox_job=SB_JOB, sandbox_runner=SB_RUNNER,
                      independent_run=run_id, independent_job=job_id, independent_runner=runner_id, distinct=True)
        require(c["runner"] == q("runner-binding.json") == runner, "INDEPENDENT_RUNNER_RECEIPT")
        old_jobs = json.loads(z.read("v677-r2-sandbox-jobs.json"))["jobs"]
        own_jobs = json.loads(z.read("v677-current-jobs.json"))["jobs"]
        old = [j for j in old_jobs if j["id"] == SB_JOB]
        own = [j for j in own_jobs if j["id"] == job_id]
        require(len(old) == len(own) == 1 and old[0]["run_id"] == SB_RUN
                and old[0]["head_sha"] == SB_HEAD and old[0]["runner_id"] == SB_RUNNER
                and old[0]["conclusion"] == "success" and own[0]["run_id"] == run_id
                and own[0]["head_sha"] == head and own[0]["runner_id"] == runner_id,
                "INDEPENDENT_ARCHIVED_JOB_METADATA")
        require(q("historical-sandbox.json") == sc, "INDEPENDENT_HISTORICAL_CERT")
        fixed = {n: sha(sb_b(n)) for n in FIXED_KEYS}
        require(q("sandbox-fixed-members.json") == {"expected": fixed, "observed": fixed}, "INDEPENDENT_FIXED_SANDBOX_MEMBERS")
        sb_members = {n: sha(sz.read(n)) for n in sb_names}
        sa = q("sandbox-archive-audit.json")
        require(sa == dict(archive_sha256=SB_DIGEST, artifact=SB_ARTIFACT, crc_count=SB_CRC,
                           member_sha256=sb_members, patch_replayed=True, independent_authority=False),
                "INDEPENDENT_SANDBOX_MEMBER_AUDIT")
        source = current["source"]
        patch = sb_b("codeai/" + LABEL + "/candidate.diff")
        require(sha(patch) == PATCH and b("sandbox-exact-patch-replay/candidate.diff") == patch
                and b("sandbox-exact-patch-replay/" + PATH) == source == sb["source"],
                "INDEPENDENT_REUSED_SOURCE_AND_PATCH")
        work = out / "exact-patch-replay"
        work.mkdir()
        pp = out / "candidate.diff"
        write(pp, patch)
        subprocess.run(["git", "init", "-q"], cwd=work, check=True)
        subprocess.run(["git", "apply", "--check", str(pp.resolve())], cwd=work, check=True)
        subprocess.run(["git", "apply", str(pp.resolve())], cwd=work, check=True)
        require((work / PATH).read_bytes() == source, "INDEPENDENT_LOCAL_PATCH_REPLAY")
        spec = importlib.util.spec_from_file_location("r1_auditor", Path(__file__).with_name("replay_r1_failure.py"))
        r1mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(r1mod)
        r1 = r1mod.replay_r1_failure(r1_archive, r1_run, r1_artifact, out / "r1-replayed", source)
        r1 = r1_bound_provenance(r1_archive, r1)
        require(r1 == q("r1-failure-replay/audit.json") == c["r1_failure_replay"] == sc["r1_failure_replay"],
                "INDEPENDENT_R1_REPLAY")
        for member, digest in r1["member_sha256"].items():
            require(sha(b("r1-failure-replay/archived/" + member)) == digest,
                    "INDEPENDENT_R1_RAW_PRESERVED:" + member)
        retention = q("repair-scope.json")
        require(retention == c["repair_scope"] == sc["repair_scope"] and retention["assumptions_unchanged"]
                and retention["definition_unchanged"] and retention["blocked_proof_retained"]
                and retention["prelude_retained"] and retention["status"] == "EXACT_R1_STATEMENTS_RETAINED"
                and retention["source_sha256"] == SRC, "INDEPENDENT_STATEMENT_RETENTION")
        checks = dict(
            axioms_equal=current["axes"] == sb["axes"],
            individual_axioms_equal=current["theorems"] == sb["theorems"],
            exact_inputs=current["inputs"] == sb["inputs"],
            distinct_runner=runner_id != SB_RUNNER,
            historical_parent_reobserved=current["parent_results"] == sb["parent_results"],
            exact_source_reused=source == sb["source"] and sha(source) == SRC,
            archived_patch_replayed=(work / PATH).read_bytes() == source,
            r1_failure_replayed=r1 == sc["r1_failure_replay"],
            exact_statements_retained=retention == sc["repair_scope"] and retention["assumptions_unchanged"],
            r1_clean_six_axioms_retained=len(r1["clean_axioms"]) == 6
                and all(current["axes"][n] == a for n, a in r1["clean_axioms"].items()),
            forbidden_axioms_cleared=all(set(a) <= AX for a in current["axes"].values()),
        )
        require(set(checks) == CHECK_KEYS and len(checks) == 11 and all(checks.values())
                and checks == q("independent-checks.json") == c["independent_checks"], "INDEPENDENT_ELEVEN_CHECKS")
        binary = dict(sandbox_direct_olean_sha256=SB_DIRECT, independent_direct_olean_sha256=current["direct"],
                      sandbox_import_olean_sha256=SB_IMPORT, independent_import_olean_sha256=current["imported"],
                      direct_olean_equal=current["direct"] == SB_DIRECT, import_olean_equal=current["imported"] == SB_IMPORT,
                      byte_identity_required=False)
        require(binary == q("binary-observations.json") == c["binary_observations"], "INDEPENDENT_BINARY_OBSERVATIONS")
        # Neither corresponding-binary equality nor across-mode byte equality is a proof gate.
        members = {n: sha(z.read(n)) for n in independent_names}
        summary = dict(status="R2_INDEPENDENT_BYTES_VERIFIED", head=head, tree=tree, base=BASE, base_tree=BASE_TREE,
                       run=run_id, job=job_id, runner=runner_id, sandbox_runner=SB_RUNNER, distinct_runner=True,
                       artifact=artifact_meta["id"], bytes=len(archive_bytes), archive_sha256=archive_sha,
                       crc_entries=len(independent_names), source_sha256=SRC, source_blob=BLOB,
                       source_bytes=8302, source_lines=177, source_reused_from_archived_patch=True,
                       git_parent=SB_HEAD, git_changes_only_independent_harness=True,
                       declarations=12, theorems=11, parent_declarations=540, raw_parent_declarations=len(current["parent_raw"]),
                       raw_parent_log_count=len(current["parent_logs"]), independent_checks=checks,
                       independent_checks_passed=11, input_stable=True, inputs_local=1023, inputs_external=121,
                       exact_axiom_sets=current["axes"], axioms_equal_across_runs_and_modes=True,
                       errors=0, warnings=0, sorryAx_declarations=0, binary_observations=binary,
                       r1_failure_replayed=True, r1_clean_axioms_retained=6, exact_statements_retained=12,
                       patch_sha256=PATCH, patch_replayed=True,
                       actual_lean_mcp_seconds=c["mcp"]["seconds"], direct_seconds=c["direct"]["seconds"],
                       lake_import_seconds=c["lake"]["seconds"], individual_mcp_seconds=c["mcp_import"]["seconds"],
                       independent_certification=True, merge_authority=False, root_executed_lean=False,
                       root_audit_scope="downloaded immutable independent and Sandbox evidence bytes")
        save(out / "summary.json", summary)
        save(out / "member-sha256.json", members)
        save(out / "raw-parent-axioms.json", current["parent_raw"])
        save(out / "independent-certificate.json", c)
        save(out / "r1-replayed-with-provenance.json", r1)
        for name, value in [("run", run_meta), ("artifact", artifact_meta), ("jobs", jobs_meta),
                            ("commit", commit_meta), ("binding", binding)]:
            save(out / (name + ".json"), value)
        return summary


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    for name in ["archive", "run-meta", "artifact-meta", "jobs-meta", "commit-meta", "binding", "out",
                 "sandbox-archive", "r1-archive", "r1-run-meta", "r1-artifact-meta"]:
        p.add_argument("--" + name, type=Path, required=True)
    a = p.parse_args()
    read = lambda path: json.loads(path.read_text())
    result = audit_independent(a.archive, read(a.run_meta), read(a.artifact_meta), read(a.jobs_meta),
                              read(a.commit_meta), read(a.binding), a.out, a.sandbox_archive,
                              a.r1_archive, read(a.r1_run_meta), read(a.r1_artifact_meta))
    print(json.dumps(result, ensure_ascii=False, sort_keys=True))
