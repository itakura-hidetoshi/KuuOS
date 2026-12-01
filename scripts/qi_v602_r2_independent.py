#!/usr/bin/env python3
"""Qi v6.02 R2: independent fresh Lean and exact sandbox receipt replay.
No theorem mutation, no new MCP claim, no Governance or merge authority.
"""
import argparse
import json
import re
import os
from pathlib import Path
import subprocess
import sys
import time
import zipfile
import qi_v602_r2_sandbox as r2

HEAD="cf369edbf5573804d3fe9438fea4ff4b23cceef4"
BRANCH="validation/qi-v602-r2-20261201"
RUN=46643797048
JOB=142629580343
ARTIFACT=15487541421
ARCHIVE_SHA="27f90ef3c812e8dbf3f404a2fa25d51f0fa291fa5b0e346d40288b85415977dc"
ARCHIVE_SIZE=440199
SOURCE_SHA="de8e2963f35b003052b6c5e5e9c14e0fcdc2376bb2613895a7cb5fcb2923bc92"
DIRECT_SHA="4deefae930f1d0286c40591e22a870141f6e0154d06ca491d7747ea1f74d3162"
SANDBOX_SHA="c295c8b5c67f6824559cd92a56e44817f5bf18bfc82dd8da013b0da4e8bc3087"
OLEAN_SHA="fcbb1be040f202549c0a818ec0ee801da1e71738e1f59fca953cd0659367664d"
PARENT_SHA="29f4faef7adf6b6296f6e4e1cb6dc60b45a7015503adac00786359682e6b2c41"
need,sha,blob,save=r2.need,r2.sha,r2.blob,r2.save

def load(p):
    return json.loads(p.read_bytes())

def replay(root,out,raw,names,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    a=cache.api("actions/artifacts/"+str(ARTIFACT))
    w=a["workflow_run"]
    need(a["id"]==ARTIFACT and a["name"]=="qi-v602-r2-sandbox-46643797048-1"
         and a["expired"] is False and a["size_in_bytes"]==ARCHIVE_SIZE
         and a["digest"]=="sha256:"+ARCHIVE_SHA and w["id"]==RUN
         and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID
         and w["head_sha"]==HEAD and w["head_branch"]==BRANCH,"ARTIFACT_IDENTITY")
    run=cache.api("actions/runs/"+str(RUN))
    need(run["id"]==RUN and run["head_sha"]==HEAD and run["head_branch"]==BRANCH
         and run["run_attempt"]==1 and run["status"]=="completed" and run["conclusion"]=="success"
         and run["path"].split("@",1)[0]==".github/workflows/qi-v602-r2-sandbox.yml"
         and run["repository"]["id"]==run["head_repository"]["id"]==cache.REPO_ID,"RUN_IDENTITY")
    jobs=cache.api("actions/runs/"+str(RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==JOB and j["head_sha"]==HEAD and j["status"]=="completed"
         and j["conclusion"]=="success","JOB_IDENTITY")
    ss={s["name"]:s for s in j["steps"]}
    for s in ("Bind candidate and frozen canonical input",
              "Retain exact R1 failed evidence and check three diagnostics",
              "If current artifact unavailable inherit exact bounded canonical lineage",
              "Require verified dependencies and unchanged canonical source",
              "Direct pinned Lean and actual MCP on new v6.02 source",
              "Retain all evidence including failures"):
        need(ss[s]["status"]=="completed" and ss[s]["conclusion"]=="success","STEP:"+s)
    archive=out/"source-bound-sandbox.zip"
    cache.download_zip({"artifact_id":ARTIFACT,"artifact_digest":ARCHIVE_SHA,
                        "artifact_size":ARCHIVE_SIZE},archive)
    retained=out/"sandbox-retained";retained.mkdir()
    expected={"lineage-overlay.json","lineage-overlay.log","canonical-cache.log",
              "r1-diagnostics.json","retained-r1-failure.zip"}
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
    audits=r2.audits((v/"direct.log").read_text(),names)
    need(d["status"]=="QI_V602_DIRECT_LOCAL_ONLY" and d["base"]==r2.BASE
         and d["validation_head"]==HEAD and d["source_blob"]==blob(raw)==r2.BLOB
         and d["source_sha256"]==sha(raw)==SOURCE_SHA and d["parent_blob"]==r2.PARENT_BLOB
         and d["parent_mode"]=="TARGETED_MISSING_PARENT_BUILD"
         and d["parent_olean_sha256"]==PARENT_SHA
         and d["olean_sha256"]==sha((v/"candidate.olean").read_bytes())==OLEAN_SHA
         and d["axioms"]==audits and d["independent_ci"] is False
         and d["merge_authority"] is False,"DIRECT_BINDING")
    need("Build completed successfully (9153 jobs)." in (v/"dependency.log").read_text(),
         "PARENT_DEPENDENCY_EVIDENCE")
    overlay=load(retained/"lineage-overlay.json")
    chain=overlay["chain"]
    need(overlay["status"]=="VERIFIED_PR_LINEAGE_OVERLAY_RESTORED" and overlay["merge"]==r2.BASE
         and overlay["base"]=="723c1b0101111955a54febc796a4194ccaeb4f41"
         and overlay["head"]=="9d8381dcfc1156f9148947befd60545ff84756d1"
         and overlay["merge_tree"]=="ba6b7ebe22edaf71856c0bc1b8288c351aeb0a4c"
         and overlay["anchor"]=="7ca2c76c095b8c4cac4311001203e6e12c0a7d51"
         and [x["kind"] for x in chain]==["STRICT_ADDITIVE_LEAN","EXACT_SCOPE_EQUAL","STRICT_ADDITIVE_LEAN"]
         and [x["tip"] for x in chain]==["2287cfd695fc04176f925e62706bce640ab89189",
                  "723c1b0101111955a54febc796a4194ccaeb4f41",r2.BASE]
         and chain[0]["new_lean_paths"]==["formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeInfiniteFiberV6_0.lean"]
         and chain[1]["new_lean_paths"]==[] and chain[2]["new_lean_paths"]==[r2.PARENT]
         and overlay["evidence"]["artifact_id"]==15038487740
         and overlay["evidence"]["artifact_digest"]=="faf2246b58340ec358b630c151f50c6988c30209d30e1e2c4ddafdabe4a57f2b"
         and overlay["strict_lean_still_required"] is True
         and overlay["proof_authority"] is False and overlay["ci_authority"] is False,
         "SANDBOX_LINEAGE_OVERLAY")
    # Keep the failed R1 bytes, not just a claim about a failure.
    failed=retained/"retained-r1-failure.zip"
    failure_sha="fe09ee9acd8f1f6c3e16062524b13bfc37204c94a4d7720374f295e561e77f34"
    need(sha(failed.read_bytes())==failure_sha and failed.stat().st_size==158283,
         "R1_FAILURE_ARCHIVE")
    with zipfile.ZipFile(failed) as z:
        expected_r1={"canonical-cache.log","lineage-overlay.json","lineage-overlay.log",
                     "validation/dependency.log","validation/direct.log"}
        need(len(z.infolist())==5 and set(z.namelist())==expected_r1,"R1_INVENTORY")
        direct=z.read("validation/direct.log").decode("utf-8")
        diagnostics=[list(x) for x in re.findall(r"(?m)^formal/[^\n]+\.lean:(\d+):(\d+): error: (.*)$",direct)]
        need([int(x[0]) for x in diagnostics]==[175,190,282]
             and all("Used "+chr(96)+"tac1 <;> tac2"+chr(96) in x[2] for x in diagnostics),
             "R1_DIAGNOSTICS")
    need(load(retained/"r1-diagnostics.json")=={"run":46642450691,"artifact":15485673246,
         "sha256":failure_sha,"diagnostics":diagnostics,"status":"R1_FAILURE_RETAINED"},
         "R1_RECEIPT_BINDING")
    need(s["status"]=="QI_V602_R2_SANDBOX_GREEN" and s["canonical_head"]==r2.BASE
         and s["validation_head"]==HEAD and s["source_blob"]==r2.BLOB
         and s["source_sha256"]==SOURCE_SHA and s["direct_receipt_sha256"]==DIRECT_SHA
         and s["direct_audit_count"]==len(names)==33 and s["mcp_theorem_count"]==len(thms)==20
         and s["direct_seconds"]==d["direct_seconds"]
         and s["error_warning_sorryAx"]==[0,0,0] and s["independent_ci"] is False
         and s["merge_authority"] is False,"SANDBOX_BINDING")
    need(load(v/"mcp-initialize.json")["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
    for severity in ("error","warning"):
        r2.diagnostics(load(v/f"mcp-diagnostics-{severity}.json"))
    mp={}
    for i,n in enumerate(thms):
        reply=r2.structured(load(v/f"mcp-verify-{i:02d}.json"))
        mp[n]=r2.normalize(reply.get("axioms"))
        need(reply.get("warnings")==[] and mp[n]==audits[n],"MCP_AXIOMS:"+n)
    need(mp==s["mcp_axioms"],"MCP_BINDING")
    save(out/"sandbox-replay.json",{"status":"EXACT_SANDBOX_REPLAY","run":RUN,"job":JOB,
         "artifact":ARTIFACT,"archive_sha256":ARCHIVE_SHA,"source_sha256":SOURCE_SHA,
         "members_sha256":{p:sha((retained/p).read_bytes()) for p in sorted(expected)},
         "direct_audits":len(audits),"actual_mcp_receipts":len(mp),"fresh_mcp_calls":0,
         "retained_r1_failure_sha256":failure_sha,"proof_authority":False,"independent_ci":False})
    print("QI_V602_EXACT_SANDBOX_REPLAY",len(audits),len(mp),flush=True)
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
        need(subprocess.check_output(["git","rev-parse","HEAD"],cwd=root,text=True).strip()==r2.BASE,
             "BASE_DRIFT")
        need((root/"lean-toolchain").read_text().strip()==r2.LEAN,"LEAN_PIN")
        packages=load(root/"lake-manifest.json")["packages"]
        need([x["rev"] for x in packages if x["name"]=="mathlib"]==[r2.MATHLIB],"MATHLIB_PIN")
        need(blob((root/r2.PARENT).read_bytes())==r2.PARENT_BLOB,"PARENT_SOURCE")
    check()
    raw=a.candidate.read_bytes();names,thms=r2.inventory(raw)
    d,audits,mp,previous=replay(root,out,raw,names,thms)
    version=subprocess.check_output(["lean","--version"],cwd=root,text=True).strip()
    need("version 4.30.0-rc2" in version and d["lean_version"]==version,"LEAN_VERSION")
    parent=root/".lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1.olean"
    if not parent.is_file():
        with (out/"dependency.log").open("w") as f:
            proc=subprocess.run(["bash","scripts/build_lean4.sh","--no-update","--no-cache","--target",
                    "KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1"],cwd=root,
                    stdout=f,stderr=subprocess.STDOUT)
        print((out/"dependency.log").read_text()[-12000:],flush=True)
        need(proc.returncode==0,"PARENT_DEPENDENCY_FAILED")
    else:
        (out/"dependency.log").write_text("REUSE_VERIFIED_CANONICAL_PARENT_OLEAN\n")
    need(parent.is_file() and sha(parent.read_bytes())==PARENT_SHA,"PARENT_OLEAN_IDENTITY")
    target=root/r2.SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN");target.write_bytes(raw)
    fresh=out/"candidate.olean";need(not fresh.exists(),"FRESH_OUTPUT_REQUIRED")
    start=time.monotonic()
    with (out/"independent-direct.log").open("w") as f:
        proc=subprocess.run(["lake","env","lean","-DwarningAsError=true","-Dweak.sorryAsError=true",
             "-o",str(fresh),r2.SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-start
    log=(out/"independent-direct.log").read_text();print(log,flush=True)
    need(proc.returncode==0 and fresh.is_file(),"INDEPENDENT_LEAN_FAILED")
    rows=r2.audits(log,names)
    need(rows==audits and all(rows[n]==mp[n] for n in thms),"INDEPENDENT_AXIOMS")
    need(sha(fresh.read_bytes())==OLEAN_SHA and fresh.read_bytes()==previous.read_bytes(),
         "INDEPENDENT_OLEAN_MISMATCH")
    check()
    need(target.read_bytes()==raw==a.candidate.read_bytes()
         and sha(parent.read_bytes())==PARENT_SHA,"FINAL_INPUT_DRIFT")
    receipt={"status":"QI_V602_R2_INDEPENDENT_LEAN_GREEN","canonical_head":r2.BASE,
         "validation_head":os.environ["GITHUB_SHA"],"source_blob":r2.BLOB,
         "source_sha256":SOURCE_SHA,"sandbox_run":RUN,"sandbox_job":JOB,
         "sandbox_artifact":ARTIFACT,"sandbox_archive_sha256":ARCHIVE_SHA,
         "fresh_independent_direct":True,"direct_seconds":elapsed,"lean_version":version,
         "axioms":rows,"direct_audit_count":33,"replayed_actual_mcp_audit_count":20,
         "fresh_mcp_calls":0,"olean_sha256":OLEAN_SHA,"olean_bytes_equal":True,
         "retained_r1_failure_sha256":"fe09ee9acd8f1f6c3e16062524b13bfc37204c94a4d7720374f295e561e77f34",
         "parent_olean_sha256":PARENT_SHA,"error_warning_sorryAx":[0,0,0],
         "governance_completed":False,"merge_authority":False}
    save(out/"independent.json",receipt)
    print("QI_V602_R2_INDEPENDENT_LEAN_GREEN",json.dumps(receipt,sort_keys=True),flush=True)

if __name__=="__main__":
    main()
