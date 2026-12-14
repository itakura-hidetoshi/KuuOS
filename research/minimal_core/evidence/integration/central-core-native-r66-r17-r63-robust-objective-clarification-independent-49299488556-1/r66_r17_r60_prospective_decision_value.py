"""R60 certified parent binding, replay, append-only Sandbox receipt.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r59-success-preserving-information-cost-independent-49279798376-1"
ZIP="995c5729d6daf5a9ba7ee39ffd18f1e6c110e72a069bda8d214b09ae27d0803d"
IR="5227eaa8958ef1f90521ecb17a5244b7b4dccca7aa272ff8609b251a18e6f138"
FILES={"r59-input.json":"3b3a6c63d392eeeb91e600bc6e8bf846f80f85e88b4a076a60f4563408daaf3b","r59-normal.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r59-optimized.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r58-normal.json":"9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700","r57-normal.json":"0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab","r56-normal.json":"1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37","r59-r1-replay-agreement.json":"9fd6d20fd8a5052621b59dcc5ef6ccc45a984a31605f3056ab89ee1b7867c707","r59-r1-git-obstruction.json":"cea88a19cc882687344317bd1da104c8c8401fa197a5aaa1a7e1690221522556","r58-independent-r1-failure.zip":"feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"}
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT","R59_POLICY","R59_RESTORE","R59_INDEPENDENT","R60_POLICY","R60_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R60:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r59_success_preserving_information_cost_independent.py","fa66a08d9da2522e1bf87cca47990acb655c11a3","r60_a59")
def core():return load("runtime/kuuos_native_active_self_organization_prospective_value_v0_21.py",None,"r60_core")
def bind(z,out):
    a=oracle();c=core();pre=a.oracle().parent_oracle().archive_oracle().archive(z,2317946,265,ZIP,"ddb32d1c50ca29cb53e89cf76ac6a31e80e2e5d7")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="b937ce0f184bdb17265f968f832f9f7e1d6a7c7b" and blob(ap.read_bytes())=="2f344ca95e3ac6f8d78c9305b2e36ca02cbde56b" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49279798376-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R59_INFORMATION_COST_INDEPENDENT_PASS" and fr["run_id"]=="49279798376" and fr["tested_head"]=="02a52c86d7010a6143062a781c15b97e4ac3b4a5" and fr["artifact_id"]=="16746788618" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="8c73f27e9742837ae8c42666ab97fa9be157e990" and fr["evidence_tree"]=="b136fbf59874f83bade00f9ebda86ea9c6b8eb82" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49279798376-run.json");need(api["id"]==49279798376 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r59-independent-result.json");old=a.final_gate(pre,ib,aa,fr["steps"],scope)
        need(blob(ib)=="d5dac78645dc95495a7481a78a01022f522537c5" and sha(ib)==IR==fr["independent_result_sha256"],"parent_result")
        for n,h in FILES.items():need(sha(f.read(n))==h and pre["files"][n]==h and f.read(n)==(out/n).read_bytes(),"parent_file:"+n)
    now=read(out/"r59-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_independent")
    need(now["fresh"]["memory_head"]==c.JOIN and now["fresh"]["checkpoint_digest"]==c.CHECKPOINT,"memory")
    need(read(out/"r59-r1-git-obstruction.json")["manifest_hashes_verified"]==251 and read(out/"r59-r1-replay-agreement.json")["original_final_certificate"] is False,"retained_obstruction")
    put(out/"r60-input.json",dict(schema="r60-prospective-decision-value-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(read(out/"r59-normal.json")),parent_summary_digest=c.dig(old["fresh"]),parent_file_sha256=FILES,parent_independent_result_sha256=IR,parent_final_receipt_blob="b937ce0f184bdb17265f968f832f9f7e1d6a7c7b",prior_git_archives=48,raw_failure_artifacts=1))
def replay(out,dst):
    x=read(out/"r60-input.json");c=core();a=oracle()
    need(x["parent_file_sha256"]==FILES and all(sha((out/n).read_bytes())==h for n,h in FILES.items()) and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blob"]=="b937ce0f184bdb17265f968f832f9f7e1d6a7c7b","binding")
    r,p,q,g,ir=(read(out/n) for n in ("r59-normal.json","r58-normal.json","r57-normal.json","r56-normal.json","r59-independent-result.json"))
    v=c.evaluate(x,r,p,q,g,ir,a)
    for label,xx,rr in (("memory",dict(x,memory_head="0"*64),r),("authority",x,dict(r,authority=True)),("calibration",x,dict(r,actual_probability_model="CALIBRATED")),("archive",dict(x,prior_git_archives=47),r)):
        try:c.evaluate(xx,rr,p,q,g,ir,a)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r60-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R60_CONDITIONAL_PROSPECTIVE_DECISION_VALUE" and r.get("policy_cases")==972 and r.get("reference_policy_checks")==756 and r.get("new_policy_checks")==216 and os.environ["OBSERVED_MAIN"]==MAIN and p.read_bytes()==(out/"r60-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R60_PREUPLOAD_PASS" if ok else "R60_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R60_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r60-normal.json"]==pre["files"]["r60-optimized.json"]==sha(rb) and all(pre["files"][n]==h for n,h in FILES.items()),"result_binding")
    r=json.loads(rb);c=core()
    need(r["status"]=="R60_CONDITIONAL_PROSPECTIVE_DECISION_VALUE" and r["schema"]=="r60-prospective-decision-value-v1" and r["policy_cases"]==len(r["policy_results"])==972 and r["group_cases"]==len(r["group_results"])==108 and r["reference_policy_checks"]==756 and r["new_policy_checks"]==216 and r["positive_decision_value_cases"]+r["zero_decision_value_cases"]==972 and r["prior_git_archives"]==48 and r["raw_failure_artifacts"]==1 and all(t["execution_permission"] is False for t in r["policy_results"]+r["group_results"]) and r["memory_head"]==c.JOIN and r["checkpoint_digest"]==c.CHECKPOINT and r["actual_future_review_executed"] is False and all(r[k]==v for k,v in c.FLAGS.items()) and all(r[k]==v for k,v in c.SCOPE.items()),"result")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r60-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for n,v in pre["files"].items():need(sha((d/n).read_bytes())==v,"persisted:"+n)
        for bs,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,bs,aa,steps,scope)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R60_PROSPECTIVE_VALUE_SANDBOX_PASS" if ok else "R60_PROSPECTIVE_VALUE_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
