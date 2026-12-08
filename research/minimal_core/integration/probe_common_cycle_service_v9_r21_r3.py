"""R21 R3 actual combined R52 worker, independent legacy shadow and cycle bytes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from pathlib import Path
from dataclasses import asdict
from hashlib import sha256
import json,os,signal,sys,tempfile,time

def run(repo,out):
    sys.path.append(str(repo));c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r52'))
    import common_service as common
    from common_service import AuthenticatedArchive,domain_for,GraveArchive,TIP,certified_inputs,CommonWorker,confirm,MODES
    from recovery_service import RecoveryLog,live_group
    from bound_archive import need,seal,sha
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CYCLE,GRAVE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import Anchor
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r3 import CycleInputs,Owner
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    r=json.loads((e/'receipt.json').read_bytes())
    archive=(e/'normal/archive.json').read_bytes();inventory=(e/'normal/root-inventory.json').read_bytes()
    need(sha(archive)==ARCHIVE and sha(inventory)==INVENTORY,'cycle_pins')
    inv=json.loads(inventory)
    image=distill_history.restore(archive,ARCHIVE,r['original_image_sha256'])
    reference={k:memory_image.unpack(image,k,v['sha256']) for k,v in inv['roots'].items()}
    need(len(reference)==228,'cycle_domain')
    old=c/'memoryos/data';inputs=(repo,old/'r21',old/'r23',old/'r42/normal-archive')
    auth=AuthenticatedArchive(*inputs[:3]);a=auth.archive;domain=domain_for(a)
    grave=GraveArchive.load(inputs[3]);profile=grave.verify(repo,TIP)[0]['sha256']
    data,last=certified_inputs(repo,old/'r51/normal-replay',domain,profile)
    first=data['continuation.jsonl'].splitlines()[0]
    source=c/'evidence/integration/reassembly-v9-r21-cycle-checkpoint-r2-independent'
    prior=json.loads((source/'receipt.json').read_bytes())
    need(prior['status']=='SCOPED_REASSEMBLY_V9_R21_R2_INDEPENDENT_PASS','R2_scope')
    oldkeys=tuple(sorted(a.inventory()));keys=tuple(sorted(reference))
    need(len(oldkeys)==25 and not set(oldkeys)&set(keys),'distinct_domains')
    held_cases={'source-divergent'}
    for x in list(inv['case_parents']):
        if 'source-divergent' in inv['case_parents'][x]:held_cases.add(x)
    refusals=[];reports=[];recoveries=[];cycle_decisions=cycle_reads=cycle_held=0
    legacy_comparisons=0
    def deny(name,fn,reason):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    def dispose(w):
        if w is None:return
        if w.process.is_alive():
            if w.confirmed and w.pgid==w.process.pid and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
            else:w.process.kill()
        w.process.join(15);w.disconnect()
    def legacy_compare(port,ready,raw,tip,mode):
        nonlocal legacy_comparisons
        w=CommonWorker(inputs,raw,tip,mode)
        try:
            baseline=confirm(w,domain,profile,raw,tip,mode)
            need(baseline=={k:v for k,v in ready.items() if k!='cycle'},'R52_ready_exact')
            k=oldkeys[0]
            b=w.read._channel.request('immediate',[list(oldkeys)])
            v=port.call(GRAVE,'immediate',list(oldkeys))
            need(v['bundle']['domain']==GRAVE and {**v,'bundle':v['bundle']['inner']}==b,'legacy_immediate_exact')
            bv=w.read._channel.request('batch_validate',[list(oldkeys)])
            cv=port.call(GRAVE,'batch_validate',list(oldkeys))
            need({**cv,'bundle':cv['bundle']['inner']}==bv,'legacy_batch_validate_exact')
            need(port.call(GRAVE,'batch_read',cv['bundle'])==w.read._channel.request('batch_read',[bv['bundle']]),'legacy_batch_read_exact')
            if b['reads']:
                k=b['reads'][0][0]
                se=w.read._channel.request('scalar_validate',[k]);ce=port.call(GRAVE,'scalar_validate',k)
                need(ce==dict(domain=GRAVE,key=k,inner=se),'legacy_scalar_evidence')
                need(port.call(GRAVE,'scalar_read',k,ce)==w.read._channel.request('scalar_read',[k,se]),'legacy_scalar_bytes')
            need(w.stop()==baseline and not live_group(w.pgid),'legacy_shadow_stop')
            legacy_comparisons+=1
            return dict(reads=len(b['reads']),held=len(b['validation_refused']),keys=[k for k,_ in b['reads']])
        finally:dispose(w)
    def scan_cycle(port,accepted):
        nonlocal cycle_decisions,cycle_reads,cycle_held
        allowed=[];denied=[]
        # Every root traverses the actual bounded batch and immediate service.
        # Small chunks preserve the existing R44 byte bound.
        for i in range(0,len(keys),4):
            chunk=list(keys[i:i+4]);expected=[k for k in chunk if not accepted or k.split('/',1)[0] not in held_cases]
            blocked=[k for k in chunk if k not in expected]
            b=port.call(CYCLE,'batch_validate',chunk)
            need([k for k,_ in b['bundle']['inner']['entries']]==expected and
                [k for k,_,_ in b['refused']]==blocked and
                all(msg=='HOLD:revoked_dependency' for _,_,msg in b['refused']),'cycle_validation_partition')
            v=port.call(CYCLE,'batch_read',b['bundle'])
            z=port.call(CYCLE,'immediate',chunk)
            need(v['refused']==[] and z['read_refused']==[] and z['validation_refused']==b['refused']
                and z['bundle']==b['bundle'] and z['reads']==v['reads'],'cycle_immediate_batch_exact')
            need([k for k,_ in v['reads']]==expected and
                 all(bytes.fromhex(raw)==reference[k] for k,raw in v['reads']),'cycle_exact_bytes')
            allowed.extend(expected);denied.extend(blocked)
        cycle_decisions+=len(keys);cycle_reads+=len(allowed);cycle_held+=len(denied)
        return dict(reads=len(allowed),held=len(denied),image=sha(seal([[k,sha(reference[k])] for k in allowed])))
    def fixed_cycle(case,store):
        d=source/'r21-r2-independent-normal'/case
        row=next(x for x in prior['cases'] if x['case']==case)
        store.mkdir()
        for n,pin in [('genesis.json',row['genesis_sha256']),('candidate.json',row['candidate_sha256'])]:
            raw=(d/n).read_bytes();need(sha(raw)==pin,'actual_checkpoint_bytes')
            with (store/(pin+'.json')).open('xb') as f:f.write(raw)
        raw=(d/'reservations.jsonl').read_bytes()
        need(sha(raw)==row['transcript_sha256'],'actual_reservations')
        anchor=json.loads((d/'external-anchor.json').read_bytes());need(anchor==row['selected'],'actual_anchor')
        genesis=json.loads((store/(row['genesis_sha256']+'.json')).read_bytes())
        gscope=genesis['scope']
        gen=Anchor(row['genesis_sha256'],0,None,gscope['reservation'],genesis['transcript_sha256'])
        return CycleInputs(archive,inventory,store,Anchor(**anchor),gen,raw,sha(raw.splitlines()[-1]),gscope['reservation_profile'])
    safe='source-matched/debt.json'
    with tempfile.TemporaryDirectory(prefix='r21-r3-') as tmp:
        t=Path(tmp)
        for case in ('before_accept','after_accept'):
            accepted=case=='after_accept';ci=fixed_cycle(case,t/(case+'-objects'))
            normalized=None
            for mode in MODES:
                log=RecoveryLog(t/(case+'-'+mode+'.jsonl'),domain,profile,first+b'\n',sha(first))
                owner=Owner(inputs,ci,log,mode)
                try:
                    port,ready=owner.start()
                    raw,_=log.checked()
                    old_result=legacy_compare(port,ready,raw,log.tip,mode)
                    cyc=scan_cycle(port,accepted)
                    need(cyc['reads']==(167 if accepted else 228) and old_result['reads']==25,'initial_partition')
                    ident={k:v for k,v in ready.items() if k!='counts'}
                    compare=(ident,old_result,cyc)
                    if normalized is None:normalized=compare
                    else:need(normalized==compare,'four_mode_exact')
                    reports.append(dict(case=case,mode=mode,legacy=old_result,cycle=cyc,
                                        term=ready['state']['term'],point=ready['cycle']['point'],counts=ready['counts']))
                    st=port.call(CYCLE,'scalar_validate',safe)
                    need(bytes.fromhex(port.call(CYCLE,'scalar_read',safe,st))==reference[safe],'cycle_scalar_exact')
                    if mode=='direct':
                        oldticket=port.call(GRAVE,'scalar_validate',oldkeys[0])
                        oldbundle=port.call(GRAVE,'batch_validate',list(oldkeys))['bundle']
                        newbundle=port.call(CYCLE,'batch_validate',[safe])['bundle']
                        deny(case+':cross_scalar',lambda:port.call(CYCLE,'scalar_read',safe,oldticket),'domain_evidence_mismatch')
                        deny(case+':cross_bundle',lambda:port.call(GRAVE,'batch_read',newbundle),'domain_bundle_mismatch')
                        deny(case+':unknown_domain',lambda:port.call('uninstalled','scalar_validate',safe),'domain_provider')
                        deny(case+':duplicate_cycle_keys',lambda:port.call(CYCLE,'batch_validate',[safe,safe]),'cycle_batch_keys')
                        deny(case+':no_live_configure',lambda:owner.worker.admin.request('configure',[]),'stopped_policy_only')
                        deny(case+':overlapping_start',owner.start,'worker_still_selected')
                        w=owner.worker;need(w.confirmed and w.pgid==w.process.pid and w.pgid!=os.getpgrp(),'owned_fixture')
                        os.killpg(w.pgid,signal.SIGKILL);w.process.join(15)
                        for _ in range(200):
                            if not live_group(w.pgid):break
                            time.sleep(.05)
                        need(w.process.exitcode==-signal.SIGKILL and not live_group(w.pgid),'actual_group_death')
                        death=owner.recover_dead()
                        deny(case+':dead_port',lambda:port.call(CYCLE,'scalar_validate',safe),'worker_unavailable')
                        ctx=dict(ready['state']['contexts']);ctx['r18-initial']='memorial'
                        owner.configure(ctx,['r22-independent-g3:0'])
                        p2,r2=owner.start();raw2,_=log.checked()
                        deny(case+':stale_cycle_scalar',lambda:p2.call(CYCLE,'scalar_read',safe,st),'stale_or_wrong_read_evidence')
                        deny(case+':stale_cycle_bundle',lambda:p2.call(CYCLE,'batch_read',newbundle),'stale_cycle_bundle')
                        deny(case+':stale_legacy_bundle',lambda:p2.call(GRAVE,'batch_read',oldbundle),'stale_coordinator_evidence')
                        old2=legacy_compare(p2,r2,raw2,log.tip,mode);cyc2=scan_cycle(p2,accepted)
                        need(cyc2==cyc and r2['cycle']['anchor']==ready['cycle']['anchor'] and
                            r2['cycle']['point']!=ready['cycle']['point'] and r2['state']['term']!=ready['state']['term'],'both_domains_fresh')
                        need(owner.stop()==r2,'recovered_stop')
                        recoveries.append(dict(case=case,death=death,legacy=old2,cycle=cyc2,
                            term=r2['state']['term'],point=r2['cycle']['point'],transcript_sha256=sha(raw2)))
                    else:need(owner.stop()==ready,'normal_stop')
                finally:dispose(owner.worker)
            need(len(list(ci.store.iterdir()))==2 and all(sha(p.read_bytes())==p.stem for p in ci.store.iterdir()),'immutable_cycle_objects')
    need(len(reports)==8 and len(recoveries)==2 and legacy_comparisons==10 and
        (cycle_decisions,cycle_reads,cycle_held)==(2280,1975,305) and len(refusals)==20,'coverage')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R3_COMMON_SERVICE_PASS',modes=list(MODES),
        combined_initial_boots=8,actual_recovery_boots=2,actual_group_deaths=2,legacy_shadow_comparisons=legacy_comparisons,
        cycle_root_decisions=cycle_decisions,cycle_exact_reads=cycle_reads,cycle_revoked_refusals=cycle_held,
        reports=reports,recoveries=recoveries,refusals=refusals,
        R52_boot_connected=True,R52_legacy_codec_reused=True,R46_recovery_reused=True,
        cycle_anchor_fixed_per_owner=True,single_live_reservation_owner=True,
        global_revocation_certified=False,unified_durable_policy=False,live_cycle_policy_update=False,
        external_supervisor_loss_recovered=False,formal_descent=False,full_integration=False,
        production_authority=False,execution_permission=False,source_retirement=False)
    with out.open('xb') as f:f.write(seal(result)+b'\n')
    print(result['status'],flush=True)
if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
