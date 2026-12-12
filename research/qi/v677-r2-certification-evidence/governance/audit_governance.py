"""Read-only byte audit of the completed v6.77 R2 Governance evidence."""
import hashlib,json,re,zipfile
from pathlib import Path,PurePosixPath

HERE=Path(__file__).resolve().parent
RUN=49000366677
HEAD="061b374c7460c0324cccee7ff75cf475def9ecfb"
BASE="0f1bc92f4460aec84d1265eb9a298633069d36a9"
MERGE="ed9d343430ca66d57a5d4174f9290db2b94f7139"
TREE="f0baa0e62b510d38c47a91c415c259fd613aab38"
MOD="KUOS.Architecture.QiC60StrictKuuContextualObstructionTransportV6_77"
NS="KUOS.Architecture.QiC60SharedEdgeV677."
SOURCE="formal/"+MOD.replace(".","/")+".lean"
SRC="9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0"
BLOB="2cdb1c975919eca35df1d7a5cb74a96a6f5d1b45"
EXPECTED_CHECKS={"lean-formal","kuu-independent-foundation","workflow-integrity"}
EXPECTED_JOBS={"Select impacted audit checks","Strict Lean formal validation",
               "Workflow consolidation integrity","Independent Kuu core and retained public proof API",
               "Governance gate and audit summary"}

def need(ok,label):
    if not ok:raise RuntimeError(label)

def read(p):return json.loads(Path(p).read_bytes())
def digest(b):return hashlib.sha256(b).hexdigest()

def main():
    data=read(HERE/"final-observations.json")
    r,jobs,arts=data["run"],data["jobs"],data["artifacts"]["artifacts"]
    need(r["id"]==RUN and r["head_sha"]==HEAD and r["status"]=="completed"
         and r["conclusion"]=="success" and r["run_attempt"]==1
         and r["path"]==".github/workflows/pr-governance-gate.yml"
         and r["event"]=="pull_request","FINAL_RUN")
    need(jobs["total_count"]==len(jobs["jobs"])==5
         and {v["name"] for v in jobs["jobs"]}==EXPECTED_JOBS
         and all(v["run_id"]==RUN and v["head_sha"]==HEAD and v["status"]=="completed"
                 and v["conclusion"]=="success" for v in jobs["jobs"]),"FIVE_JOBS")
    lean_job=next(v for v in jobs["jobs"] if v["name"]=="Strict Lean formal validation")
    steps={v["name"]:v for v in lean_job["steps"]}
    for name in ["Check out repository","Run selected Lean check",
                 "Verify committed dependency manifest remains canonical","Upload Lean receipt and log"]:
        need(steps[name]["status"]=="completed" and steps[name]["conclusion"]=="success","LEAN_STEP:"+name)
    tm=read(HERE/"test-merge-object.json")
    need(tm["sha"]==MERGE and tm["tree"]["sha"]==TREE
         and [v["sha"] for v in tm["parents"]]==[BASE,HEAD],"TEST_MERGE_OBJECT")
    src=(HERE/"test-merge-source.lean").read_bytes()
    need(digest(src)==SRC and hashlib.sha1(b"blob "+str(len(src)).encode()+b"\0"+src).hexdigest()==BLOB,
         "TEST_MERGE_SOURCE")
    expected=read(HERE/"independent-comparison-summary.json")
    need(expected["status"]=="R2_INDEPENDENT_BYTES_VERIFIED" and expected["source_sha256"]==SRC
         and expected["run"]==48997898075 and expected["artifact"]==16627009702
         and expected["archive_sha256"]=="4c4d4771802b2ec4cd8e9c6aa3c77b9f74d5ae898cb13c9a0fa8192698171ea4"
         and expected["head"]=="c059a9faa95149c573ce9528b1639ddbcc9604fe"
         and expected["declarations"]==12 and expected["theorems"]==11,"INDEPENDENT_AUDIT")
    artifact_bytes={};contents={}
    for a in arts:
        need(a["workflow_run"]["id"]==RUN and a["workflow_run"]["head_sha"]==HEAD
             and not a["expired"],"ARTIFACT_SCOPE")
        raw=(HERE/(str(a["id"])+".zip")).read_bytes();dg=digest(raw)
        need(len(raw)==a["size_in_bytes"] and a["digest"]=="sha256:"+dg,"ARTIFACT_BYTES")
        with zipfile.ZipFile(HERE/(str(a["id"])+".zip")) as z:
            nn=z.namelist();need(len(nn)==len(set(nn)) and z.testzip() is None,"ZIP_CRC")
            need(all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts for n in nn),"ZIP_PATHS")
            members={n:z.read(n) for n in nn}
            contents[a["name"]]=members
            artifact_bytes[str(a["id"])]=dict(name=a["name"],bytes=len(raw),sha256=dg,crc_entries=len(nn),
                 member_sha256={n:digest(b) for n,b in members.items()})
    need(len(contents)==len(arts)==5,"ARTIFACT_INVENTORY")
    selection_raw=contents[f"audit-selection-{RUN}-1"]["selection.json"]
    selection=json.loads(selection_raw);sd=digest(selection_raw)
    need(selection["changed_paths"]==[SOURCE] and selection["comparison_base"]==BASE
         and selection["comparison_head"]==HEAD and selection["comparison_mode"]=="full-pr"
         and selection["lean_required"] is True and selection["lean_targets"]==[MOD]
         and selection["lean_execution_targets"]==[MOD]
         and set(selection["direct_checks"])==EXPECTED_CHECKS
         and not selection["unknown_paths"] and not selection["unmapped_paths"]
         and not selection["full_audit_required"],"SOURCE_ONLY_SELECTION")
    receipts={}
    for c in EXPECTED_CHECKS:
        bag=contents[f"audit-check-{c}-{RUN}-1"]
        receipt=json.loads(bag[c+"/receipt.json"])
        need(receipt["check_id"]==c and receipt["status"]=="passed" and receipt["return_code"]==0
             and receipt["git_sha"]==MERGE and receipt["run_id"]==str(RUN)
             and receipt["run_attempt"]=="1" and receipt["selection_digest"]==sd
             and receipt["launch_error"] is None,"CHECK_RECEIPT:"+c)
        receipts[c]=receipt
    strict=["lake","-KleanArgs=-DwarningAsError=true","-KleanArgs=-DsorryAsError=true","build",MOD]
    need(receipts["lean-formal"]["command"]==strict,"STRICT_COMMAND")
    bag=contents[f"audit-check-lean-formal-{RUN}-1"]
    log=bag["lean-formal/check.log"].decode()
    pairs=re.findall(r"'"+re.escape(NS)+r"(selectedV677\w+)' (?:does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log)
    need(len(pairs)==12 and len({n for n,a in pairs})==12,"TWELVE_AXIOM_OUTPUTS")
    axes={n:sorted(x.strip() for x in a.split(",") if x.strip()) for n,a in pairs}
    need(axes==expected["exact_axiom_sets"] and all(set(v)<={"Classical.choice","Quot.sound","propext"}
         for v in axes.values()),"INDEPENDENT_AXIOMS_EQUAL")
    diagnostics=re.findall(r"(?im)^.*(?:(?:error|warning)(?:\([^)]*\))?:|PANIC at).*$",log)
    need(not diagnostics and not any("sorryAx" in v for v in axes.values()),"ZERO_PROOF_DIAGNOSTICS")
    need("Build completed successfully" in log,"LEAN_BUILD_COMPLETED")
    overlay=None
    if "lean-formal/base-overlay.json" in bag:
        overlay=json.loads(bag["lean-formal/base-overlay.json"])
        need(overlay["status"]=="VERIFIED_BASE_OVERLAY_RESTORED" and overlay["base"]==BASE
             and overlay["head"]==HEAD and overlay["merge"]==MERGE and overlay["merge_tree"]==TREE
             and overlay["new_lean_paths"]==[SOURCE] and overlay["strict_lean_still_required"]
             and not overlay["proof_authority"] and not overlay["ci_authority"],"EXACT_BASE_OVERLAY")
    summary=json.loads(contents[f"audit-summary-{RUN}-1"]["audit-summary.json"])
    need(summary["status"]=="passed" and set(summary["expected_checks"])==EXPECTED_CHECKS
         and summary["changed_paths"]==[SOURCE] and not summary["missing_receipts"]
         and not summary["failed_checks"] and not summary["workflow_failures"]
         and not summary["unknown_paths"] and not summary["unmapped_paths"],"FINAL_SUMMARY")
    for row in summary["check_results"]:
        c=row["check_id"]
        need(c in receipts and row["status"]=="passed" and row["return_code"]==0
             and row["input_digest"]==receipts[c]["input_digest"],"SUMMARY_RECEIPT:"+c)
    joblog=(HERE/"strict-lean-job.log").read_text()
    need(MERGE in joblog and "-DwarningAsError=true" in joblog
         and "-DsorryAsError=true" in joblog and MOD in joblog,"ACTUAL_JOB_CHECKOUT_COMMAND")
    result=dict(status="V677_R2_CURRENT_BASE_GOVERNANCE_BYTES_VERIFIED",run=RUN,pr=3761,head=HEAD,
         base=BASE,test_merge=MERGE,test_merge_tree=TREE,source_blob=BLOB,source_sha256=SRC,
         all_jobs_success=5,jobs={v["name"]:v["id"] for v in jobs["jobs"]},
         source_only=True,selected_module=MOD,selection_sha256=sd,strict_command=strict,
         new_declaration_axioms=12,individual_theorems_from_independent=11,parent_declarations_from_independent=540,
         axioms_equal_independent=True,exact_axiom_sets=axes,errors=0,warnings=0,sorryAx=0,
         lean_seconds=receipts["lean-formal"]["duration_seconds"],
         strict_job_log_sha256=digest(joblog.encode()),artifacts=artifact_bytes,base_overlay=overlay,
         scope="Downloaded current-base Governance artifacts and saved raw job log; no local Lean rerun",
         main_reobservation_still_required_before_merge=True,merge_performed=False)
    dest=HERE/"summary.json"
    with dest.open("x") as f:json.dump(result,f,indent=2,sort_keys=True);f.write("\n")
    print(json.dumps({k:v for k,v in result.items() if k not in {"artifacts","base_overlay","exact_axiom_sets"}},indent=2))

if __name__=="__main__":main()
