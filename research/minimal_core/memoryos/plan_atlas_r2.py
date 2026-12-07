"""R2: isolate returned plans and bind ordinal traces to actual template identities.
This is a finite research representation, not a hostile-Python security boundary.
The old R1 implementation and all its observations remain intact.
"""
import json
from pathlib import Path
from dataclasses import dataclass
from unittest.mock import patch
from .inputs import blob,h,seal,need
from . import plan_atlas as r1,trace_index as ti,cost_residency as cost
from .plan_atlas import PATH,PIN,BLOB,PRE,RECEIPT,raw
R1_BLOB='23437744d16de23cdc545e3727ae2e54c9b5516c'
NAMES_PIN='e3355fa3d5448191e15cc8cbd9e2fc5073748a6000b05fc0aa64a5673022599c'
_original_atlas=r1.Atlas
_decode=_original_atlas.decode
def verify_index(index):
    need(blob(Path(r1.__file__))==R1_BLOB,'atlas_r1_pin')
    need(type(index) is ti.Index and set(vars(index))=={'roots','names','sizes','paths','byte_count'},'atlas_index_shape')
    need(type(index.names) is tuple and h(seal(index.names))==NAMES_PIN,'atlas_template_identity')
    need(type(index.roots) is tuple and index.roots==tuple(k for kind,k in index.names if kind=='root'),'atlas_root_identity')
    need(type(index.sizes) is dict and set(index.sizes)==set(index.names) and all(type(v) is int and v>0 for v in index.sizes.values()),'atlas_size_domain')
    need(type(index.paths) is dict and set(index.paths)==set(index.roots) and all(type(v) is tuple for v in index.paths.values()),'atlas_path_domain')
    need(type(index.byte_count) is int and index.byte_count==2261,'atlas_byte_count')
    r1.verify_index(index)

@dataclass(frozen=True,slots=True,init=False)
class Atlas:
    roots:tuple
    templates:tuple
    bytes:int
    _profile:bytes
    _records:tuple
    def __init__(self,index,path=PATH):
        verify_index(index)
        old=_original_atlas(index,path)
        object.__setattr__(self,'roots',tuple(old.roots))
        object.__setattr__(self,'templates',tuple(old.templates))
        object.__setattr__(self,'bytes',old.bytes)
        object.__setattr__(self,'_profile',seal(old.profile))
        object.__setattr__(self,'_records',tuple((keys,seal(row)) for keys,row in old.rows.items()))
    @property
    def profile(self):return json.loads(self._profile)
    @property
    def rows(self):return {k:json.loads(v) for k,v in self._records}
    def row(self,keys):
        for k,data in self._records:
            if k==keys:return json.loads(data)
        return None
    def lookup(self,keys,value=None):
        q=cost.profile(value);keys=tuple(keys)
        need(all(type(k) is str and k in self.roots for k in keys),'NO_DATA:atlas_root')
        need(len(keys)==len(set(keys)),'atlas_duplicate_request')
        if q!=self.profile:return None
        row=self.row(keys)
        # All nested lists, including skipped, originate from a fresh decode
        # of immutable row bytes, never from a persistent mutable object.
        return None if row is None else _decode(self,row)

def resolve(index,keys,value=None,*,atlas=None,fresh=None):
    keys=tuple(keys);q=cost.profile(value)
    if atlas is None:atlas=Atlas(index)
    else:
        verify_index(index)
        need(type(atlas) is Atlas and atlas.roots==index.roots,'atlas_instance')
    choice=atlas.lookup(keys,q)
    if choice is not None:
        route=dict(route='exact_plan_hit',fresh_calls=0,source_plan_sha256=atlas.row(keys)['plan_sha256'],reused_predecessor_model_cost=True,authority=False)
    else:
        fn=cost.plan if fresh is None else fresh
        choice=fn(index,keys,q)
        route=dict(route='fresh_plan_miss',fresh_calls=1,source_plan_sha256=None,reused_predecessor_model_cost=False,authority=False)
    return choice,route

def certify(index):
    verify_index(index)
    # Reuse original independent source-plan reconstruction, but exercise
    # the immutable representation. No original file is modified.
    with patch.object(r1,'Atlas',Atlas):
        return r1.certify(index)
