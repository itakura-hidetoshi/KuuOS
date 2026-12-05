#!/usr/bin/env python3
"""Qi v6.23 R2: exact three type-elaboration repairs, full failed R1 replay and whole-source direct/actual MCP evaluation."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path
BASE = os.environ["QI_V623_BASE"]
TREE = "242d702111450982d999acf6656a0684cee15ade"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeFaceSupportedIncidenceDiagramV6_23.lean"
BLOB = "02f8a5e8c1afe4d220a9237f3b44316ad9b52748"
SOURCE_SHA = "54b288286601079c7acd2b98fc56f520f15c7774588b4fd139c7f2106ee88641"
NS = "KUOS.Architecture.QiC60SharedEdgeV623."
PARENT = "KUOS.Architecture.QiC60SharedEdgeNativeBicategoricalCoherenceV6_22"
PARENT_BLOB = "81dc1c01cfe2426d4225c7931acc2e537e4297a9"
PARENT_SOURCE_SHA = "4edbe31ec7327b14d01e91726e73598a361b9c6a6b48f2b4cdfd1bdc8f7635f4"
PARENT_STANDALONE = "706095bd636782f934ab6f56106181802371c87a90c266c5e780045e0bafab0a"
PARENT_ARCHIVE = {"run_id":47371599651,"job_id":145175648905,"artifact_id":15858124811,"artifact_digest":"39f562262ae7335b9a39b3df43057f0c8e3bccbea96766036d369d480bc0c414","artifact_size":932865939,"head":"dd73961593e6e007f24302b97deea2bce6114cca"}
CACHE = json.loads(os.environ["QI_V623_CACHE_EXPECTED"])
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
SOURCE_LINES = 240
DECL_COUNT = 29
THEOREM_COUNT = 14
EXTRA_IMPORTS = ["Mathlib.CategoryTheory.Pi.Basic"]
INHERITED_IMPORTS = ["Mathlib.CategoryTheory.Products.Associator","Mathlib.CategoryTheory.Pi.Basic"]
INHERITED_OLEANS = {"Mathlib.CategoryTheory.Products.Associator":"95e66f16f12f9c637ce1efc63dbe93a8141ed3665cc5e3d0ea785bb36045fcf3"}
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV623Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV623Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV623Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV623Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV623Visit (System.FilePath.mk root) roots []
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

def replay_parent(root,out):
    from scripts import ci_verified_lean_project_cache_v1 as c
    import tempfile
    import qi_v622_r2_sandbox as prev
    art=c.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    run=c.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==PARENT_ARCHIVE["artifact_id"] and art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"PARENT_SCOPE")
    need(run["head_sha"]==PARENT_ARCHIVE["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v622-r2-independent.yml","PARENT_RUN")
    gc=c.api("git/commits/"+PARENT_ARCHIVE["head"])
    need(gc["sha"]==PARENT_ARCHIVE["head"] and gc["tree"]["sha"]=="e866bac6add4c3ccd5b953fdbb4a6c07c3ff2669" and [p["sha"] for p in gc["parents"]]==["d5eeea2b2203c23509c722a21647cceeb322f1fd"],"PARENT_TREE")
    jobs=c.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    steps={v["name"]:v for v in job["steps"]}
    for n in ("Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures"):
        need(steps[n]["status"]=="completed" and steps[n]["conclusion"]=="success","PARENT_STEP:"+n)
    archive=out/"v622-independent-retained.zip"
    c.download_zip(PARENT_ARCHIVE,archive)
    need(archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    sb={"artifact_id":15857329902,"artifact_size":931408533,"artifact_digest":"c2beea6a810acfb7a2a8557391fd6e2f584383709ca6b7983245281937e65ff8"}
    def extract(z,name,dest,e):
        need(z.getinfo(name).file_size==e["artifact_size"],"NESTED_SIZE:"+name)
        with z.open(name) as src,dest.open("xb") as dst:
            for chunk in iter(lambda:src.read(1024*1024),b""):
                dst.write(chunk)
        need(sha(dest)==e["artifact_digest"],"NESTED_DIGEST:"+name)
    with zipfile.ZipFile(archive) as z, tempfile.TemporaryDirectory(prefix="parent-replay-",dir=out) as td:
        tmp=Path(td)
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("independent.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_ARCHIVE["head"],"PARENT_RESEARCH_HEAD")
        need(prior["status"]=="QI_V622_R2_INDEPENDENT_LEAN_GREEN" and prior["canonical_head"]==prev.BASE and prior["canonical_tree"]==prev.TREE and prior["validation_head"]==PARENT_ARCHIVE["head"] and prior["source_blob"]==PARENT_BLOB and prior["source_sha256"]==PARENT_SOURCE_SHA and prior["source_line_count"]==416 and prior["olean_sha256"]==PARENT_STANDALONE,"PARENT_RECEIPT")
        need(prior["fresh_independent_direct"] is True and prior["input_stable"] is True and prior["olean_bytes_equal"] is True and prior["direct_audit_count"]==37 and prior["replayed_actual_mcp_audit_count"]==14 and prior["fresh_mcp_calls"]==0 and prior["local_dependency_count"]==967 and prior["parent_audit_count"]==37 and prior["parent_dependency_matches"]==966 and prior["parent_archive_bytes_verified"] is True and prior["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDIT_SCOPE")
        need(prior["v622_r1_failure"]==prev.R1 and all(prior[k] is True for k in ("r1_archive_bytes_verified","r1_source_bytes_verified","r1_direct_preserved","r1_mcp_preserved","r1_dependency_inputs_equal","r1_exact_single_byte_repair","r1_axiom_inventory_preserved")) and prior["parent_independent_evidence"]==prev.PARENT_ARCHIVE,"PARENT_FAILURE_SCOPE")
        need(prior["sandbox_head"]=="d5eeea2b2203c23509c722a21647cceeb322f1fd" and prior["sandbox_artifact_sha256"]==sb["artifact_digest"] and prior["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_SANDBOX_IDENTITY")
        decls=read("inventory.json")
        names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
        need(len(names)==len(set(names))==37 and len(thms)==14 and set(names)==set(prior["axioms"]) and set(thms)==set(prior["mcp_axioms"]),"PARENT_INVENTORY")
        rows,issues=prev.audit(z.read("validation/direct.log").decode("utf-8"),prev.NS,names)
        need(not issues and rows==prior["axioms"] and all(normalized(v)==v for v in rows.values()),"PARENT_DIRECT")
        need(hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()==PARENT_STANDALONE,"PARENT_OLEAN")
        old_inputs=read("inputs-before.json")
        need(old_inputs==read("inputs-after.json") and len(old_inputs["local_dependencies"])==967 and old_inputs["source_sha256"]==old_inputs["candidate_sha256"]==PARENT_SOURCE_SHA and old_inputs["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_INPUTS")
        replay=read("sandbox-replay.json")
        need(replay["direct_axioms"]==rows and replay["mcp_axioms"]==prior["mcp_axioms"] and replay["v622_r1_failure"]==prev.R1 and replay["r1_archive_bytes_verified"] is True and replay["parent_archive_bytes_verified"] is True,"PARENT_REPLAY")
        sb_path=tmp/"sandbox-retained.zip"
        extract(z,"validation/sandbox-retained.zip",sb_path,sb)
        with zipfile.ZipFile(sb_path) as sz:
            need(len(sz.namelist())==len(set(sz.namelist())),"PARENT_SANDBOX_DUPLICATE")
            def sr(n):return json.loads(sz.read("validation/"+n))
            ps=sr("sandbox.json"); ds=sr("direct.json")
            need(ps["status"]=="QI_V622_R2_SANDBOX_GREEN" and ps["canonical_head"]==prev.BASE and ps["canonical_tree"]==prev.TREE and ps["validation_head"]==prior["sandbox_head"] and ps["source_sha256"]==PARENT_SOURCE_SHA and ps["source_blob"]==PARENT_BLOB and ps["direct_ok"] is True and ps["mcp_errors"]==[] and ps["mcp_axioms"]==prior["mcp_axioms"] and ps["v622_r1_failure"]==prev.R1 and ps["parent_independent_evidence"]==prev.PARENT_ARCHIVE and ps["r1_exact_single_byte_repair"] is True and ps["r1_axiom_inventory_preserved"] is True,"PARENT_SANDBOX_RECEIPT")
            need(ds["passed"] is True and ds["exit_code"]==0 and ds["axioms"]==rows and ds["issues"]==[] and ds["missing"]==[] and ds["olean_sha256"]==PARENT_STANDALONE and hashlib.sha256(sz.read("validation/candidate.olean")).hexdigest()==PARENT_STANDALONE,"PARENT_SANDBOX_DIRECT")
            replayed,errors=prev.audit(sz.read("validation/direct.log").decode("utf-8"),prev.NS,names)
            need(not errors and replayed==rows and sr("inventory.json")==decls,"PARENT_SANDBOX_AUDIT")
            need(sr("mcp-initialize.json")["result"]["serverInfo"]["version"]==MCP,"PARENT_MCP_VERSION")
            for severity in ("error","warning"):
                d=prev.structured(sr("mcp-diagnostics-"+severity+".json"))
                need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"PARENT_MCP_DIAGNOSTICS")
            mp={}
            for i,n in enumerate(thms):
                d=prev.structured(sr(f"mcp-verify-{i:02d}.json"))
                ax=prev.normalized(d.get("axioms"))
                need(d.get("warnings")==[] and ax==rows[n],"PARENT_MCP:"+n)
                mp[n]=ax
            need(mp==prior["mcp_axioms"] and old_inputs==sr("inputs-before.json")==sr("inputs-after-direct.json")==sr("inputs-after-mcp.json"),"PARENT_SANDBOX_INPUTS")
            retained=tmp/"v622-r1-failure-retained.zip"
            extract(sz,"validation/v622-r1-failure-retained.zip",retained,prev.R1)
            original_download=c.download_zip
            def r1_download(evidence,dest):
                need(evidence==prev.R1 and dest==retained and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_R1")
            c.download_zip=r1_download
            try:
                r1_inputs,r1_parent,r1_parent_inputs=prev.replay_failed(root,tmp,decls)
            finally:
                c.download_zip=original_download
            r1replay=json.loads((tmp/"r1-replay.json").read_text())
            need(r1replay==sr("r1-replay.json")==read("r1-replay.json") and r1replay["direct_axioms"]==rows and r1replay["mcp_axioms"]==mp,"PARENT_R1_REPLAY")
            raw=(tmp/"r1-source.lean").read_bytes()
            need(raw==sz.read("validation/r1-source.lean")==z.read("validation/r1-source.lean"),"PARENT_R1_SOURCE")
            token=b"(.symm (.vAssoc A I (.trans J H))))))"
            need(raw.count(token)==1 and raw.replace(token,token+b")")== (root/"formal"/(PARENT.replace(".","/")+".lean")).read_bytes(),"PARENT_R1_EXACT_REPAIR")
            keys=set(old_inputs)-{"source_sha256","candidate_sha256"}
            need(set(r1_inputs)==set(old_inputs) and all(old_inputs[k]==r1_inputs[k] for k in keys),"PARENT_R1_INPUTS")
            parent_archive=tmp/"v621-independent-retained.zip"
            def parent_download(evidence,dest):
                need(evidence==prev.PARENT_ARCHIVE and dest==parent_archive and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_V621")
            c.download_zip=parent_download
            try:
                pp,pi=prev.replay_parent(root,tmp)
            finally:
                c.download_zip=original_download
            need(pp==r1_parent==sr("parent-independent-replay.json")==read("parent-independent-replay.json") and pi==r1_parent_inputs==sr("parent-inputs.json")==read("parent-inputs.json"),"PARENT_ANCESTOR_REPLAY")
            need(prior["parent_failure_lineage"]==pp["parent_failure_lineage"] and prior["v621_r1_failure"]==pp["v621_r1_failure"],"PARENT_ANCESTOR_LINEAGE")
    save(out/"parent-independent-job.json",jobs)
    save(out/"parent-independent-replay.json",prior)
    save(out/"parent-inputs.json",old_inputs)
    save(out/"parent-failure-replay.json",{"v622_r1_failure":prev.R1,"source_bytes_verified":True,"direct_preserved":True,"mcp_preserved":True,"r1_r2_inputs_equal":True,"exact_one_byte_repair":True,"axiom_inventory_preserved":True,"v621_r1_failure":prior["v621_r1_failure"],"ancestor_failure_lineage":prior["parent_failure_lineage"]})
    print("QI_V623_PARENT_INDEPENDENT_REPLAY",sha(archive),len(prior["axioms"]),len(prior["mcp_axioms"]),flush=True)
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
    print("QI_V623_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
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
    print("QI_V623_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
    need(rc==0 and not remaining and final_sources and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ",log),"TARGETED_DEPENDENCY_BUILD")
    need(not changed and not receipt["unexpected_project_rebuilds"],"REUSABLE_OLEAN_DRIFT")
    return paths,external


R1 = {"run_id":47380456869,"job_id":145206838099,"artifact_id":15864570864,"artifact_size":933847167,"artifact_digest":"4ca33a5fde63de3aedb2afb80a8e46d1a918e9b290c97cab2c89348216f725ce","head":"04f404c6b771dfc5bbcab8a1941e0d241a2cdd2a","tree":"34ae35bbea5522e1906e282aebfe1f713526b63f","source_blob":"c0c0e3566c8c447d39f1a35362eeacbac6a0da78","source_sha256":"09f31d76c3bae1cacc96f7fe21363440183e975236944b7f5f5228029c40bcbf"}
R1_FIXES = [["  exact Subtype.ext (congrArg Subtype.val hqr)","  exact Subtype.ext (congrArg (fun x : SelectedV623Over s => x.val) hqr)"],["  naturality f := Cat.ext ((selectedV623OldReceiver_restrict (leOfHom f) a b).symm)","  naturality {s t} f := by\n    apply Cat.ext\n    change 𝟭 (SelectedV618Space a b) ⋙ selectedV623OldReceiver t a b =\n      selectedV623OldReceiver s a b ⋙ selectedV623Restrict (leOfHom f) a b\n    exact (selectedV623OldReceiver_restrict (leOfHom f) a b).symm"],["  map_comp f g := by\n    funext q\n    exact (selectedV623LocalHorizontal q.val a b c).map_comp\n      (f.1 q, f.2 q) (g.1 q, g.2 q)","  map_comp {X Y Z} f g := by\n    funext q\n    exact (selectedV623LocalHorizontal q.val a b c).map_comp\n      (X := (X.1 q, X.2 q)) (Y := (Y.1 q, Y.2 q)) (Z := (Z.1 q, Z.2 q))\n      (f.1 q, f.2 q) (g.1 q, g.2 q)"]]
R1_BLOCKED = {"selectedV623Include_injective","selectedV623OldNatural","selectedV623Horizontal","selectedV623Horizontal_restrict"}
R1_BLOCKED_THMS = {"selectedV623Include_injective","selectedV623Horizontal_restrict"}
R1_PI_OLEAN = "3ed2d06f7fe398ad6ea42a4ce615b4dc2e617203f11407e1cfe6dbe0f07fc934"

def replay_r1(root,out,raw,decls):
    import base64
    from scripts import ci_verified_lean_project_cache_v1 as c
    art=c.api("actions/artifacts/"+str(R1["artifact_id"]))
    run=c.api("actions/runs/"+str(R1["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==R1["artifact_id"] and art["digest"]=="sha256:"+R1["artifact_digest"] and art["size_in_bytes"]==R1["artifact_size"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==R1["run_id"] and w["head_sha"]==R1["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_SCOPE")
    need(run["head_sha"]==R1["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v623-r1-sandbox.yml","R1_RUN")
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
    need(blob(old)==R1["source_blob"] and hashlib.sha256(old).hexdigest()==R1["source_sha256"] and len(old.decode().splitlines())==235,"R1_SOURCE")
    repaired=old.decode()
    for before,after in R1_FIXES:
        need(repaired.count(before)==1,"R1_REPAIR_ANCHOR")
        repaired=repaired.replace(before,after,1)
    need(repaired.encode()==raw,"EXACT_THREE_REPAIRS")
    (out/"r1-source.lean").write_bytes(old)
    archive=out/"v623-r1-failure-retained.zip"
    c.download_zip(R1,archive)
    need(archive.stat().st_size==R1["artifact_size"] and sha(archive)==R1["artifact_digest"],"R1_ARCHIVE_BYTES")
    names=[d["name"] for d in decls]
    thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        p=rd("sandbox.json"); d=rd("direct.json")
        need(z.read("research-head.txt").decode().strip()==R1["head"],"R1_RESEARCH_HEAD")
        need(p["status"]=="HOLD" and p["validation_head"]==R1["head"] and p["canonical_head"]==BASE and p["canonical_tree"]==TREE and p["source_blob"]==R1["source_blob"] and p["source_sha256"]==R1["source_sha256"] and p["source_line_count"]==235,"R1_RECEIPT")
        need(p["direct_ok"] is False and p["direct_axiom_count"]==25 and p["mcp_theorem_count"]==12 and p["input_stable"] is True and p["parent_dependency_matches"]==967 and p["local_dependency_count"]==968 and p["parent_audit_count"]==37 and p["parent_archive_bytes_verified"] is True and p["canonical_cache"]==CACHE,"R1_AUDIT_SCOPE")
        need(p["parent_independent_evidence"]==PARENT_ARCHIVE and p["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and p["independent_ci"] is False and p["merge_authority"] is False,"R1_PARENT_SCOPE")
        olddecl=rd("inventory.json")
        need([(v["kind"],v["name"]) for v in olddecl]==[(v["kind"],v["name"]) for v in decls],"R1_DECLARATION_IDENTITY")
        log=z.read("validation/direct.log").decode()
        rows,issues=audit(log,NS,names)
        need(d["passed"] is False and d["exit_code"]!=0 and d["axioms"]==rows and d["issues"]==issues and set(d["missing"])==R1_BLOCKED and set(rows)==set(names)-R1_BLOCKED,"R1_DIRECT")
        need(set(issues)=={n+":AXIOM_OUTSIDE_STANDARD" for n in R1_BLOCKED},"R1_DIRECT_ISSUES")
        need(re.findall(r"V6_23\.lean:(\d+):\d+: error:",log)==["54","171","171","189"],"R1_DIAGNOSTIC_LOCATIONS")
        need(rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==MCP,"R1_MCP_VERSION")
        for severity in ("error","warning"):
            diag=structured(rd("mcp-diagnostics-"+severity+".json"))
            need(diag.get("success") is False and diag.get("partial") is False and diag.get("timed_out") is False,"R1_FULL_DIAGNOSTICS:"+severity)
        mp={}
        for i,n in enumerate(thms):
            response=structured(rd(f"mcp-verify-{i:02d}.json"))
            if n in R1_BLOCKED_THMS:
                need(any(x.split(".{")[0]=="sorryAx" for x in response.get("axioms",[])),"R1_MCP_OBSTRUCTION:"+n)
            else:
                ax=normalized(response.get("axioms"))
                need(response.get("warnings")==[] and ax==rows[n],"R1_MCP:"+n)
                mp[n]=ax
        need(mp==p["mcp_axioms"] and set(mp)==set(thms)-R1_BLOCKED_THMS,"R1_MCP_SCOPE")
        need(p["mcp_errors"]==[["error","DIAGNOSTICS_error"],["warning","DIAGNOSTICS_warning"],["selectedV623Include_injective","AXIOM_OUTSIDE_STANDARD"],["selectedV623Horizontal_restrict","AXIOM_OUTSIDE_STANDARD"]],"R1_MCP_ERRORS")
        states=rd("declaration-observations.json")
        need([v["name"] for v in states]==names and {v["name"] for v in states if v["direct"]=="blocked_or_unobserved"}==R1_BLOCKED and {v["name"] for v in states if v["mcp"]=="blocked_or_unobserved"}==R1_BLOCKED_THMS and all(not d["partial"] and not d["timed_out"] for v in states for d in v["mcp_diagnostic_coverage"].values()),"R1_WHOLE_SOURCE")
        inputs=rd("inputs-before.json")
        need(inputs==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and inputs["source_sha256"]==inputs["candidate_sha256"]==R1["source_sha256"] and inputs["extra_import_oleans"]==dict(INHERITED_OLEANS,**{"Mathlib.CategoryTheory.Pi.Basic":R1_PI_OLEAN}),"R1_INPUTS")
        retained=out/"v622-independent-retained.zip"
        member="validation/v622-independent-retained.zip"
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
    print("QI_V623_R1_REPLAY",len(rows),len(mp),sorted(R1_BLOCKED),flush=True)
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
    need(cmd(root,"git","show","-s","--format=%P",BASE).split()==["7219f02b3e6110e46d633d0a396e7e3fb06810cb","af5165fcd86ca6b91bf2d4ab294a15e5a0ea4fa9"],"BASE_MERGE_PARENTS")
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
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V623\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ((?:[nN]ative|[sS]elected)V623\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    prior,old_inputs,r1_inputs,r1_rows,r1_mp=replay_r1(root,out,raw,decls)
    paths,external=prepare_dependencies(root,out)
    need(PARENT in paths,"PARENT_CLOSURE")
    parent_src,parent_olean=paths[PARENT]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==37,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV622."+n+"\n" for n in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV622.",parent_names)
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
    keys=set(before)-{"source_sha256","candidate_sha256"}
    need(set(before)==set(r1_inputs) and all(before[k]==r1_inputs[k] for k in keys),"R1_R2_INPUT_DRIFT")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v623-R2","version":"1"}})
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
    print("QI_V623_DECLARATION_OBSERVATIONS",json.dumps(states,sort_keys=True),flush=True)
    prior_axioms_preserved=all(rows.get(n)==v for n,v in r1_rows.items()) and all(mp.get(n)==v for n,v in r1_mp.items())
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms) and prior_axioms_preserved
    receipt={"status":"QI_V623_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"source_line_count":len(text.splitlines()),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"parent_dependency_matches":len(pd),"parent_failure_lineage":prior["parent_failure_lineage"],"v622_r1_failure":prior["v622_r1_failure"],"v621_r1_failure":prior["v621_r1_failure"],"parent_r1_archive_bytes_verified":True,"parent_r1_direct_preserved":True,"parent_r1_mcp_preserved":True,"parent_r1_source_bytes_verified":True,"parent_r1_dependency_inputs_equal":True,"parent_r1_exact_single_byte_repair":True,"parent_r1_axiom_inventory_preserved":True,"parent_archive_bytes_verified":True,"extra_imports":EXTRA_IMPORTS,"inherited_import_oleans":before["extra_import_oleans"],"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"GENUINE_FACE_SUPPORTED_INCIDENCE_RESTRICTION_AND_EXACT_PRODUCT_GLUE","independent_ci":False,"merge_authority":False,"v623_r1_failure":R1,"r1_archive_bytes_verified":True,"r1_source_bytes_verified":True,"r1_three_exact_repairs":True,"r1_full_source_diagnostics":True,"r1_dependency_inputs_equal":True,"r1_axioms_preserved":prior_axioms_preserved}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
