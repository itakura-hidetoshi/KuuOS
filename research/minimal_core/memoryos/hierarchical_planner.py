"""V7 finite evidence-bound hierarchy. Planning data is never read authority.

Fixed historical timing bounds are routing preferences, not guarantees about
another host. No root-count threshold or live policy change is inferred.
"""
import json
from collections import Counter
from contextlib import contextmanager
from pathlib import Path
from unittest.mock import patch
from .inputs import HERE,h,seal,blob,need
from . import trace_index as ti,plan_atlas_r2 as pa,cost_residency as cost

R2_BLOB='6ce765d74d1833e1da90042466d22656e3e460d1'
TRACE_BLOB='a82614d29079f90e31f84445070eadc1e3c530a2'
COST_BLOB='2a1c4f2e31377c8df7a9b83ff015115f11ab41bc'
CALIBRATION={
    '':(19021,793307,369312),
    '000102':(422264,903883,405671),
    '00010205060708090a0b0c0d0e0f10':(1972908,895919,400410),
    '000102030405060708090a0b0c0d0e0f10':(2124410,879128,412643),
    '000102030405060708090a0b0c0d0e0f101112131415161718':(3074946,882032,413405),
}
CAL_SOURCES=(
    ('adaptive-v6-r2','76e06b5cc90dee85fb9a25b2960340268fcaa1b5'),
    ('adaptive-v6-r2-independent','287f8650066984bc8c0b48f10418ec8a16484732'),
)
def scope_code(roots,keys):
    pos={k:i for i,k in enumerate(roots)}
    return bytes(pos[k] for k in keys).hex()

def certify_calibration(index):
    atlas,_=pa.certify(index)
    samples=[]
    for folder,pin in CAL_SOURCES:
        source=HERE/'evidence'/folder
        need(blob(source/'receipt.json')==pin,'calibration_receipt')
        receipt=json.loads((source/'receipt.json').read_bytes())
        for name in ('regression/timing.json','optimized-timings/regression/timing.json'):
            data=(source/name).read_bytes()
            need(h(data)==receipt['files'][name],'calibration_file')
            rows=json.loads(data)
            need(sorted(x['roots'] for x in rows)==[0,3,15,17,25],'calibration_scope')
            need(all(type(x[k]) is int and x[k]>0 for x in rows for k in ('fresh_ns','cold_resolve_ns','warm_resolve_ns')),'calibration_time')
            samples.append({x['roots']:x for x in rows})
    computed={}
    for keys in atlas.rows:
        rows=[sample[len(keys)] for sample in samples]
        computed[scope_code(index.roots,keys)]=(min(x['fresh_ns'] for x in rows),max(x['cold_resolve_ns'] for x in rows),max(x['warm_resolve_ns'] for x in rows))
    need(computed==CALIBRATION,'calibration_exact')
    return dict(scopes=len(computed),measurements=20,source_files=4,exact=True,authority=False,rule='min observed fresh versus max observed cold/warm; fixed historical observations only')

def empty_choice(q):
    # For the empty trace every field of the original v5 planner is zero.
    # This equality is tested against the real v5 planner for each profile.
    cold=dict(policy='static',budget=0,selected=[],template_decodes=0,template_hits=0,decoded_template_bytes=0,peak_resident_bytes=0,resident_bytes=0,config_bytes=0,config_calls=0,workload_cost=0)
    receipt=dict(profile=dict(q),planning_proxy_units=0,planning_cost=0,workload_cost=0,total_modeled_cost=0,cold_workload_cost=0,optimistic_workload_lower_bound=0,examined=1,skipped=[],authority=False)
    return dict(policy='static',budget=0,selected=[],training_requests=0,training_events=0,training_decode_bytes=0,audit=[cold],cost=receipt)

class Session:
    """Owns ephemeral planning layers. The caller supplies freshly admitted keys.

    Only the pinned compact source and inventory survive retirement. There
    is no cached read bundle, coordinator qualification or authorization.
    """
    def __init__(self,b,pin,inv):
        need(type(b) is bytes and pin==ti.SOURCE and h(b)==ti.SOURCE,'hierarchy_source')
        need(h(ti.raw(inv))==ti.INVENTORY,'hierarchy_inventory')
        need(blob(Path(ti.__file__))==TRACE_BLOB and blob(Path(pa.__file__))==R2_BLOB and blob(Path(cost.__file__))==COST_BLOB,'hierarchy_algorithm')
        self._source=b;self._pin=pin;self._inventory=seal(inv)
        self.roots=tuple(sorted(inv));self._trace=None;self._atlas=None
        self._counts=Counter(trace_opens=0,atlas_opens=0,fresh_calls=0,trace_retires=0,atlas_retires=0)
    def counts(self):return dict(self._counts)
    def active(self):
        return dict(trace_payload_bytes=0 if self._trace is None else self._trace.byte_count,atlas_payload_bytes=0 if self._atlas is None else self._atlas.bytes)
    def _drop_atlas(self):
        if self._atlas is not None:
            self._atlas=None;self._counts['atlas_retires']+=1
    def retire(self):
        self._drop_atlas()
        if self._trace is not None:
            self._trace=None;self._counts['trace_retires']+=1
        return self.active()
    def _index(self):
        if self._trace is None:
            self._counts['trace_opens']+=1
            self._trace=ti.open_index(self._source,self._pin,json.loads(self._inventory))
        return self._trace
    def _fresh(self,index,keys,q):
        self._counts['fresh_calls']+=1
        return cost.plan(index,keys,q)
    def choose(self,keys,value=None,*,expected_plans=1):
        q=cost.profile(value);keys=tuple(keys)
        need(all(type(k) is str and k in self.roots for k in keys),'NO_DATA:hierarchy_root')
        need(len(set(keys))==len(keys),'hierarchy_duplicate')
        need(type(expected_plans) is int and 1<=expected_plans<=64,'hierarchy_forecast')
        before=self.counts();code=scope_code(self.roots,keys)
        historical=None;comparison=None
        if not keys:
            self.retire();choice=empty_choice(q);route='empty_dormant'
        else:
            calibration=CALIBRATION.get(code) if q==cost.DEFAULT else None
            use_atlas=False
            if calibration is not None:
                fresh,cold,warm=calibration
                already=self._atlas is not None
                predicted_fresh=fresh*expected_plans
                predicted_reuse=(warm if already else cold)+(expected_plans-1)*warm
                use_atlas=predicted_reuse<predicted_fresh
                comparison=dict(fresh_lower_ns=predicted_fresh,reuse_upper_ns=predicted_reuse,atlas_already_active=already,source='fixed_predecessor_finite_observations')
            index=self._index()
            if use_atlas:
                if self._atlas is None:
                    self._counts['atlas_opens']+=1
                    self._atlas=pa.Atlas(index)
                choice,record=pa.resolve(index,keys,q,atlas=self._atlas,fresh=self._fresh)
                need(record['route']=='exact_plan_hit' and record['fresh_calls']==0,'calibrated_scope_miss')
                historical=record['source_plan_sha256'];route='atlas_reuse'
            else:
                self._drop_atlas()
                choice=self._fresh(index,keys,q);route='indexed_fresh'
        delta={k:v-before[k] for k,v in self.counts().items()}
        return choice,dict(route=route,roots=len(keys),scope_code=code,expected_plans=expected_plans,observed_cost_comparison=comparison,source_plan_sha256=historical,predecessor_cost_reused=historical is not None,calls=delta,active=self.active(),authority=False)

@contextmanager
def measure_calls():
    """Observe actual entry calls, independent of the session's counters."""
    counts=dict(trace_opens=0,atlas_opens=0,fresh_calls=0)
    trace=ti.open_index;atlas=pa.Atlas.__init__;fresh=cost.plan
    def t(*a,**kw):counts['trace_opens']+=1;return trace(*a,**kw)
    def a(self,*args,**kw):counts['atlas_opens']+=1;return atlas(self,*args,**kw)
    def f(*a,**kw):counts['fresh_calls']+=1;return fresh(*a,**kw)
    with patch.object(ti,'open_index',t),patch.object(pa.Atlas,'__init__',a),patch.object(cost,'plan',f):
        yield counts
