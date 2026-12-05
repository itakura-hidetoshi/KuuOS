#!/usr/bin/env python3
"""Qi v6.33 R1: actual Hom-category localization equivalence.
Replay the byte-verified v6.32 independent archive, including nested failures.
Fresh whole-source direct Lean, Lake import and actual Lean MCP.
No merge authority; preserve all diagnostics and source on failure.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v632_r2_sandbox as s
import qi_v632_r2_independent as parent
from qi_v632_r2_sandbox import p,i,r,need,save,sha
BASE="d867875d170abe19081b4c5a7eadb7b677a0dadd"
TREE="b11f14b29fbb976e3e8531a461ca61159464001a"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeHomCategoryEquivalenceV6_33.lean"
BLOB="4c48cae460d8f909521e22c81025b385f0674fee"
SOURCE_SHA="17301bd394a9691024e5f2a82438603893c4cee4a8e94385dae543309d6a5873"
SOURCE_LINES=232
DECL_COUNT=15
THEOREM_COUNT=5
NS="KUOS.Architecture.QiC60SharedEdgeV633."
PARENT=p.module(s.SOURCE)
EXTRA="Mathlib.CategoryTheory.Equivalence"
EXTRA_BLOB="9f222687af5d6b2140c5a1b0e572de1debf99af4"
CACHE=json.loads(os.environ["QI_V633_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47528676403,"job_id":145700802566,"artifact_id":15935869253,"artifact_digest":"eda81b292a73f34b3297aaee58be0dc45bdfff72167b95daf5b93decd29fa987","artifact_size":967100158,"head":"19999dffdce13ed94d1ad0a8f3a6692c8e2cfedf","tree":"b684a5245ba030e79a0c6523bd7276db4eeff693"}

def replay_parent(root,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v632-r2-independent.yml",
        parent.SB["head"],"Fresh independent modification Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v632-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v632-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        receipt=rd("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and receipt["status"]=="QI_V632_R2_INDEPENDENT_LEAN_GREEN" and receipt["validation_head"]==PARENT_EVIDENCE["head"] and receipt["canonical_head"]==s.BASE and receipt["canonical_tree"]==s.TREE,"PARENT_SCOPE")
        need(receipt["source"]==s.SOURCE and receipt["source_blob"]==s.BLOB and receipt["source_sha256"]==s.SOURCE_SHA and receipt["source_line_count"]==s.SOURCE_LINES and receipt["declaration_count"]==s.DECL_COUNT and receipt["theorem_count"]==s.THEOREM_COUNT,"PARENT_SOURCE_SCOPE")
        need(receipt["sandbox_head"]==parent.SB["head"] and receipt["sandbox_tree"]==parent.SB["tree"] and receipt["sandbox_artifact_sha256"]==parent.SB["artifact_digest"] and receipt["canonical_cache"]==s.CACHE,"PARENT_SANDBOX_SCOPE")
        need(receipt["direct_audit_count"]==15 and receipt["replayed_actual_mcp_audit_count"]==8 and receipt["fresh_mcp_calls"]==0 and receipt["parent_audit_count"]==18 and receipt["parent_dependency_matches"]==977 and receipt["local_dependency_count"]==978 and receipt["error_warning_sorryAx"]==[0,0,0] and receipt["merge_authority"] is False,"PARENT_AUDIT_SCOPE")
        need(all(receipt[k] is True for k in ("fresh_independent_direct","fresh_independent_lake_imports","direct_olean_bytes_equal","lake_import_olean_bytes_equal","input_stable","parent_archive_bytes_verified","parent_nested_failure_replayed","v632_r1_failure_replayed","v632_r1_axioms_preserved")),"PARENT_CERTIFICATION")
        need(receipt["direct_olean_sha256"]==parent.DIRECT_HASH and receipt["lake_import_olean_sha256"]==parent.IMPORT_HASH and receipt["parent_independent_evidence"]==s.PARENT_EVIDENCE and receipt["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and receipt["scope"]=="GENUINE_C60_FIXED_ENDPOINT_MODIFICATION_DESCENT" and all(receipt[k]=="PROVED" for k in ("strict_lift_five_coherence_laws","strict_cone_equivalence_naturality","strong_transformation_descent","modification_descent","identity_vertical_composition_preservation")),"PARENT_HASHES_AND_SCOPE")
        nested=tmp/"sandbox-retained.zip"
        p.copy_member(z,"validation/sandbox-retained.zip",nested,parent.SB)
        original=c.download_zip
        def retained(e,dest):
            need(e==parent.SB and dest==nested and dest.is_file() and sha(dest)==e["artifact_digest"],"RETAINED_SANDBOX")
        c.download_zip=retained
        try:
            sb,before,rows,mp,prior,old=parent.replay_sandbox(root,root,tmp,c)
        finally:
            c.download_zip=original
        need(rows==receipt["axioms"] and mp==receipt["mcp_axioms"],"PARENT_SANDBOX_REPLAY")
        need(before==rd("inputs-before.json")==rd("inputs-after.json")==rd("inputs-after-direct.json"),"PARENT_INPUTS")
        raw=(root/s.SOURCE).read_bytes()
        need(r.blob(raw)==s.BLOB and hashlib.sha256(raw).hexdigest()==s.SOURCE_SHA and len(raw.decode().splitlines())==s.SOURCE_LINES,"PARENT_SOURCE_BYTES")
        need(z.read("validation/candidate-source.lean")==raw,"PARENT_RETAINED_SOURCE_BYTES")
        ds=p.inventory(raw.decode(),632);names=[d["name"] for d in ds]
        need(ds==rd("inventory.json") and len(names)==15,"PARENT_INVENTORY")
        direct=rd("module/direct.json");imp=rd("module/lake-import.json")
        log=z.read("validation/module/direct.log").decode()
        ar,issues=r.audit(log,s.NS,names)
        need(direct==receipt["direct"] and imp==receipt["lake_import"] and direct["passed"] is True and imp["passed"] is True and not issues and not re.search(p.SEVERITY,log) and ar==rows==direct["axioms"]==imp["axioms"],"PARENT_DIRECT_REPLAY")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==parent.DIRECT_HASH,"PARENT_STANDALONE_BYTES")
        ilog=z.read("validation/module/import-audit.log").decode()
        iar,iissues=r.audit(ilog,s.NS,names)
        need(not iissues and not re.search(p.SEVERITY,ilog) and iar==ar and imp["olean_sha256"]==parent.IMPORT_HASH,"PARENT_IMPORT_REPLAY")
        for k in ("sandbox-replay.json","parent-independent-replay.json","parent-inputs.json","r1-replay.json"):
            need(json.loads((tmp/k).read_text())==rd(k),"HISTORICAL_REPLAY:"+k)
        for k in parent.LINEAGE:
            need(receipt[k]==sb[k]==prior[k],"PARENT_LINEAGE:"+k)
        for k in parent.REPAIR_LINEAGE:
            need(receipt[k]==sb[k],"PARENT_REPAIR_LINEAGE:"+k)
    save(out/"parent-independent-replay.json",receipt)
    save(out/"parent-inputs.json",before)
    print("QI_V633_PARENT_REPLAY",len(rows),len(mp),len(before["local_dependencies"]),flush=True)
    return receipt,before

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
    expected_paths=[".github/workflows/qi-v633-r1-sandbox.yml","formal/KUOS/Architecture/QiC60SharedEdgeHomCategoryEquivalenceV6_33.lean","scripts/qi_v621_r2_sandbox.py","scripts/qi_v622_r2_sandbox.py","scripts/qi_v623_r2_independent_retry.py","scripts/qi_v623_r2_sandbox.py","scripts/qi_v624_r1_independent.py","scripts/qi_v624_r1_sandbox.py","scripts/qi_v625_r1_independent.py","scripts/qi_v625_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_independent.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v628_r1_independent.py","scripts/qi_v628_r1_sandbox.py","scripts/qi_v629_r1_independent.py","scripts/qi_v629_r1_sandbox.py","scripts/qi_v630_r1_independent.py","scripts/qi_v630_r1_sandbox.py","scripts/qi_v631_r3_independent.py","scripts/qi_v631_r3_sandbox.py","scripts/qi_v632_r2_independent.py","scripts/qi_v632_r2_sandbox.py","scripts/qi_v633_r1_sandbox.py"]
    diff=r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines()
    need(sorted(diff)==sorted("A\t"+p for p in expected_paths),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    prior,old=replay_parent(root,out,c)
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v633-R1","version":"1"}})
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
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable
    receipt={"status":"QI_V633_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr is not None else 0,"input_stable":stable,"input_drift":delta,"local_dependency_count":len(paths),"parent_dependency_matches":len(olddeps),"parent_audit_count":len(ar),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":prior["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_HOM_CATEGORY_EQUIVALENCE","strict_lift_five_coherence_laws":prior["strict_lift_five_coherence_laws"],"strict_cone_equivalence_naturality":prior["strict_cone_equivalence_naturality"],"strong_transformation_descent":prior["strong_transformation_descent"],"modification_descent":prior["modification_descent"],"identity_vertical_composition_preservation":prior["identity_vertical_composition_preservation"],"hom_category_equivalence":"PROVED" if ok else "NOT_CERTIFIED","independent_ci":False,"merge_authority":False}
    for k in parent.LINEAGE+parent.REPAIR_LINEAGE:receipt[k]=prior[k]
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
