"""R51 prospective epistemic execution; fixed R48 adapter, one new outer row.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
PARENT="research/minimal_core/evidence/integration/central-core-native-r66-r17-r50-epistemic-exploration-independent-49237693175-1"
ZIP="733cbdd0cc111ff91f8290e3d132ceec8599a83ecdab443df2f5de9798f3dcf3"
CERTS=["3c852c16ba19e22da48136a533cb23c120881cfc","37728a64bd01869cacfea8aa35e32970b0bc04bf"]
def need(ok,label):
    if not ok:raise ValueError("R51:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:
        json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def a50():return load("research/minimal_core/integration/r66_r17_r50_epistemic_exploration_independent.py","8b56fcacf7aac144dabcdd26e3786680969c4e6d","r51_a50")
def q48():return load("research/minimal_core/integration/r66_r17_r48_prospective_prediction_execution.py","d298bcf3fe741e6341d310a0156c4d329efeb5f0","r51_q48")
def core():return load("runtime/kuuos_native_active_self_organization_epistemic_posterior_v0_12.py",None,"r51_core")
def c49():return load("runtime/kuuos_native_active_self_organization_model_selection_v0_10.py","a7e43e6f7a2a3e10436b5bcaa12bdaa751f9d095","r51_c49")
def live_identity():return dict(runner=os.environ["RUNNER_NAME"],boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip())
def bind(z,out):
    a=a50();x=read(out/"r50-input.json");r=read(out/"r50-normal.json");fresh=read(out/"independent-result.json")
    need(sha((out/"r50-input.json").read_bytes())==a.INPUT_SHA and sha((out/"r50-normal.json").read_bytes())==a.REPORT_SHA and (out/"r50-normal.json").read_bytes()==(out/"r50-optimized.json").read_bytes(),"R50_replay")
    summary=a.check_report(x,r)
    need(z.stat().st_size==303820 and sha(z.read_bytes())==ZIP,"R50_independent_zip")
    fp=REPO/(PARENT+"-final-audit/receipt.json");ap=fp.with_name("final-zip-audit.json");fr=read(fp);audit=read(ap)
    need(blob(fp.read_bytes())==CERTS[1] and blob(ap.read_bytes())=="6182ec9226d3e6e00c6debd7d0a086e8d237d342" and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"],"R50_receipts")
    need(fr["status"]=="R50_EPISTEMIC_INDEPENDENT_PASS" and fr["run_id"]=="49237693175" and fr["tested_head"]=="899f67a219d88616dbdd8a024e4c6d2a88bcd65c" and fr["artifact_id"]=="16727487534" and fr["artifact_digest"]==ZIP and fr["evidence_commit"]=="f8aecc3102ccbc39ade9c229c65c264485315f3c" and fr["evidence_tree"]=="44d055013cb245bf670b4eeffae163d1fe4f6976" and fr["independent_runner_certified"] is True and fr["final_gate_tamper_checks_passed"] is True,"R50_final")
    api=read(out/"49237693175-run.json");need(api["id"]==49237693175 and api["head_sha"]==fr["tested_head"] and api["status"]=="completed" and api["conclusion"]=="success","R50_run")
    with zipfile.ZipFile(z) as f:
        names=f.namelist();b=f.read("receipt.json");pre=json.loads(b);ib=f.read("independent-result.json")
        need(len(names)==len(set(names))==113 and f.testzip() is None and blob(b)=="689153c71dce7a14701f78ddc143899f9331b5b9" and set(pre["files"])==set(names)-{"receipt.json"} and all(sha(f.read(n))==h for n,h in pre["files"].items()),"R50_members")
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        old=a.final_gate(pre,ib,audit,fr["steps"],scope)
        need(blob(ib)=="04e6b01a6551b36a32014e0f09cf288a9486957a" and sha(ib)==fr["independent_result_sha256"]=="644b87db0e87589f3f43e81defe80e1f5f5e04b4bcfef981c2113fddc74c541c" and old["sandbox"]==old["fresh"]==summary==fresh["fresh"] and f.read("r50-input.json")== (out/"r50-input.json").read_bytes() and f.read("r50-normal.json")==f.read("r50-optimized.json")== (out/"r50-normal.json").read_bytes(),"R50_exact")
    ident=live_identity();run=int(os.environ["GITHUB_RUN_ID"])
    need(run not in (49236489576,49237693175) and ident["runner"] not in (old["runner"],old["sandbox_runner"]) and ident["boot"] not in (old["boot"],old["sandbox_boot"]),"fresh_identity")
    s=x["qualified_report"]["checkpoint"];target=r["frozen_target_forecasts"];sc=[v for v in r["scenarios"] if (v["profile"],v["mode"])==("COMPACT_TRIAL","normal")]
    need(s["head"]==a.JOIN and a.dig(s)==r["checkpoint_digest"]=="eeffc2ec5ae626a6f63dec94f0fc30f4d448a76b0475e1c8544ceaa5c0fef199" and len(target)==16 and a.dig(target)=="24ef2f049c10689d026ff7732b4ed3e8099447dd5922434ef56e7d9cee1187fa" and len(sc)==12 and a.dig(r["scenarios"])=="f6247f2816d71b9aa7a7e993ecc9ac7d4b8a02250c8049da0873d90f8bee872f" and r["proposed_protocol"]==a.PROTOCOL,"plan")
    oldplan=read(out/"r48-frozen-plan.json");need(oldplan["protocol"]==a.PROTOCOL,"existing_executor")
    p=dict(schema="r51-frozen-plan-v1",cycle=8,root=ROOT,memory_head=s["head"],checkpoint_digest=a.dig(s),all_forecasts_digest=a.FORECAST,target=target,scenarios=sc,protocol=a.PROTOCOL,parent_final_receipt_blobs=CERTS,parent_independent_result_sha256=sha(ib),parent_report_sha256=a.REPORT_SHA,identity=ident,run_id=run,inner_adapter_plan_digest=a.dig(oldplan),prior_archive_count=27,**a.FLAGS)
    put(out/"r51-frozen-plan.json",p)
def frozen(out):
    p=read(out/"r51-frozen-plan.json");a=a50()
    need(p["cycle"]==8 and p["root"]==ROOT and p["memory_head"]==a.JOIN and p["protocol"]==a.PROTOCOL and p["parent_final_receipt_blobs"]==CERTS and a.dig(p["target"])=="24ef2f049c10689d026ff7732b4ed3e8099447dd5922434ef56e7d9cee1187fa" and len(p["scenarios"])==12 and p["inner_adapter_plan_digest"]==a.dig(read(out/"r48-frozen-plan.json")),"frozen")
    return p
def pre(out):
    p=frozen(out);a=a50()
    return dict(status="R51_FORECASTS_FROZEN_BEFORE_WORKERS",plan_digest=a.dig(p),plan_file_sha256=sha((out/"r51-frozen-plan.json").read_bytes()),identity=p["identity"],run_id=p["run_id"],prior_cycle8_outcomes=0,**a.FLAGS)
def prepare(root,out):
    p=frozen(out);need(p["identity"]==live_identity() and p["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and not any(out.glob("pair*/normal/r51-context-worker.json")),"before_workers")
    q48().prepare(root,out);put(out/"r51-preexecution-receipt.json",pre(out))
def worker(root,out,mode,arm):
    d=out.parent;p=frozen(d);a=a50();receipt=read(d/"r51-preexecution-receipt.json")
    need(receipt==pre(d) and p["identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and mode=="normal" and arm in ("baseline","candidate"),"worker_pre")
    q48().worker(root,out,mode,arm);b=(out/"r48-context-worker.json").read_bytes();r=json.loads(b)
    need(r["status"]=="PASS" and r["profile"]=="COMPACT_TRIAL" and r["mode"]==mode and r["arm"]==arm,"inner_worker")
    put(out/"r51-context-worker.json",dict(status="PASS",pair=d.name,arm=arm,mode=mode,plan_digest=a.dig(p),preexecution_receipt_sha256=sha((d/"r51-preexecution-receipt.json").read_bytes()),inner_receipt_sha256=sha(b),actual_allocation=r["actual_allocation"],**a.FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    q=q48().q47().q46().q45().q44().q42().r40().r37r2();m=q.monitor(root)
    need(os.geteuid()==0 and mode=="normal" and arm in ("baseline","candidate"),"meter_scope")
    argv=[py,"-I","-B",str(HERE),"worker",str(root),str(out),mode,arm];old=q.install_fast(m)
    try:
        start=time.process_time_ns();v=m.observation(uid,gid,argv,str(root),home,q.LIMITS);monitor=(time.process_time_ns()-start+999)//1000
    finally:q.restore_fast(m,old)
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY" and 0<monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000 and v["elapsed_ns"]<=240000000000,"resource")
def store(out,name,value,write):
    if write:put(out/name,value)
    else:need(read(out/name)==value,"restore:"+name)
def derive(out,write):
    p=frozen(out);a=a50();q=q48();c=core();need(read(out/"r51-preexecution-receipt.json")==pre(out),"pre")
    q.derive(out,False);v,_=q.q47().q46().audit_inner(out)
    need(v["boot"]==p["identity"]["boot"] and v["runner"]==p["identity"]["runner"] and v["raw_workers"]==4 and v["semantic_members"]==424,"native_scope")
    x=read(out/"r50-input.json");s=x["qualified_report"]["checkpoint"];packet=read(out/"r49-input.json")["packet"]
    report=read(out/"r50-normal.json");need(p["target"]==report["frozen_target_forecasts"] and p["scenarios"]==[z for z in report["scenarios"] if (z["profile"],z["mode"])==("COMPACT_TRIAL","normal")] and sha((out/"r50-normal.json").read_bytes())==a.REPORT_SHA and sha((out/"r50-input.json").read_bytes())==a.INPUT_SHA,"plan_exact")
    need(a.dig(s)==p["checkpoint_digest"] and v["observation_sha256"] not in {b["summary"]["inner_observation_sha256"] for b in s["branches"]},"parent_scope")
    receipts={}
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d=out/("pair"+str(i)+"-"+arm);f=d/"normal/r51-context-worker.json";r=read(f);inner=d/"normal/r48-context-worker.json"
            need((d/"r51-frozen-plan.json").read_bytes()==(out/"r51-frozen-plan.json").read_bytes() and (d/"r51-preexecution-receipt.json").read_bytes()==(out/"r51-preexecution-receipt.json").read_bytes(),"worker_copies")
            cfg=a.CFG if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(r==dict(status="PASS",pair=d.name,arm=arm,mode="normal",plan_digest=a.dig(p),preexecution_receipt_sha256=sha((out/"r51-preexecution-receipt.json").read_bytes()),inner_receipt_sha256=sha(inner.read_bytes()),actual_allocation=cfg,**a.FLAGS),"worker_binding")
            receipts[f.relative_to(out).as_posix()]=sha(f.read_bytes())
    obs=dict(status="R51_RAW_EPISTEMIC_OBSERVATION",memory_head=s["head"],plan_digest=a.dig(p),preexecution_receipt_sha256=sha((out/"r51-preexecution-receipt.json").read_bytes()),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=sha((out/"r44-inner-audit.json").read_bytes()),adapter_observation_sha256=sha((out/"r48-observation.json").read_bytes()),worker_receipts=receipts,pairs=v["pairs"],semantic_members=424,identity=p["identity"],run_id=p["run_id"],**a.FLAGS)
    store(out,"r51-observation.json",obs,write)
    row=dict(source="R51_EPISTEMIC_SCOPED_TRIAL",boot=v["boot"],runner=v["runner"],run_id=p["run_id"],profile="COMPACT_TRIAL",mode="normal",allocation=a.CFG,cycle=8,eligible_from=9,plan_digest=a.dig(p),evidence_sha256=sha((out/"r51-observation.json").read_bytes()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=v["pairs"])
    _,m,_,o=q.components();fs=x["qualified_report"]["comparison"]["cycle8_forecasts"]
    result=c.update(p,row,s,fs,packet,c49(),m,o,a)
    need(result[3]["observed_count"]==v["pass_count"],"observed_count")
    for k,bad in (("same_cycle",dict(row,eligible_from=8)),("wrong_plan",dict(row,plan_digest="0"*64)),("duplicate_boot",dict(row,boot=s["records"][0]["row"]["boot"])),("duplicate_evidence",dict(row,evidence_sha256=s["records"][0]["row"]["evidence_sha256"]))):
        try:c.update(p,bad,s,fs,packet,c49(),m,o,a)
        except ValueError:pass
        else:need(False,k)
    for name,value in zip(("r51-event.json","r51-checkpoint-next.json","r51-next-plan.json","r51-result.json"),result,strict=True):store(out,name,value,write)
    return result
def finish(root,out):
    p=frozen(out);need(p["identity"]==live_identity() and p["run_id"]==int(os.environ["GITHUB_RUN_ID"]),"live_identity")
    q48().finish(root,out);derive(out,True)
def restore(out):
    q48().restore(out);e,n,f,r=derive(out,False)
    put(out/"r51-restore.json",dict(status="R51_SEPARATE_PROCESS_RESTORE_PASS",next_head=n["head"],event_digest=core().dig(e),next_plan_digest=core().dig(f),cycle=9,raw_clusters_added=1,cycle9_executed=False,**core().FLAGS))
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","MEASURE","FEEDBACK","RESTORE")
def preupload(out):
    steps={k:os.environ[k] for k in STEPS}
    r=read(out/"r51-result.json") if (out/"r51-result.json").is_file() else {}
    ok=all(v=="success" for v in steps.values()) and r.get("status")=="R51_CYCLE8_CONDITIONAL_LEARNING" and r.get("raw_clusters_added")==1 and r.get("unique_runner_clusters")==18 and r.get("model_posteriors_checked")==12 and r.get("forecasts_checked")==64 and os.environ["OBSERVED_MAIN"]==MAIN
    put(out/"receipt.json",dict(status="R51_PREUPLOAD_PASS" if ok else "R51_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**core().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,r,a,steps,scope):
    need(pre["status"]=="R51_PREUPLOAD_PASS" and all(pre["steps"][k]=="success" for k in STEPS) and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success"),"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"final_zip")
    need(pre["files"]["r51-result.json"]==sha(r),"result_binding")
    v=json.loads(r);need(v["status"]=="R51_CYCLE8_CONDITIONAL_LEARNING" and v["raw_clusters_added"]==1 and v["inner_adapter_clusters_added"]==0 and v["unique_runner_clusters"]==18 and v["model_posteriors_checked"]==12 and v["forecasts_checked"]==64 and v["cycle9_executed"] is False and v["global_action"]=="NO_CHANGE" and all(v[k]==val for k,val in core().FLAGS.items()),"final_result")
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        r=(d/"r51-result.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,r,a,steps,scope)
        for name,digest in pre["files"].items():need(sha((d/name).read_bytes())==digest,"persisted:"+name)
        for rr,aa in ((r+b" ",a),(r,dict(a,git_subtree="0"*40)),(r,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,rr,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper_accepted")
        h=sha(r);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R51_EPISTEMIC_SANDBOX_PASS" if ok else "R51_EPISTEMIC_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**core().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="meter":meter(Path(a[0]),Path(a[1]),a[2],a[3],int(a[4]),int(a[5]),a[6],a[7])
    elif op=="worker":worker(Path(a[0]),Path(a[1]),a[2],a[3])
    elif op in ("bind","prepare","finish","restore","preupload","final"):globals()[op](*(Path(v).resolve() for v in a))
    else:raise ValueError("command")
