"""R2 counterexample reproduction, strengthened identity, full R1 regression."""
import copy,json,sys
from pathlib import Path
from unittest.mock import patch
from dataclasses import FrozenInstanceError
from .inputs import HERE,blob,h,seal,need
from . import plan_atlas as old,plan_atlas_r2 as pa,plan_worker_r2 as pw
from . import verify_plan_atlas_v6 as r1,verify_selective as v1,trace_index as ti
from . import cost_residency as cost,verify_trace_index_v4 as v4
PRE=HERE/'evidence/adaptive-v6'
RECEIPT='bf8b7dccb4c8cf2bf9494258463d480a79f2d495'
RESULT='999e2373c54b9759944486a4b635444b4fac9261ec4b41493ece2dd060c7d68a'
def read(p):return json.loads(p.read_bytes())
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def verify_prior():
    r1.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'r1_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['tested_head']=='5208300e79df14f799b606e606dc872d62541503' and rec['run_id']=='47770885246','r1_identity')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==88 and actual['result.json']==RESULT,'r1_evidence_bytes')
    return rec
def relabel(index):
    bad=copy.deepcopy(index);a,b=index.names[25:27];m={a:b,b:a}
    rename=lambda k:m.get(k,k)
    bad.names=tuple(map(rename,index.names))
    bad.sizes={rename(k):v for k,v in index.sizes.items()}
    bad.paths={k:tuple(map(rename,v)) for k,v in index.paths.items()}
    return bad
def isolation(index,atlas):
    rows=[]
    for keys in atlas.rows:
        base=cost.plan(index,keys)
        legacy=old.Atlas(index)
        got=legacy.lookup(keys)
        got['cost']['skipped'].append({'r1_counterexample':True})
        need(legacy.lookup(keys)!=base,'r1_alias_not_reproduced')
        fixed=atlas.lookup(keys)
        fixed['cost']['skipped'].append({'r1_counterexample':True})
        fixed['cost']['profile']['memory']=-1
        fixed['audit'][0]['budget']=-1
        fixed['selected'].append(['root',index.roots[0]])
        fixed['audit'][0]['selected'].append(['root',index.roots[0]])
        need(atlas.lookup(keys)==base,'r2_return_alias')
        exposed=atlas.rows;exposed[keys]['cost'][-1].append({'row_snapshot_mutation':True})
        exposed[keys]['chosen']=-1;exposed.clear()
        profile=atlas.profile;profile['memory']=-1
        need(atlas.lookup(keys)==base,'r2_snapshot_alias')
        rows.append(dict(roots=len(keys),r1_alias_reproduced=True,r2_return_isolated=True,r2_snapshot_isolated=True))
    try:atlas.roots=()
    except FrozenInstanceError:pass
    else:raise ValueError('mutable_atlas')
    return rows
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    rec=verify_prior();b,pin,pins,inv=v1.inputs();index,cert=ti.certify(b,pin,inv)
    roots,names=ti.names(b,pin,inv)
    need(h(seal(names))==pa.NAMES_PIN and names==index.names and roots==index.roots,'r2_original_name_binding')
    atlas,proof=pa.certify(index)
    alias=isolation(index,atlas)
    # R1 encodes ordinal paths and misses a consistent permutation of
    # object identities. This is a new reproduced obstruction, not a claim
    # of a historical R41 authorization bypass.
    bad=relabel(index);old.verify_index(bad);old.Atlas(bad)
    base=tuple(index.roots)
    legacy_atlas=old.Atlas(index)
    hit,route=old.resolve(bad,base,atlas=legacy_atlas)
    need(route['route']=='exact_plan_hit','r1_relabel_hit')
    denied=[]
    def reject(name,fn,why):
        v4.refuse(fn,why);denied.append(name)
    reject('relabel_cold',lambda:pa.Atlas(bad),'atlas_template_identity')
    reject('relabel_warm',lambda:pa.resolve(bad,base,atlas=atlas),'atlas_template_identity')
    extra=copy.deepcopy(index);extra.sizes[('object','extra')]=1
    old.verify_index(extra)
    reject('extra_size',lambda:pa.Atlas(extra),'atlas_size_domain')
    extra=copy.deepcopy(index);extra.paths['extra']=()
    old.verify_index(extra)
    reject('extra_path',lambda:pa.Atlas(extra),'atlas_path_domain')
    extra=copy.deepcopy(index);extra.byte_count+=1
    reject('wrong_byte_count',lambda:pa.Atlas(extra),'atlas_byte_count')
    extra=copy.deepcopy(index);extra.events=lambda keys:[]
    reject('instance_method_shadow',lambda:pa.Atlas(extra),'atlas_index_shape')
    reject('r1_atlas_reuse',lambda:pa.resolve(index,base,atlas=legacy_atlas),'atlas_instance')
    # Real R1 harness, including full v5 worker regression, with only R2
    # planner and spawn entry substituted. R1 result must remain exact.
    with patch.object(r1,'pa',pa),patch.object(r1,'pw',pw):
        r1.run(out/'regression')
    prior=out/'regression'
    need(h((prior/'result.json').read_bytes())==RESULT,'r1_result_exact')
    expected={k:v for k,v in rec['files'].items() if Path(k).name not in ('timing.json','reuse-timing.json') and not k.startswith('optimized-timings/')}
    actual={str(p.relative_to(prior)):h(p.read_bytes()) for p in prior.rglob('*') if p.is_file() and p.name not in ('timing.json','reuse-timing.json')}
    need(actual==expected,'r1_deterministic_files_exact')
    verify_prior()
    result=dict(status='SCOPED_ADAPTIVE_V6_R2_IMMUTABLE_ATLAS_PASS',atlas=proof,certification=cert,r1_alias_counterexamples=len(alias),alias_isolation=alias,r1_relabel_counterexample=True,r1_extra_domain_counterexamples=2,rejected_new_faults=denied,r1_deterministic_files=len(actual),r1_result_sha256=RESULT,worker_pairs=8,actual_spawn_hits=10,full_integration=False,production_authority=False,lean_executed=False,scope='immutable row bytes and full identity binding for fixed finite plan atlas; original R1/v5 semantics retained; not a hostile Python security boundary')
    write(out/'result.json',result)
    print('SCOPED_ADAPTIVE_V6_R2_IMMUTABLE_ATLAS_PASS',len(alias),len(denied),len(actual))
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS R1 88 retained hashes')
    else:run(Path(sys.argv[1]))
