#!/usr/bin/env python3
"""Qi v6.42 R2 exact modification extensionality repair: preserve v6.41 independent and failed evidence, six-stage recovery, full Lean/MCP. No merge authority."""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v641_r2_sandbox as sbmod
import qi_v641_r2_independent as ind
from qi_v641_r2_sandbox import p,r,need,save,sha,external_closure
BASE="b43655b5d778c06b202a47ca809a9a3e7b27a867"
TREE="a9ebdac9932285abdf2763dbf607fc679b1b5910"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgePrecompositionCoherenceV6_42.lean"
BLOB="0b057433f7372ff3f30e61cb3868e484760d0196"
SOURCE_SHA="78d8c3fc4c5c687960a88db92973621b6cf26941a1ed9d4de6f1fa77620b0aea"
NS="KUOS.Architecture.QiC60SharedEdgeV642."
PARENT=p.module(sbmod.SOURCE)
CACHE=json.loads(os.environ["QI_V642_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47621424115,"job_id":145993149099,"artifact_id":15976965035,"artifact_digest":"5226ca60ee9b7d320d86bbb34ae1eaacf26d7149e5b9b2fc4051eab47d080a22","artifact_size":2066163603,"head":"c17d98574561ebb87e590b2332f2ff3810eb0c65"}
SOURCE_LINES=214
DECL_COUNT=12
THEOREM_COUNT=12
EXPECTED=["formal/KUOS/Architecture/QiC60SharedEdgePrecompositionCoherenceV6_42.lean","scripts/qi_v642_r2_sandbox.py",".github/workflows/qi-v642-r2-sandbox.yml","scripts/qi_v641_r2_sandbox.py","scripts/qi_v640_r1_independent.py","scripts/qi_v640_r1_sandbox.py","scripts/qi_v639_r1_sandbox.py","scripts/qi_v638_r2b_independent.py","scripts/qi_v638_r2b_sandbox.py","scripts/qi_v638_r2_sandbox.py","scripts/qi_v638_r1_sandbox.py","scripts/qi_v637_r1_sandbox.py","scripts/qi_v637_r1_independent.py","scripts/qi_v636_r3_independent.py","scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r2_sandbox.py","scripts/qi_v635_r1_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py","scripts/qi_v639_r1_independent.py","scripts/qi_v641_r2_independent.py"]

R1={"run_id":47626481779,"job_id":146008988900,"artifact_id":15978630323,"artifact_digest":"0cad0fc958212da13e4f8ef8b90e0ba9c85fdcf7ae1da21a0ea8b2a43155f27a","artifact_size":2073880592,"head":"e139f4e67de9abc8e9f797fa4bcdafc323be12f3","tree":"ec6e091eb0f32959d4e56efb32eb20b65041276b","source_blob":"ed35d88a971d6de635b7b1ad9382bc938db7df3a","source_sha256":"9548607d5ce7b9e59b041961ce8d5cfb094964a94e8b5944f133cbf9d3c212be"}
R1_ROWS={"selectedV642GlobalId_obj":["Classical.choice","Quot.sound","propext"],"selectedV642GlobalId_map":["Classical.choice","Quot.sound","propext"],"selectedV642GlobalComp_obj":["Classical.choice","Quot.sound","propext"],"selectedV642GlobalComp_map":["Classical.choice","Quot.sound","propext"],"selectedV642CancelLeft":["Classical.choice","Quot.sound","propext"]}
REPAIR_OLD="  cases m with\n  | mk m =>\n    cases n with\n    | mk n =>\n      have e : m = n := by\n        apply Pseudofunctor.StrongTrans.Modification.ext\n        funext a\n        exact eq_of_heq (ha a)\n      cases e\n      rfl"
REPAIR_NEW="  exact Pseudofunctor.StrongTrans.homCategory.ext\n    (F := F.strict.toPseudofunctor) (G := G.strict.toPseudofunctor)\n    (η := T) (θ := U) (m := m) (n := n)\n    (fun a => eq_of_heq (ha a))"

def replay_v642_r1(root,candidate,out,c):
    import subprocess
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    gc=c.api("git/commits/"+e["head"])
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False and w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"V642_R1_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v642-r1-sandbox.yml","V642_R1_RUN")
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"V642_R1_TREE")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"V642_R1_JOBS")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["conclusion"]=="failure" and steps["Replay v6.41 independent and failed evidence, recover six bounded stages and evaluate full strict test-source coherence"]=="failure" and steps["Retain evidence including all failures"]=="success","V642_R1_JOB")
    save(out/"v642-r1-job.json",jobs)
    archive=out/"v642-r1-retained.zip";c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"V642_R1_ARCHIVE_BYTES")
    oldraw=subprocess.check_output(["git","show",e["head"]+":"+SOURCE],cwd=candidate);txt=oldraw.decode()
    raw=(candidate/SOURCE).read_bytes()
    need(r.blob(oldraw)==e["source_blob"] and hashlib.sha256(oldraw).hexdigest()==e["source_sha256"] and txt.count(REPAIR_OLD)==1 and txt.replace(REPAIR_OLD,REPAIR_NEW).encode()==raw and r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA,"V642_R2_EXACT_REPAIR")
    ds=p.inventory(txt,642);names=[x["name"] for x in ds]
    need(len(txt.splitlines())==220 and len(names)==len(set(names))==12 and all(x["kind"]=="theorem" for x in ds) and [(x["kind"],x["name"]) for x in ds]==[(x["kind"],x["name"]) for x in p.inventory(raw.decode(),642)],"V642_R1_DECLARATIONS")
    blocked=sorted(set(names)-set(R1_ROWS))
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())) and z.read("research-head.txt").decode().strip()==e["head"],"V642_R1_ZIP")
        def rd(n):return json.loads(z.read("validation/"+n))
        q=rd("sandbox.json");dr=rd("module/direct.json");mr=rd("module/mcp.json")
        need(q["status"]=="HOLD" and q["canonical_head"]==BASE and q["canonical_tree"]==TREE and q["validation_head"]==e["head"] and q["source_blob"]==e["source_blob"] and q["source_sha256"]==e["source_sha256"] and q["canonical_cache"]==CACHE and q["direct"]==dr and q["mcp"]==mr and q["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"} and q["merge_authority"] is False and q["independent_ci"] is False,"V642_R1_SCOPE")
        need(z.read("validation/candidate-source.lean")==oldraw and rd("inventory.json")==ds,"V642_R1_SOURCE")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,NS,names)
        need(ax==dr["axioms"]==R1_ROWS and issues==dr["issues"] and dr["missing"]==blocked and dr["passed"] is False and dr["exit_code"]==1,"V642_R1_DIRECT")
        err=[int(x) for x in re.findall(r"QiC60SharedEdgePrecompositionCoherenceV6_42\.lean:(\d+):\d+: error",log)]
        need(err==[49] and "Invalid target:" in log,"V642_R1_DIRECT_ERROR")
        rawm=rd("module/mcp-diagnostics-full.json");d=r.structured(rawm)
        coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        ma,mi=r.audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(coverage=={"success":False,"partial":False,"timed_out":False,"failed_dependencies":[]} and mr["coverage"]=={"full":coverage} and ma==ax==mr["full_diagnostic_axioms"] and mi==issues==mr["full_diagnostic_axiom_issues"] and mr["passed"] is False and mr["axioms"]=={} and mr["errors"]==[["full_diagnostics","MCP_FULL_SOURCE_FAILURE"]],"V642_R1_ACTUAL_MCP")
        printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV642\w+)\s*$",txt)}
        obs=rd("module/declaration-observations.json")
        need(len(obs)==12 and [x["name"] for x in obs]==names and all(x["print_observed"] is True and x["print_line"]==printlines[x["name"]] and any(x["name"] in it["message"] and x["print_line"]==it["line"] for it in d["items"]) for x in obs),"V642_R1_FULL_SOURCE")
        need(all(x["direct"]==("standard_axioms_observed" if x["name"] in ax else "blocked_or_unobserved") and x["mcp"]==("standard_axioms_observed" if x["name"] in ax else "blocked_observed") for x in obs),"V642_R1_STATES")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and q["input_stable"] is True and before["sources"]=={SOURCE:e["source_sha256"]} and len(before["local_dependencies"])==988,"V642_R1_INPUTS")
        need(q["parent_audit_count"]==25 and q["parent_dependency_matches"]==987 and q["parent_archive_bytes_verified"] is True and q["parent_nested_failures_replayed"] is True and q["staged_recovery"]==rd("dependency-recovery.json") and q["staged_recovery"]["stage_affected_counts"]==[32,1,1,1,1,1],"V642_R1_PARENT")
        save(out/"v642-r1-failed-receipt.json",q)
        save(out/"v642-r1-inputs.json",before)
        save(out/"v642-r1-mcp-diagnostics-full.json",rawm)
        save(out/"v642-r1-declaration-observations.json",obs)
        (out/"v642-r1-source.lean").write_bytes(oldraw)
        (out/"v642-r1-direct.log").write_text(log)
    classified={n:("standard_axioms_observed" if n in ax else "direct_blocked" if n=="selectedV642GlobalHom_heq" else "dependency_affected") for n in names}
    result={"artifact":e,"archive_bytes_verified":True,"full_direct_observed":12,"full_mcp_observed":12,"direct_axioms":ax,"full_mcp_axioms":ma,"classification":classified,"direct_error_lines":err,"exact_repair_occurrences":1,"fixed_statements":True}
    save(out/"v642-r1-replay.json",result)
    print("QI_V642_R1_REPLAY",json.dumps(result,sort_keys=True),flush=True)
    return result,before,archive

def replay_parent(root,candidate,out,c):
    e=dict(PARENT_EVIDENCE,tree=r.cmd(candidate,"git","rev-parse",PARENT_EVIDENCE["head"]+"^{tree}"))
    jobs=p.check_run(c,e,".github/workflows/qi-v641-r2-independent.yml",ind.CUR_SB["head"],"Fresh independent strict cone bicategorical naturality Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v641-independent-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    raw=(root/sbmod.SOURCE).read_bytes()
    need((candidate/sbmod.SOURCE).read_bytes()==raw and r.blob(raw)==sbmod.BLOB and hashlib.sha256(raw).hexdigest()==sbmod.SOURCE_SHA,"PARENT_SOURCE")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())) and z.read("research-head.txt").decode().strip()==e["head"],"PARENT_ARCHIVE_SCOPE")
        def rd(n):return json.loads(z.read("validation/"+n))
        pr=rd("independent.json")
        need(pr["status"]=="QI_V641_R2_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==e["head"] and pr["canonical_head"]==sbmod.BASE and pr["canonical_tree"]==sbmod.TREE and pr["source_blob"]==sbmod.BLOB and pr["source_sha256"]==sbmod.SOURCE_SHA and pr["source"]==sbmod.SOURCE,"PARENT_RECEIPT_SCOPE")
        need(pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["fresh_mcp_calls"]==0 and pr["merge_authority"] is False and pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_bytes_equal"] is True,"PARENT_INDEPENDENT_RECEIPT")
        names=list(ind.ROWS)
        ax,issues=r.audit(z.read("validation/module/direct.log").decode(),sbmod.NS,names)
        ia,ii=r.audit(z.read("validation/module/import-audit.log").decode(),sbmod.NS,names)
        need(ax==ia==ind.ROWS==pr["axioms"] and issues==ii==[] and rd("module/direct.json")==pr["direct"] and rd("module/lake-import.json")==pr["lake_import"],"PARENT_INDEPENDENT_AXIOMS")
        need(not re.search(p.SEVERITY,z.read("validation/module/direct.log").decode()) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()) and not re.search(p.SEVERITY,z.read("validation/module/import-audit.log").decode()),"PARENT_INDEPENDENT_DIAGNOSTICS")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==ind.CUR_DIRECT_HASH==pr["direct_olean_sha256"] and pr["lake_import_olean_sha256"]==ind.CUR_IMPORT_HASH,"PARENT_INDEPENDENT_OLEAN")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after.json") and pr["direct_audit_count"]==pr["replayed_full_mcp_declaration_count"]==25 and pr["replayed_actual_mcp_audit_count"]==16,"PARENT_INDEPENDENT_INPUTS")
        ind.check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v641-replay-",dir=out) as td:
            tmp=Path(td)
            original=c.download_zip
            def retained(ev,dest):
                if ev==ind.CUR_SB:
                    p.copy_member(z,"validation/sandbox-retained.zip",dest,ev)
                elif ev==ind.PRE_LEAN_FAILURE:
                    p.copy_member(z,"validation/independent-prelean-failure-retained.zip",dest,ev)
                else:
                    original(ev,dest)
            c.download_zip=retained
            try:
                prelean=ind.replay_prelean_failure(tmp,c)
                sb,inputs,sax,smp,prior,old,grand,older,oldest,failed_plan=ind.replay_sandbox(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            need(prelean==pr["independent_prelean_failure"] and inputs==before and sax==ax and smp==pr["mcp_axioms"],"PARENT_REPLAY_EQUALITY")
            need(sb["r1_failure_replayed"] is True and sb["r1_success_axioms_preserved"] is True and sb["parent_nested_failures_replayed"] is True,"PARENT_FAILURE_LINEAGE")
            for f in sorted(tmp.iterdir()):
                if f.is_file() and f.suffix in (".json",".log",".lean"):
                    (out/("parent-replay-"+f.name)).write_bytes(f.read_bytes())
        need(len(before["local_dependencies"])==987 and before["sources"]=={sbmod.SOURCE:sbmod.SOURCE_SHA},"PARENT_INPUT_CLOSURE")
    save(out/"parent-independent.json",pr)
    save(out/"parent-independent-inputs.json",before)
    print("QI_V642_PARENT_INDEPENDENT_REPLAY",25,16,987,flush=True)
    return pr,before,old,grand,older,oldest,failed_plan

def recover_dependencies(root,out,before,old,grand,older,oldest,failed_plan):
    prefix=out/"dependency-prefix";prefix.mkdir()
    stage6=out/"dependency-stage6";stage6.mkdir()
    r.BASE=BASE;r.TREE=TREE
    paths0,external0=sbmod.recover_dependencies(root,prefix,old,grand,older,oldest,failed_plan)
    rec0=json.loads((prefix/"dependency-recovery.json").read_text());ind.check_recovery(rec0)
    plan0=json.loads((prefix/"dependency-closure-plan.json").read_text())
    need(len(paths0)==987 and set(paths0)==set(before["local_dependencies"]) and all({"source":sha(v[0]),"olean":sha(v[1])}==before["local_dependencies"][k] for k,v in paths0.items()),"PREFIX_CERTIFIED_BYTES")
    r.PARENT=PARENT;r.PARENT_BLOB=sbmod.BLOB;r.PARENT_SOURCE_SHA=sbmod.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,stage6)
    plan6=json.loads((stage6/"dependency-closure-plan.json").read_text())
    rec6=json.loads((stage6/"dependency-recovery.json").read_text())
    need(len(paths)==988 and set(paths)==set(paths0)|{PARENT} and set(rec6["affected"])<={PARENT} and len(rec6["affected"])<=1,"STAGE6_SCOPE")
    need(external0==external and plan0["external_paths"]==plan6["external_paths"] and plan0["package_pins"]==plan6["package_pins"] and plan0["source_blobs"]=={k:v for k,v in plan6["source_blobs"].items() if k!=PARENT},"STAGE6_CLOSURE_IDENTITY")
    need(all({"source":sha(v[0]),"olean":sha(v[1])}==before["local_dependencies"][k] for k,v in paths0.items()) and {"source":sha(paths[PARENT][0]),"olean":sha(paths[PARENT][1])}=={"source":sbmod.SOURCE_SHA,"olean":ind.CUR_IMPORT_HASH},"STAGE6_CERTIFIED_BYTES")
    affected=sorted(set(rec0["affected"])|set(rec6["affected"]))
    missing=sorted(set(rec0["observed_missing"])|set(rec6["observed_missing"]))
    reuse=sorted(set(paths)-set(affected))
    need(len(affected)<=37,"BOUNDED_RECOVERY_SCOPE")
    combined={"exit_code":0,"seconds":rec0["seconds"]+rec6["seconds"],"reused_count":len(reuse),"observed_missing":missing,"affected":affected,"observed_built_modules":sorted(set(rec0["observed_built_modules"])|set(rec6["observed_built_modules"])),"unexpected_project_rebuilds":sorted(set(rec0["unexpected_project_rebuilds"])|set(rec6["unexpected_project_rebuilds"])),"changed_reusable_oleans":sorted(set(rec0["changed_reusable_oleans"])|set(rec6["changed_reusable_oleans"])),"remaining_missing":sorted(set(rec0["remaining_missing"])|set(rec6["remaining_missing"])),"source_stable":rec0["source_stable"] and rec6["source_stable"],"staged_recovery":True,"stage_affected_counts":rec0["stage_affected_counts"]+[len(rec6["affected"])],"per_stage_original_budget":32}
    need(combined["source_stable"] and combined["unexpected_project_rebuilds"]==combined["changed_reusable_oleans"]==combined["remaining_missing"]==[] and sum(combined["stage_affected_counts"])==len(affected),"STAGED_RECOVERY_STABILITY")
    save(out/"dependency-closure-plan.json",dict(plan6,missing=missing,affected=affected,reused=reuse,targets=[PARENT] if affected else [],reused_olean_hashes={k:sha(paths[k][1]) for k in reuse}))
    save(out/"dependency-recovery.json",combined)
    parser=(stage6/"ParseImports.lean").read_bytes()
    need(parser==(prefix/"ParseImports.lean").read_bytes()==r.PARSER.encode() and hashlib.sha256(parser).hexdigest()==ind.PARSER_HASH,"PARSER_STAGE_IDENTITY")
    with (out/"ParseImports.lean").open("xb") as f:f.write(parser)
    need((out/"ParseImports.lean").read_bytes()==parser,"PARSER_HANDOFF_BYTES")
    save(out/"parser-handoff.json",{"source":"dependency-stage6/ParseImports.lean","target":"ParseImports.lean","sha256":sha(out/"ParseImports.lean"),"stage_bytes_equal":True})
    print("QI_V642_STAGED_DEPENDENCY_RECOVERY",json.dumps(combined,sort_keys=True),flush=True)
    return paths,external

def evaluate_mcp(root,source,ds,dest,dr,client):
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    mp={};errors=[];coverage={};rows=[];printed={};printissues=[]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV642\w+)\s*$",txt)}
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
    print("QI_V642_DECLARATION_OBSERVATIONS",json.dumps(rows,sort_keys=True),flush=True)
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
    r1,r1_inputs,r1_archive=replay_v642_r1(root,candidate,out,c)
    original=c.download_zip
    def retained(e,dest):
        if e["artifact_id"]==PARENT_EVIDENCE["artifact_id"]:
            with zipfile.ZipFile(r1_archive) as z:
                p.copy_member(z,"validation/v641-independent-retained.zip",dest,e)
        else:
            original(e,dest)
    c.download_zip=retained
    try:
        pr,old,prior,grand,older,oldest,failed_plan=replay_parent(root,candidate,out,c)
    finally:
        c.download_zip=original
    paths,external=recover_dependencies(root,out,old,prior,grand,older,oldest,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==988 and len(olddeps)==987 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":sbmod.SOURCE_SHA,"olean":ind.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"INHERITED_EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+sbmod.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,sbmod.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows==ind.ROWS,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":ind.CUR_IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,642);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV642\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1_inputs.items() if k!="sources"},"V642_R1_R2_INPUT_IDENTITY")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v642-R2","version":"1"}})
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
    preserved=all(dr["axioms"].get(n)==a and mr is not None and mr["full_diagnostic_axioms"].get(n)==a for n,a in R1_ROWS.items())
    save(out/"v642-r1-success-preservation.json",{"preserved":preserved,"prior_axioms":R1_ROWS,"direct":{n:dr["axioms"].get(n) for n in R1_ROWS},"mcp":{n:mr["full_diagnostic_axioms"].get(n) if mr else None for n in R1_ROWS}})
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and preserved
    receipt={"status":"QI_V642_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":16,"parent_full_mcp_declarations_replayed":25,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"scope":"GENUINE_C60_STRICT_TEST_SOURCE_PRECOMPOSITION_COHERENCE","global_and_intrinsic_local_strict_precomposition":"INHERITED_PROVED","localization_and_descent_naturality_squares":"INHERITED_PROVED","strict_factorization_equivalence":"INHERITED_PROVED","test_source_identity_and_composition_at_full_bicategory_level":"PROVED" if ok else "NOT_CERTIFIED","non_strict_legs":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_","r1_")) or k in ("historical_f125_concrete_transport","independent_prelean_failure"):receipt[k]=v
    receipt["v642_r1_failure"]=R1
    receipt["v642_r1_failure_replayed"]=True
    receipt["v642_r1_success_axioms_preserved"]=preserved
    receipt["v642_r1_classification"]=r1["classification"]
    receipt["v642_r1_exact_repair_occurrences"]=1
    receipt["staged_recovery"]=json.loads((out/"dependency-recovery.json").read_text())
    receipt["parser_handoff"]=json.loads((out/"parser-handoff.json").read_text())
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
