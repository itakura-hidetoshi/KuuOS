"""R37 R4: R3 historical validation reuse with pinned R36 import bootstrap.
Only four reviewed pure historical validators are wrapped in an isolated
research invocation. No store I/O, owner qualification, effect, time, or
live observations are memoized. First use executes the original validator.
Original modules and prior failure evidence remain unmodified.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import dataclasses,hashlib,importlib.util,json,os,pickle,runpy,sys,time,zipfile
from pathlib import Path
MAIN="dae017a705a8edb3587db5dca916a91a24714855"
R2="research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-independent-r2-48564933320-1"
ORIGINAL="research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-48561692073-1"
DIR="research/minimal_core/integration/"
def need(ok,why):
    if not ok:raise ValueError(why)
def h(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),allow_nan=False)+"\n").encode()
def load(p):return json.loads(p.read_bytes())
def inventory(p):return {x.relative_to(p).as_posix():h(x.read_bytes()) for x in p.rglob("*") if x.is_file()}
def import_path(path,name):
    s=importlib.util.spec_from_file_location(name,path)
    m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m

def audit_r2(repo,archive,out):
    d=repo/R2;b=(d/"receipt.json").read_bytes();r=json.loads(b)
    need(blob(b)=="4446b2fe0567a9347ed18e985ae1b995c41eae08" and
         r["status"]=="R37_INDEPENDENT_HOLD" and r["run_id"]=="48564933320" and
         r["independent_runner_certified"] is False and r["authority"] is False and
         r["execution_permission"] is False,"r37r3_r2_receipt")
    actual=inventory(d);actual.pop("receipt.json")
    need(len(actual)==204 and actual==r["files"],"r37r3_r2_inventory")
    z=archive.read_bytes()
    need(len(z)==839084 and h(z)=="a8d22c32588adba28757ad982a4bb2ce2e77a265e5c128ff5ba40f1d9796427b","r37r3_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==204 and set(names)==set(actual) and
             all(h(zz.read(k))==v for k,v in actual.items()),"r37r3_zip_members")
    metrics={}
    for mode,wanted in (("normal",180034085),("optimized",180048351)):
        c=load(d/("cgroup-"+mode+".json"))
        need(c["cpu_delta"]["usage_usec"]==wanted and c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and
             c["refusal"]=="CPU_BUDGET" and c["result"]=="HOLD" and c["drained"] is True and c["exit_code"]==-9,
             "r37r3_r2_budget")
        metrics[mode]=wanted
    c=load(d/"reaped-child-cgroup.json");w=load(d/"child-wait4.json");n=load(d/"no-descendant-cgroup.json")
    need(w["wait4_cpu_usec"]==301145 and c["cpu_delta"]["usage_usec"]==332216 and
         w["root_migration_refused"] is True and n["refusal"]=="NO_DESCENDANT_WITNESS","r37r3_r2_fixture")
    (out/"r2-obstruction.json").write_bytes(raw(dict(receipt_sha256=h(b),files=204,zip_sha256=h(z),
        prior_cpu_usec=metrics,prior_child_cpu_usec=w["wait4_cpu_usec"],prior_cgroup_cpu_usec=c["cpu_delta"]["usage_usec"],
        original_budget_usec=180000000,prior_refusals_retained=True,universal_feasibility=False)))
    print("R37 R2 obstruction: 204/204 Git and ZIP members; both full invocations refused; child accounting passed",flush=True)

def audit_r3(repo,archive,out):
    d=repo/"research/minimal_core/evidence/integration/reassembly-v9-r21-whole-worker-r37-r3-48567133636-1"
    b=(d/"receipt.json").read_bytes(); r=json.loads(b)
    need(blob(b)=="f24315482875157a1bcd47e8d9400facf932203f" and
         r["status"]=="R37_R3_SANDBOX_HOLD" and r["run_id"]=="48567133636" and
         r["tested_head"]=="777fe88b29f11eac04e08c828280ca7278e41486" and
         r["independent_runner_certified"] is False and r["authority"] is False and
         r["execution_permission"] is False,"r37r4_r3_receipt")
    actual=inventory(d);actual.pop("receipt.json")
    need(len(actual)==19 and actual==r["files"],"r37r4_r3_inventory")
    z=archive.read_bytes()
    need(len(z)==153839 and h(z)=="77412cab5f6d29ba64c89995df76d692d2524474b4d2e6c2ca30e1ef73211a63","r37r4_r3_zip")
    with zipfile.ZipFile(archive) as zz:
        names=[x.filename for x in zz.infolist() if not x.is_dir()]
        need(zz.testzip() is None and len(names)==len(set(names))==19 and set(names)==set(actual) and
             all(h(zz.read(k))==v for k,v in actual.items()),"r37r4_r3_zip_members")
    for mode in ("normal","optimized"):
        c=load(d/("cgroup-"+mode+".json"))
        need("ModuleNotFoundError: No module named 'common_service'" in (d/(mode+".log")).read_text() and
             c["refusal"]=="WORKER_NONZERO" and c["drained"] is True and c["result"]=="HOLD" and
             c["authority"] is False and c["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000),
             "r37r4_r3_import_failure")
    (out/"r3-obstruction.json").write_bytes(raw(dict(receipt_sha256=h(b),files=19,zip_sha256=h(z),
        import_failure="common_service",failed_before_cache_validation=True,prior_refusals_retained=True,
        universal_feasibility=False)))
    print("R37 R3 obstruction: 19/19 Git and ZIP members; pinned setup missing before runtime import",flush=True)

class Memo:
    """Exact in-memory key, no digest-only equality; only computed values cached.
    pickle payload is produced by this process from the trusted validator result
    and never read from any file, receipt, caller, or other process.
    """
    def __init__(self,label,fn,key):
        self.label=label;self.fn=fn;self.key=key;self.cache={};self.first=None
        self.calls=0;self.misses=0;self.hits=0;self.bypasses=0;self.rechecks=0
        self.original_ns=0;self.hit_ns=0
    def __call__(self,*args):
        self.calls+=1;k=self.key(*args)
        if k is None:
            self.bypasses+=1;return self.fn(*args)
        if k not in self.cache:
            self.misses+=1;t=time.process_time_ns()
            value=self.fn(*args)
            self.original_ns+=time.process_time_ns()-t
            need(len(self.cache)<64,"r37r3_cache_scope")
            data=pickle.dumps(value,protocol=5);self.cache[k]=data
            if self.first is None:self.first=args
            return pickle.loads(data)
        self.hits+=1;t=time.process_time_ns()
        value=pickle.loads(self.cache[k])
        self.hit_ns+=time.process_time_ns()-t
        return value
    def verify(self):
        need(self.first is not None and self.hits>0,"r37r3_no_reuse:"+self.label)
        args=self.first;k=self.key(*args)
        original=self.fn(*args);a=self(*args);b=self(*args)
        need(a==b==original and a is not b,"r37r3_exact_replay:"+self.label)
        # Mutate one returned container; future hits and original must not change.
        target=next((x for x in a if type(x) is dict),None) if type(a) is tuple else None
        need(target is not None,"r37r3_result_domain:"+self.label)
        target["r37_mutation_fixture"]=True
        need(self(*args)==original,"r37r3_mutable_alias:"+self.label)
        cert=args[0];field=next(f.name for f in dataclasses.fields(cert) if type(getattr(cert,f.name)) is bytes)
        bad=dataclasses.replace(cert,**{field:getattr(cert,field)+b" "})
        old_size=len(self.cache);errors=[]
        for fn in (self.fn,self):
            try:fn(bad,*args[1:])
            except ValueError as ex:errors.append((type(ex),str(ex)))
            else:raise ValueError("r37r3_wrong_bytes_accepted:"+self.label)
        need(len(errors)==2 and errors[0]==errors[1] and len(self.cache)==old_size,
             "r37r3_failure_cached:"+self.label)
        self.rechecks+=1
        return dict(calls=self.calls,hits=self.hits,misses=self.misses,bypasses=self.bypasses,
                    entries=len(self.cache),original_cpu_ns=self.original_ns,hit_decode_cpu_ns=self.hit_ns,
                    exact_original_recheck=True,return_alias_refused=True,changed_input_refused=True,
                    failed_result_not_cached=True)

def certkey(cert,cls):
    if type(cert) is not cls:return None
    values=[]
    for f in dataclasses.fields(cls):
        v=getattr(cert,f.name)
        if type(v) not in (bytes,str):return None
        values.append((type(v),v))
    return tuple(values)

def worker(root,out,mode):
    sys.path.insert(0,str(root))
    # Use the same pinned setup as the original R36 independent probe BEFORE
    # importing its runtime modules. R3 failed before any validation ran.
    sys.path.insert(0,str(root/(DIR.rstrip("/"))))
    import probe_certified_native_segment_store_v9_r21_r35 as p35
    p35.setup(root)
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r24 as r24
    from runtime import kuuos_minimal_core_reassembly_v9_r21_r30 as r30
    from runtime import kuuos_autonomous_mission_cycle_store_v0_22 as r33
    from runtime import kuuos_autonomous_mission_cycle_certified_segment_store_v0_22_r35 as r35
    # r35.fixed reads the parent only for exact Store type and certificate.
    # All filesystem identity/lock/read and current-owner gates remain outside.
    def pairkey(cert,parent):
        if type(parent) is not r33.Store:return None
        a=certkey(cert,r35.Certificate);b=certkey(parent.cert,r33.Certificate)
        return (a,b) if a is not None and b is not None else None
    specs=[(r24,"_validate",lambda c:certkey(c,r24.Certificate)),
           (r30,"validate",lambda c:certkey(c,r30.Certificate)),
           (r33,"validate",lambda c:certkey(c,r33.Certificate)),
           (r35,"fixed",pairkey)]
    wrappers=[]
    for mod,name,key in specs:
        m=Memo(mod.__name__+"."+name,getattr(mod,name),key)
        wrappers.append((mod,name,m));setattr(mod,name,m)
    try:
        probe=root/(DIR+"reconcile_native_integration_v9_r21_r36_independent.py")
        # Preserve the probe's own unmodified reference, current-scope and fault tests.
        env=runpy.run_path(str(probe),run_name="r37r3_fixed_probe")
        env["run"](root,out/("live-"+mode))
        stats={m.label:m.verify() for _,_,m in wrappers}
        (out/("cache-"+mode+".json")).write_bytes(raw(dict(mode=mode,cache_scope="single_trusted_process",
            exact_inputs_only=True,live_gates_cached=False,original_modules_modified=False,
            stats=stats,authority=False,execution_permission=False)))
        print("R37 R3 cache metrics",json.dumps(stats,sort_keys=True),flush=True)
    finally:
        for mod,name,m in wrappers:setattr(mod,name,m.fn);m.cache.clear()

def measure(repo,root,out,uid,gid,mode,home,py):
    m=import_path(repo/(DIR+"r37_whole_worker_observation.py"),"r37_fixed_observer")
    args=[py,"-I","-B"]+(["-O"] if mode=="optimized" else [])+[str(Path(__file__).resolve()),"worker",str(root),str(out),mode]
    d=m.observation(uid,gid,args,str(root),home,dict(cpu_usec=180_000_000,wall_ns=240_000_000_000))
    d["mode"]=mode;d["invocation_sha256"]=h(raw(args));d["source_main"]=MAIN
    if d["result"]=="OBSERVED_RESEARCH_ONLY":
        q=out/("live-"+mode)
        d["r36_result_sha256"]=h((q/"independent-result.json").read_bytes())
        d["r36_observation_sha256"]=h((q/"fresh/integration-observations.json").read_bytes())
        d["immutable_cache_report_sha256"]=h((out/("cache-"+mode+".json")).read_bytes())
    p=out/("cgroup-"+mode+".json")
    with p.open("xb") as f:f.write(raw(d))
    os.chown(p,uid,gid)
    print("R37 R3",mode,d["result"],d["refusal"],d["cpu_delta"],flush=True)
    need(d["result"]=="OBSERVED_RESEARCH_ONLY" and d["refusal"] is None,"r37r3_budget_or_worker_hold")

def finish(repo,out):
    audit=import_path(repo/(DIR+"r37_whole_worker_independent.py"),"r37_old_audit")
    result=load(out/"result.json");audit.nonauthority(result);audit.audit_modes(out,result)
    prior=load(out/"r2-obstruction.json")
    startup=load(out/"r3-obstruction.json")
    need(startup["failed_before_cache_validation"] is True,"r37r4_prior_startup")
    stats={};cpus={}
    for mode in ("normal","optimized"):
        q=out/("live-"+mode);old=repo/ORIGINAL/("live-"+mode)
        def semantic(p):return {k:v for k,v in inventory(p).items() if not k.endswith("resource-measurements.json")}
        need(semantic(q)==semantic(old),"r37r3_full_semantic_mismatch:"+mode)
        p=out/("cache-"+mode+".json");c=load(p);meter=load(out/("cgroup-"+mode+".json"))
        need(c["live_gates_cached"] is False and c["authority"] is False and len(c["stats"])==4 and
             meter["immutable_cache_report_sha256"]==h(p.read_bytes()),"r37r3_cache_binding")
        for s in c["stats"].values():
            need(s["hits"]>0 and s["entries"]>0 and s["exact_original_recheck"] is True and
                 s["return_alias_refused"] is True and s["changed_input_refused"] is True and
                 s["failed_result_not_cached"] is True,"r37r3_cache_test")
        need(meter["limits"]==dict(cpu_usec=180000000,wall_ns=240000000000) and
             meter["cpu_delta"]["usage_usec"]<=180000000,"r37r3_fixed_budget")
        stats[mode]=c["stats"];cpus[mode]=meter["cpu_delta"]["usage_usec"]
    v=load(out/"reaped-child-cgroup.json");n=load(out/"no-descendant-cgroup.json")
    audit.audit_counter(v);audit.audit_counter(n)
    need(v["result"]=="OBSERVED_RESEARCH_ONLY" and n["refusal"]=="NO_DESCENDANT_WITNESS","r37r3_fixture")
    record=dict(status="R37_R4_IMMUTABLE_VALIDATION_SANDBOX_PASS",source_main=MAIN,
        R2_obstruction_sha256=h((out/"r2-obstruction.json").read_bytes()),R2_saved_members=204,
        R3_obstruction_sha256=h((out/"r3-obstruction.json").read_bytes()),R3_saved_members=19,
        full_baseline_semantics_exact=True,live_gates_cached=False,cache_guard_tests=8,
        current_resource_measurements_fresh=True,unchanged_budget=True,cpu_usec=cpus,
        cache_stats=stats,universal_budget_feasibility=False,independent_runner_certified=False,
        current_native_execution_eligibility="HOLD",native_promotion="HOLD",production_resource_policy="HOLD",
        authority=False,execution_permission=False,host_invoked=False,production_activation=False)
    (out/"r4-result.json").write_bytes(raw(record));print(raw(record).decode(),flush=True)
if __name__=="__main__":
    op=sys.argv[1]
    if op=="audit-r2":audit_r2(*map(Path,sys.argv[2:]))
    elif op=="audit-r3":audit_r3(*map(Path,sys.argv[2:]))
    elif op=="worker":worker(Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[4])
    elif op=="measure":measure(*map(Path,sys.argv[2:5]),int(sys.argv[5]),int(sys.argv[6]),*sys.argv[7:])
    elif op=="finish":finish(*map(Path,sys.argv[2:]))
    else:raise SystemExit("unknown operation")
