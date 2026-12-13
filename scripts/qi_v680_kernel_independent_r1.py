#!/usr/bin/env python3
"""Distinct-runner replay and exact evidence comparison, no proof admission.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,sys,zipfile
from pathlib import Path

T=Path(os.environ["RUNNER_TEMP"])
E=T/"qi-v680-kernel-reobserve"
A=E/"independent-audit"
Z=T/"qi-v680-fixed-sandbox.zip"
P="qi-v680-kernel-reobserve/"
BASE="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
HEAD="313895d39a07f2ecc25b90afbebfb64a643d1b4c"
RUN=49085968230
JOB=150991363959
ART=16664709590
SIZE=37784245
SHA="157aee61c1cd4a823468428cbb482345d140bfce4577f6b0dc0d446b9dd7225c"
RECEIPT="43eadaa9a54035d62d5ecfbcbae16f8c98c341f430d732c15f0aa65fe3db3453"
DIRECT="e4af83cb9aa9ca1e59a9ab911ab1c628282b1a03527fbfbd15a6f3941fbc5b37"
MCP="72fefa6a8c17a500e5bff61f95b22dc214cd40fb23b1956e8a14751796a44662"
AX={"Classical.choice","Quot.sound","propext"}
NO=("candidate_generated","research_admission_granted","proof_authority","novelty_certified","execution_authority","merge_authority","full_transitive_proof_dependencies_verified","mathematical_review_complete")
FIXED=["observation.json","selection.json","inputs-before.json","inputs-after.json","canonical-direct-options.json","direct-observations-compact.json","mcp-observations.json","kernel-reobservation-receipt.json"]+[f"subject-recall-{i}.json" for i in range(6)]+[f"{kind}{i}{ext}" for i in range(10) for kind,ext in [("LocalRecall_",".lean"),("ImportedRecall_",".lean"),("direct-",".log"),("direct-group-",".json")]]
def need(ok,msg):
    if not ok:raise ValueError("HOLD: "+msg)
def digest(o):return hashlib.sha256(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()
def h(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def zh(z,n):
    with z.open(n) as f:return hashlib.file_digest(f,"sha256").hexdigest()
def read(p):return json.loads(p.read_text(encoding="utf-8"))
def save(name,o):
    with (A/name).open("x",encoding="utf-8") as f:
        json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def validate_receipt(r):
    need(r["receipt_digest"]==RECEIPT==digest({k:v for k,v in r.items() if k!="receipt_digest"}),"exact Sandbox receipt")
    need(r["status"]=="QI_V680_R1_CURRENT_KERNEL_SANDBOX_GREEN" and r["source_head"]==BASE and r["source_tree"]==TREE,"canonical receipt binding")
    need(r["selected_count"]==r["direct_count"]==r["real_mcp_count"]==38 and r["old_observations_reobserved"]==29 and r["new_v679_leaf"]==1 and r["three_category_prerequisites"]==8,"inventory")
    need(r["input_stable"] and r["historical_scratch_bytes_equal"] and r["raw_old_type_hashes_equal"] and not r["normalized_hashes_used"] and not r["independent_ci"] and all(r[k] is False for k in NO),"receipt boundary")
    need(r["direct_compact_digest"]==DIRECT and r["mcp_digest"]==MCP,"observation pins")
def prepare():
    r=read(A/"sandbox-run.json");j=read(A/"sandbox-job.json");a=read(A/"sandbox-artifact.json")
    c=read(A/"current-run.json");js=read(A/"current-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"successful original run")
    need(j["id"]==JOB and j["run_id"]==RUN and j["head_sha"]==HEAD and j["conclusion"]=="success" and j["run_attempt"]==1,"successful original job")
    need(a["id"]==ART and a["size_in_bytes"]==SIZE and a["digest"]=="sha256:"+SHA and not a["expired"] and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD,"artifact binding")
    cid=int(os.environ["GITHUB_RUN_ID"]);attempt=int(os.environ["GITHUB_RUN_ATTEMPT"])
    need(c["id"]==cid!=RUN and c["head_sha"]==os.environ["GITHUB_SHA"] and c["run_attempt"]==attempt and c["event"]=="push","independent actual run")
    jobs=[x for x in js if x["name"]=="independent" and x["run_id"]==cid and x["run_attempt"]==attempt]
    need(len(jobs)==1,"actual independent job inventory")
    k=jobs[0]
    need(k["head_sha"]==c["head_sha"] and k["id"]!=JOB and isinstance(k["runner_id"],int) and isinstance(j["runner_id"],int) and k["runner_id"]>0 and j["runner_id"]>0 and k["runner_id"]!=j["runner_id"],"distinct assigned runner IDs")
    need(Z.stat().st_size==SIZE and h(Z)==SHA,"downloaded ZIP bytes")
    with zipfile.ZipFile(Z) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==162 and z.testzip() is None,"complete ZIP CRC")
        J=lambda n:json.loads(z.read(P+n))
        validate_receipt(J("kernel-reobservation-receipt.json"))
        direct=J("direct-observations-compact.json");mcp=J("mcp-observations.json")
        need(digest(direct)==DIRECT and digest(mcp)==MCP and len(direct)==len(mcp)==38,"actual compact observation digests")
        by={x["name"]:x for x in direct};mb={x["name"]:x for x in mcp}
        need(len(by)==len(mb)==38 and set(by)==set(mb),"observation names")
        need(all(set(x["axioms"])<=AX and x["axioms"]==mb[n]["axioms"] and x["blob"]==mb[n]["source_blob"] and x["type_expr_sha256"]==mb[n]["type_expr_sha256_from_direct"] for n,x in by.items()),"actual observation links and axiom scope")
        hashes={n:zh(z,P+n) for n in FIXED}
        for i in range(10):
            g=J(f"direct-group-{i}.json")
            need(all(x["compiler_log_sha256"]==hashes[f"direct-{i}.log"] and by[x["name"]]==x for x in g),"raw log binding group "+str(i))
        need(J("inputs-before.json")==J("inputs-after.json"),"stable original inputs")
    save("preparation.json",dict(status="SANDBOX_BYTES_VERIFIED_DISTINCT_RUNNER",sandbox_run=RUN,sandbox_job=JOB,sandbox_runner=j["runner_id"],independent_run=cid,independent_job=k["id"],independent_runner=k["runner_id"],independent_head=c["head_sha"],sandbox_artifact=ART,sandbox_zip_sha256=SHA,sandbox_zip_crc_count=162,exact_member_sha256=hashes,source_head=BASE,source_tree=TREE,**{n:False for n in NO}))
def compare():
    p=read(A/"preparation.json")
    need(p["independent_run"]==int(os.environ["GITHUB_RUN_ID"]) and p["independent_head"]==os.environ["GITHUB_SHA"] and p["independent_runner"]!=p["sandbox_runner"],"prepared current run")
    r=read(E/"kernel-reobservation-receipt.json");validate_receipt(r)
    actual={n:h(E/n) for n in FIXED}
    diff=[n for n in FIXED if actual[n]!=p["exact_member_sha256"][n]]
    save("exact-member-comparison.json",dict(expected=p["exact_member_sha256"],actual=actual,differences=diff))
    need(not diff,"exact replay file differences:"+repr(diff))
    rows=read(E/"direct-observations-compact.json");mcp=read(E/"mcp-observations.json")
    need(len(rows)==len(mcp)==38 and digest(rows)==DIRECT and digest(mcp)==MCP,"independent actual observations")
    need(read(E/"inputs-before.json")==read(E/"inputs-after.json"),"independent input stability")
    out=dict(status="QI_V680_R1_INDEPENDENT_KERNEL_GREEN",source_head=BASE,source_tree=TREE,catalog_digest=r["catalog_digest"],selected_count=38,old_observations_reobserved=29,new_v679_leaf=1,three_category_prerequisites=8,independent_ci=True,original_type_hashes_equal=True,normalized_hashes_used=False,raw_compiler_logs_equal=True,actual_mcp_observations_equal=True,input_stable=True,exact_member_count=len(FIXED),exact_member_sha256=actual,direct_compact_digest=DIRECT,mcp_digest=MCP,sandbox_receipt_digest=RECEIPT,sandbox_artifact=ART,sandbox_zip_sha256=SHA,sandbox_zip_crc_count=162,runner={k:p[k] for k in ("sandbox_run","sandbox_job","sandbox_runner","independent_run","independent_job","independent_runner","independent_head")},**{n:False for n in NO})
    out["receipt_digest"]=digest(out);save("independent-comparison.json",out)
    print("QI_V680_INDEPENDENT",json.dumps({k:v for k,v in out.items() if k!="exact_member_sha256"},sort_keys=True),flush=True)
if __name__=="__main__":
    try:
        if sys.argv[1]=="prepare":prepare()
        elif sys.argv[1]=="compare":compare()
        else:raise ValueError("unknown mode")
    except Exception as exc:
        save("failure.json",dict(status="HOLD",obstruction=repr(exc),**{n:False for n in NO}))
        raise
