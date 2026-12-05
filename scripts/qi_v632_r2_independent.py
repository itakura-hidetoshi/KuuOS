#!/usr/bin/env python3
"""Qi v6.32 R2 independent certification: genuine C60 fixed-endpoint modifications.
Fresh direct Lean and Lake import build on a separate runner.
Replay the exact saved actual MCP evidence and nested historical failures.
No new MCP call, no change to candidate Lean, no merge authority.
"""
import argparse, hashlib, json, os, re, sys, tempfile, time, zipfile
from pathlib import Path
import qi_v632_r2_sandbox as s
import qi_v631_r3_independent as parent
from qi_v632_r2_sandbox import (
    p, i, r, need, save, sha, BASE, TREE, SOURCE, BLOB, SOURCE_SHA,
    SOURCE_LINES, DECL_COUNT, THEOREM_COUNT, NS, PARENT, CACHE, PARENT_EVIDENCE, EXTRA, R1
)
SB={"run_id":47523170212,"job_id":145683763200,"artifact_id":15935060229,"artifact_digest":"4538c3991eba8457dbe6958660cfbca6e80c03465914b15eae92423b2ffcde4d","artifact_size":965294113,"head":"bf0f00803040a4d68c7f88bff4216b37ea80a2bf","tree":"ad805b7978d05c26fdd327ffa7bf0f001f232fdc"}
DIRECT_HASH="8ce20d56840b1771279c408b9693a52b2bf60df0845a5aa63a6706a2acd0d3cf"
IMPORT_HASH="f12082c0f5e712a6ca76f263ce1a78a6b8e34f35a85282c315c7c51f0d48486f"
LINEAGE=parent.LINEAGE+parent.REPAIR_LINEAGE
REPAIR_LINEAGE=("v632_r1_failure","v632_r1_failure_replayed","v632_r1_axioms_preserved")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,SB,".github/workflows/qi-v632-r2-sandbox.yml",BASE,
        "Evaluate complete modification descent candidate with direct Lean and actual Lean MCP")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(SB,archive)
    need(archive.stat().st_size==SB["artifact_size"] and sha(archive)==SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    raw=(candidate/SOURCE).read_bytes()
    txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"SOURCE_BYTES")
    ds=p.inventory(txt,632)
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT,"SOURCE_INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(z.read("validation/candidate-source.lean")==raw,"SANDBOX_SOURCE_BYTES")
        need(z.read("research-head.txt").decode().strip()==SB["head"] and sb["status"]=="QI_V632_R2_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==SOURCE_LINES and sb["declaration_count"]==sb["direct_axiom_count"]==DECL_COUNT and sb["theorem_count"]==sb["mcp_theorem_count"]==THEOREM_COUNT and ds==rd("inventory.json"),"SANDBOX_INVENTORY")
        need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
        need(sb["parent_audit_count"]==18 and sb["parent_dependency_matches"]==977 and sb["local_dependency_count"]==978 and sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_nested_failure_replayed"] is True,"PARENT_SCOPE")
        need(sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS" and sb["strict_lift_five_coherence_laws"]=="PROVED" and sb["scope"]=="GENUINE_C60_FIXED_ENDPOINT_MODIFICATION_DESCENT" and sb["modification_descent"]=="PROVED" and sb["identity_vertical_composition_preservation"]=="PROVED" and sb["strict_cone_equivalence_naturality"]=="PROVED" and sb["strong_transformation_descent"]=="PROVED","SCOPE_LIMIT")
        need(sb["v632_r1_failure"]==R1 and all(sb[k] is True for k in REPAIR_LINEAGE[1:]),"REPAIR_LINEAGE")
        need(rd("mcp-initialize.json")["result"]["serverInfo"]["version"]==r.MCP,"MCP_PIN")
        folder="module/"
        d=rd(folder+"direct.json");m=rd(folder+"mcp.json");imp=rd(folder+"lake-import.json")
        need(d==sb["direct"] and m==sb["mcp"] and imp==sb["lake_import"],"MODULE_RECEIPTS")
        log=z.read("validation/"+folder+"direct.log").decode()
        ax,issues=r.audit(log,NS,names)
        need(d["passed"] is True and d["exit_code"]==0 and d["issues"]==d["missing"]==issues==[] and set(ax)==set(names) and ax==d["axioms"] and not re.search(p.SEVERITY,log),"DIRECT_AXIOMS")
        need(hashlib.sha256(z.read("validation/"+folder+"candidate.olean")).hexdigest()==d["olean_sha256"]==DIRECT_HASH,"DIRECT_OLEAN_BYTES")
        ilog=z.read("validation/"+folder+"import-audit.log").decode()
        iax,iissues=r.audit(ilog,NS,names)
        need(imp["passed"] is True and imp["exit_code"]==0 and imp["issues"]==iissues==[] and imp["module"]==p.module(SOURCE) and iax==ax==imp["axioms"] and not re.search(p.SEVERITY,ilog) and imp["olean_sha256"]==IMPORT_HASH,"LAKE_IMPORT_AUDIT")
        need(not re.search(p.SEVERITY,z.read("validation/"+folder+"lake-import.log").decode()),"LAKE_IMPORT_LOG")
        coverage={}
        for sev in ("error","warning"):
            diag=r.structured(rd(folder+"mcp-diagnostics-"+sev+".json"))
            need(diag.get("success") is True and diag.get("partial") is False and diag.get("timed_out") is False and diag.get("failed_dependencies")==[] and diag.get("items")==[],"MCP_DIAGNOSTICS:"+sev)
            coverage[sev]={k:diag.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
        mp={}
        for j,n in enumerate(thms):
            resp=r.structured(rd(folder+f"mcp-verify-{j:02d}.json"))
            a=r.normalized(resp.get("axioms"))
            need(resp.get("warnings")==[] and a==ax[n],"MCP_AXIOMS:"+n)
            mp[n]=a
        need(m["passed"] is True and m["errors"]==[] and m["coverage"]==coverage and mp==m["axioms"] and set(mp)==set(thms),"MCP_RECEIPT")
        states=[dict(d,direct="standard_axioms_observed",mcp=("standard_axioms_observed" if d["kind"]=="theorem" else "not_individually_queried"),mcp_diagnostic_coverage=coverage) for d in ds]
        need(rd(folder+"declaration-observations.json")==states,"WHOLE_SOURCE_STATES")
        before=rd("inputs-before.json")
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==978 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==IMPORT_HASH,"SANDBOX_STABILITY")
        dep=rd("dependency-recovery.json")
        need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]+len(dep["affected"])==978 and len(dep["affected"])<=32 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"SANDBOX_RECOVERY")
        # Keep the exact R2 archive; recursively replay its R1 failure and parent.
        with tempfile.TemporaryDirectory(prefix="v632-replay-",dir=out) as td:
            tmp=Path(td)
            nested=tmp/"v632-r1-failure-retained.zip"
            p.copy_member(z,"validation/v632-r1-failure-retained.zip",nested,R1)
            original=c.download_zip
            def retained(e,dest):
                need(e==R1 and dest==nested and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"RETAINED_R1_BYTES")
            c.download_zip=retained
            try:
                failed_inputs,parent_zip,r1_rows,r1_mp=s.replay_failed_r1(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            need(len(r1_rows)==14 and len(r1_mp)==7 and all(ax.get(n)==v for n,v in r1_rows.items()) and all(mp.get(n)==v for n,v in r1_mp.items()),"R1_AXIOMS_PRESERVED")
            def retained_parent(e,dest):
                need(e==PARENT_EVIDENCE and dest==parent_zip and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"RETAINED_PARENT_BYTES")
            c.download_zip=retained_parent
            try:
                prior,old=s.replay_parent(root,tmp,c)
            finally:
                c.download_zip=original
            for n in ("r1-replay.json","parent-independent-replay.json","parent-inputs.json","parent-independent-job.json","v632-r1-job.json"):
                value=json.loads((tmp/n).read_text())
                if n in ("r1-replay.json","parent-independent-replay.json","parent-inputs.json"):
                    need(value==rd(n),"HISTORICAL_REPLAY_EQUAL:"+n)
                save(out/n,value)
        for k in LINEAGE:
            need(sb[k]==prior[k],"HISTORICAL_LINEAGE:"+k)
        parent_rows=prior["axioms"]
        need(rd("parent.json")["axioms"]==parent_rows and len(parent_rows)==18 and rd("parent.json")["lake_import_olean_sha256"]==parent.IMPORT_HASH,"PARENT_AXIOM_RECEIPT")
        need(before["pins"]==old["pins"] and all(before["external_oleans"].get(k)==v for k,v in old["external_oleans"].items()) and set(before["external_imports"])==set(old["external_imports"])|{EXTRA},"PARENT_PINS")
        need(all(before["local_dependencies"].get(k)==v for k,v in old["local_dependencies"].items()) and len(old["local_dependencies"])==977,"PARENT_INPUT_IDENTITY")
        need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in failed_inputs.items() if k!="sources"},"R1_R2_INPUT_IDENTITY")
        extold=old["external_mathlib_closure"]
        extra=before["external_mathlib_closure"]
        for k in ("graph","sources","oleans","fixed_source_blobs"):
            need(all(extra[k].get(m)==v for m,v in extold[k].items()),"INHERITED_EXTERNAL_CLOSURE:"+k)
        need(set(extold["package_boundary"])<=set(extra["package_boundary"]),"INHERITED_EXTERNAL_BOUNDARY")
        need(rd("parent-external-closure-comparison.json")=={"old_graph":358,"new_graph":360,"old_boundary":169,"new_boundary":169,"inherited_match":True},"PARENT_EXTERNAL_CLOSURE_RECEIPT")
        need(len(extra["graph"])==360 and len(extra["package_boundary"])==169 and set(extra["sources"])==set(extra["graph"]) and set(extra["oleans"])==set(extra["graph"])|set(extra["package_boundary"]) and extra["fixed_source_blobs"]==s.EXTRA_BLOBS,"EXTERNAL_CLOSURE_SCOPE")
    save(out/"sandbox-replay.json",{"artifact":SB,"direct_axioms":ax,"mcp_axioms":mp,"direct_olean_sha256":DIRECT_HASH,"lake_import_olean_sha256":IMPORT_HASH,"stable_input_snapshots":3,"historical_replay":True,"r1_replayed":True,"r1_axioms_preserved":True,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V632_SANDBOX_REPLAY",len(ax),len(mp),len(before["local_dependencies"]),flush=True)
    return sb,before,ax,mp,prior,old

def main():
    parser=argparse.ArgumentParser()
    for k in ("root","candidate","out","cache-log"):parser.add_argument("--"+k,type=Path,required=True)
    a=parser.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),"PATH_SCOPE")
    out.mkdir(parents=True,exist_ok=False);sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
    need(r.cmd(root,"git","rev-parse","HEAD")==BASE and r.cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL_IDENTITY")
    need(r.cmd(candidate,"git","rev-parse","HEAD")==os.environ["GITHUB_SHA"] and r.cmd(candidate,"git","rev-parse","HEAD^")==SB["head"],"CANDIDATE_SCOPE")
    need(r.cmd(candidate,"git","rev-parse",SB["head"]+"^{tree}")==SB["tree"],"SANDBOX_TREE")
    need(set(r.cmd(candidate,"git","diff","--name-status",SB["head"],"HEAD").splitlines())=={"A\t.github/workflows/qi-v632-r2-independent.yml","A\tscripts/qi_v632_r2_independent.py"},"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,prior,old=replay_sandbox(root,candidate,out,c)
    # Reuse certified dependency parser and bounded recovery only.
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=s.s.BLOB;r.PARENT_SOURCE_SHA=s.s.SOURCE_SHA;r.EXTRA_IMPORTS=[EXTRA]
    paths,external=r.prepare_dependencies(root,out)
    olddeps=old["local_dependencies"]
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    need(len(paths)==978 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
    need(fresh[PARENT]["source"]==s.s.SOURCE_SHA and fresh[PARENT]["olean"]==parent.IMPORT_HASH,"PARENT_IMPORT_BYTES")
    need(set(external)==set(old["external_imports"])|{EXTRA},"EXTERNAL_IMPORTS")
    plan=json.loads((out/"dependency-closure-plan.json").read_text())
    extpaths={m:Path(plan["external_paths"][m]) for m in external}
    need({m:sha(extpaths[m]) for m in old["external_oleans"]}==old["external_oleans"],"EXTERNAL_OLEAN_IDENTITY")
    snapshot_extra=s.extra_closure(root,out)
    parent_rows=prior["axioms"]
    need(len(parent_rows)==18,"PARENT_DECLARATIONS")
    pa=out/"parent-audit.lean"
    pa.write_text("import "+PARENT+"\n"+"".join("#print axioms "+s.s.NS+n+"\n" for n in parent_rows))
    rc,log,dt=r.direct(root,pa,out/"parent-audit.log")
    ar,issues=r.audit(log,s.s.NS,list(parent_rows))
    need(rc==0 and not issues and not re.search(p.SEVERITY,log) and ar==parent_rows,"PARENT_AXIOMS")
    save(out/"parent.json",{"axioms":ar,"seconds":dt,"lake_import_olean_sha256":parent.IMPORT_HASH})
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_IDENTITY")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT,EXTRA],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,632);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ((?:[sS]elected)V632\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
    # Fresh Lean only; the saved actual MCP responses were already replayed.
    p.NS=NS
    dest=out/"module"
    ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    need(not ole.exists(),"CANDIDATE_OLEAN_OVERWRITE")
    ole.parent.mkdir(parents=True,exist_ok=True)
    dr=p.direct_eval(root,target,ds,dest,dest/"candidate.olean")
    imp=p.build_import(root,SOURCE,dest,ds,dr["axioms"]) if dr["passed"] else {"passed":False,"reason":"DIRECT_FAILED"}
    ole=root/".lake/build/lib/lean"/(p.module(SOURCE).replace(".","/")+".olean")
    dh=sha(dest/"candidate.olean") if (dest/"candidate.olean").is_file() else None
    ih=sha(ole) if ole.is_file() else None
    after_direct=snapshot();save(out/"inputs-after-direct.json",after_direct)
    after=snapshot();save(out/"inputs-after.json",after)
    need(dr["passed"] is True and imp["passed"] is True,"INDEPENDENT_BUILD")
    need(dr["axioms"]==imp["axioms"]==sandbox_axioms,"INDEPENDENT_AXIOM_EQUALITY")
    need(dh==dr["olean_sha256"]==DIRECT_HASH==sha(dest/"candidate.olean"),"INDEPENDENT_DIRECT_OLEAN_BYTES")
    need(ih==imp["olean_sha256"]==IMPORT_HASH==sha(ole),"INDEPENDENT_IMPORT_OLEAN_BYTES")
    need(before==after_direct==after==sandbox_inputs,"INDEPENDENT_INPUT_MUTATION")
    dep=json.loads((out/"dependency-recovery.json").read_text())
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["reused_count"]+len(dep["affected"])==978 and len(dep["affected"])<=32 and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"INDEPENDENT_RECOVERY")
    receipt={"status":"QI_V632_R2_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,
        "validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,
        "source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,
        "sandbox_head":SB["head"],"sandbox_tree":SB["tree"],"sandbox_artifact_sha256":SB["artifact_digest"],
        "fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,
        "direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),
        "direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,
        "direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,
        "input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),
        "parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),
        "reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),
        "external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,
        "parent_archive_bytes_verified":True,"parent_nested_failure_replayed":True,
        "canonical_cache":CACHE,"historical_f125_concrete_transport":sb["historical_f125_concrete_transport"],
        "strict_lift_five_coherence_laws":sb["strict_lift_five_coherence_laws"],"strict_cone_equivalence_naturality":sb["strict_cone_equivalence_naturality"],"scope":sb["scope"],"strong_transformation_descent":sb["strong_transformation_descent"],"modification_descent":sb["modification_descent"],"identity_vertical_composition_preservation":sb["identity_vertical_composition_preservation"],
        "error_warning_sorryAx":[0,0,0],"merge_authority":False}
    for k in LINEAGE:receipt[k]=prior[k]
    for k in REPAIR_LINEAGE:receipt[k]=sb[k]
    save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
