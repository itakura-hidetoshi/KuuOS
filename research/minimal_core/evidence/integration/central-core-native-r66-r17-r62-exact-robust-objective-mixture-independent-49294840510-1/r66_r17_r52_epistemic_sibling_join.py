"""R52 binds both immutable R51 final receipts and rederives their raw evidence.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
MAIN="699921d822f298cb7c7b6a7925963d4df2da4d04"
D1=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r51-epistemic-native-execution-r2-49240469111-1"
D2=REPO/"research/minimal_core/evidence/integration/central-core-native-r66-r17-r51-epistemic-native-execution-independent-49242635309-1"
Z1="37a88f82036e225ad5bae5fb91cbc9e4bc14bce3b532967aa384aba97b7cb27a"
Z2="f111bebc6ee818ba628c6f385336086f9f1a907a2ff02ba6f17c94f0a5ed0ce8"
STEPS=("BIND","R50REPLAY","R50RESTORE","HISTORY","REPLAY","RESTORE")
def need(ok,label):
    if not ok:raise ValueError("R52:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path
    if pin is not None:need(blob(p.read_bytes())==pin,"source:"+path)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[s.name]=m;s.loader.exec_module(m);return m
def oracle():return load("research/minimal_core/integration/r66_r17_r51_epistemic_native_execution_independent.py","00aac897a20ce41fe7212d5f133bb2d3eca8aa44","r52_a51")
def candidate():return load("runtime/kuuos_native_active_self_organization_epistemic_sibling_join_v0_13.py",None,"r52_core")
def model():return load("runtime/kuuos_native_active_self_organization_predictive_memory_v0_8.py","9f9b4939a0e6ea0f86be98770ee2d9d7406a2904","r52_model")
def bind(*args):
    *paths,z1,z2,out=args;need(len(paths)==9,"parent_paths")
    a=oracle();a48,a49,a50=a.oracles();data=a48.parent_data(paths,out);q=load("research/minimal_core/integration/r66_r17_r51_epistemic_native_execution.py","736481562cd675e6828f98fb5078a9439d4f2bac","r52_q51")
    p1=a48.archive(z1,2420480,737,Z1,"852c8746685eeff54af01c9c0713a3d16fcb3bb3");p2=a48.archive(z2,2434896,742,Z2,"e9f1f5b86ca031922cc0e3bf0a8fea53cf493a25")
    certs=[];branches=[];events=[]
    pins=((D1,49240469111,"99fde35cdb1277a0647f08abf52608991ee175e6","16728419386","a06f2e82a4d32715b5fa5543f10023a2e6af31a7","6c46d7f23169d111d330f5aab5db1cd918a71a1d",Z1,"568e58f94830242aa796451a3e567398ce78f077","e95f315476d7ebdbffdb6a9a78dd395593805548","R51_EPISTEMIC_SANDBOX_PASS"),(D2,49242635309,"e4e1c69b20d7e318fa3fa761dc599e0ad2b924b8","16731100313","0175af74c34240b3c8cc501122c64cd142246a1a","a931cef5bbee52d8e25971e325c3b155501af53c",Z2,"548b8db303a825b6b0f85c4b7496f09d64a0943c","9b0cafa78162eb169f62812ef8712636a1d0b157","R51_EPISTEMIC_NATIVE_INDEPENDENT_PASS"))
    for i,(z,pre,pin) in enumerate(zip((z1,z2),(p1,p2),pins,strict=True)):
        d,run,head,artifact,commit,tree,h,rb,ab,st=pin;fp=d.with_name(d.name+"-final-audit")/"receipt.json";ap=fp.with_name("final-zip-audit.json")
        fr=read(fp);aa=read(ap)
        need(blob(fp.read_bytes())==rb and blob(ap.read_bytes())==ab and sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and aa==read(out/(str(run)+"-zip-audit.json")),"receipt_pins")
        need(fr["status"]==st and fr["run_id"]==pre["run_id"]==str(run) and fr["tested_head"]==pre["tested_head"]==head and fr["artifact_id"]==artifact and fr["artifact_digest"]==h and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["independent_runner_certified"] is bool(i) and fr["final_gate_tamper_checks_passed"] is True,"final_receipt")
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]=="success","run_api")
        scope={k:fr[k] for k in ("run_id","attempt","tested_head","runner","observed_main","artifact_digest","evidence_commit","evidence_tree")}
        with zipfile.ZipFile(z) as f:
            summary=a.evaluate(a48,a49,a50,data,f.read,f.namelist());e=json.loads(f.read("r51-event.json"));state=json.loads(f.read("r51-checkpoint-next.json"))
            if i==0:
                q.final_gate(pre,f.read("r51-result.json"),aa,fr["steps"],scope);need(summary["result_sha256"]==fr["result_sha256"],"sandbox_result")
            else:
                ib=f.read("r51-independent-result.json");r=a.final_gate(pre,ib,aa,fr["steps"],scope)
                need(blob(ib)=="743b127e70df4ad9b10f3ff5853d98fd23b295b0" and sha(ib)==fr["independent_result_sha256"]=="e26c326616879c867a25b48a2d5c7b97221fce2d9f28f2687a0d83752c98350e" and r["sandbox"]==branches[0]["summary"] and r["fresh"]==summary,"independent_result")
            need(f.read("r50-input.json")== (out/"r50-input.json").read_bytes() and f.read("r50-normal.json")== (out/"r50-normal.json").read_bytes() and a.dig(e)==summary["event_digest"] and state["head"]==summary["next_head"] and summary["run_id"]==run and summary["runner"]==fr["runner"],"raw_bind")
            cert=dict(run_id=run,event_digest=summary["event_digest"],branch_head=summary["next_head"],final_receipt_blob=rb,final_ci_certified=True,raw_oracle_reaudited=True)
            branches.append(dict(event=e,certificate=cert,summary=summary));events.append(e);certs.append(rb)
    need(branches[0]["summary"]["boot"]!=branches[1]["summary"]["boot"] and branches[0]["summary"]["runner"]!=branches[1]["summary"]["runner"] and branches[0]["summary"]["inner_observation_sha256"]!=branches[1]["summary"]["inner_observation_sha256"],"distinct_observations")
    r50=read(out/"r50-input.json")["qualified_report"];packet=read(out/"r49-input.json")["packet"]
    need(packet==data[5] and a49.reconstruct(read(out/"r49-input.json"),data[1])==r50["checkpoint"] and read(out/"r51-r1-failure-reaudit.json")["training_rows_added"]==0,"parent")
    put(out/"r52-input.json",dict(schema="r52-sibling-input-v1",checkpoint=r50["checkpoint"],forecasts=r50["comparison"]["cycle8_forecasts"],packet=packet,branches=branches,prior_archive_count=30))
def replay(out,dst):
    x=read(out/"r52-input.json");c=candidate();a=oracle();a48,_,_=a.oracles();o=a48.oracles()[1];m=model()
    r=c.project(x,m,o)
    need(c.project(dict(x,branches=list(reversed(x["branches"]))),m,o)==r,"canonical_sibling_permutation")
    bad=json.loads(json.dumps(x));bad["branches"][0]["certificate"]["final_ci_certified"]=False
    for label,b in (("false_certificate",bad),("duplicate",dict(x,branches=[x["branches"][0]]*2)),("missing",dict(x,branches=x["branches"][:1]))):
        try:c.project(b,m,o)
        except ValueError:pass
        else:need(False,label)
    put(dst,r)
def preupload(out):
    steps={k:os.environ[k] for k in STEPS};r=read(out/"r52-normal.json") if (out/"r52-normal.json").is_file() else {};v=r.get("comparison",{})
    ok=all(t=="success" for t in steps.values()) and v.get("status")=="R52_CERTIFIED_SIBLING_CONDITIONAL_LEARNING" and v.get("unique_runner_clusters")==19 and v.get("new_native_workers")==0 and v.get("conditional_model_updates")==12 and v.get("stochastic_independence_certified") is False and os.environ["OBSERVED_MAIN"]==MAIN and (out/"r52-normal.json").read_bytes()==(out/"r52-optimized.json").read_bytes()
    put(out/"receipt.json",dict(status="R52_PREUPLOAD_PASS" if ok else "R52_PREUPLOAD_FAILURE",steps=steps,tested_head=os.environ["GITHUB_SHA"],run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],independent_runner_certified=False,**candidate().FLAGS,files={p.relative_to(out).as_posix():sha(p.read_bytes()) for p in out.rglob("*") if p.is_file()}))
def final_gate(pre,rb,a,steps,scope):
    need(pre["status"]=="R52_PREUPLOAD_PASS" and pre["steps"]==dict.fromkeys(STEPS,"success") and steps==dict(PERSIST="success",UPLOAD="success",FINALZIP="success") and pre["independent_runner_certified"] is False,"final_steps")
    need(all(pre[k]==scope[k] for k in ("run_id","attempt","tested_head","runner","observed_main")) and scope["observed_main"]==MAIN,"final_scope")
    need(a["status"]=="R37_UPLOADED_ZIP_PASS" and all(a[k] is True for k in ("crc_pass","all_git_zip_bytes_equal","reconstructed_subtree_equal")) and a["git_commit"]==scope["evidence_commit"] and a["git_subtree"]==scope["evidence_tree"] and a["zip_sha256"]==scope["artifact_digest"] and a["exact_member_count"]==len(pre["files"])+1,"zip")
    need(pre["files"]["r52-normal.json"]==pre["files"]["r52-optimized.json"]==sha(rb),"result_binding");r=json.loads(rb);v=r["comparison"]
    need(v["status"]=="R52_CERTIFIED_SIBLING_CONDITIONAL_LEARNING" and v["unique_runner_clusters"]==19 and v["new_historical_clusters"]==2 and v["new_native_workers"]==v["failed_rows_added"]==v["inner_adapter_clusters_added"]==0 and v["stochastic_independence_certified"] is False and v["conditional_model_updates"]==12 and v["cycle9_executed"] is False and v["global_action"]=="NO_CHANGE" and r["checkpoint"]["view_cluster_counts"]==dict(zip(candidate().VIEWS,(19,18,17,16),strict=True)),"result")
    for t in (v,r["checkpoint"],r["next_plan"]):need(all(t[k]==value for k,value in candidate().FLAGS.items()),"no_authority")
    return r
def final(f):
    d=Path(os.environ["DIRECTORY"]);steps={k:os.environ[k] for k in ("PERSIST","UPLOAD","FINALZIP")};pre=read(d/"receipt.json")
    scope=dict(run_id=os.environ["GITHUB_RUN_ID"],attempt=os.environ["GITHUB_RUN_ATTEMPT"],tested_head=os.environ["GITHUB_SHA"],runner=os.environ["RUNNER_NAME"],observed_main=os.environ["OBSERVED_MAIN"],artifact_digest=os.environ["DIGEST"],evidence_commit=os.environ["COMMIT"],evidence_tree=os.environ["TREE"])
    ok=False;obstruction=None;h=None
    try:
        rb=(d/"r52-normal.json").read_bytes();a=read(f/"final-zip-audit.json");final_gate(pre,rb,a,steps,scope)
        for name,v in pre["files"].items():need(sha((d/name).read_bytes())==v,"persisted:"+name)
        for b,aa in ((rb+b" ",a),(rb,dict(a,git_subtree="0"*40)),(rb,dict(a,zip_sha256="0"*64))):
            try:final_gate(pre,b,aa,steps,scope)
            except ValueError:pass
            else:need(False,"tamper")
        h=sha(rb);ok=True
    except (ValueError,KeyError,OSError,TypeError) as e:obstruction=str(e)
    put(f/"receipt.json",dict(status="R52_EPISTEMIC_SIBLING_SANDBOX_PASS" if ok else "R52_EPISTEMIC_SIBLING_SANDBOX_FAILURE",steps=steps,**scope,artifact_id=os.environ["ARTIFACT"],result_sha256=h,independent_runner_certified=False,final_gate_tamper_checks_passed=ok,obstruction=obstruction,**candidate().FLAGS,files={p.name:sha(p.read_bytes()) for p in f.rglob("*") if p.is_file()}))
if __name__=="__main__":
    op,*args=sys.argv[1:]
    if op in ("bind","replay","preupload","final"):globals()[op](*(Path(v).resolve() for v in args))
    else:raise ValueError("command")
