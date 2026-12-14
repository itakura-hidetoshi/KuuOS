"""R67 Sandbox: bind certified R66 R2, evaluate global joint descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r66-full-coupling-robustness-independent-r2-49401653727-1"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
ZIP="d10c9c7dccf911a49efb04726c8a23d51ab441c01738fd855f6d227be97da441"
IR="84077c4679ceef8bd2b6f835a6715224bb6b5a59421470b61171fae18a2b2fab"
REPORT="c32631ae747950fc9932e16796d310f1dd168fc2046d204b2f001c09dce5db33"
CERT="bfd6422b231b8e422e032701725437dbc2091d021e205f51deb4cc5f5060f28d"
REG="8bd255094ef6d65b0735e5b895ac1a5c9dde72948229949cc5d5ac72f288e395"
def need(ok,label):
    if not ok:raise ValueError("R67-driver:"+label)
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
    a66=load("research/minimal_core/integration/r66_r17_r66_full_coupling_robustness_independent_r2.py","r67_a66","5388f7d20a7c20de286ba4e8fcaa50c1c0e13ab7")
    d66=a66.driver();a65,d65,o,z,y,x,a,d,ref,c=d66.deps()
    return a66,d66,a65,d65,o,z,y,x,a,d,ref,c
def core():return load("runtime/kuuos_native_active_self_organization_global_coupling_descent_v0_28.py","r67_global_core")
def steps(a66,d66,a65,d65):return a66.steps(d66,a65,d65)+("R67_BIND","R67_POLICY","R67_RESTORE","R67_AUDIT")
def bind(archive,out):
    a66,d66,a65,d65,o,z,y,x,a,d,ref,c=deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="8e2ef656f2b2a44321cf39d33c4284b61f16d687" and blob(ap.read_bytes())=="8b1876a194028f4c8f83dd635407aaa5315c48de" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49401653727-zip-audit.json"),"parent_receipts")
    need(fr["status"]=="R66_COUPLING_INDEPENDENT_PASS" and fr["run_id"]=="49401653727" and fr["tested_head"]=="22052f7b369d7240fd2b725252a7c3a44e2e3711" and fr["runner"]=="GitHub Actions 1000449772" and fr["artifact_id"]=="16813667941" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="fe07240381f54964e9078075e95790f30dc2e90a" and fr["evidence_tree"]=="a8bc173be9005a4103ef5bd123a91653aae03d0d" and fr["independent_result_sha256"]==IR and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49401653727-run.json");need(api["id"]==49401653727 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    need(archive.stat().st_size==5765653 and sha(archive.read_bytes())==ZIP,"parent_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==385 and f.testzip() is None and blob(pb)=="d1ddcd8203231515a0869a2fe081b34bd18b4d8f" and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"member:"+n)
        rb=f.read("r66-coupling-independent-result.json");scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        a66.final_gate(pre,rb,aa,fr["steps"],scope,d66,a65,d65,ref);need(sha(rb)==IR,"parent_result")
        fixed=dict(o.fixed_files(z,y,x,d),**{"r65-normal.json":d66.REPORT,"r65-optimized.json":d66.REPORT,"r65-certificate-audit.json":d66.CERT,"r66-coupling-normal.json":REPORT,"r66-coupling-optimized.json":REPORT,"r66-coupling-certificate-audit.json":CERT,"r66-coupling-r1-regression.json":REG})
        for n,h in fixed.items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fixed:"+n)
        old=json.loads(rb)
    now=read(out/"r66-coupling-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and old["boot"]=="bfafc53b-bcc5-487d-b873-7c2a929515c8" and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_parent")
    put(out/"r67-global-parent-binding.json",dict(status="R66_R2_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND",archive_sha256=ZIP,old_result_sha256=IR,fresh_result_sha256=sha((out/"r66-coupling-independent-result.json").read_bytes()),old_run=old["run_id"],fresh_run=now["run_id"],prior_git_archives=63,raw_failure_artifacts=1,**ref.FLAGS))
ORDER=("r66-coupling-normal.json","r65-normal.json","r63-normal.json","r62-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
def inputs(out):
    b=read(out/"r67-global-parent-binding.json")
    need(b["status"]=="R66_R2_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND" and b["archive_sha256"]==ZIP and b["old_result_sha256"]==IR and b["fresh_result_sha256"]==sha((out/"r66-coupling-independent-result.json").read_bytes()) and sha((out/ORDER[0]).read_bytes())==REPORT,"input")
    return [read(out/n) for n in ORDER]
def replay(out,dst):
    a66,d66,a65,d65,o,z,y,x,a,d,ref,c=deps();r=core()
    put(dst,r.evaluate(*inputs(out),d66.core(),d65.core(),c,ref))
def audit(out):
    a66,d66,a65,d65,o,z,y,x,a,d,ref,c=deps();r=core();path=out/"r67-global-normal.json"
    need(path.read_bytes()==(out/"r67-global-optimized.json").read_bytes(),"optimized")
    normal=read(path);fresh=r.evaluate(*inputs(out),d66.core(),d65.core(),c,ref,independent_factory=a.model)
    need(normal==fresh,"independent_base")
    need(normal["exact_cases"]+normal["bounded_cases"]==108 and normal["prior_git_archives"]==63 and normal["continuous_joint_duals"] is True and normal["r65_global_lifts"]==12 and len(normal["gluing_scan"]["constructed_obstructions"])==3,"coverage")
    for g in normal["groups"]:
        for t in g["fee_cases"]:
            need(r.Q(t["r65_value"])<=r.Q(t["lower"])<=r.Q(t["upper"])<=r.Q(t["r66_value"])<=r.Q(t["r63_value"]),"bounds")
    put(out/"r67-global-certificate-audit.json",dict(status="R67_GLOBAL_SANDBOX_CERTIFICATES_PASS",report_sha256=sha(path.read_bytes()),exact_cases=normal["exact_cases"],bounded_cases=normal["bounded_cases"],joint_dual_checks=normal["joint_dual_checks"],r65_global_lifts=12,constructed_nonextendibility_witnesses=3,normalized_base_pricing_recomputed=True,independent_runner_certified=False,**ref.FLAGS))
def preupload(out):
    a66,d66,a65,d65,o,z,y,x,a,d,ref,c=deps();st={k:os.environ[k] for k in steps(a66,d66,a65,d65)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        v=read(out/"r67-global-certificate-audit.json");need(v["status"]=="R67_GLOBAL_SANDBOX_CERTIFICATES_PASS" and v["exact_cases"]+v["bounded_cases"]==108 and v["report_sha256"]==sha((out/"r67-global-normal.json").read_bytes()),"audit")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R67_GLOBAL_PREUPLOAD_PASS" if ok else "R67_GLOBAL_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    a66,d66,a65,d65,o,z,y,x,a,d,ref,c=deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R67_GLOBAL_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(a66,d66,a65,d65),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
        need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN,"scope")
        aa=read(f/"final-zip-audit.json")
        need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        h=sha((p/"r67-global-normal.json").read_bytes());need(h==pre["files"]["r67-global-normal.json"]==pre["files"]["r67-global-optimized.json"] and read(p/"r67-global-certificate-audit.json")["report_sha256"]==h,"report")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R67_GLOBAL_SANDBOX_PASS" if ok else "R67_GLOBAL_SANDBOX_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=False,result_sha256=h if ok else None,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","audit","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
