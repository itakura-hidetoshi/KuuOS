#!/usr/bin/env python3
"""Independent fresh Lean and Lake import for the exact v6.42 R2 Sandbox; replay actual MCP and nested failure evidence. No merge authority."""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path
import qi_v642_r2_sandbox as sbmod
from qi_v642_r2_sandbox import p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,CACHE,PARENT_EVIDENCE,SOURCE_LINES,DECL_COUNT,THEOREM_COUNT,R1,R1_ROWS,replay_v642_r1,replay_parent,recover_dependencies,external_closure
CUR_SB={"run_id":47628603946,"job_id":146015684929,"artifact_id":15979034322,"artifact_digest":"81e609152560f106f611f5d25030ab476d7ed5a3000908783ecd18103a92d7a3","artifact_size":4148764697,"head":"b7e21d65c52d8a99c02c246e6817a2960f001c70","tree":"20ee34d048a836a1e65d0abe9e377d42da70e6eb"}
CUR_DIRECT_HASH="e994885d7d71b2cffbdefafb12813d591bae6290afcf0cbfc1529e7bc7c23183"
CUR_IMPORT_HASH="abfda76440ce83b3bbcf5e06c0479d4777762968f62829bc6f231a8a2f42b479"
PARSER_HASH="e7a741a821e7afabe1ed890f3d2e76e1f101cd7d9fb96d4873eccd7f4bcd9222"
SCOPE="GENUINE_C60_STRICT_TEST_SOURCE_PRECOMPOSITION_COHERENCE"
ROWS={n:["Classical.choice","Quot.sound","propext"] for n in ["selectedV642GlobalHom_heq","selectedV642GlobalId_obj","selectedV642GlobalId_map","selectedV642GlobalId_mapTwo","selectedV642Global_id","selectedV642GlobalComp_obj","selectedV642GlobalComp_map","selectedV642GlobalComp_mapTwo","selectedV642Global_comp","selectedV642CancelLeft","selectedV642Local_id","selectedV642Local_comp"]}
NEW_FILES=["scripts/qi_v642_r2_independent_r2.py",".github/workflows/qi-v642-r2-independent-r2.yml"]

FAILED_INDEPENDENT={"run_id":47630603006,"job_id":146022040618,"artifact_id":15980215158,"artifact_digest":"a42259812878b692b63fd54be5c029fb788530327801bd3c8b4ba565de855d61","artifact_size":3222145544,"head":"3d8e8ce013ab7c1934d546a12254165a8b1a34fa","tree":"e021f0d02fd6cae137cb316479e21cb6b04c39f3"}

# The canonical cache limit is intentionally left untouched.
# Only the two exactly pinned evidence archives may exceed that limit.
def download_exact_evidence(c,e,path):
    need(e in (CUR_SB,FAILED_INDEPENDENT),"EXACT_EVIDENCE_ALLOWLIST")
    need(c.MAX_ZIP==3*1024**3 and c.HEX64.fullmatch(e["artifact_digest"]) and 0<e["artifact_size"]<=5*1024**3,"EVIDENCE_SIZE_BOUND")
    req=c.Request(c.API+"/actions/artifacts/"+str(e["artifact_id"])+"/zip",
        headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"KuuOS-verified-evidence-v642"})
    try:
        with c.build_opener(c.NoRedirect()).open(req,timeout=45):
            raise c.Miss("evidence download did not redirect")
    except c.HTTPError as exc:
        need(exc.code in (301,302,303,307,308),"EVIDENCE_REDIRECT")
        url=exc.headers["Location"];exc.close()
    u=c.urlsplit(url)
    need(u.scheme=="https" and u.hostname and not u.username and not u.password,"EVIDENCE_SIGNED_LOCATION")
    digest=hashlib.sha256();size=0
    with c.urlopen(c.Request(url,headers={"User-Agent":"KuuOS-verified-evidence-v642"}),timeout=90) as stream:
        need(c.urlsplit(stream.geturl()).scheme=="https","EVIDENCE_HTTPS")
        with path.open("xb") as f:
            for chunk in iter(lambda:stream.read(1024**2),b""):
                size+=len(chunk)
                need(size<=e["artifact_size"],"EVIDENCE_EXACT_SIZE_CAP")
                digest.update(chunk);f.write(chunk)
    need(size==e["artifact_size"] and digest.hexdigest()==e["artifact_digest"] and c.MAX_ZIP==3*1024**3,"EVIDENCE_EXACT_BYTES")

def replay_independent_prelean_failure(root,candidate,out,c,sandbox_archive,sandbox_jobs):
    e=FAILED_INDEPENDENT
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    gc=c.api("git/commits/"+e["head"])
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False and w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"FAILED_INDEPENDENT_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v642-r2-independent.yml","FAILED_INDEPENDENT_RUN")
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[CUR_SB["head"]],"FAILED_INDEPENDENT_TREE")
    need(r.cmd(candidate,"git","rev-parse",e["head"]+":"+SOURCE)==BLOB and r.blob((candidate/SOURCE).read_bytes())==BLOB,"FAILED_INDEPENDENT_UNCHANGED_SOURCE")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"FAILED_INDEPENDENT_JOBS")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["conclusion"]=="failure" and steps["Fresh independent strict test-source coherence Lean and replay exact actual MCP evidence"]=="failure" and steps["Retain evidence including all failures"]=="success" and all(steps[k]=="success" for k in ("Verify fixed input blobs and syntax of harness","Install exact pinned Lean","Restore exact certified main project cache","Resolve exact external dependency pins only")),"FAILED_INDEPENDENT_JOB")
    save(out/"v642-independent-initial-failure-job.json",jobs)
    with tempfile.TemporaryDirectory(prefix="v642-initial-failure-",dir=out) as td:
        archived=Path(td)/"failure.zip"
        download_exact_evidence(c,e,archived)
        with zipfile.ZipFile(archived) as z:
            names=z.namelist()
            need(len(names)==len(set(names)) and z.read("research-head.txt").decode().strip()==e["head"],"FAILED_INDEPENDENT_ZIP_SCOPE")
            need(json.loads(z.read("validation/sandbox-job.json"))==sandbox_jobs,"FAILED_INDEPENDENT_SANDBOX_JOB")
            need(not any(n.startswith("validation/module/") for n in names) and not any(n in names for n in ("validation/sandbox-replay.json","validation/inputs-before.json","validation/independent.json")),"FAILED_INDEPENDENT_NO_LEAN")
            log=z.read("independent-execution.log")
            need(b"Traceback (most recent call last)" in log and b"oversized download" in log and b"c.download_zip(CUR_SB,archive)" in log and b"QI_V642_SANDBOX_REPLAY" not in log,"FAILED_INDEPENDENT_ERROR")
            cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in z.read("canonical-cache.log").decode().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
            need(cache==[CACHE],"FAILED_INDEPENDENT_CACHE")
            member="validation/sandbox-retained.zip"
            partial_size=z.getinfo(member).file_size
            need(c.MAX_ZIP-1024**2<partial_size<=c.MAX_ZIP<CUR_SB["artifact_size"],"FAILED_INDEPENDENT_PARTIAL_BOUND")
            h=hashlib.sha256();size=0
            with z.open(member) as partial,sandbox_archive.open("rb") as full:
                for chunk in iter(lambda:partial.read(1024**2),b""):
                    need(full.read(len(chunk))==chunk,"FAILED_INDEPENDENT_PARTIAL_PREFIX")
                    size+=len(chunk);h.update(chunk)
            need(size==partial_size,"FAILED_INDEPENDENT_PARTIAL_SIZE")
            (out/"v642-independent-initial-failure.log").write_bytes(log)
    receipt={"artifact":e,"archive_bytes_verified":True,"stage":"before_independent_lean","failure":"oversized download","direct_observed":0,"fresh_mcp_calls":0,"unobserved_declarations":DECL_COUNT,"source_unchanged":True,"partial_bytes":partial_size,"partial_sha256":h.hexdigest(),"partial_is_exact_sandbox_prefix":True,"canonical_cache_limit_unchanged":c.MAX_ZIP,"evidence_exact_size_cap":CUR_SB["artifact_size"],"original_failure_archive_retained_at_source":True}
    save(out/"v642-independent-initial-failure.json",receipt)
    print("QI_V642_INDEPENDENT_INITIAL_FAILURE_REPLAY",json.dumps(receipt,sort_keys=True),flush=True)
    return receipt

def check_recovery(dep):
    counts=dep["stage_affected_counts"]
    permitted=set(sbmod.ind.parent.parent.parent.R1_PARTITION["affected"])|{sbmod.ind.parent.parent.PARENT,sbmod.ind.parent.PARENT,sbmod.ind.PARENT,PARENT}
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["staged_recovery"] is True and dep["per_stage_original_budget"]==32 and len(counts)==6 and 0<=counts[0]<=32 and all(0<=x<=1 for x in counts[1:]) and sum(counts)==len(dep["affected"]) and dep["reused_count"]+len(dep["affected"])==988 and set(dep["affected"])<=permitted and set(dep["observed_missing"])<=permitted and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_RECOVERY")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,CUR_SB,".github/workflows/qi-v642-r2-sandbox.yml",BASE,"Replay full failed v6.42 R1 and v6.41 independent evidence, recover six bounded stages and evaluate repaired strict test-source coherence")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    download_exact_evidence(c,CUR_SB,archive)
    need(archive.stat().st_size==CUR_SB["artifact_size"] and sha(archive)==CUR_SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    failure=replay_independent_prelean_failure(root,candidate,out,c,archive,jobs)
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_SOURCE")
    ds=p.inventory(txt,642);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT and set(names)==set(ROWS),"INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(sb["status"]=="QI_V642_R2_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==CUR_SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==SOURCE_LINES and sb["declaration_count"]==sb["direct_axiom_count"]==DECL_COUNT and sb["theorem_count"]==sb["mcp_theorem_count"]==THEOREM_COUNT,"SANDBOX_SOURCE")
        need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_actual_mcp_receipts_replayed"]==16 and sb["parent_full_mcp_declarations_replayed"]==25 and sb["parent_nested_failures_replayed"] is True and sb["parent_audit_count"]==25 and sb["parent_dependency_matches"]==987 and sb["local_dependency_count"]==988,"PARENT_SCOPE")
        need(sb["scope"]==SCOPE and sb["test_source_identity_and_composition_at_full_bicategory_level"]=="PROVED" and sb["non_strict_legs"]==sb["weak_bilimit"]=="NOT_CLAIMED" and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","MATH_SCOPE")
        need(z.read("research-head.txt").decode().strip()==CUR_SB["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"SANDBOX_SOURCE_BYTES")
        need(rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"MCP_PIN")
        dr,mprec,imp=[rd("module/"+n) for n in ("direct.json","mcp.json","lake-import.json")]
        need(dr==sb["direct"] and mprec==sb["mcp"] and imp==sb["lake_import"],"MODULE_RECEIPTS")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,NS,names)
        need(dr["passed"] is True and dr["exit_code"]==0 and issues==dr["issues"]==dr["missing"]==[] and ax==dr["axioms"]==ROWS and not re.search(p.SEVERITY,log),"DIRECT_AXIOMS")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==dr["olean_sha256"]==CUR_DIRECT_HASH,"DIRECT_OLEAN_BYTES")
        ilog=z.read("validation/module/import-audit.log").decode();iax,iissues=r.audit(ilog,NS,names)
        need(imp["passed"] is True and imp["exit_code"]==0 and iissues==imp["issues"]==[] and iax==ax==imp["axioms"] and imp["module"]==p.module(SOURCE) and imp["olean_sha256"]==CUR_IMPORT_HASH and not re.search(p.SEVERITY,ilog) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"LAKE_IMPORT_AUDIT")
        res=rd("module/mcp-diagnostics-full.json");d=r.structured(res)
        need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"MCP_FULL_DIAGNOSTICS")
        ma,mi=r.audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(ma==ax==mprec["full_diagnostic_axioms"] and mi==mprec["full_diagnostic_axiom_issues"]==[],"MCP_ALL_AXIOMS")
        coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        need(mprec["coverage"]=={"full":coverage},"MCP_COVERAGE")
        save(out/"sandbox-mcp-diagnostics-full.json",res)
        rows=rd("module/declaration-observations.json")
        printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV642\w+)\s*$",txt)}
        states=[dict(decl,print_line=printlines[decl["name"]],print_observed=True,direct="standard_axioms_observed",mcp="standard_axioms_observed") for decl in ds]
        need(rows==states and all(any(x["name"] in it["message"] and x["print_line"]==it["line"] for it in d["items"]) for x in rows),"WHOLE_SOURCE_STATES")
        mp={}
        for i,n in enumerate(thms):
            res=rd("module/mcp-verify-%02d.json"%i);v=r.structured(res)
            mp[n]=r.normalized(v.get("axioms"))
            need(v.get("warnings")==[] and mp[n]==ax[n],"MCP_AXIOM:"+n)
            save(out/("sandbox-mcp-verify-%02d.json"%i),res)
        need(mprec["passed"] is True and mprec["errors"]==[] and mp==mprec["axioms"]=={n:ROWS[n] for n in thms},"MCP_REPLAY")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==988 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==CUR_DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==CUR_IMPORT_HASH,"SANDBOX_STABILITY")
        dep=rd("dependency-recovery.json");check_recovery(dep)
        need(dep==sb["staged_recovery"],"SANDBOX_RECOVERY_RECEIPT")
        need(sb["v642_r1_failure"]==R1 and sb["v642_r1_failure_replayed"] is True and sb["v642_r1_success_axioms_preserved"] is True and sb["v642_r1_exact_repair_occurrences"]==1,"R1_SCOPE")
        need(sb["global_and_intrinsic_local_strict_precomposition"]==sb["localization_and_descent_naturality_squares"]==sb["strict_factorization_equivalence"]=="INHERITED_PROVED","PARENT_MATH_SCOPE")
        sbmod.ind.check_recovery(rd("dependency-prefix/dependency-recovery.json"))
        stage=rd("dependency-stage6/dependency-recovery.json")
        need(stage["exit_code"]==0 and stage["source_stable"] is True and len(stage["affected"])<=1 and set(stage["affected"])<={PARENT} and stage["reused_count"]+len(stage["affected"])==988 and stage["changed_reusable_oleans"]==stage["remaining_missing"]==stage["unexpected_project_rebuilds"]==[],"STAGE5_SCOPE")
        handoff=rd("parser-handoff.json")
        need(handoff==sb["parser_handoff"] and handoff["sha256"]==PARSER_HASH and handoff["stage_bytes_equal"] is True and handoff["source"]=="dependency-stage6/ParseImports.lean" and handoff["target"]=="ParseImports.lean","PARSER_HANDOFF")
        parser=z.read("validation/ParseImports.lean")
        need(parser==z.read("validation/dependency-prefix/ParseImports.lean")==z.read("validation/dependency-stage6/ParseImports.lean")==r.PARSER.encode() and hashlib.sha256(parser).hexdigest()==PARSER_HASH,"PARSER_BYTES")
        with tempfile.TemporaryDirectory(prefix="v642-lineage-",dir=out) as td:
            tmp=Path(td)
            original=c.download_zip
            def retained(e,dest):
                if e==R1:
                    p.copy_member(z,"validation/v642-r1-retained.zip",dest,e)
                elif e["artifact_id"]==PARENT_EVIDENCE["artifact_id"]:
                    # Replay the unique parent archive retained inside the failed run.
                    with zipfile.ZipFile(tmp/"v642-r1-retained.zip") as rz:
                        p.copy_member(rz,"validation/v641-independent-retained.zip",dest,e)
                    # Also compare the duplicate retained by the R2 runner, without extracting it.
                    h=hashlib.sha256()
                    with z.open("validation/v641-independent-retained.zip") as member:
                        for chunk in iter(lambda:member.read(1024*1024),b""):h.update(chunk)
                    need(h.hexdigest()==e["artifact_digest"] and z.getinfo("validation/v641-independent-retained.zip").file_size==e["artifact_size"],"R2_PARENT_DUPLICATE_BYTES")
                else:
                    original(e,dest)
            c.download_zip=retained
            try:
                r1,r1_inputs,_=replay_v642_r1(root,candidate,tmp,c)
                pr,old,prior,grand,older,oldest,failed_plan=replay_parent(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            replayed=[]
            for f in sorted(tmp.iterdir()):
                if f.is_file() and f.suffix in (".json",".log",".lean"):
                    member="validation/"+f.name
                    need(member in z.namelist(),"LINEAGE_MEMBER:"+f.name)
                    if f.suffix==".json":
                        val=json.loads(f.read_text())
                        need(val==rd(f.name),"LINEAGE_JSON:"+f.name)
                        save(out/("lineage-"+f.name),val)
                    else:
                        need(f.read_bytes()==z.read(member),"LINEAGE_BYTES:"+f.name)
                        (out/("lineage-"+f.name)).write_bytes(f.read_bytes())
                    replayed.append(f.name)
            need({"v642-r1-replay.json","v642-r1-failed-receipt.json","v642-r1-mcp-diagnostics-full.json","parent-independent.json","parent-independent-inputs.json"}<=set(replayed),"LINEAGE_INVENTORY")
        need(r1["classification"]==sb["v642_r1_classification"] and r1["archive_bytes_verified"] is True and r1["full_direct_observed"]==r1["full_mcp_observed"]==12 and r1["exact_repair_occurrences"]==1 and r1["direct_axioms"]==R1_ROWS and all(ax[n]==ma[n]==v for n,v in R1_ROWS.items()),"R1_SUCCESS_PRESERVATION")
        need(rd("v642-r1-success-preservation.json")=={"preserved":True,"prior_axioms":R1_ROWS,"direct":{n:ax[n] for n in R1_ROWS},"mcp":{n:ma[n] for n in R1_ROWS}},"R1_PRESERVATION_RECEIPT")
        need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1_inputs.items() if k!="sources"},"R1_R2_INPUTS")
        for k,v in pr.items():
            if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_","r1_")) or k in ("historical_f125_concrete_transport","independent_prelean_failure"):
                need(sb[k]==v,"HISTORICAL_LINEAGE:"+k)
        need(rd("parent.json")["axioms"]==pr["axioms"] and rd("parent.json")["lake_import_olean_sha256"]==sbmod.ind.CUR_IMPORT_HASH and len(pr["axioms"])==25,"PARENT_AXIOM_RECEIPT")
        olddeps=old["local_dependencies"]
        need(before["pins"]==old["pins"] and before["external_oleans"]==old["external_oleans"] and before["external_imports"]==old["external_imports"] and before["external_mathlib_closure"]==old["external_mathlib_closure"],"PARENT_PINS")
        need(len(olddeps)==987 and set(before["local_dependencies"])-set(olddeps)=={PARENT} and all(before["local_dependencies"].get(k)==v for k,v in olddeps.items()),"PARENT_INPUT_IDENTITY")
        need(before["local_dependencies"][PARENT]=={"source":sbmod.sbmod.SOURCE_SHA,"olean":sbmod.ind.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    save(out/"sandbox-replay.json",{"artifact":CUR_SB,"direct_axioms":ax,"full_mcp_axioms":ma,"mcp_axioms":mp,"direct_olean_sha256":CUR_DIRECT_HASH,"lake_import_olean_sha256":CUR_IMPORT_HASH,"stable_input_snapshots":3,"v642_r1_failure_replayed":True,"v642_r1_success_axioms_preserved":True,"parent_nested_failures_replayed":True,"parser_handoff":handoff,"lineage_files":replayed,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V642_SANDBOX_REPLAY",len(ax),len(ma),len(mp),len(before["local_dependencies"]),flush=True)
    return sb,before,ax,mp,pr,old,prior,grand,older,oldest,failed_plan,failure

def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","cache-log","out"):ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args();root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==CUR_SB["head"] and r.cmd(candidate,"git","rev-parse",CUR_SB["head"]+"^{tree}")==CUR_SB["tree"],"CANDIDATE_IDENTITY")
    need(sorted(r.cmd(candidate,"git","diff","--name-status",CUR_SB["head"],"HEAD").splitlines())==sorted("A\t"+x for x in NEW_FILES),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,pr,old,prior,grand,older,oldest,failed_plan,failure=replay_sandbox(root,candidate,out,c)
    paths,external=recover_dependencies(root,out,old,prior,grand,older,oldest,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==988 and len(olddeps)==987 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":sbmod.sbmod.SOURCE_SHA,"olean":sbmod.ind.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"INHERITED_EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+sbmod.sbmod.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,sbmod.sbmod.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":sbmod.ind.CUR_IMPORT_HASH})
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
    save(out/"input-comparison.json",{"same":before==sandbox_inputs,"differences":p.differences(sandbox_inputs,before)})
    need(before==sandbox_inputs,"INDEPENDENT_INPUT_DRIFT")
    p.NS=NS;dest=out/"module";ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    after=snapshot();save(out/"inputs-after.json",after)
    need(dr["passed"] is True and imp["passed"] is True,"INDEPENDENT_BUILD")
    need(dr["axioms"]==imp["axioms"]==sandbox_axioms==ROWS,"INDEPENDENT_AXIOM_EQUALITY")
    dh,ih=sha(dest/"candidate.olean"),sha(ole)
    need(dh==dr["olean_sha256"]==CUR_DIRECT_HASH,"INDEPENDENT_DIRECT_OLEAN_BYTES")
    need(ih==imp["olean_sha256"]==CUR_IMPORT_HASH,"INDEPENDENT_IMPORT_OLEAN_BYTES")
    need(before==after_direct==after==sandbox_inputs,"INDEPENDENT_INPUT_MUTATION")
    dep=json.loads((out/"dependency-recovery.json").read_text());check_recovery(dep)
    need(json.loads((out/"parser-handoff.json").read_text())==sb["parser_handoff"],"INDEPENDENT_PARSER_HANDOFF")
    receipt={"status":"QI_V642_R2_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"sandbox_head":CUR_SB["head"],"sandbox_tree":CUR_SB["tree"],"sandbox_artifact_sha256":CUR_SB["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),"replayed_full_mcp_declaration_count":len(sandbox_axioms),"direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":16,"parent_full_mcp_declarations_replayed":25,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"error_warning_sorryAx":[0,0,0],"merge_authority":False,"scope":SCOPE,"staged_recovery":dep,"parser_handoff":sb["parser_handoff"]}
    for k,v in sb.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_","v642_r1_")) or k in ("historical_f125_concrete_transport","intrinsic_arbitrary_local_bicategory","arbitrary_endpoint_one_cell_descent","full_arbitrary_endpoint_hom_equivalence","arbitrary_endpoint_two_cell_descent","sitewise_factorization","strict_bicategory_isomorphism","both_strict_composites_identity","agrees_with_v639_descent","weak_bilimit","r1_failure","r1_failure_replayed","r1_success_axioms_preserved","r1_classification","exact_repair_occurrences","independent_prelean_failure","global_and_intrinsic_local_strict_precomposition","localization_and_descent_naturality_squares","strict_factorization_equivalence","test_source_identity_and_composition_at_full_bicategory_level","non_strict_legs"):receipt[k]=v
    receipt["v642_independent_initial_failure"]=failure
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
