#!/usr/bin/env python3
"""Qi v6.45 R1: exact fixed-endpoint strong-transformation descent candidate.
Replay certified v6.44 and its nested failures with unchanged prior harnesses.
Then switch only to the verified additive canonical tree and evaluate all
candidate declarations with direct Lean, Lake import, and actual Lean MCP.
No weak transition equivalence, bilimit, hyperdescent, or merge authority.
"""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE="fd5bfbd62ec4fe5055b8c4018c48c12bb2c74eae"
TREE="539f94e5119e0d42b1a89d32822f7ccbce0f7e1b"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictStrongTransformationDescentV6_45.lean"
BLOB="0ae15cbdb626afcdd9fb4bc8158f15dc793e0b8c"
NS="KUOS.Architecture.QiC60SharedEdgeV645."
FILES=[SOURCE,"scripts/qi_v645_r1_sandbox.py",".github/workflows/qi-v645-r1-sandbox.yml"]
PARENT={"run_id":47663708618,"job_id":146126809430,"artifact_id":15994249012,
    "artifact_digest":"936619d997ee2823e6a8f44c7a069f5ce041c35a45864525461a32044d80144a",
    "artifact_size":4175031631,"head":"e82c6e580e39e185a25b6f5d9e354db401cf9326",
    "tree":"eb003776fb351477dc655d72a0ffb02e14aa8bec"}
DIRECT="0676a5230200d4a9564c11d6f985185fbdb9a15cf41e5d863bfe3f27879ff866"
IMPORT="411e1553751602f23810d342ff71b98dffabb6a96f47836ff0de9c328dac90b5"
OLD_HEAD="27bc6d5d2668fd45207ab306eed4b0ae1d299519"
ADDITIONS={
 ".github/workflows/kuuos-minimal-core-v0-1-validation.yml",
 "ci/check_registry.d/minimal_core_v0_1.json","docs/KUUOS_MINIMAL_CORE_v0_1.md",
 "runtime/kuuos_minimal_core_v0_1.py","tests/test_kuuos_minimal_core_v0_1.py",
 "formal/KUOS/Architecture/QiC60SharedEdgeNonStrictPseudofunctorFactorizationV6_44.lean"}
SECOND="KUOS.Architecture.QiC60SharedEdgeStrongTransformationDescentV6_31"

def evaluate_mcp(root,source,ds,dest,dr,client,s):
    r,need,save=s.r,s.need,s.save
    names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    txt=(root/source).read_text()
    printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV645\w+)\s*$",txt)}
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
    print("QI_V645_DECLARATION_OBSERVATIONS",json.dumps(observations,sort_keys=True,ensure_ascii=False),flush=True)
    result={"axioms":mp,"full_diagnostic_axioms":printed,"full_diagnostic_axiom_issues":printissues,"errors":errors,"coverage":{"full":coverage},"passed":not errors and set(mp)==set(thms)}
    save(dest/"mcp.json",result);return result


def read_json(path):
    return json.loads(path.read_bytes())


def replay_parent(root, fresh, repeat, out, old, s, c):
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    job=p.check_run(c,PARENT,".github/workflows/qi-v644-r2-independent.yml",
        OLD_HEAD,"Compare exact archived Sandbox bytes and fresh independent Lean and MCP")
    save(out/"parent-independent-job.json",job)
    raw=(root/old.SOURCE).read_bytes()
    need(r.blob(raw)==old.BLOB and hashlib.sha256(raw).hexdigest()==old.SOURCE_SHA,
        "PARENT_SOURCE")
    ds=p.inventory(raw.decode(),644)
    names=[x["name"] for x in ds];thms=[x["name"] for x in ds if x["kind"]=="theorem"]
    need(len(names)==18 and len(thms)==14,"PARENT_INVENTORY")
    archive=out/"v644-independent-retained.zip"
    old.download_exact(c,archive,need,PARENT)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())) and
             z.read("research-head.txt").decode().strip()==PARENT["head"],"ARCHIVE_SCOPE")
        def rd(n):return json.loads(z.read("validation/"+n))
        def ir(n):return json.loads(z.read("independent/"+n))
        pr=ir("independent.json")
        repeated=read_json(repeat/"independent.json")
        keys=set(pr)-{"independent_run_id","independent_run_attempt"}
        need(set(pr)==set(repeated) and all(pr[k]==repeated[k] for k in keys),"PARENT_INDEPENDENT_REPLAY")
        need(pr["status"]=="QI_V644_R2_INDEPENDENT_LEAN_GREEN" and
             pr["validation_head"]==PARENT["head"] and pr["validation_tree"]==PARENT["tree"] and
             pr["independent_run_id"]==PARENT["run_id"] and pr["independent_run_attempt"]==1 and
             pr["source_blob"]==old.BLOB and pr["source_sha256"]==old.SOURCE_SHA and
             pr["fresh_independent_direct"] and pr["fresh_independent_lake_imports"] and
             pr["fresh_mcp_calls"]==15 and pr["direct_audit_count"]==pr["replayed_full_mcp_declaration_count"]==18 and
             pr["replayed_actual_mcp_audit_count"]==14 and pr["input_stable"] and
             pr["error_warning_sorryAx"]==[0,0,0] and pr["direct_olean_bytes_equal"] and
             pr["lake_import_olean_sha256_equal"] and pr["r1_failure_replayed"] and
             pr["parent_nested_failures_replayed"] and pr["merge_authority"] is False and
             pr["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS",
             "PARENT_INDEPENDENT_CERTIFICATION")
        need(pr["direct_olean_sha256"]==DIRECT and pr["lake_import_olean_sha256"]==IMPORT,
             "PARENT_OLEAN_HASHES")
        sb=rd("sandbox.json");fs=read_json(fresh/"sandbox.json")
        need(sb["status"]==fs["status"]=="QI_V644_R2_SANDBOX_GREEN" and
             sb["validation_head"]==fs["validation_head"]==OLD_HEAD and
             sb["direct"]["passed"] and sb["mcp"]["passed"] and sb["lake_import"]["passed"],
             "PARENT_SANDBOX_SCOPE")
        rows=pr["axioms"]
        need(set(rows)==set(names) and all(set(a)<={"Classical.choice","Quot.sound","propext"} for a in rows.values())
             and pr["mcp_axioms"]=={n:rows[n] for n in thms},"PARENT_STANDARD_AXIOMS")
        for rec in (sb,fs):
            need(rec["direct"]["axioms"]==rec["lake_import"]["axioms"]==rec["mcp"]["full_diagnostic_axioms"]==rows
                 and rec["mcp"]["axioms"]==pr["mcp_axioms"] and rec["input_stable"],"PARENT_AX_ROWS")
        need(z.read("validation/candidate-source.lean")==raw and
             z.read("validation/module/candidate.olean")== (fresh/"module/candidate.olean").read_bytes() and
             sha(fresh/"module/candidate.olean")==DIRECT,"PARENT_DIRECT_BYTES")
        ole=root/".lake/build/lib/lean"/(p.module(old.SOURCE).replace(".","/")+".olean")
        need(sha(ole)==IMPORT,"PARENT_IMPORT_BYTES")
        for n in ("module/direct.log","module/import-audit.log"):
            rawlog=z.read("validation/"+n)
            ax,issues=r.audit(rawlog.decode(),old.NS,names)
            need(ax==rows and not issues and not re.search(p.SEVERITY,rawlog.decode()),"PARENT_RAW_AUDIT:"+n)
        d=r.structured(rd("module/mcp-diagnostics-full.json"))
        need(d["success"] and not d["partial"] and not d["timed_out"] and not d["failed_dependencies"] and
             all(x["severity"] not in ("error","warning") for x in d["items"]),"PARENT_RAW_MCP")
        ax,issues=r.audit("\n".join(x["message"] for x in d["items"]),old.NS,names)
        need(ax==rows and not issues,"PARENT_MCP_ROWS")
        for i,n in enumerate(thms):
            ans=r.structured(rd(f"module/mcp-verify-{i:02d}.json"))
            need(ans.get("warnings")==[] and r.normalized(ans.get("axioms"))==rows[n],"PARENT_MCP_THEOREM:"+n)
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json")==
             read_json(fresh/"inputs-before.json")==read_json(fresh/"inputs-after-direct.json")==
             read_json(fresh/"inputs-after-mcp.json") and len(before["local_dependencies"])==990,
             "PARENT_STABLE_INPUTS")
        for n in ("v644-r1-replay.json","v644-r1-sandbox.json","v644-r1-inputs.json",
                  "v644-r1-declaration-observations.json","parent-independent.json","parent-independent-inputs.json"):
            need(rd(n)==read_json(fresh/n),"PARENT_NESTED_REPLAY:"+n)
        for n in ("v644-r1-direct.log","v644-r1-source.lean","v644-r1-mcp-diagnostics-full.json",
                  *(f"v644-r1-mcp-verify-{i:02d}.json" for i in range(14))):
            need(z.read("validation/"+n)==(fresh/n).read_bytes(),"PARENT_R1_BYTES:"+n)
        # Preserve one full nested archive instead of uploading duplicate multi-GB bytes.
        # The original remote archives remain unchanged; the scratch duplicate is
        # discarded only after both the nested member and the fresh bytes match.
        nested="v643-independent-retained.zip"
        h=hashlib.sha256();size=0
        with z.open("validation/"+nested) as stream:
            for chunk in iter(lambda:stream.read(1024**2),b""):
                size+=len(chunk);need(size<=old.E["artifact_size"],"NESTED_SIZE");h.update(chunk)
        duplicate=fresh/nested
        need(size==duplicate.stat().st_size==old.E["artifact_size"] and
             h.hexdigest()==sha(duplicate)==old.E["artifact_digest"],"NESTED_EXACT")
        save(out/"parent-archive-retention.json",{"retained":str(archive.relative_to(out.parent)),
             "parent_archive_sha256":PARENT["artifact_digest"],"nested_member":"validation/"+nested,
             "nested_sha256":old.E["artifact_digest"],"nested_size":size,
             "scratch_duplicate_only":str(duplicate.relative_to(out.parent)),
             "original_remote_archives_unchanged":True})
        duplicate.unlink()
        save(out/"parent-independent.json",pr)
        save(out/"parent-independent-inputs.json",before)
        save(out/"parent-independent-replay.json",{"artifact":PARENT,"archive_bytes_verified":True,
             "fresh_parent_replay":True,"direct_olean_bytes_equal":True,"import_olean_sha256_equal":True,
             "raw_mcp_theorems":14,"all_axioms":rows,"nested_failure_replay":True})
    return pr,before


def main():
    ap=argparse.ArgumentParser()
    for k in ("root","submission","candidate","history","fresh","repeat","out"):
        ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args()
    root,submission,candidate,history,fresh,repeat,out=(getattr(a,k).resolve() for k in
        ("root","submission","candidate","history","fresh","repeat","out"))
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(history/"scripts"));sys.path.insert(0,str(candidate/"scripts"));sys.path.insert(0,str(root))
    import qi_v644_r2_sandbox as old
    import qi_v643_r1b_sandbox as s
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    head=os.environ["GITHUB_SHA"]
    need(r.cmd(submission,"git","rev-parse","HEAD")==head and
         r.cmd(submission,"git","rev-parse","HEAD^")==BASE and
         r.cmd(submission,"git","rev-parse",BASE+"^{tree}")==TREE and
         sorted(r.cmd(submission,"git","diff","--name-status",BASE,head).splitlines())==
         sorted("A\t"+x for x in FILES),"SUBMISSION_SCOPE")
    need(r.cmd(root,"git","rev-parse","HEAD")==old.BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==old.TREE,
         "REPLAY_WORKSPACE_IDENTITY")
    pr,prior=replay_parent(root,fresh,repeat,out,old,s,c)
    # Advance only the runner-local source checkout; no repository mutation.
    subprocess.run(["git","fetch","--no-tags","--depth=2","origin",BASE],cwd=root,check=True)
    need(r.cmd(root,"git","rev-parse",BASE+"^{tree}")==TREE and
         set(r.cmd(root,"git","diff","--name-status",old.BASE,BASE).splitlines())==
         {"A\t"+n for n in ADDITIONS},"ADDITIVE_CANONICAL_SWITCH")
    parent_src=root/old.SOURCE;stat=parent_src.stat();saved=out/"v644-source-before-switch.lean"
    need(not saved.exists(),"PARENT_TEMP_OVERWRITE")
    parent_src.rename(saved)
    subprocess.run(["git","checkout","--detach",BASE],cwd=root,check=True)
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE and
         parent_src.read_bytes()==saved.read_bytes() and sha(parent_src)==old.SOURCE_SHA,"CURRENT_CANONICAL_SOURCE")
    os.utime(parent_src,ns=(stat.st_atime_ns,stat.st_mtime_ns))
    save(out/"canonical-switch.json",{"from":old.BASE,"to":BASE,"tree":TREE,
         "added_files":sorted(ADDITIONS),"existing_files_changed":0,"parent_source_sha256":sha(parent_src)})
    parent=p.module(old.SOURCE)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=parent;r.PARENT_BLOB=old.BLOB;r.PARENT_SOURCE_SHA=old.SOURCE_SHA;r.EXTRA_IMPORTS=[SECOND]
    paths,external=r.prepare_dependencies(root,out)
    plan=read_json(out/"dependency-closure-plan.json");rec=read_json(out/"dependency-recovery.json")
    expected=dict(prior["local_dependencies"]);expected[parent]={"source":old.SOURCE_SHA,"olean":IMPORT}
    need(len(paths)==991 and set(paths)==set(expected) and SECOND in paths and
         rec["affected"]==rec["unexpected_project_rebuilds"]==rec["changed_reusable_oleans"]==rec["remaining_missing"]==[],
         "PARENT_CLOSURE_REUSE")
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    extra=s.external_closure(root,out,prior["external_mathlib_closure"])
    rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+parent+"\n"+"".join("#print axioms "+old.NS+n+"\n" for n in rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log");audit,issues=r.audit(log,old.NS,list(rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and audit==rows and len(audit)==18,"PARENT_FRESH_AX")
    save(out/"parent-audit.json",{"axioms":audit,"seconds":dt})
    raw=(submission/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and len(txt.splitlines())==216,"CANDIDATE_BLOB")
    source_sha=hashlib.sha256(raw).hexdigest()
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[parent,SECOND],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",
         without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,645);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==16 and len(thms)==8 and
         names==re.findall(r"(?m)^#print axioms ([sS]electedV645\w+)\s*$",txt),"INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"SOURCE_OVERWRITE")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},
          "pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},
          "local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},
          "external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),
          "external_mathlib_closure":extra()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["local_dependencies"]==expected and
         all(before[k]==prior[k] for k in ("pins","external_oleans","external_imports","external_mathlib_closure")),
         "CERTIFIED_INPUT_BYTES")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v645-R1","version":"1"}})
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
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),
        "direct_olean_before_mcp":dh,"direct_olean_after_mcp":sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None,
        "import_olean_before_mcp":ih,"import_olean_after_mcp":sha(ole) if ole.is_file() else None}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"] and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable
    receipt={"status":"QI_V645_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,
        "validation_head":head,"source":SOURCE,"source_blob":BLOB,"source_sha256":source_sha,
        "source_line_count":216,"declaration_count":16,"theorem_count":8,"direct":dr,"lake_import":imp,"mcp":mr,
        "mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"input_stable":stable,"input_drift":delta,
        "direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,
        "parent_audit_count":len(audit),"parent_dependency_matches":len(expected),"local_dependency_count":len(paths),
        "parent_independent_evidence":PARENT,"parent_archive_bytes_verified":True,
        "parent_nested_failures_replayed":True,"scope":"GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_FIXED_ENDPOINT_STRONG_TRANSFORMATION_DESCENT",
        "strong_transformation_exists_unique":"PROVED" if ok else "NOT_CERTIFIED",
        "modification_descent":"NOT_CLAIMED","arbitrary_weak_transition_descent":"NOT_CLAIMED",
        "weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED",
        "historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
