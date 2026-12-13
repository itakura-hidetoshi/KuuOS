"""R23: owner-local exact key workspace; original cross-site Shared algorithm.
All key bytes recomputed. No result or validation cache added, no key unpickled.
Finite actual archived constructor/replay trace, not a Native chronological trace.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from collections import Counter
from contextlib import contextmanager
import copy,hashlib,importlib.util,io,json,os,pickle,statistics,subprocess,sys,tempfile,threading,time,types,zipfile
from pathlib import Path

HERE=Path(__file__).resolve()
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
R6_PATH="research/minimal_core/integration/r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
R8_FILE="r66_r8_overlap_aware_self_organization.py"
R8_BLOB="569462266c2f0b9c665366a324bb8e5bc404bdcf"
SELECTOR_FILE="r66_r17_r11_serializer_selection.py"
SELECTOR_BLOB="3640ea8a551f888c4424d648c6cf9145dce1355f"
R21_FILE="r66_r17_r21_exact_state_clone.py"
R21_BLOB="557c6430bcc56bf7d4a7a26ee576d55d9f02b428"
MODEL_FILE="r66_r17_r15_active_experiment_model.py"
MODEL_BLOB="180d848f60aa26ac81f1ffda6cd7d06e597a856f"
SITES={"research/minimal_core/r23/memory_image.py":"558ea0c5707d87ec90b36b8e6944f6f909f1cfce",
       "research/minimal_core/r3/typed_handoff_adapter.py":"2bb836f8c4970adc56c27d18b465452046af6093",
       "research/minimal_core/r33_r3/bound_archive.py":"d7d6f9d57e137c7df95295cef59a5a909a850bc2"}
CAP=44*1024*1024
ENTRIES=448
MINIMUM=128
KEY_MAX=1024*1024
TRACE_LIMIT=16000
TRACE_ACCOUNTED_CAP=48*1024*1024
ROUNDS=6
REPEATS=4
MODES=("normal","optimized")
ORDERS=("observed","reversed")
ARMS=("control","candidate")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    native_cycle_executed=False,native_cycle_adoption=False,full_original_native_oracle_completed=False,
    headroom_135_certified=False,active_now=False,future_only=True,current_reads_skipped=False,
    qualification_results_cached=False,extra_result_cache_entries=0)
def need(ok,why):
    if not ok:raise ValueError("r23_workspace:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def file(p):
    need(p.is_file() and not p.is_symlink() and p.resolve()==p,"file:"+p.name)
    return p.read_bytes()
def read(p):return json.loads(file(p))
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def git(root,*args):return subprocess.check_output(["git","-C",str(root),*args])
def boot():return Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def load(p,pin,name):
    b=file(p);need(blob(b)==pin,"source:"+p.name)
    spec=importlib.util.spec_from_file_location(name,p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m
    exec(compile(b,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize),vars(m));return m
def helper(name,pin):return load(HERE.with_name(name),pin,"r23_"+name[:-3])
def codes(b,path):
    def descend(c):
        yield c
        for v in c.co_consts:
            if type(v) is types.CodeType:yield from descend(v)
    return {x.co_qualname:x for x in descend(compile(b,str(path),"exec",dont_inherit=True,optimize=sys.flags.optimize))}

class Workspace:
    """One temporary C Pickler and BytesIO per owner and invocation.
    No previous key or input is returned from a retained result.
    On failure/oversize discard the entire workspace; no reuse of failed state.
    """
    def __init__(self,r6):
        self.r6=r6;self.path=Path(r6.__file__).resolve();self.data=file(self.path)
        need(blob(self.data)==R6_BLOB,"R6_source")
        self.owner=(os.getpid(),threading.get_ident())
        self.original=r6.fast_key;self.cls=r6.StrictPickler
        self.reducer=self.cls.reducer_override
        cs=codes(self.data,self.path)
        need(self.original.__code__==cs["fast_key"]
             and self.original.__globals__ is vars(r6)
             and self.reducer.__code__==cs["StrictPickler.reducer_override"]
             and self.reducer.__globals__ is vars(r6)
             and self.cls.__bases__==(pickle.Pickler,) and r6.io is io and r6.pickle is pickle,"original_key_binding")
        self.key_code=self.original.__code__;self.reducer_code=self.reducer.__code__
        self.io=io.BytesIO;self.pickler_type=pickle.Pickler
        self.stream=self.pickler=None;self.busy=False;self.active=False
        self.calls=self.completed=self.errors=self.allocations=self.oversize=self.foreign=self.reentrant=0
        self.hook=self.encode
    def guard(self,expected):
        need((os.getpid(),threading.get_ident())==self.owner and not self.busy
             and self.r6.fast_key is expected and file(self.path)==self.data
             and self.original.__code__ is self.key_code and self.r6.StrictPickler is self.cls
             and self.cls.reducer_override is self.reducer and self.reducer.__code__ is self.reducer_code
             and io.BytesIO is self.io and pickle.Pickler is self.pickler_type
             and self.r6.io is io and self.r6.pickle is pickle,"owner_source_and_callable")
        if self.stream is not None:
            need(self.pickler is not None and self.pickler.fast is not False
                 and self.stream.tell()==0 and len(self.stream.getbuffer())==0
                 and self.pickler.memo.copy()=={},"empty_workspace_boundary")
        else:need(self.pickler is None,"discarded_workspace")
    def allocate(self):
        need(self.stream is None and self.pickler is None,"one_workspace")
        self.stream=self.io()
        self.pickler=self.cls(self.stream,protocol=4);self.pickler.fast=True
        self.allocations+=1
    def discard(self):
        self.pickler=None;self.stream=None
    def encode(self,value):
        if (os.getpid(),threading.get_ident())!=self.owner:
            # No access to or change of owner workspace from a foreign thread.
            return self.original(value)
        if not self.active or self.busy:
            return self.original(value)
        need(self.r6.fast_key is self.hook and self.r6.StrictPickler is self.cls
             and self.original.__code__ is self.key_code and self.cls.reducer_override is self.reducer
             and self.reducer.__code__ is self.reducer_code and io.BytesIO is self.io
             and pickle.Pickler is self.pickler_type,"live_key_contract")
        self.calls+=1;self.busy=True
        try:
            if self.stream is None:self.allocate()
            # All bytes produced again by the same pinned strict Pickler.
            need(self.pickler.fast==1,"fast_no_alias_memo")
            self.pickler.dump(value)
            result=self.stream.getvalue()
            need(type(result) is bytes,"immutable_full_key")
            if len(result)>KEY_MAX:
                self.oversize+=1;self.discard()
            else:
                self.pickler.clear_memo()
                self.stream.seek(0);self.stream.truncate(0)
            self.completed+=1
            return result
        except BaseException:
            self.errors+=1;self.discard();raise
        finally:self.busy=False
    @contextmanager
    def installed(self):
        need(not self.active,"fresh_binding");self.guard(self.original)
        self.r6.fast_key=self.hook;self.active=True
        try:
            self.guard(self.hook);yield self
            self.guard(self.hook)
        finally:
            try:need(self.r6.fast_key is self.hook,"owned_slot_not_replaced")
            finally:
                if self.r6.fast_key is self.hook:self.r6.fast_key=self.original
                self.active=False;self.discard()
        self.guard(self.original)
    def report(self):
        self.guard(self.hook if self.active else self.original)
        need(self.calls==self.completed+self.errors and self.allocations<=self.calls,"call_accounting")
        return dict(calls=self.calls,completed=self.completed,errors=self.errors,allocations=self.allocations,
            oversize_discarded=self.oversize,active=self.active,workspace_present=self.stream is not None,
            empty_output_stream_and_python_memo=True,full_key_recomputed=True,keys_unpickled=False,
            previous_input_or_result_cache_added=False,hidden_C_allocator_memory_bound_proved=False)

def outcome(fn,*args):
    try:return ("return",fn(*args))
    except Exception as e:return ("raise",type(e).__name__,str(e))
def trace_pin(events):
    h=hashlib.sha256()
    for site,key in events:
        s=site.encode();h.update(len(s).to_bytes(4,"big")+s+len(key).to_bytes(8,"big")+key)
    return h.hexdigest()
def capture(root,archive,r6):
    selector=helper(SELECTOR_FILE,SELECTOR_BLOB)
    history=helper(R21_FILE,R21_BLOB)
    core,typed,run,codec=selector._modules(root)
    ba=load(root/"research/minimal_core/r33_r3/bound_archive.py",SITES["research/minimal_core/r33_r3/bound_archive.py"],"r23_bound_archive")
    originals={str(root/k):(k,codes(file(root/k),root/k)["seal"]) for k in SITES}
    need(core.seal is typed.seal and all(blob(file(root/k))==v for k,v in SITES.items()),"exact_trace_sources")
    z=file(archive);need(sha(z)==selector.R23_ZIP_SHA256,"R23_archive")
    events=[];values={};observed=Counter();accounted=0;skips=Counter()
    orig=json.dumps
    def dispatch(value,*a,**kw):
        nonlocal accounted
        result=orig(value,*a,**kw)
        if a or kw!=KW:return result
        f=sys._getframe(1)
        try:
            code=f.f_code;spec=originals.get(code.co_filename)
            if spec is None or code.co_name!="seal":return result
            need(code==spec[1],"exact_caller_code")
            site=spec[0]
        finally:del f
        observed[site]+=1
        try:key=r6.fast_key(value)
        except (TypeError,ValueError,pickle.PicklingError,RecursionError,OverflowError):
            skips["unsupported_key"]+=1;return result
        if len(key)>KEY_MAX:
            skips["oversize_key"]+=1;return result
        need(len(events)<TRACE_LIMIT,"trace_event_cap")
        if key not in values:
            # Accounting is explicitly a trace payload estimate, not RSS.
            charge=len(key)+sys.getsizeof(result)+128
            need(accounted+charge<=TRACE_ACCOUNTED_CAP,"trace_payload_cap")
            r6.verify_encoding(key);cloned=copy.deepcopy(value)
            need(r6.fast_key(cloned)==key and orig(cloned,**KW)==result,"actual_typed_capture")
            values[key]=(cloned,result);accounted+=charge
        else:need(values[key][1]==result,"typed_key_collision")
        events.append((site,key))
        return result
    with tempfile.TemporaryDirectory(prefix="r23_archive_") as t:
        directory=Path(t).resolve()
        with zipfile.ZipFile(archive) as a:
            names=[i.filename for i in a.infolist() if not i.is_dir()]
            need(len(names)==len(set(names))==12 and set(names)==set(ba.MEMBERS)
                 and a.testzip() is None,"original_member_inventory")
            for n in names:
                b=a.read(n);need(sha(b)==ba.MEMBERS[n],"original_member_pin:"+n)
                (directory/n).write_bytes(b)
        json.dumps=dispatch
        try:
            archive_obj=ba.Archive(directory,codec)
            inv=archive_obj.inventory()
            need(len(inv)==25 and all(sha(archive_obj.restore(k))==v["sha256"] for k,v in inv.items()),"original_archive_root_restore")
            # These actual signed replays are from pinned R23 original data.
            _,_,train,_,m1=selector._materialize(root,archive,"train",())
            _,_,held,_,m2=selector._materialize(root,archive,"heldout",m1["measured_acceptance_sha256"])
            _,_,hist,m3=history.materialize_historical(root,archive,selector)
            need(len(train)==len(held)==2 and len(hist)==3 and m3["full_journal_rows"]==44,"signed_history_domain")
        finally:json.dumps=orig
    need(set(observed)==set(SITES) and len(events)>100 and len(values)>10
         and len(events)+sum(skips.values())==sum(observed.values()),"trace_capture_scope")
    groups={"train":[],"heldout":[]}
    # Partition all sites of each full typed key together. Hash used solely to
    # split cohorts, never to identify equality or retrieve a cached result.
    for site,key in events:
        groups["train" if hashlib.sha256(key).digest()[0]%2==0 else "heldout"].append((site,key))
    keys={phase:{k for _,k in seq} for phase,seq in groups.items()}
    need(not keys["train"]&keys["heldout"]
         and all(len(seq)>20 and {s for s,_ in seq}==set(SITES) for seq in groups.values()),"disjoint_key_cohorts")
    trace=dict(actual_archive_constructor=True,actual_root_restores=25,actual_signed_journals=7,
        signed_journal_rows=92,archive_SHA256=selector.R23_ZIP_SHA256,source_pins=SITES,
        observed_sites=dict(observed),captured_events=len(events),unique_full_keys=len(values),
        excluded=dict(skips),accounted_trace_payload_bytes=accounted,trace_sha256=trace_pin(events),
        cohorts={p:dict(events=len(seq),keys=len(keys[p]),trace_sha256=trace_pin(seq),
            key_sha256=sorted(sha(k) for k in keys[p])) for p,seq in groups.items()},
        exact_key_partitions_disjoint=True,full_native_trace=False,whole_native_cycle_executed=False,
        independent_archive_authority_claimed=False)
    return groups,values,trace

def finite_tests(r8,r6,events,values):
    original=r6.fast_key
    original_selftest=r8.selftest(r6)
    w=Workspace(r6);unique={k for _,k in events}
    class Custom:
        def __reduce__(self):raise RuntimeError("unexpected_custom_reducer")
    class DictChild(dict):pass
    class BytesChild(bytes):pass
    cycle=[];cycle.append(cycle)
    faults=[{"x":Custom()},{"x":DictChild(a=1)},{"x":BytesChild(b"x")},
            {"x":pickle.PickleBuffer(b"x")},{"x":bytearray(b"x")},{"x":memoryview(b"x")},cycle]
    ordinary=[None,True,1,1.0,0.0,-0.0,{"a":1,"b":2},{"b":2,"a":1},[1],(1,),b"x","x",
              {"x":"日本語"*2000},["x"*100000],[0]*50000,{"x":"x"*(KEY_MAX+64)}]
    expect=[outcome(original,x) for x in ordinary+faults]
    need(all(x[0]=="raise" for x in expect[-len(faults):]),"original_refusal_cases")
    with w.installed():
        need(r8.selftest(r6)==original_selftest,"original_typed_key_and_Shared_selftest")
        for v,e in zip(ordinary+faults,expect):
            actual=outcome(r6.fast_key,v)
            need(actual==e or (v is cycle and actual[:2]==e[:2] and e[0]=="raise"),"finite_key_or_refusal")
            need(r6.fast_key({"after":"fault"})==original({"after":"fault"}),"no_failed_workspace_reuse")
        for k in sorted(unique):
            v=values[k][0]
            need(r6.fast_key(v)==k and r6.fast_key(v)==original(v),"every_cohort_full_key")
        v={"x":[1,True,1.0,-0.0]}
        first=r6.fast_key(v);v["x"][1]=1
        need(r6.fast_key(v)==original(v)!=first,"mutation_recomputed")
        v["x"][1]=True;need(r6.fast_key(v)==first,"mutation_restored")
        x=[1,{"x":b"v"}];need(r6.fast_key([x,x])==original([x,copy.deepcopy(x)]),"alias_independent")
        n=w.calls;result=[]
        t=threading.Thread(target=lambda:result.append(r6.fast_key(v)));t.start();t.join()
        need(result==[original(v)] and w.calls==n,"foreign_thread_original_only")
        rep=w.report()
    need(r6.fast_key is original and w.stream is None and w.pickler is None
         and rep["errors"]>=len(faults) and rep["oversize_discarded"]>=1,"fault_cleanup")
    return dict(original_R8_selftest=True,exact_full_keys=len(unique),valid_key_cases=len(ordinary),
        refusal_cases=len(faults),cyclic_refusal_class_only=True,large_small_alternation=True,
        input_mutation_recomputed=True,foreign_thread_original_only=True,workspace_released=True,
        key_results_never_unpickled=True,workspace_faults=rep)

def run_arm(r8,r6,events,values,arm):
    original=r6.fast_key;w=None
    start=time.process_time_ns()
    if arm=="candidate":w=Workspace(r6);ctx=w.installed()
    else:
        @contextmanager
        def plain():yield
        ctx=plain()
    with ctx:
        memo=r8.Shared(r6,MINIMUM)
        t=time.process_time_ns()
        xs=[memo.encode(site,values[key][0]) for site,key in events]
        elapsed=time.process_time_ns()-t
        stats=memo.report()
        workspace=w.report() if w else None
        # Check the actual final cache entries, not a digest-only comparison.
        cache=list(memo.cache.items())
        memo.cache.clear()
    total=time.process_time_ns()-start
    need(r6.fast_key is original and 0<elapsed<=total
         and stats["hits"]+stats["misses"]+stats["bypasses"]==len(events)
         and stats["entries"]<=ENTRIES and stats["peak_accounted_cache_bytes"]<=CAP
         and stats["cross_site_hits"]==sum(x[2] for x in stats["overlap_pairs"])
         and stats["checked_overlap_pairs"]==[x[:2] for x in stats["overlap_pairs"]],"original_shared_accounting")
    need(xs==[values[key][1] for _,key in events],"all_original_serializations")
    if w:need(w.stream is w.pickler is None and workspace["completed"]==workspace["calls"] and workspace["errors"]==0
              and workspace["calls"]>=stats["hits"]+2*stats["misses"] and workspace["allocations"]>0,"workspace_actual_calls")
    return dict(cpu_ns=elapsed,total_cpu_ns=total,original_shared=stats,workspace=workspace),cache

def measure(root,archive,out,mode,phase):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized") and phase in ("train","heldout"),"mode")
    need(git(root,"rev-parse","HEAD").decode().strip()==ROOT and git(root,"rev-parse","HEAD^{tree}").decode().strip()==TREE,"fixed_root")
    prior=read(out/"prior-audit.json");need(prior["status"]=="R22_NO_CHANGE_AND_COMPLETE_PRIOR_REAUDITED","prior")
    r6=load(root/R6_PATH,R6_BLOB,"r23_exact_R6")
    r8=helper(R8_FILE,R8_BLOB)
    r8.CAP,r8.ENTRIES=CAP,ENTRIES
    groups,values,trace=capture(root,archive,r6)
    plan=None
    if phase=="heldout":
        plan=read(out/"frozen.json")
        need(plan==derive(out) and plan["selected"]=="REUSABLE_EXACT_KEY_WORKSPACE"
             and trace==plan["trace"] and not set(trace["cohorts"]["heldout"]["key_sha256"])&set(plan["training_key_sha256"]),"frozen_trace_disjoint")
    seq=groups[phase];faults=finite_tests(r8,r6,seq,values);rows=[]
    for order in ORDERS:
        ordered=(seq if order=="observed" else list(reversed(seq)))*REPEATS
        for i in range(ROUNDS):
            arms=ARMS if i%2==0 else ARMS[::-1];reports={};caches={}
            for arm in arms:
                reports[arm],caches[arm]=run_arm(r8,r6,ordered,values,arm)
            need(caches["control"]==caches["candidate"]
                 and reports["control"]["original_shared"]==reports["candidate"]["original_shared"],"exact_cache_contents_and_all_original_counters")
            rows.append(dict(order=order,round=i,arm_order=list(arms),events=len(ordered),reports=reports,
                exact_final_cache_bytes_and_original_counters=True))
    need(all(r6.fast_key(values[k][0])==k for _,k in set(seq)),"post_trial_exact_inputs")
    result=dict(status="PASS",mode=mode,phase=phase,boot=boot(),runner=os.environ["RUNNER_NAME"],
        source_blob=blob(file(HERE)),prior_sha256=sha(file(out/"prior-audit.json")),fixed_root=ROOT,fixed_tree=TREE,
        trace=trace,frozen_sha256=None if plan is None else sha(file(out/"frozen.json")),
        rows=rows,faults=faults,original_Shared_algorithm_unchanged=True,observer_wrappers_installed=False,
        candidate_key_fully_recomputed=True,shared_cap_bytes=CAP,shared_entry_limit=ENTRIES,
        repeated_trace_not_native_chronology=True,extra_workspace_not_a_result_cache=True,**FLAGS)
    put(out/(phase+"-"+mode+".json"),result);return result
def summaries(out,phase):
    reports={};stats={}
    for mode in MODES:
        p=out/(phase+"-"+mode+".json");r=read(p);reports[mode]=r
        need(r["status"]=="PASS" and r["phase"]==phase and r["mode"]==mode
             and r["source_blob"]==blob(file(HERE)) and r["prior_sha256"]==sha(file(out/"prior-audit.json"))
             and r["shared_cap_bytes"]==CAP and r["shared_entry_limit"]==ENTRIES and all(r[k]==v for k,v in FLAGS.items()),"report_binding")
        for order in ORDERS:
            rows=[x for x in r["rows"] if x["order"]==order]
            need(len(rows)==ROUNDS and all(x["round"]==i and x["arm_order"]==list(ARMS if i%2==0 else ARMS[::-1])
                and x["events"]==r["trace"]["cohorts"][phase]["events"]*REPEATS
                and x["exact_final_cache_bytes_and_original_counters"]
                and x["reports"]["control"]["original_shared"]==x["reports"]["candidate"]["original_shared"] for i,x in enumerate(rows)),"paired_scope")
            med={a:{k:statistics.median(x["reports"][a][k] for x in rows) for k in ("cpu_ns","total_cpu_ns")} for a in ARMS}
            need(all(x>0 for v in med.values() for x in v.values()),"positive_CPU")
            stats[mode+"-"+order]=dict(medians=med,shared_CPU_gain=1-med["candidate"]["cpu_ns"]/med["control"]["cpu_ns"],
                pass_margin=med["candidate"]["cpu_ns"]*100<=med["control"]["cpu_ns"]*95,
                total_nonworsening=med["candidate"]["total_cpu_ns"]<=med["control"]["total_cpu_ns"],
                paired_improvements=sum(x["reports"]["candidate"]["cpu_ns"]<x["reports"]["control"]["cpu_ns"] for x in rows),
                full_key_calls=sum(x["reports"]["candidate"]["workspace"]["calls"] for x in rows),
                workspace_allocations=sum(x["reports"]["candidate"]["workspace"]["allocations"] for x in rows))
    a,b=(reports[m] for m in MODES)
    need(a["trace"]==b["trace"] and a["boot"]==b["boot"] and a["runner"]==b["runner"],"same_trace_runner")
    return reports,stats
def derive(out):
    reports,stats=summaries(out,"train")
    ok=all(v["pass_margin"] and v["total_nonworsening"] for v in stats.values())
    trace=reports["normal"]["trace"]
    model=helper(MODEL_FILE,MODEL_BLOB)
    prior=[.5,.5];likelihood=[[.2,.8],[.8,.2]]
    post,mass=model.bayes_update(prior,[v[int(ok)] for v in likelihood])
    return dict(status="PROVISIONAL" if ok else "NO_CHANGE",selected="REUSABLE_EXACT_KEY_WORKSPACE" if ok else None,
        training_sha256={m:sha(file(out/("train-"+m+".json"))) for m in MODES},
        training_key_sha256=trace["cohorts"]["train"]["key_sha256"],trace=trace,stats=stats,
        active_experiment=dict(prior=prior,declared_likelihood=likelihood,posterior=list(post),
            predictive_mass=mass,information=model.information_metrics(post,likelihood,[.5,.5]),
            correlated_rows_multiplied=False,likelihood_empirically_calibrated=False,
            one_conjunctive_observation=True,empirical_gate_required=True,active_now=False,future_only=True),**FLAGS)
def finish(out):
    frozen=read(out/"frozen.json");need(frozen==derive(out),"frozen_rederived")
    heldout=None;admit=False
    if frozen["selected"]:
        reports,heldout=summaries(out,"heldout")
        need(all(r["trace"]==frozen["trace"] and r["frozen_sha256"]==sha(file(out/"frozen.json")) for r in reports.values()),"heldout_bound")
        admit=all(v["pass_margin"] and v["total_nonworsening"] for v in heldout.values())
    else:need(not any((out/("heldout-"+m+".json")).exists() for m in MODES),"no_retry")
    result=dict(status="R23_SCOPED_REUSABLE_KEY_WORKSPACE_DIAGNOSTIC_COMPLETE",training=frozen,heldout=heldout,
        next_trial_candidate="REVIEW_NATIVE_GUARDED_KEY_WORKSPACE" if admit else "NO_CHANGE",
        R21_R22_NO_CHANGE_preserved=True,R20_censors_retained=True,
        original_Shared_algorithm_unchanged=True,full_native_performance_certified=False,
        actual_C_workspace_resident_memory_bound_proved=False,**FLAGS)
    put(out/"result.json",result);return result
if __name__=="__main__":
    cmd=sys.argv[1]
    if cmd in ("train","heldout"):
        need(len(sys.argv)==6,"measure_args");r=measure(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],cmd)
    elif cmd=="freeze":
        out=Path(sys.argv[2]).resolve();r=derive(out);put(out/"frozen.json",r)
    elif cmd=="finish":r=finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
    print(json.dumps({"status":r["status"]},sort_keys=True))
