"""Re-observe fixed plans, unknown-scope fallback and actual R52 reuse."""
import copy,json,sys,tempfile
from pathlib import Path
from unittest.mock import patch
from .inputs import HERE,h,blob,seal,need
from . import plan_atlas as pa,plan_worker as pw,cost_residency as cost,trace_index as ti
from . import verify_selective as v1,verify_trace_index_v4 as v4,verify_cost_residency_v5 as v5
from . import verify_cost_worker as regression
PRE=pa.PRE
def read(p):return json.loads(p.read_bytes())
def write(p,o):Path(p).write_bytes(seal(o)+b'\n')
def verify_prior():
    need(blob(PRE/'receipt.json')==pa.RECEIPT,'v5_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['status']=='SCOPED_ADAPTIVE_V5_INDEPENDENT_PASS' and rec['tested_head']=='a169bd9342ca7d2af91ec07a14290c63a9af8dc9','v5_identity')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==57,'v5_complete_bytes')
    need(rec['retained_cost_objections']==12,'v5_objections')
    return rec
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    verify_prior();b,pin,pins,inv=v1.inputs();index,cert=ti.certify(b,pin,inv)
    atlas,proof=pa.certify(index);denied=[]
    def reject(name,fn,reason):
        v4.refuse(fn,reason);denied.append(name)
    with tempfile.TemporaryDirectory(prefix='plan-atlas-faults-') as tmp:
        d=Path(tmp);source=pa.PATH.read_bytes()
        reject('missing',lambda:pa.Atlas(index,d/'missing'),'NO_DATA:plan_atlas')
        link=d/'link';link.symlink_to(pa.PATH)
        reject('symlink',lambda:pa.Atlas(index,link),'NO_DATA:plan_atlas')
        p=d/'bad';p.write_bytes(source+b' ')
        reject('modified',lambda:pa.Atlas(index,p),'atlas_pin')
        z=json.loads(source);z['authority']=True;p.write_bytes(pa.raw(z))
        reject('authority_metadata',lambda:pa.Atlas(index,p),'atlas_pin')
        z=json.loads(source);z['rows'][1]['chosen']=0;p.write_bytes(pa.raw(z))
        reject('altered_selection',lambda:pa.Atlas(index,p),'atlas_pin')
        z=json.loads(source);z['rows'][1]['keys']='ff';p.write_bytes(pa.raw(z))
        reject('altered_scope',lambda:pa.Atlas(index,p),'atlas_pin')
    bad=copy.deepcopy(index);bad.sizes[bad.names[0]]+=1
    reject('different_index',lambda:pa.Atlas(bad),'atlas_index_identity')
    reject('unknown_root',lambda:atlas.lookup(('pair/0/1',)),'NO_DATA:atlas_root')
    reject('duplicate_root',lambda:atlas.lookup((index.roots[0],)*2),'atlas_duplicate_request')
    reject('negative_cost',lambda:atlas.lookup((),{**cost.DEFAULT,'memory':-1}),'cost_profile')
    hits=[];timings=[]
    for keys in atlas.rows:
        calls=[]
        def fresh(*a,**kw):
            calls.append(1);return cost.plan(*a,**kw)
        original,_,t0=v4.observe(lambda:cost.plan(index,keys))
        (choice,route),counts,t1=v4.observe(lambda:pa.resolve(index,keys,atlas=atlas,fresh=fresh))
        (cold,route2),_,t2=v4.observe(lambda:pa.resolve(index,keys,fresh=fresh))
        need(choice==cold==original and route==route2 and not calls and route['fresh_calls']==0 and counts=={'history_restores':0,'trace_restores':0},'atlas_hit')
        # A caller changing a returned choice cannot change subsequent hits.
        choice['audit'][0]['budget']=-1
        need(atlas.lookup(keys)==original,'atlas_result_alias')
        hits.append(dict(roots=len(keys),exact=True,actual_fresh_calls=len(calls),actual_restores=counts,authority=False))
        timings.append(dict(roots=len(keys),fresh_ns=t0,warm_resolve_ns=t1,cold_resolve_ns=t2))
    full=tuple(index.roots);small=next(k for k in atlas.rows if len(k)==3)
    other=tuple(k for k in index.roots if k not in small)[:3]
    need(other not in atlas.rows,'new_scope_fixture')
    misses=[]
    for name,keys,q in [('reordered',tuple(reversed(full)),cost.DEFAULT),('same_count_other_scope',other,cost.DEFAULT),('different_profile',full,{**cost.DEFAULT,'memory':64}),('different_horizon',full,{**cost.DEFAULT,'horizon':1})]:
        calls=[]
        def fresh(*a,**kw):
            calls.append(1);return cost.plan(*a,**kw)
        choice,route=pa.resolve(index,keys,q,atlas=atlas,fresh=fresh)
        need(route['route']=='fresh_plan_miss' and route['fresh_calls']==len(calls)==1 and choice==cost.plan(index,keys,q),'atlas_miss_exact')
        misses.append(dict(name=name,actual_fresh_calls=len(calls),exact=True,authority=False))
    # Use the unchanged v5 verifier and real R52 wire/recovery oracle.
    # Only its worker implementation is replaced. Parent fresh calculations
    # remain independent references, not intercepted by the child lookup.
    with patch.object(regression,'cw',pw):
        v5.run(out/'regression')
    result=out/'regression/result.json'
    need(result.read_bytes()==(PRE/'result.json').read_bytes(),'v5_result_exact')
    workers=out/'regression/worker/workers';routes=sorted(workers.rglob('plan-reuse.json'));need(len(routes)==10,'spawn_reuse_inventory')
    observed=[]
    for p in routes:
        route=read(p);rel=p.parent.relative_to(workers)
        need(route['route']=='exact_plan_hit' and route['actual_fresh_calls']==route['fresh_calls']==0 and route['authority'] is False,'spawn_actual_plan_hit')
        observed.append(dict(worker=str(rel),**route))
    # Every previous deterministic worker file is retained byte-exact.
    old=PRE/'worker';new=out/'regression/worker'
    paths=sorted(p.relative_to(old) for p in old.rglob('*') if p.is_file() and p.name!='timing.json')
    need(all((old/p).read_bytes()==(new/p).read_bytes() for p in paths),'v5_worker_files_exact')
    need(not (workers/'recovery/19/stop.json').exists(),'no_fabricated_stop')
    verify_prior()
    write(out/'timing.json',timings)
    write(out/'result.json',dict(status='SCOPED_ADAPTIVE_V6_PLAN_ATLAS_PASS',certification=cert,atlas=proof,exact_hits=hits,misses=misses,rejected_faults=denied,worker_pairs=8,spawn_reuse=observed,v5_worker_files_exact=len(paths),v5_result_sha256=h(result.read_bytes()),retained_cost_objections=12,full_integration=False,production_authority=False,lean_executed=False,scope='five exact ordered admitted scopes, one pinned cost profile; fresh fallback on valid misses; R41/R52/recovery unchanged; no current rights or time claims from historical costs'))
    print('SCOPED_ADAPTIVE_V6_PLAN_ATLAS_PASS',len(hits),len(misses),len(denied),len(observed))
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS v5 independent 57 retained hashes')
    else:run(Path(sys.argv[1]))
