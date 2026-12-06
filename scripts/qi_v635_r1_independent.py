#!/usr/bin/env python3
"""Independent certification of fixed GREEN Qi v6.35 R1.
Fresh direct Lean and strict Lake import on a separate runner.
Replay byte-bound actual MCP responses, parent independent and nested evidence.
No fresh MCP invocation, merge authority or stronger mathematical claim.
"""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path
from qi_v635_r1_sandbox import (
    s,prior,p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,
    CACHE,PARENT_EVIDENCE,replay_parent,
)
CUR_SB={"run_id":47575850050,"job_id":145848860278,"artifact_id":15956392966,"artifact_digest":"f9559560710424998b59467154640ee6f1c793c934dbf4fea09c2bc2ed8cc04f","artifact_size":980393765,"head":"b3bab50619d15f5996dd9122720f892db8d6ff04","tree":"0c7691877082da35fa3adb0a769c9567fac16b48"}
ROWS={"selectedV635Assoc":["Classical.choice","Quot.sound","propext"],"selectedV635AssocCells_heq":["Classical.choice","Quot.sound","propext"],"selectedV635AssocLeftBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635AssocRightBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635Comp_whiskerLeft":["Classical.choice","Quot.sound","propext"],"selectedV635Id_whiskerLeft":["Classical.choice","Quot.sound","propext"],"selectedV635Left":["Classical.choice","Quot.sound","propext"],"selectedV635LeftBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635LeftCells_heq":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_assoc_hom":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_assoc_inv":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_left_hom":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_left_inv":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_right_hom":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_right_inv":["Classical.choice","Quot.sound","propext"],"selectedV635Pentagon":["Classical.choice","Quot.sound","propext"],"selectedV635Right":["Classical.choice","Quot.sound","propext"],"selectedV635RightBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635RightCells_heq":["Classical.choice","Quot.sound","propext"],"selectedV635Triangle":["Classical.choice","Quot.sound","propext"],"selectedV635WhiskerRight_comp":["Classical.choice","Quot.sound","propext"],"selectedV635WhiskerRight_id":["Classical.choice","Quot.sound","propext"],"selectedV635Whisker_assoc":["Classical.choice","Quot.sound","propext"]}
MCP_ROWS={"selectedV635AssocCells_heq":["Classical.choice","Quot.sound","propext"],"selectedV635AssocLeftBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635AssocRightBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635Comp_whiskerLeft":["Classical.choice","Quot.sound","propext"],"selectedV635Id_whiskerLeft":["Classical.choice","Quot.sound","propext"],"selectedV635LeftBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635LeftCells_heq":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_assoc_hom":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_assoc_inv":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_left_hom":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_left_inv":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_right_hom":["Classical.choice","Quot.sound","propext"],"selectedV635Localize_right_inv":["Classical.choice","Quot.sound","propext"],"selectedV635Pentagon":["Classical.choice","Quot.sound","propext"],"selectedV635RightBoundary":["Classical.choice","Quot.sound","propext"],"selectedV635RightCells_heq":["Classical.choice","Quot.sound","propext"],"selectedV635Triangle":["Classical.choice","Quot.sound","propext"],"selectedV635WhiskerRight_comp":["Classical.choice","Quot.sound","propext"],"selectedV635WhiskerRight_id":["Classical.choice","Quot.sound","propext"],"selectedV635Whisker_assoc":["Classical.choice","Quot.sound","propext"]}
CUR_DIRECT_HASH="f74da34d821e2f0d638db5c537a28aa9ed4e54363029f46e842e42216c2bd8fe"
CUR_IMPORT_HASH="25e2ed858e95b2d51afc2a623470ebd554ef98bcfb624b43d7e0b04290fba01c"
SCOPE="GENUINE_C60_HOM_CATEGORY_COHERENCE_DESCENT"

def check_receipt(sb):
    need(sb["status"]=="QI_V635_R1_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==CUR_SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
    need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==390 and sb["declaration_count"]==sb["direct_axiom_count"]==23 and sb["theorem_count"]==sb["mcp_theorem_count"]==20,"SANDBOX_SOURCE")
    need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
    need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_actual_mcp_receipts_replayed"]==10 and sb["parent_nested_failures_replayed"] is True and sb["parent_audit_count"]==17 and sb["parent_dependency_matches"]==980 and sb["local_dependency_count"]==981,"PARENT_SCOPE")
    need(sb["scope"]==SCOPE and all(sb[k]=="PROVED" for k in ("unitors_associator","localization_coherence_isomorphisms","remaining_whiskering_coherence","pentagon_triangle")) and sb["bundled_bicategory_equivalence"]=="NOT_CLAIMED" and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","MATH_SCOPE")

def check_recovery(dep):
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]+len(dep["affected"])==981 and len(dep["affected"])<=32 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_RECOVERY")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,CUR_SB,".github/workflows/qi-v635-r1-sandbox.yml",BASE,"Evaluate complete coherence descent candidate with direct Lean and actual Lean MCP")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(CUR_SB,archive)
    need(archive.stat().st_size==CUR_SB["artifact_size"] and sha(archive)==CUR_SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==390,"CANDIDATE_SOURCE")
    ds=p.inventory(txt,635);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==23 and len(thms)==20,"INVENTORY")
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
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==981 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==CUR_DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==CUR_IMPORT_HASH,"SANDBOX_STABILITY")
        check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v635-replay-",dir=out) as td:
            tmp=Path(td);nested=tmp/"v634-independent-retained.zip"
            p.copy_member(z,"validation/v634-independent-retained.zip",nested,PARENT_EVIDENCE)
            original=c.download_zip
            def retained(e,dest):
                need(e==PARENT_EVIDENCE and dest==nested and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"PARENT_RETAINED_BYTES")
            c.download_zip=retained
            try:
                pr,old=replay_parent(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            for n in ("parent-independent-replay.json","parent-inputs.json","parent-independent-job.json","v634-sandbox-replay.json","v634-sandbox-job.json","v634-r1-replay.json","v634-r1-job.json","v634-parent-independent-replay.json","v634-parent-inputs.json","v634-parent-independent-job.json","v634-parent-sandbox-job.json"):
                v=json.loads((tmp/n).read_text())
                need(v==rd(n),"REPLAY_EQUAL:"+n)
                save(out/n,v)
        for k,v in pr.items():
            if k.startswith("inherited_") or k.startswith("v634_r1_"):need(sb[k]==v,"HISTORICAL_LINEAGE:"+k)
        need(rd("parent.json")["axioms"]==pr["axioms"] and rd("parent.json")["lake_import_olean_sha256"]==prior.CUR_IMPORT_HASH and len(pr["axioms"])==17,"PARENT_AXIOM_RECEIPT")
        need(before["pins"]==old["pins"] and before["external_oleans"]==old["external_oleans"] and before["external_imports"]==old["external_imports"],"PARENT_PINS")
        olddeps=old["local_dependencies"]
        need(len(olddeps)==980 and set(before["local_dependencies"])-set(olddeps)=={PARENT} and all(before["local_dependencies"].get(k)==v for k,v in olddeps.items()),"PARENT_INPUT_IDENTITY")
        need(before["local_dependencies"][PARENT]=={"source":s.SOURCE_SHA,"olean":prior.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
        need(before["external_mathlib_closure"]==old["external_mathlib_closure"],"EXTERNAL_CLOSURE_INHERITANCE")
    save(out/"sandbox-replay.json",{"artifact":CUR_SB,"direct_axioms":ax,"mcp_axioms":mp,"direct_olean_sha256":CUR_DIRECT_HASH,"lake_import_olean_sha256":CUR_IMPORT_HASH,"stable_input_snapshots":3,"parent_receipts_replayed":10,"parent_nested_failures_replayed":True,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V635_SANDBOX_REPLAY",len(ax),len(mp),len(before["local_dependencies"]),flush=True)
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
    expected=["scripts/qi_v635_r1_independent.py",".github/workflows/qi-v635-r1-independent.yml"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",CUR_SB["head"],"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,pr,old=replay_sandbox(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=s.BLOB;r.PARENT_SOURCE_SHA=s.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,out)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==981 and len(olddeps)==980 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":s.SOURCE_SHA,"olean":prior.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=s.external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"INHERITED_EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+s.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,s.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":prior.CUR_IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==390,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,635);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==23 and sum(d["kind"]=="theorem" for d in ds)==20 and names==re.findall(r"(?m)^#print axioms (selectedV635\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
    receipt={"status":"QI_V635_R1_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":390,"declaration_count":23,"theorem_count":20,"sandbox_head":CUR_SB["head"],"sandbox_tree":CUR_SB["tree"],"sandbox_artifact_sha256":CUR_SB["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),"direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":10,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"error_warning_sorryAx":[0,0,0],"merge_authority":False,"scope":SCOPE}
    for k,v in sb.items():
        if k.startswith("inherited_") or k.startswith("v634_r1_") or k in ("historical_f125_concrete_transport","unitors_associator","localization_coherence_isomorphisms","remaining_whiskering_coherence","pentagon_triangle","bundled_bicategory_equivalence"):receipt[k]=v
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
