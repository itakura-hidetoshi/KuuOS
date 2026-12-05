#!/usr/bin/env python3
"""Qi v6.26 R2: preserve whole failed R1 evidence, exact three repairs, fresh full Lean and actual MCP evaluation."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path
BASE = os.environ["QI_V626_BASE"]
TREE = "3f04f923b813b53af511fd6e2165f28ffa177217"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeGlobalNativeBicategoryV6_26.lean"
BLOB = "7e43341a5ecc461748f43f7cc72fc5972ae63d4f"
SOURCE_SHA = "2136c18d3fceeb96cb95c68e38bb1adcb87ba85903bb9d8f2e491148c81df291"
NS = "KUOS.Architecture.QiC60SharedEdgeV626."
PARENT = "KUOS.Architecture.QiC60SharedEdgeStrictIncidenceLimitV6_25"
PARENT_BLOB = "96622dbe0faa34da82ef99b3ea7cc746bf93f80b"
PARENT_SOURCE_SHA = "e36dbaaa5db388c7e4a6b7d79653582dfc1e415cd90df7fec9ef37a29dcee628"
PARENT_STANDALONE = "9d99b5fd678cfbbad2e986fb94f64a2e0212ae7911baaf14be4f1e50b1a0f384"
PARENT_ARCHIVE = {"run_id":47448343988,"job_id":145443442599,"artifact_id":15900698131,"artifact_digest":"402e48712e579f77569e21b7dcb0f16d75b9c6d988b554f14922b5c9831ac48f","artifact_size":940611774,"head":"eff034c69fb0779897ad47573b7ca027f10646c8","tree":"d538e0c0a13926b4dbf97267e3887e1259409287"}
CACHE = json.loads(os.environ["QI_V626_CACHE_EXPECTED"])
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
SOURCE_LINES = 348
DECL_COUNT = 29
THEOREM_COUNT = 17
EXTRA_IMPORTS = []
INHERITED_IMPORTS = ["Mathlib.CategoryTheory.Products.Associator","Mathlib.CategoryTheory.Pi.Basic","Mathlib.CategoryTheory.Limits.IsLimit"]
INHERITED_OLEANS = {"Mathlib.CategoryTheory.Limits.IsLimit":"b7350968db777ea59665da8c980d2cd861e7d5167ff1160c30ddd8833578b855","Mathlib.CategoryTheory.Pi.Basic":"3ed2d06f7fe398ad6ea42a4ce615b4dc2e617203f11407e1cfe6dbe0f07fc934","Mathlib.CategoryTheory.Products.Associator":"95e66f16f12f9c637ce1efc63dbe93a8141ed3665cc5e3d0ea785bb36045fcf3"}
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV626Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV626Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV626Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV626Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV626Visit (System.FilePath.mk root) roots []
  | _ => throw (IO.userError "missing root")
'''
STANDARD = {"Classical.choice","Quot.sound","propext"}

def need(ok, msg):
    if not ok:
        raise RuntimeError(msg)

def sha(path):
    h=hashlib.sha256()
    with path.open("rb") as f:
        for b in iter(lambda:f.read(1024*1024),b""):
            h.update(b)
    return h.hexdigest()

def blob(raw):
    return hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()

def save(path,obj):
    with path.open("x",encoding="utf-8") as f:
        json.dump(obj,f,indent=2,sort_keys=True,ensure_ascii=False)
        f.write("\n")

def cmd(root,*args):
    return subprocess.check_output(args,cwd=root,text=True).strip()

def normalized(values):
    need(isinstance(values,list) and all(isinstance(x,str) for x in values),"AXIOM_FORMAT")
    aliases={"Classical.choice.{u}":"Classical.choice","Quot.sound.{u}":"Quot.sound"}
    rows=[aliases.get(x,x) for x in values]
    need(set(rows)<=STANDARD and len(set(rows))==len(rows),"AXIOM_OUTSIDE_STANDARD")
    return sorted(rows)

def audit(log,ns,names):
    rows={}
    issues=[]
    for full,_,raw in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if not full.startswith(ns):
            continue
        name=full.removeprefix(ns)
        if name not in names or name in rows:
            issues.append("UNEXPECTED_OR_DUPLICATE:"+name)
            continue
        try:
            rows[name]=normalized([x.strip() for x in raw.split(",") if x.strip()])
        except Exception as e:
            issues.append(name+":"+str(e))
    return rows,issues

def direct(root,source,log_path,out=None):
    args=["lake","env","lean","-DwarningAsError=true","-Dweak.sorryAsError=true"]
    if out is not None:
        args+=["-o",str(out)]
    args.append(str(source))
    start=time.monotonic()
    with log_path.open("x") as f:
        try:
            result=subprocess.run(args,cwd=root,stdout=f,stderr=subprocess.STDOUT,timeout=900)
            rc=result.returncode
        except subprocess.TimeoutExpired:
            rc=124
    log=log_path.read_text(errors="replace")
    print(log,flush=True)
    return rc,log,time.monotonic()-start

def structured(response):
    v=response.get("result")
    need(isinstance(v,dict) and v.get("isError") is False,"MCP_ERROR")
    items=v.get("content")
    need(isinstance(items,list) and all(isinstance(x,dict) for x in items),"MCP_CONTENT")
    txt=[x.get("text") for x in items if x.get("type")=="text"]
    need(len(txt)==1 and isinstance(txt[0],str),"MCP_TEXT")
    obj=v.get("structuredContent")
    need(isinstance(obj,dict),"MCP_STRUCTURED")
    if set(obj)=={"result"}:
        obj=obj["result"]
    need(isinstance(obj,dict) and obj==json.loads(txt[0]),"MCP_REPRESENTATION_MISMATCH")
    return obj

def replay_v625_sandbox(root,out,decls):
    import qi_v625_r1_sandbox as r
    import qi_v625_r1_independent as prev
    from scripts import ci_verified_lean_project_cache_v1 as c
    need,save,sha=r.need,r.save,r.sha
    SANDBOX,SANDBOX_HEAD,SANDBOX_TREE=prev.SANDBOX,prev.SANDBOX_HEAD,prev.SANDBOX_TREE
    SANDBOX_RUN,SANDBOX_JOB,SEVERITY=prev.SANDBOX_RUN,prev.SANDBOX_JOB,prev.SEVERITY
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    art=c.api("actions/artifacts/"+str(SANDBOX["artifact_id"]))
    run=c.api("actions/runs/"+str(SANDBOX_RUN))
    w=art["workflow_run"]
    need(art["id"]==SANDBOX["artifact_id"] and art["digest"]=="sha256:"+SANDBOX["artifact_digest"] and art["size_in_bytes"]==SANDBOX["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SANDBOX_RUN and w["head_sha"]==SANDBOX_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_SCOPE")
    need(run["head_sha"]==SANDBOX_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v625-r1-sandbox.yml","SANDBOX_RUN")
    gc=c.api("git/commits/"+SANDBOX_HEAD)
    need(gc["sha"]==SANDBOX_HEAD and gc["tree"]["sha"]==SANDBOX_TREE and [p["sha"] for p in gc["parents"]]==[r.BASE],"SANDBOX_TREE")
    jobs=c.api("actions/runs/"+str(SANDBOX_RUN)+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"SANDBOX_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==SANDBOX_JOB and job["head_sha"]==SANDBOX_HEAD and job["status"]=="completed" and job["conclusion"]=="success","SANDBOX_JOB")
    steps={s["name"]:s for s in job["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","SANDBOX_STEP:"+name)
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    need(archive.is_file(),"NESTED_SANDBOX_REQUIRED")
    need(archive.stat().st_size==SANDBOX["artifact_size"] and sha(archive)==SANDBOX["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json"); old_direct=read("direct.json"); old_parent=read("parent.json")
        need(z.read("research-head.txt").decode().strip()==SANDBOX_HEAD,"SANDBOX_RESEARCH_HEAD")
        need(prior["status"]=="QI_V625_R1_SANDBOX_GREEN" and prior["canonical_head"]==r.BASE and prior["canonical_tree"]==r.TREE and prior["validation_head"]==SANDBOX_HEAD and prior["source_blob"]==r.BLOB and prior["source_sha256"]==r.SOURCE_SHA and prior["source_line_count"]==r.SOURCE_LINES,"SANDBOX_RECEIPT")
        need(prior["direct_ok"] is True and prior["input_stable"] is True and prior["direct_axiom_count"]==r.DECL_COUNT and prior["mcp_theorem_count"]==r.THEOREM_COUNT and prior["parent_audit_count"]==23 and prior["local_dependency_count"]==970 and prior["mcp_errors"]==[] and prior["mcp_version_pin"]==r.MCP and prior["canonical_cache"]==r.CACHE and prior["parent_dependency_matches"]==969 and prior["independent_ci"] is False and prior["merge_authority"] is False,"SANDBOX_AUDIT_SCOPE")
        need(prior["parent_independent_evidence"]==r.PARENT_ARCHIVE and prior["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","SANDBOX_PARENT_SCOPE")
        need(prior["parent_archive_bytes_verified"] is True and prior["extra_imports"]==r.EXTRA_IMPORTS and set(prior["inherited_import_oleans"])==set(r.INHERITED_IMPORTS) and all(prior["inherited_import_oleans"].get(k)==v for k,v in r.INHERITED_OLEANS.items()),"SANDBOX_EXTRA_SCOPE")
        need(prior["inherited_import_oleans"]["Mathlib.CategoryTheory.Limits.IsLimit"]=="b7350968db777ea59665da8c980d2cd861e7d5167ff1160c30ddd8833578b855","SANDBOX_ISLIMIT_OLEAN")
        need(read("inventory.json")==decls,"SANDBOX_INVENTORY")
        need(old_direct["passed"] is True and old_direct["exit_code"]==0 and old_direct["issues"]==[] and old_direct["missing"]==[] and set(old_direct["axioms"])==set(names),"SANDBOX_DIRECT")
        old_rows={n:r.normalized(v) for n,v in old_direct["axioms"].items()}
        old_log=z.read("validation/direct.log").decode("utf-8")
        logged,issues=r.audit(old_log,r.NS,names)
        need(not issues and logged==old_rows and not re.search(SEVERITY,old_log),"SANDBOX_DIRECT_LOG")
        olean_hash=hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()
        need(olean_hash==old_direct["olean_sha256"],"SANDBOX_OLEAN")
        need(read("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"SANDBOX_MCP_VERSION")
        for severity in ("error","warning"):
            d=r.structured(read("mcp-diagnostics-"+severity+".json"))
            need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"SANDBOX_MCP_DIAG:"+severity)
        mp={}
        for i,n in enumerate(thms):
            d=r.structured(read(f"mcp-verify-{i:02d}.json"))
            ax=r.normalized(d.get("axioms"))
            need(d.get("warnings")==[] and ax==old_rows[n],"SANDBOX_MCP_AXIOMS:"+n)
            mp[n]=ax
        need(mp==prior["mcp_axioms"],"SANDBOX_MCP_RECEIPT")
        states=read("declaration-observations.json")
        need(len(states)==r.DECL_COUNT and [v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" for v in states) and all(v["mcp"]=="standard_axioms_observed" for v in states if v["kind"]=="theorem"),"SANDBOX_DECLARATION_STATES")
        old_before=read("inputs-before.json")
        need(old_before==read("inputs-after-direct.json")==read("inputs-after-mcp.json"),"SANDBOX_INPUT_STABILITY")
        need(old_before["source_sha256"]==old_before["candidate_sha256"]==r.SOURCE_SHA and len(old_before["local_dependencies"])==970 and old_before["extra_import_oleans"]==prior["inherited_import_oleans"],"SANDBOX_INPUT_SCOPE")
        old_dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"SANDBOX_DEP_DIGEST")
        need(old_dep["exit_code"]==0 and old_dep["source_stable"] is True and old_dep["reused_count"]+len(old_dep["affected"])==970 and len(old_dep["affected"])<=32 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==old_dep["unexpected_project_rebuilds"]==[],"SANDBOX_DEP_RECOVERY")
        parent_cmp=read("parent-input-comparison.json")
        need(parent_cmp["source_mismatches"]==parent_cmp["olean_mismatches"]==[] and parent_cmp["added_modules"]==[r.PARENT] and parent_cmp["dependency_count"]==970,"SANDBOX_PARENT_INPUTS")
        # Reuse the exact parent independent archive, including the full nested failure lineage.
        need(prior["parent_nested_failure_replayed"] is True,"PARENT_FAILURE_SCOPE")
        member="validation/v624-independent-retained.zip"
        retained=out/"v624-independent-retained.zip"
        need(z.getinfo(member).file_size==r.PARENT_ARCHIVE["artifact_size"],"PARENT_ARCHIVE_SIZE")
        with z.open(member) as f,retained.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(retained)==r.PARENT_ARCHIVE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
        original_download=c.download_zip
        def use_parent(evidence,dest):
            need(evidence==r.PARENT_ARCHIVE and dest==retained and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_PARENT_DOWNLOAD")
        c.download_zip=use_parent
        try:
            parent_prior,parent_inputs=r.replay_parent(root,out)
        finally:
            c.download_zip=original_download
        for name in ("parent-independent-replay.json","parent-inputs.json","parent-independent-job.json"):
            need(json.loads((out/name).read_text())==read(name),"PARENT_REPLAY_EQUAL:"+name)
        need(parent_prior["axioms"]==old_parent["axioms"] and len(parent_prior["axioms"])==23,"PARENT_AXIOM_REPLAY")
        need(prior["parent_failure_lineage"]==parent_prior["parent_failure_lineage"] and prior["v623_r1_failure"]==parent_prior["v623_r1_failure"] and prior["v623_independent_failure"]==parent_prior["v623_independent_failure"] and prior["v622_r1_failure"]==parent_prior["v622_r1_failure"] and prior["v621_r1_failure"]==parent_prior["v621_r1_failure"],"PARENT_FAILURE_LINEAGE")
        need(all(old_before["local_dependencies"].get(n)==v for n,v in parent_inputs["local_dependencies"].items()) and set(old_before["local_dependencies"])-set(parent_inputs["local_dependencies"])=={r.PARENT} and parent_inputs["pin_sha256"]==old_before["pin_sha256"] and set(old_before["external_imports"])==set(parent_inputs["external_imports"])|set(r.EXTRA_IMPORTS),"PARENT_DEPENDENCY_REPLAY")
        need(parent_inputs["extra_import_oleans"]==r.INHERITED_OLEANS and all(old_before["extra_import_oleans"].get(k)==v for k,v in r.INHERITED_OLEANS.items()) and set(old_before["extra_import_oleans"])==set(r.INHERITED_IMPORTS),"EXTRA_IMPORT_HASHES")
        retained.unlink()
    save(out/"sandbox-replay.json",{"artifact":SANDBOX,"run":SANDBOX_RUN,"job":SANDBOX_JOB,"head":SANDBOX_HEAD,"source_sha256":r.SOURCE_SHA,"direct_axioms":old_rows,"mcp_axioms":mp,"stable_snapshots":3,"candidate_olean_sha256":olean_hash,"parent_independent_artifact":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":len(parent_inputs["local_dependencies"]),"parent_failure_lineage":prior["parent_failure_lineage"],"v623_r1_failure":prior["v623_r1_failure"],"v623_independent_failure":prior["v623_independent_failure"],"v622_r1_failure":prior["v622_r1_failure"],"v621_r1_failure":prior["v621_r1_failure"],"extra_import_oleans":old_before["extra_import_oleans"],"parent_nested_failure_replayed":True})
    print("QI_V625_R1_SANDBOX_REPLAY",len(old_rows),len(mp),len(old_before["local_dependencies"]),flush=True)
    return old_rows,mp,old_before,olean_hash,parent_prior,parent_inputs

def replay_parent(root,out):
    import tempfile
    import qi_v625_r1_sandbox as r
    import qi_v625_r1_independent as prev
    from scripts import ci_verified_lean_project_cache_v1 as c
    art=c.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    w=art["workflow_run"]
    need(art["id"]==PARENT_ARCHIVE["artifact_id"] and art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"PARENT_SCOPE")
    run=c.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    need(run["head_sha"]==PARENT_ARCHIVE["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v625-r1-independent.yml","PARENT_RUN")
    gc=c.api("git/commits/"+PARENT_ARCHIVE["head"])
    need(gc["sha"]==PARENT_ARCHIVE["head"] and gc["tree"]["sha"]==PARENT_ARCHIVE["tree"] and [p["sha"] for p in gc["parents"]]==[prev.SANDBOX_HEAD],"PARENT_TREE")
    jobs=c.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    steps={v["name"]:v["conclusion"] for v in job["steps"]}
    need(all(steps[k]=="success" for k in ("Verify fixed input blobs and syntax of harness","Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures")),"PARENT_STEPS")
    archive=out/"v625-independent-retained.zip"
    c.download_zip(PARENT_ARCHIVE,archive)
    need(archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v625-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        p=read("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_ARCHIVE["head"],"PARENT_RESEARCH_HEAD")
        need(p["status"]=="QI_V625_R1_INDEPENDENT_LEAN_GREEN" and p["canonical_head"]==r.BASE and p["canonical_tree"]==r.TREE and p["validation_head"]==PARENT_ARCHIVE["head"] and p["source_blob"]==PARENT_BLOB and p["source_sha256"]==PARENT_SOURCE_SHA and p["source_line_count"]==211 and p["olean_sha256"]==PARENT_STANDALONE,"PARENT_RECEIPT")
        need(p["fresh_independent_direct"] is True and p["direct_audit_count"]==19 and p["replayed_actual_mcp_audit_count"]==10 and p["fresh_mcp_calls"]==0 and p["parent_audit_count"]==23 and p["parent_dependency_matches"]==969 and p["local_dependency_count"]==970 and p["input_stable"] is True and p["olean_bytes_equal"] is True and p["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDIT_SCOPE")
        need(p["parent_nested_failure_replayed"] is True and p["parent_archive_bytes_verified"] is True,"PARENT_FAILURE_SCOPE")
        need(p["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and p["merge_authority"] is False and p["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_SCOPE_LIMIT")
        raw=(root/"formal"/(PARENT.replace(".","/")+".lean")).read_bytes()
        need(blob(raw)==PARENT_BLOB and hashlib.sha256(raw).hexdigest()==PARENT_SOURCE_SHA,"PARENT_SOURCE")
        text=raw.decode()
        decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V625\w+)",text)]
        need(read("inventory.json")==decls and len(decls)==19,"PARENT_INVENTORY")
        names=[v["name"] for v in decls]
        direct_rows,issues=r.audit(z.read("validation/direct.log").decode(),r.NS,names)
        need(not issues and direct_rows==p["axioms"] and not re.search(prev.SEVERITY,z.read("validation/direct.log").decode()),"PARENT_DIRECT")
        need(hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()==PARENT_STANDALONE,"PARENT_OLEAN")
        inputs=read("inputs-before.json")
        need(inputs==read("inputs-after.json") and inputs["source_sha256"]==inputs["candidate_sha256"]==PARENT_SOURCE_SHA and inputs["extra_import_oleans"]==INHERITED_OLEANS and len(inputs["local_dependencies"])==970,"PARENT_INPUTS")
        member="validation/sandbox-retained.zip"
        dest=tmp/"sandbox-retained.zip"
        need(z.getinfo(member).file_size==prev.SANDBOX["artifact_size"],"NESTED_SANDBOX_SIZE")
        with z.open(member) as f,dest.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(dest)==prev.SANDBOX["artifact_digest"] and p["sandbox_artifact_sha256"]==prev.SANDBOX["artifact_digest"],"NESTED_SANDBOX_DIGEST")
        rows,mp,sb_inputs,olean_hash,ancestor,ancestor_inputs=replay_v625_sandbox(root,tmp,decls)
        need(rows==direct_rows and mp==p["mcp_axioms"] and sb_inputs==inputs and olean_hash==PARENT_STANDALONE,"PARENT_SANDBOX_REPLAY")
        for name in ("sandbox-replay.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json"):
            need(json.loads((tmp/name).read_text())==read(name),"PARENT_REPLAY_FILE:"+name)
        need(p["parent_independent_evidence"]==r.PARENT_ARCHIVE and p["parent_failure_lineage"]==ancestor["parent_failure_lineage"] and p["v623_independent_failure"]==ancestor["v623_independent_failure"] and p["v623_r1_failure"]==ancestor["v623_r1_failure"] and p["v622_r1_failure"]==ancestor["v622_r1_failure"] and p["v621_r1_failure"]==ancestor["v621_r1_failure"],"PARENT_ANCESTORS")
    save(out/"parent-independent-replay.json",p)
    save(out/"parent-inputs.json",inputs)
    save(out/"parent-independent-job.json",jobs)
    print("QI_V626_PARENT_INDEPENDENT_REPLAY",sha(archive),len(p["axioms"]),len(p["mcp_axioms"]),flush=True)
    return p,inputs

def prepare_dependencies(root,out):
    parent_src=root/"formal"/(PARENT.replace(".","/")+".lean")
    parent_olean=root/".lake/build/lib/lean"/(PARENT.replace(".","/")+".olean")
    need(parent_src.is_file(),"PARENT_SOURCE_MISSING")
    need(blob(parent_src.read_bytes())==PARENT_BLOB,"PARENT_SOURCE_BLOB")
    need(sha(parent_src)==PARENT_SOURCE_SHA,"PARENT_SOURCE_SHA256")
    save(out/"parent-initial-availability.json",{"source_blob":blob(parent_src.read_bytes()),"source_sha256":sha(parent_src),"olean_present":parent_olean.is_file()})
    manifest=json.loads((root/"lake-manifest.json").read_text())
    packages={}
    for p in manifest["packages"]:
        d=root/".lake/packages"/p["name"]
        need(p["type"]=="git" and d.is_dir() and cmd(d,"git","rev-parse","HEAD")==p["rev"],"PACKAGE_PIN:"+p["name"])
        subprocess.run(["git","diff","--exit-code","HEAD","--"],cwd=d,check=True)
        packages[p["name"]]=p["rev"]
    need(packages["mathlib"]==MATHLIB,"MATHLIB_PIN")
    pi_source=root/".lake/packages/mathlib/Mathlib/CategoryTheory/Pi/Basic.lean"
    need(pi_source.is_file() and blob(pi_source.read_bytes())=="e606d46769205b9cfeb169b1190254cb0c9ce35f","MATHLIB_PI_SOURCE")
    limit_source=root/".lake/packages/mathlib/Mathlib/CategoryTheory/Limits/IsLimit.lean"
    need(limit_source.is_file() and blob(limit_source.read_bytes())=="ecba5f106ee43b3b42cf86e34de73fb29bb985d5","MATHLIB_ISLIMIT_SOURCE")
    bicategory_source=root/".lake/packages/mathlib/Mathlib/CategoryTheory/Bicategory/Basic.lean"
    need(bicategory_source.is_file() and blob(bicategory_source.read_bytes())=="36e4d61b327be45978e68bc3a74482f38807d5e5","MATHLIB_BICATEGORY_SOURCE")
    data=subprocess.check_output(["git","ls-tree","-r","-z",BASE,"--","formal"],cwd=root)
    sources={}
    for row in data.split(b"\0"):
        if not row: continue
        meta,p=row.split(b"\t",1)
        mode,kind,oid=meta.decode().split();p=p.decode()
        if not p.endswith(".lean"): continue
        need(mode=="100644" and kind=="blob" and p not in sources,"SOURCE_TREE_ENTRY:"+p)
        sources[p]=oid
    helper=out/"ParseImports.lean"
    helper.write_text(PARSER)
    roots=[PARENT]+EXTRA_IMPORTS
    proc=subprocess.run(["lake","env","lean","--run",str(helper),str(root/"formal"),*roots],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=180)
    (out/"dependency-parser.log").write_text(proc.stdout)
    need(proc.returncode==0,"LEAN_IMPORT_PARSER")
    graph={};external=set()
    valid=re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*")
    for l in proc.stdout.splitlines():
        f=l.split("\t")
        need(len(f)>=2 and f[0] in ("P","X") and all(valid.fullmatch(n) for n in f[1:]),"PARSER_RECORD:"+l)
        m=f[1]
        need(m not in graph and m not in external,"DUPLICATE_MODULE:"+m)
        if f[0]=="P": graph[m]=f[2:]
        else:
            need(len(f)==2,"EXTERNAL_RECORD");external.add(m)
    need(set(roots)<=set(graph)|external and all(d in graph or d in external for ds in graph.values() for d in ds),"CLOSURE_INCOMPLETE")
    def source(m): return "formal/"+m.replace(".","/")+".lean"
    paths={}
    for m in graph:
        p=source(m)
        need(p in sources and blob((root/p).read_bytes())==sources[p],"SOURCE_IDENTITY:"+m)
        paths[m]=(root/p,root/".lake/build/lib/lean"/(m.replace(".","/")+".olean"))
    lean_path=cmd(root,"lake","env","printenv","LEAN_PATH")
    sysroot=Path(cmd(root,"lean","--print-prefix")).resolve()
    search=[(root/x).resolve() for x in lean_path.split(os.pathsep) if x]+[sysroot/"lib/lean"]
    permitted=[sysroot/"lib/lean"]+[(root/".lake/packages"/p).resolve() for p in packages]
    external_paths={}
    for m in sorted(external):
        rel=m.replace(".","/")+".olean"
        need(source(m) not in sources and not (root/"lean"/(m.replace(".","/")+".lean")).exists(),"UNCLASSIFIED_PROJECT_IMPORT:"+m)
        path=next((d/rel for d in search if (d/rel).is_file()),None)
        need(path is not None and any(path.resolve().is_relative_to(d) for d in permitted),"EXTERNAL_RESOLUTION:"+m)
        external_paths[m]=str(path.resolve())
    missing={m for m,(src,ole) in paths.items() if not ole.is_file()}
    good={};visiting=set()
    def available(m):
        if m in external: return True
        if m in good: return good[m]
        need(m not in visiting,"IMPORT_CYCLE:"+m);visiting.add(m)
        dep_ok=[available(d) for d in graph[m]]
        good[m]=m not in missing and all(dep_ok)
        visiting.remove(m)
        return good[m]
    for m in graph: available(m)
    reused=sorted(m for m in graph if good[m])
    affected=sorted(m for m in graph if not good[m])
    need(len(reused)+len(affected)==len(graph),"CLOSURE_PARTITION")
    before={m:sha(paths[m][1]) for m in reused}
    targets=[m for m in roots if m in graph and not good[m]]
    plan={"graph":graph,"external_paths":external_paths,"package_pins":packages,"source_blobs":{m:sources[source(m)] for m in graph},"missing":sorted(missing),"affected":affected,"reused":reused,"targets":targets,"reused_olean_hashes":before}
    save(out/"dependency-closure-plan.json",plan)
    print("QI_V626_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
    # Limit recovery to the observed small closure. No cold full-project rebuild.
    need(len(affected)<=32,"MISSING_CLOSURE_EXCEEDS_BUDGET")
    logfile=out/"targeted-parent-build.log"
    rc=0;start=time.monotonic()
    if targets:
        env=os.environ.copy();env.pop("LEAN_ABORT_ON_PANIC",None)
        with logfile.open("x") as f:
            try:
                proc=subprocess.run(["lake","-KleanArgs=-DwarningAsError=true","-KleanArgs=-DsorryAsError=true","build",*targets],cwd=root,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=900)
                rc=proc.returncode
            except subprocess.TimeoutExpired:
                rc=124
    else:
        logfile.write_text("Exact closure already present; no build.\n")
    dt=time.monotonic()-start
    log=logfile.read_text(errors="replace")
    print(log,flush=True)
    built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log)
    remaining=sorted(m for m,(_,ole) in paths.items() if not ole.is_file())
    changed=sorted(m for m in reused if not paths[m][1].is_file() or sha(paths[m][1])!=before[m])
    final_sources=all(blob(src.read_bytes())==sources[source(m)] for m,(src,ole) in paths.items())
    receipt={"exit_code":rc,"seconds":dt,"reused_count":len(reused),"observed_missing":sorted(missing),"affected":affected,"observed_built_modules":built,"unexpected_project_rebuilds":sorted(set(built)&set(reused)),"changed_reusable_oleans":changed,"remaining_missing":remaining,"source_stable":final_sources}
    save(out/"dependency-recovery.json",receipt)
    print("QI_V626_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
    need(rc==0 and not remaining and final_sources and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ",log),"TARGETED_DEPENDENCY_BUILD")
    need(not changed and not receipt["unexpected_project_rebuilds"],"REUSABLE_OLEAN_DRIFT")
    return paths,external


R1 = {"run_id":47454422808,"job_id":145464143514,"artifact_id":15903123961,"artifact_digest":"698e7faad22b3501cb2190cbe4abfe727f5aaa18a0e4089e39931059e43a3033","artifact_size":941609495,"head":"0fa8570c04659b05d8e75036945f4785a7babd85","tree":"c9943de4009baa1abf57e67afea77b3837026b75","source_blob":"b73386eda2560966fcc64a4239dc7d7e50746706","source_sha256":"db52cba76cefc2dd7a8696b9c5618a4d1c62db25d90ec8605a65441b463b7f75"}
R1_FIXES = [["  simpa only [nativeV626Horizontal_id, nativeV626Horizontal_pre] using H","  rw [nativeV626Horizontal_id f g] at H\n  simpa only [nativeV626Horizontal_pre] using H"],["  simpa only [nativeV626Horizontal_id, nativeV626Horizontal_post] using H","  rw [nativeV626Horizontal_id g h] at H\n  simpa only [nativeV626Horizontal_post] using H"],["    (selectedV625Horizontal a.index b.index c.index).map (η, θ) =","    (selectedV625Horizontal a.index b.index c.index).map\n      (X := (f, h)) (Y := (g, k)) (η, θ) ="]]
R1_BLOCKED = set(["nativeV626Assoc_pre_natural","nativeV626Assoc_post_natural","selectedV626Bicategory","selectedV626GlobalHom_eq","selectedV626SiteHom_eq","selectedV626Global_comp_project","selectedV626Global_id_project","selectedV626Global_assoc_project","selectedV626Global_horizontal_factor","selectedV626GlobalNoNOne"])
R1_BLOCKED_THMS = set(["nativeV626Assoc_pre_natural","nativeV626Assoc_post_natural","selectedV626GlobalHom_eq","selectedV626SiteHom_eq","selectedV626Global_comp_project","selectedV626Global_id_project","selectedV626Global_assoc_project","selectedV626Global_horizontal_factor","selectedV626GlobalNoNOne"])
R1_MCP_ERRORS = [["error","DIAGNOSTICS_error"],["warning","DIAGNOSTICS_warning"],["nativeV626Assoc_pre_natural","AXIOM_OUTSIDE_STANDARD"],["nativeV626Assoc_post_natural","AXIOM_OUTSIDE_STANDARD"],["selectedV626GlobalHom_eq","AXIOM_OUTSIDE_STANDARD"],["selectedV626SiteHom_eq","AXIOM_OUTSIDE_STANDARD"],["selectedV626Global_comp_project","AXIOM_OUTSIDE_STANDARD"],["selectedV626Global_id_project","AXIOM_OUTSIDE_STANDARD"],["selectedV626Global_assoc_project","AXIOM_OUTSIDE_STANDARD"],["selectedV626Global_horizontal_factor","MCP_ERROR"],["selectedV626GlobalNoNOne","AXIOM_OUTSIDE_STANDARD"]]

def replay_r1(root,out,raw,decls):
    import base64
    from scripts import ci_verified_lean_project_cache_v1 as c
    art=c.api("actions/artifacts/"+str(R1["artifact_id"]))
    run=c.api("actions/runs/"+str(R1["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==R1["artifact_id"] and art["digest"]=="sha256:"+R1["artifact_digest"] and art["size_in_bytes"]==R1["artifact_size"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==R1["run_id"] and w["head_sha"]==R1["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_SCOPE")
    need(run["head_sha"]==R1["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v626-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+R1["head"])
    need(gc["sha"]==R1["head"] and gc["tree"]["sha"]==R1["tree"] and [p["sha"] for p in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(R1["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOBS")
    job=jobs["jobs"][0]
    need(job["id"]==R1["job_id"] and job["head_sha"]==R1["head"] and job["status"]=="completed" and job["conclusion"]=="failure","R1_JOB")
    steps={v["name"]:v["conclusion"] for v in job["steps"]}
    need(steps["Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success","R1_STEPS")
    source=c.api("git/blobs/"+R1["source_blob"])
    need(source["encoding"]=="base64" and source["sha"]==R1["source_blob"],"R1_SOURCE_METADATA")
    old=base64.b64decode(source["content"])
    need(blob(old)==R1["source_blob"] and hashlib.sha256(old).hexdigest()==R1["source_sha256"] and len(old.decode().splitlines())==345,"R1_SOURCE")
    repaired=old.decode()
    for before,after in R1_FIXES:
        need(repaired.count(before)==1,"R1_REPAIR_ANCHOR")
        repaired=repaired.replace(before,after,1)
    need(repaired.encode()==raw,"EXACT_THREE_REPAIRS")
    (out/"r1-source.lean").write_bytes(old)
    archive=out/"v626-r1-failure-retained.zip"
    c.download_zip(R1,archive)
    need(archive.stat().st_size==R1["artifact_size"] and sha(archive)==R1["artifact_digest"],"R1_ARCHIVE_BYTES")
    names=[d["name"] for d in decls]
    thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        p=rd("sandbox.json"); d=rd("direct.json")
        need(z.read("research-head.txt").decode().strip()==R1["head"],"R1_RESEARCH_HEAD")
        need(p["status"]=="HOLD" and p["validation_head"]==R1["head"] and p["canonical_head"]==BASE and p["canonical_tree"]==TREE and p["source_blob"]==R1["source_blob"] and p["source_sha256"]==R1["source_sha256"] and p["source_line_count"]==345,"R1_RECEIPT")
        need(p["direct_ok"] is False and p["direct_axiom_count"]==19 and p["mcp_theorem_count"]==8 and p["input_stable"] is True and p["parent_dependency_matches"]==970 and p["local_dependency_count"]==971 and p["parent_audit_count"]==19 and p["parent_archive_bytes_verified"] is True and p["canonical_cache"]==CACHE,"R1_AUDIT_SCOPE")
        need(p["parent_independent_evidence"]==PARENT_ARCHIVE and p["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and p["independent_ci"] is False and p["merge_authority"] is False,"R1_PARENT_SCOPE")
        olddecl=rd("inventory.json")
        need([(v["kind"],v["name"]) for v in olddecl]==[(v["kind"],v["name"]) for v in decls],"R1_DECLARATION_IDENTITY")
        log=z.read("validation/direct.log").decode()
        rows,issues=audit(log,NS,names)
        need(d["passed"] is False and d["exit_code"]!=0 and d["axioms"]==rows and d["issues"]==issues and set(d["missing"])==R1_BLOCKED and set(rows)==set(names)-R1_BLOCKED,"R1_DIRECT")
        need(set(issues)=={n+":AXIOM_OUTSIDE_STANDARD" for n in R1_BLOCKED-{"selectedV626Global_horizontal_factor"}},"R1_DIRECT_ISSUES")
        need(re.findall(r"V6_26\.lean:(\d+):\d+: error:",log)==["114","125","304","303"],"R1_DIAGNOSTIC_LOCATIONS")
        need(rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==MCP,"R1_MCP_VERSION")
        for severity in ("error","warning"):
            diag=structured(rd("mcp-diagnostics-"+severity+".json"))
            need(diag.get("success") is False and diag.get("partial") is False and diag.get("timed_out") is False,"R1_FULL_DIAGNOSTICS:"+severity)
            save(out/("r1-mcp-diagnostics-"+severity+".json"),diag)
        mp={}
        for i,n in enumerate(thms):
            raw_response=rd(f"mcp-verify-{i:02d}.json")
            if n in R1_BLOCKED_THMS:
                try:
                    response=structured(raw_response)
                    normalized(response.get("axioms"))
                except Exception as ex:
                    need(str(ex)==dict(R1_MCP_ERRORS)[n],"R1_MCP_OBSTRUCTION:"+n)
                else:
                    raise RuntimeError("R1_EXPECTED_OBSTRUCTION:"+n)
            else:
                response=structured(raw_response)
                ax=normalized(response.get("axioms"))
                need(response.get("warnings")==[] and ax==rows[n],"R1_MCP:"+n)
                mp[n]=ax
        need(mp==p["mcp_axioms"] and set(mp)==set(thms)-R1_BLOCKED_THMS,"R1_MCP_SCOPE")
        need(p["mcp_errors"]==R1_MCP_ERRORS,"R1_MCP_ERRORS")
        states=rd("declaration-observations.json")
        need([v["name"] for v in states]==names and {v["name"] for v in states if v["direct"]=="blocked_or_unobserved"}==R1_BLOCKED and {v["name"] for v in states if v["mcp"]=="blocked_or_unobserved"}==R1_BLOCKED_THMS and all(not d["partial"] and not d["timed_out"] for v in states for d in v["mcp_diagnostic_coverage"].values()),"R1_WHOLE_SOURCE")
        inputs=rd("inputs-before.json")
        need(inputs==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and inputs["source_sha256"]==inputs["candidate_sha256"]==R1["source_sha256"] and inputs["extra_import_oleans"]==INHERITED_OLEANS,"R1_INPUTS")
        retained=out/"v625-independent-retained.zip"
        member="validation/v625-independent-retained.zip"
        need(z.getinfo(member).file_size==PARENT_ARCHIVE["artifact_size"],"R1_PARENT_SIZE")
        with z.open(member) as f,retained.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(retained)==PARENT_ARCHIVE["artifact_digest"],"R1_PARENT_BYTES")
        parent_receipt=rd("parent-independent-replay.json"); parent_inputs=rd("parent-inputs.json")
    original_download=c.download_zip
    def retained_download(evidence,dest):
        need(evidence==PARENT_ARCHIVE and dest==retained and dest.is_file() and sha(dest)==evidence["artifact_digest"],"R1_PARENT_DOWNLOAD")
    c.download_zip=retained_download
    try:
        prior,old_inputs=replay_parent(root,out)
    finally:
        c.download_zip=original_download
    need(prior==parent_receipt and old_inputs==parent_inputs,"R1_PARENT_REPLAY")
    retained.unlink()
    save(out/"r1-replay.json",{"evidence":R1,"source_bytes_verified":True,"archive_bytes_verified":True,"three_exact_repairs":True,"direct_axioms":rows,"mcp_axioms":mp,"blocked_declarations":sorted(R1_BLOCKED),"blocked_theorems":sorted(R1_BLOCKED_THMS),"full_diagnostics":True,"parent_archive_replayed":True})
    print("QI_V626_R1_REPLAY",len(rows),len(mp),sorted(R1_BLOCKED),flush=True)
    return prior,old_inputs,inputs,rows,mp

def main():
    p=argparse.ArgumentParser()
    for key in ("root","candidate","out","cache-log"):
        p.add_argument("--"+key,type=Path,required=True)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, call_tool, tool_map, DISABLED_DURING_PROBE, server_version
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BASE_DRIFT")
    need(cmd(root,"git","show","-s","--format=%P",BASE).split()==["142f96ec755493d46e5c238bf12b5003a3f85db9","e1e7aeba2236e079626f199fcf39dc350ed8375c"],"BASE_MERGE_PARENTS")
    need((root/"lean-toolchain").read_text().strip()==LEAN,"LEAN_PIN")
    need(cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==MATHLIB,"MATHLIB_PIN")
    need("version 4.30.0-rc2" in cmd(root,"lake","env","lean","--version"),"LEAN_BINARY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"EXACT_CANONICAL_CACHE_NOT_RESTORED")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(blob(raw)==BLOB and sha(candidate)==SOURCE_SHA and len(text.splitlines())==SOURCE_LINES,"SOURCE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",text)==[PARENT]+EXTRA_IMPORTS,"CANDIDATE_IMPORTS")
    clean=without_comments_strings(text)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",clean),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V626\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ((?:[nN]ative|[sS]elected)V626\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    prior,old_inputs,r1_inputs,r1_rows,r1_mp=replay_r1(root,out,raw,decls)
    paths,external=prepare_dependencies(root,out)
    need(PARENT in paths,"PARENT_CLOSURE")
    parent_src,parent_olean=paths[PARENT]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==19,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV625."+n+"\n" for n in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV625.",parent_names)
    parent_ok=prc==0 and not p_issues and set(p_rows)==set(parent_names) and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b",plog)
    save(out/"parent.json",{"passed":parent_ok,"source_blob":PARENT_BLOB,"source_sha256":PARENT_SOURCE_SHA,"lake_olean_sha256":sha(parent_olean),"standalone_olean_sha256":PARENT_STANDALONE,"historical_independent_artifact":PARENT_ARCHIVE,"axioms":p_rows,"issues":p_issues,"seconds":pt})
    need(parent_ok and p_rows==prior["axioms"],"PARENT_AUDIT")
    target=root/SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    extra_oleans={m:Path(json.loads((out/"dependency-closure-plan.json").read_text())["external_paths"][m]) for m in INHERITED_IMPORTS}
    def snapshot():
        return {"extra_import_oleans":{m:sha(p) for m,p in extra_oleans.items()},"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    pd=old_inputs["local_dependencies"]; cd=before["local_dependencies"]
    source_diffs=sorted(k for k in pd if k not in cd or cd[k]["source"]!=pd[k]["source"])
    olean_diffs=sorted(k for k in pd if k not in cd or cd[k]["olean"]!=pd[k]["olean"])
    added=sorted(set(cd)-set(pd))
    save(out/"parent-input-comparison.json",{"source_mismatches":source_diffs,"olean_mismatches":olean_diffs,"added_modules":added,"dependency_count":len(paths)})
    need(not source_diffs and not olean_diffs and added==[PARENT] and before["pin_sha256"]==old_inputs["pin_sha256"] and set(before["external_imports"])==set(old_inputs["external_imports"])|set(EXTRA_IMPORTS) and old_inputs["extra_import_oleans"]==INHERITED_OLEANS and all(before["extra_import_oleans"].get(k)==v for k,v in INHERITED_OLEANS.items()) and set(before["extra_import_oleans"])==set(INHERITED_IMPORTS),"PARENT_INPUT_DRIFT")
    need({k:v for k,v in before.items() if k not in ("source_sha256","candidate_sha256")}==
         {k:v for k,v in r1_inputs.items() if k not in ("source_sha256","candidate_sha256")},"R1_R2_INPUT_DRIFT")
    save(out/"r1-input-comparison.json",{"same_dependencies":True,"same_pins":True,"same_external_imports":True,"r1_source_sha256":R1["source_sha256"],"r2_source_sha256":SOURCE_SHA})
    result=out/"candidate.olean"
    rc,log,dt=direct(root,target,out/"direct.log",result)
    rows,issues=audit(log,NS,names)
    direct_ok=rc==0 and result.is_file() and set(rows)==set(names) and not issues and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b",log)
    save(out/"direct.json",{"passed":direct_ok,"exit_code":rc,"seconds":dt,"axioms":rows,"issues":issues,"missing":sorted(set(names)-set(rows)),"olean_sha256":sha(result) if result.is_file() else None})
    after=snapshot()
    save(out/"inputs-after-direct.json",after)
    stable=after==before
    # Evaluate actual Lean MCP even if direct Lean reports failure.
    # Store every returned diagnostic and every theorem response independently.
    mp={}; merrors=[]; diag={}
    start=time.monotonic()
    launch=["uvx","--from","lean-lsp-mcp=="+MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None
    try:
        actual_version=server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v626-R2","version":"1"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        tools=tool_map(client.request("tools/list"))
        need({"lean_diagnostic_messages","lean_verify"}<=set(tools),"MCP_TOOL_INVENTORY")
        for severity in ("error","warning"):
            try:
                r=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":SOURCE,"timeout_s":180,"severity":severity}})
                save(out/("mcp-diagnostics-"+severity+".json"),r)
                d=structured(r);diag[severity]=d
                need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"DIAGNOSTICS_"+severity)
            except Exception as ex:
                merrors.append([severity,str(ex)])
        for i,n in enumerate(thms):
            try:
                r=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":SOURCE,"theorem_name":NS+n,"scan_source":False}})
                save(out/f"mcp-verify-{i:02d}.json",r)
                d=structured(r)
                ax=normalized(d.get("axioms"))
                need(d.get("warnings")==[],"MCP_WARNINGS")
                mp[n]=ax
                need(n in rows and rows[n]==ax,"DIRECT_MCP_AXIOM_MISMATCH")
            except Exception as ex:
                merrors.append([n,str(ex)])
    except Exception as ex:
        merrors.append(["MCP_SESSION",str(ex)])
    finally:
        if client is not None:
            try: client.close()
            except Exception as ex: merrors.append(["MCP_CLOSE",str(ex)])
    mt=time.monotonic()-start
    final=snapshot()
    save(out/"inputs-after-mcp.json",final)
    stable=stable and final==before
    states=[dict(d,direct="standard_axioms_observed" if d["name"] in rows else "blocked_or_unobserved",mcp=("standard_axioms_observed" if d["name"] in mp else "blocked_or_unobserved") if d["kind"]=="theorem" else "not_individually_queried",mcp_diagnostic_coverage={k:{"partial":v.get("partial"),"timed_out":v.get("timed_out"),"success":v.get("success")} for k,v in diag.items()}) for d in decls]
    save(out/"declaration-observations.json",states)
    print("QI_V626_DECLARATION_OBSERVATIONS",json.dumps(states,sort_keys=True),flush=True)
    prior_axioms_preserved=all(rows.get(n)==v for n,v in r1_rows.items()) and all(mp.get(n)==v for n,v in r1_mp.items())
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms) and prior_axioms_preserved
    receipt={"status":"QI_V626_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"source_line_count":len(text.splitlines()),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"parent_dependency_matches":len(pd),"parent_archive_bytes_verified":True,"parent_failure_lineage":prior["parent_failure_lineage"],"v621_r1_failure":prior["v621_r1_failure"],"v622_r1_failure":prior["v622_r1_failure"],"v623_r1_failure":prior["v623_r1_failure"],"v623_independent_failure":prior["v623_independent_failure"],"parent_nested_failure_replayed":True,"extra_imports":EXTRA_IMPORTS,"inherited_import_oleans":before["extra_import_oleans"],"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"GLOBAL_AND_SITE_NATIVE_BICATEGORY_OF_FORMAL_FIVE_CELL_QUOTIENTS","independent_ci":False,"merge_authority":False}
    receipt.update({"v626_r1_failure":R1,"r1_archive_bytes_verified":True,"r1_source_bytes_verified":True,"r1_three_exact_repairs":True,"r1_full_source_diagnostics":True,"r1_dependency_inputs_equal":True,"r1_axioms_preserved":prior_axioms_preserved})
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
