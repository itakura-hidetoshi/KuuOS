"""R65 R4: exact historical reconstruction reuse within each metered worker.
Retain R2 resource observer, R3 faults, R64 wire semantics, and all failed evidence.
No live gate or SQLite read, lock, metadata check, authority, or clock is cached.
Research candidate only. Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,json,os,pickle,subprocess,sys,threading,time
from contextlib import contextmanager
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="583a59c80b487d703a5818b10ce22a5ce617894f"
PARENT_TREE="2d83ccda25d51b97aa93c771f9e64175461c1eb7"
R3_TESTED="72510e08f936b67c8c8a66571576b1913bc17223"
R3_SOURCE="r65_bounded_whole_cycle_native_r3.py"
R3_BLOB="6d02f84899f46bc2704bc6fa41c02b0d3763b113"
R3_E=E+"central-core-native-r21-r65-r3-48914197176-1/"
R3_RECEIPT="bf51caaa9b00c4e352eb597a45931aa620ac30cb"
R3_RECEIPT_SHA="3c6d97c9e43ce97f477de860d214ea31a8972aa0de1a6e6ba06112e37e1eacfd"
R3_ZIP="80218b444c9414e31d67cf29a2255cd35484394edc5ae220590742b7883d0d4e"
R3_BOOT="4dda51fa-fa9b-4afa-a6e1-4c34e91ea70a"
R3_RUNNER="GitHub Actions 1000448865"
R2_TESTED="c3b62c8234866c3c432b006294d568510e51b0a6"
R2_SOURCE="r65_bounded_whole_cycle_native_r2.py"
R2_BLOB="cf7641f9a12b6aa7e7a417dff5f99b018c0f5717"
R64_SOURCE="r64_live_stale_request_rejection.py"
R64_BLOB="5b0f3a3d7725a45ea3b67743595f1f2ca6c5edcc"
R62_SOURCE="r62_live_native_service_crash_reentry_independent.py"
R62_BLOB="cfa1555b5237be26481845662cf686f54a658a47"
R60_SOURCE="r60_scoped_native_read_execution.py"
R60_BLOB="b52baba9f8410145779ee03bc25785b993f44bb1"
R40_SOURCE="r40_exact_historical_decode_reuse.py"
R40_BLOB="465786849f520def39f9f8054ac9c9ef6428f13b"
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,current_native_execution_eligibility="HOLD")
MODES=("normal","optimized")
HERE=Path(__file__).resolve()

def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def read(p):return json.loads(p.read_bytes())
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(p,*a):return subprocess.check_output(["git","-C",str(p),*a])
def rev(p,r):return git(p,"rev-parse",r).decode().strip()
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,sha,name):
    need(p.is_file() and not p.is_symlink() and blob(p.read_bytes())==sha,"r4_source:"+str(p))
    spec=importlib.util.spec_from_file_location(name,p)
    m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def r2_at(p):
    return load(p/D/R2_SOURCE,R2_BLOB,"r4_exact_R2")
def r3_at(p):
    return load(p/D/R3_SOURCE,R3_BLOB,"r4_exact_R3")

def stage(repo,r3,r2,fixed,root,out,archive2,archive3):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R3_TESTED and rev(r3,"HEAD")==R3_TESTED and rev(r2,"HEAD")==R2_TESTED,"r4_fixed_parent")
    need(rev(repo,"HEAD:"+D+R3_SOURCE)==R3_BLOB,"r4_R3_preserved")
    r3_at(r3).stage(r3,r2,fixed,root,out,archive2)
    arc=load(root/D/R62_SOURCE,R62_BLOB,"r4_archive")
    r=arc.archive(repo,archive3,R3_E,PARENT,R3_RECEIPT,R3_ZIP,306)
    d=repo/R3_E
    need(h((d/"receipt.json").read_bytes())==R3_RECEIPT_SHA and r["status"]=="R65_R3_HOLD" and r["tested_head"]==R3_TESTED and r["run_id"]=="48914197176" and r["runner"]==R3_RUNNER and r["authority"] is r["execution_permission"] is r["production_activation"] is False,"r4_R3_receipt")
    need(boot()!=R3_BOOT and os.environ["RUNNER_NAME"]!=R3_RUNNER,"r4_distinct_R3_runner")
    c=read(d/"r65-cycle-normal.json");old=read(d/"reexecution/replay/crash/r62-normal.json");pre=read(d/"r65-r3-fault-preflight.json")
    need(c["boot"]==old["boot"]==pre["boot"]==R3_BOOT and c["total_cpu_usec"]==180024285 and c["total_cpu_usec"]==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["monitor_cpu_usec"]==1396506 and c["elapsed_ns"]==176355864240 and c["refusal"]=="CPU_BUDGET" and c["exit_code"]==-9 and c["drained"] is c["kill_issued"] is True,"r4_R3_budget")
    need(old["total_cpu_usec"]==94934643 and old["completion_unconfirmed"] is old["actual_service_sigkill"] is old["old_requests_refused"] is True and pre["actual_fault_refusals"]==3,"r4_R3_partial")
    fr=d/"reexecution/replay/fresh/r53-normal"
    need((fr/"r59-use-07.json").is_file() and not (fr/"r59-use-08.json").exists() and not (fr/"r60-execution-use.json").exists() and not (d/"r65-inner-terminal-normal.json").exists() and not (d/"r65-cycle-optimized.json").exists() and not (d/"result.json").exists(),"r4_R3_no_completion")
    hist=read(d/"reexecution/replay/crash/historical-reuse-normal.json")
    need(hist["complete"] is False and hist["stats"][0]["calls"]==35139 and hist["stats"][0]["hits"]==35114 and hist["stats"][1]["calls"]==4641 and hist["stats"][1]["hits"]==4634 and hist["stats"][1]["key_cpu_ns"]==3260665821,"r4_R3_history_cost")
    put(out/"r65-r4-prior-R3-audit.json",dict(archive_members=306,archive_sha256=R3_ZIP,receipt_blob=R3_RECEIPT,receipt_sha256=R3_RECEIPT_SHA,exact_git_bytes=True,prior_boot=R3_BOOT,prior_runner=R3_RUNNER,prior_total_cpu_usec=c["total_cpu_usec"],prior_old_cpu_usec=old["total_cpu_usec"],prior_last_stage=7,prior_completion_unconfirmed=True,prior_faults=3,prior_R3_remains_failed=True,**FLAGS))

class HistoricalRows:
    """Memoize only the pure call inside the pinned historical checked generator.
    Every key uses a typed, ordered, complete tree; a hash collision cannot hit.
    Cache payloads are internally generated, never read from another process.
    """
    def __init__(self,tr,freeze):
        self.tr=tr;self.core=tr.core;self.freeze=freeze
        self.fn=self.core.replay_rows
        self.code=tr.TerminalReadBoundary.checked.__wrapped__.__code__
        self.helpers=tuple((n,getattr(self.core,n)) for n in ("initial","authenticate","step","require","tag","seal","h"))
        self.owner=(os.getpid(),threading.get_ident())
        self.cache={};self.first=None;self.calls=0;self.hits=0;self.misses=0
        self.bypasses=0;self.other_calls=0;self.key_ns=0;self.original_ns=0;self.decode_ns=0
        need(freeze(True)!=freeze(1) and freeze(b"x")!=freeze("x") and freeze([1])!=freeze((1,)) and freeze(-0.0)!=freeze(0.0) and freeze({"a":1,"b":2})!=freeze({"b":2,"a":1}),"r4_exact_type_key")
    def key(self,args):
        try:return self.freeze((args,self.core.ROLES))
        except TypeError:return None
    def reuse(self,*args):
        self.calls+=1;t=time.process_time_ns();k=self.key(args);self.key_ns+=time.process_time_ns()-t
        if k is None:
            self.bypasses+=1;return self.fn(*args)
        if k in self.cache:
            self.hits+=1;t=time.process_time_ns();v=pickle.loads(self.cache[k]);self.decode_ns+=time.process_time_ns()-t
            return v
        if len(self.cache)>=32:
            self.bypasses+=1;return self.fn(*args)
        self.misses+=1;t=time.process_time_ns();v=self.fn(*args);self.original_ns+=time.process_time_ns()-t
        need(self.key(args)==k,"r4_historical_input_mutation")
        if not (type(v) is tuple and len(v)==4 and type(v[0]) is dict and v[0].get("phase")=="GRAVE" and v[1]==args[5]):
            return v
        self.cache[k]=pickle.dumps(v,protocol=5)
        if self.first is None:self.first=copy.deepcopy(args)
        return pickle.loads(self.cache[k])
    def wrapper(self,*args,**kwargs):
        f=sys._getframe(1)
        try:
            scope=(f.f_code is self.code and (os.getpid(),threading.get_ident())==self.owner and not kwargs and len(args)==6 and type(args[0]) is dict and type(args[1]) is dict and type(args[2]) is str and type(args[3]) is dict and type(args[4]) is list and type(args[5]) is str and f.f_locals.get("rows") is args[4] and f.f_locals.get("rec",{}).get("mode")=="new" and f.f_locals["rec"]["tip"]==args[5] and all(getattr(self.core,n) is v for n,v in self.helpers))
        finally:del f
        if not scope:
            self.other_calls+=1;return self.fn(*args,**kwargs)
        return self.reuse(*args)
    def metrics(self):
        return dict(calls=self.calls,hits=self.hits,misses=self.misses,bypasses=self.bypasses,other_original_calls=self.other_calls,entries=len(self.cache),key_cpu_ns=self.key_ns,original_cpu_ns=self.original_ns,hit_decode_cpu_ns=self.decode_ns)
    def audit(self):
        actual=self.metrics()
        need(self.first is not None and actual["hits"]>0 and actual["entries"]>0,"r4_no_actual_historical_rows_reuse")
        a=self.first;v=self.fn(*a);x=self.reuse(*a);y=self.reuse(*a)
        need(self.freeze(v)==self.freeze(x)==self.freeze(y) and x is not y and x[0] is not y[0] and x[3] is not y[3],"r4_exact_original")
        x[0]["phase"]="MUTATION_FIXTURE";x[3].clear()
        need(self.freeze(self.reuse(*a))==self.freeze(v),"r4_mutable_result_pollution")
        b=list(copy.deepcopy(a));rows=b[4]
        need(bool(rows),"r4_empty_historical_rows")
        row=list(rows[0]);row[2]+=b" ";rows[0]=tuple(row);bad=tuple(b)
        need(self.key(bad)!=self.key(a),"r4_changed_raw_key")
        n=len(self.cache);errors=[]
        for fn in (self.fn,self.reuse):
            try:fn(*bad)
            except ValueError as exc:errors.append((type(exc).__name__,str(exc)))
            else:raise ValueError("r4_modified_history_open")
        need(len(errors)==2 and errors[0]==errors[1] and len(self.cache)==n,"r4_failed_result_cached")
        for i in (0,1,2,3,5):
            b=list(copy.deepcopy(a))
            if type(b[i]) is dict:b[i]["r4_changed_fixture"]=True
            else:b[i]+="x"
            need(self.key(tuple(b))!=self.key(a),"r4_missing_input_field:"+str(i))
        return dict(actual,exact_original_recheck=True,typed_complete_key=True,changed_input_refused=True,failed_result_not_cached=True,mutable_result_isolated=True,changed_fields_distinguished=6,refusal=errors[0][1])

@contextmanager
def install(root):
    setup=load(root/D/"r38_native_clock_sandbox.py","3f93f839bcaf958271db66593d315cfb2812ca70","r4_bootstrap")
    setup.setup(root)
    import terminal_read as tr
    c=tr.core
    for m,p in ((tr,"a98d3a45974c503e73422b000c701b77ae1f207c"),(c,"2724d61bf605936d6fed48715a5c9215791dc265"),(c.codec,"2bb836f8c4970adc56c27d18b465452046af6093"),(tr.r22,"35a6230a7609af6a41a752a23166ef67fa2016f9")):
        f=Path(m.__file__).resolve()
        need(f.is_relative_to(root.resolve()) and blob(f.read_bytes())==p,"r4_historical_module_pin:"+m.__name__)
    cache=load(root/D/R40_SOURCE,R40_BLOB,"r4_frozen_tree")
    memo=HistoricalRows(tr,cache.freeze)
    c.replay_rows=memo.wrapper
    try:yield memo
    finally:c.replay_rows=memo.fn;memo.cache.clear()

def worker(kind,repo,root,out,mode,*args):
    need(kind in ("old","fresh") and mode in MODES and os.geteuid()>0 and repo==root and bool(sys.flags.optimize)==(mode=="optimized"),"r4_worker_scope")
    if kind=="old":m=load(root/D/R60_SOURCE,R60_BLOB,"r4_old_worker")
    else:m=load(root.parent/"r64-fixed"/D/R64_SOURCE,R64_BLOB,"r4_fresh_worker")
    with install(root) as memo:
        try:m.worker(repo,root,out,mode,*args)
        finally:
            report=dict(kind=kind,mode=mode,boot=boot(),pid=os.getpid(),candidate_blob=blob(HERE.read_bytes()),scope="only_pinned_historical_checked_replay_rows",current_sqlite_reads_locks_meta_cached=False,current_worker_clock_resource_authority_cached=False,cache_shared_across_invocations=False,canonical_source_modified=False,**FLAGS)
            try:report["stats"]=memo.audit();report["audit_passed"]=True
            except BaseException:
                report["stats"]=memo.metrics();report["audit_passed"]=False
                put(out/("r65-r4-history-"+mode+".json"),report)
                raise
            put(out/("r65-r4-history-"+mode+".json"),report)

def redirect(argv,expected,kind):
    target=str(expected.resolve())
    need(argv.count(target)==1,"r4_exact_worker_entrypoint")
    i=argv.index(target)
    need(argv[i+1]=="worker","r4_worker_entrypoint_operation")
    argv[i:i+2]=[str(HERE),"worker",kind]

def install_cycle(r,fixed,root):
    # Only the metered Python worker entrypoint changes. The exact R62 and R64
    # supervisors, services, protocol handlers, meter and observations run.
    original_load=r.load
    def load_r64(path,sha,name):
        m=original_load(path,sha,name)
        if name!="r63_fixed_run_contract":return m
        original_bound=m.bound
        def bound(path0,sha0,name0):
            x=original_bound(path0,sha0,name0)
            if name0=="r62_fixed_run":
                need(sha0==R62_BLOB,"r4_R62_pin")
                original_source=x.get_source
                def source(root0,n):
                    a=original_source(root0,n)
                    if n=="r37_whole_worker_observation.py":
                        original_observation=a.observation
                        def observation(uid,gid,argv,cwd,home,limits):
                            redirect(argv,root/D/R60_SOURCE,"old")
                            return original_observation(uid,gid,argv,cwd,home,limits)
                        a.observation=observation
                    return a
                x.get_source=source
            elif name0=="r60_canonical_fresh":
                need(sha0==R60_BLOB,"r4_R60_pin")
                original_observed=x.observed
                def observed(repo,out,mode,original,uid,gid,args,cwd,home,limits):
                    def observation(uid0,gid0,argv,cwd0,home0,limits0):
                        redirect(argv,fixed/D/R64_SOURCE,"fresh")
                        return original(uid0,gid0,argv,cwd0,home0,limits0)
                    return original_observed(repo,out,mode,observation,uid,gid,args,cwd,home,limits)
                x.observed=observed
            return x
        m.bound=bound;return m
    r.load=load_r64

def cycle(op,fixed,root,out,mode,uid,gid,*args):
    r2=fixed.parent/"r65-r2-fixed"
    need(rev(r2,"HEAD")==R2_TESTED,"r4_R2_fixed")
    v=r2_at(r2)
    need((v.CPU,v.WALL,v.SUP,v.SERVICE,v.POLL)==(180000000,240000000000,5000000,10000000,.02),"r4_policy")
    # Preserve R2's outer execve/cgroup logic, but enter this new candidate.
    v.__file__=str(HERE)
    if op=="outer":v.outer(fixed,root,out,mode,uid,gid,*args)
    else:
        original_load=v.load
        def loader(path,sha,name):
            r=original_load(path,sha,name)
            if name=="exact_r64_cycle":
                need(sha==R64_BLOB,"r4_R64_pin");install_cycle(r,fixed,root)
            return r
        v.load=loader
        v.inner(fixed,root,out,mode,uid,gid,args[0],args[1],int(args[2]))

def fault_preflight(r2,out):
    r3_at(r2.parent/"r65-r3-fixed").fault_preflight(r2,out)

def finish(repo,r2,fixed,root,out):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE,"r4_final_parent")
    v=r2_at(r2);p=read(out/"r65-r4-prior-R3-audit.json");f=read(out/"r65-r3-fault-preflight.json")
    need(p["exact_git_bytes"] is p["prior_R3_remains_failed"] is True and p["archive_members"]==306 and p["prior_boot"]!=boot() and p["prior_runner"]!=os.environ["RUNNER_NAME"] and f["boot"]==boot() and f["actual_fault_refusals"]==3,"r4_final_prior")
    r3=r3_at(r2.parent/"r65-r3-fixed")
    r3.fixed_check(r2.parent/"r65-r3-fixed",r2,fixed,root)
    for name,x in f["faults"].items():
        need(x["cycle_blob"]==blob((out/("r65-cycle-"+name+".json")).read_bytes()),"r4_fault_bytes")
    reports={}
    for mode in MODES:
        c=read(out/("r65-cycle-"+mode+".json"))
        need(all(x["end_ns"]<=c["start_ns"] for x in f["faults"].values()),"r4_faults_before_cycle")
        for kind,sub in (("old","crash"),("fresh","fresh")):
            d=out/"reexecution/replay"/sub
            q=d/("r65-r4-history-"+mode+".json");a=read(q);s=a["stats"]
            identity=read(d/("r62-"+mode+".json"))["cgroup"]["root_identity"] if kind=="old" else read(d/("cgroup-"+mode+".json"))["root_identity"]
            need(a["kind"]==kind and a["mode"]==mode and a["boot"]==boot() and a["pid"]==identity["pid"] and a["candidate_blob"]==blob(HERE.read_bytes()) and a["audit_passed"] is True and a["current_sqlite_reads_locks_meta_cached"] is a["current_worker_clock_resource_authority_cached"] is a["cache_shared_across_invocations"] is a["canonical_source_modified"] is False,"r4_historical_report_binding")
            need(s["hits"]>0 and s["entries"]>0 and all(s[k] is True for k in ("exact_original_recheck","typed_complete_key","changed_input_refused","failed_result_not_cached","mutable_result_isolated")) and s["changed_fields_distinguished"]==6,"r4_exact_history_audit")
            reports[kind+"-"+mode]=dict(sha256=h(q.read_bytes()),stats=s)
    # Use the original R2 final verifier, including the independent R64 raw-wire
    # oracle, for the unchanged numerical and semantic conditions.
    v.finish(r2,fixed,root,out)
    r=read(out/"result.json")
    need(r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==2 and r["actual_nested_fault_refusals"]==3 and r["old_completion_receipts"]==0 and r["actual_stale_request_refusals"]==r["actual_new_completed_operations"]==2 and r["independent_runner_certified"] is False,"r4_exact_cycle_oracle")
    put(out/"r65-r4-result.json",dict(r,status="R65_R4_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS",prior_failure_members=609,prior_R3_failure_members=306,prior_R3_budget_kill_revalidated=True,cache_scope="historical_checked_only",worker_history_reports=reports,worker_entrypoint_changed=True,canonical_source_unchanged=True,execution_implementation_unchanged=False,faults_preceded_live_cycles=True,R2_oracle_blob=R2_BLOB,R2_oracle_result_sha256=h((out/"result.json").read_bytes()),universal_runner_feasibility=False))
    print(raw(read(out/"r65-r4-result.json")).decode(),flush=True)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="fault-preflight":fault_preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("outer","inner"):cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="worker":worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    else:raise ValueError("command")
