"""R41 differential tests against unchanged R37/R39/R40 public routes."""
from contextlib import contextmanager,closing
from dataclasses import replace
from pathlib import Path
import shutil,sqlite3,sys,tempfile

from read_kernel import ReadKernel,need,sha,Held,TermEvidence,GroupEvidence,EpochEvidence
from immediate_observation import observe_now
from stream_read import StreamRead
from shared_read import Bundle,encode,decode,expand,seal
from coordinator_transfer import CoordinatorFence,CoordinatorRead
from monotone_read import Projection,domain_for,validate_history
from terminal_read import AuthenticatedArchive,TerminalReadBoundary,provision_research_copy,NEW_LABELS
from bound_archive import Gate
from test_immediate_observation import run as prior_run

def run(repo,r21,r23):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')=='4f9ad9b65fe6937bdb7a9dba18705d1c804f3a46737beaa40894935e16d7b699','prior_R40_exact')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));checks=[];cases=[];observations=[]
    def ok(name,value):
        need(value,'test:'+name);checks.append(name)
    def capture(fn):
        try:return ('value',fn())
        except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
            return ('error',type(ex).__name__,str(ex))
    def equal(name,left,right,reason=None):
        l=capture(left);rr=capture(right)
        need(l==rr,'differential:'+name+':'+str(l[:2])+':'+str(rr[:2]))
        if reason is not None:
            need(l[0]=='error' and reason in l[2],'reason:'+name)
        cases.append(name)
        return l
    def cfg(c):
        with c.reader.pin() as rows:return validate_history(domain,rows)
    ok('R40_exact_replay',prior['measured_states']==9 and len(prior['obstructions'])==3)
    with tempfile.TemporaryDirectory(prefix='r41-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        original={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';target=label+':0';safe='r18-initial/memorial';unknown='pair/0/1'
        with CoordinatorFence(domain) as f:
            c=f.controller()
            def routes(paths_arg=paths,projection=p):
                return (CoordinatorRead(auth,paths_arg,projection,c),
                        StreamRead(auth,paths_arg,projection,c),
                        ReadKernel(auth,paths_arg,projection,c))
            scalar,stream,kernel=routes()
            def compare(stage,requested=keys,rs=None):
                old,batch,new=routes() if rs is None else rs
                # Compare scalar evidence/bytes and the exact error contract.
                # Batch validation may return an error for one root without
                # invalidating other roots. Scalar operations raise.
                vs=[];fail=[];reads=[];read_fail=[]
                for k in requested:
                    v=equal(stage+':scalar_validate:'+k,lambda k=k:old.revalidate(k),
                            lambda k=k:new.scalar_validate(k))
                    if v[0]=='value':
                        vs.append((k,v[1]))
                        q=equal(stage+':scalar_read:'+k,lambda k=k,v=v:old.read(k,v[1]),
                                lambda k=k,v=v:new.scalar_read(k,v[1]))
                        (reads if q[0]=='value' else read_fail).append((k,*q[1:]))
                    else:fail.append((k,*v[1:]))
                bv=equal(stage+':batch_validate',lambda:batch.revalidate(requested),
                         lambda:new.batch_validate(requested))[1]
                bundle,refused=bv
                need(expand(bundle)==tuple(vs) and refused==tuple(fail),'stable_scalar_batch:'+stage)
                br=equal(stage+':batch_read',lambda:batch.read(decode(encode(bundle))),
                         lambda:new.batch_read(decode(encode(bundle))))[1]
                now=equal(stage+':immediate',lambda:observe_now(batch,requested),
                          lambda:new.immediate(requested))[1]
                need(now==(bundle,refused,*br) and br==(tuple(reads),tuple(read_fail)),'stable_observation:'+stage)
                need(all(raw==a.restore(k) for k,raw in br[0]) and
                     all(not e.authority for _,e in bundle.entries),'bound_root:'+stage)
                observations.append(dict(stage=stage,requested=len(requested),validated=len(bundle.entries),
                    read=len(br[0]),validation_refused=len(refused),read_refused=len(br[1])))
                return bundle
            initial=compare('genesis')
            initial_scalar=scalar.revalidate(key)
            ok('all_25_genesis_roots',len(initial.entries)==25)
            interleaved=tuple(sorted(keys,key=lambda k:(k.split('/')[1],k.split('/')[0])))
            compare('interleaved',interleaved)
            compare('unknown_root',(safe,unknown,key))
            compare('empty',())
            ok('stable_batch_order_and_empty',observations[1]['read']==25 and
               observations[2]['validation_refused']==1 and observations[3]['requested']==0)
            # No scalar preflight change for malformed input or nested evidence.
            for name,k,e,why in [
                ('bad_outer',unknown,None,'stale_coordinator_evidence'),
                ('bad_group',unknown,TermEvidence(initial.scope.term,None),'stale_membership_evidence'),
                ('bad_epoch_unknown',unknown,TermEvidence(initial.scope.term,
                    GroupEvidence(initial.scope.membership,None)),'unbound_object'),
                ('bad_epoch_known',key,TermEvidence(initial.scope.term,
                    GroupEvidence(initial.scope.membership,None)),'stale_checkpoint_evidence'),
                ('unknown_root_current_evidence',unknown,initial_scalar,'unbound_object')]:
                equal(name,lambda k=k,e=e:scalar.read(k,e),lambda k=k,e=e:kernel.scalar_read(k,e),why)
            for name,value in [('point','0'*64),('binding','0'*64),('content','0'*64),('authority',True)]:
                changed=replace(initial_scalar.inner.inner.inner,**{name:value})
                e=TermEvidence(initial.scope.term,GroupEvidence(initial.scope.membership,
                      EpochEvidence(initial.scope.checkpoint,changed)))
                equal('scalar_forged_'+name,lambda e=e:scalar.read(key,e),
                      lambda e=e:kernel.scalar_read(key,e),'stale_or_wrong_read_evidence')
                b=Bundle(initial.scope,((key,changed),initial.entries[0]))
                equal('batch_forged_'+name,lambda b=b:stream.read(b),lambda b=b:kernel.batch_read(b))
            equal('duplicate_batch',lambda:stream.revalidate((key,key)),lambda:kernel.batch_validate((key,key)),'duplicate_root_key')
            equal('duplicate_immediate',lambda:observe_now(stream,(key,key)),lambda:kernel.immediate((key,key)),'duplicate_root_key')
            equal('malformed_batch',lambda:stream.read(None),lambda:kernel.batch_read(None),'bundle_schema')
            # Term mismatch versus domain/path guards: scalar and batch
            # deliberately take different first-error paths.
            alias=Projection(paths[label],domain)
            s_bad,b_bad,k_bad=routes(projection=alias)
            stale=replace(initial_scalar,term='0'*64)
            stale_b=replace(initial,scope=replace(initial.scope,term='0'*64))
            equal('scalar_term_before_alias',lambda:s_bad.read(key,stale),lambda:k_bad.scalar_read(key,stale),'stale_coordinator_evidence')
            equal('batch_alias_before_term',lambda:b_bad.read(stale_b),lambda:k_bad.batch_read(stale_b),'projection_terminal_alias')
            equal('scalar_alias_before_unknown',lambda:s_bad.revalidate(unknown),lambda:k_bad.scalar_validate(unknown),'projection_terminal_alias')
            ok('malformed_and_mixed_preflight_preserved',True)
            # Reuse terminal Gate exactly, retaining the validation/read split.
            original_read=Gate.read
            def injected(gate,point,k,e):
                if k==safe:raise Held('HOLD:fixture_read_refusal')
                return original_read(gate,point,k,e)
            Gate.read=injected
            try:compare('read_refusal',(safe,key))
            finally:Gate.read=original_read
            ok('read_refusal_separate',observations[-1]['validated']==2 and observations[-1]['read_refused']==1)
            # Confirm five functions use the same frame, and do not delegate
            # to the old orchestration entry points. The shared R39 traversal
            # and R40 adapter are deliberately still dependencies.
            methods=[(CoordinatorRead,'revalidate'),(CoordinatorRead,'read'),
                     (StreamRead,'revalidate'),(StreamRead,'read')]
            originals=[getattr(t,n) for t,n in methods]
            frame=kernel._frame;frames=[];pins=[];checks_exact=[];terminal=[]
            original_pin=f._group.pin;original_exact=p.exact;original_checked=TerminalReadBoundary.checked
            @contextmanager
            def count_frame(mode,key=None,evidence=None):
                frames.append(mode.value)
                with frame(mode,key,evidence) as value:yield value
            @contextmanager
            def count_pin():
                pins.append(1)
                with original_pin() as rows:yield rows
            def count_exact(db,rows):
                checks_exact.append(1);return original_exact(db,rows)
            @contextmanager
            def count_checked(b,point,k):
                terminal.append(point.stream)
                with original_checked(b,point,k) as gate:yield gate
            def unavailable(*args,**kwargs):raise RuntimeError('old_orchestration_used')
            kernel._frame=count_frame;f._group.pin=count_pin;p.exact=count_exact;TerminalReadBoundary.checked=count_checked
            try:
                for t,n in methods:setattr(t,n,unavailable)
                e=kernel.scalar_validate(key)
                need(kernel.scalar_read(key,e)==a.restore(key),'direct_scalar')
                b,err=kernel.batch_validate(keys)
                need(not err and len(kernel.batch_read(b)[0])==25,'direct_batch')
                need(len(kernel.immediate(keys)[2])==25,'direct_immediate')
            finally:
                for (t,n),v in zip(methods,originals):setattr(t,n,v)
                kernel._frame=frame;f._group.pin=original_pin;p.exact=original_exact;TerminalReadBoundary.checked=original_checked
            ok('one_frame_per_operation',frames==['scalar_validate','scalar_read','batch_validate','batch_read','immediate']
                and len(pins)==len(checks_exact)==5 and len(terminal)==23)
            q=cfg(c);request=c.prepare(q['contexts'],[target])
            try:c.submit(request,fixture_interrupt_after=1)
            except Held as ex:need('injected_partial_update' in str(ex),'partial_fixture')
            else:raise RuntimeError('missing_partial')
            for phase,reason in [('pending','pending_witness_update'),('projection','projection_witness_mismatch')]:
                equal(phase+':scalar_unknown',lambda:scalar.revalidate(unknown),
                      lambda:kernel.scalar_validate(unknown),'unbound_object')
                equal(phase+':scalar_known',lambda:scalar.revalidate(key),
                      lambda:kernel.scalar_validate(key),reason)
                equal(phase+':batch_unknown',lambda:stream.revalidate((unknown,)),
                      lambda:kernel.batch_validate((unknown,)),reason)
                equal(phase+':immediate_unknown',lambda:observe_now(stream,(unknown,)),
                      lambda:kernel.immediate((unknown,)),reason)
                equal(phase+':scalar_read_unknown',lambda:scalar.read(unknown,initial_scalar),
                      lambda:kernel.scalar_read(unknown,initial_scalar),'unbound_object')
                equal(phase+':batch_read',lambda:stream.read(initial),lambda:kernel.batch_read(initial),reason)
                if phase=='pending':need(c.recover()==2,'recover')
            need(p.synchronize(c.reader)==1,'projection_sync')
            equal('stale_scalar_epoch',lambda:scalar.read(key,initial_scalar),
                  lambda:kernel.scalar_read(key,initial_scalar),'stale_checkpoint_evidence')
            equal('stale_batch_epoch',lambda:stream.read(initial),lambda:kernel.batch_read(initial),'stale_checkpoint_evidence')
            first=compare('revoked')
            ok('pending_and_projection_obstructions_preserved',len(first.entries)==17)
            q=cfg(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'memorial'},q['revoked']));p.synchronize(c.reader)
            narrowed=compare('narrowed')
            q=cfg(c);c.submit(c.prepare({**q['contexts'],'r18-initial':'all'},q['revoked']));p.synchronize(c.reader)
            restored=compare('restored')
            equal('context_aba',lambda:stream.read(first),lambda:kernel.batch_read(first),'stale_checkpoint_evidence')
            ok('context_aba_no_old_evidence',len(narrowed.entries)==15 and len(restored.entries)==17)
            old_e=scalar.revalidate(safe)
            c.rotate_member('a','d',f._group.membership_tip)
            equal('stale_scalar_membership',lambda:scalar.read(safe,old_e),lambda:kernel.scalar_read(safe,old_e),'stale_membership_evidence')
            equal('stale_batch_membership',lambda:stream.read(restored),lambda:kernel.batch_read(restored),'stale_membership_evidence')
            rotated=compare('member_rotated')
            term,state=c.checkpoint();old_scalar,old_stream,old_kernel=scalar,stream,kernel
            old_e=scalar.revalidate(safe);c=c.handover('coordinator-1',term,state)
            scalar,stream,kernel=routes()
            equal('retired_scalar_port',lambda:old_scalar.revalidate(unknown),lambda:old_kernel.scalar_validate(unknown),'inactive_coordinator')
            equal('retired_batch_port',lambda:old_stream.read(rotated),lambda:old_kernel.batch_read(rotated),'inactive_coordinator')
            equal('retired_immediate_port',lambda:observe_now(old_stream,keys),lambda:old_kernel.immediate(keys),'inactive_coordinator')
            equal('stale_scalar_term',lambda:scalar.read(safe,old_e),lambda:kernel.scalar_read(safe,old_e),'stale_coordinator_evidence')
            equal('stale_batch_term',lambda:stream.read(rotated),lambda:kernel.batch_read(rotated),'stale_coordinator_evidence')
            transferred=compare('coordinator_transferred')
            ok('turnover_preserved',len(rotated.entries)==len(transferred.entries)==17)
            q=cfg(c);c.submit(c.prepare(q['contexts'],sorted([target,'r18-initial:0'])));p.synchronize(c.reader)
            final=compare('second_revocation')
            missing=tmp/'missing.sqlite';truncated=tmp/'truncated.sqlite';shutil.copyfile(paths[label],truncated)
            with closing(sqlite3.connect(truncated)) as db:
                db.execute('DROP TRIGGER no_delete_journal')
                db.execute('DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)');db.commit()
            compare('missing_terminal',rs=routes({**paths,label:missing}))
            compare('truncated_terminal',rs=routes({**paths,label:truncated}))
            ok('local_terminal_errors_preserved',not missing.exists() and len(final.entries)==3)
            reobs=compare('reobservation')
            ok('exact_reobservation',reobs==final and original=={k:sha(v.read_bytes()) for k,v in paths.items()})
        equal('closed_scalar',lambda:scalar.revalidate(key),lambda:kernel.scalar_validate(key),'inactive_coordinator')
        equal('closed_batch',lambda:stream.read(final),lambda:kernel.batch_read(final),'inactive_coordinator')
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with CoordinatorFence(domain) as replacement:
            rp=Projection(reset,domain);rc=replacement.controller()
            old=StreamRead(auth,paths,rp,rc);new=ReadKernel(auth,paths,rp,rc)
            result=equal('total_trust_reset',lambda:old.read(initial),lambda:new.batch_read(initial))[1]
            obstruction=len(result[0])==25 and not result[1]
            ok('total_trust_reset_retained',obstruction)
    need(len(cases)==len(set(cases)),'unique_case_names')
    return dict(status='R41_SCOPED_READ_KERNEL_PASS',prior_r40_exact=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,
        checks=checks,cases=cases,observations=observations,
        shared_frame_modes=frames,shared_frame_count=len(frames),shared_pin_count=len(pins),
        shared_projection_checks=len(checks_exact),shared_terminal_contexts=len(terminal),
        total_trust_reset_counterexample=obstruction,old_orchestration_not_called_in_probe=True,
        retained_dependencies=['R33 Gate','R34 terminal','R35 projection','R36 witness','R37 fence','R38 evidence','R39 traversal','R40 immediate adapter'],
        scalar_general_retirement='HOLD',two_pass_general_retirement='HOLD',old_routes_graved=False,
        source_retirement=False,production_authority=False,formal_python_refinement=False,
        global_atomic_delivery=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:4]))).decode())
