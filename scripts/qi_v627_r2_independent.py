#!/usr/bin/env python3
"""Independent v6.27 R2: fresh exact two-module direct Lean and Lake builds.
Replay byte-bound actual MCP responses and full historical failure lineage.
No new MCP invocation and no changes to the successful Sandbox sources.
"""
import argparse, hashlib, json, os, re, sys, time, zipfile
from pathlib import Path
from qi_v627_r2_sandbox import (
    r, BASE, TREE, PARENT, CACHE, NS, EXTRA, EXTRA_BLOB, PARENT_ARCHIVE,
    PARENT_OLEAN, FILES, R1, need, save, sha, SEVERITY, module, inventory,
    check_run, copy_member, replay, replay_failed_r1, differences,
    direct_eval, build_import
)

R2={"run_id":47473484605,"job_id":145527366906,"artifact_id":15912694758,
    "artifact_digest":"2d22b4fb560aa04c3d59267e0db78d8c9e38e233c1e991dfcfe7d067ca78cce6",
    "artifact_size":946741615,"head":"7d7a0cf88a2f9f5ce0fcd6e5e87c91b417af3b76",
    "tree":"9836ba7503e8f0d8f5785b4d4a28654c8e846185"}
DIRECT_HASHES=["fd8754440797f004712945ee21fc88924ce99de5dd577b1aa719cc70d680cc39",
               "a7b4c47b09d9445c82fa9b11c698174d19eadbcae71e1e3588f658eb56bfa56c"]
IMPORT_HASHES=["3525aa70733880ba02e8de6e3c9ef3c006c38981261bd68b5a64b886f2c2454e",
               "0f01fe2522e3894ba6b654acf5ef888cd7c1b973b4802a691542bf65eca6b9de"]
EXTRA_OLEAN="8c15a279a3b42020873284473e8547762fdf3b4e5cfb25c6fd2487118022a05e"

def replay_r2(root,candidate,out,c):
    jobs=check_run(c,R2,".github/workflows/qi-v627-r2-sandbox.yml",BASE,
                   "Evaluate both exact modules with direct Lean and actual Lean MCP")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(R2,archive)
    need(archive.stat().st_size==R2["artifact_size"] and sha(archive)==R2["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(n):return json.loads(z.read("validation/"+n))
        p=read("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==R2["head"] and p["status"]=="QI_V627_R2_SANDBOX_GREEN" and p["canonical_head"]==BASE and p["canonical_tree"]==TREE and p["validation_head"]==R2["head"] and p["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
        expected=[{"path":f,"blob":b,"sha256":h,"lines":l,"declarations":nd,"theorems":nt} for f,b,h,l,nd,nt in FILES]
        need(p["candidate_files"]==expected and p["direct_axiom_count"]==41 and p["mcp_theorem_count"]==32 and p["local_dependency_count"]==972 and p["parent_dependency_matches"]==971 and p["parent_audit_count"]==29,"SANDBOX_INVENTORY")
        need(p["input_stable"] is True and p["independent_ci"] is False and p["merge_authority"] is False and p["diagnostic_probe_only"] is False and p["diagnostic_probe_mcp"] is None and p["mcp_errors"]==[],"SANDBOX_AUTHORITY")
        need(all(p[k] is True for k in ("parent_archive_bytes_verified","parent_nested_failure_replayed","r1_archive_bytes_verified","r1_axioms_preserved","r1_full_source_diagnostics")) and p["v627_r1_failure"]==R1 and p["parent_independent_evidence"]==PARENT_ARCHIVE,"SANDBOX_LINEAGE")
        need(p["extra_import"]==EXTRA and p["extra_import_blob"]==EXTRA_BLOB and p["external_oleans"]==dict(r.INHERITED_OLEANS,**{EXTRA:EXTRA_OLEAN}),"SANDBOX_EXTERNAL_IMPORTS")
        need(p["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and p["scope"]=="EXACT_REINDEXING_AND_STRICT_PSEUDOFUNCTOR_GENUINE_C60_INCIDENCE","SANDBOX_SCOPE_LIMIT")
        need(read("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"SANDBOX_MCP_PIN")
        rows=[];mp=[];dhash=[];ihash=[]
        for i,(f,b,h,l,nd,nt) in enumerate(FILES):
            raw=(candidate/f).read_bytes();txt=raw.decode()
            need(r.blob(raw)==b and hashlib.sha256(raw).hexdigest()==h and len(txt.splitlines())==l,"CANDIDATE_BYTES")
            ds=inventory(txt,627);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
            need(len(names)==len(set(names))==nd and len(thms)==nt and ds==read(f"inventory-{i}.json"),"MODULE_INVENTORY")
            folder=f"module-{i}/"
            d=read(folder+"direct.json");m=read(folder+"mcp.json");imp=read(folder+"lake-import.json")
            need(d==p["direct"][i] and m==p["mcp"][i] and imp==p["lake_imports"][i],"MODULE_RECEIPTS")
            log=z.read("validation/"+folder+"direct.log").decode()
            ax,issues=r.audit(log,NS,names)
            need(d["passed"] is True and d["exit_code"]==0 and d["issues"]==d["missing"]==issues==[] and set(ax)==set(names) and ax==d["axioms"] and not re.search(SEVERITY,log),"DIRECT_AXIOMS")
            dh=hashlib.sha256(z.read("validation/"+folder+"candidate.olean")).hexdigest()
            need(dh==d["olean_sha256"]==DIRECT_HASHES[i],"DIRECT_OLEAN_BYTES")
            importlog=z.read("validation/"+folder+"import-audit.log").decode()
            iax,iissues=r.audit(importlog,NS,names)
            need(imp["passed"] is True and imp["exit_code"]==0 and imp["issues"]==iissues==[] and imp["module"]==module(f) and iax==ax==imp["axioms"] and not re.search(SEVERITY,importlog) and imp["olean_sha256"]==IMPORT_HASHES[i],"LAKE_IMPORT_AUDIT")
            need(not re.search(SEVERITY,z.read("validation/"+folder+"lake-import.log").decode()),"LAKE_IMPORT_LOG")
            coverage={}
            for sev in ("error","warning"):
                diag=r.structured(read(folder+"mcp-diagnostics-"+sev+".json"))
                need(diag.get("success") is True and diag.get("partial") is False and diag.get("timed_out") is False and diag.get("failed_dependencies")==[] and diag.get("items")==[],"MCP_DIAGNOSTICS")
                coverage[sev]={k:diag.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            mrows={}
            for j,n in enumerate(thms):
                resp=r.structured(read(folder+f"mcp-verify-{j:02d}.json"))
                a=r.normalized(resp.get("axioms"))
                need(resp.get("warnings")==[] and a==ax[n],"MCP_AXIOMS:"+n)
                mrows[n]=a
            need(m["passed"] is True and m["errors"]==[] and m["coverage"]==coverage and mrows==m["axioms"],"MCP_RECEIPT")
            states=read(folder+"declaration-observations.json")
            need([v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" and v["mcp_diagnostic_coverage"]==coverage and (v["mcp"]=="standard_axioms_observed" if v["kind"]=="theorem" else v["mcp"]=="not_individually_queried") for v in states),"WHOLE_SOURCE_STATES")
            rows.append(ax);mp.append(mrows);dhash.append(dh);ihash.append(imp["olean_sha256"])
        before=read("inputs-before.json")
        need(before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and len(before["local_dependencies"])==972 and before["sources"]=={f:h for f,b,h,*_ in FILES} and before["external_oleans"]==p["external_oleans"],"SANDBOX_INPUTS")
        drift=read("input-stability-differences.json")
        need(drift==p["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["import_oleans_before_mcp"]==drift["import_oleans_after_mcp"]==ihash,"SANDBOX_STABILITY")
        dep=read("dependency-recovery.json")
        need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]+len(dep["affected"])==972 and len(dep["affected"])<=32 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"SANDBOX_RECOVERY")
        copy_member(z,"validation/v627-r1-failure-retained.zip",out/"v627-r1-failure-retained.zip",R1)
    save(out/"sandbox-replay.json",{"artifact":R2,"candidate_files":expected,"direct_axioms":rows,"mcp_axioms":mp,"direct_olean_sha256":dhash,"lake_import_olean_sha256":ihash,"stable_input_snapshots":3,"v627_r1_failure":R1,"r1_archive_bytes_verified":True})
    print("QI_V627_R2_SANDBOX_REPLAY",sum(map(len,rows)),sum(map(len,mp)),len(before["local_dependencies"]),flush=True)
    return p,before,rows,mp,dhash,ihash

def main():
    p=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):p.add_argument("--"+k,type=Path,required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_DRIFT")
    need(r.cmd(root,"git","show","-s","--format=%P",BASE).split()==[r.BASE,"7608fcfb123d2b463fbf6b48b76bd4f0d00bedaa"],"CANONICAL_PARENTS")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==R2["head"],"CANDIDATE_SCOPE")
    need(r.cmd(candidate,"git","rev-parse",R2["head"]+"^{tree}")==R2["tree"],"SANDBOX_TREE")
    need(set(r.cmd(candidate,"git","diff","--name-status",R2["head"],"HEAD").splitlines())=={"A\t.github/workflows/qi-v627-r2-independent.yml","A\tscripts/qi_v627_r2_independent.py"},"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PINS")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CANONICAL_CACHE")
    extra_src=root/".lake/packages/mathlib"/(EXTRA.replace(".","/")+".lean")
    need(r.blob(extra_src.read_bytes())==EXTRA_BLOB,"STRICT_PSEUDOFUNCTOR_SOURCE")
    prior,old_before,old_rows,old_mp,old_direct_hashes,old_import_hashes=replay_r2(root,candidate,out,c)
    retained_r1=out/"v627-r1-failure-retained.zip"
    original_download=c.download_zip
    def use_retained_r1(e,dest):
        need(e==R1 and dest==retained_r1 and dest.is_file() and sha(dest)==e["artifact_digest"],"RETAINED_R1_BYTES")
    c.download_zip=use_retained_r1
    try:
        r1before,r1rows,r1mp=replay_failed_r1(root,candidate,out,c)
    finally:
        c.download_zip=original_download
    retained_r1.unlink()
    retained_parent=out/"v626-independent-retained.zip"
    original=c.download_zip
    def use_retained(e,dest):
        need(e==PARENT_ARCHIVE and dest==retained_parent and dest.is_file() and sha(dest)==e["artifact_digest"],"R1_NESTED_PARENT_BYTES")
    c.download_zip=use_retained
    try:
        parent,old_inputs=replay(root,out,c)
    finally:
        c.download_zip=original
    retained_parent.unlink()
    with zipfile.ZipFile(out/"sandbox-retained.zip") as z:
        for name in ("r1-replay.json","r1-input-stability-differences.json","parent-independent-replay.json","parent-inputs.json"):
            need(json.loads((out/name).read_text())==json.loads(z.read("validation/"+name)),"HISTORICAL_REPLAY_EQUAL:"+name)
    need(parent==json.loads((out/"parent-independent-replay.json").read_text()),"PARENT_REPLAY")
    need(all(old_rows[i].get(n)==v for i,rs in enumerate(r1rows) for n,v in rs.items()) and all(old_mp[i].get(n)==v for i,rs in enumerate(r1mp) for n,v in rs.items()),"R1_AXIOM_PRESERVATION")
    for k in ("parent_failure_lineage","v626_r1_failure","v621_r1_failure","v622_r1_failure","v623_r1_failure","v623_independent_failure"):
        need(prior[k]==parent[k],"PARENT_LINEAGE:"+k)
    # Reuse the fixed predecessor's exact import parser and limited recovery,
    # changing its input constants only AFTER historical replay is finished.
    parent_path=r.SOURCE
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=r.BLOB;r.PARENT_SOURCE_SHA=r.SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    olddeps=old_inputs["local_dependencies"]
    need(len(paths)==972 and set(paths)-set(olddeps)=={PARENT},"DEPENDENCY_CLOSURE")
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_DRIFT")
    need(set(external)==set(old_inputs["external_imports"])|{EXTRA},"EXTERNAL_IMPORT_DRIFT")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    import_paths={m:Path(plan["external_paths"][m]) for m in r.INHERITED_IMPORTS+[EXTRA]}
    need(all(sha(import_paths[k])==v for k,v in r.INHERITED_OLEANS.items()),"INHERITED_OLEAN_DRIFT")
    pa=out/"parent-audit.lean";parent_names=list(parent["axioms"])
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+r.NS+n+"\n" for n in parent_names))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    rows,issues=r.audit(log,r.NS,parent_names)
    need(rc==0 and not issues and not re.search(SEVERITY,log) and rows==parent["axioms"],"PARENT_AUDIT")
    save(out/"parent.json",{"axioms":rows,"seconds":dt,"lake_olean_sha256":sha(paths[PARENT][1]),"standalone_olean_sha256":PARENT_OLEAN})
    decls=[];sources=[]
    for i,(f,b,h,lines,nd,nt) in enumerate(FILES):
        raw=(candidate/f).read_bytes();txt=raw.decode()
        need(r.blob(raw)==b and hashlib.sha256(raw).hexdigest()==h and len(txt.splitlines())==lines,"CANDIDATE_IDENTITY:"+f)
        need(re.findall(r"(?m)^import (\S+)\s*$",txt)==([PARENT] if i==0 else [module(FILES[0][0]),EXTRA]),"CANDIDATE_IMPORTS")
        need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
        ds=inventory(txt,627);names=[d["name"] for d in ds]
        need(len(ds)==len(set(names))==nd and sum(d["kind"]=="theorem" for d in ds)==nt and names==re.findall(r"(?m)^#print axioms (selectedV627\w+)\s*$",txt),"CANDIDATE_INVENTORY")
        target=root/f;need(not target.exists(),"OVERWRITE_FORBIDDEN")
        with target.open("xb") as g:g.write(raw)
        decls.append(ds);sources.append(txt)
        save(out/f"inventory-{i}.json",ds)
    def snapshot():
        return {"sources":{f:sha(root/f) for f,*_ in FILES},"pins":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in import_paths.items()},"external_imports":sorted(external)}
    before=snapshot();save(out/"inputs-before.json",before)
    save(out/"input-comparison.json",{"same":before==old_before,"differences":differences(old_before,before)})
    need(before==old_before,"INDEPENDENT_INPUT_DRIFT")
    need(before["pins"]==old_inputs["pin_sha256"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1before.items() if k!="sources"},"R1_R2_INHERITED_INPUT_DRIFT")
    ds=[];dests=[];oles=[];ole_hashes=[];imports=[]
    for i,(f,*_) in enumerate(FILES):
        dest=out/f"module-{i}"
        ole=root/".lake/build/lib/lean"/(module(f).replace(".","/")+".olean")
        need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE");ole.parent.mkdir(parents=True,exist_ok=True)
        d=direct_eval(root,root/f,decls[i],dest,dest/"candidate.olean")
        imported=build_import(root,f,dest,decls[i],d["axioms"]) if d["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
        ds.append(d);imports.append(imported);dests.append(dest);oles.append(ole);ole_hashes.append(sha(ole) if ole.is_file() else None)
    save(out/"inputs-after-direct.json",snapshot())
    after=snapshot();save(out/"inputs-after.json",after)
    actual_direct_hashes=[d["olean_sha256"] for d in ds]
    actual_import_hashes=[d.get("olean_sha256") for d in imports]
    need(all(d["passed"] for d in ds) and all(d["passed"] for d in imports),"INDEPENDENT_BUILD")
    need([d["axioms"] for d in ds]==[d["axioms"] for d in imports]==old_rows,"INDEPENDENT_AXIOM_EQUALITY")
    need(actual_direct_hashes==old_direct_hashes and actual_import_hashes==ole_hashes==old_import_hashes==[sha(x) if x.is_file() else None for x in oles],"INDEPENDENT_OLEAN_BYTES")
    need(before==after==json.loads((out/"inputs-after-direct.json").read_text()),"INDEPENDENT_INPUT_MUTATION")
    dep=json.loads((out/"dependency-recovery.json").read_text())
    receipt={"status":"QI_V627_R2_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"candidate_files":prior["candidate_files"],"sandbox_head":R2["head"],"sandbox_tree":R2["tree"],"sandbox_artifact_sha256":R2["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":sum(len(d["axioms"]) for d in ds),"replayed_actual_mcp_audit_count":sum(map(len,old_mp)),"direct_seconds":sum(d["seconds"] for d in ds),"direct":ds,"lake_imports":imports,"axioms":old_rows,"mcp_axioms":old_mp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":actual_direct_hashes,"lake_import_olean_sha256":actual_import_hashes,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(rows),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"parent_independent_evidence":PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"v627_r1_failure":R1,"r1_archive_bytes_verified":True,"r1_axioms_preserved":True,"r1_full_source_diagnostics":True,"error_warning_sorryAx":[0,0,0],"historical_f125_concrete_transport":prior["historical_f125_concrete_transport"],"scope":prior["scope"],"merge_authority":False}
    for k in ("parent_failure_lineage","v626_r1_failure","v621_r1_failure","v622_r1_failure","v623_r1_failure","v623_independent_failure"):receipt[k]=parent[k]
    save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
