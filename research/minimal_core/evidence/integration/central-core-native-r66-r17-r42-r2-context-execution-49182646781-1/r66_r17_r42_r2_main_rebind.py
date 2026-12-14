"""R42 R2: exact prior failed-final-gate replay and main source-only rebind.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Do not erase R1 failure; no historical worker remeasurement or adoption claim.
"""
import hashlib,importlib.util,json,os,subprocess,sys,zipfile
from pathlib import Path,PurePosixPath
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
OLD_MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
NEW_MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
OLD_TREE="fd7a2f7f19b4857f0b241cd2b6847bf0c7d23aa3"
NEW_TREE="45d894f3884a0d18a457765c053859018ec0a15f"
ADDED="formal/Kuu/F112/PolygonNativeC60RootLocalContextChargeV6_82.lean"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
R1="0287d2380fdde1dbffbb9ed471bce11b8ef3e6bf"
R1_TREE="468ca414f3a04d55b2ddf5ff09987dc3a9d649c2"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r42-context-execution-49181261237-1"
EC="bc86c40afc0d8878bb6bdbd2620809ef5cdcc027"
ET="dc99217e9c91317596c3a9b690e12f3b47683a64"
ZIP="60fdcfd0cf66610840363c2a60ba6b6ef22e30875e0effe6f0fdf97ba3cea0dc"
BOOT="78ec4b42-7ee4-40c2-bd0d-81bed2424135"
RUNNER="GitHub Actions 1000449546"
def need(ok,label):
    if not ok:raise ValueError("R42-R2:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def git(*a):return subprocess.check_output(["git","-C",str(REPO),*a])
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n")
def main_delta(out):
    need(git("rev-parse",OLD_MAIN+"^{tree}").decode().strip()==OLD_TREE and git("rev-parse",NEW_MAIN+"^{tree}").decode().strip()==NEW_TREE,"main_trees")
    git("merge-base","--is-ancestor",OLD_MAIN,NEW_MAIN)
    need(git("diff","--no-renames","--name-status",OLD_MAIN,NEW_MAIN).decode().splitlines()==["A\t"+ADDED],"main_delta")
    need(git("rev-parse",NEW_MAIN+":"+ADDED).decode().strip()=="f0067cccc75a557372d0797242c1e30da01a43d5","main_added_blob")
    need(git("rev-parse",ROOT+"^{tree}").decode().strip()==TREE and git("rev-parse",R1+"^{tree}").decode().strip()==R1_TREE,"fixed_execution_roots")
    put(out,dict(status="R42_R2_MAIN_SOURCE_ONLY_REBIND",old_main=OLD_MAIN,new_main=NEW_MAIN,old_tree=OLD_TREE,new_tree=NEW_TREE,added_paths=[ADDED],fixed_native_root=ROOT,fixed_native_tree=TREE,prior_failure_retained=True,current_main_gate_unchanged=True,authority=False,adoption=False))
def replay(root,archive,scratch,out):
    need(archive.stat().st_size==1746338 and sha(archive.read_bytes())==ZIP,"R1_archive")
    need(git("rev-parse",EC+":"+E).decode().strip()==ET,"R1_tree")
    rb=(REPO/(E+"-final-audit/receipt.json")).read_bytes();fr=json.loads(rb)
    need(blob(rb)=="f3b2e2942dd0d31d11d8945d0493126f0c373be5" and fr["status"]=="R42_CONTEXT_EXECUTION_SANDBOX_FAILURE" and fr["observed_main"]==NEW_MAIN and fr["tested_head"]==R1 and fr["run_id"]=="49181261237" and fr["artifact_id"]=="16704093638" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]==EC and fr["evidence_tree"]==ET and fr["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success"),"R1_failed_final")
    fd=REPO/(E+"-final-audit")
    need(set(fr["files"])=={p.name for p in fd.iterdir() if p.is_file()}-{"receipt.json"} and all(sha((fd/n).read_bytes())==h for n,h in fr["files"].items()),"R1_final_bytes")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==503 and z.testzip() is None,"R1_members")
        r=z.read("receipt.json");rc=json.loads(r)
        need(blob(r)=="de441bffff5bfdb6133512c55e535b10ca2569c9" and rc["status"]=="R42_PREUPLOAD_FAILURE" and rc["observed_main"]==NEW_MAIN and rc["tested_head"]==R1 and rc["runner"]==RUNNER and rc["steps"]==dict(BIND="success",REPLAY="success",MEASURE="success",FEEDBACK="success"),"R1_main_obstruction")
        need(set(rc["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==h for n,h in rc["files"].items()),"R1_receipt_bytes")
        result=z.read("result.json");obs=z.read("actual-observation.json")
        need(blob(result)=="579a3227501e0c5c035cbb8df7ab72f950f37819" and blob(obs)=="ffe37869de7fbeeeefec60c757e551db7efdf7c1","R1_results")
        # Scratch replay only. Retain original bytes in archive and Git.
        scratch.mkdir()
        for name in names:
            p=PurePosixPath(name)
            need(not p.is_absolute() and all(t not in ("",".","..") for t in name.split("/")),"member_path")
            if name in ("result.json","actual-observation.json"):continue
            dest=scratch/name;dest.parent.mkdir(parents=True,exist_ok=True)
            with dest.open("xb") as f:f.write(z.read(name))
    src=HERE.with_name("r66_r17_r42_context_execution.py")
    need(blob(src.read_bytes())=="4f7d707b9b73043e383a50d75873dff5e63a93f4","R42_source")
    spec=importlib.util.spec_from_file_location("r42_r2_original",src);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
    m.finish(root,scratch)
    need((scratch/"result.json").read_bytes()==result and (scratch/"actual-observation.json").read_bytes()==obs,"R1_raw_replay_exact")
    x=json.loads(result);row=x["future_plan"]["scoped_row"]
    need(row["boot"]==BOOT and row["runner"]==RUNNER and x["actual_worker_trials"]==4 and x["semantic_members_per_worker"]==106 and x["future_plan"]["selected"]["mode"]=="optimized" and x["future_plan"]["global_action"]=="NO_CHANGE" and len(x["future_plan"]["updated_contexts"])==3 and len(x["future_plan"]["retained_contexts"])==9 and x["full_resident_accounting"]=="NO_DATA","R1_scope")
    boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    need(boot!=BOOT and os.environ["RUNNER_NAME"]!=RUNNER,"new_runner")
    put(out,dict(status="R42_R1_FAILURE_REPLAY_EXACT",prior_run="49181261237",prior_conclusion="failure",prior_receipt_status=rc["status"],prior_final_receipt_status=fr["status"],prior_main_gate_mismatch=True,prior_worker_result_sha256=sha(result),prior_observation_sha256=sha(obs),prior_zip_sha256=ZIP,prior_members=503,prior_receipt_hashes=502,prior_semantics_rederived=True,prior_observation_and_result_bytes_equal=True,prior_scope_feedback_rederived=True,prior_runner=RUNNER,prior_boot=BOOT,current_runner=os.environ["RUNNER_NAME"],current_boot=boot,prior_worker_trials_remeasured=False,authority=False,adoption=False,performance_certified=False))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="delta":main_delta(Path(a[0]))
    elif op=="replay":replay(*(Path(x).resolve() for x in a))
    else:raise ValueError("command")
