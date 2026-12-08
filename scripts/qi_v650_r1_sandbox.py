#!/usr/bin/env python3
"""Qi v6.50 R1: intrinsic non-strict bicategory candidate.
Replay exact v6.49 independent certification and inherited failures;
bind the canonical source, retain raw direct Lean, Lake and actual MCP.
No merge authority or bicategory equivalence claim.
"""
import json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE = "58d5210b3f70e9b97f978aec1600d013f3ac3281"
TREE = "8fa89a57f02ec1d84f257355ed050368d313ff2c"
PARENT_BASE = "41a86c919d7e69dcfe31c3e9076cbfaddc35ffe3"
PARENT_SUBMISSION = "98226e9bebf223297c1000dca7e872f7a8fca116"
PARENT = "a11fbc51f2fe89de80675610bd31ab55b8d8d506"
PARENT_TREE = "2c2fd914bf2e05669ae174e967be2f574e8e070d"
PARENT_RUN = 47984723258
PARENT_JOB = 147202260960
PARENT_SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictCoherenceDescentV6_49.lean"
PARENT_BLOB = "86e3372d6615e0810823e0f9afae9ddaac04298d"
PARENT_SHA = "6ced1cb033dec38ee506438efe30cd869ab3b2a0b5c4b59a5f09d43f47a5ba6a"
PARENT_IMPORT = "801056795e332c5f9124648d6de6cfc80485b4ab643670631fbff829d914c126"
PARENT_DIRECT = "d39208f26cdd083e8ea3aa7108ce0fc741325f3d0ce3cd34116f90178198361f"
ARCHIVES = {
    "parent-proof": (16138771258, 83580090, "e4bddad805ace7f6be76103700bd152bdd42c33255538aa10cd78395fa93d389"),
    "parent-fresh": (16138134040, 83424847, "2cd4aac146a17a37403775e2e0de4c514def4505e48b058a6c40d29fab9dd9ac"),
}
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictBicategoryV6_50.lean"
BLOB = "8e8bcfec843872327f0acb2927fac212524f5cee"
FILES = {SOURCE, "scripts/qi_v650_r1_sandbox.py", ".github/workflows/qi-v650-r1-sandbox.yml"}
NS = "KUOS.Architecture.QiC60SharedEdgeV650."
EXTRA = "Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo"
AX = {"Classical.choice", "Quot.sound", "propext"}

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)

def git(root, *args):
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()

def sha(p):
    import hashlib
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def save(p, obj):
    with p.open("x") as f:
        json.dump(obj, f, sort_keys=True, ensure_ascii=False)
        f.write("\n")

def read(p):
    return json.loads(p.read_bytes())

def binding():
    cur = Path("v650").resolve()
    head = os.environ["GITHUB_SHA"]
    need(git(cur, "rev-parse", "HEAD") == head and git(cur, "rev-parse", "HEAD^") == BASE, "CANDIDATE_HEAD")
    need(git(cur, "rev-parse", BASE + "^{tree}") == TREE and git(cur, "rev-parse", BASE + "^1") == PARENT_BASE and git(cur, "rev-parse", BASE + "^2") == PARENT_SUBMISSION, "CANONICAL_TREE_AND_PARENTS")
    need(set(git(cur, "diff", "--no-renames", "--name-status", BASE, head).splitlines()) == {"A\t" + x for x in FILES}, "APPEND_ONLY")
    need(git(cur, "hash-object", SOURCE) == BLOB and git(cur, "hash-object", PARENT_SOURCE) == PARENT_BLOB and sha(cur / PARENT_SOURCE) == PARENT_SHA, "SOURCE_BLOBS")
    need(git(Path("independent649"), "rev-parse", "HEAD") == PARENT and git(Path("independent649"), "rev-parse", "HEAD^{tree}") == PARENT_TREE, "INDEPENDENT_PARENT")
    return {"head": head, "tree": git(cur, "rev-parse", "HEAD^{tree}"), "run": int(os.environ["GITHUB_RUN_ID"]), "attempt": int(os.environ["GITHUB_RUN_ATTEMPT"]), "candidate_blob": BLOB}

def outpath():
    return Path(os.environ["RUNNER_TEMP"]) / "qi-v650-r1-evidence"

def preflight():
    out = outpath()
    out.mkdir(exist_ok=True)
    (out / "research-head.txt").write_text(os.environ["GITHUB_SHA"] + "\n")
    now = binding()
    sys.path.insert(0, str(Path("canonical").resolve()))
    sys.path.insert(0, str(Path("independent649/scripts").resolve()))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    import qi_v649_r1_independent as ind
    run = cache.api(f"actions/runs/{PARENT_RUN}/attempts/1")
    jobs = cache.api(f"actions/runs/{PARENT_RUN}/attempts/1/jobs?per_page=100")
    need(run["head_sha"] == PARENT and run["status"] == "completed" and run["conclusion"] == "success" and run["run_attempt"] == 1 and jobs["total_count"] == len(jobs["jobs"]) == 1, "PARENT_RUN")
    job = jobs["jobs"][0]
    need(job["id"] == PARENT_JOB and job["head_sha"] == PARENT and job["conclusion"] == "success", "PARENT_JOB")
    save(out / "parent-run.json", run)
    save(out / "parent-jobs.json", jobs)
    for key, (aid, size, digest) in ARCHIVES.items():
        meta = cache.api(f"actions/artifacts/{aid}")
        w = meta["workflow_run"]
        need(meta["id"] == aid and meta["size_in_bytes"] == size and meta["digest"] == "sha256:" + digest and not meta["expired"] and w["id"] == PARENT_RUN and w["head_sha"] == PARENT and w["repository_id"] == w["head_repository_id"] == cache.REPO_ID, "PARENT_ARTIFACT:" + key)
        save(out / (key + "-metadata.json"), meta)
        path = out / (key + ".zip")
        cache.download_zip({"artifact_id": aid, "artifact_size": size, "artifact_digest": digest}, path)
        need(path.stat().st_size == size and sha(path) == digest, "PARENT_BYTES:" + key)
        with zipfile.ZipFile(path) as z:
            need(len(z.namelist()) == len(set(z.namelist())) and z.testzip() is None, "PARENT_CRC:" + key)
    with zipfile.ZipFile(out / "parent-proof.zip") as z, zipfile.ZipFile(out / "parent-fresh.zip") as fresh:
        original = json.loads(z.read("independent.json"))
        s, nested = ind.validate(fresh.read, PARENT_RUN, 1, [n for n in fresh.namelist() if n.endswith(".zip")])
        need(original["head"] == PARENT and original["tree"] == PARENT_TREE and original["run_id"] == PARENT_RUN and original["status"] == "QI_V649_R1_INDEPENDENT_LEAN_GREEN" and original["source_blob"] == PARENT_BLOB and original["source_sha256"] == PARENT_SHA and original["fresh_direct_olean"] == PARENT_DIRECT and original["fresh_import_olean"] == PARENT_IMPORT and original["axioms"] == s["direct"]["axioms"] and original["direct_audit_count"] == original["full_mcp_declaration_count"] == 23 and original["individual_mcp_theorem_count"] == 20 and original["error_warning_sorryAx"] == [0, 0, 0] and original["merge_authority"] is False, "PARENT_INDEPENDENT_RECEIPT")
        need(len(nested) == original["nested_archive_count"] == 147 and nested == json.loads(z.read("sandbox-nested-audit.json")), "PARENT_NESTED")
        need(ind.sha(z.read("fresh-import.olean")) == PARENT_IMPORT, "PARENT_IMPORT_BYTES")
        need(len(z.read("sandbox-original.zip")) == ind.SIZE and ind.sha(z.read("sandbox-original.zip")) == ind.DIGEST, "PARENT_EMBEDDED_SANDBOX")
        save(out / "parent-independent-original.json", original)
    save(out / "preflight.json", now)
    print("QI_V650_R1_PREFLIGHT_GREEN", flush=True)

def evaluate_mcp(root,source,ds,dest,dr,client,s):
    r,need,save=s.r,s.need,s.save
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV650\w+)\s*$",txt)}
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
    print("QI_V650_DECLARATION_OBSERVATIONS",json.dumps(observations,sort_keys=True,ensure_ascii=False),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result);return result




def main():
    root = Path("canonical").resolve()
    cur = Path("v650").resolve()
    out = outpath()
    now = binding()
    need(read(out / "preflight.json") == now, "PREFLIGHT_RUN_BINDING")
    for key, (_, size, digest) in ARCHIVES.items():
        a = out / (key + ".zip")
        need(a.stat().st_size == size and sha(a) == digest, "PARENT_ARCHIVE_STABILITY:" + key)
    for d in ("history/scripts", "candidate/scripts", "submission/scripts", "v646/scripts", "current646/scripts", "v647/scripts", "v647r3/scripts", "independent647/scripts", "v648/scripts", "independent648/scripts", "v649/scripts", "independent649/scripts", "canonical"):
        sys.path.insert(0, str(Path(d).resolve()))
    import qi_v643_r1b_sandbox as s
    import qi_v649_r1_independent as ind
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, tool_map, DISABLED_DURING_PROBE, server_version
    p, r = s.p, s.r
    fresh = Path(os.environ["RUNNER_TEMP"]) / "qi-v649-r1-evidence"
    proof = Path(os.environ["RUNNER_TEMP"]) / "qi-v649-r1-independent-proof"
    original = read(out / "parent-independent-original.json")
    replay = read(proof / "independent.json")
    keys = set(original) - {"run_id", "attempt"}
    need(set(original) == set(replay) and all(original[k] == replay[k] for k in keys), "PARENT_INDEPENDENT_RECEIPT_REPLAY")
    with zipfile.ZipFile(out / "parent-proof.zip") as z:
        need(z.read("sandbox-original.zip") == (proof / "sandbox-original.zip").read_bytes() and z.read("sandbox-nested-audit.json") == (proof / "sandbox-nested-audit.json").read_bytes(), "PARENT_NESTED_REPLAY")
    with zipfile.ZipFile(out / "parent-fresh.zip") as z:
        names = [n for n in z.namelist() if n.endswith(".zip")]
        freshnames = [p.relative_to(fresh).as_posix() for p in fresh.rglob("*.zip")]
        need(set(names) == set(freshnames), "PARENT_FRESH_NESTED_INVENTORY")
        old, old_nested = ind.validate(z.read, PARENT_RUN, 1, names)
        new, new_nested = ind.validate(lambda n: (fresh / n).read_bytes(), now["run"], now["attempt"], freshnames)
        need(old_nested == new_nested and old["direct"]["axioms"] == new["direct"]["axioms"] == original["axioms"], "PARENT_FRESH_REPLAY")
        for n in ("candidate-source.lean", "ParseImports.lean", "inventory.json", "inputs-before.json", "inputs-after-direct.json", "inputs-after-mcp.json", "module/declaration-observations.json", "external-mathlib-closure.json", *ind.PARENT_ARCHIVES):
            need(z.read(n) == (fresh / n).read_bytes(), "PARENT_FRESH_BYTES:" + n)
        for n in ("mcp-diagnostics-full.json", *(f"mcp-verify-{i:02d}.json" for i in range(20))):
            name = "module/" + n
            need(ind.structured(z.read(name)) == ind.structured((fresh / name).read_bytes()), "PARENT_RAW_MCP:" + name)
    save(out / "parent-independent-replay.json", replay)
    prior = read(fresh / "inputs-before.json")
    need(len(prior["local_dependencies"]) == 995 and prior == read(fresh / "inputs-after-direct.json") == read(fresh / "inputs-after-mcp.json"), "PARENT_INPUTS")
    parent_src = root / PARENT_SOURCE
    parent_ole = root / ".lake/build/lib/lean" / (p.module(PARENT_SOURCE).replace(".", "/") + ".olean")
    need(git(root, "rev-parse", "HEAD") == PARENT_BASE and r.blob(parent_src.read_bytes()) == PARENT_BLOB and sha(parent_src) == PARENT_SHA and sha(parent_ole) == PARENT_IMPORT, "PARENT_EXACT_BYTES")
    subprocess.run(["git", "fetch", "--no-tags", "--depth=2", "origin", BASE], cwd=root, check=True)
    need(git(root, "rev-parse", BASE + "^{tree}") == TREE and git(root, "rev-parse", BASE + "^1") == PARENT_BASE and git(root, "rev-parse", BASE + "^2") == PARENT_SUBMISSION and git(root, "diff", "--name-status", PARENT_BASE, BASE) == "A\t" + PARENT_SOURCE, "CANONICAL_SWITCH")
    stat = parent_src.stat()
    saved = out / "v649-source-before-switch.lean"
    need(not saved.exists(), "NO_OVERWRITE")
    parent_src.rename(saved)
    subprocess.run(["git", "checkout", "--detach", BASE], cwd=root, check=True)
    need(git(root, "rev-parse", "HEAD") == BASE and git(root, "rev-parse", "HEAD^{tree}") == TREE and parent_src.read_bytes() == saved.read_bytes() and sha(parent_ole) == PARENT_IMPORT, "CANONICAL_PARENT_SOURCE")
    os.utime(parent_src, ns=(stat.st_atime_ns, stat.st_mtime_ns))
    save(out / "canonical-switch.json", {"from": PARENT_BASE, "to": BASE, "tree": TREE, "added_files": [PARENT_SOURCE], "existing_files_changed": 0})
    raw = (cur / SOURCE).read_bytes()
    (out / "candidate-source.lean").write_bytes(raw)
    txt = raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC", without_comments_strings(txt)), "FORBIDDEN_TOKEN")
    ds = p.inventory(txt, 650)
    names = [d["name"] for d in ds]
    thms = [d["name"] for d in ds if d["kind"] == "theorem"]
    need(len(names) == len(set(names)) == 8 and names == re.findall(r"(?m)^#print axioms ([sS]electedV650\w+)\s*$", txt) and len(thms) == 5 and len(txt.splitlines()) == 127, "INVENTORY")
    save(out / "inventory.json", ds)
    r.BASE, r.TREE = BASE, TREE
    r.PARENT = p.module(PARENT_SOURCE)
    r.PARENT_BLOB, r.PARENT_SOURCE_SHA = PARENT_BLOB, PARENT_SHA
    r.EXTRA_IMPORTS = [EXTRA]
    paths, external = r.prepare_dependencies(root, out)
    plan = read(out / "dependency-closure-plan.json")
    rec = read(out / "dependency-recovery.json")
    expected = dict(prior["local_dependencies"])
    expected[r.PARENT] = {"source": PARENT_SHA, "olean": PARENT_IMPORT}
    need(len(paths) == len(expected) == 996 and set(paths) == set(expected) and rec["affected"] == rec["unexpected_project_rebuilds"] == rec["changed_reusable_oleans"] == rec["remaining_missing"] == [], "EXACT_PARENT_CLOSURE")
    extpaths = {m: Path(plan["external_paths"][m]) for m in external}
    extclosure = s.external_closure(root, out, prior["external_mathlib_closure"])
    pa = out / "parent-audit.lean"
    rows = original["axioms"]
    pa.write_text("import " + r.PARENT + "\n" + "".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV649." + n + "\n" for n in rows))
    rc, log, dt = r.direct(root, pa, out / "parent-audit.log")
    audit, issues = r.audit(log, "KUOS.Architecture.QiC60SharedEdgeV649.", list(rows))
    need(rc == 0 and not issues and not re.search(p.SEVERITY, log) and audit == rows and len(audit) == 23, "PARENT_FRESH_AXIOMS")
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
        init = client.request("initialize", {"protocolVersion": PROTOCOL_VERSION, "capabilities": {}, "clientInfo": {"name": "Qi-v650-R1", "version": "1"}})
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
    receipt = {"status": "QI_V650_R1_SANDBOX_GREEN" if ok else "HOLD", "canonical_head": BASE, "canonical_tree": TREE, "validation_head": now["head"], "validation_tree": now["tree"], "run_id": now["run"], "run_attempt": now["attempt"], "source": SOURCE, "source_blob": BLOB, "source_sha256": sha(target), "source_line_count": len(txt.splitlines()), "declaration_count": len(names), "theorem_count": len(thms), "direct": dr, "lake_import": imp, "mcp": mr, "mcp_errors": errors, "mcp_seconds": time.monotonic() - start, "input_stable": stable, "input_drift": delta, "parent_audit_count": len(audit), "parent_dependency_matches": len(expected), "parent_independent_run": PARENT_RUN, "parent_independent_archives_replayed": True, "parent_raw_mcp_replayed": True, "scope": "GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_BICATEGORY", "intrinsic_bicategory": "PROVED" if ok else "NOT_CERTIFIED", "twelve_bicategory_laws": "PROVED" if ok else "NOT_CERTIFIED", "bundled_localization_pseudofunctor": "NOT_CLAIMED", "bundled_bicategory_equivalence": "NOT_CLAIMED", "weak_bilimit": "NOT_CLAIMED", "hyperdescent": "NOT_CLAIMED", "historical_f125_concrete_transport": "BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS", "independent_ci": False, "merge_authority": False}
    save(out / "sandbox.json", receipt)
    print(json.dumps(receipt, sort_keys=True, ensure_ascii=False), flush=True)
    return 0 if ok else 2

if __name__ == "__main__":
    if sys.argv[1:] == ["preflight"]:
        preflight()
    else:
        need(not sys.argv[1:], "PHASE")
        sys.exit(main())
