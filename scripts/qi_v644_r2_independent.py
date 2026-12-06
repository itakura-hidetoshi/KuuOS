#!/usr/bin/env python3
"""Fresh v6.44 R2 runner with exact archived Sandbox replay. No merge authority."""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path

SB = {"run_id":47653533589,"job_id":146094687452,"artifact_id":15990173240,
      "artifact_digest":"07231a2ad0d0f51938cc55b9a6a400433eafd1402108e14d0374479efc507560",
      "artifact_size":4174275803,"head":"27bc6d5d2668fd45207ab306eed4b0ae1d299519",
      "tree":"5464cf90057528a13d09111c16eb1c4667916f34"}
DIRECT="0676a5230200d4a9564c11d6f985185fbdb9a15cf41e5d863bfe3f27879ff866"
IMPORT="411e1553751602f23810d342ff71b98dffabb6a96f47836ff0de9c328dac90b5"
NEW=["scripts/qi_v644_r2_independent.py",".github/workflows/qi-v644-r2-independent.yml"]
STAGES=[32,1,1,1,1,1,1,1]
SCOPE="GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_PSEUDOFUNCTOR_FACTORIZATION"
F125="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS"

def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","history","independent","fresh","out"):
        ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args()
    root,candidate,history,independent,fresh,out=(getattr(a,k).resolve() for k in ("root","candidate","history","independent","fresh","out"))
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(history/"scripts"))
    sys.path.insert(0,str(candidate/"scripts"))
    sys.path.insert(0,str(root))
    import qi_v644_r2_sandbox as s
    import qi_v643_r1b_sandbox as prev
    from scripts import ci_verified_lean_project_cache_v1 as c
    p,r,need,save,sha=prev.p,prev.r,prev.need,prev.save,prev.sha
    current=os.environ["GITHUB_SHA"]
    need(r.cmd(independent,"git","rev-parse","HEAD")==current and r.cmd(independent,"git","rev-parse","HEAD^")==SB["head"],"INDEPENDENT_HEAD")
    need(r.cmd(independent,"git","rev-parse",SB["head"]+"^{tree}")==SB["tree"],"INDEPENDENT_PARENT_TREE")
    need(sorted(r.cmd(independent,"git","diff","--name-status",SB["head"],current).splitlines())==sorted("A\t"+n for n in NEW),"INDEPENDENT_APPEND_ONLY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==SB["head"] and r.cmd(candidate,"git","rev-parse","HEAD^{tree}")==SB["tree"],"SANDBOX_CHECKOUT")
    need(r.cmd(root,"git","rev-parse","HEAD")==s.BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==s.TREE,"CANONICAL")
    need(int(os.environ["GITHUB_RUN_ID"])!=SB["run_id"],"DISTINCT_RUN")
    art=c.api("actions/artifacts/"+str(SB["artifact_id"]))
    run=c.api("actions/runs/"+str(SB["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==SB["artifact_id"] and art["digest"]=="sha256:"+SB["artifact_digest"] and art["size_in_bytes"]==SB["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SB["run_id"] and w["head_sha"]==SB["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_ARTIFACT_SCOPE")
    need(run["head_sha"]==SB["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v644-r2-sandbox.yml","SANDBOX_RUN")
    gc=c.api("git/commits/"+SB["head"])
    need(gc["tree"]["sha"]==SB["tree"] and [x["sha"] for x in gc["parents"]]==[s.BASE],"SANDBOX_TREE")
    jobs=c.api("actions/runs/"+str(SB["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"SANDBOX_JOB_COUNT")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==SB["job_id"] and j["head_sha"]==SB["head"] and j["conclusion"]=="success","SANDBOX_JOB")
    need(all(steps[x]=="success" for x in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Replay v6.44 R1 failures and v6.43 independent evidence, recover eight bounded stages and evaluate repaired factorization","Retain evidence including all failures")),"SANDBOX_STEPS")
    save(out/"sandbox-job.json",jobs)
    fnew=json.loads((fresh/"sandbox.json").read_text())
    source=(candidate/s.SOURCE).read_bytes()
    ds=p.inventory(source.decode(),644);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==18 and len(thms)==14,"INVENTORY")
    need(len(source.decode().splitlines())==258 and r.blob(source)==s.BLOB and hashlib.sha256(source).hexdigest()==s.SOURCE_SHA,"SOURCE_IDENTITY")
    with tempfile.TemporaryDirectory(prefix="v644-independent-exact-sandbox-") as td:
        archive=Path(td)/"sandbox.zip"
        s.download_exact(c,archive,need,SB)
        with zipfile.ZipFile(archive) as z:
            members=z.namelist()
            need(len(members)==len(set(members)) and z.read("research-head.txt").decode().strip()==SB["head"],"ARCHIVE_SCOPE")
            def old(n):return z.read("validation/"+n)
            def oj(n):return json.loads(old(n))
            def nj(n):return json.loads((fresh/n).read_bytes())
            fold=oj("sandbox.json")
            for rec in (fold,fnew):
                need(rec["status"]=="QI_V644_R2_SANDBOX_GREEN" and rec["validation_head"]==SB["head"] and rec["canonical_head"]==s.BASE and rec["canonical_tree"]==s.TREE and rec["canonical_cache"]==json.loads(os.environ["QI_V644_CACHE_EXPECTED"]) and rec["source_blob"]==s.BLOB and rec["source_sha256"]==s.SOURCE_SHA and rec["source_line_count"]==258 and rec["declaration_count"]==rec["direct_axiom_count"]==18 and rec["theorem_count"]==rec["mcp_theorem_count"]==14,"RECEIPT_SCOPE")
                need(rec["direct"]["passed"] and rec["lake_import"]["passed"] and rec["mcp"]["passed"] and rec["direct"]["exit_code"]==rec["lake_import"]["exit_code"]==0 and rec["mcp_errors"]==rec["mcp"]["errors"]==[] and rec["input_stable"] is True and rec["merge_authority"] is False and rec["independent_ci"] is False,"RECEIPT_RESULT")
                need(rec["direct"]["olean_sha256"]==DIRECT and rec["lake_import"]["olean_sha256"]==IMPORT and rec["parent_archive_bytes_verified"] and rec["parent_nested_failures_replayed"] and rec["parent_audit_count"]==31 and rec["parent_dependency_matches"]==989 and rec["local_dependency_count"]==990 and rec["parent_independent_evidence"]==s.E and rec["parent_actual_mcp_receipts_replayed"]==16 and rec["parent_full_mcp_declarations_replayed"]==31,"DEPENDENCY_AND_OLEAN")
                need(rec["v644_r1_failure_replayed"] is True and rec["v644_r1_success_axioms_preserved"] is True and rec["v644_r1_replay"]["archive_bytes_verified"] is True and rec["v644_r1_replay"]["exact_three_repairs"] is True and rec["v644_r1_replay"]["artifact"]==s.R1,"R1_REPLAY")
                need(rec["scope"]==SCOPE and rec["exact_comparison_projection_all_sites"]==rec["unique_pseudofunctor_descent"]==rec["object_type_equivalence"]=="PROVED" and rec["arbitrary_weak_transformations_descent"]==rec["weak_bilimit"]==rec["hyperdescent"]=="NOT_CLAIMED" and rec["historical_f125_concrete_transport"]==F125,"SCOPE")
                st=rec["staged_recovery"]
                need(st["stage_affected_counts"]==STAGES and st["exit_code"]==0 and st["staged_recovery"] is True and st["source_stable"] is True and st["unexpected_project_rebuilds"]==st["changed_reusable_oleans"]==st["remaining_missing"]==[],"EIGHT_STAGE_RECOVERY")
            need(old("candidate-source.lean")==source==(fresh/"candidate-source.lean").read_bytes(),"SOURCE_BYTES")
            for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","v644-r1-replay.json","v644-r1-sandbox.json","v644-r1-inputs.json","v644-r1-declaration-observations.json","parent-independent.json","parent-independent-inputs.json","parser-handoff.json"):
                need(oj(n)==nj(n),"REPLAY:"+n)
                (out/("sandbox-"+n)).write_bytes(old(n))
            need(oj("inventory.json")==ds and oj("inputs-before.json")==oj("inputs-after-direct.json")==oj("inputs-after-mcp.json"),"STABLE_ARCHIVE")
            for n in ("v644-r1-direct.log","v644-r1-source.lean","v644-r1-mcp-diagnostics-full.json",*(f"v644-r1-mcp-verify-{i:02d}.json" for i in range(14))):
                need(old(n)==(fresh/n).read_bytes(),"R1_RAW_BYTES:"+n)
            # Stream the nested multi-GB ZIP without retaining another uploaded copy.
            n="v643-independent-retained.zip"
            digest=hashlib.sha256();size=0
            with z.open("validation/"+n) as f:
                for chunk in iter(lambda:f.read(1024**2),b""):
                    size+=len(chunk);need(size<=s.E["artifact_size"],"PARENT_SIZE")
                    digest.update(chunk)
            need(size==(fresh/n).stat().st_size==s.E["artifact_size"] and digest.hexdigest()==sha(fresh/n)==s.E["artifact_digest"],"PARENT_ARCHIVE_EXACT")
            rows=fold["direct"]["axioms"]
            need(set(rows)==set(names) and rows==fnew["direct"]["axioms"]==fold["lake_import"]["axioms"]==fnew["lake_import"]["axioms"]==fold["mcp"]["full_diagnostic_axioms"]==fnew["mcp"]["full_diagnostic_axioms"],"ALL_AXIOM_SETS")
            need(all(set(v)<={"Classical.choice","Quot.sound","propext"} for v in rows.values()) and all(rows[n]==a for n,a in s.R1_ROWS.items()),"STANDARD_AXIOMS_AND_R1")
            for log in ("module/direct.log","module/import-audit.log"):
                for raw in (old(log),(fresh/log).read_bytes()):
                    ax,issues=r.audit(raw.decode(),s.NS,names)
                    need(ax==rows and issues==[] and not re.search(p.SEVERITY,raw.decode()),"RAW_LEAN_AUDIT:"+log)
            for raw in (old("module/lake-import.log"),(fresh/"module/lake-import.log").read_bytes()):
                need(not re.search(p.SEVERITY,raw.decode()),"RAW_LAKE")
            for get in (oj,nj):
                d=r.structured(get("module/mcp-diagnostics-full.json"))
                need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"RAW_MCP_FULL")
                ax,issues=r.audit("\n".join(x["message"] for x in d["items"]),s.NS,names)
                need(ax==rows and issues==[],"RAW_MCP_AXIOMS")
                for i,n in enumerate(thms):
                    ans=r.structured(get(f"module/mcp-verify-{i:02d}.json"))
                    need(ans.get("warnings")==[] and r.normalized(ans.get("axioms"))==rows[n],"RAW_MCP_THEOREM:"+n)
            need(fold["mcp"]["axioms"]==fnew["mcp"]["axioms"]=={n:rows[n] for n in thms},"THEOREM_ROWS")
            need(old("module/candidate.olean")== (fresh/"module/candidate.olean").read_bytes() and sha(fresh/"module/candidate.olean")==DIRECT,"DIRECT_OLEAN_EXACT_BYTES")
            ole=root/".lake/build/lib/lean"/(p.module(s.SOURCE).replace(".","/")+".olean")
            need(sha(ole)==IMPORT,"IMPORT_OLEAN_SHA256")
            save(out/"sandbox-replay.json",{"artifact":SB,"archive_bytes_verified":True,"original_archive_retained_at_source":True,"direct_axioms":rows,"mcp_axioms":fold["mcp"]["axioms"],"direct_olean_sha256":DIRECT,"lake_import_olean_sha256":IMPORT,"source_bytes_equal":True,"failure_bytes_equal":True,"input_snapshots_equal":True,"nested_parent_archive_digest_equal":True})
            (out/"sandbox-receipt.json").write_bytes(old("sandbox.json"))
    receipt={"status":"QI_V644_R2_INDEPENDENT_LEAN_GREEN","validation_head":current,"validation_tree":r.cmd(independent,"git","rev-parse","HEAD^{tree}"),"canonical_head":s.BASE,"canonical_tree":s.TREE,"source":s.SOURCE,"source_blob":s.BLOB,"source_sha256":s.SOURCE_SHA,"sandbox":SB,"independent_run_id":int(os.environ["GITHUB_RUN_ID"]),"independent_run_attempt":int(os.environ["GITHUB_RUN_ATTEMPT"]),"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":15,"replayed_full_mcp_declaration_count":18,"replayed_actual_mcp_audit_count":14,"direct_audit_count":18,"axioms":rows,"mcp_axioms":fnew["mcp"]["axioms"],"direct_olean_bytes_equal":True,"lake_import_olean_sha256_equal":True,"direct_olean_sha256":DIRECT,"lake_import_olean_sha256":IMPORT,"input_stable":True,"r1_failure_replayed":True,"parent_nested_failures_replayed":True,"error_warning_sorryAx":[0,0,0],"scope":SCOPE,"exact_comparison_projection_all_sites":"PROVED","unique_pseudofunctor_descent":"PROVED","object_type_equivalence":"PROVED","arbitrary_weak_transformations_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":F125,"merge_authority":False}
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0

if __name__=="__main__":
    sys.exit(main())
