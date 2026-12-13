#!/usr/bin/env python3
"""Independent replay of fixed Qi v6.81 R2 existing-theorem observations.
No new proof, novelty, mathematical admission, or merge authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy
import hashlib
import json
import os
import subprocess
import sys
import zipfile
from pathlib import Path

BASE = "393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
TREE = "fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
CATALOG = "0a3ae1404ff458130ad1ed0b3c47d3ae77196d4bdd9664e1e07e581979487f59"
PROPOSAL = "adabde69636d7fad17eba52da9c5470c05b291e4"
SCRIPT_BLOB = "28c6565bf01be308a3eb31ab541dd97d57be5b9f"
PACKET = "72b9ba15b07b4a9527de8e767c2cfd4a48976b2466ecd10509f997e2d5f5a6ba"
MECHANISM = "899093ca2ba3953122de01f86c7306d811f2b20e72394a017c2299c7f595e76f"
RECEIPT = "597abd124a8fbdcd0dba49afd6435917b604d50c13ebc9931a805f6e1f82305e"
DIRECT = "f74cb979686e448778534b86ac334078819bea8f051f8840440a332e4d07c29f"
MCP = "05e9962ce809d35d74c0434e1d28ad858b3c0aa945e8e9b7b211c56700a2dbf3"
ZIP_SHA = "afc0ff7bef5d5fb3400ff3189614d53fcbd365034996585efabdf613ff26628b"
RUN, JOB, ARTIFACT = 49107697827, 151060018725, 16674188334
FAILED_RUN, FAILED_JOB, FAILED_ARTIFACT = 49111846098, 151073193754, 16675719900
FAILED_HEAD = "ccec061c7f13ae34c8f459629c63e9e6ef0c60ae"
FAILED_ZIP = "282a8534d39bb44d078549b2027baa01fa9e890b93951cbcdf718f44d3ae021b"
FAILED_RECORD = "fbf3b414b623049b3f4b84489ccb743fd9c0c0e02c976192c3d57ead04424930"
OLD_EXACT_MAP = "3fe6b2b14b825c87d162cc2defea77891ff0d26677cd78d28269f529933c5a05"
AXIOMS = {"Classical.choice", "Quot.sound", "propext"}
NO_AUTHORITY = {k: False for k in ("candidate_generated", "research_admission_granted",
    "proof_authority", "novelty_certified", "execution_authority", "merge_authority",
    "full_transitive_proof_dependencies_verified", "mathematical_review_complete")}
T = Path(os.environ["RUNNER_TEMP"])
E = T / "qi-v681-kernel-reobserve"
A = T / "qi-v681-independent-audit"
P = "qi-v681-kernel-reobserve/"

def need(ok, msg):
    if not ok:
        raise ValueError("HOLD: " + msg)

def digest(obj):
    return hashlib.sha256(json.dumps(obj, ensure_ascii=False, sort_keys=True,
        separators=(",", ":")).encode()).hexdigest()

def fhash(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def zhash(z, name):
    with z.open(P + name) as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def read(p):
    return json.loads(p.read_bytes())

def save(n, obj):
    with (A/n).open("x", encoding="utf-8") as f:
        json.dump(obj, f, sort_keys=True, ensure_ascii=False, indent=2)
        f.write("\n")

def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args], text=True).strip()

def structured(raw, *, wrapped=False):
    res=raw["result"]
    need(res.get("isError") is False,"MCP tool error")
    content=res.get("content")
    need(isinstance(content,list) and len(content)==1 and content[0].get("type")=="text" and
         isinstance(content[0].get("text"),str),"MCP text envelope")
    text_payload=json.loads(content[0]["text"])
    payload=res.get("structuredContent")
    need(isinstance(payload,dict),"MCP structured envelope")
    if wrapped:
        need(set(payload)=={"result"} and isinstance(payload["result"],dict),"MCP diagnostic result wrapper")
        payload=payload["result"]
    need(isinstance(text_payload,dict) and payload==text_payload,"MCP structured/text mismatch")
    return payload

def refusal_regression(raw):
    need(structured(raw,wrapped=True)["success"] is True,"historical valid diagnostic")
    mutants=[]
    x=copy.deepcopy(raw); x["result"]["isError"]=True; mutants.append((x,"MCP tool error"))
    x=copy.deepcopy(raw); x["result"]["structuredContent"]=x["result"]["structuredContent"]["result"]; mutants.append((x,"MCP diagnostic result wrapper"))
    x=copy.deepcopy(raw); x["result"]["structuredContent"]["result"]["success"]=False; mutants.append((x,"MCP structured/text mismatch"))
    for x,reason in mutants:
        try:
            structured(x,wrapped=True)
        except ValueError as e:
            need(str(e)=="HOLD: "+reason,"expected refusal reason")
        else:
            raise ValueError("HOLD: malformed MCP response accepted")
    return len(mutants)

def raw_mcp_names(J):
    selection=J("selection.json")
    names=[]
    for i in range(21):
        group=J(f"direct-group-{i}.json")
        count=sum(x["path"]==group[0]["path"] for x in selection)
        names.append(f"mcp-diagnostics-{i}.json")
        for j in range(count):
            names.extend([f"mcp-hover-{i}-{j}.json",f"mcp-verify-{i}-{j}.json"])
    need(len(names)==len(set(names))==125,"125 raw MCP records")
    return names

def validate_records(J, member_hash):
    r = J("kernel-reobservation-receipt.json")
    need(r["receipt_digest"] == RECEIPT == digest({k:v for k,v in r.items() if k!="receipt_digest"}), "R2 receipt")
    need(r["status"] == "QI_V681_R2_NATIVE_BOUNDARY_REOBSERVATION_SANDBOX_GREEN" and
         r["source_head"] == BASE and r["source_tree"] == TREE and r["catalog_digest"] == CATALOG and
         r["prior_v08_packet_digest"] == PACKET and r["prior_v08_mechanism_receipt"] == MECHANISM and
         r["prior_v08_observations_reobserved"] == 38 and r["prior_v08_raw_logs_equal"] == 10 and
         r["additional_native_boundary_observations"] == 14 and r["additional_source_modules"] == 11 and
         r["selected_count"] == r["direct_count"] == r["real_mcp_count"] == 52 and
         r["r1_failure_reassessed"] and r["historical_probe_path_restored"] and
         r["raw_old_type_hashes_equal"] and r["historical_scratch_bytes_equal"] and
         r["input_stable"] and not r["normalized_hashes_used"] and not r["independent_ci"] and
         all(r[k] is False for k in NO_AUTHORITY), "R2 boundaries")
    rows = J("direct-observations-compact.json")
    mcp = J("mcp-observations.json")
    selection = J("selection.json")
    by = {x["name"]:x for x in rows}
    mm = {x["name"]:x for x in mcp}
    need(len(rows)==len(by)==len(mcp)==len(mm)==len(selection)==52 and
         set(by)==set(mm)=={x["name"] for x in selection}, "52 exact names")
    need(digest(rows)==DIRECT==r["direct_compact_digest"] and digest(mcp)==MCP==r["mcp_digest"], "observation digests")
    need(all(set(x["axioms"])<=AXIOMS for x in rows), "per-theorem allowed axiom subset")
    need(all(x["axioms"]==mm[n]["axioms"] and x["blob"]==mm[n]["source_blob"] and
         x["type_expr_sha256"]==mm[n]["type_expr_sha256_from_direct"] for n,x in by.items()), "direct/MCP agreement")
    need(J("inputs-before.json")==J("inputs-after.json") and
         len(J("inputs-before.json")["local"])==1026 and
         J("additional-module-inputs-before.json")==J("additional-module-inputs-after.json") and
         len(J("additional-module-inputs-before.json"))==11, "input maps")
    need(J("mcp-init.json")["result"]["serverInfo"]["version"]=="0.30.0", "actual MCP pin")
    seen=set()
    for i in range(21):
        group=J(f"direct-group-{i}.json")
        names=[x["name"] for x in selection if x["path"]==group[0]["path"]]
        need(len(names)==len(group) and set(names)=={x["name"] for x in group} and not seen.intersection(names), "group inventory")
        d=structured(J(f"mcp-diagnostics-{i}.json"),wrapped=True)
        need(d["success"] and not d["partial"] and not d["timed_out"] and
             not d["failed_dependencies"] and all(x["severity"] not in ("error","warning") for x in d["items"]), "MCP diagnostic "+str(i))
        for x in group:
            need(x==by[x["name"]] and x["compiler_log_sha256"]==member_hash(f"direct-{i}.log") and
                 x["scratch_source_sha256"]==member_hash(f"LocalRecall_{i}.lean"), "raw evidence linkage")
        for j,n in enumerate(names):
            h=structured(J(f"mcp-hover-{i}-{j}.json"))
            v=structured(J(f"mcp-verify-{i}-{j}.json"))
            need(h["info"]==mm[n]["hover_type_and_docs"] and
                 n.rsplit(".",1)[-1] in h["info"] and
                 all(x["severity"] not in ("error","warning") for x in h["diagnostics"]) and
                 sorted(set(v["axioms"]))==by[n]["axioms"] and v["warnings"]==[], "MCP raw "+n)
        seen.update(names)
    need(seen==set(by), "all raw MCP records")
    return r

def reassess_failed_archive(z, names, exact, sandbox_job):
    run,job,art=(read(A/n) for n in ("failed-run.json","failed-job.json","failed-artifact.json"))
    need(run["id"]==FAILED_RUN and run["head_sha"]==FAILED_HEAD and run["status"]=="completed" and
         run["conclusion"]=="failure" and run["run_attempt"]==1,"historical failed run")
    need(job["id"]==FAILED_JOB and job["run_id"]==FAILED_RUN and job["head_sha"]==FAILED_HEAD and
         job["conclusion"]=="failure" and job["run_attempt"]==1 and
         job["runner_id"]==1000449475 and sandbox_job["runner_id"]==1000449469 and
         job["runner_id"]!=sandbox_job["runner_id"],"historical actual independent runner")
    steps={x["name"]:x["conclusion"] for x in job["steps"]}
    need(steps["Reobserve all 38 v0.8 theorems and 14 native boundary and obstruction prerequisites"]=="success" and
         steps["Verify distinct actual runner and independently compare all 52 observations"]=="failure" and
         steps["Preserve raw compiler logs and actual MCP records"]=="success","historical step boundary")
    need(art["id"]==FAILED_ARTIFACT and art["workflow_run"]["id"]==FAILED_RUN and
         art["workflow_run"]["head_sha"]==FAILED_HEAD and not art["expired"] and
         art["size_in_bytes"]==38004693 and art["digest"]=="sha256:"+FAILED_ZIP,"historical failed artifact")
    p=T/"qi-v681-independent-r2-failed.zip"
    need(p.stat().st_size==38004693 and fhash(p)==FAILED_ZIP,"historical failed ZIP")
    with zipfile.ZipFile(p) as old:
        need(len(old.namelist())==len(set(old.namelist()))==266 and old.testzip() is None,"historical 266 CRC")
        failure=old.read("qi-v681-independent-audit/independent-failure.json")
        need(hashlib.sha256(failure).hexdigest()==FAILED_RECORD and
             json.loads(failure)["obstruction"]=="KeyError('success')" and json.loads(failure)["status"]=="HOLD","historical actual failure")
        J=lambda n:json.loads(old.read(P+n))
        need(len(names)==110 and digest(exact)==OLD_EXACT_MAP and
             all(zhash(old,n)==exact[n] for n in names),"historical 110 exact members")
        raw=raw_mcp_names(J)
        need(all(zhash(old,n)==zhash(z,n) for n in raw),"historical 125 raw MCP bytes")
        rec=validate_records(J,lambda n:exact[n])
        neg=refusal_regression(J("mcp-diagnostics-0.json"))
        result=dict(status="HISTORICAL_FAILED_COMPARATOR_REASSESSED",failed_run=FAILED_RUN,
            failed_job=FAILED_JOB,failed_runner=job["runner_id"],failed_head=FAILED_HEAD,
            failed_artifact=FAILED_ARTIFACT,failed_zip_sha256=FAILED_ZIP,crc_count=266,
            original_ci_conclusion="failure",failure_record_sha256=FAILED_RECORD,
            preserved_reobservation_receipt=rec["receipt_digest"],exact_member_count=110,
            exact_member_map_digest=OLD_EXACT_MAP,raw_mcp_exact_count=125,
            diagnostic_wrapper_count=21,malformed_response_refusals=neg,
            diagnostic_structured_text_equal=True,raw_hash_normalization=False,**NO_AUTHORITY)
        result["receipt_digest"]=digest(result)
        save("failed-comparator-reassessment.json",result)
        return result

def audit(proposal, canonical, harness):
    need(git(proposal,"rev-parse","HEAD")==PROPOSAL and
         git(proposal,"hash-object","scripts/qi_v681_kernel_reobserve_r2.py")==SCRIPT_BLOB and
         not git(proposal,"status","--porcelain","--untracked-files=no"), "exact R2 implementation")
    need(git(canonical,"rev-parse","HEAD")==BASE and git(canonical,"rev-parse","HEAD^{tree}")==TREE and
         not git(canonical,"status","--porcelain","--untracked-files=no"), "fixed canonical")
    own_run=int(os.environ["GITHUB_RUN_ID"])
    own_attempt=int(os.environ["GITHUB_RUN_ATTEMPT"])
    own_sha=os.environ["GITHUB_SHA"]
    need(git(harness,"rev-parse","HEAD")==own_sha and own_run!=RUN, "independent execution")
    run, job, art=(read(A/n) for n in ("sandbox-run.json","sandbox-job.json","sandbox-artifact.json"))
    need(run["id"]==RUN and run["head_sha"]==PROPOSAL and run["status"]=="completed" and
         run["conclusion"]=="success" and run["run_attempt"]==1, "Sandbox run")
    need(job["id"]==JOB and job["run_id"]==RUN and job["head_sha"]==PROPOSAL and
         job["conclusion"]=="success" and job["run_attempt"]==1, "Sandbox job")
    need(art["id"]==ARTIFACT and art["workflow_run"]["id"]==RUN and
         art["workflow_run"]["head_sha"]==PROPOSAL and art["digest"]=="sha256:"+ZIP_SHA and
         art["size_in_bytes"]==37999788 and not art["expired"], "Sandbox artifact")
    own=[j for j in read(A/"independent-jobs.json")["jobs"] if j["name"]==os.environ["GITHUB_JOB"] and
         j["run_id"]==own_run and j["head_sha"]==own_sha and j["run_attempt"]==own_attempt]
    need(len(own)==1 and own[0]["status"]=="in_progress", "actual independent job")
    actual=own[0]
    need(isinstance(job["runner_id"],int) and isinstance(actual["runner_id"],int) and
         job["runner_id"]>0 and actual["runner_id"]>0 and job["runner_id"]!=actual["runner_id"] and
         job["id"]!=actual["id"], "distinct actual runners")
    path=T/"qi-v681-r2-original.zip"
    need(path.stat().st_size==37999788 and fhash(path)==ZIP_SHA, "Sandbox ZIP exact")
    with zipfile.ZipFile(path) as z:
        need(len(z.namelist())==len(set(z.namelist()))==261 and z.testzip() is None,"Sandbox 261 CRC")
        names=[f"{stem}{i}{suffix}" for i in range(21) for stem,suffix in
               (("LocalRecall_",".lean"),("ImportedRecall_",".lean"),("direct-",".log"),("direct-group-",".json"))]
        names += ["selection.json","direct-observations-compact.json","mcp-observations.json",
                  "kernel-reobservation-receipt.json","observation.json","canonical-direct-options.json",
                  "inputs-before.json","inputs-after.json","additional-module-inputs-before.json",
                  "additional-module-inputs-after.json","r1-failure-reassessment.json","v08-parent-audit.json"]
        names += [f"subject-recall-{i}.json" for i in range(6)]
        names += [f"{s}-byte-audit.json" for s in ("packet","old-kernel","independent","catalog",
                  "v08-construction","v08-mechanism","v680-kernel-independent","r1-failure")]
        need(len(names)==len(set(names))==110,"110 exact evidence members")
        exact={}
        for n in names:
            a=zhash(z,n)
            b=fhash(E/n)
            need(a==b,"raw byte digest mismatch "+n)
            exact[n]=a
        historical=reassess_failed_archive(z,names,exact,job)
        raw=raw_mcp_names(lambda n:json.loads(z.read(P+n)))
        raw_exact={}
        for n in raw:
            a=zhash(z,n); b=fhash(E/n)
            need(a==b,"raw MCP bytes mismatch "+n)
            raw_exact[n]=a
        old=validate_records(lambda n:json.loads(z.read(P+n)),lambda n:exact[n])
        new=validate_records(lambda n:read(E/n),lambda n:exact[n])
        need(old==new,"same bounded observation receipt")
    result=dict(status="QI_V681_R2_INDEPENDENT_KERNEL_GREEN",source_head=BASE,source_tree=TREE,
        catalog_digest=CATALOG,prior_v08_packet_digest=PACKET,prior_v08_mechanism_receipt=MECHANISM,
        sandbox_head=PROPOSAL,sandbox_tree=git(proposal,"rev-parse","HEAD^{tree}"),sandbox_run=RUN,
        sandbox_job=JOB,sandbox_runner=job["runner_id"],sandbox_artifact=ARTIFACT,
        sandbox_zip_sha256=ZIP_SHA,sandbox_zip_crc_count=261,sandbox_receipt_digest=RECEIPT,
        independent_head=own_sha,independent_tree=git(harness,"rev-parse","HEAD^{tree}"),
        independent_run=own_run,independent_job=actual["id"],independent_runner=actual["runner_id"],
        independent_attempt=own_attempt,distinct_actual_runner=True,independent_ci=True,
        selected_count=52,old_count=38,additional_count=14,direct_compact_digest=DIRECT,mcp_digest=MCP,
        exact_member_count=len(exact),exact_member_sha256=exact,raw_log_count=21,
        historical_failed_comparator_reassessed=True,historical_reassessment_receipt=historical["receipt_digest"],
        raw_mcp_exact_count=len(raw_exact),raw_mcp_exact_sha256=raw_exact,structured_text_agreement=True,
        old_raw_logs_equal=10,raw_mcp_diagnostics_count=21,raw_mcp_hover_count=52,
        raw_mcp_verify_count=52,raw_type_hashes_equal=True,normalized_hashes_used=False,input_stable=True,
        **NO_AUTHORITY)
    result["receipt_digest"]=digest(result)
    save("independent-comparison.json",result)
    print("QI_V681_R2A_INDEPENDENT",json.dumps(result,sort_keys=True),flush=True)

if __name__=="__main__":
    try:
        audit(*(Path(x).resolve() for x in sys.argv[1:4]))
    except Exception as exc:
        save("independent-failure.json",dict(status="HOLD",obstruction=repr(exc),**NO_AUTHORITY))
        raise
