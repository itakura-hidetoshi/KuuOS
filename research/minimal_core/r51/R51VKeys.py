"""FADE only. Disposable per-owner encoder, synthetic data. No decision reuse."""
import copy,io,pickle,pickletools,time,os,threading,hashlib,sys,json
from pathlib import Path
def need(x,why):
    if not x:raise ValueError(why)
# Verbatim oracle from the pinned v7.08 R65 R6 file.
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


# End pinned oracle
oracle=fast_key
class Scratch:
    def __init__(self):
        self.owner=os.getpid(),threading.get_ident()
        self.busy=False
        self.reset()
    def reset(self):
        self.stream=io.BytesIO()
        self.encoder=StrictPickler(self.stream,protocol=4)
        self.encoder.fast=True
    def __call__(self,x):
        if self.busy or self.owner!=(os.getpid(),threading.get_ident()):
            return oracle(x)
        self.busy=True
        try:
            self.stream.seek(0)
            self.stream.truncate(0)
            self.encoder.clear_memo()
            self.encoder.dump(x)
            end=self.stream.tell()
            # Never expose the unused tail of a prior encoding.
            key=self.stream.getvalue()
            if end>131072:self.reset()
            return key
        except BaseException:
            self.reset()
            raise
        finally:self.busy=False
class Adaptive:
    # Last length is a dispatch hint only. Never reuse a key by length.
    def __init__(self):
        self.scratch=Scratch()
        self.large=False
    def __call__(self,x):
        key=oracle(x) if self.large else self.scratch(x)
        self.large=len(key)>=65536
        return key
ref=key_selftest()
fast_key=Adaptive()
need(key_selftest()==ref,'strict')
cycle=[];cycle.append(cycle)
for fn in (oracle,fast_key):
    try:fn(cycle)
    except (ValueError,RecursionError):pass
    else:raise ValueError('cycle')
items=[dict(i=i,numbers=[i,-i,2**100,True,1.0,-0.0,None],data='空'*n) for i,n in enumerate([0,1,17,512,4096,22000,48000])]
n=0
for j in range(64):
    for item in items[::1 if j%2 else -1]:
        item['i']=j
        raw=fast_key(item)
        need(raw==oracle(item),'difference')
        verify_encoding(raw);n+=1
def measure(fn,data,count):
    start=time.process_time_ns()
    for _ in range(count):
        for x in data:fn(x)
    return time.process_time_ns()-start
result=[]
for xs,count in [(items[:3],5000),(items[3:5],1000),(items[5:],100)]:
    order='ABBA'+'BAAB'
    times=[measure(oracle if k=='A' else fast_key,xs,count) for k in order]
    result.append(dict(order=order,cpu_ns=times,operations_per_block=count*len(xs),lengths=list(map(lambda x:len(oracle(x)),xs))))
print(json.dumps(dict(oracle=ref,exact=n,cycle_refused=True,times=result,decision='FADE',production=False)))
