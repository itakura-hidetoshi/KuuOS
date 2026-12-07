#!/usr/bin/env python3
"""Qi v6.48 R1B: unchanged R1 Lean candidate; new launch path and fixed parent checkout.
Exact v6.47 replay and full declaration evaluation; retain R1 queued observation.
Candidate evaluation only, not independent certification or merge authority.
"""
import hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE = "f2e83e0357e37e619d7fe7111d7cd754e6a9ac9b"
TREE = "12ceef9b02ff6ad240a8eac777d02131588ed4a3"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictHorizontalDescentV6_48.lean"
BLOB = "ed73a3b8d41cf66c8636cb9228af97e17b8cc5de"
NS = "KUOS.Architecture.QiC60SharedEdgeV648."
PARENT = "0132bf54dfb7e171693b9460a3499626a8909faa"
PARENT_TREE = "8b6c2975529f773b84d064edf396a82b0370d915"
PARENT_RUN = 47813700922
PARENT_JOB = 146610340613
PARENT_BASE = "dce57c3ac431a4d6b27ebcad2e156bc770198515"
PARENT_SUBMISSION = "a008ff333a1df6c061f1d619c46b0fb706acd6d9"
PARENT_SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictHomCategoryEquivalenceV6_47.lean"
PARENT_BLOB = "bcc5c205e426b1a44132edca22e57a04e5e26f29"
PARENT_SOURCE_SHA = "499a33e89059dd6e60f597a5f8b8587fef24fe691f3c9118a3d8126142a49e47"
PARENT_IMPORT = "9dec7217c2397c9b9617aece04c498ddd8e6d0331b9264231d20ffadd7935b5a"
PARENT_DIRECT = "ae723597dfe37b2df22b45f5cc9871f245a78aae9ead684cb946697fc049e4f7"
R1 = "5a663f653e89f8e74ff98a3a14c9ed173442b22a"
R1_TREE = "f3ce47bc38121ee38d42e5f7c16a855910402fd6"
R1_RUN = 47899540268
R1_FILES = {SOURCE, "scripts/qi_v648_r1_sandbox.py", ".github/workflows/qi-v648-r1-sandbox.yml"}
RETRY_FILES = {"scripts/qi_v648_r1b_sandbox.py", ".github/workflows/qi-v648-r1b-sandbox.yml"}
FILES = R1_FILES | RETRY_FILES
EXTRA = "Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo"
AX = {"Classical.choice", "Quot.sound", "propext"}
ARCHIVES = {
    "parent-proof": (16063421115, 28312975, "cb4c3d4e4923a6f39ad7e5d82ffa7be6099f394b6d6f5e41b11d99d79ed2ecde"),
    "parent-fresh": (16061534514, 11850404, "3bbef36caabcf0e3872d63e6f95bc920477629f5c66d863da20617fa8a3ea7da"),
}
LARGE = {
    "parent-full": (16062392950, 4191230106, "c4a15ebb0d3883a472c3382779d9ddd744c770a881077727aa5a707134f6961e"),
    "parent-r2": (16063465896, 4182177825, "7a53c2c47d7d5e270e1a3870cfe5b8e457decbf3a0fb8a5eb7d6769e35fe0c96"),
}

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)

def git(root, *args):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

def sha(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def save(p, obj):
    with p.open("x") as f:
        json.dump(obj, f, sort_keys=True, ensure_ascii=False)
        f.write("\n")

def read(p):
    return json.loads(p.read_bytes())

def evaluate_mcp(root,source,ds,dest,dr,client,s):
    r,need,save=s.r,s.need,s.save
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV648\w+)\s*$",txt)}
    coverage={};errors=[];printed={};printissues=[];items=[];mp={};raw_thms={}
    try:
        res=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":source,"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":1050}})
        save(dest/"mcp-diagnostics-full.json",res)
        d=r.structured(res);coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        items=d["items"];printed,printissues=r.audit("\n".join(x["message"] for x in items),NS,names)
        need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_FULL_SOURCE_INCOMPLETE")
        need(all(any(n in x["message"] and x["line"]==printlines[n] for x in items) for n in names),"MCP_DECLARATIONS_UNOBSERVED")
        need(printed==dr["axioms"] and printissues==dr["issues"],"MCP_DIRECT_AXIOM_MISMATCH")
        need(d["success"] is True and dr["passed"] and all(x["severity"] not in ("error","warning") for x in items),"MCP_FULL_SOURCE_FAILURE")
    except Exception as exc:
        errors.append(["full_diagnostics",str(exc)])
    # Do not suppress individual observations merely because an earlier
    # declaration failed. Retain all returned raw responses.
    for i,n in enumerate(thms):
        try:
            ans=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":source,"theorem_name":NS+n,"scan_source":False}})
            save(dest/f"mcp-verify-{i:02d}.json",ans)
            d=r.structured(ans);ax=r.normalized(d.get("axioms"))
            raw_thms[n]={"axioms":ax,"warnings":d.get("warnings")}
            need(n in dr["axioms"] and d.get("warnings")==[] and ax==dr["axioms"][n],"MCP_THEOREM_AXIOMS")
            mp[n]=ax
        except Exception as exc:
            errors.append([n,str(exc)])
    observations=[]
    for i,decl in enumerate(ds):
        n=decl["name"];end=ds[i+1]["line"]-1 if i+1<len(ds) else min(printlines.values())-1
        seen=any(n in x["message"] and x["line"]==printlines[n] for x in items)
        related=[x for x in items if decl["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        observations.append(dict(decl,end_line=end,print_line=printlines[n],print_observed=seen,
            direct="standard_axioms_observed" if n in dr["axioms"] else "blocked_or_unobserved",
            mcp="standard_axioms_observed" if n in printed and not related else ("diagnostic_observed" if related else ("blocked_observed" if seen else "unobserved")),
            local_diagnostics=related,individual_theorem=raw_thms.get(n)))
    save(dest/"declaration-observations.json",observations)
    print("QI_V648_DECLARATION_OBSERVATIONS",json.dumps(observations,sort_keys=True,ensure_ascii=False),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result);return result



def main():
    head = os.environ["GITHUB_SHA"]
    root = Path("canonical").resolve()
    cur = Path("v648").resolve()
    out = Path(os.environ["RUNNER_TEMP"]) / "qi-v648-r1b-evidence"
    out.mkdir(exist_ok=True)
    (out / "research-head.txt").write_text(head + "\n")
    need(git(cur, "rev-parse", "HEAD") == head and git(cur, "rev-parse", "HEAD^") == R1 and git(cur, "rev-parse", "HEAD~2") == BASE and git(cur, "rev-parse", BASE + "^{tree}") == TREE and git(cur, "rev-parse", R1 + "^{tree}") == R1_TREE, "CANDIDATE_BINDING")
    need(set(git(cur, "diff", "--name-status", BASE, R1).splitlines()) == {"A\t" + x for x in R1_FILES}, "R1_APPEND_ONLY")
    need(set(git(cur, "diff", "--name-status", R1, head).splitlines()) == {"A\t" + x for x in RETRY_FILES}, "R1B_APPEND_ONLY")
    need(set(git(cur, "diff", "--name-status", BASE, head).splitlines()) == {"A\t" + x for x in FILES}, "APPEND_ONLY")
    need(git(cur, "hash-object", SOURCE) == git(cur, "rev-parse", R1 + ":" + SOURCE) == BLOB, "UNCHANGED_CANDIDATE_BLOB")
    need(git(cur, "hash-object", "scripts/qi_v648_r1_sandbox.py") == "6632eabf346dd3d59f534875944f8b828c7ba3da" and git(cur, "hash-object", ".github/workflows/qi-v648-r1-sandbox.yml") == "ba92224af777474bd25a47fc32a34aafed6128f7", "R1_HARNESS_PRESERVED")
    need(int(os.environ["GITHUB_RUN_ID"]) != R1_RUN, "NEW_RUN_REQUIRED")
    raw = (cur / SOURCE).read_bytes()
    (out / "candidate-source.lean").write_bytes(raw)
    for d in ("history/scripts", "candidate/scripts", "submission/scripts", "v646/scripts", "current646/scripts", "v647/scripts", "v647r3/scripts", "independent647/scripts", "canonical"):
        sys.path.insert(0, str(Path(d).resolve()))
    import qi_v643_r1b_sandbox as s
    import qi_v647_r3_independent as ind
    from scripts import ci_verified_lean_project_cache_v1 as cache
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, tool_map, DISABLED_DURING_PROBE, server_version
    p, r = s.p, s.r
    prior_run = cache.api(f"actions/runs/{R1_RUN}/attempts/1")
    prior_jobs = cache.api(f"actions/runs/{R1_RUN}/attempts/1/jobs?per_page=100")
    need(prior_run["id"] == R1_RUN and prior_run["head_sha"] == R1 and prior_run["run_attempt"] == 1 and prior_run["path"].split("@", 1)[0] == ".github/workflows/qi-v648-r1-sandbox.yml", "R1_RUN_BINDING")
    save(out / "r1-run-reobserved.json", prior_run)
    save(out / "r1-jobs-reobserved.json", prior_jobs)
    save(out / "r1-startup-observation.json", {"run_id": R1_RUN, "head": R1, "tree": R1_TREE, "observed_before_retry": {"status": "queued", "job_count": 0, "updated_at": "2026-12-07T19:12:25Z"}, "reobserved_status": prior_run["status"], "reobserved_job_count": prior_jobs["total_count"], "root_cause": "UNCONFIRMED", "lean_candidate_unchanged": True, "parent_checkout_repair": {"old": "github.sha", "new": PARENT}})
    need(git(root, "rev-parse", "HEAD") == PARENT_BASE, "PARENT_REPLAY_BASE")
    need(git(Path("independent647"), "rev-parse", "HEAD") == PARENT and git(Path("independent647"), "rev-parse", "HEAD^{tree}") == PARENT_TREE, "PARENT_FIXED_HEAD")
    run = cache.api("actions/runs/" + str(PARENT_RUN))
    jobs = cache.api(f"actions/runs/{PARENT_RUN}/attempts/1/jobs?per_page=100")
    need(run["head_sha"] == PARENT and run["status"] == "completed" and run["conclusion"] == "success" and run["run_attempt"] == 1 and jobs["total_count"] == len(jobs["jobs"]) == 1, "PARENT_RUN")
    job = jobs["jobs"][0]
    need(job["id"] == PARENT_JOB and job["head_sha"] == PARENT and job["conclusion"] == "success", "PARENT_JOB")
    steps = {x["name"]: x["conclusion"] for x in job["steps"]}
    need(steps["Compare independently rebuilt v6.47 declarations and actual MCP evidence"] == "success" and steps["Retain independent v6.47 exact archive and comparison proof including failures"] == "success", "PARENT_STEPS")
    save(out / "parent-run.json", run)
    save(out / "parent-jobs.json", jobs)
    for key, (aid, size, digest) in dict(ARCHIVES, **LARGE).items():
        meta = cache.api(f"actions/artifacts/{aid}")
        w = meta["workflow_run"]
        need(meta["id"] == aid and meta["size_in_bytes"] == size and meta["digest"] == "sha256:" + digest and not meta["expired"] and w["id"] == PARENT_RUN and w["head_sha"] == PARENT and w["repository_id"] == w["head_repository_id"] == cache.REPO_ID, "PARENT_ARTIFACT:" + key)
        save(out / (key + "-metadata.json"), meta)
        if key in ARCHIVES:
            path = out / (key + ".zip")
            cache.download_zip({"artifact_id": aid, "artifact_size": size, "artifact_digest": digest}, path)
            need(path.stat().st_size == size and sha(path) == digest, "PARENT_ARCHIVE_BYTES:" + key)
            with zipfile.ZipFile(path) as z:
                need(len(z.namelist()) == len(set(z.namelist())) and z.testzip() is None, "PARENT_ARCHIVE_CRC:" + key)
    proof = Path(os.environ["RUNNER_TEMP"]) / "qi-v647-r3-independent-proof"
    fresh = Path(os.environ["RUNNER_TEMP"]) / "qi-v647-r3-evidence"
    with zipfile.ZipFile(out / "parent-proof.zip") as z:
        original = json.loads(z.read("independent.json"))
        replay = read(proof / "independent.json")
        keys = set(original) - {"run_id", "attempt"}
        need(set(original) == set(replay) and all(original[k] == replay[k] for k in keys), "PARENT_INDEPENDENT_RECEIPT_REPLAY")
        need(original["head"] == PARENT and original["run_id"] == PARENT_RUN and original["status"] == "QI_V647_R3_INDEPENDENT_LEAN_GREEN" and original["direct_audit_count"] == 17 and original["full_mcp_declaration_count"] == 17 and original["individual_mcp_theorem_count"] == 5 and original["fresh_direct_olean"] == PARENT_DIRECT and original["fresh_import_olean"] == PARENT_IMPORT and original["error_warning_sorryAx"] == [0, 0, 0] and original["merge_authority"] is False, "PARENT_INDEPENDENT_SCOPE")
        for name in ("success.zip", "attempt1.zip", "r1-replay.zip"):
            need(z.read(name) == (proof / name).read_bytes(), "PARENT_NESTED_ARCHIVE:" + name)
    with zipfile.ZipFile(out / "parent-fresh.zip") as z:
        before = ind.validate(z.read)
        after = ind.validate(lambda n: (fresh / n).read_bytes())
        need(before["direct"]["axioms"] == after["direct"]["axioms"] == original["axioms"] and before["mcp"]["axioms"] == after["mcp"]["axioms"] and before["scope"] == after["scope"], "PARENT_FRESH_AXIOMS")
        for n in ("r1-failed.zip", "r2-failed.zip", "r1-replay.json", "r2-failure.json", "parser-restoration.json", "validation/candidate-source.lean", "validation/ParseImports.lean", "validation/inventory.json", "validation/inputs-before.json", "validation/module/declaration-observations.json"):
            need(z.read(n) == (fresh / n).read_bytes(), "PARENT_FRESH_BYTES:" + n)
        for n in ("mcp-diagnostics-full.json", *(f"mcp-verify-{i:02d}.json" for i in range(5))):
            name = "validation/module/" + n
            need(ind.structured(z.read(name)) == ind.structured((fresh / name).read_bytes()), "PARENT_RAW_MCP:" + name)
    save(out / "parent-independent-original.json", original)
    save(out / "parent-independent-replay.json", replay)
    prior = read(fresh / "validation/inputs-before.json")
    need(len(prior["local_dependencies"]) == 993 and prior == read(fresh / "validation/inputs-after-direct.json") == read(fresh / "validation/inputs-after-mcp.json"), "PARENT_INPUTS")
    parent_src = root / PARENT_SOURCE
    parent_ole = root / ".lake/build/lib/lean" / (p.module(PARENT_SOURCE).replace(".", "/") + ".olean")
    need(r.blob(parent_src.read_bytes()) == PARENT_BLOB and sha(parent_src) == PARENT_SOURCE_SHA and sha(parent_ole) == PARENT_IMPORT, "PARENT_EXACT_BYTES")
    subprocess.run(["git", "fetch", "--no-tags", "--depth=2", "origin", BASE], cwd=root, check=True)
    need(git(root, "rev-parse", BASE + "^{tree}") == TREE and git(root, "rev-parse", BASE + "^1") == PARENT_BASE and git(root, "rev-parse", BASE + "^2") == PARENT_SUBMISSION and git(root, "diff", "--name-status", PARENT_BASE, BASE) == "A\t" + PARENT_SOURCE, "CANONICAL_SWITCH")
    stat = parent_src.stat()
    saved = out / "v647-source-before-switch.lean"
    need(not saved.exists(), "NO_OVERWRITE")
    parent_src.rename(saved)
    subprocess.run(["git", "checkout", "--detach", BASE], cwd=root, check=True)
    need(git(root, "rev-parse", "HEAD") == BASE and git(root, "rev-parse", "HEAD^{tree}") == TREE and parent_src.read_bytes() == saved.read_bytes() and sha(parent_ole) == PARENT_IMPORT, "CANONICAL_PARENT_SOURCE")
    os.utime(parent_src, ns=(stat.st_atime_ns, stat.st_mtime_ns))
    save(out / "canonical-switch.json", {"from": PARENT_BASE, "to": BASE, "tree": TREE, "added_files": [PARENT_SOURCE], "existing_files_changed": 0})
    txt = raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC", without_comments_strings(txt)), "FORBIDDEN_TOKEN")
    ds = p.inventory(txt, 648)
    names = [d["name"] for d in ds]
    thms = [d["name"] for d in ds if d["kind"] == "theorem"]
    need(len(names) == len(set(names)) == 17 and names == re.findall(r"(?m)^#print axioms ([sS]electedV648\w+)\s*$", txt) and len(thms) == 10, "INVENTORY")
    save(out / "inventory.json", ds)
    r.BASE = BASE
    r.TREE = TREE
    r.PARENT = p.module(PARENT_SOURCE)
    r.PARENT_BLOB = PARENT_BLOB
    r.PARENT_SOURCE_SHA = PARENT_SOURCE_SHA
    r.EXTRA_IMPORTS = [EXTRA]
    paths, external = r.prepare_dependencies(root, out)
    plan = read(out / "dependency-closure-plan.json")
    rec = read(out / "dependency-recovery.json")
    expected = dict(prior["local_dependencies"])
    expected[r.PARENT] = {"source": PARENT_SOURCE_SHA, "olean": PARENT_IMPORT}
    need(len(paths) == len(expected) == 994 and set(paths) == set(expected) and rec["affected"] == rec["unexpected_project_rebuilds"] == rec["changed_reusable_oleans"] == rec["remaining_missing"] == [], "EXACT_PARENT_CLOSURE")
    extpaths = {m: Path(plan["external_paths"][m]) for m in external}
    extclosure = s.external_closure(root, out, prior["external_mathlib_closure"])
    pa = out / "parent-audit.lean"
    rows = original["axioms"]
    pa.write_text("import " + r.PARENT + "\n" + "".join("#print axioms " + "KUOS.Architecture.QiC60SharedEdgeV647." + n + "\n" for n in rows))
    rc, log, dt = r.direct(root, pa, out / "parent-audit.log")
    audit, issues = r.audit(log, "KUOS.Architecture.QiC60SharedEdgeV647.", list(rows))
    need(rc == 0 and not issues and not re.search(p.SEVERITY, log) and audit == rows and len(audit) == 17, "PARENT_FRESH_AXIOMS")
    save(out / "parent-audit.json", {"axioms": audit, "seconds": dt})
    target = root / SOURCE
    need(not target.exists(), "CANDIDATE_SOURCE_OVERWRITE")
    with target.open("xb") as f:
        f.write(raw)
    def snapshot():
        return {"sources": {SOURCE: sha(target)}, "pins": {k: sha(root / k) for k in ("lean-toolchain", "lake-manifest.json", "lakefile.toml")}, "local_dependencies": {k: {"source": sha(a), "olean": sha(b)} for k, (a, b) in sorted(paths.items())}, "external_oleans": {k: sha(v) for k, v in extpaths.items()}, "external_imports": sorted(external), "external_mathlib_closure": extclosure()}
    before = snapshot()
    save(out / "inputs-before.json", before)
    need(before["local_dependencies"] == expected and before["pins"] == prior["pins"] and before["external_mathlib_closure"] == prior["external_mathlib_closure"] and all(before["external_oleans"].get(k) == v for k, v in prior["external_oleans"].items()) and set(before["external_imports"]) - set(prior["external_imports"]) <= {EXTRA}, "INHERITED_INPUT_BYTES")
    p.NS = NS
    dest = out / "module"
    ole = root / ".lake/build/lib/lean" / (p.module(SOURCE).replace(".", "/") + ".olean")
    need(not ole.exists(), "CANDIDATE_OLEAN_OVERWRITE")
    dr = p.direct_eval(root, target, ds, dest, dest / "candidate.olean")
    imp = p.build_import(root, SOURCE, dest, ds, dr["axioms"]) if dr["passed"] else {"passed": False, "reason": "DIRECT_FAILED"}
    def opt(path):
        return sha(path) if path.is_file() else None
    dh, ih = opt(dest / "candidate.olean"), opt(ole)
    middle = snapshot()
    save(out / "inputs-after-direct.json", middle)
    launch = ["uvx", "--from", "lean-lsp-mcp==" + r.MCP, "lean-lsp-mcp", "--transport", "stdio"]
    env = {"LEAN_PROJECT_PATH": str(root), "LEAN_LOG_LEVEL": "NONE", "LEAN_MCP_DISABLED_TOOLS": DISABLED_DURING_PROBE, "LEAN_MCP_SCRATCH_SLOTS": "1"}
    client, mr, errors = None, None, []
    start = time.monotonic()
    try:
        server_version(launch[:-2], root)
        client = MCPClient(launch, cwd=root, env=env, timeout_seconds=1150)
        init = client.request("initialize", {"protocolVersion": PROTOCOL_VERSION, "capabilities": {}, "clientInfo": {"name": "Qi-v648-R1B", "version": "1"}})
        save(out / "mcp-initialize.json", init)
        need(init["result"]["serverInfo"]["version"] == r.MCP, "MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages", "lean_verify"} <= set(tool_map(client.request("tools/list"))), "MCP_TOOLS")
        mr = evaluate_mcp(root, SOURCE, ds, dest, dr, client, s)
    except Exception as exc:
        errors.append(str(exc))
    finally:
        if client is not None:
            try:
                client.close()
            except Exception as exc:
                errors.append(str(exc))
    last = snapshot()
    save(out / "inputs-after-mcp.json", last)
    delta = {"before_to_direct": p.differences(before, middle), "direct_to_mcp": p.differences(middle, last), "direct_olean_before_mcp": dh, "direct_olean_after_mcp": opt(dest / "candidate.olean"), "import_olean_before_mcp": ih, "import_olean_after_mcp": opt(ole)}
    save(out / "input-stability-differences.json", delta)
    stable = before == middle == last and dh == delta["direct_olean_after_mcp"] and ih == delta["import_olean_after_mcp"]
    ok = dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and set(dr["axioms"]) == set(names) and all(set(a) <= AX for a in dr["axioms"].values())
    receipt = {"status": "QI_V648_R1B_SANDBOX_GREEN" if ok else "HOLD", "canonical_head": BASE, "canonical_tree": TREE, "validation_head": head, "validation_tree": git(cur, "rev-parse", "HEAD^{tree}"), "run_id": int(os.environ["GITHUB_RUN_ID"]), "run_attempt": int(os.environ["GITHUB_RUN_ATTEMPT"]), "source": SOURCE, "source_blob": BLOB, "source_sha256": sha(target), "source_line_count": len(txt.splitlines()), "declaration_count": len(names), "theorem_count": len(thms), "direct": dr, "lake_import": imp, "mcp": mr, "mcp_errors": errors, "mcp_seconds": time.monotonic() - start, "input_stable": stable, "input_drift": delta, "parent_audit_count": len(audit), "parent_dependency_matches": len(expected), "parent_independent_run": PARENT_RUN, "r1_run": R1_RUN, "r1_head": R1, "unchanged_r1_source": True, "r1_startup_cause": "UNCONFIRMED", "fixed_parent_checkout": PARENT, "parent_compact_and_fresh_bytes_crc": True, "parent_large_archives_metadata_only": True, "parent_nested_failures_replayed": True, "scope": "GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_HORIZONTAL_AND_UNIT_DESCENT", "local_identity_horizontal_whiskering_exchange": "PROVED" if ok else "NOT_CERTIFIED", "localization_preservation": "PROVED" if ok else "NOT_CERTIFIED", "associator_unitor_coherence": "NOT_CLAIMED", "weak_bilimit": "NOT_CLAIMED", "hyperdescent": "NOT_CLAIMED", "historical_f125_concrete_transport": "BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS", "independent_ci": False, "merge_authority": False}
    save(out / "sandbox.json", receipt)
    print(json.dumps(receipt, sort_keys=True, ensure_ascii=False), flush=True)
    return 0 if ok else 2

if __name__ == "__main__":
    sys.exit(main())
