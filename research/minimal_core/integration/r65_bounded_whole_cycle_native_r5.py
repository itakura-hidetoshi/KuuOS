"""R65 R5: accelerate the actually observed R40 exact historical key path.
Retain all failed evidence, original R2 numerical/IPC oracle and R3 fault tests.
Same current file reads, SQLite locks, owner/time/resource/authority gates.
Protocol-4 restricted C encoding is an exact full-input key, not a digest;
validate its domain with the existing typed key on misses, reject custom reductions.
No pickle key is ever loaded. Optimize only syscall-adjacent monitor bookkeeping.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,importlib.util,io,json,os,pickle,pickletools,subprocess,sys,threading,time
from contextlib import contextmanager
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="e4b22c9c22a3a65cc2fc672518305cac8a80b2f2"
PARENT_TREE="1ff2e4b5607e7d67bf4eaed5597be9e2711c3616"
R4_TESTED="01e14f85fdc5338a898bd59dab5029a30454dab1"
R4_SOURCE="r65_bounded_whole_cycle_native_r4.py"
R4_BLOB="1d6276682d32aa52fcf377976f68bb2c56c17609"
R4_E=E+"central-core-native-r21-r65-r4-48926576143-1/"
R4_RECEIPT="03f288be60ddf502550c4868fad54512a3b44edc"
R4_RECEIPT_SHA="f861b3cfac149977d8c4d8908c40fee1bc7fc2fe1467eceef07a8a79abded41d"
R4_ZIP="42626a75e6f089cb0ff00f3d35869fa5c4f32c6dd00af07c422d07d4b5f18079"
R4_BOOT="a91d895f-c059-4e30-be4a-ea34fb83d4ba"
R4_RUNNER="GitHub Actions 1000448882"
METER_BLOB="7fcfc2cc20f27376f0feb7fff7b12341ff511351"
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

def stage(repo,r4,r3,r2,fixed,root,out,archive2,archive3,archive4):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R4_TESTED and rev(r4,"HEAD")==R4_TESTED and rev(repo,"HEAD:"+D+R4_SOURCE)==R4_BLOB,"r5_fixed_parent")
    prior=load(r4/D/R4_SOURCE,R4_BLOB,"r5_fixed_R4")
    prior.stage(r4,r3,r2,fixed,root,out,archive2,archive3)
    arc=load(root/D/R62_SOURCE,R62_BLOB,"r5_archive")
    r=arc.archive(repo,archive4,R4_E,PARENT,R4_RECEIPT,R4_ZIP,181);d=repo/R4_E
    need(h((d/"receipt.json").read_bytes())==R4_RECEIPT_SHA and r["status"]=="R65_R4_HOLD" and r["tested_head"]==R4_TESTED and r["run_id"]=="48926576143" and r["runner"]==R4_RUNNER and r["authority"] is r["execution_permission"] is r["production_activation"] is False,"r5_R4_receipt")
    need(boot()!=R4_BOOT and os.environ["RUNNER_NAME"]!=R4_RUNNER,"r5_distinct_R4_runner")
    c=read(d/"r65-cycle-normal.json");cr=d/"reexecution/replay/crash";old=read(cr/"r62-normal.json");failed=read(cr/"r65-r4-history-normal.json");hist=read(cr/"historical-reuse-normal.json");log=(d/"reexecution/replay/normal.log").read_text()
    need(c["boot"]==old["boot"]==failed["boot"]==R4_BOOT and c["total_cpu_usec"]==137967200 and c["total_cpu_usec"]==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["monitor_cpu_usec"]==1620662 and c["elapsed_ns"]==128980773990 and c["refusal"]=="WORKER_NONZERO" and c["exit_code"]==1 and c["drained"] is True and c["kill_issued"] is False,"r5_R4_cycle")
    need(old["total_cpu_usec"]==136161115 and old["supervisor_cpu_usec"]==6504341 and old["completion_unconfirmed"] is old["actual_service_sigkill"] is old["old_requests_refused"] is True,"r5_R4_old_budget")
    need(failed["audit_passed"] is False and failed["stats"]["calls"]==failed["stats"]["hits"]==0 and failed["stats"]["other_original_calls"]==8 and hist["stats"][1]["calls"]==4641 and hist["stats"][1]["hits"]==4634 and hist["stats"][1]["key_cpu_ns"]==4511954210,"r5_R4_path_obstruction")
    need("r4_no_actual_historical_rows_reuse" in log and "R62_unchanged_budget" in log and "whole_cycle_result:WORKER_NONZERO" in log and not (d/"r65-cycle-optimized.json").exists() and not (d/"result.json").exists() and not (d/"reexecution/replay/r63-continuity-normal.json").exists(),"r5_R4_no_completion")
    tests=key_selftest()
    put(out/"r65-r5-prior-R4-audit.json",dict(archive_members=181,archive_sha256=R4_ZIP,receipt_blob=R4_RECEIPT,receipt_sha256=R4_RECEIPT_SHA,exact_git_bytes=True,prior_boot=R4_BOOT,prior_runner=R4_RUNNER,prior_cycle_cpu_usec=c["total_cpu_usec"],prior_old_supervisor_cpu_usec=old["supervisor_cpu_usec"],prior_history_hits=0,prior_actual_replay_record_calls=4641,prior_R4_remains_failed=True,key_selftest=tests,**FLAGS))

class StrictPickler(pickle.Pickler):
    # Exact builtin dispatch uses the C implementation. Never call arbitrary
    # user-supplied reducers; protocol 4 also refuses PickleBuffer (protocol 5
    # can collapse it to bytes). No key bytes are ever unpickled.
    def reducer_override(self,obj):
        raise TypeError("r5_unsupported_key_type:"+type(obj).__name__)
def fast_key(value):
    stream=io.BytesIO();p=StrictPickler(stream,protocol=4)
    p.fast=True # no alias memo; equal ordered typed trees have equal encoding
    p.dump(value)
    return stream.getvalue()
SAFE_OPS=frozenset(("PROTO","FRAME","STOP","MARK","NONE","NEWTRUE","NEWFALSE",
    "BININT","BININT1","BININT2","LONG1","LONG4","BINFLOAT",
    "SHORT_BINUNICODE","BINUNICODE","BINUNICODE8","SHORT_BINBYTES","BINBYTES","BINBYTES8",
    "EMPTY_DICT","SETITEM","SETITEMS","EMPTY_LIST","APPEND","APPENDS",
    "EMPTY_TUPLE","TUPLE","TUPLE1","TUPLE2","TUPLE3"))
def verify_encoding(b):
    need(all(op.name in SAFE_OPS for op,_,_ in pickletools.genops(b)),"r5_nonstructural_key_opcode")
def key_selftest():
    pairs=[(True,1),(1,1.0),(-0.0,0.0),(b"x","x"),([1],(1,)),
        ({"a":1,"b":2},{"b":2,"a":1}),({"a":[True]},{"a":[1]}),
        ({"a":b"a"},{"a":b"b"}),(None,False)]
    for a,b in pairs:
        ka,kb=fast_key(a),fast_key(b);verify_encoding(ka);verify_encoding(kb)
        need(ka!=kb,"r5_typed_key_collision")
    class Custom:
        def __reduce__(self):raise RuntimeError("must not call reducer")
    class BytesSubclass(bytes):pass
    class DictSubclass(dict):pass
    unsupported=(Custom(),BytesSubclass(b"x"),DictSubclass(a=1),pickle.PickleBuffer(b"x"),bytearray(b"x"),memoryview(b"x"))
    for obj in unsupported:
        try:fast_key({"x":obj})
        except (TypeError,pickle.PicklingError,ValueError):pass
        else:raise ValueError("r5_unsupported_key_encoded")
    a=[1,{"x":b"v"}];need(fast_key([a,a])==fast_key([copy.deepcopy(a),copy.deepcopy(a)]),"r5_alias_only")
    return dict(typed_distinctions=len(pairs),unsupported_refused=len(unsupported),alias_independent=True,protocol=4,keys_never_unpickled=True)

def adapt_cache(module,root,records):
    original_init=module.Memo.__init__;original_install=module.install
    key_stats=dict(encoded=0,typed_misses=0,periodic_full_rechecks=0,unsupported=0)
    def init(m,label,fn,key,immutable,clone,bad):
        original_init(m,label,fn,key,immutable,clone,bad)
        if label!="terminal_read.replay_record":return
        cells=dict(zip(key.__code__.co_freevars,(c.cell_contents for c in key.__closure__)))
        need(set(cells)=={"tr","restore_record","replay_archive"},"r5_original_key_contract")
        tr=cells["tr"];restore=cells["restore_record"];replay=cells["replay_archive"]
        snapshots={}
        def exact(rec):
            if type(rec) is not dict or tr.r22.restore is not restore or tr.r22.replay_archive is not replay:return None
            try:b=fast_key(rec)
            except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):
                key_stats["unsupported"]+=1;return None
            key_stats["encoded"]+=1
            # Original domain check on every miss; never assume a new encoding
            # represents an admitted input. No digest-only comparison.
            if b not in m.cache:
                old=key(rec);key_stats["typed_misses"]+=1
                if old is None:return None
                verify_encoding(b)
                if len(snapshots)<128:snapshots[b]=old
            elif key_stats["encoded"]%512==0:
                old=key(rec)
                need(b in snapshots and old==snapshots[b],"r5_full_typed_recheck")
                key_stats["periodic_full_rechecks"]+=1
            return b
        m.key=exact
    module.Memo.__init__=init
    @contextmanager
    def installed(p):
        need(Path(p).resolve()==root,"r5_root")
        with original_install(p) as memos:
            original_exception=False
            try:yield memos
            except BaseException:
                original_exception=True
                raise
            finally:
                m=next(x for x in memos if x.label=="terminal_read.replay_record")
                a=dict(actual=m.metrics(),key_stats=dict(key_stats),original_worker_exception=original_exception)
                try:
                    a["audit"]=m.audit()
                    need(a["actual"]["hits"]>0 and a["key_stats"]["periodic_full_rechecks"]>0,"r5_no_observed_fast_reuse")
                    a["audit_passed"]=True
                except BaseException as exc:
                    a["audit_passed"]=False;a["audit_error"]=repr(exc);records.append(a)
                    if not original_exception:raise
                else:records.append(a)
    module.install=installed

@contextmanager
def observe_actual_cache(root,records):
    target=(root/D/R40_SOURCE).resolve()
    old=importlib.util.spec_from_file_location
    def spec(name,location=None,*a,**kw):
        s=old(name,location,*a,**kw)
        if location is not None and Path(location).resolve()==target:
            need(blob(target.read_bytes())==R40_BLOB,"r5_original_R40_pin")
            run=s.loader.exec_module
            def execute(m):
                run(m);adapt_cache(m,root,records)
            s.loader.exec_module=execute
        return s
    importlib.util.spec_from_file_location=spec
    try:yield
    finally:importlib.util.spec_from_file_location=old

def worker(kind,repo,root,out,mode,*args):
    need(kind in ("old","fresh") and mode in MODES and os.geteuid()>0 and repo==root and bool(sys.flags.optimize)==(mode=="optimized"),"r5_worker_scope")
    if kind=="old":m=load(root/D/R60_SOURCE,R60_BLOB,"r5_old_worker")
    else:m=load(root.parent/"r64-fixed"/D/R64_SOURCE,R64_BLOB,"r5_fresh_worker")
    records=[];original_exception=False;tests=key_selftest()
    try:
        with observe_actual_cache(root,records):m.worker(repo,root,out,mode,*args)
    except BaseException:
        original_exception=True;raise
    finally:
        report=dict(kind=kind,mode=mode,boot=boot(),pid=os.getpid(),candidate_blob=blob(HERE.read_bytes()),scope="only_pinned_R40_terminal_read_replay_record_key",current_sqlite_reads_locks_meta_cached=False,current_worker_clock_resource_authority_cached=False,cache_shared_across_invocations=False,canonical_source_modified=False,original_worker_exception=original_exception,key_selftest=tests,records=records,audit_passed=len(records)==1 and records[0]["audit_passed"] is True,**FLAGS)
        put(out/("r65-r5-history-"+mode+".json"),report)
        if not original_exception:need(report["audit_passed"],"r5_actual_path_audit")

def fast_table(g,path):
    # Same textual parser and duplicate/decimal checks, but avoid Path.open
    # and repeated Path construction. Every call still reads the kernel file.
    rows={}
    with open(path,"r") as f:
        for line in f.read().splitlines():
            k,v=line.split();g["need"](k not in rows and v.isdecimal(),"r37_counter_domain");rows[k]=int(v)
    return rows
def optimize_meter(fn,root):
    g=fn.__globals__;p=Path(fn.__code__.co_filename).resolve()
    need(p==(root/D/"r37_whole_worker_observation.py").resolve() and blob(p.read_bytes())==METER_BLOB,"r5_meter_pin")
    original_identity=g["identity"];original_sample=g["sample"];original_table=g["table"]
    def identity(pid):
        prefix="/proc/"+str(pid)+"/"
        with open(prefix+"stat","r") as f:stat=f.read().rsplit(")",1)[1].split()
        with open(prefix+"cgroup","r") as f:group=f.read().strip()
        with open(prefix+"cmdline","rb") as f:argv=g["h"](f.read())
        return dict(pid=pid,start_ticks=int(stat[19]),ppid=int(stat[1]),cgroup=group,argv_sha256=argv)
    def sample(group,identities,rootpid):
        with open(str(group)+"/cgroup.procs","r") as f:pids=f.read().split()
        expected="0::/"+group.name
        for value in pids:
            pid=int(value)
            try:row=identity(pid)
            except (FileNotFoundError,ProcessLookupError):continue
            g["need"](row["cgroup"]==expected,"r37_membership_mismatch")
            key=(pid,row["start_ticks"])
            if key not in identities or pid!=rootpid:identities[key]=row
    def table(path):return fast_table(g,path)
    # Compare both actual readers on the stable supervisor subject and same
    # immutable /proc/self status path before replacing bookkeeping functions.
    pid=os.getpid()
    need(identity(pid)==original_identity(pid),"r5_identity_reader_equivalence")
    g["identity"]=identity;g["sample"]=sample;g["table"]=table
    # Original observation loop, 20ms interval, counters, process identity and
    # cgroup kill/drain logic remain unchanged. No observation is memoized.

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
                        optimize_meter(original_observation,root)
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
                    optimize_meter(original,root)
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
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE,"r5_final_parent")
    v=r2_at(r2);p=read(out/"r65-r4-prior-R3-audit.json");p4=read(out/"r65-r5-prior-R4-audit.json");f=read(out/"r65-r3-fault-preflight.json")
    need(p["exact_git_bytes"] is p["prior_R3_remains_failed"] is p4["exact_git_bytes"] is p4["prior_R4_remains_failed"] is True and p["archive_members"]==306 and p4["archive_members"]==181 and p["prior_boot"]!=boot() and p4["prior_boot"]!=boot() and f["boot"]==boot() and f["actual_fault_refusals"]==3,"r5_final_prior")
    r3=r3_at(r2.parent/"r65-r3-fixed");r3.fixed_check(r2.parent/"r65-r3-fixed",r2,fixed,root)
    for name,x in f["faults"].items():need(x["cycle_blob"]==blob((out/("r65-cycle-"+name+".json")).read_bytes()),"r5_fault_bytes")
    reports={}
    for mode in MODES:
        c=read(out/("r65-cycle-"+mode+".json"));need(all(x["end_ns"]<=c["start_ns"] for x in f["faults"].values()),"r5_faults_before_cycle")
        for kind,sub in (("old","crash"),("fresh","fresh")):
            d=out/"reexecution/replay"/sub;q=d/("r65-r5-history-"+mode+".json");a=read(q)
            identity=read(d/("r62-"+mode+".json"))["cgroup"]["root_identity"] if kind=="old" else read(d/("cgroup-"+mode+".json"))["root_identity"]
            need(a["kind"]==kind and a["mode"]==mode and a["boot"]==boot() and a["pid"]==identity["pid"] and a["candidate_blob"]==blob(HERE.read_bytes()) and a["audit_passed"] is True and a["current_sqlite_reads_locks_meta_cached"] is a["current_worker_clock_resource_authority_cached"] is a["cache_shared_across_invocations"] is a["canonical_source_modified"] is False,"r5_history_report_binding")
            z=a["records"][0];s=z["audit"];k=z["key_stats"]
            need(z["audit_passed"] is True and z["actual"]["hits"]>0 and k["periodic_full_rechecks"]>0 and all(s[x] is True for x in ("exact_original_recheck","changed_input_refused","failed_result_not_cached","immutable_bytes_or_fresh_copy")) and a["key_selftest"]==key_selftest(),"r5_full_history_audit")
            reports[kind+"-"+mode]=dict(sha256=h(q.read_bytes()),stats=z)
    # Exact original R2 resource / R64 raw-wire oracle remains mandatory.
    v.finish(r2,fixed,root,out);r=read(out/"result.json")
    need(r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==2 and r["actual_nested_fault_refusals"]==3 and r["old_completion_receipts"]==0 and r["actual_stale_request_refusals"]==r["actual_new_completed_operations"]==2 and r["independent_runner_certified"] is False,"r5_exact_cycle_oracle")
    put(out/"r65-r5-result.json",dict(r,status="R65_R5_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS",prior_failure_members=790,prior_R4_failure_members=181,prior_R4_obstructions_revalidated=True,cache_scope="pinned_R40_historical_replay_record_key_only",worker_history_reports=reports,worker_entrypoint_changed=True,canonical_source_unchanged=True,execution_implementation_unchanged=False,faults_preceded_live_cycles=True,R2_oracle_blob=R2_BLOB,R2_oracle_result_sha256=h((out/"result.json").read_bytes()),universal_runner_feasibility=False))
    print(raw(read(out/"r65-r5-result.json")).decode(),flush=True)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="fault-preflight":fault_preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("outer","inner"):cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="worker":worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    else:raise ValueError("command")
