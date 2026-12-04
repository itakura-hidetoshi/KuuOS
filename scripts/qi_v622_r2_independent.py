#!/usr/bin/env python3
"""Independent runner: fresh direct Lean of exact GREEN v6.22 R2; replay actual MCP and certified parent bytes."""
import argparse, hashlib, json, os, re, sys, zipfile
from pathlib import Path
import qi_v622_r2_sandbox as r

SANDBOX_HEAD="d5eeea2b2203c23509c722a21647cceeb322f1fd"
SANDBOX_TREE="1506c3bcb759cd3d2cd680857df4fea95ebf4c3b"
SANDBOX_RUN=47367859855
SANDBOX_JOB=145162453742
SANDBOX=json.loads(os.environ["QI_V622_SANDBOX_EXPECTED"])
SEVERITY=r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b"

def main():
    p=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):
        p.add_argument("--"+k,type=Path,required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need,save,sha=r.need,r.save,r.sha
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False)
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
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V622\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==r.DECL_COUNT and len(thms)==r.THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ((?:[nN]ative|[sS]elected)V622\w+)\s*$",text),"INVENTORY")
    save(out/"inventory.json",decls)
    art=c.api("actions/artifacts/"+str(SANDBOX["artifact_id"]))
    run=c.api("actions/runs/"+str(SANDBOX_RUN))
    w=art["workflow_run"]
    need(art["id"]==SANDBOX["artifact_id"] and art["digest"]=="sha256:"+SANDBOX["artifact_digest"] and art["size_in_bytes"]==SANDBOX["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SANDBOX_RUN and w["head_sha"]==SANDBOX_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_SCOPE")
    need(run["head_sha"]==SANDBOX_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v622-r2-sandbox.yml","SANDBOX_RUN")
    gc=c.api("git/commits/"+SANDBOX_HEAD)
    need(gc["sha"]==SANDBOX_HEAD and gc["tree"]["sha"]==SANDBOX_TREE and [p["sha"] for p in gc["parents"]]==[r.BASE],"SANDBOX_TREE")
    current=c.api("git/commits/"+os.environ["GITHUB_SHA"])
    need([p["sha"] for p in current["parents"]]==[SANDBOX_HEAD],"INDEPENDENT_PARENT_COMMIT")
    jobs=c.api("actions/runs/"+str(SANDBOX_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"SANDBOX_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==SANDBOX_JOB and job["head_sha"]==SANDBOX_HEAD and job["status"]=="completed" and job["conclusion"]=="success","SANDBOX_JOB")
    steps={s["name"]:s for s in job["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","SANDBOX_STEP:"+name)
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(SANDBOX,archive)
    need(archive.stat().st_size==SANDBOX["artifact_size"] and sha(archive)==SANDBOX["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json"); old_direct=read("direct.json"); old_parent=read("parent.json")
        need(z.read("research-head.txt").decode().strip()==SANDBOX_HEAD,"SANDBOX_RESEARCH_HEAD")
        need(prior["status"]=="QI_V622_R2_SANDBOX_GREEN" and prior["canonical_head"]==r.BASE and prior["canonical_tree"]==r.TREE and prior["validation_head"]==SANDBOX_HEAD and prior["source_blob"]==r.BLOB and prior["source_sha256"]==r.SOURCE_SHA and prior["source_line_count"]==r.SOURCE_LINES,"SANDBOX_RECEIPT")
        need(prior["direct_ok"] is True and prior["input_stable"] is True and prior["direct_axiom_count"]==37 and prior["mcp_theorem_count"]==14 and prior["parent_audit_count"]==37 and prior["local_dependency_count"]==967 and prior["mcp_errors"]==[] and prior["mcp_version_pin"]==r.MCP and prior["canonical_cache"]==r.CACHE and prior["parent_dependency_matches"]==966 and prior["independent_ci"] is False and prior["merge_authority"] is False,"SANDBOX_AUDIT_SCOPE")
        need(prior["parent_independent_evidence"]==r.PARENT_ARCHIVE and prior["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","SANDBOX_PARENT_SCOPE")
        need(prior["parent_archive_bytes_verified"] is True and prior["extra_imports"]==r.EXTRA_IMPORTS and prior["inherited_import_oleans"]==r.INHERITED_OLEANS,"SANDBOX_EXTRA_SCOPE")
        need(read("inventory.json")==decls,"SANDBOX_INVENTORY")
        need(old_direct["passed"] is True and old_direct["exit_code"]==0 and old_direct["issues"]==[] and old_direct["missing"]==[] and set(old_direct["axioms"])==set(names),"SANDBOX_DIRECT")
        old_rows={n:r.normalized(v) for n,v in old_direct["axioms"].items()}
        old_log=z.read("validation/direct.log").decode("utf-8")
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
        need(len(states)==37 and [v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" for v in states) and all(v["mcp"]=="standard_axioms_observed" for v in states if v["kind"]=="theorem"),"SANDBOX_DECLARATION_STATES")
        old_before=read("inputs-before.json")
        need(old_before==read("inputs-after-direct.json")==read("inputs-after-mcp.json"),"SANDBOX_INPUT_STABILITY")
        need(old_before["source_sha256"]==old_before["candidate_sha256"]==r.SOURCE_SHA and len(old_before["local_dependencies"])==967,"SANDBOX_INPUT_SCOPE")
        old_dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"SANDBOX_DEP_DIGEST")
        need(old_dep["exit_code"]==0 and old_dep["source_stable"] is True and old_dep["reused_count"]==951 and len(old_dep["affected"])==16 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==old_dep["unexpected_project_rebuilds"]==[],"SANDBOX_DEP_RECOVERY")
        parent_cmp=read("parent-input-comparison.json")
        need(parent_cmp["source_mismatches"]==parent_cmp["olean_mismatches"]==[] and parent_cmp["added_modules"]==[r.PARENT] and parent_cmp["dependency_count"]==967,"SANDBOX_PARENT_INPUTS")
        # Replay the entire R1 failed candidate and its exact parent archive.
        # Both archives remain nested inside the byte-verified R2 Sandbox.
        need(prior["v622_r1_failure"]==r.R1 and all(prior[k] is True for k in ("r1_archive_bytes_verified","r1_direct_preserved","r1_mcp_preserved","r1_source_bytes_verified","r1_dependency_inputs_equal","r1_exact_single_byte_repair","r1_axiom_inventory_preserved")),"R1_SCOPE")
        member="validation/v622-r1-failure-retained.zip"
        retained=out/"v622-r1-failure-retained.zip"
        need(z.getinfo(member).file_size==r.R1["artifact_size"],"R1_ARCHIVE_SIZE")
        with z.open(member) as f,retained.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(retained)==r.R1["artifact_digest"],"R1_ARCHIVE_BYTES")
        original_download=c.download_zip
        def retained_r1_download(evidence,dest):
            need(evidence==r.R1 and dest==retained and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_R1_DOWNLOAD")
        c.download_zip=retained_r1_download
        try:
            r1_inputs,r1_parent,r1_parent_inputs=r.replay_failed(root,out,decls)
        finally:
            c.download_zip=original_download
        r1_replay=json.loads((out/"r1-replay.json").read_text())
        need(r1_replay==read("r1-replay.json") and r1_replay["direct_axioms"]==old_rows and r1_replay["mcp_axioms"]==mp,"R1_REPLAY_EQUAL")
        old_source=(out/"r1-source.lean").read_bytes()
        need(old_source==z.read("validation/r1-source.lean"),"R1_SOURCE_REPLAY")
        old_token=b"(.symm (.vAssoc A I (.trans J H))))))"
        need(old_source.count(old_token)==1 and old_source.replace(old_token,old_token+b")")==raw,"R1_EXACT_ONE_BYTE_REPAIR")
        inherited_keys=set(old_before)-{"source_sha256","candidate_sha256"}
        need(set(r1_inputs)==set(old_before) and all(old_before[k]==r1_inputs[k] for k in inherited_keys),"R1_R2_DEPENDENCY_REPLAY")
        need(read("r1-input-comparison.json")=={"same_dependencies":True,"same_pins":True,"same_external_imports":True,"r1_source_sha256":r.R1["source_sha256"],"r2_source_sha256":r.SOURCE_SHA,"repair_bytes_added":1},"R1_INPUT_COMPARISON")
        # replay_failed extracts the exact v6.21 parent; reuse its bytes.
        parent_archive=out/"v621-independent-retained.zip"
        def retained_parent_download(evidence,dest):
            need(evidence==r.PARENT_ARCHIVE and dest==parent_archive and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_PARENT_DOWNLOAD")
        c.download_zip=retained_parent_download
        try:
            parent_prior,parent_inputs=r.replay_parent(root,out)
        finally:
            c.download_zip=original_download
        need(parent_prior==r1_parent==read("parent-independent-replay.json") and parent_inputs==r1_parent_inputs==read("parent-inputs.json"),"PARENT_REPLAY_EQUAL")
        need(parent_prior["axioms"]==old_parent["axioms"] and len(parent_prior["axioms"])==37,"PARENT_AXIOM_REPLAY")
        need(prior["parent_failure_lineage"]==parent_prior["parent_failure_lineage"],"PARENT_FAILURE_LINEAGE")
        need(all(old_before["local_dependencies"].get(n)==v for n,v in parent_inputs["local_dependencies"].items()) and set(old_before["local_dependencies"])-set(parent_inputs["local_dependencies"])=={r.PARENT} and parent_inputs["pin_sha256"]==old_before["pin_sha256"] and set(old_before["external_imports"])==set(parent_inputs["external_imports"]),"PARENT_DEPENDENCY_REPLAY")
        need(old_before["extra_import_oleans"]==parent_inputs["extra_import_oleans"]==r.INHERITED_OLEANS,"EXTRA_IMPORT_HASHES")
        parent_archive.unlink()
        retained.unlink()
    save(out/"sandbox-replay.json",{"artifact":SANDBOX,"run":SANDBOX_RUN,"job":SANDBOX_JOB,"head":SANDBOX_HEAD,"source_sha256":r.SOURCE_SHA,"direct_axioms":old_rows,"mcp_axioms":mp,"stable_snapshots":3,"candidate_olean_sha256":olean_hash,"parent_independent_artifact":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":966,"parent_failure_lineage":prior["parent_failure_lineage"],"v622_r1_failure":r.R1,"v621_r1_failure":parent_prior["v621_r1_failure"],"r1_exact_single_byte_repair":True,"r1_axiom_inventory_preserved":True,"r1_archive_bytes_verified":True,"r1_source_bytes_verified":True,"r1_direct_preserved":True,"r1_mcp_preserved":True,"r1_dependency_inputs_equal":True,"extra_import_oleans":old_before["extra_import_oleans"]})
    print("QI_V622_R2_SANDBOX_REPLAY",len(old_rows),len(mp),len(old_before["local_dependencies"]),flush=True)
    paths,external=r.prepare_dependencies(root,out)
    fresh_dep=json.loads((out/"dependency-recovery.json").read_text())
    need(fresh_dep["observed_missing"]==old_dep["observed_missing"] and fresh_dep["affected"]==old_dep["affected"] and fresh_dep["reused_count"]==951 and len(fresh_dep["affected"])==16 and fresh_dep["changed_reusable_oleans"]==fresh_dep["remaining_missing"]==fresh_dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_REPLAY")
    need(len(paths)==967 and r.PARENT in paths,"INDEPENDENT_CLOSURE")
    target=root/r.SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    extra_oleans={m:Path(json.loads((out/"dependency-closure-plan.json").read_text())["external_paths"][m]) for m in r.INHERITED_IMPORTS}
    def snapshot():
        return {"extra_import_oleans":{m:sha(p) for m,p in extra_oleans.items()},"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    diffs=sorted(k for k in set(before["local_dependencies"])|set(old_before["local_dependencies"]) if before["local_dependencies"].get(k)!=old_before["local_dependencies"].get(k))
    save(out/"input-comparison.json",{"same":before==old_before,"dependency_mismatches":diffs})
    need(before==old_before,"INDEPENDENT_INPUT_DRIFT")
    parent_src=paths[r.PARENT][0]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==37,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+r.PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV621."+n+"\n" for n in parent_names))
    rc,log,pt=r.direct(root,parent_audit,out/"parent-audit.log")
    parent_rows,issues=r.audit(log,"KUOS.Architecture.QiC60SharedEdgeV621.",parent_names)
    need(rc==0 and not issues and not re.search(SEVERITY,log) and set(parent_rows)==set(parent_names) and parent_rows==old_parent["axioms"]==parent_prior["axioms"] and old_parent["passed"] is True and old_parent["lake_olean_sha256"]==sha(paths[r.PARENT][1]),"INDEPENDENT_PARENT")
    save(out/"parent.json",{"axioms":parent_rows,"seconds":pt,"lake_olean_sha256":sha(paths[r.PARENT][1])})
    result=out/"candidate.olean"
    rc,log,dt=r.direct(root,target,out/"direct.log",result)
    rows,issues=r.audit(log,r.NS,names)
    need(rc==0 and result.is_file() and not issues and not re.search(SEVERITY,log) and rows==old_rows,"INDEPENDENT_DIRECT")
    need(sha(result)==olean_hash,"INDEPENDENT_OLEAN_BYTES")
    after=snapshot()
    save(out/"inputs-after.json",after)
    need(after==before,"INDEPENDENT_INPUT_MUTATION")
    receipt={"status":"QI_V622_R2_INDEPENDENT_LEAN_GREEN","canonical_head":r.BASE,"canonical_tree":r.TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":r.BLOB,"source_sha256":r.SOURCE_SHA,"source_line_count":r.SOURCE_LINES,"fresh_independent_direct":True,"direct_seconds":dt,"direct_audit_count":len(rows),"parent_audit_count":len(parent_rows),"replayed_actual_mcp_audit_count":len(mp),"fresh_mcp_calls":0,"stable_input_snapshots_replayed":3,"local_dependency_count":len(paths),"reused_dependencies":951,"rebuilt_dependencies":16,"input_stable":True,"olean_bytes_equal":True,"olean_sha256":sha(result),"axioms":rows,"mcp_axioms":mp,"sandbox_head":SANDBOX_HEAD,"sandbox_artifact_sha256":SANDBOX["artifact_digest"],"parent_independent_evidence":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":966,"parent_failure_lineage":prior["parent_failure_lineage"],"v622_r1_failure":r.R1,"v621_r1_failure":parent_prior["v621_r1_failure"],"r1_exact_single_byte_repair":True,"r1_axiom_inventory_preserved":True,"r1_archive_bytes_verified":True,"r1_source_bytes_verified":True,"r1_direct_preserved":True,"r1_mcp_preserved":True,"r1_dependency_inputs_equal":True,"extra_import_oleans":before["extra_import_oleans"],"error_warning_sorryAx":[0,0,0],"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":prior["scope"],"merge_authority":False}
    save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
