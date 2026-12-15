"""R70 fixed-parent Sandbox driver; exact R69 evidence, no authority.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
REPO=Path(__file__).resolve().parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r69-minimal-coupling-repair-independent-r2-49440458470-1"
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
ZIP="0817b2b121d59658eb6059c1a63eb18009c0fcf9335d2f4e20330edc53ec919d"
IR="758091415d8701312002fe2cbc8be7a03f13d8aa9a96b8f511525e80df341f81"
REPORT="9333baa6834b4c8278c7b3d768056876b7c3fd92bae264bc48f2034104960023"
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
def need(x,m):
    if not x:raise ValueError("R70-driver:"+m)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin):
    p=REPO/path;need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def parent():return load("research/minimal_core/integration/r66_r17_r69_minimal_coupling_repair_independent_r2.py","r70_r69_r2","0cfe0a6ce3d0a30758aa807c909351d62ef2fa78")
def core():return load("runtime/kuuos_native_active_self_organization_obstruction_directed_bayes_v0_31.py","r70_core","3e323bf3716cee5c4148c881285c46b2512dee26")
def verify_archive(archive,folder,expected_size,digest,pre,count):
    need(archive.stat().st_size==expected_size and sha(archive.read_bytes())==digest,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==count and z.testzip() is None and set(names)==set(pre["files"])|{"receipt.json"} and z.read("receipt.json")== (folder/"receipt.json").read_bytes(),"archive_domain")
        for n,h in pre["files"].items():need(sha(z.read(n))==h and z.read(n)==(folder/n).read_bytes(),"member:"+n)
def bind(sandbox,failed,independent,out):
    a=parent();sfr,saa,spre=a.parent_receipts()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap);pre=read(D/"receipt.json")
    need(blob(fp.read_bytes())=="e6d8ae30b7e3556ea7514a9a887f4820b3a258b8" and blob(ap.read_bytes())=="562e6fece22fb9388e4a6e786e1561e4236cf611" and blob((D/"receipt.json").read_bytes())=="b088b34121027f19ed46c9a13a6a6b1371262988" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"independent_receipts")
    a.flags(fr);a.flags(pre);a.zip_flags(aa)
    need(fr["status"]=="R69_REPAIR_INDEPENDENT_PASS" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True and fr["run_id"]=="49440458470" and fr["runner"]=="GitHub Actions 1000449838" and fr["tested_head"]=="42b96671aa1312488092d4227a16e4fe442125d2" and fr["observed_main"]==MAIN and fr["artifact_id"]=="16833093265" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="7b6fcae84e8d3f9a9312492834310fe5ad296133" and fr["evidence_tree"]=="f078a5b98c40c52094a216ba294b27252af12956" and fr["independent_result_sha256"]==IR,"independent_final")
    need(saa==read(out/"r69-sandbox-zip-audit.json") and aa==read(out/"r69-r2-zip-audit.json"),"fresh_zip_audits")
    for run,head in ((49439341108,a.HEAD),(49440458470,fr["tested_head"])):
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]=="success","run_binding")
    verify_archive(sandbox,a.D,963671,a.ZIP,spre,22);verify_archive(independent,D,998281,ZIP,pre,37)
    rb=(D/a.RESULT).read_bytes();need(sha(rb)==IR,"result")
    sc={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    a.gate(pre,rb,aa,fr["steps"],sc)
    old=json.loads(rb);need(old["boot"]=="78984e1d-7275-4f38-9a61-5199773c5f81" and old["runner_id"]==1000449838 and old["job_id"]==152188262201,"independent_identity")
    for n,h in dict(a.FIXED,**{a.RESULT:IR}).items():
        data=(D/n).read_bytes();need(sha(data)==h,"fixed:"+n)
        if n!=a.RESULT:need(data==(a.D/n).read_bytes(),"sandbox_agreement:"+n)
        with (out/n).open("xb") as f:f.write(data)
    a.regression(failed,out)
    need(sha((out/a.REG).read_bytes())==old["r1_regression_sha256"]==pre["files"][a.REG] and (out/a.REG).read_bytes()==(D/a.REG).read_bytes(),"r1_regression")
    fresh=a.derive(read(out/"r69-repair-normal.json"),read(out/"r68-descent-normal.json"),read(out/"r69-repair-audit.json"))
    need(fresh==old["independent_derivation"],"fresh_R69_certificates")
    # Pin and retain the prior runtime research sources reviewed for this bridge.
    review={"runtime/kuuos_native_active_self_organization_obstruction_exploration_v0_17.py":"603a80667179362c547417ed7a64e78b8ddfee2f","runtime/kuuos_native_active_self_organization_evidence_acquisition_v0_18.py":"1af059595e41267c51722ab8f457e93cc1d0bdc2","runtime/kuuos_native_active_self_organization_prospective_value_v0_21.py":"f971d5de9a3cc870e4580cd2b100c4317b611fae","runtime/kuuos_native_active_self_organization_minimal_coupling_repair_v0_30.py":"8d6fe5cad475b09729b7441e1ab49fbc9d6d1963"}
    for n,h in review.items():need(blob((REPO/n).read_bytes())==h,"review:"+n)
    put(out/"r70-parent-binding.json",dict(status="R69_R2_FIXED_INDEPENDENT_AND_FRESH_CERTIFICATE_AUDIT_BOUND",sandbox_members=22,failed_r1_members=29,independent_r2_members=37,sandbox_sha256=a.ZIP,failed_r1_sha256=a.R1_ZIP,independent_r2_sha256=ZIP,parent_result_sha256=IR,report_sha256=REPORT,reviewed_main=MAIN,reviewed_runtime_sources=review,review_scope="R56_OBLIGATIONS_R57_POSTERIOR_R60_DECISION_VALUE_R69_CERTIFICATES",candidate_origin="DIRECT_AUTHORSHIP_RUNTIME_EXPERIMENT",new_general_theorem_claim=False,fresh_certificate_audit=fresh,**FLAGS))
    jobs=read(out/"current-jobs.json")["jobs"];need(len(jobs)==1,"current_job_domain");j=jobs[0]
    need(j["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and j["head_sha"]==os.environ["GITHUB_SHA"] and j["runner_name"]==os.environ["RUNNER_NAME"] and j["runner_group_name"]=="GitHub Actions" and j["runner_id"] not in (0,1000449834,1000449837,1000449838),"current_job_identity")
    put(out/"r70-runner-identity.json",dict(run_id=j["run_id"],job_id=j["id"],runner=j["runner_name"],runner_id=j["runner_id"],boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),tested_head=j["head_sha"]))
def inputs(out):
    a=parent();p=read(out/"r70-parent-binding.json")
    need(p["status"]=="R69_R2_FIXED_INDEPENDENT_AND_FRESH_CERTIFICATE_AUDIT_BOUND" and p["report_sha256"]==REPORT and p["parent_result_sha256"]==IR and p["reviewed_main"]==MAIN,"parent_binding")
    for n,h in dict(a.FIXED,**{a.RESULT:IR}).items():need(sha((out/n).read_bytes())==h,"input:"+n)
    return read(out/"r69-repair-normal.json")
def replay(out,dst):put(dst,core().evaluate(inputs(out)))
def audit(out):
    p=out/"r70-observation-normal.json"
    need(p.read_bytes()==(out/"r70-observation-optimized.json").read_bytes(),"replay_bytes")
    s=core().audit(read(p),inputs(out))
    put(out/"r70-observation-audit.json",dict(status="R70_OBSERVATION_CERTIFICATES_PASS",report_sha256=sha(p.read_bytes()),**s,**FLAGS))
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
    try:
        need(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"steps")
        inputs(out);a=read(out/"r70-observation-audit.json");who=read(out/"r70-runner-identity.json")
        need(who["run_id"]==int(sc["run_id"]) and who["runner"]==sc["runner"] and who["tested_head"]==sc["tested_head"],"runner")
        need(a["status"]=="R70_OBSERVATION_CERTIFICATES_PASS" and a["cases"]==24 and a["repair_alternatives"]==70 and a["positive_outcomes"]==1260 and a["zero_outcomes"]==2268 and a["zero_obstruction_gain"]==288 and a["strict_information_values"]==522 and a["policy_cases"]==648 and a["STRICT_OBSERVE_PREFERENCE"]==329 and a["STOP_ONLY"]==262 and a["TIE_STOP_OBSERVE"]==57 and a["mixture_tamper_rejected"]==1 and a["report_sha256"]==sha((out/"r70-observation-normal.json").read_bytes())==sha((out/"r70-observation-optimized.json").read_bytes()),"audit")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R70_OBSERVATION_PREUPLOAD_PASS" if ok else "R70_OBSERVATION_PREUPLOAD_FAILURE",steps=st,**sc,current_main_certified=False,independent_runner_certified=False,obstruction=why,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R70_OBSERVATION_PREUPLOAD_PASS","preupload:"+str(pre.get("obstruction")))
        need(pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
        need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN,"scope")
        aa=read(f/"final-zip-audit.json");parent().zip_flags(aa)
        need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
        for n,x in pre["files"].items():need(sha((p/n).read_bytes())==x,"persisted:"+n)
        h=sha((p/"r70-observation-normal.json").read_bytes())
        need(h==pre["files"]["r70-observation-normal.json"]==pre["files"]["r70-observation-optimized.json"]==read(p/"r70-observation-audit.json")["report_sha256"],"result")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R70_OBSERVATION_SANDBOX_PASS" if ok else "R70_OBSERVATION_SANDBOX_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=False,result_sha256=h if ok else None,obstruction=why,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","audit","preupload","final"):globals()[op](*(Path(x).resolve() for x in args))
    else:raise ValueError("command")
