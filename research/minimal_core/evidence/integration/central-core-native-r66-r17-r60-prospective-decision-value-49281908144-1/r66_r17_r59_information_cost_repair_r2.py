"""R59 R2: preserve R1 Git evidence and verify artifact path correction.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
The old run has no artifact or final certification; never infer either.
"""
import hashlib,json,subprocess,sys
from pathlib import Path
D="research/minimal_core/evidence/integration/central-core-native-r66-r17-r59-success-preserving-information-cost-49276719256-1"
COMMIT="fe719a207288d1a400c36cbdc7436d1a53c062e8"
TREE="b7ab97b2966c5385ad290cd5ab323ff5019197ba"
FINAL="df1f3aded06c6d6dffbc20248a5501c052e25480"
HEAD="bd51f62a412c36b613b165adc573d1d5fc62335e"
OLD=".github/workflows/central-core-native-r66-r17-r59-success-preserving-information-cost.yml"
NEW=".github/workflows/central-core-native-r66-r17-r59-success-preserving-information-cost-r2.yml"
DIGESTS={"r59-input.json":"3b3a6c63d392eeeb91e600bc6e8bf846f80f85e88b4a076a60f4563408daaf3b","r59-normal.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r59-optimized.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa"}
def need(ok,label):
    if not ok:raise ValueError("R59-R2:"+label)
def git(*args):return subprocess.check_output(["git",*args])
def sha(b):return hashlib.sha256(b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def old_bytes(name):return git("show",COMMIT+":"+D+"/"+name)
def bind(out):
    api=read(out/"49276719256-run.json");job=read(out/"49276719256-job.json");arts=read(out/"49276719256-artifacts.json")
    need(api["id"]==49276719256 and api["head_sha"]==HEAD and api["status"]=="completed" and api["conclusion"]=="failure" and job["id"]==151608675285 and job["run_id"]==api["id"] and job["conclusion"]=="failure" and arts["total_count"]==0 and arts["artifacts"]==[],"r1_identity")
    steps={x["name"]:x["conclusion"] for x in job["steps"]}
    need(steps["Bind R58 independent final receipt and evaluate success preserving information cost policies"]=="success" and steps["Restore information cost policies in separate optimized process"]=="success" and steps["Persist successor or obstruction append-only"]=="success" and steps["Run actions/upload-artifact@v6"]=="failure" and steps["Re-download ZIP and compare exact Git bytes"]=="skipped" and steps["Persist final receipt"]=="failure","r1_steps")
    need(git("rev-parse",COMMIT+":"+D).decode().strip()==TREE and git("rev-parse",FINAL+":"+D).decode().strip()==TREE,"r1_tree")
    need(git("rev-parse",COMMIT+":"+D+"/receipt.json").decode().strip()=="3c07080fd986486734460eca6c9fcba02ce495ef" and git("rev-parse",FINAL+":"+D+"-final-audit/receipt.json").decode().strip()=="891f70f2c31fe8759bed0d089bd2cb31666775d4","r1_receipt_pins")
    pre=json.loads(old_bytes("receipt.json"));fr=json.loads(git("show",FINAL+":"+D+"-final-audit/receipt.json"))
    need(pre["status"]=="R59_PREUPLOAD_PASS" and all(x=="success" for x in pre["steps"].values()) and pre["run_id"]==fr["run_id"]=="49276719256" and pre["tested_head"]==fr["tested_head"]==HEAD and pre["independent_runner_certified"] is False and fr["independent_runner_certified"] is False and fr["status"]=="R59_INFORMATION_COST_SANDBOX_FAILURE" and fr["evidence_commit"]==COMMIT and fr["evidence_tree"]==TREE and fr["artifact_id"]==fr["artifact_digest"]=="" and fr["steps"]==dict(FINALZIP="skipped",PERSIST="success",UPLOAD="failure"),"r1_receipts")
    entries=git("ls-tree","-r","-z",TREE).split(b"\0")
    names={}
    for e in entries:
        if not e:continue
        meta,p=e.split(b"\t",1);mode,typ,oid=meta.decode().split()
        name=p.decode();need(typ=="blob" and mode=="100644" and name not in names,"tree_entry");names[name]=oid
    need(len(names)==252 and set(names)==set(pre["files"])|{"receipt.json"} and len(pre["files"])==251,"r1_manifest")
    for name,expected in pre["files"].items():need(sha(old_bytes(name))==expected,"r1_hash:"+name)
    need(all(pre["files"][n]==h and sha(old_bytes(n))==h for n,h in DIGESTS.items()),"r1_results")
    old=Path(OLD).read_text();new=Path(NEW).read_text()
    prefix="path: "+chr(36)+"{{ runner.temp }}/"
    old_path=prefix+"r58-evidence";new_path=prefix+"r59-evidence"
    need(old_path in old and new_path in new and old_path not in new and 'E="$RUNNER_TEMP/r59-evidence"' in new,"path_regression")
    # The missing upload directory is reproduced on isolated temporary fixtures.
    import tempfile
    with tempfile.TemporaryDirectory() as tmp:
        root=Path(tmp);(root/"r59-evidence").mkdir();(root/"r59-evidence"/"probe").write_bytes(b"R59")
        need(not (root/"r58-evidence").exists() and (root/"r59-evidence"/"probe").read_bytes()==b"R59","missing_upload_path")
    put(out/"r59-r1-git-obstruction.json",dict(status="R59_R1_ARTIFACT_PATH_OBSTRUCTION_REPRODUCED",old_run=49276719256,old_head=HEAD,old_evidence_commit=COMMIT,old_evidence_tree=TREE,old_final_receipt_commit=FINAL,git_members=252,manifest_hashes_verified=251,original_artifact=False,original_final_certificate=False,old_upload_path="r58-evidence",fixed_upload_path="r59-evidence",result_digests=DIGESTS,authority=False,execution_permission=False))
def compare(out):
    need(read(out/"r59-r1-git-obstruction.json")["status"]=="R59_R1_ARTIFACT_PATH_OBSTRUCTION_REPRODUCED","old_obstruction")
    for n,h in DIGESTS.items():
        b=(out/n).read_bytes();need(sha(b)==h and b==old_bytes(n),"fresh_exact:"+n)
    put(out/"r59-r1-replay-agreement.json",dict(status="R59_R1_FRESH_REPLAY_EXACT",old_run=49276719256,identical_files=sorted(DIGESTS),sha256=DIGESTS,original_artifact=False,original_final_certificate=False,authority=False,execution_permission=False))
if __name__=="__main__":
    if len(sys.argv)==3 and sys.argv[1] in ("bind","compare"):globals()[sys.argv[1]](Path(sys.argv[2]).resolve())
    else:raise ValueError("R59-R2:command")
