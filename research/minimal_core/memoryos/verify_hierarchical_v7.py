"""Actual layered dormancy, reactivation and complete predecessor regression."""
import copy,gc,json,sys,tempfile,weakref
from pathlib import Path
from unittest.mock import patch
from .inputs import HERE,blob,h,seal,need
from . import hierarchical_planner as hp,plan_atlas_r2 as pa,trace_index as ti,cost_residency as cost
from . import verify_selective as v1,verify_trace_index_v4 as v4,verify_cost_residency_v5 as v5
from . import verify_plan_atlas_v6_r2 as r2,verify_plan_atlas_v6_r2_independent as independent
from . import verify_hierarchical_worker as worker
PRE=HERE/'evidence/adaptive-v6-r2-independent'
V5=HERE/'evidence/adaptive-v5-independent'
RECEIPT='287f8650066984bc8c0b48f10418ec8a16484732'
RESULT='bc35627ad1c9345298c009bac84eb2a2d12b8f09ec39a8f66a5a5a1ff864fe2b'
def read(p):return json.loads(p.read_bytes())
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def verify_prior():
    independent.verify_prior()
    need(blob(PRE/'receipt.json')==RECEIPT,'v6_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['tested_head']=='7cf430a222658002b8b7f2bf8474760d810226e8' and rec['status']=='SCOPED_ADAPTIVE_V6_R2_INDEPENDENT_PASS','v6_identity')
    actual={str(x.relative_to(PRE)):h(x.read_bytes()) for x in PRE.rglob('*') if x.is_file() and x.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==90 and actual['result.json']==RESULT,'v6_evidence')
    need(rec['retained_cost_objections']==12,'prior_objections')
    return rec
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    rec=verify_prior();b,pin,pins,inv=v1.inputs();index,cert=ti.certify(b,pin,inv)
    atlas,proof=pa.certify(index);cal=hp.certify_calibration(index)
    scopes={len(k):k for k in atlas.rows};timings=[];cases=[]
    def choose(session,keys,q=None,forecast=1,expected=None,label=''):
        with hp.measure_calls() as calls:
            (choice,route),restores,elapsed=v4.observe(lambda:session.choose(keys,q,expected_plans=forecast))
        need(choice==cost.plan(index,keys,q),'hierarchy_exact_choice')
        need(calls=={k:route['calls'][k] for k in calls},'hierarchy_measured_calls')
        need(restores=={'history_restores':0,'trace_restores':0},'hierarchy_plan_restores')
        if expected is not None:need(route['route']==expected,'hierarchy_route:'+label)
        cases.append(dict(label=label,**route,actual_calls=calls,actual_restores=restores,exact=True))
        timings.append(dict(label=label,ns=elapsed))
        return choice,route
    for n,keys in sorted(scopes.items()):
        session=hp.Session(b,pin,inv)
        expected='empty_dormant' if n==0 else 'indexed_fresh' if n==3 else 'atlas_reuse'
        _,route=choose(session,keys,expected=expected,label='cold-'+str(n))
        need(route['calls']['trace_opens']==int(n>0) and route['calls']['atlas_opens']==int(n>=15),'cold_opens')
        need(route['calls']['fresh_calls']==int(n==3),'cold_fresh')
        need(session.retire()=={'trace_payload_bytes':0,'atlas_payload_bytes':0},'cold_retire')
    session=hp.Session(b,pin,inv)
    choose(session,scopes[25],expected='atlas_reuse',label='activate-full')
    weak=weakref.ref(session._trace);aid=id(session._atlas)
    need(gc.is_tracked(session._atlas),'atlas_gc_tracking')
    _,warm=choose(session,scopes[25],expected='atlas_reuse',label='warm-full')
    need(warm['calls']['trace_opens']==warm['calls']['atlas_opens']==0,'warm_open')
    _,small=choose(session,scopes[3],expected='atlas_reuse',label='warm-small')
    need(small['calls']['atlas_opens']==0,'warm_small_reuse')
    _,other=choose(session,scopes[3],{**cost.DEFAULT,'memory':64},expected='indexed_fresh',label='profile-change')
    need(other['calls']['atlas_retires']==1 and other['active']['atlas_payload_bytes']==0,'atlas_dormancy')
    gc.collect();need(not any(type(x) is pa.Atlas and id(x)==aid for x in gc.get_objects()),'atlas_still_retained')
    _,zero=choose(session,(),expected='empty_dormant',label='all_revoked')
    gc.collect();need(weak() is None and zero['active']=={'trace_payload_bytes':0,'atlas_payload_bytes':0},'trace_still_retained')
    _,re=choose(session,scopes[25],expected='atlas_reuse',label='reactivated')
    need(re['calls']['trace_opens']==re['calls']['atlas_opens']==1,'reactivation')
    session.retire()
    session=hp.Session(b,pin,inv)
    _,repeat=choose(session,scopes[3],forecast=64,expected='atlas_reuse',label='small-repeat-forecast')
    need(repeat['calls']['atlas_opens']==1,'forecast_activation')
    session.retire()
    session=hp.Session(b,pin,inv)
    other=tuple(k for k in index.roots if k not in scopes[3])[:3]
    choose(session,other,expected='indexed_fresh',label='unregistered-same-count')
    choose(session,tuple(reversed(scopes[25])),expected='indexed_fresh',label='reordered')
    choose(session,scopes[25],{**cost.DEFAULT,'horizon':1},expected='indexed_fresh',label='changed-horizon')
    choose(session,scopes[25],{**cost.DEFAULT,'capacity':0},expected='indexed_fresh',label='zero-capacity')
    session.retire()
    # Empty choice must be exact under the nondefault profiles as well.
    for k in ('memory','horizon','capacity','planning'):
        q=dict(cost.DEFAULT);q[k]={'memory':64,'horizon':1,'capacity':0,'planning':1000000}[k]
        choose(hp.Session(b,pin,inv),(),q,expected='empty_dormant',label='empty-'+k)
    denied=[]
    def reject(name,fn,reason):
        v4.refuse(fn,reason);denied.append(name)
    reject('wrong_source',lambda:hp.Session(b+b' ',pin,inv),'hierarchy_source')
    reject('wrong_inventory',lambda:hp.Session(b,pin,{}),'hierarchy_inventory')
    reject('unknown_root',lambda:session.choose(('pair/0/1',)),'NO_DATA:hierarchy_root')
    reject('duplicate_root',lambda:session.choose((index.roots[0],)*2),'hierarchy_duplicate')
    reject('negative_profile',lambda:session.choose((),{**cost.DEFAULT,'memory':-1}),'cost_profile')
    reject('boolean_forecast',lambda:session.choose((),expected_plans=True),'hierarchy_forecast')
    reject('large_forecast',lambda:session.choose((),expected_plans=65),'hierarchy_forecast')
    with tempfile.TemporaryDirectory(prefix='hierarchy-faults-') as tmp:
        missing=Path(tmp)/'missing';bad=Path(tmp)/'bad';bad.write_bytes(b'corrupt')
        original_open=ti.open_index;original_init=pa.Atlas.__init__
        for name,path,why in [('missing_trace',missing,'NO_DATA:trace_index'),('corrupt_trace',bad,'trace_index_blob')]:
            def opened(b,pin,inv,path=path):return original_open(b,pin,inv,path)
            with patch.object(ti,'open_index',opened):
                s=hp.Session(b,pin,inv)
                choose(s,(),expected='empty_dormant',label=name+'-dormant')
                reject(name,lambda:s.choose(scopes[3]),why)
                s.retire()
        for name,path,why in [('missing_atlas',missing,'NO_DATA:plan_atlas'),('corrupt_atlas',bad,'atlas_pin')]:
            def init(self,index,path=path):return original_init(self,index,path)
            with patch.object(pa.Atlas,'__init__',init):
                s=hp.Session(b,pin,inv)
                choose(s,scopes[3],expected='indexed_fresh',label=name+'-dormant')
                reject(name,lambda:s.choose(scopes[25]),why)
                s.retire()
    # Direct re-observation of every prior R2 counterexample and real R2
    # worker regression, without substituting the new preference policy.
    r2.run(out/'parent-r2')
    prior=out/'parent-r2'
    expected={k:v for k,v in rec['files'].items() if Path(k).name not in ('timing.json','reuse-timing.json','independent-comparison.json') and not k.startswith('optimized-timings/')}
    actual={str(x.relative_to(prior)):h(x.read_bytes()) for x in prior.rglob('*') if x.is_file() and x.name not in ('timing.json','reuse-timing.json')}
    need(actual==expected and len(actual)==45,'v6_deterministic_exact')
    with patch.object(v5,'worker',worker):
        v5.run(out/'regression')
    fresh=out/'regression/result.json'
    need(fresh.read_bytes()==(V5/'result.json').read_bytes(),'v5_semantic_result_exact')
    new=out/'regression/worker';old=V5/'worker';observed=[];checks=[]
    for path in sorted(x.relative_to(old) for x in old.rglob('*') if x.is_file() and x.name!='timing.json'):
        a,z=read(old/path),read(new/path)
        if path.name=='boot.json' and a['selection'] is not None:
            p=a['selection'].pop('planning');q=z['selection'].pop('planning')
            need(p['modeled_training_requests']==q['modeled_training_requests'] and p['modeled_training_events']==q['modeled_training_events'] and p['modeled_training_decode_bytes']==q['modeled_training_decode_bytes'],'worker_training_metadata')
            need(a==z,'worker_boot_except_planning')
        else:need((old/path).read_bytes()==(new/path).read_bytes(),'worker_exact:'+str(path))
        checks.append(str(path))
    for path in sorted((new/'workers').rglob('hierarchy.json')):
        x=read(path);boot=read(path.parent/'boot.json');keys=tuple(boot['selection']['accepted']);n=len(keys)
        route='empty_dormant' if not keys else 'indexed_fresh' if n==3 else 'atlas_reuse'
        need(x['route']==route and x['scope_code']==hp.scope_code(index.roots,keys),'worker_route')
        need(x['actual_calls']==dict(trace_opens=int(n>0),atlas_opens=int(n>=15),fresh_calls=int(n==3)),'worker_measured_calls')
        need(x['after_planning']=={'trace_payload_bytes':0,'atlas_payload_bytes':0} and x['authority'] is False,'worker_retired')
        need(boot['selection']['planning']['index_bytes']==(2261 if n else 0),'worker_trace_bytes')
        need(boot['selection']['planning']['atlas_bytes']==(8378 if n>=15 else 0),'worker_atlas_bytes')
        observed.append(dict(worker=str(path.parent.relative_to(new/'workers')),**x))
    need(len(observed)==10 and len(checks)==32,'worker_inventory')
    need(sum(x['actual_calls']['trace_opens'] for x in observed)==7 and sum(x['actual_calls']['atlas_opens'] for x in observed)==6 and sum(x['actual_calls']['fresh_calls'] for x in observed)==1,'worker_call_totals')
    need(not (new/'workers/recovery/19/stop.json').exists(),'no_fabricated_stop')
    verify_prior()
    write(out/'timing.json',timings)
    write(out/'result.json',dict(status='SCOPED_ADAPTIVE_V7_HIERARCHY_PASS',certification=cert,atlas=proof,calibration=cal,cases=cases,rejected_faults=denied,v6_deterministic_files=len(actual),v5_worker_comparisons=len(checks),worker_pairs=8,worker_routes=observed,retired_trace_collected=True,retired_atlas_collected=True,retained_cost_objections=12,full_integration=False,production_authority=False,lean_executed=False,scope='finite historical timing routing, isolated actual workers and repeated local sessions; no live reconfiguration or general time guarantee'))
    print('SCOPED_ADAPTIVE_V7_HIERARCHY_PASS',len(cases),len(denied),len(observed))
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS v6 R2 independent 90 retained hashes')
    else:run(Path(sys.argv[1]))
