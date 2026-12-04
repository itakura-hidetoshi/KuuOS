#!/usr/bin/env python3
"""Independent runner: fresh direct Lean of exact GREEN v6.18 R3; replay actual MCP and R1/R2/parent bytes."""
import argparse, hashlib, json, os, re, sys, zipfile
from pathlib import Path
import qi_v618_r3_sandbox as r

SANDBOX_HEAD="2fce313c23358de94bc78ce56eb7781a95c106b6"
SANDBOX_TREE="87ebd763d66a694bc5d0b8a60f90d627538affd9"
SANDBOX_RUN=47313098400
SANDBOX_JOB=144973171516
SANDBOX={"artifact_id":15830940418,"artifact_digest":"36d277db587819085d28ab0a22d6ef5205a3ce4cb3723ba59359b123acc0b33b","artifact_size":916877694}
SEVERITY=r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b"

def main():
    p=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):
        p.add_argument("--"+k,type=Path,required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need,save,sha=r.need,r.save,r.sha
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(r.cmd(root,"git","rev-parse","HEAD")==r.BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==r.TREE,"CANONICAL_DRIFT")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN,"LEAN_PIN")
    need(r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB,"MATHLIB_PIN")
    need("version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"LEAN_BINARY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[r.CACHE],"CANONICAL_CACHE")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(r.blob(raw)==r.BLOB and sha(candidate)==r.SOURCE_SHA and len(text.splitlines())==r.SOURCE_LINES,"CANDIDATE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",text)==[r.PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(text)),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ([sS]electedV618\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==r.DECL_COUNT and len(thms)==r.THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV618\w+)\s*$",text),"INVENTORY")
    save(out/"inventory.json",decls)
    art=c.api("actions/artifacts/"+str(SANDBOX["artifact_id"]))
    run=c.api("actions/runs/"+str(SANDBOX_RUN))
    w=art["workflow_run"]
    need(art["id"]==SANDBOX["artifact_id"] and art["digest"]=="sha256:"+SANDBOX["artifact_digest"] and art["size_in_bytes"]==SANDBOX["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SANDBOX_RUN and w["head_sha"]==SANDBOX_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_SCOPE")
    need(run["head_sha"]==SANDBOX_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v618-r3-sandbox.yml","SANDBOX_RUN")
    gc=c.api("git/commits/"+SANDBOX_HEAD)
    need(gc["sha"]==SANDBOX_HEAD and gc["tree"]["sha"]==SANDBOX_TREE,"SANDBOX_TREE")
    current=c.api("git/commits/"+os.environ["GITHUB_SHA"])
    need([p["sha"] for p in current["parents"]]==[SANDBOX_HEAD],"INDEPENDENT_PARENT_COMMIT")
    jobs=c.api("actions/runs/"+str(SANDBOX_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"SANDBOX_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==SANDBOX_JOB and job["head_sha"]==SANDBOX_HEAD and job["status"]=="completed" and job["conclusion"]=="success","SANDBOX_JOB")
    steps={s["name"]:s for s in job["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","SANDBOX_STEP:"+name)
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(SANDBOX,archive)
    need(archive.stat().st_size==SANDBOX["artifact_size"] and sha(archive)==SANDBOX["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json"); old_direct=read("direct.json"); old_parent=read("parent.json")
        need(z.read("research-head.txt").decode().strip()==SANDBOX_HEAD,"SANDBOX_RESEARCH_HEAD")
        need(prior["status"]=="QI_V618_R3_SANDBOX_GREEN" and prior["canonical_head"]==r.BASE and prior["canonical_tree"]==r.TREE and prior["validation_head"]==SANDBOX_HEAD and prior["source_blob"]==r.BLOB and prior["source_sha256"]==r.SOURCE_SHA and prior["source_line_count"]==r.SOURCE_LINES,"SANDBOX_RECEIPT")
        need(prior["direct_ok"] is True and prior["input_stable"] is True and prior["direct_axiom_count"]==50 and prior["mcp_theorem_count"]==32 and prior["parent_audit_count"]==32 and prior["local_dependency_count"]==963 and prior["mcp_errors"]==[] and prior["mcp_version_pin"]==r.MCP and prior["canonical_cache"]==r.CACHE and prior["parent_dependency_matches"]==962 and prior["independent_ci"] is False and prior["merge_authority"] is False,"SANDBOX_AUDIT_SCOPE")
        need(prior["parent_independent_evidence"]==r.PARENT_ARCHIVE and prior["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","SANDBOX_PARENT_SCOPE")
        need(prior["v618_r1_failure"]==r.R1_FAILURE and prior["v618_r2_failure"]==r.R2_FAILURE and all(prior[k] is True for k in ("r1_archive_bytes_verified","r2_archive_bytes_verified","r1_direct_preserved","r1_mcp_preserved","r2_direct_preserved","r2_mcp_preserved","parent_archive_bytes_verified")) and prior["r1_dependency_matches"]==prior["r2_dependency_matches"]==963 and prior["r1_all_direct_observations"]==prior["r2_all_direct_observations"]==50 and prior["r1_all_mcp_responses"]==prior["r2_all_mcp_responses"]==32,"SANDBOX_FAILURE_SCOPE")
        need(read("inventory.json")==decls,"SANDBOX_INVENTORY")
        need(old_direct["passed"] is True and old_direct["exit_code"]==0 and old_direct["issues"]==[] and old_direct["missing"]==[] and set(old_direct["axioms"])==set(names),"SANDBOX_DIRECT")
        old_rows={n:r.normalized(v) for n,v in old_direct["axioms"].items()}
        old_log=z.read("validation/direct.log").decode("utf-8")
        logged,issues=r.audit(old_log,r.NS,names)
        need(not issues and logged==old_rows and not re.search(SEVERITY,old_log),"SANDBOX_DIRECT_LOG")
        olean_hash=hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()
        need(olean_hash==old_direct["olean_sha256"],"SANDBOX_OLEAN")
        need(read("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"SANDBOX_MCP_VERSION")
        for severity in ("error","warning"):
            d=r.structured(read("mcp-diagnostics-"+severity+".json"))
            need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"SANDBOX_MCP_DIAG:"+severity)
        mp={}
        for i,n in enumerate(thms):
            d=r.structured(read(f"mcp-verify-{i:02d}.json"))
            ax=r.normalized(d.get("axioms"))
            need(d.get("warnings")==[] and ax==old_rows[n],"SANDBOX_MCP_AXIOMS:"+n)
            mp[n]=ax
        need(mp==prior["mcp_axioms"],"SANDBOX_MCP_RECEIPT")
        states=read("declaration-observations.json")
        need(len(states)==50 and [v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" for v in states) and all(v["mcp"]=="standard_axioms_observed" for v in states if v["kind"]=="theorem"),"SANDBOX_DECLARATION_STATES")
        old_before=read("inputs-before.json")
        need(old_before==read("inputs-after-direct.json")==read("inputs-after-mcp.json"),"SANDBOX_INPUT_STABILITY")
        need(old_before["source_sha256"]==old_before["candidate_sha256"]==r.SOURCE_SHA and len(old_before["local_dependencies"])==963,"SANDBOX_INPUT_SCOPE")
        old_dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"SANDBOX_DEP_DIGEST")
        need(old_dep["exit_code"]==0 and old_dep["source_stable"] is True and old_dep["reused_count"]==951 and len(old_dep["affected"])==12 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==old_dep["unexpected_project_rebuilds"]==[],"SANDBOX_DEP_RECOVERY")
        parent_cmp=read("parent-input-comparison.json")
        need(parent_cmp["source_mismatches"]==parent_cmp["olean_mismatches"]==[] and parent_cmp["added_modules"]==[r.PARENT] and parent_cmp["dependency_count"]==963,"SANDBOX_PARENT_INPUTS")
        # Verify nested historical bytes once, without executing failed candidates.
        import tempfile
        from contextlib import contextmanager
        @contextmanager
        def nested(zf,name,evidence):
            need(zf.getinfo(name).file_size==evidence["artifact_size"],"NESTED_SIZE:"+name)
            h=hashlib.sha256()
            with tempfile.TemporaryFile() as tmp,zf.open(name) as f:
                for chunk in iter(lambda:f.read(1024*1024),b""):
                    h.update(chunk); tmp.write(chunk)
                need(h.hexdigest()==evidence["artifact_digest"],"NESTED_DIGEST:"+name)
                tmp.seek(0)
                with zipfile.ZipFile(tmp) as child:
                    need(len(child.namelist())==len(set(child.namelist())),"NESTED_DUPLICATE:"+name)
                    yield child
        def read_child(zf,n):
            return json.loads(zf.read("validation/"+n))
        def verify_failure_metadata(e,head,tree,run_id,job_id,workflow):
            ar=c.api("actions/artifacts/"+str(e["artifact_id"]))
            arun=ar["workflow_run"]
            rr=c.api("actions/runs/"+str(run_id))
            gc=c.api("git/commits/"+head)
            need(ar["id"]==e["artifact_id"] and ar["size_in_bytes"]==e["artifact_size"] and ar["digest"]=="sha256:"+e["artifact_digest"] and arun["id"]==run_id and arun["head_sha"]==head and arun["repository_id"]==arun["head_repository_id"]==c.REPO_ID,"FAILURE_ARTIFACT:"+workflow)
            need(rr["head_sha"]==head and rr["status"]=="completed" and rr["conclusion"]=="failure" and rr["run_attempt"]==1 and rr["path"].split("@",1)[0]==workflow,"FAILURE_RUN:"+workflow)
            need(gc["sha"]==head and gc["tree"]["sha"]==tree and [p["sha"] for p in gc["parents"]]==[r.BASE],"FAILURE_TREE:"+workflow)
            jj=c.api("actions/runs/"+str(run_id)+"/attempts/1/jobs?per_page=100")
            need(jj["total_count"]==len(jj["jobs"])==1,"FAILURE_JOB_COUNT:"+workflow)
            j=jj["jobs"][0]
            need(j["id"]==job_id and j["head_sha"]==head and j["status"]=="completed" and j["conclusion"]=="failure","FAILURE_JOB:"+workflow)
            ss={x["name"]:x for x in j["steps"]}
            for n in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures"):
                need(ss[n]["status"]=="completed" and ss[n]["conclusion"]=="success","FAILURE_STEP:"+n)
            n="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
            need(ss[n]["status"]=="completed" and ss[n]["conclusion"]=="failure","FAILURE_EVALUATION")
        def failure_replay(zf,head,source_blob,source_sha,line_count,bad,diagnostic_lines):
            fr=read_child(zf,"sandbox.json")
            fd=read_child(zf,"direct.json")
            fl=zf.read("validation/direct.log").decode("utf-8")
            need(zf.read("research-head.txt").decode().strip()==head,"FAILURE_RESEARCH_HEAD")
            need(fr["status"]=="HOLD" and fr["validation_head"]==head and fr["canonical_head"]==r.BASE and fr["canonical_tree"]==r.TREE and fr["source_blob"]==source_blob and fr["source_sha256"]==source_sha and fr["source_line_count"]==line_count and fr["direct_ok"] is False and fr["input_stable"] is True,"FAILURE_RECEIPT")
            need(fr["canonical_cache"]==r.CACHE and fr["parent_independent_evidence"]==r.PARENT_ARCHIVE and fr["parent_archive_bytes_verified"] is True and fr["parent_audit_count"]==32 and fr["parent_dependency_matches"]==962 and fr["local_dependency_count"]==963,"FAILURE_SCOPE")
            need(fr["direct_axiom_count"]==50-len(bad) and fr["mcp_theorem_count"]==32-len(bad),"FAILURE_COVERAGE")
            inv=read_child(zf,"inventory.json")
            need([(d["kind"],d["name"]) for d in inv]==[(d["kind"],d["name"]) for d in decls],"FAILURE_INVENTORY")
            need(fd["passed"] is False and fd["exit_code"]!=0 and set(fd["missing"])==bad and len(fd["axioms"])==50-len(bad),"FAILURE_DIRECT")
            pat=r"(?m)^[^\r\n]*?\.lean:(\d+):\d+: error(?:\([^()\r\n]+\))?:"
            need(sorted(map(int,re.findall(pat,fl)))==diagnostic_lines,"FAILURE_DIAGNOSTICS")
            fa,fi=r.audit(fl,r.NS,names)
            need(fa==fd["axioms"] and fi==fd["issues"] and set(fi)=={n+":AXIOM_OUTSIDE_STANDARD" for n in bad} and all(old_rows.get(n)==v for n,v in fa.items()),"FAILURE_LOG_AXIOMS")
            raw={}
            for full,_,ax in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",fl,re.S):
                if full.startswith(r.NS):
                    n=full.removeprefix(r.NS)
                    need(n not in raw,"FAILURE_RAW_DUPLICATE")
                    raw[n]=[x.strip() for x in ax.split(",") if x.strip()]
            need(set(raw)==set(names) and {n for n,v in raw.items() if "sorryAx" in v}==bad and all(set(v)<=r.STANDARD|{"sorryAx"} for v in raw.values()),"FAILURE_ALL_DIRECT_STATES")
            need(read_child(zf,"mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"FAILURE_MCP_VERSION")
            for sev in ("error","warning"):
                diag=r.structured(read_child(zf,"mcp-diagnostics-"+sev+".json"))
                if not bad:
                    need(diag.get("success") is True and diag.get("partial") is False and diag.get("timed_out") is False and diag.get("failed_dependencies")==[] and diag.get("items")==[],"R2_MCP_DIAG")
            fm={}
            for i,n in enumerate(thms):
                d=r.structured(read_child(zf,f"mcp-verify-{i:02d}.json"))
                ax=d.get("axioms")
                if n in bad:
                    need(isinstance(ax,list) and any(x=="sorryAx" or x.startswith("sorryAx.") for x in ax),"FAILURE_MCP_BAD:"+n)
                else:
                    fm[n]=r.normalized(ax)
                    need(d.get("warnings")==[] and fm[n]==fa[n]==mp[n],"FAILURE_MCP_PRESERVED:"+n)
            need(fm==fr["mcp_axioms"],"FAILURE_MCP_RECEIPT")
            states=read_child(zf,"declaration-observations.json")
            need(len(states)==50 and [v["name"] for v in states]==names and all((v["direct"]=="standard_axioms_observed")== (v["name"] in fa) for v in states) and all((v["mcp"]=="standard_axioms_observed")== (v["name"] in fm) for v in states if v["kind"]=="theorem"),"FAILURE_STATES")
            fb=read_child(zf,"inputs-before.json")
            need(fb==read_child(zf,"inputs-after-direct.json")==read_child(zf,"inputs-after-mcp.json") and fb["source_sha256"]==fb["candidate_sha256"]==source_sha and all(fb[k]==old_before[k] for k in ("local_dependencies","pin_sha256","external_imports")),"FAILURE_INPUTS")
            dep=read_child(zf,"dependency-recovery.json")
            need(hashlib.sha256(zf.read("validation/dependency-recovery.json")).hexdigest()==fr["dependency_recovery_sha256"] and dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]==951 and len(dep["affected"])==12 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"FAILURE_DEP_RECOVERY")
            return fr,fa,fm
        verify_failure_metadata(r.R2_FAILURE,r.R2_HEAD,r.R2_TREE,47310793346,144965311868,".github/workflows/qi-v618-r2-sandbox.yml")
        verify_failure_metadata(r.R1_FAILURE,r.R1_HEAD,r.R1_TREE,47308847963,144958691491,".github/workflows/qi-v618-r1-sandbox.yml")
        with nested(z,"validation/v618-r2-failure-retained.zip",r.R2_FAILURE) as r2z:
            fr2,fa2,fm2=failure_replay(r2z,r.R2_HEAD,r.R2_BLOB,r.R2_SHA,524,set(),[384,392,429,436,437])
            need(r2z.read("validation/direct.log").decode().count("would suffice")==5 and fa2==old_rows and fm2==mp,"R2_LINT_ONLY")
            need(fr2["v618_r1_failure"]==r.R1_FAILURE and fr2["r1_archive_bytes_verified"] is True and fr2["r1_direct_preserved"] is True and fr2["r1_mcp_preserved"] is True and fr2["r1_dependency_matches"]==963,"R2_R1_SCOPE")
            with nested(r2z,"validation/v618-r1-failure-retained.zip",r.R1_FAILURE) as r1z:
                fr1,fa1,fm1=failure_replay(r1z,r.R1_HEAD,r.R1_BLOB,r.R1_SHA,504,r.R1_BAD,[273,290,372,380,418,426,427,432,433,433])
                with nested(r1z,"validation/v617-independent-retained.zip",r.PARENT_ARCHIVE) as pz:
                    parent_prior=read_child(pz,"independent.json")
                    parent_inputs=read_child(pz,"inputs-before.json")
                    need(parent_inputs==read_child(pz,"inputs-after.json"),"PARENT_STABLE")
                    need(hashlib.sha256(pz.read("validation/candidate.olean")).hexdigest()==r.PARENT_STANDALONE,"PARENT_OLEAN_BYTES")
                    # Verify the parent's retained sandbox bytes against its independent receipt.
                    member="validation/sandbox-retained.zip"
                    h=hashlib.sha256()
                    with pz.open(member) as f:
                        for chunk in iter(lambda:f.read(1024*1024),b""):
                            h.update(chunk)
                    need(h.hexdigest()==parent_prior["sandbox_artifact_sha256"]=="cdfd7ce77ab1c9b686f2e54869e6a390dd686d9a4f40c87208999c497d8cce6e","PARENT_SANDBOX_BYTES")
        for tag,e,head,tree,fa,fm,dc in (("r1",r.R1_FAILURE,r.R1_HEAD,r.R1_TREE,fa1,fm1,10),("r2",r.R2_FAILURE,r.R2_HEAD,r.R2_TREE,fa2,fm2,5)):
            saved=read("v618-"+tag+"-replay.json")
            need(saved["artifact"]==e and saved["head"]==head and saved["tree"]==tree and saved["direct_all_declarations"]==50 and saved["direct_standard_audits"]==len(fa) and saved["mcp_theorem_responses"]==32 and saved["mcp_standard_audits"]==len(fm) and saved["dependency_count"]==963 and saved["direct_axioms"]==fa and saved["mcp_axioms_observed"]==fm and saved["proof_authority"] is False,"SANDBOX_FAILURE_REPLAY:"+tag)
            need(saved["direct_errors" if tag=="r1" else "lint_errors"]==dc,"SANDBOX_FAILURE_DIAGNOSTICS:"+tag)
            save(out/("v618-"+tag+"-replay.json"),saved)
        need(parent_prior==read("parent-independent-replay.json") and parent_inputs==read("parent-inputs.json"),"PARENT_REPLAY_EQUAL")
        need(parent_prior["status"]=="QI_V617_R2_INDEPENDENT_LEAN_GREEN" and parent_prior["validation_head"]==r.PARENT_ARCHIVE["head"] and parent_prior["source_blob"]==r.PARENT_BLOB and parent_prior["source_sha256"]==r.PARENT_SOURCE_SHA and parent_prior["olean_sha256"]==r.PARENT_STANDALONE,"PARENT_RECEIPT")
        need(parent_prior["direct_audit_count"]==32 and parent_prior["replayed_actual_mcp_audit_count"]==15 and parent_prior["fresh_independent_direct"] is True and parent_prior["input_stable"] is True and parent_prior["olean_bytes_equal"] is True and parent_prior["parent_archive_bytes_verified"] is True and parent_prior["r1_archive_bytes_verified"] is True and parent_prior["error_warning_sorryAx"]==[0,0,0],"PARENT_RECEIPT_SCOPE")
        need(len(parent_prior["axioms"])==32 and parent_prior["axioms"]==old_parent["axioms"] and all(r.normalized(v)==v for v in parent_prior["axioms"].values()),"PARENT_AXIOM_REPLAY")
        need(len(parent_prior["mcp_axioms"])==15 and all(parent_prior["axioms"].get(n)==v for n,v in parent_prior["mcp_axioms"].items()),"PARENT_MCP_REPLAY")
        need(len(parent_inputs["local_dependencies"])==962 and parent_inputs["source_sha256"]==parent_inputs["candidate_sha256"]==r.PARENT_SOURCE_SHA,"PARENT_INPUT_SCOPE")
        need(all(old_before["local_dependencies"].get(n)==v for n,v in parent_inputs["local_dependencies"].items()) and set(old_before["local_dependencies"])-set(parent_inputs["local_dependencies"])=={r.PARENT} and parent_inputs["pin_sha256"]==old_before["pin_sha256"] and set(parent_inputs["external_imports"])==set(old_before["external_imports"]),"PARENT_DEPENDENCY_REPLAY")
        pa=c.api("actions/artifacts/"+str(r.PARENT_ARCHIVE["artifact_id"]))
        pr=c.api("actions/runs/"+str(r.PARENT_ARCHIVE["run_id"]))
        need(pa["id"]==r.PARENT_ARCHIVE["artifact_id"] and pa["digest"]=="sha256:"+r.PARENT_ARCHIVE["artifact_digest"] and pa["size_in_bytes"]==r.PARENT_ARCHIVE["artifact_size"] and pa["workflow_run"]["head_sha"]==r.PARENT_ARCHIVE["head"] and pa["workflow_run"]["id"]==r.PARENT_ARCHIVE["run_id"] and pa["workflow_run"]["repository_id"]==pa["workflow_run"]["head_repository_id"]==c.REPO_ID,"PARENT_ARTIFACT_BINDING")
        need(pr["head_sha"]==r.PARENT_ARCHIVE["head"] and pr["status"]=="completed" and pr["conclusion"]=="success" and pr["run_attempt"]==1 and pr["path"].split("@",1)[0]==".github/workflows/qi-v617-r2-independent.yml","PARENT_RUN_BINDING")
        pj=c.api("actions/runs/"+str(r.PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
        need(pj["total_count"]==len(pj["jobs"])==1,"PARENT_JOB_INVENTORY")
        pjob=pj["jobs"][0]
        need(pjob["id"]==r.PARENT_ARCHIVE["job_id"] and pjob["head_sha"]==r.PARENT_ARCHIVE["head"] and pjob["status"]=="completed" and pjob["conclusion"]=="success","PARENT_JOB_BINDING")
        steps={x["name"]:x for x in pjob["steps"]}
        for name in ("Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures"):
            need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","PARENT_STEP:"+name)
    save(out/"sandbox-replay.json",{"artifact":SANDBOX,"run":SANDBOX_RUN,"job":SANDBOX_JOB,"head":SANDBOX_HEAD,"source_sha256":r.SOURCE_SHA,"direct_axioms":old_rows,"mcp_axioms":mp,"stable_snapshots":3,"candidate_olean_sha256":olean_hash,"parent_independent_artifact":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":962,"r1_failure":r.R1_FAILURE,"r2_failure":r.R2_FAILURE,"r1_archive_bytes_verified":True,"r2_archive_bytes_verified":True,"r1_direct_preserved":True,"r1_mcp_preserved":True,"r2_direct_preserved":True,"r2_mcp_preserved":True,"r1_dependency_matches":963,"r2_dependency_matches":963})
    save(out/"parent-independent-replay.json",parent_prior)
    save(out/"parent-inputs.json",parent_inputs)
    print("QI_V618_R3_SANDBOX_REPLAY",len(old_rows),len(mp),len(old_before["local_dependencies"]),flush=True)
    paths,external=r.prepare_dependencies(root,out)
    fresh_dep=json.loads((out/"dependency-recovery.json").read_text())
    need(fresh_dep["observed_missing"]==old_dep["observed_missing"] and fresh_dep["affected"]==old_dep["affected"] and fresh_dep["reused_count"]==951 and fresh_dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_REPLAY")
    need(len(paths)==963 and r.PARENT in paths,"INDEPENDENT_CLOSURE")
    target=root/r.SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    def snapshot():
        return {"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    diffs=sorted(k for k in set(before["local_dependencies"])|set(old_before["local_dependencies"]) if before["local_dependencies"].get(k)!=old_before["local_dependencies"].get(k))
    save(out/"input-comparison.json",{"same":before==old_before,"dependency_mismatches":diffs})
    need(before==old_before,"INDEPENDENT_INPUT_DRIFT")
    parent_src=paths[r.PARENT][0]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==32,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+r.PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV617."+n+"\n" for n in parent_names))
    rc,log,pt=r.direct(root,parent_audit,out/"parent-audit.log")
    parent_rows,issues=r.audit(log,"KUOS.Architecture.QiC60SharedEdgeV617.",parent_names)
    need(rc==0 and not issues and not re.search(SEVERITY,log) and set(parent_rows)==set(parent_names) and parent_rows==old_parent["axioms"]==parent_prior["axioms"] and old_parent["passed"] is True and old_parent["lake_olean_sha256"]==sha(paths[r.PARENT][1]),"INDEPENDENT_PARENT")
    save(out/"parent.json",{"axioms":parent_rows,"seconds":pt,"lake_olean_sha256":sha(paths[r.PARENT][1])})
    result=out/"candidate.olean"
    rc,log,dt=r.direct(root,target,out/"direct.log",result)
    rows,issues=r.audit(log,r.NS,names)
    need(rc==0 and result.is_file() and not issues and not re.search(SEVERITY,log) and rows==old_rows,"INDEPENDENT_DIRECT")
    need(sha(result)==olean_hash,"INDEPENDENT_OLEAN_BYTES")
    after=snapshot()
    save(out/"inputs-after.json",after)
    need(after==before,"INDEPENDENT_INPUT_MUTATION")
    receipt={"status":"QI_V618_R3_INDEPENDENT_LEAN_GREEN","canonical_head":r.BASE,"canonical_tree":r.TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":r.BLOB,"source_sha256":r.SOURCE_SHA,"source_line_count":r.SOURCE_LINES,"fresh_independent_direct":True,"direct_seconds":dt,"direct_audit_count":len(rows),"parent_audit_count":len(parent_rows),"replayed_actual_mcp_audit_count":len(mp),"fresh_mcp_calls":0,"stable_input_snapshots_replayed":3,"local_dependency_count":len(paths),"reused_dependencies":951,"rebuilt_dependencies":12,"input_stable":True,"olean_bytes_equal":True,"olean_sha256":sha(result),"axioms":rows,"mcp_axioms":mp,"sandbox_head":SANDBOX_HEAD,"sandbox_artifact_sha256":SANDBOX["artifact_digest"],"parent_independent_evidence":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":962,"v618_r1_failure":r.R1_FAILURE,"v618_r2_failure":r.R2_FAILURE,"r1_archive_bytes_verified":True,"r2_archive_bytes_verified":True,"r1_direct_preserved":True,"r1_mcp_preserved":True,"r2_direct_preserved":True,"r2_mcp_preserved":True,"r1_dependency_matches":963,"r2_dependency_matches":963,"error_warning_sorryAx":[0,0,0],"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":prior["scope"],"merge_authority":False}
    save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
