"""R37 finite controlled coordinator-transfer regressions on actual R23 roots."""
from pathlib import Path
from contextlib import closing
from dataclasses import replace
import json,shutil,sqlite3,sys,tempfile

from coordinator_transfer import CoordinatorFence, CoordinatorRead, state_image, Held, need, seal, sha
from monotone_read import Projection, domain_for, validate_history
from terminal_read import AuthenticatedArchive, provision_research_copy, NEW_LABELS
from test_witness_handover import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='3a54e9bccc9acaeb3c10eae98ddc7bc10f0e5a6d6115aaf29b477fbb9f1532af','prior_R36_exact')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=sorted(a.inventory());graph=a.graph();checks=[];rejections=[]
    def ok(name,value):
        need(value,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        try:fn()
        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex))
            rejections.append(name);return
        raise RuntimeError('missing_rejection:'+name)
    def config(c):
        with c.reader.pin() as rows:return sha(rows[-1]),validate_history(domain,rows)
    def affected(k,rev):
        todo=[a.binding(k).origin];seen=set()
        while todo:
            n=todo.pop()
            if n in rev:return True
            if n not in seen:seen.add(n);todo.extend(graph[n])
        return False
    def scan(b,rev):
        allowed=held=0
        for k in keys:
            expected=affected(k,set(rev))
            try:
                e=b.revalidate(k);raw=b.read(k,e)
                need(raw==a.restore(k) and not e.inner.inner.inner.authority,'read_content')
                blocked=False
            except Held as ex:
                need('revoked_dependency' in str(ex),'unexpected_hold');blocked=True
            need(expected==blocked,'causal_oracle')
            held+=blocked;allowed+=not blocked
        return allowed,held
    ok('R36_exact_replay',prior['rotations']==3 and prior['total_trust_reset_counterexample'])
    with tempfile.TemporaryDirectory(prefix='r37-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        original={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';target=label+':0'
        safe='r18-initial/memorial'
        with CoordinatorFence(domain) as f:
            c0=f.controller();b0=CoordinatorRead(auth,paths,p,c0)
            initial=b0.revalidate(key);initial_safe=b0.revalidate(safe)
            ok('initial_25_roots',scan(b0,[])==(25,0))
            term0,state0=c0.checkpoint();tip,q=config(c0)
            req=c0.prepare(q['contexts'],[target])
            deny('partial_update_interruption',lambda:c0.submit(req,fixture_interrupt_after=1),'injected_partial_update')
            deny('pending_no_transfer',lambda:c0.handover('coordinator-1',term0,state0),'pending_witness_update')
            deny('pending_no_read',lambda:b0.read(key,initial),'pending_witness_update')
            ok('exact_pending_recovery',c0.recover()==2 and c0.recover()==0)
            deny('projection_mismatch',lambda:b0.revalidate(safe),'projection_witness_mismatch')
            ok('projection_append',p.synchronize(c0.reader)==1)
            deny('old_epoch_evidence',lambda:b0.read(safe,initial_safe),'stale_checkpoint_evidence')
            deny('consumed_update_request',lambda:c0.submit(req),'stale_group_tip')
            deny('revoked_root',lambda:b0.revalidate(key),'revoked_dependency')
            ok('global_revocation',scan(b0,[target])==(17,8))
            tip1,q1=config(c0);term0,state1=c0.checkpoint()
            old_group=f._group;old_handles=dict(old_group.members);fresh=b0.revalidate(safe)
            next_contexts={**q1['contexts'],label:'memorial'}
            request0=c0.prepare(next_contexts,[target])
            deny('stale_transfer_state',lambda:c0.handover('coordinator-1',term0,state0),'stale_transfer_state')
            with c0.reader.pin():
                deny('pinned_transfer_refused',lambda:c0.handover('coordinator-1',term0,state1),'fence_busy')
                deny('pinned_submit_refused',lambda:c0.submit(request0),'fence_busy')
            deny('interrupted_transfer',lambda:c0.handover('coordinator-1',term0,state1,fixture_interrupt=True),'injected_transfer_interruption')
            ok('interrupted_transfer_old_term',c0.checkpoint()==(term0,state1) and
                f._group is old_group and all(old_group.members[k] is v for k,v in old_handles.items())
                and b0.read(safe,fresh)==a.restore(safe))
            c1=c0.handover('coordinator-1',term0,state1)
            term1,state1a=c1.checkpoint()
            ok('first_exact_state_transfer',term1!=term0 and state1a==state1 and
                f._group is not old_group and not old_group.members and
                all(f._group.members[k] is v for k,v in old_handles.items()))
            deny('retired_checkpoint',c0.checkpoint,'inactive_coordinator')
            deny('retired_prepare',lambda:c0.prepare(next_contexts,[target]),'inactive_coordinator')
            deny('retired_submit',lambda:c0.submit(request0),'inactive_coordinator')
            deny('retired_recover',c0.recover,'inactive_coordinator')
            deny('retired_rotate_member',lambda:c0.rotate_member('a','d',f._group.membership_tip),'inactive_coordinator')
            deny('retired_transfer',lambda:c0.handover('coordinator-2',term1,state1),'inactive_coordinator')
            deny('retired_read_evidence',lambda:b0.revalidate(safe),'inactive_coordinator')
            deny('retired_read',lambda:b0.read(safe,fresh),'inactive_coordinator')
            deny('retired_reader_projection',lambda:p.synchronize(c0.reader),'inactive_coordinator')
            deny('old_request_new_port',lambda:c1.submit(request0),'stale_coordinator_request')
            deny('old_term_new_transfer',lambda:c1.handover('coordinator-2',term0,state1),'stale_coordinator_tip')
            deny('retired_identity_reentry',lambda:c1.handover('coordinator-0',term1,state1),'coordinator_identity')
            deny('same_identity_transfer',lambda:c1.handover('coordinator-1',term1,state1),'coordinator_identity')
            b1=CoordinatorRead(auth,paths,p,c1)
            deny('old_term_evidence_new_port',lambda:b1.read(safe,fresh),'stale_coordinator_evidence')
            e1=b1.revalidate(safe)
            ok('fresh_term_evidence_same_inner',e1.inner==fresh.inner and e1.term!=fresh.term and b1.read(safe,e1)==a.restore(safe))
            ok('revocation_survives_first_transfer',scan(b1,[target])==(17,8))
            # Member and coordinator generations are separate dimensions.
            r1=c1.prepare(next_contexts,[target]);roster=f._group.membership_tip
            roster1=c1.rotate_member('a','d',roster)
            deny('stale_roster_request',lambda:c1.submit(r1),'stale_membership_request')
            deny('stale_roster_evidence',lambda:b1.read(safe,e1),'stale_membership_evidence')
            deny('stale_state_after_member_rotation',lambda:c1.handover('coordinator-2',term1,state1),'stale_transfer_state')
            term1,s2=c1.checkpoint();members1=dict(f._group.members)
            c2=c1.handover('coordinator-2',term1,s2)
            ok('second_exact_transfer',c2.checkpoint()[1]==s2 and
               all(f._group.members[k] is v for k,v in members1.items()))
            b2=CoordinatorRead(auth,paths,p,c2)
            ok('second_transfer_reads',scan(b2,[target])==(17,8))
            roster2=c2.rotate_member('b','e',roster1)
            term2,s3=c2.checkpoint();c3=c2.handover('coordinator-3',term2,s3)
            ok('third_exact_transfer',c3.checkpoint()[1]==s3)
            roster3=c3.rotate_member('c','f',roster2)
            b3=CoordinatorRead(auth,paths,p,c3)
            ok('all_original_coordinators_and_members_replaced',
                f.retired=={'coordinator-0','coordinator-1','coordinator-2'} and
                f._group.retired=={'a','b','c'} and set(f._group.members)=={'d','e','f'})
            ok('all_roots_after_full_turnover',scan(b3,[target])==(17,8))
            # Both histories retain causal links and exact transfer images.
            records=[json.loads(x) for x in f.records];images=[json.loads(x) for x in f.images]
            ok('complete_transfer_chain',len(records)==len(images)==4 and
                all(r['state']==sha(f.images[i]) and r['generation']==i for i,r in enumerate(records)) and
                all(records[i]['parent']==sha(f.records[i-1]) and
                    records[i]['old']==records[i-1]['new'] and
                    set(records[i-1]['retired'])|{records[i]['old']}==set(records[i]['retired'])
                    for i in range(1,4)))
            ok('transfer_configuration_and_roster_preserved',
                all(images[i]['history']==images[1]['history'] for i in range(1,4)) and
                [len(x['membership']) for x in images]==[1,1,2,3])
            # Current coordinator can perform new updates; no old replay.
            before=b3.revalidate(safe)
            q3=config(c3)[1];r3=c3.prepare(q3['contexts'],sorted([target,'r18-initial:0']))
            ok('successor_can_advance',c3.submit(r3)==3 and p.synchronize(c3.reader)==1)
            deny('post_transfer_consumed_request',lambda:c3.submit(r3),'stale_group_tip')
            deny('post_transfer_stale_evidence',lambda:b3.read(safe,before),'stale_checkpoint_evidence')
            deny('post_transfer_new_revocation',lambda:b3.revalidate(safe),'revoked_dependency')
            final_tip,final=config(c3);allowed,held=scan(b3,final['revoked'])
            ok('final_causal_closure',(allowed,held)==(3,22))
            final_term=c3.checkpoint()[0]
            final_roster=roster3
        deny('closed_fence',c3.checkpoint,'inactive_coordinator')
        # No external retained anchor remains in this counterexample. The
        # complete fixture reset recreates genesis and can accept old evidence.
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with CoordinatorFence(domain) as replacement:
            breset=CoordinatorRead(auth,paths,Projection(reset,domain),replacement.controller())
            obstruction=breset.read(key,initial)==a.restore(key)
            ok('total_trust_reset_obstruction',obstruction)
        ok('terminal_bytes_unchanged',original=={k:sha(v.read_bytes()) for k,v in paths.items()})
    return dict(status='R37_SCOPED_COORDINATOR_TRANSFER_PASS',prior_r36_exact=True,
        histories=7,journal_rows=92,roots=25,causal_nodes=99,
        coordinator_transfers=3,witness_rotations=3,transfer_records=4,
        initial_global_allowed=17,initial_global_held=8,final_allowed=allowed,final_held=held,
        final_configuration_tip=final_tip,final_membership_tip=final_roster,final_coordinator_tip=final_term,
        checks=checks,rejections=rejections,total_trust_reset_counterexample=obstruction,
        retained_fence_required=True,exclusive_raw_endpoints_assumed=True,
        distributed_fencing=False,durable_fence_authority=False,physical_host_independence='NO_DATA',
        production_authority=False,actual_revocation=False,atomic_external_delivery=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
