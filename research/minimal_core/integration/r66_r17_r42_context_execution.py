"""R42: execute a contextual plan inside the unchanged R40 parent worker.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve();REPO=HERE.parents[3]
BASE_DIR="research/minimal_core/evidence/integration/"
R41_PINS=(
 ("central-core-native-r66-r17-r41-context-memory-49179359968-1","feec6639e72c444d6521ef82eb2ca2982ad641fe","a31310f06d302a1ef8d97384f49dfc2e060fd019","cc9e31c0462a9d75ed7e192226465f5361089d8eb401385957d6ee90702bc008",17328,10,"4935a02778c266b3992f2d0f158f10a2b079a45a","R41_CONTEXT_MEMORY_SANDBOX_PASS"),
 ("central-core-native-r66-r17-r41-context-memory-independent-49179920332-1","9a53b067eb8363000685ccb4684510719f3c0758","b247dcf6875a5f69d3eeae7409add2d8479b9379","7139dece6c48aa786a71f55c18b9cf1f24b4c8c08e30a53bf79ccab3bd1eb990",27070,16,"afef86ee46b302b0d4ff3a982f4d2e97cdd36c0b","R41_CONTEXT_MEMORY_INDEPENDENT_PASS"))
def need(ok,why):
    if not ok:raise ValueError("R42:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(p.read_bytes())
def put(p,v):
    with p.open("x") as f:json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(p,pin,name):
    need(p.is_file() and not p.is_symlink() and (pin is None or blob(p.read_bytes())==pin),"source:"+name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s);sys.modules[name]=m;s.loader.exec_module(m);return m
def r40():return load(HERE.with_name("r66_r17_r40_native_active_self_organization.py"),"15c04abf5406c5be9e3d84df1ab24f1fd871d2a6","r42_r40")
def components():
    return (load(REPO/"runtime/kuuos_native_active_self_organization_context_execution_v0_3.py",None,"r42_core"),
            load(REPO/"runtime/kuuos_native_active_self_organization_context_v0_2.py","0d1f97f441b7c9b7378a573d4d3f0530276b93d4","r42_r41_core"),
            load(HERE.with_name("r66_r17_r15_active_experiment_model.py"),"180d848f60aa26ac81f1ffda6cd7d06e597a856f","r42_model"))
def audit(z1,z2,z3,z4,out):
    q=r40();c,old,m=components()
    i=load(HERE.with_name("r66_r17_r41_context_memory.py"),"3412f39f949e91210425c2f31de9f99d740380d3","r42_r41")
    v=load(HERE.with_name("r66_r17_r40_native_active_self_organization_independent.py"),"cb22e7bb754e0d891c70fccd463fa3e9bbe34de9","r42_r40_oracle")
    a,b=[i.audit(z,p,v) for z,p in zip((z1,z2),i.PINS,strict=True)]
    i.main(z1,z2,out/"r41-replay.json")
    replay=(out/"r41-replay.json").read_bytes()
    audits=[]
    for k,zp,pin in zip(("sandbox","independent"),(z3,z4),R41_PINS,strict=True):
        folder,commit,tree,h,size,count,rb,status=pin
        need(zp.stat().st_size==size and sha(zp.read_bytes())==h,"r41_archive")
        q.r39().r37().final(REPO,zp,commit,BASE_DIR+folder,tree,h,out/("r41-"+k+"-zip-audit.json"))
        rbp=REPO/(BASE_DIR+folder+"-final-audit/receipt.json");rr=read(rbp)
        need(blob(rbp.read_bytes())==rb and rr["status"]==status and rr["evidence_commit"]==commit and rr["artifact_digest"]==h and rr["evidence_tree"]==tree and all(s=="success" for s in rr["steps"].values()) and rr["independent_runner_certified"] is (k=="independent"),"r41_final_receipt")
        with zipfile.ZipFile(zp) as z:
            names=z.namelist();receipt=json.loads(z.read("receipt.json"))
            need(len(names)==len(set(names))==count and z.testzip() is None and set(receipt["files"])==set(names)-{"receipt.json"} and all(sha(z.read(n))==s for n,s in receipt["files"].items()),"r41_members")
            need(z.read("normal.json")==z.read("optimized.json")==replay,"r41_replay_bytes")
            if k=="independent":
                ir=json.loads(z.read("independent-result.json"))
                need(ir["status"]=="R41_INDEPENDENT_REPLAY_PASS" and ir["contexts_checked"]==12 and ir["global_action"]=="NO_CHANGE" and ir["new_worker_trials"]==0 and ir["runner_name_distinct"] is True,"r41_oracle")
            audits.append(dict(kind=k,sha256=h,members=count,tree=tree,receipt_blob=rb))
    bplan=json.loads(replay)["plan"];rows=a[0]["history"]+[a[1],b[1]]
    need(a[0]["history"]==b[0]["history"] and a[3]["boot"]!=b[3]["boot"],"historical_rows")
    boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip();runner=os.environ["RUNNER_NAME"]
    need(boot not in {x["boot"] for x in rows} and boot!=ir["current_boot"] and runner not in {a[3]["runner"],b[3]["runner"],ir["current_runner"],ir["sandbox_runner"]},"fresh_runner")
    packet=dict(root=old.ROOT,rows=rows,demand=bplan["demand"],base_journal_head=bplan["journal"]["head"],base_plan_digest=c.digest(bplan),current_identity=dict(boot=boot,runner=runner),r41_replay_sha256=sha(replay),audits=audits)
    need(c.base_plan(packet,old,m)==bplan,"base_plan_rederived")
    put(out/"r42-input.json",packet)
    with zipfile.ZipFile(z1) as z:
        for name in ("prior-audit.json","r39-prior.json"):
            with (out/name).open("xb") as f:f.write(z.read(name))
        ev=json.loads(z.read("r40-evidence.json"))
    ev["current_identity"]=dict(ev["current_identity"],boot=boot,runner=runner)
    put(out/"r40-evidence.json",ev)
def prepare(root,out):
    q=r40();c,old,m=components();packet=read(out/"r42-input.json")
    p=c.initial(packet,old,m);s=p["selected"]
    need(s["action"]=="REQUEST_MODE_DIAGNOSTIC" and s["profile"]=="COMPACT_TRIAL" and s["mode"] in ("normal","optimized"),"supported_execution")
    q.plan(root,out);oldplan=read(out/"r40-plan.json")
    need(s["allocation"]==oldplan["selected"]["allocation"] and oldplan["selected"]["action"]=="TEST_COMPACT","inner_allocation")
    put(out/"r42-plan.json",p)
    # No artificial observation is allowed to enter the actual journal.
    need(p["global_action"]=="NO_CHANGE" and p["execution_permission"] is False,"diagnostic_only")
def worker(root,out,mode,arm):
    c,old,m=components();q=r40()
    packet=read(out.parent/"r42-input.json");p=read(out.parent/"r42-plan.json")
    need(p==c.initial(packet,old,m) and p["selected"]["mode"]==mode and p["selected"]["profile"]=="COMPACT_TRIAL" and p["selected"]["action"]=="REQUEST_MODE_DIAGNOSTIC","worker_context_plan")
    need(packet["current_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"worker_boot")
    need(p["selected"]["allocation"]==read(out.parent/"r40-plan.json")["selected"]["allocation"],"inner_plan")
    q.worker(root,out,mode,arm)
    d=read(out/"r40-digest.json")
    need(d["actual_allocation"]==(p["selected"]["allocation"] if arm=="candidate" else dict(digest_mib=0,digest_entries=0,shared_mib=36,shared_entries=384)) and d["native_worker_policy_rederived"] is True,"executed_allocation")
    put(out/"r42-context-worker.json",dict(status="PASS",mode=mode,arm=arm,profile=p["selected"]["profile"],plan_digest=c.digest(p),r40_worker_sha256=sha((out/"r40-digest.json").read_bytes()),actual_allocation=d["actual_allocation"],**c.FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    q=r40().r37r2();m=q.monitor(root)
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
def finish(root,out):
    q=r40();c,old,m=components();packet=read(out/"r42-input.json");frozen=read(out/"r42-plan.json")
    need(frozen==c.initial(packet,old,m),"frozen")
    p=read(out/"r40-plan.json");a=read(out/"r40-evidence.json");v0,e,t,model=q.components(root)
    need(p==v0.plan(a["history"],a["peak_bytes"],a["peak_entries"],1,e,t,model),"inner_frozen")
    cfg=frozen["selected"]["allocation"];mode=frozen["selected"]["mode"];boot=packet["current_identity"]["boot"];ref=a["R30_reference"][mode+"-1"];groups=set();rows={}
    need(read(out/"controller-selftest.json")["status"]=="PASS","old_selftest")
    for i in (1,2):
        pair={}
        for arm in ("baseline","candidate"):
            d=out/("pair"+str(i)+"-"+arm)/mode
            w=read(d/"worker-report.json");rr=read(d/"r30-worker.json");z=read(d/"r40-digest.json");h=read(d/"r42-context-worker.json");mt=read(d/"meter.json")
            expected=cfg if arm=="candidate" else v0.BASE
            need(w["status"]==z["status"]==h["status"]=="PASS" and rr["original_R36_oracle"] is True and rr["actual_nested_R6_source_bound"] is True and z["native_worker_policy_rederived"] is True and z["current_checks_unchanged"] is True and z["plan_sha256"]==v0.digest(p) and z["selected_structure_digest"]==p["selected"]["structure_digest"] and z["actual_allocation"]==h["actual_allocation"]==expected and z["arm"]==mt["arm"]==h["arm"]==arm and rr["mode"]==z["mode"]==mt["mode"]==h["mode"]==mode and h["profile"]==frozen["selected"]["profile"] and h["plan_digest"]==c.digest(frozen) and h["r40_worker_sha256"]==sha((d/"r40-digest.json").read_bytes()),"scope_binding")
            need(rr["shared_reservation"]==dict(bytes=expected["shared_mib"]*1048576,entries=expected["shared_entries"]),"reserve")
            need(mt["boot_id"]==boot and mt["cgroup"] not in groups and mt["descendants_observed"]>0 and mt["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000) and mt["exit_code"]==0 and mt["refusal"] is None and mt["drained"] is True and 0<mt["monitor_cpu_usec"]<=5000000 and 0<mt["total_observed_cpu_usec"]<=180000000 and mt["elapsed_ns"]<=240000000000 and mt["total_observed_cpu_usec"]==mt["cpu_delta"]["usage_usec"]+mt["monitor_cpu_usec"],"meter")
            groups.add(mt["cgroup"]);sem=q.r30().prior().semantic(d/("live-"+mode))
            need(len(sem)==ref["semantic_members"]==106 and sha(json.dumps(sem,**q.KW).encode())==ref["semantic_sha256"],"exact_semantics")
            st=rr["aliases"][0]["stats"];need({k:st[k] for k in ref["candidate_counts"]}==ref["candidate_counts"],"R30_demand")
            if arm=="candidate":
                g=z["digest"];s=g["stats"]
                need(s==dict(calls=13560,hit_bytes=7326867093,hits=9038,input_bytes=7331394800,misses=2,original_calls=4593,rechecks=71,size_bypass=4520) and g["guard_bypass"]==0 and g["peak_bytes"]<=cfg["digest_mib"]*1048576 and g["peak_entries"]<=cfg["digest_entries"] and g["cycle_policy_not_cached"] is True and g["original_alias_restored"] is True,"exact_digest")
            else:need(z["digest"] is None,"baseline")
            records=[x["archive"] for x in w["R6_records"] if x["audit_passed"] is True];need(len(records)==1,"R6")
            pair[arm]=dict(cpu_usec=mt["total_observed_cpu_usec"],allocation=expected,digest=z["digest"],semantic_sha256=ref["semantic_sha256"],R6_private_digest_stats={k:records[0][k] for k in ("sha","gitblob","r22_sha")},meter_sha256=sha((d/"meter.json").read_bytes()),context_receipt_sha256=sha((d/"r42-context-worker.json").read_bytes()))
        aa,bb=pair["baseline"]["cpu_usec"],pair["candidate"]["cpu_usec"]
        rows[mode+"-"+str(i)]=dict(pair,baseline_cpu_usec=aa,candidate_cpu_usec=bb,pass_margin=bb*100<=aa*95)
    need(len(groups)==4,"worker_count")
    put(out/"actual-observation.json",dict(status="COMPLETE",mode=mode,profile=frozen["selected"]["profile"],plan_digest=c.digest(frozen),pairs=rows,semantic_exact=True,resource_checks_passed=True,full_coverage=False,**c.FLAGS))
    row=dict(source="R42_ACTUAL_SCOPED_PARENT_TRIAL",boot=boot,runner=packet["current_identity"]["runner"],profile=frozen["selected"]["profile"],mode=mode,allocation=cfg,cycle=3,eligible_from=4,plan_digest=c.digest(frozen),evidence_sha256=sha((out/"actual-observation.json").read_bytes()),semantic_exact=True,resource_checks_passed=True,full_coverage=False,pairs={k:{n:x[n] for n in ("baseline_cpu_usec","candidate_cpu_usec","pass_margin")} for k,x in rows.items()})
    future=c.complete(packet,frozen,row,old,m)
    need(len(future["updated_contexts"])==3 and len(future["retained_contexts"])==9 and future["global_action"]=="NO_CHANGE","future_scope")
    refusals={}
    for label,bad in (("same_cycle",dict(row,eligible_from=3)),("wrong_mode",dict(row,mode="optimized" if mode=="normal" else "normal")),("historical_boot",dict(row,boot=packet["rows"][0]["boot"])),("full_coverage_claim",dict(row,full_coverage=True))):
        try:c.complete(packet,frozen,bad,old,m)
        except ValueError:refusals[label]=True
        else:need(False,"bad_row:"+label)
    put(out/"result.json",dict(status="R42_CONTEXT_EXECUTION_COMPLETE",actual_worker_trials=4,semantic_members_per_worker=106,initial_plan=frozen,actual_observation_sha256=row["evidence_sha256"],future_plan=future,refusals=refusals,full_resident_accounting="NO_DATA",full_native_cycle="NO_DATA",new_structure_adopted=False,**c.FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="prepare":prepare(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in a))
    else:raise ValueError("command")
