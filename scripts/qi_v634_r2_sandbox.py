#!/usr/bin/env python3
"""Qi v6.34 R2: exact dependent boundary transport and explicit composition repair.
Retain the exact v6.33 independent archive and replay its original MCP
receipts. Fresh direct Lean, strict Lake import and actual full-source MCP.
Candidate evidence only; no merge authority or higher coherence claim.
"""
import argparse, hashlib, json, os, re, subprocess, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v627_r2_sandbox as p
from qi_v627_r2_sandbox import r, need, save, sha

BASE="12a3082198d8c390725e25fc4213dd62d42a567c"
TREE="900c0f5433eb72b046edda3072112a46bd6920ea"
SOURCE="formal/KUOS/Architecture/QiC60SharedEdgeHorizontalDescentV6_34.lean"
BLOB="ff19e4baeaba205a1ada579771fea9636a13804b"
SOURCE_SHA="c8a0c0d64cfaf78ce99f04c6cb1b1aae7cf1449160744118784919742a6ee636"
NS="KUOS.Architecture.QiC60SharedEdgeV634."
PARENT="KUOS.Architecture.QiC60SharedEdgeHomCategoryEquivalenceV6_33"
PARENT_FILE="formal/"+PARENT.replace(".","/")+".lean"
PARENT_BLOB="c162b14a316e76aea0e1bc1f2b13e3f4ebc6a142"
PARENT_SHA="76d4767d4869c34c689230ac2a0c4ccec8883bf2d34105c3b22c1ed500cc3b22"
PARENT_NS="KUOS.Architecture.QiC60SharedEdgeV633."
EXTRA="Mathlib.CategoryTheory.Bicategory.FunctorBicategory.Pseudo"
EXTRA_BLOB="2c5eac390613ce97c755d04507d77214ef0287f9"
CACHE=json.loads(os.environ["QI_V634_CACHE_EXPECTED"])
OLD_BASE="d867875d170abe19081b4c5a7eadb7b677a0dadd"
SB={"run_id":47535269739,"job_id":145721167182,"artifact_id":15939995076,"artifact_digest":"3acaa6b7d85b2d7c0e3d6820b115f211e1329e42aa477d9d6dd2931b3bc30ff1","artifact_size":971658831,"head":"c5507c6dc9166a26037e59064e4c604166714157","tree":"ba45d2ba3138863d90adf78f9f826495bcdca7b0"}
PARENT_EVIDENCE={"run_id":47539137103,"job_id":145733205570,"artifact_id":15941390691,"artifact_digest":"776c22fb8c1d10526287ea541e0198ecc8adabb68398b86acf7c4fd8f8d395ef","artifact_size":973507895,"head":"90de236121b14bbbd74d3770bb4632c4b93b5168","tree":"7c4923cd83058d15ead8b2a090341a2b28e80f0e"}
DIRECT_HASH="ff63b0a4d8358796a688a76ce3d9176d09e1d9a7259750888b3872f6b63402d4"
IMPORT_HASH="f653de10f67d8cc6d1cf6dfe17360dcfcdb950710a69e168c3f511f42bcf58a8"

def replay_parent(root,out,c):
    j=p.check_run(c,PARENT_EVIDENCE,".github/workflows/qi-v633-r3-independent.yml",SB["head"],"Fresh independent Hom-category equivalence Lean and replay exact actual MCP evidence")
    save(out/"parent-independent-job.json",j)
    j=p.check_run(c,SB,".github/workflows/qi-v633-r3-sandbox.yml",OLD_BASE,"Evaluate complete Hom-category equivalence candidate with direct Lean and actual Lean MCP")
    save(out/"parent-sandbox-job.json",j)
    archive=out/"v633-independent-retained.zip"
    c.download_zip(PARENT_EVIDENCE,archive)
    need(sha(archive)==PARENT_EVIDENCE["artifact_digest"] and archive.stat().st_size==PARENT_EVIDENCE["artifact_size"],"PARENT_ARCHIVE")
    raw=(root/PARENT_FILE).read_bytes()
    need(r.blob(raw)==PARENT_BLOB and hashlib.sha256(raw).hexdigest()==PARENT_SHA,"PARENT_SOURCE")
    ds=p.inventory(raw.decode(),633);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==17 and len(thms)==5,"PARENT_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"PARENT_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        pr=rd("independent.json"); old=rd("inputs-before.json")
        need(z.read("research-head.txt").decode().strip()==PARENT_EVIDENCE["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"PARENT_SOURCE_BYTES")
        need(pr["status"]=="QI_V633_R3_INDEPENDENT_LEAN_GREEN" and pr["validation_head"]==PARENT_EVIDENCE["head"] and pr["canonical_head"]==OLD_BASE and pr["sandbox_head"]==SB["head"] and pr["source_blob"]==PARENT_BLOB and pr["source_sha256"]==PARENT_SHA,"PARENT_RECEIPT_SCOPE")
        need(pr["source_line_count"]==247 and pr["direct_audit_count"]==17 and pr["replayed_actual_mcp_audit_count"]==5 and pr["fresh_mcp_calls"]==0 and pr["fresh_independent_direct"] is True and pr["fresh_independent_lake_imports"] is True and pr["input_stable"] is True and pr["error_warning_sorryAx"]==[0,0,0] and pr["merge_authority"] is False,"PARENT_CERTIFICATION")
        need(pr["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and pr["hom_category_equivalence"]=="PROVED" and pr["parent_nested_failure_replayed"] is True and all(pr[k] is True for k in ("v633_r1_failure_replayed","v633_r1_axioms_preserved","v633_r2_failure_replayed","v633_r2_axioms_preserved")),"PARENT_LINEAGE")
        need(old==rd("inputs-after-direct.json")==rd("inputs-after.json") and len(old["local_dependencies"])==979 and old["sources"]=={PARENT_FILE:PARENT_SHA},"PARENT_INPUT_STABILITY")
        ax,issues=r.audit(z.read("validation/module/direct.log").decode(),PARENT_NS,names)
        iax,iissues=r.audit(z.read("validation/module/import-audit.log").decode(),PARENT_NS,names)
        need(set(ax)==set(names) and not issues and not iissues and ax==iax==pr["axioms"]==pr["direct"]["axioms"]==pr["lake_import"]["axioms"],"PARENT_DIRECT_AXIOMS")
        need(pr["direct_olean_bytes_equal"] is True and pr["lake_import_olean_bytes_equal"] is True and pr["direct_olean_sha256"]==DIRECT_HASH and pr["lake_import_olean_sha256"]==IMPORT_HASH and hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==DIRECT_HASH,"PARENT_OLEAN")
        with tempfile.TemporaryDirectory(prefix="v633-parent-replay-",dir=out) as td:
            sbzip=Path(td)/"sandbox.zip"
            p.copy_member(z,"validation/sandbox-retained.zip",sbzip,SB)
            with zipfile.ZipFile(sbzip) as zs:
                def sd(n):return json.loads(zs.read("validation/"+n))
                sb=sd("sandbox.json")
                need(sb["status"]=="QI_V633_R3_SANDBOX_GREEN" and sb["validation_head"]==SB["head"] and sb["source_blob"]==PARENT_BLOB and sb["input_stable"] is True and zs.read("validation/candidate-source.lean")==raw,"PARENT_SANDBOX_SCOPE")
                need(sd("inputs-before.json")==old==sd("inputs-after-direct.json")==sd("inputs-after-mcp.json"),"PARENT_SANDBOX_INPUTS")
                need(sd("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"PARENT_MCP_PIN")
                mp={}
                for sev in ("error","warning"):
                    res=sd("module/mcp-diagnostics-"+sev+".json")
                    d=r.structured(res)
                    need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"PARENT_MCP_DIAGNOSTICS:"+sev)
                    save(out/("parent-mcp-diagnostics-"+sev+".json"),res)
                for i,n in enumerate(thms):
                    res=sd("module/mcp-verify-%02d.json"%i);d=r.structured(res)
                    mp[n]=r.normalized(d.get("axioms"))
                    need(d.get("warnings")==[] and mp[n]==ax[n],"PARENT_MCP_AXIOM:"+n)
                    save(out/("parent-mcp-verify-%02d.json"%i),res)
                need(mp==pr["mcp_axioms"]==sb["mcp"]["axioms"] and len(mp)==5,"PARENT_MCP_REPLAY")
                # Retain the nested R1/R2 failures inside the exact parent archive.
                for k in ("v633_r1_failure","v633_r2_failure"):
                    need(pr[k]==sb[k] and sb[k+"_replayed"] is True,"PARENT_FAILURE_LINEAGE:"+k)
                need(zs.getinfo("validation/v633-r2-failure-retained.zip").file_size==pr["v633_r2_failure"]["artifact_size"],"PARENT_RETAINED_R2_SIZE")
    save(out/"parent-independent-replay.json",pr)
    save(out/"parent-inputs.json",old)
    print("QI_V634_PARENT_REPLAY",len(ax),len(mp),len(old["local_dependencies"]),flush=True)
    return pr,old

def external_closure(root,out,old):
    ml=root/".lake/packages/mathlib"
    fixed=dict(old["fixed_source_blobs"]);fixed[EXTRA]=EXTRA_BLOB
    for m,b in fixed.items():
        need(r.blob((ml/(m.replace(".","/")+".lean")).read_bytes())==b,"EXTERNAL_SOURCE_BLOB:"+m)
    proc=subprocess.run(["lake","env","lean","--run",str(out/"ParseImports.lean"),str(ml),"Mathlib.CategoryTheory.Bicategory.Modification.Pseudo",EXTRA],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=300)
    (out/"external-mathlib-parser.log").write_text(proc.stdout)
    need(proc.returncode==0,"EXTERNAL_PARSER")
    graph={};boundary=set()
    valid=re.compile(r"[A-Za-z_][A-Za-z0-9_]*(?:\.[A-Za-z_][A-Za-z0-9_]*)*")
    for line in proc.stdout.splitlines():
        f=line.split("\t");need(len(f)>=2 and f[0] in ("P","X") and all(valid.fullmatch(m) for m in f[1:]),"EXTERNAL_RECORD")
        m=f[1];need(m not in graph and m not in boundary,"EXTERNAL_DUPLICATE")
        if f[0]=="P":graph[m]=f[2:]
        else:need(len(f)==2,"EXTERNAL_BOUNDARY");boundary.add(m)
    need(EXTRA in graph and all(d in graph or d in boundary for ds in graph.values() for d in ds),"EXTERNAL_CLOSURE")
    need(all(graph.get(m)==v for m,v in old["graph"].items()) and set(old["package_boundary"])<=boundary,"INHERITED_EXTERNAL_GRAPH")
    sysroot=Path(r.cmd(root,"lean","--print-prefix")).resolve()
    search=[(root/x).resolve() for x in r.cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if x]+[sysroot/"lib/lean"]
    allowed=[sysroot/"lib/lean"]+[(root/".lake/packages"/x["name"]).resolve() for x in json.loads((root/"lake-manifest.json").read_text())["packages"]]
    sources={};oleans={}
    for m in sorted(set(graph)|boundary):
        rel=m.replace(".","/")
        if m in graph:sources[m]=ml/(rel+".lean")
        op=next((x/(rel+".olean") for x in search if (x/(rel+".olean")).is_file()),None)
        need(op is not None and any(op.resolve().is_relative_to(x) for x in allowed),"EXTERNAL_OLEAN:"+m)
        oleans[m]=op
    def snapshot():
        return {"sources":{m:sha(v) for m,v in sources.items()},"oleans":{m:sha(v) for m,v in oleans.items()},"graph":graph,"package_boundary":sorted(boundary),"fixed_source_blobs":fixed}
    now=snapshot()
    need(all(now[k].get(m)==v for k in ("sources","oleans") for m,v in old[k].items()),"INHERITED_EXTERNAL_BYTES")
    save(out/"external-mathlib-closure.json",now)
    return snapshot


R1={"run_id":47543036169,"job_id":145745363048,"artifact_id":15942124953,"artifact_digest":"0dc9f95a3a226a4215ce93bd3a32310da3c16bb60fcefaa1f1df544d87d3a85b","artifact_size":974870493,"head":"d62e0a20f90d9dc0811ced09886592ff913146cb","tree":"fc834d5f44788f0a00eb91271b123e6d1ba9bdc1","source_blob":"dc8c44ab484ad7b4f534c0141bda4e1d54c93b3b","source_sha256":"04776e523649511dd01507ade6ba7899dcd20c128a261f9e76ff2bc4a77897bd"}
R1_ROWS={"selectedV634ConeOf_id":["Classical.choice","Quot.sound","propext"],"selectedV634Hom_heq":["Classical.choice","Quot.sound","propext"],"selectedV634Id":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_comp":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_id":["Classical.choice","Quot.sound","propext"],"selectedV634Map_heq":[]}
R1_MCP={"selectedV634ConeOf_id":["Classical.choice","Quot.sound","propext"],"selectedV634Hom_heq":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_comp":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_id":["Classical.choice","Quot.sound","propext"],"selectedV634Map_heq":[]}
R1_ERRORS=[["error","DIAGNOSTICS_error"],["warning","DIAGNOSTICS_warning"],["selectedV634ConeOf_comp","AXIOM_OUTSIDE_STANDARD"],["selectedV634Exchange","MCP_ERROR"],["selectedV634Localize_left","AXIOM_OUTSIDE_STANDARD"],["selectedV634Localize_right","AXIOM_OUTSIDE_STANDARD"],["selectedV634Localize_horizontal","AXIOM_OUTSIDE_STANDARD"]]
R1_DIAGNOSTICS=[["101","6","error","Type mismatch: After simplification, term"],["190","37","error","Application type mismatch: The argument"],["202","2","error","Type mismatch"],["260","4","error","Tactic `apply` failed: could not unify the conclusion of 'HEq.refl'"],["274","14","error","Unknown constant `selectedV634Exchange`"]]
REPAIRS=[["      simpa only [hleg] using Z.naturality_compat h f q }","      let P (L : (x : Site) → SelectedV631Leg F H x) : Prop :=\n        HEq (((L s).naturality f).hom (selectedV623Include h q))\n          (((L t).naturality f).hom q)\n      have E : (fun x : Site => Z.leg x) =\n          (fun x : Site => Pseudofunctor.StrongTrans.vcomp (T.leg x) (U.leg x)) :=\n        funext hleg\n      exact Eq.mp (congrArg P E) (Z.naturality_compat h f q) }"],["    selectedV634WhiskerLeft T n ≫ selectedV634WhiskerRight m U' =\n      selectedV634WhiskerRight m U ≫ selectedV634WhiskerLeft T' n := by","    selectedV633Comp (selectedV634WhiskerLeft T n) (selectedV634WhiskerRight m U') =\n      selectedV633Comp (selectedV634WhiskerRight m U) (selectedV634WhiskerLeft T' n) := by"],["  selectedV634WhiskerRight m U ≫ selectedV634WhiskerLeft T' n","  selectedV633Comp (selectedV634WhiskerRight m U) (selectedV634WhiskerLeft T' n)"]]

def replay_failed_r1(root,candidate,out,c):
    e=R1
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    run=c.api("actions/runs/"+str(e["run_id"]))
    w=art["workflow_run"]
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False,"R1_ARCHIVE_IDENTITY")
    need(w["id"]==e["run_id"] and w["head_sha"]==e["head"] and w["repository_id"]==w["head_repository_id"]==c.REPO_ID,"R1_ARCHIVE_SCOPE")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1 and run["path"].split("@",1)[0]==".github/workflows/qi-v634-r1-sandbox.yml","R1_RUN")
    gc=c.api("git/commits/"+e["head"])
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[BASE],"R1_TREE")
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"R1_JOB_COUNT")
    j=jobs["jobs"][0]; steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["conclusion"]=="failure" and steps["Evaluate complete horizontal descent candidate with direct Lean and actual Lean MCP"]=="failure" and steps["Retain evidence including all failures"]=="success" and steps["Restore exact certified main project cache"]=="success","R1_JOB")
    save(out/"r1-job.json",jobs)
    archive=out/"v634-r1-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"R1_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"R1_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        raw=z.read("validation/candidate-source.lean");txt=raw.decode()
        need(r.blob(raw)==e["source_blob"] and hashlib.sha256(raw).hexdigest()==e["source_sha256"] and len(txt.splitlines())==281,"R1_SOURCE_BYTES")
        (out/"r1-source.lean").write_bytes(raw)
        repaired=txt
        for a,b in REPAIRS:
            need(repaired.count(a)==1,"EXACT_REPAIR_SCOPE")
            repaired=repaired.replace(a,b)
        need(repaired.encode()==(candidate/SOURCE).read_bytes(),"EXACT_REPAIR")
        ds=p.inventory(txt,634);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
        need(len(names)==17 and len(thms)==10 and rd("inventory.json")==ds,"R1_INVENTORY")
        sb=rd("sandbox.json")
        need(z.read("research-head.txt").decode().strip()==e["head"] and sb["status"]=="HOLD" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==e["head"] and sb["source_blob"]==e["source_blob"] and sb["source_sha256"]==e["source_sha256"] and sb["canonical_cache"]==CACHE,"R1_RECEIPT_SCOPE")
        need(sb["input_stable"] is True and sb["mcp_errors"]==[] and sb["parent_archive_bytes_verified"] is True and sb["parent_audit_count"]==17 and sb["parent_dependency_matches"]==979 and sb["local_dependency_count"]==980 and sb["parent_actual_mcp_receipts_replayed"]==5 and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and sb["merge_authority"] is False and sb["independent_ci"] is False,"R1_LINEAGE")
        dr=rd("module/direct.json");mr=rd("module/mcp.json")
        log=z.read("validation/module/direct.log").decode()
        ax,issues=r.audit(log,NS,names)
        need(dr==sb["direct"] and mr==sb["mcp"] and dr["exit_code"]==1 and dr["passed"] is False and dr["olean_sha256"] is None and sb["lake_import"]=={"passed":False,"reason":"DIRECT_FAILED"},"R1_DIRECT_STATUS")
        need(ax==dr["axioms"]==R1_ROWS and issues==dr["issues"] and sorted(set(names)-set(ax))==dr["missing"] and len(issues)==10,"R1_DIRECT_AXIOMS")
        diag=re.findall(r"(?m)^.*?\.lean:(\d+):(\d+): (error|warning)(?:\([^)]*\))?: ([^\n]+)",log)
        need([list(x) for x in diag]==R1_DIAGNOSTICS,"R1_ALL_DIRECT_DIAGNOSTICS")
        coverage={};mp={};errors=[]
        for sev in ("error","warning"):
            resp=rd("module/mcp-diagnostics-"+sev+".json");d=r.structured(resp)
            coverage[sev]={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            need(coverage[sev]==mr["coverage"][sev]=={"success":False,"partial":False,"timed_out":False,"failed_dependencies":[]},"R1_MCP_FULL_DIAGNOSTICS")
            errors.append([sev,"DIAGNOSTICS_"+sev])
            save(out/("r1-mcp-diagnostics-"+sev+".json"),resp)
        for i,n in enumerate(thms):
            resp=rd("module/mcp-verify-%02d.json"%i)
            save(out/("r1-mcp-verify-%02d.json"%i),resp)
            try:
                d=r.structured(resp);v=r.normalized(d.get("axioms"))
                need(d.get("warnings")==[],"MCP_WARNINGS")
                mp[n]=v
                need(ax.get(n)==v,"DIRECT_MCP_AXIOM_MISMATCH")
            except Exception as ex:errors.append([n,str(ex)])
        need(mp==mr["axioms"]==R1_MCP and errors==mr["errors"]==R1_ERRORS and mr["passed"] is False,"R1_ACTUAL_MCP_REPLAY")
        states=rd("module/declaration-observations.json")
        expected=[dict(d,direct="standard_axioms_observed" if d["name"] in ax else "blocked_or_unobserved",mcp=("standard_axioms_observed" if d["name"] in mp else "blocked_or_unobserved") if d["kind"]=="theorem" else "not_individually_queried",mcp_diagnostic_coverage=coverage) for d in ds]
        need(states==expected,"R1_ALL_DECLARATIONS")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and before["sources"]=={SOURCE:e["source_sha256"]} and len(before["local_dependencies"])==980,"R1_INPUT_STABILITY")
        parentzip=out/"v633-independent-retained.zip"
        p.copy_member(z,"validation/v633-independent-retained.zip",parentzip,PARENT_EVIDENCE)
    save(out/"r1-replay.json",{"evidence":e,"whole_source_count":17,"direct_axioms":ax,"mcp_axioms":mp,"all_direct_diagnostics":[list(x) for x in diag],"mcp_errors":errors,"mcp_full_diagnostics":True,"archive_bytes_verified":True,"source_bytes_verified":True,"exact_repairs":3,"input_stable":True})
    print("QI_V634_R1_REPLAY",17,10,6,5,5,flush=True)
    return before,parentzip,ax,mp

def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","cache-log","out"):ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args();root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==BASE,"CANDIDATE_IDENTITY")
    expected=[SOURCE,"scripts/qi_v634_r2_sandbox.py",".github/workflows/qi-v634-r2-sandbox.yml","scripts/qi_v626_r2_sandbox.py","scripts/qi_v627_r2_sandbox.py"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",BASE,"HEAD").splitlines())==sorted("A\t"+p for p in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    failed_inputs,parentzip,r1_rows,r1_mp=replay_failed_r1(root,candidate,out,c)
    original=c.download_zip
    def retained(e,dest):
        need(e==PARENT_EVIDENCE and dest==parentzip and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"R1_RETAINED_PARENT")
    c.download_zip=retained
    try:
        pr,old=replay_parent(root,out,c)
    finally:
        c.download_zip=original
    parentzip.unlink()
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=PARENT_BLOB;r.PARENT_SOURCE_SHA=PARENT_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==980 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":PARENT_SHA,"olean":IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])<=set(external) and all(sha(extpaths[m])==v for m,v in old["external_oleans"].items()),"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=external_closure(root,out,old["external_mathlib_closure"])
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+PARENT_NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,PARENT_NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==287,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT,EXTRA],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,634);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==17 and sum(d["kind"]=="theorem" for d in ds)==10 and names==re.findall(r"(?m)^#print axioms (selectedV634\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    before=snapshot();save(out/"inputs-before.json",before)
    need(before["pins"]==old["pins"],"PIN_DRIFT")
    need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in failed_inputs.items() if k!="sources"},"R1_R2_INPUT_IDENTITY")
    p.NS=NS;dest=out/"module";ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None
    ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    launch=["uvx","--from","lean-lsp-mcp=="+r.MCP,"lean-lsp-mcp","--transport","stdio"]
    env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,"LEAN_MCP_SCRATCH_SLOTS":"1"}
    client=None;mr=None;errors=[];start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env=env,timeout_seconds=180)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v634-R2","version":"1"}})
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
    axioms_preserved=all(dr["axioms"].get(k)==v for k,v in r1_rows.items()) and mr is not None and all(mr["axioms"].get(k)==v for k,v in r1_mp.items())
    ok=dr["passed"] and imp["passed"] and mr is not None and mr["passed"] and not errors and stable and axioms_preserved
    receipt={"status":"QI_V634_R2_SANDBOX_GREEN" if ok else "HOLD","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":287,"declaration_count":17,"theorem_count":10,"direct":dr,"lake_import":imp,"mcp":mr,"mcp_errors":errors,"mcp_seconds":time.monotonic()-start,"direct_axiom_count":len(dr["axioms"]),"mcp_theorem_count":len(mr["axioms"]) if mr else 0,"input_stable":stable,"input_drift":delta,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":5,"parent_nested_failures_retained":True,"canonical_cache":CACHE,"historical_f125_concrete_transport":pr["historical_f125_concrete_transport"],"scope":"GENUINE_C60_HOM_CATEGORY_HORIZONTAL_WHISKERING","local_horizontal_whiskering":"PROVED" if ok else "NOT_CERTIFIED","unitors_associators_bicategory_equivalence":"NOT_CLAIMED","independent_ci":False,"merge_authority":False}
    for k,v in pr.items():
        if "failure" in k or k.endswith("_axioms_preserved"):receipt["inherited_"+k]=v
    receipt.update({"v634_r1_failure":R1,"v634_r1_failure_replayed":True,"v634_r1_axioms_preserved":bool(axioms_preserved),"exact_repairs":3})
    save(out/"sandbox.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
