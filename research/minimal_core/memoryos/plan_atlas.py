"""Lossless fixed-plan atlas. Preferences only; never admission evidence."""
import json
from pathlib import Path
from .inputs import HERE,blob,h,seal,need
from . import trace_index as ti,cost_residency as cost
PATH=HERE/'data/r23_cost_plan_atlas_v1.json'
BLOB='8c714c1590636b17c891a6f0b14b7ce4e1f91e72'
PIN='f83b99b7072e7340e7366cc094df28dacc48fa57f2f3915e09823e4385330c6a'
COST_BLOB='2a1c4f2e31377c8df7a9b83ff015115f11ab41bc'
TRACE_BLOB='a82614d29079f90e31f84445070eadc1e3c530a2'
PRE=HERE/'evidence/adaptive-v5-independent'
RECEIPT='f09002cffc5f073a792e2727a086a26a567e3fc7'
COLUMNS=('policy','budget','selected','template_decodes','template_hits','decoded_template_bytes','peak_resident_bytes','resident_bytes','config_bytes','config_calls','workload_cost')
PLAN=('training_requests','training_events','training_decode_bytes')
COST=('planning_proxy_units','planning_cost','workload_cost','total_modeled_cost','cold_workload_cost','optimistic_workload_lower_bound','examined','skipped')
META=dict(schema='kuuos_r23_cost_plan_atlas_v1',authority=False,trace_index_sha256=ti.INDEX_PIN,cost_blob=COST_BLOB,parent_receipt_blob=RECEIPT)
WORKERS=('19-direct','5-direct','4-direct','3-direct','1-direct')
def raw(o):return seal(o)+b'\n'
def load(p):return json.loads(p.read_bytes())
def verify_index(index):
    need(type(index) is ti.Index,'atlas_index_type')
    need(blob(Path(ti.__file__))==TRACE_BLOB and blob(Path(cost.__file__))==COST_BLOB,'atlas_algorithm_pin')
    names=index.names;roots=index.roots
    need(len(names)==118 and len(roots)==25 and len(set(names))==118,'atlas_index_domain')
    ids={k:i for i,k in enumerate(names)}
    need(tuple(names[:25])==tuple(('root',k) for k in roots),'atlas_index_roots')
    z=dict(ti.META,encoding='hex',sizes=[index.sizes[k] for k in names],traces=[bytes(ids[k] for k in index.paths[root]).hex() for root in roots])
    need(h(ti.raw(z))==ti.INDEX_PIN,'atlas_index_identity')
def ids(encoded,n):
    need(type(encoded) is str,'atlas_id_type')
    row=bytes.fromhex(encoded)
    need(row.hex()==encoded and all(i<n for i in row) and len(row)==len(set(row)),'atlas_id_domain')
    return tuple(row)
class Atlas:
    def __init__(self,index,path=PATH):
        verify_index(index);path=Path(path)
        need(path.is_file() and not path.is_symlink(),'NO_DATA:plan_atlas')
        b=path.read_bytes()
        need(h(b)==PIN and blob(path)==BLOB,'atlas_pin')
        z=json.loads(b)
        need(raw(z)==b and set(z)==set(META)|{'profile','columns','plan_fields','cost_fields','templates','rows'},'atlas_schema')
        need(all(type(z[k]) is type(v) and z[k]==v for k,v in META.items()),'atlas_identity')
        need(cost.profile(z['profile'])==cost.DEFAULT,'atlas_profile')
        need(tuple(z['columns'])==COLUMNS and tuple(z['plan_fields'])==PLAN and tuple(z['cost_fields'])==COST,'atlas_columns')
        templates=tuple(tuple(x) for x in z['templates'])
        need(len(templates)==48 and templates==tuple(sorted(set(templates))) and set(templates)<=set(index.names),'atlas_templates')
        self.templates=templates;self.profile=z['profile'];self.roots=index.roots;self.rows={}
        for row in z['rows']:
            need(set(row)=={'keys','chosen','plan','cost','audit','worker','plan_sha256','boot_sha256'},'atlas_row')
            keys=tuple(self.roots[i] for i in ids(row['keys'],len(self.roots)))
            need(keys not in self.rows,'atlas_duplicate_scope')
            self.rows[keys]=row
        need(tuple(row['worker'] for row in self.rows.values())==WORKERS and sorted(map(len,self.rows))==[0,3,15,17,25],'atlas_inventory')
        self.bytes=len(b)
    def decode(self,row):
        audit=[]
        for values in row['audit']:
            need(len(values)==len(COLUMNS),'atlas_candidate_shape')
            a=dict(zip(COLUMNS,values,strict=True))
            need(type(a['policy']) is int and a['policy'] in (0,1),'atlas_policy')
            a['policy']=('static','lru')[a['policy']]
            a['selected']=[list(self.templates[i]) for i in ids(a['selected'],len(self.templates))]
            need(all(type(a[k]) is int and a[k]>=0 for k in COLUMNS if k not in ('policy','selected')),'atlas_candidate_numbers')
            audit.append(a)
        n=row['chosen'];need(type(n) is int and 0<=n<len(audit),'atlas_choice')
        chosen=audit[n]
        c=dict(zip(COST,row['cost'],strict=True),profile=dict(self.profile),authority=False)
        return dict(policy=chosen['policy'],budget=chosen['budget'],selected=[list(k) for k in chosen['selected']],**dict(zip(PLAN,row['plan'],strict=True)),audit=audit,cost=c)
    def lookup(self,keys,value=None):
        q=cost.profile(value);keys=tuple(keys)
        need(all(type(k) is str and k in self.roots for k in keys),'NO_DATA:atlas_root')
        need(len(keys)==len(set(keys)),'atlas_duplicate_request')
        row=self.rows.get(keys)
        if q!=self.profile or row is None:return None
        return self.decode(row)
def resolve(index,keys,value=None,*,atlas=None,fresh=None):
    # The caller has already performed R41 observation. Reuse cannot create
    # an admitted root, an evidence bundle, a credential or an execution right.
    keys=tuple(keys);q=cost.profile(value)
    if atlas is None:atlas=Atlas(index)
    else:
        verify_index(index);need(atlas.roots==index.roots,'atlas_index_scope')
    choice=atlas.lookup(keys,q)
    if choice is not None:
        route=dict(route='exact_plan_hit',fresh_calls=0,source_plan_sha256=atlas.rows[keys]['plan_sha256'],reused_predecessor_model_cost=True,authority=False)
    else:
        fn=cost.plan if fresh is None else fresh
        choice=fn(index,keys,q)
        route=dict(route='fresh_plan_miss',fresh_calls=1,source_plan_sha256=None,reused_predecessor_model_cost=False,authority=False)
    return choice,route
def certify(index):
    atlas=Atlas(index)
    need(blob(PRE/'receipt.json')==RECEIPT,'atlas_parent_receipt')
    rec=load(PRE/'receipt.json');expanded=rows=0
    for keys,row in atlas.rows.items():
        base='worker/workers/'+row['worker']+'/'
        plan=PRE/(base+'cost-planning.json');boot=PRE/(base+'boot.json')
        need(h(plan.read_bytes())==rec['files'][base+'cost-planning.json']==row['plan_sha256'],'atlas_source_plan')
        need(h(boot.read_bytes())==rec['files'][base+'boot.json']==row['boot_sha256'],'atlas_source_boot')
        p,b=load(plan),load(boot);choice=atlas.lookup(keys)
        need(tuple(b['selection']['accepted'])==keys and p['authority'] is False and b['authority'] is False,'atlas_source_scope')
        need(raw(choice)==raw(p['choice'])==raw(b['selection']['choice'])==raw(cost.plan(index,keys)),'atlas_exact_reconstruction')
        expanded+=len(raw(choice));rows+=len(choice['audit'])
    need(expanded==40316 and rows==37 and atlas.bytes==8378,'atlas_exact_inventory')
    return atlas,dict(scopes=5,audit_rows=rows,shared_templates=48,expanded_plan_bytes=expanded,atlas_bytes=atlas.bytes,atlas_sha256=PIN,source_files=10,exact=True,authority=False)
