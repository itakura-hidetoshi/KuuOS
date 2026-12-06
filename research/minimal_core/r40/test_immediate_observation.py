"""R40 stable-scope shadow and inter-stage schedule obstruction."""
from contextlib import contextmanager,closing
from pathlib import Path
import shutil,sqlite3,sys,tempfile

from immediate_observation import observe_now,StreamRead,need
from shared_read import encode,decode,Held,seal,sha
from coordinator_transfer import CoordinatorFence,CoordinatorRead
from monotone_read import Projection,domain_for,validate_history
from terminal_read import AuthenticatedArchive,TerminalReadBoundary,provision_research_copy,NEW_LABELS
from bound_archive import Gate
from test_stream_read import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='2df0c145125e831f6bbca8789cc85ea07aa20b3076940e115705cd31bd679351','prior_R39_exact')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));checks=[];rejections=[];observations=[];obstructions=[]
    def ok(name,value):
        need(value,'test:'+name);checks.append(name)
    def denied(fn):
        try:fn()
        except (ValueError,sqlite3.DatabaseError) as ex:return type(ex).__name__,str(ex)
        raise RuntimeError('missing_rejection')
    def deny(name,fn,reason):
        t,msg=denied(fn);need(reason in msg,'wrong_rejection:'+name+':'+msg);rejections.append(name)
    def cfg(c):
        with c.reader.pin() as rows:return validate_history(domain,rows)
    ok('R39_exact_replay',prior['measured_states']==9 and len(prior['obstructions'])==2 and prior['total_trust_reset_counterexample'])
    with tempfile.TemporaryDirectory(prefix='r40-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        originals={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';target=label+':0';safe='r18-initial/memorial'
        with CoordinatorFence(domain) as f:
            c=f.controller();stream=StreamRead(auth,paths,p,c)
            def compare(name,requested=keys,route=None):
                route=stream if route is None else route
                group=f._group;pin=group.pin;exact=p.exact
                checked=TerminalReadBoundary.checked
                counts=dict(pins=0,projection_checks=0,terminal_contexts=0,durable_contexts=0)
                @contextmanager
                def counted_pin():
                    counts['pins']+=1
                    with pin() as rows:yield rows
                def counted_exact(db,rows):
                    counts['projection_checks']+=1;return exact(db,rows)
                @contextmanager
                def counted_checked(boundary,point,k):
                    counts['terminal_contexts']+=1
                    counts['durable_contexts']+=point.stream in NEW_LABELS
                    with checked(boundary,point,k) as gate:yield gate
                group.pin=counted_pin;p.exact=counted_exact;TerminalReadBoundary.checked=counted_checked
                try:
                    lb,lf=route.revalidate(requested)
                    lr,ld=route.read(decode(encode(lb)))
                    before=dict(counts)
                    counts.update({k:0 for k in counts})
                    rb,rf,rr,rd=observe_now(route,requested)
                    after=dict(counts)
                finally:
                    group.pin=pin;p.exact=exact;TerminalReadBoundary.checked=checked
                need((lb,lf,lr,ld)==(rb,rf,rr,rd),'shadow:'+name)
                need(all(raw==a.restore(k) for k,raw in rr) and
                     all(not e.authority for _,e in rb.entries),'bound_read')
                need(before['pins']==before['projection_checks']==2 and
                     after['pins']==after['projection_checks']==1,'scope_counts')
                need(after['terminal_contexts']<=before['terminal_contexts'] and
                     after['durable_contexts']<=before['durable_contexts'],'no_extra_context')
                observations.append(dict(stage=name,requested=len(requested),validated=len(rb.entries),
                    read=len(rr),validation_refused=len(rf),read_refused=len(rd),old=before,new=after))
                return rb,rf,rr,rd
            initial=compare('genesis')
            ok('genesis_all_25',len(initial[0].entries)==len(initial[2])==25 and
               observations[-1]['old']==dict(pins=2,projection_checks=2,terminal_contexts=14,durable_contexts=8) and
               observations[-1]['new']==dict(pins=1,projection_checks=1,terminal_contexts=7,durable_contexts=4))
            interleaved=tuple(sorted(keys,key=lambda k:(k.split('/')[1],k.split('/')[0])))
            inter=compare('interleaved',interleaved)
            ok('ordered_interleaved',tuple(k for k,_ in inter[2])==interleaved)
            unknown=compare('unknown_root',(keys[0],'pair/0/1',keys[-1]))
            ok('unknown_local_NO_DATA',len(unknown[1])==1 and unknown[1][0][1]=='Missing')
            deny('duplicate_key',lambda:observe_now(stream,(key,key)),'duplicate_root_key')
            empty=compare('empty',())
            ok('empty_observation',not any((empty[0].entries,*empty[1:])))
            # Distinguish successful validation followed by failed read.
            original_read=Gate.read
            def fault_read(gate,point,k,evidence):
                if k==safe:raise Held('HOLD:fixture_read_refusal')
                return original_read(gate,point,k,evidence)
            Gate.read=fault_read
            try:readfault=compare('read_refusal',(safe,key))
            finally:Gate.read=original_read
            ok('read_stage_refusal_preserved',len(readfault[0].entries)==2 and not readfault[1]
                and len(readfault[2])==1 and len(readfault[3])==1 and readfault[3][0][0]==safe)
            # Existing fence and terminal lock are both held at each actual
            # root admission and the second Gate.revalidate inside Gate.read.
            q=cfg(c);request=c.prepare(q['contexts'],[target]);probes=[]
            original_gate=Gate.revalidate
            def probe_gate(gate,point,k):
                if k==key:
                    need(denied(lambda:c.submit(request))==('Held','HOLD:fence_busy'),'fence_probe')
                    with closing(sqlite3.connect(paths[label],isolation_level=None,timeout=0)) as db:
                        try:db.execute('BEGIN IMMEDIATE')
                        except sqlite3.OperationalError as ex:
                            need('locked' in str(ex),'terminal_probe');probes.append(k)
                        else:db.rollback();raise RuntimeError('terminal_lock_not_held')
                return original_gate(gate,point,k)
            Gate.revalidate=probe_gate
            try:pinned=observe_now(stream,(key,))
            finally:Gate.revalidate=original_gate
            ok('both_gate_checks_under_existing_locks',probes==[key,key] and len(pinned[2])==1)
            # Two-pass API permits an update in its gap. An immediate
            # observation completed earlier does not guarantee a later read.
            delayed,_=stream.revalidate(keys)
            need(delayed==initial[0],'initial_evidence')
            deny('partial_update',lambda:c.submit(request,fixture_interrupt_after=1),'injected_partial_update')
            scalar=CoordinatorRead(auth,paths,p,c)
            for state,reason in [('pending','pending_witness_update'),('projection','projection_witness_mismatch')]:
                x=denied(lambda:scalar.revalidate('pair/0/1'))
                y=denied(lambda:observe_now(stream,('pair/0/1',)))
                need(x==('Missing','NO_DATA:unbound_object') and y==('Held','HOLD:'+reason),'mixed_priority')
                obstructions.append(dict(case='unknown_root_and_'+state,scalar=list(x),immediate=list(y)))
                if state=='pending':
                    deny('pending_observation',lambda:observe_now(stream,keys),'pending_witness_update')
                    ok('pending_recovery',c.recover()==2)
            deny('projection_behind',lambda:observe_now(stream,keys),'projection_witness_mismatch')
            ok('projection_recovery',p.synchronize(c.reader)==1)
            stale=denied(lambda:stream.read(delayed))
            need(stale==('Held','HOLD:stale_checkpoint_evidence') and len(initial[2])==25,'interstage_schedule')
            obstructions.append(dict(case='update_between_validation_and_read',delayed_read=list(stale),
                 earlier_immediate_read_count=len(initial[2]),later_delivery_authorized=False))
            deny('returned_bundle_is_not_later_authority',lambda:stream.read(initial[0]),'stale_checkpoint_evidence')
            ok('interstage_schedule_distinct',len(obstructions)==3)
            first=compare('revoked')
            ok('revoked_17_8',len(first[2])==17 and len(first[1])==8)
            q=cfg(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'memorial'},q['revoked']));p.synchronize(c.reader)
            narrowed=compare('narrowed');ok('narrowed_15_10',len(narrowed[2])==15)
            q=cfg(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'all'},q['revoked']));p.synchronize(c.reader)
            restored=compare('restored')
            deny('context_aba_bundle',lambda:stream.read(first[0]),'stale_checkpoint_evidence')
            c.rotate_member('a','d',f._group.membership_tip)
            deny('stale_membership_bundle',lambda:stream.read(restored[0]),'stale_membership_evidence')
            rotated=compare('member_rotated')
            term,state=c.checkpoint();retired=stream;c=c.handover('coordinator-1',term,state)
            stream=StreamRead(auth,paths,p,c)
            deny('retired_observation',lambda:observe_now(retired,keys),'inactive_coordinator')
            deny('stale_term_bundle',lambda:stream.read(rotated[0]),'stale_coordinator_evidence')
            transferred=compare('coordinator_transferred')
            ok('transfer_preserves_17_8',len(transferred[2])==17 and len(transferred[1])==8)
            q=cfg(c);c.submit(c.prepare(q['contexts'],sorted([target,'r18-initial:0'])));p.synchronize(c.reader)
            final=compare('second_revocation')
            ok('final_3_22',len(final[2])==3 and len(final[1])==22)
            missing=tmp/'missing.sqlite';truncated=tmp/'truncated.sqlite'
            shutil.copyfile(paths[label],truncated)
            with closing(sqlite3.connect(truncated)) as db:
                db.execute('DROP TRIGGER no_delete_journal')
                db.execute('DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)');db.commit()
            for name,bad_path,reason in [('missing_terminal',missing,'durable_copy_missing'),
                    ('truncated_terminal',truncated,'external_checkpoint_mismatch')]:
                bad=compare(name,route=StreamRead(auth,{**paths,label:bad_path},p,c))
                need(sum(reason in msg for _,_,msg in bad[1])==4 and len(bad[2])==3,'stream_failure:'+name)
            ok('local_terminal_obstructions',not missing.exists())
            reobs=compare('reobservation')
            ok('exact_reobservation',reobs==final)
            ok('original_terminal_bytes_unchanged',originals=={k:sha(v.read_bytes()) for k,v in paths.items()})
        deny('closed_observation',lambda:observe_now(stream,keys),'inactive_coordinator')
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with CoordinatorFence(domain) as replacement:
            route=StreamRead(auth,paths,Projection(reset,domain),replacement.controller())
            fresh=observe_now(route,keys);old_bytes,bad=route.read(initial[0])
            total_reset=fresh==initial and len(old_bytes)==25 and not bad
            ok('total_trust_reset_retained',total_reset)
    measured=[v for v in observations if v['stage'] not in ('unknown_root','empty','read_refusal','missing_terminal','truncated_terminal')]
    totals={route:{k:sum(v[route][k] for v in measured) for k in measured[0][route]} for route in ('old','new')}
    need(len(measured)==9 and all(totals['new'][k]<totals['old'][k] for k in totals['old']),'reduction')
    return dict(status='R40_SCOPED_IMMEDIATE_OBSERVATION_PASS',prior_r39_exact=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,
        checks=checks,rejections=rejections,observations=observations,measured_states=len(measured),totals=totals,
        obstructions=obstructions,immediate_stable_shadow_equivalent=True,
        general_two_pass_retirement='HOLD',scalar_general_retirement='HOLD',
        total_trust_reset_counterexample=total_reset,old_routes_graved=False,
        new_authority_layer=False,production_authority=False,global_atomic_delivery=False,
        formal_python_refinement=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
