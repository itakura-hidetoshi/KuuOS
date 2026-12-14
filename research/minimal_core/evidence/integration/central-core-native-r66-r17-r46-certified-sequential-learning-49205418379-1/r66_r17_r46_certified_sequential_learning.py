"""R46: actual cycle 6 from final-status-aware cycle-5 sibling join.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Inner R45/R44/R42 receipts are qualification evidence, never extra training observations.
"""
import hashlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
DIR="research/minimal_core/evidence/integration/"
MAIN="d6ce707c07ccf580c707a6ee61e4d4de82386a1d"
# folder, run, artifact, tested_head, evidence_commit, evidence_tree, final_receipt_blob, archive_sha, size, count, pre_receipt_blob, pre_status, final_status, conclusion
PINS=(
 ("central-core-native-r66-r17-r45-r2-causal-memory-49194833667-1",49194833667,16710371914,"c4789371988e1275e757dbc2d0ff8c23e7e653f1","02f4d2a3938ba0ab35bea1e9ad0b8211955a66d2","1719f15f86ba41430ed9864c5ca6a1a4d8fb39c0","6e3cefeeff7dc2b64035e17e6f40238ac4624cd8","b1a1bb09a6bc8a0a9858365919d0ed4db3be02d1b2f8a440e66d941bf55b3a7f",1913232,583,"8f666658db9649072f19d8afcdda65d09d7f336a","R45_R2_PREUPLOAD_PASS","R45_R2_CAUSAL_CYCLE5_SANDBOX_PASS","success"),
 ("central-core-native-r66-r17-r45-r2-causal-memory-independent-49202625889-1",49202625889,16713766193,"5b8f9e745b93522e548d713493158ea06de0fcf4","dbdc0c813b34abb4d4d2cb752e845844ad4b20f9","87ff18fb8c81047f831270856b8555d266ce57d1","31d200d3188da3ebfc25d99324327298bc2e3a92","df24167541e67bd58352ce187f7606bdeff0747f9745a2f5b9c510ee51bdbdb6",1925878,589,"834c064b6d44f5c691a524604c8540fea88c58a3","R45_R2_INDEPENDENT_PREUPLOAD_PASS","R45_R2_CAUSAL_CYCLE5_INDEPENDENT_FAILURE","failure"),
 ("central-core-native-r66-r17-r45-r2-causal-memory-independent-r2-49204042665-1",49204042665,16713768113,"2dad628e386d825a0c3f9c8cc8dc3677d91e3f07","0d4dcd3eaeb7f64fd8cbf9532f3c5aa38066d906","9e86c1a0bf4ae1ff5b004b798de28d87d6f9b38d","918b63ffe38c03a2bafa1331d4aa894f20c11cdb","3e1d80be278d3cb38b80b5a560baf7760fe75b5272af8f53cdc0da326091e6ec",1932008,594,"5c662a1fefd3c3e29648fda4435f652e6d8ded6f","R45_R2_INDEPENDENT_PREUPLOAD_PASS","R45_R2_CAUSAL_CYCLE5_INDEPENDENT_PASS","success"))
def need(ok,label):
    if not ok:raise ValueError("R46:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def q45():return load("research/minimal_core/integration/r66_r17_r45_r2_causal_memory_continuation.py","ef8824de263cfa32f64b12a4a299af3b86a8c5ec","r46_r45")
def oracle():return load("research/minimal_core/integration/r66_r17_r45_r2_causal_memory_independent.py","f32f0a3a446080ee9c00c0eaf1a9d047a4ec115c","r46_r45_oracle")
def repair():return load("research/minimal_core/integration/r66_r17_r45_r2_independent_final_receipt_repair.py","7ee3cd112506e0346a29c583a20adcf12a78a316","r46_final_repair")
def components():
    w=load("runtime/kuuos_native_active_self_organization_causal_memory_v0_7.py",None,"r46_core")
    return (w,*q45().components())
def bind(*args):
    *prior,z5a,z5b,z5c,out=args;need(len(prior)==12,"historical_count")
    q=q45();q.bind(*prior,out)
    w,u,k,r43,c,r42,m=components();x=read(out/"r45-input.json");packet,base,e44=x["packet"],x["base"],x["entries"]
    ind=oracle();r44,o=ind.load_oracle();parents=ind.parents(r44,o,prior[9],prior[10])
    need(parents[:3]==(packet,base,e44),"historical_base")
    repair().reaudit(prior[9],prior[10],z5a,z5b,out)
    summaries=[];entries=[]
    for i,(z,pin) in enumerate(zip((z5a,z5b,z5c),PINS,strict=True)):
        folder,run,artifact,head,commit,tree,rb,h,size,count,preblob,prestatus,finalstatus,conclusion=pin
        frp=REPO/(DIR+folder+"-final-audit/receipt.json");fr=read(frp);ap=frp.with_name("final-zip-audit.json");a=read(ap)
        pre=ind.archive(z,size,count,h,preblob,prestatus)
        need(blob(frp.read_bytes())==rb and fr["status"]==finalstatus and fr["run_id"]==pre["run_id"]==str(run) and fr["tested_head"]==pre["tested_head"]==head and fr["runner"]==pre["runner"] and fr["artifact_id"]==str(artifact) and fr["artifact_digest"]==h and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["independent_runner_certified"] is (i==2) and fr["steps"]==dict(FINALZIP="success",PERSIST="success",UPLOAD="success"),"R45_final_scope")
        need(sha(ap.read_bytes())==fr["files"]["final-zip-audit.json"] and a["exact_member_count"]==count and a["zip_sha256"]==h and a["git_commit"]==commit and a["git_subtree"]==tree and a["crc_pass"] is True and a["all_git_zip_bytes_equal"] is True and a["reconstructed_subtree_equal"] is True,"R45_saved_audit")
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]==conclusion,"R45_ci_state")
        q.q44().q42().r40().r39().r37().final(REPO,z,commit,DIR+folder,tree,h,out/(str(run)+"-zip-audit.json"))
        with zipfile.ZipFile(z) as f:
            names=f.namelist();s=ind.evaluate(o,f.read,names,parents);e=json.loads(f.read("r45-event.json"))
            need(s["run_id"]==run and s["runner"]==fr["runner"] and s["raw_workers"]==4 and s["semantic_members"]==424 and s["event_digest"]==w.digest(e),"R45_independent_replay")
            if i:
                irb=f.read("independent-result.json");ir=json.loads(irb)
                need(ir["sandbox"]==summaries[0] and ir["fresh"]==s and ir["sandbox_failed_margin_retained"] is True,"R45_sibling_contrast")
                if i==2:
                    rr=repair()
                    need(blob(irb)=="b959d16ce73d2728d3c623237ebc973d4f994771" and sha(irb)==fr["independent_result_sha256"] and rr.independent_gate(pre,irb,a,fr["steps"],rr.scope_of(fr))==ir,"R45_certified_final_gate")
                else:need(blob(irb)=="ae0605943693f90ce3c4c543cde1ea8d3ebb56bb","R45_failed_gate_evidence")
            ev,bh,rb0,z0,st,ok=w.PINS[run]
            need(s["event_digest"]==ev and s["next_head"]==bh and rb==rb0 and h==z0 and ok is (conclusion=="success"),"R45_fixed_branch")
            entries.append(dict(event=e,receipt=dict(run_id=run,event_digest=ev,branch_head=bh,receipt_blob=rb,zip_sha256=h,status=st,final_ci_certified=ok,raw_oracle_reaudited=True)));summaries.append(s)
    need([s["pass_count"] for s in summaries]==[0,2,1] and len({s["initial_plan_digest"] for s in summaries})==1 and len({s["initial_checkpoint_digest"] for s in summaries})==1,"R45_contrast")
    need(x["current_identity"]["boot"] not in {s["boot"] for s in summaries} and x["current_identity"]["runner"] not in {s["runner"] for s in summaries},"fresh_runner")
    s=w.restore(packet,base,e44,entries,[],u,k,r43,c,r42,m)
    need(s==w.restore(packet,base,e44,list(reversed(entries)),[],u,k,r43,c,r42,m),"canonical_union")
    p=w.project(packet,base,s,c,r42,m)
    need([v["observations"] for v in p["views"]]==[12,11,10],"R46_views")
    put(out/"r46-input.json",dict(packet=packet,base=base,entries44=e44,entries45=entries,current_identity=x["current_identity"],run_id=x["run_id"],historical_summaries=summaries))
    put(out/"r46-joined.json",s);put(out/"r46-joined-plan.json",p)
def frozen(out):
    w,u,k,r43,c,r42,m=components();x=read(out/"r46-input.json")
    s=w.restore(x["packet"],x["base"],x["entries44"],x["entries45"],[],u,k,r43,c,r42,m)
    return w,x,s,w.project(x["packet"],x["base"],s,c,r42,m)
def prepare(root,out):
    w,x,s,p=frozen(out)
    need(s==read(out/"r46-joined.json") and p==read(out/"r46-joined-plan.json"),"join_restore")
    need(p["diagnostic_dispatch_supported"] is True,"HOLD_UNSUPPORTED_EXECUTOR")
    q45().prepare(root,out)
    need(w.key(p["selected"])==w.key(read(out/"r45-plan.json")["selected"]),"exact_inner_scope")
    put(out/"r46-checkpoint-start.json",s);put(out/"r46-plan.json",p)
def worker(root,out,mode,arm):
    w,x,s,p=frozen(out.parent)
    need(s==read(out.parent/"r46-checkpoint-start.json") and p==read(out.parent/"r46-plan.json") and p["diagnostic_dispatch_supported"] is True and p["selected"]["mode"]==mode and w.key(p["selected"])==w.key(read(out.parent/"r45-plan.json")["selected"]),"outer_dispatch")
    q45().worker(root,out,mode,arm)
    rb=(out/"r45-context-worker.json").read_bytes();r=json.loads(rb)
    need(r["status"]=="PASS" and r["mode"]==mode and r["arm"]==arm and r["profile"]==p["selected"]["profile"],"inner_worker")
    put(out/"r46-context-worker.json",dict(status="PASS",mode=mode,arm=arm,profile=r["profile"],memory_head=s["head"],plan_digest=w.digest(p),inner_receipt_sha256=sha(rb),actual_allocation=r["actual_allocation"],**w.FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    q=q45().q44().q42().r40().r37r2();m=q.monitor(root)
    need(os.geteuid()==0 and mode in ("normal","optimized") and arm in ("baseline","candidate"),"meter_scope")
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode,arm]
    old=q.install_fast(m)
    try:
        start=time.process_time_ns();v=m.observation(uid,gid,argv,str(root),home,q.LIMITS);monitor=(time.process_time_ns()-start+999)//1000
    finally:q.restore_fast(m,old)
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY" and 0<monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000 and v["elapsed_ns"]<=240000000000,"resource")
def audit_inner(out):
    w,x,s,p=frozen(out);q=q45()
    need(s==read(out/"r46-checkpoint-start.json") and p==read(out/"r46-plan.json"),"frozen")
    q.derive(out,False)
    v,_=q.audit_inner(out)
    need(v["boot"]==x["current_identity"]["boot"] and v["runner"]==x["current_identity"]["runner"] and w.key(v["initial"])==w.key(p["selected"]),"raw_scope")
    receipts={};mode=p["selected"]["mode"];cfg=p["selected"]["allocation"]
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d=out/("pair"+str(i)+"-"+arm)/mode;f=d/"r46-context-worker.json";b=f.read_bytes()
            expected=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(json.loads(b)==dict(status="PASS",mode=mode,arm=arm,profile=p["selected"]["profile"],memory_head=s["head"],plan_digest=w.digest(p),inner_receipt_sha256=sha((d/"r45-context-worker.json").read_bytes()),actual_allocation=expected,**w.FLAGS),"outer_worker_binding")
            receipts[f.relative_to(out).as_posix()]=sha(b)
    return v,receipts
def derive(out,write):
    w,u,k,r43,c,r42,m=components();_,x,s,p=frozen(out);v,receipts=audit_inner(out)
    h=sha((out/"r44-inner-audit.json").read_bytes());inner=read(out/"r45-event.json")
    need(inner["inner_observation_sha256"]==v["observation_sha256"] and inner["row"]["pairs"]==v["pairs"],"inner_observation_once")
    obs=dict(status="RAW_SCOPED_OBSERVATION",memory_head=s["head"],plan_digest=w.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=h,inner_R45_event_digest=w.digest(inner),worker_receipts=receipts,pairs=v["pairs"],semantic_members=v["semantic_members"],boot=v["boot"],runner=v["runner"],run_id=x["run_id"],**w.FLAGS)
    f=out/"r46-observation.json"
    if write:put(f,obs)
    else:need(read(f)==obs,"raw_rederive")
    r=dict(source="R46_CAUSAL_SCOPED_PARENT_TRIAL",boot=v["boot"],runner=v["runner"],run_id=x["run_id"],profile=p["selected"]["profile"],mode=p["selected"]["mode"],allocation=p["selected"]["allocation"],cycle=s["cycle"],eligible_from=s["cycle"]+1,plan_digest=w.digest(p),evidence_sha256=sha(f.read_bytes()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=v["pairs"])
    e=dict(row=r,parent_head=s["head"],frozen_plan_digest=w.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=h,admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    packet,base,e44,e45=x["packet"],x["base"],x["entries44"],x["entries45"]
    nxt=w.restore(packet,base,e44,e45,[e],u,k,r43,c,r42,m,s);future=w.project(packet,base,nxt,c,r42,m)
    need(nxt["cycle"]==7 and nxt["unique_runner_clusters"]==13 and [z["observations"] for z in future["views"]]==[13,11,10] and future["views"][1:]==p["views"][1:],"future_boundary")
    changed=[];retained=0
    for a,b in zip(p["views"][0]["contexts"],future["views"][0]["contexts"],strict=True):
        if (a["profile"],a["mode"])==(r["profile"],r["mode"]):
            need(b["runner_pass_counts"]==a["runner_pass_counts"]+[v["pass_count"]],"once_only")
            changed.append(dict(rho=a["rho"],belief_before=a["belief"],belief_after=b["belief"],scores_before=a["scores"],scores_after=b["scores"],numerical_effect=(a["belief"]!=b["belief"] or a["scores"]!=b["scores"])))
        else:need(a==b,"noninterference");retained+=1
    need(len(changed)==3 and retained==9,"context_coverage")
    bad=w.snapshot(e45);bad[1]["receipt"]["final_ci_certified"]=True
    wrong=w.snapshot(e);wrong["parent_head"]=s["prior_r45_checkpoint"]["head"]
    same=w.snapshot(e);same["row"]["eligible_from"]=s["cycle"]
    forged=w.snapshot(e);forged["final_ci_certified"]=True
    refusals={}
    tests=(("failed_receipt_promoted",lambda:w.restore(packet,base,e44,bad,[],u,k,r43,c,r42,m)),("dropped_sibling",lambda:w.restore(packet,base,e44,e45[:2],[],u,k,r43,c,r42,m)),("duplicate_sibling",lambda:w.restore(packet,base,e44,[e45[0],e45[0],e45[2]],[],u,k,r43,c,r42,m)),("wrong_parent",lambda:w.restore(packet,base,e44,e45,[wrong],u,k,r43,c,r42,m)),("same_cycle",lambda:w.restore(packet,base,e44,e45,[same],u,k,r43,c,r42,m)),("false_final",lambda:w.restore(packet,base,e44,e45,[forged],u,k,r43,c,r42,m)),("duplicate_event",lambda:w.restore(packet,base,e44,e45,[e,e],u,k,r43,c,r42,m)),("drop_history",lambda:w.restore(packet,base,e44,e45,[],u,k,r43,c,r42,m,nxt)))
    for label,fn in tests:
        try:fn()
        except ValueError:refusals[label]=True
        else:need(False,label)
    result=dict(status="R46_CAUSAL_CYCLE6_COMPLETE",initial_memory_head=s["head"],new_memory_head=nxt["head"],event_digest=w.digest(e),actual_worker_trials=4,semantic_members=424,unique_runner_clusters=13,cluster_identity="DISTINCT_BOOTS_NOT_PHYSICAL_RUNNERS",cycle5_final_receipts_bound=True,cycle6_executed=True,cycle7_plan_generated=True,cycle7_executed=False,raw_inner_observation_used_once=True,changed_contexts=changed,retained_contexts=retained,numerical_learning_effect=any(z["numerical_effect"] for z in changed),historical_refutation_retained=True,failed_final_receipt_retained_not_certified=True,old_policy=p["selected"],future_policy=future["selected"],future_dispatch_supported=future["diagnostic_dispatch_supported"],refusals=refusals,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**w.FLAGS)
    for name,value in (("r46-event.json",e),("r46-checkpoint-next.json",nxt),("r46-next-plan.json",future),("r46-result.json",result)):
        if write:put(out/name,value)
        else:need(read(out/name)==value,"replay:"+name)
    return result,nxt,future
def finish(root,out):
    x=read(out/"r46-input.json")
    need(x["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and x["current_identity"]["runner"]==os.environ["RUNNER_NAME"] and x["current_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"live_identity")
    q45().finish(root,out);derive(out,True)
def restore(out):
    w,*_=components();r,n,p=derive(out,False)
    put(out/"r46-restore.json",dict(status="R46_SEPARATE_PROCESS_RESTORE_PASS",initial_head=r["initial_memory_head"],next_head=n["head"],cycle=n["cycle"],checkpoint_digest=w.digest(n),future_plan_digest=w.digest(p),raw_observation_reaudited=True,unique_runner_clusters=13,cycle7_executed=False,global_action="NO_CHANGE",**w.FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="bind":bind(*(Path(x).resolve() for x in a))
    elif op=="prepare":prepare(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in a))
    elif op=="restore":restore(Path(a[0]).resolve())
    else:raise ValueError("command")
