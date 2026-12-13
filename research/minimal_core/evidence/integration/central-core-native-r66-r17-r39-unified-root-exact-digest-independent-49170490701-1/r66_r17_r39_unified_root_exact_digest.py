"""R39: exact-byte digest reuse only in pinned unified_root.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
No cached authority, current checks or read result. Fixed research parent path.
"""
import collections,hashlib,importlib,importlib.util,json,os,statistics,sys,threading,time,types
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
R38_E="research/minimal_core/evidence/integration/central-core-native-r66-r17-r38-residual-digest-demand-49165953071-1"
BA="research/minimal_core/r33_r3/bound_archive.py"
BA_BLOB="d7d6f9d57e137c7df95295cef59a5a909a850bc2"
R4_MODULE="runtime.kuuos_minimal_core_reassembly_v9_r21_r4"
R4=R4_MODULE.replace(".","/")+".py"
R4_BLOB="a54067c4b099fdf31d8326002edad07befa1d548"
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
ARMS=("baseline","candidate")
KW=dict(sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)
FLAGS=dict(authority=False,execution_permission=False,production_activation=False,adoption=False,
 current_main_certified=False,independent_runner_certified=False,performance_certified=False,
 native_whole_cycle_executed=False,active_now=False,future_only=True,current_reads_skipped=False,
 qualification_results_cached=False,optimization_selected=None)
def need(ok,why):
    if not ok:raise ValueError("R39:"+why)
def sha(b):return hashlib.sha256(b).hexdigest()
def blob(b):return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def put(p,v):
    with Path(p).open("x") as f:
        json.dump(v,f,sort_keys=True,indent=2,allow_nan=False);f.write("\n");f.flush();os.fsync(f.fileno())
def read(p):return json.loads(Path(p).read_bytes())
def load(name,pin):
    p=HERE.with_name(name);need(blob(p.read_bytes())==pin,"source:"+name)
    spec=importlib.util.spec_from_file_location("r39_"+p.stem,p);m=importlib.util.module_from_spec(spec)
    sys.modules[spec.name]=m;spec.loader.exec_module(m);return m
def r30():return load(R30,R30_BLOB)
def r37():return load(R37,R37_BLOB)
def r37r2():return load(R37R2,R37R2_BLOB)
def audit(repo,z38,out):
    q=r37()
    q.final(repo,z38,"f1fe4528902649a8901b6dc0f6f8f795cc94e701",R38_E,
        "e5b6f3e95ea8c3b6a8ddf31b92336d5f1b0779ec","6335c03a7bfb2a6499fbe3a6a1026dff04f940f1434826b493c95a05dfc823e3",out/"r38-zip-audit.json")
    need(read(out/"r38-zip-audit.json")["exact_member_count"]==469,"prior_zip")
    d=repo/(R38_E+"-final-audit");raw=(d/"receipt.json").read_bytes();r=json.loads(raw)
    need(blob(raw)=="4ba3b66a9b7a2b3ff9727cb5f518f5e51a268b92"
         and r["status"]=="R38_DIGEST_EVIDENCE_REPAIR_PASS" and r["residual_digest_observation_certified"] is True
         and r["native_whole_cycle_executed"] is False
         and set(r["files"])=={x.name for x in d.iterdir() if x.is_file()}-{"receipt.json"}
         and all(sha((d/n).read_bytes())==v for n,v in r["files"].items()),"prior_final")
    base=repo/R38_E;b=(base/"result.json").read_bytes();a=json.loads(b)
    need(blob(b)=="f3afecc9a91fbcb94fde6a1f0552540577d34520" and a["status"]=="R38_RESIDUAL_DIGEST_DEMAND_OBSERVED"
         and a["original_hashes_not_skipped"] is True and a["hash_result_cache_created"] is False
         and a["all_106_semantic_members_exact"] is True,"prior_result")
    hist={}
    for mode in MODES:
        t=a["rows"][mode+"-trace"]["trace"];q0=t["totals"]
        u=t["callers"]["fixed:runtime/kuuos_minimal_core_reassembly_v9_r21_r4.py::unified_root:20"]
        need(q0["original_calls"]==546880 and q0["hit"]==249272 and u["original_calls"]==13560
             and u["input_bytes"]==7331394800 and u["hit"]==120
             and u["original_hash_cpu_ns"]>3900000000,"prior_demand")
        hist[mode]=dict(total=q0,unified_root=u)
    pa=(base/"prior-audit.json").read_bytes()
    need(blob(pa)=="701a9bcaa21745fc44b416e61d0886980a563798","original_R28_binding")
    with (out/"prior-audit.json").open("xb") as f:f.write(pa)
    p=(base/"r38-prior.json").read_bytes();need(blob(p)=="db741346469324eeadc6cabd39d176b67c964589","prior_R30_reference")
    put(out/"r39-prior.json",dict(status="PASS",R38_receipt_blob=blob(raw),R38_result_blob=blob(b),
        R38_demand=hist,R30_reference=json.loads(p)["R30_reference"],prior_R35_R36_NO_CHANGE=True,**FLAGS))
def pin(root,mod,fn,path,oid):
    p=root/path;raw=p.read_bytes()
    need(Path(mod.__file__).resolve()==p and not p.is_symlink() and blob(raw)==oid
         and type(fn) is types.FunctionType and fn.__globals__ is vars(mod),"source_module")
    code=next(c for c in compile(raw,str(p),"exec",dont_inherit=True,optimize=sys.flags.optimize).co_consts
              if isinstance(c,types.CodeType) and c.co_name==fn.__name__)
    need(fn.__code__==code and fn.__defaults__ is None and fn.__kwdefaults__ is None,"source_code")
    return fn.__code__
class ExactSlots:
    """Length is an index only. Full immutable byte equality is mandatory.
    No Python hash of the large byte string is needed for lookup.
    """
    def __init__(self,fn,cap=SHADOW_CAP,entries=SHADOW_ENTRIES,minimum=4096):
        self.fn=fn;self.cap=cap;self.entries=entries;self.minimum=minimum
        self.owner=(os.getpid(),threading.get_ident())
        self.cache=collections.OrderedDict();self.used=0;self.peak=0;self.peak_entries=0
        self.stats=collections.Counter()
    def original(self,b):
        self.stats["original_calls"]+=1
        return self.fn(b)
    def __call__(self,b):
        if (os.getpid(),threading.get_ident())!=self.owner:return self.fn(b)
        s=self.stats;s["calls"]+=1
        if type(b) is not bytes:
            s["unsupported"]+=1;return self.original(b)
        n=len(b);s["input_bytes"]+=n
        cost=sys.getsizeof(b)+sys.getsizeof("0"*64)+384
        if n<self.minimum or cost>self.cap:
            s["size_bypass"]+=1;return self.original(b)
        e=self.cache.get(n)
        if e is not None and e[0]==b:
            s["hits"]+=1;s["hit_bytes"]+=n
            self.cache.move_to_end(n)
            v=e[1]
            if s["hits"]==1 or s["hits"]%128==0:
                if self.original(b)!=v:
                    self.clear();raise ValueError("R39:original_digest_recheck")
                s["rechecks"]+=1
            return v
        s["misses"]+=1
        v=self.original(b)
        need(type(v) is str and len(v)==64,"digest_shape")
        if e is not None:
            self.cache.pop(n);self.used-=e[2];s["same_length_replacements"]+=1
        while self.cache and (len(self.cache)>=self.entries or self.used+cost>self.cap):
            _,old=self.cache.popitem(last=False);self.used-=old[2];s["evictions"]+=1
        self.cache[n]=(b,v,cost);self.used+=cost
        self.peak=max(self.peak,self.used);self.peak_entries=max(self.peak_entries,len(self.cache))
        need(self.used<=self.cap and len(self.cache)<=self.entries,"budget")
        return v
    def clear(self):
        self.cache.clear();self.used=0
    def report(self):
        s=self.stats
        need(s["calls"]==sum(s[k] for k in ("hits","misses","unsupported","size_bypass"))
             and s["original_calls"]==s["calls"]-s["hits"]+s["rechecks"],"count_balance")
        return dict(stats=dict(s),peak_bytes=self.peak,peak_entries=self.peak_entries,
             full_byte_equality=True,length_only_index=True,digest_only_key=False,
             min_bytes=self.minimum,periodic_recheck_every=128,process_local=True)
class RootDigest:
    def __init__(self,root,ba,mod):
        self.ba=ba;self.mod=mod;self.original=ba.sha;self.rootfn=mod.unified_root
        self.sha_code=pin(root,ba,self.original,BA,BA_BLOB)
        self.root_code=pin(root,mod,self.rootfn,R4,R4_BLOB)
        need(mod.sha is ba.sha and ba.hashlib is hashlib,"alias")
        self.hashfn=hashlib.sha256;self.slots=ExactSlots(self.original);self.owner=self.slots.owner
        self.outside=self.guard_bypass=0;self.closed=False
        def hook(b):
            if (os.getpid(),threading.get_ident())!=self.owner:return self.original(b)
            f=sys._getframe(1)
            try:eligible=f.f_code is self.root_code and f.f_globals is vars(self.mod)
            finally:del f
            if not eligible:
                self.outside+=1;return self.original(b)
            if not self.intact():
                self.guard_bypass+=1;self.slots.clear();return self.original(b)
            return self.slots(b)
        self.hook=hook
    def intact(self):
        return (self.mod.sha is self.hook and self.mod.unified_root is self.rootfn
            and self.rootfn.__code__ is self.root_code and self.ba.sha is self.original
            and self.original.__code__ is self.sha_code and self.ba.hashlib is hashlib
            and hashlib.sha256 is self.hashfn)
    def install(self):
        need(self.mod.sha is self.original,"install")
        self.mod.sha=self.hook
        need(self.intact(),"installed")
    def close(self):
        need(self.intact(),"scope_teardown")
        self.mod.sha=self.original;self.slots.clear();self.closed=True
    def report(self):
        need(self.closed and self.mod.sha is self.ba.sha is self.original
             and self.guard_bypass==0 and not self.slots.cache,"closed")
        q=self.slots.report()
        q.update(status="EXACT_UNIFIED_ROOT_DIGEST_OBSERVED",outside_calls_original=self.outside,
            guard_bypass=self.guard_bypass,original_alias_restored=True,
            unified_root_body_unchanged=True,cycle_policy_not_cached=True,all_other_sha_calls_original=True)
        return q
def selftest(root,out):
    m=ExactSlots(sha,cap=4096,entries=2,minimum=64)
    a=b"a"*128;b=bytes(bytearray(a));c=b"c"*128;d=b"d"*129;e=b"e"*130
    for x in (a,b,c,b,d,e,a,b"short",b"z"*8192):
        need(m(x)==sha(x),"exact_digest")
    need(m.stats["hits"]==1 and m.stats["same_length_replacements"]>=2 and m.stats["evictions"]>=1,"finite_slot_observation")
    # A mutable input is never admitted; original SHA still runs.
    z=bytearray(b"q"*128);need(m(z)==sha(z),"mutable_original")
    z[0]=0;need(m(z)==sha(z),"mutated_original")
    from concurrent.futures import ThreadPoolExecutor
    before=dict(m.stats)
    with ThreadPoolExecutor(max_workers=1) as pool:
        need(pool.submit(m,a).result()==sha(a),"foreign_original")
    need(dict(m.stats)==before,"foreign_no_cache")
    # Separate audit of a wrong stored digest: first hit must reject it.
    bad=ExactSlots(sha,cap=4096,entries=2,minimum=64);bad(a)
    k,v,cost=bad.cache[len(a)];bad.cache[len(a)]=(k,"0"*64,cost)
    try:bad(a)
    except ValueError as exc:need(str(exc)=="R39:original_digest_recheck" and not bad.cache,"mismatch_refusal")
    else:need(False,"missing_recheck")
    q=m.report();m.clear();need(m.used==0 and not m.cache,"clear")
    put(out,dict(status="PASS",exact_byte_slots=q,changed_equal_length=True,mutable_original=True,
        foreign_original=True,wrong_digest_refused=True,synthetic_mechanism_only=True,**FLAGS))

def worker(root,out,mode,arm):
    need(arm in ARMS and os.geteuid()>0 and mode in MODES and bool(sys.flags.optimize)==(mode=="optimized"),"arm")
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
                        extra_b,extra_n=(SHADOW_CAP,SHADOW_ENTRIES) if arm=="candidate" else (0,0)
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
                    v=RootDigest(root,ba,mod);v.install();views.append(v)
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
        need(reserve==dict(bytes=(32 if arm=="candidate" else 36)*MIB,entries=352 if arm=="candidate" else 384),"reserve")
        need(memos[0].stats["calls"]>0,"candidate_alias_unobserved")
        need(sum(m.stats["peak_bytes"] for m in memos)<=allocation[0] and sum(m.stats["peak_entries"] for m in memos)<=allocation[1],"actual_budget")
    reports=[m.report() for m in memos]
    for m in memos:m.groups.clear()
    need(len(views)==(1 if arm=="candidate" else 0),"view_domain")
    p.put(out/"r39-digest.json",dict(status="PASS",mode=mode,arm=arm,digest=views[0].report() if views else None,
        current_checks_unchanged=True,only_exact_byte_digest_reused=True,reservation=dict(shared=reserve,digest_bytes=SHADOW_CAP if arm=="candidate" else 0,digest_entries=SHADOW_ENTRIES if arm=="candidate" else 0),**FLAGS))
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
    a=read(out/"r39-prior.json");need(a["status"]=="PASS","prior")
    p=r30().prior();pairs={};all_pass=True
    for mode in MODES:
        ref=a["R30_reference"][mode+"-1"];rows=[]
        for i in (1,2):
            pair={}
            for arm in ARMS:
                d=out/("pair"+str(i)+"-"+arm)/mode
                r=read(d/"r30-worker.json");w=read(d/"worker-report.json");m=read(d/"meter.json");q=read(d/"r39-digest.json")
                need(r["original_R36_oracle"] is True and w["status"]==q["status"]=="PASS"
                     and r["mode"]==q["mode"]==m["mode"]==mode and q["arm"]==m["arm"]==arm
                     and m["limits"]==dict(cpu_usec=175000000,wall_ns=240000000000)
                     and m["refusal"] is None and m["drained"] is True and m["elapsed_ns"]<=240000000000
                     and m["monitor_cpu_usec"]<=5000000 and m["total_observed_cpu_usec"]<=180000000
                     and m["total_observed_cpu_usec"]==m["cpu_delta"]["usage_usec"]+m["monitor_cpu_usec"],"meter")
                sem=p.semantic(d/("live-"+mode))
                need(len(sem)==ref["semantic_members"]==106 and sha(json.dumps(sem,**KW).encode())==ref["semantic_sha256"],"exact_semantics")
                stats=r["aliases"][0]["stats"]
                need({k:stats[k] for k in ref["candidate_counts"]}==ref["candidate_counts"]
                     and r["shared_reservation"]==dict(bytes=(32 if arm=="candidate" else 36)*MIB,entries=352 if arm=="candidate" else 384),"R30_demand")
                t=q["digest"]
                if arm=="candidate":
                    s=t["stats"]
                    need(t["status"]=="EXACT_UNIFIED_ROOT_DIGEST_OBSERVED" and s["calls"]==13560
                         and s["input_bytes"]==7331394800 and s["hits"]>0
                         and s["original_calls"]==s["calls"]-s["hits"]+s["rechecks"]
                         and s["rechecks"]==1+s["hits"]//128 and t["peak_bytes"]<=SHADOW_CAP
                         and t["peak_entries"]<=SHADOW_ENTRIES and t["guard_bypass"]==0
                         and t["original_alias_restored"] is True and t["cycle_policy_not_cached"] is True,"digest_scope")
                else:
                    need(t is None and w["shared"]["misses"]==2206 and w["shared"]["evictions"]==1822,"baseline")
                old=[x["archive"] for x in w["R6_records"] if x["audit_passed"] is True]
                need(len(old)==1,"R6_audit")
                pair[arm]=dict(cpu_usec=m["total_observed_cpu_usec"],digest=t,shared=w["shared"],
                    R6_private_digest_stats={k:old[0][k] for k in ("sha","gitblob","r22_sha")},
                    semantic_sha256=ref["semantic_sha256"])
            x,y=pair["baseline"],pair["candidate"]
            gain=1-y["cpu_usec"]/x["cpu_usec"]
            ok=y["cpu_usec"]*100<=x["cpu_usec"]*95
            all_pass=all_pass and ok
            rows.append(dict(**pair,gain=gain,pass_margin=ok))
        pairs[mode]=rows
    put(out/"result.json",dict(status="R39_UNIFIED_ROOT_DIAGNOSTIC_COMPLETE",pairs=pairs,
        all_106_semantic_members_exact=True,all_original_R36_oracles_passed=True,
        prior_R38_observation_retained=True,existing_R6_private_cache_full_resident_accounting="NO_DATA",
        next_trial_candidate="unified_root_exact_digest" if all_pass else "NO_CHANGE",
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
