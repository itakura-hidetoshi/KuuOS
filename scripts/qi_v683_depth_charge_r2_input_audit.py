#!/usr/bin/env python3
"""Reobserve R1 accepted bytes and actual failure before unchanged candidate retry.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,json,os,subprocess,sys,tempfile,zipfile
from pathlib import Path
BASE="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
TREE="45d894f3884a0d18a457765c053859018ec0a15f"
HEAD="3653438bc3e94df1a7d79c4c32cf95238fbddb5e"
RUN=49206665021
SYNTH_JOB=151376526803
SANDBOX_JOB=151378475662
F="formal/Kuu/F112/PolygonNativeC60DepthContextChargeV6_83.lean"
H="6bba5147429932380c279088cf64645a74c4ce2d4a0524e203400e8c92c96a93"
B="8bcaf281cdf04c8242a54fbc8599a6e7079bc267"
P="c87d89876834fe247742eb8c518d75bf585d7acda9e74334d9ae7126d4087fa2"
C="c9db810f8f8dc11b7187f7954cbf01d601c267f4291c99da08703ccc7a05d168"
SR="00fd6a52526ec38b512e5e9c7d6130f5cfe0510a4dc2ce17b29d13e56d4d32a7"
CR="c9d7e25876417c1e31466d89aafbc4216d1efbc990ef5d198770494694dd4171"
REQ="719566ec121ecb4aac2521d97c38323e7638c2ff84b1b7dba38ad58c828cb118"
def need(ok,why):
    if not ok:raise ValueError("HOLD: "+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def digest(o):return sha(json.dumps(o,sort_keys=True,ensure_ascii=False,separators=(",",":")).encode())
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def save(p,o):
    with Path(p).open("x",encoding="utf-8") as f:json.dump(o,f,sort_keys=True,ensure_ascii=False,indent=2);f.write("\n")
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args],text=True).strip()
def sealed(x,k,pin):need(x[k]==pin==digest({a:b for a,b in x.items() if a!=k}),"sealed "+k)
def archive(inp,out,label,aid,n,size,h,mapdigest,run=RUN,head=HEAD):
    a=read(inp/(label+"-artifact.json"));p=inp/(label+".zip")
    need(a["id"]==aid and a["workflow_run"]["id"]==run and a["workflow_run"]["head_sha"]==head and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and a["expired"] is False,"artifact metadata "+label)
    need(p.stat().st_size==size and sha(p.read_bytes())==h,"ZIP bytes "+label)
    z=zipfile.ZipFile(p);ns=z.namelist();need(len(ns)==len(set(ns))==n and z.testzip() is None,"all CRC "+label)
    mm={k:sha(z.read(k)) for k in sorted(ns)};need(digest(mm)==mapdigest,"member map "+label)
    save(out/(label+"-archive-audit.json"),{"artifact":aid,"size":size,"sha256":h,"crc_count":n,"member_map":mm})
    return z
def main(root,harness,inp,out):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE and not git(root,"status","--porcelain","--untracked-files=no") and read(inp/"main.json")["object"]["sha"]==BASE,"fixed canonical")
    need(git(harness,"rev-parse","HEAD^")==HEAD,"retained original candidate parent")
    r=read(inp/"run.json");jobs=read(inp/"jobs.json")["jobs"];by={j["id"]:j for j in jobs}
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"actual R1 run")
    need(set(by)=={SYNTH_JOB,SANDBOX_JOB},"two R1 jobs")
    a,b=by[SYNTH_JOB],by[SANDBOX_JOB]
    need(a["runner_id"]==1000449593 and b["runner_id"]==1000449596 and a["conclusion"]=="success" and b["conclusion"]=="failure" and all(j["run_id"]==RUN and j["head_sha"]==HEAD and j["run_attempt"]==1 for j in (a,b)),"actual R1 job identity")
    steps={s["name"]:s["conclusion"] for s in b["steps"]}
    need(steps["Restore exact published project cache and verify dependency pins"]=="success" and steps["Apply only accepted append-only patch"]=="failure" and steps["Real Lean MCP and direct Lean axiom audit"]=="skipped" and steps["Preserve real Lean Sandbox evidence"]=="success","historical patch failure")
    log=(inp/"sandbox-job.log").read_bytes();need(b"git apply --check" in log and b"git ls-files --others --exclude-standard" in log and b"Process completed with exit code 1" in log,"actual job log")
    (out/"r1-sandbox-job.log").write_bytes(log)
    save(out/"historical-run-and-jobs.json",{"run":r,"jobs":jobs,"steps":steps,"actual_failed_command":"NOT_OBSERVED","lean_evaluation":"skipped"})
    with archive(inp,out,"synthesis",16715251412,12,444667,"85561df6425af2b0aa2d3b7a44bbf2e293142d93f504c981c6400e7bf0466813","1e8c5cd7aad5cc6ae36e90a53a43a9f5a14ea0e713ae18fac1445492f9448295") as z,archive(inp,out,"failure",16714954145,5,3186,"ab1d2a6fcb59834a1b671339216a67e09ba047d608edbc33ca1ab22c365f48ee","4593366c49376c9899d1d6a3e016e19f3a8f673d7f561cc7f1b541f2ec844083") as f:
        J=lambda n:json.loads(z.read(n))
        need(f.read("no-recompute-import.log")==b"" and b"KUUOS_VERIFIED_LEAN_PROJECT_RESTORED" in f.read("cache.log"),"retained successful import")
        for n in f.namelist():(out/("r1-"+n)).write_bytes(f.read(n))
        boundary=J("candidate-boundary.json");need(boundary["status"]=="CANDIDATE_READY_FOR_SANDBOX" and boundary["candidate_generated"] is True and boundary["local_adapter_invoked"] is True and boundary["external_model_called"] is False and boundary["assistant_material_sha256"]==H and not boundary["proof_authority"] and not boundary["research_admission_granted"] and not boundary["execution_authority"] and not boundary["merge_authority"],"candidate boundary")
        g=J("gate-assessments.json");need(len(g["six"])==6 and all(x["kernel"]["status"]=="CURRENT_KERNEL_REVIEW_HINT_ONLY" and not x["kernel"]["issues"] and x["library"]["status"]=="LIBRARY_REVIEW_HINT_ONLY" and not x["library"]["issues"] for x in g["six"]) and g["subject"]["status"]==g["literal"]["status"]=="BRIDGE_PROPOSAL_ONLY_NOT_NOVELTY" and not g["subject"]["issues"] and not g["literal"]["issues"],"actual gates")
        need(digest(g)=="53208db7b52993f1ca416061bcf2f130b9b68c2b1c5040c78cd6bcd8af17c827","gate assessment pin")
        req=J("actual-synthesis-request.json");sealed(req,"codeai_autonomous_structured_edit_synthesis_request_digest",REQ)
        review=J("actual-synthesis-review.json");need(digest(review)=="72039c6b35181c6eed19edfa527a87bcc66631269e043f305cebfbf7887207b7" and review["synthesis_request_binding"]==digest(req),"request review binding")
        res=J("actual-v010-result.json");syn=res["synthesis"];sr=syn["receipt"];sealed(sr,"codeai_autonomous_structured_edit_synthesis_receipt_digest",SR)
        need(res["status"]=="FORWARDED_TO_ORIGINAL_CODEAI" and res["provider_forwarded"] is True and syn["status"]=="ready" and len(syn["candidates"])==1 and sr["generated_candidate_digests"]==[C] and sr["synthesis_request_digest"]==REQ and sr["provider_call_count"]==1 and not sr["patch_applied"] and not sr["verification_authority_granted"],"actual synthesis")
        c=syn["candidates"][0];cp=c["patch_candidate"];cr=c["candidate_receipt"];sealed(cp,"codeai_candidate_patch_digest",C);sealed(cr,"codeai_candidate_patch_receipt_digest",CR)
        need(cp["source_commit_sha"]==BASE and cp["added_paths"]==cp["changed_paths"]==[F] and not cp["modified_paths"] and not cp["deleted_paths"] and cp["patch_artifact_digest"]==P and cr["candidate_patch_digest"]==C and cr["candidate_patch_ready"] is True and not cr["execution_authority_granted"],"candidate exact scope")
        patch=z.read("candidate.patch");need(sha(patch)==P and patch==c["patch_artifact"].encode(),"exact accepted patch")
        response=J("actual-local-adapter-response.json");edits=json.loads(response["raw_output"])["edits"]
        need(len(edits)==1 and edits[0]["operation"]=="add" and edits[0]["path"]==F,"single addition material")
        source=edits[0]["new_content"].encode();need(sha(source)==H and blob(source)==B and source==(harness/"research/qi/v683-r1/depth-charge-r1-assistant-material.lean.txt").read_bytes(),"exact candidate bytes")
        files=J("actual-provider-context.json")["repository_files"];need(len(files)==118,"118 source context")
        for path,content in files.items():
            p=root/path;need(not p.is_symlink() and p.resolve().is_relative_to(root.resolve()) and p.read_bytes()==content.encode("utf-8"),"actual context "+path)
        (out/"candidate.patch").write_bytes(patch);(out/"candidate-source.lean").write_bytes(source)
        for n in ("candidate-boundary.json","actual-synthesis-request.json","actual-synthesis-review.json","gate-assessments.json","actual-v010-result.json","actual-local-adapter-response.json","actual-provider-context.json","full-review-join.json"):(out/("r1-"+n)).write_bytes(z.read(n))
    # Reproduce old scope check in a separate synthetic Git repository, not as a claim about historical runner.
    with tempfile.TemporaryDirectory() as td:
        tmp=Path(td);p=tmp/"repo";p.mkdir();pp=tmp/"candidate.patch";pp.write_bytes(patch)
        def run(*args):
            r=subprocess.run(["git",*args],cwd=p,capture_output=True);need(r.returncode==0,"local reproduction "+repr(args));return r.stdout
        run("init","-q");run("-c","user.name=Audit","-c","user.email=audit@example.invalid","commit","--allow-empty","-qm","base")
        cache=p/".lake/build/lib/lean/Example.olean";cache.parent.mkdir(parents=True);cache.write_bytes(b"mock cache")
        run("apply","--check",str(pp));run("apply",str(pp));need((p/F).read_bytes()==source,"synthetic exact applied source")
        old=run("ls-files","--others","--exclude-standard").decode().splitlines()
        need(old==[".lake/build/lib/lean/Example.olean",F],"old all-untracked scope includes cache")
        (p/F).unlink();run("apply","--check","--index",str(pp));run("apply","--index",str(pp))
        need(run("diff","--cached","--name-status","-z","HEAD")==("A\0"+F+"\0").encode() and run("diff","--name-only","-z")==b"" and run("ls-files","-z","--others","--exclude-standard","--",".",":(exclude,top).lake/**")==b"" and run("show",":"+F)==source,"repaired exact index check")
        save(out/"r1-patch-scope-reproduction.json",{"scope":"synthetic repository with mock .lake artifact, exact historical patch; not actual runner replay","old_git_apply_check_exit":0,"old_git_apply_exit":0,"old_untracked":old,"old_single_file_check":False,"exact_index_repair":True,"actual_failed_command":"NOT_OBSERVED"})
    save(out/"r1-synthesis-reobservation.json",{"status":"EXACT_R1_CANDIDATE_RETAINED","source_head":BASE,"source_tree":TREE,"candidate_digest":C,"candidate_receipt_digest":CR,"synthesis_receipt_digest":SR,"request_digest":REQ,"source_sha256":H,"source_blob":B,"patch_sha256":P,"provider_context_exact":118,"candidate_changed":False,"historical_failure":"patch application scope check, exact failing command unobserved","real_lean_previously_executed":False,"proof_authority":False,"independent_ci":False})
if __name__=="__main__":
    root,harness,inp,out=map(lambda p:Path(p).resolve(),sys.argv[1:5])
    try:main(root,harness,inp,out)
    except Exception as e:
        save(out/"input-audit-failure.json",{"status":"HOLD","obstruction":repr(e),"candidate_changed":False,"proof_authority":False});raise
