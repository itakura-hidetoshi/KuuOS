"""R39 bounded shadow comparison and explicit retirement obstruction."""
from contextlib import contextmanager,closing
from dataclasses import replace
from pathlib import Path
import json,shutil,sqlite3,sys,tempfile

from stream_read import StreamRead, SharedRead
from shared_read import Bundle, encode, decode, refusal, Held, need, seal, sha
from coordinator_transfer import CoordinatorFence, CoordinatorRead
from terminal_read import AuthenticatedArchive, TerminalReadBoundary, provision_research_copy, NEW_LABELS
from monotone_read import Projection, domain_for, validate_history
from bound_archive import Gate
from test_shared_read import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='82be794ead890898341b438025cc3bb0b8cc8157c6b828475bba66d83138fb00','prior_R38_exact')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));observations=[];checks=[];rejections=[];obstructions=[]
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
    def stream_count(ks):return len({k.split('/')[0] for k in ks})
    def durable_count(ks):return len({k.split('/')[0] for k in ks if k.split('/')[0] in NEW_LABELS})
    ok('R38_exact_replay',len(prior['observations'])==8 and prior['total_trust_reset_counterexample'])
    with tempfile.TemporaryDirectory(prefix='r39-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        originals={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';target=label+':0'
        with CoordinatorFence(domain) as f:
            c=f.controller()
            old=SharedRead(auth,paths,p,c);new=StreamRead(auth,paths,p,c)
            def compare(name,requested=keys,left=None,right=None,measure=True):
                lhs=old if left is None else left;rhs=new if right is None else right
                original=TerminalReadBoundary.checked
                counts={'replays':0,'durable_transactions':0}
                @contextmanager
                def counted(boundary,point,k):
                    counts['replays']+=1
                    counts['durable_transactions']+=point.stream in NEW_LABELS
                    with original(boundary,point,k) as gate:yield gate
                TerminalReadBoundary.checked=counted
                try:
                    lb,lf=lhs.revalidate(requested);lr,ld=lhs.read(decode(encode(lb)));lc=dict(counts)
                    counts.update(replays=0,durable_transactions=0)
                    rb,rf=rhs.revalidate(requested);rr,rd=rhs.read(decode(encode(rb)));rc=dict(counts)
                finally:TerminalReadBoundary.checked=original
                need((lb,lf,lr,ld)==(rb,rf,rr,rd),'shadow:'+name)
                need(all(raw==a.restore(k) for k,raw in rr) and all(not e.authority for _,e in rb.entries),'read_binding')
                if measure:
                    good=tuple(k for k,_ in rb.entries)
                    need(lc['replays']==len(requested)+len(good) and
                         rc['replays']==stream_count(requested)+stream_count(good),'replay_count')
                    need(rc['durable_transactions']==durable_count(requested)+durable_count(good),'durable_count')
                observations.append(dict(stage=name,requested=len(requested),allowed=len(rr),refused=len(rf),old=lc,new=rc))
                return rb,rf
            initial,_=compare('genesis')
            ok('genesis_25_roots',len(initial.entries)==25 and observations[-1]['old']=={'replays':50,'durable_transactions':32}
               and observations[-1]['new']=={'replays':14,'durable_transactions':8})
            # Different order and interleaving do not change ordered outputs.
            interleaved=tuple(sorted(keys,key=lambda k:(k.split('/')[1],k.split('/')[0])))
            reversed_bundle,_=compare('interleaved',interleaved)
            ok('ordered_interleaved_output',tuple(k for k,_ in reversed_bundle.entries)==interleaved)
            mixed=(keys[0],'pair/0/1',keys[-1])
            _,bad=compare('unknown_local_root',mixed,measure=False)
            ok('unknown_root_local_NO_DATA',len(bad)==1 and bad[0][1]=='Missing')
            # Same-stream forged root evidence must not suppress its valid neighbor.
            same=[(k,e) for k,e in initial.entries if k.startswith(label+'/')]
            need(len(same)==4,'fixture_root_inventory')
            for field,value in [('point','0'*64),('binding','0'*64),('content','0'*64),('authority',True)]:
                bad_e=replace(same[0][1],**{field:value})
                b=Bundle(initial.scope,((same[0][0],bad_e),same[1]))
                need(old.read(b)==new.read(b) and len(new.read(b)[0])==1 and len(new.read(b)[1])==1,'forged_'+field)
            ok('four_forged_fields_local_isolation',True)
            deny('duplicate_root',lambda:new.revalidate((key,key)),'duplicate_root_key')
            # Check actual lock exclusion at each per-root gate invocation.
            probe=[];original_gate=Gate.revalidate
            def checked_gate(gate,point,k):
                if point.stream==label:
                    with closing(sqlite3.connect(paths[label],isolation_level=None,timeout=0)) as db:
                        try:db.execute('BEGIN IMMEDIATE')
                        except sqlite3.OperationalError as ex:
                            need('locked' in str(ex),'lock_probe');probe.append(k)
                        else:db.rollback();raise RuntimeError('stream_lock_not_held')
                return original_gate(gate,point,k)
            Gate.revalidate=checked_gate
            try:new.revalidate(tuple(k for k,_ in same))
            finally:Gate.revalidate=original_gate
            ok('all_four_same_stream_roots_under_lock',probe==[k for k,_ in same])
            # Retain explicit multi-fault priority obstruction between scalar
            # R37 and shared R38/R39. Neither is a global replacement.
            q=cfg(c);request=c.prepare(q['contexts'],[target])
            deny('partial_update',lambda:c.submit(request,fixture_interrupt_after=1),'injected_partial_update')
            scalar=CoordinatorRead(auth,paths,p,c)
            x=denied(lambda:scalar.revalidate('pair/0/1'))
            y=denied(lambda:new.revalidate(('pair/0/1',)))
            need(x==('Missing','NO_DATA:unbound_object') and y==('Held','HOLD:pending_witness_update'),'pending_priority')
            obstructions.append(dict(case='unknown_root_and_pending',scalar=list(x),batch=list(y)))
            deny('pending_read',lambda:new.read(initial),'pending_witness_update')
            ok('pending_recovery',c.recover()==2)
            x=denied(lambda:scalar.revalidate('pair/0/1'))
            y=denied(lambda:new.revalidate(('pair/0/1',)))
            need(x==('Missing','NO_DATA:unbound_object') and y==('Held','HOLD:projection_witness_mismatch'),'projection_priority')
            obstructions.append(dict(case='unknown_root_and_stale_projection',scalar=list(x),batch=list(y)))
            ok('mixed_fault_obstructions_preserved',len(obstructions)==2)
            deny('projection_behind',lambda:new.read(initial),'projection_witness_mismatch')
            ok('projection_recovery',p.synchronize(c.reader)==1)
            deny('stale_epoch',lambda:new.read(initial),'stale_checkpoint_evidence')
            first,_=compare('revoked')
            ok('revocation_17_8',len(first.entries)==17)
            q=cfg(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'memorial'},q['revoked']));p.synchronize(c.reader)
            narrowed,_=compare('narrowed')
            ok('narrowed_15_10',len(narrowed.entries)==15)
            q=cfg(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'all'},q['revoked']));p.synchronize(c.reader)
            restored,_=compare('restored')
            deny('context_aba',lambda:new.read(first),'stale_checkpoint_evidence')
            c.rotate_member('a','d',f._group.membership_tip)
            deny('stale_roster',lambda:new.read(restored),'stale_membership_evidence')
            rotated,_=compare('member_rotated')
            term,state=c.checkpoint();retired=new;c=c.handover('coordinator-1',term,state)
            old=SharedRead(auth,paths,p,c);new=StreamRead(auth,paths,p,c)
            deny('retired_port',lambda:retired.revalidate(keys),'inactive_coordinator')
            deny('stale_term',lambda:new.read(rotated),'stale_coordinator_evidence')
            transferred,_=compare('coordinator_transferred')
            ok('transfer_17_8',len(transferred.entries)==17)
            q=cfg(c);c.submit(c.prepare(q['contexts'],sorted([target,'r18-initial:0'])));p.synchronize(c.reader)
            final,_=compare('second_revocation')
            ok('final_3_22',len(final.entries)==3)
            missing=tmp/'missing.sqlite'
            truncated=tmp/'truncated.sqlite';shutil.copyfile(paths[label],truncated)
            with closing(sqlite3.connect(truncated)) as db:
                db.execute('DROP TRIGGER no_delete_journal')
                db.execute('DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)');db.commit()
            for name,bad_path,reason in [('missing_terminal',missing,'durable_copy_missing'),
                 ('truncated_terminal',truncated,'external_checkpoint_mismatch')]:
                bad_paths={**paths,label:bad_path}
                _,bad=compare(name,left=SharedRead(auth,bad_paths,p,c),
                    right=StreamRead(auth,bad_paths,p,c),measure=False)
                need(sum(reason in msg for _,_,msg in bad)==4,'stream_failure_domain:'+name)
            ok('missing_and_truncated_stream_obstructions',not missing.exists())
            final_again,_=compare('reobservation')
            ok('reobservation_exact',final_again==final)
            ok('original_terminal_bytes_unchanged',originals=={k:sha(v.read_bytes()) for k,v in paths.items()})
        deny('closed_port',lambda:new.revalidate(keys),'inactive_coordinator')
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with CoordinatorFence(domain) as replacement:
            raw,bad=StreamRead(auth,paths,Projection(reset,domain),replacement.controller()).read(initial)
            total_reset=len(raw)==25 and not bad
            ok('total_trust_reset_retained',total_reset)
    # A reduced execution route is not deletion of its dependency source.
    ok('shared_scope_dependency_retained',issubclass(StreamRead,SharedRead) and StreamRead._scope is SharedRead._scope)
    measured=[v for v in observations if v['stage'] not in ('unknown_local_root','missing_terminal','truncated_terminal')]
    totals={route:{k:sum(v[route][k] for v in measured) for k in ('replays','durable_transactions')} for route in ('old','new')}
    need(totals['new']['replays']<totals['old']['replays'] and totals['new']['durable_transactions']<totals['old']['durable_transactions'],'reduction')
    return dict(status='R39_SCOPED_STREAM_REPLAY_PASS',prior_r38_exact=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,
        observations=observations,measured_states=len(measured),totals=totals,
        checks=checks,rejections=rejections,obstructions=obstructions,
        scalar_general_retirement='HOLD',shared_scope_source_retirement='HOLD',
        shared_stream_shadow_equivalent=True,old_routes_graved=False,
        total_trust_reset_counterexample=total_reset,production_authority=False,
        global_atomic_delivery=False,formal_python_refinement=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
