"""R75 global optimal-face reorganization Sandbox.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="330f069c3c8ef6267ba5f6dd49e83e8be120f3df"
CORE="runtime/kuuos_native_active_self_organization_global_optimal_face_v0_36.py"
PRECHECK="research/minimal_core/integration/r66_r17_r74_globally_coherent_independent.py"
D=ROOT/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r74-globally-coherent-independent-49467590852-1"
ZIP="aad303332e2af41efdcf3b4b722b00f072bd3b7d09f561cab20ee0fe164de7e5"
IR="d52ca4ffa3821f377ae5909b43168a15fe83f91ac24097cdd017d7cef0d0c03a"
MAN="0a79d49e01a67d4d445ffae57631418b458210baa4eb3f169f63ba95179fdd1c"
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False,
    independent_runner_certified=False)
def check(x,s):
    if not x:raise ValueError("R75-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=ROOT/path;check(blob(p.read_bytes())==pin,"source pin:"+path)
    sp=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(sp);sys.modules[sp.name]=m;sp.loader.exec_module(m);return m
def core():return load(CORE,"9da894358e45c96b43d395794f4bcbc14f682937","r75_core")
def checker():return load(PRECHECK,"72b3b05a5e68f28c7f1c2266ce7a9fdf0e60585a","r75_parent_checker")
def audit_independent(z,out,k):
    p=D/"receipt.json";f=D.with_name(D.name+"-final-audit");fp=f/"receipt.json"
    pre=read(p);fr=read(fp)
    check(blob(p.read_bytes())=="fc58bc32b593a32b41a2784fcae6124bc4f60ecd" and blob(fp.read_bytes())=="1909cad085ec3fa4d4ab78fd6aa643c973dc1114","R74 independent receipt pins")
    check(pre["status"]=="R74_INDEPENDENT_PREUPLOAD_PASS" and fr["status"]=="R74_INDEPENDENT_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"R74 independent stages")
    for a in (pre,fr):
        check(a["run_id"]=="49467590852" and a["tested_head"]=="6b190f6f4e23314461e1de91039ebe0d229eb948" and a["observed_main"]==MAIN and a["runner"]=="GitHub Actions 1000449866","R74 independent scope")
        for x,y in FLAGS.items():
            if x!="independent_runner_certified":check(a[x] is y,"authority:"+x)
    check(pre["independent_runner_certified"] is False and fr["independent_runner_certified"] is True and fr["artifact_id"]=="16845362905" and fr["artifact_digest"]==ZIP and fr["independent_result_sha256"]==IR and fr["evidence_commit"]=="f2f945a3fda1954532df2f6805bb63c9c04f7ad3" and fr["evidence_tree"]=="09d4fa75fe5d10c485e2d0dd51514556851b7b1f","R74 independent final")
    aa=read(out/"r74-independent-zip-audit.json")
    check(aa==read(f/"final-zip-audit.json") and sha((f/"final-zip-audit.json").read_bytes())==fr["files"]["final-zip-audit.json"] and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["exact_member_count"]==52 and aa["zip_sha256"]==ZIP and all(aa[x] is True for x in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh independent ZIP")
    run=read(out/"49467590852-run.json");j=read(out/"49467590852-jobs.json")["jobs"]
    check(run["id"]==49467590852 and run["head_sha"]==fr["tested_head"] and run["status"]=="completed" and run["conclusion"]=="success" and len(j)==1 and j[0]["id"]==152279705416 and j[0]["runner_id"]==1000449866 and j[0]["conclusion"]=="success","R74 independent CI")
    now=read(out/"r72-runner-identity.json")
    check(z.stat().st_size==129641 and sha(z.read_bytes())==ZIP,"independent archive digest")
    with zipfile.ZipFile(z) as a:
        names=a.namelist();check(len(names)==len(set(names))==52 and set(names)==set(pre["files"])|{"receipt.json"} and a.testzip() is None,"independent archive domain")
        check(a.read("receipt.json")==p.read_bytes(),"independent archive receipt")
        for n,h in pre["files"].items():check(sha(a.read(n))==h and a.read(n)==(D/n).read_bytes(),"independent member:"+n)
        b=a.read("r74-independent-normal.json");check(sha(b)==IR and b==a.read("r74-independent-optimized.json"),"independent result")
        x=json.loads(b);r=x["runner"]
        check(x["status"]=="R74_INDEPENDENT_ZERO_GAIN_PASS" and x["sandbox_manifest_sha256"]==MAN and x["sandbox_zip_sha256"]==k.ZIP and x["counts"]==k.EXPECTED and x["independent_core_import"] is False and x["independent_optimizer_import"] is False,"independent result scope")
        check(x["independent_tangent_counts"]==dict(fresh_tangent_certificates=648,interior_conditions=49,nonzero_fresh_multiplier=38,positive_tangent_on_dual_face=38,strict_on_dual_face_patches=38,strict_positive_dual_patches=200),"parent obstruction classification")
        check(r["runner_id"]==1000449866 and r["job_id"]==152279705416 and all(r[t]!=now[t] for t in ("runner_id","job_id","run_id","boot","runner")),"distinct R74 independent runner")
    return x
def inputs(out,s,i,z,a,ss,ii,ts,ti):
    k=checker();ind=audit_independent(ti,out,k);M,U=k.archive(out,ts)
    C,P,R,T,k73=k.binder().inputs(out,s,i,z,a,ss,ii)
    check([x["sha256"] for x in M["case_index"]]==ind["case_hashes"] and all(M["summary"][t]==x for t,x in ind["counts"].items()) and len(C)==len(P)==len(R)==len(T)==len(U)==24,"R74 binding")
    return C,P,R,T,U,k73
def bind(out,s,i,z,a,ss,ii,ts,ti):
    C,P,R,T,U,k=inputs(out,s,i,z,a,ss,ii,ts,ti)
    put(out/"r75-parent-binding.json",dict(status="R75_FIXED_R71_R72_R73_R74_ARCHIVES_BOUND",parent=PARENT,r74_manifest_sha256=MAN,r74_independent_sha256=IR,archive_members=[73,31,66,24,80,38,94,52],cases=len(U),candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",**FLAGS))
def case_path(p,i):return p.with_name(p.stem+"-case-%02d.json"%i)
def replay(out,s,i,z,a,ss,ii,ts,ti,dst):
    b=read(out/"r75-parent-binding.json")
    check(b["status"]=="R75_FIXED_R71_R72_R73_R74_ARCHIVES_BOUND" and b["parent"]==PARENT and b["r74_manifest_sha256"]==MAN and b["r74_independent_sha256"]==IR,"binding")
    C,P,R,T,U,k=inputs(out,s,i,z,a,ss,ii,ts,ti);m=core();v=k.verifier();rows=[];index=[]
    for j,(c,p,r,t,u) in enumerate(zip(C,P,R,T,U,strict=True)):
        x=m.case(c,p,r,t,u,k,v);f=case_path(dst,j);put(f,x);rows.append(x);index.append(dict(index=j,scenario_id=x["scenario_id"],sha256=sha(f.read_bytes())))
    put(dst,dict(status="R75_GLOBAL_OPTIMAL_FACE_RESEARCH",parent=PARENT,parent_manifest_sha256=MAN,parent_independent_sha256=IR,case_index=index,summary=m.summarize(rows),observation_horizon=2,distinct_edges_only=True,actual_model_scope="ONE_FIXED_HIDDEN_MODEL",parent_first_action_distribution_fixed=False,primary_objective="PRESERVE_R72_GLOBAL_MINIMAX_VALUE",secondary_objective="MINIMIZE_R73_ROOT_WEIGHTED_LOCAL_WORST_MODEL_EXPOSURE",secondary_optimality_scope="FULL_MODEL_BLIND_RANDOMIZED_ADAPTIVE_TREE_CLASS_IN_FIXED_R72_EXPERIMENT",optimal_face_representation="EXACT_RISK_PROJECTION_NOT_ENUMERATION_OF_POLICY_IDENTITIES",secondary_certificate="TWO_DIMENSIONAL_PROJECTED_EPIGRAPH_PRIMAL_DUAL",root_and_branch_randomization="MODEL_BLIND_EX_ANTE",structure_update_applied=False,repair_applied=False,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",real_action_allowed=False,**FLAGS))
def checked(out):
    p=out/"r75-normal.json";q=out/"r75-optimized.json"
    check(p.read_bytes()==q.read_bytes(),"manifest process equality")
    M=read(p);check(M["status"]=="R75_GLOBAL_OPTIMAL_FACE_RESEARCH" and M["parent_manifest_sha256"]==MAN and M["parent_independent_sha256"]==IR and M["parent"]==PARENT and len(M["case_index"])==24,"manifest scope")
    for k,v in FLAGS.items():check(M[k] is v,"manifest authority")
    rows=[]
    for j,c in enumerate(M["case_index"]):
        b=case_path(p,j).read_bytes();check(b==case_path(q,j).read_bytes() and c["index"]==j and c["sha256"]==sha(b),"case bytes")
        x=json.loads(b);check(x["scenario_id"]==c["scenario_id"],"case scope");rows.append(x)
    check(core().summarize(rows)==M["summary"],"summary reconstruction")
    return M
def audit(out):
    M=checked(out);put(out/"r75-audit.json",dict(status="R75_GLOBAL_FACE_AND_SECONDARY_PROJECTION_PASS",summary=M["summary"],report_sha256=sha((out/"r75-normal.json").read_bytes()),**FLAGS))
def scope():return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {f.relative_to(p).as_posix():sha(f.read_bytes()) for f in p.rglob("*") if f.is_file()}
def preupload(out):
    sc=scope();st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    try:
        check(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages/main")
        M=checked(out);a=read(out/"r75-audit.json");r=read(out/"r72-runner-identity.json")
        check(a["status"]=="R75_GLOBAL_FACE_AND_SECONDARY_PROJECTION_PASS" and a["summary"]==M["summary"] and a["report_sha256"]==sha((out/"r75-normal.json").read_bytes()),"audit")
        check(r["run_id"]==int(sc["run_id"]) and r["runner"]==sc["runner"] and r["tested_head"]==sc["tested_head"],"current identity");ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R75_SANDBOX_PREUPLOAD_PASS" if ok else "R75_SANDBOX_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");sc=scope();st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    c=os.environ["COMMIT"];t=os.environ["TREE"];d=os.environ["DIGEST"];ok=False;why=None;result=None
    try:
        check(pre["status"]=="R75_SANDBOX_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"final stages")
        check(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final scope")
        a=read(out/"final-zip-audit.json");check(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==c and a["git_subtree"]==t and a["zip_sha256"]==d and a["exact_member_count"]==len(pre["files"])+1,"final ZIP")
        check(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        M=checked(p);a=read(p/"r75-audit.json");check(M["summary"]==a["summary"] and a["report_sha256"]==pre["files"]["r75-normal.json"]==pre["files"]["r75-optimized.json"],"final result")
        result=a["report_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R75_SANDBOX_PASS" if ok else "R75_SANDBOX_FAILURE",steps=st,**sc,**FLAGS,artifact_id=os.environ["ARTIFACT"],artifact_digest=d,evidence_commit=c,evidence_tree=t,result_sha256=result,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("bind","replay","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
