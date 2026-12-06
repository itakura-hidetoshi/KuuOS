#!/usr/bin/env python3
"""Independent certification of exact GREEN Qi v6.40 R1.
Fresh direct Lean and Lake import; replay exact actual MCP and parent
lineage receipts. Preserve certified bounded recovery; no merge authority.
"""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path
from qi_v640_r1_sandbox import (
    p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,CACHE,
    PARENT_EVIDENCE,parent,prev,external_closure,SOURCE_LINES,DECL_COUNT,
    THEOREM_COUNT,replay_parent,recover_dependencies,
)
CUR_SB={"run_id":47607285174,"job_id":145948679751,"artifact_id":15969859985,"artifact_digest":"0c22a1c88178a2e48da9880e558f62703a86b8dcc13d5c0b4e400c9e01e95589","artifact_size":1016600525,"head":"3d3423ac80d9d83e0cbbe054dd9f1bb3ccef5e01","tree":"32f607564509cb2b1abd73ffee0a3cddd14adbbb"}
CUR_DIRECT_HASH="4518fa87b320fa56320c905f79e052e0f67009c071e9efc0d968e5e55f3baa06"
CUR_IMPORT_HASH="bad7e3531a5d58c101692d0fe4c4a6adfa1cc85a35ae279018f8a7fbb4076749"
PARSER_HASH=prev.PARSER_HASH
SCOPE="GENUINE_C60_ARBITRARY_STRICT_CONE_BICATEGORY_ISOMORPHISM"
ROWS={n:["Classical.choice","Quot.sound","propext"] for n in ["selectedV640LocalHom_heq","selectedV640FixedHom_heq","selectedV640ExpandHom","selectedV640Expand_id","selectedV640Expand_comp","selectedV640ExpandHom_id","selectedV640ExpandHom_comp","selectedV640ExpandHom_left","selectedV640ExpandHom_right","selectedV640ExpandLeftBoundary","selectedV640ExpandRightBoundary","selectedV640ExpandAssocLeftBoundary","selectedV640ExpandAssocRightBoundary","selectedV640ExpandHom_left_unitor","selectedV640ExpandHom_right_unitor","selectedV640ExpandHom_assoc","selectedV640ExpandCore","selectedV640Expand","selectedV640AtFunctor","selectedV640At_id","selectedV640At_comp","selectedV640At_left","selectedV640At_right","selectedV640AtLeftBoundary","selectedV640AtRightBoundary","selectedV640AtAssocLeftBoundary","selectedV640AtAssocRightBoundary","selectedV640At_left_unitor","selectedV640At_right_unitor","selectedV640At_assoc","selectedV640NormalizeCore","selectedV640Normalize","selectedV640At_return","selectedV640At_returnHom","selectedV640At_expand","selectedV640At_expandHom","selectedV640Normalize_comp_expand","selectedV640Expand_comp_normalize","selectedV640Localization","selectedV640Descent","selectedV640Descent_obj","selectedV640Descent_map","selectedV640Descent_mapTwo","selectedV640Localization_comp_descent","selectedV640Descent_comp_localization","SelectedV640StrictIsomorphism","selectedV640StrictIsomorphism"]}
NEW_FILES=["scripts/qi_v640_r1_independent.py",".github/workflows/qi-v640-r1-independent.yml"]

def check_recovery(dep):
    counts=dep["stage_affected_counts"]
    permitted=set(parent.parent.R1_PARTITION["affected"])|{parent.PARENT,PARENT}
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["staged_recovery"] is True and dep["per_stage_original_budget"]==32 and len(counts)==4 and 0<=counts[0]<=32 and all(0<=x<=1 for x in counts[1:]) and sum(counts)==len(dep["affected"]) and dep["reused_count"]+len(dep["affected"])==986 and set(dep["affected"])<=permitted and set(dep["observed_missing"])<=permitted and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_RECOVERY")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,CUR_SB,".github/workflows/qi-v640-r1-sandbox.yml",BASE,"Replay v6.39 independent certification, recover bounded prefix and evaluate arbitrary strict cone bicategory isomorphism")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(CUR_SB,archive)
    need(archive.stat().st_size==CUR_SB["artifact_size"] and sha(archive)==CUR_SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_SOURCE")
    ds=p.inventory(txt,640);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT and set(names)==set(ROWS),"INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(sb["status"]=="QI_V640_R1_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==CUR_SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==SOURCE_LINES and sb["declaration_count"]==sb["direct_axiom_count"]==DECL_COUNT and sb["theorem_count"]==sb["mcp_theorem_count"]==THEOREM_COUNT,"SANDBOX_SOURCE")
        need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_actual_mcp_receipts_replayed"]==19 and sb["parent_full_mcp_declarations_replayed"]==32 and sb["parent_nested_failures_replayed"] is True and sb["parent_audit_count"]==32 and sb["parent_dependency_matches"]==985 and sb["local_dependency_count"]==986,"PARENT_SCOPE")
        need(sb["scope"]==SCOPE and sb["intrinsic_arbitrary_local_bicategory"]==sb["arbitrary_endpoint_one_cell_descent"]=="INHERITED_PROVED" and sb["full_arbitrary_endpoint_hom_equivalence"]==sb["arbitrary_endpoint_two_cell_descent"]==sb["sitewise_factorization"]=="INHERITED_PROVED" and sb["strict_bicategory_isomorphism"]==sb["both_strict_composites_identity"]==sb["agrees_with_v639_descent"]=="PROVED" and sb["weak_bilimit"]=="NOT_CLAIMED" and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","MATH_SCOPE")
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
        printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV640\w+)\s*$",txt)}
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
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==986 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==CUR_DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==CUR_IMPORT_HASH,"SANDBOX_STABILITY")
        dep=rd("dependency-recovery.json");check_recovery(dep)
        need(dep==sb["staged_recovery"],"SANDBOX_RECOVERY_RECEIPT")
        for stage,limit,count in (("dependency-prefix/dependency-prefix/dependency-stage1",32,983),("dependency-prefix/dependency-prefix/dependency-stage2",1,984),("dependency-prefix/dependency-stage3",1,985),("dependency-stage4",1,986)):
            stage_dep=rd(stage+"/dependency-recovery.json")
            need(stage_dep["exit_code"]==0 and stage_dep["source_stable"] is True and len(stage_dep["affected"])<=limit and stage_dep["reused_count"]+len(stage_dep["affected"])==count and stage_dep["changed_reusable_oleans"]==stage_dep["remaining_missing"]==stage_dep["unexpected_project_rebuilds"]==[],"SANDBOX_RECOVERY_STAGE:"+stage)
        prefix=rd("dependency-prefix/dependency-recovery.json");prev.check_recovery(prefix)
        handoff=rd("parser-handoff.json")
        need(handoff==sb["parser_handoff"] and handoff["sha256"]==PARSER_HASH and handoff["stage_bytes_equal"] is True and handoff["source"]=="dependency-stage4/ParseImports.lean" and handoff["target"]=="ParseImports.lean","PARSER_HANDOFF_RECEIPT")
        parser_bytes=z.read("validation/ParseImports.lean")
        need(parser_bytes==z.read("validation/dependency-prefix/dependency-prefix/dependency-stage1/ParseImports.lean")==z.read("validation/dependency-prefix/dependency-prefix/dependency-stage2/ParseImports.lean")==z.read("validation/dependency-prefix/dependency-prefix/ParseImports.lean")==z.read("validation/dependency-prefix/dependency-stage3/ParseImports.lean")==z.read("validation/dependency-prefix/ParseImports.lean")==z.read("validation/dependency-stage4/ParseImports.lean")==r.PARSER.encode() and hashlib.sha256(parser_bytes).hexdigest()==PARSER_HASH,"PARSER_HANDOFF_BYTES")
        with tempfile.TemporaryDirectory(prefix="v640-independent-parent-",dir=out) as td:
            tmp=Path(td);nested=tmp/"v639-independent-retained.zip"
            p.copy_member(z,"validation/v639-independent-retained.zip",nested,PARENT_EVIDENCE)
            original=c.download_zip
            def retained(e,dest):
                if e==PARENT_EVIDENCE:
                    need(dest==nested and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"PARENT_ARCHIVE_RETAINED")
                else:
                    original(e,dest)
            c.download_zip=retained
            try:
                pr,old,older,oldest,failed_plan=replay_parent(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            required=["parent-independent-replay.json","parent-inputs.json","parent-prefix-inputs.json","parent-prefix-older-inputs.json","parent-prefix-failure-plan.json","parent-independent-job.json","v639-sandbox-replay.json","v639-sandbox-job.json","v639-sandbox-mcp-diagnostics-full.json"]+["v639-sandbox-mcp-verify-%02d.json"%i for i in range(19)]
            replayed=[]
            for f in sorted(tmp.iterdir()):
                if f.is_file() and f.suffix in (".json",".log"):
                    name="validation/"+f.name
                    need(name in z.namelist(),"PARENT_REPLAY_MEMBER:"+f.name)
                    if f.suffix==".json":
                        val=json.loads(f.read_text());need(val==rd(f.name),"PARENT_REPLAY_EQUAL:"+f.name)
                        save(out/("lineage-"+f.name),val)
                    else:
                        need(f.read_bytes()==z.read(name),"PARENT_REPLAY_LOG:"+f.name)
                        (out/("lineage-"+f.name)).write_bytes(f.read_bytes())
                    replayed.append(f.name)
            need(set(required)<=set(replayed),"PARENT_REPLAY_INVENTORY")
        for k,v in pr.items():
            if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_")):need(sb[k]==v,"HISTORICAL_LINEAGE:"+k)
        for k in ("r1_pre_lean_failure","r1_source_unchanged","r1_r2_r2a_pre_lean_failures_replayed","r2a_pre_lean_failure"):
            need(sb["v638_"+k]==pr["v638_"+k],"V638_FAILURE_LINEAGE:"+k)
        need(rd("parent.json")["axioms"]==pr["axioms"] and rd("parent.json")["lake_import_olean_sha256"]==prev.CUR_IMPORT_HASH and len(pr["axioms"])==32,"PARENT_AXIOM_RECEIPT")
        olddeps=old["local_dependencies"]
        need(before["pins"]==old["pins"] and before["external_oleans"]==old["external_oleans"] and before["external_imports"]==old["external_imports"] and before["external_mathlib_closure"]==old["external_mathlib_closure"],"PARENT_PINS")
        need(len(olddeps)==985 and set(before["local_dependencies"])-set(olddeps)=={PARENT} and all(before["local_dependencies"].get(k)==v for k,v in olddeps.items()),"PARENT_INPUT_IDENTITY")
        need(before["local_dependencies"][PARENT]=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    save(out/"sandbox-replay.json",{"artifact":CUR_SB,"direct_axioms":ax,"full_mcp_axioms":ma,"mcp_axioms":mp,"direct_olean_sha256":CUR_DIRECT_HASH,"lake_import_olean_sha256":CUR_IMPORT_HASH,"stable_input_snapshots":3,"v638_pre_lean_failures_replayed":True,"parent_nested_failures_replayed":True,"parser_handoff":handoff,"lineage_files":replayed,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V640_SANDBOX_REPLAY",len(ax),len(ma),len(mp),len(before["local_dependencies"]),flush=True)
    return sb,before,ax,mp,pr,old,older,oldest,failed_plan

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
    need(sorted(r.cmd(candidate,"git","diff","--name-status",CUR_SB["head"],"HEAD").splitlines())==sorted("A\t"+x for x in NEW_FILES),"APPEND_ONLY_SCOPE")
    need((root/"lean-toolchain").read_text().strip()==r.LEAN and r.cmd(root/".lake/packages/mathlib","git","rev-parse","HEAD")==r.MATHLIB and "version 4.30.0-rc2" in r.cmd(root,"lake","env","lean","--version"),"PIN_IDENTITY")
    cache=[json.loads(x.split("KUUOS_VERIFIED_LEAN_PROJECT_RESTORED ",1)[1]) for x in a.cache_log.read_text().splitlines() if "KUUOS_VERIFIED_LEAN_PROJECT_RESTORED " in x]
    need(cache==[CACHE],"CACHE_IDENTITY")
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,pr,old,older,oldest,failed_plan=replay_sandbox(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=recover_dependencies(root,out,old,older,oldest,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==986 and len(olddeps)==985 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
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
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_SOURCE")
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,640);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV640\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
    need(json.loads((out/"parser-handoff.json").read_text())==sb["parser_handoff"],"INDEPENDENT_PARSER_HANDOFF")
    receipt={"status":"QI_V640_R1_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"sandbox_head":CUR_SB["head"],"sandbox_tree":CUR_SB["tree"],"sandbox_artifact_sha256":CUR_SB["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),"replayed_full_mcp_declaration_count":len(sandbox_axioms),"direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":19,"parent_full_mcp_declarations_replayed":32,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"error_warning_sorryAx":[0,0,0],"merge_authority":False,"scope":SCOPE,"staged_recovery":dep,"parser_handoff":sb["parser_handoff"]}
    for k,v in sb.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_")) or k in ("historical_f125_concrete_transport","intrinsic_arbitrary_local_bicategory","arbitrary_endpoint_one_cell_descent","full_arbitrary_endpoint_hom_equivalence","arbitrary_endpoint_two_cell_descent","sitewise_factorization","strict_bicategory_isomorphism","both_strict_composites_identity","agrees_with_v639_descent","weak_bilimit"):receipt[k]=v
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
