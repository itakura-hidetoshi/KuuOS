"""R73 credal state and conditional self-organization Sandbox.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="79b0656c072e9113062f895c66167e1cf8e738a0"
CORE="runtime/kuuos_native_active_self_organization_sequential_credal_v0_34.py"
PRECORE="runtime/kuuos_native_active_self_organization_dependence_robust_obstruction_bayes_v0_33.py"
PRECHECK="research/minimal_core/integration/r66_r17_r72_dependence_robust_obstruction_bayes_independent.py"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r72-dependence-robust-obstruction-bayes-independent-49453538089-1"
ZIP="96f8768051317ab1bc8b1e64d7c9004d892cc86cfa6a960af78028638fb35e61"
IR="0d23098ee4c386f052b2ecf1f06b8d11c5d4e8d33f69bcfd37972ca904fe73eb"
MAN="5d2378f9df01ecbecbad1b2a05e4d8d6f3ae29c7606b001990f395cfa3add5ef"
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False,
    independent_runner_certified=False)
def check(x,s):
    if not x:raise ValueError("R73-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=ROOT/path;check(blob(p.read_bytes())==pin,"source pin:"+path)
    sp=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(sp);sys.modules[sp.name]=m;sp.loader.exec_module(m);return m
def core():return load(CORE,"a9f50a5def6c74fc38e4cebb1fc1e98a9698b576","r73_core")
def parent():return load(PRECORE,"8ea441c457d61c8c7394168c37b251ff6cf6129f","r73_parent_core")
def checker():return load(PRECHECK,"c1391941d37b0770c1f441b1abc4e27a4c649d05","r73_parent_checker")
def audit_independent(z,out):
    p=D/"receipt.json";f=D.with_name(D.name+"-final-audit");fp=f/"receipt.json"
    pre=read(p);fr=read(fp)
    check(blob(p.read_bytes())=="76566ad451ef8c21257797559288b1884d15da3e" and blob(fp.read_bytes())=="68b5268e1519358ca05ab69280d8c060fd12ca78","R72 independent receipt pins")
    check(pre["status"]=="R72_INDEPENDENT_PREUPLOAD_PASS" and fr["status"]=="R72_INDEPENDENT_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"R72 independent stages")
    for a in (pre,fr):
        check(a["run_id"]=="49453538089" and a["tested_head"]=="0cabe193e88053e1d31bca158bda961fc7321034" and a["observed_main"]==MAIN and a["runner"]=="GitHub Actions 1000449848","R72 independent scope")
        for k,v in FLAGS.items():
            if k!="independent_runner_certified":check(a[k] is v,"authority:"+k)
    check(pre["independent_runner_certified"] is False and fr["independent_runner_certified"] is True and fr["artifact_id"]=="16839900949" and fr["artifact_digest"]==ZIP and fr["independent_result_sha256"]==IR and fr["evidence_commit"]=="58f33d0ffcf3c2109eb24a595d0491f2b1baeeb7" and fr["evidence_tree"]=="54f66f0ff72c52531be415029b7fef9055da8ac5","R72 independent final")
    aa=read(out/"r72-independent-zip-audit.json")
    check(aa==read(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and aa["exact_member_count"]==24 and aa["zip_sha256"]==ZIP and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh independent ZIP")
    run=read(out/"49453538089-run.json");j=read(out/"49453538089-jobs.json")["jobs"]
    check(run["id"]==49453538089 and run["head_sha"]==fr["tested_head"] and run["conclusion"]=="success" and run["status"]=="completed" and len(j)==1 and j[0]["id"]==152232698574 and j[0]["runner_id"]==1000449848 and j[0]["conclusion"]=="success","R72 independent CI")
    now=read(out/"r72-runner-identity.json")
    check(z.stat().st_size==45917 and sha(z.read_bytes())==ZIP,"independent archive digest")
    with zipfile.ZipFile(z) as a:
        names=a.namelist();check(len(names)==len(set(names))==24 and set(names)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"independent archive domain")
        check(a.read("receipt.json")==p.read_bytes(),"independent archive receipt")
        for n,h in pre["files"].items():check(sha(a.read(n))==h and a.read(n)==(D/n).read_bytes(),"independent member:"+n)
        b=a.read("r72-independent-normal.json");check(sha(b)==IR and b==a.read("r72-independent-optimized.json"),"independent result")
        x=json.loads(b);r=x["runner"]
        check(x["status"]=="R72_INDEPENDENT_PRIMAL_DUAL_PASS" and x["sandbox_manifest_sha256"]==MAN and x["sandbox_zip_sha256"]==checker().ZIP and x["counts"]==checker().EXPECTED and x["independent_optimizer_import"] is False,"independent result scope")
        check(r["runner_id"]==1000449848 and r["job_id"]==152232698574 and all(r[k]!=now[k] for k in ("runner_id","job_id","run_id","boot","runner")),"distinct R72 independent runner")
    return x
def inputs(out,s,i,z,a):
    k=checker();ind=audit_independent(a,out);M,R=k.archive_check(z,out)
    c,p=k.parent_rows(s,i)
    check([x["sha256"] for x in M["case_index"]]==ind["case_hashes"] and all(M["summary"][t]==v for t,v in ind["counts"].items()) and len(c)==len(p)==len(R)==24,"R72 binding")
    return c,p,R
def bind(out,s,i,z,a):
    c,p,R=inputs(out,s,i,z,a)
    put(out/"r73-parent-binding.json",dict(status="R73_FIXED_R71_R72_ARCHIVES_BOUND",parent=PARENT,r72_manifest_sha256=MAN,r72_independent_sha256=IR,archive_members=[73,31,66,24],cases=len(R),candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",**FLAGS))
def case_path(p,i):return p.with_name(p.stem+"-case-%02d.json"%i)
def replay(out,s,i,z,a,dst):
    b=read(out/"r73-parent-binding.json")
    check(b["status"]=="R73_FIXED_R71_R72_ARCHIVES_BOUND" and b["parent"]==PARENT and b["r72_manifest_sha256"]==MAN and b["r72_independent_sha256"]==IR,"binding")
    C,P,R=inputs(out,s,i,z,a);m=core();old=parent();rows=[];index=[]
    for j,(c,p,r) in enumerate(zip(C,P,R,strict=True)):
        x=m.case(c,p,r,old);f=case_path(dst,j);put(f,x);rows.append(x);index.append(dict(index=j,scenario_id=x["scenario_id"],sha256=sha(f.read_bytes())))
    put(dst,dict(status="R73_SEQUENTIAL_CREDAL_RESEARCH",parent=PARENT,parent_manifest_sha256=MAN,parent_independent_sha256=IR,case_index=index,summary=m.summarize(rows),observation_horizon=2,distinct_edges_only=True,actual_model_scope="ONE_FIXED_HIDDEN_MODEL",posterior_model_hypothesis_joint_vertices=True,posterior_parameter_domain="ALL_PRIOR_MIXTURES_WITH_POSITIVE_HISTORY_LIKELIHOOD",zero_history_semantics="NO_DATA",rectangularized_adversary="DIAGNOSTIC_ALTERNATIVE_CAN_RESELECT_MODEL_AFTER_FIRST_HISTORY",rectangularized_adversary_is_original_model=False,review_candidates_are_not_repairs=True,repair_applied=False,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",real_action_allowed=False,**FLAGS))
def checked(out):
    p=out/"r73-normal.json";q=out/"r73-optimized.json"
    check(p.read_bytes()==q.read_bytes(),"manifest process equality")
    M=read(p);check(M["status"]=="R73_SEQUENTIAL_CREDAL_RESEARCH" and M["parent_manifest_sha256"]==MAN and M["parent_independent_sha256"]==IR and M["parent"]==PARENT and len(M["case_index"])==24,"manifest scope")
    for k,v in FLAGS.items():check(M[k] is v,"manifest authority")
    rows=[]
    for j,c in enumerate(M["case_index"]):
        b=case_path(p,j).read_bytes();check(b==case_path(q,j).read_bytes() and c["index"]==j and c["sha256"]==sha(b),"case bytes")
        x=json.loads(b);check(x["scenario_id"]==c["scenario_id"],"case scope");rows.append(x)
    check(core().summarize(rows)==M["summary"],"summary reconstruction")
    return M
def audit(out):
    M=checked(out);put(out/"r73-audit.json",dict(status="R73_CREDAL_AND_LOCAL_MINIMAX_PASS",summary=M["summary"],report_sha256=sha((out/"r73-normal.json").read_bytes()),**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    try:
        check(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages/main")
        M=checked(out);a=read(out/"r73-audit.json");r=read(out/"r72-runner-identity.json")
        check(a["status"]=="R73_CREDAL_AND_LOCAL_MINIMAX_PASS" and a["summary"]==M["summary"] and a["report_sha256"]==sha((out/"r73-normal.json").read_bytes()),"audit")
        check(r["run_id"]==int(sc["run_id"]) and r["runner"]==sc["runner"] and r["tested_head"]==sc["tested_head"],"current identity");ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R73_SANDBOX_PREUPLOAD_PASS" if ok else "R73_SANDBOX_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");sc=scope();st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c=os.environ["COMMIT"];t=os.environ["TREE"];d=os.environ["DIGEST"];ok=False;why=None;result=None
    try:
        check(pre["status"]=="R73_SANDBOX_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"final stages")
        check(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final scope")
        a=read(out/"final-zip-audit.json");check(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==d and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        check(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        M=checked(p);a=read(p/"r73-audit.json");check(M["summary"]==a["summary"] and a["report_sha256"]==pre["files"]["r73-normal.json"]==pre["files"]["r73-optimized.json"],"final result")
        result=a["report_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R73_SANDBOX_PASS" if ok else "R73_SANDBOX_FAILURE",steps=st,**sc,**FLAGS,artifact_id=os.environ["ARTIFACT"],artifact_digest=d,evidence_commit=c,evidence_tree=t,result_sha256=result,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("bind","replay","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
