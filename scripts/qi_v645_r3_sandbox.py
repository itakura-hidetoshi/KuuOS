#!/usr/bin/env python3
"""Qi v6.45 R3: repair the R2 missing tempfile import; replay R1 and R2 failure evidence.
Replay certified v6.44 and its nested failures with unchanged prior harnesses.
Then switch only to the verified additive canonical tree and evaluate all
candidate declarations with direct Lean, Lake import, and actual Lean MCP.
No weak transition equivalence, bilimit, hyperdescent, or merge authority.
"""
import argparse, hashlib, json, os, re, subprocess, sys, tempfile, time, zipfile
from pathlib import Path

BASE="fd5bfbd62ec4fe5055b8c4018c48c12bb2c74eae"
TREE="539f94e5119e0d42b1a89d32822f7ccbce0f7e1b"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeNonStrictStrongTransformationDescentV6_45.lean"
BLOB="b7d6aabfc3399063fbd91956243e2d9a9b49f608"
NS="KUOS.Architecture.QiC60SharedEdgeV645."
FILES=[SOURCE,"scripts/qi_v645_r3_sandbox.py",".github/workflows/qi-v645-r3-sandbox.yml"]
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



R1={"run_id":47702749918,"job_id":146250291847,"artifact_id":16010667512,
    "artifact_digest":"c6e355b394b45242d2d5e0748ec3bc809c757dee2c0a1ac7416b898bd55da479",
    "artifact_size":4182835999,"head":"b3b7fc824005931313ebae45c89cb858bb132441",
    "tree":"6c1e56298e3f2349562cf0554c31983253ef8f0f"}
R1_BLOB="0ae15cbdb626afcdd9fb4bc8158f15dc793e0b8c"
R1_SHA="558bb7723069688f3af0009601567e91c7ba77b50ff66ac6d72c09a2bcfaa69d"
DOC_OLD="/-- Actual non-strict comparator homs are preserved by the strict coordinate projection. -/"
DOC_NEW="/- Actual non-strict comparator homs are preserved by the strict coordinate projection. -/"


def replay_v645_r1(submission,out,old,s,c):
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    art=c.api("actions/artifacts/"+str(R1["artifact_id"]))
    run=c.api("actions/runs/"+str(R1["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==R1["artifact_id"] and art["size_in_bytes"]==R1["artifact_size"] and
        art["digest"]=="sha256:"+R1["artifact_digest"] and art["expired"] is False and
        w["id"]==R1["run_id"] and w["head_sha"]==R1["head"] and
        w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"V645_R1_ARTIFACT")
    need(run["head_sha"]==R1["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and
        run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v645-r1-sandbox.yml",
        "V645_R1_RUN")
    gc=c.api("git/commits/"+R1["head"])
    need(gc["sha"]==R1["head"] and gc["tree"]["sha"]==R1["tree"] and
        [x["sha"] for x in gc["parents"]]==[BASE],"V645_R1_TREE")
    jobs=c.api("actions/runs/"+str(R1["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"V645_R1_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==R1["job_id"] and j["head_sha"]==R1["head"] and j["conclusion"]=="failure" and
        all(steps[n]=="success" for n in ("Verify v6.45 exact candidate and unchanged parent harnesses",
          "Replay v6.44 R1 failures and v6.43 independent evidence, recover eight bounded stages and evaluate repaired factorization",
          "Compare exact archived Sandbox bytes and fresh independent Lean and MCP","Retain evidence including all failures")) and
        steps["Replay fixed v6.44 independent archive and evaluate v6.45 all declarations"]=="failure",
        "V645_R1_JOB_SCOPE")
    save(out/"v645-r1-job.json",jobs)
    subprocess.run(["git","fetch","--no-tags","--depth=2","origin",R1["head"]],cwd=submission,check=True)
    need(r.cmd(submission,"git","rev-parse",R1["head"]+"^{tree}")==R1["tree"] and
        r.cmd(submission,"git","rev-parse",R1["head"]+"^")==BASE,"V645_R1_LOCAL_GIT")
    raw=subprocess.check_output(["git","show",R1["head"]+":"+SOURCE],cwd=submission)
    current=(submission/SOURCE).read_bytes()
    need(r.blob(raw)==R1_BLOB and hashlib.sha256(raw).hexdigest()==R1_SHA and
        raw.count(DOC_OLD.encode())==1 and raw.replace(DOC_OLD.encode(),DOC_NEW.encode(),1)==current and
        len(raw)==len(current)+1 and r.blob(current)==BLOB,"V645_R1_EXACT_ONE_CHAR_REPAIR")
    ds=p.inventory(raw.decode(),645);names=[x["name"] for x in ds];thms=[x["name"] for x in ds if x["kind"]=="theorem"]
    need(len(names)==16 and len(thms)==8 and p.inventory(current.decode(),645)==ds,"V645_R1_INVENTORY")
    with tempfile.TemporaryDirectory(prefix="qi-v645-r1-replay-",dir=out.parent.parent) as td:
        archive=Path(td)/"r1.zip"
        old.download_exact(c,archive,need,R1)
        with zipfile.ZipFile(archive) as z:
            need(len(z.namelist())==len(set(z.namelist())) and
                z.read("research-head.txt").decode().strip()==R1["head"],"V645_R1_ARCHIVE_SCOPE")
            def rd(n):return json.loads(z.read("v645/"+n))
            q=rd("sandbox.json");d0=rd("module/direct.json");m0=rd("module/mcp.json")
            need(q["status"]=="HOLD" and q["canonical_head"]==BASE and q["canonical_tree"]==TREE and
                q["validation_head"]==R1["head"] and q["source_blob"]==R1_BLOB and q["source_sha256"]==R1_SHA and
                q["source_line_count"]==216 and q["declaration_count"]==q["direct_axiom_count"]==16 and
                q["theorem_count"]==q["mcp_theorem_count"]==8 and q["direct"]==d0 and q["mcp"]==m0 and
                q["parent_audit_count"]==18 and q["local_dependency_count"]==q["parent_dependency_matches"]==991 and
                q["parent_independent_evidence"]==PARENT and q["parent_archive_bytes_verified"] and
                q["parent_nested_failures_replayed"] and q["input_stable"] and not q["mcp_errors"] and
                q["independent_ci"] is False and q["merge_authority"] is False and
                q["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"} and
                d0["exit_code"]==1 and d0["passed"] is False and d0["olean_sha256"] is None and
                d0["issues"]==d0["missing"]==[],"V645_R1_RECEIPT")
            need(z.read("v645/candidate-source.lean")==raw and rd("inventory.json")==ds,
                "V645_R1_ARCHIVE_SOURCE")
            direct=z.read("v645/module/direct.log").decode()
            rows,issues=r.audit(direct,NS,names)
            need(set(rows)==set(names) and all(set(a)<={"Classical.choice","Quot.sound","propext"} for a in rows.values()) and
                rows==d0["axioms"]==m0["full_diagnostic_axioms"] and not issues and
                m0["full_diagnostic_axiom_issues"]==[] and m0["axioms"]=={n:rows[n] for n in thms},
                "V645_R1_RAW_AXIOMS")
            diags=[l for l in direct.splitlines() if re.search(r"\.lean:\d+:\d+: (?:error|warning):",l)]
            need(len(diags)==1 and ":25:91: error: unexpected token 'set_option'; expected 'lemma'" in diags[0],
                "V645_R1_SINGLE_SYNTAX_ERROR")
            full=rd("module/mcp-diagnostics-full.json");d=r.structured(full)
            need(d["success"] is False and d["partial"] is False and d["timed_out"] is False and
                d["failed_dependencies"]==[] and m0["coverage"]["full"]=={k:d[k] for k in
                 ("success","partial","timed_out","failed_dependencies")} and
                m0["errors"]==[["full_diagnostics","MCP_FULL_SOURCE_FAILURE"]],"V645_R1_FULL_MCP")
            errors=[x for x in d["items"] if x["severity"] in ("error","warning")]
            need(len(errors)==1 and errors[0]["severity"]=="error" and errors[0]["line"] in (25,26) and
                "unexpected token" in errors[0]["message"] and "set_option" in errors[0]["message"],
                "V645_R1_MCP_SYNTAX_ERROR")
            ax,issues=r.audit("\n".join(x["message"] for x in d["items"]),NS,names)
            need(ax==rows and not issues,"V645_R1_FULL_MCP_ROWS")
            observations=rd("module/declaration-observations.json")
            need([x["name"] for x in observations]==names and all(x["print_observed"] and
                x["direct"]==x["mcp"]=="standard_axioms_observed" and not x["local_diagnostics"] for x in observations),
                "V645_R1_COMPLETE_OBSERVATIONS")
            for i,n in enumerate(thms):
                ans=rd(f"module/mcp-verify-{i:02d}.json");v=r.structured(ans)
                need(v.get("warnings")==[] and r.normalized(v.get("axioms"))==rows[n],
                    "V645_R1_MCP_THEOREM:"+n)
                save(out/f"v645-r1-mcp-verify-{i:02d}.json",ans)
            before=rd("inputs-before.json")
            need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and
                before["sources"]=={SOURCE:R1_SHA} and len(before["local_dependencies"])==991,
                "V645_R1_STABLE_INPUTS")
            for n in ("parent-independent.json","parent-independent-inputs.json","parent-independent-replay.json"):
                need(rd(n)==read_json(out/n),"V645_R1_PARENT_REPLAY:"+n)
            # Retain the exact R1 archive; the duplicate current parent archive
            # may be removed only after proving that its bytes occur inside R1.
            parent_copy=out/"v644-independent-retained.zip"
            digest=hashlib.sha256();size=0
            with z.open("v645/v644-independent-retained.zip") as stream:
                for chunk in iter(lambda:stream.read(1024**2),b""):
                    size+=len(chunk);need(size<=PARENT["artifact_size"],"V645_R1_NESTED_SIZE")
                    digest.update(chunk)
            need(size==parent_copy.stat().st_size==PARENT["artifact_size"] and
                digest.hexdigest()==sha(parent_copy)==PARENT["artifact_digest"],"V645_R1_NESTED_PARENT_BYTES")
            save(out/"v645-r1-receipt.json",q);save(out/"v645-r1-inputs.json",before)
            save(out/"v645-r1-mcp-diagnostics-full.json",full)
            save(out/"v645-r1-declaration-observations.json",observations)
            (out/"v645-r1-direct.log").write_text(direct);(out/"v645-r1-source.lean").write_bytes(raw)
            replay={"artifact":R1,"archive_bytes_verified":True,"exact_one_character_comment_repair":True,
                "declared":16,"direct_standard_axioms":rows,"full_mcp_observed":16,
                "individual_mcp_observed":8,"direct_syntax_errors":1,"direct_proof_errors":0,
                "nested_parent_sha256":PARENT["artifact_digest"],"nested_parent_size":size,
                "parent_nested_bytes_verified":True,"original_remote_archives_unchanged":True}
            save(out/"v645-r1-replay.json",replay)
        retained=out/"v645-r1-retained.zip";need(not retained.exists(),"V645_R1_ARCHIVE_OVERWRITE")
        archive.rename(retained)
        parent_copy.unlink()
        save(out/"v645-r1-archive-retention.json",{"retained":retained.name,
            "sha256":R1["artifact_digest"],"parent_member":"v645/v644-independent-retained.zip",
            "parent_sha256":PARENT["artifact_digest"],"scratch_duplicate_only_removed":True})
    print("QI_V645_R1_REPLAY",json.dumps(replay,sort_keys=True),flush=True)
    return before,rows,replay



R2={"run_id":47707052538,"job_id":146263882432,"artifact_id":16013140608,
    "artifact_digest":"1f17a0c209642e82f9ae2d496c490a5bf0fb68b7b7d8c3c33ea015e8954e766e",
    "artifact_size":4182177671,"head":"540b1af1e542a4a0d28f6bfba3711a4b22497209"}
R2_SCRIPT="scripts/qi_v645_r2_sandbox.py"
R2_WORKFLOW=".github/workflows/qi-v645-r2-sandbox.yml"
R2_SCRIPT_BLOB="0ea04b6acad55c839336e469f152d3e64c804e68"
R2_WORKFLOW_BLOB="83c6d365d3ba0477adc3c3260db08b0e0aa1226d"


def replay_v645_r2(submission,out,old,s,c):
    r,need,save,sha=s.r,s.need,s.save,s.sha
    art=c.api("actions/artifacts/"+str(R2["artifact_id"]))
    run=c.api("actions/runs/"+str(R2["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==R2["artifact_id"] and art["size_in_bytes"]==R2["artifact_size"] and
         art["digest"]=="sha256:"+R2["artifact_digest"] and art["expired"] is False and
         w["id"]==R2["run_id"] and w["head_sha"]==R2["head"] and
         w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"V645_R2_ARTIFACT")
    need(run["head_sha"]==R2["head"] and run["status"]=="completed" and
         run["conclusion"]=="failure" and run["run_attempt"]==1 and
         run["path"].split("@",1)[0]==R2_WORKFLOW,"V645_R2_RUN")
    gc=c.api("git/commits/"+R2["head"])
    need(gc["sha"]==R2["head"] and [x["sha"] for x in gc["parents"]]==[BASE],
         "V645_R2_COMMIT")
    subprocess.run(["git","fetch","--no-tags","--depth=2","origin",R2["head"]],
                   cwd=submission,check=True)
    need(r.cmd(submission,"git","rev-parse",R2["head"]+"^{tree}")==gc["tree"]["sha"] and
         r.cmd(submission,"git","rev-parse",R2["head"]+"^")==BASE and
         set(r.cmd(submission,"git","diff","--name-status",BASE,R2["head"]).splitlines())==
         {"A\t"+x for x in (SOURCE,R2_SCRIPT,R2_WORKFLOW)},"V645_R2_LOCAL_GIT")
    def show(path):
        return subprocess.check_output(["git","show",R2["head"]+":"+path],cwd=submission)
    raw=show(SOURCE)
    script=show(R2_SCRIPT)
    need(r.blob(raw)==BLOB and raw==(submission/SOURCE).read_bytes() and
         r.blob(script)==R2_SCRIPT_BLOB and r.blob(show(R2_WORKFLOW))==R2_WORKFLOW_BLOB,
         "V645_R2_FIXED_BLOBS")
    need(script.decode().splitlines()[7]==
         "import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile" and
         "with tempfile.TemporaryDirectory(" in script.decode().splitlines()[224],
         "V645_R2_MISSING_IMPORT")
    jobs=c.api("actions/runs/"+str(R2["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"V645_R2_JOB_COUNT")
    job=jobs["jobs"][0]
    steps={x["name"]:x["conclusion"] for x in job["steps"]}
    need(job["id"]==R2["job_id"] and job["head_sha"]==R2["head"] and
         job["conclusion"]=="failure" and all(steps[n]=="success" for n in
         ("Verify v6.45 exact candidate and unchanged parent harnesses",
          "Replay v6.44 R1 failures and v6.43 independent evidence, recover eight bounded stages and evaluate repaired factorization",
          "Compare exact archived Sandbox bytes and fresh independent Lean and MCP",
          "Retain evidence including all failures")) and
         steps["Replay fixed v6.44 and v6.45 R1 failure archives and evaluate repaired all declarations"]=="failure",
         "V645_R2_JOB_SCOPE")
    save(out/"v645-r2-job.json",jobs)
    retained_dir=out.parent.parent/"qi-v645-r3-r2-retained"
    need(not retained_dir.exists(),"V645_R2_ARCHIVE_OVERWRITE")
    with tempfile.TemporaryDirectory(prefix="qi-v645-r2-replay-",dir=out.parent.parent) as td:
        archive=Path(td)/"v645-r2-retained.zip"
        old.download_exact(c,archive,need,R2)
        with zipfile.ZipFile(archive) as z:
            entries=z.namelist()
            need(len(entries)==len(set(entries)) and
                 z.read("research-head.txt").decode().strip()==R2["head"] and
                 z.testzip() is None,"V645_R2_ARCHIVE_SCOPE_CRC")
            log=z.read("v645-execution.log").decode()
            need("NameError: name 'tempfile' is not defined" in log and
                 re.search(r'qi_v645_r2_sandbox\.py", line 225, in replay_v645_r1',log) is not None and
                 "with tempfile.TemporaryDirectory(" in log and
                 not any(n.startswith("v645/module/") or n in
                     ("v645/sandbox.json","v645/candidate-source.lean","v645/inventory.json")
                     for n in entries),"V645_R2_PRE_MATH_FAILURE")
            for n in ("parent-independent.json","parent-independent-inputs.json","parent-independent-replay.json"):
                need(json.loads(z.read("v645/"+n))==read_json(out/n),"V645_R2_PARENT_REPLAY:"+n)
            previous_r1_jobs=c.api("actions/runs/"+str(R1["run_id"])+"/attempts/1/jobs?per_page=100")
            need(json.loads(z.read("v645/v645-r1-job.json"))==previous_r1_jobs,
                 "V645_R2_R1_JOB_OBSERVATION")
            parent_copy=out/"v644-independent-retained.zip"
            h=hashlib.sha256();size=0
            with z.open("v645/v644-independent-retained.zip") as stream:
                for chunk in iter(lambda:stream.read(1024**2),b""):
                    size+=len(chunk);need(size<=PARENT["artifact_size"],"V645_R2_NESTED_SIZE")
                    h.update(chunk)
            need(size==parent_copy.stat().st_size==PARENT["artifact_size"] and
                 h.hexdigest()==sha(parent_copy)==PARENT["artifact_digest"],"V645_R2_NESTED_PARENT_BYTES")
            (out/"v645-r2-execution.log").write_text(log)
        retained_dir.mkdir(exist_ok=False)
        retained=retained_dir/archive.name
        archive.rename(retained)
    need(retained.stat().st_size==R2["artifact_size"] and sha(retained)==R2["artifact_digest"],
         "V645_R2_RETAINED_BYTES")
    replay={"artifact":R2,"tree":gc["tree"]["sha"],"archive_bytes_verified":True,
        "zip_crc_verified":True,"source_blob":BLOB,"fixed_r2_script_blob":R2_SCRIPT_BLOB,
        "failure":"NameError: tempfile","candidate_evaluation":"NOT_OBSERVED",
        "parent_nested_sha256":PARENT["artifact_digest"],"parent_nested_size":size,
        "parent_nested_bytes_verified":True,"retained_separate_artifact_member":retained.name,
        "original_remote_archives_unchanged":True}
    save(out/"v645-r2-replay.json",replay)
    print("QI_V645_R2_REPLAY",json.dumps(replay,sort_keys=True),flush=True)
    return replay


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
    r2_replay=replay_v645_r2(submission,out,old,s,c)
    r1_before,r1_rows,r1_replay=replay_v645_r1(submission,out,old,s,c)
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
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1_before.items() if k!="sources"},"V645_R1_R2_SAME_DEPENDENCIES")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v645-R3","version":"1"}})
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
    r1_axioms_preserved=dr["axioms"]==r1_rows and mr is not None and mr["full_diagnostic_axioms"]==r1_rows
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and r1_axioms_preserved
    receipt={"status":"QI_V645_R3_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,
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
    receipt.update({"v645_r1_failure_replayed":True,"v645_r1_success_axioms_preserved":r1_axioms_preserved,"v645_r1_replay":r1_replay})
    receipt.update({"v645_r2_failure_replayed":True,"v645_r2_replay":r2_replay})
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
