"""R69 fixed-parent Sandbox driver.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Reuse unchanged certified scope, recheck both R68 archives and all certificates.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
REPO=Path(__file__).resolve().parents[3]
D=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r68-complete-coupling-descent-independent-49426257408-1"
OLD_MAIN="2e2c66b6c31128f6a2e9d1270bd50645545c120a"
MAIN="0d37466316fed2011f6afbc3bf9f61625ad2d746"
ZIP="fab5977a8a531630dd2bab6369147f416237f0aa159d0186b85d6ab2926c82a7"
RESULT="33e9adb6bd3d563c0ef4cc56a944a4fb6915a5a410ed2cc98140beec626e9e31"
REPORT="e61c4613ac1393e1fd4bf1f243587cb541ec358b02e61ef71759a529d8d87ad2"
FROZEN={"r66-coupling-normal.json":"c32631ae747950fc9932e16796d310f1dd168fc2046d204b2f001c09dce5db33","r67-global-normal.json":"22d182e71646136a171ee8daf0f3db906a0c64867385b763d706437f1547bd2b","r68-descent-normal.json":REPORT,"r68-descent-optimized.json":REPORT,"r68-descent-certificate-audit.json":"47df43f67990ea755cda5c9fd483c8c7d59f995ad6123a9d3fc7f8c000008009","r68-descent-independent-result.json":RESULT}
FLAGS=dict(active_now=False,adoption=False,authority=False,execution_permission=False,future_only=True,model_calibrated=False,native_whole_cycle_executed=False,performance_certified=False,production_activation=False)
STEPS=("BIND","SOLVE","RESTORE","AUDIT")
def need(ok,label):
    if not ok:raise ValueError("R69-driver:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,name,pin=None):
    p=REPO/path
    if pin:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r68_complete_coupling_descent_independent.py","r69_r68_oracle","20fc893acf1b6c6e3f9f9ea1f9baf51dc1ac538e")
def core():return load("runtime/kuuos_native_active_self_organization_minimal_coupling_repair_v0_30.py","r69_core","8d6fe5cad475b09729b7441e1ab49fbc9d6d1963")
def verify_archive(archive,folder,expected_size,digest,pre,count):
    need(archive.stat().st_size==expected_size and sha(archive.read_bytes())==digest,"archive_digest")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist()
        need(len(names)==len(set(names))==count and z.testzip() is None and set(names)==set(pre["files"])|{"receipt.json"} and z.read("receipt.json")== (folder/"receipt.json").read_bytes(),"archive_domain")
        for n,h in pre["files"].items():need(sha(z.read(n))==h and z.read(n)==(folder/n).read_bytes(),"member:"+n)
def bind(sandbox,independent,out):
    a=oracle();sfr,saa,spre=a.parent_receipts()
    fp=D.with_name(D.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
    fr=read(fp);aa=read(ap);pre=read(D/"receipt.json")
    need(blob(fp.read_bytes())=="7de3313cfc9046a5223c78c865363dfd2fa7d9f5" and blob(ap.read_bytes())=="8a73d145f45a933e00edb7caf86029a8a68c2d73" and blob((D/"receipt.json").read_bytes())=="f4de6ebc34120a99fa87dbc6962a7d0895bb1aab" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"independent_receipts")
    need(fr["status"]=="R68_DESCENT_INDEPENDENT_PASS" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True and fr["run_id"]=="49426257408" and fr["runner"]=="GitHub Actions 1000449796" and fr["tested_head"]=="68c9984d4f913883bfcbeaadc29b9b7e9b4a27c2" and fr["observed_main"]==OLD_MAIN and fr["artifact_id"]=="16827657362" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="526e7e2325a7279ef54019721b5ec71d5f34dfaa" and fr["evidence_tree"]=="fd42b044e1b159422e7268215170d5f5d3d852b1" and fr["independent_result_sha256"]==RESULT,"independent_final")
    for x in (fr,pre):a.flags(x)
    need(saa==read(out/"sandbox-zip-audit.json") and aa==read(out/"independent-zip-audit.json"),"fresh_zip_audits")
    for run,head in ((49419334003,a.HEAD),(49426257408,fr["tested_head"])):
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]=="success","run_binding")
    verify_archive(sandbox,a.D,6757580,a.ZIP,spre,417)
    verify_archive(independent,D,6789130,ZIP,pre,423)
    rb=(D/a.RESULT).read_bytes();need(sha(rb)==RESULT,"result")
    sc={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
    a.gate(pre,rb,aa,fr["steps"],sc)
    old=json.loads(rb);need(old["boot"]=="e0e5bf3a-ba0d-4cb6-86d8-1607d2a55f26","old_boot")
    for n,h in FROZEN.items():
        data=(D/n).read_bytes();need(sha(data)==h,"fixed:"+n)
        if n!=a.RESULT:need(data==(a.D/n).read_bytes(),"sandbox_agreement:"+n)
        with (out/n).open("xb") as f:f.write(data)
    fresh=a.derive(read(out/"r68-descent-normal.json"),read(out/"r66-coupling-normal.json"),read(out/"r67-global-normal.json"))
    need(fresh==old["independent_derivation"],"fresh_R68_certificates")
    put(out/"parent-binding.json",dict(status="R68_FIXED_INDEPENDENT_AND_FRESH_CERTIFICATE_AUDIT_BOUND",sandbox_members=417,independent_members=423,previous_archive_audits_retained=67,newly_reaudited_archives=2,sandbox_sha256=a.ZIP,independent_sha256=ZIP,parent_result_sha256=RESULT,report_sha256=REPORT,old_main=OLD_MAIN,reviewed_main=MAIN,main_transition="AGENTS_MD_AND_UNRELATED_ADDITIVE_QI_V687_LEAN",fresh_certificate_audit=fresh,**FLAGS))
def inputs(out):
    p=read(out/"parent-binding.json");need(p["status"]=="R68_FIXED_INDEPENDENT_AND_FRESH_CERTIFICATE_AUDIT_BOUND" and p["report_sha256"]==REPORT and p["parent_result_sha256"]==RESULT and p["reviewed_main"]==MAIN,"parent_binding")
    for n,h in FROZEN.items():need(sha((out/n).read_bytes())==h,"input:"+n)
    return read(out/"r68-descent-normal.json")
def replay(out,dst):put(dst,core().evaluate(inputs(out)))
def audit(out):
    R=inputs(out);p=out/"r69-repair-normal.json"
    need(p.read_bytes()==(out/"r69-repair-optimized.json").read_bytes(),"replay_bytes")
    stats=core().audit(read(p),R)
    put(out/"r69-repair-audit.json",dict(status="R69_REPAIR_CERTIFICATES_PASS" if stats["unresolved"]==0 else "R69_REPAIR_HOLD",report_sha256=sha(p.read_bytes()),**stats,**FLAGS))
    need(stats["unresolved"]==0,"unresolved")
def preupload(out):
    st={k:os.environ.get(k,"missing") for k in STEPS};ok=False;why=None
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"])
    try:
        need(st==dict.fromkeys(STEPS,"success") and sc["observed_main"]==MAIN,"steps")
        inputs(out);a=read(out/"r69-repair-audit.json")
        need(a["status"]=="R69_REPAIR_CERTIFICATES_PASS" and a["unresolved"]==0 and a["distinct"]==93 and a["occurrences"]==2735 and a["primal_equalities"]==2976 and a["dual_inequalities"]==7998 and a["tamper_rejected"]==210 and a["report_sha256"]==sha((out/"r69-repair-normal.json").read_bytes())==sha((out/"r69-repair-optimized.json").read_bytes()),"audit")
        ok=True
    except (ValueError,OSError,KeyError,TypeError) as e:why=str(e)
    put(out/"receipt.json",dict(status="R69_REPAIR_PREUPLOAD_PASS" if ok else "R69_REPAIR_PREUPLOAD_FAILURE",steps=st,**sc,current_main_certified=False,independent_runner_certified=False,obstruction=why,**FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final(f):
    p=Path(os.environ["DIRECTORY"]);pre=read(p/"receipt.json");st={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")}
    sc=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;why=None;h=None
    try:
        need(pre["status"]=="R69_REPAIR_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and st==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"steps")
        need(all(pre[k]==sc[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and sc["observed_main"]==MAIN,"scope")
        aa=read(f/"final-zip-audit.json")
        need(aa["status"]=="R37_UPLOADED_ZIP_PASS" and all(aa[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and aa["git_commit"]==sc["evidence_commit"] and aa["git_subtree"]==sc["evidence_tree"] and aa["zip_sha256"]==sc["artifact_digest"] and aa["exact_member_count"]==len(pre["files"])+1,"zip")
        for n,x in pre["files"].items():need(sha((p/n).read_bytes())==x,"persisted:"+n)
        h=sha((p/"r69-repair-normal.json").read_bytes())
        need(h==pre["files"]["r69-repair-normal.json"]==pre["files"]["r69-repair-optimized.json"]==read(p/"r69-repair-audit.json")["report_sha256"],"result")
        ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:why=str(e)
    put(f/"receipt.json",dict(status="R69_REPAIR_SANDBOX_PASS" if ok else "R69_REPAIR_SANDBOX_FAILURE",steps=st,**sc,artifact_id=os.environ["ARTIFACT"],current_main_certified=False,independent_runner_certified=False,result_sha256=h if ok else None,obstruction=why,**FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","audit","preupload","final"):globals()[op](*(Path(x).resolve() for x in args))
    else:raise ValueError("command")
