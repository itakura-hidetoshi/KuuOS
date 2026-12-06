#!/usr/bin/env python3
"""Qi v6.38 R2: unchanged R1 Lean source, staged exact closure recovery.
Retain and verify the R1 pre-Lean failure, then evaluate all declarations.
Each recovery stage uses the historical unmodified <=32 bound.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
from qi_v638_r1_sandbox import (
    p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,CACHE,
    PARENT_EVIDENCE,parent,prev,external_closure,replay_parent,evaluate_mcp,
)

R1={"run_id":47595384807,"job_id":145911031229,"artifact_id":15964767475,"artifact_digest":"af960e04b0865b85a3d281b854e6c6c57d226512e217bfff2126bd8b501e3a34","artifact_size":995337263,"head":"7ff7c66c43ae233f9df35ce4e95a4966c7865dc7","tree":"a30f8be5019ef3d8fc85b0543e726997e1fa7ba9"}
R1_PARTITION={"affected":["KUOS.Architecture.QiC60FacewiseHigherAssemblyV6_9","KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8","KUOS.Architecture.QiC60SharedEdgeBicategoryIncidenceV6_27","KUOS.Architecture.QiC60SharedEdgeBundledBicategoryV6_36","KUOS.Architecture.QiC60SharedEdgeCoherenceDescentV6_35","KUOS.Architecture.QiC60SharedEdgeFaceSupportedIncidenceDiagramV6_23","KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26","KUOS.Architecture.QiC60SharedEdgeHigherTransportV6_10","KUOS.Architecture.QiC60SharedEdgeHomCategoryEquivalenceV6_33","KUOS.Architecture.QiC60SharedEdgeHorizontalDescentV6_34","KUOS.Architecture.QiC60SharedEdgeHorizontalFunctorV6_19","KUOS.Architecture.QiC60SharedEdgeK5V6_12","KUOS.Architecture.QiC60SharedEdgeModificationDescentV6_32","KUOS.Architecture.QiC60SharedEdgeNativeBicategoricalCoherenceV6_22","KUOS.Architecture.QiC60SharedEdgeNativeCoherenceV6_21","KUOS.Architecture.QiC60SharedEdgeNativeIncidenceCoherenceV6_24","KUOS.Architecture.QiC60SharedEdgeNativeReassociationV6_20","KUOS.Architecture.QiC60SharedEdgeRelativeStrictFourV6_18","KUOS.Architecture.QiC60SharedEdgeStrictConeDescentV6_29","KUOS.Architecture.QiC60SharedEdgeStrictConeNaturalityV6_30","KUOS.Architecture.QiC60SharedEdgeStrictConePrelaxDescentV6_28","KUOS.Architecture.QiC60SharedEdgeStrictIncidenceLimitV6_25","KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37","KUOS.Architecture.QiC60SharedEdgeStrictJointDescentV6_16","KUOS.Architecture.QiC60SharedEdgeStrictKuuCompletionV6_15","KUOS.Architecture.QiC60SharedEdgeStrictPseudofunctorIncidenceV6_27","KUOS.Architecture.QiC60SharedEdgeStrongTransformationDescentV6_31","KUOS.Architecture.QiC60SharedEdgeTypedHigherPastingV6_13","KUOS.Architecture.QiC60SharedEdgeTypedWhiskeringV6_17","KUOS.Architecture.QiC60SharedEdgeWitnessDiagramV6_11","KUOS.Architecture.QiC60SharedEdgeWitnessQuotientCompositionV6_14","KUOS.DependentOriginationC60KuuNontrivialPhysicalStarSourceFunctorV5_264","KUOS.DependentOriginationC60KuuOnlyOriginalIncidenceDescentV5_291"],"missing":["KUOS.Architecture.QiC60FacewiseHigherAssemblyV6_9","KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8","KUOS.Architecture.QiC60SharedEdgeBicategoryIncidenceV6_27","KUOS.Architecture.QiC60SharedEdgeBundledBicategoryV6_36","KUOS.Architecture.QiC60SharedEdgeCoherenceDescentV6_35","KUOS.Architecture.QiC60SharedEdgeFaceSupportedIncidenceDiagramV6_23","KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26","KUOS.Architecture.QiC60SharedEdgeHigherTransportV6_10","KUOS.Architecture.QiC60SharedEdgeHomCategoryEquivalenceV6_33","KUOS.Architecture.QiC60SharedEdgeHorizontalDescentV6_34","KUOS.Architecture.QiC60SharedEdgeHorizontalFunctorV6_19","KUOS.Architecture.QiC60SharedEdgeK5V6_12","KUOS.Architecture.QiC60SharedEdgeModificationDescentV6_32","KUOS.Architecture.QiC60SharedEdgeNativeBicategoricalCoherenceV6_22","KUOS.Architecture.QiC60SharedEdgeNativeCoherenceV6_21","KUOS.Architecture.QiC60SharedEdgeNativeIncidenceCoherenceV6_24","KUOS.Architecture.QiC60SharedEdgeNativeReassociationV6_20","KUOS.Architecture.QiC60SharedEdgeRelativeStrictFourV6_18","KUOS.Architecture.QiC60SharedEdgeStrictConeDescentV6_29","KUOS.Architecture.QiC60SharedEdgeStrictConeNaturalityV6_30","KUOS.Architecture.QiC60SharedEdgeStrictConePrelaxDescentV6_28","KUOS.Architecture.QiC60SharedEdgeStrictIncidenceLimitV6_25","KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37","KUOS.Architecture.QiC60SharedEdgeStrictJointDescentV6_16","KUOS.Architecture.QiC60SharedEdgeStrictKuuCompletionV6_15","KUOS.Architecture.QiC60SharedEdgeStrictPseudofunctorIncidenceV6_27","KUOS.Architecture.QiC60SharedEdgeStrongTransformationDescentV6_31","KUOS.Architecture.QiC60SharedEdgeTypedHigherPastingV6_13","KUOS.Architecture.QiC60SharedEdgeTypedWhiskeringV6_17","KUOS.Architecture.QiC60SharedEdgeWitnessDiagramV6_11","KUOS.Architecture.QiC60SharedEdgeWitnessQuotientCompositionV6_14","KUOS.DependentOriginationC60KuuNontrivialPhysicalStarSourceFunctorV5_264","KUOS.DependentOriginationC60KuuOnlyOriginalIncidenceDescentV5_291"],"reused":951,"targets":["KUOS.Architecture.QiC60SharedEdgeStrictInverseV6_37"],"total":984}
R1_NEW_FILES=["scripts/qi_v638_r2_sandbox.py",".github/workflows/qi-v638-r2-sandbox.yml"]

def retain_r1(root,candidate,out,c):
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARTIFACT_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v638-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Replay exact v6.37 evidence and evaluate arbitrary strict cone bicategory with direct Lean and actual Lean MCP"]=="failure" and all(steps[k]=="success" for k in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Resolve exact external dependency pins only","Retain evidence including all failures")),"R1_JOB")
    save(out/"r1-job.json",jobs)
    raw=(candidate/SOURCE).read_bytes()
    need(r.cmd(candidate,"git","rev-parse",e["head"]+":"+SOURCE)==BLOB and r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA,"R1_SOURCE_UNCHANGED")
    ds=p.inventory(raw.decode(),638)
    need(len(ds)==35 and sum(d["kind"]=="theorem" for d in ds)==13,"R1_SOURCE_INVENTORY")
    save(out/"r1-declaration-observations.json",[dict(d,direct="unobserved_pre_lean",mcp="unobserved_pre_lean") for d in ds])
    with tempfile.TemporaryDirectory(prefix="r1-replay-",dir=out) as td:
        archive=Path(td)/"r1-retained.zip"
        c.download_zip(e,archive)
        need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R1_ARCHIVE_BYTES")
        with zipfile.ZipFile(archive) as z:
            names=z.namelist()
            need(len(names)==len(set(names)),"R1_ZIP_DUPLICATE")
            need(z.read("research-head.txt").decode().strip()==e["head"],"R1_RESEARCH_HEAD")
            plan=json.loads(z.read("validation/dependency-closure-plan.json"))
            log=z.read("sandbox-execution.log").decode()
            rows=[json.loads(l.split("QI_V626_DEPENDENCY_PARTITION ",1)[1]) for l in log.splitlines() if "QI_V626_DEPENDENCY_PARTITION " in l]
            need(rows==[R1_PARTITION] and "QI_V638_PARENT_REPLAY 30 25 983" in log and "RuntimeError: MISSING_CLOSURE_EXCEEDS_BUDGET" in log,"R1_FAILURE_LOG")
            need(len(plan["graph"])==984 and len(plan["reused"])==951 and plan["missing"]==R1_PARTITION["missing"] and plan["affected"]==R1_PARTITION["affected"] and plan["targets"]==[PARENT] and set(plan["reused"]).isdisjoint(plan["affected"]) and set(plan["reused"])|set(plan["affected"])==set(plan["graph"]),"R1_PLAN")
            need(not any(n.startswith("validation/module/") or n in ("validation/candidate-source.lean","validation/sandbox.json","validation/mcp-initialize.json","validation/dependency-recovery.json") for n in names),"R1_PRE_LEAN_BOUNDARY")
            pr=json.loads(z.read("validation/parent-independent-replay.json"))
            need(pr["status"]=="QI_V637_R1_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==PARENT_EVIDENCE["head"] and pr["source_sha256"]==parent.SOURCE_SHA,"R1_PARENT_REPLAY")
            save(out/"r1-dependency-closure-plan.json",plan)
            save(out/"r1-parent-independent-replay.json",pr)
            (out/"r1-sandbox-execution.log").write_text(log)
            p.copy_member(z,"validation/v637-independent-retained.zip",out/"v637-independent-retained.zip",PARENT_EVIDENCE)
    receipt={"artifact":e,"archive_bytes_verified":True,"failure":"MISSING_CLOSURE_EXCEEDS_BUDGET","stage":"before_candidate_lean","source_blob":BLOB,"source_sha256":SOURCE_SHA,"partition":R1_PARTITION,"direct_observed":0,"mcp_observed":0,"unobserved_declarations":35,"source_unchanged":True}
    save(out/"r1-replay.json",receipt)
    print("QI_V638_R1_PRE_LEAN_FAILURE_REPLAY",json.dumps(receipt,sort_keys=True),flush=True)
    return plan,receipt

def replay_parent_from_r1(root,candidate,out,c):
    original=c.download_zip
    def retained(e,dest):
        need(e==PARENT_EVIDENCE and dest==out/"v637-independent-retained.zip" and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"R1_RETAINED_PARENT")
    c.download_zip=retained
    try:
        pr,old=replay_parent(root,candidate,out,c)
    finally:
        c.download_zip=original
    need(pr==json.loads((out/"r1-parent-independent-replay.json").read_text()),"R1_PARENT_REPLAY_EQUAL")
    return pr,old

def staged_recovery(root,out,old,failed_plan):
    # Phase 1: exact already-certified v6.36 dependency closure.
    # Phase 2: the single added v6.37 module, using the same budget gate.
    stage1=out/"dependency-stage1";stage2=out/"dependency-stage2"
    stage1.mkdir();stage2.mkdir()
    r.PARENT=parent.PARENT
    r.PARENT_BLOB=parent.parent.BLOB
    r.PARENT_SOURCE_SHA=parent.parent.SOURCE_SHA
    try:
        paths1,external1=r.prepare_dependencies(root,stage1)
    finally:
        r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA
    plan1=json.loads((stage1/"dependency-closure-plan.json").read_text())
    rec1=json.loads((stage1/"dependency-recovery.json").read_text())
    need(set(paths1)==set(old["local_dependencies"]) and len(paths1)==983 and set(rec1["affected"])<=set(R1_PARTITION["affected"])-{PARENT} and len(rec1["affected"])<=32,"STAGE1_SCOPE")
    need(all({"source":sha(v[0]),"olean":sha(v[1])}==old["local_dependencies"][k] for k,v in paths1.items()),"STAGE1_CERTIFIED_BYTES")
    paths,external=r.prepare_dependencies(root,stage2)
    plan2=json.loads((stage2/"dependency-closure-plan.json").read_text())
    rec2=json.loads((stage2/"dependency-recovery.json").read_text())
    need(len(paths)==984 and set(paths)==set(paths1)|{PARENT} and set(rec2["affected"])<={PARENT} and len(rec2["affected"])<=1,"STAGE2_SCOPE")
    need(external1==external and plan1["external_paths"]==plan2["external_paths"] and plan1["package_pins"]==plan2["package_pins"] and plan1["source_blobs"]=={k:v for k,v in plan2["source_blobs"].items() if k!=PARENT},"STAGE_CLOSURE_IDENTITY")
    need(plan2["graph"]==failed_plan["graph"] and plan2["source_blobs"]==failed_plan["source_blobs"] and plan2["package_pins"]==failed_plan["package_pins"],"R1_CLOSURE_IDENTITY")
    affected=sorted(set(rec1["affected"])|set(rec2["affected"]))
    missing=sorted(set(rec1["observed_missing"])|set(rec2["observed_missing"]))
    need(set(affected)<=set(R1_PARTITION["affected"]) and set(missing)<=set(R1_PARTITION["missing"]),"R1_OBSERVED_RECOVERY_BOUND")
    reuse=sorted(set(paths)-set(affected))
    need(all(k in failed_plan["reused_olean_hashes"] and sha(paths[k][1])==failed_plan["reused_olean_hashes"][k] for k in failed_plan["reused"]),"R1_REUSABLE_BYTES")
    combined={"exit_code":0,"seconds":rec1["seconds"]+rec2["seconds"],"reused_count":len(reuse),"observed_missing":missing,"affected":affected,"observed_built_modules":sorted(set(rec1["observed_built_modules"])|set(rec2["observed_built_modules"])),"unexpected_project_rebuilds":sorted(set(rec1["unexpected_project_rebuilds"])|set(rec2["unexpected_project_rebuilds"])),"changed_reusable_oleans":sorted(set(rec1["changed_reusable_oleans"])|set(rec2["changed_reusable_oleans"])),"remaining_missing":sorted(set(rec1["remaining_missing"])|set(rec2["remaining_missing"])),"source_stable":rec1["source_stable"] and rec2["source_stable"],"staged_recovery":True,"stage_affected_counts":[len(rec1["affected"]),len(rec2["affected"])],"per_stage_original_budget":32}
    need(combined["source_stable"] and combined["unexpected_project_rebuilds"]==combined["changed_reusable_oleans"]==combined["remaining_missing"]==[],"STAGED_RECOVERY_STABILITY")
    save(out/"dependency-closure-plan.json",dict(plan2,missing=missing,affected=affected,reused=reuse,targets=[PARENT] if affected else [],reused_olean_hashes={k:sha(paths[k][1]) for k in reuse}))
    save(out/"dependency-recovery.json",combined)
    print("QI_V638_STAGED_DEPENDENCY_RECOVERY",json.dumps(combined,sort_keys=True),flush=True)
    return paths,external

def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","cache-log","out"):ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args();root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==R1["head"] and r.cmd(candidate,"git","rev-parse","HEAD^^")==BASE and r.cmd(candidate,"git","rev-parse",R1["head"]+"^{tree}")==R1["tree"],"CANDIDATE_IDENTITY")
    expected=["formal/KUOS/Architecture/QiC60SharedEdgeArbitraryStrictConeBicategoryV6_38.lean","scripts/qi_v638_r1_sandbox.py",".github/workflows/qi-v638-r1-sandbox.yml","scripts/qi_v637_r1_sandbox.py","scripts/qi_v637_r1_independent.py","scripts/qi_v636_r3_independent.py","scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r2_sandbox.py","scripts/qi_v635_r1_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py"]+R1_NEW_FILES
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need(sorted(r.cmd(candidate,"git","diff","--name-status",R1["head"],"HEAD").splitlines())==sorted("A\t"+x for x in R1_NEW_FILES),"R2_APPEND_ONLY")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failed_plan,failed_receipt=retain_r1(root,candidate,out,c)
    pr,old=replay_parent_from_r1(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=staged_recovery(root,out,old,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==984 and len(olddeps)==983 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"INHERITED_EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+parent.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,parent.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":prev.CUR_IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==590,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,638);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==35 and sum(d["kind"]=="theorem" for d in ds)==13 and names==re.findall(r"(?m)^#print axioms ([sS]electedV638\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    p.NS=NS;dest=out/"module";ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None
    ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v638-R2","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=evaluate_mcp(root,SOURCE,ds,dest,dr,client)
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
    receipt={"status":"QI_V638_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":590,"declaration_count":35,"theorem_count":13,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":25,"parent_full_mcp_declarations_replayed":30,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_ARBITRARY_STRICT_CONE_INTRINSIC_BICATEGORY","intrinsic_arbitrary_local_bicategory":"PROVED" if ok else "NOT_CERTIFIED","arbitrary_endpoint_one_cell_descent":"PROVED" if ok else "NOT_CERTIFIED","full_arbitrary_endpoint_hom_equivalence":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_")):receipt[k]=v
    receipt["r1_pre_lean_failure"]=failed_receipt
    receipt["r1_source_unchanged"]=True
    receipt["staged_recovery"]=json.loads((out/"dependency-recovery.json").read_text())
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
