#!/usr/bin/env python3
"""Qi v6.24 R1 draft: incidence-restricted native coherence; exact parent replay and whole-source evaluation."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path
BASE = os.environ["QI_V624_BASE"]
TREE = "2cda6db9e7a16d12222180dba578f71345a19450"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNativeIncidenceCoherenceV6_24.lean"
BLOB = "4d5beac34e88f1e92fdd3cdeaad098be592827bb"
SOURCE_SHA = "b62b37d4df9f68748d47ff0bf641b001580bde7291551ca9ae7580ddb88454f6"
NS = "KUOS.Architecture.QiC60SharedEdgeV624."
PARENT = "KUOS.Architecture.QiC60SharedEdgeFaceSupportedIncidenceDiagramV6_23"
PARENT_BLOB = "02f8a5e8c1afe4d220a9237f3b44316ad9b52748"
PARENT_SOURCE_SHA = "54b288286601079c7acd2b98fc56f520f15c7774588b4fd139c7f2106ee88641"
PARENT_STANDALONE = "c88ce97a3b7af86d70df272b2a11068a159de34c937514b501ff1c1ac6fbdb4f"
PARENT_ARCHIVE = {"run_id":47437020126,"job_id":145404682057,"artifact_id":15896203106,"artifact_digest":"562ab6b0b50452b10b5ea7991ff5b1ca8bd2e7bb8e3352cf0018d379d5b79a36","artifact_size":936474283,"head":"89745510cbc79db7241d61f94fa49b7c031a84c0","tree":"0621f7cbad106ac099e2ac3b5fd42bdaf90d9ae7"}
CACHE = json.loads(os.environ["QI_V624_CACHE_EXPECTED"])
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
SOURCE_LINES = 215
DECL_COUNT = 23
THEOREM_COUNT = 10
EXTRA_IMPORTS = []
INHERITED_IMPORTS = ["Mathlib.CategoryTheory.Products.Associator","Mathlib.CategoryTheory.Pi.Basic"]
INHERITED_OLEANS = {"Mathlib.CategoryTheory.Products.Associator":"95e66f16f12f9c637ce1efc63dbe93a8141ed3665cc5e3d0ea785bb36045fcf3","Mathlib.CategoryTheory.Pi.Basic":"3ed2d06f7fe398ad6ea42a4ce615b4dc2e617203f11407e1cfe6dbe0f07fc934"}
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV624Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV624Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV624Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV624Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV624Visit (System.FilePath.mk root) roots []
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

def replay_v623_sandbox(root,out,raw,decls):
    import qi_v623_r2_sandbox as r
    import qi_v623_r2_independent_retry as prev
    from scripts import ci_verified_lean_project_cache_v1 as c
    need,save,sha=r.need,r.save,r.sha
    SANDBOX,SANDBOX_HEAD,SANDBOX_TREE=prev.SANDBOX,prev.SANDBOX_HEAD,prev.SANDBOX_TREE
    SANDBOX_RUN,SANDBOX_JOB,FAILED,SEVERITY=prev.SANDBOX_RUN,prev.SANDBOX_JOB,prev.FAILED,prev.SEVERITY
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    art=c.api("actions/artifacts/"+str(SANDBOX["artifact_id"]))
    run=c.api("actions/runs/"+str(SANDBOX_RUN))
    w=art["workflow_run"]
    need(art["id"]==SANDBOX["artifact_id"] and art["digest"]=="sha256:"+SANDBOX["artifact_digest"] and art["size_in_bytes"]==SANDBOX["artifact_size"] and art["expired"] is False,"SANDBOX_ARTIFACT")
    need(w["id"]==SANDBOX_RUN and w["head_sha"]==SANDBOX_HEAD and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"SANDBOX_SCOPE")
    need(run["head_sha"]==SANDBOX_HEAD and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v623-r2-sandbox.yml","SANDBOX_RUN")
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
    original=c.download_zip
    retained_failure=out/"independent-failure-retained.zip"
    def use_failed(evidence,dest):
        need(evidence==FAILED and dest==retained_failure and dest.is_file() and sha(dest)==FAILED["artifact_digest"],"NESTED_INDEPENDENT_FAILURE")
    c.download_zip=use_failed
    try:
        prev.replay_independent_failure(c,out,decls)
    finally:
        c.download_zip=original
    need(archive.stat().st_size==SANDBOX["artifact_size"] and sha(archive)==SANDBOX["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE_MEMBERS")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json"); old_direct=read("direct.json"); old_parent=read("parent.json")
        need(z.read("research-head.txt").decode().strip()==SANDBOX_HEAD,"SANDBOX_RESEARCH_HEAD")
        need(prior["status"]=="QI_V623_R2_SANDBOX_GREEN" and prior["canonical_head"]==r.BASE and prior["canonical_tree"]==r.TREE and prior["validation_head"]==SANDBOX_HEAD and prior["source_blob"]==r.BLOB and prior["source_sha256"]==r.SOURCE_SHA and prior["source_line_count"]==r.SOURCE_LINES,"SANDBOX_RECEIPT")
        need(prior["direct_ok"] is True and prior["input_stable"] is True and prior["direct_axiom_count"]==r.DECL_COUNT and prior["mcp_theorem_count"]==14 and prior["parent_audit_count"]==37 and prior["local_dependency_count"]==968 and prior["mcp_errors"]==[] and prior["mcp_version_pin"]==r.MCP and prior["canonical_cache"]==r.CACHE and prior["parent_dependency_matches"]==967 and prior["independent_ci"] is False and prior["merge_authority"] is False,"SANDBOX_AUDIT_SCOPE")
        need(prior["parent_independent_evidence"]==r.PARENT_ARCHIVE and prior["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","SANDBOX_PARENT_SCOPE")
        need(prior["parent_archive_bytes_verified"] is True and prior["extra_imports"]==r.EXTRA_IMPORTS and set(prior["inherited_import_oleans"])==set(r.INHERITED_IMPORTS) and all(prior["inherited_import_oleans"].get(k)==v for k,v in r.INHERITED_OLEANS.items()),"SANDBOX_EXTRA_SCOPE")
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
        need(old_before["source_sha256"]==old_before["candidate_sha256"]==r.SOURCE_SHA and len(old_before["local_dependencies"])==968 and old_before["extra_import_oleans"]==prior["inherited_import_oleans"],"SANDBOX_INPUT_SCOPE")
        old_dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"SANDBOX_DEP_DIGEST")
        need(old_dep["exit_code"]==0 and old_dep["source_stable"] is True and old_dep["reused_count"]+len(old_dep["affected"])==968 and len(old_dep["affected"])<=32 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==old_dep["unexpected_project_rebuilds"]==[],"SANDBOX_DEP_RECOVERY")
        parent_cmp=read("parent-input-comparison.json")
        need(parent_cmp["source_mismatches"]==parent_cmp["olean_mismatches"]==[] and parent_cmp["added_modules"]==[r.PARENT] and parent_cmp["dependency_count"]==968,"SANDBOX_PARENT_INPUTS")
        # R2 retains the complete failed R1 archive; replay it and its nested parent.
        flags=("parent_r1_archive_bytes_verified","parent_r1_direct_preserved","parent_r1_mcp_preserved","parent_r1_source_bytes_verified","parent_r1_dependency_inputs_equal","parent_r1_exact_single_byte_repair","parent_r1_axiom_inventory_preserved","r1_archive_bytes_verified","r1_source_bytes_verified","r1_three_exact_repairs","r1_full_source_diagnostics","r1_dependency_inputs_equal","r1_axioms_preserved")
        need(all(prior[k] is True for k in flags) and prior["v623_r1_failure"]==r.R1,"FAILURE_SCOPE")
        member="validation/v623-r1-failure-retained.zip"
        retained=out/"v623-r1-failure-retained.zip"
        need(z.getinfo(member).file_size==r.R1["artifact_size"],"R1_ARCHIVE_SIZE")
        with z.open(member) as f,retained.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(retained)==r.R1["artifact_digest"],"R1_ARCHIVE_BYTES")
        original_download=c.download_zip
        def retained_r1_download(evidence,dest):
            need(evidence==r.R1 and dest==retained and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_R1_DOWNLOAD")
        c.download_zip=retained_r1_download
        try:
            parent_prior,parent_inputs,r1_inputs,r1_rows,r1_mp=r.replay_r1(root,out,raw,decls)
        finally:
            c.download_zip=original_download
        need(json.loads((out/"r1-replay.json").read_text())==read("r1-replay.json") and (out/"r1-source.lean").read_bytes()==z.read("validation/r1-source.lean"),"R1_REPLAY_EQUAL")
        need(all(old_rows.get(n)==v for n,v in r1_rows.items()) and all(mp.get(n)==v for n,v in r1_mp.items()),"R1_AXIOMS_PRESERVED")
        keys=set(old_before)-{"source_sha256","candidate_sha256"}
        need(set(old_before)==set(r1_inputs) and all(old_before[k]==r1_inputs[k] for k in keys),"R1_R2_INPUT_EQUAL")
        need(read("r1-input-comparison.json")=={"same_dependencies":True,"same_pins":True,"same_external_imports":True,"r1_source_sha256":r.R1["source_sha256"],"r2_source_sha256":r.SOURCE_SHA},"R1_INPUT_COMPARISON")
        need(parent_prior==read("parent-independent-replay.json") and parent_inputs==read("parent-inputs.json"),"PARENT_REPLAY_EQUAL")
        need(json.loads((out/"parent-failure-replay.json").read_text())==read("parent-failure-replay.json"),"PARENT_FAILURE_REPLAY")
        need(parent_prior["axioms"]==old_parent["axioms"] and len(parent_prior["axioms"])==37,"PARENT_AXIOM_REPLAY")
        need(prior["parent_failure_lineage"]==parent_prior["parent_failure_lineage"] and prior["v622_r1_failure"]==parent_prior["v622_r1_failure"] and prior["v621_r1_failure"]==parent_prior["v621_r1_failure"],"PARENT_FAILURE_LINEAGE")
        need(all(old_before["local_dependencies"].get(n)==v for n,v in parent_inputs["local_dependencies"].items()) and set(old_before["local_dependencies"])-set(parent_inputs["local_dependencies"])=={r.PARENT} and parent_inputs["pin_sha256"]==old_before["pin_sha256"] and set(old_before["external_imports"])==set(parent_inputs["external_imports"])|set(r.EXTRA_IMPORTS),"PARENT_DEPENDENCY_REPLAY")
        need(parent_inputs["extra_import_oleans"]==r.INHERITED_OLEANS and old_before["extra_import_oleans"]==r1_inputs["extra_import_oleans"] and old_before["extra_import_oleans"]["Mathlib.CategoryTheory.Pi.Basic"]==r.R1_PI_OLEAN and set(old_before["extra_import_oleans"])==set(r.INHERITED_IMPORTS),"EXTRA_IMPORT_HASHES")
        retained.unlink()
    save(out/"sandbox-replay.json",{"artifact":SANDBOX,"run":SANDBOX_RUN,"job":SANDBOX_JOB,"head":SANDBOX_HEAD,"source_sha256":r.SOURCE_SHA,"direct_axioms":old_rows,"mcp_axioms":mp,"stable_snapshots":3,"candidate_olean_sha256":olean_hash,"parent_independent_artifact":r.PARENT_ARCHIVE,"parent_archive_bytes_verified":True,"parent_dependency_matches":len(parent_inputs["local_dependencies"]),"parent_failure_lineage":prior["parent_failure_lineage"],"v623_r1_failure":r.R1,"v622_r1_failure":prior["v622_r1_failure"],"v621_r1_failure":prior["v621_r1_failure"],"extra_import_oleans":old_before["extra_import_oleans"],**{k:prior[k] for k in flags}})
    print("QI_V623_R2_SANDBOX_REPLAY",len(old_rows),len(mp),len(old_before["local_dependencies"]),flush=True)
    return old_rows,mp,old_before,olean_hash,parent_prior,parent_inputs

def replay_parent(root,out):
    import tempfile
    import qi_v623_r2_sandbox as r
    import qi_v623_r2_independent_retry as prev
    from scripts import ci_verified_lean_project_cache_v1 as c
    art=c.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    w=art["workflow_run"]
    need(art["id"]==PARENT_ARCHIVE["artifact_id"] and art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"PARENT_SCOPE")
    run=c.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    need(run["head_sha"]==PARENT_ARCHIVE["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v623-r2-independent-retry.yml","PARENT_RUN")
    gc=c.api("git/commits/"+PARENT_ARCHIVE["head"])
    need(gc["sha"]==PARENT_ARCHIVE["head"] and gc["tree"]["sha"]==PARENT_ARCHIVE["tree"] and [p["sha"] for p in gc["parents"]]==[prev.FAILED["head"]],"PARENT_TREE")
    jobs=c.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    steps={v["name"]:v["conclusion"] for v in job["steps"]}
    need(all(steps[k]=="success" for k in ("Verify fixed input blobs and syntax of harness","Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures")),"PARENT_STEPS")
    archive=out/"v623-independent-retained.zip"
    c.download_zip(PARENT_ARCHIVE,archive)
    need(archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z,tempfile.TemporaryDirectory(prefix="v623-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        p=read("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_ARCHIVE["head"],"PARENT_RESEARCH_HEAD")
        need(p["status"]=="QI_V623_R2_INDEPENDENT_LEAN_GREEN" and p["canonical_head"]==r.BASE and p["canonical_tree"]==r.TREE and p["validation_head"]==PARENT_ARCHIVE["head"] and p["source_blob"]==PARENT_BLOB and p["source_sha256"]==PARENT_SOURCE_SHA and p["source_line_count"]==240 and p["olean_sha256"]==PARENT_STANDALONE,"PARENT_RECEIPT")
        need(p["fresh_independent_direct"] is True and p["direct_audit_count"]==29 and p["replayed_actual_mcp_audit_count"]==14 and p["fresh_mcp_calls"]==0 and p["parent_audit_count"]==37 and p["parent_dependency_matches"]==967 and p["local_dependency_count"]==968 and p["input_stable"] is True and p["olean_bytes_equal"] is True and p["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDIT_SCOPE")
        need(p["independent_failure"]==prev.FAILED and p["independent_failure_archive_bytes_verified"] is True and p["independent_failure_nested_sandbox_verified"] is True and p["v623_r1_failure"]==r.R1 and p["sandbox_archive_retention"]=="validation/independent-failure-retained.zip!validation/sandbox-retained.zip","PARENT_FAILURE_SCOPE")
        need(p["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and p["merge_authority"] is False and p["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_SCOPE_LIMIT")
        raw=(root/"formal"/(PARENT.replace(".","/")+".lean")).read_bytes()
        need(blob(raw)==PARENT_BLOB and hashlib.sha256(raw).hexdigest()==PARENT_SOURCE_SHA,"PARENT_SOURCE")
        text=raw.decode()
        decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V623\w+)",text)]
        need(read("inventory.json")==decls and len(decls)==29,"PARENT_INVENTORY")
        names=[v["name"] for v in decls]
        direct_rows,issues=r.audit(z.read("validation/direct.log").decode(),r.NS,names)
        need(not issues and direct_rows==p["axioms"] and not re.search(prev.SEVERITY,z.read("validation/direct.log").decode()),"PARENT_DIRECT")
        need(hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()==PARENT_STANDALONE,"PARENT_OLEAN")
        inputs=read("inputs-before.json")
        need(inputs==read("inputs-after.json") and inputs["source_sha256"]==inputs["candidate_sha256"]==PARENT_SOURCE_SHA and inputs["extra_import_oleans"]==INHERITED_OLEANS and len(inputs["local_dependencies"])==968,"PARENT_INPUTS")
        member="validation/independent-failure-retained.zip"
        dest=tmp/"independent-failure-retained.zip"
        need(z.getinfo(member).file_size==prev.FAILED["artifact_size"],"NESTED_FAILURE_SIZE")
        with z.open(member) as f,dest.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(dest)==prev.FAILED["artifact_digest"],"NESTED_FAILURE_DIGEST")
        rows,mp,sb_inputs,olean_hash,ancestor,ancestor_inputs=replay_v623_sandbox(root,tmp,raw,decls)
        need(rows==direct_rows and mp==p["mcp_axioms"] and sb_inputs==inputs and olean_hash==PARENT_STANDALONE,"PARENT_SANDBOX_REPLAY")
        for name in ("sandbox-replay.json","independent-failure-replay.json","r1-replay.json","parent-independent-replay.json","parent-inputs.json","parent-failure-replay.json"):
            need(json.loads((tmp/name).read_text())==read(name),"PARENT_REPLAY_FILE:"+name)
        need(p["parent_independent_evidence"]==r.PARENT_ARCHIVE and p["parent_failure_lineage"]==ancestor["parent_failure_lineage"] and p["v622_r1_failure"]==ancestor["v622_r1_failure"] and p["v621_r1_failure"]==ancestor["v621_r1_failure"],"PARENT_ANCESTORS")
    save(out/"parent-independent-replay.json",p)
    save(out/"parent-inputs.json",inputs)
    save(out/"parent-independent-job.json",jobs)
    print("QI_V624_PARENT_INDEPENDENT_REPLAY",sha(archive),len(p["axioms"]),len(p["mcp_axioms"]),flush=True)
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
    print("QI_V624_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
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
    print("QI_V624_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
    need(rc==0 and not remaining and final_sources and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ",log),"TARGETED_DEPENDENCY_BUILD")
    need(not changed and not receipt["unexpected_project_rebuilds"],"REUSABLE_OLEAN_DRIFT")
    return paths,external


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
    need(cmd(root,"git","show","-s","--format=%P",BASE).split()==["755c7eab446fde2ec46ea5d03732855e50196425","1a33d075bc87493dd0690d29126feda8e57e5800"],"BASE_MERGE_PARENTS")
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
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V624\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ((?:[nN]ative|[sS]elected)V624\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    prior,old_inputs=replay_parent(root,out)
    paths,external=prepare_dependencies(root,out)
    need(PARENT in paths,"PARENT_CLOSURE")
    parent_src,parent_olean=paths[PARENT]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==29,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV623."+n+"\n" for n in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV623.",parent_names)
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v624-R1","version":"1"}})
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
    print("QI_V624_DECLARATION_OBSERVATIONS",json.dumps(states,sort_keys=True),flush=True)
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms)
    receipt={"status":"QI_V624_R1_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"source_line_count":len(text.splitlines()),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"parent_dependency_matches":len(pd),"parent_archive_bytes_verified":True,"parent_failure_lineage":prior["parent_failure_lineage"],"v621_r1_failure":prior["v621_r1_failure"],"v622_r1_failure":prior["v622_r1_failure"],"v623_r1_failure":prior["v623_r1_failure"],"v623_independent_failure":prior["independent_failure"],"parent_nested_failure_replayed":True,"extra_imports":EXTRA_IMPORTS,"inherited_import_oleans":before["extra_import_oleans"],"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"NATIVE_INCIDENCE_RESTRICTED_BICATEGORICAL_COHERENCE","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
