#!/usr/bin/env python3
"""Qi v6.48 independent replay of the exact R1C sandbox, including raw MCP.
New runner, unchanged candidate, append-only evidence. No merge authority.
"""
import hashlib, io, json, os, re, subprocess, sys, zipfile
from pathlib import Path

HEAD = "542a5e556a0c16e81ddee83a3045d0d5b3839d20"
TREE = "2312bfafec2e361dedf3547481be83021a1226eb"
BASE = "f2e83e0357e37e619d7fe7111d7cd754e6a9ac9b"
BASE_TREE = "12ceef9b02ff6ad240a8eac777d02131588ed4a3"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictHorizontalDescentV6_48.lean"
BLOB = "ed73a3b8d41cf66c8636cb9228af97e17b8cc5de"
SOURCE_SHA = "4f12917825312699a3193d2d1168c1249d9d25fb1bf95f9dc5b27c1fd651a217"
NS = "KUOS.Architecture.QiC60SharedEdgeV648."
RUN, JOB, ART = 47949075890, 147082069667, 16119372344
SIZE = 41190879
DIGEST = "b7e80eafe0b253f522ea3f17358c383c9845a0a07666b871e5fcf0bb39d9ce04"
DIRECT = "7e2e229bb7a3d2e604dda5c333673a5b939ce29820042dc79347fa327148c559"
IMPORT = "f57f464cadc93d136bd3885c8dcbaa92fdee846b729096b831f7cfb853cc1097"
PINS = {SOURCE: BLOB, ".github/workflows/qi-v648-r1c-sandbox.yml": "b6d70f152f13785fcf387d90a038d0638ef713e1", "scripts/qi_v648_r1c_sandbox.py": "ae293e5406a835bed963e9f600dc8ebf7c30c12f"}
FILES = {"scripts/qi_v648_r1c_independent.py", ".github/workflows/qi-v648-r1c-independent.yml"}
AX = ["Classical.choice", "Quot.sound", "propext"]
NESTED = {
    "parent-proof.zip": (28312975, "cb4c3d4e4923a6f39ad7e5d82ffa7be6099f394b6d6f5e41b11d99d79ed2ecde", 12),
    "parent-fresh.zip": (11850404, "3bbef36caabcf0e3872d63e6f95bc920477629f5c66d863da20617fa8a3ea7da", 41),
    "r1b-16116274119.zip": (189, "3c17e6f68e7d434ee2d43a382486b62e5e5c7976311f2300e7a8990713b85e60", 1),
    "r1b-16116328979.zip": (189, "f22b510c3de00d99b8c6154a362b53d717b8e439c47c335d2525479160d39e7c", 1),
}
SCOPE = "GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_HORIZONTAL_AND_UNIT_DESCENT"

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)

def sha(b):
    return hashlib.sha256(b).hexdigest()

def blob(b):
    return hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()

def git(root, *args):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

def save(p, obj):
    with p.open("x") as f:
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
    pairs = re.findall(r"'KUOS\.Architecture\.QiC60SharedEdgeV648\.(\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])", text)
    need(len(pairs) == len(dict(pairs)) == 17, "RAW_AXIOM_INVENTORY")
    return {n: sorted(x.strip() for x in a.split(",") if x.strip()) for n, a in pairs}

def nested_scan(data, path, depth=0):
    need(depth <= 12, "NESTED_DEPTH:" + path)
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        names = z.namelist()
        need(len(names) == len(set(names)) and z.testzip() is None, "NESTED_CRC:" + path)
        rows = [{"path": path, "bytes": len(data), "sha256": sha(data), "entries": len(names)}]
        for n in sorted(names):
            if n.endswith(".zip"):
                rows.extend(nested_scan(z.read(n), path + "/" + n, depth+1))
    return rows

def validate(get, expected_run, expected_attempt):
    j = lambda n: json.loads(get(n))
    s = j("sandbox.json")
    need(s["status"] == "QI_V648_R1C_SANDBOX_GREEN" and s["validation_head"] == HEAD and s["validation_tree"] == TREE and s["canonical_head"] == BASE and s["canonical_tree"] == BASE_TREE and s["source_blob"] == BLOB and s["source_sha256"] == SOURCE_SHA and s["source_line_count"] == 287 and s["declaration_count"] == 17 and s["theorem_count"] == 10 and s["run_id"] == expected_run and s["run_attempt"] == expected_attempt, "SANDBOX_SCOPE_BINDING")
    raw = get("candidate-source.lean")
    need(sha(raw) == SOURCE_SHA and blob(raw) == BLOB and len(raw.decode().splitlines()) == 287 and get("research-head.txt").decode() == HEAD + "\n", "SOURCE_BYTES")
    ds = j("inventory.json")
    names = [x["name"] for x in ds]
    thms = [x["name"] for x in ds if x["kind"] == "theorem"]
    need(len(names) == len(set(names)) == 17 and len(thms) == 10 and names == re.findall(r"(?m)^#print axioms (selectedV648\w+)\s*$", raw.decode()), "INVENTORY")
    rows = {n: ([] if n == "selectedV648Map_heq" else AX) for n in names}
    dr, lake, mc = s["direct"], s["lake_import"], s["mcp"]
    need(dr == j("module/direct.json") and lake == j("module/lake-import.json") and mc == j("module/mcp.json"), "RAW_SUMMARY_LINK")
    need(dr["passed"] and lake["passed"] and mc["passed"] and dr["exit_code"] == lake["exit_code"] == 0 and dr["issues"] == dr["missing"] == lake["issues"] == mc["errors"] == mc["full_diagnostic_axiom_issues"] == s["mcp_errors"] == [], "LEAN_MCP_ERRORS")
    dl, il = get("module/direct.log").decode(), get("module/import-audit.log").decode()
    need(not re.search(r"(?m)^.*(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ", dl + "\n" + il), "DIRECT_DIAGNOSTICS")
    need(dr["axioms"] == lake["axioms"] == mc["full_diagnostic_axioms"] == rows == audit(dl) == audit(il), "ALL_AXIOMS")
    d = structured(get("module/mcp-diagnostics-full.json"))
    need(d["success"] is True and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"] and len(d["items"]) == 17 and all(x["severity"] == "info" for x in d["items"]) and audit("\n".join(x["message"] for x in d["items"])) == rows, "MCP_FULL")
    need(mc["coverage"]["full"] == {"success": True, "partial": False, "timed_out": False, "failed_dependencies": []} and mc["axioms"] == {n: rows[n] for n in thms}, "MCP_COVERAGE")
    for i, n in enumerate(thms):
        t = structured(get(f"module/mcp-verify-{i:02d}.json"))
        need(t["warnings"] == [] and sorted(t["axioms"]) == rows[n], "MCP_THEOREM:" + n)
    obs = j("module/declaration-observations.json")
    need(len(obs) == 17 and [x["name"] for x in obs] == names and all(x["print_observed"] and x["direct"] == x["mcp"] == "standard_axioms_observed" and not x["local_diagnostics"] and any(x["name"] in t["message"] and x["print_line"] == t["line"] for t in d["items"]) for x in obs), "DECLARATION_COVERAGE")
    inputs = j("inputs-before.json")
    delta = j("input-stability-differences.json")
    need(inputs == j("inputs-after-direct.json") == j("inputs-after-mcp.json") and len(inputs["local_dependencies"]) == 994 and len(inputs["external_oleans"]) == 121 and s["input_stable"] and delta == s["input_drift"] and delta["before_to_direct"] == delta["direct_to_mcp"] == [], "INPUT_STABILITY")
    need(sha(get("module/candidate.olean")) == dr["olean_sha256"] == delta["direct_olean_before_mcp"] == delta["direct_olean_after_mcp"] and lake["olean_sha256"] == delta["import_olean_before_mcp"] == delta["import_olean_after_mcp"], "OLEAN_STABILITY")
    pre = j("preflight.json")
    need(pre == s["r1c_preflight"] and pre["head"] == HEAD and pre["run_id"] == expected_run and pre["attempt"] == expected_attempt and pre["passed"] and len(pre["checks"]) == 34 and len({c["name"] for c in pre["checks"]}) == 34 and all(c["passed"] and c["actual"] == c["expected"] for c in pre["checks"]), "PREFLIGHT_COVERAGE")
    need(s["scope"] == SCOPE and s["parent_audit_count"] == 17 and s["parent_dependency_matches"] == 994 and s["parent_nested_failures_replayed"] and s["parent_compact_and_fresh_bytes_crc"] and s["r1b_archive_bytes_crc"] and s["unchanged_r1_source"] and s["local_identity_horizontal_whiskering_exchange"] == s["localization_preservation"] == "PROVED" and s["historical_f125_concrete_transport"] == "BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and all(s[k] == "NOT_CLAIMED" for k in ("associator_unitor_coherence", "weak_bilimit", "hyperdescent")) and s["merge_authority"] is False and s["independent_ci"] is False, "MATHEMATICAL_SCOPE")
    nested = []
    for n, (size, digest, count) in NESTED.items():
        data = get(n)
        need(len(data) == size and sha(data) == digest, "NESTED_BYTES:" + n)
        rows_nested = nested_scan(data, n)
        need(rows_nested[0]["entries"] == count, "NESTED_COUNT:" + n)
        nested.extend(rows_nested)
    return s, nested

def binding():
    head = os.environ["GITHUB_SHA"]
    cur = Path("independent648")
    candidate = Path("v648")
    need(git(cur, "rev-parse", "HEAD") == head and git(cur, "rev-parse", "HEAD^") == HEAD and git(cur, "rev-parse", HEAD + "^{tree}") == TREE and git(cur, "rev-parse", BASE + "^{tree}") == BASE_TREE, "INDEPENDENT_HEAD")
    need(git(candidate, "rev-parse", "HEAD") == HEAD and git(candidate, "rev-parse", "HEAD^{tree}") == TREE, "CANDIDATE_HEAD")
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
    proof = temp / "qi-v648-r1c-independent-proof"
    fresh = temp / "qi-v648-r1c-evidence"
    archive = proof / "sandbox-original.zip"
    if sys.argv[1] == "preflight":
        proof.mkdir(exist_ok=False)
        sys.path.insert(0, str(Path("canonical").resolve()))
        from scripts import ci_verified_lean_project_cache_v1 as cache
        run = cache.api(f"actions/runs/{RUN}/attempts/1")
        jobs = cache.api(f"actions/runs/{RUN}/attempts/1/jobs?per_page=100")
        need(run["head_sha"] == HEAD and run["status"] == "completed" and run["conclusion"] == "success" and run["run_attempt"] == 1 and run["path"].split("@", 1)[0] == ".github/workflows/qi-v648-r1c-sandbox.yml" and jobs["total_count"] == len(jobs["jobs"]) == 1, "SANDBOX_RUN")
        job = jobs["jobs"][0]
        steps = {x["name"]: x["conclusion"] for x in job["steps"]}
        need(job["id"] == JOB and job["head_sha"] == HEAD and job["conclusion"] == "success" and all(steps[n] == "success" for n in ("Diagnostic preflight of every fixed input and retained R1B failure archive", "Compare independently rebuilt v6.47 declarations and actual MCP evidence", "Check v6.48 harness syntax and evaluate every new declaration with actual Lean and MCP", "Retain v6.48 R1C evidence including failures")), "SANDBOX_STEPS")
        meta = cache.api(f"actions/artifacts/{ART}")
        w = meta["workflow_run"]
        need(meta["id"] == ART and meta["size_in_bytes"] == SIZE and meta["digest"] == "sha256:" + DIGEST and not meta["expired"] and w["id"] == RUN and w["head_sha"] == HEAD and w["repository_id"] == w["head_repository_id"] == cache.REPO_ID, "SANDBOX_ARTIFACT")
        save(proof / "sandbox-run.json", run)
        save(proof / "sandbox-jobs.json", jobs)
        save(proof / "sandbox-artifact.json", meta)
        cache.download_zip({"artifact_id": ART, "artifact_size": SIZE, "artifact_digest": DIGEST}, archive)
        need(archive.stat().st_size == SIZE and sha(archive.read_bytes()) == DIGEST, "SANDBOX_ARCHIVE_BYTES")
        with zipfile.ZipFile(archive) as z:
            need(len(z.namelist()) == len(set(z.namelist())) == 64 and z.testzip() is None, "SANDBOX_ARCHIVE_CRC")
            old, nested = validate(z.read, RUN, 1)
            need(old["direct"]["olean_sha256"] == DIRECT and old["lake_import"]["olean_sha256"] == IMPORT, "SANDBOX_OLEAN_PINS")
        save(proof / "sandbox-nested-audit.json", nested)
        save(proof / "binding.json", now)
        print("QI_V648_R1C_INDEPENDENT_PREFLIGHT_GREEN", flush=True)
        return
    need(json.loads((proof / "binding.json").read_bytes()) == now and archive.stat().st_size == SIZE and sha(archive.read_bytes()) == DIGEST, "INDEPENDENT_PREFLIGHT_BINDING")
    with zipfile.ZipFile(archive) as z:
        old, nested = validate(z.read, RUN, 1)
        new, new_nested = validate(lambda n: (fresh / n).read_bytes(), now["run_id"], now["attempt"])
        need(nested == new_nested == json.loads((proof / "sandbox-nested-audit.json").read_bytes()), "NESTED_EVIDENCE_MATCH")
        need(old["direct"]["axioms"] == new["direct"]["axioms"] and old["mcp"]["axioms"] == new["mcp"]["axioms"] and old["scope"] == new["scope"], "INDEPENDENT_AXIOMS")
        for n in ("candidate-source.lean", "ParseImports.lean", "inventory.json", "inputs-before.json", "inputs-after-direct.json", "inputs-after-mcp.json", "external-mathlib-closure.json", "module/declaration-observations.json", "v647-source-before-switch.lean", "parent-independent-original.json", *NESTED):
            need(z.read(n) == (fresh / n).read_bytes(), "INDEPENDENT_EVIDENCE:" + n)
        for n in ("mcp-diagnostics-full.json", *(f"mcp-verify-{i:02d}.json" for i in range(10))):
            p = "module/" + n
            need(structured(z.read(p)) == structured((fresh / p).read_bytes()), "INDEPENDENT_RAW_MCP:" + n)
        need(old["r1c_preflight"]["checks"] == new["r1c_preflight"]["checks"], "INDEPENDENT_PREFLIGHT_RESULTS")
        ole = Path("canonical/.lake/build/lib/lean") / (SOURCE.removeprefix("formal/").removesuffix(".lean") + ".olean")
        need(sha(ole.read_bytes()) == new["lake_import"]["olean_sha256"], "FRESH_IMPORT_BYTES")
        receipt = dict(now, status="QI_V648_R1C_INDEPENDENT_LEAN_GREEN", canonical_head=BASE, canonical_tree=BASE_TREE, source_blob=BLOB, source_sha256=SOURCE_SHA, sandbox_run_id=RUN, sandbox_job_id=JOB, sandbox_artifact_id=ART, sandbox_artifact_sha256=DIGEST, direct_audit_count=17, full_mcp_declaration_count=17, individual_mcp_theorem_count=10, axioms=new["direct"]["axioms"], fresh_direct_olean=new["direct"]["olean_sha256"], fresh_import_olean=new["lake_import"]["olean_sha256"], direct_olean_equal=old["direct"]["olean_sha256"]==new["direct"]["olean_sha256"], import_olean_equal=old["lake_import"]["olean_sha256"]==new["lake_import"]["olean_sha256"], input_stable=True, error_warning_sorryAx=[0,0,0], preflight_checks=34, parent_dependency_matches=994, parent_audit_count=17, r1b_failure_replayed=True, nested_archive_count=len(nested), parent_nested_failures_replayed=True, scope=SCOPE, historical_f125_concrete_transport=new["historical_f125_concrete_transport"], associator_unitor_coherence="NOT_CLAIMED", weak_bilimit="NOT_CLAIMED", hyperdescent="NOT_CLAIMED", merge_authority=False)
        save(proof / "independent.json", receipt)
        print(json.dumps(receipt, sort_keys=True), flush=True)

if __name__ == "__main__":
    main()
