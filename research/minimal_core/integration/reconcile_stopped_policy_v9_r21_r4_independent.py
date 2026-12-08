"""Independent R4 two-route authority reconciliation and actual R52 shadows.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from dataclasses import asdict, replace
from hashlib import sha256
import json, os, sys, tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def h(b):return sha256(b).hexdigest()
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def closure(parents,roots):
    seen=set(roots);todo=list(roots)
    while todo:
        x=todo.pop()
        for child,ps in parents.items():
            if x in ps and child not in seen:seen.add(child);todo.append(child)
    return seen

def run(repo,out):
    sys.path.append(str(repo));c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r52'))
    from common_service import AuthenticatedArchive,domain_for,GraveArchive,TIP,MODES,CommonWorker,confirm
    from recovery_service import live_group
    from restart_service import root
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CYCLE,GRAVE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import CycleInputs
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r4 import Authority,Owner
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    r=json.loads((e/'receipt.json').read_bytes())
    archive=(e/'normal/archive.json').read_bytes();invraw=(e/'normal/root-inventory.json').read_bytes()
    need(h(archive)==ARCHIVE and h(invraw)==INVENTORY,'cycle_pins')
    inv=json.loads(invraw);image=distill_history.restore(archive,ARCHIVE,r['original_image_sha256'])
    ref={k:memory_image.unpack(image,k,v['sha256']) for k,v in inv['roots'].items()}
    old=c/'memoryos/data';inputs=(repo,old/'r21',old/'r23',old/'r42/normal-archive')
    a=AuthenticatedArchive(*inputs[:3]).archive;domain=domain_for(a)
    profile=GraveArchive.load(inputs[3]).verify(repo,TIP)[0]['sha256']
    oldref={k:a.restore(k) for k in sorted(a.inventory())}
    keys=sorted(ref);oldkeys=sorted(oldref)
    need(len(keys)==228 and len(oldkeys)==25 and not set(keys)&set(oldkeys),'domain_inventory')
    contexts={k:'all' for k in domain.labels};contexts['r18-initial']='memorial'
    old_rev=['r22-independent-g3:0'];old_held=closure(a.graph(),old_rev)
    old_allowed={k for k in oldkeys if (contexts[k.split('/')[0]]=='all' or
        k.endswith('/'+contexts[k.split('/')[0]])) and a.binding(k).origin not in old_held}
    cycle_held=closure(inv['case_parents'],['source-divergent'])
    cycle_allowed={k for k in keys if k.split('/',1)[0] not in cycle_held}
    need(len(old_allowed)==15 and len(cycle_allowed)==167,'reference_partition')
    source=c/'evidence/integration/reassembly-v9-r21-cycle-checkpoint-r2-independent'
    prior=json.loads((source/'receipt.json').read_bytes())
    need(prior['status']=='SCOPED_REASSEMBLY_V9_R21_R2_INDEPENDENT_PASS','R2_scope')
    before=next(x for x in prior['cases'] if x['case']=='before_accept')
    after=next(x for x in prior['cases'] if x['case']=='after_accept')
    need(before['genesis_sha256']==after['genesis_sha256'] and
         before['candidate_sha256']==after['candidate_sha256'] and
         before['transcript_sha256']==after['transcript_sha256'],'same_R2_lineage')
    d=source/'r21-r2-independent-normal'/'before_accept'
    out.mkdir(parents=True,exist_ok=False)
    rows=[];refusals=[];cuts=[];shadows=boots=cycle_reads=cycle_denied=legacy_reads=legacy_denied=0
    def deny(name,fn,reason):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    def dispose(w):
        if w is not None:
            if w.process.is_alive():w.process.kill()
            w.process.join(15);w.disconnect()
    def append(raw,kind,data):
        lines=raw.splitlines()
        return raw+seal({'data':data,'kind':kind,'parent':h(lines[-1]),'seq':len(lines)})+b'\n'
    def scan(port,tag,allkeys,want,reference,chunk_size):
        actual={}
        order=list(reversed(allkeys))
        for i in range(0,len(order),chunk_size):
            chunk=order[i:i+chunk_size]
            allow=[k for k in chunk if k in want];block=[k for k in chunk if k not in want]
            z=port.call(tag,'batch_validate',chunk)
            need([k for k,_ in z['bundle']['inner']['entries']]==allow and
                 [k for k,_,_ in z['refused']]==block,'independent_batch_partition')
            b=port.call(tag,'batch_read',z['bundle'])
            immediate=port.call(tag,'immediate',chunk)
            need([k for k,_ in b['reads']]==allow and not b['refused'] and
                 b['reads']==immediate['reads'] and not immediate['read_refused'] and
                 immediate['validation_refused']==z['refused'],'independent_batch_immediate')
            for k,v in b['reads']:
                ticket=port.call(tag,'scalar_validate',k)
                need(bytes.fromhex(v)==reference[k] and
                     bytes.fromhex(port.call(tag,'scalar_read',k,ticket))==reference[k],
                     'independent_scalar_eager_bytes')
                actual[k]=h(reference[k])
        need(set(actual)==want,'exact_root_set')
        return [len(actual),len(allkeys)-len(actual),h(seal([[k,actual[k]] for k in sorted(actual)]))]
    def observe(owner,authority,canonical,projected,mode,cycle_updated,old_updated,durable):
        nonlocal boots,shadows,cycle_reads,cycle_denied,legacy_reads,legacy_denied
        port,ready=owner.start()
        need(authority.path.read_bytes()==canonical and ready['unified_tip']==h(canonical.splitlines()[-1]) and
             ready['legacy_tip']==h(projected.splitlines()[-1]) and ready['transitions']==int(cycle_updated),
             'independent_typed_tip')
        legacy=ready['worker'];legacy_report={k:v for k,v in legacy.items() if k!='cycle'}
        shadow=CommonWorker(inputs,projected,ready['legacy_tip'],mode)
        try:
            expected=confirm(shadow,domain,profile,projected,ready['legacy_tip'],mode)
            need(expected==legacy_report,'original_R52_shadow')
            want=old_allowed if old_updated else set(oldkeys)
            z=port.call(GRAVE,'immediate',list(reversed(oldkeys)))
            v=shadow.read._channel.request('immediate',[list(reversed(oldkeys))])
            need({**z,'bundle':z['bundle']['inner']}==v,'original_R52_wire')
            need(set(k for k,_ in z['reads'])==want,'old_independent_partition')
            for k,val in z['reads']:
                tick=port.call(GRAVE,'scalar_validate',k)
                need(bytes.fromhex(val)==oldref[k] and
                     bytes.fromhex(port.call(GRAVE,'scalar_read',k,tick))==oldref[k],
                     'old_scalar_eager')
            old_result=[len(want),len(oldkeys)-len(want),h(seal([[k,h(oldref[k])] for k in sorted(want)]))]
            need(shadow.stop()==expected and not live_group(shadow.pgid),'shadow_stop')
            shadows+=1
        finally:dispose(shadow)
        anchor=legacy['cycle']['anchor']
        need(anchor['pin']==(candidate.pin if cycle_updated else genesis.pin),'selected_anchor')
        ident=h(seal([CYCLE,anchor['pin'],profile,ready['legacy_tip'],
                      legacy['state']['term'],legacy['state']['checkpoint']]))
        point={**durable,'host':'r21-r3-boot:'+ident,'epoch':durable['epoch']+legacy['incarnations'],
               'previous':h(seal(durable))}
        need(legacy['cycle']['point']==h(seal(point)) and
             legacy['cycle']['durable_policy']==h(seal(durable)) and
             not ready['execution_permission'],'independent_worker_point')
        cycle_result=scan(port,CYCLE,keys,cycle_allowed if cycle_updated else set(keys),ref,3)
        boots+=1;cycle_reads+=cycle_result[0];cycle_denied+=cycle_result[1]
        legacy_reads+=old_result[0];legacy_denied+=old_result[1]
        return port,dict(cycle=cycle_result,legacy=old_result,point=h(seal(point)),
                         term=legacy['state']['term'],legacy_tip=ready['legacy_tip'],
                         unified_tip=ready['unified_tip'])
    with tempfile.TemporaryDirectory(prefix='r21-r4-independent-') as tmp:
        t=Path(tmp);store=t/'objects';store.mkdir()
        for name,pin in [('genesis.json',before['genesis_sha256']),('candidate.json',before['candidate_sha256'])]:
            raw=(d/name).read_bytes();need(h(raw)==pin,'checkpoint_pin')
            with (store/(pin+'.json')).open('xb') as f:f.write(raw)
        history=(d/'reservations.jsonl').read_bytes();need(h(history)==before['transcript_sha256'],'R2_history')
        genesis=Anchor(**before['selected']);candidate=Anchor(**after['selected'])
        gen=json.loads((store/(genesis.pin+'.json')).read_bytes())
        successor=json.loads((store/(candidate.pin+'.json')).read_bytes())
        base=CycleInputs(archive,invraw,store,genesis,genesis,history,h(history.splitlines()[-1]),gen['scope']['reservation_profile'])
        initial=seal(dict(schema='r21-r4-stopped-typed-authority-v1',
            legacy_root=json.loads(root(domain,profile)),cycle_genesis=asdict(genesis),
            cycle_history_sha256=h(history),cycle_history_tip=base.history_tip,
            cycle_profile=base.profile,archive=h(archive),inventory=h(invraw)))+b'\n'
        cfg=dict(contexts=contexts,revoked=old_rev);change=dict(previous=genesis.pin,anchor=asdict(candidate))
        both=dict(legacy=cfg,cycle=change)
        safe='source-matched/debt.json';normalized=None
        for i,mode in enumerate(MODES):
            first_ticket=None;first_final=None
            for route in ('atomic','cycle_first'):
                name=mode+'-'+route;path=t/(name+'.jsonl')
                authority=Authority(path,domain,profile,base);owner=Owner(inputs,authority,mode)
                raw=initial;projected=root(domain,profile)+b'\n'
                try:
                    if route=='cycle_first':
                        owner.cycle_accept(genesis.pin,candidate);raw=append(raw,'cycle_accept',change)
                    raw=append(raw,'boot',dict(incarnation=1));projected=append(projected,'boot',dict(incarnation=1))
                    updated=route=='cycle_first'
                    port,first=observe(owner,authority,raw,projected,mode,updated,False,
                                       successor['state']['point'] if updated else gen['state']['point'])
                    stale=port.call(CYCLE,'scalar_validate',safe)
                    owner.stop()
                    if route=='atomic':
                        # Independent byte construction. Test a different interruption
                        # boundary in each mode, including zero and a complete suffix.
                        full=append(raw,'configure_both',both);suffix=full[len(raw):]
                        cut=(0,1,len(suffix)-1,len(suffix))[i]
                        deny(name+':cut',lambda:owner.configure_both(contexts,old_rev,genesis.pin,candidate,
                            fixture_cut=cut),'injected_append_interruption')
                        need(path.read_bytes()==raw+suffix[:cut],'exact_partial_bytes')
                        deny(name+':pending_read',authority.checked,'pending_transcript_append')
                        deny(name+':pending_boot',owner.start,'pending_transcript_append')
                        need(authority.recover()==h(full.splitlines()[-1]) and path.read_bytes()==full,'exact_completion')
                        cuts.append(dict(mode=mode,cut=cut,suffix_bytes=len(suffix),sha256=h(full)))
                        raw=full
                    else:
                        owner.configure(contexts,old_rev);raw=append(raw,'configure',cfg)
                    projected=append(projected,'configure',cfg)
                    need(path.read_bytes()==raw,'independent_policy_bytes')
                    retained=authority.tip
                    deny(name+':reverse_anchor',lambda:owner.cycle_accept(candidate.pin,genesis),'cycle_successor_only')
                    need(path.read_bytes()==raw and authority.tip==retained,'refusal_does_not_write')
                    authority=Authority.reopen(path,domain,profile,base,retained)
                    owner=Owner(inputs,authority,mode)
                    raw=append(raw,'boot',dict(incarnation=2));projected=append(projected,'boot',dict(incarnation=2))
                    port,final=observe(owner,authority,raw,projected,mode,True,True,successor['state']['point'])
                    deny(name+':stale_ticket',lambda:port.call(CYCLE,'scalar_read',safe,stale),'stale_or_wrong_read_evidence')
                    current=port.call(CYCLE,'scalar_validate',safe)
                    sem={k:v for k,v in final.items() if k!='unified_tip'}
                    if route=='atomic':
                        first_ticket=current;first_final=final
                    else:
                        need(sem=={k:v for k,v in first_final.items() if k!='unified_tip'} and
                             final['unified_tip']!=first_final['unified_tip'],'distinct_history_same_semantics')
                        deny(name+':foreign_same_point',lambda:port.call(CYCLE,'scalar_read',safe,first_ticket),
                             'stale_or_wrong_read_evidence')
                    if normalized is None:normalized=sem
                    need(sem==normalized,'four_route_semantics')
                    owner.stop()
                    actual,state=authority.checked()
                    need(actual==raw and state.legacy==projected and state.selected.anchor==candidate and
                         state.boots==2 and state.transitions==1,'final_exact_state')
                    (out/(name+'-unified.jsonl')).write_bytes(actual)
                    (out/(name+'-projection.jsonl')).write_bytes(projected)
                    rows.append(dict(mode=mode,route=route,first=first,final=final,
                                     unified_sha256=h(actual),projection_sha256=h(projected)))
                finally:dispose(owner.worker)
    need((boots,shadows,cycle_reads,cycle_denied,legacy_reads,legacy_denied)==
         (16,16,2916,732,320,80),'independent_counts')
    need(len(cuts)==4 and len(refusals)==32 and len(rows)==8,'independent_negative_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R4_INDEPENDENT_PASS',boots=boots,
        legacy_shadows=shadows,cycle_root_decisions=cycle_reads+cycle_denied,
        cycle_reads=cycle_reads,cycle_refusals=cycle_denied,
        legacy_root_decisions=legacy_reads+legacy_denied,legacy_reads=legacy_reads,
        legacy_refusals=legacy_denied,partial_cuts=cuts,rows=rows,refusals=refusals,
        scoped_stopped_policy_transition=True,single_authority_log=True,
        live_cycle_policy_update=False,global_revocation_certified=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    (out/'result.json').write_bytes(seal(result)+b'\n')
    print(result['status'],boots,cycle_reads+cycle_denied,legacy_reads+legacy_denied)

if __name__=='__main__':run(Path(sys.argv[1]).resolve(),Path(sys.argv[2]).resolve())
