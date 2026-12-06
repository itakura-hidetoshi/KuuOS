#!/usr/bin/env python3
"""Qi v6.41 R1: genuine C60 strict-cone bicategorical naturality.
Replay the exact v6.40 independent certificate, including its nested
actual MCP receipts and historical failure lineage; retain the original
per-stage recovery budget. Fresh direct Lean, Lake import and actual
whole-source MCP. No independent or merge authority.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v640_r1_sandbox as parent
import qi_v640_r1_independent as prev
from qi_v640_r1_sandbox import p,r,need,save,sha,external_closure

BASE="c3d8e46e37cd6237ce67d696988a4dae680a9ee1"
TREE="a77e4afbe67e7ca3ebaf5a7faa83ce2396270040"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeBicategoricalNaturalityV6_41.lean"
BLOB="bc8604465cccbd2a423f27699770621cfe47c056"
SOURCE_SHA="883d1a47725b339a664ca9bcd5f5071fadafd4961a81bac018236094b0802351"
NS="KUOS.Architecture.QiC60SharedEdgeV641."
PARENT=p.module(parent.SOURCE)
PRECOMPOSITION="KUOS.DependentOriginationStrongTransModificationPrecompositionV5_61"
PRECOMPOSITION_BLOB="2f5fc2cda780527ba59a57acf1172a3d2bbce61a"
CACHE=json.loads(os.environ["QI_V641_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47609720397,"job_id":145956380648,"artifact_id":15971591421,"artifact_digest":"4d1ede395550dd5cbb647b2cfbc12adf354173835128f399de278dcacf43e29d","artifact_size":1022376140,"head":"537b972f039e20e12e324b396f251f63828668df","tree":"57b02db9312c11f14600de13690a8bed59f41e06"}
SOURCE_LINES=360
DECL_COUNT=25
THEOREM_COUNT=16
EXPECTED=["formal/KUOS/Architecture/QiC60SharedEdgeBicategoricalNaturalityV6_41.lean","scripts/qi_v641_r1_sandbox.py",".github/workflows/qi-v641-r1-sandbox.yml","scripts/qi_v640_r1_sandbox.py","scripts/qi_v639_r1_sandbox.py","scripts/qi_v638_r2b_independent.py","scripts/qi_v638_r2b_sandbox.py","scripts/qi_v638_r2_sandbox.py","scripts/qi_v638_r1_sandbox.py","scripts/qi_v637_r1_sandbox.py","scripts/qi_v637_r1_independent.py","scripts/qi_v636_r3_independent.py","scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r2_sandbox.py","scripts/qi_v635_r1_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py","scripts/qi_v639_r1_independent.py","scripts/qi_v640_r1_independent.py"]

def replay_parent(root,candidate,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v640-r1-independent.yml",prev.CUR_SB["head"],"Fresh independent arbitrary strict cone bicategory isomorphism Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v640-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    raw=(root/parent.SOURCE).read_bytes()
    need((candidate/parent.SOURCE).read_bytes()==raw and r.blob(raw)==parent.BLOB and hashlib.sha256(raw).hexdigest()==parent.SOURCE_SHA,"PARENT_SOURCE")
    ds=p.inventory(raw.decode(),640);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==47 and len(thms)==37 and set(names)==set(prev.ROWS),"PARENT_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        pr=rd("independent.json");old=rd("inputs-before.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"PARENT_SOURCE_BYTES")
        need(pr["status"]=="QI_V640_R1_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==PARENT_EVIDENCE["head"] and pr["canonical_head"]==parent.BASE and pr["canonical_tree"]==parent.TREE and pr["canonical_cache"]==parent.CACHE and pr["sandbox_head"]==prev.CUR_SB["head"] and pr["sandbox_tree"]==prev.CUR_SB["tree"] and pr["sandbox_artifact_sha256"]==prev.CUR_SB["artifact_digest"] and pr["source"]==parent.SOURCE and pr["source_blob"]==parent.BLOB and pr["source_sha256"]==parent.SOURCE_SHA,"PARENT_RECEIPT_SCOPE")
        need(pr["source_line_count"]==600 and pr["declaration_count"]==pr["direct_audit_count"]==pr["replayed_full_mcp_declaration_count"]==47 and pr["theorem_count"]==pr["replayed_actual_mcp_audit_count"]==37 and pr["fresh_mcp_calls"]==0 and pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["merge_authority"] is False,"PARENT_CERTIFICATION")
        need(pr["scope"]==prev.SCOPE and pr["strict_bicategory_isomorphism"]==pr["both_strict_composites_identity"]==pr["agrees_with_v639_descent"]=="PROVED" and pr["weak_bilimit"]=="NOT_CLAIMED" and pr["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and pr["v638_r1_r2_r2a_pre_lean_failures_replayed"] is True,"PARENT_MATH_SCOPE")
        need(old==rd("inputs-after-direct.json")==rd("inputs-after.json") and old["sources"]=={parent.SOURCE:parent.SOURCE_SHA} and len(old["local_dependencies"])==986,"PARENT_INPUT_STABILITY")
        dr,imp=rd("module/direct.json"),rd("module/lake-import.json")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,parent.NS,names)
        ilog=z.read("validation/module/import-audit.log").decode();iax,iissues=r.audit(ilog,parent.NS,names)
        need(dr==pr["direct"] and imp==pr["lake_import"] and dr["passed"] is True and imp["passed"] is True and dr["exit_code"]==imp["exit_code"]==0 and issues==dr["issues"]==dr["missing"]==iissues==imp["issues"]==[] and ax==iax==dr["axioms"]==imp["axioms"]==pr["axioms"]==prev.ROWS and not re.search(p.SEVERITY,log) and not re.search(p.SEVERITY,ilog) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"PARENT_AXIOMS")
        need(pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_bytes_equal"] is True and pr["direct_olean_sha256"]==dr["olean_sha256"]==prev.CUR_DIRECT_HASH and pr["lake_import_olean_sha256"]==imp["olean_sha256"]==prev.CUR_IMPORT_HASH and hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==prev.CUR_DIRECT_HASH,"PARENT_OLEAN")
        dep=rd("dependency-recovery.json");prev.check_recovery(dep)
        need(dep==pr["staged_recovery"] and rd("parser-handoff.json")==pr["parser_handoff"] and pr["parser_handoff"]["sha256"]==prev.PARSER_HASH,"PARENT_RECOVERY")
        need(z.read("validation/ParseImports.lean")==r.PARSER.encode() and hashlib.sha256(z.read("validation/ParseImports.lean")).hexdigest()==prev.PARSER_HASH,"PARENT_PARSER_BYTES")
        with tempfile.TemporaryDirectory(prefix="v640-parent-replay-",dir=out) as td:
            tmp=Path(td);nested=tmp/"sandbox-retained.zip"
            p.copy_member(z,"validation/sandbox-retained.zip",nested,prev.CUR_SB)
            original=c.download_zip
            def retained(e,dest):
                if e==prev.CUR_SB:
                    need(dest==nested and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"PARENT_SANDBOX_RETAINED")
                else:
                    original(e,dest)
            c.download_zip=retained
            try:
                sb,sbi,sba,sbm,grand,grand_inputs,older,oldest,failed_plan=prev.replay_sandbox(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            need(sbi==old and sba==ax and sbm==pr["mcp_axioms"]=={n:ax[n] for n in thms},"PARENT_MCP_RECEIPTS")
            for k,v in sb.items():
                if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_")) or k in ("historical_f125_concrete_transport","intrinsic_arbitrary_local_bicategory","arbitrary_endpoint_one_cell_descent","full_arbitrary_endpoint_hom_equivalence","weak_bilimit","arbitrary_endpoint_two_cell_descent","sitewise_factorization","strict_bicategory_isomorphism","both_strict_composites_identity","agrees_with_v639_descent","parser_handoff"):
                    need(pr[k]==v,"PARENT_HISTORICAL_LINEAGE:"+k)
            required=["sandbox-replay.json","sandbox-job.json","sandbox-mcp-diagnostics-full.json"]+["sandbox-mcp-verify-%02d.json"%i for i in range(len(thms))]
            files=sorted(x for x in tmp.iterdir() if x.is_file() and x.suffix in (".json",".log"))
            need(set(required)<=set(x.name for x in files),"PARENT_REPLAY_INVENTORY")
            for x in files:
                name="validation/"+x.name
                need(name in z.namelist(),"PARENT_REPLAY_MEMBER:"+x.name)
                if x.suffix==".json":
                    v=json.loads(x.read_text());need(v==rd(x.name),"PARENT_REPLAY_EQUAL:"+x.name)
                    save(out/("v640-"+x.name),v)
                else:
                    need(x.read_bytes()==z.read(name),"PARENT_REPLAY_LOG:"+x.name)
                    (out/("v640-"+x.name)).write_bytes(x.read_bytes())
    save(out/"parent-independent-replay.json",pr);save(out/"parent-inputs.json",old)
    save(out/"parent-prefix-inputs.json",grand_inputs);save(out/"parent-prefix-older-inputs.json",older);save(out/"parent-prefix-oldest-inputs.json",oldest);save(out/"parent-prefix-failure-plan.json",failed_plan)
    print("QI_V641_PARENT_REPLAY",len(ax),len(sbm),len(old["local_dependencies"]),flush=True)
    return pr,old,grand_inputs,older,oldest,failed_plan

def recover_dependencies(root,out,old,grand_inputs,older,oldest,failed_plan):
    prefix=out/"dependency-prefix";prefix.mkdir()
    stage5=out/"dependency-stage5";stage5.mkdir()
    r.PARENT=parent.PARENT
    r.PARENT_BLOB=parent.parent.BLOB
    r.PARENT_SOURCE_SHA=parent.parent.SOURCE_SHA
    r.EXTRA_IMPORTS=[]
    try:
        paths0,external0=parent.recover_dependencies(root,prefix,grand_inputs,older,oldest,failed_plan)
    finally:
        r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA
    rec0=json.loads((prefix/"dependency-recovery.json").read_text());prev.check_recovery(rec0)
    plan0=json.loads((prefix/"dependency-closure-plan.json").read_text())
    need(len(paths0)==986 and set(paths0)==set(old["local_dependencies"]) and all({"source":sha(v[0]),"olean":sha(v[1])}==old["local_dependencies"][k] for k,v in paths0.items()),"PREFIX_CERTIFIED_BYTES")
    need(PRECOMPOSITION in paths0 and r.blob(paths0[PRECOMPOSITION][0].read_bytes())==PRECOMPOSITION_BLOB,"V561_INHERITED_SOURCE")
    r.EXTRA_IMPORTS=[PRECOMPOSITION]
    paths,external=r.prepare_dependencies(root,stage5)
    plan5=json.loads((stage5/"dependency-closure-plan.json").read_text())
    rec5=json.loads((stage5/"dependency-recovery.json").read_text())
    need(len(paths)==987 and set(paths)==set(paths0)|{PARENT} and set(rec5["affected"])<={PARENT} and len(rec5["affected"])<=1,"STAGE5_SCOPE")
    need(external0==external and plan0["external_paths"]==plan5["external_paths"] and plan0["package_pins"]==plan5["package_pins"] and plan0["source_blobs"]=={k:v for k,v in plan5["source_blobs"].items() if k!=PARENT},"STAGE_CLOSURE_IDENTITY")
    need(all({"source":sha(v[0]),"olean":sha(v[1])}==old["local_dependencies"][k] for k,v in paths0.items()) and {"source":sha(paths[PARENT][0]),"olean":sha(paths[PARENT][1])}=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"STAGE5_CERTIFIED_BYTES")
    affected=sorted(set(rec0["affected"])|set(rec5["affected"]))
    missing=sorted(set(rec0["observed_missing"])|set(rec5["observed_missing"]))
    reuse=sorted(set(paths)-set(affected))
    need(set(affected)<=set(rec0["affected"])|{PARENT} and len(affected)<=36,"BOUNDED_RECOVERY_SCOPE")
    combined={"exit_code":0,"seconds":rec0["seconds"]+rec5["seconds"],"reused_count":len(reuse),"observed_missing":missing,"affected":affected,"observed_built_modules":sorted(set(rec0["observed_built_modules"])|set(rec5["observed_built_modules"])),"unexpected_project_rebuilds":sorted(set(rec0["unexpected_project_rebuilds"])|set(rec5["unexpected_project_rebuilds"])),"changed_reusable_oleans":sorted(set(rec0["changed_reusable_oleans"])|set(rec5["changed_reusable_oleans"])),"remaining_missing":sorted(set(rec0["remaining_missing"])|set(rec5["remaining_missing"])),"source_stable":rec0["source_stable"] and rec5["source_stable"],"staged_recovery":True,"stage_affected_counts":rec0["stage_affected_counts"]+[len(rec5["affected"])],"per_stage_original_budget":32}
    need(combined["source_stable"] and combined["unexpected_project_rebuilds"]==combined["changed_reusable_oleans"]==combined["remaining_missing"]==[] and sum(combined["stage_affected_counts"])==len(affected),"STAGED_RECOVERY_STABILITY")
    save(out/"dependency-closure-plan.json",dict(plan5,missing=missing,affected=affected,reused=reuse,targets=[PARENT] if affected else [],reused_olean_hashes={k:sha(paths[k][1]) for k in reuse}))
    save(out/"dependency-recovery.json",combined)
    parser=(stage5/"ParseImports.lean").read_bytes()
    need(parser==(prefix/"ParseImports.lean").read_bytes()==r.PARSER.encode() and hashlib.sha256(parser).hexdigest()==prev.PARSER_HASH,"PARSER_STAGE_IDENTITY")
    with (out/"ParseImports.lean").open("xb") as f:f.write(parser)
    need((out/"ParseImports.lean").read_bytes()==parser,"PARSER_HANDOFF_BYTES")
    save(out/"parser-handoff.json",{"source":"dependency-stage5/ParseImports.lean","target":"ParseImports.lean","sha256":sha(out/"ParseImports.lean"),"stage_bytes_equal":True})
    print("QI_V641_STAGED_DEPENDENCY_RECOVERY",json.dumps(combined,sort_keys=True),flush=True)
    return paths,external

def evaluate_mcp(root,source,ds,dest,dr,client):
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    mp={};errors=[];coverage={};rows=[];printed={};printissues=[]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV641\w+)\s*$",txt)}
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
    print("QI_V641_DECLARATION_OBSERVATIONS",json.dumps(rows,sort_keys=True),flush=True)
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
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in EXPECTED),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    pr,old,grand_inputs,older,oldest,failed_plan=replay_parent(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=recover_dependencies(root,out,old,grand_inputs,older,oldest,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==987 and len(olddeps)==986 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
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
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT,PRECOMPOSITION],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,641);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV641\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v641-R1","version":"1"}})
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
    receipt={"status":"QI_V641_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":37,"parent_full_mcp_declarations_replayed":47,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_STRICT_CONE_BICATEGORICAL_NATURALITY","intrinsic_arbitrary_local_bicategory":"INHERITED_PROVED","arbitrary_endpoint_one_cell_descent":"INHERITED_PROVED","full_arbitrary_endpoint_hom_equivalence":"INHERITED_PROVED","arbitrary_endpoint_two_cell_descent":"INHERITED_PROVED","sitewise_factorization":"INHERITED_PROVED","strict_bicategory_isomorphism":"INHERITED_PROVED","both_strict_composites_identity":"INHERITED_PROVED","agrees_with_v639_descent":"INHERITED_PROVED","v561_precomposition_source_blob":PRECOMPOSITION_BLOB,"global_and_intrinsic_local_strict_precomposition":"PROVED" if ok else "NOT_CERTIFIED","localization_and_descent_naturality_squares":"PROVED" if ok else "NOT_CERTIFIED","strict_factorization_equivalence":"PROVED" if ok else "NOT_CERTIFIED","test_source_identity_and_composition_at_full_bicategory_level":"NOT_CLAIMED","non_strict_legs":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_")):receipt[k]=v
    receipt["staged_recovery"]=json.loads((out/"dependency-recovery.json").read_text())
    receipt["parser_handoff"]=json.loads((out/"parser-handoff.json").read_text())
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
