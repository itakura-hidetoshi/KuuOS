#!/usr/bin/env python3
"""Qi v6.33 R3: exact unused binder rename, retaining complete R1/R2 evidence.
Fresh direct Lean, Lake import and actual full-source Lean MCP evaluation.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v633_r2_sandbox as q2
from qi_v633_r2_sandbox import q,s,parent,p,i,r,need,save,sha,BASE,TREE,SOURCE,NS,PARENT,EXTRA,EXTRA_BLOB,CACHE,PARENT_EVIDENCE,R1
BLOB="c162b14a316e76aea0e1bc1f2b13e3f4ebc6a142"
SOURCE_SHA="76d4767d4869c34c689230ac2a0c4ccec8883bf2d34105c3b22c1ed500cc3b22"
SOURCE_LINES=247
DECL_COUNT=17
THEOREM_COUNT=5
R2={"run_id":47533868895,"job_id":145716841396,"artifact_id":15938487260,"artifact_digest":"a605b817cce52e32b9cb1452c2f48fe9bdd7af40a3b16e54a8d0d700a5f98193","artifact_size":969753159,"head":"2ef6f87af5f79f9df1ae058189903e7cc3c44a67","tree":"3bd450ae706025aa8d762897140c3398dafc5d5a","source_blob":"98603478b62f5e1a6369ac1a679ebdc9389b5dae","source_sha256":"c1ca4879c6dd3e756ec7968d0997801690ec6a851cbfd90fc29440efd8c12897"}
R2_ROWS={"SelectedV633Hom":["Classical.choice","Quot.sound","propext"],"selectedV633Category":["Classical.choice","Quot.sound","propext"],"selectedV633Comp":["Classical.choice","Quot.sound","propext"],"selectedV633Comp_heq":[],"selectedV633Equivalence_functor":["Classical.choice","Quot.sound","propext"],"selectedV633Evaluation":["Classical.choice","Quot.sound","propext"],"selectedV633FixedHomEquiv":["Classical.choice","Quot.sound","propext"],"selectedV633FullyFaithful":["Classical.choice","Quot.sound","propext"],"selectedV633GlobalHomCategory":["Classical.choice","Quot.sound","propext"],"selectedV633HomCategoryEquivalence":["Classical.choice","Quot.sound","propext"],"selectedV633Hom_ext":["Classical.choice","Quot.sound","propext"],"selectedV633Id":["Classical.choice","Quot.sound","propext"],"selectedV633Id_heq":[],"selectedV633LocalizeFunctor":["Classical.choice","Quot.sound","propext"],"selectedV633LocalizeHom":["Classical.choice","Quot.sound","propext"],"selectedV633ObjectSurjective":["Classical.choice","Quot.sound","propext"],"selectedV633SiteHomCategory":["Classical.choice","Quot.sound","propext"]}
R2_MCP={"selectedV633Comp_heq":[],"selectedV633Equivalence_functor":["Classical.choice","Quot.sound","propext"],"selectedV633Hom_ext":["Classical.choice","Quot.sound","propext"],"selectedV633Id_heq":[],"selectedV633ObjectSurjective":["Classical.choice","Quot.sound","propext"]}
R2_DIAGNOSTICS=[["141","9","error","unused variable `T`"],["142","11","error","unused variable `m`"],["142","13","error","unused variable `n`"]]
OLD_BINDERS="  map_id T := rfl\n  map_comp m n := rfl\n"
NEW_BINDERS="  map_id _ := rfl\n  map_comp _ _ := rfl\n"

def replay_failed_r2(root,candidate,out,c):
    e=R2
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R2_ARCHIVE")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R2_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v633-r2-sandbox.yml","R2_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R2_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R2_JOBS")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Evaluate complete Hom-category equivalence candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R2_JOB")
    save(out/"v633-r2-job.json",jobs)
    archive=out/"v633-r2-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R2_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v633-r2-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"R2_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        raw=z.read("validation/candidate-source.lean")
        need(r.blob(raw)==e["source_blob"]==q2.BLOB and hashlib.sha256(raw).hexdigest()==e["source_sha256"]==q2.SOURCE_SHA,"R2_SOURCE_BYTES")
        (out/"r2-source.lean").write_bytes(raw)
        txt=raw.decode();new=(candidate/SOURCE).read_text()
        need(txt.count(OLD_BINDERS)==1 and txt.replace(OLD_BINDERS,NEW_BINDERS)==new,"EXACT_BINDER_REPAIR")
        need([k for k,(a,b) in enumerate(zip(txt.splitlines(),new.splitlines()),1) if a!=b]==[141,142] and len(txt.splitlines())==len(new.splitlines())==247,"R2_REPAIR_LINES")
        ds=p.inventory(txt,633);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(ds==rd("inventory.json") and len(names)==17 and len(thms)==5,"R2_INVENTORY")
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["validation_head"]==e["head"] and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["canonical_cache"]==CACHE,"R2_RECEIPT_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["source_line_count"]==247 and sb["declaration_count"]==17 and sb["theorem_count"]==5,"R2_SOURCE_SCOPE")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_nested_failure_replayed"] is True and sb["parent_audit_count"]==15 and sb["parent_dependency_matches"]==978 and sb["local_dependency_count"]==979 and sb["input_stable"] is True and sb["mcp_errors"]==[] and sb["merge_authority"] is False and sb["independent_ci"] is False and sb["v633_r1_failure"]==R1 and sb["v633_r1_failure_replayed"] is True and sb["v633_r1_axioms_preserved"] is True,"R2_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        rows,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["passed"] is False and dr["exit_code"]==1 and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R2_DIRECT_STATUS")
        need(rows==dr["axioms"]==R2_ROWS and issues==dr["issues"]==dr["missing"]==[],"R2_DIRECT_AUDITS")
        diag=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): (error|warning)(?:\([^)]*\))?: ([^\n]+)",log)
        need([list(x) for x in diag]==R2_DIAGNOSTICS and len(diag)==3,"R2_ALL_DIRECT_DIAGNOSTICS")
        coverage={}
        for sev in ("error","warning"):
            resp=rd("module/mcp-diagnostics-"+sev+".json")
            d=r.structured(resp)
            cv={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            need(cv==mr["coverage"][sev]=={"success":True,"partial":False,"timed_out":False,"failed_dependencies":[]} and d.get("items")==[],"R2_MCP_FULL_DIAGNOSTICS")
            save(out/("r2-mcp-diagnostics-"+sev+".json"),resp)
            coverage[sev]=cv
        mp={}
        for nidx,n in enumerate(thms):
            resp=rd("module/mcp-verify-%02d.json"%nidx)
            save(out/("r2-mcp-verify-%02d.json"%nidx),resp)
            d=r.structured(resp)
            need(d.get("warnings")==[],"R2_MCP_WARNINGS:"+n)
            mp[n]=r.normalized(d.get("axioms"))
            need(mp[n]==rows[n],"R2_MCP_AXIOM:"+n)
        need(mp==mr["axioms"]==R2_MCP and mr["errors"]==[] and mr["passed"] is True and sb["direct_axiom_count"]==17 and sb["mcp_theorem_count"]==5,"R2_MCP_REPLAY")
        states=rd("module/declaration-observations.json")
        need([x["name"] for x in states]==names and all(x["mcp_diagnostic_coverage"]==coverage for x in states),"R2_ALL_DECLARATIONS")
        for st in states:
            n=st["name"]
            need(st["direct"]=="standard_axioms_observed" and st["mcp"]==("standard_axioms_observed" if n in thms else "not_individually_queried"),"R2_DECLARATION_STATE:"+n)
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]} and len(before["local_dependencies"])==979,"R2_INPUT_STABILITY")
        # Re-evaluate the exact nested R1 with the retained R2 source as its
        # repair endpoint, not with the subsequently modified R3 source.
        r1out=tmp/"r1";r1out.mkdir()
        r1zip=r1out/"v633-r1-failure-retained.zip"
        p.copy_member(z,"validation/v633-r1-failure-retained.zip",r1zip,R1)
        oldcandidate=tmp/"r2-candidate"
        oldsource=oldcandidate/SOURCE
        oldsource.parent.mkdir(parents=True)
        oldsource.write_bytes(raw)
        original=c.download_zip
        def retained_r1(e,dest):
            need(e==R1 and dest==r1zip and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"R2_RETAINED_R1")
        c.download_zip=retained_r1
        try:
            inputs1,parentzip,rows1,mp1=q2.replay_failed_r1(root,oldcandidate,r1out,c)
        finally:
            c.download_zip=original
        need({k:v for k,v in inputs1.items() if k!="sources"}=={k:v for k,v in before.items() if k!="sources"},"R1_R2_INPUT_DRIFT")
        need(all(rows.get(n)==v for n,v in rows1.items()) and all(mp.get(n)==v for n,v in mp1.items()),"R2_R1_AXIOMS_PRESERVED")
        need(json.loads((r1out/"r1-replay.json").read_text())==rd("r1-replay.json"),"R2_R1_REPLAY_EQUAL")
        for n in ("r1-replay.json","v633-r1-job.json"):
            save(out/n,json.loads((r1out/n).read_text()))
        for n in ("parent-independent-replay.json","parent-inputs.json"):
            save(out/("r2-expected-"+n),rd(n))
        dest=out/"v632-independent-retained.zip"
        need(not dest.exists() and sha(parentzip)==PARENT_EVIDENCE["artifact_digest"],"R2_PARENT_ARCHIVE")
        parentzip.rename(dest)
    save(out/"r2-replay.json",{"evidence":e,"whole_source_count":17,"direct_axioms":rows,"mcp_axioms":mp,"all_direct_diagnostics":[list(x) for x in diag],"repair_lines":[141,142],"mcp_full_diagnostics":True,"archive_bytes_verified":True,"source_bytes_verified":True,"exact_binder_repair":True,"input_stable":True,"nested_r1_replayed":True})
    print("QI_V633_R2_REPLAY",17,5,17,5,3,flush=True)
    return before,dest,rows,mp

def main():
    parser=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):parser.add_argument("--"+k,type=Path,required=True)
    a=parser.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, tool_map, DISABLED_DURING_PROBE, server_version
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_SCOPE")
    expected_paths=[".github/workflows/qi-v633-r3-sandbox.yml","formal/KUOS/Architecture/QiC60SharedEdgeHomCategoryEquivalenceV6_33.lean","scripts/qi_v621_r2_sandbox.py","scripts/qi_v622_r2_sandbox.py","scripts/qi_v623_r2_independent_retry.py","scripts/qi_v623_r2_sandbox.py","scripts/qi_v624_r1_independent.py","scripts/qi_v624_r1_sandbox.py","scripts/qi_v625_r1_independent.py","scripts/qi_v625_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_independent.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v628_r1_independent.py","scripts/qi_v628_r1_sandbox.py","scripts/qi_v629_r1_independent.py","scripts/qi_v629_r1_sandbox.py","scripts/qi_v630_r1_independent.py","scripts/qi_v630_r1_sandbox.py","scripts/qi_v631_r3_independent.py","scripts/qi_v631_r3_sandbox.py","scripts/qi_v632_r2_independent.py","scripts/qi_v632_r2_sandbox.py","scripts/qi_v633_r1_sandbox.py","scripts/qi_v633_r2_sandbox.py","scripts/qi_v633_r3_sandbox.py"]
    diff=r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines()
    need(sorted(diff)==sorted("A\t"+p for p in expected_paths),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failed_inputs,parentzip,r2_rows,r2_mp=replay_failed_r2(root,candidate,out,c)
    original=c.download_zip
    def retained(e,dest):
        need(e==PARENT_EVIDENCE and dest==parentzip and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"R2_RETAINED_PARENT")
    c.download_zip=retained
    try:
        prior,old=q.replay_parent(root,out,c)
    finally:
        c.download_zip=original
    parentzip.unlink()
    for n in ("parent-independent-replay.json","parent-inputs.json"):
        need(json.loads((out/n).read_text())==json.loads((out/("r2-expected-"+n)).read_text()),"R2_PARENT_REPLAY_EQUAL:"+n)

    need(r.blob((root/".lake/packages/mathlib"/(EXTRA.replace(".","/")+".lean")).read_bytes())==EXTRA_BLOB,"EXTRA_IMPORT_BLOB")
    # Reuse certified dependency parser and bounded recovery only.
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=s.BLOB;r.PARENT_SOURCE_SHA=s.SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    olddeps=old["local_dependencies"]
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(len(paths)==979 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]["source"]==s.SOURCE_SHA and fresh[PARENT]["olean"]==parent.IMPORT_HASH,"PARENT_IMPORT_BYTES")
    need(set(external)==set(old["external_imports"]),"EXTERNAL_IMPORTS")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need({m:sha(extpaths[m]) for m in old["external_oleans"]}==old["external_oleans"],"EXTERNAL_OLEAN_IDENTITY")
    snapshot_extra=s.extra_closure(root,out)
    parent_rows=prior["axioms"]
    need(len(parent_rows)==15,"PARENT_DECLARATIONS")
    pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+s.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,s.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOMS")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":parent.IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT,EXTRA],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,633);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ((?:[sS]elected)V633\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in failed_inputs.items() if k!="sources"},"R2_R3_INPUT_DRIFT")
    extold=old["external_mathlib_closure"]
    extnew=before["external_mathlib_closure"]
    need(extnew==extold and EXTRA in extnew["graph"],"INHERITED_EXTERNAL_CLOSURE")
    save(out/"parent-external-closure-comparison.json",{"old_graph":len(extold["graph"]),"new_graph":len(extnew["graph"]),"old_boundary":len(extold["package_boundary"]),"new_boundary":len(extnew["package_boundary"]),"inherited_match":True})
    # Use the same proven direct and MCP evaluator with the new namespace.
    p.NS=NS
    dest=out/"module"
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None
    ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v633-R3","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=p.mcp_eval(root,SOURCE,ds,dest,dr,client)
    except Exception as e:errors.append(str(e))
    finally:
        if client is not None:
            try:client.close()
            except Exception as e:errors.append(str(e))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None,"import_olean_before_mcp":ih,"import_olean_after_mcp":sha(ole) if ole.is_file() else None}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"] and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]
    axioms_preserved=all(dr["axioms"].get(n)==v for n,v in r2_rows.items()) and mr is not None and all(mr["axioms"].get(n)==v for n,v in r2_mp.items())
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and axioms_preserved
    receipt={"status":"QI_V633_R3_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr is not None else 0,"input_stable":stable,"input_drift":delta,"local_dependency_count":len(paths),"parent_dependency_matches":len(olddeps),"parent_audit_count":len(ar),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":prior["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_HOM_CATEGORY_EQUIVALENCE","strict_lift_five_coherence_laws":prior["strict_lift_five_coherence_laws"],"strict_cone_equivalence_naturality":prior["strict_cone_equivalence_naturality"],"strong_transformation_descent":prior["strong_transformation_descent"],"modification_descent":prior["modification_descent"],"identity_vertical_composition_preservation":prior["identity_vertical_composition_preservation"],"hom_category_equivalence":"PROVED" if ok else "NOT_CERTIFIED","independent_ci":False,"merge_authority":False}
    for k in parent.LINEAGE+parent.REPAIR_LINEAGE:receipt[k]=prior[k]
    receipt["v633_r1_failure"]=R1;receipt["v633_r1_failure_replayed"]=True;receipt["v633_r1_axioms_preserved"]=bool(axioms_preserved)
    receipt["v633_r2_failure"]=R2;receipt["v633_r2_failure_replayed"]=True;receipt["v633_r2_axioms_preserved"]=bool(axioms_preserved)
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
