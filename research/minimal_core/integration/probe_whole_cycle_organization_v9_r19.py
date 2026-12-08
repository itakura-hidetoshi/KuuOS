"""R19: whole-cycle archival working-set self-organization.

Use the exact independently certified R18 source and successor roots.
Shared content is not shared identity or authority. The bounded native
supervisor changes only a finite research working-set proposal; exact
root restoration and context checks remain separate. No new production
read credential, source retirement, host execution, or lifecycle approval.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from hashlib import sha256
from pathlib import Path
from copy import deepcopy
import json,sys

def seal(v):return json.dumps(v,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(b):return sha256(b).hexdigest()
def need(ok,reason):
    if not ok:raise ValueError(reason)
def raw(v):return seal(v)+b'\n'
def put(p,v):
    with p.open('xb') as f:f.write(raw(v))
def inventory(p):return {x.relative_to(p).as_posix():h(x.read_bytes()) for x in p.rglob('*') if x.is_file()}

class ObservedIndex:
    """Duck-typed input to the existing cost planner, observed not invented."""
    def __init__(self,trace,keys,paths):
        self.sizes=dict(trace.sizes);self.paths=paths
        need(set(paths)==set(keys),'trace_domain')
    def events(self,keys):return [event for key in keys for event in self.paths[key]]

def run(repo,out):
    sys.path.append(str(repo))
    from research.minimal_core.r23 import memory_image as codec
    from research.minimal_core.memoryos import distill_history as distill,dependency_residency as dep,cost_residency as cost
    from runtime.kuuos_self_organization_types_v0_78 import StructureState,ObservationContext,SelfOrganizationPolicy,ADOPTED,NO_CHANGE,ROLLED_BACK,cycle_receipt_digest
    from runtime.kuuos_self_organization_supervisor_v0_78 import run_bounded_self_organization,bounded_supervisor_receipt_digest
    from runtime.kuuos_self_organization_cycle_v0_78 import observe_structure
    c=repo/'research/minimal_core/evidence/integration'
    saved=c/'reassembly-v9-r18-learn-next-cycle-independent';sandbox=c/'reassembly-v9-r18-learn-next-cycle'
    sr=json.loads((saved/'receipt.json').read_bytes());br=json.loads((sandbox/'receipt.json').read_bytes())
    for directory,rec,n in ((saved,sr,29),(sandbox,br,27)):
        x=inventory(directory);x.pop('receipt.json')
        need(x==rec['files'] and len(x)==n,'all_saved_bytes:'+str(directory.name))
    need(sr['status']=='SCOPED_REASSEMBLY_V9_R18_INDEPENDENT_PASS' and sr['run_id']=='47960422793' and sr['sandbox_saved_head']=='9d60c11f6e86acbdd5f417484b65178a6d9b5cfa','R18_independent')
    need(inventory(saved/'normal')==inventory(saved/'optimized')==inventory(sandbox/'normal')==inventory(sandbox/'optimized'),'R18_replay_relation')
    result=json.loads((saved/'normal/result.json').read_bytes())
    out.mkdir(parents=True,exist_ok=False)
    docs={};case_roots={};case_parents={};source_learning={};archive_pins={}
    sources={row['name']:row for row in result['source_cases']}
    successors={row['name']:row for row in result['successors']}
    for label,row in sources.items():
        name='source-'+label;case_parents[name]=[]
        image=json.loads((saved/'normal'/(name+'.json')).read_bytes());pins=row['memory']['pins']
        need(set(image['roots'])==set(pins),'source_root_domain')
        case_roots[name]=[]
        for key,pin in sorted(pins.items()):
            b=codec.unpack(image,key,pin);need(h(b)==pin,'source_pin')
            k=name+'/'+key;docs[k]=(image['roots'][key]['kind'],b);case_roots[name].append(k)
        learn=json.loads(docs[name+'/LearnOS/snapshot.json'][1])
        need(learn['learn_state_digest']==row['learn_state_digest'] and learn['learning_delta_digest']==row['learning_delta_digest'],'source_learning')
        source_learning[label]=learn
    for label,row in successors.items():
        name='next-'+label
        parent=next(x for x in sources if label.startswith(x+'-'))
        case_parents[name]=['source-'+parent]
        image=json.loads((saved/'normal'/(name+'.json')).read_bytes());pins=row['memory']['pins']
        need(set(image['roots'])==set(pins),'next_root_domain')
        case_roots[name]=[]
        for key,pin in sorted(pins.items()):
            b=codec.unpack(image,key,pin);need(h(b)==pin,'next_pin')
            k=name+'/'+key;docs[k]=(image['roots'][key]['kind'],b);case_roots[name].append(k)
        w=json.loads(docs[name+'/successor/witness.json'][1]);learn=source_learning[parent]
        need(docs[name+'/source/learn.json'][1]==docs['source-'+parent+'/LearnOS/snapshot.json'][1],'same_learning_bytes')
        need(docs[name+'/source/debt.json'][1]==docs['source-'+parent+'/debt.json'][1],'same_debt_bytes')
        need(w['replan']['genesis']['source_learn_state_digest']==learn['learn_state_digest'] and w['replan']['genesis']['source_learning_delta_digest']==learn['learning_delta_digest'],'learning_dependency')
        need(w['receipt']==row['receipt'] and w['receipt']['authority_granted'] is False and w['receipt']['execution_permission'] is False,'successor_binding')
        prefix=json.loads(docs['source-'+parent+'/mission/prefix.json'][1])
        need(w['mission_commits'][:11]==prefix,'same_mission_prefix')
    need(len(docs)==228 and len(case_roots)==11 and len(case_parents)==11,'domain')
    need(sum(len(v[1]) for v in docs.values())==3722111,'original_byte_domain')
    # Repack across all context aliases, then reuse existing dictionary
    # distillation. No path is erased or equated with another path.
    global_image=codec.pack(docs)
    inv={k:{'sha256':h(v[1])} for k,v in docs.items()}
    original=raw(global_image);pin=h(original)
    need(all(codec.unpack(global_image,k,v['sha256'])==docs[k][1] for k,v in inv.items()),'global_roundtrip')
    compact,dist=distill.distill(original,inv)
    restored=distill.restore(compact,h(compact),pin)
    need(restored==global_image,'representation_identity')
    # The original lazy engine expects the exact string/ref schema. Choose
    # the smallest string candidate if the overall distiller selects another
    # schema, and separately preserve both measurements.
    if json.loads(compact)['schema']=='r23_ref_string_v1':lazy=compact
    else:
        index=distill.enc_refs(global_image)
        lazy=min((raw(distill.enc_strings(index,t)) for t in (8,16,32,64)),key=lambda b:(len(b),b))
    need(distill.restore(lazy,h(lazy),pin)==global_image,'lazy_roundtrip')
    (out/'archive.json').write_bytes(lazy)
    put(out/'root-inventory.json',dict(roots=inv,case_roots=case_roots,case_parents=case_parents,authority=False))
    protected={'authority_granted':0.,'archive_retained':1.,'root_count':228.,'obstructions_retained':11.}
    names=tuple(sorted(case_roots))
    def target(active):
        return dict(protected,**{'case/'+n:float(n in active) for n in names})
    def state(active):
        return StructureState(0,tuple(sorted(target(active).items())),tuple(sorted(protected)))
    def context(active,label):
        t=target(active);return ObservationContext(label,tuple(sorted(t.items())),tuple((k,1.) for k in sorted(t)))
    def domain(s):
        need(all(s.values[k]==v for k,v in protected.items()),'protected')
        need(all(s.values['case/'+n] in (0.,1.) for n in names),'discrete_case_domain')
        return {n for n in names if s.values['case/'+n]==1.}
    def keys(active):return tuple(k for n in sorted(active) for k in case_roots[n])
    def closed(active):return all(set(case_parents[n])<=active for n in active)
    def required(label):
        if label=='all':return set(names)
        if label=='empty':return set()
        return {'source-'+label}|{n for n,parents in case_parents.items() if 'source-'+label in parents}
    def verify_supervisor(src,final,rs,sup):
        need(sup.receipt_digest==bounded_supervisor_receipt_digest(sup) and sup.initial_state_digest==src.digest and sup.final_state_digest==final.digest,'supervisor_pin')
        tip=src.digest
        for r in rs:
            need(r.receipt_digest==cycle_receipt_digest(r) and r.source_state_digest==tip and not r.authority_widening_performed and not r.host_state_write_performed,'cycle_pin')
            tip=r.final_state_digest
        need(tip==final.digest and not sup.external_approval_required and not sup.unbounded_execution_allowed and not sup.host_state_write_performed,'supervisor_scope')
    policy=SelfOrganizationPolicy(max_candidates=32,max_changed_coordinates=2,step_fractions=(1.,))
    selected=state(set(names));stages=[];stage_receipts=[]
    def new_reader():return dep.History(lazy,h(lazy),inv,budget=0)
    # Scope checks are research fixture gates, not R41 read credentials.
    def read_scoped(reader,key,active,held):
        if key not in inv:return ('NO_DATA',None)
        owner=key.split('/',1)[0]
        if owner in held:return ('HOLD:revoked_dependency',None)
        if owner not in active:return ('HOLD:inactive_context',None)
        return ('OBSERVED_HISTORICAL_BYTES',reader.restore(key))
    def exercise(label,active):
        ks=keys(active);trace=dep.Trace(lazy,h(lazy),inv,budget=0);paths={}
        for k in ks:
            start=len(trace.events)
            need(trace.restore(k)==docs[k][1],'actual_trace:'+k)
            paths[k]=tuple(trace.events[start:])
        idx=ObservedIndex(trace,ks,paths)
        choice=cost.plan(idx,ks)
        holdout=tuple(reversed(ks))+ks
        options=[('cold',dict(policy='static',budget=0,selected=[])),('chosen',choice)]
        # Measure actual independent restorations of all roots in the selected
        # context, twice in different order; do not treat model cost as timing.
        measured={}
        for name,plan in options:
            reader=new_reader();reader.configure(plan);before=reader.report()
            for k in holdout:
                status,b=read_scoped(reader,k,active,set())
                need(status=='OBSERVED_HISTORICAL_BYTES' and b==docs[k][1],'heldout_exact:'+k)
            after=reader.report();m=dep.metrics(before,after)
            predicted=dep.simulate(idx.events(holdout),idx.sizes,plan['policy'],plan['budget'],[tuple(x) for x in plan['selected']])
            need(all(m[k]==predicted[k] for k in ('template_decodes','template_hits','decoded_template_bytes')),'measured_trace')
            need(after['peak_resident_bytes']==predicted['peak_resident_bytes']<=16384,'payload_budget')
            reader.retire();need(reader.report()['resident_bytes']==0,'cache_retirement')
            measured[name]=dict(**m,resident_bytes=after['resident_bytes'],peak_resident_bytes=after['peak_resident_bytes'])
        return dict(context=label,active=sorted(active),root_count=len(ks),heldout_requests=len(holdout),training_requests=len(ks),
                    choice=choice,measured=measured,authority=False)
    for i,label in enumerate(('divergent','inconclusive','conflicted','matched','empty','divergent','all')):
        active=required(label);ctx=context(active,'r19/'+str(i)+'/'+label)
        before=selected
        candidate,rs,sup=run_bounded_self_organization('r19/'+str(i),before,ctx,(ctx,),ctx,policy,16)
        verify_supervisor(before,candidate,rs,sup)
        need(domain(candidate)==active and closed(active) and rs[-1].status==NO_CHANGE,'context_convergence:'+label)
        # Every proposed active surface is re-observed before host-local
        # working-set adoption. No read authority comes from the proposal.
        measured=exercise(label,active)
        selected=candidate
        stages.append(dict(**measured,source_digest=before.digest,final_digest=selected.digest,
                           revision=selected.revision,cycles=len(rs),omitted_roots=228-len(keys(active))))
        stage_receipts.append(dict(context=ctx.to_dict(),source=before.to_dict(),final=selected.to_dict(),
                                  supervisor=sup.to_dict(),cycles=[r.to_dict() for r in rs]))
        print('PASS R19 context '+str(i)+' '+label,flush=True)
    # Reobservation changes back to the original context after a proposal.
    start=state(required('divergent'));other=context(required('matched'),'proposal')
    original_context=context(required('divergent'),'changed-reobservation')
    back,rs,sup=run_bounded_self_organization('r19/rollback',start,other,(other,),original_context,policy,1)
    verify_supervisor(start,back,rs,sup)
    need(rs[0].status==ROLLED_BACK and back.digest==start.digest and rs[0].source_restored_on_failure,'native_rollback')
    # Explicit dependency overlay: if a source is withdrawn, its successor
    # routes are held; source bytes remain available for historical audit.
    refusal=[];reader=new_reader()
    for label in sources:
        source='source-'+label;affected=codec.affected(case_parents,{source})
        need(affected==required(label),'source_revocation_closure')
        for n in sorted(affected):
            for k in case_roots[n]:
                need(read_scoped(reader,k,set(names),affected)==('HOLD:revoked_dependency',None),'revoked_use')
                refusal.append([label,k,'HOLD:revoked_dependency'])
        unaffected=set(names)-affected
        for k in keys(unaffected):
            status,b=read_scoped(reader,k,set(names),affected)
            need(status=='OBSERVED_HISTORICAL_BYTES' and b==docs[k][1],'unaffected_history')
    for k in keys(set(names)-required('matched')):
        need(read_scoped(reader,k,required('matched'),set())==('HOLD:inactive_context',None),'inactive_use')
        refusal.append(['inactive',k,'HOLD:inactive_context'])
    need(read_scoped(reader,'absent',set(names),set())==('NO_DATA',None),'missing_root')
    reader.retire()
    final_reader=new_reader()
    need(all(final_reader.restore(k)==docs[k][1] for k in sorted(docs)),'full_archive_after_reorganization')
    final_reader.retire()
    # All original inputs still exist at the same hashes.
    need(inventory(saved)['receipt.json']==h((saved/'receipt.json').read_bytes()),'receipt_stable')
    z=inventory(saved);z.pop('receipt.json');need(z==sr['files'],'source_archive_unchanged')
    put(out/'supervisor-evidence.json',dict(stages=stage_receipts,rollback=dict(source=start.to_dict(),final=back.to_dict(),supervisor=sup.to_dict(),cycles=[r.to_dict() for r in rs])))
    put(out/'result.json',dict(status='SCOPED_REASSEMBLY_V9_R19_WHOLE_CYCLE_ORGANIZATION_PASS',
        R18_independent_preserved=True,source_cases=4,successors=7,roots=228,original_bytes=3722111,
        separate_R18_archive_bytes=2674873,shared_image_bytes=len(original),selected_distillation=dist,
        lazy_bytes=len(lazy),lazy_sha256=h(lazy),original_image_sha256=pin,
        global_objects=len(global_image['objects']),distinct_root_addresses=228,
        stages=stages,rollback=True,refusals=refusal,all_roots_restored_after=True,
        full_integration=False,live_memory_authority_connected=False,formal_descent=False,
        authority=False,execution_permission=False,source_retirement=False,R16_independent_pending=True))
    print('SCOPED_REASSEMBLY_V9_R19_WHOLE_CYCLE_ORGANIZATION_PASS',flush=True)
if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
