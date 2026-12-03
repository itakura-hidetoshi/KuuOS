#!/usr/bin/env python3
"""Qi v6.13 R2: repair all observed R1 elaboration failures; preserve exact evidence."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path

BASE = "22debdfe87ed6f0b29277d9761d10dec79f96533"
TREE = "7ee7cb6a3cdbb83c3c4604c10ff70cc551822c83"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeTypedHigherPastingV6_13.lean"
BLOB = "a819692cb3d6cc9567d5e5cfaa250374f87b68ec"
FAILED_V613_HEAD = "fe393e6d66634a0e4707bb1f5d6197ea3bdeb1ec"
FAILED_V613_TREE = "a6f79f1106eb81ebc7f58f1389e9fb15b097d71a"
FAILED_V613_BLOB = "15d9d6c4f3111060c18fd772b84422d9585a2868"
FAILED_V613_SOURCE_SHA = "f7e7f6cb17d57b3c6eb05f752c6101268b0d39fc6be726705b8293294393863f"
FAILED_V613 = {"artifact_id":15776072083,"artifact_digest":"c3f419ef0566ea4e2636991db445f32c30e7c3b2497487af526b411cabff7f94","artifact_size":1820049}
NS = "KUOS.Architecture.QiC60SharedEdgeV613."
PARENT = "KUOS.Architecture.QiC60SharedEdgeK5V6_12"
PARENT_BLOB = "fe1669079143c8ca2eb68f45473574bd2d2546a7"
PARENT_SOURCE_SHA = "68f63a5e80303f60c8491870d09738b20a73f0598551ed2d580985e7ef0aa4c2"
PARENT_STANDALONE = "21049c46c9f2e34403c5096ce723e2a6e4439d58de2deab0fd785f03a4bd369b"
PARENT_ARCHIVE = {"run_id":47150656468,"job_id":144410867013,"artifact_id":15749171415,"artifact_digest":"e1dd062f69626aa87ee97b93125337f287c16631aa126004bed8e05e3696ee61","artifact_size":1207391,"head":"b5937f32f007130edf9ea6e7468d4fe72934a2a3"}
CACHE = {"artifact_id":15772953187,"artifact_digest":"10ad7645b3101917327ba2a68453a976237f9493c0d29e125c3b75cf784533c8","artifact_size":940783185,"source_head":BASE,"run_id":47202696022,"run_attempt":1,"job_id":144598379960,"scope_digest":"3df0130f2f1bfed185deb03404480340f770b3363c85b6f03ab085c82914c594"}
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
K5 = "Kuu.F112.PolygonNativeF55P94DK5TypedHorizontalPeifferInterchange"
R1_HEAD = "3e56fe6a1b69eb3b627f4a6e807c0464cf079039"
R1_FAILURE = {"artifact_id":15743241466,"artifact_digest":"5be529dc88b6646f2f51c76d18bb22febfde87f9e444bcc9e554643e02ce2e93","artifact_size":1469}
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV613Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV613Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV613Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV613Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV613Visit (System.FilePath.mk root) roots []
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
    # Replay the exact independent parent archive, including the actual
    # historical sandbox archive and its retained failure evidence.
    import io
    parent_art=cache.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    parent_run=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    w=parent_art["workflow_run"]
    need(parent_art["id"]==PARENT_ARCHIVE["artifact_id"] and parent_art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and parent_art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and parent_art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"PARENT_ARTIFACT_SCOPE")
    need(parent_run["head_sha"]==PARENT_ARCHIVE["head"] and parent_run["status"]=="completed" and parent_run["conclusion"]=="success" and parent_run["run_attempt"]==1 and parent_run["path"].split("@",1)[0]==".github/workflows/qi-v612-r2-independent.yml","PARENT_INDEPENDENT_RUN")
    jobs=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    steps={v["name"]:v for v in job["steps"]}
    for name in ("Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures"):
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","PARENT_STEP:"+name)
    save(out/"parent-independent-job.json",jobs)
    archive=out/"v612-independent-retained.zip"
    cache.download_zip(PARENT_ARCHIVE,archive)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        raw=z.read("validation/independent.json")
        prior=json.loads(raw)
        need(prior["status"]=="QI_V612_R2_INDEPENDENT_LEAN_GREEN" and prior["validation_head"]==PARENT_ARCHIVE["head"] and prior["canonical_head"]=="d2b1ef0426e42efba1c039e39ad6df15b8d76773" and prior["canonical_tree"]=="853be9b217dc9658e1805cd871834b5af1b1190f","PARENT_RECEIPT_BINDING")
        need(prior["source_blob"]==PARENT_BLOB and prior["source_sha256"]==PARENT_SOURCE_SHA and prior["source_line_count"]==228 and prior["olean_sha256"]==PARENT_STANDALONE,"PARENT_SOURCE_RECEIPT")
        need(prior["fresh_independent_direct"] is True and prior["olean_bytes_equal"] is True and prior["input_stable"] is True and prior["direct_audit_count"]==22 and prior["replayed_actual_mcp_audit_count"]==14 and prior["local_dependency_count"]==957 and prior["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDITS")
        need(hashlib.sha256(z.read("validation/candidate.olean")).hexdigest()==PARENT_STANDALONE,"PARENT_STANDALONE_BYTES")
        need(len(prior["axioms"])==22 and all(normalized(v)==v for v in prior["axioms"].values()),"PARENT_AXIOMS")
        sandbox=z.read("validation/sandbox-retained.zip")
        need(hashlib.sha256(sandbox).hexdigest()==prior["sandbox_artifact_sha256"]=="390837e159fc28fa2792df28c7f6ce06df9b80f8b1f39180325adb38614deacd","PARENT_SANDBOX_BYTES")
        with zipfile.ZipFile(io.BytesIO(sandbox)) as sz:
            need(len(sz.namelist())==len(set(sz.namelist())),"PARENT_SANDBOX_DUPLICATE")
            fail=sz.read("validation/r1-failure-retained.zip")
            need(hashlib.sha256(fail).hexdigest()==prior["r1_failure_sha256"]==R1_FAILURE["artifact_digest"],"V612_R1_FAILURE_BYTES")
            sb=json.loads(sz.read("validation/sandbox.json"))
            need(sb["status"]=="QI_V612_R2_SANDBOX_GREEN" and sb["source_blob"]==PARENT_BLOB and sb["mcp_axioms"]==prior["mcp_axioms"],"PARENT_SANDBOX_RECEIPT")
    save(out/"parent-independent-replay.json",prior)
    print("QI_V613_PARENT_INDEPENDENT_REPLAY",sha(archive),len(prior["axioms"]),flush=True)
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
    roots=[PARENT,K5]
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
    need(set(roots)<=set(graph) and all(d in graph or d in external for ds in graph.values() for d in ds),"CLOSURE_INCOMPLETE")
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
    targets=[m for m in roots if not good[m]]
    plan={"graph":graph,"external_paths":external_paths,"package_pins":packages,"source_blobs":{m:sources[source(m)] for m in graph},"missing":sorted(missing),"affected":affected,"reused":reused,"targets":targets,"reused_olean_hashes":before}
    save(out/"dependency-closure-plan.json",plan)
    print("QI_V613_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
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
    print("QI_V613_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
    need(rc==0 and not remaining and final_sources and not re.search(r"\b(?:error|warning):|\bsorryAx\b|PANIC at ",log),"TARGETED_DEPENDENCY_BUILD")
    need(not changed,"REUSABLE_OLEAN_DRIFT")
    return paths,external

def replay_failure(root,out,decls,thms):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    art=cache.api("actions/artifacts/"+str(FAILED_V613["artifact_id"]))
    run=cache.api("actions/runs/47207369863")
    w=art["workflow_run"]
    need(art["id"]==FAILED_V613["artifact_id"] and art["digest"]=="sha256:"+FAILED_V613["artifact_digest"] and art["size_in_bytes"]==FAILED_V613["artifact_size"] and art["expired"] is False,"V613_R1_ARTIFACT")
    need(w["id"]==47207369863 and w["head_sha"]==FAILED_V613_HEAD and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"V613_R1_ARTIFACT_SCOPE")
    need(run["head_sha"]==FAILED_V613_HEAD and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v613-r1-sandbox.yml","V613_R1_RUN")
    c=cache.api("git/commits/"+FAILED_V613_HEAD)
    need(c["sha"]==FAILED_V613_HEAD and c["tree"]["sha"]==FAILED_V613_TREE,"V613_R1_TREE")
    jobs=cache.api("actions/runs/47207369863/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"V613_R1_JOB_INVENTORY")
    j=jobs["jobs"][0]
    need(j["id"]==144615141563 and j["head_sha"]==FAILED_V613_HEAD and j["status"]=="completed" and j["conclusion"]=="failure","V613_R1_JOB")
    st={x["name"]:x for x in j["steps"]}
    for name in ("Restore exact certified main project cache","Retain evidence including all failures"):
        need(st[name]["status"]=="completed" and st[name]["conclusion"]=="success","V613_R1_STEP:"+name)
    name="Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"
    need(st[name]["status"]=="completed" and st[name]["conclusion"]=="failure","V613_R1_EVALUATION")
    archive=out/"v613-r1-failure-retained.zip"
    cache.download_zip(FAILED_V613,archive)
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"V613_R1_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json")
        need(prior["status"]=="HOLD" and prior["canonical_head"]==BASE and prior["canonical_tree"]==TREE and prior["validation_head"]==FAILED_V613_HEAD and prior["source_blob"]==FAILED_V613_BLOB and prior["source_sha256"]==FAILED_V613_SOURCE_SHA and prior["source_line_count"]==417,"V613_R1_RECEIPT")
        need(prior["direct_ok"] is False and prior["input_stable"] is True and prior["direct_axiom_count"]==13 and prior["mcp_theorem_count"]==2 and prior["local_dependency_count"]==958 and prior["parent_audit_count"]==22,"V613_R1_COVERAGE")
        old_inv=read("inventory.json")
        need([(d["kind"],d["name"]) for d in old_inv]==[(d["kind"],d["name"]) for d in decls],"V613_R1_DECLARATION_INVENTORY")
        d=read("direct.json")
        need(d["passed"] is False and d["exit_code"]==1 and len(d["axioms"])==13 and len(d["issues"])==len(d["missing"])==18 and d["olean_sha256"] is None,"V613_R1_DIRECT")
        log=z.read("validation/direct.log").decode()
        observed=re.findall(r"(?m)^.*?\.lean:(\d+):\d+: error:",log)
        need(len(observed)==22 and sorted(map(int,observed))==sorted([43]+[42]*8+[44,117,124,131,138,145,152,159,166,173,230,231,264]),"V613_R1_DIRECT_DIAGNOSTICS")
        er=structured(read("mcp-diagnostics-error.json"))
        wa=structured(read("mcp-diagnostics-warning.json"))
        need(er.get("partial") is False and er.get("timed_out") is False and er.get("failed_dependencies")==[] and er.get("success") is False and len(er.get("items",[]))==22,"V613_R1_MCP_ERROR_COVERAGE")
        need(sorted(x["line"] for x in er["items"])==sorted(map(int,observed)),"V613_R1_DIAGNOSTIC_LINE_MATCH")
        need(wa.get("success") is False and wa.get("partial") is False and wa.get("timed_out") is False and any("diagnostics_unavailable" in x.get("message","") for x in wa.get("items",[])),"V613_R1_WARNING_UNKNOWN")
        results={}
        for i,n in enumerate(thms):
            response=structured(read(f"mcp-verify-{i:02d}.json"))
            ax=response.get("axioms")
            need(isinstance(ax,list) and all(isinstance(v,str) for v in ax),"V613_R1_MCP_FORMAT")
            results[n]=ax
        need(sum("sorryAx" not in ax for ax in results.values())==2 and sum("sorryAx" in ax for ax in results.values())==12,"V613_R1_MCP_OBSERVATIONS")
        before=read("inputs-before.json")
        need(before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and len(before["local_dependencies"])==958 and before["source_sha256"]==before["candidate_sha256"]==FAILED_V613_SOURCE_SHA,"V613_R1_INPUTS")
        old_dep=read("dependency-recovery.json")
        need(old_dep["exit_code"]==0 and old_dep["reused_count"]==951 and len(old_dep["affected"])==7 and old_dep["changed_reusable_oleans"]==old_dep["remaining_missing"]==[],"V613_R1_DEPENDENCY_RECOVERY")
        need(hashlib.sha256(z.read("validation/v612-independent-retained.zip")).hexdigest()==PARENT_ARCHIVE["artifact_digest"],"V613_R1_PARENT_ARCHIVE")
    save(out/"v613-r1-replay.json",{"artifact":FAILED_V613,"head":FAILED_V613_HEAD,"direct_errors":22,"direct_standard_audits":13,"direct_affected":18,"mcp_theorem_responses":14,"mcp_standard_audits":2,"mcp_error_diagnostics":22,"mcp_warning_diagnostics":"UNAVAILABLE","dependency_count":958,"mcp_axioms_observed":results,"proof_authority":False})
    print("QI_V613_R1_FAILURE_REPLAY",FAILED_V613["artifact_digest"],"31 declarations; 14 MCP receipts; 22 error diagnostics",flush=True)
    return before,old_dep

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
    need(blob(raw)==BLOB and len(text.splitlines())==483,"SOURCE_BLOB")
    clean=without_comments_strings(text)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",clean),"FORBIDDEN_TOKEN")
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive) ([sS]electedV613\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==31 and len(thms)==14,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ([sS]electedV613\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    parent_src=root/"formal"/(PARENT.replace(".","/")+".lean")
    parent_olean=root/".lake/build/lib/lean"/(PARENT.replace(".","/")+".olean")
    old_inputs,old_dep=replay_failure(root,out,decls,thms)
    paths,external=prepare_dependencies(root,out)
    now_dep=json.loads((out/"dependency-recovery.json").read_text())
    need(now_dep["observed_missing"]==old_dep["observed_missing"] and now_dep["affected"]==old_dep["affected"] and now_dep["reused_count"]==951,"V613_R1_RECOVERY_SCOPE")
    need(parent_olean.is_file(),"PARENT_OLEAN_MISSING_AFTER_RECOVERY")
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==22,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV612."+x+"\n" for x in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV612.",parent_names)
    parent_ok=prc==0 and not p_issues and set(p_rows)==set(parent_names) and not re.search(r"\b(?:error|warning):|\bsorryAx\b",plog)
    save(out/"parent.json",{"passed":parent_ok,"source_blob":PARENT_BLOB,"source_sha256":PARENT_SOURCE_SHA,"lake_olean_sha256":sha(parent_olean),"standalone_olean_sha256":PARENT_STANDALONE,"historical_independent_artifact":PARENT_ARCHIVE,"axioms":p_rows,"issues":p_issues,"seconds":pt})
    need(parent_ok and p_rows==json.loads((out/"parent-independent-replay.json").read_text())["axioms"],"PARENT_AUDIT")
    target=root/SOURCE
    need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:
        f.write(raw)
    need(PARENT in paths and K5 in paths,"EXACT_IMPORT_CLOSURE")
    def snapshot():
        return {"source_sha256":sha(target),"candidate_sha256":sha(candidate),"pin_sha256":{p:sha(root/p) for p in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_imports":sorted(external)}
    before=snapshot()
    save(out/"inputs-before.json",before)
    diffs=sorted(k for k in set(before["local_dependencies"])|set(old_inputs["local_dependencies"]) if before["local_dependencies"].get(k)!=old_inputs["local_dependencies"].get(k))
    save(out/"v613-r1-input-comparison.json",{"dependency_mismatches":diffs,"dependency_count":len(paths)})
    need(not diffs and before["pin_sha256"]==old_inputs["pin_sha256"] and before["external_imports"]==old_inputs["external_imports"],"R1_INPUT_DRIFT")
    result=out/"candidate.olean"
    rc,log,dt=direct(root,target,out/"direct.log",result)
    rows,issues=audit(log,NS,names)
    direct_ok=rc==0 and result.is_file() and set(rows)==set(names) and not issues and not re.search(r"\b(?:error|warning):|\bsorryAx\b",log)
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v613-R2","version":"2"}})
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
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms)
    receipt={"status":"QI_V613_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"source_line_count":len(text.splitlines()),"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"v612_r1_failure":R1_FAILURE,"v613_r1_failure":FAILED_V613,"r1_dependency_matches":len(paths),"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"SHARED_EDGE_K5_COMMON_TYPED_THREE_FOUR_WITNESSES","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
