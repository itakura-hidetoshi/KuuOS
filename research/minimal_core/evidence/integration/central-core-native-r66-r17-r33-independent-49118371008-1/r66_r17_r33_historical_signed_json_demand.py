"""R33: exact saved R32 censor audit and historical signed replay JSON demand.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Only historical fixture diagnostics. No live qualification or result cache.
"""
import collections, copy, hashlib, importlib.util, json, os, pickle, statistics, sys, threading, time, types, zipfile
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
PARENT="f12335e38c526957788f8279fc18c359a25aaa31"
PTREE="e740b298054f7c963b0937d67d1f43f006de5f5b"
TESTED="ce85ba17f020ad9f35c66d9618e9f2df740024f4"
MAIN="393dbaec6e6cf8edbca0b6d3cbf833ebacb45eb8"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r32-matched-root-group-native-49112875244-1"
ZIP="7c3f731c5783876c5998feb19f595f75ff439c0f3f0a61c362bae6fead788d6e"
RECEIPT="d28f3cf936782de827363ad67ac85c85717009f4"
BOOT="113f928b-f0bd-451f-8087-f21cf70ef721"
R31="r66_r17_r31_parent_integration_bridge.py"
R31_BLOB="bc42abc33fe4b130d030ce3b610c562721c647e8"
BRIDGE="r66_r17_r32_group_bridge.py"
BRIDGE_BLOB="e9a8c5b9cfb2df493513aff4a0a1e22e04f4a667"
AUDIT="r66_r17_r32_trial_audit.py"
AUDIT_BLOB="f0be18a67836e6e8b42017d9ff3f5a56507e047c"
R19="r66_r17_r19_exact_json_type_walk.py"
R19_BLOB="a82684544ed941fa36be7f65fd89916432a89f24"
OBSERVER="r66_r17_r20_native_cost_observer.py"
OBSERVER_BLOB="4199c09144918fc6292c8a12113ebe3ff66f2095"
R6=D+"r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
TYPED="research/minimal_core/r3/typed_handoff_adapter.py"
TYPED_BLOB="2bb836f8c4970adc56c27d18b465452046af6093"
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
MODES=("normal","optimized")
ORDERS=("observed","reversed")
PHASES=("train","heldout")
REPEATS=32
ROUNDS=4
CAP=4*1024*1024
ENTRIES=32
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,
    current_main_certified=False,independent_runner_certified=False,performance_certified=False,
    native_whole_cycle_executed=False,active_now=False,future_only=True,adoption=False,
    current_reads_skipped=False,qualification_results_cached=False)
def need(ok,why):
    if not ok:raise ValueError("R33:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,**KW)+"\n").encode()
def put(p,x):
    with p.open("xb") as f:f.write(raw(x));f.flush();os.fsync(f.fileno())
def read(p):return json.loads(p.read_bytes())
def load(name,pin):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    spec=importlib.util.spec_from_file_location("r33_"+p.stem,p)
    m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def audit(repo,archive,out):
    r31=load(R31,R31_BLOB);p=r31.candidate().prior()
    br=load(BRIDGE,BRIDGE_BLOB);ta=load(AUDIT,AUDIT_BLOB)
    selector=r31.load(r31.SELECTOR,r31.SELECTOR_BLOB,"r33_selector")
    need(p.rev(repo,"HEAD^")==PARENT and p.rev(repo,PARENT+"^{tree}")==PTREE
         and p.rev(repo,PARENT+"^")==TESTED and sha(archive.read_bytes())==ZIP,"R32_binding")
    with zipfile.ZipFile(archive) as z:
        names=z.namelist();need(len(names)==len(set(names))==1627 and z.testzip() is None,"R32_zip")
        rb=z.read("receipt.json");r=json.loads(rb)
        need(blob(rb)==RECEIPT and r["tested_head"]==TESTED and r["status"]=="R66_R17_R32_NOT_COMPLETED"
             and r["r32_workflow_complete"] is False
             and r["workflow_required_steps"]==dict(ACTIVE_OUTCOME="success",LIVE_OUTCOME="success",PREFLIGHT_OUTCOME="success",PRIOR_OUTCOME="success",VERIFY_OUTCOME="failure")
             and set(r["files"])==set(names)-{"receipt.json"},"R32_receipt")
        fs={}
        for row in p.git(repo,"ls-tree","-r","-z",PARENT,"--",E).split(b"\0"):
            if not row:continue
            m,n=row.split(b"\t",1);mode,kind,oid=m.decode().split();n=n.decode()
            need(kind=="blob" and n.startswith(E+"/"),"git_domain")
            n=n[len(E)+1:];need(n in names and n not in fs,"git_names")
            b=z.read(n);need(blob(b)==oid and p.git(repo,"cat-file","blob",oid)==b
                    and (n=="receipt.json" or sha(b)==r["files"][n]),"exact:"+n)
            fs[n]=(mode,b)
        need(set(fs)==set(names) and sum(any(x.startswith(".") for x in n.split("/")) for n in names)==72
             and p.tree_id(fs)==p.rev(repo,PARENT+":"+E),"R32_subtree")
        need(not any(n in names for n in ("r66-r17-result.json","r66-r17-r10-cost-audit.json","r66-r17-r20-post-cycle-cpu.json")),"missing_final_results")
        get=lambda n:json.loads(z.read(n))
        outcomes=get("r66-r17-r4-trial-outcomes.json")
        need(outcomes["boot"]==BOOT and outcomes["root_reuse_experiment_bound"] is True
             and outcomes["matched_observer"] is True and outcomes["verification_head"]==TESTED,"outcomes")
        old={};cycles={};prefixes={}
        for arm in ("control","candidate"):
            pre="r17-control-evidence/" if arm=="control" else ""
            for mode in MODES:
                key=arm+"-"+mode;cn=pre+"r65-cycle-"+mode+".json";c=get(cn);attempt=outcomes["trials"][arm][mode]
                need(attempt["cycle_sha256"]==sha(z.read(cn)) and c["boot"]==BOOT,"cycle_attempt")
                v=ta.inspect_cycle(c,mode,BOOT,attempt["exit_code"])
                need(v["status"]=="CENSORED_CPU_BUDGET" and v["drained"] is True,"R32_censor")
                cycles[key]=v
                directory=pre+"reexecution/replay/crash/"
                n=directory+"r66-r17-parent-"+mode+".json";a=get(n)
                allocation=br.budget(selector.budget(a["child_config"]),arm)
                g=br.audit_group(a["root_group"],arm,mode,"old",a["pid"],BOOT,allocation)
                sh=a["wrapper_cost_observation"]["original_shared_stats"];m=a["wrapper_cost_observation"]["metrics"]
                old[key]=dict(parent_cpu_ns=a["worker_cpu_ns"],group=g,shared_misses=sh["misses"],
                    shared_inclusive_cpu_ns=m["shared_encode_inclusive"]["cpu_ns"],
                    r62_total_cpu_usec=get(directory+"r62-"+mode+".json")["total_cpu_usec"],
                    parent_report_sha256=sha(z.read(n)))
                need(a["audit_error"] is None and a["worker_exception"] is True,"old_report")
                for kind,sub in (("old","crash"),("fresh","fresh")):
                    stem=pre+"reexecution/replay/"+sub+"/"
                    target=[n for n in names if n.startswith(stem+"r66-r17-child-"+mode+"-") and n.endswith(".jsonl")]
                    need(len(target)==1,"child_prefix_domain")
                    data=z.read(target[0]);need(data.endswith(b"\n"),"child_prefix_lines")
                    rows=[json.loads(x) for x in data.splitlines()];last=rows[-1]
                    need(all(x["sequence"]==i and x["trial"]==arm and x["mode"]==mode and x["kind"]==kind
                         and x["identity"]==last["identity"] and x["prefix_only"] is True for i,x in enumerate(rows)),"child_prefix_binding")
                    ob=last["native_cost"]["retained_observer_report"];tar=ob["targets"]
                    need(last["native_cost"]["source_contract_ok"] is True and not ob["obstructions"],"child_observer")
                    prefixes[key+"-"+kind]=dict(records=len(rows),last_event=last["event"],terminal=last["terminal"],
                        process_cpu_ns=last["process_cpu_ns"],forwarded=last["ipc_forwarded"],
                        root_inclusive_cpu_ns=ob["root_inclusive_cpu_ns"],targets={
                            k:t["counters"] for k,t in tar.items() if t["counters"] is not None},
                        prefix_sha256=sha(data),complete_lifetime_claimed=False)
        gains={}
        for mode in MODES:
            a,b=old["control-"+mode],old["candidate-"+mode]
            need(a["group"]["demand"]==b["group"]["demand"] and b["group"]["stats"]["root_hits"]==2238
                 and b["group"]["stats"]["calls"]==2280 and a["shared_misses"]==69380 and b["shared_misses"]==2170,"actual_old_root_demand")
            gains[mode]=1-b["parent_cpu_ns"]/a["parent_cpu_ns"]
    put(out,dict(status="R33_R32_CENSORS_REDERIVED",members=1627,hidden=72,zip_sha256=ZIP,
        all_git_zip_bytes_equal=True,cycles=cycles,old_parent=old,old_parent_gain=gains,child_prefixes=prefixes,
        censored_cycle_comparison="NO_DATA",child_prefix_CPU_not_complete=True,overlapping_target_CPU_not_added=True,
        final_timer_failure_separate=True,original_full_native_oracle_completed=False,**FLAGS))
class SealDemand:
    """Canonical string memo below the original typed seal's type validation.
    Exact whole typed value encoding; no proof, HMAC, replay, or read memo.
    Scoped to explicitly executed historical fixture replay only.
    """
    def __init__(self,typed,r6,arm):
        self.typed,self.r6,self.arm=typed,r6,arm
        self.original=json.dumps;self.code=typed.seal.__code__
        self.owner=(os.getpid(),threading.get_ident());self.active=False
        self.state=(json.JSONEncoder,json.JSONEncoder.encode,json.JSONEncoder.iterencode,json.encoder.c_make_encoder)
        self.cache=collections.OrderedDict();self.used=0;self.stats=collections.Counter()
        def dispatch(value,*args,**kwargs):
            if self.active and not args and kwargs==KW and (os.getpid(),threading.get_ident())==self.owner and threading.active_count()==1:
                f=sys._getframe(1)
                try:ok=f.f_code is self.code and f.f_globals is vars(self.typed)
                finally:del f
                if ok:return self.encode(value)
            return self.original(value,*args,**kwargs)
        self.dispatch=dispatch
    def install(self):
        need(json.dumps is self.original,"json_install")
        json.dumps=self.dispatch
    def guard(self):
        return json.dumps is self.dispatch and self.state==(json.JSONEncoder,json.JSONEncoder.encode,json.JSONEncoder.iterencode,json.encoder.c_make_encoder)
    def encode(self,value):
        self.stats["calls"]+=1
        if self.arm=="control" or not self.guard():
            self.stats["original_only"]+=1
            return self.original(value,**KW)
        t=time.process_time_ns()
        try:key=self.r6.fast_key(value)
        except (ValueError,TypeError,pickle.PicklingError,RecursionError,OverflowError):
            self.stats["unsupported"]+=1;return self.original(value,**KW)
        finally:self.stats["key_cpu_ns"]+=time.process_time_ns()-t
        self.stats["key_bytes"]+=len(key)
        if key in self.cache:
            self.stats["hits"]+=1;self.cache.move_to_end(key);v=self.cache[key][0]
            if self.stats["hits"]==1 or self.stats["hits"]%128==0:
                need(v==self.original(value,**KW),"original_recheck")
                self.stats["rechecks"]+=1
            return v
        self.stats["misses"]+=1
        try:
            v=self.original(value,**KW)
            # Never retain an output which would subsequently fail UTF-8 encode.
            v.encode("utf-8")
        except UnicodeError:
            self.stats["uncacheable"]+=1
            return self.original(value,**KW)
        need(type(v) is str and self.r6.fast_key(value)==key,"exact_input_mutation")
        cost=sys.getsizeof(key)+sys.getsizeof(v)+384
        if cost>CAP:
            self.stats["oversize"]+=1;return v
        while self.cache and (self.used+cost>CAP or len(self.cache)>=ENTRIES):
            _,(_,n)=self.cache.popitem(last=False);self.used-=n;self.stats["evictions"]+=1
        self.cache[key]=(v,cost);self.used+=cost
        self.stats["peak_bytes"]=max(self.stats["peak_bytes"],self.used)
        self.stats["peak_entries"]=max(self.stats["peak_entries"],len(self.cache))
        need(self.used<=CAP and len(self.cache)<=ENTRIES,"cache_budget")
        return v
    def finish(self):
        need(not self.active and self.guard(),"json_teardown")
        json.dumps=self.original;self.cache.clear();self.used=0
def outcome(fn,*args):
    try:return ("return",fn(*args))
    except Exception as e:return ("raise",type(e).__name__,e.args)
def trial(root,core,typed,r6,observer,seq,arm,phase,order,round):
    originals=(core.seal,core.replay_rows,core.step,core.authenticate,typed.seal,typed._json_type,json.dumps)
    memo=SealDemand(typed,r6,arm);o=None
    start=time.process_time_ns();memo.install()
    try:
        o=observer.NativeCostObserver(root,context=dict(probe="R33_exact_JSON",phase=phase,order=order,round=round,arm=arm)).install()
        before=pickle.dumps([x["args"] for x in seq],protocol=5)
        memo.active=True;t=time.process_time_ns()
        try:values=[core.replay_rows(*x["args"]) for _ in range(REPEATS) for x in seq]
        finally:memo.active=False
        elapsed=time.process_time_ns()-t
        report=o.report();observer.validate_report(report,dict(pid=os.getpid(),thread_id=threading.get_ident()))
        counters={k:report["retained_observer_report"]["targets"][k]["counters"] for k in ("seal","replay_rows","authenticate","step")}
        expected=[x["expected"] for _ in range(REPEATS) for x in seq]
        need(values==expected and all(a is not b for a,b in zip(values,expected))
             and before==pickle.dumps([x["args"] for x in seq],protocol=5),"exact_historical_replay")
        need(all(c["calls"]==c["original_calls"] and c["exception_calls"]==0 for c in counters.values()),"all_original_calls")
        need(counters["replay_rows"]["calls"]==len(values) and counters["authenticate"]["calls"]==counters["step"]["calls"]==len(values)*12,"all_signed_rows")
        st=dict(memo.stats)
        need(st["calls"]>0 and st.get("peak_bytes",0)<=CAP and st.get("peak_entries",0)<=ENTRIES,"demand")
        if arm=="candidate":need(st.get("hits",0)>0 and st.get("rechecks",0)==1+st["hits"]//128,"actual_reuse")
    finally:
        try:
            if o is not None:need(o.uninstall(),"observer_cleanup")
        finally:memo.finish()
    need(originals==(core.seal,core.replay_rows,core.step,core.authenticate,typed.seal,typed._json_type,json.dumps),"original_aliases")
    return dict(replay_cpu_ns=elapsed,total_cpu_ns=time.process_time_ns()-start,digest=sha(pickle.dumps(values,protocol=5)),
                original_counts={k:v["calls"] for k,v in counters.items()},stats=st)
def faults(root,core,typed,r6,observer,seq):
    cases=[]
    for x in seq:
        for ix in (3,5):
            a=list(copy.deepcopy(x["args"]));rows=list(a[4]);v=list(rows[0]);v[ix]="0"*len(v[ix]);rows[0]=tuple(v);a[4]=rows
            exp=outcome(core.replay_rows,*a);need(exp[0]=="raise","original_signature_refusal");cases.append((a,exp))
    invalid=[{1:"x"},{"x":object()},{"x":(1,)},float("nan"),"\ud800"]
    expected=[outcome(typed.seal,x) for x in invalid]
    memo=SealDemand(typed,r6,"candidate");memo.install();o=None
    try:
        o=observer.NativeCostObserver(root,context=dict(probe="R33_fault")).install()
        memo.active=True
        try:
            for x in seq:need(core.replay_rows(*x["args"])==x["expected"],"warm_fault_test")
            need(all(outcome(core.replay_rows,*a)==exp for a,exp in cases),"signature_and_acceptance_refusal")
            need([outcome(typed.seal,x) for x in invalid]==expected and all(a[0]=="raise" for a in expected),"original_invalid_types")
            for x in seq:need(core.replay_rows(*x["args"])==x["expected"],"post_fault")
        finally:memo.active=False
    finally:
        try:
            if o is not None:need(o.uninstall(),"fault_observer_cleanup")
        finally:memo.finish()
    return dict(signed_refusals=len(cases),invalid_refusals=len(invalid),post_fault_replay_exact=True)
def measure(root,archive,out,mode):
    need(mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"mode")
    r31=load(R31,R31_BLOB);p=r31.candidate().prior();r28=p.r28_at()
    need(p.rev(root,"HEAD")==ROOT and p.rev(root,"HEAD^{tree}")==TREE,"root")
    need(blob((root/TYPED).read_bytes())==TYPED_BLOB,"typed")
    r6=r28.load(root/R6,R6_BLOB,"r33_R6")
    r19=load(R19,R19_BLOB);selector=r19.selector();observer=load(OBSERVER,OBSERVER_BLOB)
    reports={};training=()
    for phase in PHASES:
        core,typed,seq,_,inputs=selector._materialize(root,archive,phase,training)
        if phase=="train":training=inputs["measured_acceptance_sha256"]
        f=faults(root,core,typed,r6,observer,seq);pairs=[]
        for order in ORDERS:
            items=seq if order=="observed" else list(reversed(seq))
            for i in range(ROUNDS):
                arms=("control","candidate") if i%2==0 else ("candidate","control")
                rows={arm:trial(root,core,typed,r6,observer,items,arm,phase,order,i) for arm in arms}
                a,b=rows["control"],rows["candidate"]
                need(a["digest"]==b["digest"] and a["original_counts"]==b["original_counts"],"paired_original_calls")
                pairs.append(dict(order=order,round=i,arm_order=list(arms),**rows))
        reports[phase]=dict(inputs=inputs,faults=f,pairs=pairs)
    put(out,dict(status="R33_HISTORICAL_SIGNED_JSON_DIAGNOSTIC_PASS",mode=mode,reports=reports,
       fixed_root=ROOT,fixed_tree=TREE,cache_cap_bytes=CAP,cache_entries=ENTRIES,
       repeated_historical_fixture_only=True,original_HMAC_and_steps_retained=True,**FLAGS))
def finish(out):
    a=read(out/"r32-audit.json");need(a["status"]=="R33_R32_CENSORS_REDERIVED","prior")
    summary={}
    for mode in MODES:
        q=read(out/("measure-"+mode+".json"))
        need(q["status"]=="R33_HISTORICAL_SIGNED_JSON_DIAGNOSTIC_PASS" and q["mode"]==mode,"mode")
        for phase in PHASES:
            for order in ORDERS:
                rows=[x for x in q["reports"][phase]["pairs"] if x["order"]==order]
                need(len(rows)==ROUNDS,"pairs")
                med={arm:{k:statistics.median(x[arm][k] for x in rows) for k in ("replay_cpu_ns","total_cpu_ns")} for arm in ("control","candidate")}
                a0,b=med["control"],med["candidate"];gain=1-b["replay_cpu_ns"]/a0["replay_cpu_ns"]
                summary[mode+"-"+phase+"-"+order]=dict(medians=med,gain=gain,
                   pass_margin=b["replay_cpu_ns"]*100<=a0["replay_cpu_ns"]*95 and b["total_cpu_ns"]<=a0["total_cpu_ns"])
    ok=all(x["pass_margin"] for x in summary.values())
    put(out/"result.json",dict(status="R33_DIAGNOSTIC_COMPLETE",summary=summary,
       next_trial_candidate="exact_historical_json_demand" if ok else "NO_CHANGE",
       R32_four_censors_preserved=True,R30_old_parent_reuse_retained=True,
       native_full_cycle_comparison="NO_DATA",**FLAGS))
if __name__=="__main__":
    op=sys.argv[1]
    if op=="audit":audit(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="measure":measure(*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5])
    elif op=="finish":finish(Path(sys.argv[2]).resolve())
    else:raise ValueError("command")
