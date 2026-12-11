"""R40 R4: invocation-local reuse of two pure historical reconstruction functions.
No path, current owner, transcript, clock, worker, lock, or capability is cached.
Every Archive construction still reads and verifies the actual files. Only exact
already-read image/inventory bytes, and exact typed historical replay inputs, can
reuse the computed result. Trusted local instrumentation, not a production API.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import copy,hashlib,json,pickle,struct,threading,time
from contextlib import contextmanager
from pathlib import Path
def need(ok,why):
    if not ok:raise ValueError(why)
def raw(x):return (json.dumps(x,sort_keys=True,separators=(",",":"),ensure_ascii=False,allow_nan=False)+"\n").encode()
def blob(p):
    b=Path(p).read_bytes();return hashlib.sha1(b"blob "+str(len(b)).encode()+b"\0"+b).hexdigest()
def freeze(x):
    """Exact typed input tree, not an equality of hashes or coerced JSON."""
    t=type(x)
    if t in (str,bytes,int,bool,type(None)):return (t,x)
    if t is float:return (t,struct.pack(">d",x))
    if t is list or t is tuple:return (t,tuple(freeze(v) for v in x))
    if t is dict and all(type(k) is str for k in x):
        # Preserve original order as well as values; no equality weakening.
        return (t,tuple((k,freeze(v)) for k,v in x.items()))
    raise TypeError("unsupported historical input")
class Memo:
    def __init__(self,label,fn,key,immutable,clone,bad):
        self.label=label;self.fn=fn;self.key=key;self.immutable=immutable
        self.clone=clone;self.bad=bad;self.cache={};self.first=None
        self.owner=threading.get_ident();self.calls=0;self.hits=0;self.misses=0;self.bypass=0
        self.original_ns=0;self.hit_ns=0;self.key_ns=0
    def __call__(self,*args):
        self.calls+=1
        if threading.get_ident()!=self.owner:
            self.bypass+=1;return self.fn(*args)
        t=time.process_time_ns();k=self.key(*args);self.key_ns+=time.process_time_ns()-t
        if k is None:
            self.bypass+=1;return self.fn(*args)
        if k in self.cache:
            self.hits+=1;t=time.process_time_ns()
            result=self.cache[k] if self.immutable else pickle.loads(self.cache[k])
            self.hit_ns+=time.process_time_ns()-t;return result
        if len(self.cache)>=128:
            self.bypass+=1;return self.fn(*args)
        self.misses+=1;t=time.process_time_ns()
        value=self.fn(*args);self.original_ns+=time.process_time_ns()-t
        need(self.key(*args)==k,"r40r4_historical_input_mutation:"+self.label)
        if self.immutable:
            need(type(value) is bytes,"r40r4_decode_result")
            payload=value
        else:
            need(type(value) is dict,"r40r4_replay_result")
            # Only internally generated pickle data is ever decoded.
            payload=pickle.dumps(value,protocol=5)
        self.cache[k]=payload
        if self.first is None:self.first=self.clone(args)
        return payload if self.immutable else pickle.loads(payload)
    def metrics(self):
        return dict(label=self.label,calls=self.calls,hits=self.hits,misses=self.misses,bypasses=self.bypass,
            entries=len(self.cache),original_cpu_ns=self.original_ns,hit_decode_cpu_ns=self.hit_ns,key_cpu_ns=self.key_ns)
    def audit(self):
        need(self.first is not None and self.hits>0,"r40r4_no_reuse:"+self.label)
        args=self.first;original=self.fn(*args);a=self(*args);b=self(*args)
        need(a==b==original,"r40r4_exact_recheck:"+self.label)
        if not self.immutable:
            need(a is not b and type(a) is dict,"r40r4_return_alias")
            a["r40r4_mutation_fixture"]=True
            need(self(*args)==original,"r40r4_mutable_return")
        bad=self.bad(args);n=len(self.cache);errors=[]
        need(self.key(*bad)!=self.key(*args),"r40r4_bad_key")
        for fn in (self.fn,self):
            try:fn(*bad)
            except ValueError as e:errors.append((type(e).__name__,str(e)))
            else:raise ValueError("r40r4_invalid_input_open:"+self.label)
        need(len(errors)==2 and errors[0]==errors[1] and len(self.cache)==n,"r40r4_refusal_mismatch")
        return dict(**self.metrics(),exact_original_recheck=True,changed_input_refused=True,
            failed_result_not_cached=True,immutable_bytes_or_fresh_copy=True,refusal=errors[0][1])
@contextmanager
def install(root):
    import bound_archive as ba
    import terminal_read as tr
    # Source pins are checked on the actual imported modules, not a filename
    # merely supplied by the harness.
    pins=((ba,"d7d6f9d57e137c7df95295cef59a5a909a850bc2"),
          (tr,"a98d3a45974c503e73422b000c701b77ae1f207c"),
          (tr.codec,"558ea0c5707d87ec90b36b8e6944f6f909f1cfce"),
          (tr.r22,"35a6230a7609af6a41a752a23166ef67fa2016f9"),
          (tr.core,"2724d61bf605936d6fed48715a5c9215791dc265"))
    need(all(Path(m.__file__).resolve().is_relative_to(root.resolve()) and blob(m.__file__)==p for m,p in pins),
         "r40r4_import_source_pin")
    archive=ba.Archive
    restore=archive.restore;inventory=archive.inventory;codec=tr.codec;unpack=codec.unpack
    replay=tr.replay_record;restore_record=tr.r22.restore;replay_archive=tr.r22.replay_archive
    def archive_key(obj,key):
        if (type(obj) is not archive or type(key) is not str or obj.codec is not codec or
            archive.inventory is not inventory or getattr(obj.inventory,"__func__",None) is not inventory or
            codec.unpack is not unpack or type(obj._image_bytes) is not bytes or type(obj._inventory_bytes) is not bytes):
            return None
        return (obj._image_bytes,obj._inventory_bytes,key)
    def replay_key(rec):
        if type(rec) is not dict or tr.r22.restore is not restore_record or tr.r22.replay_archive is not replay_archive:return None
        try:return freeze(rec)
        except TypeError:return None
    def bad_archive(args):
        obj,key=args;changed=copy.copy(obj);changed._inventory_bytes=b"{}"
        return (changed,key)
    def bad_replay(args):
        rec=copy.deepcopy(args[0]);rec["raw"]+=b" ";return (rec,)
    ma=Memo("Archive.restore",restore,archive_key,True,lambda a:(copy.copy(a[0]),a[1]),bad_archive)
    mr=Memo("terminal_read.replay_record",replay,replay_key,False,copy.deepcopy,bad_replay)
    # Plain function descriptor is required for the instance method.
    def restored(obj,key):return ma(obj,key)
    def replayed(rec):return mr(rec)
    archive.restore=restored;tr.replay_record=replayed
    try:yield (ma,mr)
    finally:
        archive.restore=restore;tr.replay_record=replay
        ma.cache.clear();mr.cache.clear()
