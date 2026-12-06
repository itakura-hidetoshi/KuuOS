#!/usr/bin/env python3
"""Qi v6.38 R2B: preserve R1/R2/R2A; restore the exact parser handoff.
The Lean source and historical dependency recovery code remain unchanged.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
from qi_v638_r2_sandbox import (
    p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,CACHE,
    PARENT_EVIDENCE,parent,prev,external_closure,evaluate_mcp,R1,R1_PARTITION,
    R1_NEW_FILES,replay_parent_from_r1,staged_recovery,
)
R2A={"run_id":47596264182,"job_id":145913838895,"artifact_id":15965197943,"artifact_digest":"0435c516cf2369e2140ca0d491fa856bd62137734ef71869aa0eecbbcd7eb2be","artifact_size":996196975,"head":"cc5bcedc6235e08395b39b88ea6a9b4d184de4b4","tree":"4c7891e80002b52af8a9136256548654bf044b08"}
R2={"run_id":47596133851,"job_id":145913418974,"artifact_id":15964224234,"artifact_digest":"bbadec0cd528ecc65ce8ada767b64085688f852223125c3ec98c46827ec46ee8","artifact_size":189,"head":"31afd5555e79323e209ef7a05663f7ea4e604abf","tree":"58f900af537fa04670989c8f76597475b631fffe"}
R2B_FILES=["scripts/qi_v638_r2b_sandbox.py",".github/workflows/qi-v638-r2b-sandbox.yml"]

def verify_failed_run(c,e,failed_step):
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"FAILED_ARTIFACT")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"FAILED_ARTIFACT_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v638-r2-sandbox.yml","FAILED_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[R1["head"]],"FAILED_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"FAILED_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps[failed_step]=="failure" and steps["Retain evidence including all failures"]=="success","FAILED_JOB")
    return jobs

def retain_r2a(root,candidate,out,c):
    save(out/"r2-job.json",verify_failed_run(c,R2,"Verify fixed input blobs and syntax of harness"))
    save(out/"r2a-job.json",verify_failed_run(c,R2A,"Replay R1 pre-Lean failure, recover two bounded closures, evaluate unchanged candidate with direct Lean and actual Lean MCP"))
    raw=(candidate/SOURCE).read_bytes()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and r.cmd(candidate,"git","rev-parse",R1["head"]+":"+SOURCE)==BLOB and r.cmd(candidate,"git","rev-parse",R2A["head"]+":"+SOURCE)==BLOB,"UNCHANGED_CANDIDATE")
    ds=p.inventory(raw.decode(),638)
    need(len(ds)==35 and sum(d["kind"]=="theorem" for d in ds)==13,"SOURCE_INVENTORY")
    with tempfile.TemporaryDirectory(prefix="r2a-replay-",dir=out) as td:
        tiny=Path(td)/"r2-retained.zip"
        c.download_zip(R2,tiny)
        need(tiny.stat().st_size==R2["artifact_size"] and sha(tiny)==R2["artifact_digest"],"R2_BYTES")
        with zipfile.ZipFile(tiny) as z:
            need(z.read("research-head.txt").decode().strip()==R2["head"],"R2_HEAD")
        archive=Path(td)/"r2a-retained.zip"
        c.download_zip(R2A,archive)
        need(archive.stat().st_size==R2A["artifact_size"] and sha(archive)==R2A["artifact_digest"],"R2A_BYTES")
        with zipfile.ZipFile(archive) as z:
            names=z.namelist()
            need(len(names)==len(set(names)) and z.read("research-head.txt").decode().strip()==R2A["head"],"R2A_HEAD")
            def rd(n):return json.loads(z.read("validation/"+n))
            r1=rd("r1-replay.json");plan=rd("r1-dependency-closure-plan.json")
            need(r1["artifact"]==R1 and r1["partition"]==R1_PARTITION and r1["archive_bytes_verified"] is True and r1["source_unchanged"] is True and r1["source_blob"]==BLOB and r1["source_sha256"]==SOURCE_SHA and r1["unobserved_declarations"]==35 and r1["direct_observed"]==r1["mcp_observed"]==0,"R1_REPLAY_SCOPE")
            log=z.read("sandbox-execution.log").decode()
            need("RuntimeError: EXTERNAL_PARSER" in log and "QI_V638_PARENT_REPLAY 30 25 983" in log,"R2A_FAILURE_LOG")
            rec=rd("dependency-recovery.json")
            rows=[json.loads(l.split("QI_V638_STAGED_DEPENDENCY_RECOVERY ",1)[1]) for l in log.splitlines() if "QI_V638_STAGED_DEPENDENCY_RECOVERY " in l]
            need(rows==[rec] and rec["exit_code"]==0 and rec["stage_affected_counts"]==[32,1] and rec["per_stage_original_budget"]==32 and rec["source_stable"] is True and rec["changed_reusable_oleans"]==rec["unexpected_project_rebuilds"]==rec["remaining_missing"]==[] and rec["reused_count"]==951 and rec["affected"]==R1_PARTITION["affected"],"R2A_RECOVERY")
            need("validation/ParseImports.lean" not in names and not any(n.startswith("validation/module/") or n in ("validation/candidate-source.lean","validation/sandbox.json","validation/mcp-initialize.json") for n in names),"R2A_PRE_LEAN_SCOPE")
            a=z.read("validation/dependency-stage1/ParseImports.lean")
            b=z.read("validation/dependency-stage2/ParseImports.lean")
            need(a==b==r.PARSER.encode(),"R2A_PARSER_BYTES")
            parser_log=z.read("validation/external-mathlib-parser.log")
            print("QI_V638_R2A_EXTERNAL_PARSER_LOG",parser_log.decode(errors="replace"),flush=True)
            for n in ("r1-replay.json","r1-dependency-closure-plan.json","r1-parent-independent-replay.json","r1-declaration-observations.json","r1-job.json"):
                save(out/n,rd(n))
            (out/"r1-sandbox-execution.log").write_bytes(z.read("validation/r1-sandbox-execution.log"))
            (out/"r2a-sandbox-execution.log").write_text(log)
            (out/"r2a-external-mathlib-parser.log").write_bytes(parser_log)
            save(out/"r2a-dependency-recovery.json",rec)
            for stage in ("dependency-stage1","dependency-stage2"):
                save(out/("r2a-"+stage+"-plan.json"),rd(stage+"/dependency-closure-plan.json"))
                save(out/("r2a-"+stage+"-recovery.json"),rd(stage+"/dependency-recovery.json"))
            p.copy_member(z,"validation/v637-independent-retained.zip",out/"v637-independent-retained.zip",PARENT_EVIDENCE)
    receipt={"artifact":R2A,"r2_artifact":R2,"archive_bytes_verified":True,"r2_archive_bytes_verified":True,"failure":"EXTERNAL_PARSER","stage":"before_candidate_lean","root_parser_missing":True,"staged_parser_bytes_equal":True,"parser_sha256":hashlib.sha256(a).hexdigest(),"parser_log_sha256":hashlib.sha256(parser_log).hexdigest(),"dependency_recovery":rec,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"unobserved_declarations":35,"r1_archive_verified_in_r2a":True}
    save(out/"r2a-replay.json",receipt)
    save(out/"r2a-declaration-observations.json",[dict(d,direct="unobserved_pre_lean",mcp="unobserved_pre_lean") for d in ds])
    print("QI_V638_R2A_PRE_LEAN_FAILURE_REPLAY",json.dumps(receipt,sort_keys=True),flush=True)
    return plan,r1,receipt

def exact_parser_handoff(out):
    one=(out/"dependency-stage1/ParseImports.lean").read_bytes()
    two=(out/"dependency-stage2/ParseImports.lean").read_bytes()
    need(one==two==r.PARSER.encode(),"PARSER_STAGE_IDENTITY")
    target=out/"ParseImports.lean"
    with target.open("xb") as f:f.write(two)
    need(target.read_bytes()==two,"PARSER_HANDOFF_BYTES")
    save(out/"parser-handoff.json",{"source":"dependency-stage2/ParseImports.lean","target":"ParseImports.lean","sha256":sha(target),"stage_bytes_equal":True})
    print("QI_V638_PARSER_HANDOFF",sha(target),flush=True)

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
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==R2A["head"] and r.cmd(candidate,"git","rev-parse","HEAD^^")==R1["head"] and r.cmd(candidate,"git","rev-parse","HEAD^^^")==BASE and r.cmd(candidate,"git","rev-parse",R2A["head"]+"^{tree}")==R2A["tree"],"CANDIDATE_IDENTITY")
    expected=["formal/KUOS/Architecture/QiC60SharedEdgeArbitraryStrictConeBicategoryV6_38.lean","scripts/qi_v638_r1_sandbox.py",".github/workflows/qi-v638-r1-sandbox.yml","scripts/qi_v637_r1_sandbox.py","scripts/qi_v637_r1_independent.py","scripts/qi_v636_r3_independent.py","scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r2_sandbox.py","scripts/qi_v635_r1_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py"]+R1_NEW_FILES+R2B_FILES
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need(sorted(r.cmd(candidate,"git","diff","--name-status",R2A["head"],"HEAD").splitlines())==sorted("A\t"+x for x in R2B_FILES),"R2B_APPEND_ONLY")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failed_plan,failed_receipt,r2a_receipt=retain_r2a(root,candidate,out,c)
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
    exact_parser_handoff(out)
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v638-R2B","version":"1"}})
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
    receipt={"status":"QI_V638_R2B_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":590,"declaration_count":35,"theorem_count":13,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":25,"parent_full_mcp_declarations_replayed":30,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_ARBITRARY_STRICT_CONE_INTRINSIC_BICATEGORY","intrinsic_arbitrary_local_bicategory":"PROVED" if ok else "NOT_CERTIFIED","arbitrary_endpoint_one_cell_descent":"PROVED" if ok else "NOT_CERTIFIED","full_arbitrary_endpoint_hom_equivalence":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_")):receipt[k]=v
    receipt["r1_pre_lean_failure"]=failed_receipt
    receipt["r1_source_unchanged"]=True
    receipt["staged_recovery"]=json.loads((out/"dependency-recovery.json").read_text())
    receipt["r2a_pre_lean_failure"]=r2a_receipt
    receipt["parser_handoff"]=json.loads((out/"parser-handoff.json").read_text())
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
