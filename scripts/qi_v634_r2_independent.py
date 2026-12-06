#!/usr/bin/env python3
"""Independent certification of fixed GREEN Qi v6.34 R2.
Rebuild actual Lean and strict Lake import on a fresh runner.
Re-evaluate the byte-bound actual MCP responses and complete R1 failure evidence.
No fresh MCP call, no merge authority, no stronger mathematical claim.
"""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path
from qi_v634_r2_sandbox import (
    p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,
    PARENT_FILE,PARENT_BLOB,PARENT_SHA,PARENT_NS,EXTRA,EXTRA_BLOB,CACHE,
    PARENT_EVIDENCE,IMPORT_HASH,R1,R1_ROWS,R1_MCP,replay_failed_r1,replay_parent,external_closure,
)
CUR_SB={"run_id":47544307533,"job_id":145749360225,"artifact_id":15943222171,"artifact_digest":"6a13af6c984347e0bebe4b75e297e5d4bbd215d788d5c3b9ba7242090d598dcf","artifact_size":976577909,"head":"61a468f9d1691c1bbfed5efcc6d3d6a77ebaffd5","tree":"39c50429440d3f009f835d2b37c98526e69a99dd"}
ROWS={"selectedV634Comp":["Classical.choice","Quot.sound","propext"],"selectedV634ConeOf_comp":["Classical.choice","Quot.sound","propext"],"selectedV634ConeOf_id":["Classical.choice","Quot.sound","propext"],"selectedV634Exchange":["Classical.choice","Quot.sound","propext"],"selectedV634Hom_heq":["Classical.choice","Quot.sound","propext"],"selectedV634Horizontal":["Classical.choice","Quot.sound","propext"],"selectedV634Id":["Classical.choice","Quot.sound","propext"],"selectedV634LeftFunctor":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_comp":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_horizontal":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_id":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_left":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_right":["Classical.choice","Quot.sound","propext"],"selectedV634Map_heq":[],"selectedV634RightFunctor":["Classical.choice","Quot.sound","propext"],"selectedV634WhiskerLeft":["Classical.choice","Quot.sound","propext"],"selectedV634WhiskerRight":["Classical.choice","Quot.sound","propext"]}
MCP_ROWS={"selectedV634ConeOf_comp":["Classical.choice","Quot.sound","propext"],"selectedV634ConeOf_id":["Classical.choice","Quot.sound","propext"],"selectedV634Exchange":["Classical.choice","Quot.sound","propext"],"selectedV634Hom_heq":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_comp":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_horizontal":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_id":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_left":["Classical.choice","Quot.sound","propext"],"selectedV634Localize_right":["Classical.choice","Quot.sound","propext"],"selectedV634Map_heq":[]}
CUR_DIRECT_HASH="6f45016d1803972dcbed5b8eb232e20a94f371ecc3450b152f79b2d75d7fa49f"
CUR_IMPORT_HASH="4b2d7d1eccdbdc164c39c3be6b5785205186f7baead58a804a45033e76a5382a"
SCOPE="GENUINE_C60_HOM_CATEGORY_HORIZONTAL_WHISKERING"

def check_receipt(sb):
    need(sb["status"]=="QI_V634_R2_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==CUR_SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
    need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==287 and sb["declaration_count"]==sb["direct_axiom_count"]==17 and sb["theorem_count"]==sb["mcp_theorem_count"]==10,"SANDBOX_SOURCE")
    need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
    need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_actual_mcp_receipts_replayed"]==5 and sb["parent_nested_failures_retained"] is True and sb["parent_audit_count"]==17 and sb["parent_dependency_matches"]==979 and sb["local_dependency_count"]==980,"PARENT_SCOPE")
    need(sb["v634_r1_failure"]==R1 and sb["v634_r1_failure_replayed"] is True and sb["v634_r1_axioms_preserved"] is True and sb["exact_repairs"]==3,"REPAIR_SCOPE")
    need(sb["scope"]==SCOPE and sb["local_horizontal_whiskering"]=="PROVED" and sb["unitors_associators_bicategory_equivalence"]=="NOT_CLAIMED" and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","MATH_SCOPE")

def check_recovery(dep):
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]+len(dep["affected"])==980 and len(dep["affected"])<=32 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_RECOVERY")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,CUR_SB,".github/workflows/qi-v634-r2-sandbox.yml",BASE,"Evaluate complete horizontal descent candidate with direct Lean and actual Lean MCP")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(CUR_SB,archive)
    need(archive.stat().st_size==CUR_SB["artifact_size"] and sha(archive)==CUR_SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==287,"CANDIDATE_SOURCE")
    ds=p.inventory(txt,634);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==17 and len(thms)==10,"INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json");check_receipt(sb)
        need(z.read("research-head.txt").decode().strip()==CUR_SB["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"SANDBOX_SOURCE_BYTES")
        need(rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"MCP_PIN")
        dr,mprec,imp=[rd("module/"+n) for n in ("direct.json","mcp.json","lake-import.json")]
        need(dr==sb["direct"] and mprec==sb["mcp"] and imp==sb["lake_import"],"MODULE_RECEIPTS")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,NS,names)
        need(dr["passed"] is True and dr["exit_code"]==0 and issues==dr["issues"]==dr["missing"]==[] and set(ax)==set(names) and ax==dr["axioms"]==ROWS and not re.search(p.SEVERITY,log),"DIRECT_AXIOMS")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==dr["olean_sha256"]==CUR_DIRECT_HASH,"DIRECT_OLEAN_BYTES")
        ilog=z.read("validation/module/import-audit.log").decode();iax,iissues=r.audit(ilog,NS,names)
        need(imp["passed"] is True and imp["exit_code"]==0 and iissues==imp["issues"]==[] and iax==ax==imp["axioms"] and imp["module"]==p.module(SOURCE) and imp["olean_sha256"]==CUR_IMPORT_HASH and not re.search(p.SEVERITY,ilog) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"LAKE_IMPORT_AUDIT")
        coverage={};mp={}
        for sev in ("error","warning"):
            res=rd("module/mcp-diagnostics-"+sev+".json");d=r.structured(res)
            need(d.get("success") is True and d.get("partial") is False and d.get("timed_out") is False and d.get("failed_dependencies")==[] and d.get("items")==[],"MCP_DIAGNOSTICS:"+sev)
            coverage[sev]={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            save(out/("sandbox-mcp-diagnostics-"+sev+".json"),res)
        for i,n in enumerate(thms):
            res=rd("module/mcp-verify-%02d.json"%i);d=r.structured(res)
            mp[n]=r.normalized(d.get("axioms"))
            need(d.get("warnings")==[] and mp[n]==ax[n],"MCP_AXIOM:"+n)
            save(out/("sandbox-mcp-verify-%02d.json"%i),res)
        need(mprec["passed"] is True and mprec["errors"]==[] and mprec["coverage"]==coverage and mp==mprec["axioms"]==MCP_ROWS and set(mp)==set(thms),"MCP_REPLAY")
        states=[dict(d,direct="standard_axioms_observed",mcp=("standard_axioms_observed" if d["kind"]=="theorem" else "not_individually_queried"),mcp_diagnostic_coverage=coverage) for d in ds]
        need(rd("module/declaration-observations.json")==states,"WHOLE_SOURCE_STATES")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==980 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==CUR_DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==CUR_IMPORT_HASH,"SANDBOX_STABILITY")
        check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v634-replay-",dir=out) as td:
            tmp=Path(td);nested=tmp/"v634-r1-failure-retained.zip"
            p.copy_member(z,"validation/v634-r1-failure-retained.zip",nested,R1)
            original=c.download_zip
            def retained_r1(e,dest):
                need(e==R1 and dest==nested and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"R1_RETAINED_BYTES")
            c.download_zip=retained_r1
            try:
                failed_inputs,parentzip,r1_rows,r1_mp=replay_failed_r1(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            def retained_parent(e,dest):
                need(e==PARENT_EVIDENCE and dest==parentzip and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"PARENT_RETAINED_BYTES")
            c.download_zip=retained_parent
            try:
                pr,old=replay_parent(root,tmp,c)
            finally:
                c.download_zip=original
            need(r1_rows==R1_ROWS and r1_mp==R1_MCP and all(ax.get(k)==v for k,v in r1_rows.items()) and all(mp.get(k)==v for k,v in r1_mp.items()),"R1_AXIOMS_PRESERVED")
            need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in failed_inputs.items() if k!="sources"},"R1_R2_INPUT_IDENTITY")
            for n in ("r1-replay.json","r1-job.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json","parent-sandbox-job.json"):
                v=json.loads((tmp/n).read_text())
                need(v==rd(n),"REPLAY_EQUAL:"+n)
                save(out/n,v)
        for k,v in pr.items():
            if "failure" in k or k.endswith("_axioms_preserved"):need(sb["inherited_"+k]==v,"HISTORICAL_LINEAGE:"+k)
        need(rd("parent.json")["axioms"]==pr["axioms"] and rd("parent.json")["lake_import_olean_sha256"]==IMPORT_HASH and len(pr["axioms"])==17,"PARENT_AXIOM_RECEIPT")
        need(before["pins"]==old["pins"] and all(before["external_oleans"].get(m)==v for m,v in old["external_oleans"].items()),"PARENT_PINS")
        olddeps=old["local_dependencies"]
        need(len(olddeps)==979 and set(before["local_dependencies"])-set(olddeps)=={PARENT} and all(before["local_dependencies"].get(k)==v for k,v in olddeps.items()),"PARENT_INPUT_IDENTITY")
        need(before["local_dependencies"][PARENT]=={"source":PARENT_SHA,"olean":IMPORT_HASH},"PARENT_IMPORT_BYTES")
        ext=before["external_mathlib_closure"]
        need(EXTRA in ext["graph"] and all(ext[k].get(m)==v for k in ("sources","oleans","graph") for m,v in old["external_mathlib_closure"][k].items()) and set(old["external_mathlib_closure"]["package_boundary"])<=set(ext["package_boundary"]),"EXTERNAL_CLOSURE_INHERITANCE")
    save(out/"sandbox-replay.json",{"artifact":CUR_SB,"direct_axioms":ax,"mcp_axioms":mp,"direct_olean_sha256":CUR_DIRECT_HASH,"lake_import_olean_sha256":CUR_IMPORT_HASH,"stable_input_snapshots":3,"r1_replayed":True,"r1_axioms_preserved":True,"parent_receipts_replayed":5,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V634_SANDBOX_REPLAY",len(ax),len(mp),len(before["local_dependencies"]),flush=True)
    return sb,before,ax,mp,pr,old

def main():
    ap=argparse.ArgumentParser()
    for k in ("root","candidate","cache-log","out"):ap.add_argument("--"+k,type=Path,required=True)
    a=ap.parse_args();root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==CUR_SB["head"] and r.cmd(candidate,"git","rev-parse",CUR_SB["head"]+"^{tree}")==CUR_SB["tree"],"CANDIDATE_IDENTITY")
    expected=["scripts/qi_v634_r2_independent.py",".github/workflows/qi-v634-r2-independent.yml"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",CUR_SB["head"],"HEAD").splitlines())==sorted("A\t"+p for p in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,pr,old=replay_sandbox(root,candidate,out,c)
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
    save(out/"input-comparison.json",{"same":before==sandbox_inputs,"differences":p.differences(sandbox_inputs,before)})
    need(before==sandbox_inputs,"INDEPENDENT_INPUT_DRIFT")
    p.NS=NS;dest=out/"module";ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    after=snapshot();save(out/"inputs-after.json",after)
    need(dr["passed"] is True and imp["passed"] is True,"INDEPENDENT_BUILD")
    need(dr["axioms"]==imp["axioms"]==sandbox_axioms==ROWS,"INDEPENDENT_AXIOM_EQUALITY")
    dh,ih=sha(dest/"candidate.olean"),sha(ole)
    need(dh==dr["olean_sha256"]==CUR_DIRECT_HASH,"INDEPENDENT_DIRECT_OLEAN_BYTES")
    need(ih==imp["olean_sha256"]==CUR_IMPORT_HASH,"INDEPENDENT_IMPORT_OLEAN_BYTES")
    need(before==after_direct==after==sandbox_inputs,"INDEPENDENT_INPUT_MUTATION")
    dep=json.loads((out/"dependency-recovery.json").read_text());check_recovery(dep)
    receipt={"status":"QI_V634_R2_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":287,"declaration_count":17,"theorem_count":10,"sandbox_head":CUR_SB["head"],"sandbox_tree":CUR_SB["tree"],"sandbox_artifact_sha256":CUR_SB["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),"direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":5,"parent_nested_failures_retained":True,"canonical_cache":CACHE,"error_warning_sorryAx":[0,0,0],"merge_authority":False,"scope":SCOPE}
    for k,v in sb.items():
        if k.startswith("inherited_") or k.startswith("v634_r1_") or k in ("historical_f125_concrete_transport","local_horizontal_whiskering","unitors_associators_bicategory_equivalence","exact_repairs"):receipt[k]=v
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
