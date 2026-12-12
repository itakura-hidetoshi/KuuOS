"""R65 R6: exact already-read historical archive reconstruction reuse.
Keep each actual Archive prefix read, source/receipt/inventory check, every
SQLite/owner/clock/resource/IPC gate, and original R2/R64 final verification.
Reuse only the pure historical constructor suffix and digests of exact bytes;
no current I/O, live qualification, or path identity is cached.
Preserve R5 exact replay key improvement. Read-only kernel observation remains
fresh with unchanged 20ms poll interval. Research candidate only.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import ast,copy,hashlib,importlib.util,io,json,os,pickle,pickletools,shutil,subprocess,sys,tempfile,threading,time,types
from contextlib import contextmanager
from pathlib import Path
D="research/minimal_core/integration/"
E="research/minimal_core/evidence/integration/"
PARENT="9821e525c9b4d382d4ed1ee0b6fd9c56e5b151bc"
PARENT_TREE="3555f8fd061eb104849d3b514c347f779718b5e3"
R5_TESTED="07024ea410303a8a959da3eb54755350cf51afad"
R5_SOURCE="r65_bounded_whole_cycle_native_r5.py"
R5_BLOB="dbd61e02698245256a1735f442cd3665155c24a4"
R5_E=E+"central-core-native-r21-r65-r5-48928827798-1/"
R5_RECEIPT="42113a37e3ec9e2e750ef45159c7a4144da27beb"
R5_RECEIPT_SHA="de190dc411d976bc09f0021cdf6f97c5e118a94460f19706452aedd7bd25a195"
R5_ZIP="2103e19ed602007331a60c6c8e584723ffaca53f1a3cee2f45a106f0ee8d7b91"
R5_BOOT="3045d2e4-03d8-4d0d-acac-eb94d6e64593"
R5_RUNNER="GitHub Actions 1000448889"
MAIN5="546d6cc832838db839c3ef01889830eed5ae16c3"
MAIN6="071957504b510c9e92544f9b7f08d1f2c5f2b318"
MAIN6_TREE="ddfcd09f741e299d4731ccebd99e3e08dad03e76"
EXECUTION_MAIN="c9ba6e403ab71ce2fd0f9b021a09261f2a559996"
ADDED6="formal/KUOS/Architecture/QiC60StrictKuuHigherReplacementDescentV6_74.lean"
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

def main_relation(repo,root):
    need(rev(repo,MAIN6+"^{tree}")==MAIN6_TREE and rev(root,"HEAD")==EXECUTION_MAIN,"r6_main_pin")
    need(git(repo,"diff","--no-renames","--name-status",MAIN5,MAIN6).decode().splitlines()==["A\t"+ADDED6],"r6_main_delta")
    for n in ("runtime","research",".github"):
        need(rev(repo,EXECUTION_MAIN+":"+n)==rev(repo,MAIN5+":"+n)==rev(repo,MAIN6+":"+n),"r6_native_subtree:"+n)
    return dict(observed_main=MAIN6,observed_tree=MAIN6_TREE,execution_main=EXECUTION_MAIN,native_subtrees_unchanged=True,only_added_path=ADDED6,execution_on_observed_main_certified=False)

def stage(repo,r5,r4,r3,r2,fixed,root,out,archive2,archive3,archive4,archive5):
    need(rev(repo,"HEAD^")==PARENT and rev(repo,PARENT+"^{tree}")==PARENT_TREE and rev(repo,PARENT+"^")==R5_TESTED and rev(r5,"HEAD")==R5_TESTED and rev(repo,"HEAD:"+D+R5_SOURCE)==R5_BLOB,"r6_fixed_parent")
    relation=main_relation(repo,root)
    prior=load(r5/D/R5_SOURCE,R5_BLOB,"r6_fixed_R5")
    prior.stage(r5,r4,r3,r2,fixed,root,out,archive2,archive3,archive4)
    arc=load(root/D/R62_SOURCE,R62_BLOB,"r6_archive")
    r=arc.archive(repo,archive5,R5_E,PARENT,R5_RECEIPT,R5_ZIP,298);d=repo/R5_E
    need(h((d/"receipt.json").read_bytes())==R5_RECEIPT_SHA and r["status"]=="R65_R5_HOLD" and r["tested_head"]==R5_TESTED and r["run_id"]=="48928827798" and r["runner"]==R5_RUNNER and r["observed_main_at_publication"]==MAIN5 and r["authority"] is r["execution_permission"] is r["production_activation"] is False,"r6_R5_receipt")
    need(boot()!=R5_BOOT and os.environ["RUNNER_NAME"]!=R5_RUNNER,"r6_distinct_R5_runner")
    c=read(d/"r65-cycle-normal.json");cr=d/"reexecution/replay/crash";fr=d/"reexecution/replay/fresh/r53-normal";old=read(cr/"r62-normal.json");hist=read(cr/"r65-r5-history-normal.json");ad=read(d/"r65-fresh-admission-normal.json")
    need(c["boot"]==old["boot"]==hist["boot"]==R5_BOOT and c["total_cpu_usec"]==180049003 and c["total_cpu_usec"]==c["cgroup_cpu"]["usage_usec"]+c["monitor_cpu_usec"] and c["monitor_cpu_usec"]==2077481 and c["elapsed_ns"]==170925633533 and c["refusal"]=="CPU_BUDGET" and c["exit_code"]==-9 and c["drained"] is c["kill_issued"] is True,"r6_R5_cycle")
    need(old["total_cpu_usec"]==127374468 and old["supervisor_cpu_usec"]==4112645 and old["completion_unconfirmed"] is old["actual_service_sigkill"] is old["old_requests_refused"] is True and ad["remaining_cpu_usec"]==52502582,"r6_R5_old_budget")
    s=hist["records"][0];k=s["key_stats"]
    need(hist["audit_passed"] is True and s["audit_passed"] is True and s["actual"]["calls"]==4641 and s["actual"]["hits"]==4634 and s["actual"]["key_cpu_ns"]==607361735 and k["periodic_full_rechecks"]==9,"r6_R5_reuse_observed")
    need((fr/"r59-use-04.json").is_file() and not (fr/"r59-use-05.json").exists() and not (fr/"r60-execution-use.json").exists() and not (d/"r65-cycle-optimized.json").exists() and not (d/"result.json").exists(),"r6_R5_no_completion")
    put(out/"r65-r6-prior-R5-audit.json",dict(archive_members=298,archive_sha256=R5_ZIP,receipt_blob=R5_RECEIPT,receipt_sha256=R5_RECEIPT_SHA,exact_git_bytes=True,prior_boot=R5_BOOT,prior_runner=R5_RUNNER,prior_cycle_cpu_usec=c["total_cpu_usec"],prior_old_supervisor_cpu_usec=old["supervisor_cpu_usec"],prior_history_hits=4634,prior_history_key_cpu_ns=607361735,prior_last_fresh_stage=4,prior_R5_remains_failed=True,main_relation=relation,**FLAGS))

class ByteDigestMemo:
    """Compute original digest for exact bytes, never use digest as a cache key.
    Retain at most 64 MiB / 512 byte strings; larger/unrecognized inputs bypass.
    Used only by historical prefix and historical input construction.
    """
    def __init__(self,fn):
        self.fn=fn;self.values={};self.bytes=0;self.hits=0;self.misses=0;self.bypasses=0
        self.first=None;self.owner=(os.getpid(),threading.get_ident())
    def __call__(self,b):
        if type(b) is not bytes or (os.getpid(),threading.get_ident())!=self.owner:
            self.bypasses+=1;return self.fn(b)
        if b in self.values:
            self.hits+=1;return self.values[b]
        value=self.fn(b);self.misses+=1
        if len(self.values)<512 and self.bytes+len(b)<=64*1024*1024:
            self.values[b]=value;self.bytes+=len(b)
            if self.first is None:self.first=b
        return value
    def report(self):
        return dict(hits=self.hits,misses=self.misses,bypasses=self.bypasses,entries=len(self.values),key_bytes=self.bytes)
    def audit(self):
        stats=self.report();need(self.first is not None and self.hits>0,"r6_digest_no_reuse")
        b=self.first;bad=b+b" "
        need(self(b)==self.fn(b) and self(bad)==self.fn(bad) and self.fn(b)!=self.fn(bad),"r6_digest_exact_bytes")
        return dict(stats,original_recomputed=True,changed_bytes_recomputed=True)

class ArchiveMemo:
    """Split the pinned historical constructor at its exact read/parse boundary.
    Prefix is executed from the original AST every time. Suffix is the original
    pure AST; cached output consists solely of four immutable serialized fields.
    """
    fields=("_bindings","_tips","_successors","_memorials")
    def __init__(self,ba,tr,root):
        self.ba=ba;self.tr=tr;self.cls=ba.Archive;self.original=self.cls.__init__
        self.owner=(os.getpid(),threading.get_ident())
        self.calls=0;self.hits=0;self.misses=0;self.bypasses=0;self.prefix_ns=0;self.suffix_ns=0
        self.input_calls=0;self.input_ns=0;self.cache={};self.first=None
        pins=((ba,"d7d6f9d57e137c7df95295cef59a5a909a850bc2"),
              (tr,"a98d3a45974c503e73422b000c701b77ae1f207c"),
              (tr.codec,"558ea0c5707d87ec90b36b8e6944f6f909f1cfce"),
              (tr.r22,"35a6230a7609af6a41a752a23166ef67fa2016f9"),
              (tr.core,"2724d61bf605936d6fed48715a5c9215791dc265"))
        for m,pin in pins:
            p=Path(m.__file__).resolve()
            need(p.is_relative_to(root.resolve()) and blob(p.read_bytes())==pin,"r6_source_pin:"+m.__name__)
        src=Path(ba.__file__).read_bytes()
        cls=next(x for x in ast.parse(src).body if isinstance(x,ast.ClassDef) and x.name=="Archive")
        node=next(x for x in cls.body if isinstance(x,ast.FunctionDef) and x.name=="__init__")
        matches=[i for i,x in enumerate(node.body) if ast.unparse(x)=="self.codec = codec"]
        need(len(matches)==1,"r6_constructor_boundary")
        cut=matches[0]+1
        # The suffix has no reads of paths, clocks, providers, or external state.
        tail=ast.Module(body=node.body[cut:],type_ignores=[])
        forbidden={"directory","evidence","read_file","Path","open"}
        need(not any(isinstance(x,ast.Name) and x.id in forbidden for x in ast.walk(tail)),"r6_suffix_io_domain")
        self.sha=ByteDigestMemo(ba.sha);self.gitblob=ByteDigestMemo(ba.git_blob)
        self.r22h=ByteDigestMemo(tr.r22.h)
        def part(name,body,env):
            f=copy.deepcopy(node);f.name=name;f.body=copy.deepcopy(body)
            ns={};exec(compile(ast.fix_missing_locations(ast.Module(body=[f],type_ignores=[])),str(ba.__file__),"exec"),env,ns)
            return ns[name]
        # The prefix retains all calls and checks. Only digest computations
        # use an equality-of-actual-bytes memo in these private globals.
        pg=dict(ba.__dict__,sha=self.sha,git_blob=self.gitblob)
        self.prefix=part("r6_original_archive_prefix",node.body[:cut],pg)
        self.suffix=part("r6_original_archive_suffix",node.body[cut:],ba.__dict__)
        self.funcs=tuple((n,getattr(self.cls,n)) for n in ("restore","inventory","graph"))
        self.globals=tuple((n,getattr(ba,n)) for n in ("sha","git_blob","seal","digest","need","Binding","IMAGE","GRAPH","INVENTORY","MEMBERS","CODEC_BLOB","EVIDENCE_BLOB","read_file"))
        self.codec_fns=tuple((n,getattr(tr.codec,n)) for n in ("unpack","affected","seal","h","need"))
        self.original_inputs=tr.r22.inputs
        self.inputs_code=tr.AuthenticatedArchive.__init__.__code__
        g=dict(self.original_inputs.__globals__,h=self.r22h)
        self.fast_inputs=types.FunctionType(self.original_inputs.__code__,g,self.original_inputs.__name__,self.original_inputs.__defaults__,self.original_inputs.__closure__)
    def active(self):
        return (os.getpid(),threading.get_ident())==self.owner and all(getattr(self.cls,n) is v for n,v in self.funcs) and all(getattr(self.ba,n) is v for n,v in self.globals) and all(getattr(self.tr.codec,n) is v for n,v in self.codec_fns)
    def image(self,obj):
        return (obj._image_bytes,obj._graph_bytes,obj._inventory_bytes)
    def result(self,obj):
        r=tuple(getattr(obj,n) for n in self.fields)
        need(all(type(v) is bytes for v in r),"r6_archive_result_type")
        return r
    def init(self,obj,directory,codec,evidence=None):
        self.calls+=1
        if type(obj) is not self.cls or codec is not self.tr.codec or not self.active():
            self.bypasses+=1;return self.original(obj,directory,codec,evidence)
        t=time.process_time_ns();self.prefix(obj,directory,codec,evidence);self.prefix_ns+=time.process_time_ns()-t
        key=self.image(obj);need(all(type(x) is bytes for x in key),"r6_archive_input_type")
        if key in self.cache:
            self.hits+=1
            for n,v in zip(self.fields,self.cache[key]):setattr(obj,n,v)
            return
        self.misses+=1;t=time.process_time_ns()
        self.suffix(obj,directory,codec,evidence);self.suffix_ns+=time.process_time_ns()-t
        need(self.image(obj)==key,"r6_archive_input_mutation")
        value=self.result(obj)
        if len(self.cache)<8 and sum(map(len,key))<=32*1024*1024:
            self.cache[key]=value
            if self.first is None:self.first=key
    def inputs(self,*a,**kw):
        f=sys._getframe(1)
        try:allowed=f.f_code is self.inputs_code and self.active()
        finally:del f
        if not allowed:return self.original_inputs(*a,**kw)
        self.input_calls+=1;t=time.process_time_ns()
        try:return self.fast_inputs(*a,**kw)
        finally:self.input_ns+=time.process_time_ns()-t
    def report(self):
        return dict(calls=self.calls,hits=self.hits,misses=self.misses,bypasses=self.bypasses,entries=len(self.cache),fresh_prefix_calls=self.hits+self.misses,prefix_cpu_ns=self.prefix_ns,original_suffix_cpu_ns=self.suffix_ns,actual_r22_inputs_calls=self.input_calls,r22_inputs_cpu_ns=self.input_ns,sha=self.sha.report(),gitblob=self.gitblob.report(),r22_sha=self.r22h.report())
    def audit(self):
        stats=self.report();need(self.first is not None and self.hits>0 and self.input_calls>0 and self.active(),"r6_actual_archive_reuse_missing")
        k=self.first;expected=self.cache[k];obj=self.cls.__new__(self.cls)
        obj._image_bytes,obj._graph_bytes,obj._inventory_bytes=k;obj.codec=self.tr.codec
        self.suffix(obj,None,self.tr.codec,None)
        need(self.result(obj)==expected,"r6_original_archive_suffix")
        obj._bindings=b"{}";need(self.cache[k]==expected,"r6_archive_result_alias")
        changed=(k[0],k[1]+b" ",k[2]);need(changed!=k and changed not in self.cache,"r6_archive_input_exact")
        return dict(stats,original_suffix_recomputed=True,immutable_fields_isolated=True,full_bytes_key=True,fresh_prefix_every_reuse=True,digest_audits=[self.sha.audit(),self.gitblob.audit(),self.r22h.audit()])
@contextmanager
def archive_optimization(root):
    import bound_archive as ba
    import terminal_read as tr
    m=ArchiveMemo(ba,tr,root)
    def init(obj,directory,codec,evidence=None):return m.init(obj,directory,codec,evidence)
    def inputs(*a,**kw):
        # Keep original constructor caller identity when dispatching.
        f=sys._getframe(1)
        try:allowed=f.f_code is m.inputs_code and m.active()
        finally:del f
        if not allowed:return m.original_inputs(*a,**kw)
        m.input_calls+=1;t=time.process_time_ns()
        try:return m.fast_inputs(*a,**kw)
        finally:m.input_ns+=time.process_time_ns()-t
    m.cls.__init__=init;tr.r22.inputs=inputs
    try:yield m
    finally:m.cls.__init__=m.original;tr.r22.inputs=m.original_inputs;m.cache.clear()

def archive_preflight(root,out):
    setup=load(root/D/"r38_native_clock_sandbox.py","3f93f839bcaf958271db66593d315cfb2812ca70","r6_bootstrap")
    setup.setup(root)
    import terminal_read as tr
    import bound_archive as ba
    cache=load(root/D/R40_SOURCE,R40_BLOB,"r6_preflight_cache")
    r21=root/"research/minimal_core/memoryos/data/r21";r23=root/"research/minimal_core/memoryos/data/r23"
    need(r21.is_dir() and r23.is_dir(),"r6_fixture_paths")
    def projection(x):
        return (tuple((k,v) for k,v in vars(x.archive).items() if k!="codec"),x.records,x.states)
    def sample():
        t=time.process_time_ns();xs=[projection(tr.AuthenticatedArchive(root,r21,r23)) for _ in range(4)]
        return xs,time.process_time_ns()-t
    def refuse(fn):
        try:fn()
        except ValueError as e:return (type(e).__name__,str(e))
        raise ValueError("r6_tampered_file_open")
    with cache.install(root):
        original,old_ns=sample()
        reads0=[];original_read=ba.read_file
        # Independent read-count comparison on fresh source; actual function
        # called, not substituted archive bytes.
        def tracked(p):
            reads0.append(str(p));return original_read(p)
        ba.read_file=tracked
        try:
            x=projection(tr.AuthenticatedArchive(root,r21,r23));baseline_reads=list(reads0);reads0.clear()
            with archive_optimization(root) as memo:
                optimized,new_ns=sample()
                need(optimized==original and all(a==x for a in optimized),"r6_preflight_exact")
                need(reads0==baseline_reads*4,"r6_preflight_fresh_prefix_reads")
                a=memo.audit()
                with tempfile.TemporaryDirectory(prefix="r6-historical-refusal-") as td:
                    p=Path(td)/"archive";shutil.copytree(r23,p)
                    q=p/"root-inventory.json";q.chmod(0o600);q.write_bytes(q.read_bytes()+b" ")
                    one=refuse(lambda:memo.original(ba.Archive.__new__(ba.Archive),p,tr.codec))
                    two=refuse(lambda:ba.Archive(p,tr.codec))
                    need(one==two and one[1]=="member_pin:root-inventory.json","r6_preflight_tamper")
            report=dict(actual_historical_preflight=True,repetitions=4,baseline_cpu_ns=old_ns,optimized_cpu_ns=new_ns,exact_projection=True,actual_prefix_reads_per_constructor=len(baseline_reads),all_prefix_read_sequences_equal=True,altered_file_refused=True,refusal=one[1],archive_stats=a,**FLAGS)
        finally:ba.read_file=original_read
    put(out/"r65-r6-archive-preflight.json",report);print(raw(report).decode(),flush=True)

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
        with original_install(p) as memos, archive_optimization(root) as arc:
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
                    a["archive"]=arc.audit()
                    need(a["actual"]["hits"]>0 and a["key_stats"]["periodic_full_rechecks"]>0,"r6_no_observed_fast_reuse")
                    a["audit_passed"]=True
                except BaseException as exc:
                    a["audit_passed"]=False;a["audit_error"]=repr(exc);a["archive_partial"]=arc.report();records.append(a)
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
        report=dict(kind=kind,mode=mode,boot=boot(),pid=os.getpid(),candidate_blob=blob(HERE.read_bytes()),scope="pinned_R40_key_and_exact_read_historical_archive_suffix",current_sqlite_reads_locks_meta_cached=False,current_worker_clock_resource_authority_cached=False,cache_shared_across_invocations=False,canonical_source_modified=False,original_worker_exception=original_exception,key_selftest=tests,records=records,audit_passed=len(records)==1 and records[0]["audit_passed"] is True,**FLAGS)
        put(out/("r65-r6-history-"+mode+".json"),report)
        if not original_exception:need(report["audit_passed"],"r5_actual_path_audit")

def fast_table(g,path):
    # Same textual parser and duplicate/decimal checks, but avoid Path.open
    # and repeated Path construction. Every call still reads the kernel file.
    rows={}
    with io.FileIO(path,"r") as f:data=f.readall().decode()
    for line in data.splitlines():
        k,v=line.split();g["need"](k not in rows and v.isdecimal(),"r37_counter_domain");rows[k]=int(v)
    return rows
def optimize_meter(fn,root):
    g=fn.__globals__;p=Path(fn.__code__.co_filename).resolve()
    need(p==(root/D/"r37_whole_worker_observation.py").resolve() and blob(p.read_bytes())==METER_BLOB,"r5_meter_pin")
    original_identity=g["identity"];original_sample=g["sample"];original_table=g["table"]
    def identity(pid):
        prefix="/proc/"+str(pid)+"/"
        with io.FileIO(prefix+"stat","r") as f:stat=f.readall().decode().rsplit(")",1)[1].split()
        with io.FileIO(prefix+"cgroup","r") as f:group=f.readall().decode().strip()
        with io.FileIO(prefix+"cmdline","r") as f:argv=g["h"](f.readall())
        return dict(pid=pid,start_ticks=int(stat[19]),ppid=int(stat[1]),cgroup=group,argv_sha256=argv)
    def sample(group,identities,rootpid):
        with io.FileIO(str(group)+"/cgroup.procs","r") as f:pids=f.readall().decode().split()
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
    v.table=lambda path:fast_table(v.__dict__,path)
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
    v=r2_at(r2);p=read(out/"r65-r4-prior-R3-audit.json");p4=read(out/"r65-r5-prior-R4-audit.json");p5=read(out/"r65-r6-prior-R5-audit.json");pre=read(out/"r65-r6-archive-preflight.json");f=read(out/"r65-r3-fault-preflight.json")
    need(p5["prior_R5_remains_failed"] is p5["exact_git_bytes"] is pre["exact_projection"] is pre["all_prefix_read_sequences_equal"] is pre["altered_file_refused"] is True and p5["archive_members"]==298 and p5["prior_boot"]!=boot() and p5["main_relation"]==main_relation(repo,root),"r6_prior_preflight")
    need(p["exact_git_bytes"] is p["prior_R3_remains_failed"] is p4["exact_git_bytes"] is p4["prior_R4_remains_failed"] is True and p["archive_members"]==306 and p4["archive_members"]==181 and p["prior_boot"]!=boot() and p4["prior_boot"]!=boot() and f["boot"]==boot() and f["actual_fault_refusals"]==3,"r5_final_prior")
    r3=r3_at(r2.parent/"r65-r3-fixed");r3.fixed_check(r2.parent/"r65-r3-fixed",r2,fixed,root)
    for name,x in f["faults"].items():need(x["cycle_blob"]==blob((out/("r65-cycle-"+name+".json")).read_bytes()),"r5_fault_bytes")
    reports={}
    for mode in MODES:
        c=read(out/("r65-cycle-"+mode+".json"));need(all(x["end_ns"]<=c["start_ns"] for x in f["faults"].values()),"r5_faults_before_cycle")
        for kind,sub in (("old","crash"),("fresh","fresh")):
            d=out/"reexecution/replay"/sub;q=d/("r65-r6-history-"+mode+".json");a=read(q)
            identity=read(d/("r62-"+mode+".json"))["cgroup"]["root_identity"] if kind=="old" else read(d/("cgroup-"+mode+".json"))["root_identity"]
            need(a["kind"]==kind and a["mode"]==mode and a["boot"]==boot() and a["pid"]==identity["pid"] and a["candidate_blob"]==blob(HERE.read_bytes()) and a["audit_passed"] is True and a["current_sqlite_reads_locks_meta_cached"] is a["current_worker_clock_resource_authority_cached"] is a["cache_shared_across_invocations"] is a["canonical_source_modified"] is False,"r5_history_report_binding")
            z=a["records"][0];s=z["audit"];k=z["key_stats"]
            need(z["audit_passed"] is True and z["actual"]["hits"]>0 and k["periodic_full_rechecks"]>0 and all(s[x] is True for x in ("exact_original_recheck","changed_input_refused","failed_result_not_cached","immutable_bytes_or_fresh_copy")) and a["key_selftest"]==key_selftest(),"r5_full_history_audit")
            ar=z["archive"];need(ar["hits"]>0 and ar["actual_r22_inputs_calls"]>0 and ar["fresh_prefix_calls"]==ar["hits"]+ar["misses"] and all(ar[k] is True for k in ("original_suffix_recomputed","immutable_fields_isolated","full_bytes_key","fresh_prefix_every_reuse")) and all(x["hits"]>0 and x["original_recomputed"] is x["changed_bytes_recomputed"] is True for x in ar["digest_audits"]),"r6_archive_audit")
            reports[kind+"-"+mode]=dict(sha256=h(q.read_bytes()),stats=z)
    # Exact original R2 resource / R64 raw-wire oracle remains mandatory.
    v.finish(r2,fixed,root,out);r=read(out/"result.json")
    need(r["whole_cycle_budget_certified"] is True and r["actual_whole_cycle_budget_passes"]==2 and r["actual_nested_fault_refusals"]==3 and r["old_completion_receipts"]==0 and r["actual_stale_request_refusals"]==r["actual_new_completed_operations"]==2 and r["independent_runner_certified"] is False,"r5_exact_cycle_oracle")
    put(out/"r65-r6-result.json",dict(r,status="R65_R6_BOUNDED_WHOLE_CYCLE_NATIVE_SANDBOX_PASS",prior_failure_members=1088,prior_R5_failure_members=298,prior_R5_obstructions_revalidated=True,archive_preflight_sha256=h((out/"r65-r6-archive-preflight.json").read_bytes()),observed_new_main_relation=p5["main_relation"],cache_scope="pinned_R40_key_and_exact_historical_archive_suffix",worker_history_reports=reports,worker_entrypoint_changed=True,canonical_source_unchanged=True,execution_implementation_unchanged=False,faults_preceded_live_cycles=True,R2_oracle_blob=R2_BLOB,R2_oracle_result_sha256=h((out/"result.json").read_bytes()),universal_runner_feasibility=False))
    print(raw(read(out/"r65-r6-result.json")).decode(),flush=True)

if __name__=="__main__":
    op=sys.argv[1]
    if op=="stage":stage(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="archive-preflight":archive_preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="fault-preflight":fault_preflight(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op=="finish":finish(*(Path(x).resolve() for x in sys.argv[2:]))
    elif op in ("outer","inner"):cycle(op,*(Path(x).resolve() for x in sys.argv[2:5]),sys.argv[5],int(sys.argv[6]),int(sys.argv[7]),*sys.argv[8:])
    elif op=="worker":worker(sys.argv[2],*(Path(x).resolve() for x in sys.argv[3:6]),*sys.argv[6:])
    else:raise ValueError("command")
