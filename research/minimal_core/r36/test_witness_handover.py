"""R36 finite unanimous witness and joint handover regressions."""
from pathlib import Path
from contextlib import closing
import shutil,sqlite3,sys,tempfile

from witness_handover import WitnessGroup, GroupRead, Held, need, seal, sha, validate_history
from monotone_read import Projection, domain_for
from terminal_read import AuthenticatedArchive, provision_research_copy, NEW_LABELS
from test_monotone_read import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='9d1365dcec2bbeec77199a247f859c87a7276240b8478f6388ef7ef4334533fa','prior_R35_exact')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=sorted(a.inventory());graph=a.graph();checks=[];rejections=[]
    def ok(name,condition):
        need(condition,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        try:fn()
        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
            need(reason in str(ex),'wrong_rejection:'+name+':'+str(ex))
            rejections.append(name);return
        raise RuntimeError('missing_rejection:'+name)
    def config(g):
        with g.pin() as rows:return sha(rows[-1]),validate_history(domain,rows)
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
                need(raw==a.restore(k) and not e.inner.inner.authority,'root_content')
                blocked=False
            except Held as ex:
                need('revoked_dependency' in str(ex),'unexpected_read_hold');blocked=True
            need(expected==blocked,'causal_oracle')
            held+=blocked;allowed+=not blocked
        return allowed,held
    ok('R35_exact_replay',prior['witness_generations']==103 and prior['total_trust_loss_counterexample'])
    with tempfile.TemporaryDirectory(prefix='r36-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        original={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';target=label+':0'
        safe='r18-initial/memorial'
        with WitnessGroup(domain) as g:
            b=GroupRead(auth,paths,p,g)
            ok('three_distinct_processes',len({w.process.pid for w in g.members.values()})==3)
            ok('all_25_initial_reads',scan(b,[])==(25,0))
            old=b.revalidate(key);old_safe=b.revalidate(safe)
            old_roster=g.membership_tip;tip,q=config(g)
            # A single member commits; no reading or membership transition
            # until the exact retained update has reached all members.
            deny('partial_update_interruption',lambda:g.advance(tip,q['contexts'],[target],fixture_interrupt_after=1),'injected_partial_update')
            deny('partial_update_no_read',lambda:b.read(key,old),'pending_witness_update')
            deny('partial_update_no_rotation',lambda:g.rotate('a','d',old_roster),'pending_witness_update')
            deny('partial_update_no_new_update',lambda:g.advance(tip,q['contexts'],[target]),'pending_witness_update')
            ok('exact_pending_recovery',g.recover()==2 and g.recover()==0)
            deny('unreconciled_projection',lambda:b.revalidate(safe),'projection_witness_mismatch')
            ok('projection_suffix_recovery',p.synchronize(g.reader)==1)
            deny('old_epoch_evidence',lambda:b.read(safe,old_safe),'stale_checkpoint_evidence')
            deny('revoked_root_no_revalidation',lambda:b.revalidate(key),'revoked_dependency')
            allowed,held=scan(b,[target])
            ok('global_revocation_before_rotation',(allowed,held)==(17,8))
            tip1,q1=config(g);fresh=b.revalidate(safe)
            deny('stale_update_tip',lambda:g.advance(tip,q1['contexts'],[target]),'stale_group_tip')
            deny('revocation_relaxation',lambda:g.advance(tip1,q1['contexts'],[]),'revocation_relaxation')
            # A held read pin must prevent all current witness writes.
            with g.pin() as pinned:
                c={**q1['contexts'],label:'memorial'}
                refused=0
                for w in g.members.values():
                    try:w.writer.advance(sha(pinned[-1]),c,[target])
                    except Held as ex:
                        need('read_pin_active' in str(ex),'pin_exclusion_reason');refused+=1
                ok('all_three_writers_excluded',refused==3)
            # An interrupted handover has not changed old membership.
            deny('handover_interruption',lambda:g.rotate('a','d',old_roster,fixture_interrupt_before_commit=True),'injected_handover_interruption')
            ok('old_membership_retained',g.membership_tip==old_roster and set(g.members)=={'a','b','c'} and b.read(safe,fresh)==a.restore(safe))
            old_a=g.members['a']
            roster1=g.rotate('a','d',old_roster)
            ok('joint_handover_one',roster1!=old_roster and set(g.members)=={'b','c','d'} and config(g)==(tip1,q1))
            ok('retired_process_stopped',not old_a.process.is_alive())
            deny('retired_reader_closed',lambda:old_a.reader._rpc.call('pin'),'external_witness')
            deny('old_roster_read_evidence',lambda:b.read(safe,fresh),'stale_membership_evidence')
            deny('stale_rotation_receipt',lambda:g.rotate('b','e',old_roster),'stale_membership')
            deny('retired_identity_reentry',lambda:g.rotate('b','a',roster1),'membership_identity')
            deny('duplicate_member',lambda:g.rotate('b','d',roster1),'membership_identity')
            e1=b.revalidate(safe)
            ok('fresh_evidence_same_configuration',e1.inner==fresh.inner and e1.membership!=fresh.membership and b.read(safe,e1)==a.restore(safe))
            ok('revocation_survives_first_handover',scan(b,[target])==(allowed,held))
            roster2=g.rotate('b','e',roster1)
            ok('joint_handover_two',set(g.members)=={'c','d','e'} and config(g)==(tip1,q1))
            deny('intermediate_roster_evidence',lambda:b.read(safe,e1),'stale_membership_evidence')
            # Third rotation replaces the last original witness. Each joint
            # handover retains two members and exact full configuration.
            roster3=g.rotate('c','f',roster2)
            ok('joint_handover_three',set(g.members)=={'d','e','f'} and config(g)==(tip1,q1) and g.retired=={'a','b','c'})
            ok('all_original_members_replaced',not (set(g.members)&{'a','b','c'}))
            ok('revocation_survives_all_handovers',scan(b,[target])==(allowed,held))
            import json
            records=[json.loads(x) for x in g.records]
            ok('membership_lineage_chain',len(records)==4 and all(
                records[i]['parent']==sha(g.records[i-1]) and records[i]['old']==records[i-1]['new']
                and len(set(records[i]['old'])&set(records[i]['new']))==2
                and records[i]['configuration']==tip1 and records[i]['generation']==i
                for i in range(1,4)))
            # Revoke another genuine root after handover, showing capability
            # to continue rather than merely preserving a frozen snapshot.
            g.advance(tip1,q1['contexts'],sorted([target,'r18-initial:0']))
            ok('successor_group_can_advance',p.synchronize(g.reader)==1 and len(config(g)[1]['revoked'])==2)
            deny('revocation_after_rotation',lambda:b.revalidate(safe),'revoked_dependency')
            final_tip,final=config(g)
            final_allowed,final_held=scan(b,final['revoked'])
            ok('post_handover_all_roots',final_allowed+final_held==25 and final_held>=held)
            # Retained coordinator prevents even unanimous unregistered
            # advances from being silently treated as authorized history.
            c2={**final['contexts'],label:'memorial'}
            for w in g.members.values():w.writer.advance(final_tip,c2,final['revoked'])
            deny('unregistered_unanimous_advance',lambda:b.revalidate(safe),'witness_disagreement')
            deny('unregistered_no_auto_recovery',g.recover,'witness_disagreement')
            final_roster=roster3

        # Valid divergent branches: neither majority nor longest chain is
        # accepted. A pending record is not permission to choose another fork.
        with WitnessGroup(domain) as divergent:
            t,q=config(divergent)
            deny('fork_fixture_partial',lambda:divergent.advance(t,q['contexts'],[target],fixture_interrupt_after=1),'injected_partial_update')
            divergent.members['b'].writer.advance(t,{**q['contexts'],label:'profile'},[])
            deny('pending_fork_no_choice',divergent.recover,'pending_fork')
            deny('pending_fork_no_read',lambda:config(divergent),'pending_witness_update')
        with WitnessGroup(domain) as lost:
            t,q=config(lost);lost.members['a'].close()
            deny('missing_member_no_read',lambda:config(lost),'external_witness')
            deny('missing_member_no_rotation',lambda:lost.rotate('a','d',lost.membership_tip),'external_witness')
        # The explicit total trust reset obstruction from R35 also applies to
        # R36: replacement of coordinator, all witnesses and projection.
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with WitnessGroup(domain) as replacement:
            reset_boundary=GroupRead(auth,paths,Projection(reset,domain),replacement)
            obstruction=reset_boundary.read(key,old)==a.restore(key)
            ok('total_trust_reset_obstruction',obstruction)
        ok('terminal_bytes_unchanged',original=={k:sha(v.read_bytes()) for k,v in paths.items()})
    return dict(status='R36_SCOPED_JOINT_HANDOVER_PASS',prior_r35_exact=True,
        histories=7,journal_rows=92,roots=25,causal_nodes=99,witnesses=3,
        rotations=3,retired_original_witnesses=3,membership_records=4,
        initial_global_allowed=allowed,initial_global_held=held,
        final_allowed=final_allowed,final_held=final_held,final_configuration_tip=final_tip,
        final_membership_tip=final_roster,checks=checks,rejections=rejections,
        total_trust_reset_counterexample=obstruction,
        retained_coordinator_required=True,unanimity_required=True,
        distributed_consensus=False,durable_membership_authority=False,
        physical_host_independence='NO_DATA',production_authority=False,
        actual_revocation=False,atomic_external_delivery=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
