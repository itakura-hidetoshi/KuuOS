#!/usr/bin/env python3
"""Qi v6.31 R3: preserve the complete R2 mathematical proof, remove redundant sequence focus.
Retain the complete v6.30 independent evidence and all nested failures.
Fresh direct Lean, Lake import, actual MCP diagnostics and theorem audits.
"""
import argparse, hashlib, json, os, re, subprocess, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v630_r1_sandbox as s
import qi_v630_r1_independent as parent
from qi_v630_r1_sandbox import p,i,r,need,save,sha
BASE="bce23277305d1321253b12a93e2710ba47e5c303"
TREE="c110f360148cf0ade20ab0a59fb56a2380bb438f"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeStrongTransformationDescentV6_31.lean"
BLOB="3c8babfc8d5e3b90e5c1155b863a678c9c8d76d6"
SOURCE_SHA="9d819309c149079358c9731b5ed5f130d96b521bc7d121bf514bc42b32904273"
SOURCE_LINES=252
DECL_COUNT=18
THEOREM_COUNT=10
NS="KUOS.Architecture.QiC60SharedEdgeV631."
PARENT=p.module(s.SOURCE)
EXTRA="Mathlib.CategoryTheory.Bicategory.NaturalTransformation.Pseudo"
EXTRA_BLOBS={
    EXTRA:"f6020597d34256265ccde862602a8fde0fee760b",
    "Mathlib.CategoryTheory.Bicategory.NaturalTransformation.Oplax":"c8d3eada8f480505fd635926b5bb875dbdf9d0b6",
    "Mathlib.CategoryTheory.Bicategory.Functor.Pseudofunctor":"812a7390fb5ca8e2043c5aa7a02313ce0123968d",
    "Mathlib.CategoryTheory.Bicategory.Functor.StrictPseudofunctor":"0625457abc5a96fe313d43b18f4f941b9bf198ff"
}
CACHE=json.loads(os.environ["QI_V631_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47509059888,"job_id":145639876735,"artifact_id":15928396398,
    "artifact_digest":"3a12006f51185e6adbfc36a6c69ff236d0a51a1a0ec69e35fffa97d984fcfda8",
    "artifact_size":956353336,"head":"1288360d5810f9d6104ba70adcf1dbbe1bbf1833","tree":"06b04faac52230b6f75255709540e2901099c01d"}

def replay_parent(root,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v630-r1-independent.yml",
        parent.SB["head"],"Fresh independent natural strict-cone Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v630-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v630-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        receipt=rd("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and receipt["status"]=="QI_V630_R1_INDEPENDENT_LEAN_GREEN" and receipt["validation_head"]==PARENT_EVIDENCE["head"] and receipt["canonical_head"]==s.BASE and receipt["canonical_tree"]==s.TREE,"PARENT_SCOPE")
        need(receipt["source"]==s.SOURCE and receipt["source_blob"]==s.BLOB and receipt["source_sha256"]==s.SOURCE_SHA and receipt["source_line_count"]==s.SOURCE_LINES and receipt["declaration_count"]==s.DECL_COUNT and receipt["theorem_count"]==s.THEOREM_COUNT,"PARENT_SOURCE_SCOPE")
        need(receipt["sandbox_head"]==parent.SB["head"] and receipt["sandbox_tree"]==parent.SB["tree"] and receipt["sandbox_artifact_sha256"]==parent.SB["artifact_digest"] and receipt["canonical_cache"]==s.CACHE,"PARENT_SANDBOX_SCOPE")
        need(receipt["direct_audit_count"]==17 and receipt["replayed_actual_mcp_audit_count"]==15 and receipt["fresh_mcp_calls"]==0 and receipt["parent_audit_count"]==15 and receipt["parent_dependency_matches"]==975 and receipt["local_dependency_count"]==976 and receipt["error_warning_sorryAx"]==[0,0,0] and receipt["merge_authority"] is False,"PARENT_AUDIT_SCOPE")
        need(all(receipt[k] is True for k in ("fresh_independent_direct","fresh_independent_lake_imports","direct_olean_bytes_equal","lake_import_olean_bytes_equal","input_stable","parent_archive_bytes_verified","parent_nested_failure_replayed")),"PARENT_CERTIFICATION")
        need(receipt["direct_olean_sha256"]==parent.DIRECT_HASH and receipt["lake_import_olean_sha256"]==parent.IMPORT_HASH and receipt["parent_independent_evidence"]==s.PARENT_EVIDENCE and receipt["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and receipt["strict_lift_five_coherence_laws"]=="PROVED" and receipt["strict_cone_equivalence_naturality"]=="PROVED" and receipt["scope"]=="GENUINE_C60_STRICT_CONE_NATURAL_TYPE_EQUIVALENCE","PARENT_HASHES_AND_SCOPE")
        nested=tmp/"sandbox-retained.zip"
        p.copy_member(z,"validation/sandbox-retained.zip",nested,parent.SB)
        original=c.download_zip
        def retained(e,dest):
            need(e==parent.SB and dest==nested and dest.is_file() and sha(dest)==e["artifact_digest"],"RETAINED_SANDBOX")
        c.download_zip=retained
        try:
            sb,before,rows,mp,prior,old=parent.replay_sandbox(root,root,tmp,c)
        finally:
            c.download_zip=original
        need(rows==receipt["axioms"] and mp==receipt["mcp_axioms"],"PARENT_SANDBOX_REPLAY")
        need(before==rd("inputs-before.json")==rd("inputs-after.json")==rd("inputs-after-direct.json"),"PARENT_INPUTS")
        raw=(root/s.SOURCE).read_bytes()
        need(r.blob(raw)==s.BLOB and hashlib.sha256(raw).hexdigest()==s.SOURCE_SHA and len(raw.decode().splitlines())==s.SOURCE_LINES,"PARENT_SOURCE_BYTES")
        need(z.read("validation/candidate-source.lean")==raw,"PARENT_RETAINED_SOURCE_BYTES")
        ds=p.inventory(raw.decode(),630);names=[d["name"] for d in ds]
        need(ds==rd("inventory.json") and len(names)==17,"PARENT_INVENTORY")
        direct=rd("module/direct.json");imp=rd("module/lake-import.json")
        log=z.read("validation/module/direct.log").decode()
        ar,issues=r.audit(log,s.NS,names)
        need(direct==receipt["direct"] and imp==receipt["lake_import"] and direct["passed"] is True and imp["passed"] is True and not issues and not re.search(p.SEVERITY,log) and ar==rows==direct["axioms"]==imp["axioms"],"PARENT_DIRECT_REPLAY")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==parent.DIRECT_HASH,"PARENT_STANDALONE_BYTES")
        ilog=z.read("validation/module/import-audit.log").decode()
        iar,iissues=r.audit(ilog,s.NS,names)
        need(not iissues and not re.search(p.SEVERITY,ilog) and iar==ar and imp["olean_sha256"]==parent.IMPORT_HASH,"PARENT_IMPORT_REPLAY")
        for k in ("sandbox-replay.json","parent-independent-replay.json","parent-inputs.json"):
            need(json.loads((tmp/k).read_text())==rd(k),"HISTORICAL_REPLAY:"+k)
        for k in parent.LINEAGE:
            need(receipt[k]==sb[k]==prior[k],"PARENT_LINEAGE:"+k)
    save(out/"parent-independent-replay.json",receipt)
    save(out/"parent-inputs.json",before)
    print("QI_V631_PARENT_REPLAY",len(rows),len(mp),len(before["local_dependencies"]),flush=True)
    return receipt,before

def extra_closure(root,out):
    # Use the same Lean import parser, now traversing the pinned mathlib
    # source tree. Record package-boundary imports, not an invented fixed count.
    ml=root/".lake/packages/mathlib"
    need(r.cmd(ml,"git","rev-parse","HEAD")==r.MATHLIB,"EXTRA_MATHLIB_PIN")
    for m,b in EXTRA_BLOBS.items():
        need(r.blob((ml/(m.replace(".","/")+".lean")).read_bytes())==b,"EXTRA_SOURCE_BLOB:"+m)
    helper=out/"ParseImports.lean"
    proc=subprocess.run(["lake","env","lean","--run",str(helper),str(ml),EXTRA],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=300)
    (out/"external-mathlib-parser.log").write_text(proc.stdout)
    need(proc.returncode==0,"EXTERNAL_IMPORT_PARSER")
    graph={};boundary=set()
    valid=re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*")
    for line in proc.stdout.splitlines():
        f=line.split("\t")
        need(len(f)>=2 and f[0] in ("P","X") and all(valid.fullmatch(m) for m in f[1:]),"EXTERNAL_PARSER_RECORD:"+line)
        m=f[1]
        need(m not in graph and m not in boundary,"EXTERNAL_DUPLICATE")
        if f[0]=="P":graph[m]=f[2:]
        else:
            need(len(f)==2,"EXTERNAL_BOUNDARY_RECORD")
            boundary.add(m)
    need(EXTRA in graph and all(d in graph or d in boundary for ds in graph.values() for d in ds),"EXTERNAL_CLOSURE")
    sysroot=Path(r.cmd(root,"lean","--print-prefix")).resolve()
    search=[(root/x).resolve() for x in r.cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if x]+[sysroot/"lib/lean"]
    allowed=[sysroot/"lib/lean"]+[(root/".lake/packages"/x["name"]).resolve() for x in json.loads((root/"lake-manifest.json").read_text())["packages"]]
    sources={};oleans={}
    for m in sorted(set(graph)|boundary):
        rel=m.replace(".","/")
        if m in graph:
            sp=ml/(rel+".lean")
            need(sp.is_file(),"EXTERNAL_SOURCE:"+m)
            sources[m]=sp
        op=next((x/(rel+".olean") for x in search if (x/(rel+".olean")).is_file()),None)
        need(op is not None and any(op.resolve().is_relative_to(x) for x in allowed),"EXTERNAL_OLEAN:"+m)
        oleans[m]=op
    save(out/"external-mathlib-closure-plan.json",{"graph":graph,"package_boundary":sorted(boundary),"source_paths":{m:str(v) for m,v in sources.items()},"olean_paths":{m:str(v) for m,v in oleans.items()},"fixed_source_blobs":EXTRA_BLOBS})
    print("QI_V631_EXTERNAL_CLOSURE",len(graph),len(boundary),flush=True)
    def snapshot():
        return {"sources":{m:sha(v) for m,v in sources.items()},"oleans":{m:sha(v) for m,v in oleans.items()},"graph":graph,"package_boundary":sorted(boundary),"fixed_source_blobs":EXTRA_BLOBS}
    return snapshot

R1={"run_id":47513223370,"job_id":145652975635,"artifact_id":15929858618,
    "artifact_digest":"7a2fe2937b08e24d2c21255a03ae6b2dd8bc5a1e77db7f576f85c7f409cab660",
    "artifact_size":957558010,"head":"17b48b11b5781aa283d19ca4c2fc3a3f9d6c587c","tree":"35c950f669319527bcba3a8a7418df7e3601be11",
    "source_blob":"54254bedc1c11b2961be1f90deed2d6cbdbeed6d",
    "source_sha256":"8fe64510763bd931d1990f5ff3fd51062c28b6b4946eafd6d201fd856b91ec10"}

def replay_r1(root,candidate,out,c):
    import base64
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R1_ARCHIVE")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v631-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [v["sha"] for v in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOBS")
    j=jobs["jobs"][0];steps={s["name"]:s["conclusion"] for s in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Evaluate complete strong transformation descent candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R1_JOB")
    save(out/"v631-r1-job.json",jobs)
    # Authenticate the exact failed source and the exact two-line repair.
    rawsrc=c.api("git/blobs/"+e["source_blob"])
    raw=base64.b64decode(rawsrc["content"])
    need(rawsrc["sha"]==e["source_blob"] and r.blob(raw)==e["source_blob"] and hashlib.sha256(raw).hexdigest()==e["source_sha256"],"R1_SOURCE_BYTES")
    (out/"r1-source.lean").write_bytes(raw)
    old=raw.decode()
    new=old
    for marker in ("F.mapId_eq_eqToIso, eqToIso.hom, eqToHom_map]","F.mapComp_eq_eqToIso, eqToIso.hom, eqToHom_map]"):
        need(new.count(marker)==1,"R1_REPAIR_ANCHOR")
        new=new.replace(marker,marker+" <;> rfl")
    need((candidate/SOURCE).read_bytes()==new.encode() and len(old.splitlines())==len(new.splitlines())==252,"R2_EXACT_TWO_PROOF_LINES")
    ds=p.inventory(old,631);names=[v["name"] for v in ds];thms=[v["name"] for v in ds if v["kind"]=="theorem"]
    need(len(names)==18 and len(thms)==10,"R1_INVENTORY")
    failed={"selectedV631MapId_hom","selectedV631MapComp_hom","selectedV631Localize","selectedV631ConeOf","selectedV631Lift","selectedV631Lift_fac","selectedV631LiftConeOf","selectedV631ConeOfLift","selectedV631StrongEquiv","selectedV631Lift_existsUnique"}
    roots={"selectedV631MapId_hom","selectedV631MapComp_hom"}
    archive=out/"v631-r1-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["validation_head"]==e["head"] and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["canonical_cache"]==CACHE,"R1_RECEIPT_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["source_line_count"]==252 and sb["declaration_count"]==18 and sb["theorem_count"]==10 and z.read("validation/candidate-source.lean")==raw and ds==rd("inventory.json"),"R1_SOURCE_SCOPE")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_nested_failure_replayed"] is True and sb["parent_audit_count"]==17 and sb["parent_dependency_matches"]==976 and sb["local_dependency_count"]==977 and sb["input_stable"] is True and sb["mcp_errors"]==[] and sb["merge_authority"] is False and sb["independent_ci"] is False,"R1_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        rows,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["passed"] is False and dr["exit_code"]==1 and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R1_DIRECT_STATUS")
        need(rows==dr["axioms"] and set(rows)==set(names)-failed and len(rows)==8 and issues==dr["issues"] and set(issues)=={n+":AXIOM_OUTSIDE_STANDARD" for n in failed} and set(dr["missing"])==failed,"R1_DIRECT_AXIOMS")
        errors=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): error: ([^\n]+)",log)
        need(errors==[("67","76","unsolved goals"),("74","80","unsolved goals")],"R1_ROOT_DIAGNOSTICS")
        for sev in ("error","warning"):
            d=r.structured(rd("module/mcp-diagnostics-"+sev+".json"))
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            need(coverage==mr["coverage"][sev] and coverage=={"success":False,"partial":False,"timed_out":False,"failed_dependencies":[]},"R1_FULL_DIAGNOSTICS:"+sev)
        mp={}
        raw_axioms={}
        for k,n in enumerate(thms):
            d=r.structured(rd("module/mcp-verify-%02d.json"%k))
            ax=d.get("axioms")
            need(isinstance(ax,list) and all(isinstance(v,str) for v in ax),"R1_MCP_AXIOM_FORMAT:"+n)
            raw_axioms[n]=ax
            if n in failed:
                need("sorryAx" in ax,"R1_MCP_OBSTRUCTION:"+n)
            else:
                mp[n]=r.normalized(ax)
                need(mp[n]==rows[n] and d.get("warnings")==[],"R1_MCP_AXIOM:"+n)
        need(mp==mr["axioms"] and len(mp)==4 and sb["direct_axiom_count"]==8 and sb["mcp_theorem_count"]==4 and mr["passed"] is False,"R1_MCP_REPLAY")
        states=rd("module/declaration-observations.json")
        need([v["name"] for v in states]==names and all(v["mcp_diagnostic_coverage"]==mr["coverage"] for v in states),"R1_FULL_SOURCE")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]},"R1_INPUTS")
        need(len(before["local_dependencies"])==977 and len(before["external_mathlib_closure"]["graph"])==358 and len(before["external_mathlib_closure"]["package_boundary"])==169,"R1_DEPENDENCY_SCOPE")
        # Reuse the exact retained v6.30 parent archive instead of fetching it twice.
        parent_zip=out/"v630-independent-retained.zip"
        p.copy_member(z,"validation/v630-independent-retained.zip",parent_zip,PARENT_EVIDENCE)
    save(out/"r1-replay.json",{"evidence":e,"full_source_diagnostics":True,"whole_source_count":18,"direct_axioms":rows,"mcp_axioms":mp,"raw_mcp_axioms":raw_axioms,"root_obstructions":sorted(roots),"dependent_obstructions":sorted(failed-roots),"archive_bytes_verified":True,"source_bytes_verified":True,"exact_two_proof_lines":True,"input_stable":True})
    print("QI_V631_R1_REPLAY",18,10,8,4,2,8,flush=True)
    return before,parent_zip

R2={"run_id":47514855580,"job_id":145658015927,"artifact_id":15931425246,
    "artifact_digest":"ff84ff61e1c7b533ae6bc2df04220a926c0638568cf064f7a15949b12b73c7bc",
    "artifact_size":958766833,"head":"be52e061d9143faa92ee8a3bbcb74b50f1b1a036","tree":"01a192e9f5ff2f483e224a0b6f63bee375bbf0c9",
    "source_blob":"e3450e325af282623bbe7d7aaa661f6cd8913758",
    "source_sha256":"5d3925e1953013ccd710a95e43d56222c1ba8c7c6dd49f9bfdf0ad2e62d90519"}

def replay_r2(root,candidate,out,c):
    import base64
    e=R2
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R2_ARCHIVE")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R2_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v631-r2-sandbox.yml","R2_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [v["sha"] for v in gc["parents"]]==[BASE],"R2_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R2_JOBS")
    j=jobs["jobs"][0];steps={s["name"]:s["conclusion"] for s in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Evaluate complete strong transformation descent candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R2_JOB")
    save(out/"v631-r2-job.json",jobs)
    rawsrc=c.api("git/blobs/"+e["source_blob"])
    raw=base64.b64decode(rawsrc["content"])
    need(rawsrc["sha"]==e["source_blob"] and r.blob(raw)==e["source_blob"] and hashlib.sha256(raw).hexdigest()==e["source_sha256"],"R2_SOURCE_BYTES")
    (out/"r2-source.lean").write_bytes(raw)
    old=raw.decode()
    markers=("F.mapId_eq_eqToIso, eqToIso.hom, eqToHom_map]","F.mapComp_eq_eqToIso, eqToIso.hom, eqToHom_map]")
    new=old
    for marker in markers:
        need(new.count(marker+" <;> rfl")==1,"R2_REPAIR_ANCHOR")
        new=new.replace(marker+" <;> rfl",marker+"; rfl")
    need((candidate/SOURCE).read_bytes()==new.encode() and len(old.splitlines())==len(new.splitlines())==252,"R3_EXACT_TWO_PROOF_LINES")
    ds=p.inventory(old,631);names=[v["name"] for v in ds];thms=[v["name"] for v in ds if v["kind"]=="theorem"]
    need(len(names)==18 and len(thms)==10,"R2_INVENTORY")
    archive=out/"v631-r2-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R2_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R2_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["validation_head"]==e["head"] and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["canonical_cache"]==CACHE,"R2_RECEIPT_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["source_line_count"]==252 and sb["declaration_count"]==18 and sb["theorem_count"]==10 and z.read("validation/candidate-source.lean")==raw and ds==rd("inventory.json"),"R2_SOURCE_SCOPE")
        need(sb["v631_r1_failure"]==R1 and sb["r1_failure_replayed"] is True and sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_nested_failure_replayed"] is True and sb["parent_audit_count"]==17 and sb["parent_dependency_matches"]==976 and sb["local_dependency_count"]==977 and sb["input_stable"] is True and sb["mcp_errors"]==[] and sb["merge_authority"] is False and sb["independent_ci"] is False,"R2_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        rows,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["passed"] is False and dr["exit_code"]==1 and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R2_DIRECT_STATUS")
        need(rows==dr["axioms"] and set(rows)==set(names) and len(rows)==18 and issues==dr["issues"]==[] and dr["missing"]==[],"R2_DIRECT_AXIOMS")
        errors=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): error: ([^\n]+)",log)
        need([(a,b) for a,b,_ in errors]==[("69","50"),("76","52")] and all("Used `tac1 <;> tac2` where" in m for _,_,m in errors),"R2_LINTER_DIAGNOSTICS")
        need(not re.search(r"(?m)^.*?\.lean:\d+:\d+: warning:",log),"R2_UNEXPECTED_WARNINGS")
        for sev in ("error","warning"):
            d=r.structured(rd("module/mcp-diagnostics-"+sev+".json"))
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            need(coverage==mr["coverage"][sev] and coverage=={"success":True,"partial":False,"timed_out":False,"failed_dependencies":[]} and d.get("items")==[],"R2_FULL_DIAGNOSTICS:"+sev)
        mp={}
        for k,n in enumerate(thms):
            d=r.structured(rd("module/mcp-verify-%02d.json"%k))
            mp[n]=r.normalized(d.get("axioms"))
            need(mp[n]==rows[n] and d.get("warnings")==[],"R2_MCP_AXIOM:"+n)
        need(mp==mr["axioms"] and len(mp)==10 and sb["direct_axiom_count"]==18 and sb["mcp_theorem_count"]==10 and mr["passed"] is True and mr["errors"]==[],"R2_MCP_REPLAY")
        states=rd("module/declaration-observations.json")
        need([v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" and v["mcp_diagnostic_coverage"]==mr["coverage"] for v in states),"R2_FULL_SOURCE")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]},"R2_INPUTS")
        need(len(before["local_dependencies"])==977 and len(before["external_mathlib_closure"]["graph"])==358 and len(before["external_mathlib_closure"]["package_boundary"])==169,"R2_DEPENDENCY_SCOPE")
        r1_zip=out/"v631-r1-failure-retained.zip"
        p.copy_member(z,"validation/v631-r1-failure-retained.zip",r1_zip,R1)
        # R1 replay requires the exact R2 candidate rather than the new R3.
        with tempfile.TemporaryDirectory(prefix="qi631-r2-source-") as td:
            prior_candidate=Path(td)
            target=prior_candidate/SOURCE
            target.parent.mkdir(parents=True)
            target.write_bytes(raw)
            original=c.download_zip
            def retained(e,dest):
                need(e==R1 and dest==r1_zip and dest.is_file() and sha(dest)==e["artifact_digest"],"R2_RETAINED_R1")
            c.download_zip=retained
            try:
                r1_inputs,parent_zip=replay_r1(root,prior_candidate,out,c)
            finally:
                c.download_zip=original
        need(json.loads((out/"r1-replay.json").read_text())==rd("r1-replay.json"),"R2_R1_REPLAY_EQUAL")
        need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1_inputs.items() if k!="sources"},"R1_R2_INPUT_DRIFT")
        r1_zip.unlink()
    save(out/"r2-replay.json",{"evidence":e,"full_source_diagnostics":True,"whole_source_count":18,"direct_axioms":rows,"mcp_axioms":mp,"mathematical_obstructions":0,"linter_obstructions":2,"archive_bytes_verified":True,"source_bytes_verified":True,"exact_two_proof_lines":True,"input_stable":True,"r1_replayed":True})
    print("QI_V631_R2_REPLAY",18,10,18,10,0,2,flush=True)
    return before,parent_zip,rows,mp

def main():
    parser=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):parser.add_argument("--"+k,type=Path,required=True)
    a=parser.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, tool_map, DISABLED_DURING_PROBE, server_version
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failed_inputs,parent_zip,r2_rows,r2_mp=replay_r2(root,candidate,out,c)
    original=c.download_zip
    def retained(e,dest):
        need(e==PARENT_EVIDENCE and dest==parent_zip and dest.is_file() and sha(dest)==e["artifact_digest"],"R1_RETAINED_PARENT")
    c.download_zip=retained
    try:
        prior,old=replay_parent(root,out,c)
    finally:
        c.download_zip=original
    parent_zip.unlink()
    # Reuse certified dependency parser and bounded recovery only.
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=s.BLOB;r.PARENT_SOURCE_SHA=s.SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    olddeps=old["local_dependencies"]
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(len(paths)==977 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]["source"]==s.SOURCE_SHA and fresh[PARENT]["olean"]==parent.IMPORT_HASH,"PARENT_IMPORT_BYTES")
    need(set(external)==set(old["external_imports"])|{EXTRA},"EXTERNAL_IMPORTS")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need({m:sha(extpaths[m]) for m in old["external_oleans"]}==old["external_oleans"],"EXTERNAL_OLEAN_IDENTITY")
    snapshot_extra=extra_closure(root,out)
    parent_rows=prior["axioms"]
    need(len(parent_rows)==17,"PARENT_DECLARATIONS")
    pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+s.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,s.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOMS")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":parent.IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT,EXTRA],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,631);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ((?:[sS]elected)V631\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in failed_inputs.items() if k!="sources"},"R2_R3_INPUT_DRIFT")
    # Use the same proven direct and MCP evaluator with the new namespace.
    p.NS=NS
    dest=out/"module"
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None
    ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v631-R3","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==r.MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        mr=p.mcp_eval(root,SOURCE,ds,dest,dr,client)
    except Exception as e:errors.append(str(e))
    finally:
        if client is not None:
            try:client.close()
            except Exception as e:errors.append(str(e))
    after=snapshot();save(out/"inputs-after-mcp.json",after)
    delta={"before_to_direct":p.differences(before,after_direct),"direct_to_mcp":p.differences(after_direct,after),"direct_olean_before_mcp":dh,"direct_olean_after_mcp":sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None,"import_olean_before_mcp":ih,"import_olean_after_mcp":sha(ole) if ole.is_file() else None}
    save(out/"input-stability-differences.json",delta)
    stable=before==after_direct==after and delta["direct_olean_before_mcp"]==delta["direct_olean_after_mcp"] and delta["import_olean_before_mcp"]==delta["import_olean_after_mcp"]
    axioms_preserved=dr["axioms"]==r2_rows and mr is not None and mr["axioms"]==r2_mp
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and axioms_preserved
    receipt={"status":"QI_V631_R3_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr is not None else 0,"input_stable":stable,"input_drift":delta,"local_dependency_count":len(paths),"parent_dependency_matches":len(olddeps),"parent_audit_count":len(ar),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":prior["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_STRONG_TRANSFORMATION_DESCENT","strict_lift_five_coherence_laws":prior["strict_lift_five_coherence_laws"],"strict_cone_equivalence_naturality":prior["strict_cone_equivalence_naturality"],"strong_transformation_descent":"PROVED" if ok else "NOT_CERTIFIED","independent_ci":False,"merge_authority":False}
    for k in ("parent_failure_lineage","v627_r1_failure","v626_r1_failure","v621_r1_failure","v622_r1_failure","v623_r1_failure","v623_independent_failure"):receipt[k]=prior[k]
    receipt["v631_r1_failure"]=R1;receipt["r1_failure_replayed"]=True
    receipt["v631_r2_failure"]=R2;receipt["r2_failure_replayed"]=True;receipt["r2_axioms_preserved"]=axioms_preserved
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
