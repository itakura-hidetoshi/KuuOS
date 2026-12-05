#!/usr/bin/env python3
"""Independent certification candidate for exact v6.26 R2 (not executed in CI).
Requires unchanged qi_v626_r2_sandbox.py and its ancestor replay scripts.
Fresh direct Lean, no redundant fresh MCP calls; archived MCP replies revalidated.
"""
import argparse
import hashlib
import json
import os
import re
import sys
import zipfile
from pathlib import Path
import qi_v626_r2_sandbox as r

SANDBOX_HEAD = "25cdd4bc3e11d296344d8881a5ac65f49059da3b"
SANDBOX = {"run_id":47456026552,"job_id":145469588308,"artifact_id":15905770219,
           "artifact_digest":"8986b0a44db88083ab34857d58bce78d17e6c0bb1fcbe1300fdb5785cc3a6ca6",
           "artifact_size":942866279}
SEVERITY = r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b"


def copy_member(z, member, dest, expected):
    r.need(z.getinfo(member).file_size == expected["artifact_size"], "NESTED_SIZE:"+member)
    with z.open(member) as src, dest.open("xb") as dst:
        for chunk in iter(lambda: src.read(1024*1024), b""):
            dst.write(chunk)
    r.need(r.sha(dest) == expected["artifact_digest"], "NESTED_DIGEST:"+member)


def main():
    p=argparse.ArgumentParser()
    for key in ("root","candidate","out","cache-log"):
        p.add_argument("--"+key, type=Path, required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need,save,sha=r.need,r.save,r.sha
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root), "PATH_SCOPE")
    out.mkdir(parents=True, exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings

    need(r.cmd(root,"git","rev-parse","HEAD")==r.BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==r.TREE,"CANONICAL_DRIFT")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN,"LEAN_PIN")
    need(r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB,"MATHLIB_PIN")
    need("version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"LEAN_BINARY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[r.CACHE],"CANONICAL_CACHE")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(r.blob(raw)==r.BLOB and sha(candidate)==r.SOURCE_SHA and len(text.splitlines())==r.SOURCE_LINES,"CANDIDATE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",text)==[r.PARENT]+r.EXTRA_IMPORTS,"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(text)),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V626\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==r.DECL_COUNT==29 and len(thms)==r.THEOREM_COUNT==17,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ((?:[nN]ative|[sS]elected)V626\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)

    # The Sandbox HEAD binds its immutable tree; compare the API tree to the
    # locally fetched exact parent commit, not a guessed tree from chat history.
    checkout=Path(r.cmd(candidate.parent,"git","rev-parse","--show-toplevel"))
    current=c.api("git/commits/"+os.environ["GITHUB_SHA"])
    gc=c.api("git/commits/"+SANDBOX_HEAD)
    need(r.cmd(checkout,"git","rev-parse","HEAD")==current["sha"]==os.environ["GITHUB_SHA"],"INDEPENDENT_HEAD")
    need([p["sha"] for p in current["parents"]]==[SANDBOX_HEAD],"INDEPENDENT_PARENT_COMMIT")
    need(gc["sha"]==SANDBOX_HEAD and [p["sha"] for p in gc["parents"]]==[r.BASE],"SANDBOX_PARENT")
    need(r.cmd(checkout,"git","rev-parse",SANDBOX_HEAD+"^{tree}")==gc["tree"]["sha"],"SANDBOX_TREE")
    need(r.cmd(checkout,"git","rev-parse","HEAD^{tree}")==current["tree"]["sha"],"INDEPENDENT_TREE")
    changes=r.cmd(checkout,"git","diff","--name-status",SANDBOX_HEAD,"HEAD").splitlines()
    need(set(changes)=={"A\t.github/workflows/qi-v626-r2-independent.yml","A\tscripts/qi_v626_r2_independent.py"},"INDEPENDENT_APPEND_ONLY_SCOPE")
    art=c.api("actions/artifacts/"+str(SANDBOX["artifact_id"]))
    run=c.api("actions/runs/"+str(SANDBOX["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==SANDBOX["artifact_id"] and art["digest"]=="sha256:"+SANDBOX["artifact_digest"] and art["size_in_bytes"]==SANDBOX["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SANDBOX["run_id"] and w["head_sha"]==SANDBOX_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_SCOPE")
    need(run["head_sha"]==SANDBOX_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v626-r2-sandbox.yml","SANDBOX_RUN")
    jobs=c.api("actions/runs/"+str(SANDBOX["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"SANDBOX_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==SANDBOX["job_id"] and job["head_sha"]==SANDBOX_HEAD and job["status"]=="completed" and job["conclusion"]=="success","SANDBOX_JOB")
    steps={s["name"]:s for s in job["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","SANDBOX_STEP:"+name)
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(SANDBOX,archive)
    need(archive.stat().st_size==SANDBOX["artifact_size"] and sha(archive)==SANDBOX["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")

    # Recover every direct axiom, every saved MCP result, both full diagnostic
    # responses, all input snapshots, and the complete prior failure chain.
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(n): return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json"); old_direct=read("direct.json"); old_parent=read("parent.json")
        need(z.read("research-head.txt").decode().strip()==SANDBOX_HEAD,"SANDBOX_RESEARCH_HEAD")
        need(prior["status"]=="QI_V626_R2_SANDBOX_GREEN" and prior["canonical_head"]==r.BASE and prior["canonical_tree"]==r.TREE and prior["validation_head"]==SANDBOX_HEAD and prior["source_blob"]==r.BLOB and prior["source_sha256"]==r.SOURCE_SHA and prior["source_line_count"]==r.SOURCE_LINES,"SANDBOX_RECEIPT")
        need(prior["direct_ok"] is True and prior["input_stable"] is True and prior["direct_axiom_count"]==29 and prior["mcp_theorem_count"]==17 and prior["parent_audit_count"]==19 and prior["local_dependency_count"]==971 and prior["mcp_errors"]==[] and prior["mcp_version_pin"]==r.MCP and prior["canonical_cache"]==r.CACHE and prior["parent_dependency_matches"]==970 and prior["independent_ci"] is False and prior["merge_authority"] is False,"SANDBOX_AUDIT_SCOPE")
        need(prior["parent_independent_evidence"]==r.PARENT_ARCHIVE and prior["v626_r1_failure"]==r.R1 and prior["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","SANDBOX_PARENT_SCOPE")
        need(all(prior[k] is True for k in ("parent_archive_bytes_verified","parent_nested_failure_replayed","r1_archive_bytes_verified","r1_source_bytes_verified","r1_three_exact_repairs","r1_full_source_diagnostics","r1_dependency_inputs_equal","r1_axioms_preserved")),"SANDBOX_FAILURE_SCOPE")
        need(prior["extra_imports"]==r.EXTRA_IMPORTS and prior["inherited_import_oleans"]==r.INHERITED_OLEANS,"SANDBOX_IMPORTS")
        need(read("inventory.json")==decls,"SANDBOX_INVENTORY")
        need(old_direct["passed"] is True and old_direct["exit_code"]==0 and old_direct["issues"]==[] and old_direct["missing"]==[] and set(old_direct["axioms"])==set(names),"SANDBOX_DIRECT")
        old_rows={n:r.normalized(v) for n,v in old_direct["axioms"].items()}
        old_log=z.read("validation/direct.log").decode()
        logged,issues=r.audit(old_log,r.NS,names)
        need(not issues and logged==old_rows and not re.search(SEVERITY,old_log),"SANDBOX_DIRECT_LOG")
        olean_hash=hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()
        need(olean_hash==old_direct["olean_sha256"],"SANDBOX_OLEAN")
        need(read("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"SANDBOX_MCP_VERSION")
        for severity in ("error","warning"):
            d=r.structured(read("mcp-diagnostics-"+severity+".json"))
            need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"SANDBOX_MCP_DIAG:"+severity)
        mp={}
        for i,n in enumerate(thms):
            d=r.structured(read(f"mcp-verify-{i:02d}.json"))
            ax=r.normalized(d.get("axioms"))
            need(d.get("warnings")==[] and ax==old_rows[n],"SANDBOX_MCP_AXIOMS:"+n)
            mp[n]=ax
        need(mp==prior["mcp_axioms"],"SANDBOX_MCP_RECEIPT")
        states=read("declaration-observations.json")
        need(len(states)==29 and [v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" for v in states) and all(v["mcp"]=="standard_axioms_observed" for v in states if v["kind"]=="theorem"),"SANDBOX_DECLARATION_STATES")
        need(all(v["mcp_diagnostic_coverage"]=={k:{"success":True,"partial":False,"timed_out":False} for k in ("error","warning")} for v in states),"SANDBOX_FULL_DIAGNOSTICS")
        old_before=read("inputs-before.json")
        need(old_before==read("inputs-after-direct.json")==read("inputs-after-mcp.json"),"SANDBOX_INPUT_STABILITY")
        need(old_before["source_sha256"]==old_before["candidate_sha256"]==r.SOURCE_SHA and len(old_before["local_dependencies"])==971 and old_before["extra_import_oleans"]==r.INHERITED_OLEANS,"SANDBOX_INPUT_SCOPE")
        old_dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"SANDBOX_DEP_DIGEST")
        need(old_dep["exit_code"]==0 and old_dep["source_stable"] is True and old_dep["reused_count"]+len(old_dep["affected"])==971 and len(old_dep["affected"])<=32 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==old_dep["unexpected_project_rebuilds"]==[],"SANDBOX_DEP_RECOVERY")
        parent_cmp=read("parent-input-comparison.json")
        need(parent_cmp["source_mismatches"]==parent_cmp["olean_mismatches"]==[] and parent_cmp["added_modules"]==[r.PARENT] and parent_cmp["dependency_count"]==971,"SANDBOX_PARENT_INPUTS")
        retained=out/"v626-r1-failure-retained.zip"
        copy_member(z,"validation/v626-r1-failure-retained.zip",retained,r.R1)
        original_download=c.download_zip
        def use_retained(evidence,dest):
            if evidence==r.R1:
                need(dest==retained and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_R1_DOWNLOAD")
            else:
                original_download(evidence,dest)
        c.download_zip=use_retained
        try:
            parent_prior,parent_inputs,r1_inputs,r1_rows,r1_mp=r.replay_r1(root,out,raw,decls)
        finally:
            c.download_zip=original_download
        for name in ("r1-replay.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json"):
            need(json.loads((out/name).read_text())==read(name),"ANCESTOR_REPLAY_EQUAL:"+name)
        need(all(old_rows.get(n)==v for n,v in r1_rows.items()) and all(mp.get(n)==v for n,v in r1_mp.items()),"R1_AXIOMS_PRESERVED")
        need({k:v for k,v in old_before.items() if k not in ("source_sha256","candidate_sha256")}=={k:v for k,v in r1_inputs.items() if k not in ("source_sha256","candidate_sha256")},"R1_R2_INPUTS")
        need(parent_prior["axioms"]==old_parent["axioms"] and len(parent_prior["axioms"])==19 and old_parent["passed"] is True,"PARENT_AXIOM_REPLAY")
        for key in ("parent_failure_lineage","v623_r1_failure","v623_independent_failure","v622_r1_failure","v621_r1_failure"):
            need(prior[key]==parent_prior[key],"PARENT_LINEAGE:"+key)
        pd=parent_inputs["local_dependencies"]; cd=old_before["local_dependencies"]
        need(len(pd)==970 and all(cd.get(n)==v for n,v in pd.items()) and set(cd)-set(pd)=={r.PARENT} and parent_inputs["pin_sha256"]==old_before["pin_sha256"] and set(old_before["external_imports"])==set(parent_inputs["external_imports"])|set(r.EXTRA_IMPORTS) and parent_inputs["extra_import_oleans"]==old_before["extra_import_oleans"],"PARENT_INPUT_REPLAY")
        # The outer exact R2 archive retains these bytes; avoid a second copy.
        retained.unlink()

    replay={"artifact":SANDBOX,"head":SANDBOX_HEAD,"tree":gc["tree"]["sha"],"source_sha256":r.SOURCE_SHA,"direct_axioms":old_rows,"mcp_axioms":mp,"stable_snapshots":3,"candidate_olean_sha256":olean_hash,"v626_r1_failure":r.R1,"r1_archive_bytes_verified":True,"r1_axioms_preserved":True,"parent_independent_artifact":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":len(parent_inputs["local_dependencies"]),"parent_nested_failure_replayed":True}
    for key in ("parent_failure_lineage","v623_r1_failure","v623_independent_failure","v622_r1_failure","v621_r1_failure"):
        replay[key]=prior[key]
    save(out/"sandbox-replay.json",replay)
    print("QI_V626_R2_SANDBOX_REPLAY",len(old_rows),len(mp),len(old_before["local_dependencies"]),flush=True)

    paths,external=r.prepare_dependencies(root,out)
    fresh_dep=json.loads((out/"dependency-recovery.json").read_text())
    need(len(paths)==971 and r.PARENT in paths and fresh_dep["exit_code"]==0 and fresh_dep["source_stable"] is True and fresh_dep["reused_count"]+len(fresh_dep["affected"])==971 and len(fresh_dep["affected"])<=32 and fresh_dep["changed_reusable_oleans"]==fresh_dep["remaining_missing"]==fresh_dep["unexpected_project_rebuilds"]==[],"INDEPENDENT_CLOSURE")
    target=root/r.SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f: f.write(raw)
    extra_oleans={m:Path(json.loads((out/"dependency-closure-plan.json").read_text())["external_paths"][m]) for m in r.INHERITED_IMPORTS}
    def snapshot():
        return {"extra_import_oleans":{m:sha(p) for m,p in extra_oleans.items()},"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot(); save(out/"inputs-before.json",before)
    diffs=sorted(k for k in set(before["local_dependencies"])|set(old_before["local_dependencies"]) if before["local_dependencies"].get(k)!=old_before["local_dependencies"].get(k))
    save(out/"input-comparison.json",{"same":before==old_before,"dependency_mismatches":diffs})
    need(before==old_before,"INDEPENDENT_INPUT_DRIFT")
    parent_src,parent_olean=paths[r.PARENT]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==19,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+r.PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV625."+n+"\n" for n in parent_names))
    rc,log,pt=r.direct(root,parent_audit,out/"parent-audit.log")
    parent_rows,issues=r.audit(log,"KUOS.Architecture.QiC60SharedEdgeV625.",parent_names)
    need(rc==0 and not issues and not re.search(SEVERITY,log) and set(parent_rows)==set(parent_names) and parent_rows==old_parent["axioms"]==parent_prior["axioms"] and old_parent["lake_olean_sha256"]==sha(parent_olean),"INDEPENDENT_PARENT")
    save(out/"parent.json",{"axioms":parent_rows,"seconds":pt,"lake_olean_sha256":sha(parent_olean)})
    result=out/"candidate.olean"
    rc,log,dt=r.direct(root,target,out/"direct.log",result)
    rows,issues=r.audit(log,r.NS,names)
    need(rc==0 and result.is_file() and not issues and not re.search(SEVERITY,log) and rows==old_rows,"INDEPENDENT_DIRECT")
    need(sha(result)==olean_hash,"INDEPENDENT_OLEAN_BYTES")
    after=snapshot(); save(out/"inputs-after.json",after)
    need(after==before,"INDEPENDENT_INPUT_MUTATION")
    receipt={"status":"QI_V626_R2_INDEPENDENT_LEAN_GREEN","canonical_head":r.BASE,"canonical_tree":r.TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":r.BLOB,"source_sha256":r.SOURCE_SHA,"source_line_count":r.SOURCE_LINES,"fresh_independent_direct":True,"direct_seconds":dt,"direct_audit_count":len(rows),"parent_audit_count":len(parent_rows),"replayed_actual_mcp_audit_count":len(mp),"fresh_mcp_calls":0,"stable_input_snapshots_replayed":3,"local_dependency_count":len(paths),"reused_dependencies":fresh_dep["reused_count"],"rebuilt_dependencies":len(fresh_dep["affected"]),"input_stable":True,"olean_bytes_equal":True,"olean_sha256":sha(result),"axioms":rows,"mcp_axioms":mp,"sandbox_head":SANDBOX_HEAD,"sandbox_tree":gc["tree"]["sha"],"sandbox_artifact_sha256":SANDBOX["artifact_digest"],"parent_independent_evidence":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":len(parent_inputs["local_dependencies"]),"parent_nested_failure_replayed":True,"v626_r1_failure":r.R1,"r1_archive_bytes_verified":True,"r1_axioms_preserved":True,"error_warning_sorryAx":[0,0,0],"extra_import_oleans":before["extra_import_oleans"],"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":prior["scope"],"merge_authority":False}
    for key in ("parent_failure_lineage","v623_r1_failure","v623_independent_failure","v622_r1_failure","v621_r1_failure"):
        receipt[key]=prior[key]
    save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
