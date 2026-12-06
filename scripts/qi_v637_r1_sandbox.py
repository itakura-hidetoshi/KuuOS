#!/usr/bin/env python3
"""Qi v6.37 R1: exact strict inverse on fixed-endpoint bicategories.
Replay v6.36 independent certification and nested historical evidence.
Fresh direct Lean, strict Lake import, full-source actual Lean MCP.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v636_r3_sandbox as parent
import qi_v636_r3_independent as prev
from qi_v636_r3_sandbox import p,r,need,save,sha
from qi_v634_r2_sandbox import external_closure

BASE="1b7cfe8264011fdd6964020caea19437d6ee52c2"
TREE="9dd5db87bbc5bd442b3a0a56f7806c51c09441c7"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeStrictInverseV6_37.lean"
BLOB="32fce8001be33645bbc028870904f9fe6bf7c548"
SOURCE_SHA="264b0cc893aa2911251020022d8f7387e465cde6277304e662dd6fd832359c57"
NS="KUOS.Architecture.QiC60SharedEdgeV637."
PARENT=p.module(parent.SOURCE)
CACHE=json.loads(os.environ["QI_V637_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47588159812,"job_id":145887988363,"artifact_id":15960949749,"artifact_digest":"eccecfa219334a2d79c982a36b59411587f98caab104586bf7f4be1d81f8d975","artifact_size":989809124,"head":"a423d51a937de614e4a1c44c21140fc88c259b65","tree":"47ab8f85bd6aec0453e8a918057de3fe8b05abe8"}

def replay_parent(root,candidate,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v636-r3-independent.yml",prev.CUR_SB["head"],"Fresh independent bundled bicategories Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v636-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE")
    raw=(root/parent.SOURCE).read_bytes()
    need((candidate/parent.SOURCE).read_bytes()==raw and r.blob(raw)==parent.BLOB and hashlib.sha256(raw).hexdigest()==parent.SOURCE_SHA,"PARENT_SOURCE")
    ds=p.inventory(raw.decode(),636);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==12 and len(thms)==5,"PARENT_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        pr=rd("independent.json");old=rd("inputs-before.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"PARENT_SOURCE_BYTES")
        need(pr["status"]=="QI_V636_R3_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==PARENT_EVIDENCE["head"] and pr["canonical_head"]==parent.BASE and pr["canonical_tree"]==parent.TREE and pr["canonical_cache"]==parent.CACHE and pr["sandbox_head"]==prev.CUR_SB["head"] and pr["sandbox_tree"]==prev.CUR_SB["tree"] and pr["sandbox_artifact_sha256"]==prev.CUR_SB["artifact_digest"] and pr["source"]==parent.SOURCE and pr["source_blob"]==parent.BLOB and pr["source_sha256"]==parent.SOURCE_SHA,"PARENT_RECEIPT_SCOPE")
        need(pr["source_line_count"]==229 and pr["declaration_count"]==pr["direct_audit_count"]==pr["replayed_full_mcp_declaration_count"]==12 and pr["theorem_count"]==pr["replayed_actual_mcp_audit_count"]==5 and pr["fresh_mcp_calls"]==0 and pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["merge_authority"] is False,"PARENT_CERTIFICATION")
        need(pr["scope"]==prev.SCOPE and all(pr[k]=="PROVED" for k in ("global_local_bicategories","strict_localization_pseudofunctor","localization_hom_equivalence","fixed_endpoint_object_surjectivity")) and pr["bundled_bicategory_equivalence"]=="NOT_CLAIMED" and pr["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","PARENT_MATH_SCOPE")
        need(pr["v636_r1_failure"]==parent.R1 and pr["v636_r2_failure"]==parent.R2 and all(pr[k] is True for k in ("v636_r1_full_mcp_replayed","v636_r2_full_mcp_replayed","v636_r1_axioms_preserved","v636_r2_axioms_preserved","parent_nested_failures_replayed")),"PARENT_FAILURE_LINEAGE")
        need(old==rd("inputs-after-direct.json")==rd("inputs-after.json") and old["sources"]=={parent.SOURCE:parent.SOURCE_SHA} and len(old["local_dependencies"])==982,"PARENT_INPUT_STABILITY")
        dr,imp=rd("module/direct.json"),rd("module/lake-import.json")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,parent.NS,names)
        ilog=z.read("validation/module/import-audit.log").decode();iax,iissues=r.audit(ilog,parent.NS,names)
        need(dr==pr["direct"] and imp==pr["lake_import"] and dr["passed"] is True and imp["passed"] is True and dr["exit_code"]==imp["exit_code"]==0 and issues==dr["issues"]==dr["missing"]==iissues==imp["issues"]==[] and set(ax)==set(names) and ax==iax==dr["axioms"]==imp["axioms"]==pr["axioms"]==prev.ROWS and not re.search(p.SEVERITY,log) and not re.search(p.SEVERITY,ilog) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"PARENT_AXIOMS")
        need(pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_bytes_equal"] is True and pr["direct_olean_sha256"]==dr["olean_sha256"]==prev.CUR_DIRECT_HASH and pr["lake_import_olean_sha256"]==imp["olean_sha256"]==prev.CUR_IMPORT_HASH and hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==prev.CUR_DIRECT_HASH,"PARENT_OLEAN")
        prev.check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v636-parent-replay-",dir=out) as td:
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
            need(sbi==old and sba==ax and sbm==pr["mcp_axioms"]=={n:ax[n] for n in thms},"PARENT_MCP_RECEIPTS")
            for k,v in sb.items():
                if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_")) or k in ("historical_f125_concrete_transport","global_local_bicategories","strict_localization_pseudofunctor","localization_hom_equivalence","fixed_endpoint_object_surjectivity","bundled_bicategory_equivalence"):
                    need(pr[k]==v,"PARENT_HISTORICAL_LINEAGE:"+k)
            for n in ("sandbox-replay.json","sandbox-job.json","sandbox-mcp-diagnostics-full.json","r2-job.json","r2-replay.json","r2-full-mcp-diagnostics.json","r2-declaration-observations.json","r1-full-mcp-diagnostics.json","r1-full-mcp-evaluation.json","r1-full-mcp-initialize.json","r1-job.json","r1-replay.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json"):
                v=json.loads((tmp/n).read_text());need(v==rd(n),"PARENT_REPLAY_EQUAL:"+n)
                save(out/("v636-"+n),v)
            for i,n in enumerate(thms):
                f="sandbox-mcp-verify-%02d.json"%i
                v=json.loads((tmp/f).read_text());need(v==rd(f),"PARENT_VERIFY_EQUAL:"+n)
                save(out/("v636-"+f),v)
    save(out/"parent-independent-replay.json",pr);save(out/"parent-inputs.json",old)
    print("QI_V637_PARENT_REPLAY",len(ax),len(sbm),len(old["local_dependencies"]),flush=True)
    return pr,old

def evaluate_mcp(root,source,ds,dest,dr,client):
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    mp={};errors=[];coverage={};rows=[];printed={};printissues=[]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV637\w+)\s*$",txt)}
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
    print("QI_V637_DECLARATION_OBSERVATIONS",json.dumps(rows,sort_keys=True),flush=True)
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
    expected=[SOURCE,"scripts/qi_v637_r1_sandbox.py",".github/workflows/qi-v637-r1-sandbox.yml","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v635_r1_independent.py","scripts/qi_v636_r2_sandbox.py","scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r3_independent.py"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    pr,old=replay_parent(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,out)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==983 and len(olddeps)==982 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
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
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==379,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,637);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==30 and sum(d["kind"]=="theorem" for d in ds)==25 and names==re.findall(r"(?m)^#print axioms ([sS]electedV637\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v637-R1","version":"1"}})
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
    receipt={"status":"QI_V637_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":379,"declaration_count":30,"theorem_count":25,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":5,"parent_full_mcp_declarations_replayed":12,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_STRICT_BICATEGORY_ISOMORPHISM","inverse_strict_pseudofunctor":"PROVED" if ok else "NOT_CERTIFIED","both_composites_identity":"PROVED" if ok else "NOT_CERTIFIED","fixed_endpoint_strict_isomorphism":"PROVED" if ok else "NOT_CERTIFIED","arbitrary_local_objects_weak_bilimit":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_")):receipt[k]=v
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
