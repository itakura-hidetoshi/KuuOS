"""R58 independent R3: preserve failed R1 artifact, record pre-run R2 failure, and compare fresh replay. No authority or original certification inferred.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import sys

def bind():
    import hashlib,json,os,subprocess,sys,zipfile
    from pathlib import Path,PurePosixPath
    out=Path(sys.argv[2]); z=Path(sys.argv[3])
    def need(ok,label):
        if not ok: raise ValueError("R58-independent-R2:"+label)
    def sha(b):return hashlib.sha256(b).hexdigest()
    api=json.loads((out/"49273812568-run.json").read_bytes());job=json.loads((out/"49273812568-job.json").read_bytes())
    need(api["id"]==49273812568 and api["head_sha"]=="8d4d9e3e9675b14f6321f28366fef644a9aa1384" and api["status"]=="completed" and api["conclusion"]=="failure" and job["id"]==151598620024 and job["run_id"]==api["id"] and job["conclusion"]=="failure","r1_run")
    steps={t["name"]:t["conclusion"] for t in job["steps"]}
    need(steps["Independently reconstruct normalized Bellman values, common policies and exact retry convolution"]=="success" and steps["Persist successor or obstruction append-only"]=="failure" and steps["Run actions/upload-artifact@v6"]=="success" and steps["Re-download ZIP and compare exact Git bytes"]=="skipped" and steps["Persist final receipt"]=="skipped","r1_steps")
    raw=z.read_bytes()
    need(len(raw)==1067779 and sha(raw)=="feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1","r1_zip_digest")
    with zipfile.ZipFile(z) as f:
        rows=[i for i in f.infolist() if not i.is_dir()]
        names=[i.filename for i in rows]
        need(len(names)==len(set(names))==229 and all(not PurePosixPath(n).is_absolute() and ".." not in PurePosixPath(n).parts for n in names) and f.testzip() is None,"r1_archive")
        need("receipt.json" not in names and "r58-independent-result.json" in names,"r1_no_receipt")
        need(sha(f.read("r58-normal.json"))==sha(f.read("r58-optimized.json"))=="9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700" and sha(f.read("r58-input.json"))=="c83b4980bd91a7f68e50536a808901c60929c7c3daebf9afbeb2edd7add896c2","r1_report")
        a=json.loads(f.read("r58-independent-result.json"))
        need(a["status"]=="R58_INDEPENDENT_ROBUST_ACQUISITION_PASS" and a["run_id"]==api["id"] and a["sandbox"]==a["fresh"] and a["authority"] is a["execution_permission"] is False and a["prior_archives_reaudited"]==45,"r1_numerical")
        for p in (".github/workflows/central-core-native-r66-r17-r58-robust-acquisition-policy-independent.yml","research/minimal_core/integration/r66_r17_r58_robust_acquisition_policy_independent.py"):
            need(f.read(Path(p).name)==Path(p).read_bytes(),"r1_source:"+p)
        manifest={n:sha(f.read(n)) for n in sorted(names)}
    r2=json.loads((out/"49275041101-run.json").read_bytes())
    r2jobs=json.loads((out/"49275041101-jobs.json").read_bytes())
    r2artifacts=json.loads((out/"49275041101-artifacts.json").read_bytes())
    need(r2["id"]==49275041101 and r2["head_sha"]=="f4eaeb0bce94f538ad2b92049c23962bcd4f135e" and r2["status"]=="completed" and r2["conclusion"]=="failure" and r2jobs["total_count"]==0 and r2jobs["jobs"]==[] and r2artifacts["total_count"]==0 and r2artifacts["artifacts"]==[],"r2_pre_runner_failure")
    with (out/"r58-independent-r2-pre-run-obstruction.json").open("x") as f:
        json.dump(dict(status="R58_INDEPENDENT_R2_PRE_RUN_FAILURE",run_id=49275041101,head="f4eaeb0bce94f538ad2b92049c23962bcd4f135e",jobs=0,artifacts=0,root_cause_confirmed=False,possible_workflow_expression_interpolation=True,authority=False,execution_permission=False),f,sort_keys=True,indent=2);f.write("\n")
    old=Path(".github/workflows/central-core-native-r66-r17-r58-robust-acquisition-policy-independent.yml").read_text()
    new=Path(".github/workflows/central-core-native-r66-r17-r58-robust-acquisition-policy-independent-r3.yml").read_text()
    need(any('R58_INDEPENDENT: research/' in line for line in old.splitlines()) and any('R58_INDEPENDENT: ${{ steps.r58_independent.outcome }}' in line for line in old.splitlines()) and any('"$R58_INDEPENDENT" preupload' in line for line in old.splitlines()),"old_collision")
    # Reproduce the step-level override with harmless shell expansion.
    e=dict(os.environ,R58_INDEPENDENT="success",R58_ORACLE_PATH="research/minimal_core/integration/r66_r17_r58_robust_acquisition_policy_independent.py")
    oldarg=subprocess.check_output(["bash","-c",'printf "%s" "$R58_INDEPENDENT"'],env=e,text=True)
    fixedarg=subprocess.check_output(["bash","-c",'printf "%s" "$R58_ORACLE_PATH"'],env=e,text=True)
    need(oldarg=="success" and not Path(oldarg).is_file() and Path(fixedarg).is_file() and any('R58_ORACLE_PATH: research/' in line for line in new.splitlines()) and not any('"$R58_INDEPENDENT" preupload' in line for line in new.splitlines()),"variable_regression")
    with (out/"r58-independent-r1-failure.zip").open("xb") as h:h.write(raw)
    with (out/"r58-independent-r1-obstruction.json").open("x") as h:
        json.dump(dict(status="R58_INDEPENDENT_R1_PERSISTENCE_OBSTRUCTION_REPRODUCED",run_id=49273812568,artifact_id=16744661140,zip_sha256=sha(raw),zip_bytes=len(raw),files=manifest,crc_pass=True,original_git_persistence=False,original_final_receipt=False,old_argument=oldarg,repaired_argument=fixedarg,authority=False,execution_permission=False),h,sort_keys=True,indent=2);h.write("\n")

def compare():
    import json,sys,zipfile
    from pathlib import Path
    out=Path(sys.argv[2])
    def need(ok,label):
        if not ok:raise ValueError("R58-independent-R2:"+label)
    with zipfile.ZipFile(out/"r58-independent-r1-failure.zip") as f:old=json.loads(f.read("r58-independent-result.json"))
    new=json.loads((out/"r58-independent-result.json").read_bytes())
    scope=("run_id","runner","boot")
    need(all(old[k]!=new[k] for k in scope),"third_runner")
    need({k:v for k,v in old.items() if k not in scope}=={k:v for k,v in new.items() if k not in scope},"r1_fresh_numerical_agreement")
    with (out/"r58-independent-r1-replay-agreement.json").open("x") as f:
        json.dump(dict(status="R58_INDEPENDENT_R1_NUMERICAL_AGREEMENT",old_run=old["run_id"],new_run=new["run_id"],old_runner=old["runner"],new_runner=new["runner"],old_boot=old["boot"],new_boot=new["boot"],all_nonidentity_fields_equal=True,original_independent_receipt=False,authority=False,execution_permission=False),f,sort_keys=True,indent=2);f.write("\n")

if __name__ == '__main__':
    if len(sys.argv)==4 and sys.argv[1]=='bind':bind()
    elif len(sys.argv)==3 and sys.argv[1]=='compare':compare()
    else:raise ValueError('R58 independent R3: command')
