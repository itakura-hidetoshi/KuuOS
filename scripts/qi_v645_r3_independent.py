#!/usr/bin/env python3
"""Independent Qi v6.45 R3 exact archive replay and fresh evaluation. No merge authority."""
import argparse, hashlib, json, os, re, subprocess, sys, tempfile, zipfile
from pathlib import Path

HEAD="dc71493d32b1f521595791d7a2745b54f0dcc998"
TREE="089d66cbf70630b14649acf558199954e9d20806"
SOURCE_SHA="df73906a16f5d84560f003be206fa30e7ea7ebc8906ed396127d97fa82bdba94"
DIRECT="16bf8ad8457e7d89dc5e0ef877249d40a4058409a0a496a495a9e3092481debb"
IMPORT="f519e740d65d74632cbb9b14a0ec8cf63bd71ca89ccb1d4485af72aba53442d5"
RUN=47715043874
JOB=146289236318
ART={"artifact_id":16016876896,"artifact_digest":"1936880e19cf00e305c8a3288430906969fde552596d59bee18d29ee225de4b8","artifact_size":4191240606}
R2_WRAP={"artifact_id":16015914441,"artifact_digest":"fbf1b9de7cfb0673056477753c166dbe34a0487174f6bce3e622b9ddae81f82b","artifact_size":4182177825}
NEW={"scripts/qi_v645_r3_independent.py",".github/workflows/qi-v645-r3-independent.yml"}
STEPS=("Verify fixed input blobs and syntax of harness","Verify v6.45 exact candidate and unchanged parent harnesses","Reject undefined names and exercise actual tempfile binding before dependency restoration","Restore exact certified main project cache","Replay fixed v6.44 and v6.45 R1 and R2 failure archives and evaluate all declarations","Verify separate retained R2 evidence exists on success","Retain evidence including all failures","Retain exact R2 archive as separate bounded evidence")
FILES=("sandbox.json","candidate-source.lean","inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","canonical-switch.json","v645-r1-replay.json","v645-r2-replay.json","v645-r1-receipt.json","v645-r1-inputs.json","v645-r1-declaration-observations.json","v645-r1-mcp-diagnostics-full.json","v645-r1-direct.log","v645-r1-source.lean","v645-r2-execution.log","v645-r1-archive-retention.json","module/direct.log","module/import-audit.log","module/lake-import.log","module/candidate.olean","module/declaration-observations.json","module/mcp-diagnostics-full.json",*(f"module/mcp-verify-{i:02d}.json" for i in range(8)))

def need(b,m):
    if not b:
        raise RuntimeError(m)

def sha(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f,"sha256").hexdigest()

def read(path):
    return json.loads(path.read_bytes())

def save(path,obj):
    path.write_text(json.dumps(obj,sort_keys=True,ensure_ascii=False)+"\n")

def git(path,*args):
    return subprocess.check_output(["git",*args],cwd=path,text=True).strip()

def stream_member(z,n,e):
    h=hashlib.sha256();size=0
    with z.open(n) as f:
        for chunk in iter(lambda:f.read(1024**2),b""):
            size+=len(chunk);need(size<=e["artifact_size"],"NESTED_SIZE:"+n);h.update(chunk)
    need(size==e["artifact_size"] and h.hexdigest()==e["artifact_digest"],"NESTED_BYTES:"+n)
    return {"size":size,"sha256":h.hexdigest()}

def metadata(c,e):
    a=c.api("actions/artifacts/"+str(e["artifact_id"]))
    w=a["workflow_run"]
    need(a["id"]==e["artifact_id"] and a["size_in_bytes"]==e["artifact_size"] and a["digest"]=="sha256:"+e["artifact_digest"] and a["expired"] is False,"ARTIFACT_IDENTITY")
    need(w["id"]==RUN and w["head_sha"]==HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"ARTIFACT_SCOPE")
    return a

def validate(folder,v,p,r,names,thms,source):
    rec=read(folder/"sandbox.json")
    need(rec["status"]=="QI_V645_R3_SANDBOX_GREEN" and rec["validation_head"]==HEAD and rec["canonical_head"]==v.BASE and rec["canonical_tree"]==v.TREE and rec["source_blob"]==v.BLOB and rec["source_sha256"]==SOURCE_SHA and rec["source_line_count"]==216,"RECEIPT_SCOPE")
    need(rec["declaration_count"]==rec["direct_axiom_count"]==16 and rec["theorem_count"]==rec["mcp_theorem_count"]==8 and rec["parent_audit_count"]==18 and rec["parent_dependency_matches"]==rec["local_dependency_count"]==991,"AUDIT_COUNTS")
    need(rec["direct"]["passed"] and rec["lake_import"]["passed"] and rec["mcp"]["passed"] and rec["direct"]["exit_code"]==rec["lake_import"]["exit_code"]==0 and rec["mcp_errors"]==rec["mcp"]["errors"]==[] and rec["input_stable"] is True and rec["merge_authority"] is False and rec["independent_ci"] is False,"RECEIPT_RESULT")
    need(rec["parent_archive_bytes_verified"] and rec["parent_nested_failures_replayed"] and rec["v645_r1_failure_replayed"] and rec["v645_r1_success_axioms_preserved"] and rec["v645_r2_failure_replayed"] and rec["v645_r1_replay"]["archive_bytes_verified"] and rec["v645_r2_replay"]["archive_bytes_verified"] and rec["v645_r2_replay"]["zip_crc_verified"],"FAILURE_REPLAY")
    need(rec["scope"]=="GENUINE_C60_EXACT_INCIDENCE_NON_STRICT_FIXED_ENDPOINT_STRONG_TRANSFORMATION_DESCENT" and rec["strong_transformation_exists_unique"]=="PROVED" and all(rec[k]=="NOT_CLAIMED" for k in ("modification_descent","arbitrary_weak_transition_descent","weak_bilimit","hyperdescent")) and rec["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","SCOPE")
    need((folder/"candidate-source.lean").read_bytes()==source and sha(folder/"candidate-source.lean")==SOURCE_SHA and r.blob(source)==v.BLOB,"SOURCE")
    need(rec["direct"]["olean_sha256"]==DIRECT and rec["lake_import"]["olean_sha256"]==IMPORT and sha(folder/"module/candidate.olean")==DIRECT,"OLEAN")
    rows=rec["direct"]["axioms"]
    need(set(rows)==set(names) and rows==rec["lake_import"]["axioms"]==rec["mcp"]["full_diagnostic_axioms"] and all(set(x)<={"Classical.choice","Quot.sound","propext"} for x in rows.values()),"AXIOM_SETS")
    need(rec["mcp"]["axioms"]=={n:rows[n] for n in thms},"THEOREM_ROWS")
    for log in ("module/direct.log","module/import-audit.log"):
        raw=(folder/log).read_text()
        ax,issues=r.audit(raw,v.NS,names)
        need(ax==rows and issues==[] and not re.search(p.SEVERITY,raw),"RAW_LEAN:"+log)
    need(not re.search(p.SEVERITY,(folder/"module/lake-import.log").read_text()),"RAW_LAKE")
    d=r.structured(read(folder/"module/mcp-diagnostics-full.json"))
    need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"RAW_MCP_FULL")
    ax,issues=r.audit("\n".join(x["message"] for x in d["items"]),v.NS,names)
    need(ax==rows and issues==[],"RAW_MCP_AXIOMS")
    observations=read(folder/"module/declaration-observations.json")
    need(len(observations)==16 and [x["name"] for x in observations]==names and all(x["print_observed"] and x["direct"]==x["mcp"]=="standard_axioms_observed" and x["local_diagnostics"]==[] for x in observations),"DECLARATION_OBSERVATIONS")
    for i,n in enumerate(thms):
        ans=r.structured(read(folder/f"module/mcp-verify-{i:02d}.json"))
        need(ans.get("warnings")==[] and r.normalized(ans.get("axioms"))==rows[n],"RAW_MCP_THEOREM:"+n)
    a=read(folder/"inputs-before.json")
    need(a==read(folder/"inputs-after-direct.json")==read(folder/"inputs-after-mcp.json") and len(a["local_dependencies"])==991,"INPUT_STABILITY")
    d=read(folder/"input-stability-differences.json")
    need(d["before_to_direct"]==d["direct_to_mcp"]==[] and d["direct_olean_before_mcp"]==d["direct_olean_after_mcp"]==DIRECT and d["import_olean_before_mcp"]==d["import_olean_after_mcp"]==IMPORT,"OLEAN_STABILITY")
    return rec

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument("phase",choices=("preflight","compare"))
    ap.add_argument("--proof",type=Path,required=True)
    ap.add_argument("--fresh",type=Path,required=True)
    a=ap.parse_args()
    proof=a.proof.resolve(); fresh=a.fresh.resolve()
    root=Path("canonical").resolve(); submission=Path("submission").resolve()
    current=Path("independent_current").resolve()
    for path in ("history/scripts","candidate/scripts","submission/scripts","canonical"):
        sys.path.insert(0,str(Path(path).resolve()))
    import qi_v645_r3_sandbox as v
    import qi_v644_r2_sandbox as old
    import qi_v643_r1b_sandbox as s
    from scripts import ci_verified_lean_project_cache_v1 as c
    p,r=s.p,s.r
    now=os.environ["GITHUB_SHA"]
    need(int(os.environ["GITHUB_RUN_ID"])!=RUN and git(current,"rev-parse","HEAD")==now and git(current,"rev-parse","HEAD^")==HEAD and git(current,"rev-parse",HEAD+"^{tree}")==TREE,"INDEPENDENT_HEAD")
    need(set(git(current,"diff","--name-status",HEAD,now).splitlines())=={"A\t"+x for x in NEW},"INDEPENDENT_APPEND_ONLY")
    need(git(submission,"rev-parse","HEAD")==HEAD and git(submission,"rev-parse","HEAD^{tree}")==TREE and git(submission,"rev-parse","HEAD^")==v.BASE,"FIXED_R3")
    source=(submission/v.SOURCE).read_bytes()
    ds=p.inventory(source.decode(),645);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==16 and len(thms)==8,"INVENTORY")
    archived=proof/"archived"
    if a.phase=="preflight":
        proof.mkdir(exist_ok=False,parents=True);archived.mkdir()
        run=c.api("actions/runs/"+str(RUN))
        need(run["head_sha"]==HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v645-r3-sandbox.yml","R3_RUN")
        jobs=c.api("actions/runs/"+str(RUN)+"/attempts/1/jobs?per_page=100")
        need(jobs["total_count"]==len(jobs["jobs"])==1,"R3_JOB_COUNT")
        j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
        need(j["id"]==JOB and j["head_sha"]==HEAD and j["conclusion"]=="success" and all(steps.get(x)=="success" for x in STEPS),"R3_JOB")
        save(proof/"sandbox-job.json",jobs)
        save(proof/"artifact-metadata.json",[metadata(c,ART),metadata(c,R2_WRAP)])
        with tempfile.TemporaryDirectory(prefix="v645-independent-archives-",dir=proof.parent) as td:
            archive=Path(td)/"r3.zip"
            old.download_exact(c,archive,need,ART)
            with zipfile.ZipFile(archive) as z:
                members=z.namelist()
                need(len(members)==len(set(members)) and z.read("research-head.txt").decode().strip()==HEAD and z.testzip() is None,"R3_ARCHIVE_SCOPE_CRC")
                r1=stream_member(z,"v645/v645-r1-retained.zip",v.R1)
                for n in FILES:
                    dst=archived/n;dst.parent.mkdir(parents=True,exist_ok=True)
                    with dst.open("xb") as f:f.write(z.read("v645/"+n))
            archive.unlink()
            archive=Path(td)/"r2-wrap.zip"
            old.download_exact(c,archive,need,R2_WRAP)
            with zipfile.ZipFile(archive) as z:
                need(z.namelist()==["v645-r2-retained.zip"] and z.testzip() is None,"R2_WRAPPER_CRC")
                r2=stream_member(z,"v645-r2-retained.zip",v.R2)
        rec=validate(archived,v,p,r,names,thms,source)
        need(read(archived/"inventory.json")==ds,"ARCHIVED_INVENTORY")
        save(proof/"preflight.json",{"status":"QI_V645_R3_INDEPENDENT_ARCHIVE_PREFLIGHT_GREEN","head":now,"candidate_head":HEAD,"run_id":int(os.environ["GITHUB_RUN_ID"]),"r3":ART,"r2_wrapper":R2_WRAP,"r1_inner":r1,"r2_inner":r2,"archive_bytes_verified":True,"zip_crc_verified":True,"archived_raw_mcp_declarations":16,"archived_raw_mcp_theorems":8,"axioms":rec["direct"]["axioms"]})
        print((proof/"preflight.json").read_text(),flush=True)
        return
    pre=read(proof/"preflight.json")
    need(pre["status"]=="QI_V645_R3_INDEPENDENT_ARCHIVE_PREFLIGHT_GREEN" and pre["head"]==now and pre["run_id"]==int(os.environ["GITHUB_RUN_ID"]),"PREFLIGHT_BINDING")
    before=validate(archived,v,p,r,names,thms,source)
    after=validate(fresh,v,p,r,names,thms,source)
    need(before["direct"]["axioms"]==after["direct"]["axioms"]==pre["axioms"],"INDEPENDENT_AXIOMS")
    for n in ("inventory.json","inputs-before.json","inputs-after-direct.json","inputs-after-mcp.json","input-stability-differences.json","canonical-switch.json","v645-r1-replay.json","v645-r2-replay.json","v645-r1-receipt.json","v645-r1-inputs.json","v645-r1-declaration-observations.json","v645-r1-mcp-diagnostics-full.json","v645-r1-archive-retention.json","module/declaration-observations.json"):
        need(read(archived/n)==read(fresh/n),"REPLAY:"+n)
    for n in ("candidate-source.lean","v645-r1-direct.log","v645-r1-source.lean","v645-r2-execution.log","module/candidate.olean"):
        need((archived/n).read_bytes()==(fresh/n).read_bytes(),"REPLAY_BYTES:"+n)
    need(sha(fresh/"v645-r1-retained.zip")==v.R1["artifact_digest"] and (fresh/"v645-r1-retained.zip").stat().st_size==v.R1["artifact_size"],"FRESH_R1_BYTES")
    retained=fresh.parent.parent/"qi-v645-r3-r2-retained"/"v645-r2-retained.zip"
    need(sha(retained)==v.R2["artifact_digest"] and retained.stat().st_size==v.R2["artifact_size"],"FRESH_R2_BYTES")
    ole=root/".lake/build/lib/lean"/(p.module(v.SOURCE).replace(".","/")+".olean")
    need(sha(ole)==IMPORT and git(root,"rev-parse","HEAD")==v.BASE,"FRESH_IMPORT_OLEAN")
    rec={"status":"QI_V645_R3_INDEPENDENT_LEAN_GREEN","validation_head":now,"validation_tree":git(current,"rev-parse","HEAD^{tree}"),"candidate_head":HEAD,"candidate_tree":TREE,"canonical_head":v.BASE,"canonical_tree":v.TREE,"source_blob":v.BLOB,"source_sha256":SOURCE_SHA,"independent_run_id":int(os.environ["GITHUB_RUN_ID"]),"independent_run_attempt":int(os.environ["GITHUB_RUN_ATTEMPT"]),"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":9,"direct_audit_count":16,"replayed_full_mcp_declaration_count":16,"replayed_actual_mcp_audit_count":8,"axioms":after["direct"]["axioms"],"mcp_axioms":after["mcp"]["axioms"],"direct_olean_bytes_equal":True,"lake_import_olean_sha256_equal":True,"direct_olean_sha256":DIRECT,"lake_import_olean_sha256":IMPORT,"input_stable":True,"parent_dependency_matches":991,"r1_failure_replayed":True,"r2_failure_replayed":True,"parent_nested_failures_replayed":True,"archive_bytes_verified":True,"zip_crc_verified":True,"error_warning_sorryAx":[0,0,0],"scope":after["scope"],"modification_descent":"NOT_CLAIMED","arbitrary_weak_transition_descent":"NOT_CLAIMED","weak_bilimit":"NOT_CLAIMED","hyperdescent":"NOT_CLAIMED","historical_f125_concrete_transport":after["historical_f125_concrete_transport"],"merge_authority":False}
    save(proof/"independent.json",rec);print(json.dumps(rec,sort_keys=True),flush=True)

if __name__=="__main__":
    main()
