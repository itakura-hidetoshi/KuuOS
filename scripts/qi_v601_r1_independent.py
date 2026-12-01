#!/usr/bin/env python3
"""Qi v6.01 R1: independent fresh Lean and exact sandbox receipt replay.
No theorem mutation, no new MCP claim, no Governance or merge authority.
"""
import argparse
import json
import os
from pathlib import Path
import subprocess
import sys
import time
import zipfile
import qi_v601_r1_sandbox as r1

HEAD="d3e8eaaf7e1b9c865146881191d75af7f5871107"
BRANCH="validation/qi-v601-r1-20261201"
RUN=46619205772
JOB=142544180044
ARTIFACT=15472352116
ARCHIVE_SHA="7bf9ed8f995a86ed8fad1c3d24008f849311db0f75f701836db1bf74516d7e82"
ARCHIVE_SIZE=245987
SOURCE_SHA="cf4bed1907e573ef02dceaa0d90e6e1553373b2b781325358989cc65d17deff9"
DIRECT_SHA="f132c0c2077970f46115832c1639e872e7744fa542dd8079b2cbf6662fbe3a43"
SANDBOX_SHA="8b89cc11282a31c6bebf80f1c6aaf31e9effe861e953c2c87a86f89c8329b664"
OLEAN_SHA="27b132e428ee69cd623bb945f6492c81e8f843ef9605874a52fe656275c72bca"
PARENT_SHA="5de1808f48022482cc16c8761c3a3dc0e743b1916a91ed01fb2e4c79876c9cfa"
need,sha,blob,save=r1.need,r1.sha,r1.blob,r1.save

def load(p):
    return json.loads(p.read_bytes())

def replay(root,out,raw,names,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    a=cache.api("actions/artifacts/"+str(ARTIFACT))
    w=a["workflow_run"]
    need(a["id"]==ARTIFACT and a["name"]=="qi-v601-r1-sandbox-46619205772-1"
         and a["expired"] is False and a["size_in_bytes"]==ARCHIVE_SIZE
         and a["digest"]=="sha256:"+ARCHIVE_SHA and w["id"]==RUN
         and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID
         and w["head_sha"]==HEAD and w["head_branch"]==BRANCH,"ARTIFACT_IDENTITY")
    run=cache.api("actions/runs/"+str(RUN))
    need(run["id"]==RUN and run["head_sha"]==HEAD and run["head_branch"]==BRANCH
         and run["run_attempt"]==1 and run["status"]=="completed" and run["conclusion"]=="success"
         and run["path"].split("@",1)[0]==".github/workflows/qi-v601-r1-sandbox.yml"
         and run["repository"]["id"]==run["head_repository"]["id"]==cache.REPO_ID,"RUN_IDENTITY")
    jobs=cache.api("actions/runs/"+str(RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==JOB and j["head_sha"]==HEAD and j["status"]=="completed"
         and j["conclusion"]=="success","JOB_IDENTITY")
    ss={s["name"]:s for s in j["steps"]}
    for s in ("Bind candidate and frozen canonical input",
              "If current artifact is unavailable inherit exact prior base via verified additive merge",
              "Require verified dependencies and unchanged canonical source",
              "Direct pinned Lean and actual MCP on new v6.01 source",
              "Retain all evidence including failures"):
        need(ss[s]["status"]=="completed" and ss[s]["conclusion"]=="success","STEP:"+s)
    archive=out/"source-bound-sandbox.zip"
    cache.download_zip({"artifact_id":ARTIFACT,"artifact_digest":ARCHIVE_SHA,
                        "artifact_size":ARCHIVE_SIZE},archive)
    retained=out/"sandbox-retained";retained.mkdir()
    expected={"base-overlay.json","base-overlay.log","canonical-cache.log"}
    expected|={"validation/"+n for n in ("candidate.olean","dependency.log","direct.json",
                  "direct.log","mcp-initialize.json","mcp-diagnostics-error.json",
                  "mcp-diagnostics-warning.json","sandbox.json")}
    expected|={f"validation/mcp-verify-{i:02d}.json" for i in range(len(thms))}
    with zipfile.ZipFile(archive) as z:
        rows=z.infolist()
        need(len(rows)==len(expected) and {x.filename for x in rows}==expected,"ARCHIVE_INVENTORY")
        for x in rows:
            need(not x.is_dir() and 0<x.file_size<=6*1024*1024,"MEMBER_SIZE")
            dest=retained/x.filename;dest.parent.mkdir(parents=True,exist_ok=True)
            dest.write_bytes(z.read(x))
    v=retained/"validation"
    d=load(v/"direct.json");s=load(v/"sandbox.json")
    need(sha((v/"direct.json").read_bytes())==DIRECT_SHA
         and sha((v/"sandbox.json").read_bytes())==SANDBOX_SHA,"RECEIPT_HASH")
    audits=r1.audits((v/"direct.log").read_text(),names)
    need(d["status"]=="QI_V601_DIRECT_LOCAL_ONLY" and d["base"]==r1.BASE
         and d["validation_head"]==HEAD and d["source_blob"]==blob(raw)==r1.BLOB
         and d["source_sha256"]==sha(raw)==SOURCE_SHA and d["parent_blob"]==r1.PARENT_BLOB
         and d["parent_mode"]=="TARGETED_MISSING_PARENT_BUILD"
         and d["parent_olean_sha256"]==PARENT_SHA
         and d["olean_sha256"]==sha((v/"candidate.olean").read_bytes())==OLEAN_SHA
         and d["axioms"]==audits and d["independent_ci"] is False
         and d["merge_authority"] is False,"DIRECT_BINDING")
    need("Build completed successfully (9152 jobs)." in (v/"dependency.log").read_text(),
         "PARENT_DEPENDENCY_EVIDENCE")
    overlay=load(retained/"base-overlay.json")
    need(overlay["status"]=="VERIFIED_BASE_OVERLAY_RESTORED" and overlay["merge"]==r1.BASE
         and overlay["base"]=="7ca2c76c095b8c4cac4311001203e6e12c0a7d51"
         and overlay["head"]=="6767773b6e358fc94e222a43b3050904e3b4c33d"
         and overlay["merge_tree"]=="b16d84c18e272b566051acc1725a1d6b67ea3b59"
         and overlay["new_lean_paths"]==[r1.PARENT]
         and overlay["strict_lean_still_required"] is True
         and overlay["proof_authority"] is False and overlay["ci_authority"] is False,
         "SANDBOX_BASE_OVERLAY")
    need(s["status"]=="QI_V601_R1_SANDBOX_GREEN" and s["canonical_head"]==r1.BASE
         and s["validation_head"]==HEAD and s["source_blob"]==r1.BLOB
         and s["source_sha256"]==SOURCE_SHA and s["direct_receipt_sha256"]==DIRECT_SHA
         and s["direct_audit_count"]==len(names)==22 and s["mcp_theorem_count"]==len(thms)==18
         and s["direct_seconds"]==d["direct_seconds"]
         and s["error_warning_sorryAx"]==[0,0,0] and s["independent_ci"] is False
         and s["merge_authority"] is False,"SANDBOX_BINDING")
    need(load(v/"mcp-initialize.json")["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
    for severity in ("error","warning"):
        r1.diagnostics(load(v/f"mcp-diagnostics-{severity}.json"))
    mp={}
    for i,n in enumerate(thms):
        reply=r1.structured(load(v/f"mcp-verify-{i:02d}.json"))
        mp[n]=r1.normalize(reply.get("axioms"))
        need(reply.get("warnings")==[] and mp[n]==audits[n],"MCP_AXIOMS:"+n)
    need(mp==s["mcp_axioms"],"MCP_BINDING")
    save(out/"sandbox-replay.json",{"status":"EXACT_SANDBOX_REPLAY","run":RUN,"job":JOB,
         "artifact":ARTIFACT,"archive_sha256":ARCHIVE_SHA,"source_sha256":SOURCE_SHA,
         "members_sha256":{p:sha((retained/p).read_bytes()) for p in sorted(expected)},
         "direct_audits":len(audits),"actual_mcp_receipts":len(mp),"fresh_mcp_calls":0,
         "proof_authority":False,"independent_ci":False})
    print("QI_V601_EXACT_SANDBOX_REPLAY",len(audits),len(mp),flush=True)
    return d,audits,mp,v/"candidate.olean"

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",required=True,type=Path)
    p.add_argument("--candidate",required=True,type=Path)
    p.add_argument("--out",required=True,type=Path)
    a=p.parse_args();root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    need(int(os.environ["GITHUB_RUN_ID"])!=RUN,"SEPARATE_RUN_REQUIRED")
    def check():
        need(subprocess.check_output(["git","rev-parse","HEAD"],cwd=root,text=True).strip()==r1.BASE,
             "BASE_DRIFT")
        need((root/"lean-toolchain").read_text().strip()==r1.LEAN,"LEAN_PIN")
        packages=load(root/"lake-manifest.json")["packages"]
        need([x["rev"] for x in packages if x["name"]=="mathlib"]==[r1.MATHLIB],"MATHLIB_PIN")
        need(blob((root/r1.PARENT).read_bytes())==r1.PARENT_BLOB,"PARENT_SOURCE")
    check()
    raw=a.candidate.read_bytes();names,thms=r1.inventory(raw)
    d,audits,mp,previous=replay(root,out,raw,names,thms)
    version=subprocess.check_output(["lean","--version"],cwd=root,text=True).strip()
    need("version 4.30.0-rc2" in version and d["lean_version"]==version,"LEAN_VERSION")
    parent=root/".lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeInfiniteFiberV6_0.olean"
    if not parent.is_file():
        with (out/"dependency.log").open("w") as f:
            proc=subprocess.run(["bash","scripts/build_lean4.sh","--no-update","--no-cache","--target",
                    "KUOS.Architecture.QiWuxingGK5CHP77C60GaugeInfiniteFiberV6_0"],cwd=root,
                    stdout=f,stderr=subprocess.STDOUT)
        print((out/"dependency.log").read_text()[-12000:],flush=True)
        need(proc.returncode==0,"PARENT_DEPENDENCY_FAILED")
    else:
        (out/"dependency.log").write_text("REUSE_VERIFIED_CANONICAL_PARENT_OLEAN\n")
    need(parent.is_file() and sha(parent.read_bytes())==PARENT_SHA,"PARENT_OLEAN_IDENTITY")
    target=root/r1.SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN");target.write_bytes(raw)
    fresh=out/"candidate.olean";need(not fresh.exists(),"FRESH_OUTPUT_REQUIRED")
    start=time.monotonic()
    with (out/"independent-direct.log").open("w") as f:
        proc=subprocess.run(["lake","env","lean","-DwarningAsError=true","-Dweak.sorryAsError=true",
             "-o",str(fresh),r1.SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-start
    log=(out/"independent-direct.log").read_text();print(log,flush=True)
    need(proc.returncode==0 and fresh.is_file(),"INDEPENDENT_LEAN_FAILED")
    rows=r1.audits(log,names)
    need(rows==audits and all(rows[n]==mp[n] for n in thms),"INDEPENDENT_AXIOMS")
    need(sha(fresh.read_bytes())==OLEAN_SHA and fresh.read_bytes()==previous.read_bytes(),
         "INDEPENDENT_OLEAN_MISMATCH")
    check()
    need(target.read_bytes()==raw==a.candidate.read_bytes()
         and sha(parent.read_bytes())==PARENT_SHA,"FINAL_INPUT_DRIFT")
    receipt={"status":"QI_V601_R1_INDEPENDENT_LEAN_GREEN","canonical_head":r1.BASE,
         "validation_head":os.environ["GITHUB_SHA"],"source_blob":r1.BLOB,
         "source_sha256":SOURCE_SHA,"sandbox_run":RUN,"sandbox_job":JOB,
         "sandbox_artifact":ARTIFACT,"sandbox_archive_sha256":ARCHIVE_SHA,
         "fresh_independent_direct":True,"direct_seconds":elapsed,"lean_version":version,
         "axioms":rows,"direct_audit_count":22,"replayed_actual_mcp_audit_count":18,
         "fresh_mcp_calls":0,"olean_sha256":OLEAN_SHA,"olean_bytes_equal":True,
         "parent_olean_sha256":PARENT_SHA,"error_warning_sorryAx":[0,0,0],
         "governance_completed":False,"merge_authority":False}
    save(out/"independent.json",receipt)
    print("QI_V601_R1_INDEPENDENT_LEAN_GREEN",json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    main()
