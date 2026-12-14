"""R44 actual successor: certified R43 restore -> R42/R40 executor -> future memory.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Inner R42 outcome is a diagnostic receipt, not a second training observation.
"""
import hashlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
DIR="research/minimal_core/evidence/integration/"
PINS=(
 ("central-core-native-r66-r17-r43-branch-memory-49186826475-1","7519f62c83b8a1c6dc8bf3950b1b9a5389386a1b","23dc339196ffc99dd4e6791423e3844382248cb1","08e0f294972988fdb02c89140a1b482df3fde7d8","c39c912eaaecb845a34c46caedd40a6f30e59ed752d1970a518d175046aae737",49851,29,49186826475,16706885287,"9bb020c433d56a95cfe964921a065578c8b69ef2","R43_BRANCH_MEMORY_SANDBOX_PASS"),
 ("central-core-native-r66-r17-r43-branch-memory-independent-49187349489-1","5d5e294638e52066ac0bd627646f45baef28802e","657a7108caa8009ec7c869a44e0ec77bebcf2fe0","965a55fef1d0e00dfcebbe4a8b4999fcac128b85","35c33cd393e332bcc9a2bfd520edb0f800504239420a4ce24a6a691033116e01",60007,35,49187349489,16706571818,"a2412f2f37d32a33eed3092842a6238959f485d4","R43_BRANCH_MEMORY_INDEPENDENT_PASS"))
def need(ok,label):
    if not ok:raise ValueError("R44:"+label)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("x") as f:json.dump(x,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(path,pin,name):
    p=REPO/path;need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def q43():return load("research/minimal_core/integration/r66_r17_r43_branch_memory.py","6b25adccff82d7ab7d5230e756d524d6e4f93fbb","r44_r43")
def q42():return load("research/minimal_core/integration/r66_r17_r42_context_execution.py","4f7d707b9b73043e383a50d75873dff5e63a93f4","r44_r42")
def components():
    k=load("runtime/kuuos_native_active_self_organization_sequential_memory_v0_5.py",None,"r44_core")
    return (k,*q43().components())
def oracle():return load("research/minimal_core/integration/r66_r17_r42_r2_context_execution_independent.py","e2d1576646c4972a83770fb987dbde023c3262cd","r44_inner_oracle")
def key(s):return (s["action"],s["profile"],s["mode"],s["allocation"])
def bind(z1,z2,z3,z4,z5,z6,z7,z8,z9,out):
    b=q43();q=q42();k,r43,c,r42,m=components()
    b.bind(z1,z2,z3,z4,z5,z6,z7,out);b.replay(out/"r43-input.json",out/"r43-replay.json")
    replay=(out/"r43-replay.json").read_bytes();inp=read(out/"r43-input.json");certs=[]
    for idx,(path,pin) in enumerate(zip((z8,z9),PINS,strict=True)):
        folder,commit,tree,rb,h,size,count,run,artifact,head,status=pin;fp=REPO/(DIR+folder+"-final-audit/receipt.json");fr=read(fp)
        need(path.stat().st_size==size and sha(path.read_bytes())==h and blob(fp.read_bytes())==rb,"archive_pin")
        need(fr["status"]==status and fr["run_id"]==str(run) and fr["artifact_id"]==str(artifact) and fr["tested_head"]==head and fr["evidence_commit"]==commit and fr["evidence_tree"]==tree and fr["artifact_digest"]==h and fr["independent_runner_certified"] is (idx==1) and all(x=="success" for x in fr["steps"].values()),"R43_final")
        api=read(out/(str(run)+"-run.json"));need(api["id"]==run and api["head_sha"]==head and api["status"]=="completed" and api["conclusion"]=="success","run_api")
        q.r40().r39().r37().final(REPO,path,commit,DIR+folder,tree,h,out/(str(run)+"-zip-audit.json"))
        with zipfile.ZipFile(path) as z:
            names=z.namelist();rc=json.loads(z.read("receipt.json"))
            need(len(names)==len(set(names))==count and z.testzip() is None and set(rc["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==s for n,s in rc["files"].items()),"R43_bytes")
            need(rc["run_id"]==str(run) and rc["tested_head"]==head and rc["runner"]==fr["runner"] and all(v=="success" for v in rc["steps"].values()),"R43_run")
            need(z.read("normal.json")==z.read("optimized.json")==replay and z.read("r43-input.json")== (out/"r43-input.json").read_bytes(),"R43_exact_restore")
            if idx==1:
                ir=json.loads(z.read("independent-result.json"))
                need(blob(z.read("independent-result.json"))=="91f0e82f3fa18e21c7620c6d25faa8ea08901664" and ir["status"]=="R43_INDEPENDENT_BRANCH_MEMORY_PASS" and ir["union_head"]==k.UNION and ir["contexts_checked"]==24 and ir["unique_runner_clusters"]==7 and ir["runner_name_distinct"] is True,"R43_independent")
            certs.append(dict(run_id=run,artifact=artifact,receipt_blob=rb,evidence_tree=tree,zip_sha256=h,runner=fr["runner"]))
    a=read(out/"r42-input.json");identity=a["current_identity"]
    need(identity["runner"] not in {v["runner"] for v in certs} and identity["boot"]!=ir["current_boot"] and identity["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip() and identity["runner"]==os.environ["RUNNER_NAME"],"fresh_runner")
    saved=json.loads(replay);packet=inp["packet"];base=saved["checkpoint"]
    state=k.restore(packet,base,[],r43,c,r42,m);plan=k.project(packet,base,state,c,r42,m)
    need([v["contexts"] for v in plan["views"]]==[v["contexts"] for v in saved["policy"]["views"]] and key(plan["selected"])==key(saved["policy"]["selected"]) and plan["diagnostic_dispatch_supported"] is True,"R43_policy_restored")
    put(out/"r44-input.json",dict(packet=packet,base=base,current_identity=identity,run_id=int(os.environ["GITHUB_RUN_ID"]),base_certificates=certs,base_replay_sha256=sha(replay)))
def frozen(out):
    k,r43,c,r42,m=components();x=read(out/"r44-input.json")
    packet,base=x["packet"],x["base"]
    s=k.restore(packet,base,[],r43,c,r42,m);p=k.project(packet,base,s,c,r42,m)
    return k,x,s,p
def prepare(root,out):
    k,x,s,p=frozen(out)
    need(p["diagnostic_dispatch_supported"] is True and x["current_identity"]==read(out/"r42-input.json")["current_identity"],"dispatch")
    q42().prepare(root,out);inner=read(out/"r42-plan.json")
    need(key(p["selected"])==key(inner["selected"]) and p["selected"]["allocation"]==read(out/"r40-plan.json")["selected"]["allocation"],"exact_inner_scope")
    put(out/"r44-checkpoint-start.json",s);put(out/"r44-plan.json",p)
def worker(root,out,mode,arm):
    k,x,s,p=frozen(out.parent)
    need(s==read(out.parent/"r44-checkpoint-start.json") and p==read(out.parent/"r44-plan.json") and p["diagnostic_dispatch_supported"] is True and p["selected"]["mode"]==mode and key(p["selected"])==key(read(out.parent/"r42-plan.json")["selected"]),"worker_outer_policy")
    need(x["current_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"worker_boot")
    q42().worker(root,out,mode,arm)
    rb=(out/"r42-context-worker.json").read_bytes();r=json.loads(rb)
    need(r["status"]=="PASS" and r["mode"]==mode and r["arm"]==arm and r["profile"]==p["selected"]["profile"],"inner_worker")
    put(out/"r44-context-worker.json",dict(status="PASS",mode=mode,arm=arm,profile=r["profile"],memory_head=s["head"],plan_digest=k.digest(p),inner_receipt_sha256=sha(rb),actual_allocation=r["actual_allocation"],**k.FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    q=q42().r40().r37r2();m=q.monitor(root)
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
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY" and monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000 and v["elapsed_ns"]<=240000000000,"resource")
def audit_inner(out):
    k,x,s,p=frozen(out)
    need(s==read(out/"r44-checkpoint-start.json") and p==read(out/"r44-plan.json"),"initial_frozen")
    names=[f.relative_to(out).as_posix() for f in out.rglob("*") if f.is_file()]
    v=oracle().evaluate(lambda n:(out/n).read_bytes(),names)
    need(v["raw_workers"]==4 and v["semantic_members"]==424 and v["boot"]==x["current_identity"]["boot"] and v["runner"]==x["current_identity"]["runner"] and key(v["initial"])==key(p["selected"]),"raw_inner")
    receipts={};mode=p["selected"]["mode"];cfg=p["selected"]["allocation"]
    for i in (1,2):
        for arm in ("baseline","candidate"):
            d=out/("pair"+str(i)+"-"+arm)/mode
            rb=(d/"r44-context-worker.json").read_bytes();r=json.loads(rb)
            expected=cfg if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)
            need(r["status"]=="PASS" and r["mode"]==mode and r["arm"]==arm and r["profile"]==p["selected"]["profile"] and r["memory_head"]==s["head"] and r["plan_digest"]==k.digest(p) and r["inner_receipt_sha256"]==sha((d/"r42-context-worker.json").read_bytes()) and r["actual_allocation"]==expected,"outer_receipt")
            receipts[(d/"r44-context-worker.json").relative_to(out).as_posix()]=sha(rb)
    return v,receipts
def finish(root,out):
    k,r43,c,r42,m=components();_,x,s,p=frozen(out)
    need(p["diagnostic_dispatch_supported"] is True and x["run_id"]==int(os.environ["GITHUB_RUN_ID"]) and x["current_identity"]["runner"]==os.environ["RUNNER_NAME"] and x["current_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"finish_identity")
    q42().finish(root,out);v,receipts=audit_inner(out)
    put(out/"r44-inner-audit.json",v)
    put(out/"r44-observation.json",dict(status="RAW_SCOPED_OBSERVATION",memory_head=s["head"],plan_digest=k.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=sha((out/"r44-inner-audit.json").read_bytes()),worker_receipts=receipts,pairs=v["pairs"],semantic_members=v["semantic_members"],boot=v["boot"],runner=v["runner"],run_id=x["run_id"],**k.FLAGS))
    row=dict(source="R44_CAUSAL_SCOPED_PARENT_TRIAL",boot=v["boot"],runner=v["runner"],run_id=x["run_id"],profile=p["selected"]["profile"],mode=p["selected"]["mode"],allocation=p["selected"]["allocation"],cycle=s["cycle"],eligible_from=s["cycle"]+1,plan_digest=k.digest(p),evidence_sha256=sha((out/"r44-observation.json").read_bytes()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs=v["pairs"])
    event=dict(row=row,parent_head=s["head"],frozen_plan_digest=k.digest(p),inner_observation_sha256=v["observation_sha256"],inner_audit_sha256=sha((out/"r44-inner-audit.json").read_bytes()),admission="LOCAL_RAW_AUDITED_PENDING_FINAL",raw_audit_rederived=True,final_ci_certified=False)
    packet,base=x["packet"],x["base"]
    nxt=k.restore(packet,base,[event],r43,c,r42,m,s);future=k.project(packet,base,nxt,c,r42,m)
    need(nxt["cycle"]==5 and nxt["unique_runner_clusters"]==8 and len(nxt["nodes"])==1 and nxt["nodes"][0]["parent"]==s["head"] and future["global_action"]=="NO_CHANGE","successor")
    a,b=p["views"],future["views"]
    need(a[1]["contexts"]==b[1]["contexts"] and b[1]["observations"]==a[1]["observations"] and b[0]["observations"]==a[0]["observations"]+1,"pending_not_final")
    updated=retained=0
    for u,w in zip(a[0]["contexts"],b[0]["contexts"],strict=True):
        if (u["profile"],u["mode"])==(row["profile"],row["mode"]):
            need(w["runner_pass_counts"][:-1]==u["runner_pass_counts"] and len(w["runner_pass_counts"])==len(u["runner_pass_counts"])+1,"local_append");updated+=1
        else:need(u==w,"noninterference");retained+=1
    need(updated==3 and retained==9,"context_coverage")
    put(out/"r44-event.json",event);put(out/"r44-checkpoint-next.json",nxt);put(out/"r44-next-plan.json",future)
    refusals={}
    bad=json.loads(k.raw(nxt));bad["head"]="0"*64
    for label,f in (("duplicate",lambda:k.restore(packet,base,[event,event],r43,c,r42,m)),("future_or_same_cycle",lambda:k.restore(packet,base,[dict(event,row=dict(row,eligible_from=row["cycle"]))],r43,c,r42,m)),("false_final",lambda:k.restore(packet,base,[dict(event,final_ci_certified=True)],r43,c,r42,m)),("wrong_parent",lambda:k.restore(packet,base,[dict(event,parent_head="0"*64)],r43,c,r42,m)),("dropped_history",lambda:k.restore(packet,base,[],r43,c,r42,m,nxt)),("tampered_restore",lambda:k.restore(packet,base,[event],r43,c,r42,m,bad))):
        try:f()
        except ValueError:refusals[label]=True
        else:need(False,label)
    put(out/"r44-result.json",dict(status="R44_CAUSAL_SUCCESSOR_COMPLETE",initial_memory_head=s["head"],new_memory_head=nxt["head"],actual_worker_trials=4,semantic_members=424,unique_runner_clusters=8,raw_inner_observation_used_once=True,inner_r42_result_is_not_a_separate_training_row=True,updated_contexts=updated,retained_contexts=retained,strict_view_retained_contexts=12,old_policy=p["selected"],future_policy=future["selected"],future_views_agree=future["views_agree"],future_dispatch_supported=future["diagnostic_dispatch_supported"],event_digest=k.digest(event),refusals=refusals,local_observation_final_certified=False,global_action="NO_CHANGE",full_native_cycle="NO_DATA",full_resident_accounting="NO_DATA",**k.FLAGS))
def restore(out):
    k,r43,c,r42,m=components();_,x,s,p=frozen(out)
    packet,base=x["packet"],x["base"];event=read(out/"r44-event.json");v,receipts=audit_inner(out);o=read(out/"r44-observation.json")
    need(v==read(out/"r44-inner-audit.json") and receipts==o["worker_receipts"] and event["inner_observation_sha256"]==v["observation_sha256"] and event["inner_audit_sha256"]==sha((out/"r44-inner-audit.json").read_bytes()) and event["row"]["evidence_sha256"]==sha((out/"r44-observation.json").read_bytes()) and event["row"]["pairs"]==v["pairs"]==o["pairs"],"restored_raw_binding")
    nxt=k.restore(packet,base,[event],r43,c,r42,m,s);future=k.project(packet,base,nxt,c,r42,m)
    need(s==read(out/"r44-checkpoint-start.json") and p==read(out/"r44-plan.json") and nxt==read(out/"r44-checkpoint-next.json") and future==read(out/"r44-next-plan.json"),"separate_process_restore")
    result=read(out/"r44-result.json")
    need(result["status"]=="R44_CAUSAL_SUCCESSOR_COMPLETE" and result["event_digest"]==k.digest(event) and result["new_memory_head"]==nxt["head"] and result["future_policy"]==future["selected"],"result_binding")
    put(out/"r44-restore.json",dict(status="R44_SEPARATE_PROCESS_RESTORE_PASS",initial_head=s["head"],next_head=nxt["head"],cycle=nxt["cycle"],checkpoint_digest=k.digest(nxt),future_plan_digest=k.digest(future),raw_observation_reaudited=True,unique_runner_clusters=nxt["unique_runner_clusters"],local_observation_final_certified=False,global_action="NO_CHANGE",**k.FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="bind":bind(*(Path(x).resolve() for x in a))
    elif op=="prepare":prepare(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in a))
    elif op=="restore":restore(Path(a[0]).resolve())
    else:raise ValueError("command")
