#!/usr/bin/env python3
"""Qi v6.32 R2: exact three-occurrence identifier repair of R1.
Preserve the complete failed R1 source, diagnostics and successful axiom sets.
Replay the complete v6.31 independent archive and historical failure lineage.
Fresh direct Lean, Lake import and actual MCP whole-source evaluation.
"""
import argparse, hashlib, json, os, re, subprocess, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v631_r3_sandbox as s
import qi_v631_r3_independent as parent
from qi_v631_r3_sandbox import p,i,r,need,save,sha
BASE="6c642fa246e1e27ad442b4df04b290fd2d52797b"
TREE="74ecbc256d1ac27739e5fd602637da6f723355e6"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeModificationDescentV6_32.lean"
BLOB="6514e4cfaf3d5deaf919938f95f2e949f56ce961"
SOURCE_SHA="557d07e898c962a0d58313b581b50e16d66be56839f5e1a41f4ed19214772015"
SOURCE_LINES=156
DECL_COUNT=15
THEOREM_COUNT=8
NS="KUOS.Architecture.QiC60SharedEdgeV632."
PARENT=p.module(s.SOURCE)
EXTRA="Mathlib.CategoryTheory.Bicategory.Modification.Pseudo"
EXTRA_BLOBS=dict(s.EXTRA_BLOBS)
EXTRA_BLOBS.update({
    EXTRA:"fe16ab520f6ac33918198b405479cd1c857dc79a",
    "Mathlib.CategoryTheory.Bicategory.Modification.Oplax":"0d7409d80b34993822513396094fff862f98cc8d"
})
CACHE=json.loads(os.environ["QI_V632_CACHE_EXPECTED"])
PARENT_EVIDENCE={"run_id":47517742836,"job_id":145666962376,"artifact_id":15932216462,"artifact_digest":"4f444af2b39f9f5852d1d0f33eca2d5b29f44d211bf27ca0ef1010874e21dcc3","artifact_size":962326772,"head":"ba394b04a1ddbf734cfef7398f62824d21b9e367","tree":"2f8b2e051172ae4488653d7676d462a0b87f16a2"}

def replay_parent(root,out,c):
    jobs=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v631-r3-independent.yml",
        parent.SB["head"],"Fresh independent strong transformation Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v631-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(archive.stat().st_size==PARENT_EVIDENCE["artifact_size"] and sha(archive)==PARENT_EVIDENCE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v631-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        receipt=rd("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and receipt["status"]=="QI_V631_R3_INDEPENDENT_LEAN_GREEN" and receipt["validation_head"]==PARENT_EVIDENCE["head"] and receipt["canonical_head"]==s.BASE and receipt["canonical_tree"]==s.TREE,"PARENT_SCOPE")
        need(receipt["source"]==s.SOURCE and receipt["source_blob"]==s.BLOB and receipt["source_sha256"]==s.SOURCE_SHA and receipt["source_line_count"]==s.SOURCE_LINES and receipt["declaration_count"]==s.DECL_COUNT and receipt["theorem_count"]==s.THEOREM_COUNT,"PARENT_SOURCE_SCOPE")
        need(receipt["sandbox_head"]==parent.SB["head"] and receipt["sandbox_tree"]==parent.SB["tree"] and receipt["sandbox_artifact_sha256"]==parent.SB["artifact_digest"] and receipt["canonical_cache"]==s.CACHE,"PARENT_SANDBOX_SCOPE")
        need(receipt["direct_audit_count"]==18 and receipt["replayed_actual_mcp_audit_count"]==10 and receipt["fresh_mcp_calls"]==0 and receipt["parent_audit_count"]==17 and receipt["parent_dependency_matches"]==976 and receipt["local_dependency_count"]==977 and receipt["error_warning_sorryAx"]==[0,0,0] and receipt["merge_authority"] is False,"PARENT_AUDIT_SCOPE")
        need(all(receipt[k] is True for k in ("fresh_independent_direct","fresh_independent_lake_imports","direct_olean_bytes_equal","lake_import_olean_bytes_equal","input_stable","parent_archive_bytes_verified","parent_nested_failure_replayed")),"PARENT_CERTIFICATION")
        need(receipt["direct_olean_sha256"]==parent.DIRECT_HASH and receipt["lake_import_olean_sha256"]==parent.IMPORT_HASH and receipt["parent_independent_evidence"]==s.PARENT_EVIDENCE and receipt["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and receipt["strict_lift_five_coherence_laws"]=="PROVED" and receipt["strict_cone_equivalence_naturality"]=="PROVED" and receipt["scope"]=="GENUINE_C60_FIXED_ENDPOINT_STRONG_TRANSFORMATION_DESCENT" and receipt["strong_transformation_descent"]=="PROVED","PARENT_HASHES_AND_SCOPE")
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
        ds=p.inventory(raw.decode(),631);names=[d["name"] for d in ds]
        need(ds==rd("inventory.json") and len(names)==18,"PARENT_INVENTORY")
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
        for k in parent.REPAIR_LINEAGE:
            need(receipt[k]==sb[k],"PARENT_REPAIR_LINEAGE:"+k)
        need(all(receipt[k] is True for k in parent.REPAIR_LINEAGE[2:]),"PARENT_REPAIRS_REPLAYED")
        for k in ("r1-replay.json","r2-replay.json"):
            need(json.loads((tmp/k).read_text())==rd(k),"PARENT_FAILURE_REPLAY:"+k)
    save(out/"parent-independent-replay.json",receipt)
    save(out/"parent-inputs.json",before)
    print("QI_V632_PARENT_REPLAY",len(rows),len(mp),len(before["local_dependencies"]),flush=True)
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
    print("QI_V632_EXTERNAL_CLOSURE",len(graph),len(boundary),flush=True)
    def snapshot():
        return {"sources":{m:sha(v) for m,v in sources.items()},"oleans":{m:sha(v) for m,v in oleans.items()},"graph":graph,"package_boundary":sorted(boundary),"fixed_source_blobs":EXTRA_BLOBS}
    return snapshot


R1={"run_id":47521450729,"job_id":145678507958,"artifact_id":15933184206,"artifact_digest":"7dc8664dd9706adc1ac0d3ebdb2dfbaf8f807c6fbaca7aee333039aa0afc1cd3","artifact_size":963642377,"head":"86308889c41a67a4882d1a204647340a97bce710","tree":"ae4ef7e61a771e27731cdb870f6c5fe4dc707230","source_blob":"0e3b792dee9e8ca23fffdee7a542a07d83c9b193","source_sha256":"eaba30bf055d82f880d8727c1df04a139216883e27eeffc6b77d2911db533d5b"}
R1_BLOCKED="selectedV632Localize_vcomp"

def replay_failed_r1(root,candidate,out,c):
    import base64
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R1_ARCHIVE")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v632-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOBS")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["status"]=="completed" and j["conclusion"]=="failure" and steps["Evaluate complete modification descent candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R1_JOB")
    save(out/"v632-r1-job.json",jobs)
    rawsrc=c.api("git/blobs/"+e["source_blob"])
    raw=base64.b64decode(rawsrc["content"])
    need(rawsrc["sha"]==e["source_blob"] and r.blob(raw)==e["source_blob"] and hashlib.sha256(raw).hexdigest()==e["source_sha256"],"R1_SOURCE_BYTES")
    (out/"r1-source.lean").write_bytes(raw)
    old=raw.decode();new=old.replace("Δ","D")
    need(old.count("Δ")==3 and (candidate/SOURCE).read_bytes()==new.encode() and len(old.splitlines())==len(new.splitlines())==SOURCE_LINES,"EXACT_IDENTIFIER_REPAIR")
    need([k for k,(x,y) in enumerate(zip(old.splitlines(),new.splitlines()),1) if x!=y]==[133,134,136],"EXACT_REPAIR_LINES")
    ds=p.inventory(old,632);names=[x["name"] for x in ds];thms=[x["name"] for x in ds if x["kind"]=="theorem"]
    need(len(names)==15 and len(thms)==8 and thms[-1]==R1_BLOCKED,"R1_INVENTORY")
    archive=out/"v632-r1-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_ARCHIVE_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["validation_head"]==e["head"] and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["canonical_cache"]==CACHE,"R1_RECEIPT_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["source_line_count"]==156 and sb["declaration_count"]==15 and sb["theorem_count"]==8 and z.read("validation/candidate-source.lean")==raw and ds==rd("inventory.json"),"R1_SOURCE_SCOPE")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_nested_failure_replayed"] is True and sb["parent_audit_count"]==18 and sb["parent_dependency_matches"]==977 and sb["local_dependency_count"]==978 and sb["input_stable"] is True and sb["mcp_errors"]==[] and sb["merge_authority"] is False and sb["independent_ci"] is False,"R1_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        rows,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["passed"] is False and dr["exit_code"]==1 and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R1_DIRECT_STATUS")
        need(rows==dr["axioms"] and set(rows)==set(names)-{R1_BLOCKED} and len(rows)==14 and issues==dr["issues"]==[] and dr["missing"]==[R1_BLOCKED],"R1_DIRECT_AXIOMS")
        errors=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): error: ([^\n]+)",log)
        need(len(errors)==1 and errors[0][:2]==("133","5") and "unexpected token 'Δ'" in errors[0][2],"R1_ROOT_DIAGNOSTIC")
        need(not re.search(r"(?m)^.*?\.lean:\d+:\d+: warning:",log),"R1_UNEXPECTED_WARNING")
        for sev in ("error","warning"):
            d=r.structured(rd("module/mcp-diagnostics-"+sev+".json"))
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            need(coverage==mr["coverage"][sev] and coverage=={"success":False,"partial":False,"timed_out":False,"failed_dependencies":[]},"R1_FULL_DIAGNOSTICS:"+sev)
        mp={}
        for k,n in enumerate(thms[:-1]):
            d=r.structured(rd("module/mcp-verify-%02d.json"%k))
            mp[n]=r.normalized(d.get("axioms"))
            need(mp[n]==rows[n] and d.get("warnings")==[],"R1_MCP_AXIOM:"+n)
        need(mp==mr["axioms"] and len(mp)==7 and sb["direct_axiom_count"]==14 and sb["mcp_theorem_count"]==7 and mr["passed"] is False and mr["errors"]==[["error","DIAGNOSTICS_error"],["warning","DIAGNOSTICS_warning"],[R1_BLOCKED,"MCP_ERROR"]],"R1_MCP_REPLAY")
        last="validation/module/mcp-verify-07.json"
        if last in z.namelist():
            save(out/"r1-last-mcp-response.json",json.loads(z.read(last)))
        states=rd("module/declaration-observations.json")
        need([x["name"] for x in states]==names and all(x["mcp_diagnostic_coverage"]==mr["coverage"] for x in states),"R1_FULL_SOURCE")
        for st in states:
            n=st["name"]
            need(st["direct"]==("standard_axioms_observed" if n in rows else "blocked_or_unobserved"),"R1_DIRECT_STATE:"+n)
            need(st["mcp"]==("standard_axioms_observed" if n in mp else "blocked_or_unobserved" if n==R1_BLOCKED else "not_individually_queried"),"R1_MCP_STATE:"+n)
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]},"R1_INPUTS")
        need(len(before["local_dependencies"])==978 and len(before["external_mathlib_closure"]["graph"])==360 and len(before["external_mathlib_closure"]["package_boundary"])==169,"R1_DEPENDENCIES")
        parent_zip=out/"v631-independent-retained.zip"
        p.copy_member(z,"validation/v631-independent-retained.zip",parent_zip,PARENT_EVIDENCE)
    save(out/"r1-replay.json",{"evidence":e,"whole_source_count":15,"direct_axioms":rows,"mcp_axioms":mp,"root_obstruction":R1_BLOCKED,"root_line":133,"dependent_obstructions":[],"full_source_diagnostics":True,"archive_bytes_verified":True,"source_bytes_verified":True,"exact_identifier_rename":True,"input_stable":True})
    print("QI_V632_R1_REPLAY",15,8,14,7,1,flush=True)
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
    expected_paths=[".github/workflows/qi-v632-r2-sandbox.yml","formal/KUOS/Architecture/QiC60SharedEdgeModificationDescentV6_32.lean","scripts/qi_v621_r2_sandbox.py","scripts/qi_v622_r2_sandbox.py","scripts/qi_v623_r2_independent_retry.py","scripts/qi_v623_r2_sandbox.py","scripts/qi_v624_r1_independent.py","scripts/qi_v624_r1_sandbox.py","scripts/qi_v625_r1_independent.py","scripts/qi_v625_r1_sandbox.py","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_independent.py","scripts/qi_v627_r2_sandbox.py","scripts/qi_v628_r1_independent.py","scripts/qi_v628_r1_sandbox.py","scripts/qi_v629_r1_independent.py","scripts/qi_v629_r1_sandbox.py","scripts/qi_v630_r1_independent.py","scripts/qi_v630_r1_sandbox.py","scripts/qi_v631_r3_independent.py","scripts/qi_v631_r3_sandbox.py","scripts/qi_v632_r2_sandbox.py"]
    diff=r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines()
    need(sorted(diff)==sorted("A\t"+p for p in expected_paths),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failed_inputs,parent_zip,r1_rows,r1_mp=replay_failed_r1(root,candidate,out,c)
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
    need(len(paths)==978 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]["source"]==s.SOURCE_SHA and fresh[PARENT]["olean"]==parent.IMPORT_HASH,"PARENT_IMPORT_BYTES")
    need(set(external)==set(old["external_imports"])|{EXTRA},"EXTERNAL_IMPORTS")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need({m:sha(extpaths[m]) for m in old["external_oleans"]}==old["external_oleans"],"EXTERNAL_OLEAN_IDENTITY")
    snapshot_extra=extra_closure(root,out)
    parent_rows=prior["axioms"]
    need(len(parent_rows)==18,"PARENT_DECLARATIONS")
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
    ds=p.inventory(txt,632);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ((?:[sS]elected)V632\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in failed_inputs.items() if k!="sources"},"R1_R2_INPUT_DRIFT")
    extold=old["external_mathlib_closure"]
    extnew=before["external_mathlib_closure"]
    for k in ("graph","sources","oleans","fixed_source_blobs"):
        need(all(extnew[k].get(m)==v for m,v in extold[k].items()),"INHERITED_EXTERNAL_CLOSURE:"+k)
    need(set(extold["package_boundary"])<=set(extnew["package_boundary"]),"INHERITED_EXTERNAL_BOUNDARY")
    save(out/"parent-external-closure-comparison.json",{"old_graph":len(extold["graph"]),"new_graph":len(extnew["graph"]),"old_boundary":len(extold["package_boundary"]),"new_boundary":len(extnew["package_boundary"]),"inherited_match":True})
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v632-R2","version":"1"}})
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
    axioms_preserved=all(dr["axioms"].get(n)==v for n,v in r1_rows.items()) and mr is not None and all(mr["axioms"].get(n)==v for n,v in r1_mp.items())
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and axioms_preserved
    receipt={"status":"QI_V632_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr is not None else 0,"input_stable":stable,"input_drift":delta,"local_dependency_count":len(paths),"parent_dependency_matches":len(olddeps),"parent_audit_count":len(ar),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":prior["historical_f125_concrete_transport"],"scope":"GENUINE_C60_FIXED_ENDPOINT_MODIFICATION_DESCENT","strict_lift_five_coherence_laws":prior["strict_lift_five_coherence_laws"],"strict_cone_equivalence_naturality":prior["strict_cone_equivalence_naturality"],"strong_transformation_descent":prior["strong_transformation_descent"],"modification_descent":"PROVED" if ok else "NOT_CERTIFIED","identity_vertical_composition_preservation":"PROVED" if ok else "NOT_CERTIFIED","independent_ci":False,"merge_authority":False}
    for k in parent.LINEAGE+parent.REPAIR_LINEAGE:receipt[k]=prior[k]
    receipt["v632_r1_failure"]=R1;receipt["v632_r1_failure_replayed"]=True;receipt["v632_r1_axioms_preserved"]=bool(axioms_preserved)
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
