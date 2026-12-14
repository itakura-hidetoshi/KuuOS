"""R45 R2: receipt-kind repair, archived R44 audit, certified sibling join, actual cycle 5.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
R44 is a pinned diagnostic executor only, never a second learning row.
"""
import hashlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
DIR="research/minimal_core/evidence/integration/"
PINS=(
 ("central-core-native-r66-r17-r44-sequential-memory-49189203166-1","86264151c4556d5c26791424dc944657058e881e","495b8c0a66068c097207f5c4a16c2f68f8a30aa9","ee9d69c790db528c27f74cad2028f0c60ac8db81","50d2043bb453b4186975f17b6b82db3c489a6ab77f948876d9fd907d96ba97db",1826338,546,49189203166,16707533410,"85b8515b76545cf1a6920157152af37fc82accb3","R44_SEQUENTIAL_MEMORY_SANDBOX_PASS"),
 ("central-core-native-r66-r17-r44-sequential-memory-independent-49190619479-1","3eec9b47dfec8ec1ab8100c5967d1825c7e34231","dc1a0f337efe63ce7f6f1482129c68be7d3d6d5d","61169fc9f3f21389d1db78424cd7b2ac347df059","2e1e5f7b5f2526785ed7395040351994a8eec1f9292221ed2861eb98bd6c2fe8",1837253,551,49190619479,16707852963,"73bf97f5623069ff01678b8a9d76e904c4d51b16","R44_SEQUENTIAL_MEMORY_INDEPENDENT_PASS"))
def need(ok,label):
    if not ok:raise ValueError("R45:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def q44():return load("research/minimal_core/integration/r66_r17_r44_sequential_memory_execution.py","6112ab05081d556b0383762449158ebcb1675c77","r45_r44")
def old_oracle():return load("research/minimal_core/integration/r66_r17_r44_sequential_memory_independent.py","611723cc4143340ec0eb3736826c202ac9ab2cda","r45_old_oracle")
def components():
    u=load("runtime/kuuos_native_active_self_organization_causal_memory_v0_6.py",None,"r45_core")
    return (u,*q44().components())
PREUPLOAD={
49189203166:("47c3f705ce86e5b09275d8ff1babb1a786d9724c","R44_PREUPLOAD_PASS"),
49190619479:("67c4478fea9c90128895e11d4a55ad3bc7010b6b","R44_INDEPENDENT_PREUPLOAD_PASS")}
def check_preupload(rb,run,head,runner):
    rc=json.loads(rb);pin,status=PREUPLOAD[run]
    need(blob(rb)==pin and rc["status"]==status and rc["run_id"]==str(run) and rc["tested_head"]==head and rc["runner"]==runner and rc["observed_main"]=="d6ce707c07ccf580c707a6ee61e4d4de82386a1d" and rc["steps"]==dict(BIND="success",FEEDBACK="success",MEASURE="success",REPLAY="success",RESTORE="success") and rc["new_worker_trials"]==4 and rc["independent_runner_certified"] is False,"preupload_kind")
    return rc
def reobserve_failure(path,out):
    folder="central-core-native-r66-r17-r45-causal-memory-49192848684-1"
    commit="108e4e05d756de75c67e67fa13f91bbb2e573848";tree="02bc78b6c6ba3b41e2865c92a6b5032cec5efe21"
    h="d3c8e7a91abf47cfe07006024b1a24c58512d37bfd2d90eebc13685edaa8921a"
    fp=REPO/(DIR+folder+"-final-audit/receipt.json");fr=read(fp)
    need(blob(fp.read_bytes())=="91758841e3df9e0a9132e29e584b5e8aec609957" and fr["status"]=="R45_CAUSAL_CYCLE5_SANDBOX_FAILURE" and fr["artifact_id"]=="16709270956" and fr["artifact_digest"]==h and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success"),"r1_failure_final_receipt")
    api=read(out/"49192848684-run.json")
    need(api["id"]==49192848684 and api["head_sha"]=="6ec7327d895ddb6ac787d8d471bfb65b36be3c75" and api["status"]=="completed" and api["conclusion"]=="failure","r1_failure_api")
    need(path.stat().st_size==62075 and sha(path.read_bytes())==h,"r1_failure_archive")
    q44().q42().r40().r39().r37().final(REPO,path,commit,DIR+folder,tree,h,out/"49192848684-zip-audit.json")
    with zipfile.ZipFile(path) as z:
        names=z.namelist();rb=z.read("receipt.json");rc=json.loads(rb)
        need(len(names)==len(set(names))==39 and z.testzip() is None and blob(rb)=="040aa9c56bd8c4410fb76011ceb5d8bbcbcbcac6" and set(rc["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==s for n,s in rc["files"].items()),"r1_failure_bytes")
        need(rc["status"]=="R45_PREUPLOAD_FAILURE" and rc["steps"]==dict(BIND="failure",FEEDBACK="skipped",MEASURE="skipped",REPLAY="skipped",RESTORE="skipped") and rc["new_worker_trials"] is None and "r45-input.json" not in names,"r1_failure_scope")
        old=z.read("r66_r17_r45_causal_memory_continuation.py")
        need(blob(old)=="fd9ef0f461aba8676c8d7cd93b097465bce3c70a" and b'rc["status"]=="R44_PREUPLOAD_PASS"' in old,"r1_fault_source")
    put(out/"r45-r1-failure-reobservation.json",dict(status="R45_R1_FAILURE_REAUDITED",run_id=49192848684,artifact_id=16709270956,archive_sha256=h,source_blob=blob(old),raw_worker_observations=0,training_rows_added=0,obstruction="R45:preupload"))
def bind(*args):
    *prior,z1,z2,failed,out=args;need(len(prior)==9,"prior_count")
    reobserve_failure(failed,out)
    q=q44();q.bind(*prior,out);u,k,r43,c,r42,m=components();x=read(out/"r44-input.json");packet,base=x["packet"],x["base"]
    oracle=old_oracle();o=oracle.oracle();entries=[];summaries=[]
    for idx,(path,pin) in enumerate(zip((z1,z2),PINS,strict=True)):
        folder,commit,tree,rb,h,size,count,run,artifact,head,status=pin
        fp=REPO/(DIR+folder+"-final-audit/receipt.json");fr=read(fp)
        need(path.stat().st_size==size and sha(path.read_bytes())==h and blob(fp.read_bytes())==rb,"archive_pin")
        need(fr["status"]==status and fr["run_id"]==str(run) and fr["artifact_id"]==str(artifact) and fr["tested_head"]==head and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["artifact_digest"]==h and fr["independent_runner_certified"] is (idx==1) and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success"),"final_receipt")
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]=="success","run_api")
        q.q42().r40().r39().r37().final(REPO,path,commit,DIR+folder,tree,h,out/(str(run)+"-zip-audit.json"))
        with zipfile.ZipFile(path) as z:
            names=z.namelist();rc=json.loads(z.read("receipt.json"));e=json.loads(z.read("r44-event.json"));old=json.loads(z.read("r44-input.json"))
            need(len(names)==len(set(names))==count and z.testzip() is None and set(rc["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==s for n,s in rc["files"].items()),"archive_members")
            rb0=z.read("receipt.json")
            check_preupload(rb0,run,head,fr["runner"])
            # Exact historical counterexample: R1's single status accepted only the Sandbox.
            need((rc["status"]=="R44_PREUPLOAD_PASS") is (idx==0),"r1_status_predicate_reproduced")
            bad=dict(rc,status=PREUPLOAD[49190619479 if idx==0 else 49189203166][1])
            try:check_preupload(json.dumps(bad,sort_keys=True).encode(),run,head,fr["runner"])
            except ValueError:pass
            else:need(False,"swapped_kind_accepted")
            need(old["packet"]==packet and old["base"]==base,"same_reconstructed_base")
            summary=oracle.evaluate(o,z.read,names)
            need(summary["run_id"]==run and summary["runner"]==fr["runner"] and summary["raw_workers"]==4 and summary["semantic_members"]==424 and summary["event_digest"]==u.digest(e),"old_oracle")
            if idx==1:
                ir=json.loads(z.read("independent-result.json"))
                need(blob(z.read("independent-result.json"))=="9ec06f3cad39f0fa34807a2ebeee630ee8232153" and ir["sandbox"]==summaries[0] and ir["fresh"]==summary and ir["local_performance_margin_reproduced"] is False,"old_independent_contrast")
            cert=dict(run_id=run,event_digest=summary["event_digest"],branch_head=summary["next_head"],receipt_blob=rb,zip_sha256=h,status=status,raw_oracle_reaudited=True)
            entries.append(dict(event=e,certificate=cert));summaries.append(summary)
    need([s["pass_count"] for s in summaries]==[2,1] and summaries[0]["initial_plan_digest"]==summaries[1]["initial_plan_digest"],"negative_evidence_retained")
    need(x["current_identity"]["boot"] not in {s["boot"] for s in summaries} and x["current_identity"]["runner"] not in {s["runner"] for s in summaries},"new_runner")
    state=u.restore(packet,base,entries,[],k,r43,c,r42,m)
    need(state==u.restore(packet,base,list(reversed(entries)),[],k,r43,c,r42,m),"order_independence")
    plan=u.project(packet,base,state,c,r42,m)
    need([v["observations"] for v in plan["views"]]==[9,8],"admission_views")
    put(out/"r45-r2-repair.json",dict(status="EXACT_PREUPLOAD_KIND_REPAIR_PASS",sandbox_status=PREUPLOAD[49189203166][1],independent_status=PREUPLOAD[49190619479][1],r1_predicate_reproduced=True,swapped_kind_refused=True,failed_archive_reaudited=True,failed_archive_training_rows_added=0))
    put(out/"r45-input.json",dict(packet=packet,base=base,entries=entries,current_identity=x["current_identity"],run_id=x["run_id"],historical_summaries=summaries))
    put(out/"r45-joined.json",state);put(out/"r45-joined-plan.json",plan)
def frozen(out):
    u,k,r43,c,r42,m=components();x=read(out/"r45-input.json")
    s=u.restore(x["packet"],x["base"],x["entries"],[],k,r43,c,r42,m)
    p=u.project(x["packet"],x["base"],s,c,r42,m)
    return u,x,s,p
def prepare(root,out):
    u,x,s,p=frozen(out)
    need(s==read(out/"r45-joined.json") and p==read(out/"r45-joined-plan.json"),"join_restore")
    need(p["diagnostic_dispatch_supported"] is True,"HOLD_UNSUPPORTED_EXECUTOR")
    q44().prepare(root,out)
    need(u.key(p["selected"])==u.key(read(out/"r44-plan.json")["selected"]),"exact_inner_scope")
    put(out/"r45-checkpoint-start.json",s);put(out/"r45-plan.json",p)
def worker(root,out,mode,arm):
    u,x,s,p=frozen(out.parent)
    need(s==read(out.parent/"r45-checkpoint-start.json") and p==read(out.parent/"r45-plan.json") and p["diagnostic_dispatch_supported"] is True and p["selected"]["mode"]==mode and u.key(p["selected"])==u.key(read(out.parent/"r44-plan.json")["selected"]),"outer_dispatch")
    q44().worker(root,out,mode,arm)
    rb=(out/"r44-context-worker.json").read_bytes();r=json.loads(rb)
    need(r["status"]=="PASS" and r["mode"]==mode and r["arm"]==arm and r["profile"]==p["selected"]["profile"],"inner_worker")
    put(out/"r45-context-worker.json",dict(status="PASS",mode=mode,arm=arm,profile=r["profile"],memory_head=s["head"],plan_digest=u.digest(p),inner_receipt_sha256=sha(rb),actual_allocation=r["actual_allocation"],**u.FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    q=q44().q42().r40().r37r2();m=q.monitor(root)
    need(os.geteuid()==0 and mode in ("normal","optimized") and arm in ("baseline","candidate"),"meter_scope")
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode,arm]
    old=q.install_fast(m)
    try:
        start=time.process_time_ns()
        v=m.observation(uid,gid,argv,str(root),home,q.LIMITS)
        monitor=(time.process_time_ns()-start+999)//1000
    finally:q.restore_fast(m,old)
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY" and 0<monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000 and v["elapsed_ns"]<=240000000000,"resource")
def audit_inner(out):
    u,x,s,p=frozen(out);q=q44()
    need(s==read(out/"r45-checkpoint-start.json") and p==read(out/"r45-plan.json"),"frozen")
    v,_=q.audit_inner(out)
    need(v["boot"]==x["current_identity"]["boot"] and v["runner"]==x["current_identity"]["runner"] and u.key(v["initial"])==u.key(p["selected"]),"raw_scope")
    receipts={};mode=p["selected"]["mode"];cfg=p["selected"]["allocation"]
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d=out/("pair"+str(i)+"-"+arm)/mode;f=d/"r45-context-worker.json";b=f.read_bytes()
            expected=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(json.loads(b)==dict(status="PASS",mode=mode,arm=arm,profile=p["selected"]["profile"],memory_head=s["head"],plan_digest=u.digest(p),inner_receipt_sha256=sha((d/"r44-context-worker.json").read_bytes()),actual_allocation=expected,**u.FLAGS),"outer_worker_binding")
            receipts[f.relative_to(out).as_posix()]=sha(b)
    return v,receipts
def derive(out,write):
    u,k,r43,c,r42,m=components();_,x,s,p=frozen(out);v,receipts=audit_inner(out)
    obs=dict(status="RAW_SCOPED_OBSERVATION",memory_head=s["head"],plan_digest=u.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=sha((out/"r44-inner-audit.json").read_bytes()),worker_receipts=receipts,pairs=v["pairs"],semantic_members=v["semantic_members"],boot=v["boot"],runner=v["runner"],run_id=x["run_id"],**u.FLAGS)
    f=out/"r45-observation.json"
    if write:put(f,obs)
    else:need(read(f)==obs,"observation_rederive")
    row=dict(source="R45_CAUSAL_SCOPED_PARENT_TRIAL",boot=v["boot"],runner=v["runner"],run_id=x["run_id"],profile=p["selected"]["profile"],mode=p["selected"]["mode"],allocation=p["selected"]["allocation"],cycle=s["cycle"],eligible_from=s["cycle"]+1,plan_digest=u.digest(p),evidence_sha256=sha(f.read_bytes()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=v["pairs"])
    event=dict(row=row,parent_head=s["head"],frozen_plan_digest=u.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=sha((out/"r44-inner-audit.json").read_bytes()),admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    packet,base,entries=x["packet"],x["base"],x["entries"]
    nxt=u.restore(packet,base,entries,[event],k,r43,c,r42,m,s);future=u.project(packet,base,nxt,c,r42,m)
    need(nxt["cycle"]==6 and nxt["unique_runner_clusters"]==10 and [w["observations"] for w in future["views"]]==[10,8] and future["views"][1]==p["views"][1],"future_boundary")
    changed=[];retained=0
    for a,b in zip(p["views"][0]["contexts"],future["views"][0]["contexts"],strict=True):
        if (a["profile"],a["mode"])==(row["profile"],row["mode"]):
            need(b["runner_pass_counts"]==a["runner_pass_counts"]+[v["pass_count"]],"append_once")
            changed.append(dict(rho=a["rho"],belief_before=a["belief"],belief_after=b["belief"],scores_before=a["scores"],scores_after=b["scores"],numerical_effect=(a["belief"]!=b["belief"] or a["scores"]!=b["scores"])))
        else:need(a==b,"unobserved_context");retained+=1
    need(len(changed)==3 and retained==9,"context_coverage")
    bad_cert=u.snapshot(entries);bad_cert[0]["certificate"]["receipt_blob"]="0"*40
    bad_event=u.snapshot(event);bad_event["final_ci_certified"]=True
    bad_parent=u.snapshot(event);bad_parent["parent_head"]="0"*64
    bad_time=u.snapshot(event);bad_time["row"]["eligible_from"]=s["cycle"]
    refusals={}
    tests=(("false_certificate",lambda:u.restore(packet,base,bad_cert,[],k,r43,c,r42,m)),("duplicate_sibling",lambda:u.restore(packet,base,[entries[0],entries[0]],[],k,r43,c,r42,m)),("false_final",lambda:u.restore(packet,base,entries,[bad_event],k,r43,c,r42,m)),("wrong_parent",lambda:u.restore(packet,base,entries,[bad_parent],k,r43,c,r42,m)),("same_cycle",lambda:u.restore(packet,base,entries,[bad_time],k,r43,c,r42,m)),("duplicate_event",lambda:u.restore(packet,base,entries,[event,event],k,r43,c,r42,m)),("drop_history",lambda:u.restore(packet,base,entries,[],k,r43,c,r42,m,nxt)))
    for label,fn in tests:
        try:fn()
        except ValueError:refusals[label]=True
        else:need(False,label)
    result=dict(status="R45_CAUSAL_CYCLE5_COMPLETE",initial_memory_head=s["head"],new_memory_head=nxt["head"],event_digest=u.digest(event),actual_worker_trials=4,semantic_members=424,unique_runner_clusters=10,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",cycle5_executed=True,cycle6_plan_generated=True,cycle6_executed=False,raw_inner_observation_used_once=True,changed_contexts=changed,retained_contexts=retained,numerical_learning_effect=any(y["numerical_effect"] for y in changed),historical_refutation_retained=True,old_policy=p["selected"],future_policy=future["selected"],future_dispatch_supported=future["diagnostic_dispatch_supported"],refusals=refusals,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**u.FLAGS)
    for name,value in (("r45-event.json",event),("r45-checkpoint-next.json",nxt),("r45-next-plan.json",future),("r45-result.json",result)):
        if write:put(out/name,value)
        else:need(read(out/name)==value,"replay:"+name)
    return result,nxt,future
def finish(root,out):
    x=read(out/"r45-input.json")
    need(x["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and x["current_identity"]["runner"]==os.environ["RUNNER_NAME"] and x["current_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"live_identity")
    q44().finish(root,out);derive(out,True)
def restore(out):
    u,*_=components();r,n,p=derive(out,False)
    put(out/"r45-restore.json",dict(status="R45_SEPARATE_PROCESS_RESTORE_PASS",initial_head=r["initial_memory_head"],next_head=n["head"],cycle=n["cycle"],checkpoint_digest=u.digest(n),future_plan_digest=u.digest(p),raw_observation_reaudited=True,unique_runner_clusters=10,cycle6_executed=False,global_action="NO_CHANGE",**u.FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="bind":bind(*(Path(x).resolve() for x in a))
    elif op=="prepare":prepare(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in a))
    elif op=="restore":restore(Path(a[0]).resolve())
    else:raise ValueError("command")
