#!/usr/bin/env python3
"""Qi v6.36 R2: explicit whiskering binders and typed localization core.
Retain and replay the exact v6.35 independent archive, including its
original sandbox actual MCP evidence and nested failure lineage.
No independent or merge authority.
"""
import argparse, difflib, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v635_r1_sandbox as parent
import qi_v635_r1_independent as prev
from qi_v635_r1_sandbox import p,r,need,save,sha

BASE="37ec1b132a134bc220148e51ad8c8b49e5e6d8b0"
TREE="07bb3ccdc67dc0cc47c642b49658443eeca5965c"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeBundledBicategoryV6_36.lean"
BLOB="9bf04040f8d608594861f1b4d157fbefa7ded5b5"
SOURCE_SHA="be63d684b9eb0e8a3b9825f4b48d7a49cd77d511d3663dd3e8470db0ec7f43f8"
NS="KUOS.Architecture.QiC60SharedEdgeV636."
PARENT=p.module(parent.SOURCE)
CACHE=json.loads(os.environ["QI_V636_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47578038875,"job_id":145855833150,"artifact_id":15956638665,"artifact_digest":"452fe18499d50d585dce13125b7517a943514b5ea88b82163f4dbe4f4d513ed7","artifact_size":982514714,"head":"dda430399651cd38f0a5e4cde649af6673e4cd95","tree":"763d0f6887a8c362e3cf8d16e901b6e590f38b25"}

def replay_parent(root,candidate,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v635-r1-independent.yml",prev.CUR_SB["head"],"Fresh independent coherence descent Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v635-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE")
    raw=(root/parent.SOURCE).read_bytes()
    need((candidate/parent.SOURCE).read_bytes()==raw and r.blob(raw)==parent.BLOB and hashlib.sha256(raw).hexdigest()==parent.SOURCE_SHA,"PARENT_SOURCE")
    ds=p.inventory(raw.decode(),635);names=[d["name"] for d in ds]
    need(len(names)==23 and sum(d["kind"]=="theorem" for d in ds)==20,"PARENT_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        pr=rd("independent.json");old=rd("inputs-before.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"PARENT_SOURCE_BYTES")
        need(pr["status"]=="QI_V635_R1_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==PARENT_EVIDENCE["head"] and pr["canonical_head"]==parent.BASE and pr["canonical_tree"]==parent.TREE and pr["canonical_cache"]==parent.CACHE and pr["sandbox_head"]==prev.CUR_SB["head"] and pr["sandbox_tree"]==prev.CUR_SB["tree"] and pr["sandbox_artifact_sha256"]==prev.CUR_SB["artifact_digest"] and pr["source"]==parent.SOURCE and pr["source_blob"]==parent.BLOB and pr["source_sha256"]==parent.SOURCE_SHA,"PARENT_RECEIPT_SCOPE")
        need(pr["source_line_count"]==390 and pr["declaration_count"]==pr["direct_audit_count"]==23 and pr["theorem_count"]==pr["replayed_actual_mcp_audit_count"]==20 and pr["fresh_mcp_calls"]==0 and pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["merge_authority"] is False,"PARENT_CERTIFICATION")
        need(pr["scope"]==prev.SCOPE and all(pr[k]=="PROVED" for k in ("unitors_associator","localization_coherence_isomorphisms","remaining_whiskering_coherence","pentagon_triangle")) and pr["bundled_bicategory_equivalence"]=="NOT_CLAIMED" and pr["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and pr["parent_nested_failures_replayed"] is True,"PARENT_LINEAGE")
        need(old==rd("inputs-after-direct.json")==rd("inputs-after.json") and old["sources"]=={parent.SOURCE:parent.SOURCE_SHA} and len(old["local_dependencies"])==981,"PARENT_INPUT_STABILITY")
        dr,imp=rd("module/direct.json"),rd("module/lake-import.json")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,parent.NS,names)
        ilog=z.read("validation/module/import-audit.log").decode();iax,iissues=r.audit(ilog,parent.NS,names)
        need(dr==pr["direct"] and imp==pr["lake_import"] and dr["passed"] is True and imp["passed"] is True and dr["exit_code"]==imp["exit_code"]==0 and issues==dr["issues"]==dr["missing"]==iissues==imp["issues"]==[] and set(ax)==set(names) and ax==iax==dr["axioms"]==imp["axioms"]==pr["axioms"]==prev.ROWS and not re.search(p.SEVERITY,log) and not re.search(p.SEVERITY,ilog) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"PARENT_AXIOMS")
        need(pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_bytes_equal"] is True and pr["direct_olean_sha256"]==dr["olean_sha256"]==prev.CUR_DIRECT_HASH and pr["lake_import_olean_sha256"]==imp["olean_sha256"]==prev.CUR_IMPORT_HASH and hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==prev.CUR_DIRECT_HASH,"PARENT_OLEAN")
        prev.check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v635-parent-replay-",dir=out) as td:
            tmp=Path(td);nested=tmp/"sandbox-retained.zip"
            p.copy_member(z,"validation/sandbox-retained.zip",nested,prev.CUR_SB)
            original=c.download_zip
            def retained(e,dest):
                need(e==prev.CUR_SB and dest==nested and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"PARENT_SANDBOX_RETAINED")
            c.download_zip=retained
            try:
                sb,sbi,sba,sbm,grand,ginputs=prev.replay_sandbox(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            need(sbi==old and sba==ax and sbm==pr["mcp_axioms"]==prev.MCP_ROWS and len(sbm)==20,"PARENT_SANDBOX_RECEIPTS")
            for k,v in sb.items():
                if k.startswith("inherited_") or k.startswith("v634_r1_") or k in ("historical_f125_concrete_transport","unitors_associator","localization_coherence_isomorphisms","remaining_whiskering_coherence","pentagon_triangle","bundled_bicategory_equivalence"):
                    need(pr[k]==v,"PARENT_HISTORICAL_LINEAGE:"+k)
            for n in ("sandbox-replay.json","sandbox-job.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json","v634-sandbox-replay.json","v634-sandbox-job.json","v634-r1-replay.json","v634-r1-job.json","v634-parent-independent-replay.json","v634-parent-inputs.json","v634-parent-independent-job.json","v634-parent-sandbox-job.json"):
                v=json.loads((tmp/n).read_text());need(v==rd(n),"PARENT_REPLAY_EQUAL:"+n)
                save(out/("v635-"+n),v)
    save(out/"parent-independent-replay.json",pr);save(out/"parent-inputs.json",old)
    print("QI_V636_PARENT_REPLAY",len(ax),len(sbm),len(old["local_dependencies"]),flush=True)
    return pr,old


R1={"run_id":47580787820,"job_id":145864512162,"artifact_id":15959327827,"artifact_digest":"6a4a385dae14599ab74b3d4344515172d5bcfcd00f8dca95121f226e0141e872","artifact_size":984395335,"head":"b5a3b5f1b2edd4db49e8850e895d7ace1cd3206c","tree":"fe76e4ddfebc64ac65fa526a24b2ebb10627d9b9","source_blob":"6c0a8261521ccc8160610649c7834976b07e3d2f","source_sha256":"468c81a559316ee1cab6125feee7c99319cdb39815e7d37a8f461183c4d0888b"}
R1_ROWS={"SelectedV636Global":["Classical.choice","Quot.sound","propext"],"SelectedV636Local":["Classical.choice","Quot.sound","propext"],"selectedV636Hom_transport":[]}
R1_DIAG_LINES=[42,42,91,91,133,134,152,156,159,165,169,174,179,180,189,194,196,196,200,205,213,215,216,217]
R1_ERRORS=[["error","mcp_timeout:id=3"],["warning","DIAGNOSTICS_warning"],["selectedV636LocalHom_eq","mcp_timeout:id=5"],["selectedV636Hom_transport","mcp_timeout:id=6"],["selectedV636Localize_obj_surjective","mcp_timeout:id=7"],["selectedV636HomEquivalence_obj","MCP_ERROR"],["selectedV636HomEquivalence_map","MCP_ERROR"]]

def retain_r1(root,candidate,out,c):
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R1_ARCHIVE_IDENTITY")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v636-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Evaluate complete bundled bicategories candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R1_JOB")
    save(out/"r1-job.json",jobs)
    archive=out/"v636-r1-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        raw=z.read("validation/candidate-source.lean");txt=raw.decode()
        need(r.blob(raw)==e["source_blob"] and hashlib.sha256(raw).hexdigest()==e["source_sha256"] and len(txt.splitlines())==219,"R1_SOURCE_BYTES")
        (out/"r1-source.lean").write_bytes(raw)
        new=(candidate/SOURCE).read_text()
        need(r.blob(new.encode())==BLOB and hashlib.sha256(new.encode()).hexdigest()==SOURCE_SHA,"R2_SOURCE_BYTES")
        (out/"r1-to-r2.diff").write_text("".join(difflib.unified_diff(txt.splitlines(keepends=True),new.splitlines(keepends=True),fromfile="R1",tofile="R2")))
        for n in R1_ROWS:
            pattern=r"(?m)^(?:structure|theorem) "+n+r"\b"
            m=re.search(pattern,txt);m2=re.search(pattern,new)
            need(m is not None and m2 is not None,"R1_DECLARATION")
            def body(s,k):return s[k:].split("\n\n",1)[0]
            need(body(txt,m.start())==body(new,m2.start()),"R1_SUCCESS_BODY:"+n)
        ds=p.inventory(txt,636);names=[d["name"] for d in ds]
        need(len(names)==11 and rd("inventory.json")==ds,"R1_INVENTORY")
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==e["head"] and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["canonical_cache"]==CACHE,"R1_RECEIPT_SCOPE")
        need(sb["input_stable"] is True and sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_audit_count"]==23 and sb["parent_dependency_matches"]==981 and sb["local_dependency_count"]==982 and sb["parent_actual_mcp_receipts_replayed"]==20 and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and sb["merge_authority"] is False and sb["independent_ci"] is False,"R1_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        ax,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["exit_code"]==1 and dr["passed"] is False and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R1_DIRECT_STATUS")
        need(ax==dr["axioms"]==R1_ROWS and issues==dr["issues"] and sorted(set(names)-set(ax))==dr["missing"] and len(issues)==4,"R1_DIRECT_AXIOMS")
        diag=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): (error|warning)(?:\([^)]*\))?: ([^\n]+)",log)
        need([int(x[0]) for x in diag]==R1_DIAG_LINES and all(x[2]=="error" for x in diag),"R1_ALL_DIRECT_DIAGNOSTICS")
        need(mr["axioms"]=={} and mr["errors"]==R1_ERRORS and mr["passed"] is False and mr["coverage"]=={"warning":{"failed_dependencies":[],"partial":True,"success":False,"timed_out":True}},"R1_MCP_INCOMPLETE")
        present=[]
        for name in z.namelist():
            if name.startswith("validation/module/mcp-") and name.endswith(".json"):
                value=json.loads(z.read(name))
                save(out/("r1-saved-"+Path(name).name),value)
                present.append(name)
        warning=r.structured(rd("module/mcp-diagnostics-warning.json"))
        need(all(warning[k]==mr["coverage"]["warning"][k] for k in mr["coverage"]["warning"]),"R1_MCP_PARTIAL_RESPONSE")
        states=rd("module/declaration-observations.json")
        need([x["name"] for x in states]==names,"R1_ALL_DECLARATIONS")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]} and len(before["local_dependencies"])==982,"R1_INPUT_STABILITY")
        need(z.getinfo("validation/v635-independent-retained.zip").file_size==PARENT_EVIDENCE["artifact_size"],"R1_PARENT_MEMBER")
        original=c.download_zip
        def retained(ev,dest):
            need(ev==PARENT_EVIDENCE,"R1_PARENT_SCOPE")
            p.copy_member(z,"validation/v635-independent-retained.zip",dest,ev)
        c.download_zip=retained
        try:
            pr,old=replay_parent(root,candidate,out,c)
        finally:
            c.download_zip=original
        parentzip=out/"v635-independent-retained.zip"
        need(sha(parentzip)==PARENT_EVIDENCE["artifact_digest"],"R1_PARENT_BYTES")
        parentzip.unlink()  # exact original bytes remain nested in retained R1 archive
        need(pr==rd("parent-independent-replay.json") and old==rd("parent-inputs.json"),"R1_PARENT_REPLAY")
    save(out/"r1-replay.json",{"evidence":e,"direct_declarations":11,"direct_axioms":ax,"direct_diagnostics":[list(x) for x in diag],"original_mcp_errors":R1_ERRORS,"original_mcp_full_diagnostics":False,"raw_mcp_members":present,"archive_bytes_verified":True,"source_bytes_verified":True,"input_stable":True,"parent_retained_inside_r1":True})
    print("QI_V636_R1_REPLAY",len(names),len(ax),len(diag),"MCP_PARTIAL_RETAINED",flush=True)
    return pr,old,before,raw

def complete_r1_mcp(root,out,raw,before,snapshot):
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    target=root/SOURCE
    need(not target.exists(),"R1_SCRATCH_OVERWRITE")
    with target.open("xb") as f:f.write(raw)
    client=None
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    try:
        need(snapshot()==before,"R1_REEVALUATION_INPUTS")
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v636-R1-full-reevaluation","version":"1"}})
        save(out/"r1-full-mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"R1_MCP_PIN")
        client.notify("notifications/initialized")
        need("lean_diagnostic_messages" in tool_map(client.request("tools/list")),"R1_MCP_TOOL")
        response=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":SOURCE,"start_line":1,"end_line":219,"timeout_s":1050}})
        save(out/"r1-full-mcp-diagnostics.json",response)
        d=r.structured(response)
        ds=p.inventory(raw.decode(),636);names=[x["name"] for x in ds]
        allitems=d["items"];messages="\n".join(x["message"] for x in allitems)
        ax,issues=r.audit(messages,NS,names)
        diaglines=sorted({x["line"] for x in allitems if x["severity"]=="error"})
        auditlines={n:207+i for i,n in enumerate(names)}
        rows=[]
        for decl in ds:
            n=decl["name"];line=auditlines[n]
            observed=any(n in x["message"] and x["line"]==line for x in allitems)
            rows.append(dict(decl,direct="standard_axioms_observed" if n in R1_ROWS else "blocked",mcp="standard_axioms_observed" if n in ax else ("blocked_observed" if observed else "unobserved"),print_line=line,print_observed=observed))
        full=d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and d["success"] is False
        result={"status":"R1_FULL_MCP_FAILURE_OBSERVED" if full and ax==R1_ROWS and all(x["print_observed"] for x in rows) and {42,91}<=set(diaglines) else "HOLD","whole_file":full,"mcp_axioms":ax,"mcp_axiom_issues":issues,"error_lines":diaglines,"declarations":rows,"source_sha256":R1["source_sha256"],"research_head":R1["head"],"input_stable":snapshot()==before}
        save(out/"r1-full-mcp-evaluation.json",result)
        print("QI_V636_R1_FULL_MCP",json.dumps(result,sort_keys=True),flush=True)
        need(result["status"]=="R1_FULL_MCP_FAILURE_OBSERVED" and result["input_stable"],"R1_MCP_REEVALUATION_INCOMPLETE")
        return result
    finally:
        if client is not None:client.close()
        need(target.read_bytes()==raw,"R1_SOURCE_MUTATION")
        target.unlink() # remove only the byte-identical isolated temporary source



def evaluate_r2_mcp(root,source,ds,dest,dr,client):
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    mp={};errors=[];coverage={};rows=[];printed={};printissues=[]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV636\w+)\s*$",txt)}
    try:
        res=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":source,"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":1050}})
        save(dest/"mcp-diagnostics-full.json",res)
        d=r.structured(res)
        coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        items=d["items"]
        printed,printissues=r.audit("\n".join(x["message"] for x in items),NS,names)
        for decl in ds:
            n=decl["name"]
            seen=any(n in x["message"] and x["line"]==printlines[n] for x in items)
            rows.append(dict(decl,print_line=printlines[n],print_observed=seen,direct="standard_axioms_observed" if n in dr["axioms"] else "blocked_or_unobserved",mcp="standard_axioms_observed" if n in printed else ("blocked_observed" if seen else "unobserved")))
        complete=d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["print_observed"] for x in rows)
        need(complete,"MCP_FULL_SOURCE_INCOMPLETE")
        need(printed==dr["axioms"] and printissues==dr["issues"],"MCP_FULL_SOURCE_AXIOM_MISMATCH")
        need(d["success"] is True and dr["passed"] and all(x["severity"] not in ("error","warning") for x in items),"MCP_FULL_SOURCE_FAILURE")
    except Exception as e:
        errors.append(["full_diagnostics",str(e)])
    if not errors:
        for i,n in enumerate(thms):
            try:
                ans=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":source,"theorem_name":NS+n,"scan_source":False}})
                save(dest/f"mcp-verify-{i:02d}.json",ans)
                d=r.structured(ans);ax=r.normalized(d.get("axioms"))
                need(d.get("warnings")==[] and ax==dr["axioms"][n],"MCP_THEOREM_AXIOMS")
                mp[n]=ax
            except Exception as e:
                errors.append([n,str(e)])
    save(dest/"declaration-observations.json",rows)
    print("QI_V636_R2_DECLARATION_OBSERVATIONS",json.dumps(rows,sort_keys=True),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result)
    return result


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
    expected=[SOURCE,"scripts/qi_v636_r2_sandbox.py",".github/workflows/qi-v636-r2-sandbox.yml","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v635_r1_independent.py"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    pr,old,r1_before,r1_raw=retain_r1(root,candidate,out,c)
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
    r1_mcp=complete_r1_mcp(root,out,r1_raw,r1_before,snapshot)
    need(not target.exists(),"R2_OVERWRITE_FORBIDDEN")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v636-R2","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=evaluate_r2_mcp(root,SOURCE,ds,dest,dr,client)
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
    ok=preserved and dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable
    receipt={"status":"QI_V636_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":229,"declaration_count":12,"theorem_count":5,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":20,"parent_nested_failures_replayed":True,"v636_r1_failure":R1,"v636_r1_original_mcp_partial":True,"v636_r1_full_mcp_evaluation":r1_mcp,"v636_r1_axioms_preserved":preserved,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_BUNDLED_BICATEGORIES","global_local_bicategories":"PROVED" if ok else "NOT_CERTIFIED","strict_localization_pseudofunctor":"PROVED" if ok else "NOT_CERTIFIED","localization_hom_equivalence":"PROVED" if ok else "NOT_CERTIFIED","fixed_endpoint_object_surjectivity":"PROVED" if ok else "NOT_CERTIFIED","bundled_bicategory_equivalence":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith("inherited_") or k.startswith("v634_r1_"):receipt[k]=v
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
