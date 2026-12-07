#!/usr/bin/env python3
"""Qi v6.47 R1: intrinsic non-strict fixed-endpoint Hom-category equivalence.
Replay exact v6.46 R2 independent evidence with unchanged historical harnesses.
Advance runner-local checkout to the merged canonical base. Evaluate all
candidate declarations with direct Lean, strict Lake import, and actual MCP.
This is candidate evidence only; no independent v6.47 or merge authority.
"""
import hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE="dce57c3ac431a4d6b27ebcad2e156bc770198515"
TREE="66ad849656591a8b396ddf22c6d30a584d8ba5da"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictHomCategoryEquivalenceV6_47.lean"
BLOB="77663509744e4b9979e0bac24064ab3534ad5e3c"
NS="KUOS.Architecture.QiC60SharedEdgeV647."
PARENT_HEAD="391c58b0773b1750155895020400ab1b181649b9"
PARENT_TREE="146fad6a8792d01851143d6aaa68e6b942bc7e42"
PARENT_RUN=47755887487
PARENT_JOB=146419023876
PARENT_COMPACT={"artifact_id":16034107655,"artifact_size":1939058,"artifact_digest":"6991a08aaf08ec8be68eb1893494d5ceed3235f6f84080469306b5c5ea29725b"}
PARENT_FRESH={"artifact_id":16033937096,"artifact_size":1934874,"artifact_digest":"d3caa7d81c11b40072f6e830a97deb9b35456957fee3b2e5a3f631ae3ec9883e"}
PARENT_ANCESTOR_COMPACT={"artifact_id":16033966990,"artifact_size":940725,"artifact_digest":"6399ce7560d8623088a4729719e0b355043a223b9765dff7359e7b3150d1cfbd"}
PARENT_FULL={"artifact_id":16033733230,"artifact_size":4191239222,"artifact_digest":"e599d993abd4c2da71d4d662bf1ad7553a35339fd0296d9c98e86e004a151bd1"}
PARENT_R2={"artifact_id":16034465757,"artifact_size":4182177825,"artifact_digest":"2daca252cd7df09bc19ce6dde0ad00d6285519f91149cf19666964d8f0dbdf8d"}
PARENT_DIRECT="6b04dd10c70c0497b88142cc68af15696687c719427ba8bfa0624d2d857217ff"
PARENT_IMPORT="7ae5fc28b2de39e853cac702093303199d22d20b214c0dc87576b78dcbbbf78a"
PARENT_SOURCE_SHA="df45dc0d6461c3812663ad57c9e427dbdcdd11cb5d13b6930ac7ad6e474fa4f6"
EXTRA="Mathlib.CategoryTheory.Equivalence"
FILES={SOURCE,"scripts/qi_v647_r1_sandbox.py",".github/workflows/qi-v647-r1-sandbox.yml"}

def evaluate_mcp(root,source,ds,dest,dr,client,s):
    r,need,save=s.r,s.need,s.save
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV647\w+)\s*$",txt)}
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
    print("QI_V647_DECLARATION_OBSERVATIONS",json.dumps(observations,sort_keys=True,ensure_ascii=False),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result);return result

def read(path):
    return json.loads(path.read_bytes())

def git(root,*args):
    return subprocess.check_output(["git",*args],cwd=root,text=True).strip()

def main():
    root=Path("canonical").resolve()
    cur=Path("v647").resolve()
    proof=Path(os.environ["RUNNER_TEMP"])/"qi-v646-r1-independent-proof"
    fresh=Path(os.environ["RUNNER_TEMP"])/"qi-v646-r1-evidence/validation"
    out=Path(os.environ["RUNNER_TEMP"])/"qi-v647-r1-evidence"/"validation"
    out.mkdir(parents=True,exist_ok=False)
    for d in ("history/scripts","candidate/scripts","submission/scripts","v646/scripts","current646/scripts","canonical"):
        sys.path.insert(0,str(Path(d).resolve()))
    import qi_v646_r1_sandbox as v
    import qi_v646_r2_independent as ind
    import qi_v643_r1b_sandbox as s
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    head=os.environ["GITHUB_SHA"]
    need(git(cur,"rev-parse","HEAD")==head and git(cur,"rev-parse","HEAD^")==BASE and git(cur,"rev-parse",BASE+"^{tree}")==TREE,"V647_FIXED_HEAD")
    need(set(git(cur,"diff","--name-status",BASE,head).splitlines())=={"A\t"+x for x in FILES},"V647_APPEND_ONLY")
    need(git(root,"rev-parse","HEAD")==v.BASE and git(root,"rev-parse","HEAD^{tree}")==v.TREE,"V646_REPLAY_BASE")
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and len(txt.splitlines())==247,"V647_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[p.module(v.SOURCE),EXTRA],"V647_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,647);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==17 and len(thms)==5 and names==re.findall(r"(?m)^#print axioms ([sS]electedV647\w+)\s*$",txt),"V647_INVENTORY")
    save(out/"inventory.json",ds)
    (out/"candidate-source.lean").write_bytes(raw)
    run=c.api("actions/runs/"+str(PARENT_RUN))
    need(run["head_sha"]==PARENT_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v646-r2-independent.yml","PARENT_INDEPENDENT_RUN")
    jobs=c.api("actions/runs/"+str(PARENT_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1 and jobs["jobs"][0]["id"]==PARENT_JOB and jobs["jobs"][0]["head_sha"]==PARENT_HEAD and jobs["jobs"][0]["conclusion"]=="success","PARENT_INDEPENDENT_JOB")
    steps={x["name"]:x["conclusion"] for x in jobs["jobs"][0]["steps"]}
    need(all(steps.get(k)=="success" for k in ("Verify exact v6.46 R1 archived bytes and all raw Lean and MCP evidence","Verify archived v6.45 independent evidence and evaluate all v6.46 declarations","Compare exact v6.46 archived evidence and fresh independent Lean and MCP","Retain independent v6.46 proof including failures","Retain v6.46 evidence including failures","Retain compact independent proof including failures","Retain evidence including all failures","Retain exact R2 archive as separate bounded evidence")),"PARENT_INDEPENDENT_STEPS")
    save(out/"parent-independent-job.json",jobs)
    meta=[]
    for e in (PARENT_COMPACT,PARENT_FRESH,PARENT_ANCESTOR_COMPACT,PARENT_FULL,PARENT_R2):
        a=c.api("actions/artifacts/"+str(e["artifact_id"]));w=a["workflow_run"]
        need(a["id"]==e["artifact_id"] and a["size_in_bytes"]==e["artifact_size"] and a["digest"]=="sha256:"+e["artifact_digest"] and a["expired"] is False and w["id"]==PARENT_RUN and w["head_sha"]==PARENT_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"PARENT_ARTIFACT_SCOPE")
        meta.append(a)
    save(out/"parent-artifact-metadata.json",meta)
    archive=out/"v646-independent-compact.zip"
    fresharchive=out/"v646-independent-fresh.zip"
    ancestorarchive=out/"v645-independent-parent-compact.zip"
    for e,path in ((PARENT_COMPACT,archive),(PARENT_FRESH,fresharchive),(PARENT_ANCESTOR_COMPACT,ancestorarchive)):
        c.download_zip(e,path)
        need(path.stat().st_size==e["artifact_size"] and sha(path)==e["artifact_digest"],"PARENT_ARCHIVE_BYTES")
        with zipfile.ZipFile(path) as z:
            need(len(z.namelist())==len(set(z.namelist())) and z.testzip() is None,"PARENT_ARCHIVE_CRC")
    with zipfile.ZipFile(archive) as z:
        original=json.loads(z.read("independent.json"))
        replay=read(proof/"independent.json")
        keys=set(original)-{"independent_run_id","independent_run_attempt"}
        need(set(original)==set(replay) and all(original[k]==replay[k] for k in keys),"PARENT_FRESH_REPLAY")
        need(original["status"]=="QI_V646_R1_INDEPENDENT_LEAN_GREEN" and original["validation_head"]==PARENT_HEAD and original["validation_tree"]==PARENT_TREE and original["independent_run_id"]==PARENT_RUN and original["independent_run_attempt"]==1 and replay["independent_run_id"]==int(os.environ["GITHUB_RUN_ID"]),"PARENT_REPLAY_BINDING")
        need(original["source_blob"]==v.BLOB and original["source_sha256"]==PARENT_SOURCE_SHA and original["direct_olean_sha256"]==PARENT_DIRECT and original["lake_import_olean_sha256"]==PARENT_IMPORT,"PARENT_HASHES")
        need(original["direct_audit_count"]==original["replayed_full_mcp_declaration_count"]==15 and original["replayed_actual_mcp_audit_count"]==8 and original["parent_dependency_matches"]==992 and original["error_warning_sorryAx"]==[0,0,0] and original["input_stable"] and original["sandbox_archive_bytes_verified"] and original["sandbox_zip_crc_verified"] and original["parent_nested_failures_replayed"] and original["parent_v645_r1_r2_replayed"] and original["prior_independent_r1_failure"]["lean_not_executed"] and original["merge_authority"] is False and original["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","PARENT_EVIDENCE")
        need(z.read("r1-sandbox.zip")== (proof/"r1-sandbox.zip").read_bytes(),"PARENT_NESTED_SANDBOX_BYTES")
        for e in original["prior_independent_r1_failure"]["artifacts"]:
            need(z.read(e["filename"])==(proof/e["filename"]).read_bytes(),"PARENT_NESTED_FAILED_BYTES")
    with zipfile.ZipFile(fresharchive) as z:
        for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","canonical-switch.json","external-mathlib-closure.json","module/declaration-observations.json","parent-independent-original.json"):
            need(json.loads(z.read("validation/"+n))==read(fresh/n),"PARENT_FRESH_JSON:"+n)
        for n in ("candidate-source.lean","module/candidate.olean","v645-source-before-switch.lean","v645-independent-compact.zip"):
            need(z.read("validation/"+n)==(fresh/n).read_bytes(),"PARENT_FRESH_BYTES:"+n)
        for n in ("module/mcp-diagnostics-full.json",*(f"module/mcp-verify-{i:02d}.json" for i in range(8))):
            need(ind.structured(z.read("validation/"+n))==ind.structured((fresh/n).read_bytes()),"PARENT_RAW_MCP:"+n)
    with zipfile.ZipFile(ancestorarchive) as z:
        original645=json.loads(z.read("independent.json"))
        replay645=read(Path(os.environ["RUNNER_TEMP"])/"qi-v645-r3-independent-proof"/"independent.json")
        keys=set(original645)-{"independent_run_id","independent_run_attempt"}
        need(set(original645)==set(replay645) and all(original645[k]==replay645[k] for k in keys),"PARENT_ANCESTOR_COMPACT_REPLAY")
    save(out/"parent-independent-original.json",original)
    save(out/"parent-independent-replay.json",replay)
    prior=read(fresh/"inputs-before.json")
    need(len(prior["local_dependencies"])==992 and prior==read(fresh/"inputs-after-direct.json")==read(fresh/"inputs-after-mcp.json"),"PARENT_INPUTS")
    parent_src=root/v.SOURCE
    parent_ole=root/".lake/build/lib/lean"/(p.module(v.SOURCE).replace(".","/")+".olean")
    need(r.blob(parent_src.read_bytes())==v.BLOB and sha(parent_src)==PARENT_SOURCE_SHA and sha(parent_ole)==PARENT_IMPORT,"PARENT_FRESH_BYTES")
    subprocess.run(["git","fetch","--no-tags","--depth=2","origin",BASE],cwd=root,check=True)
    need(git(root,"rev-parse",BASE+"^{tree}")==TREE and git(root,"rev-parse",BASE+"^1")==v.BASE and git(root,"rev-parse",BASE+"^2")=="e7779b44766e89fbf451133e2c4df454e52fd199" and git(root,"diff","--name-status",v.BASE,BASE)=="A\t"+v.SOURCE,"V647_CANONICAL_SWITCH")
    stat=parent_src.stat()
    saved=out/"v646-source-before-switch.lean";need(not saved.exists(),"NO_OVERWRITE")
    parent_src.rename(saved)
    subprocess.run(["git","checkout","--detach",BASE],cwd=root,check=True)
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and parent_src.read_bytes()==saved.read_bytes() and sha(parent_ole)==PARENT_IMPORT,"NEW_CANONICAL_SOURCE")
    os.utime(parent_src,ns=(stat.st_atime_ns,stat.st_mtime_ns))
    save(out/"canonical-switch.json",{"from":v.BASE,"to":BASE,"tree":TREE,"added_files":[v.SOURCE],"existing_files_changed":0,"parent_source_sha256":sha(parent_src)})
    r.BASE=BASE;r.TREE=TREE;r.PARENT=p.module(v.SOURCE);r.PARENT_BLOB=v.BLOB;r.PARENT_SOURCE_SHA=PARENT_SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    plan=read(out/"dependency-closure-plan.json");rec=read(out/"dependency-recovery.json")
    expected=dict(prior["local_dependencies"]);expected[r.PARENT]={"source":PARENT_SOURCE_SHA,"olean":PARENT_IMPORT}
    need(len(paths)==len(expected)==993 and set(paths)==set(expected) and rec["affected"]==rec["unexpected_project_rebuilds"]==rec["changed_reusable_oleans"]==rec["remaining_missing"]==[],"PARENT_CLOSURE")
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    extclosure=s.external_closure(root,out,prior["external_mathlib_closure"])
    pa=out/"parent-audit.lean";rows=original["axioms"]
    pa.write_text("import "+r.PARENT+"\n"+"".join("#print axioms "+v.NS+n+"\n" for n in rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log");audit,issues=r.audit(log,v.NS,list(rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and audit==rows and len(audit)==15,"PARENT_FRESH_AXIOMS")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v647-R1","version":"1"}})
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
    receipt={"status":"QI_V647_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":head,"validation_tree":git(cur,"rev-parse","HEAD^{tree}"),"source":SOURCE,"source_blob":BLOB,"source_sha256":hashlib.sha256(raw).hexdigest(),"source_line_count":247,"declaration_count":17,"theorem_count":5,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(audit),"parent_dependency_matches":len(expected),"parent_independent_run":PARENT_RUN,"parent_compact_actual_bytes_and_crc":True,"parent_fresh_archive_actual_bytes_and_crc":True,"parent_ancestor_compact_actual_bytes_and_crc":True,"parent_v646_independent_r1_failure_replayed":True,"parent_original_full_and_r2_metadata_verified":True,"parent_original_full_archive_freshly_downloaded":False,"parent_sandbox_and_r1_r2_archives_replayed":True,"parent_nested_failures_replayed":True,"scope":"GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_FIXED_GLOBAL_ENDPOINT_HOM_CATEGORY_EQUIVALENCE","modification_exists_unique":"INHERITED_PROVED","identity_and_vertical_composition":"PROVED" if ok else "NOT_CERTIFIED","intrinsic_local_hom_category":"PROVED" if ok else "NOT_CERTIFIED","fully_faithful_localization":"PROVED" if ok else "NOT_CERTIFIED","object_surjectivity":"PROVED" if ok else "NOT_CERTIFIED","hom_category_equivalence":"PROVED" if ok else "NOT_CERTIFIED","arbitrary_weak_transition_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
