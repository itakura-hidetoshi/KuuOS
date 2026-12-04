#!/usr/bin/env python3
"""Qi v6.15 R3B: sequential reflexivity repair; strict Kuu completion with exact R1/R2 failure replay, exact parent evidence, actual dependency closure, full direct/MCP evaluation."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE = "afb2af73219fc28f113b847d6f03395126b90180"
TREE = "b203ba06eb9d39a2f5017f3ce4701c52baa78d80"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeStrictKuuCompletionV6_15.lean"
BLOB = "93e2d9162f037ae078de7a844183753c3e3e8a4e"
SOURCE_SHA = "26996b844e3c8ab3ceede44d6ffe2856ef3c74981fd38e8b16cffa80ce95b0a2"
NS = "KUOS.Architecture.QiC60SharedEdgeV615."
PARENT = "KUOS.Architecture.QiC60SharedEdgeWitnessQuotientCompositionV6_14"
PARENT_BLOB = "b269845fe05f602a097400a3459f60ec99c7bab2"
PARENT_SOURCE_SHA = "d14cccd96824012a09cc72c4518f7f964a2c1f4d2abd5d84e81db7043a2f7c2e"
PARENT_STANDALONE = "6c5e65d469e100ea06b49bf4ef0f9ecc1783b3f96816de52ba6293252acc9a59"
PARENT_ARCHIVE = {"run_id":47228327583,"job_id":144688421824,"artifact_id":15785718324,"artifact_digest":"6a4720cec24981310836e2b38106058406070a74e20b69609be55fa0aca09fc4","artifact_size":34133103,"head":"058a15fe5389c1bbe9078db8327c2e87d60eaf6b"}
# Exact observed artifact identity is bound by the fixed workflow, not inferred.
CACHE = json.loads(os.environ["QI_V615_CACHE_EXPECTED"])
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
STRICT = "Kuu.Strict"
SINGLE = "Mathlib.CategoryTheory.SingleObj"
PRIOR_V614_R1_SHA = "8fd2c480be1d231500b6522e2b8e646f7c2f37a414c10c9900fbfef67cb445ee"
PRIOR_V613_R1_SHA = "c3f419ef0566ea4e2636991db445f32c30e7c3b2497487af526b411cabff7f94"
PRIOR_V612_R1_SHA = "5be529dc88b6646f2f51c76d18bb22febfde87f9e444bcc9e554643e02ce2e93"
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV615Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV615Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV615Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV615Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV615Visit (System.FilePath.mk root) roots []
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

def prepare_dependencies(root,out):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    # Preserve and verify the complete independent parent archive.
    import io
    parent_art=cache.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    parent_run=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    w=parent_art["workflow_run"]
    need(parent_art["id"]==PARENT_ARCHIVE["artifact_id"] and parent_art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and parent_art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and parent_art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"PARENT_ARTIFACT_SCOPE")
    need(parent_run["head_sha"]==PARENT_ARCHIVE["head"] and parent_run["status"]=="completed" and parent_run["conclusion"]=="success" and parent_run["run_attempt"]==1 and parent_run["path"].split("@",1)[0]==".github/workflows/qi-v614-r2-independent.yml","PARENT_INDEPENDENT_RUN")
    jobs=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    steps={v["name"]:v for v in job["steps"]}
    for name in ("Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","PARENT_STEP:"+name)
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v614-independent-retained.zip"
    need(archive.is_file() and archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"NESTED_PARENT_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        prior=json.loads(z.read("validation/independent.json"))
        need(prior["status"]=="QI_V614_R2_INDEPENDENT_LEAN_GREEN" and prior["validation_head"]==PARENT_ARCHIVE["head"] and prior["canonical_head"]=="2bae7caaf4a0b35cdc810389c4bcb896a98f3fd0" and prior["canonical_tree"]=="68b8915b12d98e57c3b0d46691013600238d5bc8","PARENT_RECEIPT_BINDING")
        need(prior["source_blob"]==PARENT_BLOB and prior["source_sha256"]==PARENT_SOURCE_SHA and prior["source_line_count"]==318 and prior["olean_sha256"]==PARENT_STANDALONE,"PARENT_SOURCE_RECEIPT")
        need(prior["fresh_independent_direct"] is True and prior["olean_bytes_equal"] is True and prior["input_stable"] is True and prior["direct_audit_count"]==27 and prior["replayed_actual_mcp_audit_count"]==15 and prior["fresh_mcp_calls"]==0 and prior["local_dependency_count"]==959 and prior["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDITS")
        need(hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()==PARENT_STANDALONE,"PARENT_STANDALONE_BYTES")
        need(len(prior["axioms"])==27 and all(normalized(v)==v for v in prior["axioms"].values()),"PARENT_AXIOMS")
        need(prior["v614_r1_failure_sha256"]==PRIOR_V614_R1_SHA and prior["v613_r1_failure_sha256"]==PRIOR_V613_R1_SHA and prior["v612_r1_failure_sha256"]==PRIOR_V612_R1_SHA,"PARENT_FAILURE_LINEAGE")
        sandbox=z.read("validation/sandbox-retained.zip")
        need(hashlib.sha256(sandbox).hexdigest()==prior["sandbox_artifact_sha256"]=="dc4dd382eb3ed75de6e06399c20b2b0d82ec3a5ff345d78ad830eb2d4c2cfbf5","PARENT_SANDBOX_BYTES")
        with zipfile.ZipFile(io.BytesIO(sandbox)) as sz:
            need(len(sz.namelist())==len(set(sz.namelist())),"PARENT_SANDBOX_DUPLICATE")
            fail=sz.read("validation/v614-r1-failure-retained.zip")
            need(hashlib.sha256(fail).hexdigest()==PRIOR_V614_R1_SHA,"V614_R1_FAILURE_BYTES")
            sb=json.loads(sz.read("validation/sandbox.json"))
            need(sb["status"]=="QI_V614_R2_SANDBOX_GREEN" and sb["source_blob"]==PARENT_BLOB and sb["mcp_axioms"]==prior["mcp_axioms"] and sb["r1_direct_preserved"] is True and sb["r1_mcp_preserved"] is True,"PARENT_SANDBOX_RECEIPT")
            old_inputs=json.loads(sz.read("validation/inputs-before.json"))
            need(old_inputs==json.loads(sz.read("validation/inputs-after-direct.json"))==json.loads(sz.read("validation/inputs-after-mcp.json")) and len(old_inputs["local_dependencies"])==959,"PARENT_INPUT_STABILITY")
            ancestor=sz.read("validation/v613-independent-retained.zip")
            need(hashlib.sha256(ancestor).hexdigest()==sb["parent_independent_evidence"]["artifact_digest"]=="112f84eeffc70683f976c6ed6115a82ce13d6fbae61675aa2031633ed014a5f9","V613_ARCHIVE_DIGEST")
            with zipfile.ZipFile(io.BytesIO(ancestor)) as az:
                ap=json.loads(az.read("validation/independent.json"))
                asb=az.read("validation/sandbox-retained.zip")
                need(hashlib.sha256(asb).hexdigest()==ap["sandbox_artifact_sha256"],"V613_SANDBOX_DIGEST")
                with zipfile.ZipFile(io.BytesIO(asb)) as azs:
                    need(hashlib.sha256(azs.read("validation/v613-r1-failure-retained.zip")).hexdigest()==PRIOR_V613_R1_SHA,"V613_R1_FAILURE_BYTES")
                    older=azs.read("validation/v612-independent-retained.zip")
                    older_receipt=json.loads(azs.read("validation/sandbox.json"))
                    need(hashlib.sha256(older).hexdigest()==older_receipt["parent_independent_evidence"]["artifact_digest"],"V612_ARCHIVE_DIGEST")
                    with zipfile.ZipFile(io.BytesIO(older)) as oz:
                        op=json.loads(oz.read("validation/independent.json"))
                        osb=oz.read("validation/sandbox-retained.zip")
                        need(hashlib.sha256(osb).hexdigest()==op["sandbox_artifact_sha256"],"V612_SANDBOX_DIGEST")
                        with zipfile.ZipFile(io.BytesIO(osb)) as ozs:
                            need(hashlib.sha256(ozs.read("validation/r1-failure-retained.zip")).hexdigest()==PRIOR_V612_R1_SHA,"V612_R1_FAILURE_BYTES")
    save(out/"parent-independent-replay.json",prior)
    save(out/"parent-inputs.json",old_inputs)
    print("QI_V615_PARENT_INDEPENDENT_REPLAY",sha(archive),len(prior["axioms"]),flush=True)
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
    roots=[PARENT,STRICT,SINGLE]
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
    print("QI_V615_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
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
    print("QI_V615_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
    need(rc==0 and not remaining and final_sources and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b|PANIC at ",log),"TARGETED_DEPENDENCY_BUILD")
    need(not changed,"REUSABLE_OLEAN_DRIFT")
    return paths,external

R1_HEAD = "21c9ea6b438cc61babaa99ba11e3a913a516c076"
R1_TREE = "0266bfd70e89f0b050ffc3391cd65e207da8266c"
R1_BLOB = "c89771b0ba57a4d26cf1c97e41f3f1eb43aacebc"
R1_SOURCE_SHA = "a41e545e7af245fe655f2491dad737d215ff83cb1e22873acbb000337fba584c"
R1_FAILURE = {"artifact_id":15806640187,"artifact_digest":"a94fef50709cc5f7421dc538f634b1b9aa07af4e121ed181b6f1c3ddd80075a3","artifact_size":34846040}

def replay_failure(root,out,decls,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(R1_FAILURE["artifact_id"]))
    run=cache.api("actions/runs/47259616929")
    w=art["workflow_run"]
    need(art["id"]==R1_FAILURE["artifact_id"] and art["digest"]=="sha256:"+R1_FAILURE["artifact_digest"] and art["size_in_bytes"]==R1_FAILURE["artifact_size"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==47259616929 and w["head_sha"]==R1_HEAD and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"R1_ARTIFACT_SCOPE")
    need(run["head_sha"]==R1_HEAD and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v615-r1-sandbox.yml","R1_RUN")
    c=cache.api("git/commits/"+R1_HEAD)
    need(c["sha"]==R1_HEAD and c["tree"]["sha"]==R1_TREE,"R1_TREE")
    jobs=cache.api("actions/runs/47259616929/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==144795555749 and j["head_sha"]==R1_HEAD and j["status"]=="completed" and j["conclusion"]=="failure","R1_JOB")
    st={x["name"]:x for x in j["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures"):
        need(st[name]["status"]=="completed" and st[name]["conclusion"]=="success","R1_STEP:"+name)
    name="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
    need(st[name]["status"]=="completed" and st[name]["conclusion"]=="failure","R1_EVALUATION")
    archive=out/"v615-r1-failure-retained.zip"
    need(archive.is_file() and archive.stat().st_size==R1_FAILURE["artifact_size"] and sha(archive)==R1_FAILURE["artifact_digest"],"NESTED_R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json")
        need(prior["status"]=="HOLD" and prior["canonical_head"]==BASE and prior["canonical_tree"]==TREE and prior["validation_head"]==R1_HEAD and prior["source_blob"]==R1_BLOB and prior["source_sha256"]==R1_SOURCE_SHA and prior["source_line_count"]==420,"R1_RECEIPT")
        need(prior["direct_ok"] is False and prior["input_stable"] is True and prior["direct_axiom_count"]==39 and prior["mcp_theorem_count"]==14 and prior["local_dependency_count"]==960 and prior["parent_audit_count"]==27 and prior["parent_dependency_matches"]==959 and prior["canonical_cache"]==CACHE,"R1_COVERAGE")
        old_inv=read("inventory.json")
        need([(d["kind"],d["name"]) for d in old_inv]==[(d["kind"],d["name"]) for d in decls],"R1_DECLARATION_INVENTORY")
        bad={"selectedV615Receiver_respects","selectedV615StrictReceiver","selectedV615StrictReceiver_step","selectedV615Receiver_unique","selectedV615CommonJointFunctor","selectedV615JointLocalFunctor","selectedV615CommonLocalFunctor","selectedV615CommonLocal_step","selectedV615AddReceiver","selectedV615ModThreeFunctor","selectedV615WordFunctor"}
        d=read("direct.json")
        need(d["passed"] is False and d["exit_code"]==1 and len(d["axioms"])==39 and set(d["missing"])==bad and len(d["issues"])==11 and d["olean_sha256"] is None,"R1_DIRECT")
        log=z.read("validation/direct.log").decode()
        observed=re.findall(r"(?m)^[^\r\n]*?\.lean:(\d+):\d+: error(?:\([^()\r\n]+\))?:",log)
        need(sorted(map(int,observed))==[177,182,295],"R1_DIRECT_DIAGNOSTICS")
        good_rows,issues=audit(log,NS,[d["name"] for d in decls])
        need(good_rows==d["axioms"] and len(issues)==11,"R1_DIRECT_LOG_AUDITS")
        er=structured(read("mcp-diagnostics-error.json"))
        wa=structured(read("mcp-diagnostics-warning.json"))
        need(er.get("partial") is False and er.get("timed_out") is False and er.get("failed_dependencies")==[] and er.get("success") is False and len(er.get("items",[]))==3,"R1_MCP_ERROR_COVERAGE")
        need(sorted(x["line"] for x in er["items"])==sorted(map(int,observed)),"R1_DIAGNOSTIC_LINE_MATCH")
        need(wa.get("success") is False and wa.get("partial") is False and wa.get("timed_out") is False,"R1_WARNING_STATE")
        results={}
        for i,n in enumerate(thms):
            response=structured(read(f"mcp-verify-{i:02d}.json"))
            ax=response.get("axioms")
            need(isinstance(ax,list) and all(isinstance(v,str) for v in ax),"R1_MCP_FORMAT")
            results[n]=ax
        need({n for n,ax in results.items() if "sorryAx" in ax}==bad.intersection(thms),"R1_MCP_FAILURE_OBSERVATIONS")
        need({n:normalized(ax) for n,ax in results.items() if n not in bad}==prior["mcp_axioms"],"R1_MCP_GREEN_OBSERVATIONS")
        states=read("declaration-observations.json")
        need(len(states)==50 and [v["name"] for v in states]==[v["name"] for v in decls],"R1_ALL_DECLARATION_OBSERVATIONS")
        before=read("inputs-before.json")
        need(before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and len(before["local_dependencies"])==960 and before["source_sha256"]==before["candidate_sha256"]==R1_SOURCE_SHA,"R1_INPUTS")
        dep=read("dependency-recovery.json")
        need(dep["exit_code"]==0 and dep["reused_count"]==951 and len(dep["affected"])==9 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"R1_DEPENDENCY_RECOVERY")
        need(hashlib.sha256(z.read("validation/v614-independent-retained.zip")).hexdigest()==PARENT_ARCHIVE["artifact_digest"],"R1_PARENT_ARCHIVE")
    save(out/"v615-r1-replay.json",{"artifact":R1_FAILURE,"head":R1_HEAD,"direct_errors":3,"direct_standard_audits":39,"direct_affected":sorted(bad),"mcp_theorem_responses":18,"mcp_standard_audits":14,"mcp_error_diagnostics":er,"mcp_warning_diagnostics":wa,"dependency_count":960,"mcp_axioms_observed":results,"proof_authority":False})
    print("QI_V615_R1_FAILURE_REPLAY",R1_FAILURE["artifact_digest"],"50 declarations; 18 MCP receipts; 3 error diagnostics",flush=True)
    return before,dep,d["axioms"],prior["mcp_axioms"]

R2_HEAD = "23324a11e7226ce83bf1104da1fdfc0b36a21369"
R2_TREE = "613809d42a2ac676ff1293e7a6582e047e8d3d99"
R2_BLOB = "aa5d22fab57691424c1104f9cd0fbe593a016082"
R2_SOURCE_SHA = "323d5f712780d86422698a2b825ecd4dfe53d64c892cd5f64b3466cc26e11145"
R2_FAILURE = {"artifact_id":15806283769,"artifact_digest":"fbab07451c699e1318bab3c2260ec395063c098301cd9a549df0c4b3b37bfc94","artifact_size":69699169}

R3_HEAD = "a907134ee1d7a2d984785bf54bce7072088a8013"
R3_TREE = "dcdf4f5893950fd8c2d3f73f74bffe604801cf2b"
R3_FAILURE = {"artifact_id":15808107883,"artifact_digest":"317942e6f8e541cb7d43d737110f4ad6e411d2ef06833183f18b6607438c6ca8","artifact_size":69717401}

def diagnostic_parser_regression():
    rows = [
        "X.lean:182:82: error: Used redundant tactic",
        "X.lean:298:23: error(lean.unknownIdentifier): Unknown constant",
        "X.lean:295:15: error: unsolved goals",
    ]
    pattern = r"(?m)^[^\r\n]*?\.lean:(\d+):\d+: error(?:\([^()\r\n]+\))?:"
    need(sorted(map(int,re.findall(pattern,"\n".join(rows))))==[182,295,298],"DIAGNOSTIC_PARSER_REGRESSION")
    negative = ["X.lean:1:2: warning(lean.foo): a","X.lean:1:2: error(: a","X.lean:1:2: error(lean.foo\n): a","X.lean:1:2: errors: a"]
    need(all(not re.findall(pattern,x) for x in negative),"DIAGNOSTIC_PARSER_NEGATIVE")
    need(len(re.findall(pattern,"\n".join(rows+["X.lean:4:2: error(lean.new): extra"])))==4,"DIAGNOSTIC_PARSER_EXTRA")

R3A_HEAD = "5f23ba50aa6896af105b10e7b60b645d1ff341af"
R3A_TREE = "3017cec8816dd8298e50c1d89aa7c29f436c11b3"
R3A_BLOB = "b43fd4165b8c017646e58bd426f8b1b7061edef9"
R3A_SOURCE_SHA = "8c4c14bbab90534d096afa5df7d4591fdbec77afa5af4f2dd81c09e6308adb0e"
R3A_FAILURE = {"artifact_id":15810325691,"artifact_digest":"c0b7b1af4e8167a6d2ccba4acfa04833d19ec957027222cf9e37d2467465f5ea","artifact_size":209154836}

def replay_r3a(root,out,decls,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(R3A_FAILURE["artifact_id"]))
    run=cache.api("actions/runs/47268061465")
    w=art["workflow_run"]
    need(art["id"]==R3A_FAILURE["artifact_id"] and art["digest"]=="sha256:"+R3A_FAILURE["artifact_digest"] and art["size_in_bytes"]==R3A_FAILURE["artifact_size"] and art["expired"] is False,"R3A_ARTIFACT")
    need(w["id"]==47268061465 and w["head_sha"]==R3A_HEAD and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"R3A_ARTIFACT_SCOPE")
    need(run["head_sha"]==R3A_HEAD and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v615-r3a-sandbox.yml","R3A_RUN")
    c=cache.api("git/commits/"+R3A_HEAD)
    need(c["sha"]==R3A_HEAD and c["tree"]["sha"]==R3A_TREE,"R3A_TREE")
    jobs=cache.api("actions/runs/47268061465/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R3A_JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==144823530183 and j["head_sha"]==R3A_HEAD and j["status"]=="completed" and j["conclusion"]=="failure","R3A_JOB")
    st={x["name"]:x for x in j["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures"):
        need(st[name]["status"]=="completed" and st[name]["conclusion"]=="success","R3A_STEP:"+name)
    name="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
    need(st[name]["status"]=="completed" and st[name]["conclusion"]=="failure","R3A_EVALUATION")
    archive=out/"v615-r3a-failure-retained.zip"
    cache.download_zip(R3A_FAILURE,archive)
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        need(len(names)==len(set(names)),"R3A_DUPLICATE")
        need(z.read("research-head.txt").decode().strip()==R3A_HEAD,"R3A_RESEARCH_HEAD")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json")
        need(prior["status"]=="HOLD" and prior["canonical_head"]==BASE and prior["canonical_tree"]==TREE and prior["validation_head"]==R3A_HEAD and prior["source_blob"]==R3A_BLOB and prior["source_sha256"]==R3A_SOURCE_SHA and prior["source_line_count"]==420,"R3A_RECEIPT")
        need(prior["direct_ok"] is False and prior["input_stable"] is True and prior["direct_axiom_count"]==40 and prior["mcp_theorem_count"]==14 and prior["local_dependency_count"]==960 and prior["parent_audit_count"]==27 and prior["parent_dependency_matches"]==959 and prior["canonical_cache"]==CACHE and prior["r1_direct_preserved"] is True and prior["r1_mcp_preserved"] is True and prior["r2_direct_preserved"] is False and prior["r2_mcp_preserved"] is False and prior["r3_harness_replayed"] is True,"R3A_COVERAGE")
        need([(d["kind"],d["name"]) for d in read("inventory.json")]==[(d["kind"],d["name"]) for d in decls],"R3A_DECLARATION_INVENTORY")
        bad={"selectedV615Receiver_respects","selectedV615StrictReceiver","selectedV615StrictReceiver_step","selectedV615Receiver_unique","selectedV615CommonJointFunctor","selectedV615JointLocalFunctor","selectedV615CommonLocalFunctor","selectedV615CommonLocal_step","selectedV615ModThreeFunctor","selectedV615WordFunctor"}
        d=read("direct.json")
        need(d["passed"] is False and d["exit_code"]==1 and len(d["axioms"])==40 and set(d["missing"])==bad and len(d["issues"])==10 and d["olean_sha256"] is None,"R3A_DIRECT")
        log=z.read("validation/direct.log").decode()
        observed=re.findall(r"(?m)^[^\r\n]*?\.lean:(\d+):\d+: error(?:\([^()\r\n]+\))?:",log)
        need(sorted(map(int,observed))==[181] and "R.map f ≫ R.map g = R.map f ≫ R.map g" in log,"R3A_DIRECT_DIAGNOSTICS")
        good_rows,issues=audit(log,NS,[d["name"] for d in decls])
        need(good_rows==d["axioms"] and len(issues)==10,"R3A_DIRECT_LOG_AUDITS")
        er=structured(read("mcp-diagnostics-error.json"))
        wa=structured(read("mcp-diagnostics-warning.json"))
        for diag in (er,wa):
            need(diag.get("partial") is False and diag.get("timed_out") is False and diag.get("failed_dependencies")==[] and isinstance(diag.get("items"),list),"R3A_MCP_DIAGNOSTIC_COVERAGE")
        need(er.get("success") is False and wa.get("success") is False,"R3A_MCP_DIAGNOSTIC_STATE")
        results={}
        for i,n in enumerate(thms):
            response=structured(read(f"mcp-verify-{i:02d}.json"))
            if n in bad:
                need("sorryAx" in response.get("axioms",[]),"R3A_MCP_BLOCKED:"+n)
            else:
                results[n]=normalized(response.get("axioms"))
                need(response.get("warnings")==[] and results[n]==good_rows[n],"R3A_MCP_DIRECT_MATCH:"+n)
        need(results==prior["mcp_axioms"],"R3A_MCP_RECEIPT_MATCH")
        states=read("declaration-observations.json")
        need(len(states)==50 and [v["name"] for v in states]==[v["name"] for v in decls],"R3A_ALL_DECLARATION_OBSERVATIONS")
        need(all((v["direct"]=="standard_axioms_observed")== (v["name"] in good_rows) for v in states),"R3A_DECLARATION_DIRECT_STATES")
        need(all((v["mcp"]=="standard_axioms_observed")== (v["name"] in results) for v in states if v["kind"]=="theorem"),"R3A_DECLARATION_MCP_STATES")
        before=read("inputs-before.json")
        need(before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and len(before["local_dependencies"])==960 and before["source_sha256"]==before["candidate_sha256"]==R3A_SOURCE_SHA,"R3A_INPUTS")
        dep=read("dependency-recovery.json")
        need(dep["exit_code"]==0 and dep["reused_count"]==951 and len(dep["affected"])==9 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"R3A_DEPENDENCY_RECOVERY")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"R3A_DEPENDENCY_RECEIPT_DIGEST")
        raw=z.read("validation/v615-r3-harness-failure-retained.zip")
        need(len(raw)==R3_FAILURE["artifact_size"] and hashlib.sha256(raw).hexdigest()==R3_FAILURE["artifact_digest"],"R3A_NESTED_R3_BYTES")
        with (out/"v615-r3-harness-failure-retained.zip").open("xb") as f:
            f.write(raw)
    save(out/"v615-r3a-replay.json",{"artifact":R3A_FAILURE,"head":R3A_HEAD,"tree":R3A_TREE,"direct_errors":1,"direct_standard_audits":40,"direct_affected":sorted(bad),"mcp_theorem_responses":18,"mcp_standard_audits":14,"mcp_error_diagnostics":er,"mcp_warning_diagnostics":wa,"dependency_count":960,"mcp_axioms_observed":results,"proof_authority":False})
    print("QI_V615_R3A_FAILURE_REPLAY",R3A_FAILURE["artifact_digest"],"50 declarations; 18 MCP receipts; 1 direct error",flush=True)
    return before,dep,good_rows,results

def replay_r3_harness_failure(root,out,decls):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(R3_FAILURE["artifact_id"]))
    run=cache.api("actions/runs/47264692727")
    w=art["workflow_run"]
    need(art["id"]==R3_FAILURE["artifact_id"] and art["digest"]=="sha256:"+R3_FAILURE["artifact_digest"] and art["size_in_bytes"]==R3_FAILURE["artifact_size"] and art["expired"] is False,"R3_ARTIFACT")
    need(w["id"]==47264692727 and w["head_sha"]==R3_HEAD and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"R3_ARTIFACT_SCOPE")
    need(run["head_sha"]==R3_HEAD and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v615-r3-sandbox.yml","R3_RUN")
    c=cache.api("git/commits/"+R3_HEAD)
    need(c["sha"]==R3_HEAD and c["tree"]["sha"]==R3_TREE,"R3_TREE")
    jobs=cache.api("actions/runs/47264692727/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R3_JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==144812338667 and j["head_sha"]==R3_HEAD and j["status"]=="completed" and j["conclusion"]=="failure","R3_JOB")
    st={x["name"]:x for x in j["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures"):
        need(st[name]["status"]=="completed" and st[name]["conclusion"]=="success","R3_STEP:"+name)
    name="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
    need(st[name]["status"]=="completed" and st[name]["conclusion"]=="failure","R3_EVALUATION_STEP")
    archive=out/"v615-r3-harness-failure-retained.zip"
    need(archive.is_file() and archive.stat().st_size==R3_FAILURE["artifact_size"] and sha(archive)==R3_FAILURE["artifact_digest"],"NESTED_R3_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        need(len(names)==len(set(names)),"R3_DUPLICATE")
        need(z.read("research-head.txt").decode().strip()==R3_HEAD,"R3_RESEARCH_HEAD")
        log=z.read("sandbox-execution.log").decode()
        need("RuntimeError: R2_DIRECT_DIAGNOSTICS" in log and "QI_V615_R2_FAILURE_REPLAY" not in log,"R3_HARNESS_FAILURE")
        need(not any(n in names for n in ("validation/direct.log","validation/direct.json","validation/sandbox.json","validation/mcp-initialize.json")),"R3_UNEXPECTED_LEAN_EVIDENCE")
        old_inv=json.loads(z.read("validation/inventory.json"))
        need([(x["kind"],x["name"]) for x in old_inv]==[(x["kind"],x["name"]) for x in decls],"R3_DECLARATION_INVENTORY")
        raw=z.read("validation/v615-r2-failure-retained.zip")
        need(len(raw)==R2_FAILURE["artifact_size"] and hashlib.sha256(raw).hexdigest()==R2_FAILURE["artifact_digest"],"R3_NESTED_R2_BYTES")
        with (out/"v615-r2-failure-retained.zip").open("xb") as f:
            f.write(raw)
    save(out/"v615-r3-harness-replay.json",{"artifact":R3_FAILURE,"head":R3_HEAD,"tree":R3_TREE,"obstruction":"R2_DIRECT_DIAGNOSTICS","direct_lean_executed":False,"mcp_executed":False,"nested_r2_failure":R2_FAILURE,"proof_authority":False})
    print("QI_V615_R3_HARNESS_FAILURE_REPLAY",R3_FAILURE["artifact_digest"],flush=True)

def replay_r2(root,out,decls,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(R2_FAILURE["artifact_id"]))
    run=cache.api("actions/runs/47260872873")
    w=art["workflow_run"]
    need(art["id"]==R2_FAILURE["artifact_id"] and art["digest"]=="sha256:"+R2_FAILURE["artifact_digest"] and art["size_in_bytes"]==R2_FAILURE["artifact_size"] and art["expired"] is False,"R2_ARTIFACT")
    need(w["id"]==47260872873 and w["head_sha"]==R2_HEAD and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"R2_ARTIFACT_SCOPE")
    need(run["head_sha"]==R2_HEAD and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v615-r2-sandbox.yml","R2_RUN")
    c=cache.api("git/commits/"+R2_HEAD)
    need(c["sha"]==R2_HEAD and c["tree"]["sha"]==R2_TREE,"R2_TREE")
    jobs=cache.api("actions/runs/47260872873/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R2_JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==144799709867 and j["head_sha"]==R2_HEAD and j["status"]=="completed" and j["conclusion"]=="failure","R2_JOB")
    st={x["name"]:x for x in j["steps"]}
    for name in ("Verify fixed input blobs and syntax of harness","Restore exact certified main project cache","Retain evidence including all failures"):
        need(st[name]["status"]=="completed" and st[name]["conclusion"]=="success","R2_STEP:"+name)
    name="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
    need(st[name]["status"]=="completed" and st[name]["conclusion"]=="failure","R2_EVALUATION")
    archive=out/"v615-r2-failure-retained.zip"
    need(archive.is_file() and archive.stat().st_size==R2_FAILURE["artifact_size"] and sha(archive)==R2_FAILURE["artifact_digest"],"NESTED_R2_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R2_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json")
        need(prior["status"]=="HOLD" and prior["canonical_head"]==BASE and prior["canonical_tree"]==TREE and prior["validation_head"]==R2_HEAD and prior["source_blob"]==R2_BLOB and prior["source_sha256"]==R2_SOURCE_SHA and prior["source_line_count"]==420,"R2_RECEIPT")
        need(prior["direct_ok"] is False and prior["input_stable"] is True and prior["direct_axiom_count"]==47 and prior["mcp_theorem_count"]==18 and prior["local_dependency_count"]==960 and prior["parent_audit_count"]==27 and prior["parent_dependency_matches"]==959 and prior["canonical_cache"]==CACHE and prior["r1_direct_preserved"] is True and prior["r1_mcp_preserved"] is True and prior["v615_r1_failure"]==R1_FAILURE,"R2_COVERAGE")
        need([(d["kind"],d["name"]) for d in read("inventory.json")]==[(d["kind"],d["name"]) for d in decls],"R2_DECLARATION_INVENTORY")
        bad={"selectedV615AddReceiver","selectedV615ModThreeFunctor","selectedV615WordFunctor"}
        d=read("direct.json")
        need(d["passed"] is False and d["exit_code"]==1 and len(d["axioms"])==47 and set(d["missing"])==bad and len(d["issues"])==3 and d["olean_sha256"] is None,"R2_DIRECT")
        log=z.read("validation/direct.log").decode()
        observed=re.findall(r"(?m)^[^\r\n]*?\.lean:(\d+):\d+: error(?:\([^()\r\n]+\))?:",log)
        need(sorted(map(int,observed))==[182,295,298],"R2_DIRECT_DIAGNOSTICS")
        good_rows,issues=audit(log,NS,[d["name"] for d in decls])
        need(good_rows==d["axioms"] and len(issues)==3,"R2_DIRECT_LOG_AUDITS")
        er=structured(read("mcp-diagnostics-error.json"))
        wa=structured(read("mcp-diagnostics-warning.json"))
        for diag in (er,wa):
            need(diag.get("partial") is False and diag.get("timed_out") is False and diag.get("failed_dependencies")==[] and isinstance(diag.get("items"),list),"R2_MCP_DIAGNOSTIC_COVERAGE")
        need(er.get("success") is False and wa.get("success") is False,"R2_MCP_DIAGNOSTIC_STATE")
        results={}
        for i,n in enumerate(thms):
            response=structured(read(f"mcp-verify-{i:02d}.json"))
            results[n]=normalized(response.get("axioms"))
            need(response.get("warnings")==[] and results[n]==good_rows[n],"R2_MCP_DIRECT_MATCH:"+n)
        need(results==prior["mcp_axioms"],"R2_MCP_RECEIPT_MATCH")
        states=read("declaration-observations.json")
        need(len(states)==50 and [v["name"] for v in states]==[v["name"] for v in decls],"R2_ALL_DECLARATION_OBSERVATIONS")
        need(all((v["direct"]=="standard_axioms_observed")== (v["name"] in good_rows) for v in states),"R2_DECLARATION_DIRECT_STATES")
        need(all(v["mcp"]=="standard_axioms_observed" for v in states if v["kind"]=="theorem"),"R2_DECLARATION_MCP_STATES")
        before=read("inputs-before.json")
        need(before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and len(before["local_dependencies"])==960 and before["source_sha256"]==before["candidate_sha256"]==R2_SOURCE_SHA,"R2_INPUTS")
        dep=read("dependency-recovery.json")
        need(dep["exit_code"]==0 and dep["reused_count"]==951 and len(dep["affected"])==9 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"R2_DEPENDENCY_RECOVERY")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"R2_DEPENDENCY_RECEIPT_DIGEST")
        for filename,expected in (("v615-r1-failure-retained.zip",R1_FAILURE),("v614-independent-retained.zip",PARENT_ARCHIVE)):
            raw=z.read("validation/"+filename)
            need(len(raw)==expected["artifact_size"] and hashlib.sha256(raw).hexdigest()==expected["artifact_digest"],"R2_NESTED_ARCHIVE:"+filename)
            with (out/filename).open("xb") as f:
                f.write(raw)
    save(out/"v615-r2-replay.json",{"artifact":R2_FAILURE,"head":R2_HEAD,"tree":R2_TREE,"direct_errors":3,"direct_standard_audits":47,"direct_affected":sorted(bad),"mcp_theorem_responses":18,"mcp_standard_audits":18,"mcp_error_diagnostics":er,"mcp_warning_diagnostics":wa,"dependency_count":960,"mcp_axioms_observed":results,"proof_authority":False})
    print("QI_V615_R2_FAILURE_REPLAY",R2_FAILURE["artifact_digest"],"50 declarations; 18 MCP receipts; 3 direct error diagnostics",flush=True)
    return before,dep,d["axioms"],results

def main():
    p=argparse.ArgumentParser()
    p.add_argument("--root",type=Path,required=True)
    p.add_argument("--candidate",type=Path,required=True)
    p.add_argument("--out",type=Path,required=True)
    p.add_argument("--cache-log",type=Path,required=True)
    a=p.parse_args()
    root=a.root.resolve(); candidate=a.candidate.resolve(); out=a.out.resolve()
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient, PROTOCOL_VERSION, call_tool, tool_map, DISABLED_DURING_PROBE, server_version
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"BASE_DRIFT")
    need((root/"lean-toolchain").read_text().strip()==LEAN,"LEAN_PIN")
    need(cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==MATHLIB,"MATHLIB_PIN")
    version=cmd(root,"lake","env","lean","--version")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"EXACT_CANONICAL_CACHE_NOT_RESTORED")
    raw=candidate.read_bytes(); text=raw.decode("utf-8")
    need(blob(raw)==BLOB and len(text.splitlines())==420 and sha(candidate)==SOURCE_SHA,"SOURCE_BLOB")
    need(re.findall(r"(?m)^import (\S+)\s*$",text)==[PARENT,STRICT,SINGLE],"CANDIDATE_IMPORTS")
    clean=without_comments_strings(text)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",clean),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ([sS]electedV615\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==50 and len(thms)==18,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ([sS]electedV615\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    parent_src=root/"formal"/(PARENT.replace(".","/")+".lean")
    parent_olean=root/".lake/build/lib/lean"/(PARENT.replace(".","/")+".olean")
    diagnostic_parser_regression()
    r3a_inputs,r3a_dep,r3a_direct,r3a_mcp=replay_r3a(root,out,decls,thms)
    replay_r3_harness_failure(root,out,decls)
    r2_inputs,r2_dep,r2_direct,r2_mcp=replay_r2(root,out,decls,thms)
    need(r3a_inputs['local_dependencies']==r2_inputs['local_dependencies'] and r3a_inputs['pin_sha256']==r2_inputs['pin_sha256'] and r3a_inputs['external_imports']==r2_inputs['external_imports'],'R3A_R2_INPUT_DRIFT')
    r1_inputs,r1_dep,r1_direct,r1_mcp=replay_failure(root,out,decls,thms)
    need(r2_inputs['local_dependencies']==r1_inputs['local_dependencies'] and r2_inputs['pin_sha256']==r1_inputs['pin_sha256'] and r2_inputs['external_imports']==r1_inputs['external_imports'],'R1_R2_INPUT_DRIFT')
    need(all(r2_direct.get(n)==v for n,v in r1_direct.items()) and all(r2_mcp.get(n)==v for n,v in r1_mcp.items()),'R1_R2_AXIOM_DRIFT')
    paths,external=prepare_dependencies(root,out)
    now_dep=json.loads((out/"dependency-recovery.json").read_text())
    need(now_dep["observed_missing"]==r1_dep["observed_missing"] and now_dep["affected"]==r1_dep["affected"] and now_dep["reused_count"]==951,"R1_RECOVERY_SCOPE")
    need(now_dep["observed_missing"]==r2_dep["observed_missing"] and now_dep["affected"]==r2_dep["affected"] and now_dep["reused_count"]==r2_dep["reused_count"],"R2_RECOVERY_SCOPE")
    old_inputs=json.loads((out/"parent-inputs.json").read_text())
    need(parent_olean.is_file(),"PARENT_OLEAN_MISSING_AFTER_RECOVERY")
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==27,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV614."+x+"\n" for x in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV614.",parent_names)
    parent_ok=prc==0 and not p_issues and set(p_rows)==set(parent_names) and not re.search(r"\b(?:error|warning)(?:\([^()\r\n]+\))?:|\bsorryAx\b",plog)
    save(out/"parent.json",{"passed":parent_ok,"source_blob":PARENT_BLOB,"source_sha256":PARENT_SOURCE_SHA,"lake_olean_sha256":sha(parent_olean),"standalone_olean_sha256":PARENT_STANDALONE,"historical_independent_artifact":PARENT_ARCHIVE,"axioms":p_rows,"issues":p_issues,"seconds":pt})
    need(parent_ok and p_rows==json.loads((out/"parent-independent-replay.json").read_text())["axioms"],"PARENT_AUDIT")
    target=root/SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:
        f.write(raw)
    need(PARENT in paths and STRICT in paths and SINGLE in external,"EXACT_IMPORT_CLOSURE")
    def snapshot():
        return {"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    prior_deps=old_inputs["local_dependencies"]
    current_deps=before["local_dependencies"]
    source_diffs=sorted(k for k in prior_deps if k not in current_deps or current_deps[k]["source"]!=prior_deps[k]["source"])
    olean_diffs=sorted(k for k in prior_deps if k not in current_deps or current_deps[k]["olean"]!=prior_deps[k]["olean"])
    added=sorted(set(current_deps)-set(prior_deps))
    save(out/"parent-input-comparison.json",{"source_mismatches":source_diffs,"olean_mismatches":olean_diffs,"added_modules":added,"dependency_count":len(paths)})
    need(not source_diffs and not olean_diffs and PARENT in added and before["pin_sha256"]==old_inputs["pin_sha256"] and set(old_inputs["external_imports"])<=set(before["external_imports"]),"PARENT_INPUT_DRIFT")
    need(before["local_dependencies"]==r1_inputs["local_dependencies"] and before["pin_sha256"]==r1_inputs["pin_sha256"] and before["external_imports"]==r1_inputs["external_imports"],"R1_INPUT_DRIFT")
    need(before["local_dependencies"]==r2_inputs["local_dependencies"] and before["pin_sha256"]==r2_inputs["pin_sha256"] and before["external_imports"]==r2_inputs["external_imports"],"R2_INPUT_DRIFT")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v615-R3B","version":"3b"}})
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
    retained_direct=all(rows.get(n)==v for n,v in r1_direct.items())
    retained_mcp=all(mp.get(n)==v for n,v in r1_mcp.items())
    retained_r2_direct=all(rows.get(n)==v for n,v in r2_direct.items())
    retained_r2_mcp=all(mp.get(n)==v for n,v in r2_mcp.items())
    retained_r3a_direct=all(rows.get(n)==v for n,v in r3a_direct.items())
    retained_r3a_mcp=all(mp.get(n)==v for n,v in r3a_mcp.items())
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms) and retained_direct and retained_mcp and retained_r2_direct and retained_r2_mcp and retained_r3a_direct and retained_r3a_mcp
    receipt={"status":"QI_V615_R3B_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"source_line_count":len(text.splitlines()),"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"v615_r1_failure":R1_FAILURE,"v615_r2_failure":R2_FAILURE,"v615_r3_harness_failure":R3_FAILURE,"r3_harness_replayed":True,"v615_r3a_failure":R3A_FAILURE,"r3a_dependency_matches":len(r3a_inputs["local_dependencies"]),"r3a_direct_preserved":retained_r3a_direct,"r3a_mcp_preserved":retained_r3a_mcp,"r2_dependency_matches":len(r2_inputs["local_dependencies"]),"r2_direct_preserved":retained_r2_direct,"r2_mcp_preserved":retained_r2_mcp,"r1_dependency_matches":len(r1_inputs["local_dependencies"]),"r1_direct_preserved":retained_direct,"r1_mcp_preserved":retained_mcp,"v614_r1_failure_sha256":PRIOR_V614_R1_SHA,"v613_r1_failure_sha256":PRIOR_V613_R1_SHA,"v612_r1_failure_sha256":PRIOR_V612_R1_SHA,"parent_dependency_matches":len(prior_deps),"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"SHARED_EDGE_STRICT_KUU_COMPLETION","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
