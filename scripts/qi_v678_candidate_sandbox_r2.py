#!/usr/bin/env python3
"""Qi v6.78 R2: fixed failure replay, one-line proof repair, actual CodeAI,
certified dependency bytes, fresh Lean MCP/direct Lean/Lake/individual MCP."""
import argparse, hashlib, importlib.util, json, os, re, subprocess, sys, tempfile, zipfile
from pathlib import Path
R1=dict(run=49052905217,attempt=1,head="dd799b213f181f773e228eb3cf780f1bc08936f6",
 tree="27ddaf219858546bb2417a390386387651a4e327",job=150885917708,runner=1000449322,
 artifact=16650314218,size=20005185,count=226,
 sha256="9d366b5b7dfea4d5d3505a9761a5c7d3064b8518e6d187b465598521fa2b5bcd")
SANDBOX_PREFIX="qi-v678-candidate-sandbox/"
SOURCE_SHA="b66ae169fab56cb56e0cca4795185a07027695f233fca397bb45fd862d559f9e"
R1_SCRIPT_BLOB="5992a104c6a90a22fcb176ac2d50e6d2d2e811d9"
ADMISSION_SCRIPT_BLOB="6bbe1930a0b781a589b5e66075e546c7af420171"
PAYLOAD=Path("research/qi/v678-r2/candidate-source.lean")
OLD_LINE="  case pre k u ihu =>\n"
NEW_LINE="  case pre pre_r pre_s pre_t k pre_f pre_g alpha beta u ihu =>\n"
ADDITIONS={str(PAYLOAD),
 "research/qi/v678-r2/limited-repair-provenance.json",
 "research/qi/v678-r2/r1-failure-publication-audit.json",
 "research/qi/v678-r2/r1-failure-member-manifest.json",
 "research/qi/v678-r2/r1-failure-evidence-pack.json",
 "scripts/qi_v678_candidate_admission_r2.py",
 "scripts/qi_v678_candidate_sandbox_r2.py",
 ".github/workflows/qi-v678-candidate-sandbox-r2.yml",
 "research/qi/v678-r2/local-admission-receipt.json",
 "research/qi/v678-r2/local-admission-audit.json",
 "research/qi/v678-r2/local-admission-evidence-pack.json"}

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


def current_identity(s, root, proposal, evidence, out):
    head=s.cmd(proposal,"git","rev-parse","HEAD")
    tree=s.cmd(proposal,"git","rev-parse","HEAD^{tree}")
    need(head==os.environ["GITHUB_SHA"] and s.cmd(proposal,"git","rev-parse","HEAD^")==R1["head"]
         and s.cmd(proposal,"git","rev-parse",R1["head"]+"^{tree}")==R1["tree"],"R2_PARENT")
    need(set(s.cmd(proposal,"git","diff","--name-status",R1["head"],head).splitlines())
         =={"A\t"+p for p in ADDITIONS},"R2_APPEND_ONLY_SCOPE")
    need(s.cmd(root,"git","rev-parse","HEAD")==s.BASE and s.cmd(root,"git","rev-parse","HEAD^{tree}")==s.TREE
         and s.cmd(root,"git","rev-parse","HEAD:formal")==s.FORMAL
         and s.cmd(root,"git","rev-parse","HEAD:lean")==s.LEAN
         and not s.cmd(root,"git","status","--porcelain","--untracked-files=no"),"R2_CLEAN_CANONICAL")
    for n in ("main-ref.json","protected-pr.json","current-run.json","current-jobs.json"):
        s.write(out/n,(evidence/n).read_bytes())
    pr=s.read(evidence/"protected-pr.json")
    need(s.read(evidence/"main-ref.json")["object"]["sha"]==s.BASE and pr["state"]=="open"
         and pr["draft"] is True and pr["head"]["sha"]==s.PROTECTED,"R2_LIVE_SCOPE")
    run=int(os.environ["GITHUB_RUN_ID"]);attempt=int(os.environ["GITHUB_RUN_ATTEMPT"])
    r=s.read(evidence/"current-run.json");jj=s.read(evidence/"current-jobs.json")
    need(r["id"]==run and run!=R1["run"] and r["head_sha"]==head and r["run_attempt"]==attempt
         and jj["total_count"]==len(jj["jobs"])==1,"R2_RUN_IDENTITY")
    j=jj["jobs"][0]
    need(j["run_id"]==run and j["run_attempt"]==attempt and j["head_sha"]==head
         and type(j["runner_id"]) is int and j["runner_id"]>0,"R2_RUNNER_IDENTITY")
    return dict(head=head,tree=tree,run=run,runner=dict(run=run,attempt=attempt,
                job=j["id"],runner=j["runner_id"],name=j["runner_name"]))


def retrieve_failure(s,evidence,out):
    # Deliberately separate from the unchanged success-only s.retrieve.
    for suffix,endpoint in [
        ("run.json",f"actions/runs/{R1['run']}"),
        ("jobs.json",f"actions/runs/{R1['run']}/attempts/1/jobs?per_page=100"),
        ("artifact.json",f"actions/artifacts/{R1['artifact']}"),
        ("zip",f"actions/artifacts/{R1['artifact']}/zip")]:
        p=evidence/("r1-failure.zip" if suffix=="zip" else "r1-failure-"+suffix)
        if not p.exists():s.api(endpoint,p)
    meta={k:s.read(evidence/f"r1-failure-{k}.json") for k in ("run","jobs","artifact")}
    for k,v in meta.items():s.save(out/f"r1-failure-{k}.json",v)
    steps=meta["jobs"]["jobs"][0]["steps"]
    need([(x["number"],x["conclusion"]) for x in steps if x["number"] in (9,10)]
         ==[(9,"failure"),(10,"success")],"R1_FAILED_MCP_AND_SAVED_ARTIFACT")
    # Exact run, runner, conclusion, metadata, size, SHA and all CRC checks
    # follow immediately in the fixed R2 admission helper's failure audit.
    return evidence/"r1-failure.zip",meta


def dependency_contract(s,archive,root,out,failure):
    with zipfile.ZipFile(archive) as z:
        b=lambda n:z.read(SANDBOX_PREFIX+n)
        q=lambda n:json.loads(b(n))
        need(q("mcp-source.json")==failure["sandbox"]["mcp"],"R1_RAW_SOURCE_RECEIPT")
        full=s.structured(q("mcp-full.json"))
        aa,ii=s.audit("\n".join(x["message"] for x in full["items"]),s.NS,s.NAMES)
        need(aa==failure["sandbox"]["mcp"]["axioms"] and not ii["missing"]
             and not ii["extra"] and not ii["duplicate"],"R1_RAW_FAILED_AXIOMS")
        expected=q("certified-input-bindings.json")
        need(raw_sha(b("certified-input-bindings.json"))==s.INPUTS_SHA
             and expected==q("inputs-before.json")==q("inputs-after-mcp.json")
             and q("after-mcp-differences.json")==[]
             and {k:len(v) for k,v in expected.items()}==dict(local=1024,external=121,
                 mathlib_sources=361,mathlib_oleans=530,mathlib_blobs=7,pins=3),"ORIGINAL_CERTIFIED_INPUT_MAP")
        parent=q("parent-audit.json")
        axes={ns:row["axioms"] for ns,row in parent["results"].items()}
        need(parent["passed"] and parent["declarations"]==552 and parent["processes"]==1
             and sum(map(len,axes.values()))==552
             and all(row["passed"] and s.good(row["issues"]) for row in parent["results"].values()),
             "R1_CERTIFIED_PARENT_552")
        log=b("parent-all.log").decode()
        for ns,want in axes.items():
            aa,ii=s.audit(log,ns,list(want))
            need(aa==want and s.good(ii) and not s.h.BAD.search(log),"R1_RAW_PARENT_AXIOMS")
        source=failure["source"]
        need(s.inventory(source.decode(),root)==q("inventory.json"),"R1_EXACT_DECLARATION_INVENTORY")
        patch=b("codeai/candidate.patch")
        exact_saved_patch(s,patch,source,out)
        routes=q("certified-capsule-routes.json");recovery=q("dependency-recovery.json")
        need(recovery["initial_absent"]==sorted(recovery["restored"])
             and len(recovery["restored"])==73 and recovery["still_missing"]==[]
             and recovery["overwrites"]==recovery["rebuilds_invoked"]==0,"R1_CAPSULE_INVENTORY")
        for module,row in recovery["restored"].items():
            member="dependency-capsule/"+str(s.module_path(module))
            need(row["output_member"]==member and row["source_sha256"]==expected["local"][module]["source"]
                 and row["sha256"]==expected["local"][module]["olean"]
                 and all(row[k]==routes[module][k] for k in ("archive","member","sha256"))
                 and raw_sha(b(member))==row["sha256"] and len(b(member))==row["bytes"],
                 "ORIGINAL_CERTIFIED_CAPSULE:"+module)
        for name in ("certified-input-bindings.json","certified-capsule-routes.json",
                     "certified-parent-certificate.json","historical-artifact-provenance.json",
                     "historical-observation-scope.json"):
            s.write(out/name,b(name))
    s.save(out/"failed-run-dependency-reuse.json",dict(failed_candidate_certified=False,
           original_certified_input_sha256=s.INPUTS_SHA,flat_capsules=73,parent_declarations=552,
           candidate_failed_axioms_reused_as_certified=False,
           mcp_seconds=failure["sandbox"]["mcp"]["seconds"],parent_audit_seconds=parent["seconds"]))
    return dict(archive=archive,expected=expected,parent=parent,parent_axes=axes,
                capsules=recovery["restored"],routes=routes,old_raw=source,patch=patch)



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



def recover_dependencies(s, root, evidence, out, historical):
    expected = historical["expected"]
    before, diffs = s.snapshot(root, expected)
    s.save(out / "inputs-before-recovery.json", before)
    s.save(out / "differences-before-recovery.json", diffs)
    need(all(r["group"] == "local" and r["actual"]["source"] == r["expected"]["source"]
             and r["actual"]["olean"] is None for r in diffs), "ONLY_ABSENT_COMPILED_INPUTS")
    missing = {m for m, row in before["local"].items() if row["olean"] is None}
    initial = sorted(missing)
    restored = {}
    with zipfile.ZipFile(historical["archive"]) as z:
        for module in sorted(missing & set(historical["capsules"])):
            row = historical["capsules"][module]
            raw = z.read(SANDBOX_PREFIX + row["output_member"])
            need(raw_sha(raw) == expected["local"][module]["olean"], "FLAT_RESTORE_DIGEST:" + module)
            target = root / ".lake/build/lib/lean" / s.module_path(module)
            need(not target.exists() and not target.is_symlink(), "FLAT_NEVER_OVERWRITE:" + module)
            s.write(target, raw)
            s.write(out / "dependency-capsule" / s.module_path(module), raw)
            need(s.sha(target) == expected["local"][module]["olean"], "FLAT_RESTORED_BYTES:" + module)
            restored[module] = dict(origin="R1-failure-original-certified-input-capsule", **row)
            missing.remove(module)
    need(not missing, "R2_UNKNOWN_MISSING_CAPSULE")
    after, delta = s.snapshot(root, expected)
    s.save(out / "inputs-after-recovery.json", after)
    s.save(out / "differences-after-recovery.json", delta)
    s.save(out / "dependency-recovery.json", dict(initial_absent=initial, restored=restored,
           still_missing=[m for m, row in after["local"].items() if row["olean"] is None],
           overwrites=0, rebuilds_invoked=0, historical_failures_reexecuted=False,
           old_evidence_zip_reembedded=False))
    need(not delta and after == expected, "FULL_CERTIFIED_INPUT_MAP_RESTORED")
    return after




def evaluate(s, root, out, historical, current, receipt):
    raw, ds = historical["raw"], historical["inventory"]
    need(not (root / s.SOURCE).exists()
         and not (root / ".lake/build/lib/lean" / s.module_path(s.MOD)).exists(), "FRESH_CANDIDATE_ABSENT")
    s.write(out / "candidate-source.lean", raw)
    s.write(root / s.SOURCE, raw)
    receipt["sandbox_source_materialized"] = True
    mp = s.h.evaluate_mcp(root, ds, raw.decode("utf-8"), out)
    receipt["mcp"] = mp
    expected_axes = mp["axioms"]
    mid, md = s.snapshot(root, current)
    s.save(out / "inputs-after-mcp.json", mid)
    s.save(out / "after-mcp-differences.json", md)
    need(set(expected_axes) == set(s.NAMES) and all(set(v) <= s.AX for v in expected_axes.values()), "R2_STANDARD_AXIOMS")
    need(mp["passed"] and mp["axioms"] == expected_axes and not md and mid == current
         and (root / s.SOURCE).read_bytes() == raw, "R2_REAL_SOURCE_MCP")
    direct_olean = out / "candidate.olean"
    rc, log, seconds = s.run(root, ["lake", "env", "lean", "-o", str(direct_olean), str(s.SOURCE)], out / "direct.log")
    aa, issues = s.audit(log, s.NS, s.NAMES)
    direct = dict(passed=rc == 0 and aa == expected_axes and s.good(issues) and not s.h.BAD.search(log)
                  and direct_olean.is_file(), axioms=aa, issues=issues, seconds=seconds, exit_code=rc,
                  olean_sha256=s.sha(direct_olean) if direct_olean.is_file() else None)
    s.save(out / "direct.json", direct)
    receipt["direct"] = direct
    need(direct["passed"], "R2_DIRECT_LEAN")
    rc, log, seconds = s.run(root, ["lake", "build", "+" + s.MOD], out / "lake-build.log")
    probe = out / "import-audit.lean"
    s.write(probe, ("import " + s.MOD + "\nset_option warningAsError true\n" +
            "".join("#print axioms " + s.NS + name + "\n" for name in s.NAMES)).encode())
    ir, il, import_seconds = s.run(root, ["lake", "env", "lean", str(probe)], out / "lake-import.log")
    aa, issues = s.audit(il, s.NS, s.NAMES)
    built = re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)", log)
    inherited = sorted(set(built) & set(current["local"]))
    olean = root / ".lake/build/lib/lean" / s.module_path(s.MOD)
    lake = dict(passed=rc == 0 and ir == 0 and aa == expected_axes and s.good(issues)
                and not s.h.BAD.search(log + "\n" + il) and olean.is_file() and s.MOD in built and not inherited,
                axioms=aa, issues=issues, seconds=seconds + import_seconds, build_exit=rc, import_exit=ir,
                inherited_rebuilds=inherited, olean_sha256=s.sha(olean) if olean.is_file() else None)
    s.save(out / "lake.json", lake)
    receipt["lake"] = lake
    if olean.is_file():
        s.write(out / "import.olean", olean.read_bytes())
    need(lake["passed"], "R2_LAKE_AND_IMPORT")
    individual = s.h.evaluate_import_mcp(root, ds, out, mp, olean, raw)
    receipt["mcp_import"] = individual
    mp["theorems"] = individual["theorems"]
    mp["passed"] = mp["passed"] and individual["passed"] and individual["theorems"] == expected_axes
    s.save(out / "mcp.json", mp)
    final, fd = s.snapshot(root, current)
    s.save(out / "inputs-after-direct.json", final)
    s.save(out / "after-direct-differences.json", fd)
    need(not fd and final == current and (root / s.SOURCE).read_bytes() == raw and mp["passed"]
         and not s.cmd(root, "git", "status", "--porcelain", "--untracked-files=no"),
         "R2_FINAL_INPUT_AND_INDIVIDUAL_AXIOMS")
    return dict(mcp=mp,direct=direct,lake=lake,mcp_import=individual,input_stable=True)


def fresh_admission(s,admission,root,proposal,evidence,out,raw,archive,failure_meta):
    metadata={"r1_failure":failure_meta,"observation":s.read(evidence/"observation.json")}
    archives={}
    for label in ("gate","preflight"):
        archives[label]=s.retrieve(label,s.FIXED[label],evidence,out)
        jp=evidence/f"{label}-jobs.json"
        if not jp.exists():s.api(f"actions/runs/{s.FIXED[label]['run']}/attempts/1/jobs?per_page=100",jp)
        metadata[label]=dict(run=s.read(evidence/f"{label}-run.json"),jobs=s.read(jp),
                             artifact=s.read(evidence/f"{label}-artifact.json"))
        s.write(out/f"{label}-jobs.json",jp.read_bytes())
    s.api("git/ref/heads/main",out/"main-before-admission.json")
    s.api("pulls/1558",out/"protected-before-admission.json")
    pr=s.read(out/"protected-before-admission.json")
    need(s.read(out/"main-before-admission.json")["object"]["sha"]==s.BASE
         and pr["state"]=="open" and pr["draft"] is True and pr["head"]["sha"]==s.PROTECTED,
         "R2_LIVE_SCOPE_BEFORE_ADMISSION")
    result=admission.admit(root=root,proposal=proposal,candidate=raw,out=out/"codeai",
          gate_zip=archives["gate"],preflight_zip=archives["preflight"],metadata=metadata,failure_zip=archive)
    need(result["admitted_content"]==raw and result["source_sha256"]==SOURCE_SHA
         and result["declaration_short_names"]==s.NAMES,"R2_FRESH_EXACT_REPAIR_ADMISSION")
    return result


def main():
    parser=argparse.ArgumentParser()
    for name in ("root","proposal","inputs","out"):parser.add_argument("--"+name,type=Path,required=True)
    args=parser.parse_args()
    root,proposal,evidence,out=[getattr(args,n).resolve() for n in ("root","proposal","inputs","out")]
    out.mkdir(parents=True,exist_ok=False)
    receipt=dict(status="HOLD",revision="R2",independent_ci=False,proof_authority=False,
         novelty_certified=False,merge_authority=False,full_transitive_proof_dependencies_verified=False,
         research_admission_granted=False,sandbox_source_materialized=False,source_sha256=SOURCE_SHA,
         new_mathematical_proposition=False)
    try:
        helpers=Path(os.environ["RUNNER_TEMP"])/"qi-v678-fixed-helpers"
        need(raw_blob((helpers/"qi_v657_r4_codeai_sandbox.py").read_bytes())=="7263ad0af7e5143feb5c15518a8086d27648c65e"
             and raw_blob((helpers/"original-v663.py").read_bytes())=="5f66e7d39ef9495dfe9566c6ebd8f3149a985f1b",
             "R2_FIXED_HELPERS_BEFORE_IMPORT")
        need((helpers/"qi_v678_mcp_helper.py").read_text()==(helpers/"original-v663.py").read_text()
             .replace("V663","V678").replace("v663","v678"),"R2_EXACT_MCP_ADAPTATION")
        s=load_fixed("qi_v678_fixed_r1_sandbox",proposal/"scripts/qi_v678_candidate_sandbox_r1.py",R1_SCRIPT_BLOB)
        admission=load_fixed("qi_v678_fixed_r2_admission",proposal/"scripts/qi_v678_candidate_admission_r2.py",
                             ADMISSION_SCRIPT_BLOB)
        receipt.update(current_identity(s,root,proposal,evidence,out),base=s.BASE,base_tree=s.TREE)
        archive,failure_meta=retrieve_failure(s,evidence,out)
        failure_out=out/"failure-audit";failure_out.mkdir()
        failure=admission.audit_r1_failure(archive,failure_meta,failure_out)
        historical=dependency_contract(s,archive,root,out,failure)
        raw=(proposal/PAYLOAD).read_bytes()
        need(raw_sha(raw)==SOURCE_SHA,"R2_FIXED_CANDIDATE_SOURCE")
        repair=admission.statement_preserving_repair(failure["source"],raw)
        need(raw==failure["source"].replace(OLD_LINE.encode(),NEW_LINE.encode(),1),"R2_EXACT_SINGLE_LINE_REPAIR")
        ds=s.inventory(raw.decode(),root)
        s.save(out/"repair-scope.json",repair);s.save(out/"inventory.json",ds)
        s.write(out/"authored-proposal.lean",raw)
        receipt.update(source_blob=raw_blob(raw),declarations=2,theorems=2,repair_scope=repair,
             r1_failure_archive_sha256=R1["sha256"],r1_failure_reobserved=True,
             old_candidate_failed_axioms_reused_as_certified=False)
        current=recover_dependencies(s,root,evidence,out,historical)
        s.parent_batch(root,out,historical["parent_axes"])
        need(s.read(out/"parent-audit.json")["results"]==historical["parent"]["results"],"R2_PARENT_552_AXIOMS_EQUAL")
        s.save(out/"inputs-before.json",current)
        result=fresh_admission(s,admission,root,proposal,evidence,out,raw,archive,failure_meta)
        receipt.update(research_admission_granted=True,codeai_admitted=True,
             codeai_receipt=str(Path(result["receipt_path"]).relative_to(out)),
             candidate_origin="bounded_single_line_repair_after_actual_R1_MCP_failure")
        historical.update(raw=raw,inventory=ds)
        receipt.update(evaluate(s,root,out,historical,current,receipt))
        receipt["status"]="QI_V678_ZERO_WEIGHT_R2_SANDBOX_GREEN"
    except Exception as exc:
        receipt["obstruction"]=repr(exc);print("QI_V678_R2_HOLD",repr(exc),flush=True)
    finally:
        with (out/"sandbox.json").open("x",encoding="utf-8") as f:
            json.dump(receipt,f,sort_keys=True,ensure_ascii=False);f.write("\n")
        print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if receipt["status"]=="QI_V678_ZERO_WEIGHT_R2_SANDBOX_GREEN" else 2


if __name__=="__main__":
    sys.exit(main())

