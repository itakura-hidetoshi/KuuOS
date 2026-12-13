#!/usr/bin/env python3
"""Distinct-runner certification of the immutable v6.79 R2 derived bridge.
Reuse exact audited R2 evaluator, not previous Lean results. No merge authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib, json, os, subprocess, sys, tempfile
from pathlib import Path

from qi_v679_candidate_sandbox_r2 import (
    BASE,TREE,CACHE_BASE,NO_AUTHORITY,AX,NAME,NS,SOURCE,TARGET,PAYLOAD,
    R1_CANDIDATE_SHA,R1_CANDIDATE_BLOB,PREFLIGHT_RECEIPT,ENLARGED_SHA,
    need,sha,jd,blob,read,save,write,git,
)
import qi_v679_candidate_sandbox_r2 as fixed

SANDBOX_HEAD="17e91d261f64af39ed004ca15499b8118688d75a"
SANDBOX_TREE="38ace77ef5cb1b50fd5656302b5f788c37a56474"
SANDBOX_SCRIPT="5cc24b50019ca579ea9aac243e9fef4cbca4d523"
SANDBOX_RUN=49077458235
SANDBOX_JOB=150964633101
SANDBOX_RUNNER=1000449396
SANDBOX_ARTIFACT=16661332449
SANDBOX_SHA="6ee310451f8fad0c716a6367a4a5d220a1311cf756abd991f3473c798082f090"
SANDBOX_RECEIPT_SHA="bdf9b9b40ac7e73ffbb34a09a7ac29070c20e8901536c92ecf8fe41610c5bb4e"
PATCH_SHA="f4cc092963a4d828c6dc82e0a251efedabe05dfefb59ee3c82415c07fcf3d66e"
P="qi-v679-candidate-sandbox-r2/"
T=Path(os.environ["RUNNER_TEMP"])
OUT=T/"qi-v679-candidate-independent-r2"
E=fixed.E
AXES={NAME:["Classical.choice","Quot.sound","propext"]}

def current_binding(root,proposal):
    need(git(root,"rev-parse","HEAD")==BASE and git(root,"rev-parse","HEAD^{tree}")==TREE
         and git(root,"diff","--name-status",CACHE_BASE,BASE)=="M\tAGENTS.md"
         and not git(root,"status","--porcelain","--untracked-files=no")
         and not (root/SOURCE).exists(),"fixed canonical source")
    need(read(E/"main-ref.json")["object"]["sha"]==BASE,"live main unchanged")
    pr=read(E/"protected-pr.json")
    need(pr["number"]==1558 and pr["state"]=="open" and pr["draft"] is True
         and pr["head"]["sha"]=="3a09839782ea82661ddbf8e13a0fd08e893079b4","protected PR")
    need(git(proposal,"rev-parse",SANDBOX_HEAD+"^{tree}")==SANDBOX_TREE
         and blob((proposal/"scripts/qi_v679_candidate_sandbox_r2.py").read_bytes())==SANDBOX_SCRIPT,
         "exact successful Sandbox evaluator")
    need(set(git(proposal,"diff","--name-status",SANDBOX_HEAD,"HEAD").splitlines())==
         {"A\tscripts/qi_v679_candidate_independent_r2.py",
          "A\t.github/workflows/qi-v679-candidate-independent-r2.yml",
          "A\tresearch/qi/v679-r2-sandbox-publication-audit.json"},"independent append-only scope")
    r=read(E/"current-run.json");js=read(E/"current-jobs.json")
    need(r["id"]==int(os.environ["GITHUB_RUN_ID"]) and r["id"]!=SANDBOX_RUN
         and r["head_sha"]==os.environ["GITHUB_SHA"]==git(proposal,"rev-parse","HEAD")
         and r["status"]=="in_progress" and r["run_attempt"]==int(os.environ["GITHUB_RUN_ATTEMPT"])
         and len(js["jobs"])==1,"actual current independent run")
    j=js["jobs"][0]
    need(j["name"]=="independent" and j["run_id"]==r["id"] and j["head_sha"]==r["head_sha"]
         and j["run_attempt"]==r["run_attempt"] and j["status"]=="in_progress"
         and type(j["runner_id"]) is int and j["runner_id"]>0 and j["runner_id"]!=SANDBOX_RUNNER,
         "distinct actual independent runner")
    result=dict(sandbox_run=SANDBOX_RUN,sandbox_job=SANDBOX_JOB,sandbox_runner=SANDBOX_RUNNER,
        independent_run=r["id"],independent_job=j["id"],independent_runner=j["runner_id"],
        independent_head=r["head_sha"],independent_attempt=r["run_attempt"],distinct=True)
    save(OUT/"runner-binding.json",result)
    return result

def audit_sandbox(root,proposal):
    # Extend the retrieval table only; immutable R2 proof/evaluation functions
    # are reused without changing their predicates or the canonical checkout.
    fixed.PINS=dict(fixed.PINS,sandbox=dict(run=SANDBOX_RUN,job=SANDBOX_JOB,runner=SANDBOX_RUNNER,
        head=SANDBOX_HEAD,artifact=SANDBOX_ARTIFACT,size=20575206,sha256=SANDBOX_SHA,count=151,conclusion="success"))
    m,a=fixed.archive("sandbox")
    J=lambda n:json.loads(m[P+n])
    c=J("sandbox.json")
    need(sha(m[P+"sandbox.json"])==SANDBOX_RECEIPT_SHA
         and c["status"]=="QI_V679_ISISO_WEIGHT_R2_SANDBOX_GREEN"
         and c["runner"]==dict(attempt=1,head=SANDBOX_HEAD,job=SANDBOX_JOB,run=SANDBOX_RUN,runner=SANDBOX_RUNNER)
         and c["source_head"]==BASE and c["source_tree"]==TREE
         and c["preflight_receipt_digest"]==PREFLIGHT_RECEIPT
         and c["source_sha256"]==R1_CANDIDATE_SHA and c["source_blob"]==R1_CANDIDATE_BLOB
         and c["candidate_bytes_unchanged"] and c["r1_failure_reassessed"] and c["codeai_admitted"]
         and c["input_stable"] and c["parent_declarations"]==554 and c["declarations"]==c["theorems"]==1
         and c["restored_absent_only"]==74 and c["lean_errors"]==c["lean_warnings"]==c["sorryAx"]==0
         and not c["independent_ci"] and not c["proof_certified"]
         and all(c[k] is False for k in NO_AUTHORITY),"exact scoped Sandbox receipt")
    adm=J("codeai/candidate-admission-receipt.json")
    need(adm==c["admission"] and adm["status"]=="QI_V679_ISISO_R2_CODEAI_ADMITTED_NOT_CERTIFIED"
         and adm["candidate_path"]==TARGET and adm["research_candidate_admission"]
         and adm["saved_patch_reapplied_exactly"] and adm["canonical_source_unchanged"]
         and adm["source_sha256"]==R1_CANDIDATE_SHA and adm["patch_sha256"]==PATCH_SHA
         and adm["provider_calls"]==1 and not adm["external_model_called"] and not adm["proof_certified"],
         "exact saved original CodeAI admission")
    raw=m[P+"candidate-source.lean"]
    need(raw==m[P+"authored-proposal.lean"]==m[P+"codeai/admitted-candidate.lean"]==(proposal/PAYLOAD).read_bytes()
         and sha(raw)==R1_CANDIDATE_SHA and blob(raw)==R1_CANDIDATE_BLOB,"exact admitted authored source")
    patch=m[P+"codeai/candidate.patch"]
    need(sha(patch)==PATCH_SHA,"fixed saved patch")
    p=OUT/"sandbox-saved-candidate.patch";write(p,patch)
    with tempfile.TemporaryDirectory(prefix="qi-v679-independent-reapply-",dir=OUT.parent) as d:
        subprocess.run(["git","-C",d,"init","-q"],check=True)
        subprocess.run(["git","-C",d,"apply","--check",str(p)],check=True)
        subprocess.run(["git","-C",d,"apply",str(p)],check=True)
        work=Path(d)
        touched=[f.relative_to(work).as_posix() for f in work.rglob("*")
                 if f.is_file() and ".git" not in f.relative_to(work).parts]
        need(touched==[TARGET] and (work/SOURCE).read_bytes()==raw,"actual saved patch reproduction")
    need(all(c[k]==J(n) and c[k]["passed"] for k,n in
         (("mcp","mcp-source.json"),("direct","direct.json"),("lake","lake.json"),("mcp_import","mcp-import.json")))
         and c["mcp"]["axioms"]==c["direct"]["axioms"]==c["lake"]["axioms"]==c["mcp_import"]["theorems"]==AXES,
         "all Sandbox evaluators agree")
    from qi_v657_r4_codeai_sandbox import structured,audit,good,normalized,module_path
    full=structured(J("mcp-full.json"));iv=structured(J("mcp-theorem-00.json"));di=structured(J("mcp-import-diagnostics.json"))
    for q in (full,di):
        need(q["success"] and not q["partial"] and not q["timed_out"] and not q["failed_dependencies"]
             and all(x["severity"] not in ("error","warning") for x in q["items"]),"actual raw MCP diagnostics")
    axes,issues=audit("\n".join(x["message"] for x in full["items"]),NS,[NAME])
    need(axes==AXES and good(issues) and normalized(iv["axioms"])==AXES[NAME] and iv["warnings"]==[],
         "raw full and individual MCP axiom observations")
    for n in ("direct.log","lake-import.log"):
        aa,iss=audit(m[P+n].decode("utf-8"),NS,[NAME])
        need(aa==AXES and good(iss),"raw compiler axiom observation:"+n)
    need(sha(m[P+"candidate.olean"])==c["direct"]["olean_sha256"]
         and sha(m[P+"import.olean"])==c["lake"]["olean_sha256"]==c["mcp_import"]["import_olean_sha256"],
         "actual Sandbox olean bytes")
    inp=m[P+"inputs-before.json"]
    need(sha(inp)==ENLARGED_SHA and inp==m[P+"inputs-after-mcp.json"]==m[P+"inputs-after-direct.json"]
         and J("after-mcp-differences.json")==J("after-direct-differences.json")==[],"exact stable input bytes")
    want=json.loads(inp)
    recovery=J("dependency-recovery.json")
    need(len(recovery["restored"])==74 and recovery["overwrites"]==recovery["rebuilds_invoked"]==0
         and all(sha(m[P+"dependency-capsule/"+str(module_path(k))])==v["sha256"]==want["local"][k]["olean"]
                 and v["source_sha256"]==want["local"][k]["source"] for k,v in recovery["restored"].items()),
         "74 exact dependency capsules")
    parent=J("parent-audit.json")
    need(parent["passed"] and parent["declarations"]==554 and sum(len(x["axioms"]) for x in parent["results"].values())==554
         and all(x["passed"] and all(set(v)<=AX for v in x["axioms"].values()) for x in parent["results"].values()),
         "554 inherited axiom audit")
    save(OUT/"sandbox-published-receipt.json",c)
    save(OUT/"sandbox-byte-comparison-plan.json",dict(archive_sha256=SANDBOX_SHA,receipt_sha256=SANDBOX_RECEIPT_SHA,
         exact_candidate_source_sha256=sha(raw),saved_patch_reapplied=True,crc_count=151,
         all_capsules_verified=74,parent_declarations=554,source_axioms=AXES,
         original_sandbox_proof_authority=False,**NO_AUTHORITY))
    return m,a,c,raw

def main(root,proposal):
    OUT.mkdir(parents=True,exist_ok=False)
    fixed.OUT=OUT
    receipt=dict(status="HOLD",source_head=BASE,source_tree=TREE,independent_ci=False,
                 codeai_admitted=False,proof_certified=False,**NO_AUTHORITY)
    try:
        binding=current_binding(root,proposal);receipt["runner"]=binding
        # Verify both fixed helpers against their independently audited blobs
        # before loading the exact real-MCP helper used by the Sandbox.
        h=fixed.H
        need(blob((h/"qi_v657_r4_codeai_sandbox.py").read_bytes())=="7263ad0af7e5143feb5c15518a8086d27648c65e"
             and blob((h/"original-v663.py").read_bytes())=="5f66e7d39ef9495dfe9566c6ebd8f3149a985f1b"
             and (h/"qi_v679_mcp_helper.py").read_text()==(h/"original-v663.py").read_text().replace("V663","V679").replace("v663","v679"),
             "exact historical helper bytes")
        sys.path.insert(0,str(h))
        sandbox,sa,cert,raw=audit_sandbox(root,proposal)
        receipt.update(sandbox_run=SANDBOX_RUN,sandbox_artifact=SANDBOX_ARTIFACT,
            sandbox_sha256=SANDBOX_SHA,sandbox_receipt_sha256=SANDBOX_RECEIPT_SHA,
            source_sha256=sha(raw),source_blob=blob(raw),preflight_receipt_digest=PREFLIGHT_RECEIPT)
        m,a=fixed.archive("preflight");parent,pa=fixed.archive("parent")
        failed_pre,fa=fixed.archive("failed-preflight");failed,failed_audit=fixed.archive("failed-sandbox")
        p=fixed.validate_preflight(m,failed_pre)
        repair=fixed.reassess_failed_sandbox(root,proposal,raw,failed)
        need(repair==json.loads(sandbox[P+"r1-failure-reassessment.json"]),"exact R1 failure reassessment")
        receipt["r1_failure_reassessed"]=True;receipt["candidate_bytes_unchanged"]=True
        write(OUT/"authored-proposal.lean",raw)
        receipt["admission"]=fixed.admit(root,proposal,raw,m,p,dict(preflight=a,parent=pa,
            failed_preflight=fa,failed_sandbox=failed_audit,r1_repair=repair,published_sandbox=sa))
        receipt["codeai_admitted"]=True
        need((OUT/"codeai/candidate.patch").read_bytes()==sandbox[P+"codeai/candidate.patch"]
             and receipt["admission"]["source_sha256"]==R1_CANDIDATE_SHA
             and receipt["admission"]["generation_request_digest"]!=cert["admission"]["generation_request_digest"],
             "fresh independent CodeAI request, identical candidate patch")
        fixed.evaluate(root,raw,parent,receipt)
        # The reused evaluator's local success is not yet independent GREEN.
        receipt["status"]="HOLD"
        exact=["candidate-source.lean","authored-proposal.lean","codeai/admitted-candidate.lean",
               "codeai/candidate.patch","inventory.json","inputs-before.json","inputs-after-mcp.json",
               "inputs-after-direct.json","after-mcp-differences.json","after-direct-differences.json",
               "r1-failure-reassessment.json","parent-all.lean","import-audit.lean"]
        matches={}
        for n in exact:
            b=(OUT/n).read_bytes()
            need(b==sandbox[P+n],"independent required exact bytes:"+n)
            matches[n]=sha(b)
        origparent=json.loads(sandbox[P+"parent-audit.json"]);curparent=read(OUT/"parent-audit.json")
        need(curparent["results"]==origparent["results"] and curparent["declarations"]==554 and curparent["passed"],
             "all inherited axiom sets independently equal")
        oldrec=json.loads(sandbox[P+"dependency-recovery.json"]);newrec=read(OUT/"dependency-recovery.json")
        need(oldrec==newrec and len(newrec["restored"])==74,"exact dependency restoration")
        for module in newrec["restored"]:
            n="dependency-capsule/"+module.replace(".","/")+".olean"
            need((OUT/n).read_bytes()==sandbox[P+n],"independent capsule:"+module)
        need(receipt["mcp"]["axioms"]==receipt["direct"]["axioms"]==receipt["lake"]["axioms"]==
             receipt["mcp_import"]["theorems"]==cert["mcp"]["axioms"]==AXES
             and receipt["input_stable"] and receipt["lean_errors"]==receipt["lean_warnings"]==receipt["sorryAx"]==0,
             "required independent standard axiom agreement")
        compiler=dict(axiom_set_equality_required=True,
            direct_olean_equal=receipt["direct"]["olean_sha256"]==cert["direct"]["olean_sha256"],
            import_olean_equal=receipt["lake"]["olean_sha256"]==cert["lake"]["olean_sha256"],
            sandbox_direct_sha256=cert["direct"]["olean_sha256"],independent_direct_sha256=receipt["direct"]["olean_sha256"],
            sandbox_import_sha256=cert["lake"]["olean_sha256"],independent_import_sha256=receipt["lake"]["olean_sha256"],
            olean_byte_equality_required=False)
        save(OUT/"compiler-output-comparison.json",compiler)
        checks=dict(published_sandbox_actual_bytes=True,distinct_actual_runner=True,
            exact_authored_source=True,saved_patch_reapplied=True,fresh_codeai_admission=True,
            historical_r1_failure_reassessed=True,exact_certified_input_map=True,exact_capsules=True,
            parent_554_axiom_sets_equal=True,real_full_source_mcp=True,direct_lean=True,lake_and_import=True,
            individual_mcp_axiom_sets_equal=True,inputs_stable=True)
        receipt.update(status="QI_V679_ISISO_WEIGHT_R2_INDEPENDENT_LEAN_GREEN",independent_ci=True,
            proof_certified=True,independent_checks=checks,exact_member_sha256=matches,
            compiler_output_comparison=compiler,mathematical_source_regenerated=False,
            original_sandbox_unchanged=True,**NO_AUTHORITY)
        print("QI_V679_INDEPENDENT",json.dumps(receipt,sort_keys=True),flush=True)
    except Exception as exc:
        receipt.update(status="HOLD",independent_ci=False,proof_certified=False,obstruction=repr(exc))
        print("QI_V679_INDEPENDENT_HOLD",repr(exc),flush=True);raise
    finally:
        save(OUT/"independent.json",receipt)

if __name__=="__main__":
    main(*(Path(p).resolve() for p in sys.argv[1:3]))
