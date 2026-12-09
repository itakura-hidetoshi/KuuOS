#!/usr/bin/env python3
"""R5 native CodeAI syntax repair. Keep original R4 source immutable.
Observe all saved diagnostics, generate two bounded comment-placement
candidates, materialize exact advisory diffs only in ephemeral workspaces.
For each attempted candidate run full actual MCP; only a successful
candidate may enter direct Lean and Lake. No merge authority."""
from copy import deepcopy
from dataclasses import asdict
import argparse
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import zipfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"))
import qi_v654_r4_sandbox as r4
from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
    SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal
)
sb=r4.sb
BASE,TREE,BASE1,BASE2=r4.BASE,r4.TREE,r4.BASE1,r4.BASE2
SOURCE,MOD,NS,PMOD,PNS=r4.SOURCE,r4.MOD,r4.NS,r4.PMOD,r4.PNS
BLOB=r4.BLOB
HEAD="aaae51dc6dabebd09c3524337ebc187822aec060"
RTREE="1c119e1b27cd5afd40f43be7538bcc239b4dda6c"
BRANCH="validation/qi-v654-r4-codeai-repair-20261209"
RUN=48221174921
JOB=148021471137
ART=16246094546
SIZE=27423126
DIGEST="d3fb4ba726d01e44d6c94594864aae4e3dea1f36a2940372b1c4b7fa30291b1d"
SOURCE_SHA="0b46acbbe43c136557cd75d1264b163ec3bdc738975c7615ec2f8e1fd2eca4f0"
INPUTS="d37ec77a59c67e5a6edbff119097eeaa914a9c9abd91e93b5c495b509971fc2d"
FAIL="unexpected token 'universe'; expected 'lemma'"
WF=".github/workflows/qi-v654-r4-sandbox.yml"
TARGET=str(SOURCE)
SOURCES={
    WF:"82a30bbc5d1e8513c6867c62b11d2fd5f2f07e10",
    "scripts/qi_v654_r4_sandbox.py":"8173291386a68aa5027315ed440513cd143dcd37",
    "scripts/qi_v654_r4_codeai_repair.py":"f6bbc11a1d3bd3d721bb5091f4b70e03f6211041",
    TARGET:BLOB,
}
NATIVE={
    "runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
    "runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
    "runtime/kuuos_codeai_autonomous_structured_edit_types_v0_1.py":"7633194d0626045b6d6a2a04822fee4a5aa39f03",
    "runtime/kuuos_codeai_autonomous_structured_edit_provider_v0_1.py":"ae823019fdc8b638189570f2f53c3674f74d181d",
}
ALLOWED={TARGET,"scripts/qi_v654_r5_codeai_lean_repair.py",".github/workflows/qi-v654-r5-sandbox.yml"}
need,read,save,sha,cmd,blob=r4.need,r4.read,r4.save,r4.sha,r4.cmd,r4.blob
audit,good,structured,normalized=r4.audit,r4.good,r4.structured,r4.normalized
run,digest,module_path,snapshot=r4.run,r4.digest,r4.module_path,r4.snapshot
parent_evidence,graph_for,restore_dependencies,evaluate_mcp=r4.parent_evidence,r4.graph_for,r4.restore_dependencies,r4.evaluate_mcp
AX=r4.AX
PREFIX="qi-v654-r4/"
CODEAI_PREFIX="qi-v654-r4-codeai/"

def write(path,raw):
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("xb") as f:f.write(raw)
def fixture(name):return read(ROOT/"examples"/name)
def git(*args):return subprocess.check_output(["git",*args],cwd=ROOT)

def stage_old(z,t):
    names=("v654-r3-original.zip","v654-r3-run.json","v654-r3-jobs.json","v654-r3-artifact.json","v654-r3-job.log",
           "v654-r2-original.zip","v654-r2-run.json","v654-r2-jobs.json","v654-r2-artifact.json","v654-r2-job.log",
           "v654-r1-run.json","v654-r1-jobs.json","v654-r1-artifact.json",
           "v654-parent-run.json","v654-parent-jobs.json","v654-parent-artifact.json","v654-cache-run.json","v654-cache-artifact.json")
    for n in names:write(t/n,z.read(n))
    with zipfile.ZipFile(t/"v654-r2-original.zip") as q:
        write(t/"v654-r1-original.zip",q.read("v654-r1-original.zip"))
    with zipfile.ZipFile(t/"v654-r1-original.zip") as q:
        write(t/"v654-parent-independent.zip",q.read("v654-parent-independent.zip"))

def verify_r4(out,stage=False):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v654-r4-original.zip"
    r=read(t/"v654-r4-run.json");a=read(t/"v654-r4-artifact.json");jobs=read(t/"v654-r4-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R4_RUN")
    need(a["id"]==ART and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD and a["size_in_bytes"]==SIZE and a["digest"]=="sha256:"+DIGEST and not a["expired"],"R4_ART")
    need(len(jobs)==1 and jobs[0]["id"]==JOB and jobs[0]["head_sha"]==HEAD and jobs[0]["conclusion"]=="failure","R4_JOB")
    steps=jobs[0]["steps"]
    need([s["name"] for s in steps if s["conclusion"]=="failure"]==["Reobserve three failures and tested native CodeAI repair, evaluate unchanged 65 declarations through actual MCP"] and all(any(s["name"]==n and s["conclusion"]=="success" for s in steps) for n in ("Execute native CodeAI repair portfolio, test both log transports and retrieve exact historical failures","Execute full archival preflight before expensive environment restoration","Preserve every observation including failure without duplicating the dependency capsule")),"R4_FAILURE_SCOPE")
    need(p.stat().st_size==SIZE and sha(p)==DIGEST,"R4_ORIGINAL")
    need(cmd(ROOT,"git","rev-parse",HEAD+"^{tree}")==RTREE and cmd(ROOT,"git","rev-parse",HEAD+":"+TARGET)==BLOB,"R4_TREE")
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==125 and z.testzip() is None,"R4_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in names}
        def j(n):return json.loads(z.read(PREFIX+n))
        fixed={"sandbox.json":"92ad2b1983a0408c12c0b07a34a157ff6599037d10ddf0a7c82538a1c0da95cd","binding.json":"30493c35460c47e454180bfd699ca0a1fb081398f705ba00943e0388fd0c837c","inventory.json":"e888c41e8cfb4a31c6be9de8dd1259536879410c8de5ee4f33fd04b62feddbe7","mcp-full.json":"e0c84747b5fdd8099560246c53281629e2e86583d0983752c4ee6cd9254b98d6","mcp.json":"d7421b8dfb20bae711b0e36f09ad5f94cb8cc996867df06f21cc5a10b3348ce7","declaration-observations.json":"d21047f524a08f4a274839ff11c76b7e661abbcef116c94e4736c39f7a3c4da8","parent-evidence.json":"1a636c2b75d71f0abd344c2752cda8450f6e9c2d3a0c0bf712be4804ed4b502d","capsule-reuse.json":"dbe4c28b601ad8da9a33f4bef12c3f67d728905e118e52ecfdfaab662c5a7207","r1-archive-audit.json":"9e65209751a1bd7e776af8fa9b4258ab3d51a5f6a8bafe1d5191d917756b5b82","r2-archive-audit.json":"efc205f21ed29b30760283a97f22e7007c52763a43b5f206230d2af5ff9d187a","r3-codeai-audit.json":"d29f34a69cb3a37ac2a2996a047a9f8e447b30867b576cef66f17dbd4dd75716","candidate-source.lean":SOURCE_SHA}
        for n in ("expected-inputs.json","inputs-before.json","inputs-after-mcp.json","inputs-after-direct.json"):fixed[n]=INPUTS
        need(all(hashes[PREFIX+n]==v for n,v in fixed.items()),"R4_FIXED_MEMBERS")
        b=j("binding.json");s=j("sandbox.json");m=j("mcp.json");inv=j("inventory.json");ns=[d["name"] for d in inv];th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(b["head"]==HEAD and b["tree"]==RTREE and b["base"]==BASE and b["base_tree"]==TREE and b["source_blob"]==BLOB and b["source_sha256"]==SOURCE_SHA and b["run"]==RUN,"R4_BINDING")
        raw=z.read(PREFIX+"candidate-source.lean")
        need(raw==(ROOT/SOURCE).read_bytes()==git("show",HEAD+":"+TARGET) and blob(ROOT/SOURCE)==BLOB,"R4_FIXED_SOURCE")
        need(len(ns)==len(set(ns))==65 and len(th)==46 and s["status"]=="HOLD" and s["head"]==HEAD and s["run"]==RUN and s["source_lines"]==983 and s["declarations"]==65 and s["theorems"]==46 and s["input_stable"] is True and s["mcp"]==m and s["parent_audit"] is None and s["direct"] is None and s["lake"] is None and not s["independent_ci"] and not s["merge_authority"],"R4_SCOPE")
        need(m["passed"] is False and m["errors"]==[["full","MCP_DIAGNOSTICS_OR_AXIOMS"]] and m["full_coverage"]==dict(success=False,partial=False,timed_out=False,failed_dependencies=[]),"R4_MCP_STATUS")
        full=structured(j("mcp-full.json"));aa,ee=audit("\n".join(i["message"] for i in full["items"]),NS,ns)
        diag=[i for i in full["items"] if i["severity"] in ("error","warning")]
        need(full["success"] is False and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and len(diag)==1 and diag[0]["line"]==889 and diag[0]["column"]==48 and diag[0]["message"]==FAIL and diag[0]["severity"]=="error","R4_RAW_DIAGNOSTIC")
        need(good(ee) and aa==m["axioms"]==s["expected_axiom_sets"] and aa[r4.GENERIC]==[] and all(set(v)==AX for n,v in aa.items() if n!=r4.GENERIC),"R4_AXES")
        observations=j("declaration-observations.json")
        need(len(observations)==65 and [x["name"] for x in observations]==ns and sum(x["state"]=="standard_axioms_observed" for x in observations)==64 and sum(x["state"]=="diagnostic_observed" for x in observations)==1,"R4_OBSERVATIONS")
        for i,n in enumerate(th):
            row=structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and normalized(row["axioms"])==m["theorems"][n]==aa[n],"R4_INDIVIDUAL:"+n)
        inp=j("inputs-before.json")
        need(inp==j("expected-inputs.json")==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"R4_INPUT_STABILITY")
        sel=json.loads(z.read(CODEAI_PREFIX+"selection.json"));native=json.loads(z.read(CODEAI_PREFIX+"synthesis-receipt.json"));tests=json.loads(z.read(CODEAI_PREFIX+"portfolio-tests.json"))
        need(hashes[CODEAI_PREFIX+"selection.json"]=="d8452a7b344831567d913d28893f29e9b5a9835502c7815138e250f9dd7da001" and hashes[CODEAI_PREFIX+"synthesis-receipt.json"]=="0adf9b60616901330dde8e46c123017b74936b58af4ade5498457c9b65a4e652" and hashes[CODEAI_PREFIX+"portfolio-tests.json"]=="fde79bd4bc382d8aa269afb4c0ee54592c17b0a5cc63d84584a4810d91561eaa","R4_CODEAI_FIXED")
        need(sel["run"]==RUN and sel["head"]==HEAD and sel["tests"]==tests and len(tests)==2 and all(x["passed"] for x in tests) and tests[0]["logs"]==tests[1]["logs"] and sel["selected"] in tests and native["generated_candidate_count"]==2 and native["candidate_selected"] is False and native["merge_authority_granted"] is False and not sel["lean_certified"] and not sel["merge_authority"],"R4_CODEAI_REPLAY")
        for n in ("r2","r3"):
            l=sel["selected"]["logs"][n]
            need(l["passed"] and l["sha256"]==hashes["v654-"+n+"-job.log"] and all(hashes[CODEAI_PREFIX+x["proposal_id"]+"/"+n+".log"]==l["sha256"] for x in tests),"R4_TRANSPORT_BYTES:"+n)
        need(hashes["v654-r2-original.zip"]==r4.R2_DIGEST and hashes["v654-r3-original.zip"]=="f054e3034057bf31fa7f98ebefb7a93aa46e64cbe6f99b365d5de6e1b0c3c7a0","R4_NESTED")
        for n,count in (("v654-r2-original.zip",11),("v654-r3-original.zip",10)):
            with zipfile.ZipFile(io.BytesIO(z.read(n))) as q:need(len(q.namelist())==len(set(q.namelist()))==count and q.testzip() is None,"R4_NESTED_CRC:"+n)
        if stage:stage_old(z,t)
        for n in ("v654-r2-original.zip","v654-r3-original.zip","v654-r2-job.log","v654-r3-job.log"):
            need(sha(t/n)==hashes[n],"R4_STAGED:"+n)
        report=dict(status="R4_FULL_MCP_SINGLE_PARSER_OBSTRUCTION_REOBSERVED",head=HEAD,tree=RTREE,run=RUN,job=JOB,artifact=ART,zip_sha256=DIGEST,member_sha256=hashes,source_sha256=SOURCE_SHA,all_declarations=65,all_theorems=46,expected_axes=aa,diagnostics=diag,observations=observations,raw_mcp_sha256=hashes[PREFIX+"mcp-full.json"],historical_codeai_selection=sel["selected"]["proposal_id"],no_direct_evaluation=True)
        save(out/"r4-archive-audit.json",report)
        return dict(report=report,axes=aa,inventory=inv,theorems=m["theorems"],inputs=inp,graph=j("dependency-closure.json"),capsule=j("capsule-reuse.json"),parent=j("parent-evidence.json"),text=raw.decode())

def variants(text):
    anchor="/-- Exact strict inverse data for the intrinsic arbitrary-cone\nbicategory and the actual global bicategory. -/\nuniverse uF uI\n\n/-- The record container has no dependence on a chosen bicategory."
    need(text.count(anchor)==1,"EXACT_PARSER_BOUNDARY")
    a=text.replace(anchor,anchor.replace("/-- Exact strict inverse","/- Exact strict inverse",1),1)
    b=text.replace(anchor,"universe uF uI\n\n/-- Exact strict inverse data for the intrinsic arbitrary-cone\nbicategory and the actual global bicategory.\nThe record container has no dependence on a chosen bicategory.",1)
    need(a!=text and b!=text and a!=b,"DISTINCT_REPAIR_CANDIDATES")
    return {"a-comment-kind":a,"b-universe-before-merged-doc":b}

def inventory(txt):
    return [dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV654\w+)",txt)]

def source_guard(txt,v):
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    before=without_comments_strings(v["text"]);after=without_comments_strings(txt)
    need(re.sub(r"\s+"," ",before).strip()==re.sub(r"\s+"," ",after).strip(),"MATHEMATICAL_TOKEN_RETENTION")
    ds=inventory(txt);names=[d["name"] for d in ds]
    need([(d["kind"],d["name"]) for d in ds]==[(d["kind"],d["name"]) for d in v["inventory"]] and len(names)==len(set(names))==65 and sum(d["kind"]=="theorem" for d in ds)==46 and names==re.findall(r"(?m)^#print axioms ([sS]electedV654\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"CANDIDATE_INVENTORY")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",after),"FORBIDDEN")
    return ds

def portfolio(out,v):
    need(git("diff","--name-status",BASE,"HEAD","--","runtime","examples","lean-toolchain","lake-manifest.json")==b"","NATIVE_KERNEL_UNCHANGED")
    for p,h in NATIVE.items():need(blob(ROOT/p)==h,"NATIVE_BLOB:"+p)
    repo={}
    for p,h in SOURCES.items():
        raw=git("show",HEAD+":"+p)
        need(hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()==h,"R4_SOURCE:"+p)
        repo[p]=raw.decode()
    for p in ("lean-toolchain","lake-manifest.json"):repo[p]=git("show",HEAD+":"+p).decode()
    need(repo[TARGET]==v["text"],"ARCHIVE_SOURCE_BINDING")
    strategies=variants(repo[TARGET])
    for txt in strategies.values():source_guard(txt,v)
    now=int(time.time());o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    intent=deepcopy(o["intent_packet"])
    intent.update(intent_id="qi-v654-r5-parser-repair",intent_revision="r5",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["repair only R4 doc-comment placement","retain all 65 declarations, 46 theorems, both inverse laws and expected axiom sets","real full MCP before direct Lean"],assumptions=["complete archived R4 full MCP and every individual theorem response reobserved","authored strategies are deterministic bounded proposals, not live inference"],preserved_invariants=["append-only historical evidence","no proof-token change","three-path axiom equality","no selection authority from ranking"],forbidden_changes=["no canonical mutation by CodeAI","no new axioms or weakening","no skipping MCP"],success_criteria=["apply exact admitted diffs in isolated workspaces","evaluate full actual MCP for each attempted repair","only MCP GREEN permits direct Lean and Lake"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    intent=obs.seal(intent,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=HEAD,source_branch=BRANCH,tree_digest=RTREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(v["report"]),canonical_digest(SOURCES),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id="qi-v654-r5-"+os.environ["GITHUB_RUN_ID"],nonce_digest=digest((HEAD+os.environ["GITHUB_RUN_ID"]).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=HEAD,allowed_source_branches=[BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=intent,repository_observation=ro,observation_policy=op)
    save(out/"observation-input.json",dict(intent=intent,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"])
    req.update(request_id="qi-v654-r5-codeai-lean-portfolio",request_revision="r5",intent_text="Repair only the parser obstruction in the complete fixed R4 Lean source. Full declaration observation (including the exact raw error and all 65 declaration states): "+json.dumps(v["report"]["observations"],ensure_ascii=False,sort_keys=True)+". Preserve all theorem and axiom requirements.",candidate_count=2,request_created_epoch=now,requirement_trace_ids=["r4:48221174921:148021471137:full-mcp-889"],test_plan_ids=["exact-diff","proof-token-retention","real-full-mcp","46-individual-theorems","direct-only-after-MCP-GREEN","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=2,maximum_proposals=2,maximum_raw_output_bytes=200000,maximum_intent_bytes=100000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(repo),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=HEAD,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[TARGET],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def authored_strategy(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="r5",edits=[dict(path=TARGET,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+os.environ["GITHUB_RUN_ID"],producer_session_id=label+"-session-"+os.environ["GITHUB_RUN_ID"],response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:authored_strategy(k,prompt)) for k in strategies]
    res=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=res.status,issues=list(res.issues),attempts=[asdict(x) for x in res.attempts],receipt=res.receipt))
    need(res.status==synth.STATUS_READY and len(res.candidates)==2 and res.receipt is not None,"NATIVE_SYNTHESIS_FAILED")
    native=res.receipt
    need(all(native[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"NATIVE_AUTHORITY_BOUNDARY")
    save(out/"synthesis-receipt.json",native)
    rows=[]
    for c in res.candidates:
        label=c.proposal_id;p=c.patch_candidate
        need(label in strategies and p["source_commit_sha"]==HEAD and p["changed_paths"]==[TARGET] and p["modified_paths"]==[TARGET],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=Path(os.environ["RUNNER_TEMP"])/("qi-v654-r5-diff-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/TARGET,repo[TARGET].encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/TARGET).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZED_BYTES")
        source_guard(raw.decode(),v);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),source_sha256=digest(raw),source_blob=blob(work/TARGET),source_lines=len(raw.decode().splitlines()),scope_verified=True,actual_mcp_evaluated=False))
    need(set(x["proposal_id"] for x in rows)==set(strategies),"COMPLETE_PORTFOLIO")
    save(out/"portfolio.json",dict(status="NATIVE_CODEAI_PORTFOLIO_ADMITTED_NOT_CERTIFIED",run=int(os.environ["GITHUB_RUN_ID"]),head=os.environ["GITHUB_SHA"],failure_head=HEAD,failure_artifact=ART,archive_sha256=DIGEST,receipt_sha256=sha(out/"synthesis-receipt.json"),candidates=rows,lean_certified=False,merge_authority=False))
    print("QI_V654_R5_NATIVE_CODEAI_PORTFOLIO_READY",json.dumps(rows,sort_keys=True),flush=True)

def binding(root,cur,out):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==BASE,"HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD^1")==BASE1 and cmd(root,"git","rev-parse","HEAD^2")==BASE2,"CANONICAL")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",BASE,h).splitlines())=={"A\t"+p for p in ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","diff","--no-renames","--name-status",BASE1,BASE)=="A\t"+str(sb.prev.SOURCE),"CERTIFIED_ADDITIVE_PARENT")
    need(cmd(cur,"git","rev-parse",HEAD+"^{tree}")==RTREE,"R4_GIT_TREE")
    need(blob(cur/SOURCE)==BLOB and blob(root/sb.prev.SOURCE)==sb.prev.BLOB and sha(root/sb.prev.SOURCE)==sb.ind.SRC,"SOURCE_BYTES")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="","TRACKED_INPUTS")
    need(not (root/SOURCE).exists(),"FRESH_SOURCE")
    t=Path(os.environ["RUNNER_TEMP"]);helper=t/"qi-v652-fixed-helpers"
    helpers={"qi_v652_r1_sandbox.py":"43f99b9725b584ec7bd90ad139275e73a41e1bcc","qi_v652_r1_independent.py":"844384f30087f85b9cc945bc2d337adb7685fbe2","qi_v653_r1_sandbox.py":"d42e1fb7bf3e91cc806dd4b9f1897f21cdd21729","qi_v653_r1_independent.py":"8bcfe423df1606818238800fa2f19482788f7ff9","qi_v654_r1_sandbox.py":"3ea494e2a731db65f4e673738283da81ccb5c165"}
    need(all(blob(helper/n)==s for n,s in helpers.items()),"FIXED_HELPERS")
    need(blob(helper/"qi_v654_r4_sandbox.py")=="8173291386a68aa5027315ed440513cd143dcd37","R4_HELPER")
    cr=read(t/"v654-cache-run.json");ca=read(t/"v654-cache-artifact.json")
    need(cr["id"]==sb.CACHE_RUN and cr["head_sha"]==BASE1 and cr["status"]=="completed" and cr["conclusion"]=="success","CACHE_RUN")
    need(ca["id"]==sb.CACHE_ART and ca["workflow_run"]["id"]==sb.CACHE_RUN and ca["workflow_run"]["head_sha"]==BASE1 and ca["size_in_bytes"]==sb.CACHE_SIZE and ca["digest"]=="sha256:"+sb.CACHE_DIGEST and not ca["expired"],"CACHE_ART")
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=h,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),source_blob=BLOB,source_sha256=sha(cur/SOURCE),r4_head=HEAD,r4_tree=RTREE,r4_run=RUN,r4_artifact=ART,helpers=helpers,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))


def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path);p.add_argument("--out",type=Path,required=True);p.add_argument("--archive-preflight",action="store_true");x=p.parse_args()
    cur=Path.cwd().resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    need(cur==ROOT and cmd(cur,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and cmd(cur,"git","rev-parse","HEAD^")==BASE,"RESEARCH_HEAD")
    v=verify_r4(out,stage=x.archive_preflight)
    r4.verify_r2(cur,out)
    old=r4.verify_r1(cur,out)
    need(v["axes"]==dict(old["axes"],**{r4.GENERIC:[]}) and v["theorems"]==old["old_theorems"] and v["inputs"]==old["inputs"] and v["graph"]==old["graph"],"R1_R4_EVIDENCE_CHAIN")
    if x.archive_preflight:
        portfolio(out,v)
        return 0
    need(x.root is not None,"CANONICAL_WORKSPACE_REQUIRED")
    root=x.root.resolve();binding(root,cur,out)
    q=Path(os.environ["RUNNER_TEMP"])/"qi-v654-r5-preflight";pf=read(q/"portfolio.json");native=read(q/"synthesis-receipt.json")
    need(pf["status"]=="NATIVE_CODEAI_PORTFOLIO_ADMITTED_NOT_CERTIFIED" and pf["head"]==os.environ["GITHUB_SHA"] and pf["run"]==int(os.environ["GITHUB_RUN_ID"]) and pf["failure_head"]==HEAD and pf["failure_artifact"]==ART and pf["archive_sha256"]==DIGEST and pf["receipt_sha256"]==sha(q/"synthesis-receipt.json") and not pf["lean_certified"] and not pf["merge_authority"],"PORTFOLIO_BINDING")
    need(native["generated_candidate_count"]==2 and native["provider_call_count"]==2 and not native["candidate_selected"] and not native["patch_applied"] and not native["merge_authority_granted"],"PORTFOLIO_AUTHORITY")
    candidates=pf["candidates"];forms=variants(v["text"])
    need(len(candidates)==2 and set(c["proposal_id"] for c in candidates)==set(forms),"PORTFOLIO_SCOPE")
    for c in candidates:
        d=q/c["proposal_id"];path=d/"candidate-source.lean";p=read(d/"candidate.json")
        need(p["source_commit_sha"]==HEAD and p["changed_paths"]==[TARGET] and p[CANDIDATE_DIGEST_FIELD]==c["candidate_digest"] in native["generated_candidate_digests"] and sha(d/"candidate.diff")==c["diff_sha256"] and sha(path)==c["source_sha256"] and blob(path)==c["source_blob"] and path.read_text()==forms[c["proposal_id"]],"PORTFOLIO_CANDIDATE_BYTES")
        source_guard(path.read_text(),v)
    want,capsule,pnames,pax=parent_evidence(root,out)
    parent=read(out/"parent-evidence.json")
    need({k:x for k,x in parent.items() if k!="seconds"}=={k:x for k,x in v["parent"].items() if k!="seconds"},"PARENT_REOBSERVATION")
    need(want==v["inputs"] and len(capsule)==49 and sum(map(len,capsule.values()))==31259592,"CAPSULE_SCOPE")
    need(set(capsule)==set(v["capsule"]["restored"]) and all(dict(bytes=len(raw),sha256=digest(raw))==v["capsule"]["restored"][m] for m,raw in capsule.items()),"CAPSULE_BYTES")
    graph=graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(graph==v["graph"],"EXACT_DEPENDENCY_CLOSURE")
    before=restore_dependencies(root,out,want,capsule)
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    expected_axes=v["axes"];attempts=[];selected=None
    for c in sorted(candidates,key=lambda x:(x["rank"],x["proposal_id"])):
        d=out/"attempts"/c["proposal_id"];d.mkdir(parents=True,exist_ok=False)
        raw=(q/c["proposal_id"]/"candidate-source.lean").read_bytes();txt=raw.decode();ds=source_guard(txt,v);names=[d["name"] for d in ds]
        need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
        write(target,raw);write(d/"candidate-source.lean",raw);save(d/"inventory.json",ds)
        mp=evaluate_mcp(root,ds,txt,d)
        mid,md=snapshot(root,want);save(d/"inputs-after-mcp.json",mid);save(d/"after-mcp-differences.json",md)
        stable=not md and mid==before and sha(target)==digest(raw)
        ok=bool(mp["passed"] and mp["axioms"]==expected_axes and mp["theorems"]==v["theorems"] and stable)
        row=dict(proposal_id=c["proposal_id"],source_sha256=digest(raw),source_blob=blob(target),mcp_passed=mp["passed"],axiom_sets_match=mp["axioms"]==expected_axes,individual_theorems_match=mp["theorems"]==v["theorems"],stable_inputs=stable,eligible=ok,coverage=mp["full_coverage"],seconds=mp["seconds"])
        save(d/"attempt.json",row);attempts.append(row)
        if ok:
            selected=c
            for file in d.iterdir():
                if file.is_file():write(out/file.name,file.read_bytes())
            break
        need(stable and not ole.exists(),"FAILED_ATTEMPT_INPUT_OR_OLEAN_MUTATION")
        # Preserve the exact failed source and all evidence, remove only its
        # disposable evaluation copy. No tracked source is ever rewritten.
        target.unlink()
        cov=mp["full_coverage"]
        if not cov or cov.get("partial") or cov.get("timed_out") or cov.get("failed_dependencies"):break
    save(out/"repair-selection.json",dict(status="MCP_ELIGIBLE_REPAIR" if selected else "HOLD",attempts=attempts,selected=selected,not_evaluated=[c["proposal_id"] for c in candidates if c["proposal_id"] not in {a["proposal_id"] for a in attempts}],source_failure_artifact=ART,portfolio_sha256=sha(q/"portfolio.json"),native_synthesis_sha256=sha(q/"synthesis-receipt.json"),selection_authority="actual_MCP_and_exact_axiom_gate_not_CodeAI_rank",merge_authority=False))
    if selected is None:
        save(out/"sandbox.json",dict(status="HOLD",head=os.environ["GITHUB_SHA"],base=BASE,run=int(os.environ["GITHUB_RUN_ID"]),attempts=attempts,stage="actual_mcp",direct=None,lake=None,independent_ci=False,merge_authority=False))
        return 2
    need(sha(target)==selected["source_sha256"] and blob(target)==selected["source_blob"],"SELECTED_SOURCE")
    pa=direct=lake=None
    if mp["passed"] and mp["axioms"]==expected_axes and mp["theorems"]==v["theorems"] and not md and mid==before:
        pf=out/"parent-audit.lean";pf.write_text("import "+PMOD+"\n"+"".join("#print axioms "+PNS+n+"\n" for n in pnames))
        rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
        a,e=audit(log,PNS,pnames)
        pa=dict(passed=rc==0 and a==pax and good(e) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,seconds=sec);save(out/"parent-audit.json",pa)
        if pa["passed"]:
            dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
            a,e=audit(log,NS,names)
            direct=dict(passed=rc==0 and good(e) and a==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=a,issues=e,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
            if direct["passed"]:
                rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
                ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
                ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
                a,e=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
                lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(e) and a==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=a,issues=e,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
                save(out/"lake.json",lake)
                if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd=snapshot(root,want);save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=not md and not fd and before==mid==final and sha(target)==selected["source_sha256"]
    ok=bool(mp["passed"] and mp["axioms"]==expected_axes and mp["theorems"]==v["theorems"] and pa and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V654_R5_SANDBOX_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],base=BASE,base_tree=TREE,source_blob=selected['source_blob'],source_sha256=selected['source_sha256'],original_source_blob=BLOB,r4_failure_artifact=ART,r4_failure_reobserved=True,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=len(txt.splitlines()),declarations=65,theorems=46,mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,matched_local_dependencies=1000 if stable else None,parent_independent_reobserved=True,r1_failure_reobserved=True,r2_failure_reobserved=True,r3_failure_reobserved=True,codeai_repair_receipt=read(out/"repair-selection.json"),expected_axiom_sets=expected_axes,independent_ci=False,merge_authority=False,arbitrary_exact_compatible_nonstrict_bicategory_isomorphism="PROVED" if ok else "NOT_CERTIFIED",arbitrary_weak_transition_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
