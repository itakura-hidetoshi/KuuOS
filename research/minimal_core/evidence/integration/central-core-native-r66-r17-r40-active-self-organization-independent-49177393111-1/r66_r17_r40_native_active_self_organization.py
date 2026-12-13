"""R40: actual bounded parent worker driven by integrated Native policy.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import hashlib,importlib,importlib.util,json,os,sys,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
REPO=HERE.parents[3]
CORE=REPO/"runtime/kuuos_native_active_self_organization_v0_1.py"
CORE_PIN="70415ba0663cd3e7bd3193bee46c75e42012b2f7"
D="research/minimal_core/integration/"
R39="r66_r17_r39_unified_root_exact_digest.py"
R39_PIN="6355c6c6ea8f43207c8ae9288b566e4ed2b3edde"
VERIFY="r66_r17_r39_unified_root_exact_digest_independent.py"
VERIFY_PIN="8e00d459db9357c83a5d7553b10908d72ad58dda"
MODEL="r66_r17_r15_active_experiment_model.py"
MODEL_PIN="180d848f60aa26ac81f1ffda6cd7d06e597a856f"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r39-unified-root-exact-digest-independent-49170490701-1"
C="e40c8e309641b0ea5bc1e69990549c16683bf8fb"
T="67f81921eba871b21cc862107c2048c76a74fc26"
ZIP="1c8f82aa157a515f6cd2ea20eb64725c88f3b668f4c47c8763eb5851a5f1bc9e"
OLD_BOOT="5c063708-8bad-4934-88df-76780ed5c992"
OLD_RUNNER="GitHub Actions 1000449514"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
CODEC="research/minimal_core/r23/memory_image.py"
CODEC_BLOB="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
R6=D+"r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
R4_MODULE="runtime.kuuos_minimal_core_reassembly_v9_r21_r4"
MIB=1024*1024
CAP=8*MIB
ENTRIES=64
MODES=("normal","optimized")
ARMS=("baseline","candidate")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,active_now=False,future_only=True,current_reads_skipped=False,
 qualification_results_cached=False,optimization_selected=None)
def need(ok,why):
    if not ok:raise ValueError("R40:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def read(p):return json.loads(Path(p).read_bytes())
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def load(p,pin,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==pin,"source:"+p.name)
    s=importlib.util.spec_from_file_location(name,p);m=importlib.util.module_from_spec(s)
    sys.modules[s.name]=m;s.loader.exec_module(m);return m
def r39():return load(HERE.with_name(R39),R39_PIN,"r40_r39")
def r30():return r39().r30()
def r37r2():return r39().r37r2()
def verification():return load(HERE.with_name(VERIFY),VERIFY_PIN,"r40_verify")
def components(root):
    need(r30().prior().rev(root,"HEAD")==ROOT and r30().prior().rev(root,"HEAD^{tree}")==TREE,"root")
    sys.path.insert(0,str(root))
    pins={"runtime.kuuos_self_organization_cycle_v0_78":"143209ae860586c251a05681093d23886ae9a005",
          "runtime.kuuos_self_organization_types_v0_78":"2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678",
          "runtime.kuuos_gauge_field_self_organization_types_v0_60":"8d9e200ca7bd646cb994178cf3c222e7e15c02e7"}
    mods={}
    for name,pin in pins.items():
        p=root/(name.replace(".","/")+".py");need(blob(p.read_bytes())==pin,"canonical_source")
        m=importlib.import_module(name)
        need(Path(m.__file__).resolve()==p and blob(Path(m.__file__).read_bytes())==pin,"canonical_import")
        mods[name]=m
    return (load(CORE,CORE_PIN,"r40_active_native_core"),mods["runtime.kuuos_self_organization_cycle_v0_78"],
            mods["runtime.kuuos_self_organization_types_v0_78"],load(HERE.with_name(MODEL),MODEL_PIN,"r40_active_model"))
def evidence_row(source,boot,b,pairs,profile,cycle,eligible):
    return dict(source=source,boot=boot,evidence_sha256=sha(b),profile=profile,cycle=cycle,eligible_from=eligible,
                semantic_exact=True,resource_checks_passed=True,pairs={k:{n:v[n] for n in ("baseline_cpu_usec","candidate_cpu_usec","pass_margin")} for k,v in pairs.items()})
def audit(repo,z38,z39,zind,out):
    q=r39();v=verification()
    q.audit(repo,z38,out);v.audit(repo,z39,out)
    q.r37().final(repo,zind,C,E,T,ZIP,out/"r39-independent-failure-zip-audit.json")
    need(read(out/"r39-independent-failure-zip-audit.json")["exact_member_count"]==932,"independent_zip")
    d=repo/(E+"-final-audit");b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="6ad7ca64a75e0b0d25dc66f1330886dc4c840911"
         and r["status"]=="R39_INDEPENDENT_EVIDENCE_REPAIR_FAILURE" and r["independent_runner_certified"] is False
         and r["steps"]==dict(FINALZIP="success",PERSIST="failure",UPLOAD="success")
         and r["runner"]==OLD_RUNNER and r["tested_head"]=="0a92b1143ba72c334ab1e936e7768747a65496fb"
         and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==s for n,s in r["files"].items()),"negative_receipt")
    with zipfile.ZipFile(zind) as z:
        p=z.read("receipt.json");pre=json.loads(p)
        need(blob(p)=="0c9d949f119e9b022cf002309943cae1f74524f1" and pre["steps"]==dict(AUDIT="failure",BIND="success",RETRY="success",STAGE="success"),"negative_steps")
        bb=z.read("independent-result.json");i=json.loads(bb);rb=z.read("result.json");rr=json.loads(rb)
        need(blob(bb)=="08aa9a6d1e1c2f67e496836772391755ea42806e" and blob(rb)=="0b55379ff6c571710c217530b3a76076e2dacfb0"
             and i["status"]=="R39_INDEPENDENT_MARGIN_NOT_REPRODUCED" and i["identity"]["boot"]==OLD_BOOT
             and i["identity"]["runner"]==OLD_RUNNER and i["exact_scope_counters_reproduced"] is True
             and i["exact_semantics_reproduced"] is True and i["rerun_result_sha256"]==sha(rb)
             and rr["next_trial_candidate"]=="NO_CHANGE","negative_result")
        saved=v.summarize(z.read,z.namelist(),rr,OLD_BOOT,read(out/"r39-prior.json")["R30_reference"])
        need(saved==i["observations"] and not saved["all_margins"],"negative_rederived")
    a=read(out/"r39-sandbox-audit.json");old=a["observations"]
    ident=a["identity"];need(ident["boot"]!=OLD_BOOT and ident["runner"]!=OLD_RUNNER,"third_runner")
    with zipfile.ZipFile(z39) as z:sb=z.read("result.json")
    hist=[evidence_row("R39_SANDBOX",v.OLD_BOOT,sb,old["pairs"],"R39_WIDE",0,1),
          evidence_row("R39_INDEPENDENT_FAILURE",OLD_BOOT,bb,saved["pairs"],"R39_WIDE",0,1)]
    peaks=[x["digest"]["peak_bytes"] for k in (old,saved) for x in k["pairs"].values()]
    entries=[x["digest"]["peak_entries"] for k in (old,saved) for x in k["pairs"].values()]
    need(max(peaks)==1622391 and max(entries)==2 and old["all_margins"] is True,"observed_peak")
    put(out/"r40-evidence.json",dict(status="PASS",history=hist,peak_bytes=max(peaks),peak_entries=max(entries),
        independent_failure_retained=True,R39_NOT_ADOPTED=True,current_identity=ident,
        R30_reference=read(out/"r39-prior.json")["R30_reference"],**FLAGS))
def plan(root,out):
    c,e,t,m=components(root);a=read(out/"r40-evidence.json")
    need(a["status"]=="PASS" and a["independent_failure_retained"] is True,"evidence")
    p=c.plan(a["history"],a["peak_bytes"],a["peak_entries"],1,e,t,m)
    put(out/"r40-plan.json",p)
    # Exercise changed observation and duplicate rejection without claiming
    # those synthetic alternatives as real Native results.
    need(p["selected"]["action"]=="TEST_COMPACT" and p["selected"]["allocation"]==dict(digest_mib=2,digest_entries=2,shared_mib=34,shared_entries=382),"chosen_profile")
    for kind in ("duplicate","future"):
        hist=c.copy(a["history"])
        if kind=="duplicate":hist.append(hist[0])
        else:hist[1]["eligible_from"]=2
        try:c.plan(hist,a["peak_bytes"],a["peak_entries"],1,e,t,m)
        except ValueError:pass
        else:need(False,"bad_evidence_accepted")
    fake=c.copy(a["history"][1]);fake.update(source="synthetic_only",boot="synthetic_only",evidence_sha256="0"*64,
        profile="COMPACT_TRIAL",cycle=1,eligible_from=2,plan_sha256=c.digest(p))
    f=c.complete(a["history"],p,fake,a["peak_bytes"],a["peak_entries"],e,t,m)
    need(f["status"]=="NO_CHANGE" and f["future_plan"]["selected"]["action"]=="NO_CHANGE"
         and f["committed_structure"]==p["committed_structure"],"negative_feedback")
    put(out/"controller-selftest.json",dict(status="PASS",duplicate_refused=True,future_evidence_refused=True,
        synthetic_failure_changes_future_action=True,protected_structure_preserved=True,
        synthetic_only=True,**FLAGS))

def worker(root,out,mode,arm):
    need(arm in ARMS and os.geteuid()>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"arm")
    q=r39();core,engine,types,model=components(root)
    evidence=read(out.parent/"r40-evidence.json");frozen=read(out.parent/"r40-plan.json")
    need(evidence["status"]=="PASS" and evidence["independent_failure_retained"] is True
         and evidence["current_identity"]["boot"]==Path("/proc/sys/kernel/random/boot_id").read_text().strip(),"worker_boot_evidence")
    need(frozen==core.plan(evidence["history"],evidence["peak_bytes"],evidence["peak_entries"],1,engine,types,model),"worker_plan_rederived")
    need(frozen["selected"]["action"]=="TEST_COMPACT","selected_experiment")
    cfg=frozen["selected"]["allocation"] if arm=="candidate" else core.BASE
    extra_b,extra_n=cfg["digest_mib"]*MIB,cfg["digest_entries"]
    trial="candidate"
    GroupMemo=r30().GroupMemo
    p=r30().prior();r28=p.r28_at();loader=r28.load;state={};memos=[];reserve={};views=[]
    def load(path,pin,name):
        m=loader(path,pin,name)
        if name=="r28_r23":
            original_nested_load=m.load
            def nested_load(path0,pin0,name0):
                result=original_nested_load(path0,pin0,name0)
                if name0=="r28_r6":
                    need(Path(path0).resolve()==(root/R6).resolve() and pin0==R6_BLOB
                         and blob(Path(result.__file__).read_bytes())==R6_BLOB,"actual_nested_R6_source")
                    need("r6" not in state,"duplicate_R6_load")
                    state["r6"]=result
                return result
            m.load=nested_load
        if name=="r28_r23" and trial=="candidate":
            old=m.helper
            def helper(n,b):
                x=old(n,b)
                if n==m.R8_FILE:
                    fn=x.Shared
                    def shared(*a,**kw):
                        need((x.CAP,x.ENTRIES)==(44*1024*1024,448),"R28_reserve")
                        x.CAP-=CAP+extra_b;x.ENTRIES-=ENTRIES+extra_n
                        need(x.CAP+CAP+extra_b+20*1024*1024==64*1024*1024 and x.ENTRIES+ENTRIES+extra_n+64==512,"total")
                        reserve.update(bytes=x.CAP,entries=x.ENTRIES)
                        return fn(*a,**kw)
                    x.Shared=shared
                return x
            m.helper=helper
        if name=="r28_r10":
            orig=m.memory_at
            def memory_at(rt):
                mem=orig(rt)
                import terminal_read as tr
                if arm=="candidate":
                    import bound_archive as ba
                    mod=importlib.import_module(R4_MODULE)
                    need(not views,"one_digest_view")
                    v=q.RootDigest(root,ba,mod)
                    v.slots=q.ExactSlots(v.original,cap=extra_b,entries=extra_n,minimum=4096)
                    need(v.slots.owner==v.owner,"owner")
                    v.install();views.append(v)
                # R40 captures the actual codec identity after this boundary.
                # Distinct import aliases have separate caches and guards.
                for c in (mem.mi,tr.codec):
                    if any(c is mm.codec for mm in memos):continue
                    need(Path(c.__file__).resolve()==root/CODEC and blob(Path(c.__file__).read_bytes())==CODEC_BLOB,"codec_pin")
                    # First alias owns the candidate budget; second is observed only.
                    need("r6" in state,"nested_R6_load_not_observed")
                    mm=GroupMemo(c,state["r6"],trial if not memos else "control",root);memos.append(mm);c.unpack=mm
                return mem
            m.memory_at=memory_at
        return m
    allocation=(CAP,ENTRIES)
    r28.load=load
    try:r28.worker(root,out,mode)
    finally:
        for v in views:v.close()
        for mm in memos:mm.codec.unpack=mm.original
    need("r6" in state and memos and all(m.r6 is state["r6"] for m in memos)
         and sum(m.stats["calls"] for m in memos)>0,"actual_codec_and_nested_R6")
    if trial=="candidate":
        need(reserve==dict(bytes=cfg["shared_mib"]*MIB,entries=cfg["shared_entries"]),"reserve")
        need(memos[0].stats["calls"]>0,"candidate_alias_unobserved")
        need(sum(m.stats["peak_bytes"] for m in memos)<=allocation[0] and sum(m.stats["peak_entries"] for m in memos)<=allocation[1],"actual_budget")
    reports=[m.report() for m in memos]
    for m in memos:m.groups.clear()
    need(len(views)==(1 if arm=="candidate" else 0),"view_domain")
    p.put(out/"r40-digest.json",dict(status="PASS",mode=mode,arm=arm,digest=views[0].report() if views else None,
        plan_sha256=core.digest(frozen),selected_structure_digest=frozen["selected"]["structure_digest"],
        native_worker_policy_rederived=True,actual_allocation=cfg,current_checks_unchanged=True,
        only_exact_byte_digest_reused=True,reservation=dict(shared=reserve,digest_bytes=extra_b,digest_entries=extra_n),**FLAGS))
    p.put(out/"r30-worker.json",dict(mode=mode,trial=trial,aliases=reports,shared_reservation=reserve,
        candidate_alias_only="memory.mi",second_alias_observation_only=True,actual_nested_R6_source_bound=True,
        original_R36_oracle=True,**FLAGS))

def meter(root,out,mode,arm,uid,gid,home,py):
    q=r37r2();m=q.monitor(root)
    need(os.geteuid()==0 and arm in ARMS and mode in MODES,"meter_scope")
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode,arm]
    old=q.install_fast(m)
    try:
        start=time.process_time_ns()
        v=m.observation(uid,gid,argv,str(root),home,q.LIMITS)
        monitor=(time.process_time_ns()-start+999)//1000
    finally:q.restore_fast(m,old)
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY"
         and monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000
         and v["elapsed_ns"]<=240000000000,"resource")


def finish(root,out):
    c,e,t,model=components(root);a=read(out/"r40-evidence.json");p=read(out/"r40-plan.json")
    need(p==c.plan(a["history"],a["peak_bytes"],a["peak_entries"],1,e,t,model),"plan")
    need(read(out/"controller-selftest.json")["status"]=="PASS","selftest")
    ref=a["R30_reference"];q=r39().r30().prior();results={};groups=set()
    boot=a["current_identity"]["boot"];cfg=p["selected"]["allocation"]
    for mode in MODES:
        for i in (1,2):
            pair={}
            for arm in ARMS:
                d=out/("pair"+str(i)+"-"+arm)/mode
                rr=read(d/"r30-worker.json");w=read(d/"worker-report.json");m=read(d/"meter.json");z=read(d/"r40-digest.json")
                expected=cfg if arm=="candidate" else c.BASE
                need(z["status"]==w["status"]=="PASS" and rr["original_R36_oracle"] is True
                     and z["native_worker_policy_rederived"] is True and z["plan_sha256"]==c.digest(p)
                     and z["selected_structure_digest"]==p["selected"]["structure_digest"]
                     and z["actual_allocation"]==expected and z["arm"]==m["arm"]==arm
                     and rr["mode"]==z["mode"]==m["mode"]==mode
                     and rr["shared_reservation"]==dict(bytes=expected["shared_mib"]*MIB,entries=expected["shared_entries"]),"actual_policy")
                need(m["boot_id"]==boot and m["cgroup"] not in groups and m["descendants_observed"]>0
                     and m["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000)
                     and m["exit_code"]==0 and m["refusal"] is None and m["drained"] is True
                     and 0<m["monitor_cpu_usec"]<=5000000 and m["total_observed_cpu_usec"]<=180000000
                     and m["elapsed_ns"]<=240000000000
                     and m["total_observed_cpu_usec"]==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"],"meter")
                groups.add(m["cgroup"]);v=ref[mode+"-1"]
                sem=q.semantic(d/("live-"+mode))
                need(len(sem)==106 and sha(json.dumps(sem,**KW).encode())==v["semantic_sha256"],"exact_semantics")
                st=rr["aliases"][0]["stats"]
                need({k:st[k] for k in v["candidate_counts"]}==v["candidate_counts"],"R30_demand")
                if arm=="candidate":
                    h=z["digest"];s=h["stats"]
                    need(s==dict(calls=13560,hit_bytes=7326867093,hits=9038,input_bytes=7331394800,
                         misses=2,original_calls=4593,rechecks=71,size_bypass=4520)
                         and h["guard_bypass"]==0 and h["peak_bytes"]<=cfg["digest_mib"]*MIB
                         and h["peak_entries"]<=cfg["digest_entries"] and h["cycle_policy_not_cached"] is True
                         and h["original_alias_restored"] is True,"exact_digest")
                else:need(z["digest"] is None,"baseline")
                old=[x["archive"] for x in w["R6_records"] if x["audit_passed"] is True]
                need(len(old)==1,"R6")
                pair[arm]=dict(cpu_usec=m["total_observed_cpu_usec"],allocation=z["actual_allocation"],
                    digest=z["digest"],shared=w["shared"],semantic_sha256=v["semantic_sha256"],
                    R6_private_digest_stats={k:old[0][k] for k in ("sha","gitblob","r22_sha")},
                    worker_receipt_sha256=sha((d/"r40-digest.json").read_bytes()),meter_sha256=sha((d/"meter.json").read_bytes()))
            x,y=pair["baseline"],pair["candidate"];aa,bb=x["cpu_usec"],y["cpu_usec"]
            results[f"{mode}-{i}"]=dict(**pair,baseline_cpu_usec=aa,candidate_cpu_usec=bb,
                pass_margin=bb*100<=aa*95,gain=1-bb/aa)
    need(len(groups)==8,"distinct_groups")
    put(out/"actual-observation.json",dict(status="COMPLETE",plan_sha256=c.digest(p),pairs=results,
        original_oracle_and_semantics_exact=True,**FLAGS))
    data=(out/"actual-observation.json").read_bytes()
    obs=evidence_row("R40_ACTUAL_COMPACT_PARENT_TRIAL",boot,data,results,"COMPACT_TRIAL",1,2)
    obs["plan_sha256"]=c.digest(p)
    updated=c.complete(a["history"],p,obs,a["peak_bytes"],a["peak_entries"],e,t,model)
    put(out/"result.json",dict(status="R40_NATIVE_ACTIVE_SELF_ORGANIZATION_LOOP_COMPLETE",
        actual_worker_trials=8,actual_structure_selected_by_controller=True,closed_observation_feedback=True,
        initial_plan=p,actual_observation_sha256=sha(data),completion=updated,
        prior_R39_independent_failure_preserved=True,existing_R6_private_cache_full_resident_accounting="NO_DATA",
        full_native_cycle="NO_DATA",**FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="plan":plan(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(*(Path(x).resolve() for x in a))
    elif op=="final":r39().r37().final(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:6],Path(a[6]).resolve())
    else:raise ValueError("command")
