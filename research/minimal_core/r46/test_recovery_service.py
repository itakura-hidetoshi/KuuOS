"""R46 actual R45 terminal transcript, exact append and observed death."""
from pathlib import Path
from dataclasses import replace
import json,os,signal,sys,tempfile,time
from recovery_service import RecoveryLog,RecoveryOwner,live_group,verify_log,need,seal,sha,TIP
from restart_service import Held
from monotone_read import domain_for,validate_history
from terminal_read import AuthenticatedArchive,r22
from grave_transfer import GraveArchive
from test_scoped_selector import capture
from test_restart_service import run as prior_run

RECEIPT='research/minimal_core/evidence/r45/independent-ci-47624355287-job-146002338156.json'
PIN='b6d3f5dda650b17725743df539fcf936ec11dcd5'
RESULT='008a7922b43aa2ce0b5bb0976a809af146ef819121b0c0be311b0ed778618e3a'
TIP45='c76adb176196fccd73076c13c78c47e24e322a0033a8394143bd4cad1ccd4673'

def run(repo,r21,r23,r42,r45,out):
    receipt=json.loads(r22.fixed(repo/RECEIPT,PIN))
    need(receipt['status']=='R45_INDEPENDENT_MATCH_SCOPED_ONLY' and receipt['independent']['conclusion']=='success'
         and receipt['result']['result_sha256']==RESULT,'R45_receipt')
    raw=(r45/'transcript.jsonl').read_bytes();obs=(r45/'restart-observations.json').read_bytes()
    for n,b in [('transcript.jsonl',raw),('restart-observations.json',obs)]:
        need(sha(b)==receipt['independent']['artifact']['members']['normal-replay/'+n],'R45_member')
    oldobs=json.loads(obs)
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,_=archive.verify(repo,TIP)
    profile=profile['sha256'];keys=tuple(sorted(a.inventory()));graph=a.graph()
    _,policy,boots=verify_log(raw,domain,profile,TIP45)
    q=validate_history(domain,policy)
    checks=[];rejections=[];observations=[];cuts=[]
    def ok(n,v):
        need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));rejections.append(n)
    def oracle(state):
        allowed=[]
        for k in keys:
            label,suffix=k.split('/')
            todo=[a.binding(k).origin];seen=set();blocked=False
            while todo:
                n=todo.pop()
                if n in state['revoked']:blocked=True;break
                if n not in seen:seen.add(n);todo.extend(graph[n])
            if not blocked and (state['contexts'][label]=='all' or state['contexts'][label]==suffix):
                allowed.append(k)
        return tuple(allowed)
    with tempfile.TemporaryDirectory(prefix='r46-fixture-') as tmp:
        tmp=Path(tmp)
        prior=prior_run(repo,r21,r23,r42,tmp/'prior')
        ok('R45_exact_replay_and_archived_bytes',sha(seal(prior)+b'\n')==RESULT and
           (tmp/'prior'/'transcript.jsonl').read_bytes()==raw and
           (tmp/'prior'/'restart-observations.json').read_bytes()==obs)
        survivors=oracle(q)
        ok('actual_R45_terminal_policy',len(survivors)==3 and boots==5 and len(policy)==4 and len(raw.splitlines())==9)
        # Revoke the root of the remaining r18-independent branch.
        target='r18-independent:0'
        need(target in domain.nodes and target not in q['revoked'],'new_revocation_target')
        newrev=sorted([*q['revoked'],target]);data=dict(contexts=q['contexts'],revoked=newrev)
        # All possible byte cuts of the SAME authorized row in disposable
        # copies. Neither a suffix nor a rehashed local file is authority.
        base=RecoveryLog(tmp/'cut-template',domain,profile,raw,TIP45)
        intent=base.prepare('configure',data)
        for cut in range(len(intent.suffix)+1):
            trial=RecoveryLog(tmp/f'cut-{cut}',domain,profile,raw,TIP45)
            v=capture(lambda:trial.append('configure',data,fixture_cut=cut))
            need(v==('error','Held','HOLD:injected_append_interruption'),'cut_injection')
            need(trial.path.read_bytes()==raw+intent.suffix[:cut] and trial.tip==TIP45,'cut_exact_prefix')
            v=capture(trial.checked)
            need(v==('error','Held','HOLD:pending_transcript_append'),'cut_hold')
            need(trial.recover()==intent.tip and trial.recover()==intent.tip and
                 trial.path.read_bytes()==raw+intent.suffix and trial.pending is None,'cut_exact_recovery')
            cuts.append(cut)
        ok('all_authorized_byte_cuts_exactly_recovered',cuts==list(range(len(intent.suffix)+1)))
        # Different missing/corrupt local copies are not repairable by
        # guessing, even with an intended suffix retained.
        def damaged(name,change,reason):
            t=RecoveryLog(tmp/name,domain,profile,raw,TIP45)
            need(capture(lambda:t.append('configure',data,fixture_cut=1))[0]=='error','damage_fixture')
            change(t.path)
            deny(name,t.recover,reason)
            need(t.pending==intent and t.tip==TIP45,'damaged_pending_retained')
        damaged('forked_suffix',lambda p:p.write_bytes(raw+b'!'),'pending_suffix_mismatch')
        damaged('truncated_base',lambda p:p.write_bytes(raw[:-1]),'pending_base_mismatch')
        damaged('missing_base',lambda p:p.unlink(),'restart_log')
        t=RecoveryLog(tmp/'lost-intent',domain,profile,raw,TIP45)
        t.path.write_bytes(raw+intent.suffix)
        deny('unregistered_complete_suffix',t.checked,'restart_tip_mismatch')
        ok('unregistered_suffix_not_adopted',t.tip==TIP45 and t.pending is None)
        log=RecoveryLog(tmp/'active.jsonl',domain,profile,raw,TIP45)
        owner=RecoveryOwner((repo,r21,r23,r42),log)
        owner.last=dict(term_records=oldobs[-1]['term_records'],state=dict(term=oldobs[-1]['term']))
        def scan(read,ready):
            v=read.call('immediate',keys);allow=oracle(ready['state'])
            need(tuple(k for k,_ in v[2])==allow and len(v[1])==25-len(allow) and not v[3],'oracle_partition')
            need(all(b==a.restore(k) for k,b in v[2]) and all(not e.authority for _,e in v[0].entries),'bound_contents')
            observations.append(dict(incarnation=ready['incarnations'],allowed=len(allow),held=25-len(allow),
                state=ready['state'],term_records=ready['term_records'],policy_history=ready['policy_history'],
                transcript_tip=ready['transcript_tip']))
            return v[0]
        def wait_empty(pgid):
            for _ in range(200):
                if not live_group(pgid):return
                time.sleep(.05)
            raise RuntimeError('fixture_group_not_drained')
        def cleanup():
            w=owner.worker
            if w is not None:
                if w.confirmed and live_group(w.pgid):os.killpg(w.pgid,signal.SIGKILL)
                elif w.process.is_alive():w.process.kill()
                w.process.join(10);w.disconnect()
        try:
            read,s6=owner.start(fixture_survivor=True);b6=scan(read,s6)
            ok('actual_prior_term_prefix',s6['incarnations']==6 and observations[-1]['allowed']==3 and
                s6['term_records'][:len(oldobs[-1]['term_records'])]==oldobs[-1]['term_records'])
            deny('live_death_not_confirmed',owner.recover_dead,'worker_death_unconfirmed')
            w=owner.worker
            # Only the explicitly provisioned disposable worker is killed.
            w.process.kill();w.process.join(10)
            need(w.process.exitcode==-signal.SIGKILL,'actual_worker_sigkill')
            deny('surviving_group_blocks_recovery',owner.recover_dead,'worker_group_still_live')
            deny('selected_dead_worker_blocks_start',owner.start,'worker_still_selected')
            deny('dead_worker_not_clean_stop',owner.stop,'worker_unavailable')
            # The test owns this isolated group and explicitly terminates
            # its surviving fixture child. No general killpg API exported.
            need(bool(live_group(w.pgid)),'survivor_observed')
            os.killpg(w.pgid,signal.SIGKILL);wait_empty(w.pgid)
            death=owner.recover_dead()
            ok('confirmed_abrupt_death_only',death['exitcode']==-9 and death['incarnation']==6 and death['group_nonrunning'])
            deny('old_port_after_death',lambda:read.call('scalar_validate',survivors[0]),'worker_unavailable')
            # Retained prepared intent survives a partial append.
            cut=len(log.prepare('configure',data).suffix)//2
            deny('interrupted_real_configuration',lambda:log.append('configure',data,fixture_cut=cut),'injected_append_interruption')
            before=log.path.read_bytes();pending=log.pending
            deny('pending_append_blocks_boot',owner.start,'pending_transcript_append')
            ok('pending_append_exact_completion',log.recover()==pending.tip and
                log.path.read_bytes()==before+pending.suffix[cut:])
            read,s7=owner.start();b7=scan(read,s7)
            ok('revocations_survive_actual_worker_death',observations[-1]['allowed']==0 and
                set(s7['state']['revoked'])==set(newrev) and s7['policy_history'][:len(policy)]==[json.loads(x) for x in policy])
            deny('old_evidence_after_crash',lambda:read.call('batch_read',b6),'stale_coordinator_evidence')
            w=owner.worker
            # Second actual fault: the complete fixture group is killed.
            os.killpg(w.pgid,signal.SIGKILL);w.process.join(10);wait_empty(w.pgid)
            death=owner.recover_dead()
            ok('second_group_death_observed',death['exitcode']==-9 and death['incarnation']==7)
            # Boot reservation fully appended before interruption, no launch.
            reservation=log.prepare('boot',dict(incarnation=8))
            deny('full_boot_append_interrupted',lambda:log.append('boot',dict(incarnation=8),fixture_cut=len(reservation.suffix)),'injected_append_interruption')
            deny('unobserved_boot_not_reused',owner.start,'pending_transcript_append')
            need(log.recover()==reservation.tip,'boot_reservation_completion')
            read,s9=owner.start();scan(read,s9)
            deny('prior_zero_bundle_stale',lambda:read.call('batch_read',b7),'stale_coordinator_evidence')
            ok('reservation_distinct_from_observation',s9['incarnations']==9 and
                s9['term_records'][-2]['new']=='r45:'+reservation.tip and
                [v['incarnation'] for v in observations]==[6,7,9])
            ok('same_revocation_new_term_after_death',s9['state']['checkpoint']==s7['state']['checkpoint'] and
               s9['state']['term']!=s7['state']['term'] and observations[-1]['allowed']==0)
            need(owner.stop()==s9,'final_stop')
            deny('closed_final_port',lambda:read.call('immediate',keys),'worker_unavailable')
            final,(lines,history,n)=log.checked()
            ok('append_only_certified_prefix',final.startswith(raw) and len(lines)==14 and n==9 and len(history)==5 and
                archive.verify(repo,TIP)[0]['sha256']==profile)
            ok('exact_observed_term_prefixes',all(y['term_records'][:len(x['term_records'])]==x['term_records']
               for x,y in zip(observations,observations[1:])))
            # Restore neither pending intent nor trusted tip by inspecting disk.
            deny('final_tip_rejects_R45_prefix',lambda:verify_log(raw,domain,profile,log.tip),'restart_tip_mismatch')
            ok('old_tip_and_prefix_obstruction_retained',len(oracle(validate_history(domain,verify_log(raw,domain,profile,TIP45)[1])))==3
                and prior['external_tip_rollback_obstruction'] and prior['total_trust_reset_counterexample'])
            out.mkdir(parents=True,exist_ok=True)
            payloads={'transcript.jsonl':final,'crash-observations.json':seal(observations)+b'\n',
                      'death-observations.json':seal(owner.deaths)+b'\n',
                      'append-cuts.json':seal(dict(suffix_bytes=len(intent.suffix),cuts=cuts))+b'\n'}
            for name,b in payloads.items():(out/name).write_bytes(b)
            final_tip=log.tip
        finally:cleanup()
    return dict(status='R46_SCOPED_CRASH_RECOVERY_PASS',prior_r45_exact=True,roots=25,histories=7,
        journal_rows=92,causal_nodes=99,observed_worker_incarnations=[6,7,9],unobserved_boot_reservations=[8],
        actual_abnormal_deaths=2,append_cut_cases=len(cuts),suffix_bytes=len(intent.suffix),
        allowed=[v['allowed'] for v in observations],held=[v['held'] for v in observations],
        transcript_rows=14,policy_history_rows=5,transcript_tip=final_tip,
        output_member_sha256={n:sha(b) for n,b in payloads.items()},
        checks=checks,rejections=rejections,confirmed_group_death_required=True,
        retained_pending_intent_required=True,retained_external_tip_required=True,
        external_tip_rollback_obstruction=True,total_trust_reset_counterexample=True,
        automatic_restart=False,unconfirmed_death_recovery=False,host_crash_recovery=False,
        power_loss_durability=False,live_reconfiguration=False,production_authority=False,
        execution_permission=False,formal_python_refinement=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:7]))).decode())
