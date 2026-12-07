#!/usr/bin/env python3
"""Qi v6.46 R1: exact non-strict modification descent candidate.
Replay the unchanged v6.45 independent harness on its pinned historical
inputs first. Compare against the original independent compact archive.
Advance only the runner-local checkout to the actual merged canonical
base. Fresh full-source direct Lean, actual MCP and strict Lake import.
No independent CI, merge authority, weak transitions or hyperdescent claim.
"""
import hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE="a7447977fd2c19797d43197bffc04ffdffe40566"
TREE="15bba2481cb7a47d03bd205787bd6d15f11de637"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictModificationDescentV6_46.lean"
BLOB="9f87a5b36453f0349bdd91c5f742cd6361f7fba2"
NS="KUOS.Architecture.QiC60SharedEdgeV646."
PARENT_HEAD="7f38f499fb68704835c37902f94b29c6d82e630c"
PARENT_TREE="bdc35fd45bd691b07974158074f76c7e99668c00"
PARENT_RUN=47723001245
PARENT_JOB=146314738180
PARENT_COMPACT={"artifact_id":16019866993,"artifact_size":940726,"artifact_digest":"5778a6ee810b932501e320a76220acd4ffee03d4fd213a427cea67fb50ca6a71"}
PARENT_FULL={"artifact_id":16019902037,"artifact_size":4191236863,"artifact_digest":"a2f158ccf16a57e0260a585f69f8656a1a315b28da2a18382e79c73d4bcc1e0f"}
PARENT_R2={"artifact_id":16019544663,"artifact_size":4182177825,"artifact_digest":"577bfa7121b850b0d2a1c2447565c8f7491ed55c184cfdee52e310e22e7e30a0"}
PARENT_DIRECT="16bf8ad8457e7d89dc5e0ef877249d40a4058409a0a496a495a9e3092481debb"
PARENT_IMPORT="f519e740d65d74632cbb9b14a0ec8cf63bd71ca89ccb1d4485af72aba53442d5"
PARENT_SOURCE_SHA="df73906a16f5d84560f003be206fa30e7ea7ebc8906ed396127d97fa82bdba94"
EXTRA="Mathlib.CategoryTheory.Bicategory.Modification.Pseudo"
FILES={SOURCE,"scripts/qi_v646_r1_sandbox.py",".github/workflows/qi-v646-r1-sandbox.yml"}

def evaluate_mcp(root,source,ds,dest,dr,client,s):
    r,need,save=s.r,s.need,s.save
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV646\w+)\s*$",txt)}
    coverage={};errors=[];printed={};printissues=[];items=[];mp={};raw_thms={}
    try:
        res=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":source,"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":1050}})
        save(dest/"mcp-diagnostics-full.json",res)
        d=r.structured(res);coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        items=d["items"];printed,printissues=r.audit("\n".join(x["message"] for x in items),NS,names)
        need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_FULL_SOURCE_INCOMPLETE")
        need(all(any(n in x["message"] and x["line"]==printlines[n] for x in items) for n in names),"MCP_DECLARATIONS_UNOBSERVED")
        need(printed==dr["axioms"] and printissues==dr["issues"],"MCP_DIRECT_AXIOM_MISMATCH")
        need(d["success"] is True and dr["passed"] and all(x["severity"] not in ("error","warning") for x in items),"MCP_FULL_SOURCE_FAILURE")
    except Exception as exc:
        errors.append(["full_diagnostics",str(exc)])
    # Do not suppress individual observations merely because an earlier
    # declaration failed. Retain all returned raw responses.
    for i,n in enumerate(thms):
        try:
            ans=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":source,"theorem_name":NS+n,"scan_source":False}})
            save(dest/f"mcp-verify-{i:02d}.json",ans)
            d=r.structured(ans);ax=r.normalized(d.get("axioms"))
            raw_thms[n]={"axioms":ax,"warnings":d.get("warnings")}
            need(n in dr["axioms"] and d.get("warnings")==[] and ax==dr["axioms"][n],"MCP_THEOREM_AXIOMS")
            mp[n]=ax
        except Exception as exc:
            errors.append([n,str(exc)])
    observations=[]
    for i,decl in enumerate(ds):
        n=decl["name"];end=ds[i+1]["line"]-1 if i+1<len(ds) else min(printlines.values())-1
        seen=any(n in x["message"] and x["line"]==printlines[n] for x in items)
        related=[x for x in items if decl["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        observations.append(dict(decl,end_line=end,print_line=printlines[n],print_observed=seen,
            direct="standard_axioms_observed" if n in dr["axioms"] else "blocked_or_unobserved",
            mcp="standard_axioms_observed" if n in printed and not related else ("diagnostic_observed" if related else ("blocked_observed" if seen else "unobserved")),
            local_diagnostics=related,individual_theorem=raw_thms.get(n)))
    save(dest/"declaration-observations.json",observations)
    print("QI_V646_DECLARATION_OBSERVATIONS",json.dumps(observations,sort_keys=True,ensure_ascii=False),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result);return result

def read(path):
    return json.loads(path.read_bytes())

def git(root,*args):
    return subprocess.check_output(["git",*args],cwd=root,text=True).strip()

def main():
    root=Path("canonical").resolve()
    cur=Path("v646").resolve()
    proof=Path(os.environ["RUNNER_TEMP"])/"qi-v645-r3-independent-proof"
    fresh=Path(os.environ["RUNNER_TEMP"])/"qi-v645-r3-evidence/v645"
    out=Path(os.environ["RUNNER_TEMP"])/"qi-v646-r1-evidence"/"validation"
    out.mkdir(parents=True,exist_ok=False)
    for d in ("history/scripts","candidate/scripts","submission/scripts","canonical"):
        sys.path.insert(0,str(Path(d).resolve()))
    import qi_v645_r3_sandbox as v
    import qi_v643_r1b_sandbox as s
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    head=os.environ["GITHUB_SHA"]
    need(git(cur,"rev-parse","HEAD")==head and git(cur,"rev-parse","HEAD^")==BASE and git(cur,"rev-parse",BASE+"^{tree}")==TREE,"V646_FIXED_HEAD")
    need(set(git(cur,"diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in FILES},"V646_APPEND_ONLY")
    need(git(root,"rev-parse","HEAD")==v.BASE and git(root,"rev-parse","HEAD^{tree}")==v.TREE,"V645_REPLAY_BASE")
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and len(txt.splitlines())==156,"V646_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[p.module(v.SOURCE),EXTRA],"V646_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,646);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==15 and len(thms)==8 and names==re.findall(r"(?m)^#print axioms ([sS]electedV646\w+)\s*$",txt),"V646_INVENTORY")
    save(out/"inventory.json",ds)
    (out/"candidate-source.lean").write_bytes(raw)
    run=c.api("actions/runs/"+str(PARENT_RUN))
    need(run["head_sha"]==PARENT_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v645-r3-independent.yml","PARENT_INDEPENDENT_RUN")
    jobs=c.api("actions/runs/"+str(PARENT_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1 and jobs["jobs"][0]["id"]==PARENT_JOB and jobs["jobs"][0]["head_sha"]==PARENT_HEAD and jobs["jobs"][0]["conclusion"]=="success","PARENT_INDEPENDENT_JOB")
    save(out/"parent-independent-job.json",jobs)
    meta=[]
    for e in (PARENT_COMPACT,PARENT_FULL,PARENT_R2):
        a=c.api("actions/artifacts/"+str(e["artifact_id"]));w=a["workflow_run"]
        need(a["id"]==e["artifact_id"] and a["size_in_bytes"]==e["artifact_size"] and a["digest"]=="sha256:"+e["artifact_digest"] and a["expired"] is False and w["id"]==PARENT_RUN and w["head_sha"]==PARENT_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"PARENT_ARTIFACT_SCOPE")
        meta.append(a)
    save(out/"parent-artifact-metadata.json",meta)
    archive=out/"v645-independent-compact.zip"
    c.download_zip(PARENT_COMPACT,archive)
    with zipfile.ZipFile(archive) as z:
        members=z.namelist()
        need(len(members)==len(set(members)) and len(members)==36 and z.testzip() is None,"PARENT_COMPACT_CRC")
        original=json.loads(z.read("independent.json"))
        replay=read(proof/"independent.json")
        keys=set(original)-{"independent_run_id","independent_run_attempt"}
        need(set(original)==set(replay) and all(original[k]==replay[k] for k in keys),"PARENT_FRESH_REPLAY")
        need(original["status"]=="QI_V645_R3_INDEPENDENT_LEAN_GREEN" and original["validation_head"]==PARENT_HEAD and original["validation_tree"]==PARENT_TREE and original["independent_run_id"]==PARENT_RUN and original["independent_run_attempt"]==1 and replay["independent_run_id"]==int(os.environ["GITHUB_RUN_ID"]),"PARENT_REPLAY_BINDING")
        need(original["source_blob"]==v.BLOB and original["source_sha256"]==PARENT_SOURCE_SHA and original["direct_olean_sha256"]==PARENT_DIRECT and original["lake_import_olean_sha256"]==PARENT_IMPORT,"PARENT_HASHES")
        need(original["direct_audit_count"]==original["replayed_full_mcp_declaration_count"]==16 and original["replayed_actual_mcp_audit_count"]==8 and original["parent_dependency_matches"]==991 and original["error_warning_sorryAx"]==[0,0,0] and original["input_stable"] and original["r1_failure_replayed"] and original["r2_failure_replayed"] and original["parent_nested_failures_replayed"] and original["archive_bytes_verified"] and original["zip_crc_verified"] and original["merge_authority"] is False and original["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","PARENT_EVIDENCE")
        archived=[n for n in members if n.startswith("archived/") and not n.endswith("/")]
        local=sorted(str(x.relative_to(proof)) for x in (proof/"archived").rglob("*") if x.is_file())
        need(sorted(archived)==local and all(z.read(n)==(proof/n).read_bytes() for n in archived),"PARENT_ARCHIVED_RAW_BYTES")
        need(z.read("archived/candidate-source.lean")==(root/v.SOURCE).read_bytes() and hashlib.sha256(z.read("archived/module/candidate.olean")).hexdigest()==PARENT_DIRECT,"PARENT_RAW_SOURCE_OLEAN")
    save(out/"parent-independent-original.json",original)
    save(out/"parent-independent-replay.json",replay)
    prior=read(fresh/"inputs-before.json")
    need(len(prior["local_dependencies"])==991 and prior==read(fresh/"inputs-after-direct.json")==read(fresh/"inputs-after-mcp.json"),"PARENT_INPUTS")
    parent_src=root/v.SOURCE
    parent_ole=root/".lake/build/lib/lean"/(p.module(v.SOURCE).replace(".","/")+".olean")
    need(r.blob(parent_src.read_bytes())==v.BLOB and sha(parent_src)==PARENT_SOURCE_SHA and sha(parent_ole)==PARENT_IMPORT,"PARENT_FRESH_BYTES")
    subprocess.run(["git","fetch","--no-tags","--depth=2","origin",BASE],cwd=root,check=True)
    need(git(root,"rev-parse",BASE+"^{tree}")==TREE and git(root,"rev-parse",BASE+"^1")==v.BASE and git(root,"rev-parse",BASE+"^2")=="084535649bfaf803ad39ea954355af40c152ef67" and git(root,"diff","--name-status",v.BASE,BASE)=="A\t"+v.SOURCE,"V646_CANONICAL_SWITCH")
    stat=parent_src.stat()
    saved=out/"v645-source-before-switch.lean";need(not saved.exists(),"NO_OVERWRITE")
    parent_src.rename(saved)
    subprocess.run(["git","checkout","--detach",BASE],cwd=root,check=True)
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and parent_src.read_bytes()==saved.read_bytes() and sha(parent_ole)==PARENT_IMPORT,"NEW_CANONICAL_SOURCE")
    os.utime(parent_src,ns=(stat.st_atime_ns,stat.st_mtime_ns))
    save(out/"canonical-switch.json",{"from":v.BASE,"to":BASE,"tree":TREE,"added_files":[v.SOURCE],"existing_files_changed":0,"parent_source_sha256":sha(parent_src)})
    r.BASE=BASE;r.TREE=TREE;r.PARENT=p.module(v.SOURCE);r.PARENT_BLOB=v.BLOB;r.PARENT_SOURCE_SHA=PARENT_SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    plan=read(out/"dependency-closure-plan.json");rec=read(out/"dependency-recovery.json")
    expected=dict(prior["local_dependencies"]);expected[r.PARENT]={"source":PARENT_SOURCE_SHA,"olean":PARENT_IMPORT}
    need(len(paths)==len(expected)==992 and set(paths)==set(expected) and rec["affected"]==rec["unexpected_project_rebuilds"]==rec["changed_reusable_oleans"]==rec["remaining_missing"]==[],"PARENT_CLOSURE")
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    extclosure=s.external_closure(root,out,prior["external_mathlib_closure"])
    pa=out/"parent-audit.lean";rows=original["axioms"]
    pa.write_text("import "+r.PARENT+"\n"+"".join("#print axioms "+v.NS+n+"\n" for n in rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log");audit,issues=r.audit(log,v.NS,list(rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and audit==rows and len(audit)==16,"PARENT_FRESH_AXIOMS")
    save(out/"parent-audit.json",{"axioms":audit,"seconds":dt})
    target=root/SOURCE;need(not target.exists(),"CANDIDATE_SOURCE_OVERWRITE")
    with target.open("xb") as f:f.write(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(a),"olean":sha(b)} for k,(a,b) in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":extclosure()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["local_dependencies"]==expected and before["pins"]==prior["pins"] and before["external_mathlib_closure"]==prior["external_mathlib_closure"] and all(before["external_oleans"].get(k)==v for k,v in prior["external_oleans"].items()) and set(before["external_imports"])-set(prior["external_imports"])<={EXTRA},"INHERITED_INPUT_BYTES")
    p.NS=NS;dest=out/"module";ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    def optional_sha(path):
        return sha(path) if path.is_file() else None
    dh=optional_sha(dest/"candidate.olean");ih=optional_sha(ole)
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=1150)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v646-R1","version":"1"}})
        save(out/"mcp-initialize.json",init);need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=evaluate_mcp(root,SOURCE,ds,dest,dr,client,s)
    except Exception as exc:errors.append(str(exc))
    finally:
        if client is not None:
            try:client.close()
            except Exception as exc:errors.append(str(exc))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":optional_sha(dest/"candidate.olean"),"import_olean_before_mcp":ih,"import_olean_after_mcp":optional_sha(ole)}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and dh==delta["direct_olean_after_mcp"] and ih==delta["import_olean_after_mcp"]
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable
    receipt={"status":"QI_V646_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":head,"validation_tree":git(cur,"rev-parse","HEAD^{tree}"),"source":SOURCE,"source_blob":BLOB,"source_sha256":hashlib.sha256(raw).hexdigest(),"source_line_count":156,"declaration_count":15,"theorem_count":8,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(audit),"parent_dependency_matches":len(expected),"parent_independent_run":PARENT_RUN,"parent_compact_actual_bytes_and_crc":True,"parent_original_full_and_r2_metadata_verified":True,"parent_original_full_archive_freshly_downloaded":False,"parent_sandbox_and_r1_r2_archives_replayed":True,"parent_nested_failures_replayed":True,"scope":"GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_FIXED_ENDPOINT_MODIFICATION_DESCENT","modification_exists_unique":"PROVED" if ok else "NOT_CERTIFIED","identity_and_vertical_composition":"PROVED" if ok else "NOT_CERTIFIED","hom_category_equivalence":"NOT_CLAIMED","arbitrary_weak_transition_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
