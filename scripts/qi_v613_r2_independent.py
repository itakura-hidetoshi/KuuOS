#!/usr/bin/env python3
"""Independent runner certification of the exact GREEN v6.13 R2 candidate."""
import argparse, json, os, re, sys, zipfile
from pathlib import Path
import qi_v613_r2_sandbox as r2

SANDBOX_HEAD="dfdc35b41d65c028387b78d7c4664c08e2a9f2a7"
SANDBOX_TREE="f8fa7b5feea7e81fb3eaf80c4fdff736774dbc41"
SANDBOX_RUN=47212081694
SANDBOX_JOB=144631833596
SANDBOX={"artifact_id":15778680759,"artifact_digest":"29017d8c7ea4e25fe193e0e1231bf58c28daf46485279485eec3e8e5bca914a3","artifact_size":3954528}
SOURCE_SHA="e1632893d47594f606bb2f8623cf1f084f48357eaf6cfcb5de4d904765e814bb"
def main():
    p=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):
        p.add_argument("--"+k,type=Path,required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    r2.need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need=r2.need; save=r2.save; sha=r2.sha
    need(r2.cmd(root,"git","rev-parse","HEAD")==r2.BASE and r2.cmd(root,"git","rev-parse","HEAD^{tree}")==r2.TREE,"CANONICAL_DRIFT")
    need((root/"lean-toolchain").read_text().strip()==r2.LEAN,"LEAN_PIN")
    need(r2.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r2.MATHLIB,"MATHLIB_PIN")
    version=r2.cmd(root,"lake","env","lean","--version")
    need("version 4.30.0-rc2" in version,"LEAN_BINARY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[r2.CACHE],"CANONICAL_CACHE")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(r2.blob(raw)==r2.BLOB and sha(candidate)==SOURCE_SHA and len(text.splitlines())==483,"CANDIDATE_IDENTITY")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(text)),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive) ([sS]electedV613\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==31 and len(thms)==14 and names==re.findall(r"(?m)^#print axioms ([sS]electedV613\w+)\s*$",text),"INVENTORY")
    save(out/"inventory.json",decls)
    art=c.api("actions/artifacts/"+str(SANDBOX["artifact_id"]))
    run=c.api("actions/runs/"+str(SANDBOX_RUN))
    w=art["workflow_run"]
    need(art["id"]==SANDBOX["artifact_id"] and art["digest"]=="sha256:"+SANDBOX["artifact_digest"] and art["size_in_bytes"]==SANDBOX["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SANDBOX_RUN and w["head_sha"]==SANDBOX_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_ARTIFACT_SCOPE")
    need(run["head_sha"]==SANDBOX_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v613-r2-sandbox.yml","SANDBOX_RUN")
    git_commit=c.api("git/commits/"+SANDBOX_HEAD)
    need(git_commit["sha"]==SANDBOX_HEAD and git_commit["tree"]["sha"]==SANDBOX_TREE,"SANDBOX_TREE")
    jobs=c.api("actions/runs/"+str(SANDBOX_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"SANDBOX_JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==SANDBOX_JOB and j["head_sha"]==SANDBOX_HEAD and j["status"]=="completed" and j["conclusion"]=="success","SANDBOX_JOB")
    steps={s["name"]:s for s in j["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","SANDBOX_STEP:"+name)
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(SANDBOX,archive)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(name):return json.loads(z.read("validation/"+name))
        prior=read("sandbox.json"); old_direct=read("direct.json"); old_parent=read("parent.json")
        need(prior["status"]=="QI_V613_R2_SANDBOX_GREEN" and prior["canonical_head"]==r2.BASE and prior["canonical_tree"]==r2.TREE and prior["validation_head"]==SANDBOX_HEAD and prior["source_blob"]==r2.BLOB and prior["source_sha256"]==SOURCE_SHA and prior["source_line_count"]==483,"SANDBOX_RECEIPT")
        need(prior["direct_ok"] is True and prior["input_stable"] is True and prior["direct_axiom_count"]==31 and prior["mcp_theorem_count"]==14 and prior["parent_audit_count"]==22 and prior["local_dependency_count"]==958 and prior["mcp_errors"]==[] and prior["mcp_version_pin"]==r2.MCP and prior["canonical_cache"]==r2.CACHE and prior["v612_r1_failure"]==r2.R1_FAILURE and prior["v613_r1_failure"]==r2.FAILED_V613 and prior["r1_dependency_matches"]==958 and prior["independent_ci"] is False and prior["merge_authority"] is False,"SANDBOX_AUDIT_SCOPE")
        need(read("inventory.json")==decls,"SANDBOX_INVENTORY")
        need(old_direct["passed"] is True and old_direct["exit_code"]==0 and old_direct["issues"]==[] and old_direct["missing"]==[] and set(old_direct["axioms"])==set(names),"SANDBOX_DIRECT")
        old_rows={n:r2.normalized(v) for n,v in old_direct["axioms"].items()}
        old_log=z.read("validation/direct.log").decode("utf-8")
        logged,issues=r2.audit(old_log,r2.NS,names)
        need(not issues and logged==old_rows and not re.search(r"\b(?:error|warning):|\bsorryAx\b",old_log),"SANDBOX_DIRECT_LOG")
        import hashlib
        olean_hash=hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()
        need(olean_hash==old_direct["olean_sha256"],"SANDBOX_OLEAN")
        init=read("mcp-initialize.json")
        need(init["result"]["serverInfo"]["version"]==r2.MCP,"SANDBOX_MCP_VERSION")
        for severity in ("error","warning"):
            d=r2.structured(read("mcp-diagnostics-"+severity+".json"))
            need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"SANDBOX_MCP_DIAG_"+severity)
        mp={}
        for i,n in enumerate(thms):
            d=r2.structured(read(f"mcp-verify-{i:02d}.json"))
            ax=r2.normalized(d.get("axioms"))
            need(d.get("warnings")==[] and ax==old_rows[n],"SANDBOX_MCP_AXIOMS:"+n)
            mp[n]=ax
        need(mp==prior["mcp_axioms"],"SANDBOX_MCP_RECEIPT_BINDING")
        old_before=read("inputs-before.json")
        need(old_before==read("inputs-after-direct.json")==read("inputs-after-mcp.json"),"SANDBOX_INPUT_STABILITY")
        need(old_before["source_sha256"]==old_before["candidate_sha256"]==SOURCE_SHA and len(old_before["local_dependencies"])==958,"SANDBOX_INPUT_SCOPE")
        old_dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"SANDBOX_DEP_RECOVERY_DIGEST")
        need(old_dep["exit_code"]==0 and old_dep["source_stable"] is True and old_dep["reused_count"]==951 and len(old_dep["affected"])==7 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==old_dep["unexpected_project_rebuilds"]==[],"SANDBOX_DEP_RECOVERY")
        need(hashlib.sha256(z.read("validation/v613-r1-failure-retained.zip")).hexdigest()==r2.FAILED_V613["artifact_digest"],"SANDBOX_V613_R1_FAILURE")
        need(hashlib.sha256(z.read("validation/v612-independent-retained.zip")).hexdigest()==r2.PARENT_ARCHIVE["artifact_digest"],"SANDBOX_V612_PARENT_ARCHIVE")
        failure=read("v613-r1-replay.json")
        need(failure["artifact"]==r2.FAILED_V613 and failure["direct_errors"]==22 and failure["direct_standard_audits"]==13 and failure["mcp_theorem_responses"]==14 and failure["mcp_standard_audits"]==2,"SANDBOX_R1_REPLAY")
        need(read("v613-r1-input-comparison.json")["dependency_mismatches"]==[] and read("v613-r1-input-comparison.json")["dependency_count"]==958,"SANDBOX_R1_INPUTS")
    save(out/"sandbox-replay.json",{"artifact":SANDBOX,"run":SANDBOX_RUN,"job":SANDBOX_JOB,"head":SANDBOX_HEAD,"source_sha256":SOURCE_SHA,"direct_axioms":old_rows,"mcp_axioms":mp,"stable_snapshots":3,"candidate_olean_sha256":olean_hash,"v612_r1_failure":r2.R1_FAILURE,"v613_r1_failure":r2.FAILED_V613})
    print("QI_V613_R2_SANDBOX_REPLAY",len(old_rows),len(mp),len(old_before["local_dependencies"]),flush=True)
    # Recover only the independently observed missing closure on this runner.
    r1_inputs,r1_dep=r2.replay_failure(root,out,decls,thms)
    paths,external=r2.prepare_dependencies(root,out)
    need(r1_inputs["local_dependencies"]==old_before["local_dependencies"] and r1_inputs["pin_sha256"]==old_before["pin_sha256"] and r1_inputs["external_imports"]==old_before["external_imports"],"R1_DEPENDENCY_REPLAY")
    fresh_dep=json.loads((out/"dependency-recovery.json").read_text())
    need(fresh_dep["observed_missing"]==old_dep["observed_missing"] and fresh_dep["affected"]==old_dep["affected"] and fresh_dep["reused_count"]==951 and fresh_dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_REPLAY")
    target=root/r2.SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    def snapshot():
        return {"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    diffs=sorted(k for k in set(before["local_dependencies"])|set(old_before["local_dependencies"]) if before["local_dependencies"].get(k)!=old_before["local_dependencies"].get(k))
    save(out/"input-comparison.json",{"same":before==old_before,"dependency_mismatches":diffs})
    need(before==old_before,"INDEPENDENT_INPUT_DRIFT")
    # Independently audit the freshly restored parent and execute a new
    # kernel check. Prior MCP responses are replayed, never called fresh.
    parent_src=paths[r2.PARENT][0]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==22,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+r2.PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV612."+n+"\n" for n in parent_names))
    rc,log,pt=r2.direct(root,parent_audit,out/"parent-audit.log")
    parent_rows,issues=r2.audit(log,"KUOS.Architecture.QiC60SharedEdgeV612.",parent_names)
    need(rc==0 and not issues and not re.search(r"\b(?:error|warning):|\bsorryAx\b",log) and set(parent_rows)==set(parent_names) and parent_rows==old_parent["axioms"] and old_parent["passed"] is True and old_parent["lake_olean_sha256"]==sha(paths[r2.PARENT][1]),"INDEPENDENT_PARENT")
    save(out/"parent.json",{"axioms":parent_rows,"seconds":pt,"lake_olean_sha256":sha(paths[r2.PARENT][1])})
    result=out/"candidate.olean"
    rc,log,dt=r2.direct(root,target,out/"direct.log",result)
    rows,issues=r2.audit(log,r2.NS,names)
    need(rc==0 and result.is_file() and not issues and not re.search(r"\b(?:error|warning):|\bsorryAx\b",log) and rows==old_rows,"INDEPENDENT_DIRECT")
    need(sha(result)==olean_hash,"INDEPENDENT_OLEAN_BYTES")
    after=snapshot()
    save(out/"inputs-after.json",after)
    need(after==before,"INDEPENDENT_INPUT_MUTATION")
    receipt={"status":"QI_V613_R2_INDEPENDENT_LEAN_GREEN","canonical_head":r2.BASE,"canonical_tree":r2.TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":r2.BLOB,"source_sha256":SOURCE_SHA,"source_line_count":483,"fresh_independent_direct":True,"direct_seconds":dt,"direct_audit_count":len(rows),"parent_audit_count":len(parent_rows),"replayed_actual_mcp_audit_count":len(mp),"fresh_mcp_calls":0,"stable_input_snapshots_replayed":3,"local_dependency_count":len(paths),"reused_dependencies":951,"rebuilt_dependencies":7,"input_stable":True,"olean_bytes_equal":True,"olean_sha256":sha(result),"axioms":rows,"mcp_axioms":mp,"sandbox_head":SANDBOX_HEAD,"sandbox_artifact_sha256":SANDBOX["artifact_digest"],"v612_r1_failure_sha256":r2.R1_FAILURE["artifact_digest"],"v613_r1_failure_sha256":r2.FAILED_V613["artifact_digest"],"error_warning_sorryAx":[0,0,0],"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":prior["scope"],"merge_authority":False}
    save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
