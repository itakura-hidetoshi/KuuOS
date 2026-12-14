"""R66 Sandbox: bind independent R65, evaluate full coupling, retain bounds.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r65-dependence-robust-objective-clarification-independent-49384243278-1"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
ZIP="62e4a3cba4ffaf45f3a0d4bd7f1c7b3568f0f0d1a7f8ec6ee7a86fb2f12617c9"
IR="cd348f10ce94b404d251da13585a6ac5cd48c162ffe4403b60047efeb597842f"
REPORT="88adb8f8f2d1b0453e16099609d00be14d8589adab3f24f4625160bb43c62bf3"
CERT="362678fb9ab9ee009d8a02654c60428ec77e446e95ee494c9313133c65e41cf1"
def need(ok,label):
    if not ok:raise ValueError("R66-driver:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=REPO/path
    if pin:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def deps():
    a65=load("research/minimal_core/integration/r66_r17_r65_dependence_robust_objective_clarification_independent.py","r66_a65","0b28bc0887cc97ba9c2c935dc7cb3f45efd84f4b")
    d65=a65.driver();o,z,y,x,a,d,ref,c=d65.deps()
    return a65,d65,o,z,y,x,a,d,ref,c
def core():return load("runtime/kuuos_native_active_self_organization_full_coupling_robustness_v0_27.py","r66_coupling_core")
def steps(a65,d65):return a65.steps(d65)+("R66_BIND","R66_POLICY","R66_RESTORE","R66_AUDIT")
def bind(archive,out):
    a65,d65,o,z,y,x,a,d,ref,c=deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="6b7cecfa01175117e6dd7ab62e030de931fd3d6a" and blob(ap.read_bytes())=="fad11bdc043810823a9c689029b52525b19afb5a" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49384243278-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R65_INDEPENDENT_PASS" and fr["run_id"]=="49384243278" and fr["tested_head"]=="b7570c8643b3945152f948b7ee13a6288e99fffa" and fr["runner"]=="GitHub Actions 1000449765" and fr["artifact_id"]=="16806567235" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="fea7d92cb9a95e7d21c7803ab83274e2c5e470a8" and fr["evidence_tree"]=="4401fafe6c1ee84e149a405ee53b81c1035df47a" and fr["independent_result_sha256"]==IR and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49384243278-run.json");need(api["id"]==49384243278 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    need(archive.stat().st_size==4838895 and sha(archive.read_bytes())==ZIP,"parent_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==363 and f.testzip() is None and blob(pb)=="7aff594eb5179f8da8936d1c16a27d61bcaff4a5" and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        rb=f.read("r65-independent-result.json")
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        a65.final_gate(pre,rb,aa,fr["steps"],scope,d65,ref)
        need(sha(rb)==IR,"parent_result")
        fixed=dict(o.fixed_files(z,y,x,d),**{"r65-normal.json":REPORT,"r65-optimized.json":REPORT,"r65-certificate-audit.json":CERT})
        for n,h in fixed.items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fixed:"+n)
        old=json.loads(rb)
    now=read(out/"r65-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and old["boot"]=="74d25052-6b7a-4b3d-ac52-53f432ddcd7a" and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_parent")
    put(out/"r66-coupling-parent-binding.json",dict(status="R65_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND",archive_sha256=ZIP,old_result_sha256=IR,fresh_result_sha256=sha((out/"r65-independent-result.json").read_bytes()),old_run=old["run_id"],fresh_run=now["run_id"],prior_git_archives=60,raw_failure_artifacts=1,**ref.FLAGS))
ORDER=("r65-normal.json","r63-normal.json","r62-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
def inputs(out):
    b=read(out/"r66-coupling-parent-binding.json")
    need(b["status"]=="R65_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND" and b["archive_sha256"]==ZIP and b["old_result_sha256"]==IR and b["fresh_result_sha256"]==sha((out/"r65-independent-result.json").read_bytes()) and sha((out/ORDER[0]).read_bytes())==REPORT,"input")
    return [read(out/n) for n in ORDER]
def replay(out,dst):
    a65,d65,o,z,y,x,a,d,ref,c=deps();r=core();p=d65.core()
    put(dst,r.evaluate(*inputs(out),p,c,ref))
def audit(out):
    a65,d65,o,z,y,x,a,d,ref,c=deps();r=core();p=d65.core();path=out/"r66-coupling-normal.json"
    need(path.read_bytes()==(out/"r66-coupling-optimized.json").read_bytes(),"optimized")
    normal=read(path);fresh=r.evaluate(*inputs(out),p,c,ref,independent_factory=a.model)
    need(normal==fresh,"independent_base")
    need(normal["exact_cases"]+normal["bounded_cases"]==108 and normal["prior_git_archives"]==60 and normal["continuous_transport_duals"] is True,"coverage")
    for g in normal["groups"]:
        for t in g["fee_cases"]:
            need(r.Q(t["r65_value"])<=r.Q(t["lower"])<=r.Q(t["upper"])<=min(r.Q(t["r63_value"]),r.Q(t["r65_full_coupling_worst"])),"bounds")
    put(out/"r66-coupling-certificate-audit.json",dict(status="R66_COUPLING_SANDBOX_CERTIFICATES_PASS",report_sha256=sha(path.read_bytes()),exact_cases=normal["exact_cases"],bounded_cases=normal["bounded_cases"],transport_dual_checks=normal["transport_dual_checks"],normalized_base_pricing_recomputed=True,independent_runner_certified=False,**ref.FLAGS))
def preupload(out):
    a65,d65,o,z,y,x,a,d,ref,c=deps();st={k:os.environ[k] for k in steps(a65,d65)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        v=read(out/"r66-coupling-certificate-audit.json");need(v["status"]=="R66_COUPLING_SANDBOX_CERTIFICATES_PASS" and v["exact_cases"]+v["bounded_cases"]==108 and v["report_sha256"]==sha((out/"r66-coupling-normal.json").read_bytes()),"audit")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R66_COUPLING_PREUPLOAD_PASS" if ok else "R66_COUPLING_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    a65,d65,o,z,y,x,a,d,ref,c=deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R66_COUPLING_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(a65,d65),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
        need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN,"scope")
        aa=read(f/"final-zip-audit.json")
        need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        h=sha((p/"r66-coupling-normal.json").read_bytes())
        need(h==pre["files"]["r66-coupling-normal.json"]==pre["files"]["r66-coupling-optimized.json"] and read(p/"r66-coupling-certificate-audit.json")["report_sha256"]==h,"report")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R66_COUPLING_SANDBOX_PASS" if ok else "R66_COUPLING_SANDBOX_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=False,result_sha256=h if ok else None,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","audit","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
