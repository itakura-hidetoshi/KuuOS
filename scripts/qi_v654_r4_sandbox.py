#!/usr/bin/env python3
"""R4: require the actual native CodeAI tested log-transport portfolio.
Preserve R3 pre-Lean failure; retain R2 mathematics and all R1/R2 audits.
Preserve and reobserve R2 pre-Lean failure, R1 bytes and the single imported-structure
axiom discrepancy. Keep all mathematical operations and inverse laws;
separate the axiom-free generic record and concrete type alias.
Fresh complete actual MCP precedes direct Lean and Lake import."""
import argparse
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

sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"))
import qi_v654_r1_sandbox as sb

BASE,TREE,BASE1,BASE2=sb.BASE,sb.TREE,sb.BASE1,sb.BASE2
SOURCE,MOD,NS,PMOD,PNS=sb.SOURCE,sb.MOD,sb.NS,sb.PMOD,sb.PNS
BLOB="336840fd64956317a811766e992edd7dedbb7a67"
HEAD="dd3dbdad9e2ba32eba5a9f3f43c80dd11526f24d"
RTREE="133715af744bec225a1cfdfed1dff2282075a435"
RUN=48188004750
JOB=147908071675
ART=16230627500
SIZE=25730065
DIGEST="4242e41fad523012e36e8740b3da1437de1dc414b7a8cfb966b72d437aff44e3"
RECEIPT="5558ec8e53741b8a87c42f1aa04ecd04f740216c795272e5292577c29b46eb7e"
SOURCE_SHA="b603f477c65ce653f3d95cfc775e6793fbebafb9e5f8b2260e012728367cdd2a"
DIRECT="d6d77eefa72eb50620b33f9c959ce00c4b07de61a27be5edb7624cb396daaa34"
IMPORT="a666d97cc4e32773ceff65f2d3a7cad866e38217d26f064e02fc4afc3bbbbd5d"
INPUTS="d37ec77a59c67e5a6edbff119097eeaa914a9c9abd91e93b5c495b509971fc2d"
TYPE="SelectedV654NonStrictIsomorphism"
GENERIC="SelectedV654InverseData"
ALLOWED={str(SOURCE),"scripts/qi_v654_r4_sandbox.py","scripts/qi_v654_r4_codeai_repair.py",".github/workflows/qi-v654-r4-sandbox.yml"}
need,read,save,sha,cmd,blob=sb.need,sb.read,sb.save,sb.sha,sb.cmd,sb.blob
audit,good,structured,normalized=sb.audit,sb.good,sb.structured,sb.normalized
run,digest,module_path,snapshot=sb.run,sb.digest,sb.module_path,sb.snapshot
AX=sb.AX
parent_evidence,graph_for,restore_dependencies,evaluate_mcp=sb.parent_evidence,sb.graph_for,sb.restore_dependencies,sb.evaluate_mcp

OLD="""structure SelectedV654NonStrictIsomorphism (B : Type u) [Bicategory.{w,v} B] where
  forward : StrictPseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV643WeakCone B)
  inverse : StrictPseudofunctor (SelectedV643WeakCone B) (Pseudofunctor B SelectedV626GlobalObject)
  forward_inverse : forward.comp inverse = StrictPseudofunctor.id (Pseudofunctor B SelectedV626GlobalObject)
  inverse_forward : inverse.comp forward = StrictPseudofunctor.id (SelectedV643WeakCone B)"""
NEW="""universe uF uI

/-- The record container has no dependence on a chosen bicategory.
All original inverse laws are retained as explicit relation arguments. -/
structure SelectedV654InverseData (F : Type uF) (I : Type uI)
    (left right : F → I → Prop) where
  forward : F
  inverse : I
  forward_inverse : left forward inverse
  inverse_forward : right forward inverse

/-- The same exact inverse data specialized to the actual two bicategories.
Keep the instance dependencies in a reducible definition rather than
hiding them in the fields of an imported inductive type. -/
abbrev SelectedV654NonStrictIsomorphism (B : Type u) [Bicategory.{w,v} B] :=
  SelectedV654InverseData
    (StrictPseudofunctor (Pseudofunctor B SelectedV626GlobalObject) (SelectedV643WeakCone B))
    (StrictPseudofunctor (SelectedV643WeakCone B) (Pseudofunctor B SelectedV626GlobalObject))
    (fun forward inverse => forward.comp inverse = StrictPseudofunctor.id (Pseudofunctor B SelectedV626GlobalObject))
    (fun forward inverse => inverse.comp forward = StrictPseudofunctor.id (SelectedV643WeakCone B))"""

def binding(root,cur,out):
    h=os.environ["GITHUB_SHA"]
    need(cmd(cur,"git","rev-parse","HEAD")==h and cmd(cur,"git","rev-parse","HEAD^")==BASE,"HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE and cmd(root,"git","rev-parse","HEAD^1")==BASE1 and cmd(root,"git","rev-parse","HEAD^2")==BASE2,"CANONICAL")
    need(set(cmd(cur,"git","diff","--no-renames","--name-status",BASE,h).splitlines())=={"A\t"+p for p in ALLOWED},"APPEND_ONLY")
    need(cmd(root,"git","diff","--no-renames","--name-status",BASE1,BASE)=="A\t"+str(sb.prev.SOURCE),"CERTIFIED_ADDITIVE_PARENT")
    need(cmd(cur,"git","rev-parse",HEAD+"^{tree}")==RTREE,"R1_GIT_TREE")
    need(blob(cur/SOURCE)==BLOB and blob(root/sb.prev.SOURCE)==sb.prev.BLOB and sha(root/sb.prev.SOURCE)==sb.ind.SRC,"SOURCE_BYTES")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="","TRACKED_INPUTS")
    need(not (root/SOURCE).exists(),"FRESH_SOURCE")
    t=Path(os.environ["RUNNER_TEMP"]);helper=t/"qi-v652-fixed-helpers"
    helpers={"qi_v652_r1_sandbox.py":"43f99b9725b584ec7bd90ad139275e73a41e1bcc","qi_v652_r1_independent.py":"844384f30087f85b9cc945bc2d337adb7685fbe2","qi_v653_r1_sandbox.py":"d42e1fb7bf3e91cc806dd4b9f1897f21cdd21729","qi_v653_r1_independent.py":"8bcfe423df1606818238800fa2f19482788f7ff9","qi_v654_r1_sandbox.py":"3ea494e2a731db65f4e673738283da81ccb5c165"}
    need(all(blob(helper/n)==s for n,s in helpers.items()),"FIXED_HELPERS")
    cr=read(t/"v654-cache-run.json");ca=read(t/"v654-cache-artifact.json")
    need(cr["id"]==sb.CACHE_RUN and cr["head_sha"]==BASE1 and cr["status"]=="completed" and cr["conclusion"]=="success","CACHE_RUN")
    need(ca["id"]==sb.CACHE_ART and ca["workflow_run"]["id"]==sb.CACHE_RUN and ca["workflow_run"]["head_sha"]==BASE1 and ca["size_in_bytes"]==sb.CACHE_SIZE and ca["digest"]=="sha256:"+sb.CACHE_DIGEST and not ca["expired"],"CACHE_ART")
    save(out/"binding.json",dict(base=BASE,base_tree=TREE,head=h,tree=cmd(cur,"git","rev-parse","HEAD^{tree}"),source_blob=BLOB,source_sha256=sha(cur/SOURCE),r1_head=HEAD,r1_tree=RTREE,r1_run=RUN,r1_artifact=ART,helpers=helpers,run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"]))

def verify_r1(cur,out):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v654-r1-original.zip"
    r=read(t/"v654-r1-run.json");a=read(t/"v654-r1-artifact.json");jobs=read(t/"v654-r1-jobs.json")["jobs"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R1_RUN")
    need(a["id"]==ART and a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD and a["size_in_bytes"]==SIZE and a["digest"]=="sha256:"+DIGEST and not a["expired"],"R1_ARTIFACT")
    need(len(jobs)==1 and jobs[0]["id"]==JOB and jobs[0]["head_sha"]==HEAD and jobs[0]["conclusion"]=="failure","R1_JOB")
    failed=[x["name"] for x in jobs[0]["steps"] if x["conclusion"]=="failure"]
    need(failed==["Reobserve exact parent evidence restore 49 dependencies then evaluate all v6.54 declarations through actual MCP"] and any(x["name"]=="Preserve every observation including failure without duplicating the dependency capsule" and x["conclusion"]=="success" for x in jobs[0]["steps"]),"R1_FAILURE_SCOPE")
    need(p.stat().st_size==SIZE and sha(p)==DIGEST,"R1_ZIP_BYTES")
    prefix="qi-v654/"
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==92 and z.testzip() is None,"R1_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in names}
        def j(n):return json.loads(z.read(prefix+n))
        fixed={"sandbox.json":RECEIPT,"binding.json":"6f765a04eb76b4ce7cbc4dbcee77f7ed7d81ba31dd42b3ff392b5e6ff526c16b","inventory.json":"150c22534d9b50134fab4ec9e29726e9a4d85da590840417f08e81a106fb6085","candidate-source.lean":SOURCE_SHA,"candidate.olean":DIRECT,"import.olean":IMPORT,"mcp-full.json":"2c3a73b254c92676d4ab6c7a399a923a767a8af017a508a9ca12ff27e95faa9e","mcp.json":"ce3d19678fe9745e5e24707c972c48fe73742c9b168135f047fac5ead007db03","direct.json":"1bb4052a6cf49a30a8dd4a3567ccc33796ae3dee7d8c75a42494289305f49297","lake.json":"73bf43070e5a03be1ee71483cf5f6982d9c618b30e8f528b6dd856566bd1c74d","lake-build.log":"524b119257a6f0dee07a85b49dc43c3e8b0c95317d7342de33d27d3ae31f0eb8","lake-import.log":"3cb18311af3571a014e30e065b3736a7e5a04b1e45f39e58dbd2504ee952f7ce","parent-audit.json":"eba4df3fc56a234fb396863a93909ec60526e03ef77faf9ec13209f7347a170e","declaration-observations.json":"41fdf51b6912c7317b75bba264b5ed0bfca14fa73f8ab2a684b1915a72183175","capsule-reuse.json":"05c52c6e9651a7c3812f72ed35f76dbdd1c5ba9ec39320b204d6a0ff917dcc33"}
        for n in ("expected-inputs.json","inputs-before.json","inputs-after-mcp.json","inputs-after-direct.json"):fixed[n]=INPUTS
        need(all(hashes[prefix+n]==v for n,v in fixed.items()),"R1_FIXED_MEMBERS")
        b=j("binding.json");s=j("sandbox.json");inv=j("inventory.json");ns=[d["name"] for d in inv];th=[d["name"] for d in inv if d["kind"]=="theorem"]
        need(b["head"]==HEAD and b["tree"]==RTREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==RUN and b["source_blob"]==sb.BLOB and b["source_sha256"]==SOURCE_SHA,"R1_BINDING")
        need(s["status"]=="HOLD" and s["head"]==HEAD and s["run"]==RUN and s["source_lines"]==967 and s["declarations"]==64 and s["theorems"]==46 and s["input_stable"] and not s["independent_ci"] and not s["merge_authority"] and s["arbitrary_exact_compatible_nonstrict_bicategory_isomorphism"]=="NOT_CERTIFIED","R1_SCOPE")
        need(len(ns)==len(set(ns))==64 and len(th)==46,"R1_INVENTORY")
        old=z.read(prefix+"candidate-source.lean");new=(cur/SOURCE).read_bytes()
        need(old==subprocess.check_output(["git","show",HEAD+":"+str(SOURCE)],cwd=cur),"R1_GIT_SOURCE")
        txt=old.decode();mark="#print axioms "+TYPE
        need(txt.count(OLD)==1 and txt.count(mark)==1,"R1_EDIT_TARGET")
        expected=txt.replace(OLD,NEW).replace(mark,"#print axioms "+GENERIC+"\n"+mark).encode()
        need(new==expected,"EXACT_RECORD_ONLY_EDIT")
        m=j("mcp.json");d=j("direct.json");l=j("lake.json");pa=j("parent-audit.json")
        need(s["mcp"]==m and s["direct"]==d and s["lake"]==l and s["parent_audit"]==pa and m["passed"] and d["passed"] and pa["passed"] and l["passed"] is False and m["errors"]==[] and m["full_coverage"]==dict(success=True,partial=False,timed_out=False,failed_dependencies=[]) and d["exit_code"]==l["build_exit"]==l["import_exit"]==0 and l["inherited_rebuilds"]==[] and MOD in l["built_modules"],"R1_REPORTS")
        full=structured(j("mcp-full.json"));axes,issues=audit("\n".join(i["message"] for i in full["items"]),NS,ns)
        need(full["success"] and not full["partial"] and not full["timed_out"] and not full["failed_dependencies"] and all(i["severity"] not in ("error","warning") for i in full["items"]) and good(issues) and axes==m["axioms"]==d["axioms"] and all(set(a)==AX for a in axes.values()),"R1_RAW_MCP")
        obs=j("declaration-observations.json")
        need(len(obs)==64 and [x["name"] for x in obs]==ns and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in obs),"R1_FULL_DECLARATIONS")
        for i,n in enumerate(th):
            row=structured(j(f"mcp-theorem-{i:02d}.json"))
            need(row["warnings"]==[] and normalized(row["axioms"])==m["theorems"][n]==axes[n],"R1_THEOREM:"+n)
        rawaxes={}
        for n in ("direct.log","lake-import.log"):
            log=z.read(prefix+n).decode();aa,ee=audit(log,NS,ns)
            need(good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),"R1_RAW_LOG:"+n)
            rawaxes[n]=aa
        need(rawaxes["direct.log"]==axes and rawaxes["lake-import.log"]==l["axioms"] and set(l["axioms"])==set(axes),"R1_RAW_AXIOMS")
        delta={n:dict(mcp_direct=axes[n],lake=l["axioms"][n]) for n in ns if axes[n]!=l["axioms"][n]}
        need(delta=={TYPE:dict(mcp_direct=sorted(AX),lake=[])} and not re.search(r"(?m)^.*(?:error|warning):",z.read(prefix+"lake-build.log").decode()),"R1_SINGLE_STRUCTURE_DIFFERENCE")
        inp=j("inputs-before.json")
        need(inp==j("expected-inputs.json")==j("inputs-after-mcp.json")==j("inputs-after-direct.json") and all(j(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"R1_INPUT_STABILITY")
        need(z.read("v654-parent-independent.zip")== (t/"v654-parent-independent.zip").read_bytes() and digest(z.read("v654-parent-independent.zip"))==sb.PDIGEST,"R1_PARENT_ARCHIVE")
        save(out/"r1-archive-audit.json",dict(status="R1_EXACT_SINGLE_AXIOM_REPORT_DIFFERENCE_REOBSERVED",run=RUN,head=HEAD,tree=RTREE,artifact=ART,sha256=DIGEST,bytes=SIZE,members=92,member_sha256=hashes,axiom_difference=delta,all_declarations=64,individual_theorems=46,source_change="record_container_and_concrete_alias_only",parent_sha256=sb.PDIGEST))
        return dict(axes=axes,inventory=inv,inputs=inp,graph=j("dependency-closure.json"),parent=j("parent-evidence.json"),capsule=j("capsule-reuse.json"),old_theorems=m["theorems"])

R2_HEAD="b3bb14f88cf78be5b6d90580d73d5ccb96c0cdb3"
R2_TREE="ed39c4588fa7f9b036aa4babad2854226275ba09"
R2_RUN=48218684403
R2_JOB=148012971823
R2_ART=16244532013
R2_SIZE=25717804
R2_DIGEST="3133bee76378c0752cd0ecd1e6898c0b5c279d400bfe4ad013ba8d821808110a"
R2_BINDING="123d96b8da1c6d273d4badbcafdfa165c1006e66e5ec8d22609ffcc2771b4411"
R2_SOURCE_SHA="0b46acbbe43c136557cd75d1264b163ec3bdc738975c7615ec2f8e1fd2eca4f0"
R2_SCRIPT_BLOB="dc1c0a6334df992967772c8bd09842b81673f2dc"

def verify_r2(cur,out):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v654-r2-original.zip"
    r=read(t/"v654-r2-run.json");a=read(t/"v654-r2-artifact.json");jobs=read(t/"v654-r2-jobs.json")["jobs"]
    need(r["id"]==R2_RUN and r["head_sha"]==R2_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R2_RUN")
    need(a["id"]==R2_ART and a["workflow_run"]["id"]==R2_RUN and a["workflow_run"]["head_sha"]==R2_HEAD and a["size_in_bytes"]==R2_SIZE and a["digest"]=="sha256:"+R2_DIGEST and not a["expired"],"R2_ARTIFACT")
    need(len(jobs)==1 and jobs[0]["id"]==R2_JOB and jobs[0]["head_sha"]==R2_HEAD and jobs[0]["conclusion"]=="failure","R2_JOB")
    failed=[x["name"] for x in jobs[0]["steps"] if x["conclusion"]=="failure"]
    need(failed==["Reobserve R1 single axiom difference, verify record-only edit, evaluate all 65 declarations through actual MCP"] and any(x["name"]=="Preserve every observation including failure without duplicating the dependency capsule" and x["conclusion"]=="success" for x in jobs[0]["steps"]),"R2_FAILURE_SCOPE")
    need(p.stat().st_size==R2_SIZE and sha(p)==R2_DIGEST,"R2_ARCHIVE")
    need(cmd(cur,"git","rev-parse",R2_HEAD+"^{tree}")==R2_TREE,"R2_TREE")
    need(cmd(cur,"git","rev-parse",R2_HEAD+":"+str(SOURCE))==BLOB and blob(cur/SOURCE)==BLOB and sha(cur/SOURCE)==R2_SOURCE_SHA,"R2_SOURCE")
    need(subprocess.check_output(["git","show",R2_HEAD+":"+str(SOURCE)],cwd=cur)==(cur/SOURCE).read_bytes(),"UNCHANGED_R2_SOURCE")
    scriptpath="scripts/qi_v654_r2_sandbox.py"
    need(cmd(cur,"git","rev-parse",R2_HEAD+":"+scriptpath)==R2_SCRIPT_BLOB,"R2_HARNESS_IDENTITY")
    original=subprocess.check_output(["git","show",R2_HEAD+":"+scriptpath],cwd=cur).decode()
    need(not re.search(r"(?m)^import subprocess\s*$",original) and 'old==subprocess.check_output(["git","show",HEAD+":"+str(SOURCE)],cwd=cur)' in original,"R2_MISSING_IMPORT")
    logpath=t/"v654-r2-job.log";log=logpath.read_text(encoding="utf-8",errors="strict")
    need('NameError: name \'subprocess\' is not defined.' in log and 'qi_v654_r2_sandbox.py", line 110, in verify_r1' in log and 'QI_V654_MCP_ALL_DECLARATIONS' not in log,"R2_FAILURE_TRACE")
    with zipfile.ZipFile(p) as z:
        names=z.namelist();need(len(names)==len(set(names))==11 and z.testzip() is None,"R2_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in names}
        need({n for n in names if n.startswith("qi-v654-r2/")}=={"qi-v654-r2/binding.json"},"R2_NO_LEAN_OBSERVATIONS")
        need(hashes["qi-v654-r2/binding.json"]==R2_BINDING and hashes["v654-r1-original.zip"]==DIGEST and z.read("v654-r1-original.zip")==(t/"v654-r1-original.zip").read_bytes(),"R2_NESTED_ORIGINAL")
        b=json.loads(z.read("qi-v654-r2/binding.json"))
        need(b["head"]==R2_HEAD and b["tree"]==R2_TREE and b["base"]==BASE and b["base_tree"]==TREE and b["run"]==R2_RUN and b["source_blob"]==BLOB and b["source_sha256"]==R2_SOURCE_SHA and b["r1_run"]==RUN and b["r1_artifact"]==ART,"R2_BINDING")
        save(out/"r2-archive-audit.json",dict(status="R2_PRE_LEAN_MISSING_SUBPROCESS_IMPORT_REOBSERVED",head=R2_HEAD,tree=R2_TREE,run=R2_RUN,job=R2_JOB,artifact=R2_ART,bytes=R2_SIZE,sha256=R2_DIGEST,members=11,member_sha256=hashes,log_sha256=sha(logpath),source_blob=BLOB,source_sha256=R2_SOURCE_SHA,source_unchanged=True,new_declarations_evaluated=0,repair="import subprocess",r1_sha256=DIGEST))

def verify_r3_codeai(cur,out):
    t=Path(os.environ["RUNNER_TEMP"]);p=t/"v654-r3-original.zip"
    need(p.stat().st_size==11028 and sha(p)=="f054e3034057bf31fa7f98ebefb7a93aa46e64cbe6f99b365d5de6e1b0c3c7a0","R3_ARCHIVE")
    r=read(t/"v654-r3-run.json");a=read(t/"v654-r3-artifact.json");j=read(t/"v654-r3-jobs.json")["jobs"]
    need(r["id"]==48219904387 and r["head_sha"]=="7674186c3ca5efb0538af40a79a1e8f0c4375188" and r["status"]=="completed" and r["conclusion"]=="failure","R3_RUN")
    need(a["id"]==16245217107 and a["digest"]=="sha256:"+sha(p) and a["workflow_run"]["id"]==r["id"] and a["workflow_run"]["head_sha"]==r["head_sha"] and a["size_in_bytes"]==11028 and not a["expired"],"R3_ART")
    need(len(j)==1 and j[0]["id"]==148017114243 and j[0]["head_sha"]==r["head_sha"] and j[0]["conclusion"]=="failure","R3_JOB")
    with zipfile.ZipFile(p) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==10 and z.testzip() is None and z.read("v654-r2-job.log")==b"" and not any(n.endswith(".zip") for n in names),"R3_ARCHIVE_SCOPE")
        hashes={n:digest(z.read(n)) for n in names}
    q=t/"qi-v654-r4-codeai";receipt=read(q/"selection.json");native=read(q/"synthesis-receipt.json");ev=read(q/"failure-observation.json")
    need(receipt["status"]=="TESTED_REPAIR_TRANSPORT_SELECTED" and receipt["run"]==int(os.environ["GITHUB_RUN_ID"]) and receipt["head"]==os.environ["GITHUB_SHA"] and receipt["failure_head"]==r["head_sha"] and receipt["failure_artifact"]==16245217107 and receipt["lean_certified"] is False and receipt["merge_authority"] is False,"CODEAI_SELECTION_BINDING")
    need(receipt["candidate_count"]==native["generated_candidate_count"]==2 and native["provider_call_count"]==2 and native["candidate_selected"] is False and native["patch_applied"] is False and native["repository_mutation_performed"] is False and native["merge_authority_granted"] is False and receipt["synthesis_receipt_sha256"]==sha(q/"synthesis-receipt.json") and receipt["source_observation_receipt_sha256"]==sha(q/"observation-receipt.json"),"CODEAI_NATIVE_BOUNDARY")
    need(ev["zip_sha256"]==sha(p) and ev["member_sha256"]==hashes and ev["math_evaluated"] is False,"CODEAI_FAILURE_BINDING")
    chosen=receipt["selected"]
    need(chosen in receipt["tests"]==read(q/"portfolio-tests.json") and chosen["passed"] is True and chosen["candidate_digest"] in native["generated_candidate_digests"],"CODEAI_TESTED_CANDIDATE")
    for n,job in (("r2",148012971823),("r3",148017114243)):
        row=chosen["logs"][n];log=t/("v654-"+n+"-job.log")
        need(row["passed"] is True and row["job"]==job and row["bytes"]==log.stat().st_size and row["sha256"]==sha(log),"CODEAI_SELECTED_LOG:"+n)
    need("the response contains terminal escape sequences; pass --allow-escape-sequences to output it anyway" in (t/"v654-r3-job.log").read_text(encoding="utf-8",errors="strict"),"R3_DIAGNOSTIC")
    need(cmd(cur,"git","rev-parse",r["head_sha"]+"^{tree}")=="6d66908a53e5ac4d4dedee0c0cbc4227e48ff981" and cmd(cur,"git","rev-parse",r["head_sha"]+":"+str(SOURCE))==BLOB and blob(cur/SOURCE)==BLOB,"R3_R4_MATH_IDENTITY")
    save(out/"r3-codeai-audit.json",dict(status="R3_TRANSPORT_FAILURE_AND_NATIVE_CODEAI_TESTED_REPAIR_REOBSERVED",run=r["id"],job=j[0]["id"],artifact=a["id"],sha256=sha(p),members=10,member_sha256=hashes,codeai_selection_sha256=sha(q/"selection.json"),selected=chosen["proposal_id"],candidate_count=2,source_unchanged=True,new_declarations_evaluated_in_r3=0))


def main():
    p=argparse.ArgumentParser();p.add_argument("--root",type=Path);p.add_argument("--out",type=Path,required=True);p.add_argument("--archive-preflight",action="store_true");x=p.parse_args()
    cur=Path.cwd().resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    if x.archive_preflight:
        verify_r3_codeai(cur,out)
        verify_r2(cur,out)
        verify_r1(cur,out)
        print("QI_V654_R4_ARCHIVE_PREFLIGHT_GREEN",flush=True)
        return 0
    need(x.root is not None,"CANONICAL_WORKSPACE_REQUIRED")
    root=x.root.resolve()
    binding(root,cur,out)
    verify_r3_codeai(cur,out)
    verify_r2(cur,out)
    old=verify_r1(cur,out)
    want,capsule,pnames,pax=parent_evidence(root,out)
    parent=read(out/"parent-evidence.json")
    need({k:v for k,v in parent.items() if k!="seconds"}=={k:v for k,v in old["parent"].items() if k!="seconds"},"PARENT_REOBSERVATION")
    need(want==old["inputs"] and len(capsule)==49 and sum(map(len,capsule.values()))==31259592,"CAPSULE_SCOPE")
    need(set(capsule)==set(old["capsule"]["restored"]) and all(dict(bytes=len(raw),sha256=digest(raw))==old["capsule"]["restored"][m] for m,raw in capsule.items()),"CAPSULE_BYTES")
    graph=graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(graph==old["graph"],"EXACT_DEPENDENCY_CLOSURE")
    before=restore_dependencies(root,out,want,capsule)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    raw=(cur/SOURCE).read_bytes();txt=raw.decode()
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV654\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(txt.splitlines())==983 and len(names)==len(set(names))==65 and sum(d["kind"]=="theorem" for d in ds)==46 and names==re.findall(r"(?m)^#print axioms ([sS]electedV654\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==[PMOD],"CANDIDATE_INVENTORY")
    expected_axes=dict(old["axes"],**{GENERIC:[]})
    need(set(names)==set(expected_axes) and [d["name"] for d in ds if d["kind"]=="theorem"]==[d["name"] for d in old["inventory"] if d["kind"]=="theorem"],"DECLARATION_AND_THEOREM_RETENTION")
    save(out/"inventory.json",ds)
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    with target.open("xb") as f:f.write(raw)
    with (out/"candidate-source.lean").open("xb") as f:f.write(raw)
    mp=evaluate_mcp(root,ds,txt,out)
    mid,md=snapshot(root,want);save(out/"inputs-after-mcp.json",mid);save(out/"after-mcp-differences.json",md)
    pa=direct=lake=None
    if mp["passed"] and mp["axioms"]==expected_axes and mp["theorems"]==old["old_theorems"] and not md and mid==before:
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
    stable=not md and not fd and before==mid==final and sha(target)==sha(cur/SOURCE)
    ok=bool(mp["passed"] and mp["axioms"]==expected_axes and mp["theorems"]==old["old_theorems"] and pa and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    receipt=dict(status="QI_V654_R4_SANDBOX_GREEN" if ok else "HOLD",head=os.environ["GITHUB_SHA"],base=BASE,base_tree=TREE,source_blob=BLOB,source_sha256=sha(cur/SOURCE),run=int(os.environ["GITHUB_RUN_ID"]),attempt=os.environ["GITHUB_RUN_ATTEMPT"],source_lines=983,declarations=65,theorems=46,mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,matched_local_dependencies=1000 if stable else None,parent_independent_reobserved=True,r1_failure_reobserved=True,r2_failure_reobserved=True,r3_failure_reobserved=True,codeai_repair_receipt=read(out/"r3-codeai-audit.json"),expected_axiom_sets=expected_axes,independent_ci=False,merge_authority=False,arbitrary_exact_compatible_nonstrict_bicategory_isomorphism="PROVED" if ok else "NOT_CERTIFIED",arbitrary_weak_transition_objects="NOT_CLAIMED",weak_bilimit="NOT_CLAIMED",hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
