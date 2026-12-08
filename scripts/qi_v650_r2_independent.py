#!/usr/bin/env python3
"""Independent fresh runner replay of exact Qi v6.50 R2; no merge authority."""
import hashlib
import io
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import zipfile

HEAD = "b441e24ec4f64b4749c29f1e189fc309feed06e9"
TREE = "6a1a96a6fb09bd28d74ffac42c801e9f7dcb3805"
BASE = "58d5210b3f70e9b97f978aec1600d013f3ac3281"
BASE_TREE = "8fa89a57f02ec1d84f257355ed050368d313ff2c"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictBicategoryV6_50.lean"
BLOB = "3046363ee10397157b80d640cfb2fcb3c54d3c9a"
SOURCE_SHA = "8527e62985c65dc577f70aa1504c06d0a040ea5e75b8e5e9395ec2d655a24b8a"
RUN, JOB, ART = 48016116544, 147305461722, 16150037414
SIZE = 335731450
DIGEST = "ddd526e2e2f2e35202ac7991478703efe79b0796d12a490b2558bc04aad08cc9"
DIRECT = "9d6078559a9f0aa5da39f8fa2c99011db0b692222413b59903558199ce2ae8e3"
IMPORT = "a3972be7151cdcabc0912ddbf2167901ae5f20756ccd0a7c9b3ed696bd86b12a"
PINS = {
    SOURCE: BLOB,
    "scripts/qi_v650_r2_sandbox.py": "bb48f5739850f40254f3d94b330798dbcff37674",
    ".github/workflows/qi-v650-r2-sandbox.yml": "344e83ab7004650204594ba91bace76b4a3c2094",
}
FILES = {"scripts/qi_v650_r2_independent.py", ".github/workflows/qi-v650-r2-independent.yml"}
AX = ["Classical.choice", "Quot.sound", "propext"]
NS = "KUOS.Architecture.QiC60SharedEdgeV650."
SCOPE = "GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_BICATEGORY"
PARENT_ARCHIVES = {
    "parent-proof.zip": (83580090, "e4bddad805ace7f6be76103700bd152bdd42c33255538aa10cd78395fa93d389"),
    "parent-fresh.zip": (83424847, "2cd4aac146a17a37403775e2e0de4c514def4505e48b058a6c40d29fab9dd9ac"),
    "r1-failure.zip": (167716386, "6c45c358622bd0fb444ebe05c545fdee2d11f6c9c4cb3fa8bd9f16e749674600"),
}

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)

def sha(data):
    return hashlib.sha256(data).hexdigest()

def blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()

def git(root, *args):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

def save(path, obj):
    with path.open("x") as f:
        json.dump(obj, f, sort_keys=True)
        f.write("\n")

def structured(raw):
    r = json.loads(raw)["result"]
    need(r["isError"] is False, "MCP_ERROR")
    s = r["structuredContent"]
    if set(s) == {"result"}:
        s = s["result"]
    t = [x["text"] for x in r["content"] if x["type"] == "text"]
    need(len(t) == 1 and json.loads(t[0]) == s, "MCP_REPRESENTATIONS")
    return s

def audit(text):
    pairs = re.findall(r"'" + re.escape(NS) + r"(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])", text)
    need(len(pairs) == len(dict(pairs)) == 8, "RAW_AXIOM_INVENTORY")
    return {n: sorted(x.strip() for x in a.split(",") if x.strip()) for n, a in pairs}

def nested_scan(data, path, depth=0):
    need(depth <= 16, "NESTED_DEPTH:" + path)
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        names = z.namelist()
        need(len(names) == len(set(names)) and z.testzip() is None, "NESTED_CRC:" + path)
        rows = [{"path": path, "bytes": len(data), "sha256": sha(data), "entries": len(names)}]
        for n in sorted(names):
            if n.endswith(".zip"):
                rows.extend(nested_scan(z.read(n), path + "/" + n, depth+1))
    return rows

def validate(get, expected_run, expected_attempt, zipnames):
    j = lambda n: json.loads(get(n))
    s = j("sandbox.json")
    need(s["status"] == "QI_V650_R2_SANDBOX_GREEN" and s["validation_head"] == HEAD and s["validation_tree"] == TREE and s["canonical_head"] == BASE and s["canonical_tree"] == BASE_TREE and s["source"] == SOURCE and s["source_blob"] == BLOB and s["source_sha256"] == SOURCE_SHA and s["source_line_count"] == 127 and s["declaration_count"] == 8 and s["theorem_count"] == 5 and s["run_id"] == expected_run and s["run_attempt"] == expected_attempt, "SANDBOX_SCOPE_BINDING")
    raw = get("candidate-source.lean")
    need(sha(raw) == SOURCE_SHA and blob(raw) == BLOB and len(raw.decode().splitlines()) == 127 and get("research-head.txt").decode() == HEAD + "\n", "SOURCE_BYTES")
    ds = j("inventory.json")
    names = [d["name"] for d in ds]
    thms = [d["name"] for d in ds if d["kind"] == "theorem"]
    need(len(names) == len(set(names)) == 8 and len(thms) == 5 and names == re.findall(r"(?m)^#print axioms ([sS]electedV650\w+)\s*$", raw.decode()), "INVENTORY")
    rows = {n: AX for n in names}
    dr, lake, mc = s["direct"], s["lake_import"], s["mcp"]
    need(dr == j("module/direct.json") and lake == j("module/lake-import.json") and mc == j("module/mcp.json"), "RAW_SUMMARY_LINK")
    need(dr["passed"] and lake["passed"] and mc["passed"] and dr["exit_code"] == lake["exit_code"] == 0 and dr["issues"] == dr["missing"] == lake["issues"] == mc["errors"] == mc["full_diagnostic_axiom_issues"] == s["mcp_errors"] == [], "LEAN_MCP_ERRORS")
    dl, il = get("module/direct.log").decode(), get("module/import-audit.log").decode()
    need(not re.search(r"(?m)^.*(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ", dl + "\n" + il), "DIRECT_DIAGNOSTICS")
    need(dr["axioms"] == lake["axioms"] == mc["full_diagnostic_axioms"] == rows == audit(dl) == audit(il), "ALL_AXIOMS")
    d = structured(get("module/mcp-diagnostics-full.json"))
    need(d["success"] is True and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"] and len(d["items"]) == 8 and all(x["severity"] == "info" for x in d["items"]) and audit("\n".join(x["message"] for x in d["items"])) == rows, "MCP_FULL")
    need(mc["coverage"]["full"] == {"success": True, "partial": False, "timed_out": False, "failed_dependencies": []} and mc["axioms"] == {n: rows[n] for n in thms}, "MCP_COVERAGE")
    for i, n in enumerate(thms):
        t = structured(get(f"module/mcp-verify-{i:02d}.json"))
        need(t["warnings"] == [] and sorted(t["axioms"]) == rows[n], "MCP_THEOREM:" + n)
    obs = j("module/declaration-observations.json")
    need(len(obs) == 8 and [x["name"] for x in obs] == names and all(x["print_observed"] and x["direct"] == x["mcp"] == "standard_axioms_observed" and not x["local_diagnostics"] and any(x["name"] in t["message"] and x["print_line"] == t["line"] for t in d["items"]) for x in obs), "DECLARATION_COVERAGE")
    inputs = j("inputs-before.json")
    delta = j("input-stability-differences.json")
    need(inputs == j("inputs-after-direct.json") == j("inputs-after-mcp.json") and len(inputs["local_dependencies"]) == 996 and inputs["sources"] == {SOURCE: SOURCE_SHA} and s["input_stable"] and delta == s["input_drift"] and delta["before_to_direct"] == delta["direct_to_mcp"] == [], "INPUT_STABILITY")
    need(sha(get("module/candidate.olean")) == dr["olean_sha256"] == delta["direct_olean_before_mcp"] == delta["direct_olean_after_mcp"] and lake["olean_sha256"] == delta["import_olean_before_mcp"] == delta["import_olean_after_mcp"] and re.fullmatch("[0-9a-f]{64}", lake["olean_sha256"]), "OLEAN_STABILITY")
    need(j("preflight.json") == {"head": HEAD, "tree": TREE, "run": expected_run, "attempt": expected_attempt, "candidate_blob": BLOB}, "PREFLIGHT_BINDING")
    need(s["scope"] == SCOPE and s["parent_audit_count"] == 23 and s["parent_dependency_matches"] == 996 and s["parent_independent_run"] == 47984723258 and s["parent_independent_archives_replayed"] and s["parent_raw_mcp_replayed"] and s["intrinsic_bicategory"] == s["twelve_bicategory_laws"] == "PROVED" and s["r1_failure_archive_replayed"] is True and s["r1_failure_sha256"] == PARENT_ARCHIVES["r1-failure.zip"][1] and s["historical_f125_concrete_transport"] == "BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and all(s[k] == "NOT_CLAIMED" for k in ("bundled_localization_pseudofunctor", "bundled_bicategory_equivalence", "weak_bilimit", "hyperdescent")) and s["merge_authority"] is False and s["independent_ci"] is False, "MATHEMATICAL_SCOPE")
    original, replay = j("parent-independent-original.json"), j("parent-independent-replay.json")
    need(original["run_id"] == 47984723258 and replay["run_id"] == expected_run and replay["attempt"] == expected_attempt and original["status"] == replay["status"] == "QI_V649_R1_INDEPENDENT_LEAN_GREEN" and set(original) == set(replay) and all(original[k] == replay[k] for k in set(original)-{"run_id", "attempt"}), "PARENT_RECEIPT_REPLAY")
    need(j("parent-audit.json")["axioms"] == original["axioms"] and len(original["axioms"]) == 23, "PARENT_AXIOMS")
    need(j("canonical-switch.json") == {"from": "41a86c919d7e69dcfe31c3e9076cbfaddc35ffe3", "to": BASE, "tree": BASE_TREE, "added_files": ["formal/KUOS/Architecture/QiC60SharedEdgeNonStrictCoherenceDescentV6_49.lean"], "existing_files_changed": 0}, "CANONICAL_SWITCH")
    need(set(zipnames) >= set(PARENT_ARCHIVES), "NESTED_INVENTORY")
    nested = []
    for n in sorted(zipnames):
        data = get(n)
        if n in PARENT_ARCHIVES:
            size, digest = PARENT_ARCHIVES[n]
            need(len(data) == size and sha(data) == digest, "NESTED_BYTES:" + n)
        nested.extend(nested_scan(data, n))
    need(len(nested) == 595, "NESTED_COUNT")
    r1 = j("r1-replay.json")
    need(r1["sha256"] == PARENT_ARCHIVES["r1-failure.zip"][1] and r1["observed_declarations"] == 8 and r1["individual_mcp_responses"] == 5 and r1["changed_lean_operation_lines"] == [44,45] and r1["changed_documentation_lines"] == [5], "R1_REPLAY")
    return s, nested

def binding():
    head = os.environ["GITHUB_SHA"]
    cur, candidate = Path("independent650"), Path("v650")
    need(git(cur, "rev-parse", "HEAD") == head and git(cur, "rev-parse", "HEAD^") == HEAD and git(cur, "rev-parse", HEAD + "^{tree}") == TREE, "INDEPENDENT_HEAD")
    need(git(candidate, "rev-parse", "HEAD") == HEAD and git(candidate, "rev-parse", "HEAD^") == BASE and git(candidate, "rev-parse", "HEAD^{tree}") == TREE and git(candidate, "rev-parse", BASE + "^{tree}") == BASE_TREE, "CANDIDATE_HEAD")
    need(set(git(cur, "diff", "--no-renames", "--name-status", HEAD, head).splitlines()) == {"A\t" + p for p in FILES}, "INDEPENDENT_APPEND_ONLY")
    for p, expected in PINS.items():
        need(git(cur, "hash-object", "--no-filters", p) == git(candidate, "hash-object", "--no-filters", p) == expected, "SOURCE_PIN:" + p)
    run, attempt = int(os.environ["GITHUB_RUN_ID"]), int(os.environ["GITHUB_RUN_ATTEMPT"])
    need(run != RUN, "SAME_RUN")
    return {"head": head, "tree": git(cur, "rev-parse", "HEAD^{tree}"), "run_id": run, "attempt": attempt, "candidate_head": HEAD, "candidate_tree": TREE}

def main():
    need(sys.argv[1:] in (["preflight"], ["compare"]), "PHASE")
    now = binding()
    temp = Path(os.environ["RUNNER_TEMP"])
    proof = temp / "qi-v650-r2-independent-proof"
    fresh = temp / "qi-v650-r2-evidence"
    archive = proof / "sandbox-original.zip"
    if sys.argv[1] == "preflight":
        proof.mkdir(exist_ok=False)
        sys.path.insert(0, str(Path("canonical").resolve()))
        from scripts import ci_verified_lean_project_cache_v1 as cache
        run = cache.api(f"actions/runs/{RUN}/attempts/1")
        jobs = cache.api(f"actions/runs/{RUN}/attempts/1/jobs?per_page=100")
        need(run["head_sha"] == HEAD and run["status"] == "completed" and run["conclusion"] == "success" and run["run_attempt"] == 1 and run["path"].split("@", 1)[0] == ".github/workflows/qi-v650-r2-sandbox.yml" and jobs["total_count"] == len(jobs["jobs"]) == 1, "SANDBOX_RUN")
        job = jobs["jobs"][0]
        steps = {x["name"]: x["conclusion"] for x in job["steps"]}
        need(job["id"] == JOB and job["head_sha"] == HEAD and job["conclusion"] == "success" and all(steps[n] == "success" for n in ("Verify v6.50 R2 fixed inputs and retained R1 failure plus original v6.49 independent archives", "Compare exact archived v6.49 Sandbox and fresh independent Lean and MCP", "Evaluate v6.50 actual intrinsic bicategory and every new declaration", "Preserve every v6.50 raw observation including failures")), "SANDBOX_STEPS")
        meta = cache.api(f"actions/artifacts/{ART}")
        w = meta["workflow_run"]
        need(meta["id"] == ART and meta["size_in_bytes"] == SIZE and meta["digest"] == "sha256:" + DIGEST and not meta["expired"] and w["id"] == RUN and w["head_sha"] == HEAD and w["repository_id"] == w["head_repository_id"] == cache.REPO_ID, "SANDBOX_ARTIFACT")
        save(proof / "sandbox-run.json", run)
        save(proof / "sandbox-jobs.json", jobs)
        save(proof / "sandbox-artifact.json", meta)
        cache.download_zip({"artifact_id": ART, "artifact_size": SIZE, "artifact_digest": DIGEST}, archive)
        need(archive.stat().st_size == SIZE and sha(archive.read_bytes()) == DIGEST, "SANDBOX_ARCHIVE_BYTES")
        with zipfile.ZipFile(archive) as z:
            names = z.namelist()
            need(len(names) == len(set(names)) == 52 and z.testzip() is None, "SANDBOX_ARCHIVE_CRC")
            old, nested = validate(z.read, RUN, 1, [n for n in names if n.endswith(".zip")])
            need(old["direct"]["olean_sha256"] == DIRECT and old["lake_import"]["olean_sha256"] == IMPORT, "SANDBOX_OLEAN_PINS")
        save(proof / "sandbox-nested-audit.json", nested)
        save(proof / "binding.json", now)
        print("QI_V650_R2_INDEPENDENT_PREFLIGHT_GREEN", flush=True)
        return
    need(json.loads((proof / "binding.json").read_bytes()) == now and archive.stat().st_size == SIZE and sha(archive.read_bytes()) == DIGEST, "INDEPENDENT_PREFLIGHT_BINDING")
    with zipfile.ZipFile(archive) as z:
        names = [n for n in z.namelist() if n.endswith(".zip")]
        freshnames = [p.relative_to(fresh).as_posix() for p in fresh.rglob("*.zip")]
        need(set(names) == set(freshnames), "INDEPENDENT_NESTED_INVENTORY")
        old, nested = validate(z.read, RUN, 1, names)
        new, new_nested = validate(lambda n: (fresh / n).read_bytes(), now["run_id"], now["attempt"], freshnames)
        need(nested == new_nested == json.loads((proof / "sandbox-nested-audit.json").read_bytes()), "NESTED_EVIDENCE_MATCH")
        need(old["direct"]["axioms"] == new["direct"]["axioms"] and old["mcp"]["axioms"] == new["mcp"]["axioms"] and old["scope"] == new["scope"], "INDEPENDENT_AXIOMS")
        for n in ("candidate-source.lean", "ParseImports.lean", "inventory.json", "inputs-before.json", "inputs-after-direct.json", "inputs-after-mcp.json", "external-mathlib-closure.json", "module/declaration-observations.json", "v649-source-before-switch.lean", "parent-independent-original.json", "canonical-switch.json", "r1-replay.json", *PARENT_ARCHIVES):
            need(z.read(n) == (fresh / n).read_bytes(), "INDEPENDENT_EVIDENCE:" + n)
        for n in ("mcp-diagnostics-full.json", *(f"mcp-verify-{i:02d}.json" for i in range(5))):
            p = "module/" + n
            need(structured(z.read(p)) == structured((fresh / p).read_bytes()), "INDEPENDENT_RAW_MCP:" + n)
        ole = Path("canonical/.lake/build/lib/lean") / (SOURCE.removeprefix("formal/").removesuffix(".lean") + ".olean")
        raw = ole.read_bytes()
        need(sha(raw) == new["lake_import"]["olean_sha256"], "FRESH_IMPORT_BYTES")
        with (proof / "fresh-import.olean").open("xb") as f:
            f.write(raw)
        receipt = dict(now, status="QI_V650_R2_INDEPENDENT_LEAN_GREEN", canonical_head=BASE, canonical_tree=BASE_TREE, source_blob=BLOB, source_sha256=SOURCE_SHA, sandbox_run_id=RUN, sandbox_job_id=JOB, sandbox_artifact_id=ART, sandbox_artifact_sha256=DIGEST, direct_audit_count=8, lake_import_audit_count=8, full_mcp_declaration_count=8, individual_mcp_theorem_count=5, axioms=new["direct"]["axioms"], fresh_direct_olean=new["direct"]["olean_sha256"], fresh_import_olean=new["lake_import"]["olean_sha256"], direct_olean_equal=old["direct"]["olean_sha256"]==new["direct"]["olean_sha256"], import_olean_equal=old["lake_import"]["olean_sha256"]==new["lake_import"]["olean_sha256"], input_stable=True, error_warning_sorryAx=[0,0,0], parent_dependency_matches=996, parent_audit_count=23, nested_archive_count=len(nested), parent_independent_archives_replayed=True, parent_raw_mcp_replayed=True, scope=SCOPE, historical_f125_concrete_transport=new["historical_f125_concrete_transport"], intrinsic_bicategory="PROVED", twelve_bicategory_laws="PROVED", r1_failure_archive_replayed=True, bundled_localization_pseudofunctor="NOT_CLAIMED", bundled_bicategory_equivalence="NOT_CLAIMED", weak_bilimit="NOT_CLAIMED", hyperdescent="NOT_CLAIMED", independent_ci=True, merge_authority=False)
        save(proof / "independent.json", receipt)
        print(json.dumps(receipt, sort_keys=True), flush=True)

if __name__ == "__main__":
    main()
