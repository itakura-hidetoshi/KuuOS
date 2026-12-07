"""Distilled, externally pinned R23 observation index.

The index predicts finite template accesses. It is not a root, a causal
graph, a certificate of read authority, or a cached successful read.
Original R23 verification and the R41/R52 admission boundaries remain.
"""
import json
from pathlib import Path
from . import dependency_residency as dep,lazy_history as lh
from .inputs import HERE,CORE,h,seal,blob,need
from research.minimal_core.r23 import memory_image as codec

INDEX=HERE/'data/r23_trace_index_v1.json'
INDEX_PIN='1303463810695039dad072d5e643f1b761d0f0d272f7e251dca273b038d97e54'
INDEX_BLOB='d1449a5384bb3973abe0a39955b639b77fdf6887'
SOURCE='e5d655cae58dbc2813087659b9c13f2559340d33b0ce9bdbde8af79622239b1a'
INVENTORY='f97b18a838c39b0f5f141060882c0a3ac2edc78b10babec7730027f60378d526'
CODEC='558ea0c5707d87ec90b36b8e6944f6f909f1cfce'
TRACE_SOURCE='0e2eff6e6292e8ae0f19dc4cc8f067fdfae9c51a'
META=dict(schema='r23_observed_trace_index_v1',source_sha256=SOURCE,
          inventory_sha256=INVENTORY,codec_blob=CODEC,
          trace_source_blob=TRACE_SOURCE,authority=False)

def raw(x):return seal(x)+b'\n'

def names(b,pin,inv):
    need(pin==SOURCE and h(b)==SOURCE,'trace_source_pin')
    need(h(raw(inv))==INVENTORY,'trace_root_inventory_pin')
    need(blob(Path(codec.__file__))==CODEC,'trace_codec_blob')
    need(blob(Path(dep.__file__))==TRACE_SOURCE,'trace_algorithm_blob')
    z=json.loads(b);need(raw(z)==b and z['schema']=='r23_ref_string_v1','trace_source_schema')
    roots=tuple(sorted(z['body']['roots']));need(roots==tuple(sorted(inv)) and len(roots)==25,'trace_roots')
    table=z['strings'];need(table==sorted(set(table)),'trace_strings')
    def value(x):
        if type(x) is dict:
            need(set(x)=={'@s'},'trace_string_marker')
            i=x['@s'];need(type(i) is int and 0<=i<len(table),'trace_string_index')
            return table[i]
        return x
    objects=tuple(value(x) for x in z['body']['hashes'])
    need(objects==tuple(sorted(set(objects))) and len(objects)==len(z['body']['objects'])==93,'trace_objects')
    return roots,tuple([('root',k) for k in roots]+[('object',k) for k in objects])

class Index:
    def __init__(self,data,b,pin,inv):
        need(type(data) is bytes and h(data)==INDEX_PIN,'trace_index_pin')
        self.roots,self.names=names(b,pin,inv)
        z=json.loads(data)
        need(raw(z)==data and set(z)==set(META)|{'encoding','sizes','traces'},'trace_index_schema')
        need(all(type(z[k]) is type(v) and z[k]==v for k,v in META.items()),'trace_index_identity')
        need(z['encoding']=='hex' and len(z['sizes'])==len(self.names)==118 and len(z['traces'])==len(self.roots),'trace_index_domain')
        need(all(type(n) is int and n>0 for n in z['sizes']),'trace_size')
        self.sizes=dict(zip(self.names,z['sizes'],strict=True))
        self.paths={}
        for i,(key,encoded) in enumerate(zip(self.roots,z['traces'],strict=True)):
            need(type(encoded) is str and bool(encoded),'trace_encoding')
            row=bytes.fromhex(encoded)
            need(row.hex()==encoded and row[0]==i and len(row)==len(set(row)),'trace_order')
            need(all(len(self.roots)<=j<len(self.names) for j in row[1:]),'trace_object_index')
            self.paths[key]=tuple(self.names[j] for j in row)
        need(sum(map(len,self.paths.values()))==654,'trace_event_inventory')
        self.byte_count=len(data)
    def events(self,keys):
        keys=tuple(keys)
        need(all(type(k) is str and k in self.paths for k in keys),'NO_DATA:trace_root')
        return [event for k in keys for event in self.paths[k]]
    def plan(self,keys):
        keys=tuple(keys)
        if not keys:return dict(policy='static',budget=0,selected=[],training_requests=0,training_events=0,training_decode_bytes=0,audit=[])
        events=self.events(keys*3);sizes=self.sizes;audit=[]
        for budget in dep.BUDGETS:
            ks,w,benefit=dep.optimal(events,sizes,budget)
            score=dep.simulate(events,sizes,'static',budget,ks)
            need(score['template_hits']==benefit and score['peak_resident_bytes']==w,'knapsack_reconcile')
            audit.append(dict(policy='static',budget=budget,selected=[list(k) for k in ks],**score))
            audit.append(dict(policy='lru',budget=budget,selected=[],**dep.simulate(events,sizes,'lru',budget)))
        choice=min(audit,key=lambda p:(p['template_decodes'],p['peak_resident_bytes'],p['decoded_template_bytes'],p['budget'],p['policy']))
        # The training fields have the same numerical meanings as v3,
        # but here describe a replayed index, NOT actual root restores.
        return dict(policy=choice['policy'],budget=choice['budget'],selected=choice['selected'],training_requests=3*len(keys),training_events=len(events),training_decode_bytes=sum(sizes[k] for k in events),audit=audit)

def open_index(b,pin,inv,path=INDEX):
    path=Path(path)
    need(path.is_file() and not path.is_symlink(),'NO_DATA:trace_index')
    need(blob(path)==INDEX_BLOB,'trace_index_blob')
    return Index(path.read_bytes(),b,pin,inv)

def certify(b,pin,inv):
    """Re-observe the real original codec; compare every ordered trace."""
    roots,ns=names(b,pin,inv);ids={k:i for i,k in enumerate(ns)}
    model=dep.Trace(b,pin,inv,budget=0);rows=[]
    for root in roots:
        start=len(model.events)
        need(h(model.restore(root))==inv[root]['sha256'],'trace_root_restore')
        rows.append([ids[k] for k in model.events[start:]])
    need(len(model.events)==654,'observed_events')
    # Preserve the entire template inventory, even if a template is not
    # reachable on the fixed trace. Its size is not an observed access.
    sizes=[]
    for kind,key in ns:
        k=(kind,key)
        n=len(seal(model._decode(model._image[kind+'s'].source[key])))
        if k in model.sizes:need(model.sizes[k]==n,'observed_size')
        sizes.append(n)
    plain=raw(dict(META,encoding='plain',sizes=sizes,traces=rows))
    packed=raw(dict(META,encoding='hex',sizes=sizes,traces=[bytes(row).hex() for row in rows]))
    need(h(packed)==INDEX_PIN and packed==INDEX.read_bytes(),'actual_trace_index_mismatch')
    index=open_index(b,pin,inv)
    need(all(index.paths[k]==tuple(ns[i] for i in row) for k,row in zip(roots,rows,strict=True)),'trace_roundtrip')
    return index,dict(roots=len(roots),objects=len(ns)-len(roots),templates=len(ns),observed_templates=len(model.sizes),observed_events=len(model.events),root_restores=len(roots),plain_bytes=len(plain),index_bytes=len(packed),index_sha256=h(packed),exact_order=True,authority=False)
