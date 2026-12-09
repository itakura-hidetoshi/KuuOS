#!/usr/bin/env python3
"""Native CodeAI governed repair portfolio for R3 log transport.
Authored strategies are deterministic candidate producers, not live model
inference. CodeAI generates advisory patches; a separate bounded runner
tests exact patch bytes. No authority is derived from preference."""
from copy import deepcopy
from dataclasses import asdict
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time
import zipfile

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
    SOURCE_RECEIPT_DIGEST_FIELD, CANDIDATE_DIGEST_FIELD, canonical_digest, seal
)

BASE="82af4f2c8318fc2d5aaffd950d83576da5e9da40"
HEAD="7674186c3ca5efb0538af40a79a1e8f0c4375188"
TREE="6d66908a53e5ac4d4dedee0c0cbc4227e48ff981"
BRANCH="validation/qi-v654-r3-harness-import-repair-20261209"
WF=".github/workflows/qi-v654-r3-sandbox.yml"
TARGET="scripts/qi_v654_r4_log_transport.sh"
SOURCES={
    WF:"7a48bc8b78371d3d12480b95e1d9f3937a9b0a1b",
    "scripts/qi_v654_r3_sandbox.py":"22461aeb8c218a560f267b98bfd0953f5771b2fb",
    "formal/KUOS/Architecture/QiC60SharedEdgeArbitraryNonStrictIsomorphismV6_54.lean":"336840fd64956317a811766e992edd7dedbb7a67",
}
NATIVE={
    "runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
    "runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
    "runtime/kuuos_codeai_autonomous_structured_edit_types_v0_1.py":"7633194d0626045b6d6a2a04822fee4a5aa39f03",
    "runtime/kuuos_codeai_autonomous_structured_edit_provider_v0_1.py":"ae823019fdc8b638189570f2f53c3674f74d181d",
}
R3_DIGEST="f054e3034057bf31fa7f98ebefb7a93aa46e64cbe6f99b365d5de6e1b0c3c7a0"
FAIL="the response contains terminal escape sequences; pass --allow-escape-sequences to output it anyway"
OLD='gh api "repos/$GITHUB_REPOSITORY/actions/jobs/148012971823/logs" > "$RUNNER_TEMP/v654-r2-job.log"'

def need(x,msg):
    if not x: raise RuntimeError(msg)

def sha(raw):return hashlib.sha256(raw).hexdigest()
def blob(raw):return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()
def git(*args):return subprocess.check_output(["git",*args],cwd=ROOT)
def read(p):return json.loads(p.read_bytes())
def write(p,raw):
    with p.open("xb") as f:f.write(raw)
def save(p,obj):write(p,(json.dumps(obj,sort_keys=True,ensure_ascii=False)+"\n").encode())
def fixture(name):return read(ROOT/"examples"/name)

def evidence(temp,out):
    p=temp/"v654-r3-original.zip";raw=p.read_bytes()
    need(len(raw)==11028 and sha(raw)==R3_DIGEST,"R3_ARCHIVE_BYTES")
    r=read(temp/"v654-r3-run.json");a=read(temp/"v654-r3-artifact.json");j=read(temp/"v654-r3-jobs.json")["jobs"]
    need(r["id"]==48219904387 and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="failure","R3_RUN")
    need(a["id"]==16245217107 and a["workflow_run"]["id"]==48219904387 and a["workflow_run"]["head_sha"]==HEAD and a["digest"]=="sha256:"+R3_DIGEST and a["size_in_bytes"]==11028 and not a["expired"],"R3_ARTIFACT")
    need(len(j)==1 and j[0]["id"]==148017114243 and j[0]["head_sha"]==HEAD and j[0]["conclusion"]=="failure","R3_JOB")
    failed=[s["name"] for s in j[0]["steps"] if s["conclusion"]=="failure"]
    need(failed==["Retrieve exact R2 and nested R1 failures, parent original and fixed historical verification code"],"R3_FAILURE_STEP")
    with zipfile.ZipFile(p) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==10 and z.testzip() is None and z.read("v654-r2-job.log")==b"" and not any(n.endswith(".zip") for n in names),"R3_PRE_LEAN_FAILURE")
        hashes={n:sha(z.read(n)) for n in names}
    ev=dict(status="OBSERVED_PRE_LEAN_LOG_TRANSPORT_FAILURE",run=48219904387,job=148017114243,artifact=16245217107,head=HEAD,zip_sha256=R3_DIGEST,member_sha256=hashes,failed_step=failed[0],diagnostic_from_github_mcp=FAIL,math_evaluated=False)
    save(out/"failure-observation.json",ev)
    return ev

def portfolio(temp,out,ev):
    need(git("rev-parse",HEAD+"^{tree}").decode().strip()==TREE,"R3_TREE")
    need(git("rev-parse","HEAD^").decode().strip()==BASE,"BASE")
    need(git("diff","--name-status",BASE,"HEAD","--","runtime","examples","lean-toolchain","lake-manifest.json")==b"","NATIVE_KERNEL_UNCHANGED")
    for p,h in NATIVE.items():need(blob((ROOT/p).read_bytes())==h,"NATIVE_BLOB:"+p)
    repo={}
    for p,h in SOURCES.items():
        b=git("show",HEAD+":"+p);need(blob(b)==h,"R3_SOURCE:"+p);repo[p]=b.decode()
    for p in ("lean-toolchain","lake-manifest.json"):
        repo[p]=git("show",HEAD+":"+p).decode()
    need(repo[WF].count(OLD)==1 and not (ROOT/TARGET).exists(),"EXACT_FAILURE_BOUNDARY")
    need(blob((ROOT/list(SOURCES)[2]).read_bytes())==SOURCES[list(SOURCES)[2]],"MATH_UNCHANGED")
    now=int(time.time());o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    intent=deepcopy(o["intent_packet"])
    intent.update(intent_id="qi-v654-r4-log-repair",intent_revision="r4",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["repair R3 raw log retrieval only","retain R1/R2/R3 originals and R2 Lean source","test all admitted transport candidates before Lean"],assumptions=["the R3 job log was observed through GitHub MCP","authored strategies are bounded proposals, not proof or live model inference"],preserved_invariants=["append-only","no Lean source change","three-path axiom equality","no authority from candidate ranking"],forbidden_changes=["no canonical mutation by CodeAI","no weakening of verification","no token disclosure"],success_criteria=["retrieve both exact job logs to files without terminal rendering","preserve observed failure signatures","apply only a tested exact diff"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    intent=obs.seal(intent,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=HEAD,source_branch=BRANCH,tree_digest=TREE,dependency_lock_digest=sha(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(ev),canonical_digest(SOURCES),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id="qi-v654-r4-"+os.environ["GITHUB_RUN_ID"],nonce_digest=sha((HEAD+os.environ["GITHUB_RUN_ID"]).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=HEAD,allowed_source_branches=[BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    observed=obs.build_codeai_intent_repository_observation_envelope(intent_packet=intent,repository_observation=ro,observation_policy=op)
    save(out/"observation-input.json",dict(intent=intent,repository=ro,policy=op,source_sha256={k:sha(v.encode()) for k,v in repo.items()}))
    need(observed.status==obs.STATUS_READY and observed.receipt is not None,"NATIVE_OBSERVATION:"+repr(observed))
    source=observed.receipt;save(out/"observation-receipt.json",source)
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]);req.update(request_id="qi-v654-r4-codeai-portfolio",request_revision="r4",intent_text="Observed R3 retrieval failure: "+FAIL+". Full failing workflow and verifier are bound in the snapshot. Generate only a new read-only log transport helper; no changes to Lean, archive validators or prior sources.",candidate_count=2,request_created_epoch=now,requirement_trace_ids=["r3:48219904387:148017114243:log-transport"],test_plan_ids=["bash-syntax","r2-r3-real-log-retrieval","raw-byte-comparison","full-archival-preflight","actual-Lean-MCP-before-direct"],risk_labels=["ci_harness"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=2,maximum_proposals=2,maximum_raw_output_bytes=12000,maximum_repository_snapshot_bytes=300000,allowed_repository_path_prefixes=[WF,"scripts/qi_v654_r3_sandbox.py","formal/KUOS/Architecture/QiC60SharedEdgeArbitraryNonStrictIsomorphismV6_54.lean","lean-toolchain","lake-manifest.json"],forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=HEAD,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[TARGET],forbidden_path_prefixes=[],known_risk_labels=["ci_harness"],handover_risk_labels=[],maximum_patch_bytes=12000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    common='#!/usr/bin/env bash\nset -euo pipefail\ntest "$#" = 2\ncase "$1" in 148012971823|148017114243) ;; *) exit 64;; esac\ntest ! -e "$2"\n'
    strategies={
        "a-gh-escape-file":common+'gh api --allow-escape-sequences "repos/itakura-hidetoshi/KuuOS/actions/jobs/$1/logs" > "$2"\ntest -s "$2"\n',
        "b-https-redirect-file":common+'curl --fail --silent --show-error --location --proto "=https" --proto-redir "=https" --max-time 180 --header "Authorization: Bearer ${GH_TOKEN:?}" --header "Accept: application/vnd.github+json" --output "$2" "https://api.github.com/repos/itakura-hidetoshi/KuuOS/actions/jobs/$1/logs"\ntest -s "$2"\n',
    }
    def authored_strategy(label,prompt):
        need(prompt["repository_files"]==repo and prompt["repository_files"][WF].count(OLD)==1,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="r4",edits=[dict(path=TARGET,operation="add",new_content=strategies[label])],risk_labels=["ci_harness"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+os.environ["GITHUB_RUN_ID"],producer_session_id=label+"-session-"+os.environ["GITHUB_RUN_ID"],response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:authored_strategy(k,prompt)) for k in strategies]
    result=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=result.status,issues=list(result.issues),attempts=[asdict(x) for x in result.attempts],receipt=result.receipt))
    need(result.status==synth.STATUS_READY and len(result.candidates)==2 and result.receipt is not None,"NATIVE_SYNTHESIS_FAILED")
    receipt=result.receipt
    need(all(receipt[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"NATIVE_AUTHORITY_BOUNDARY")
    save(out/"synthesis-receipt.json",receipt)
    return result,strategies

def replay(temp,out,result,strategies):
    rows=[];valid=[]
    for c in result.candidates:
        label=c.proposal_id;need(label in strategies,"UNKNOWN_PROPOSAL")
        p=c.patch_candidate
        need(p["source_commit_sha"]==HEAD and p["changed_paths"]==p["added_paths"]==[TARGET],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=d/"work";work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        script=work/TARGET;need(script.read_bytes()==strategies[label].encode(),"EXACT_GENERATED_BYTES")
        subprocess.run(["bash","-n",str(script)],check=True)
        logs={};ok=True
        for name,job in (("r2",148012971823),("r3",148017114243)):
            target=d/(name+".log")
            pr=subprocess.run(["bash",str(script),str(job),str(target)],capture_output=True,timeout=200)
            write(d/(name+".stderr"),pr.stderr)
            raw=target.read_bytes() if target.is_file() else b""
            txt=raw.decode("utf-8",errors="replace")
            signature=("NameError: name 'subprocess' is not defined." in txt and 'qi_v654_r2_sandbox.py", line 110, in verify_r1' in txt and "QI_V654_MCP_ALL_DECLARATIONS" not in txt) if name=="r2" else (FAIL in txt and "##[error]Process completed with exit code 1." in txt)
            passed=pr.returncode==0 and bool(raw) and signature
            logs[name]=dict(job=job,returncode=pr.returncode,bytes=len(raw),sha256=sha(raw),signature=signature,passed=passed)
            ok=ok and passed
        row=dict(proposal_id=label,rank=c.rank,candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff.read_bytes()),materialized_sha256=sha(script.read_bytes()),logs=logs,passed=ok)
        save(d/"test-result.json",row);rows.append(row)
        if ok:valid.append(row)
    save(out/"portfolio-tests.json",rows)
    need(bool(valid),"NO_REPLAY_SUCCESS")
    if len(valid)>1:need(all(v["logs"]==valid[0]["logs"] for v in valid),"CROSS_TRANSPORT_BYTES_DIVERGE")
    selected=min(valid,key=lambda v:(v["rank"],v["proposal_id"]))
    for n in ("r2","r3"):
        raw=(out/selected["proposal_id"]/(n+".log")).read_bytes()
        need(sha(raw)==selected["logs"][n]["sha256"],"SELECTED_LOG_BYTES")
        write(temp/("v654-"+n+"-job.log"),raw)
    receipt=dict(status="TESTED_REPAIR_TRANSPORT_SELECTED",run=int(os.environ["GITHUB_RUN_ID"]),head=os.environ["GITHUB_SHA"],failure_head=HEAD,failure_artifact=16245217107,source_observation_receipt_sha256=sha((out/"observation-receipt.json").read_bytes()),synthesis_receipt_sha256=sha((out/"synthesis-receipt.json").read_bytes()),native_codeai_receipt_digest=result.receipt[synth.RECEIPT_DIGEST_FIELD],candidate_count=len(rows),selected=selected,tests=rows,selection_by="separate bounded execution comparison, not CodeAI preference authority",lean_certified=False,merge_authority=False)
    save(out/"selection.json",receipt)
    print("QI_V654_CODEAI_TESTED_TRANSPORT",json.dumps(dict(selected=selected["proposal_id"],passed=len(valid),candidates=len(rows)),sort_keys=True),flush=True)

def main():
    p=argparse.ArgumentParser();p.add_argument("--out",type=Path,required=True);p.add_argument("--temp",type=Path,required=True);a=p.parse_args()
    out=a.out.resolve();out.mkdir(parents=True,exist_ok=False);temp=a.temp.resolve()
    ev=evidence(temp,out);result,strategies=portfolio(temp,out,ev);replay(temp,out,result,strategies)
if __name__=="__main__":main()
