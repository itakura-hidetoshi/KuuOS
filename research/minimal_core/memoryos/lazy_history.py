"""Selective, reversible R23 template activation through the original codec.

No root or read authority is cached. Bounded template residency is a local
representation choice; the original R23 codec still checks every reached
object digest and the complete root digest on every restore.
"""
import copy,json
from collections import Counter,OrderedDict
from collections.abc import Mapping
from .inputs import h,seal,need
from . import distill_history
from research.minimal_core.r23 import memory_image as codec

def raw(x):return seal(x)+b'\n'
def at(xs,i):
    need(type(i) is int and 0<=i<len(xs),'index_range')
    return xs[i]

class Table(Mapping):
    def __init__(self,owner,kind,source):
        self.owner=owner;self.kind=kind;self.source=source
    def __len__(self):return len(self.source)
    def __iter__(self):return iter(self.source)
    def __contains__(self,key):return key in self.source
    def __getitem__(self,key):
        if key not in self.source:raise KeyError(key)
        return self.owner.template(self.kind,key,self.source[key])

class History:
    def __init__(self,b,pin,root_inventory,*,budget=0,original_codec=codec):
        need(type(b) is bytes and h(b)==pin,'distilled_pin')
        need(type(budget) is int and budget>=0,'resident_budget')
        c=json.loads(b)
        need(raw(c)==b and c['schema']=='r23_ref_string_v1','distilled_schema')
        need(c['strings']==sorted(set(c['strings'])),'string_table')
        self.strings=tuple(c['strings']);body=c['body']
        need(body['schema']=='r23_ref_index_v1','ref_schema')
        self.hashes=tuple(self._string(x) for x in body['hashes'])
        need(self.hashes==tuple(sorted(set(self.hashes))) and all(type(k) is str and len(k)==64 for k in self.hashes),'object_hashes')
        need(len(self.hashes)==len(body['objects']) and set(body['roots'])==set(root_inventory),'inventory')
        self._root_pins={k:v['sha256'] for k,v in root_inventory.items()}
        self.budget=budget;self.codec=original_codec;self.stats=Counter()
        self._cache=OrderedDict();self._resident=0;self._max_resident=0
        self._image=dict(version='r23_exact_memory_image_v1',
            roots=Table(self,'root',body['roots']),
            objects=Table(self,'object',dict(zip(self.hashes,body['objects'],strict=True))))
        self.stats['compact_bytes']=len(b)
    def _string(self,x):
        if type(x) is dict and '@s' in x:
            need(set(x)=={'@s'},'string_marker');return at(self.strings,x['@s'])
        return x
    def _decode(self,x):
        v=self._string(x)
        if v is not x:return v
        if type(x) is dict:
            if '@r' in x:
                need(set(x)=={'@r'},'reference_marker')
                return {self.codec.MARK:at(self.hashes,x['@r'])}
            return {k:self._decode(y) for k,y in x.items()}
        if type(x) is list:return [self._decode(y) for y in x]
        return x
    def template(self,kind,key,value):
        ck=(kind,key)
        if ck in self._cache:
            self.stats['template_hits']+=1
            self._cache.move_to_end(ck)
            return copy.deepcopy(self._cache[ck][0])
        self.stats['template_decodes']+=1
        self.stats[kind+'_decodes']+=1
        result=self._decode(value);size=len(seal(result))
        self.stats['decoded_template_bytes']+=size
        if size<=self.budget:
            while self._cache and self._resident+size>self.budget:
                _,(_,n)=self._cache.popitem(last=False)
                self._resident-=n;self.stats['evictions']+=1
            self._cache[ck]=(copy.deepcopy(result),size);self._resident+=size
            self._max_resident=max(self._max_resident,self._resident)
        return result
    def restore(self,key):
        self.stats['root_requests']+=1
        if key not in self._root_pins:raise self.codec.Missing('root_missing:'+key)
        b=self.codec.unpack(self._image,key,self._root_pins[key])
        need(h(b)==self._root_pins[key],'root_pin')
        return b
    def retire(self):
        self._cache.clear();self._resident=0
        self.stats['retirements']+=1
    def report(self):
        return dict(self.stats,budget=self.budget,resident_bytes=self._resident,peak_resident_bytes=self._max_resident)

def choose_budget(factory,trace,expected,cap=16384):
    # Candidate enumeration is separate from evidence/authority. Byte budget
    # measures canonical template payload only, not Python RSS.
    candidates=[]
    for budget in (0,2048,4096,8192,16384):
        if budget>cap:continue
        model=factory(budget)
        need(all(h(model.restore(k))==expected[k] for k in trace),'candidate_exact')
        before=model.report()
        model.retire()
        need(model.report()['resident_bytes']==0,'candidate_retirement')
        candidates.append(dict(budget=budget,exact=True,stats=before))
    selected=min(candidates,key=lambda r:(r['stats']['template_decodes'],r['stats']['peak_resident_bytes'],r['budget']))
    return selected['budget'],candidates

def bound_reader(legacy,history,archive_type):
    """Use only the metadata admitted by the original Archive constructor.

    The caller must have completed R34 AuthenticatedArchive, not merely
    parsed arbitrary metadata. This is a research adapter within a trusted
    local host, not a new public issuer or replacement for R33/R34.
    """
    class Bound(archive_type):
        def __init__(self):
            need(type(legacy) is archive_type,'legacy_archive_type')
            self.codec=legacy.codec
            for name in ('_graph_bytes','_inventory_bytes','_bindings','_tips','_successors','_memorials'):
                v=getattr(legacy,name);need(type(v) is bytes,'authenticated_metadata')
                setattr(self,name,v)
            need({k:v['sha256'] for k,v in self.inventory().items()}==history._root_pins,'history_root_binding')
            self._history=history
        def restore(self,key):
            if key not in self.inventory():
                # Preserve the original bound archive's exact exception.
                self.binding(key)
                raise RuntimeError('unreachable_binding')
            return self._history.restore(key)
    return Bound()
