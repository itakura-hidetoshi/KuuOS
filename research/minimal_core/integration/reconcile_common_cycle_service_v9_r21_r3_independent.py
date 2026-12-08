"""Independent R3 configured-history comparisons of the actual R52 service.
Both read domains traverse the real shared worker. Compare a separately
computed causal closure and point identity, unchanged R52 shadow, and
eager cycle bytes. No unified policy writer or live cycle update.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from hashlib import sha256
from dataclasses import asdict
import json, os, signal, sys, tempfile

def need(ok,k):
    if not ok:raise ValueError(k)
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def h(b):return sha256(b).hexdigest()
def descendants(parents,seed):
    seen=set(seed); todo=list(seed)
    for x in todo:
        for child,ps in parents.items():
            if x in ps and child not in seen:
                seen.add(child);todo.append(child)
    return seen
def write(p,raw):
    with p.open('xb') as f:f.write(raw)

def run(repo,out):
    sys.path.append(str(repo));c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r52'))
    from common_service import (AuthenticatedArchive,domain_for,GraveArchive,TIP,
        CommonWorker,confirm,MODES)
    from recovery_service import RecoveryLog,live_group
    from restart_service import root
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CYCLE,GRAVE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import CycleInputs,Owner
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    r=json.loads((e/'receipt.json').read_bytes())
    archive=(e/'normal/archive.json').read_bytes();invraw=(e/'normal/root-inventory.json').read_bytes()
    need(h(archive)==ARCHIVE and h(invraw)==INVENTORY,'archive_pins')
    inv=json.loads(invraw);img=distill_history.restore(archive,ARCHIVE,r['original_image_sha256'])
    ref={k:memory_image.unpack(img,k,v['sha256']) for k,v in inv['roots'].items()}
    need(len(ref)==228 and len(img['objects'])==897,'cycle_reference')
    old=c/'memoryos/data';inputs=(repo,old/'r21',old/'r23',old/'r42/normal-archive')
    auth=AuthenticatedArchive(*inputs[:3]);a=auth.archive;domain=domain_for(a)
    profile=GraveArchive.load(inputs[3]).verify(repo,TIP)[0]['sha256']
    first=root(domain,profile)
    source=c/'evidence/integration/reassembly-v9-r21-cycle-checkpoint-r2-independent'
    prior=json.loads((source/'receipt.json').read_bytes())
    saved=json.loads((c/'evidence/integration/reassembly-v9-r21-common-service-r3/receipt.json').read_bytes())
    need(prior['status']=='SCOPED_REASSEMBLY_V9_R21_R2_INDEPENDENT_PASS' and
        saved['status']=='SCOPED_REASSEMBLY_V9_R21_R3_COMMON_SERVICE_PASS','prior_status')
    oldkeys=tuple(sorted(a.inventory()));keys=tuple(sorted(ref))
    need(len(oldkeys)==25 and not set(oldkeys)&set(keys),'domain_separation')
    old_ref={k:a.restore(k) for k in oldkeys}
    contexts={k:'all' for k in domain.labels};contexts['r18-initial']='memorial'
    old_rev=['r22-independent-g3:0']
    old_held=descendants(a.graph(),old_rev)
    expected_old=[k for k in oldkeys if (contexts[k.split('/')[0]]=='all' or
                  k.endswith('/'+contexts[k.split('/')[0]])) and a.binding(k).origin not in old_held]
    need(len(expected_old)==15,'old_causal_reference')
    cycle_held=descendants(inv['case_parents'],['source-divergent'])
    first_config=seal(dict(seq=1,parent=h(first),kind='configure',
                            data=dict(contexts=contexts,revoked=old_rev)))
    boot_line=seal(dict(seq=2,parent=h(first_config),kind='boot',data=dict(incarnation=1)))
    expected_raw=b'\n'.join([first,first_config,boot_line])+b'\n'
    expected_tip=h(boot_line)
    rows=[];refusals=[];cycle_decisions=cycle_reads=cycle_denied=old_decisions=old_reads=0
    def deny(name,fn,reason):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    def dispose(w):
        if w is None:return
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp() and live_group(w.pgid):
                os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
        w.process.join(15);w.disconnect()
    out.mkdir(parents=True,exist_ok=False)
    with tempfile.TemporaryDirectory(prefix='r21-r3-independent-') as tmp:
        t=Path(tmp)
        for case in ('before_accept','after_accept'):
            accepted=case=='after_accept';d=source/'r21-r2-independent-normal'/case
            row=next(x for x in prior['cases'] if x['case']==case)
            store=t/(case+'-objects');store.mkdir()
            for n,pin in [('genesis.json',row['genesis_sha256']),('candidate.json',row['candidate_sha256'])]:
                b=(d/n).read_bytes();need(h(b)==pin,'checkpoint_pin');write(store/(pin+'.json'),b)
            history=(d/'reservations.jsonl').read_bytes()
            need(h(history)==row['transcript_sha256'],'cycle_history_pin')
            anchor=json.loads((d/'external-anchor.json').read_bytes());need(anchor==row['selected'],'external_anchor')
            gen=json.loads((store/(row['genesis_sha256']+'.json')).read_bytes())
            genesis=Anchor(row['genesis_sha256'],0,None,gen['scope']['reservation'],gen['transcript_sha256'])
            ci=CycleInputs(archive,invraw,store,Anchor(**anchor),genesis,history,
                h(history.splitlines()[-1]),gen['scope']['reservation_profile'])
            durable=json.loads((store/(anchor['pin']+'.json')).read_bytes())['state']['point']
            durable_id=h(seal(durable))
            expected_cycle=[k for k in keys if not accepted or k.split('/',1)[0] not in cycle_held]
            need(len(expected_cycle)==(167 if accepted else 228),'cycle_closure')
            first_ticket=None;first_bundle=None;first_point=None;normalized=None
            for mode in MODES:
                log=RecoveryLog(t/(case+'-'+mode+'.jsonl'),domain,profile,first+b'\n',h(first))
                owner=Owner(inputs,ci,log,mode);shadow=None
                try:
                    owner.configure(contexts,old_rev)
                    port,ready=owner.start();raw,_=log.checked()
                    need(raw==expected_raw and log.tip==expected_tip,'independent_transcript_bytes')
                    # Independent point calculation from accepted bytes and
                    # observed R52 state, not R3 cycle_point/combined_report.
                    identity=h(seal([CYCLE,anchor['pin'],profile,expected_tip,
                        ready['state']['term'],ready['state']['checkpoint']]))
                    point={**durable,'host':'r21-r3-boot:'+identity,
                           'epoch':durable['epoch']+1,'previous':durable_id}
                    need(ready['cycle']['point']==h(seal(point)) and
                         ready['cycle']['durable_policy']==durable_id and
                         ready['cycle']['anchor']==anchor,'independent_point')
                    counts=dict(handovers=1 if mode=='direct' else 2,
                        group_updates=1 if mode=='sequential' else 0,
                        witness_updates=3 if mode in ('sequential','batch') else 0,
                        projection_syncs=1)
                    need(ready['counts']==counts,'nontrivial_boot_counts')
                    shadow=CommonWorker(inputs,raw,log.tip,mode)
                    oldready=confirm(shadow,domain,profile,raw,log.tip,mode)
                    need(oldready=={k:v for k,v in ready.items() if k!='cycle'},'actual_legacy_shadow')
                    # Reversed old-domain request with non-genesis policy.
                    order=list(reversed(oldkeys))
                    prev=shadow.read._channel.request('immediate',[order])
                    new=port.call(GRAVE,'immediate',order)
                    need({**new,'bundle':new['bundle']['inner']}==prev,'legacy_immediate_exact')
                    want=[k for k in order if k in expected_old]
                    need([k for k,_ in new['reads']]==want and
                         all(bytes.fromhex(v)==old_ref[k] for k,v in new['reads']),'independent_old_bytes')
                    need([k for k,_,_ in new['validation_refused']]==[k for k in order if k not in expected_old],'independent_old_refusals')
                    old_decisions+=len(order);old_reads+=len(want)
                    # Actual scalar and batch paths on reverse-ordered cycle
                    # roots, independently compared to fully decoded bytes.
                    observed={}
                    for i in range(0,len(keys),3):
                        chunk=list(reversed(keys))[i:i+3]
                        wanted=[k for k in chunk if k in expected_cycle]
                        blocked=[k for k in chunk if k not in expected_cycle]
                        z=port.call(CYCLE,'immediate',chunk)
                        need([k for k,_ in z['reads']]==wanted and not z['read_refused'] and
                             [k for k,_,_ in z['validation_refused']]==blocked and
                             all(m=='HOLD:revoked_dependency' for _,_,m in z['validation_refused']),'cycle_partition')
                        batch=port.call(CYCLE,'batch_read',z['bundle'])
                        need(batch['reads']==z['reads'] and batch['refused']==[],'batch_exact')
                        for k,v in z['reads']:
                            ticket=port.call(CYCLE,'scalar_validate',k)
                            need(ticket['domain']==CYCLE and ticket['key']==k and
                                 ticket['inner']['point']==h(seal(point)) and
                                 ticket['inner']['content']==h(ref[k]) and
                                 ticket['inner']['execution_permission'] is False,'scalar_binding')
                            need(bytes.fromhex(v)==ref[k] and
                                 bytes.fromhex(port.call(CYCLE,'scalar_read',k,ticket))==ref[k],'scalar_batch_eager_exact')
                            observed[k]=h(ref[k])
                        cycle_decisions+=len(chunk);cycle_reads+=len(wanted);cycle_denied+=len(blocked)
                    need(set(observed)==set(expected_cycle),'all_eligible')
                    image=h(seal([[k,observed[k]] for k in sorted(observed)]))
                    baseline=next(v for v in saved['reports'] if v['case']==case and v['mode']==mode)
                    need(image==baseline['cycle']['image'],'R3_cycle_image_preserved')
                    safe='source-matched/debt.json'
                    alias='next-matched-hold/source/debt.json'
                    need(h(ref[safe])==h(ref[alias]),'alias_reference')
                    ticket=port.call(CYCLE,'scalar_validate',safe)
                    mixed=port.call(CYCLE,'immediate',[safe,'source-matched/no-such-root',alias])
                    need([k for k,_ in mixed['reads']]==[safe,alias] and
                        mixed['validation_refused']==[['source-matched/no-such-root','Missing','NO_DATA:root']],
                        'mixed_unknown_root')
                    forged=dict(domain=CYCLE,key=alias,inner=ticket['inner'])
                    deny(case+':'+mode+':alias_ticket',lambda:port.call(CYCLE,'scalar_read',alias,forged),'stale_or_wrong_read_evidence')
                    deny(case+':'+mode+':oversize_batch',lambda:port.call(CYCLE,'batch_validate',list(keys[:17])),'cycle_batch_keys')
                    if first_ticket is None:
                        first_ticket=ticket;first_bundle=port.call(CYCLE,'batch_validate',[safe])['bundle'];first_point=h(seal(point))
                    else:
                        need(first_point==h(seal(point)),'same_semantic_point_across_modes')
                        deny(case+':'+mode+':foreign_scalar',lambda:port.call(CYCLE,'scalar_read',safe,first_ticket),'stale_or_wrong_read_evidence')
                        rejected=port.call(CYCLE,'batch_read',first_bundle)
                        need(rejected['reads']==[] and len(rejected['refused'])==1 and
                            rejected['refused'][0][0]==safe and 'stale_or_wrong_read_evidence' in rejected['refused'][0][2],
                            'foreign_bundle_ticket_refused')
                    current=dict(old_keys=want,cycle_image=image,point=h(seal(point)),
                                 legacy_term=ready['state']['term'])
                    if normalized is None:normalized=current
                    else:need(current==normalized,'configured_modes_equivalent')
                    need(shadow.stop()==oldready and not live_group(shadow.pgid),'shadow_stop')
                    need(owner.stop()==ready,'combined_stop')
                    rows.append(dict(case=case,mode=mode,legacy_reads=len(want),cycle_reads=len(observed),
                        cycle_refusals=228-len(observed),point=current['point'],legacy_term=current['legacy_term'],
                        counts=counts,cycle_image=image,foreign_ticket_checked=mode!=MODES[0]))
                finally:
                    dispose(shadow);dispose(owner.worker)
            need(len(list(store.iterdir()))==2 and all(h(p.read_bytes())==p.stem for p in store.iterdir()),'immutable_anchors')
    need(len(rows)==8 and (cycle_decisions,cycle_reads,cycle_denied)==(1824,1580,244)
         and (old_decisions,old_reads)==(200,120) and len(refusals)==22,'independent_coverage')
    write(out/'configured-reservations.jsonl',expected_raw)
    write(out/'result.json',seal(dict(status='SCOPED_REASSEMBLY_V9_R21_R3_INDEPENDENT_PASS',
        configured_combined_boots=8,configured_legacy_shadows=8,cycle_root_decisions=cycle_decisions,
        cycle_exact_scalar_batch_reads=cycle_reads,cycle_revoked_refusals=cycle_denied,
        legacy_root_decisions=old_decisions,legacy_exact_reads=old_reads,legacy_refusals=old_decisions-old_reads,
        independent_point_comparisons=8,foreign_same_point_scalar_refusals=6,foreign_bundle_refusals=6,
        refusals=refusals,rows=rows,configured_transcript_sha256=h(expected_raw),
        R52_boot_connected=True,cycle_anchor_fixed_per_owner=True,unified_durable_policy=False,
        global_revocation_certified=False,live_cycle_policy_update=False,formal_descent=False,
        full_integration=False,production_authority=False,execution_permission=False,source_retirement=False))+b'\n')
    print('SCOPED_REASSEMBLY_V9_R21_R3_INDEPENDENT_PASS',flush=True)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
