"""R72 Sandbox driver and append-only evidence gates (direct authorship).
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib, importlib.util, json, os, sys, zipfile
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
PARENT="b983b7c2b0eeee22223eeea3d954215c8e4d56d3"
CORE="runtime/kuuos_native_active_self_organization_dependence_robust_obstruction_bayes_v0_33.py"
CPIN="8ea441c457d61c8c7394168c37b251ff6cf6129f"
S="research/minimal_core/evidence/integration/central-core-native-r66-r17-r71-sequential-obstruction-bayes-49444168843-1"
I="research/minimal_core/evidence/integration/central-core-native-r66-r17-r71-sequential-obstruction-bayes-independent-49445279653-1"
MAN="5d9e40c160fa5600e6fa6851f090aa09b9d98f357fdbc902b95a9c2d9c629651"
IR="e0c7a4f614ebccea645d1df4c4c2607d3ce5a5a872369baa08b01fe64f1b0456"
R70="edea521fd17132f17ce7fbd95ffdc3559440ee4923d926c0a8ffa0185578d049"
PINS=[
 dict(path=S,id=49444168843,head="4b896bc8f8e102a9d9fbf6b8b2bd7d92846aad94",runner=1000449843,job=152200879505,
      pre="3c04fe929c2c2533f2df4c0a2656aa2386b2fce0",final="f402305b97000f53e60dceeeb003d13075850442",count=73,
      commit="01183c1a7cb0ca55305a37479dc9d35e86137bd5",tree="661af30e1a08a8f3368f14b903279ad09ef551d0",
      artifact="16835191993",size=3149308,digest="a4e0e10d0e46d7dd7d313305321b8f286e4499d0024945fdc977fce9abb43e96",
      status="R71_SEQUENTIAL_SANDBOX_PASS",prestatus="R71_SEQUENTIAL_PREUPLOAD_PASS",independent=False,audit="r71-sandbox-zip-audit.json"),
 dict(path=I,id=49445279653,head="d11227632a6e6a36968320474ddda7455c2154fc",runner=1000449844,job=152204711428,
      pre="a16a1b09237a2917d0e20d00e3cfec88206d17cf",final="7b60fcdc50608c5e4cdf196ee7dfa9e5bb665e63",count=31,
      commit="ce519d28c4299849eee50fef525a9a4d42a66547",tree="74400bbdd76bd3af32843de41885573f1acf3ee2",
      artifact="16835447756",size=433529,digest="0686255d46834801515ad4b4837bcdeac753fe7da825a601b1b353601812de2f",
      status="R71_SEQUENTIAL_INDEPENDENT_PASS",prestatus="R71_SEQUENTIAL_INDEPENDENT_PREUPLOAD_PASS",independent=True,audit="r71-independent-zip-audit.json")
]
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,
    future_only=True,model_calibrated=False,native_whole_cycle_executed=False,
    performance_certified=False,production_activation=False,current_main_certified=False,
    independent_runner_certified=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
EXPECTED=dict(case_files=24,hypotheses=94,pair_marginal_checks=27636,policy_cases=1296,positive_history_certificates=10788,zero_history_cells=117084)
def check(ok,s):
    if not ok:raise ValueError("R72-driver:"+s)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False)
        f.write("\n");f.flush();os.fsync(f.fileno())
def core():
    p=ROOT/CORE;check(blob(p.read_bytes())==CPIN,"core pin")
    spec=importlib.util.spec_from_file_location("r72_core",p);m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def audit_archive(archive,out,pin):
    d=ROOT/pin["path"];fd=d.with_name(d.name+"-final-audit")
    prefile=d/"receipt.json";frfile=fd/"receipt.json"
    check(blob(prefile.read_bytes())==pin["pre"] and blob(frfile.read_bytes())==pin["final"],"receipt pins")
    pre=read(prefile);fr=read(frfile)
    check(fr["status"]==pin["status"] and pre["status"]==pin["prestatus"] and pre["steps"]==dict.fromkeys(STEPS,"success") and fr["steps"]==dict.fromkeys(("PERSIST","UPLOAD","FINALZIP"),"success"),"parent stages")
    check(fr["independent_runner_certified"] is pin["independent"] and pre["independent_runner_certified"] is False,"parent independence")
    for k,v in FLAGS.items():
        if k!="independent_runner_certified":check(fr[k] is v and pre[k] is v,"authority:"+k)
    for r in (fr,pre):
        check(r["run_id"]==str(pin["id"]) and r["tested_head"]==pin["head"] and r["observed_main"]==MAIN and r["runner"]=="GitHub Actions "+str(pin["runner"]),"parent scope")
    check(fr["artifact_id"]==pin["artifact"] and fr["artifact_digest"]==pin["digest"] and fr["evidence_commit"]==pin["commit"] and fr["evidence_tree"]==pin["tree"],"archive scope")
    check(fr["independent_result_sha256" if pin["independent"] else "result_sha256"]==(IR if pin["independent"] else MAN),"parent result")
    aa=read(out/pin["audit"]);oldaa=fd/"final-zip-audit.json"
    check(aa==read(oldaa) and sha(oldaa.read_bytes())==fr["files"]["final-zip-audit.json"] and aa["status"]=="R37_UPLOADED_ZIP_PASS" and aa["zip_sha256"]==pin["digest"] and aa["exact_member_count"]==pin["count"] and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")),"fresh ZIP audit")
    check(archive.stat().st_size==pin["size"] and sha(archive.read_bytes())==pin["digest"],"archive bytes")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        check(len(names)==len(set(names))==pin["count"] and set(names)==set(pre["files"])|{"receipt.json"} and z.testzip() is None,"archive domain")
        check(z.read("receipt.json")==prefile.read_bytes(),"archive receipt")
        for n,h in pre["files"].items():
            b=z.read(n);check(sha(b)==h and b==(d/n).read_bytes(),"archive member:"+n)
    run=read(out/(str(pin["id"])+"-run.json"));job=read(out/(str(pin["id"])+"-jobs.json"))["jobs"]
    check(run["id"]==pin["id"] and run["head_sha"]==pin["head"] and run["status"]=="completed" and run["conclusion"]=="success","parent CI")
    check(len(job)==1 and job[0]["id"]==pin["job"] and job[0]["runner_id"]==pin["runner"] and job[0]["conclusion"]=="success","parent job")
    return fr
def load_inputs(sandbox,independent):
    check(sha(sandbox.read_bytes())==PINS[0]["digest"] and sha(independent.read_bytes())==PINS[1]["digest"],"input archive pin")
    with zipfile.ZipFile(sandbox) as s,zipfile.ZipFile(independent) as i:
        b=s.read("r71-sequential-normal.json");ib=i.read("r71-independent-normal.json");r=s.read("r70-observation-normal.json")
        check(sha(b)==MAN and sha(ib)==IR and sha(r)==R70 and r==i.read("r70-observation-normal.json"),"fixed result bytes")
        check(b==s.read("r71-sequential-optimized.json") and ib==i.read("r71-independent-optimized.json"),"parent process agreement")
        M=json.loads(b);R=json.loads(r);ind=json.loads(ib)
        check(ind["status"]=="R71_INDEPENDENT_EXACT_RECONSTRUCTION_PASS" and ind["counts"]==EXPECTED and ind["sandbox_manifest_sha256"]==MAN and ind["sandbox_zip_sha256"]==PINS[0]["digest"] and ind["independent_runtime_import"] is False,"independent scope")
        check(M["models_known_within_each_policy"] is True and M["model_uncertainty_robust_policy_certified"] is False and M["joint_law_for_original_obstruction"] is False and M["observation_horizon"]==2 and M["distinct_edges_only"] is True,"parent model scope")
        check(M["observation_models"]==["FRESH_PRODUCT","SHARED_QUANTILE"] and M["summary"]["cross_model"]==ind["cross_model"] and M["summary"]["models"]==ind["models"],"parent summary")
        check(len(R["cases"])==len(M["case_index"])==24 and len(R["occurrences"])==2735 and sum(o["state"]=="CERTIFIED_OBSTRUCTION" for o in R["occurrences"])==36,"fixed case scope")
        rows=[]
        for k,c in enumerate(M["case_index"]):
            n="r71-sequential-normal-case-%02d.json"%k
            z=s.read(n);check(c["index"]==k and sha(z)==c["sha256"]==ind["case_sha256"][k] and z==s.read(n.replace("normal","optimized")),"case binding")
            row=json.loads(z);check(row["scenario_id"]==c["scenario_id"]==R["cases"][k]["scenario_id"],"case identity")
            rows.append(row)
        check(ind["runner"]["runner_id"]==PINS[1]["runner"] and ind["runner"]["job_id"]==PINS[1]["job"],"parent identity")
        oldid=json.loads(s.read("r71-runner-identity.json"));check(oldid["runner_id"]==PINS[0]["runner"] and oldid["job_id"]==PINS[0]["job"] and oldid["boot"]!=ind["runner"]["boot"],"parent distinct boot")
        return R,rows,oldid,ind["runner"]
def bind(sandbox,independent,out):
    for z,p in zip((sandbox,independent),PINS,strict=True):audit_archive(z,out,p)
    R,rows,s,i=load_inputs(sandbox,independent)
    jobs=read(out/"current-jobs.json")["jobs"];check(len(jobs)==1,"current jobs")
    j=jobs[0];boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip()
    check(j["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and j["head_sha"]==os.environ["GITHUB_SHA"] and j["runner_name"]==os.environ["RUNNER_NAME"] and j["runner_id"] not in (0,s["runner_id"],i["runner_id"]) and boot not in (s["boot"],i["boot"]),"current runner")
    put(out/"r72-runner-identity.json",dict(run_id=j["run_id"],job_id=j["id"],runner=j["runner_name"],runner_id=j["runner_id"],boot=boot,tested_head=j["head_sha"]))
    put(out/"r72-parent-binding.json",dict(status="R71_FIXED_INDEPENDENT_AND_BOTH_ARCHIVES_BOUND",parent=PARENT,parent_manifest_sha256=MAN,parent_independent_sha256=IR,parent_r70_sha256=R70,archives=[dict(id=p["artifact"],sha256=p["digest"],members=p["count"]) for p in PINS],cases=len(rows),obstructed_occurrences=36,original_occurrences=len(R["occurrences"]),prior_related_runtime="R65 finite dependence robust objective clarification v0.26; R72 specializes to two-model sequential obstruction geometry and implicit policy separation",candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",**FLAGS))
def case_path(dst,i):return dst.with_name(dst.stem+"-case-%02d.json"%i)
def replay(out,sandbox,independent,dst):
    p=read(out/"r72-parent-binding.json")
    check(p["status"]=="R71_FIXED_INDEPENDENT_AND_BOTH_ARCHIVES_BOUND" and p["parent_manifest_sha256"]==MAN and p["parent_independent_sha256"]==IR and p["parent"]==PARENT,"binding")
    R,old,_,_=load_inputs(sandbox,independent);c=core()
    rows=[];index=[]
    for i,(a,b) in enumerate(zip(R["cases"],old,strict=True)):
        z=c.case(a,b);f=case_path(dst,i);put(f,z);rows.append(z);index.append(dict(index=i,scenario_id=z["scenario_id"],sha256=sha(f.read_bytes())))
    summary=c.summarize(rows)
    put(dst,dict(status="R72_DEPENDENCE_ROBUST_SEQUENTIAL_RESEARCH",parent_manifest_sha256=MAN,parent_independent_sha256=IR,parent_r70_sha256=R70,case_index=index,summary=summary,observation_horizon=2,distinct_edges_only=True,hidden_model_fixed_across_horizon=True,model_set=["FRESH_PRODUCT","SHARED_QUANTILE"],model_prior_independent_of_hypothesis=True,randomization="PRIVATE_EX_ANTE_OVER_COMMON_DETERMINISTIC_TREES",adversary="FIXED_MODEL_SELECTED_BEFORE_OBSERVATIONS_AND_PRIVATE_RANDOMIZATION",ambiguity_scope="CONVEX_HULL_OF_TWO_CERTIFIED_SYNTHETIC_RESPONSE_LAWS_ONLY",common_model_blind_terminal_decisions=True,zero_history_domain="UNION_SUPPORT_POLICY; COMPLEMENT_NO_DATA",joint_law_for_original_obstruction=False,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",complete_optimal_face_enumerated=False,real_action_allowed=False,robust_deterministic_optimality_claim=False,**FLAGS))
def checked_report(out):
    n=out/"r72-normal.json";o=out/"r72-optimized.json"
    check(n.read_bytes()==o.read_bytes(),"manifest process equality")
    M=read(n);check(M["status"]=="R72_DEPENDENCE_ROBUST_SEQUENTIAL_RESEARCH" and M["parent_manifest_sha256"]==MAN and M["parent_independent_sha256"]==IR and M["case_index"] and len(M["case_index"])==24,"manifest scope")
    for k,v in FLAGS.items():check(M[k] is v,"manifest authority")
    rows=[]
    for j,x in enumerate(M["case_index"]):
        a=case_path(n,j);b=case_path(o,j);z=a.read_bytes()
        check(z==b.read_bytes() and x["index"]==j and x["sha256"]==sha(z),"case byte equality")
        r=json.loads(z);check(r["scenario_id"]==x["scenario_id"],"case identity");rows.append(r)
    check(core().summarize(rows)==M["summary"],"summary reconstruction")
    return M
def audit(out):
    M=checked_report(out)
    put(out/"r72-audit.json",dict(status="R72_EXACT_PRIMAL_DUAL_CERTIFICATES_PASS",report_sha256=sha((out/"r72-normal.json").read_bytes()),summary=M["summary"],case_byte_equality=True,**FLAGS))
def scope():
    return dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
def files(p):return {x.relative_to(p).as_posix():sha(x.read_bytes()) for x in p.rglob("*") if x.is_file()}
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};sc=scope();ok=False;why=None
    try:
        check(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"stages/main")
        M=checked_report(out);a=read(out/"r72-audit.json");j=read(out/"r72-runner-identity.json")
        check(a["status"]=="R72_EXACT_PRIMAL_DUAL_CERTIFICATES_PASS" and a["summary"]==M["summary"] and a["report_sha256"]==sha((out/"r72-normal.json").read_bytes()),"audit")
        check(j["run_id"]==int(sc["run_id"]) and j["runner"]==sc["runner"] and j["tested_head"]==sc["tested_head"],"runner scope")
        ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R72_SANDBOX_PREUPLOAD_PASS" if ok else "R72_SANDBOX_PREUPLOAD_FAILURE",steps=st,**sc,**FLAGS,obstruction=why,files=files(out)))
def final(out):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");sc=scope()
    st={k:os.environ.get(k,"missing") for k in ("PERSIST","UPLOAD","FINALZIP")}
    commit=os.environ["COMMIT"];tree=os.environ["TREE"];digest=os.environ["DIGEST"]
    ok=False;why=None;result=None
    try:
        check(pre["status"]=="R72_SANDBOX_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict.fromkeys(st,"success"),"final stages")
        check(all(pre[k]==v for k,v in sc.items()) and sc["observed_main"]==MAIN,"final scope")
        a=read(out/"final-zip-audit.json")
        check(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==commit and a["git_subtree"]==tree and a["zip_sha256"]==digest and a["exact_member_count"]==len(pre["files"])+1,"final archive")
        check(files(p)==dict(pre["files"],**{"receipt.json":sha((p/"receipt.json").read_bytes())}),"persisted bytes")
        M=checked_report(p);b=read(p/"r72-audit.json")
        check(M["summary"]==b["summary"] and b["report_sha256"]==pre["files"]["r72-normal.json"]==pre["files"]["r72-optimized.json"],"final result")
        result=b["report_sha256"];ok=True
    except (ValueError,KeyError,TypeError,OSError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R72_SANDBOX_PASS" if ok else "R72_SANDBOX_FAILURE",steps=st,**sc,**FLAGS,artifact_id=os.environ["ARTIFACT"],artifact_digest=digest,evidence_commit=commit,evidence_tree=tree,result_sha256=result,obstruction=why,files=files(out)))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op not in ("bind","replay","audit","preupload","final"):raise ValueError("command")
    globals()[op](*(Path(x).resolve() for x in args))
