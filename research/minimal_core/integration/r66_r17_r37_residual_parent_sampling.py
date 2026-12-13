"""R37: residual CPU sampling on the actual R30 parent subpath.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Diagnostic only. No cache/authority or execution policy change.
"""
import hashlib,importlib.util,json,os,signal,subprocess,sys,threading,time,zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
D="research/minimal_core/integration/"
R30="r66_r17_r30_exact_image_group_demand_r2.py"
R30_BLOB="31206b96ef7c6c1243de45d5de9e7f1af09d9b55"
R31="r66_r17_r31_parent_integration_bridge.py"
R31_BLOB="bc42abc33fe4b130d030ce3b610c562721c647e8"
REPAIR="r66_r17_r33_artifact_reaudit_r2.py"
REPAIR_BLOB="9251dfa096490106009a2af5a971305943bc7e70"
R36_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r36-archive-entry-latch-49137769978-1"
MODES=("normal","optimized")
ARMS=("original","sample13","sample23")
INTERVALS=dict(sample13=0.013,sample23=0.023)
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,active_now=False,future_only=True,current_reads_skipped=False,
 qualification_results_cached=False,optimization_selected=None)
def need(ok,why):
    if not ok:raise ValueError("R37:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def read(p):return json.loads(Path(p).read_bytes())
def git(repo,*args):return subprocess.check_output(["git","-C",str(repo),*args])
def rev(repo,ref):return git(repo,"rev-parse",ref).decode().strip()
def load(name,pin):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    spec=importlib.util.spec_from_file_location("r37_"+p.stem,p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
    return m
def candidate():return load(R30,R30_BLOB)
def audit(repo,z30,z36,out):
    r31=load(R31,R31_BLOB);r31.audit(repo,z30,out)
    repair=load(REPAIR,REPAIR_BLOB)
    a=repair.audit_zip(repo,z36,"e67aec7fa96265b5e4d0cdec336bf652b65f31a5",R36_E,
        "92196404a4d33c6f942d0e1ce2c89af37c7a3326","d6b32bc7043d7b7344c667e521988628165cb4978baabf832cbb2227d0eb3a42")
    need(a["exact_member_count"]==33 and a["members"]["result.json"]["blob"]=="b87265544e01e1754cb0d409146f76b6c42caaee","R36_domain")
    d=repo/(R36_E+"-final-audit");raw=(d/"receipt.json").read_bytes();r=json.loads(raw)
    need(blob(raw)=="18a8355ee833268e019852f9a661dc3ba2c59916"
         and r["status"]=="R36_LATCH_EVIDENCE_REPAIR_PASS" and r["archive_entry_latch_certified"] is True
         and r["native_whole_cycle_executed"] is False
         and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==v for n,v in r["files"].items()),"R36_final_receipt")
    x=read(repo/R36_E/"result.json")
    need(x["next_trial_candidate"]=="NO_CHANGE" and x["prior_R35_NO_CHANGE_retained"] is True
         and x["actual_spawned_processes"]==24 and all(not q["pass_margin"] for q in x["summary"].values()),"R36_no_change")
    with zipfile.ZipFile(z30) as z:
        p=z.read("prior-audit.json");q=z.read("independent-result.json")
    need(blob(p)=="701a9bcaa21745fc44b416e61d0886980a563798"
         and json.loads(p)["status"]=="R27_NO_CHANGE_REDERIVED_R20_PREFIXES_BOUND"
         and blob(q)=="190df07ea030f6adb2fa91013146ab7b7ae81920","R30_prior")
    with (out/"prior-audit.json").open("xb") as f:f.write(p)
    ref=json.loads(q)
    need(ref["status"]=="R30_R2_INDEPENDENT_DIAGNOSTIC_PASS" and len(ref["pairs"])==4,"R30_independent")
    refs={k:dict(semantic_sha256=v["semantic_sha256"],semantic_members=v["semantic_members"],
                  candidate_counts=v["candidate_counts"],origins=v["origins"]) for k,v in ref["pairs"].items()}
    need(len({v["semantic_sha256"] for v in refs.values()})==1,"common_prior_semantics")
    put(out/"r37-prior.json",dict(status="PASS",R36_audit=a,R36_NO_CHANGE=x["summary"],
        R35_and_R36_not_adopted=True,R30_reference=refs,R30_prior_blob=blob(p),**FLAGS))
class Sampler:
    # Two disjoint partitions of the same samples, never add them together.
    LIMIT=512
    DEPTH=64
    def __init__(self,root,interval):
        self.root=str(root)+"/";self.research=str(HERE.parents[3])+"/"
        self.interval=interval
        self.owner=(os.getpid(),threading.get_ident())
        self.leaf={};self.project={};self.busy=False
        self.delivered=self.skipped=self.handler_cpu_ns=0
        self.previous=None;self.timer=None
    def key(self,code,project_only):
        name=code.co_filename
        if name.startswith(self.root):prefix="fixed:"+name[len(self.root):]
        elif name.startswith(self.research):prefix="research:"+name[len(self.research):]
        elif project_only:return None
        else:prefix="other:"+name.rsplit("/",1)[-1]
        return prefix[:240]+"::"+code.co_qualname[:120]+":"+str(code.co_firstlineno)
    def add(self,table,label):
        if label not in table and len(table)>=self.LIMIT:label="OVERFLOW"
        table[label]=table.get(label,0)+1
    def handle(self,signum,frame):
        if (os.getpid(),threading.get_ident())!=self.owner:return
        if self.busy:self.skipped+=1;return
        self.busy=True;t=time.process_time_ns()
        try:
            self.delivered+=1
            if frame is None:
                self.add(self.leaf,"NO_PYTHON_FRAME");self.add(self.project,"NO_PROJECT_FRAME");return
            self.add(self.leaf,self.key(frame.f_code,False))
            near=None;f=frame
            for _ in range(self.DEPTH):
                if f is None:break
                near=self.key(f.f_code,True)
                if near is not None:break
                f=f.f_back
            self.add(self.project,near if near is not None else ("DEPTH_LIMIT" if f is not None else "NO_PROJECT_FRAME"))
        finally:
            self.handler_cpu_ns+=time.process_time_ns()-t;self.busy=False
    def __enter__(self):
        need(threading.current_thread() is threading.main_thread(),"main_thread")
        self.previous=signal.getsignal(signal.SIGPROF);self.timer=signal.getitimer(signal.ITIMER_PROF)
        need(self.previous==signal.SIG_DFL and self.timer==(0.0,0.0),"unoccupied_prof_timer")
        self.fn=self.handle
        signal.signal(signal.SIGPROF,self.fn)
        try:signal.setitimer(signal.ITIMER_PROF,self.interval,self.interval)
        except BaseException:
            signal.signal(signal.SIGPROF,self.previous);raise
        self.started=time.process_time_ns()
        return self
    def __exit__(self,*unused):
        self.elapsed_cpu_ns=time.process_time_ns()-self.started
        old=signal.setitimer(signal.ITIMER_PROF,0)
        intact=signal.getsignal(signal.SIGPROF) is self.fn
        signal.signal(signal.SIGPROF,self.previous)
        need(intact and old[1]>0 and abs(old[1]-self.interval)<0.001
             and signal.getitimer(signal.ITIMER_PROF)==self.timer
             and signal.getsignal(signal.SIGPROF)==self.previous,"timer_restored")
        return False
    def report(self):
        need(sum(self.leaf.values())==sum(self.project.values())==self.delivered,"disjoint_sample_partitions")
        return dict(interval_seconds=self.interval,pid=self.owner[0],delivered_samples=self.delivered,
            reentrant_skipped_samples=self.skipped,handler_cpu_ns=self.handler_cpu_ns,
            sampled_process_cpu_ns=self.elapsed_cpu_ns,leaf=self.leaf,nearest_project=self.project,
            max_labels_per_partition=self.LIMIT+1,max_stack_search=self.DEPTH,
            sample_units_not_CPU_seconds=True,C_execution_attributed_to_Python_frame_only=True,
            signal_delivery_may_coalesce=True,child_processes_not_sampled=True,
            no_inputs_outputs_or_frame_locals_retained=True,timer_restored=True)
def selftest(root,out):
    before=signal.getsignal(signal.SIGPROF)
    with Sampler(root,0.005) as s:
        t=time.process_time_ns()
        while time.process_time_ns()-t<100000000:pass
    q=s.report()
    need(q["delivered_samples"]>=1 and q["timer_restored"] and signal.getsignal(signal.SIGPROF)==before,"mechanism")
    put(out,dict(status="PASS",report=q,synthetic_mechanism_only=True,**FLAGS))
def worker(root,out,mode,arm):
    need(os.geteuid()>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized")
         and arm in ARMS and rev(root,"HEAD")==ROOT and rev(root,"HEAD^{tree}")==TREE,"worker_binding")
    r30=candidate()
    need(blob((out.parent/"prior-audit.json").read_bytes())=="701a9bcaa21745fc44b416e61d0886980a563798","prior_binding")
    start=time.process_time_ns()
    if arm=="original":
        r30.worker(root,out,mode,"candidate");report=None
    else:
        with Sampler(root,INTERVALS[arm]) as s:r30.worker(root,out,mode,"candidate")
        report=s.report()
        need(report["delivered_samples"]>=100 and report["sampled_process_cpu_ns"]>0,"nonempty_samples")
    put(out/"sampling.json",dict(status="PASS",arm=arm,mode=mode,pid=os.getpid(),
        parent_process_cpu_ns=time.process_time_ns()-start,profile=report,
        original_R30_candidate=True,**FLAGS))
def meter(root,out,mode,arm,uid,gid,home,py):
    need(os.geteuid()==0 and arm in ARMS and mode in MODES,"meter_scope")
    r30=candidate();r28=r30.prior().r28_at()
    m=r28.load(root/D/"r37_whole_worker_observation.py","7fcfc2cc20f27376f0feb7fff7b12341ff511351","r37_residual_meter")
    argv=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(HERE),"worker",str(root),str(out),mode,arm]
    start=time.process_time_ns()
    v=m.observation(uid,gid,argv,str(root),home,dict(cpu_usec=175000000,wall_ns=240000000000))
    monitor=(time.process_time_ns()-start+999)//1000
    v.update(mode=mode,arm=arm,monitor_cpu_usec=monitor,total_observed_cpu_usec=v["cpu_delta"]["usage_usec"]+monitor)
    put(out/"meter.json",v);os.chown(out/"meter.json",uid,gid)
    need(v["refusal"] is None and v["drained"] is True and v["result"]=="OBSERVED_RESEARCH_ONLY"
         and monitor<=5000000 and v["total_observed_cpu_usec"]<=180000000
         and v["elapsed_ns"]<=240000000000,"resource_or_worker")
def finish(out):
    a=read(out/"r37-prior.json");need(a["status"]=="PASS","prior_audit")
    r30=candidate();p=r30.prior();rows={};distributions=[]
    for mode in MODES:
        ref=a["R30_reference"][mode+"-1"]
        for arm in ARMS:
            d=out/arm/mode;r=read(d/"r30-worker.json");m=read(d/"meter.json")
            w=read(d/"worker-report.json");q=read(d/"sampling.json")
            need(r["trial"]=="candidate" and r["mode"]==mode and r["original_R36_oracle"] is True
                 and r["actual_nested_R6_source_bound"] is True and w["status"]==q["status"]=="PASS"
                 and q["arm"]==arm and q["mode"]==mode and m["arm"]==arm and m["mode"]==mode
                 and q["pid"]==m["root_identity"]["pid"],"worker_meter_binding")
            need(m["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000)
                 and m["refusal"] is None and m["drained"] is True
                 and m["total_observed_cpu_usec"]==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"]
                 and m["total_observed_cpu_usec"]<=180000000 and m["monitor_cpu_usec"]<=5000000
                 and m["elapsed_ns"]<=240000000000,"resource")
            z=r["aliases"][0];stats=z["stats"]
            need({k:stats[k] for k in ref["candidate_counts"]}==ref["candidate_counts"]
                 and r["aliases"][1]["stats"]["calls"]==25
                 and w["shared"]["misses"]==2206 and w["shared"]["evictions"]==1822
                 and r["shared_reservation"]==dict(bytes=36*1024*1024,entries=384),"R30_exact_demand")
            origins=[[x["path"],x["function"],x["line"],x["calls"],x["output_bytes"],x["root_hits"]] for x in z["origins"]]
            need(origins==ref["origins"],"R30_origin_identity")
            sem=p.semantic(d/("live-"+mode))
            need(len(sem)==ref["semantic_members"]==106 and "independent-result.json" in sem
                 and sha(json.dumps(sem,**KW).encode())==ref["semantic_sha256"],"R30_semantics")
            profile=q["profile"]
            if arm=="original":need(profile is None,"no_sampling_baseline")
            else:
                n=profile["delivered_samples"]
                need(profile["pid"]==q["pid"] and profile["interval_seconds"]==INTERVALS[arm] and n>=100
                     and sum(profile["leaf"].values())==sum(profile["nearest_project"].values())==n
                     and profile["timer_restored"] is True and profile["child_processes_not_sampled"] is True
                     and profile["no_inputs_outputs_or_frame_locals_retained"] is True,"sample_contract")
                distributions.append({k:v/n for k,v in profile["nearest_project"].items()
                                      if k not in ("OVERFLOW","DEPTH_LIMIT","NO_PROJECT_FRAME")})
            rows[mode+"-"+arm]=dict(cgroup_cpu_usec=m["total_observed_cpu_usec"],
                parent_cpu_ns=q["parent_process_cpu_ns"],profile=profile,
                R30_root_hits=stats["root_hits"],semantic_sha256=ref["semantic_sha256"])
    common=set.intersection(*(set(x) for x in distributions))
    ranked=sorted((dict(label=k,minimum_sample_share=min(d[k] for d in distributions),
                        maximum_sample_share=max(d[k] for d in distributions)) for k in common),
                  key=lambda x:x["minimum_sample_share"],reverse=True)
    overhead={m+"-"+a:rows[m+"-"+a]["cgroup_cpu_usec"]/rows[m+"-original"]["cgroup_cpu_usec"]-1
              for m in MODES for a in INTERVALS}
    put(out/"result.json",dict(status="R37_RESIDUAL_PARENT_OBSERVATION_COMPLETE",
        actual_R30_parent_subpath_runs=6,prior_R35_R36_NO_CHANGE_retained=True,
        rows=rows,cgroup_sampling_overhead_observed=overhead,
        stable_project_sample_ranking=ranked[:20],sample_shares_not_CPU_time_estimates=True,
        full_cycle_comparison="NO_DATA",all_106_semantic_members_exact=True,**FLAGS))
def final(repo,archive,commit,directory,tree,digest,out):
    p=candidate().prior();digest=digest.removeprefix("sha256:")
    need(sha(archive.read_bytes())==digest and rev(repo,commit+":"+directory)==tree,"zip_or_tree")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names)) and z.testzip() is None,"ZIP_CRC")
        receipt=json.loads(z.read("receipt.json"));need(set(receipt["files"])==set(names)-{"receipt.json"},"receipt_domain")
        fs={}
        for row in git(repo,"ls-tree","-r","-z",commit,"--",directory).split(b"\0"):
            if not row:continue
            meta,name=row.split(b"\t",1);mode,kind,oid=meta.decode().split();name=name.decode()
            need(kind=="blob" and mode in ("100644","100755") and name.startswith(directory+"/"),"git_member")
            n=name[len(directory)+1:];need(n not in fs and n in names,"member")
            b=z.read(n);need(blob(b)==oid and git(repo,"cat-file","blob",oid)==b
                 and (n=="receipt.json" or sha(b)==receipt["files"][n]),"exact:"+n)
            fs[n]=(mode,b)
        need(set(fs)==set(names) and p.tree_id(fs)==tree,"complete_subtree")
    put(out,dict(status="R37_UPLOADED_ZIP_PASS",zip_sha256=digest,zip_bytes=archive.stat().st_size,
        git_commit=commit,git_subtree=tree,exact_member_count=len(fs),crc_pass=True,
        all_git_zip_bytes_equal=True,reconstructed_subtree_equal=True,**FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="selftest":selftest(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(Path(a[0]).resolve())
    elif op=="final":final(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:6],Path(a[6]).resolve())
    else:raise ValueError("command")
