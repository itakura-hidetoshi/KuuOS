"""R38: observe residual exact SHA-256 demand; never bypass a hash.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
Fixed R30 research parent subpath only, not Native live or authority.
"""
import collections,hashlib,importlib.util,json,os,subprocess,sys,threading,time,types
from pathlib import Path
HERE=Path(__file__).resolve()
D="research/minimal_core/integration/"
R30="r66_r17_r30_exact_image_group_demand_r2.py"
R30_BLOB="31206b96ef7c6c1243de45d5de9e7f1af09d9b55"
R37="r66_r17_r37_residual_parent_sampling.py"
R37_BLOB="7e592d92b4bb364fd096a7080a8d53ceb09bd08d"
R37R2="r66_r17_r37_residual_parent_sampling_r2.py"
R37R2_BLOB="7d710c0cda36499cd79edc5e1bb935d4e4303e8b"
ROOT="78697db8eae1471c7291e5d3c8d204175c529a73"
TREE="f2d111b66287503712e4722eb736583a3f1213d7"
R37_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r37-residual-parent-sampling-r2-49163828874-1"
BA="research/minimal_core/r33_r3/bound_archive.py"
BA_BLOB="d7d6f9d57e137c7df95295cef59a5a909a850bc2"
CODEC="research/minimal_core/r23/memory_image.py"
CODEC_BLOB="558ea0c5707d87ec90b36b8e6944f6f909f1cfce"
R6=D+"r65_bounded_whole_cycle_native_r6.py"
R6_BLOB="bb303d47f3c80d37e4bef189d1d7df483e088b41"
MIB=1024*1024
CAP=8*MIB
ENTRIES=64
SHADOW_CAP=4*MIB
SHADOW_ENTRIES=32
MODES=("normal","optimized")
ARMS=("baseline","trace")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,active_now=False,future_only=True,current_reads_skipped=False,
 qualification_results_cached=False,optimization_selected=None)
def need(ok,why):
    if not ok:raise ValueError("R38:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def read(p):return json.loads(Path(p).read_bytes())
def load(name,pin):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    spec=importlib.util.spec_from_file_location("r38_"+p.stem,p);m=importlib.util.module_from_spec(spec)
    sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def r30():return load(R30,R30_BLOB)
def r37():return load(R37,R37_BLOB)
def r37r2():return load(R37R2,R37R2_BLOB)
def audit(repo,z37,out):
    q=r37()
    q.final(repo,z37,"effd59b291c451ad1c3910a8b9a20b76d76d4db3",R37_E,
        "eaed671fef5ce353bcb931a1e064747645f5fe17","d7055fc3c49acd387d743b868a4649c7e4dbd415dfc64178bdb2c33fc9608b19",out/"r37-r2-zip-audit.json")
    need(read(out/"r37-r2-zip-audit.json")["exact_member_count"]==706,"prior_zip")
    d=repo/(R37_E+"-final-audit");raw=(d/"receipt.json").read_bytes();r=json.loads(raw)
    need(blob(raw)=="d6969dbdd749b3fd8f753c06eb041e6a3a2f90f0"
        and r["status"]=="R37_R2_SAMPLE_EVIDENCE_REPAIR_PASS" and r["residual_parent_observation_certified"] is True
        and r["r37_r1_conclusion"]=="failure" and r["native_whole_cycle_executed"] is False
        and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
        and all(sha((d/n).read_bytes())==v for n,v in r["files"].items()),"prior_final_receipt")
    base=repo/R37_E;rr=(base/"result.json").read_bytes();rr2=(base/"r37-r2-result.json").read_bytes()
    need(blob(rr)=="ea89057d3bd59532cbddb412f9d1d7a7094132bd"
         and blob(rr2)=="1270c2b5adc033056e5f046966de1e1c9e3a8f77","R37_results")
    a=json.loads(rr);b=json.loads(rr2)
    need(b["prior_result_sha256"]==sha(rr) and a["all_106_semantic_members_exact"] is True
         and a["actual_R30_parent_subpath_runs"]==6 and b["original_poll_and_checks_retained"] is True
         and all(0<v<=5000000 for v in b["monitor_cpu_usec"].values()),"prior_semantics")
    target=[x for x in a["stable_project_sample_ranking"] if x["label"].endswith("bound_archive.py::sha:35")]
    need(len(target)==1 and target[0]["minimum_sample_share"]>0.13,"observed_target")
    pa=(base/"prior-audit.json").read_bytes()
    need(blob(pa)=="701a9bcaa21745fc44b416e61d0886980a563798","original_R28_binding")
    with (out/"prior-audit.json").open("xb") as f:f.write(pa)
    ref=read(base/"r37-prior.json")["R30_reference"]
    put(out/"r38-prior.json",dict(status="PASS",R37_receipt_blob=blob(raw),R37_observed_target=target[0],
        R30_reference=ref,R37_R1_failure_retained=True,prior_R35_R36_NO_CHANGE=True,**FLAGS))
class Shadow:
    """Retain exact immutable input keys only; do not retain hash outputs."""
    def __init__(self,cap=SHADOW_CAP,entries=SHADOW_ENTRIES):
        self.cap=cap;self.entries=entries;self.cache=collections.OrderedDict();self.used=0;self.peak=0;self.peak_entries=0
    def classify(self,b):
        if type(b) is not bytes:return "unsupported"
        cost=sys.getsizeof(b)+256
        if cost>self.cap:return "oversize"
        if b in self.cache:
            self.cache.move_to_end(b);return "hit"
        while self.cache and (len(self.cache)>=self.entries or self.used+cost>self.cap):
            _,c=self.cache.popitem(last=False);self.used-=c
        self.cache[b]=cost;self.used+=cost;self.peak=max(self.peak,self.used);self.peak_entries=max(self.peak_entries,len(self.cache))
        need(self.used<=self.cap and len(self.cache)<=self.entries,"shadow_budget")
        return "miss"
    def clear(self):
        self.cache.clear();self.used=0
class HashView:
    def __init__(self,root,ba):
        p=root/BA;raw=p.read_bytes();fn=ba.sha
        need(Path(ba.__file__).resolve()==p and blob(raw)==BA_BLOB and ba.hashlib is hashlib
             and type(fn) is types.FunctionType and fn.__globals__ is vars(ba),"source_module")
        expected=next(c for c in compile(raw,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize).co_consts
                      if isinstance(c,types.CodeType) and c.co_name=="sha")
        need(fn.__code__==expected and fn.__defaults__ is None,"exact_original_sha")
        self.root=str(root)+"/";self.repo=str(HERE.parents[3])+"/"
        self.ba=ba;self.code=fn.__code__;self.fn=fn;self.original=hashlib;self.original_sha=hashlib.sha256
        self.owner=(os.getpid(),threading.get_ident());self.shadow=Shadow();self.rows={};self.totals=collections.Counter()
        self.closed=False
    def __getattr__(self,n):return getattr(self.original,n)
    def install(self):
        need(self.ba.hashlib is self.original,"install");self.ba.hashlib=self
    def sha256(self,*args,**kw):
        # All calls execute the actual original hash constructor. Never reuse its result.
        if (os.getpid(),threading.get_ident())!=self.owner:
            return self.original_sha(*args,**kw)
        f=sys._getframe(1)
        try:
            if f.f_code is not self.code or f.f_globals is not vars(self.ba):
                return self.original_sha(*args,**kw)
            g=f.f_back
            if g is None:label="NO_CALLER"
            else:
                p=g.f_code.co_filename
                p="fixed:"+p[len(self.root):] if p.startswith(self.root) else ("research:"+p[len(self.repo):] if p.startswith(self.repo) else "other:"+Path(p).name)
                label=p[:240]+"::"+g.f_code.co_qualname[:120]+":"+str(g.f_code.co_firstlineno)
        finally:del f
        if label not in self.rows and len(self.rows)>=128:label="OVERFLOW"
        row=self.rows.setdefault(label,collections.Counter())
        t=time.process_time_ns()
        try:result=self.original_sha(*args,**kw)
        except BaseException:
            row["errors"]+=1;self.totals["errors"]+=1;raise
        finally:
            dt=time.process_time_ns()-t
            row["original_hash_cpu_ns"]+=dt;self.totals["original_hash_cpu_ns"]+=dt
            row["original_calls"]+=1;self.totals["original_calls"]+=1
        t=time.process_time_ns()
        b=args[0] if len(args)==1 and not kw else None
        status=self.shadow.classify(b)
        ns=time.process_time_ns()-t
        for a in (row,self.totals):
            a[status]+=1;a["shadow_cpu_ns"]+=ns
            if type(b) is bytes:a["input_bytes"]+=len(b)
            if status=="hit":a["hit_original_hash_cpu_ns"]+=dt
        return result
    def close(self):
        need(self.ba.hashlib is self and self.ba.sha is self.fn and self.fn.__code__ is self.code
             and hashlib.sha256 is self.original_sha,"teardown")
        self.ba.hashlib=self.original;self.shadow.clear();self.closed=True
    def report(self):
        need(self.closed and not self.shadow.cache,"closed")
        need(self.totals["original_calls"]==sum(self.totals[k] for k in ("hit","miss","oversize","unsupported","errors")),"counts")
        need(all(sum(row[k] for row in self.rows.values())==v for k,v in self.totals.items()),"row_totals")
        return dict(status="RESIDUAL_DIGEST_OBSERVED",totals=dict(self.totals),callers={k:dict(v) for k,v in self.rows.items()},
            shadow_peak_bytes=self.shadow.peak,shadow_peak_entries=self.shadow.peak_entries,
            full_byte_equality=True,digest_only_key=False,digest_result_retained=False,original_hash_executed_every_call=True,
            raw_inputs_not_persisted=True,hash_timer_scope="sha256 constructor only; hexdigest not separately timed",
            prior_private_digest_memo_misses_or_audits_may_appear=True,globals_restored=True)
def selftest(root,out):
    s=Shadow(1024,2);a=b"a"*64;b=bytes(bytearray(a));c=b"b"*64;d=b"c"*64
    expected=["miss","hit","miss","miss","miss","unsupported","oversize"]
    actual=[s.classify(x) for x in (a,b,c,d,a,bytearray(a),b"z"*2048)]
    need(actual==expected and s.peak<=1024 and s.peak_entries==2,"shadow_selftest")
    s.clear();need(s.used==0 and not s.cache,"clear")
    put(out,dict(status="PASS",exact_byte_shadow=actual,synthetic_mechanism_only=True,**FLAGS))

def worker(root,out,mode,arm):
    need(arm in ARMS and bool(sys.flags.optimize)==(mode=="optimized"),"arm")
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
                        x.CAP-=CAP+SHADOW_CAP;x.ENTRIES-=ENTRIES+SHADOW_ENTRIES
                        need(x.CAP+CAP+SHADOW_CAP+20*1024*1024==64*1024*1024 and x.ENTRIES+ENTRIES+SHADOW_ENTRIES+64==512,"total")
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
                if arm=="trace":
                    import bound_archive as ba
                    need(not views,"one_digest_view")
                    v=HashView(root,ba);v.install();views.append(v)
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
        need(reserve==dict(bytes=32*1024*1024,entries=352),"reserve")
        need(memos[0].stats["calls"]>0,"candidate_alias_unobserved")
        need(sum(m.stats["peak_bytes"] for m in memos)<=allocation[0] and sum(m.stats["peak_entries"] for m in memos)<=allocation[1],"actual_budget")
    reports=[m.report() for m in memos]
    for m in memos:m.groups.clear()
    need(len(views)==(1 if arm=="trace" else 0),"view_domain")
    p.put(out/"r38-digest.json",dict(status="PASS",mode=mode,arm=arm,trace=views[0].report() if views else None,
        all_original_hashes_executed=True,shadow_only=True,reservation=dict(shared=reserve,shadow_bytes=SHADOW_CAP,shadow_entries=SHADOW_ENTRIES),**FLAGS))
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
def finish(out):
    a=read(out/"r38-prior.json");need(a["status"]=="PASS","prior")
    p=r30().prior();rows={};hashes=[]
    for mode in MODES:
        ref=a["R30_reference"][mode+"-1"]
        for arm in ARMS:
            d=out/arm/mode;r=read(d/"r30-worker.json");w=read(d/"worker-report.json");m=read(d/"meter.json");q=read(d/"r38-digest.json")
            need(r["original_R36_oracle"] is True and w["status"]==q["status"]=="PASS"
                 and r["mode"]==q["mode"]==m["mode"]==mode and q["arm"]==m["arm"]==arm
                 and m["refusal"] is None and m["drained"] is True
                 and m["monitor_cpu_usec"]<=5000000 and m["total_observed_cpu_usec"]<=180000000
                 and m["total_observed_cpu_usec"]==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"],"meter")
            sem=p.semantic(d/("live-"+mode))
            need(len(sem)==106 and sha(json.dumps(sem,**KW).encode())==ref["semantic_sha256"],"exact_semantics")
            stats=r["aliases"][0]["stats"]
            need({k:stats[k] for k in ref["candidate_counts"]}==ref["candidate_counts"]
                 and r["shared_reservation"]==dict(bytes=32*MIB,entries=352),"R30_demand_and_reserve")
            t=q["trace"]
            if arm=="trace":
                need(t["status"]=="RESIDUAL_DIGEST_OBSERVED" and t["totals"]["original_calls"]>0
                     and t["shadow_peak_bytes"]<=SHADOW_CAP and t["shadow_peak_entries"]<=SHADOW_ENTRIES
                     and t["original_hash_executed_every_call"] is True and t["digest_result_retained"] is False,"trace")
                hashes.append(t["totals"])
            else:need(t is None,"baseline")
            # Existing private R6 digest memo is retained. Its observed payload
            # is reported separately; the four named reservations are not proof
            # of the full historical-cache resident budget.
            old=[x["archive"] for x in w["R6_records"] if x["audit_passed"] is True]
            need(len(old)==1,"R6_audit")
            r6={k:old[0][k] for k in ("sha","gitblob","r22_sha")}
            rows[mode+"-"+arm]=dict(trace=t,cpu_usec=m["total_observed_cpu_usec"],
                R6_private_digest_stats=r6,shared=w["shared"],semantic_sha256=ref["semantic_sha256"])
    put(out/"result.json",dict(status="R38_RESIDUAL_DIGEST_DEMAND_OBSERVED",rows=rows,
        all_106_semantic_members_exact=True,original_hashes_not_skipped=True,hash_result_cache_created=False,
        next_research="review bounded exact byte recurrence and actual guard cost",
        existing_R6_private_cache_full_resident_accounting="NO_DATA",
        full_cycle_comparison="NO_DATA",**FLAGS))
if __name__=="__main__":
    op,*a=sys.argv[1:]
    if op=="audit":audit(*(Path(x).resolve() for x in a))
    elif op=="selftest":selftest(*(Path(x).resolve() for x in a))
    elif op=="worker":worker(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:])
    elif op=="meter":meter(Path(a[0]).resolve(),Path(a[1]).resolve(),a[2],a[3],int(a[4]),int(a[5]),*a[6:])
    elif op=="finish":finish(Path(a[0]).resolve())
    elif op=="final":r37().final(Path(a[0]).resolve(),Path(a[1]).resolve(),*a[2:6],Path(a[6]).resolve())
    else:raise ValueError("command")
