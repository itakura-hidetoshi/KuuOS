#!/usr/bin/env python3
"""Qi v6.43 R1B: repair shallow parent lookup, unchanged Lean source.
Fresh direct Lean, strict Lake import and actual MCP for all declarations.
Retain and replay v6.42 independent evidence and all nested failures.
No independent or merge authority; exact comparison projection and weak bilimit are not claimed.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v642_r2_sandbox as sbmod
import qi_v642_r2_independent_r2 as ind
from qi_v642_r2_sandbox import p,r,need,save,sha,external_closure
BASE="b5047886b602a5934ef08cda414eb32168873f7e"
TREE="b0e095466394d77a43acd9b2363faa858b9ff153"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictPseudofunctorDescentV6_43.lean"
BLOB="67160db5658ae80b201d03b2f28b936a85bc16fd"
SOURCE_SHA="05912415c484c161fe7db95fd113e9c5bd59b6cdee99db20056c2db6c215b85c"
NS="KUOS.Architecture.QiC60SharedEdgeV643."
PARENT=p.module(sbmod.SOURCE)
CACHE=json.loads(os.environ["QI_V643_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47631459878,"job_id":146024735931,"artifact_id":15981330341,"artifact_digest":"a202436c2f2909137923f669b8326b737a3fbee9ae8f37350d8b032290c2f583","artifact_size":4157710238,"head":"0da2539f52c834c69ee24e439cf504e0f5e1f981"}
SOURCE_LINES=363
DECL_COUNT=31
THEOREM_COUNT=16
EXPECTED=["formal/KUOS/Architecture/QiC60SharedEdgeNonStrictPseudofunctorDescentV6_43.lean","scripts/qi_v643_r1_sandbox.py",".github/workflows/qi-v643-r1-sandbox.yml","scripts/qi_v642_r2_sandbox.py","scripts/qi_v641_r2_sandbox.py","scripts/qi_v640_r1_independent.py","scripts/qi_v640_r1_sandbox.py","scripts/qi_v639_r1_sandbox.py","scripts/qi_v638_r2b_independent.py","scripts/qi_v638_r2b_sandbox.py","scripts/qi_v638_r2_sandbox.py","scripts/qi_v638_r1_sandbox.py","scripts/qi_v637_r1_sandbox.py","scripts/qi_v637_r1_independent.py","scripts/qi_v636_r3_independent.py","scripts/qi_v636_r3_sandbox.py","scripts/qi_v636_r2_sandbox.py","scripts/qi_v635_r1_independent.py","scripts/qi_v635_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v634_r2_sandbox.py","scripts/qi_v634_r2_independent.py","scripts/qi_v639_r1_independent.py","scripts/qi_v641_r2_independent.py","scripts/qi_v642_r2_independent_r2.py","scripts/qi_v643_r1b_sandbox.py",".github/workflows/qi-v643-r1b-sandbox.yml"]
FAILED_R1={"run_id":47637842193,"job_id":146045060397,"artifact_id":15982284480,"artifact_digest":"2f97a0919d341a275ac174d8567afe5340046e1ddc57c641199917470e231a01","artifact_size":189,"head":"5e3809f3456c718caec3544c87c419d957eaae25","tree":"1d4da039d4aec50fe91ef4506d54cae88831381e"}
R1B_NEW_FILES=["scripts/qi_v643_r1b_sandbox.py",".github/workflows/qi-v643-r1b-sandbox.yml"]

def download_exact_evidence(c,e,path):
    need(all(e[k]==v for k,v in PARENT_EVIDENCE.items()) and set(e)==set(PARENT_EVIDENCE)|{"tree"},"EXACT_EVIDENCE_ALLOWLIST")
    need(c.MAX_ZIP==3*1024**3 and c.HEX64.fullmatch(e["artifact_digest"]) and 0<e["artifact_size"]<=5*1024**3,"EVIDENCE_SIZE_BOUND")
    req=c.Request(c.API+"/actions/artifacts/"+str(e["artifact_id"])+"/zip",
        headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"KuuOS-verified-evidence-v643"})
    try:
        with c.build_opener(c.NoRedirect()).open(req,timeout=45):
            raise c.Miss("evidence download did not redirect")
    except c.HTTPError as exc:
        need(exc.code in (301,302,303,307,308),"EVIDENCE_REDIRECT")
        url=exc.headers["Location"];exc.close()
    u=c.urlsplit(url)
    need(u.scheme=="https" and u.hostname and not u.username and not u.password,"EVIDENCE_SIGNED_LOCATION")
    digest=hashlib.sha256();size=0
    with c.urlopen(c.Request(url,headers={"User-Agent":"KuuOS-verified-evidence-v643"}),timeout=90) as stream:
        need(c.urlsplit(stream.geturl()).scheme=="https","EVIDENCE_HTTPS")
        with path.open("xb") as f:
            for chunk in iter(lambda:stream.read(1024**2),b""):
                size+=len(chunk)
                need(size<=e["artifact_size"],"EVIDENCE_EXACT_SIZE_CAP")
                digest.update(chunk);f.write(chunk)
    need(size==e["artifact_size"] and digest.hexdigest()==e["artifact_digest"] and c.MAX_ZIP==3*1024**3,"EVIDENCE_EXACT_BYTES")

def replay_parent(root,candidate,out,c):
    e=dict(PARENT_EVIDENCE,tree=r.cmd(candidate,"git","rev-parse",PARENT_EVIDENCE["head"]+"^{tree}"))
    jobs=p.check_run(c,e,".github/workflows/qi-v642-r2-independent-r2.yml",ind.CUR_SB["head"],"Fresh independent strict test-source coherence Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v642-independent-retained.zip"
    download_exact_evidence(c,e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    raw=(root/sbmod.SOURCE).read_bytes()
    need((candidate/sbmod.SOURCE).read_bytes()==raw and r.blob(raw)==sbmod.BLOB and hashlib.sha256(raw).hexdigest()==sbmod.SOURCE_SHA,"PARENT_SOURCE")
    names=list(ind.ROWS)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())) and z.read("research-head.txt").decode().strip()==e["head"],"PARENT_ARCHIVE_SCOPE")
        def rd(n):return json.loads(z.read("validation/"+n))
        pr=rd("independent.json")
        need(pr["status"]=="QI_V642_R2_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==e["head"] and pr["canonical_head"]==sbmod.BASE and pr["canonical_tree"]==sbmod.TREE and pr["canonical_cache"]==sbmod.CACHE and pr["source_blob"]==sbmod.BLOB and pr["source_sha256"]==sbmod.SOURCE_SHA and pr["source"]==sbmod.SOURCE,"PARENT_RECEIPT_SCOPE")
        need(pr["sandbox_head"]==ind.CUR_SB["head"] and pr["sandbox_tree"]==ind.CUR_SB["tree"] and pr["sandbox_artifact_sha256"]==ind.CUR_SB["artifact_digest"],"PARENT_SANDBOX_SCOPE")
        need(pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["fresh_mcp_calls"]==0 and pr["merge_authority"] is False and pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_bytes_equal"] is True,"PARENT_INDEPENDENT_RECEIPT")
        need(pr["scope"]==ind.SCOPE and pr["test_source_identity_and_composition_at_full_bicategory_level"]=="PROVED" and pr["weak_bilimit"]=="NOT_CLAIMED" and pr["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","PARENT_MATH_SCOPE")
        ax,issues=r.audit(z.read("validation/module/direct.log").decode(),sbmod.NS,names)
        ia,ii=r.audit(z.read("validation/module/import-audit.log").decode(),sbmod.NS,names)
        need(ax==ia==ind.ROWS==pr["axioms"] and issues==ii==[] and rd("module/direct.json")==pr["direct"] and rd("module/lake-import.json")==pr["lake_import"],"PARENT_INDEPENDENT_AXIOMS")
        need(pr["direct"]["passed"] is True and pr["lake_import"]["passed"] is True and pr["direct"]["exit_code"]==pr["lake_import"]["exit_code"]==0 and not re.search(p.SEVERITY,z.read("validation/module/direct.log").decode()) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()) and not re.search(p.SEVERITY,z.read("validation/module/import-audit.log").decode()),"PARENT_INDEPENDENT_DIAGNOSTICS")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==ind.CUR_DIRECT_HASH==pr["direct_olean_sha256"] and pr["lake_import_olean_sha256"]==ind.CUR_IMPORT_HASH,"PARENT_INDEPENDENT_OLEAN")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after.json") and pr["direct_audit_count"]==pr["replayed_full_mcp_declaration_count"]==pr["replayed_actual_mcp_audit_count"]==12,"PARENT_INDEPENDENT_INPUTS")
        need(len(before["local_dependencies"])==988 and before["sources"]=={sbmod.SOURCE:sbmod.SOURCE_SHA},"PARENT_INPUT_CLOSURE")
        ind.check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v642-replay-",dir=out) as td:
            tmp=Path(td)
            original=ind.download_exact_evidence
            def retained(client,ev,dest):
                if ev==ind.CUR_SB:
                    p.copy_member(z,"validation/sandbox-retained.zip",dest,ev)
                else:
                    original(client,ev,dest)
            ind.download_exact_evidence=retained
            try:
                sb,inputs,sax,smp,prior_receipt,old,prior,grand,older,oldest,failed_plan,failure=ind.replay_sandbox(root,candidate,tmp,c)
            finally:
                ind.download_exact_evidence=original
            need(inputs==before and sax==ax and smp==pr["mcp_axioms"]==ind.ROWS and failure==pr["v642_independent_initial_failure"],"PARENT_REPLAY_EQUALITY")
            need(sb["v642_r1_failure_replayed"] is True and sb["v642_r1_success_axioms_preserved"] is True and sb["parent_nested_failures_replayed"] is True,"PARENT_FAILURE_LINEAGE")
            replayed=[]
            for f in sorted(tmp.iterdir()):
                if f.is_file() and f.suffix in (".json",".log",".lean"):
                    member="validation/"+f.name
                    need(member in z.namelist(),"PARENT_REPLAY_MEMBER:"+f.name)
                    if f.suffix==".json":
                        need(json.loads(f.read_text())==rd(f.name),"PARENT_REPLAY_JSON:"+f.name)
                    else:
                        need(f.read_bytes()==z.read(member),"PARENT_REPLAY_BYTES:"+f.name)
                    (out/("parent-replay-"+f.name)).write_bytes(f.read_bytes())
                    replayed.append(f.name)
            need({"sandbox-replay.json","v642-independent-initial-failure.json","sandbox-mcp-diagnostics-full.json"}<=set(replayed),"PARENT_REPLAY_INVENTORY")
        need(pr["parser_handoff"]==rd("parser-handoff.json"),"PARENT_PARSER")
    save(out/"parent-independent.json",pr)
    save(out/"parent-independent-inputs.json",before)
    print("QI_V643_PARENT_INDEPENDENT_REPLAY",12,12,988,flush=True)
    return pr,before,old,prior,grand,older,oldest,failed_plan

def recover_dependencies(root,out,before,old,prior,grand,older,oldest,failed_plan):
    prefix=out/"dependency-prefix";prefix.mkdir()
    stage7=out/"dependency-stage7";stage7.mkdir()
    paths0,external0=sbmod.recover_dependencies(root,prefix,old,prior,grand,older,oldest,failed_plan)
    rec0=json.loads((prefix/"dependency-recovery.json").read_text());ind.check_recovery(rec0)
    plan0=json.loads((prefix/"dependency-closure-plan.json").read_text())
    need(len(paths0)==988 and set(paths0)==set(before["local_dependencies"]) and all({"source":sha(v[0]),"olean":sha(v[1])}==before["local_dependencies"][k] for k,v in paths0.items()),"PREFIX_CERTIFIED_BYTES")
    r.BASE=BASE;r.TREE=TREE
    r.PARENT=PARENT;r.PARENT_BLOB=sbmod.BLOB;r.PARENT_SOURCE_SHA=sbmod.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,stage7)
    plan7=json.loads((stage7/"dependency-closure-plan.json").read_text())
    rec7=json.loads((stage7/"dependency-recovery.json").read_text())
    need(len(paths)==989 and set(paths)==set(paths0)|{PARENT} and set(rec7["affected"])<={PARENT} and len(rec7["affected"])<=1,"STAGE7_SCOPE")
    need(external0==external and plan0["external_paths"]==plan7["external_paths"] and plan0["package_pins"]==plan7["package_pins"] and plan0["source_blobs"]=={k:v for k,v in plan7["source_blobs"].items() if k!=PARENT},"STAGE7_CLOSURE_IDENTITY")
    need(all({"source":sha(v[0]),"olean":sha(v[1])}==before["local_dependencies"][k] for k,v in paths0.items()) and {"source":sha(paths[PARENT][0]),"olean":sha(paths[PARENT][1])}=={"source":sbmod.SOURCE_SHA,"olean":ind.CUR_IMPORT_HASH},"STAGE7_CERTIFIED_BYTES")
    affected=sorted(set(rec0["affected"])|set(rec7["affected"]))
    missing=sorted(set(rec0["observed_missing"])|set(rec7["observed_missing"]))
    reuse=sorted(set(paths)-set(affected))
    need(len(affected)<=38,"BOUNDED_RECOVERY_SCOPE")
    combined={"exit_code":0,"seconds":rec0["seconds"]+rec7["seconds"],"reused_count":len(reuse),"observed_missing":missing,"affected":affected,"observed_built_modules":sorted(set(rec0["observed_built_modules"])|set(rec7["observed_built_modules"])),"unexpected_project_rebuilds":sorted(set(rec0["unexpected_project_rebuilds"])|set(rec7["unexpected_project_rebuilds"])),"changed_reusable_oleans":sorted(set(rec0["changed_reusable_oleans"])|set(rec7["changed_reusable_oleans"])),"remaining_missing":sorted(set(rec0["remaining_missing"])|set(rec7["remaining_missing"])),"source_stable":rec0["source_stable"] and rec7["source_stable"],"staged_recovery":True,"stage_affected_counts":rec0["stage_affected_counts"]+[len(rec7["affected"])],"per_stage_original_budget":32}
    need(combined["source_stable"] and combined["unexpected_project_rebuilds"]==combined["changed_reusable_oleans"]==combined["remaining_missing"]==[] and sum(combined["stage_affected_counts"])==len(affected),"STAGED_RECOVERY_STABILITY")
    save(out/"dependency-closure-plan.json",dict(plan7,missing=missing,affected=affected,reused=reuse,targets=[PARENT] if affected else [],reused_olean_hashes={k:sha(paths[k][1]) for k in reuse}))
    save(out/"dependency-recovery.json",combined)
    parser=(stage7/"ParseImports.lean").read_bytes()
    need(parser==(prefix/"ParseImports.lean").read_bytes()==r.PARSER.encode() and hashlib.sha256(parser).hexdigest()==ind.PARSER_HASH,"PARSER_STAGE_IDENTITY")
    with (out/"ParseImports.lean").open("xb") as f:f.write(parser)
    need((out/"ParseImports.lean").read_bytes()==parser,"PARSER_HANDOFF_BYTES")
    save(out/"parser-handoff.json",{"source":"dependency-stage7/ParseImports.lean","target":"ParseImports.lean","sha256":sha(out/"ParseImports.lean"),"stage_bytes_equal":True})
    print("QI_V643_STAGED_DEPENDENCY_RECOVERY",json.dumps(combined,sort_keys=True),flush=True)
    return paths,external

def evaluate_mcp(root,source,ds,dest,dr,client):
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    mp={};errors=[];coverage={};rows=[];printed={};printissues=[]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV643\w+)\s*$",txt)}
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
    print("QI_V643_DECLARATION_OBSERVATIONS",json.dumps(rows,sort_keys=True),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result)
    return result



def replay_prelean_r1(root,candidate,out,c):
    e=FAILED_R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    gc=c.api("git/commits/"+e["head"])
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["size_in_bytes"]==e["artifact_size"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["expired"] is False and w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARTIFACT")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v643-r1-sandbox.yml","R1_RUN")
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R1_TREE")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    j=jobs["jobs"][0];steps={s["name"]:s["conclusion"] for s in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["conclusion"]=="failure" and steps["Verify fixed input blobs and syntax of harness"]=="failure" and steps["Retain evidence including all failures"]=="success","R1_FAILURE_JOB")
    need(all(steps[k]=="skipped" for k in ("Install exact pinned Lean","Restore exact certified main project cache","Install exact actual Lean MCP launcher","Replay v6.42 independent and failure evidence, recover seven bounded stages and evaluate full non-strict pseudofunctor candidate")),"R1_NO_LEAN")
    save(out/"v643-r1-prelean-job.json",jobs)
    archive=out/"v643-r1-prelean-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R1_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(z.namelist()==["research-head.txt"] and z.testzip() is None and z.read("research-head.txt")== (e["head"]+"\n").encode(),"R1_ARCHIVE_SCOPE")
    req=c.Request(c.API+"/actions/jobs/"+str(e["job_id"])+"/logs",headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"KuuOS-v643-r1b-failure-replay"})
    try:
        with c.build_opener(c.NoRedirect()).open(req,timeout=45) as f:
            log=f.read(2*1024**2+1)
    except c.HTTPError as exc:
        need(exc.code in (301,302,303,307,308),"R1_LOG_REDIRECT")
        url=exc.headers["Location"];exc.close()
        u=c.urlsplit(url)
        need(u.scheme=="https" and u.hostname and not u.username and not u.password,"R1_LOG_URL")
        with c.urlopen(c.Request(url,headers={"User-Agent":"KuuOS-v643-r1b-failure-replay"}),timeout=90) as f:
            need(c.urlsplit(f.geturl()).scheme=="https","R1_LOG_HTTPS")
            log=f.read(2*1024**2+1)
    need(0<len(log)<=2*1024**2 and b"fatal: ambiguous argument 'b7e21d65c52d8a99c02c246e6817a2960f001c70^': unknown revision" in log and b"Process completed with exit code 1" in log,"R1_LOG_FAILURE")
    (out/"v643-r1-prelean-job.log").write_bytes(log)
    need(r.cmd(candidate,"git","rev-parse",e["head"]+":"+SOURCE)==BLOB and r.blob((candidate/SOURCE).read_bytes())==BLOB,"R1_UNCHANGED_SOURCE")
    rec={"artifact":e,"archive_bytes_verified":True,"zip_crc_verified":True,"stage":"before_lean","failure":"shallow_commit_parent_resolution","job_log_sha256":hashlib.sha256(log).hexdigest(),"source_unchanged":True,"direct_observed":0,"mcp_observed":0,"unobserved_declarations":DECL_COUNT,"original_failure_retained":True}
    save(out/"v643-r1-prelean-replay.json",rec)
    print("QI_V643_R1_PRELEAN_REPLAY",json.dumps(rec,sort_keys=True),flush=True)
    return rec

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
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==FAILED_R1["head"] and r.cmd(candidate,"git","rev-parse",FAILED_R1["head"]+"^{tree}")==FAILED_R1["tree"],"CANDIDATE_IDENTITY")
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+x for x in EXPECTED),"APPEND_ONLY_SCOPE")
    need(sorted(r.cmd(candidate,"git","diff","--name-status",FAILED_R1["head"],"HEAD").splitlines())==sorted("A\t"+x for x in R1B_NEW_FILES),"R1B_APPEND_ONLY")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failure_r1=replay_prelean_r1(root,candidate,out,c)
    pr,old,prior_inputs,prior,grand,older,oldest,failed_plan=replay_parent(root,candidate,out,c)
    paths,external=recover_dependencies(root,out,old,prior_inputs,prior,grand,older,oldest,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==989 and len(olddeps)==988 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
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
    ds=p.inventory(txt,643);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV643\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v643-R1B","version":"1"}})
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
    receipt={"status":"QI_V643_R1B_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":12,"parent_full_mcp_declarations_replayed":12,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"scope":"GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_PSEUDOFUNCTOR_CONSTRUCTION","global_and_intrinsic_local_strict_precomposition":"INHERITED_PROVED","localization_and_descent_naturality_squares":"INHERITED_PROVED","strict_factorization_equivalence":"INHERITED_PROVED","test_source_identity_and_composition_at_full_bicategory_level":"INHERITED_PROVED","non_strict_pseudofunctor_construction":"PROVED" if ok else "NOT_CERTIFIED","exact_comparison_projection_all_sites":"NOT_CLAIMED","arbitrary_weak_transformations_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_","v642_r1_","r1_")) or k in ("historical_f125_concrete_transport","independent_prelean_failure","v642_independent_initial_failure"):receipt[k]=v
    receipt["v643_r1_prelean_failure"]=failure_r1
    receipt["staged_recovery"]=json.loads((out/"dependency-recovery.json").read_text())
    receipt["parser_handoff"]=json.loads((out/"parser-handoff.json").read_text())
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
