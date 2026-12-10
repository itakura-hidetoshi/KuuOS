"""R23 exact memory representation recovery, not a new MemoryOS authority.

Canonical JSON subtrees shared by two or more archive surfaces can be
stored once. Content identity and causal/lineage identity are distinct.
All original files remain available; loss of a referenced object is NO_DATA,
not a synthetic summary. This codec is a research bridge, not a tensor
linearity witness or a replacement for MemoryOS's canonical runtime.
"""
from collections import Counter
from hashlib import sha256
import json

MARK='__r23_exact_ref__'
class Missing(ValueError):pass
class Conflict(ValueError):pass
def need(ok,msg):
    if not ok:raise Conflict(msg)
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(raw):return sha256(raw).hexdigest()
def canonical(raw,kind):
    if kind=='json':
        z=json.loads(raw);need(seal(z)+b'\n'==raw,'noncanonical_json')
    elif kind=='jsonl':
        z=[json.loads(x) for x in raw.splitlines()]
        need(b''.join(seal(x)+b'\n' for x in z)==raw,'noncanonical_jsonl')
    else:raise Conflict('unknown_encoding')
    return z
def render(z,kind):
    return seal(z)+b'\n' if kind=='json' else b''.join(seal(x)+b'\n' for x in z)
def pack(documents):
    counts=Counter();parsed={}
    def scan(x):
        if isinstance(x,(dict,list)):
            if isinstance(x,dict):need(MARK not in x,'reserved_key')
            raw=seal(x)
            if len(raw)>=512:counts[h(raw)]+=1
            for v in (x.values() if isinstance(x,dict) else x):scan(v)
    for key,(kind,raw) in sorted(documents.items()):
        x=canonical(raw,kind);parsed[key]=(kind,raw,x);scan(x)
    pool={}
    def encode(x,top=False):
        if isinstance(x,(dict,list)):
            raw=seal(x);ref=h(raw)
            if len(raw)>=512 and counts[ref]>1 and not top:
                if ref not in pool:pool[ref]=encode(x,True)
                return {MARK:ref}
            if isinstance(x,dict):return {k:encode(v) for k,v in x.items()}
            return [encode(v) for v in x]
        return x
    roots={key:dict(kind=kind,sha256=h(raw),template=encode(x)) for key,(kind,raw,x) in parsed.items()}
    return dict(version='r23_exact_memory_image_v1',roots=roots,objects=pool)
def unpack(p,key,expected):
    need(p['version']=='r23_exact_memory_image_v1','pack_version')
    if key not in p['roots']:raise Missing('root_missing:'+key)
    root=p['roots'][key];need(root['sha256']==expected,'trusted_root_mismatch:'+key)
    cache={};stack=set()
    def decode(x):
        if isinstance(x,dict):
            if MARK in x:
                need(set(x)=={MARK} and type(x[MARK]) is str,'reference_schema')
                ref=x[MARK]
                if ref in cache:return cache[ref]
                if ref not in p['objects']:raise Missing('object_missing:'+ref)
                need(ref not in stack,'reference_cycle')
                stack.add(ref);z=decode(p['objects'][ref]);stack.remove(ref)
                need(h(seal(z))==ref,'object_hash_mismatch:'+ref);cache[ref]=z;return z
            return {k:decode(v) for k,v in x.items()}
        if isinstance(x,list):return [decode(v) for v in x]
        return x
    raw=render(decode(root['template']),root['kind'])
    need(h(raw)==expected,'reconstructed_root_mismatch:'+key)
    return raw

def affected(parents,revoked):
    """Finite overlay following explicit dependency edges.
    Edges include separately named cross-policy historical transports.
    Never infer an edge from shared content or equal terminal phase."""
    seen=set(revoked);need(seen<=set(parents),'unknown_revocation_subject')
    for k,ps in parents.items():
        need(all(p in parents for p in ps),'missing_parent:'+k)
    # Check acyclic topological closure before using it.
    pending={k:set(v) for k,v in parents.items()};done=set()
    while pending:
        ready={k for k,v in pending.items() if v<=done}
        need(bool(ready),'causal_cycle')
        for k in ready:
            if pending[k]&seen:seen.add(k)
            del pending[k]
        done|=ready
    return seen
