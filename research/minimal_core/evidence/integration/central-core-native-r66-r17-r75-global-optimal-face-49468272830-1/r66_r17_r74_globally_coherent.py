"""R74 globally coherent local reorganization Sandbox.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="e9fbb8bf10f05858e791c8028b471bd2f1093e00"
CORE="runtime/kuuos_native_active_self_organization_globally_coherent_v0_35.py"
PRECHECK="research/minimal_core/integration/r66_r17_r73_sequential_credal_independent.py"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r73-sequential-credal-independent-49464370241-1"
ZIP="cc9ccfaf202ffeb7ab239d251071e46fbb559d9082be5cd952dbe107df6d015b"
IR="aa6bb06c1f0e591b3aa0fb98d8bde5050ef1bc953f90f098582ff626d177f21f"
MAN="ad67249d57aa866665abb55a41bfeed133248790c7fff8042b7269c5159cb578"
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False,
    independent_runner_certified=False)
def check(x,s):
    if not x:raise ValueError("R74-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=ROOT/path;check(blob(p.read_bytes())==pin,"source pin:"+path)
    sp=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(sp);sys.modules[sp.name]=m;sp.loader.exec_module(m);return m
def core():return load(CORE,"3c2ca8abd18514d9d29820acbd87112b4996e93d","r74_core")
def checker():return load(PRECHECK,"38350927dedeb4b317494e3479cfd33b86afe2c7","r74_parent_checker")
def audit_independent(z,out,k):
    p=D/"receipt.json";f=D.with_name(D.name+"-final-audit");fp=f/"receipt.json"
    pre=read(p);fr=read(fp)
    check(blob(p.read_bytes())=="2983eed466356430d21ceb0e86f05bf680e88dd7" and blob(fp.read_bytes())=="7c86356b0232850eba6a4d21336b6bbddebc4943","R73 independent receipt pins")
    check(pre["status"]=="R73_INDEPENDENT_PREUPLOAD_PASS" and fr["status"]=="R73_INDEPENDENT_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"R73 independent stages")
    for a in (pre,fr):
        check(a["run_id"]=="49464370241" and a["tested_head"]=="d5214cf9b83ebcd48085749cbd9094c3f5d4710a" and a["observed_main"]==MAIN and a["runner"]=="GitHub Actions 1000449856","R73 independent scope")
        for x,y in FLAGS.items():
            if x!="independent_runner_certified":check(a[x] is y,"authority:"+x)
    check(pre["independent_runner_certified"] is False and fr["independent_runner_certified"] is True and fr["artifact_id"]=="16843638824" and fr["artifact_digest"]==ZIP and fr["independent_result_sha256"]==IR and fr["evidence_commit"]=="ebf7a0ae7014083baf40f7eb67d2e6530b2cc4dd" and fr["evidence_tree"]=="411c93e5f7cd642c676e851d16159ebd18f1507d","R73 independent final")
    aa=read(out/"r73-independent-zip-audit.json")
    check(aa==read(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["exact_member_count"]==38 and aa["zip_sha256"]==ZIP and all(aa[x] is True for x in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh independent ZIP")
    run=read(out/"49464370241-run.json");j=read(out/"49464370241-jobs.json")["jobs"]
    check(run["id"]==49464370241 and run["head_sha"]==fr["tested_head"] and run["conclusion"]=="success" and run["status"]=="completed" and len(j)==1 and j[0]["id"]==152269049474 and j[0]["runner_id"]==1000449856 and j[0]["conclusion"]=="success","R73 independent CI")
    now=read(out/"r72-runner-identity.json")
    check(z.stat().st_size==79851 and sha(z.read_bytes())==ZIP,"independent archive digest")
    with zipfile.ZipFile(z) as a:
        names=a.namelist();check(len(names)==len(set(names))==38 and set(names)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"independent archive domain")
        check(a.read("receipt.json")==p.read_bytes(),"independent archive receipt")
        for n,h in pre["files"].items():check(sha(a.read(n))==h and a.read(n)==(D/n).read_bytes(),"independent member:"+n)
        b=a.read("r73-independent-normal.json");check(sha(b)==IR and b==a.read("r73-independent-optimized.json"),"independent result")
        x=json.loads(b);r=x["runner"]
        check(x["status"]=="R73_INDEPENDENT_CREDAL_PASS" and x["sandbox_manifest_sha256"]==MAN and x["sandbox_zip_sha256"]==k.ZIP and x["counts"]==k.EXPECTED and x["tamper_rejected"]==648 and x["independent_core_import"] is False,"independent result scope")
        check(r["runner_id"]==1000449856 and r["job_id"]==152269049474 and all(r[t]!=now[t] for t in ("runner_id","job_id","run_id","boot","runner")),"distinct R73 independent runner")
    return x
def inputs(out,s,i,z,a,ss,ii):
    k=checker();ind=audit_independent(ii,out,k);M,T=k.archive(out,ss)
    C,P,R=k.binder().inputs(out,s,i,z,a)
    check([x["sha256"] for x in M["case_index"]]==ind["case_hashes"] and all(M["summary"][t]==x for t,x in ind["counts"].items()) and len(C)==len(P)==len(R)==len(T)==24,"R73 binding")
    return C,P,R,T,k
def bind(out,s,i,z,a,ss,ii):
    C,P,R,T,k=inputs(out,s,i,z,a,ss,ii)
    put(out/"r74-parent-binding.json",dict(status="R74_FIXED_R71_R72_R73_ARCHIVES_BOUND",parent=PARENT,r73_manifest_sha256=MAN,r73_independent_sha256=IR,archive_members=[73,31,66,24,80,38],cases=len(T),candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",**FLAGS))
def case_path(p,i):return p.with_name(p.stem+"-case-%02d.json"%i)
def replay(out,s,i,z,a,ss,ii,dst):
    b=read(out/"r74-parent-binding.json")
    check(b["status"]=="R74_FIXED_R71_R72_R73_ARCHIVES_BOUND" and b["parent"]==PARENT and b["r73_manifest_sha256"]==MAN and b["r73_independent_sha256"]==IR,"binding")
    C,P,R,T,k=inputs(out,s,i,z,a,ss,ii);m=core();v=k.verifier();rows=[];index=[]
    for j,(c,p,r,t) in enumerate(zip(C,P,R,T,strict=True)):
        x=m.case(c,p,r,t,k,v);f=case_path(dst,j);put(f,x);rows.append(x);index.append(dict(index=j,scenario_id=x["scenario_id"],sha256=sha(f.read_bytes())))
    put(dst,dict(status="R74_GLOBALLY_COHERENT_REORGANIZATION_RESEARCH",parent=PARENT,parent_manifest_sha256=MAN,parent_independent_sha256=IR,case_index=index,summary=m.summarize(rows),observation_horizon=2,distinct_edges_only=True,actual_model_scope="ONE_FIXED_HIDDEN_MODEL",parent_first_action_distribution_fixed=True,patch_scope="ONE_R73_CERTIFIED_LOCAL_REPLACEMENT_MIXTURE_PER_REACHED_FIRST_HISTORY",patch_randomization="EX_ANTE_MODEL_BLIND_PRODUCT_MIXTURE",primary_objective="PRESERVE_R72_GLOBAL_MINIMAX_VALUE",secondary_objective="MAXIMIZE_ROOT_WEIGHTED_REDUCTION_OF_LOCAL_WORST_MODEL_RISKS",secondary_optimality_scope="FIXED_PARENT_AND_FIXED_REPLACEMENT_KERNELS_ONLY",secondary_certificate="EXACT_PIECEWISE_LINEAR_BOX_LP_PRIMAL_DUAL",structure_update_applied=False,repair_applied=False,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",real_action_allowed=False,**FLAGS))
def checked(out):
    p=out/"r74-normal.json";q=out/"r74-optimized.json"
    check(p.read_bytes()==q.read_bytes(),"manifest process equality")
    M=read(p);check(M["status"]=="R74_GLOBALLY_COHERENT_REORGANIZATION_RESEARCH" and M["parent_manifest_sha256"]==MAN and M["parent_independent_sha256"]==IR and M["parent"]==PARENT and len(M["case_index"])==24,"manifest scope")
    for k,v in FLAGS.items():check(M[k] is v,"manifest authority")
    rows=[]
    for j,c in enumerate(M["case_index"]):
        b=case_path(p,j).read_bytes();check(b==case_path(q,j).read_bytes() and c["index"]==j and c["sha256"]==sha(b),"case bytes")
        x=json.loads(b);check(x["scenario_id"]==c["scenario_id"],"case scope");rows.append(x)
    check(core().summarize(rows)==M["summary"],"summary reconstruction")
    return M
def audit(out):
    M=checked(out);put(out/"r74-audit.json",dict(status="R74_GLOBAL_RISK_AND_SECONDARY_LP_PASS",summary=M["summary"],report_sha256=sha((out/"r74-normal.json").read_bytes()),**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    try:
        check(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages/main")
        M=checked(out);a=read(out/"r74-audit.json");r=read(out/"r72-runner-identity.json")
        check(a["status"]=="R74_GLOBAL_RISK_AND_SECONDARY_LP_PASS" and a["summary"]==M["summary"] and a["report_sha256"]==sha((out/"r74-normal.json").read_bytes()),"audit")
        check(r["run_id"]==int(sc["run_id"]) and r["runner"]==sc["runner"] and r["tested_head"]==sc["tested_head"],"current identity");ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R74_SANDBOX_PREUPLOAD_PASS" if ok else "R74_SANDBOX_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");sc=scope();st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c=os.environ["COMMIT"];t=os.environ["TREE"];d=os.environ["DIGEST"];ok=False;why=None;result=None
    try:
        check(pre["status"]=="R74_SANDBOX_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"final stages")
        check(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final scope")
        a=read(out/"final-zip-audit.json");check(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==d and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        check(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        M=checked(p);a=read(p/"r74-audit.json");check(M["summary"]==a["summary"] and a["report_sha256"]==pre["files"]["r74-normal.json"]==pre["files"]["r74-optimized.json"],"final result")
        result=a["report_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R74_SANDBOX_PASS" if ok else "R74_SANDBOX_FAILURE",steps=st,**sc,**FLAGS,artifact_id=os.environ["ARTIFACT"],artifact_digest=d,evidence_commit=c,evidence_tree=t,result_sha256=result,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("bind","replay","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
