#!/usr/bin/env python3
"""Qi v6.21 R2: explicit native route binders and full R1 failure replay; exact whole-source direct and actual MCP evaluation."""
import argparse, hashlib, json, os, re, subprocess, sys, time, zipfile
from pathlib import Path
BASE = "28648efd931fe29cfea0cc0363eed23644580c98"
TREE = "e6d54ffb3ad22762174a95a583abb9b33d6b315a"
SOURCE = "formal/KUOS/Architecture/QiC60SharedEdgeNativeCoherenceV6_21.lean"
BLOB = "58f43d45e2a49959d7565ec47f528dea761bb4ca"
SOURCE_SHA = "7988990657a811990324eb247e7e082251df262d0ea579961df4eee804577e54"
NS = "KUOS.Architecture.QiC60SharedEdgeV621."
PARENT = "KUOS.Architecture.QiC60SharedEdgeNativeReassociationV6_20"
PARENT_BLOB = "2cf6fe9083f27d331460ae998b997300f21f6e1f"
PARENT_SOURCE_SHA = "c8fc955456ff5d2d4bc22ab37fd8243609ec2665eac220b4a92debcd899d9bd4"
PARENT_STANDALONE = "2607cd7321d2ab773227188656ec989f4c8f198675ba69516e8f0350b9160c87"
PARENT_ARCHIVE = {"run_id":47332104691,"job_id":145038076956,"artifact_id":15841110134,"artifact_digest":"4019bbc6507cd8d1b86f1d4b90857b92367c839c6e1a71efbb2b78ade58e0c9c","artifact_size":922320708,"head":"067fe2da18a7bcb69dd8dda220ec11407232106a"}
R1 = {"run_id":47336530222,"job_id":145053208438,"artifact_id":15842003760,"artifact_digest":"16641b3aaba11a4e365c33445af182a292073c5c0f8f4577e31fe493c86e2e30","artifact_size":923313828,"head":"a29845f6c5453d42695ee4d696aec09fd443e1c0","tree":"1efe7aac0d492a1e15d2cd69962132fb89c0cc5e","source_blob":"8f32bc1eb3d30902036edd1eb2067e055698441f","source_sha256":"2dd733fc66d34d2f858d18445341685b355566a2471449d60773eed3ae44528c"}
CACHE = json.loads(os.environ["QI_V621_CACHE_EXPECTED"])
LEAN = "leanprover/lean4:v4.30.0-rc2"
MATHLIB = "5450b53e5ddc75d46418fabb605edbf36bd0beb6"
MCP = "0.30.0"
SOURCE_LINES = 440
DECL_COUNT = 37
THEOREM_COUNT = 22
EXTRA_IMPORTS = []
INHERITED_IMPORTS = ["Mathlib.CategoryTheory.Products.Associator"]
INHERITED_OLEANS = {"Mathlib.CategoryTheory.Products.Associator":"95e66f16f12f9c637ce1efc63dbe93a8141ed3665cc5e3d0ea785bb36045fcf3"}
PARSER=r'''import Lean
open Lean
set_option warningAsError true

partial def qiV621Visit (root : System.FilePath) (todo seen : List String) : IO Unit := do
  match todo with
  | [] => pure ()
  | m :: rest =>
    if seen.contains m then qiV621Visit root rest seen
    else
      let f := root / (m.replace "." "/" ++ ".lean")
      if ← f.pathExists then
        let (deps, _, msgs) ← Lean.Elab.parseImports (← IO.FS.readFile f) (some f.toString)
        if msgs.hasErrors then throw (IO.userError ("import parser failed: " ++ m))
        let ns := deps.toList.map (fun d => d.module.toString)
        IO.println (String.intercalate "\t" ("P" :: m :: ns))
        qiV621Visit root (ns ++ rest) (m :: seen)
      else
        IO.println ("X\t" ++ m)
        qiV621Visit root rest (m :: seen)

def main (args : List String) : IO Unit := do
  match args with
  | root :: roots => qiV621Visit (System.FilePath.mk root) roots []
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

def replay_failed(root,out,decls):
    from scripts import ci_verified_lean_project_cache_v1 as c
    import base64
    art=c.api("actions/artifacts/"+str(R1["artifact_id"]))
    run=c.api("actions/runs/"+str(R1["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==R1["artifact_id"] and art["digest"]=="sha256:"+R1["artifact_digest"] and art["size_in_bytes"]==R1["artifact_size"] and art["expired"] is False,"R1_ARTIFACT")
    need(w["id"]==R1["run_id"] and w["head_sha"]==R1["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_SCOPE")
    need(run["head_sha"]==R1["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v621-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+R1["head"])
    need(gc["sha"]==R1["head"] and gc["tree"]["sha"]==R1["tree"] and [p["sha"] for p in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(R1["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==R1["job_id"] and job["head_sha"]==R1["head"] and job["status"]=="completed" and job["conclusion"]=="failure","R1_JOB")
    steps={s["name"]:s for s in job["steps"]}
    need(steps["Recover exact missing dependencies and evaluate entire candidate with direct Lean and actual Lean MCP"]["conclusion"]=="failure" and steps["Retain evidence including all failures"]["conclusion"]=="success","R1_STEPS")
    original=c.api("git/blobs/"+R1["source_blob"])
    need(original["sha"]==R1["source_blob"] and original["encoding"]=="base64","R1_SOURCE_RESPONSE")
    raw=base64.b64decode(original["content"])
    need(blob(raw)==R1["source_blob"] and hashlib.sha256(raw).hexdigest()==R1["source_sha256"] and len(raw.decode().splitlines())==437,"R1_SOURCE_BYTES")
    (out/"r1-source.lean").write_bytes(raw)
    archive=out/"v621-r1-failure-retained.zip"
    c.download_zip(R1,archive)
    need(archive.stat().st_size==R1["artifact_size"] and sha(archive)==R1["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE_MEMBERS")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("sandbox.json"); direct_old=read("direct.json")
        need(z.read("research-head.txt").decode().strip()==R1["head"],"R1_RESEARCH_HEAD")
        need(prior["status"]=="HOLD" and prior["canonical_head"]==BASE and prior["canonical_tree"]==TREE and prior["validation_head"]==R1["head"] and prior["source_blob"]==R1["source_blob"] and prior["source_sha256"]==R1["source_sha256"] and prior["source_line_count"]==437,"R1_RECEIPT")
        need(prior["direct_ok"] is False and prior["input_stable"] is True and prior["direct_axiom_count"]==3 and prior["mcp_theorem_count"]==1 and prior["parent_audit_count"]==18 and prior["local_dependency_count"]==966 and prior["parent_dependency_matches"]==965 and prior["parent_archive_bytes_verified"] is True and prior["parent_independent_evidence"]==PARENT_ARCHIVE and prior["canonical_cache"]==CACHE,"R1_RECEIPT_SCOPE")
        old_decls=read("inventory.json")
        need(len(old_decls)==37 and [(v["kind"],v["name"]) for v in old_decls]==[(v["kind"],v["name"]) for v in decls],"R1_RETAINED_DECLARATIONS")
        names=[d["name"] for d in old_decls]; thms=[d["name"] for d in old_decls if d["kind"]=="theorem"]
        direct_log=z.read("validation/direct.log").decode("utf-8")
        rows,issues=audit(direct_log,NS,names)
        need(direct_old["passed"] is False and direct_old["exit_code"]!=0 and rows==direct_old["axioms"] and issues==direct_old["issues"] and sorted(set(names)-set(rows))==direct_old["missing"] and set(rows)=={"nativeV621Id","NativeV621Four","nativeV621NoOldRealizer"} and "error" in direct_log,"R1_DIRECT_REPLAY")
        states=read("declaration-observations.json")
        need(len(states)==37 and [v["name"] for v in states]==names and {v["name"] for v in states if v["direct"]=="standard_axioms_observed"}==set(rows),"R1_DECLARATION_REPLAY")
        need(read("mcp-initialize.json")["result"]["serverInfo"]["version"]==MCP,"R1_MCP_VERSION")
        mp={}; errors=[];diag={}
        for severity in ("error","warning"):
            try:
                d=structured(read("mcp-diagnostics-"+severity+".json"));diag[severity]=d
                need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"DIAGNOSTICS_"+severity)
            except Exception as ex:
                errors.append([severity,str(ex)])
        for i,n in enumerate(thms):
            response=read(f"mcp-verify-{i:02d}.json")
            try:
                d=structured(response)
                ax=normalized(d.get("axioms"))
                need(d.get("warnings")==[],"MCP_WARNINGS")
                mp[n]=ax
                need(n in rows and rows[n]==ax,"DIRECT_MCP_AXIOM_MISMATCH")
            except Exception as ex:
                errors.append([n,str(ex)])
        need(len(thms)==22 and mp==prior["mcp_axioms"] and set(mp)=={"nativeV621NoOldRealizer"} and errors==prior["mcp_errors"],"R1_ALL_MCP_RESPONSES")
        need({v["name"] for v in states if v["mcp"]=="standard_axioms_observed"}==set(mp),"R1_MCP_DECLARATION_STATES")
        old_before=read("inputs-before.json")
        need(old_before==read("inputs-after-direct.json")==read("inputs-after-mcp.json") and old_before["source_sha256"]==old_before["candidate_sha256"]==R1["source_sha256"] and len(old_before["local_dependencies"])==966,"R1_INPUT_STABILITY")
        need(hashlib.sha256(z.read("validation/dependency-recovery.json")).hexdigest()==prior["dependency_recovery_sha256"],"R1_DEP_DIGEST")
        parent_prior=read("parent-independent-replay.json")
        parent_inputs=read("parent-inputs.json")
        need(parent_prior["axioms"]==read("parent.json")["axioms"] and parent_prior["parent_failure_lineage"]==prior["parent_failure_lineage"],"R1_PARENT_RECEIPT")
        member="validation/v620-independent-retained.zip"
        parent=out/"v620-independent-retained.zip"
        need(z.getinfo(member).file_size==PARENT_ARCHIVE["artifact_size"],"R1_PARENT_ARCHIVE_SIZE")
        with z.open(member) as f,parent.open("xb") as g:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                g.write(chunk)
        need(sha(parent)==PARENT_ARCHIVE["artifact_digest"],"R1_PARENT_ARCHIVE_BYTES")
    save(out/"r1-job.json",jobs)
    save(out/"r1-replay.json",{"artifact":R1,"archive_bytes_verified":True,"source_bytes_verified":True,"direct_preserved":True,"mcp_preserved":True,"decl_count":len(names),"mcp_response_count":len(thms),"direct_axioms":rows,"mcp_axioms":mp,"mcp_errors":errors,"stable_input_snapshots":3,"parent_archive_bytes_verified":True})
    print("QI_V621_R1_FAILURE_REPLAY",sha(archive),len(names),len(thms),len(rows),len(mp),flush=True)
    return old_before,parent_prior,parent_inputs

def replay_parent(root,out):
    from scripts import ci_verified_lean_project_cache_v1 as cache
    from contextlib import contextmanager
    import tempfile
    art=cache.api("actions/artifacts/"+str(PARENT_ARCHIVE["artifact_id"]))
    run=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==PARENT_ARCHIVE["artifact_id"] and art["size_in_bytes"]==PARENT_ARCHIVE["artifact_size"] and art["digest"]=="sha256:"+PARENT_ARCHIVE["artifact_digest"] and art["expired"] is False,"PARENT_ARTIFACT")
    need(w["id"]==PARENT_ARCHIVE["run_id"] and w["head_sha"]==PARENT_ARCHIVE["head"] and w["repository_id"]==w["head_repository_id"]==cache.REPO_ID,"PARENT_ARTIFACT_SCOPE")
    need(run["head_sha"]==PARENT_ARCHIVE["head"] and run["status"]=="completed" and run["conclusion"]=="success" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v620-r1-independent.yml","PARENT_RUN")
    jobs=cache.api("actions/runs/"+str(PARENT_ARCHIVE["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PARENT_JOB_INVENTORY")
    job=jobs["jobs"][0]
    need(job["id"]==PARENT_ARCHIVE["job_id"] and job["head_sha"]==PARENT_ARCHIVE["head"] and job["status"]=="completed" and job["conclusion"]=="success","PARENT_JOB")
    st={x["name"]:x for x in job["steps"]}
    for n in ("Fresh independent Lean and replay exact actual MCP evidence","Retain evidence including all failures"):
        need(st[n]["status"]=="completed" and st[n]["conclusion"]=="success","PARENT_STEP:"+n)
    archive=out/"v620-independent-retained.zip"
    cache.download_zip(PARENT_ARCHIVE,archive)
    need(archive.stat().st_size==PARENT_ARCHIVE["artifact_size"] and sha(archive)==PARENT_ARCHIVE["artifact_digest"],"PARENT_ARCHIVE_BYTES")
    def hash_member(z,n):
        h=hashlib.sha256()
        with z.open(n) as f:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                h.update(chunk)
        return h.hexdigest()
    @contextmanager
    def nested(zf,name,e):
        need(zf.getinfo(name).file_size==e["artifact_size"],"NESTED_SIZE:"+name)
        h=hashlib.sha256()
        with tempfile.TemporaryFile() as tmp,zf.open(name) as f:
            for chunk in iter(lambda:f.read(1024*1024),b""):
                h.update(chunk);tmp.write(chunk)
            need(h.hexdigest()==e["artifact_digest"],"NESTED_DIGEST:"+name)
            tmp.seek(0)
            with zipfile.ZipFile(tmp) as child:
                need(len(child.namelist())==len(set(child.namelist())),"NESTED_DUPLICATE:"+name)
                yield child
    r1={"artifact_id":15828522941,"artifact_digest":"de53bb39484a7ed150bfda9c64faef358ca4b966ec02f98831fc0c65fa405a26","artifact_size":914678836}
    r2={"artifact_id":15829785125,"artifact_digest":"bc7a5a3bb0b7f20a592172f17cf6d81d6dd1263c8c4d466d1a49c60f533d7c84","artifact_size":915663669}
    ancestor={"run_id":47321777184,"job_id":145002809649,"artifact_id":15834731396,"artifact_digest":"1aa6652642cf03b6cca154f4191afc166b34ed9ab267f477d2107a19ebb2840e","artifact_size":919982605,"head":"3c0827e129f91cce43cc0d4d5893cdcfb65611d0"}
    sb={"artifact_id":15837507658,"artifact_size":921202891,"artifact_digest":"fcf8dd83f617e322201b950ccb9493950f933b30a1a512ab6f547171ac396b81"}
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def read(n):return json.loads(z.read("validation/"+n))
        prior=read("independent.json")
        need(prior["status"]=="QI_V620_R1_INDEPENDENT_LEAN_GREEN" and prior["validation_head"]==PARENT_ARCHIVE["head"] and prior["canonical_head"]=="3e7a011b92ee607a228e5c51dea1f605210a0600" and prior["canonical_tree"]=="0131424ec72cea4a5ff05f4ba794c5e65cc1d6de","PARENT_RECEIPT")
        need(prior["source_blob"]==PARENT_BLOB and prior["source_sha256"]==PARENT_SOURCE_SHA and prior["source_line_count"]==261 and prior["olean_sha256"]==PARENT_STANDALONE,"PARENT_SOURCE")
        need(prior["fresh_independent_direct"] is True and prior["input_stable"] is True and prior["olean_bytes_equal"] is True and prior["direct_audit_count"]==18 and prior["replayed_actual_mcp_audit_count"]==14 and prior["fresh_mcp_calls"]==0 and prior["local_dependency_count"]==965 and prior["parent_audit_count"]==23 and prior["parent_dependency_matches"]==964 and prior["parent_archive_bytes_verified"] is True and prior["error_warning_sorryAx"]==[0,0,0],"PARENT_AUDITS")
        need(prior["extra_import_oleans"]==INHERITED_OLEANS and prior["parent_independent_evidence"]==ancestor and prior["parent_failure_lineage"]==[r1,r2],"PARENT_LINEAGE")
        need(len(prior["axioms"])==18 and all(normalized(v)==v for v in prior["axioms"].values()) and len(prior["mcp_axioms"])==14 and all(prior["axioms"].get(n)==v for n,v in prior["mcp_axioms"].items()),"PARENT_AXIOMS")
        need(hash_member(z,"validation/candidate.olean")==PARENT_STANDALONE,"PARENT_OLEAN_BYTES")
        logged,issues=audit(z.read("validation/direct.log").decode("utf-8"),"KUOS.Architecture.QiC60SharedEdgeV620.",list(prior["axioms"]))
        need(not issues and logged==prior["axioms"],"PARENT_DIRECT_LOG")
        old_inputs=read("inputs-before.json")
        need(old_inputs==read("inputs-after.json") and len(old_inputs["local_dependencies"])==965 and old_inputs["source_sha256"]==old_inputs["candidate_sha256"]==PARENT_SOURCE_SHA and old_inputs["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_INPUTS")
        need(prior["sandbox_artifact_sha256"]==sb["artifact_digest"] and prior["sandbox_head"]=="b360ae337dec3e0044af6ada2f0934476487a72c","PARENT_SANDBOX_IDENTITY")
        replay=read("sandbox-replay.json")
        need(replay["direct_axioms"]==prior["axioms"] and replay["mcp_axioms"]==prior["mcp_axioms"] and replay["parent_archive_bytes_verified"] is True and replay["parent_dependency_matches"]==964 and replay["parent_failure_lineage"]==[r1,r2] and replay["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_MCP_REPLAY")
        with nested(z,"validation/sandbox-retained.zip",sb) as sz:
            ps=json.loads(sz.read("validation/sandbox.json"))
            need(ps["status"]=="QI_V620_R1_SANDBOX_GREEN" and ps["source_sha256"]==PARENT_SOURCE_SHA and ps["mcp_axioms"]==prior["mcp_axioms"] and ps["parent_failure_lineage"]==[r1,r2],"PARENT_SANDBOX_RECEIPT")
            need(hash_member(sz,"validation/candidate.olean")==PARENT_STANDALONE,"PARENT_SANDBOX_OLEAN")
            for i,n in enumerate(d["name"] for d in json.loads(sz.read("validation/inventory.json")) if d["kind"]=="theorem"):
                d=structured(json.loads(sz.read(f"validation/mcp-verify-{i:02d}.json")))
                need(d.get("warnings")==[] and normalized(d.get("axioms"))==prior["mcp_axioms"][n],"PARENT_MCP_RESPONSE:"+n)
            with nested(sz,"validation/v619-independent-retained.zip",ancestor) as az:
                ap=json.loads(az.read("validation/independent.json"))
                need(ap["status"]=="QI_V619_R1_INDEPENDENT_LEAN_GREEN" and ap["parent_failure_lineage"]==[r1,r2] and ap["parent_archive_bytes_verified"] is True,"ANCESTOR_RECEIPT")
                sb19={"artifact_size":919034224,"artifact_digest":"987425d95d10b2b2c0999fb5a560105e7c35ef6272664b6b839e8034a61589a6"}
                a18={"artifact_size":917985332,"artifact_digest":"0675bd352ea72322e7bfdf7d5f326951852c28f1360caf6434c20abc2bc47a58"}
                sb18={"artifact_size":916877694,"artifact_digest":"36d277db587819085d28ab0a22d6ef5205a3ce4cb3723ba59359b123acc0b33b"}
                with nested(az,"validation/sandbox-retained.zip",sb19) as s19:
                    with nested(s19,"validation/v618-independent-retained.zip",a18) as z18:
                        p18=json.loads(z18.read("validation/independent.json"))
                        need(p18["status"]=="QI_V618_R3_INDEPENDENT_LEAN_GREEN" and p18["v618_r1_failure"]==r1 and p18["v618_r2_failure"]==r2 and all(p18[k] is True for k in ("r1_archive_bytes_verified","r2_archive_bytes_verified","r1_direct_preserved","r1_mcp_preserved","r2_direct_preserved","r2_mcp_preserved")),"ANCESTOR_FAILURE_LINEAGE")
                        with nested(z18,"validation/sandbox-retained.zip",sb18) as s18:
                            with nested(s18,"validation/v618-r2-failure-retained.zip",r2) as r2z:
                                need(r2z.getinfo("validation/v618-r1-failure-retained.zip").file_size==r1["artifact_size"] and hash_member(r2z,"validation/v618-r1-failure-retained.zip")==r1["artifact_digest"],"ANCESTOR_R1_BYTES")
    save(out/"parent-independent-job.json",jobs)
    save(out/"parent-independent-replay.json",prior)
    save(out/"parent-inputs.json",old_inputs)
    print("QI_V621_PARENT_INDEPENDENT_REPLAY",sha(archive),len(prior["axioms"]),flush=True)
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
    print("QI_V621_DEPENDENCY_PARTITION",json.dumps({"total":len(graph),"reused":len(reused),"missing":sorted(missing),"affected":affected,"targets":targets},sort_keys=True),flush=True)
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
    print("QI_V621_DEPENDENCY_RECOVERY",json.dumps(receipt,sort_keys=True),flush=True)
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
    decls=[{"kind":m.group(1),"name":m.group(2),"line":text.count("\n",0,m.start())+1} for m in re.finditer(r"(?m)^(def|theorem|abbrev|inductive|structure|instance) ((?:[nN]ative|[sS]elected)V621\w+)",text)]
    names=[d["name"] for d in decls]; thms=[d["name"] for d in decls if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT,"INVENTORY")
    need(names==re.findall(r"(?m)^#print axioms ((?:[nN]ative|[sS]elected)V621\w+)\s*$",text),"AUDIT_INVENTORY")
    save(out/"inventory.json",decls)
    r1_inputs,r1_parent,r1_parent_inputs=replay_failed(root,out,decls)
    from scripts import ci_verified_lean_project_cache_v1 as c
    original_download=c.download_zip
    def retained_download(evidence,dest):
        need(evidence==PARENT_ARCHIVE and dest==out/"v620-independent-retained.zip" and dest.is_file() and sha(dest)==evidence["artifact_digest"],"RETAINED_PARENT_DOWNLOAD")
    c.download_zip=retained_download
    try:
        prior,old_inputs=replay_parent(root,out)
    finally:
        c.download_zip=original_download
    need(prior==r1_parent and old_inputs==r1_parent_inputs,"R1_PARENT_REPLAY_EQUAL")
    (out/"v620-independent-retained.zip").unlink()
    paths,external=prepare_dependencies(root,out)
    need(PARENT in paths,"PARENT_CLOSURE")
    parent_src,parent_olean=paths[PARENT]
    parent_names=re.findall(r"(?m)^#print axioms (\w+)\s*$",parent_src.read_text())
    need(len(parent_names)==len(set(parent_names))==18,"PARENT_INVENTORY")
    parent_audit=out/"parent-audit.lean"
    parent_audit.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV620."+n+"\n" for n in parent_names))
    prc,plog,pt=direct(root,parent_audit,out/"parent-audit.log")
    p_rows,p_issues=audit(plog,"KUOS.Architecture.QiC60SharedEdgeV620.",parent_names)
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
    inherited_keys=set(before)-{"source_sha256","candidate_sha256"}
    need(set(r1_inputs)==set(before) and all(before[k]==r1_inputs[k] for k in inherited_keys),"R1_REPAIR_DEPENDENCY_DRIFT")
    save(out/"r1-input-comparison.json",{"same_dependencies":True,"same_pins":True,"same_external_imports":True,"r1_source_sha256":R1["source_sha256"],"r2_source_sha256":SOURCE_SHA})
    pd=old_inputs["local_dependencies"]; cd=before["local_dependencies"]
    source_diffs=sorted(k for k in pd if k not in cd or cd[k]["source"]!=pd[k]["source"])
    olean_diffs=sorted(k for k in pd if k not in cd or cd[k]["olean"]!=pd[k]["olean"])
    added=sorted(set(cd)-set(pd))
    save(out/"parent-input-comparison.json",{"source_mismatches":source_diffs,"olean_mismatches":olean_diffs,"added_modules":added,"dependency_count":len(paths)})
    need(not source_diffs and not olean_diffs and added==[PARENT] and before["pin_sha256"]==old_inputs["pin_sha256"] and set(before["external_imports"])==set(old_inputs["external_imports"]) and before["extra_import_oleans"]==old_inputs["extra_import_oleans"]==INHERITED_OLEANS,"PARENT_INPUT_DRIFT")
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
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v621-R2","version":"1"}})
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
    print("QI_V621_DECLARATION_OBSERVATIONS",json.dumps(states,sort_keys=True),flush=True)
    ok=direct_ok and stable and not merrors and set(mp)==set(thms) and all(mp[n]==rows[n] for n in thms)
    receipt={"status":"QI_V621_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source_blob":BLOB,"source_sha256":sha(target),"source_line_count":len(text.splitlines()),"direct_ok":direct_ok,"direct_seconds":dt,"direct_axiom_count":len(rows),"mcp_seconds":mt,"mcp_theorem_count":len(mp),"mcp_axioms":mp,"mcp_errors":merrors,"mcp_version_pin":MCP,"local_dependency_count":len(paths),"input_stable":stable,"parent_audit_count":len(p_rows),"parent_independent_evidence":PARENT_ARCHIVE,"parent_dependency_matches":len(pd),"parent_failure_lineage":prior["parent_failure_lineage"],"v621_r1_failure":R1,"r1_archive_bytes_verified":True,"r1_direct_preserved":True,"r1_mcp_preserved":True,"r1_source_bytes_verified":True,"r1_dependency_inputs_equal":True,"parent_archive_bytes_verified":True,"extra_imports":EXTRA_IMPORTS,"inherited_import_oleans":before["extra_import_oleans"],"dependency_recovery_sha256":sha(out/"dependency-recovery.json"),"canonical_cache":CACHE,"historical_f125_concrete_transport":"BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","scope":"NATIVE_BOUNDARY_TYPED_FORMAL_FOUR_FIVE_COHERENCE_AND_FLAG_REALIZATION","independent_ci":False,"merge_authority":False}
    save(out/"sandbox.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True)
    return 0 if ok else 2

if __name__=="__main__":
    sys.exit(main())
