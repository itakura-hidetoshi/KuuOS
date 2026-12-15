"""R71 Sandbox driver. Reuse fixed R70 certificates; no external action.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
from fractions import Fraction as Q
REPO=Path(__file__).resolve().parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r70-obstruction-directed-bayes-independent-49441832027-1"
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
ZIP="d5fd6ba5165971ba78e7743ef9dded1aeb3566838def2b86e8979578bcafd7b8"
IR="28bd6ed0b9b55cfaa200f6a837fccd97e253d097b4cf91b49d69f1f08a7d5c72"
REPORT="edea521fd17132f17ce7fbd95ffdc3559440ee4923d926c0a8ffa0185578d049"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
def need(x,m):
    if not x:raise ValueError("R71-driver:"+m)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def parent():return load("research/minimal_core/integration/r66_r17_r70_obstruction_directed_bayes_independent.py","r71_parent_oracle","9dc7ab2dc692e37afa4a3244bfe7947eb66d9a55")
def ref():return load("runtime/kuuos_native_active_self_organization_obstruction_directed_bayes_v0_31.py","r71_parent_core","3e323bf3716cee5c4148c881285c46b2512dee26")
def core():return load("runtime/kuuos_native_active_self_organization_sequential_obstruction_bayes_v0_32.py","r71_core","395c09c5e1e98839e430c5d22160408600436684")
def verify_archive(archive,folder,size,digest,pre,count):
    need(archive.stat().st_size==size and sha(archive.read_bytes())==digest,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==count and z.testzip() is None and set(names)==set(pre["files"])|{"receipt.json"} and z.read("receipt.json")== (folder/"receipt.json").read_bytes(),"archive_domain")
        for n,h in pre["files"].items():need(sha(z.read(n))==h and z.read(n)==(folder/n).read_bytes(),"member:"+n)
def bind(sandbox,independent,out):
    a=parent();sfr,saa,spre=a.parent_receipts()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap);pre=read(D/"receipt.json")
    need(blob(fp.read_bytes())=="0b0f253e22191c7260e58ba4b029892cdd5f2794" and blob(ap.read_bytes())=="da0720471a40ac897f6f38f198006c6ca3760869" and blob((D/"receipt.json").read_bytes())=="0c4b721a143f48c3e04d56948400573f74efc739" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"independent_receipts")
    a.flags(fr);a.flags(pre);a.zip_flags(aa)
    need(fr["status"]=="R70_OBSERVATION_INDEPENDENT_PASS" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True and fr["run_id"]=="49441832027" and fr["runner"]=="GitHub Actions 1000449841" and fr["tested_head"]=="70f698ad26ebe761cfe6e6db6e7dc8264f76f654" and fr["observed_main"]==MAIN and fr["artifact_id"]=="16832779395" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="ba1594176e739700753c6cbd03fcffd1bfe42b42" and fr["evidence_tree"]=="f2eb3a1b665ac4474b34f98aa910d14ee99903ef" and fr["independent_result_sha256"]==IR,"independent_final")
    need(saa==read(out/"r70-sandbox-zip-audit.json") and aa==read(out/"r70-independent-zip-audit.json"),"fresh_zip_audits")
    for run,head in ((49441269919,a.HEAD),(49441832027,fr["tested_head"])):
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]=="success","run_binding")
    verify_archive(sandbox,a.D,1289395,a.ZIP,spre,32);verify_archive(independent,D,1307069,ZIP,pre,39)
    rb=(D/a.RESULT).read_bytes();need(sha(rb)==IR,"result")
    sc={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    a.gate(pre,rb,aa,fr["steps"],sc);old=json.loads(rb)
    need(old["boot"]=="d6a439e6-4fc9-4ffc-aaba-8637d899912f" and old["runner_id"]==1000449841 and old["job_id"]==152192948164,"independent_identity")
    for n,h in dict(a.FIXED,**{a.RESULT:IR}).items():
        data=(D/n).read_bytes();need(sha(data)==h,"fixed:"+n)
        if n!=a.RESULT:need(data==(a.D/n).read_bytes(),"sandbox_agreement:"+n)
        with (out/n).open("xb") as f:f.write(data)
    fresh=a.derive(read(out/"r70-observation-normal.json"),read(out/"r69-repair-normal.json"),read(out/"r70-observation-audit.json"))
    need(fresh==old["independent_derivation"],"fresh_R70_certificates")
    review={"runtime/kuuos_native_active_self_organization_sequential_objective_clarification_v0_25.py":"f681712944d43d638ab11dd63f4f4c7086c7eaa8","runtime/kuuos_native_active_self_organization_dependence_robust_objective_clarification_v0_26.py":"d58d6ff87e8186b0e5aebd353bb1f8816a659d8a","runtime/kuuos_native_active_self_organization_obstruction_directed_bayes_v0_31.py":"3e323bf3716cee5c4148c881285c46b2512dee26"}
    for n,h in review.items():need(blob((REPO/n).read_bytes())==h,"review:"+n)
    put(out/"r71-parent-binding.json",dict(status="R70_FIXED_INDEPENDENT_AND_FRESH_CERTIFICATE_AUDIT_BOUND",sandbox_members=32,independent_members=39,sandbox_sha256=a.ZIP,independent_sha256=ZIP,parent_result_sha256=IR,report_sha256=REPORT,reviewed_main=MAIN,reviewed_runtime_sources=review,review_scope="R64_ADAPTIVE_STOPPING_R65_DEPENDENCE_KERNELS_R70_REPAIR_HYPOTHESES",candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",new_general_theorem_claim=False,fresh_certificate_audit=fresh,**FLAGS))
    jobs=read(out/"current-jobs.json")["jobs"];need(len(jobs)==1,"job_domain");j=jobs[0]
    need(j["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and j["head_sha"]==os.environ["GITHUB_SHA"] and j["runner_name"]==os.environ["RUNNER_NAME"] and j["runner_group_name"]=="GitHub Actions" and j["runner_id"] not in (0,1000449840,1000449841),"runner")
    put(out/"r71-runner-identity.json",dict(run_id=j["run_id"],job_id=j["id"],runner=j["runner_name"],runner_id=j["runner_id"],boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),tested_head=j["head_sha"]))
def inputs(out):
    a=parent();p=read(out/"r71-parent-binding.json")
    need(p["status"]=="R70_FIXED_INDEPENDENT_AND_FRESH_CERTIFICATE_AUDIT_BOUND" and p["report_sha256"]==REPORT and p["parent_result_sha256"]==IR and p["reviewed_main"]==MAIN,"parent_binding")
    for n,h in dict(a.FIXED,**{a.RESULT:IR}).items():need(sha((out/n).read_bytes())==h,"input:"+n)
    return read(out/"r70-observation-normal.json")
def case_path(dst,i):return dst.with_name(dst.stem+"-case-"+str(i).zfill(2)+".json")
def manifest(rows,index,R,c):
    summary=c.summarize(rows,R)
    need(summary["obstructed_occurrences"]==36 and summary["hypotheses"]==94,"coverage")
    return dict(status="R71_SEQUENTIAL_OBSTRUCTION_BAYES_RESEARCH",parent_report_sha256=REPORT,parent_independent_result_sha256=IR,observation_models=list(c.MODELS),observation_horizon=2,distinct_edges_only=True,abstract_response_laws_only=True,joint_law_for_original_obstruction=False,models_known_within_each_policy=True,model_uncertainty_robust_policy_certified=False,complete_optimal_face_enumerated=False,actual_probability_model="NO_DATA",actual_acquisition_cost="NO_DATA",actual_dispatch_allowed=False,repair_applied=False,terminal_decisions="HYPOTHETICAL_REVIEW_LABELS_ONLY",original_evidence_preserved=True,obstructed_occurrence_provenance=[o for o in R["occurrences"] if o["state"]=="CERTIFIED_OBSTRUCTION"],case_index=index,summary=summary,**FLAGS)
def replay(out,dst):
    R=inputs(out);c=core();a=ref();rows=[];index=[]
    for i,row in enumerate(c.evaluate(R,a)):
        p=case_path(dst,i);put(p,row);rows.append(row);index.append(dict(index=i,scenario_id=row["scenario_id"],sha256=sha(p.read_bytes())))
    put(dst,manifest(rows,index,R,c))
def audit(out):
    R=inputs(out);c=core();a=ref()
    normal=out/"r71-sequential-normal.json";opt=out/"r71-sequential-optimized.json"
    need(normal.read_bytes()==opt.read_bytes(),"manifest_bytes")
    M=read(normal);rows=[];index=[]
    for i,row in enumerate(c.evaluate(R,a)):
        p=case_path(normal,i);q=case_path(opt,i);b=p.read_bytes()
        need(b==q.read_bytes() and json.loads(b)==row,"case_reconstruction:"+str(i))
        rows.append(row);index.append(dict(index=i,scenario_id=row["scenario_id"],sha256=sha(b)))
    need(M==manifest(rows,index,R,c),"manifest_reconstruction")
    old=R["cases"][0];r=old["objective"];H=[c.tabs(old["original_scenario"]["tables"])]+[c.tabs(x["tables"]) for x in old["alternative_sources"]]
    W=[c.vec(old["original_repair_atom_weights"])]+[c.vec(x["atom_weights"]) for x in old["alternative_sources"]]
    leaf=rows[0]["priors"][0]["models"][0]["pairs"][0]["positive_histories"][0];bad=dict(leaf["mixture"],distance=str(Q(leaf["mixture"]["distance"])+1))
    try:a.verify_mixture(r,H,W,c.vec(old["dual"]),Q(old["distance"]),c.vec(leaf["posterior"]),bad)
    except ValueError:pass
    else:need(False,"mixture_tamper_accept")
    put(out/"r71-sequential-audit.json",dict(status="R71_SEQUENTIAL_CERTIFICATES_PASS",report_sha256=sha(normal.read_bytes()),case_files_checked=24,case_bytes_equal=True,mixture_tamper_rejected=1,**M["summary"],**FLAGS))
def check_cases(p,a):
    normal=p/"r71-sequential-normal.json";opt=p/"r71-sequential-optimized.json"
    need(a["report_sha256"]==sha(normal.read_bytes())==sha(opt.read_bytes()),"report")
    M=read(normal)
    need(len(M["case_index"])==24 and M["summary"]=={k:a[k] for k in M["summary"]},"summary")
    for i,row in enumerate(M["case_index"]):
        need(row["index"]==i and sha(case_path(normal,i).read_bytes())==sha(case_path(opt,i).read_bytes())==row["sha256"],"case_hash:"+str(i))
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
    try:
        need(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"steps")
        inputs(out);a=read(out/"r71-sequential-audit.json");who=read(out/"r71-runner-identity.json")
        need(who["run_id"]==int(sc["run_id"]) and who["runner"]==sc["runner"] and who["tested_head"]==sc["tested_head"],"runner")
        need(a["status"]=="R71_SEQUENTIAL_CERTIFICATES_PASS" and a["cases"]==24 and a["hypotheses"]==94 and a["obstructed_occurrences"]==36 and a["pair_marginal_checks"]==27636 and a["positive_history_certificates"]==10788 and a["zero_history_cells"]==117084 and a["policy_cases"]==1296 and a["cross_model"]==dict(conditions=648,different_optimal_value=344,different_root_minimizers=223,different_strict_two_step_gain=69) and a["case_files_checked"]==24 and a["case_bytes_equal"] is True and a["mixture_tamper_rejected"]==1,"audit")
        check_cases(out,a);ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R71_SEQUENTIAL_PREUPLOAD_PASS" if ok else "R71_SEQUENTIAL_PREUPLOAD_FAILURE",steps=st,**sc,current_main_certified=False,independent_runner_certified=False,obstruction=why,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R71_SEQUENTIAL_PREUPLOAD_PASS","preupload:"+str(pre.get("obstruction")))
        need(pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
        need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN,"scope")
        aa=read(f/"final-zip-audit.json");parent().zip_flags(aa)
        need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
        for n,x in pre["files"].items():need(sha((p/n).read_bytes())==x,"persisted:"+n)
        check_cases(p,read(p/"r71-sequential-audit.json"))
        h=pre["files"]["r71-sequential-normal.json"];ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R71_SEQUENTIAL_SANDBOX_PASS" if ok else "R71_SEQUENTIAL_SANDBOX_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=False,result_sha256=h if ok else None,obstruction=why,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","audit","preupload","final"):globals()[op](*(Path(x).resolve() for x in args))
    else:raise ValueError("command")
