"""R36: historical archive entry latch, with original replay observation depth.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Not the R8 serve entry or a complete Native cycle; no authority/adoption.
"""
import hashlib,importlib,importlib.util,json,multiprocessing,os,statistics,subprocess,sys,tempfile,threading,time,types
from pathlib import Path
HERE=Path(__file__).resolve()
R34="r66_r17_r34_joint_demand_preflight.py"
R34_BLOB="16e0de04aced4bec8ff6329f10251e08399f026d"
R34_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r34-joint-demand-preflight-r2-49120442298-1"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
MODES=("normal","optimized")
ARMS=("original","control","candidate")
ROUNDS=4
MIB=1024*1024
CONF=dict(cap_bytes=4*MIB,max_entries=16,audit_every=16)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,original_native_serve_executed=False,live_child_attachment_installed=False,
 active_now=False,future_only=True,current_reads_skipped=False,qualification_results_cached=False)
def need(ok,why):
    if not ok:raise ValueError("R36:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def read(p):return json.loads(Path(p).read_bytes())
def load34():
    p=HERE.with_name(R34)
    need(blob(p.read_bytes())==R34_BLOB,"R34_source")
    s=importlib.util.spec_from_file_location("r35_R34",p);m=importlib.util.module_from_spec(s)
    sys.modules[s.name]=m;s.loader.exec_module(m);return m
def audit(repo,archive,out):
    p=load34();q=p.load("r66_r17_r33_artifact_reaudit_r2")
    a=q.audit_zip(repo,archive,"f434d36da6110348d2fcbdffc63666d3b89357bd",R34_E,
        "286f7e8867123737ce8001f641557a5662c70b30","65c7b624b4a294d9186b4842f8c8725d307ae3ddbdbebf2e6282f68784052141")
    need(a["exact_member_count"]==19 and a["members"]["result.json"]["blob"]=="fdba3c921bd1f38b1316c85e8133c140c848ed41"
         and a["members"]["fixture-stage.json"]["blob"]=="033634fb497937027221641e935b8ae940bfd042","R34_domain")
    d=repo/(R34_E+"-final-audit");raw=(d/"receipt.json").read_bytes();r=json.loads(raw)
    need(blob(raw)=="8ef3a85634f2b5beb75608f2c6dc8121beefb27e"
         and r["status"]=="R34_JOINT_EVIDENCE_REPAIR_PASS" and r["joint_preflight_certified"] is True
         and r["r34_r1_conclusion"]=="failure" and r["native_whole_cycle_executed"] is False
         and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==v for n,v in r["files"].items()),"R34_final_receipt")
    x=read(repo/R34_E/"result.json")
    need(x["status"]=="R34_JOINT_DEMAND_PREFLIGHT_PASS" and x["parent_configurations"]==14
         and x["paired_child_arms"]==56 and x["new_order_fixture_compatibility"] is True
         and x["simultaneous_process_execution_tested"] is False,"R34_scope")
    put(out,dict(status="PASS",audit=a,receipt_blob=blob(raw),**FLAGS))
def function_pin(root,module,fn,path,pin):
    p=root/path;raw=p.read_bytes()
    need(Path(module.__file__).resolve()==p and blob(raw)==pin and type(fn) is types.FunctionType
         and fn.__globals__ is vars(module) and Path(fn.__code__.co_filename).resolve()==p,"function_pin:"+fn.__name__)
    found={}
    def walk(code):
        found[code.co_qualname]=code
        for c in code.co_consts:
            if isinstance(c,types.CodeType):walk(c)
    walk(compile(raw,fn.__code__.co_filename,"exec",dont_inherit=True,optimize=sys.flags.optimize))
    need(found.get(fn.__qualname__)==fn.__code__,"function_code:"+fn.__qualname__)
    return (fn.__code__,vars(module))
def scoped_demand(root,r33,terminal,core,typed,r6,arm):
    run=terminal.r22
    replay_original=core.replay_rows
    archive_original=core.replay_archive
    restore_original=run.restore
    record_original=terminal.replay_record
    init_original=terminal.AuthenticatedArchive.__init__
    seal=function_pin(root,typed,typed.seal,"research/minimal_core/r3/typed_handoff_adapter.py","2bb836f8c4970adc56c27d18b465452046af6093")
    replay=function_pin(root,core,replay_original,"research/minimal_core/r22/lifecycle_common.py","2724d61bf605936d6fed48715a5c9215791dc265")
    archive=function_pin(root,core,archive_original,"research/minimal_core/r22/lifecycle_common.py","2724d61bf605936d6fed48715a5c9215791dc265")
    restore=function_pin(root,run,restore_original,"research/minimal_core/r22/run_common.py","35a6230a7609af6a41a752a23166ef67fa2016f9")
    record=function_pin(root,terminal,record_original,"research/minimal_core/r34/terminal_read.py","a98d3a45974c503e73422b000c701b77ae1f207c")
    init=function_pin(root,terminal,init_original,"research/minimal_core/r34/terminal_read.py","a98d3a45974c503e73422b000c701b77ae1f207c")
    need(run.replay_archive is archive_original,"original_archive_alias")
    demand=r33.SealDemand(typed,r6,arm)
    original=demand.original
    old_install,old_finish=demand.install,demand.finish
    gate=False
    slot=None
    depth=None
    inner=None
    entries=exits=outside=0
    def intact():
        return (terminal.AuthenticatedArchive.__init__ is init_original
            and terminal.replay_record is record_entry
            and terminal.r22 is run and terminal.core is core and run.core is core
            and run.restore is restore_original
            and core.replay_archive is run.replay_archive is archive_original
            and all(f.__code__ is p[0] and f.__globals__ is p[1]
                    for f,p in ((init_original,init),(record_original,record),(restore_original,restore),
                                (archive_original,archive),(replay_original,replay)))
            and slot is not None and inner._slots.get("replay_rows") is slot
            and inner._depths is depth and slot["original"] is replay_original
            and core.replay_rows is slot["wrapper"] and json.dumps is demand.dispatch)
    def record_entry(rec):
        nonlocal gate,entries,exits,outside
        f=sys._getframe(1)
        try:eligible=f.f_code is init[0] and f.f_globals is init[1]
        finally:del f
        if not eligible or not demand.active:
            outside+=1
            # Reentrant unrelated calls must not inherit the entry latch.
            prior=gate;gate=False
            try:return record_original(rec)
            finally:gate=prior
        need(not gate and (os.getpid(),threading.get_ident())==demand.owner
             and threading.active_count()==1 and intact() and depth["replay_rows"]==0,"entry_binding")
        gate=True;entries+=1
        try:return record_original(rec)
        finally:
            gate=False;exits+=1
            need(depth["replay_rows"]==0 and intact(),"entry_cleanup")
    def dispatch(value,*args,**kwargs):
        # No per-seal traversal of the stack. The entry latch is necessary
        # but not sufficient: the original observer must be measuring the
        # exact replay_rows body. No reuse outside that original body.
        if (gate and demand.active and not args and kwargs==r33.KW
            and depth is not None and depth["replay_rows"]==1
            and slot is not None and core.replay_rows is slot["wrapper"]
            and (os.getpid(),threading.get_ident())==demand.owner and threading.active_count()==1):
            f=sys._getframe(1)
            try:eligible=f.f_code is seal[0] and f.f_globals is seal[1]
            finally:del f
            if eligible:return demand.encode(value)
        return original(value,*args,**kwargs)
    def install():
        need(terminal.replay_record is record_original,"record_original")
        old_install()
        terminal.replay_record=record_entry
    def bind_observer(observer):
        nonlocal inner,slot,depth
        need(inner is None and terminal.replay_record is record_entry,"bind_once")
        inner=observer._retained
        slot=inner._slots["replay_rows"];depth=inner._depths
        need(slot["original"] is replay_original and slot["code"] is replay[0]
             and slot["module"] is core and core.replay_rows is slot["wrapper"]
             and depth["replay_rows"]==0 and intact(),"original_observer_depth")
    def finish():
        need(not gate and entries==exits and terminal.replay_record is record_entry,"latch_closed")
        try:old_finish()
        finally:terminal.replay_record=record_original
    def gate_report():
        return dict(entries=entries,exits=exits,outside_record_calls=outside,active=gate,
                    observer_depth_read_only=True,full_stack_walk_per_seal=False)
    demand.dispatch=dispatch
    demand.install=install
    demand.bind_observer=bind_observer
    demand.finish=finish
    demand.gate_report=gate_report
    return demand
R35_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r35-spawned-archive-scope-49126362042-1"
def audit35(repo,archive,out):
    r34=load34();repair=r34.load("r66_r17_r33_artifact_reaudit_r2")
    a=repair.audit_zip(repo,archive,"8ee0ff25bb4dc9f3fe2c7dc951fc14bfb93a35f0",R35_E,
        "ec667995cc8e02d2205be788e78e561a39b954be","c63bc6e2386cf2222a87af07ecbc2bb920dae7a9a939cfa83d6c52565fefeb07")
    need(a["exact_member_count"]==31 and a["members"]["result.json"]["blob"]=="1204ffaa2a851ed34a0189a50927a29853e5a675","R35_domain")
    d=repo/(R35_E+"-final-audit");raw=(d/"receipt.json").read_bytes();r=json.loads(raw)
    need(blob(raw)=="a0c647577302197e5648bc507ac25fd2ab0bb0e0"
         and r["status"]=="R35_SPAWN_EVIDENCE_REPAIR_PASS" and r["spawned_archive_scope_certified"] is True
         and r["native_whole_cycle_executed"] is False
         and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==v for n,v in r["files"].items()),"R35_receipt")
    x=read(repo/R35_E/"result.json")
    need(x["status"]=="R35_SPAWNED_ARCHIVE_SCOPE_COMPLETE" and x["next_trial_candidate"]=="NO_CHANGE"
         and x["actual_spawned_processes"]==24 and all(not q["pass_margin"] for q in x["summary"].values()),"R35_negative_retained")
    put(out,dict(status="PASS",audit=a,receipt_blob=blob(raw),prior_summary=x["summary"],
                 semantic_projection=x["semantic_projection"],prior_decision=x["next_trial_candidate"],**FLAGS))
def fixture_read_checks(terminal,auth,core,root):
    # Actual disposable SQLite fixture, original locked read path and
    # external point provider test. No live service or admission.
    label="r22-first-g3";rec=auth.records[label]
    old="r18-initial";key=label+"/memorial";oldkey=old+"/memorial"
    with tempfile.TemporaryDirectory(prefix="r35-disposable-read-") as temp:
        files={k:Path(temp)/(k+".sqlite") for k in terminal.NEW_LABELS}
        terminal.provision_research_copy(files[label],rec)
        before=sha(files[label].read_bytes())
        def point(k):
            tip,succ,mem=auth.archive.terminal(k)
            return terminal.Point(k,tip,"GRAVE",succ,mem,0,"all",())
        points={k:point(k) for k in (label,old)}
        count=0
        def provider(k):
            nonlocal count
            count+=1
            return points.get(k)
        boundary=terminal.TerminalReadBoundary(auth,files,provider)
        results={}
        for k,n in ((label,key),(old,oldkey)):
            p=points[k];ev=boundary.revalidate(p,n)
            need(ev.authority is False,"fixture_read_authority")
            raw=boundary.read(p,n,ev);need(raw==auth.archive.restore(n),"fixture_read_exact")
            results[k]=sha(raw)
        need(before==sha(files[label].read_bytes()) and count>=6,"read_lock_bytes_and_provider")
        # Direct signed replay, outside replay_record/constructor, must stay original.
        seq=terminal.archive_rows(rec["raw"])
        s,tip,_,_=core.replay_rows(rec["basis"],core.profile_for(rec["basis"],"new"),rec["policy"],
            terminal.r22.keys(rec["keyprefix"]),seq,rec["tip"])
        need(tip==rec["tip"] and core.seal(s)==auth.states[label],"direct_signed_replay")
        # Reject stale/external-point mismatch through the original path.
        points[label]=None
        p=point(label)
        try:boundary.revalidate(p,key)
        except (ValueError,KeyError) as e:
            need("external_checkpoint" in str(e),"expected_external_refusal")
        else:need(False,"external_refusal_missing")
        return dict(read_digests=results,provider_calls=count,sqlite_bytes_unchanged=True,
                    direct_replay_exact=True,external_checkpoint_refusal=True)
def child(root_str,out_str,mode,arm,round_index,parent_pid):
    root=Path(root_str);out=Path(out_str)
    need(os.getppid()==parent_pid and os.getpid()!=parent_pid and os.geteuid()>0
         and multiprocessing.get_start_method()=="spawn" and threading.active_count()==1
         and bool(sys.flags.optimize)==(mode=="optimized") and arm in ARMS,"spawn_identity")
    r34=load34();r34.rootcheck(root);r33=r34.load("r66_r17_r33_historical_signed_json_demand")
    r31=r34.load("r66_r17_r31_parent_integration_bridge")
    r6=r31.candidate().prior().r28_at().load(root/r33.R6,r33.R6_BLOB,"r35_r6")
    for d in (root,root/"research/minimal_core/r34"):
        sys.path.insert(0,str(d))
    terminal=importlib.import_module("terminal_read");core=terminal.core;typed=core.codec
    need(blob(Path(terminal.__file__).read_bytes())=="a98d3a45974c503e73422b000c701b77ae1f207c"
         and blob(Path(typed.__file__).read_bytes())==r33.TYPED_BLOB,"terminal_and_typed")
    bound=importlib.import_module("bound_archive");codec=terminal.codec
    need(terminal.Archive is bound.Archive,"archive_alias")
    reserve=r34.allocation(CONF)
    observer_module=r34.load("r66_r17_r20_native_cost_observer")
    Memo=r34.load("r66_r17_child_exact_restore_cache").ChildRestoreMemo
    original_dumps=json.dumps;original_restore=bound.Archive.restore
    originals=(core.seal,core.replay_rows,core.authenticate,core.step,typed.seal,typed._json_type)
    original_record=terminal.replay_record
    demand=None;archive_memo=None;observer=None;started=time.process_time_ns()
    try:
        if arm!="original":
            demand=scoped_demand(root,r33,terminal,core,typed,r6,arm)
            demand.install();demand.active=True
        archive_memo=Memo(bound,codec,**CONF)
        observer=observer_module.NativeCostObserver(root,context=dict(probe="R36_archive_entry_latch",mode=mode,arm=arm,round=round_index)).install()
        if demand:demand.bind_observer(observer)
        archive_memo.install()
        t=time.process_time_ns()
        auth=terminal.AuthenticatedArchive(root,root/"research/minimal_core/memoryos/data/r21",root/"research/minimal_core/memoryos/data/r23")
        startup=time.process_time_ns()-t
        need(len(auth.records)==len(auth.states)==7 and sum(x["rows"] for x in auth.records.values())==92,"startup_domain")
        first=observer.report();observer_module.validate_report(first,dict(pid=os.getpid(),thread_id=threading.get_ident()))
        def counts(report):
            targets=report["retained_observer_report"]["targets"]
            c={k:targets[k]["counters"] for k in ("replay_rows","seal","step","authenticate")}
            need(all(v["calls"]==v["original_calls"] for v in c.values()),"original_calls")
            return {k:v["calls"] for k,v in c.items()}
        startup_counts=counts(first)
        need(startup_counts["replay_rows"]==7 and startup_counts["authenticate"]==startup_counts["step"]==92,"all_signed_rows")
        before=dict(demand.stats) if demand else {}
        if demand:need(before.get("calls")==362 and demand.gate_report()["entries"]==demand.gate_report()["exits"]==7 and not demand.gate_report()["active"],"exact_R35_scope")
        if arm=="control":need(before.get("calls",0)>0 and before==dict(calls=before["calls"],original_only=before["calls"]),"control_original")
        if arm=="candidate":
            need(before.get("hits")==74 and before.get("rechecks",0)==1+before["hits"]//128
                 and before.get("peak_bytes",0)<=reserve["seal_bytes"] and before.get("peak_entries",0)<=reserve["seal_entries"],"actual_scope_reuse")
        started_check=time.process_time_ns()
        outside=fixture_read_checks(terminal,auth,core,root)
        outside_cpu=time.process_time_ns()-started_check
        need((dict(demand.stats) if demand else {})==before,"no_current_read_or_direct_replay_cache")
        gate_report=demand.gate_report() if demand else None
        if demand:need(gate_report["entries"]==gate_report["exits"]==7 and gate_report["outside_record_calls"]>0 and not gate_report["active"],"outside_latch_closed")
        end=observer.report();observer_module.validate_report(end,dict(pid=os.getpid(),thread_id=threading.get_ident()),first)
        all_counts=counts(end)
        need(all_counts["replay_rows"]>startup_counts["replay_rows"] and all_counts["authenticate"]>startup_counts["authenticate"],"outside_original_calls")
        rs=archive_memo.report()
        need(rs["bypasses"]==0 and rs["peak_accounted_cache_bytes"]<=reserve["child_bytes"]
             and rs["entries"]<=reserve["child_entries"],"archive_guard_and_budget")
        states={k:sha(v) for k,v in auth.states.items()}
        report=dict(status="R36_ARCHIVE_ENTRY_LATCH_PASS",mode=mode,arm=arm,round=round_index,
            pid=os.getpid(),parent_pid=parent_pid,boot=Path("/proc/sys/kernel/random/boot_id").read_text().strip(),
            reservation=reserve,startup_cpu_ns=startup,outside_cpu_ns=outside_cpu,
            startup_counts=startup_counts,all_counts=all_counts,states_sha256=states,
            archive_stats={k:rs[k] for k in ("calls","hits","bypasses","entries","peak_accounted_cache_bytes","recheck_calls")},
            seal_stats=before,entry_latch=gate_report,outside=outside,scope="AuthenticatedArchive.__init__ -> replay_record -> restore -> replay_archive -> replay_rows -> original typed seal",
            excluded_current_reads=True,excluded_direct_replay=True,process_local=True,**FLAGS)
    finally:
        if demand:demand.active=False
        try:
            if observer is not None:need(observer.uninstall(),"observer_cleanup")
        finally:
            try:
                if archive_memo is not None and archive_memo._installed:need(archive_memo.uninstall(),"archive_cleanup")
            finally:
                if demand:demand.finish()
    need(json.dumps is original_dumps and bound.Archive.restore is original_restore and terminal.replay_record is original_record and
         originals==(core.seal,core.replay_rows,core.authenticate,core.step,typed.seal,typed._json_type),"original_aliases")
    report["total_probe_cpu_ns"]=time.process_time_ns()-started
    put(out,report)
def run(root,out,mode):
    r34=load34();r34.rootcheck(root)
    need(bool(sys.flags.optimize)==(mode=="optimized") and mode in MODES,"mode")
    ctx=multiprocessing.get_context("spawn")
    for i in range(ROUNDS):
        order=ARMS[i%len(ARMS):]+ARMS[:i%len(ARMS)]
        if i%2:order=tuple(reversed(order))
        for arm in order:
            p=out/("spawn-"+mode+"-"+str(i)+"-"+arm+".json")
            proc=ctx.Process(target=child,args=(str(root),str(p),mode,arm,i,os.getpid()))
            proc.start();proc.join(90)
            if proc.is_alive():proc.kill();proc.join();need(False,"child_timeout")
            need(proc.exitcode==0 and p.is_file(),"spawn_exit:"+arm+":"+str(proc.exitcode))
            row=read(p);need(row["pid"]==proc.pid and row["parent_pid"]==os.getpid(),"actual_spawn_receipt")
def finish(out):
    need(read(out/"r34-audit.json")["status"]=="PASS","prior_audit")
    prior=read(out/"r35-audit.json");need(prior["status"]=="PASS" and prior["prior_decision"]=="NO_CHANGE","R35_prior")
    summary={};all_pids=set();reference=prior["semantic_projection"]
    for mode in MODES:
        rows=[]
        for i in range(ROUNDS):
            group={a:read(out/("spawn-"+mode+"-"+str(i)+"-"+a+".json")) for a in ARMS}
            for a,q in group.items():
                need(q["status"]=="R36_ARCHIVE_ENTRY_LATCH_PASS" and q["mode"]==mode and q["round"]==i
                     and q["arm"]==a and q["pid"] not in all_pids,"child_identity")
                all_pids.add(q["pid"])
                projection={k:q[k] for k in ("reservation","startup_counts","all_counts","states_sha256","outside")}
                if reference is None:reference=projection
                need(projection==reference,"exact_semantics_across_arms_modes")
            need(group["control"]["seal_stats"]["calls"]==group["candidate"]["seal_stats"]["calls"]==362 and group["candidate"]["seal_stats"]["hits"]==74,"scope_calls")
            rows.append(group)
        med={a:{k:statistics.median(x[a][k] for x in rows) for k in ("startup_cpu_ns","total_probe_cpu_ns")} for a in ARMS}
        orig,cand=med["original"],med["candidate"]
        summary[mode]=dict(medians=med,startup_gain=1-cand["startup_cpu_ns"]/orig["startup_cpu_ns"],
            total_probe_gain=1-cand["total_probe_cpu_ns"]/orig["total_probe_cpu_ns"],
            scope_only_gain=1-cand["startup_cpu_ns"]/med["control"]["startup_cpu_ns"],
            candidate_hits=[x["candidate"]["seal_stats"]["hits"] for x in rows],
            pass_margin=cand["startup_cpu_ns"]*100<=orig["startup_cpu_ns"]*95 and cand["total_probe_cpu_ns"]<=orig["total_probe_cpu_ns"])
    ok=all(q["pass_margin"] for q in summary.values())
    put(out/"result.json",dict(status="R36_ARCHIVE_ENTRY_LATCH_COMPLETE",actual_spawned_processes=len(all_pids),
        summary=summary,semantic_projection=reference,scope_reuse_only=True,prior_R35_NO_CHANGE_retained=True,
        exact_R35_scope_preserved=True,next_trial_candidate="archive_entry_latch_seal_demand" if ok else "NO_CHANGE",
        native_full_cycle="NO_DATA",**FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="audit35":audit35(*(Path(x).resolve() for x in a))
    elif op=="run":run(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2])
    elif op=="finish":finish(Path(a[0]).resolve())
    else:raise ValueError("command")
