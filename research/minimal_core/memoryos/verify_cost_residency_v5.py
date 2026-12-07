"""V5: exact finite workload measurements, original wire and recovery checks."""
import json,sys,copy
from pathlib import Path
from .inputs import HERE,h,blob,seal,need
from . import cost_residency as cost,trace_index as ti,dependency_residency as dep
from . import verify_selective as v1,verify_trace_index_v4 as v4,verify_cost_worker as worker
PRE=HERE/'evidence/adaptive-v4-independent'
RECEIPT='8ec68bab09f0a93a42b69c6cf41d1e99697f3dba'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,o):Path(p).write_bytes(seal(o)+b'\n')
def verify_prior():
    need(blob(PRE/'receipt.json')==RECEIPT,'v4_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['status']=='SCOPED_ADAPTIVE_V4_INDEPENDENT_PASS' and rec['tested_head']=='6f676fedb2ba4fba647b7f8da6ceb2007b71992d','v4_identity')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==76,'v4_complete_bytes')
    return rec
def actual(b,pin,inv,index,trace,choice):
    model=dep.History(b,pin,inv,budget=0);model.configure(choice);before=model.report()
    for k in trace:need(h(model.restore(k))==inv[k]['sha256'],'actual_root_bytes')
    after=model.report();m=dep.metrics(before,after)
    predicted=dep.simulate(index.events(trace),index.sizes,choice['policy'],choice['budget'],[tuple(k) for k in choice['selected']])
    need(all(m[k]==predicted[k] for k in ('template_decodes','template_hits','decoded_template_bytes')),'actual_prediction')
    need(after['resident_bytes']==predicted['resident_bytes'] and after['peak_resident_bytes']==predicted['peak_resident_bytes'],'actual_residency')
    need(after.get('planning_size_checks',0)==len(choice['selected']),'configuration_count')
    model.retire();need(model.report()['resident_bytes']==0,'retired')
    return dict(**m,resident_bytes=after['resident_bytes'],peak_resident_bytes=after['peak_resident_bytes'],configuration_size_checks=after.get('planning_size_checks',0))
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    verify_prior();b,pin,pins,inv=v1.inputs();index,cert=ti.certify(b,pin,inv)
    denied=v4.faults(b,pin,inv,index)
    for name,fn,reason in [('negative',lambda:cost.plan(index,(),{**cost.DEFAULT,'memory':-1}),'cost_profile'),('bool',lambda:cost.plan(index,(),{**cost.DEFAULT,'horizon':True}),'cost_profile'),('capacity',lambda:cost.plan(index,(),{**cost.DEFAULT,'capacity':16385}),'cost_profile_bound'),('duplicate',lambda:cost.plan(index,(index.roots[0],)*2),'cost_duplicate_scope'),('unknown',lambda:cost.plan(index,('pair/0/1',)),'NO_DATA:trace_root')]:
        v4.refuse(fn,reason);denied.append(name)
    worker.run(out/'worker')
    rr=read(out/'worker/result.json');old=read(PRE/'regression/result.json')
    need(rr['recovery']==old['recovery'] and rr['successor_legacy_equivalence'] is True,'historic_recovery')
    stable=('incarnation','mode','allowed','refused','legacy_archive_collected','actual_worker_equivalence')
    need([{k:x[k] for k in stable} for x in rr['comparisons']]==[{k:x[k] for k in stable} for x in old['comparisons']],'worker_semantics')
    # Preserve exact ready/refusal and historical boot evidence. Read-work
    # metrics may legitimately differ because residency preference changed.
    workers=out/'worker/workers';plans=sorted(workers.rglob('cost-planning.json'))
    need(len(plans)==10,'worker_plan_count')
    scopes=set();records=[]
    for p in plans:
        data=read(p);boot=read(p.parent/'boot.json');relative=p.parent.relative_to(workers)
        prior=read(PRE/'regression/workers'/relative/'boot.json')
        keys=tuple(boot['selection']['accepted']);scopes.add(keys)
        need(boot['ready_sha256']==prior['ready_sha256'] and boot['selection']['scope']==prior['selection']['scope'],'scope_unchanged')
        need(data['actual_restores']=={'history_restores':0,'trace_restores':0} and data['choice']==boot['selection']['choice']==cost.plan(index,keys),'worker_cost_exact')
        if not keys:need(data['choice']['budget']==0,'empty_plan')
        records.append(dict(worker=str(relative),roots=len(keys),choice=data['choice']['cost'],actual_restores=data['actual_restores']))
    need(sorted(map(len,scopes))==[0,3,15,17,25],'actual_scopes')
    profiles={'default':cost.DEFAULT,'short_memory':{**cost.DEFAULT,'horizon':1,'memory':64},'reuse':{**cost.DEFAULT,'horizon':8,'memory':0},'search_expensive':{**cost.DEFAULT,'planning':1000000},'zero_capacity':{**cost.DEFAULT,'capacity':0}}
    comparisons=[];timings=[]
    for keys in sorted(scopes,key=lambda k:(len(k),k)):
        prior,pc,pt=v4.observe(lambda:index.plan(keys))
        need(pc=={'history_restores':0,'trace_restores':0},'v4_plan_restores')
        # Different read order, not used by the planning candidates.
        held=tuple(reversed(keys))+keys[::2]+keys[1::2]+tuple(reversed(keys))*2
        oldread=actual(b,pin,inv,index,held,prior)
        for name,q in profiles.items():
            c,counts,elapsed=v4.observe(lambda:cost.plan(index,keys,q))
            need(counts=={'history_restores':0,'trace_restores':0},'v5_plan_restores')
            training=actual(b,pin,inv,index,keys*q['horizon'],c)
            selected=next(x for x in c['audit'] if (x['policy'],x['budget'],x['selected'])==(c['policy'],c['budget'],c['selected']))
            need(all(training[k]==selected[k] for k in ('template_decodes','template_hits','decoded_template_bytes','peak_resident_bytes','resident_bytes')),'training_cost_exact')
            test=actual(b,pin,inv,index,held,c)
            need(test['peak_resident_bytes']<=q['capacity'],'heldout_capacity')
            if not keys or name in ('search_expensive','zero_capacity'):need(c['budget']==0,'cheap_fallback')
            comparisons.append(dict(roots=len(keys),profile=name,plan=c['cost'],policy=c['policy'],budget=c['budget'],v4_heldout=oldread,v5_heldout=test,training=training,exact_root_bytes=True))
            timings.append(dict(roots=len(keys),profile=name,v4_plan_ns=pt,v5_plan_ns=elapsed))
    need(len(comparisons)==25,'profile_coverage')
    verify_prior()
    write(out/'timing.json',timings)
    write(out/'result.json',dict(status='SCOPED_ADAPTIVE_V5_COST_PASS',certification=cert,rejected_faults=denied,worker_pairs=8,worker_plans=records,profile_comparisons=comparisons,recovery=rr['recovery'],full_integration=False,production_authority=False,lean_executed=False,scope='finite R23 cost preference, actual R52 spawn and R41 read boundary; cold reconfiguration only; modeled planning units not CPU or calibrated time'))
    print('SCOPED_ADAPTIVE_V5_COST_PASS',len(comparisons),len(denied),len(records))
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS v4 independent 76 retained hashes')
    else:run(Path(sys.argv[1]))
