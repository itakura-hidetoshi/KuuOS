#!/usr/bin/env python3
"""Independent runner: fresh exact v6.43 R1B Lean/MCP plus archived byte replay.
No merge authority, no new mathematical scope, no canonical cache relaxation.
"""
import argparse, hashlib, json, os, sys, tempfile, zipfile
from pathlib import Path

SB = {"run_id":47638893729,"job_id":146048454830,"artifact_id":15983749067,
      "artifact_digest":"3ff1dde0ee89e8643d85b05224ccf46fd85473b3f47d66457b7ed944450b9957",
      "artifact_size":4167495131,"head":"98ce1506888c8549553e4664bb6875bd76769487",
      "tree":"c674cb4e14c12a85e20030907ad89008902f9639"}
DIRECT = "a0b5341931747acf52f5ceb49eeb624b60284221795c8f0fe9fa4f0517a26d54"
IMPORT = "4e91473efc183d8fdf960b61f0a1e199687974ef1f5f66ce77ad7ae883ea0fcf"
NEW = ["scripts/qi_v643_r1b_independent.py",".github/workflows/qi-v643-r1b-independent.yml"]

def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","independent","fresh","out"):
        ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args()
    root,candidate,independent,fresh,out=(getattr(a,k).resolve() for k in ("root","candidate","independent","fresh","out"))
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(candidate/"scripts"));sys.path.insert(0,str(root))
    import qi_v643_r1b_sandbox as s
    from scripts import ci_verified_lean_project_cache_v1 as c
    p,r,need,save,sha=s.p,s.r,s.need,s.save,s.sha
    current=os.environ["GITHUB_SHA"]
    need(r.cmd(independent,"git","rev-parse","HEAD")==current and r.cmd(independent,"git","rev-parse","HEAD^")==SB["head"],"INDEPENDENT_HEAD")
    need(r.cmd(independent,"git","rev-parse",SB["head"]+"^{tree}")==SB["tree"],"INDEPENDENT_PARENT_TREE")
    need(sorted(r.cmd(independent,"git","diff","--name-status",SB["head"],current).splitlines())==sorted("A\t"+n for n in NEW),"INDEPENDENT_APPEND_ONLY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==SB["head"] and r.cmd(candidate,"git","rev-parse","HEAD^{tree}")==SB["tree"],"SANDBOX_CHECKOUT")
    need(r.cmd(root,"git","rev-parse","HEAD")==s.BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==s.TREE,"CANONICAL")
    need(int(os.environ["GITHUB_RUN_ID"])!=SB["run_id"],"DISTINCT_RUN")
    jobs=p.check_run(c,SB,".github/workflows/qi-v643-r1b-sandbox.yml",s.FAILED_R1["head"],"Replay v6.42 independent and failure evidence, recover seven bounded stages and evaluate full non-strict pseudofunctor candidate")
    save(out/"sandbox-job.json",jobs)
    need(c.MAX_ZIP==3*1024**3 and 0<SB["artifact_size"]<=5*1024**3,"EXACT_ARCHIVE_BOUND")
    def download(dest):
        req=c.Request(c.API+"/actions/artifacts/"+str(SB["artifact_id"])+"/zip",
            headers={"Authorization":"Bearer "+os.environ["GH_TOKEN"],"Accept":"application/vnd.github+json","User-Agent":"KuuOS-v643-independent"})
        try:
            with c.build_opener(c.NoRedirect()).open(req,timeout=45):
                raise c.Miss("evidence download did not redirect")
        except c.HTTPError as e:
            need(e.code in (301,302,303,307,308),"EVIDENCE_REDIRECT")
            url=e.headers["Location"];e.close()
        u=c.urlsplit(url)
        need(u.scheme=="https" and u.hostname and not u.username and not u.password,"EVIDENCE_URL")
        h=hashlib.sha256();size=0
        with c.urlopen(c.Request(url,headers={"User-Agent":"KuuOS-v643-independent"}),timeout=90) as stream:
            need(c.urlsplit(stream.geturl()).scheme=="https","EVIDENCE_HTTPS")
            with dest.open("xb") as f:
                for chunk in iter(lambda:stream.read(1024**2),b""):
                    size+=len(chunk);need(size<=SB["artifact_size"],"EVIDENCE_SIZE")
                    h.update(chunk);f.write(chunk)
        need(size==SB["artifact_size"] and h.hexdigest()==SB["artifact_digest"] and c.MAX_ZIP==3*1024**3,"EVIDENCE_BYTES")
    fnew=json.loads((fresh/"sandbox.json").read_text())
    source=(candidate/s.SOURCE).read_bytes()
    ds=p.inventory(source.decode(),643);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==31 and len(thms)==16,"INVENTORY")
    with tempfile.TemporaryDirectory(prefix="v643-independent-exact-sandbox-") as td:
        archive=Path(td)/"sandbox.zip";download(archive)
        with zipfile.ZipFile(archive) as z:
            members=z.namelist()
            need(len(members)==len(set(members)) and z.read("research-head.txt").decode().strip()==SB["head"],"ARCHIVE_SCOPE")
            def old(n): return z.read("validation/"+n)
            def oj(n): return json.loads(old(n))
            def nj(n): return json.loads((fresh/n).read_bytes())
            fold=oj("sandbox.json")
            for rec in (fold,fnew):
                need(rec["status"]=="QI_V643_R1B_SANDBOX_GREEN" and rec["validation_head"]==SB["head"] and rec["canonical_head"]==s.BASE and rec["canonical_tree"]==s.TREE and rec["canonical_cache"]==s.CACHE and rec["source_blob"]==s.BLOB and rec["source_sha256"]==s.SOURCE_SHA and rec["source_line_count"]==363 and rec["declaration_count"]==rec["direct_axiom_count"]==31 and rec["theorem_count"]==rec["mcp_theorem_count"]==16,"RECEIPT_SCOPE")
                need(rec["direct"]["passed"] and rec["lake_import"]["passed"] and rec["mcp"]["passed"] and rec["direct"]["exit_code"]==rec["lake_import"]["exit_code"]==0 and rec["mcp_errors"]==rec["mcp"]["errors"]==[] and rec["input_stable"] is True and rec["merge_authority"] is False and rec["independent_ci"] is False,"RECEIPT_RESULT")
                need(rec["direct"]["olean_sha256"]==DIRECT and rec["lake_import"]["olean_sha256"]==IMPORT and rec["parent_archive_bytes_verified"] and rec["parent_nested_failures_replayed"] and rec["parent_audit_count"]==12 and rec["parent_dependency_matches"]==988 and rec["local_dependency_count"]==989,"DEPENDENCY_AND_OLEAN")
                need(rec["v643_r1_prelean_failure"]["archive_bytes_verified"] and rec["v643_r1_prelean_failure"]["unobserved_declarations"]==31 and rec["exact_comparison_projection_all_sites"]==rec["arbitrary_weak_transformations_descent"]==rec["weak_bilimit"]=="NOT_CLAIMED","SCOPE_AND_FAILURE")
            need(old("candidate-source.lean")==source==(fresh/"candidate-source.lean").read_bytes() and hashlib.sha256(source).hexdigest()==s.SOURCE_SHA,"SOURCE_BYTES")
            for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","v643-r1-prelean-replay.json","parent-independent-inputs.json","parser-handoff.json"):
                need(oj(n)==nj(n),"REPLAY:"+n)
                (out/("sandbox-"+n)).write_bytes(old(n))
            need(oj("inputs-before.json")==oj("inputs-after-direct.json")==oj("inputs-after-mcp.json"),"STABLE_ARCHIVE")
            need(old("v643-r1-prelean-retained.zip")==(fresh/"v643-r1-prelean-retained.zip").read_bytes() and old("v643-r1-prelean-job.log")==(fresh/"v643-r1-prelean-job.log").read_bytes(),"FAILURE_BYTES")
            rows=fold["direct"]["axioms"]
            need(set(rows)==set(names) and rows==fnew["direct"]["axioms"]==fold["lake_import"]["axioms"]==fnew["lake_import"]["axioms"]==fold["mcp"]["full_diagnostic_axioms"]==fnew["mcp"]["full_diagnostic_axioms"],"ALL_AXIOM_SETS")
            for log in ("module/direct.log","module/import-audit.log"):
                for raw in (old(log),(fresh/log).read_bytes()):
                    ax,issues=r.audit(raw.decode(),s.NS,names)
                    need(ax==rows and issues==[],"RAW_LEAN_AUDIT:"+log)
            for get in (oj,nj):
                d=r.structured(get("module/mcp-diagnostics-full.json"))
                need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"RAW_MCP_FULL")
                ax,issues=r.audit("\n".join(x["message"] for x in d["items"]),s.NS,names)
                need(ax==rows and issues==[],"RAW_MCP_AXIOMS")
                for i,n in enumerate(thms):
                    ans=r.structured(get(f"module/mcp-verify-{i:02d}.json"))
                    need(ans.get("warnings")==[] and r.normalized(ans.get("axioms"))==rows[n],"RAW_MCP_THEOREM:"+n)
            need(fold["mcp"]["axioms"]==fnew["mcp"]["axioms"]=={n:rows[n] for n in thms},"THEOREM_ROWS")
            need(old("module/candidate.olean")==(fresh/"module/candidate.olean").read_bytes() and sha(fresh/"module/candidate.olean")==DIRECT,"DIRECT_OLEAN_EXACT_BYTES")
            ole=root/".lake/build/lib/lean"/(p.module(s.SOURCE).replace(".","/")+".olean")
            need(sha(ole)==IMPORT,"IMPORT_OLEAN_SHA256")
            save(out/"sandbox-replay.json",{"artifact":SB,"archive_bytes_verified":True,"original_archive_retained_at_source":True,"direct_axioms":rows,"mcp_axioms":fold["mcp"]["axioms"],"direct_olean_sha256":DIRECT,"lake_import_olean_sha256":IMPORT,"source_bytes_equal":True,"failure_bytes_equal":True,"input_snapshots_equal":True})
            (out/"sandbox-receipt.json").write_bytes(old("sandbox.json"))
    receipt={"status":"QI_V643_R1B_INDEPENDENT_LEAN_GREEN","validation_head":current,"validation_tree":r.cmd(independent,"git","rev-parse","HEAD^{tree}"),"canonical_head":s.BASE,"canonical_tree":s.TREE,"source":s.SOURCE,"source_blob":s.BLOB,"source_sha256":s.SOURCE_SHA,"sandbox":SB,"independent_run_id":int(os.environ["GITHUB_RUN_ID"]),"independent_run_attempt":int(os.environ["GITHUB_RUN_ATTEMPT"]),"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":17,"replayed_full_mcp_declaration_count":31,"replayed_actual_mcp_audit_count":16,"direct_audit_count":31,"axioms":rows,"mcp_axioms":fnew["mcp"]["axioms"],"direct_olean_bytes_equal":True,"lake_import_olean_sha256_equal":True,"direct_olean_sha256":DIRECT,"lake_import_olean_sha256":IMPORT,"input_stable":True,"r1_failure_replayed":True,"parent_nested_failures_replayed":True,"error_warning_sorryAx":[0,0,0],"scope":fnew["scope"],"exact_comparison_projection_all_sites":"NOT_CLAIMED","arbitrary_weak_transformations_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","merge_authority":False}
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
