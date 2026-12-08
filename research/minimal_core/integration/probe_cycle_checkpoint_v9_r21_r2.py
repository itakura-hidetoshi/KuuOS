"""R21 R2 actual read-host death before/after external checkpoint acceptance.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
from dataclasses import replace,asdict
from pathlib import Path
from hashlib import sha256
import json, os, signal, sys, tempfile

def run(repo,out):
    sys.path.append(str(repo))
    c=repo/'research/minimal_core'
    sys.path.insert(0,str(c/'r46'))
    from recovery_service import RecoveryLog,live_group,verify_log
    from restart_service import root
    from terminal_read import AuthenticatedArchive
    from monotone_read import domain_for
    from bound_archive import Held,Missing,need,seal,sha
    from runtime.kuuos_minimal_core_reassembly_v9_r21 import CyclePoint,CYCLE,ARCHIVE,INVENTORY
    from runtime.kuuos_minimal_core_reassembly_v9_r21_r2 import (
        Owner,restore_anchor,POLICY_HOST,REVOKE)
    from research.minimal_core.memoryos import distill_history
    from research.minimal_core.r23 import memory_image
    e=c/'evidence/integration/reassembly-v9-r19-whole-cycle-organization-independent-r2'
    r=json.loads((e/'receipt.json').read_bytes())
    archive=(e/'normal/archive.json').read_bytes();invraw=(e/'normal/root-inventory.json').read_bytes()
    need(sha(archive)==ARCHIVE and sha(invraw)==INVENTORY,'fixed_cycle_archive')
    inv=json.loads(invraw);active=tuple(sorted(inv['case_parents']))
    plan=r['stages'][-1]['choice']
    initial=CyclePoint(POLICY_HOST,0,'genesis',active,(),sha(seal(plan)))
    img=distill_history.restore(archive,ARCHIVE,r['original_image_sha256'])
    exact={k:memory_image.unpack(img,k,v['sha256']) for k,v in inv['roots'].items()}
    need(len(exact)==228,'eager_reference')
    old=c/'memoryos/data'
    auth=AuthenticatedArchive(repo,old/'r21',old/'r23')
    domain=domain_for(auth.archive)
    profile=sha(seal([CYCLE,ARCHIVE,INVENTORY,'r21-r2-boot-reservations',initial.identity()]))
    safe='source-matched/debt.json'
    target='source-divergent/debt.json'
    results=[];refusals=[];total_reads=total_held=0
    def deny(name,fn,reason):
        try:fn()
        except ValueError as ex:
            need(reason in str(ex),'wrong_refusal:'+name+':'+str(ex));refusals.append(name)
        else:raise ValueError('accepted:'+name)
    def expected_revocation(seed):
        seen=set(seed);front=list(seed)
        for x in front:
            for child,ps in inv['case_parents'].items():
                if x in ps and child not in seen:seen.add(child);front.append(child)
        return seen
    def inspect(port,revoked):
        nonlocal total_reads,total_held
        held_cases=expected_revocation(revoked);reads=held=0
        for key,want in sorted(exact.items()):
            if key.split('/',1)[0] in held_cases:
                try:port.validate(key)
                except Held as ex:need(str(ex)=='HOLD:revoked_dependency','revocation_contract');held+=1
                else:raise ValueError('revoked_root:'+key)
            else:
                ticket=port.validate(key)
                need(port.read(key,ticket)==want,'actual_root:'+key);reads+=1
        need(reads+held==228,'partition')
        total_reads+=reads;total_held+=held
        return dict(reads=reads,held=held)
    with tempfile.TemporaryDirectory(prefix='r21-r2-') as tmp:
        for accept in (False,True):
            name='after_accept' if accept else 'before_accept'
            t=Path(tmp)/name;t.mkdir();store=t/'objects';store.mkdir()
            first=root(domain,profile)
            log=RecoveryLog(t/'reservations.jsonl',domain,profile,first+b'\n',sha(first))
            owner=Owner(archive,invraw,store,log,initial,plan)
            try:
                p1,r1=owner.start()
                initial_reads=inspect(p1,())
                ticket=p1.validate(safe)
                need(p1.read(safe,ticket)==exact[safe],'original_ticket')
                deny(name+':overlapping_start',owner.start,'worker_still_selected')
                deny(name+':live_death',owner.recover_dead,'worker_death_unconfirmed')
                raw,_=log.checked()
                deny(name+':missing_anchor',lambda:restore_anchor(store,None,owner.genesis,domain,profile,raw,log.tip),'external_cycle_anchor')
                candidate=owner.prepare_candidate()
                need(owner.anchor==owner.genesis and len(list(store.iterdir()))==2,'candidate_not_accepted')
                deny(name+':frozen_port',lambda:p1.validate(safe),'cycle_candidate_pending')
                deny(name+':candidate_wrong_parent',lambda:restore_anchor(store,replace(candidate,parent='0'*64),owner.genesis,domain,profile,raw,log.tip),'anchor_lineage')
                deny(name+':candidate_wrong_transcript',lambda:restore_anchor(store,replace(candidate,transcript_sha256='0'*64),owner.genesis,domain,profile,raw,log.tip),'anchor_transcript')
                deny(name+':wrong_external_acceptance',lambda:owner.accept_candidate(replace(candidate,pin='0'*64)),'external_acceptance')
                if accept:owner.accept_candidate(candidate)
                anchor=owner.anchor
                # The known read-host is idle and frozen. Its actual
                # abnormal death is observed through the unchanged R46 path.
                w=owner.worker;need(w.confirmed and w.process.is_alive(),'host_alive')
                w.process.kill();w.process.join(15)
                need(w.process.exitcode==-signal.SIGKILL and not live_group(w.pgid),'actual_host_death')
                deny(name+':start_before_recovery',owner.start,'worker_still_selected')
                death=owner.recover_dead()
                need(death['group_nonrunning'] and death['exitcode']==-9 and owner.worker is None,'R46_death')
                deny(name+':dead_port',lambda:p1.validate(safe),'inactive_cycle_generation')
                # Existing R46 interrupted reservation recovery, no boot of
                # that reserved incarnation. No implicit repair/truncation.
                prior,_=log.checked()
                deny(name+':interrupted_reservation',lambda:log.append('boot',dict(incarnation=2),fixture_cut=7),'injected_append_interruption')
                deny(name+':pending_restart',owner.start,'pending_transcript_append')
                intent=log.pending;unused=log.recover();now,_=log.checked()
                need(unused==intent.tip and now==prior+intent.suffix,'exact_reservation_recovery')
                deny(name+':old_transcript',lambda:verify_log(prior,domain,profile,unused),'restart_tip_mismatch')
                p3,r3=owner.start()
                need(r3['incarnations']==3 and r3['state']['term']!=r1['state']['term']
                     and r3['anchor']==asdict(anchor) and owner.anchor==anchor,'fresh_boot_binding')
                deny(name+':old_ticket',lambda:p3.read(safe,ticket),'stale_or_wrong_read_evidence')
                revoke=(REVOKE,) if accept else ()
                need(r3['revoked']==list(revoke),'external_pin_selection')
                recovered=inspect(p3,revoke)
                need(recovered==dict(reads=167 if accept else 228,held=61 if accept else 0),'recovered_scope')
                need(owner.stop()==r3,'fresh_host_stopped')
                final,(lines,_,n)=log.checked()
                need(n==3 and len(lines)==4 and final.startswith(now),'reservation_history')
                need(len(list(store.iterdir()))==2,'no_checkpoint_retirement')
                results.append(dict(case=name,initial=initial_reads,recovered=recovered,
                    selected=asdict(anchor),genesis=asdict(owner.genesis),candidate=asdict(candidate),
                    death=death,unused_reservation=unused,recovered_reservation=r3['transcript_tip'],
                    recovered_term=r3['state']['term'],transcript_sha256=sha(final),
                    candidate_accepted=accept,old_ticket_restored=False))
            finally:owner.dispose_fixture()
    need(len(results)==2 and total_reads==851 and total_held==61 and len(refusals)==26,'fixture_counts')
    result=dict(status='SCOPED_REASSEMBLY_V9_R21_R2_CYCLE_CHECKPOINT_PASS',
        cases=results,refusals=refusals,root_decisions=total_reads+total_held,
        exact_reads=total_reads,revoked_refusals=total_held,actual_read_host_deaths=2,
        actual_fresh_host_boots=2,interrupted_reservations_recovered=2,
        R16_immutable_checkpoint_reused=True,R46_death_and_reservation_reused=True,
        R44_channel_reused=True,retained_supervisor=True,external_supervisor_loss_recovered=False,
        pending_ticket_restored=False,R52_boot_connected=False,full_integration=False,
        formal_descent=False,production_authority=False,execution_permission=False,source_retirement=False)
    with out.open('xb') as f:f.write(seal(result)+b'\n')
    print(result['status'],flush=True)

if __name__=='__main__':run(Path(sys.argv[1]),Path(sys.argv[2]))
