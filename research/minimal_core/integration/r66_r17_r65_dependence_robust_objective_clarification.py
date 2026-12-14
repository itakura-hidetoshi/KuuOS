"""R65 Sandbox: archived R64 receipt binding, replay and independent base pricing.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No claim of distinct-runner R65 certification.
"""
import hashlib,json,sys,os,zipfile,importlib.util
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r64-sequential-objective-clarification-independent-49371997947-1"
MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
ZIP="e60ba275c8a4bca180fc782bec444295c2e4b2609084d0416883d364c497f224"
IR="3f9c52742d001c42f437b2f528332fb23ec685945f28717a764815f100c87a43"
REPORT="63d458bac85b1e728d6483230c6546f81858c2fc2f8dd4e3ca245cf0d4a4ba6b"
def need(ok,label):
    if not ok:raise ValueError("R65-driver:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=REPO/path
    if pin:need(blob(p.read_bytes())==pin,"source")
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def deps():
    o=load("research/minimal_core/integration/r66_r17_r64_sequential_objective_clarification_independent.py","r65_a64","19c643fad3de6b44241baf47be4dadcfb4391deb")
    z=o.driver();y,x,a,d,ref,c=z.deps()
    return o,z,y,x,a,d,ref,c
def core():return load("runtime/kuuos_native_active_self_organization_dependence_robust_objective_clarification_v0_26.py","r65_core")
def steps(o,z,y,x,a,d,ref):return o.steps(z,y,x,a,d,ref)+("R65_BIND","R65_POLICY","R65_RESTORE","R65_AUDIT")
def bind(archive,out):
    o,z,y,x,a,d,ref,c=deps()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap)
    need(blob(fp.read_bytes())=="9c590dcb897e2d07dfcaa2dad16dcd508d5f3018" and blob(ap.read_bytes())=="c4f453b7ebbda704ceb45995c76b8b97aafe711e" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/"49371997947-zip-audit.json"),"receipts")
    need(fr["status"]=="R64_SEQUENTIAL_OBJECTIVE_CLARIFICATION_INDEPENDENT_PASS" and fr["run_id"]=="49371997947" and fr["tested_head"]=="8c346b321d2c90e4dad8b1179701f3c48c9efd96" and fr["runner"]=="GitHub Actions 1000449760" and fr["artifact_id"]=="16801106509" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="9421ce1789c6aff4a23e798a2757774438c1278d" and fr["evidence_tree"]=="c1990b2f04a5c987a9543db529377d999f24c3c4" and fr["independent_result_sha256"]==IR and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"parent_final")
    api=read(out/"49371997947-run.json");need(api["id"]==49371997947 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","parent_run")
    need(archive.stat().st_size==4469902 and sha(archive.read_bytes())==ZIP,"parent_zip")
    with zipfile.ZipFile(archive) as f:
        names=f.namelist();pb=f.read("receipt.json");pre=json.loads(pb)
        need(len(names)==len(set(names))==347 and f.testzip() is None and blob(pb)=="c6b476900e85959feb222fe4b7d7e76a6d627879" and pb==(D/"receipt.json").read_bytes() and set(names)==set(pre["files"])|{"receipt.json"},"parent_members")
        for n,h in pre["files"].items():need(sha(f.read(n))==h and f.read(n)==(D/n).read_bytes(),"parent_member:"+n)
        rb=f.read("r64-independent-result.json")
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        o.final_gate(pre,rb,aa,fr["steps"],scope,z,y,x,a,d,ref)
        need(sha(rb)==IR and sha(f.read("r64-normal.json"))==REPORT,"parent_result")
        for n,h in o.fixed_files(z,y,x,d).items():need(sha(f.read(n))==h and f.read(n)==(out/n).read_bytes(),"fixed:"+n)
        old=json.loads(rb)
    now=read(out/"r64-independent-result.json");omit=("run_id","runner","boot")
    need({k:v for k,v in old.items() if k not in omit}=={k:v for k,v in now.items() if k not in omit} and all(old[k]!=now[k] for k in omit) and old["boot"]=="1dfb2659-98ed-4a09-aa14-48c2eb0bac2d" and now["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and now["runner"]==os.environ["RUNNER_NAME"] and now["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"fresh_parent")
    need(sha((out/"r64-normal.json").read_bytes())==REPORT,"fresh_report")
    put(out/"r65-parent-binding.json",dict(status="R64_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND",old_run=old["run_id"],fresh_run=now["run_id"],old_boot=old["boot"],fresh_boot=now["boot"],archive_sha256=ZIP,old_result_sha256=IR,fresh_result_sha256=sha((out/"r64-independent-result.json").read_bytes()),prior_git_archives=58,raw_failure_artifacts=1,**ref.FLAGS))
ORDER=("r64-normal.json","r63-normal.json","r62-normal.json","r60-normal.json","r58-normal.json","r57-normal.json","r56-normal.json")
def inputs(out):
    b=read(out/"r65-parent-binding.json")
    need(b["status"]=="R64_INDEPENDENT_ARCHIVE_AND_FRESH_REPLAY_BOUND" and b["archive_sha256"]==ZIP and b["old_result_sha256"]==IR and b["fresh_result_sha256"]==sha((out/"r64-independent-result.json").read_bytes()) and sha((out/ORDER[0]).read_bytes())==REPORT,"input")
    return [read(out/n) for n in ORDER]
def replay(out,dst):
    o,z,y,x,a,d,ref,c=deps();r=core()
    put(dst,r.evaluate(*inputs(out),c,ref))
def audit(out):
    o,z,y,x,a,d,ref,c=deps();r=core();p=out/"r65-normal.json"
    need(p.read_bytes()==(out/"r65-optimized.json").read_bytes(),"optimized")
    v=read(p);fresh=r.evaluate(*inputs(out),c,ref,independent_factory=a.model)
    need(v==fresh,"independent_normalized_base")
    need(v["exact_cases"]==108 and v["prior_git_archives"]==58,"full_exact")
    for t in v["groups"]:
        for row in t["fee_cases"]:
            for k,rr in enumerate(row["rounds"]):
                n=len(rr["primal"]);cols=[r.vec(c["regrets"]) for c in row["columns"][:n]]
                r.verify_game(cols,r.vec(rr["dual"]),r.vec(rr["primal"]),r.Q(rr["value"]),r.vec(rr["expected"]))
                need(r.dot(r.vec(rr["dual"]),r.vec(rr["pricing"]["regrets"]))==r.Q(rr["pricing"]["weighted"]),"pricing")
            need(r.Q(row["lower"])==r.Q(row["upper"]) and r.Q(row["r64_value"])<=r.Q(row["upper"])<=r.Q(row["r63_value"]),"bounds")
    put(out/"r65-certificate-audit.json",dict(status="R65_SANDBOX_CERTIFICATES_PASS",report_sha256=sha(p.read_bytes()),exact_cases=v["exact_cases"],normalized_base_pricing_recomputed=True,independent_runner_certified=False,**ref.FLAGS))
def preupload(out):
    o,z,y,x,a,d,ref,c=deps();st={k:os.environ[k] for k in steps(o,z,y,x,a,d,ref)};ok=False;why=None
    try:
        need(all(v=="success" for v in st.values()) and os.environ["OBSERVED_MAIN"]==MAIN,"steps")
        v=read(out/"r65-certificate-audit.json");need(v["status"]=="R65_SANDBOX_CERTIFICATES_PASS" and v["exact_cases"]==108 and v["report_sha256"]==sha((out/"r65-normal.json").read_bytes()),"audit")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R65_PREUPLOAD_PASS" if ok else "R65_PREUPLOAD_FAILURE",steps=st,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],current_main_certified=False,independent_runner_certified=False,obstruction=why,**ref.FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    o,z,y,x,a,d,ref,c=deps();p=Path(os.environ["DIRECTORY"]);st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(p/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R65_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(steps(o,z,y,x,a,d,ref),"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
        need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"scope")
        aa=read(f/"final-zip-audit.json")
        need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==scope["evidence_commit"] and aa["git_subtree"]==scope["evidence_tree"] and aa["zip_sha256"]==scope["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
        for n,v in pre["files"].items():need(sha((p/n).read_bytes())==v,"persisted:"+n)
        h=sha((p/"r65-normal.json").read_bytes())
        need(h==pre["files"]["r65-normal.json"]==pre["files"]["r65-optimized.json"] and read(p/"r65-certificate-audit.json")["report_sha256"]==h,"report")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R65_SANDBOX_PASS" if ok else "R65_SANDBOX_FAILURE",steps=st,**scope,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=False,result_sha256=h if ok else None,obstruction=why,**ref.FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","audit","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
