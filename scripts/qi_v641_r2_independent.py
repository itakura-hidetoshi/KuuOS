#!/usr/bin/env python3
"""Independent certification of exact GREEN Qi v6.41 R2.
Fresh direct Lean and Lake import; replay actual MCP and both R1 failure
and v6.40 independent evidence. No merge authority.
"""
import argparse, hashlib, json, os, re, sys, tempfile, zipfile
from pathlib import Path
import qi_v641_r2_sandbox as sbmod
from qi_v641_r2_sandbox import (p,r,need,save,sha,BASE,TREE,SOURCE,BLOB,SOURCE_SHA,NS,PARENT,CACHE,
    PARENT_EVIDENCE,parent,prev,external_closure,SOURCE_LINES,DECL_COUNT,THEOREM_COUNT,
    replay_parent,replay_r1,recover_dependencies,PRECOMPOSITION,R1)
CUR_SB={"run_id":47617981074,"job_id":145982382744,"artifact_id":15974569015,"artifact_digest":"bc885fd11693fa67ece2d0e58f2248c0e1566bb40bff353e8d556211d095c59d","artifact_size":2058601955,"head":"49ed06af3414ebb1bb792a652ecaf1195378793e","tree":"1030f94edce60068b54ace05540cf426358f29dd"}
CUR_DIRECT_HASH="2c78a687028cb806d8615a7c13846831e0cc13efbf80dbaf469590a334c34cdd"
CUR_IMPORT_HASH="8714b8711f3cc421ac3202e8b285d705b9c30a64b20e7345877260e0ae932e09"
PARSER_HASH=prev.PARSER_HASH
SCOPE="GENUINE_C60_STRICT_CONE_BICATEGORICAL_NATURALITY"
ROWS={n:["Classical.choice","Quot.sound","propext"] for n in ["selectedV641Strong_heq","selectedV641Modification_heq","selectedV641PreStrong","selectedV641PreModification","selectedV641PreStrong_app","selectedV641PreStrong_naturality","selectedV641PreModification_app","selectedV641GlobalCore","selectedV641GlobalPrecompose","selectedV641LocalMap","selectedV641LocalMapTwo","selectedV641LocalMap_leg","selectedV641LocalMapTwo_leg","selectedV641LocalCore","selectedV641LocalPrecompose","selectedV641Localization_obj","selectedV641LocalizeStrong_heq","selectedV641Family_heq","selectedV641FamilyHom_heq","selectedV641Localization_map","selectedV641Localization_mapTwo","selectedV641Localization_natural","selectedV641Descent_natural","selectedV641UniqueFactor","selectedV641StrictFactorEquiv"]}
NEW_FILES=["scripts/qi_v641_r2_independent.py",".github/workflows/qi-v641-r2-independent.yml"]


PRE_LEAN_FAILURE={"run_id":47621235290,"job_id":145992553608,"artifact_id":15975457701,"artifact_digest":"fabccdbe78e90ef4ca36b3a6ccaeb567e0b119aea3c77edd140d096b4a193aad","artifact_size":189,"head":"fc51a9f35ff8d1e1ee5cca8387ef901056a51ca3","tree":"7d5a4d6390ec5d01f75047221de12c247195d093"}

def replay_prelean_failure(out,c):
    e=PRE_LEAN_FAILURE
    run=c.api("actions/runs/"+str(e["run_id"]))
    art=c.api("actions/artifacts/"+str(e["artifact_id"]))
    gc=c.api("git/commits/"+e["head"])
    jobs=c.api("actions/runs/"+str(e["run_id"])+"/attempts/1/jobs?per_page=100")
    need(run["head_sha"]==e["head"] and run["status"]=="completed" and run["conclusion"]=="failure" and run["run_attempt"]==1,"PRELEAN_RUN")
    need(gc["sha"]==e["head"] and gc["tree"]["sha"]==e["tree"] and [x["sha"] for x in gc["parents"]]==[CUR_SB["head"]],"PRELEAN_TREE")
    need(art["id"]==e["artifact_id"] and art["digest"]=="sha256:"+e["artifact_digest"] and art["size_in_bytes"]==e["artifact_size"] and art["expired"] is False and art["workflow_run"]["id"]==e["run_id"] and art["workflow_run"]["head_sha"]==e["head"],"PRELEAN_ARTIFACT")
    need(jobs["total_count"]==len(jobs["jobs"])==1,"PRELEAN_JOBS")
    j=jobs["jobs"][0];steps={x["name"]:x["conclusion"] for x in j["steps"]}
    need(j["id"]==e["job_id"] and j["head_sha"]==e["head"] and j["conclusion"]=="failure" and steps["Verify fixed input blobs and syntax of harness"]=="failure" and steps["Install exact pinned Lean"]=="skipped" and steps["Fresh independent strict cone bicategorical naturality Lean and replay exact actual MCP evidence"]=="skipped" and steps["Retain evidence including all failures"]=="success","PRELEAN_STEPS")
    archive=out/"independent-prelean-failure-retained.zip"
    c.download_zip(e,archive)
    need(archive.stat().st_size==e["artifact_size"] and sha(archive)==e["artifact_digest"],"PRELEAN_ARCHIVE_BYTES")
    with zipfile.ZipFile(archive) as z:
        need(z.namelist()==["research-head.txt"] and z.read("research-head.txt").decode().strip()==e["head"],"PRELEAN_RETAINED_SCOPE")
    save(out/"independent-prelean-failure-job.json",jobs)
    receipt={"artifact":e,"archive_bytes_verified":True,"stage":"before_candidate_lean","direct_observed":False,"mcp_observed":False,"unobserved_declarations":25,"source_unchanged":True,"repair":"HEAD^^{tree} resolves the parent tree; use HEAD~2^{tree} for the canonical grandparent tree"}
    save(out/"independent-prelean-failure.json",receipt)
    return receipt

def check_recovery(dep):
    counts=dep["stage_affected_counts"]
    permitted=set(parent.parent.parent.R1_PARTITION["affected"])|{parent.parent.PARENT,parent.PARENT,PARENT}
    need(dep["exit_code"]==0 and dep["source_stable"] is True and dep["staged_recovery"] is True and dep["per_stage_original_budget"]==32 and len(counts)==5 and 0<=counts[0]<=32 and all(0<=x<=1 for x in counts[1:]) and sum(counts)==len(dep["affected"]) and dep["reused_count"]+len(dep["affected"])==987 and set(dep["affected"])<=permitted and set(dep["observed_missing"])<=permitted and dep["changed_reusable_oleans"]==dep["remaining_missing"]==dep["unexpected_project_rebuilds"]==[],"DEPENDENCY_RECOVERY")

def replay_sandbox(root,candidate,out,c):
    jobs=p.check_run(c,CUR_SB,".github/workflows/qi-v641-r2-sandbox.yml",BASE,"Replay full failed R1 and v6.40 independent certification, recover bounded prefix and evaluate repaired strict cone bicategorical naturality")
    save(out/"sandbox-job.json",jobs)
    archive=out/"sandbox-retained.zip"
    c.download_zip(CUR_SB,archive)
    need(archive.stat().st_size==CUR_SB["artifact_size"] and sha(archive)==CUR_SB["artifact_digest"],"SANDBOX_ARCHIVE_BYTES")
    raw=(candidate/SOURCE).read_bytes();txt=raw.decode()
    need(r.blob(raw)==BLOB and hashlib.sha256(raw).hexdigest()==SOURCE_SHA and len(txt.splitlines())==SOURCE_LINES,"CANDIDATE_SOURCE")
    ds=p.inventory(txt,641);names=[d["name"] for d in ds];thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    need(len(names)==len(set(names))==DECL_COUNT and len(thms)==THEOREM_COUNT and set(names)==set(ROWS),"INVENTORY")
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),"SANDBOX_DUPLICATE")
        def rd(n):return json.loads(z.read("validation/"+n))
        sb=rd("sandbox.json")
        need(sb["status"]=="QI_V641_R2_SANDBOX_GREEN" and sb["canonical_head"]==BASE and sb["canonical_tree"]==TREE and sb["validation_head"]==CUR_SB["head"] and sb["canonical_cache"]==CACHE,"SANDBOX_SCOPE")
        need(sb["source"]==SOURCE and sb["source_blob"]==BLOB and sb["source_sha256"]==SOURCE_SHA and sb["source_line_count"]==SOURCE_LINES and sb["declaration_count"]==sb["direct_axiom_count"]==DECL_COUNT and sb["theorem_count"]==sb["mcp_theorem_count"]==THEOREM_COUNT,"SANDBOX_SOURCE")
        need(sb["input_stable"] is True and sb["independent_ci"] is False and sb["merge_authority"] is False and sb["mcp_errors"]==[],"SANDBOX_AUTHORITY")
        need(sb["parent_independent_evidence"]==PARENT_EVIDENCE and sb["parent_archive_bytes_verified"] is True and sb["parent_actual_mcp_receipts_replayed"]==37 and sb["parent_full_mcp_declarations_replayed"]==47 and sb["parent_nested_failures_replayed"] is True and sb["parent_audit_count"]==47 and sb["parent_dependency_matches"]==986 and sb["local_dependency_count"]==987,"PARENT_SCOPE")
        need(sb["scope"]==SCOPE and sb["intrinsic_arbitrary_local_bicategory"]==sb["arbitrary_endpoint_one_cell_descent"]=="INHERITED_PROVED" and sb["full_arbitrary_endpoint_hom_equivalence"]==sb["arbitrary_endpoint_two_cell_descent"]==sb["sitewise_factorization"]=="INHERITED_PROVED" and sb["strict_bicategory_isomorphism"]==sb["both_strict_composites_identity"]==sb["agrees_with_v639_descent"]=="INHERITED_PROVED" and sb["weak_bilimit"]=="NOT_CLAIMED" and sb["historical_f125_concrete_transport"]=="BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS","MATH_SCOPE")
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
        printlines={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV641\w+)\s*$",txt)}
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
        need(before==rd("inputs-after-direct.json")==rd("inputs-after-mcp.json") and len(before["local_dependencies"])==987 and before["sources"]=={SOURCE:SOURCE_SHA},"SANDBOX_INPUTS")
        drift=rd("input-stability-differences.json")
        need(drift==sb["input_drift"] and drift["before_to_direct"]==drift["direct_to_mcp"]==[] and drift["direct_olean_before_mcp"]==drift["direct_olean_after_mcp"]==CUR_DIRECT_HASH and drift["import_olean_before_mcp"]==drift["import_olean_after_mcp"]==CUR_IMPORT_HASH,"SANDBOX_STABILITY")
        dep=rd("dependency-recovery.json");check_recovery(dep)
        need(dep==sb["staged_recovery"],"SANDBOX_RECOVERY_RECEIPT")
        need(sb["r1_failure"]==R1 and sb["r1_failure_replayed"] is True and sb["r1_success_axioms_preserved"] is True and sb["exact_repair_occurrences"]==17,"R1_SCOPE")
        need(sb["global_and_intrinsic_local_strict_precomposition"]==sb["localization_and_descent_naturality_squares"]==sb["strict_factorization_equivalence"]=="PROVED" and sb["test_source_identity_and_composition_at_full_bicategory_level"]==sb["non_strict_legs"]==sb["weak_bilimit"]=="NOT_CLAIMED","V641_MATH_SCOPE")
        prev.check_recovery(rd("dependency-prefix/dependency-recovery.json"))
        stage=rd("dependency-stage5/dependency-recovery.json")
        need(stage["exit_code"]==0 and stage["source_stable"] is True and len(stage["affected"])<=1 and set(stage["affected"])<={PARENT} and stage["reused_count"]+len(stage["affected"])==987 and stage["changed_reusable_oleans"]==stage["remaining_missing"]==stage["unexpected_project_rebuilds"]==[],"STAGE5_SCOPE")
        handoff=rd("parser-handoff.json")
        need(handoff==sb["parser_handoff"] and handoff["sha256"]==PARSER_HASH and handoff["stage_bytes_equal"] is True and handoff["source"]=="dependency-stage5/ParseImports.lean" and handoff["target"]=="ParseImports.lean","PARSER_HANDOFF")
        parser=z.read("validation/ParseImports.lean")
        need(parser==z.read("validation/dependency-prefix/ParseImports.lean")==z.read("validation/dependency-stage5/ParseImports.lean")==r.PARSER.encode() and hashlib.sha256(parser).hexdigest()==PARSER_HASH,"PARSER_BYTES")
        with tempfile.TemporaryDirectory(prefix="v641-lineage-",dir=out) as td:
            tmp=Path(td)
            for member,e in (("v641-r1-retained.zip",R1),("v640-independent-retained.zip",PARENT_EVIDENCE)):
                p.copy_member(z,"validation/"+member,tmp/member,e)
            original=c.download_zip
            def retained(e,dest):
                if e in (R1,PARENT_EVIDENCE):
                    member="v641-r1-retained.zip" if e==R1 else "v640-independent-retained.zip"
                    need(dest==tmp/member and dest.is_file() and dest.stat().st_size==e["artifact_size"] and sha(dest)==e["artifact_digest"],"NESTED_ARCHIVE_BYTES")
                else:
                    original(e,dest)
            c.download_zip=retained
            try:
                r1,r1_inputs=replay_r1(root,candidate,tmp,c)
                pr,old,grand_inputs,older,oldest,failed_plan=replay_parent(root,candidate,tmp,c)
            finally:
                c.download_zip=original
            replayed=[]
            for f in sorted(tmp.iterdir()):
                if f.is_file() and f.suffix in (".json",".log",".lean"):
                    member="validation/"+f.name
                    need(member in z.namelist(),"LINEAGE_MEMBER:"+f.name)
                    if f.suffix==".json":
                        val=json.loads(f.read_text())
                        need(val==rd(f.name),"LINEAGE_JSON:"+f.name)
                        save(out/("lineage-"+f.name),val)
                    else:
                        need(f.read_bytes()==z.read(member),"LINEAGE_BYTES:"+f.name)
                        (out/("lineage-"+f.name)).write_bytes(f.read_bytes())
                    replayed.append(f.name)
            need({"r1-replay.json","r1-failed-receipt.json","r1-mcp-diagnostics-full.json"}<=set(replayed) and {"parent-independent-replay.json","parent-inputs.json","parent-prefix-inputs.json"}<=set(replayed),"LINEAGE_INVENTORY")
        need(r1["classification"]==sb["r1_classification"] and r1["archive_bytes_verified"] is True and r1["full_direct_observed"]==r1["full_mcp_observed"]==25 and r1["repair_occurrences"]==17 and len(r1["direct_axioms"])==18 and all(ax[n]==ma[n]==v for n,v in r1["direct_axioms"].items()),"R1_SUCCESS_PRESERVATION")
        preservation=rd("r1-success-preservation.json")
        need(preservation=={"preserved":True,"prior_axioms":r1["direct_axioms"],"direct":{n:ax[n] for n in r1["direct_axioms"]},"mcp":{n:ma[n] for n in r1["direct_axioms"]}},"R1_PRESERVATION_RECEIPT")
        need({k:v for k,v in before.items() if k!="sources"}=={k:v for k,v in r1_inputs.items() if k!="sources"},"R1_R2_INPUTS")
        for k,v in pr.items():
            if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_")):
                need(sb[k]==v,"HISTORICAL_LINEAGE:"+k)
        need(rd("parent.json")["axioms"]==pr["axioms"] and rd("parent.json")["lake_import_olean_sha256"]==prev.CUR_IMPORT_HASH and len(pr["axioms"])==47,"PARENT_AXIOM_RECEIPT")
        olddeps=old["local_dependencies"]
        need(before["pins"]==old["pins"] and before["external_oleans"]==old["external_oleans"] and before["external_imports"]==old["external_imports"] and before["external_mathlib_closure"]==old["external_mathlib_closure"],"PARENT_PINS")
        need(len(olddeps)==986 and set(before["local_dependencies"])-set(olddeps)=={PARENT} and all(before["local_dependencies"].get(k)==v for k,v in olddeps.items()),"PARENT_INPUT_IDENTITY")
        need(before["local_dependencies"][PARENT]=={"source":parent.SOURCE_SHA,"olean":prev.CUR_IMPORT_HASH},"PARENT_IMPORT_BYTES")
    save(out/"sandbox-replay.json",{"artifact":CUR_SB,"direct_axioms":ax,"full_mcp_axioms":ma,"mcp_axioms":mp,"direct_olean_sha256":CUR_DIRECT_HASH,"lake_import_olean_sha256":CUR_IMPORT_HASH,"stable_input_snapshots":3,"r1_failure_replayed":True,"r1_success_axioms_preserved":True,"parent_nested_failures_replayed":True,"parser_handoff":handoff,"lineage_files":replayed,"external_mathlib_closure":before["external_mathlib_closure"]})
    print("QI_V641_SANDBOX_REPLAY",len(ax),len(ma),len(mp),len(before["local_dependencies"]),flush=True)
    return sb,before,ax,mp,pr,old,grand_inputs,older,oldest,failed_plan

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
    prelean=replay_prelean_failure(out,c)
    sb,sandbox_inputs,sandbox_axioms,sandbox_mcp,pr,old,grand_inputs,older,oldest,failed_plan=replay_sandbox(root,candidate,out,c)
    r.BASE=BASE;r.TREE=TREE;r.PARENT=PARENT;r.PARENT_BLOB=parent.BLOB;r.PARENT_SOURCE_SHA=parent.SOURCE_SHA;r.EXTRA_IMPORTS=[]
    paths,external=recover_dependencies(root,out,old,grand_inputs,older,oldest,failed_plan)
    fresh={k:{"source":sha(v[0]),"olean":sha(v[1])} for k,v in sorted(paths.items())}
    olddeps=old["local_dependencies"]
    need(len(paths)==987 and len(olddeps)==986 and set(paths)-set(olddeps)=={PARENT} and all(fresh.get(k)==v for k,v in olddeps.items()),"PARENT_DEPENDENCY_IDENTITY")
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
    need(re.findall(r"(?m)^import (\S+)\s*$",txt)==[PARENT,PRECOMPOSITION],"CANDIDATE_IMPORTS")
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",without_comments_strings(txt)),"FORBIDDEN_TOKEN")
    ds=p.inventory(txt,641);names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==DECL_COUNT and sum(d["kind"]=="theorem" for d in ds)==THEOREM_COUNT and names==re.findall(r"(?m)^#print axioms ([sS]electedV641\w+)\s*$",txt),"DECLARATION_INVENTORY")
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
    receipt={"status":"QI_V641_R2_INDEPENDENT_LEAN_GREEN","canonical_head":BASE,"canonical_tree":TREE,"validation_head":os.environ["GITHUB_SHA"],"source":SOURCE,"source_blob":BLOB,"source_sha256":SOURCE_SHA,"source_line_count":SOURCE_LINES,"declaration_count":DECL_COUNT,"theorem_count":THEOREM_COUNT,"sandbox_head":CUR_SB["head"],"sandbox_tree":CUR_SB["tree"],"sandbox_artifact_sha256":CUR_SB["artifact_digest"],"fresh_independent_direct":True,"fresh_independent_lake_imports":True,"fresh_mcp_calls":0,"direct_audit_count":len(dr["axioms"]),"replayed_actual_mcp_audit_count":len(sandbox_mcp),"replayed_full_mcp_declaration_count":len(sandbox_axioms),"direct_seconds":dr["seconds"],"direct":dr,"lake_import":imp,"axioms":sandbox_axioms,"mcp_axioms":sandbox_mcp,"direct_olean_bytes_equal":True,"lake_import_olean_bytes_equal":True,"direct_olean_sha256":dh,"lake_import_olean_sha256":ih,"input_stable":True,"stable_input_snapshots_replayed":3,"parent_audit_count":len(ar),"parent_dependency_matches":len(olddeps),"local_dependency_count":len(paths),"reused_dependencies":dep["reused_count"],"rebuilt_dependencies":len(dep["affected"]),"external_oleans":before["external_oleans"],"external_mathlib_closure":before["external_mathlib_closure"],"parent_independent_evidence":PARENT_EVIDENCE,"parent_archive_bytes_verified":True,"parent_actual_mcp_receipts_replayed":37,"parent_full_mcp_declarations_replayed":47,"parent_nested_failures_replayed":True,"canonical_cache":CACHE,"error_warning_sorryAx":[0,0,0],"merge_authority":False,"scope":SCOPE,"staged_recovery":dep,"parser_handoff":sb["parser_handoff"]}
    for k,v in sb.items():
        if k.startswith(("inherited_","v634_r1_","v636_r1_","v636_r2_","v638_")) or k in ("historical_f125_concrete_transport","intrinsic_arbitrary_local_bicategory","arbitrary_endpoint_one_cell_descent","full_arbitrary_endpoint_hom_equivalence","arbitrary_endpoint_two_cell_descent","sitewise_factorization","strict_bicategory_isomorphism","both_strict_composites_identity","agrees_with_v639_descent","weak_bilimit","r1_failure","r1_failure_replayed","r1_success_axioms_preserved","r1_classification","exact_repair_occurrences","v561_precomposition_source_blob","global_and_intrinsic_local_strict_precomposition","localization_and_descent_naturality_squares","strict_factorization_equivalence","test_source_identity_and_composition_at_full_bicategory_level","non_strict_legs"):receipt[k]=v
    receipt["independent_prelean_failure"]=prelean
    save(out/"independent.json",receipt);print(json.dumps(receipt,sort_keys=True,ensure_ascii=False),flush=True)
    return 0
if __name__=="__main__":sys.exit(main())
