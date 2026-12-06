#!/usr/bin/env python3
"""Independent certification of exact GREEN Qi v6.37 R1.
Fresh direct Lean and strict Lake import; replay all actual MCP receipts
and nested parent independent evidence. No merge authority.
"""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path
import qi_v637_r1_sandbox as sb37
from qi_v637_r1_sandbox import p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,CACHE,PARENT_EVIDENCE,parent,prev,external_closure

CUR_SB={"run_id":47591331755,"job_id":145898164735,"artifact_id":15963496352,"artifact_digest":"702a57e396db51909b3b2b7e5925a28f750596980ec372e71117c9c69bcc982d","artifact_size":991903347,"head":"295b8114cae87cba08d19824b6793f3e99647b0e","tree":"adfef5bc82d069caf4a46b13c4f4fedc16a65741"}
ROWS={"SelectedV637StrictIsomorphism":["Classical.choice","Quot.sound","propext"],"selectedV637AssocLeftBoundary":["Classical.choice","Quot.sound","propext"],"selectedV637AssocRightBoundary":["Classical.choice","Quot.sound","propext"],"selectedV637Assoc_heq":["Classical.choice","Quot.sound","propext"],"selectedV637LeftBoundary":["Classical.choice","Quot.sound","propext"],"selectedV637Left_heq":["Classical.choice","Quot.sound","propext"],"selectedV637Lift":["Classical.choice","Quot.sound","propext"],"selectedV637LiftCore":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_assoc":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_comp":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_id":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_left":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_left_unitor":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_right":["Classical.choice","Quot.sound","propext"],"selectedV637LiftHom_right_unitor":["Classical.choice","Quot.sound","propext"],"selectedV637Lift_comp":["Classical.choice","Quot.sound","propext"],"selectedV637Lift_comp_localization":["Classical.choice","Quot.sound","propext"],"selectedV637Lift_id":["Classical.choice","Quot.sound","propext"],"selectedV637Lift_localizeHom":["Classical.choice","Quot.sound","propext"],"selectedV637Localization_comp_lift":["Classical.choice","Quot.sound","propext"],"selectedV637Localize_liftHom":["Classical.choice","Quot.sound","propext"],"selectedV637Prelax_ext":["Quot.sound"],"selectedV637Reflect":["Classical.choice","Quot.sound","propext"],"selectedV637RightBoundary":["Classical.choice","Quot.sound","propext"],"selectedV637Right_heq":["Classical.choice","Quot.sound","propext"],"selectedV637StrictIsomorphism":["Classical.choice","Quot.sound","propext"],"selectedV637Transport_heq":["propext"],"selectedV637WhiskerLeft_heq":["Classical.choice","Quot.sound","propext"],"selectedV637WhiskerRight_heq":["Classical.choice","Quot.sound","propext"]}
CUR_DIRECT_HASH="f3f03efd0a74dfc6cbb49376788870588f300bc1ef190f1545016fb393aa36ff"
CUR_IMPORT_HASH="e319795a04c917e59e4f828427f28933fdefc6d98b74db916388e00018f7c882"
SCOPE="GENUINE_C60_FIXED_ENDPOINT_STRICT_BICATEGORY_ISOMORPHISM"

def check_recovery(dep):
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]+len(dep["affected"])==983 and len(dep["affected"])<=33 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_RECOVERY")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,CUR_SB,".github/workflows/qi-v637-r1-sandbox.yml",BASE,"Replay exact v6.36 evidence and evaluate strict inverse with direct Lean and actual Lean MCP")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(CUR_SB,archive)
    need(archive.stat().st_size==CUR_SB["artifact_size"] and sha(archive)==CUR_SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==379,"CANDIDATE_SOURCE")
    ds=p.inventory(txt,637);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==30 and len(thms)==25 and set(names)==set(ROWS),"INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(sb["status"]=="QI_V637_R1_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==CUR_SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==379 and sb["declaration_count"]==sb["direct_axiom_count"]==30 and sb["theorem_count"]==sb["mcp_theorem_count"]==25,"SANDBOX_SOURCE")
        need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_actual_mcp_receipts_replayed"]==5 and sb["parent_full_mcp_declarations_replayed"]==12 and sb["parent_nested_failures_replayed"] is True and sb["parent_audit_count"]==12 and sb["parent_dependency_matches"]==982 and sb["local_dependency_count"]==983,"PARENT_SCOPE")
        need(sb["scope"]==SCOPE and all(sb[k]=="PROVED" for k in ("inverse_strict_pseudofunctor","both_composites_identity","fixed_endpoint_strict_isomorphism")) and sb["arbitrary_local_objects_weak_bilimit"]=="NOT_CLAIMED" and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","MATH_SCOPE")
        need(sb["v636_r1_failure"]==parent.R1 and sb["v636_r2_failure"]==parent.R2 and all(sb[k] is True for k in ("v636_r1_original_mcp_partial","v636_r1_full_mcp_replayed","v636_r2_full_mcp_replayed","v636_r1_axioms_preserved","v636_r2_axioms_preserved")),"FAILURE_LINEAGE")
        need(z.read("research-head.txt").decode().strip()==CUR_SB["head"] and z.read("validation/candidate-source.lean")==raw and rd("inventory.json")==ds,"SANDBOX_SOURCE_BYTES")
        need(rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"MCP_PIN")
        dr,mprec,imp=[rd("module/"+n) for n in ("direct.json","mcp.json","lake-import.json")]
        need(dr==sb["direct"] and mprec==sb["mcp"] and imp==sb["lake_import"],"MODULE_RECEIPTS")
        log=z.read("validation/module/direct.log").decode();ax,issues=r.audit(log,NS,names)
        need(dr["passed"] is True and dr["exit_code"]==0 and issues==dr["issues"]==dr["missing"]==[] and ax==dr["axioms"]==ROWS and not re.search(p.SEVERITY,log),"DIRECT_AXIOMS")
        need(hashlib.sha256(z.read("validation/module/candidate.olean")).hexdigest()==dr["olean_sha256"]==CUR_DIRECT_HASH,"DIRECT_OLEAN_BYTES")
        ilog=z.read("validation/module/import-audit.log").decode();iax,iissues=r.audit(ilog,NS,names)
        need(imp["passed"] is True and imp["exit_code"]==0 and iissues==imp["issues"]==[] and iax==ax==imp["axioms"] and imp["module"]==p.module(SOURCE) and imp["olean_sha256"]==CUR_IMPORT_HASH and not re.search(p.SEVERITY,ilog) and not re.search(p.SEVERITY,z.read("validation/module/lake-import.log").decode()),"LAKE_IMPORT_AUDIT")
        res=rd("module/mcp-diagnostics-full.json");d=r.structured(res)
        need(d["success"] is True and d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[] and all(x["severity"] not in ("error","warning") for x in d["items"]),"MCP_FULL_DIAGNOSTICS")
        ma,mi=r.audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(ma==ax==mprec["full_diagnostic_axioms"] and mi==mprec["full_diagnostic_axiom_issues"]==[],"MCP_ALL_AXIOMS")
        coverage={k:d[k] for k in ("success","partial","timed_out","failed_dependencies")}
        need(mprec["coverage"]=={"full":coverage},"MCP_COVERAGE")
        save(out/"sandbox-mcp-diagnostics-full.json",res)
        rows=rd("module/declaration-observations.json")
        printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV637\w+)\s*$",txt)}
        states=[dict(decl,print_line=printlines[decl["name"]],print_observed=True,direct="standard_axioms_observed",mcp="standard_axioms_observed") for decl in ds]
        need(rows==states and all(any(x["name"] in it["message"] and x["print_line"]==it["line"] for it in d["items"]) for x in rows),"WHOLE_SOURCE_STATES")
        mp={}
        for i,n in enumerate(thms):
            res=rd("module/mcp-verify-%02d.json"%i);v=r.structured(res)
            mp[n]=r.normalized(v.get("axioms"))
            need(v.get("warnings")==[] and mp[n]==ax[n],"MCP_AXIOM:"+n)
            save(out/("sandbox-mcp-verify-%02d.json"%i),res)
        need(mprec["passed"] is True and mprec["errors"]==[] and mp==mprec["axioms"]=={n:ROWS[n] for n in thms},"MCP_REPLAY")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==983 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==CUR_DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==CUR_IMPORT_HASH,"SANDBOX_STABILITY")
        check_recovery(rd("dependency-recovery.json"))
        with tempfile.TemporaryDirectory(prefix="v637-parent-replay-",dir=out) as td:
            tmp=Path(td);nested=tmp/"v636-independent-retained.zip"
            original=c.download_zip
            def retained(ev,dest):
                need(ev==PARENT_EVIDENCE and dest==nested,"V637_NESTED_PARENT_SCOPE")
                p.copy_member(z,"validation/v636-independent-retained.zip",dest,ev)
            c.download_zip=retained
            try:
                pr,old=sb37.replay_parent(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            for n in ("parent-independent-job.json","parent-independent-replay.json","parent-inputs.json","v636-sandbox-replay.json","v636-sandbox-job.json","v636-sandbox-mcp-diagnostics-full.json","v636-r2-job.json","v636-r2-replay.json","v636-r2-full-mcp-diagnostics.json","v636-r2-declaration-observations.json","v636-r1-full-mcp-diagnostics.json","v636-r1-full-mcp-evaluation.json","v636-r1-full-mcp-initialize.json","v636-r1-job.json","v636-r1-replay.json","v636-parent-independent-replay.json","v636-parent-inputs.json","v636-parent-independent-job.json"):
                v=json.loads((tmp/n).read_text())
                need(v==rd(n),"REPLAY_EQUAL:"+n)
                save(out/n,v)
            for i in range(5):
                n="v636-sandbox-mcp-verify-%02d.json"%i
                v=json.loads((tmp/n).read_text())
                need(v==rd(n),"REPLAY_EQUAL:"+n)
                save(out/n,v)
        for k,v in pr.items():
            if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_")):need(sb[k]==v,"HISTORICAL_LINEAGE:"+k)
        need(rd("parent.json")["axioms"]==pr["axioms"] and rd("parent.json")["lake_import_olean_sha256"]==prev.CUR_IMPORT_HASH and len(pr["axioms"])==12,"PARENT_AXIOM_RECEIPT")
        olddeps=old["local_dependencies"]
        need(before["pins"]==old["pins"] and before["external_oleans"]==old["external_oleans"] and before["external_imports"]==old["external_imports"] and before["external_mathlib_closure"]==old["external_mathlib_closure"],"PARENT_PINS")
        need(len(olddeps)==982 and set(before["local_dependencies"])-set(olddeps)=={PARENT} and all(before["local_dependencies"].get(k)==v for k,v in olddeps.items()),"PARENT_INPUT_IDENTITY")
        need(before["local_dependencies"][PARENT]=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    save(out/"sandbox-replay.json",{"artifact":CUR_SB,"direct_axioms":ax,"full_mcp_axioms":ma,"mcp_axioms":mp,"direct_olean_sha256":CUR_DIRECT_HASH,"lake_import_olean_sha256":CUR_IMPORT_HASH,"stable_input_snapshots":3,"parent_receipts_replayed":5,"parent_full_mcp_declarations_replayed":12,"parent_nested_failures_replayed":True,"r1_full_mcp_replayed":True,"r2_full_mcp_replayed":True,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V637_SANDBOX_REPLAY",len(ax),len(ma),len(mp),len(before["local_dependencies"]),flush=True)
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
    expected=["scripts/qi_v637_r1_independent.py",".github/workflows/qi-v637-r1-independent.yml"]
    need(sorted(r.cmd(candidate,"git","diff","--name-status",CUR_SB["head"],"HEAD").splitlines())==sorted("A\t"+x for x in expected),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,pr,old=replay_sandbox(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=r.prepare_dependencies(root,out)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==983 and len(olddeps)==982 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need(set(old["external_imports"])==set(external) and {m:sha(extpaths[m]) for m in external}==old["external_oleans"],"INHERITED_EXTERNAL_OLEANS")
    snapshot_extra=external_closure(root,out,old["external_mathlib_closure"])
    need(snapshot_extra()==old["external_mathlib_closure"],"INHERITED_EXTERNAL_CLOSURE")
    parent_rows=pr["axioms"];pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+parent.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,parent.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOM_AUDIT")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":prev.CUR_IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==379,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,637);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==30 and sum(d["kind"]=="theorem" for d in ds)==25 and names==re.findall(r"(?m)^#print axioms ([sS]electedV637\w+)\s*$",txt),"DECLARATION_INVENTORY")
    save(out/"inventory.json",ds)
    target=root/SOURCE;need(not target.exists(),"OVERWRITE_FORBIDDEN")
    def snapshot():
        return {"sources":{SOURCE:sha(target)},"pins":{k:sha(root/k) for k in ("lean-toolchain","lake-manifest.json","lakefile.toml")},"local_dependencies":{k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())},"external_oleans":{k:sha(v) for k,v in extpaths.items()},"external_imports":sorted(external),"external_mathlib_closure":snapshot_extra()}
    with target.open("xb") as f:f.write(raw)
    (out/"candidate-source.lean").write_bytes(raw)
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
    receipt={"status":"QI_V637_R1_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":379,"declaration_count":30,"theorem_count":25,"sandbox_head":CUR_SB["head"],"sandbox_tree":CUR_SB["tree"],"sandbox_artifact_sha256":CUR_SB["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),"replayed_full_mcp_declaration_count":len(sandbox_axioms),"direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":5,"parent_full_mcp_declarations_replayed":12,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"error_warning_sorryAx":[0,0,0],"merge_authority":False,"scope":SCOPE}
    for k,v in sb.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_")) or k in ("historical_f125_concrete_transport","inverse_strict_pseudofunctor","both_composites_identity","fixed_endpoint_strict_isomorphism","arbitrary_local_objects_weak_bilimit"):receipt[k]=v
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
