#!/usr/bin/env python3
"""Qi v6.36 R3: move the scoped set_option before the documentation comment.
Replay complete R1 and R2 evidence without repeating completed historical
Lean executions. Fresh direct Lean, Lake import, and full-source actual MCP.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v636_r2_sandbox as prior
from qi_v636_r2_sandbox import p,r,need,save,sha,BASE,TREE,SOURCE,NS,PARENT,CACHE,PARENT_EVIDENCE,R1,R1_ROWS,parent,prev

BLOB="3b2a0d8a1630cc3cb8c2e8f97bd13fbad0bd0445"
SOURCE_SHA="188cace05ddfba77299638daff70e2d66db0c8253f40acd33e63c9de446e3d94"
R2={"run_id":47584579845,"job_id":145876519463,"artifact_id":15960762369,"artifact_digest":"2845678cf5a677b45f1dcaaab9514d8a517325195ec65df6a10a59a8bf9f33a2","artifact_size":986293685,"head":"a007fbce653a6317de585146cba0f982de3f3c84","tree":"e828964a06286595c2ed605b3da3059831483790","source_blob":prior.BLOB,"source_sha256":prior.SOURCE_SHA}
STD=["Classical.choice","Quot.sound","propext"]
R2_NAMES=["SelectedV636Global","SelectedV636Local","selectedV636GlobalBicategory","selectedV636LocalBicategory","selectedV636LocalHom_eq","selectedV636Hom_transport","selectedV636LocalizationCore","selectedV636Localization","selectedV636HomEquivalence","selectedV636Localize_obj_surjective","selectedV636HomEquivalence_obj","selectedV636HomEquivalence_map"]
R2_ROWS={n:([] if n=="selectedV636Hom_transport" else STD) for n in R2_NAMES}

def retain_r2(root,candidate,out,c):
    e=R2
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R2_ARCHIVE_IDENTITY")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R2_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v636-r2-sandbox.yml","R2_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R2_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R2_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Complete R1 full-source MCP evaluation then evaluate R2 bundled bicategories with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R2_JOB")
    save(out/"r2-job.json",jobs)
    archive=out/"v636-r2-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R2_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R2_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        raw=z.read("validation/candidate-source.lean");txt=raw.decode()
        need(r.blob(raw)==e["source_blob"] and hashlib.sha256(raw).hexdigest()==e["source_sha256"] and len(txt.splitlines())==229,"R2_SOURCE_BYTES")
        r2file=out/"r2-source.lean";r2file.write_bytes(raw)
        lines=txt.splitlines(keepends=True)
        need(lines[145].startswith("/-- The localization core") and lines[147].endswith(" -/\n") and lines[148]=="set_option backward.isDefEq.respectTransparency false in\n" and lines[149].startswith("def selectedV636LocalizationCore"),"R2_REPAIR_SITE")
        repaired="".join(lines[:145]+[lines[148]]+lines[145:148]+lines[149:])
        need(repaired.encode()==(candidate/SOURCE).read_bytes(),"EXACT_COMMENT_OPTION_REORDER")
        ds=p.inventory(txt,636);names=[d["name"] for d in ds]
        need(names==R2_NAMES and rd("inventory.json")==ds and p.inventory(repaired,636)==ds,"R2_ALL_DECLARATIONS")
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==e["head"] and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["canonical_cache"]==CACHE,"R2_RECEIPT_SCOPE")
        need(sb["input_stable"] is True and sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_audit_count"]==23 and sb["parent_dependency_matches"]==981 and sb["local_dependency_count"]==982 and sb["parent_actual_mcp_receipts_replayed"]==20 and sb["parent_nested_failures_replayed"] is True and sb["v636_r1_failure"]==R1 and sb["v636_r1_axioms_preserved"] is True and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and sb["merge_authority"] is False and sb["independent_ci"] is False,"R2_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        ax,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["exit_code"]==1 and dr["passed"] is False and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R2_DIRECT_STATUS")
        need(ax==dr["axioms"]==R2_ROWS and issues==dr["issues"]==dr["missing"]==[],"R2_DIRECT_AXIOMS")
        diag=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): (error|warning)(?:\([^)]*\))?: ([^\n]+)",log)
        need(diag==[("148","68","error","unexpected token 'set_option'; expected 'lemma'")],"R2_ONLY_SYNTAX_ERROR")
        response=rd("module/mcp-diagnostics-full.json");d=r.structured(response)
        need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and d["success"] is False,"R2_FULL_MCP")
        ma,mi=r.audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(ma==mr["full_diagnostic_axioms"]==ax and mi==mr["full_diagnostic_axiom_issues"]==[] and mr["coverage"]=={"full":{"failed_dependencies":[],"partial":False,"success":False,"timed_out":False}} and mr["axioms"]=={} and mr["errors"]==[["full_diagnostics","MCP_FULL_SOURCE_FAILURE"]] and mr["passed"] is False,"R2_MCP_AXIOMS")
        es=[x for x in d["items"] if x["severity"] in ("error","warning")]
        need(len(es)==1 and es[0]["severity"]=="error" and es[0]["line"]==148 and "unexpected token 'set_option'" in es[0]["message"],"R2_MCP_SYNTAX_ERROR")
        rows=rd("module/declaration-observations.json")
        need([x["name"] for x in rows]==names and all(x["print_observed"] and x["direct"]==x["mcp"]=="standard_axioms_observed" and any(x["name"] in it["message"] and x["print_line"]==it["line"] for it in d["items"]) for x in rows),"R2_COMPLETE_DECLARATIONS")
        save(out/"r2-full-mcp-diagnostics.json",response)
        save(out/"r2-declaration-observations.json",rows)
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]} and len(before["local_dependencies"])==982,"R2_INPUT_STABILITY")
        r1full=rd("r1-full-mcp-evaluation.json")
        need(r1full==sb["v636_r1_full_mcp_evaluation"] and r1full["status"]=="R1_FULL_MCP_FAILURE_OBSERVED" and r1full["whole_file"] is True and r1full["input_stable"] is True and r1full["research_head"]==R1["head"] and r1full["source_sha256"]==R1["source_sha256"],"R1_FULL_RECEIPT")
        r1response=rd("r1-full-mcp-diagnostics.json");d1=r.structured(r1response)
        need(d1["partial"] is False and d1["timed_out"] is False and d1["failed_dependencies"]==[] and d1["success"] is False,"R1_COMPLETE_MCP")
        r1raw=z.read("validation/r1-source.lean")
        need(r.blob(r1raw)==R1["source_blob"] and hashlib.sha256(r1raw).hexdigest()==R1["source_sha256"],"R1_RAW")
        ds1=p.inventory(r1raw.decode(),636);names1=[x["name"] for x in ds1]
        a1,i1=r.audit("\n".join(x["message"] for x in d1["items"]),NS,names1)
        need(a1==R1_ROWS==r1full["mcp_axioms"] and i1==r1full["mcp_axiom_issues"] and sorted({x["line"] for x in d1["items"] if x["severity"]=="error"})==r1full["error_lines"],"R1_FULL_MCP_REPLAY")
        need([x["name"] for x in r1full["declarations"]]==names1 and all(x["print_observed"] and any(x["name"] in it["message"] and x["print_line"]==it["line"] for it in d1["items"]) for x in r1full["declarations"]),"R1_ALL_MCP_DECLARATIONS")
        save(out/"r1-full-mcp-diagnostics.json",r1response)
        save(out/"r1-full-mcp-evaluation.json",r1full)
        save(out/"r1-full-mcp-initialize.json",rd("r1-full-mcp-initialize.json"))
        need(rd("r1-full-mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP and rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"HISTORICAL_MCP_PIN")
        # The historical R2 source is passed only as a read-only path view.
        # The actual R3 candidate and canonical checkout are never altered.
        class R2View:
            def __truediv__(self,path):
                return r2file if str(path)==SOURCE else candidate/path
        with tempfile.TemporaryDirectory(prefix="v636-r2-replay-",dir=out) as td:
            tmp=Path(td)
            original=c.download_zip
            def retained(ev,dest):
                need(ev==R1 and dest==tmp/"v636-r1-failure-retained.zip","R2_NESTED_R1_SCOPE")
                p.copy_member(z,"validation/v636-r1-failure-retained.zip",dest,ev)
            c.download_zip=retained
            try:
                pr,old,r1before,originalraw=prior.retain_r1(root,R2View(),tmp,c)
            finally:
                c.download_zip=original
            need(originalraw==r1raw and r1before["sources"]=={SOURCE:R1["source_sha256"]} and {k:v for k,v in r1before.items() if k!="sources"}=={k:v for k,v in before.items() if k!="sources"},"R1_R2_INPUT_IDENTITY")
            for n in ("r1-job.json","r1-replay.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json"):
                val=json.loads((tmp/n).read_text());need(val==rd(n),"R2_NESTED_REPLAY_EQUAL:"+n)
                save(out/n,val)
            need((tmp/"r1-to-r2.diff").read_bytes()==z.read("validation/r1-to-r2.diff"),"R1_R2_DIFF_REPLAY")
            (out/"r1-to-r2.diff").write_bytes((tmp/"r1-to-r2.diff").read_bytes())
    save(out/"r2-replay.json",{"evidence":e,"direct_declarations":12,"direct_axioms":ax,"full_mcp_axioms":ma,"r1_full_mcp_replayed":True,"r2_full_mcp_replayed":True,"syntax_errors":1,"exact_repairs":1,"archive_bytes_verified":True,"input_stable":True})
    print("QI_V636_R2_REPLAY",len(names),len(ax),len(ma),"R1_FULL_MCP_REPLAYED",flush=True)
    return pr,old,before,r1full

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
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_IDENTITY")
    expected=[SOURCE,"scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r2_sandbox.py",".github/workflows/qi-v636-r3-sandbox.yml","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v635_r1_independent.py"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    pr,old,r2_before,r1_mcp=retain_r2(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,out)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==982 and len(olddeps)==981 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=parent.s.external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"INHERITED_EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+parent.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,parent.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":prev.CUR_IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==229,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,636);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==12 and sum(d["kind"]=="theorem" for d in ds)==5 and names==re.findall(r"(?m)^#print axioms ([sS]electedV636\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    need(not target.exists(),"R3_OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"] and {k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r2_before.items() if k!="sources"},"R2_R3_INPUT_IDENTITY")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v636-R3","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=prior.evaluate_r2_mcp(root,SOURCE,ds,dest,dr,client)
    except Exception as e:errors.append(str(e))
    finally:
        if client is not None:
            try:client.close()
            except Exception as e:errors.append(str(e))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None,"import_olean_before_mcp":ih,"import_olean_after_mcp":sha(ole) if ole.is_file() else None}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"] and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]
    preserved=all(dr["axioms"].get(n)==a for n,a in R1_ROWS.items())
    preserved_r2=dr["axioms"]==R2_ROWS
    ok=preserved and preserved_r2 and dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable
    receipt={"status":"QI_V636_R3_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":229,"declaration_count":12,"theorem_count":5,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":20,"parent_nested_failures_replayed":True,"v636_r1_failure":R1,"v636_r1_original_mcp_partial":True,"v636_r1_full_mcp_evaluation":r1_mcp,"v636_r1_axioms_preserved":preserved,"v636_r2_failure":R2,"v636_r2_full_mcp_replayed":True,"v636_r1_full_mcp_replayed":True,"v636_r2_axioms_preserved":preserved_r2,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_BUNDLED_BICATEGORIES","global_local_bicategories":"PROVED" if ok else "NOT_CERTIFIED","strict_localization_pseudofunctor":"PROVED" if ok else "NOT_CERTIFIED","localization_hom_equivalence":"PROVED" if ok else "NOT_CERTIFIED","fixed_endpoint_object_surjectivity":"PROVED" if ok else "NOT_CERTIFIED","bundled_bicategory_equivalence":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith("inherited_") or k.startswith("v634_r1_"):receipt[k]=v
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
