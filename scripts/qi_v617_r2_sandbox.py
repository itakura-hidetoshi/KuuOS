#!/usr/bin/env python3
"""Qi v6.17 R2: remove two unused simp arguments; replay exact R1 failure."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path
BASE = "f779af24fbf8bd96614a5add1cc1fe4be797409d"
TREE = "d329b625a459df45b5639d94f84dd23307da7004"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeTypedWhiskeringV6_17.lean"
BLOB = "bc71b4f8c03cea9d7ae973d3162c04a9f8f91cd7"
SOURCE_SHA = "4b13dda3f3600079b5ff8c00c363a5bccb2786a79bce3d7e61d263bc598b1878"
NS = "KUOS.Architecture.QiC60SharedEdgeV617."
PARENT = "KUOS.Architecture.QiC60SharedEdgeStrictJointDescentV6_16"
PARENT_BLOB = "b4ab93d37acff7c04a2148debe8a7348323c7fb3"
PARENT_SOURCE_SHA = "681cd08afacf14241415c250a5582f6923e9802f9b30c03c38bae100098196fd"
PARENT_STANDALONE = "4f18b18eadf9d051b3d923a4a1ee22d0f861d8fe26c12db5b6d7bf279b36a792"
PARENT_ARCHIVE = {"run_id":47295361060,"job_id":144913464963,"artifact_id":15821864730,"artifact_digest":"684253446773cb755de83f2ee72b0d0e652b9dc2e0338d3cfb89ba66a65c1d0f","artifact_size":455382695,"head":"98339cbf5dca5051b0425a629bada604164b9fb0"}
CACHE = json.loads(os.environ["QI_V617_CACHE_EXPECTED"])
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
SOURCE_LINES = 296
DECL_COUNT = 32
THEOREM_COUNT = 15
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV617Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV617Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV617Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV617Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV617Visit (System.FilePath.mk root) roots []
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

R1_HEAD="d7504b6df274e130620f62b258d143b8e2e842e9"
R1_TREE="e3cf3a70b498909156b09de698c1574ae5b5033f"
R1_BLOB="01ecfdac927e63d48ca2066da0c345d3dd6e524c"
R1_SHA="71d382e7cbf86c2409259d13f4499b5a08fda1f22aeea525221460feab4693be"
R1_FAILURE={"artifact_id":15823983106,"artifact_digest":"830567ff89974ce00be7b389b6d43879754ab78068345f567bb00c48d9c53366","artifact_size":456223989}

def replay_r1(root,out,decls,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(R1_FAILURE["artifact_id"]))
    run=cache.api("actions/runs/47299623342")
    w=art["workflow_run"]
    need(art["id"]==R1_FAILURE["artifact_id"] and art["size_in_bytes"]==R1_FAILURE["artifact_size"] and art["digest"]=="sha256:"+R1_FAILURE["artifact_digest"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==47299623342 and w["head_sha"]==R1_HEAD and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"R1_SCOPE")
    need(run["head_sha"]==R1_HEAD and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v617-r1-sandbox.yml","R1_RUN")
    c=cache.api("git/commits/"+R1_HEAD)
    need(c["sha"]==R1_HEAD and c["tree"]["sha"]==R1_TREE and [p["sha"] for p in c["parents"]]==[BASE],"R1_TREE")
    jobs=cache.api("actions/runs/47299623342/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    j=jobs["jobs"][0]
    need(j["id"]==144927609528 and j["head_sha"]==R1_HEAD and j["status"]=="completed" and j["conclusion"]=="failure","R1_JOB")
    st={x["name"]:x for x in j["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures"):
        need(st[name]["status"]=="completed" and st[name]["conclusion"]=="success","R1_STEP:"+name)
    name="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
    need(st[name]["status"]=="completed" and st[name]["conclusion"]=="failure","R1_EVALUATION")
    archive=out/"v617-r1-failure-retained.zip"
    cache.download_zip(R1_FAILURE,archive)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE")
        need(z.read("research-head.txt").decode().strip()==R1_HEAD,"R1_RESEARCH_HEAD")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json")
        need(prior["status"]=="HOLD" and prior["canonical_head"]==BASE and prior["canonical_tree"]==TREE and prior["validation_head"]==R1_HEAD and prior["source_blob"]==R1_BLOB and prior["source_sha256"]==R1_SHA and prior["source_line_count"]==296,"R1_RECEIPT")
        need(prior["direct_ok"] is False and prior["input_stable"] is True and prior["direct_axiom_count"]==32 and prior["mcp_theorem_count"]==15 and prior["mcp_errors"]==[] and prior["local_dependency_count"]==962 and prior["parent_audit_count"]==24 and prior["parent_dependency_matches"]==961 and prior["canonical_cache"]==CACHE and prior["parent_independent_evidence"]==PARENT_ARCHIVE,"R1_COVERAGE")
        need(read("inventory.json")==decls,"R1_INVENTORY")
        names=[d["name"] for d in decls]
        d=read("direct.json")
        need(d["passed"] is False and d["exit_code"]!=0 and len(d["axioms"])==32 and d["missing"]==[] and d["issues"]==[],"R1_DIRECT")
        log=z.read("validation/direct.log").decode()
        pattern=r"(?m)^[^\r\n]*?\.lean:(\d+):\d+: error(?:\([^()\r\n]+\))?:"
        need(sorted(map(int,re.findall(pattern,log)))==[142,152] and log.count("This simp argument is unused:")==2 and "selectedV617LocalLeft_arrow" in log and "selectedV617LocalRight_arrow" in log,"R1_DIRECT_DIAGNOSTICS")
        rows,issues=audit(log,NS,names)
        need(rows==d["axioms"] and not issues,"R1_DIRECT_LOG_AXIOMS")
        need(read("mcp-initialize.json")["result"]["serverInfo"]["version"]==MCP,"R1_MCP_VERSION")
        for severity in ("error","warning"):
            diag=structured(read("mcp-diagnostics-"+severity+".json"))
            need(diag.get("success") is True and diag.get("partial") is False and diag.get("timed_out") is False and diag.get("failed_dependencies")==[] and diag.get("items")==[],"R1_MCP_DIAG:"+severity)
        mp={}
        for i,n in enumerate(thms):
            response=structured(read(f"mcp-verify-{i:02d}.json"))
            mp[n]=normalized(response.get("axioms"))
            need(response.get("warnings")==[] and mp[n]==rows[n],"R1_MCP:"+n)
        need(mp==prior["mcp_axioms"],"R1_MCP_RECEIPT")
        states=read("declaration-observations.json")
        need(len(states)==32 and [v["name"] for v in states]==names and all(v["direct"]=="standard_axioms_observed" for v in states) and all(v["mcp"]=="standard_axioms_observed" for v in states if v["kind"]=="theorem"),"R1_ALL_DECLARATION_STATES")
        before=read("inputs-before.json")
        need(before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and before["source_sha256"]==before["candidate_sha256"]==R1_SHA and len(before["local_dependencies"])==962,"R1_INPUTS")
        dep=read("dependency-recovery.json")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"R1_DEP_DIGEST")
        need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]==951 and len(dep["affected"])==11 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"R1_DEP_RECOVERY")
        member="validation/v616-independent-retained.zip"
        need(z.getinfo(member).file_size==PARENT_ARCHIVE["artifact_size"],"R1_PARENT_SIZE")
        with z.open(member) as f,(out/"v616-independent-retained.zip").open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(out/"v616-independent-retained.zip")==PARENT_ARCHIVE["artifact_digest"],"R1_PARENT_BYTES")
    save(out/"v617-r1-replay.json",{"artifact":R1_FAILURE,"head":R1_HEAD,"tree":R1_TREE,"direct_errors":2,"direct_standard_audits":32,"mcp_theorem_responses":15,"mcp_standard_audits":15,"dependency_count":962,"direct_axioms":rows,"mcp_axioms_observed":mp,"proof_authority":False})
    print("QI_V617_R1_FAILURE_REPLAY",R1_FAILURE["artifact_digest"],"32 direct standard audits; 15 MCP receipts; 2 lint errors",flush=True)
    return before,dep,rows,mp

def replay_parent(root,out):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    run=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==PARENT_ARCHIVE["artifact_id"] and art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"PARENT_ARTIFACT_SCOPE")
    need(run["head_sha"]==PARENT_ARCHIVE["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v616-r1-independent.yml","PARENT_RUN")
    jobs=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    st={x["name"]:x for x in job["steps"]}
    for n in ("Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures"):
        need(st[n]["status"]=="completed" and st[n]["conclusion"]=="success","PARENT_STEP:"+n)
    archive=out/"v616-independent-retained.zip"
    need(archive.is_file() and archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"NESTED_PARENT_ARCHIVE")
    def hash_member(z,n):
        h=hashlib.sha256()
        with z.open(n) as f:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                h.update(chunk)
        return h.hexdigest()
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("independent.json")
        need(prior["status"]=="QI_V616_R1_INDEPENDENT_LEAN_GREEN" and prior["validation_head"]==PARENT_ARCHIVE["head"] and prior["canonical_head"]=="f610973034b712b92a3df93a5e0f65393108079b" and prior["canonical_tree"]=="1493721897ee5a3c4e06cbae510566ed7c1353d6","PARENT_RECEIPT")
        need(prior["source_blob"]==PARENT_BLOB and prior["source_sha256"]==PARENT_SOURCE_SHA and prior["source_line_count"]==270 and prior["olean_sha256"]==PARENT_STANDALONE,"PARENT_SOURCE")
        need(prior["fresh_independent_direct"] is True and prior["input_stable"] is True and prior["olean_bytes_equal"] is True and prior["direct_audit_count"]==24 and prior["replayed_actual_mcp_audit_count"]==18 and prior["fresh_mcp_calls"]==0 and prior["local_dependency_count"]==961 and prior["parent_audit_count"]==50 and prior["parent_dependency_matches"]==960 and prior["parent_archive_bytes_verified"] is True and prior["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDITS")
        need(len(prior["axioms"])==24 and all(normalized(v)==v for v in prior["axioms"].values()) and len(prior["mcp_axioms"])==18 and all(prior["axioms"].get(n)==v for n,v in prior["mcp_axioms"].items()),"PARENT_AXIOMS")
        need(hash_member(z,"validation/candidate.olean")==PARENT_STANDALONE,"PARENT_OLEAN_BYTES")
        old_inputs=read("inputs-before.json")
        need(old_inputs==read("inputs-after.json") and len(old_inputs["local_dependencies"])==961 and old_inputs["source_sha256"]==old_inputs["candidate_sha256"]==PARENT_SOURCE_SHA,"PARENT_INPUTS")
        need(prior["sandbox_artifact_sha256"]=="849cd3fee75b6e31f8c2f04da476c132ae724722cce9b7ceffce6927580749d7" and hash_member(z,"validation/sandbox-retained.zip")==prior["sandbox_artifact_sha256"],"PARENT_SANDBOX_BYTES")
        replay=read("sandbox-replay.json")
        need(replay["direct_axioms"]==prior["axioms"] and replay["mcp_axioms"]==prior["mcp_axioms"] and replay["parent_archive_bytes_verified"] is True and replay["parent_dependency_matches"]==960,"PARENT_MCP_REPLAY")
        ancestor={"artifact_digest":"9b166fa2d5b8b7bc1523b69ac2d88d5cd09dfafce43c8e7e39cf54f1ea8d6e0e","artifact_id":15815346065,"artifact_size":453699489,"head":"178c276a47aafbdf82b6ed60a5849c5f9c5b3703","job_id":144858400156,"run_id":47278613558}
        need(prior["parent_independent_evidence"]==replay["parent_independent_artifact"]==ancestor,"PARENT_ANCESTOR_LINEAGE")
        # Bind the retained ancestor archive itself, without re-running old failures.
        nested=out/"v616-sandbox-verification.tmp"
        with z.open("validation/sandbox-retained.zip") as f,nested.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        try:
            need(sha(nested)==prior["sandbox_artifact_sha256"],"PARENT_NESTED_SANDBOX")
            with zipfile.ZipFile(nested) as n:
                need(len(n.namelist())==len(set(n.namelist())),"PARENT_NESTED_DUPLICATE")
                member="validation/v615-independent-retained.zip"
                need(n.getinfo(member).file_size==ancestor["artifact_size"] and hash_member(n,member)==ancestor["artifact_digest"],"ANCESTOR_BYTES")
        finally:
            nested.unlink()
    save(out/"parent-independent-job.json",jobs)
    save(out/"parent-independent-replay.json",prior)
    save(out/"parent-inputs.json",old_inputs)
    print("QI_V617_PARENT_INDEPENDENT_REPLAY",sha(archive),len(prior["axioms"]),flush=True)
    return prior,old_inputs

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
    roots=[PARENT]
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
    print("QI_V617_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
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
    print("QI_V617_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
    need(rc==0 and not remaining and final_sources and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ",log),"TARGETED_DEPENDENCY_BUILD")
    need(not changed,"REUSABLE_OLEAN_DRIFT")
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
    need((root/"lean-toolchain").read_text().strip()==LEAN,"LEAN_PIN")
    need(cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==MATHLIB,"MATHLIB_PIN")
    need("version 4.30.0-rc2" in cmd(root,"lake","env","lean","--version"),"LEAN_BINARY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"EXACT_CANONICAL_CACHE_NOT_RESTORED")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(blob(raw)==BLOB and sha(candidate)==SOURCE_SHA and len(text.splitlines())==SOURCE_LINES,"SOURCE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",text)==[PARENT],"CANDIDATE_IMPORTS")
    clean=without_comments_strings(text)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",clean),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ([sS]electedV617\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ([sS]electedV617\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    r1_inputs,r1_dep,r1_rows,r1_mp=replay_r1(root,out,decls,thms)
    prior,old_inputs=replay_parent(root,out)
    paths,external=prepare_dependencies(root,out)
    need(PARENT in paths,"PARENT_CLOSURE")
    parent_src,parent_olean=paths[PARENT]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==24,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV616."+n+"\n" for n in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV616.",parent_names)
    parent_ok=prc==0 and not p_issues and set(p_rows)==set(parent_names) and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b",plog)
    save(out/"parent.json",{"passed":parent_ok,"source_blob":PARENT_BLOB,"source_sha256":PARENT_SOURCE_SHA,"lake_olean_sha256":sha(parent_olean),"standalone_olean_sha256":PARENT_STANDALONE,"historical_independent_artifact":PARENT_ARCHIVE,"axioms":p_rows,"issues":p_issues,"seconds":pt})
    need(parent_ok and p_rows==prior["axioms"],"PARENT_AUDIT")
    target=root/SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    def snapshot():
        return {"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    pd=old_inputs["local_dependencies"]; cd=before["local_dependencies"]
    source_diffs=sorted(k for k in pd if k not in cd or cd[k]["source"]!=pd[k]["source"])
    olean_diffs=sorted(k for k in pd if k not in cd or cd[k]["olean"]!=pd[k]["olean"])
    added=sorted(set(cd)-set(pd))
    save(out/"parent-input-comparison.json",{"source_mismatches":source_diffs,"olean_mismatches":olean_diffs,"added_modules":added,"dependency_count":len(paths)})
    need(not source_diffs and not olean_diffs and added==[PARENT] and before["pin_sha256"]==old_inputs["pin_sha256"] and set(before["external_imports"])==set(old_inputs["external_imports"]),"PARENT_INPUT_DRIFT")
    need(before["local_dependencies"]==r1_inputs["local_dependencies"] and before["pin_sha256"]==r1_inputs["pin_sha256"] and before["external_imports"]==r1_inputs["external_imports"],"R1_INPUT_DRIFT")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v617-R2","version":"2"}})
        save(out/"mcp-initialize.json",init)
        need(init["result"]["serverInfo"]["version"]==MCP,"MCP_VERSION")
        client.notify("notifications/initialized")
        tools=tool_map(client.request("tools/list"))
        need({"lean_diagnostic_messages","lean_verify"}<=set(tools),"MCP_TOOL_INVENTORY")
        for severity in ("error","warning"):
            try:
                r=call_tool(client,"lean_diagnostic_messages",{"file_path":SOURCE,"timeout_s":180,"severity":severity})
                save(out/("mcp-diagnostics-"+severity+".json"),r)
                d=structured(r);diag[severity]=d
                need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"DIAGNOSTICS_"+severity)
            except Exception as ex:
                merrors.append([severity,str(ex)])
        for i,n in enumerate(thms):
            try:
                r=call_tool(client,"lean_verify",{"file_path":SOURCE,"theorem_name":NS+n,"scan_source":False})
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
    retained_direct=rows==r1_rows
    retained_mcp=mp==r1_mp
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms) and retained_direct and retained_mcp
    receipt={"status":"QI_V617_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"source_line_count":len(text.splitlines()),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"parent_dependency_matches":len(pd),"v617_r1_failure":R1_FAILURE,"r1_direct_preserved":retained_direct,"r1_mcp_preserved":retained_mcp,"r1_dependency_matches":len(r1_inputs["local_dependencies"]),"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"SHARED_EDGE_TYPED_FOUR_WHISKERING_AND_PE_FROM_DECLARED_CLOSURE","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
