"""Separate R19 reconciliation of retained archive, structural proposal and read trace.
Do not import the R19 probe. Reuse the independent R17 root walker, reconstruct
dictionary representation separately, derive the context graph from R18 actual
source/successor bytes, and independently derive template accesses and cache
counts. Re-run native v0.78 proposals and actual held-out restores.
No production read or lifecycle credentials are minted.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
import json,sys

def run(repo,normal,optimized,out):
    sys.path.append(str(repo))
    c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'integration'))
    from reconcile_native_cycle_v9_r17_independent import decode_image,need,digest,seal,read,inv
    from research.minimal_core.r23 import memory_image as codec
    from research.minimal_core.memoryos import dependency_residency as dep,cost_residency as cost
    from runtime.kuuos_self_organization_types_v0_78 import StructureState,ObservationContext,SelfOrganizationPolicy,ADOPTED,NO_CHANGE,ROLLED_BACK,cycle_receipt_digest
    from runtime.kuuos_self_organization_supervisor_v0_78 import run_bounded_self_organization,bounded_supervisor_receipt_digest
    def canonical(x):return json.loads(seal(x))
    parent=c/'evidence/integration/reassembly-v9-r18-learn-next-cycle-independent'
    saved=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization'
    receipt=json.loads((saved/'receipt.json').read_bytes());actual=inv(saved);actual.pop('receipt.json')
    need(actual==receipt['files'] and len(actual)==10 and receipt['tested_head']=='e70a77dbfbf7f836ccf8f9b5df0c28aea947876a' and receipt['run_id']=='47961387107','all_10_R19_saved_hashes')
    need(inv(saved/'normal')==inv(saved/'optimized')==inv(normal)==inv(optimized) and len(inv(normal))==4,'all_four_deterministic')
    result=read(normal/'result.json')
    need(result['status']=='SCOPED_REASSEMBLY_V9_R19_WHOLE_CYCLE_ORGANIZATION_PASS' and all(receipt[k]==v for k,v in result.items()),'R19_result_binding')
    r18=read(parent/'normal/result.json')
    docs={};case_roots={};parents={}
    def recover_case(name,row):
        image=read(parent/'normal'/(name+'.json'))
        pins=row['memory']['pins'];need(set(pins)==set(image['roots']),'prior_root_domain')
        roots=[]
        for k,pin in sorted(pins.items()):
            b=codec.unpack(image,k,pin);need(digest(b)==pin,'prior_root_pin')
            address=name+'/'+k;need(address not in docs,'address_collision');docs[address]=b;roots.append(address)
        case_roots[name]=roots
    for row in r18['source_cases']:
        name='source-'+row['name'];parents[name]=[];recover_case(name,row)
        learn=json.loads(docs[name+'/LearnOS/snapshot.json'])
        need((learn['learn_state_digest'],learn['learning_delta_digest'])==(row['learn_state_digest'],row['learning_delta_digest']),'source_learning_pin')
    for row in r18['successors']:
        name='next-'+row['name'];recover_case(name,row)
        learn=docs[name+'/source/learn.json'];debt=docs[name+'/source/debt.json']
        # Resolve by actual retained source identity and exact bytes, not content-only aliases.
        matches=[s for s in parents if not parents[s] and name.startswith('next-'+s.removeprefix('source-')+'-')
                 and docs[s+'/LearnOS/snapshot.json']==learn and docs[s+'/debt.json']==debt]
        need(len(matches)==1,'unique_scoped_source');p=matches[0];parents[name]=[p]
        w=json.loads(docs[name+'/successor/witness.json'])
        l=json.loads(learn)
        need(w['replan']['genesis']['source_learn_state_digest']==l['learn_state_digest'] and w['replan']['genesis']['source_learning_delta_digest']==l['learning_delta_digest'] and w['mission_commits'][:11]==json.loads(docs[p+'/mission/prefix.json']) and w['receipt']==row['receipt'],'successor_dependency')
    inventory={k:{'sha256':digest(v)} for k,v in docs.items()}
    need(len(docs)==228 and len(parents)==11 and sum(map(len,docs.values()))==3722111,'original_domain')
    need(read(normal/'root-inventory.json')==dict(roots=inventory,case_roots=case_roots,case_parents=parents,authority=False),'all_addresses_and_parents')
    archive=(normal/'archive.json').read_bytes();capsule=read(normal/'archive.json')
    need(digest(archive)==result['lazy_sha256'] and len(archive)==result['lazy_bytes']==1582050 and capsule['schema']=='r23_ref_string_v1','capsule_identity')
    words=capsule['strings'];need(words==sorted(set(words)),'string_inventory')
    def dictionary(x):
        if type(x) is list:return [dictionary(y) for y in x]
        if type(x) is not dict:return x
        if '@s' in x:
            i=x['@s'];need(set(x)=={'@s'} and type(i) is int and 0<=i<len(words),'dictionary_index')
            return words[i]
        return {k:dictionary(v) for k,v in x.items()}
    index=dictionary(capsule['body']);hashes=index['hashes']
    need(index['schema']=='r23_ref_index_v1' and hashes==sorted(set(hashes)) and len(hashes)==len(index['objects'])==897,'object_inventory')
    def references(x):
        if type(x) is list:return [references(y) for y in x]
        if type(x) is not dict:return x
        if '@r' in x:
            i=x['@r'];need(set(x)=={'@r'} and type(i) is int and 0<=i<len(hashes),'reference_index')
            return {codec.MARK:hashes[i]}
        return {k:references(v) for k,v in x.items()}
    image=dict(version='r23_exact_memory_image_v1',roots=references(index['roots']),objects={h:references(v) for h,v in zip(hashes,index['objects'],strict=True)})
    raw=seal(image)+b'\n';need(len(raw)==result['shared_image_bytes']==2190655 and digest(raw)==result['original_image_sha256'],'independent_representation')
    pins,objects=decode_image(image,docs)
    need(pins=={k:v['sha256'] for k,v in inventory.items()} and objects==897,'independent_228_root_bytes')
    sizes={};paths={}
    for k in sorted(docs):
        events=[('root',k)];sizes[events[0]]=len(seal(image['roots'][k]));seen=set()
        def visit(x):
            if type(x) is list:
                for y in x:visit(y)
            elif type(x) is dict:
                if codec.MARK in x:
                    h=x[codec.MARK]
                    if h not in seen:
                        seen.add(h);key=('object',h);events.append(key)
                        sizes[key]=len(seal(image['objects'][h]));visit(image['objects'][h])
                else:
                    for y in x.values():visit(y)
        visit(image['roots'][k]['template']);paths[k]=tuple(events)
    class Index:
        def __init__(self,keys):
            self.paths={k:paths[k] for k in keys}
            self.sizes={t:sizes[t] for p in self.paths.values() for t in p}
        def events(self,keys):return [v for k in keys for v in self.paths[k]]
    def simulate(events,plan):
        selected={tuple(k) for k in plan['selected']};cap=plan['budget'];resident=[];used=peak=hits=decodes=decoded=0
        for event in events:
            if event in resident:
                hits+=1;resident.remove(event);resident.append(event);continue
            n=sizes[event];decodes+=1;decoded+=n
            if n>cap or (plan['policy']=='static' and event not in selected):continue
            while resident and used+n>cap:used-=sizes[resident.pop(0)]
            resident.append(event);used+=n;peak=max(peak,used)
        return dict(template_decodes=decodes,template_hits=hits,decoded_template_bytes=decoded,peak_resident_bytes=peak,resident_bytes=used)
    def required(label):
        if label=='all':return set(parents)
        if label=='empty':return set()
        p='source-'+label;return {p}|{n for n,v in parents.items() if p in v}
    def keys(active):return tuple(k for n in sorted(active) for k in case_roots[n])
    protected={'authority_granted':0.,'archive_retained':1.,'root_count':228.,'obstructions_retained':11.}
    def coordinates(active):return dict(protected,**{'case/'+n:float(n in active) for n in parents})
    def state(active):return StructureState(0,tuple(sorted(coordinates(active).items())),tuple(sorted(protected)))
    def context(active,label):
        t=coordinates(active);return ObservationContext(label,tuple(sorted(t.items())),tuple((k,1.) for k in sorted(t)))
    policy=SelfOrganizationPolicy(max_candidates=32,max_changed_coordinates=2,step_fractions=(1.,))
    def supervisor_ok(src,dst,rs,sup):
        need(sup.receipt_digest==bounded_supervisor_receipt_digest(sup) and sup.initial_state_digest==src.digest and sup.final_state_digest==dst.digest and sup.cycle_count==len(rs),'supervisor_binding')
        tip=src.digest
        for r in rs:
            need(r.receipt_digest==cycle_receipt_digest(r) and r.source_state_digest==tip and not r.authority_widening_performed and not r.host_state_write_performed,'cycle_binding')
            tip=r.final_state_digest
        need(tip==dst.digest and all(dst.values[k]==v for k,v in protected.items()),'protected_coordinates')
    ev=read(normal/'supervisor-evidence.json')
    current=state(set(parents));checks=[];total_adopted=total_no_change=total_requests=0
    aggregate={m:dict(template_decodes=0,template_hits=0,decoded_template_bytes=0) for m in ('cold','chosen')}
    fresh_counts=0
    for i,label in enumerate(('divergent','inconclusive','conflicted','matched','empty','divergent','all')):
        active=required(label);ks=keys(active);row=result['stages'][i]
        ctx=context(active,'r19/'+str(i)+'/'+label)
        final,rs,sup=run_bounded_self_organization('r19/'+str(i),current,ctx,(ctx,),ctx,policy,16)
        supervisor_ok(current,final,rs,sup)
        need(ev['stages'][i]==canonical(dict(context=ctx.to_dict(),source=current.to_dict(),final=final.to_dict(),supervisor=sup.to_dict(),cycles=[r.to_dict() for r in rs])),'independent_supervisor_replay')
        need(final.values==coordinates(active) and rs[-1].status==NO_CHANGE and all(set(parents[n])<=active for n in active),'exact_context')
        need(row['context']==label and row['active']==sorted(active) and row['root_count']==len(ks) and row['source_digest']==current.digest and row['final_digest']==final.digest and row['cycles']==len(rs) and row['revision']==final.revision,'context_record')
        total_adopted+=sum(r.status==ADOPTED for r in rs);total_no_change+=sum(r.status==NO_CHANGE for r in rs)
        idx=Index(ks)
        choice=cost.plan(idx,ks)
        need(canonical(choice)==row['choice'],'independent_trace_planner')
        heldout=tuple(reversed(ks))+ks
        fresh=ks[::2]+ks[1::2]+tuple(reversed(ks))
        total_requests+=len(heldout)
        for mode,plan in [('cold',dict(policy='static',budget=0,selected=[])),('chosen',choice)]:
            pred=simulate(idx.events(heldout),plan)
            need(all(row['measured'][mode][k]==v for k,v in pred.items()),'independent_cache_counts')
            need(row['measured'][mode]['root_requests']==len(heldout) and row['measured'][mode]['resident_bytes']==pred['resident_bytes'],'cache_scope_before_retire')
            for k in aggregate[mode]:aggregate[mode][k]+=pred[k]
            reader=dep.History(archive,digest(archive),inventory,budget=0);reader.configure(plan);before=reader.report()
            for k in fresh:need(reader.restore(k)==docs[k],'fresh_order_root')
            after=reader.report();m=dep.metrics(before,after);p=simulate(idx.events(fresh),plan)
            need(all(m[k]==p[k] for k in ('template_decodes','template_hits','decoded_template_bytes')) and after['peak_resident_bytes']==p['peak_resident_bytes']<=16384 and after['resident_bytes']==p['resident_bytes'],'fresh_order_cache')
            reader.retire();need(reader.report()['resident_bytes']==0,'fresh_retire');fresh_counts+=len(fresh)
        checks.append(dict(context=label,roots=len(ks),cycles=len(rs),revision=final.revision,heldout_requests=len(heldout)))
        current=final
    start=state(required('divergent'));other=context(required('matched'),'proposal');backctx=context(required('divergent'),'changed-reobservation')
    back,rs,sup=run_bounded_self_organization('r19/rollback',start,other,(other,),backctx,policy,1)
    supervisor_ok(start,back,rs,sup)
    need(rs[0].status==ROLLED_BACK and back.digest==start.digest and rs[0].source_restored_on_failure,'rollback')
    need(ev['rollback']==canonical(dict(source=start.to_dict(),final=back.to_dict(),supervisor=sup.to_dict(),cycles=[r.to_dict() for r in rs])),'rollback_record')
    expected=[]
    for row in r18['source_cases']:
        label=row['name'];affected=required(label)
        for n in sorted(affected):
            for k in case_roots[n]:expected.append([label,k,'HOLD:revoked_dependency'])
    for k in keys(set(parents)-required('matched')):expected.append(['inactive',k,'HOLD:inactive_context'])
    need(result['refusals']==expected and len(expected)==411,'refusal_partition')
    need(total_adopted==20 and total_no_change==7 and total_requests==1034 and fresh_counts==2068,'finite_observed_domain')
    need(all(result[k] is False for k in ('full_integration','live_memory_authority_connected','formal_descent','authority','execution_permission','source_retirement')),'nonpromotion')
    final=dict(status='SCOPED_REASSEMBLY_V9_R19_INDEPENDENT_PASS',saved_evidence_files=10,deterministic_files=4,
        exact_restored_roots=228,global_objects=objects,original_bytes=3722111,archive_bytes=len(archive),
        original_addresses_preserved=True,independent_dictionary_decoder=True,independent_trace_reconstruction=True,
        stages=checks,adopted=total_adopted,no_change=total_no_change,rollback=1,refusal_rows=len(expected),
        original_heldout_requests=total_requests,fresh_order_restore_calls=fresh_counts,aggregate_cache=aggregate,
        R1_failure_preserved=True,cache_measurement_before_retire=True,actual_post_retire_zero_checked=True,R16_independent_pending=True,authority=False,execution_permission=False,full_integration=False,live_memory_authority_connected=False,formal_descent=False,source_retirement=False)
    with out.open('xb') as f:f.write(seal(final)+b'\n')
    print(final['status'],flush=True)
if __name__=='__main__':run(*(Path(x) for x in sys.argv[1:]))
