"""R61 certified parent binding, replay and append-only Sandbox receipt.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a";HISTORICAL="699921d822f298cb7c7b6a7925963d4df2da4d04"
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r60-prospective-decision-value-independent-49283998311-1"
ZIP="e0405d5a33b529e576a1f003ada1c8854a05c0f4abf628c70ad3d0be5dd5fded"
IR="6c986a8933b6efc141294c6290cbda1b52e66acaa5f8809576fcb930e01a68a4"
FILES={"r60-input.json":"c5a643a3f3b50290862290b88cbe0d290ce19ecc0c3877d720f1c77583a27647","r60-normal.json":"f789cb59126ffd761e70b446bef9d235fefe775e25a6278ea2cd1149cf37d36e","r60-optimized.json":"f789cb59126ffd761e70b446bef9d235fefe775e25a6278ea2cd1149cf37d36e","r60-main-context.json":"eff67dda54e401b4499ee588f2d1fa87824f5e8c863c951c651c8285e463d455","r59-input.json":"3b3a6c63d392eeeb91e600bc6e8bf846f80f85e88b4a076a60f4563408daaf3b","r59-normal.json":"b6dcb1bf1136eef1209bc63a4c39f4aa233f21425fa1625bc8beb74a9831defa","r58-normal.json":"9312e1c59b0178562b907d53541df4a215c915b66b50d60b0b70de0c9094c700","r57-normal.json":"0dc22a12a62eaedc534fc05137c304421e845447804a655a93883b6b7326e7ab","r56-normal.json":"1f379e39ddfbee3ebff0af2ea9182744753b1579b820a62baa49180e89a9cb37","r59-r1-replay-agreement.json":"9fd6d20fd8a5052621b59dcc5ef6ccc45a984a31605f3056ab89ee1b7867c707","r59-r1-git-obstruction.json":"cea88a19cc882687344317bd1da104c8c8401fa197a5aaa1a7e1690221522556","r58-independent-r1-failure.zip":"feddfc56fc1c4766cedfe26f05e43133998fb6b0b24f1a78df84603db420eef1"}
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE","INDEPENDENT","DEPENDENCE","DEPENDENCE_RESTORE","R53_INDEPENDENT","OBJECTIVE","OBJECTIVE_RESTORE","R54_INDEPENDENT","ELIGIBILITY","ELIGIBILITY_RESTORE","R55_INDEPENDENT","OBSTRUCTION","OBSTRUCTION_RESTORE","R56_INDEPENDENT","ACQUISITION","ACQUISITION_RESTORE","R57_INDEPENDENT","ROBUST","ROBUST_RESTORE","R58_INDEPENDENT","R59_POLICY","R59_RESTORE","R59_INDEPENDENT","R60_POLICY","R60_RESTORE","R60_INDEPENDENT","R61_POLICY","R61_RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R61:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r60_prospective_decision_value_independent.py","72ef48242d942c3e68a64232b71bd4aae4b27419","r61_a60")
def core():return load("runtime/kuuos_native_active_self_organization_objective_uncertain_value_v0_22.py",None,"r61_core")
def bind(z,out):
    a=oracle();c=core();pre=a.oracle().oracle().parent_oracle().archive_oracle().archive(z,2580170,281,ZIP,"2d22eefbc1b18232524ba9cf66dd39541846dd33")
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json");fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="f4002e352e914dc90bee64503248db023c6e0758" and blob(ap.read_bytes())=="c4631e68632a267fe7b400f8bc055968925f422f" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49283998311-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R60_PROSPECTIVE_VALUE_INDEPENDENT_PASS" and fr["run_id"]=="49283998311" and fr["tested_head"]=="c5d274783e8aadb9807ecd9ca93363dfb5212857" and fr["artifact_id"]=="16750751331" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="96e7ac5fce0469581f744ba190675bbb03f5319e" and fr["evidence_tree"]=="fd099b540172ddc4bdd27ad61f6c706ddbe82efb" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True and fr["main_context_transition_verified"] is True and fr["observed_main"]==MAIN and fr["historical_main"]==HISTORICAL and fr["current_main_certified"] is False,"parent_final")
    api=read(out/"49283998311-run.json");need(api["id"]==49283998311 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    with zipfile.ZipFile(z) as f:
        ib=f.read("r60-independent-result.json");old=a.final_gate(pre,ib,aa,fr["steps"],scope)
        need(blob(ib)=="b689850debe8958485fdd500fa8cced67a8b14ee" and sha(ib)==IR==fr["independent_result_sha256"],"parent_result")
        for n,h in FILES.items():need(sha(f.read(n))==h and pre["files"][n]==h and f.read(n)==(out/n).read_bytes(),"parent_file:"+n)
    now=read(out/"r60-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_independent")
    need(now["main_context"]==read(out/"r60-main-context.json")==a.context() and now["current_main_certified"] is False and now["fresh"]["memory_head"]==c.JOIN and now["fresh"]["checkpoint_digest"]==c.CHECKPOINT,"context_and_memory")
    put(out/"r61-input.json",dict(schema="r61-objective-uncertain-value-input-v1",memory_head=c.JOIN,checkpoint_digest=c.CHECKPOINT,parent_report_digest=c.dig(read(out/"r60-normal.json")),parent_summary_digest=c.dig(old["fresh"]),parent_file_sha256=FILES,parent_independent_result_sha256=IR,parent_final_receipt_blob="f4002e352e914dc90bee64503248db023c6e0758",prior_git_archives=50,raw_failure_artifacts=1))
def replay(out,dst):
    x=read(out/"r61-input.json");c=core();a=oracle()
    need(x["parent_file_sha256"]==FILES and all(sha((out/n).read_bytes())==h for n,h in FILES.items()) and x["parent_independent_result_sha256"]==IR and x["parent_final_receipt_blob"]=="f4002e352e914dc90bee64503248db023c6e0758" and read(out/"r60-main-context.json")==a.context(),"binding")
    r,p,q,g,ir=(read(out/n) for n in ("r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json","r60-independent-result.json"))
    v=c.evaluate(x,r,p,q,g,ir,a)
    for label,xx,rr in (("memory",dict(x,memory_head="0"*64),r),("authority",x,dict(r,authority=True)),("calibration",x,dict(r,actual_probability_model="CALIBRATED")),("archive",dict(x,prior_git_archives=49),r)):
        try:c.evaluate(xx,rr,p,q,g,ir,a)
        except ValueError:pass
        else:need(False,"tamper:"+label)
    put(dst,v)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};p=out/"r61-normal.json";r=read(p) if p.is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R61_CONDITIONAL_OBJECTIVE_UNCERTAIN_DECISION_VALUE" and r.get("policy_cases")==432 and r.get("reward_evaluation_cases")==1296 and r.get("mixture_evaluation_cases")==1728 and r.get("parent_policy_checks")==216 and os.environ["OBSERVED_MAIN"]==MAIN and read(out/"r60-main-context.json")==oracle().context() and p.read_bytes()==(out/"r61-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R61_PREUPLOAD_PASS" if ok else "R61_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],historical_main=HISTORICAL,current_main_certified=False,independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R61_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False and pre["current_main_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN and pre["historical_main"]==HISTORICAL,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r61-normal.json"]==pre["files"]["r61-optimized.json"]==sha(rb) and all(pre["files"][n]==h for n,h in FILES.items()),"result_binding")
    r=json.loads(rb);c=core()
    need(r["status"]=="R61_CONDITIONAL_OBJECTIVE_UNCERTAIN_DECISION_VALUE" and r["schema"]=="r61-objective-uncertain-value-v1" and r["policy_cases"]==len(r["policy_results"])==432 and r["group_cases"]==len(r["group_results"])==36 and r["reward_evaluation_cases"]==sum(len(t["reward_evaluations"]) for t in r["policy_results"])==1296 and r["mixture_evaluation_cases"]==sum(len(t["mixture_evaluations"]) for t in r["policy_results"])==1728 and r["parent_policy_checks"]==216 and r["prior_git_archives"]==50 and r["raw_failure_artifacts"]==1 and all(t["execution_permission"] is False for t in r["policy_results"]+r["group_results"]) and r["memory_head"]==c.JOIN and r["checkpoint_digest"]==c.CHECKPOINT and all(r[k]==v for k,v in c.FLAGS.items()) and all(r[k]==v for k,v in c.SCOPE.items()),"result")
    from fractions import Fraction as Q
    need(all(Q(t["unrestricted_common_policy_minimax_regret_lower"])<=Q(t["catalogue_minimax_regret_upper"]) and Q(t["minimax_gap"])==Q(t["catalogue_minimax_regret_upper"])-Q(t["unrestricted_common_policy_minimax_regret_lower"]) for t in r["group_results"]),"minimax_bounds")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r61-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for n,v in pre["files"].items():need(sha((d/n).read_bytes())==v,"persisted:"+n)
        need(read(d/"r60-main-context.json")==oracle().context(),"main_context")
        for bs,aa,ss in ((rb+b" ",a,scope),(rb,dict(a,git_subtree="0"*40),scope),(rb,dict(a,zip_sha256="0"*64),scope),(rb,a,dict(scope,observed_main=HISTORICAL))):
            try:final_gate(pre,bs,aa,steps,ss)
            except ValueError:pass
            else:need(False,"final_tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R61_OBJECTIVE_UNCERTAIN_SANDBOX_PASS" if ok else "R61_OBJECTIVE_UNCERTAIN_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],historical_main=HISTORICAL,current_main_certified=False,result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
