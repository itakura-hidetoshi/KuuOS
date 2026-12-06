"""R42 scoped old ingress retirement, using R22 and actual R41 evidence."""
from dataclasses import asdict,is_dataclass,replace
from pathlib import Path
from contextlib import closing
import json,sqlite3,sys,tempfile,shutil
import scoped_selector as selector_module
import immediate_observation as immediate_module
from scoped_selector import ScopedSelector,profile_identities,OPS,core,need,seal,sha
from read_kernel import ReadKernel
from coordinator_transfer import CoordinatorFence,CoordinatorRead
from stream_read import StreamRead
from shared_read import encode,decode
from monotone_read import Projection,domain_for,validate_history
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS,r22
from bound_archive import Held
from test_read_kernel import run as prior_run

R41_DIGEST='a66c4f2318bb97bdcc69395f7fecd96f338bd0503966f06e471219c8893b97fd'
R41_RECEIPT='research/minimal_core/evidence/r41/independent-ci-47619595977-job-145987432423.json'
R41_PIN='76e49eaedfb18e04ecb553647b943d6dac4b709b'

def value_image(x):
    if is_dataclass(x):return value_image(asdict(x))
    if type(x) is bytes:return dict(sha256=sha(x),size=len(x))
    if type(x) is dict:return {k:value_image(v) for k,v in x.items()}
    if type(x) in (tuple,list):return [value_image(v) for v in x]
    return x

def capture(fn):
    try:return ('value',fn())
    except (ValueError,TypeError,KeyError,sqlite3.DatabaseError) as ex:
        return ('error',type(ex).__name__,str(ex))

def probe(call,keys,a):
    results=[]
    def take(name,op,*args):
        v=capture(lambda:call(op,*args))
        results.append(dict(case=name,result=value_image(v)))
        return v
    for key in keys:
        e=take('scalar_validate:'+key,'scalar_validate',key)
        need(e[0]=='value' and not e[1].inner.inner.inner.authority,'probe_scalar_evidence')
        raw=take('scalar_read:'+key,'scalar_read',key,e[1])
        need(raw==('value',a.restore(key)),'probe_scalar_bytes')
    b=take('batch_validate','batch_validate',keys)
    need(b[0]=='value' and not b[1][1] and len(b[1][0].entries)==25,'probe_batch')
    bundle=b[1][0]
    v=take('batch_read','batch_read',decode(encode(bundle)))
    need(v==('value',(tuple((k,a.restore(k)) for k in keys),())),'probe_batch_bytes')
    n=take('immediate','immediate',keys)
    need(n==('value',(bundle,(),*v[1])),'probe_immediate')
    unknown=take('unknown_scalar','scalar_validate','pair/0/1')
    need(unknown==('error','Missing','NO_DATA:unbound_object'),'probe_unknown')
    unknown_batch=take('unknown_batch','batch_validate',('pair/0/1',))
    need(unknown_batch[0]=='value' and unknown_batch[1][1]==(('pair/0/1','Missing','NO_DATA:unbound_object'),),'probe_unknown_batch')
    bad=take('bad_scalar_evidence','scalar_read',keys[0],None)
    need(bad==('error','Held','HOLD:stale_coordinator_evidence'),'probe_bad_evidence')
    duplicate=take('duplicate_batch','batch_validate',(keys[0],keys[0]))
    need(duplicate==('error','Conflict','duplicate_root_key'),'probe_duplicate')
    empty=take('empty_immediate','immediate',())
    need(empty[0]=='value' and not empty[1][0].entries and not any(empty[1][1:]),'probe_empty')
    return results

def run(repo,r21,r23,out):
    prior=prior_run(repo,r21,r23)
    need(sha(seal(prior)+b'\n')==R41_DIGEST,'R41_exact')
    receipt=json.loads(r22.fixed(repo/R41_RECEIPT,R41_PIN))
    need(receipt['status']=='R41_INDEPENDENT_MATCH_SCOPED_ONLY' and
         receipt['independent']['conclusion']=='success' and receipt['result']['result_sha256']==R41_DIGEST
         and receipt['result']['cases']==515,'R41_independent_identity')
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));checks=[];rejections=[]
    def ok(name,v):
        need(v,'test:'+name);checks.append(name)
    def deny(name,fn,reason):
        v=capture(fn)
        need(v[0]=='error' and reason in v[2],'wrong_refusal:'+name+':'+str(v[:3]))
        rejections.append(name)
    old,new,source=profile_identities(repo)
    ancestor=auth.records['r22-independent-g4']
    restored=r22.restore(ancestor)
    ok('exact_prior_and_real_ancestor',prior['shared_frame_count']==5 and restored['state']['phase']=='GRAVE'
       and restored['state']['memorial']['generation']==4 and len(auth.records)==7)
    with tempfile.TemporaryDirectory(prefix='r42-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        original={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        label='r22-independent-g3';key=label+'/memorial';safe='r18-initial/memorial';target=label+':0'
        with CoordinatorFence(domain) as fence:
            c=fence.controller()
            kernel=ReadKernel(auth,paths,p,c)
            # Source-bound candidate expectation, not proof of production permission.
            baseline=probe(lambda op,*args:getattr(kernel,op)(*args),keys,a)
            diagnostic={'successor_probe':dict(cases=len(baseline),sha256=sha(seal(baseline)))}
            component=dict(kind='five_contracts_same_kernel',source=old,target=new,
                prior_independent_result=R41_DIGEST,prior_evidence_blob=R41_PIN,
                retained_dependency_sources=source,old_authority_transferred=False,activation_granted=False)
            component['component_id']=sha(seal(component))
            lineage=ancestor['memorial']['lineage_id']
            b=r22.make_basis(tmp,5,lineage,ancestor,old,new,auth.records,[component])
            b.update(diagnostic_image=diagnostic,diagnostic_expected_cases=len(baseline),
                     diagnostic_image_sha256=sha(core.seal(diagnostic)),
                     old_schema_equivalence='R41_SCOPED_515_CASES_ONLY',
                     coverage={'archive_replay_rows':92,'R41_differential_cases':515,'R42_successor_probe':len(baseline)})
            b['historical_evidence']['r41-independent']=dict(result_sha256=R41_DIGEST,evidence_blob=R41_PIN,
                      artifact_sha256=receipt['independent']['artifact']['sha256'])
            root=sha(core.seal(b));clock=[500];prefix='r42 scoped profile fixture generation 5 '
            ks=r22.keys(prefix);dbpath=tmp/'selector.sqlite'
            store=core.Ledger(dbpath,b,ks,lambda:clock[0],expected_basis=root)
            tip=root;receipts=[]
            def submit(op,data,ttl=100):
                nonlocal tip
                clock[0]+=1
                raw=store.request(op,data,clock[0]+ttl)
                need(json.loads(raw)['parent']==tip,'retained_tip_before_submit')
                signature=core.tag(ks[core.ROLES[op]],raw)
                result=store.submit(raw,signature)
                need(result['status']=='COMMITTED','submit_status')
                tip=result['tip'];receipts.append((raw,signature))
                return result['state']
            def refuse(op,data,reason):
                raw=store.request(op,data,clock[0]+100)
                sig=core.tag(ks[core.ROLES[op]],raw)
                v=capture(lambda:store.submit(raw,sig))
                need(v[0]=='error' and reason in v[2],'ledger_refusal:'+op+':'+str(v[:3]))
                need(store.view(expected_tip=tip)['tip']==tip,'refusal_changed_tip')
            selector=ScopedSelector(store,auth,paths,p,c,old,new)
            deny('successor_before_close',lambda:selector.successor(tip,new,'scalar_validate',key),'successor_not_selected')
            deny('legacy_without_lease',lambda:selector.legacy(tip,old[0],'missing','scalar_validate',key),'old_lease_binding')
            deny('diagnostic_before_close',lambda:selector.diagnostic(tip,new,'scalar_validate',key),'diagnostic_not_available')
            for i,item in enumerate(old):submit('LEASE',dict(lease='lease-'+str(i),module=item))
            e=selector.legacy(tip,old[0],'lease-0','scalar_validate',key)
            raw=selector.legacy(tip,old[0],'lease-0','scalar_read',key,e)
            bundle,bad=selector.legacy(tip,old[1],'lease-1','batch_validate',keys)
            read=selector.legacy(tip,old[1],'lease-1','batch_read',bundle)
            now=selector.legacy(tip,old[2],'lease-2','immediate',keys)
            ok('all_five_old_operations_leased',raw==a.restore(key) and not bad and now==(bundle,bad,*read) and len(read[0])==25)
            deny('wrong_profile_contract',lambda:selector.legacy(tip,old[0],'lease-0','immediate',keys),'profile_contract')
            deny('cross_profile_lease',lambda:selector.legacy(tip,old[1],'lease-0','batch_validate',keys),'old_lease_binding')
            submit('FADE',{})
            refuse('LEASE',dict(lease='new-after-fade',module=old[0]),'old_ingress_closed')
            rejections.append('new_lease_after_fade')
            ok('inflight_lease_can_finish',selector.legacy(tip,old[0],'lease-0','scalar_read',key,e)==a.restore(key))
            refuse('REVIEW',dict(basis=root),'dependency_or_quiescence_unresolved')
            rejections.append('review_with_active_leases')
            for i in range(3):submit('RELEASE',dict(lease='lease-'+str(i)))
            deny('released_lease_no_read',lambda:selector.legacy(tip,old[0],'lease-0','scalar_read',key,e),'old_lease_binding')
            refuse('REVIEW',dict(basis=root),'autophagy_not_complete')
            rejections.append('review_before_harvest')
            submit('HARVEST',dict(component=component))
            review=submit('REVIEW',dict(basis=root))
            approval=submit('APPROVE',dict(review=review['review']['receipt']))
            stale_tip=tip
            closed=submit('CLOSE',dict(approval=approval['approval']['receipt']))
            ok('quarantine_no_successor_selection',closed['phase']=='QUARANTINE' and not closed['successor_selected'])
            deny('old_tip_rejected',lambda:selector.diagnostic(stale_tip,new,'immediate',keys),'external_checkpoint_mismatch')
            deny('legacy_after_close',lambda:selector.legacy(tip,old[0],'lease-0','scalar_read',key,e),'old_ingress_closed')
            deny('successor_in_quarantine',lambda:selector.successor(tip,new,'immediate',keys),'successor_not_selected')
            # Disable only the obsolete orchestration entrances, not modules
            # required by the successor. Retired identities are profiles, so
            # the retired module/path inventory is empty by construction.
            methods=[(CoordinatorRead,'revalidate'),(CoordinatorRead,'read'),
                     (StreamRead,'revalidate'),(StreamRead,'read'),
                     (selector_module,'observe_now'),(immediate_module,'observe_now')]
            old_methods=[getattr(t,n) for t,n in methods];attempts=[]
            def forbidden(*args,**kwargs):
                attempts.append('old_public_entry');raise RuntimeError('old_public_entry')
            def observation(stable,actual):
                clock[0]+=1
                return dict(basis=root,old_ingress_closed=True,successor_entry=new,
                    successor_checks=dict(expected_cases=len(baseline),passed_cases=len(actual) if stable else 0,
                        summary_status='RUNTIME_CHECK_PASSED' if stable else 'BLOCKED',
                        artifact_sha256=sha(core.seal({'successor_probe':dict(cases=len(actual),sha256=sha(seal(actual)))}))),
                    source_bytes_retained=profile_identities(repo)[2]==source,
                    # R22 fields are scoped to retired module identities.
                    # None are retired here; the call trap is separately checked.
                    old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,
                    post_close_at=clock[0])
            try:
                for t,n in methods:setattr(t,n,forbidden)
                # An explicit negative observation leaves the selector ALERT;
                # no resurrection. Do not pretend a successful diagnostic.
                alert=submit('OBSERVE',dict(observation=observation(False,[])))
                ok('alert_blocks_successor',alert['phase']=='ALERT' and not alert['successor_selected'])
                deny('no_old_resurrection_on_alert',lambda:selector.legacy(tip,old[2],'lease-2','immediate',keys),'old_ingress_closed')
                deny('no_successor_on_alert',lambda:selector.successor(tip,new,'immediate',keys),'successor_not_selected')
                refuse('GRAVE',dict(observation=alert['observations'][-1]['receipt']),'stable_observation_required')
                rejections.append('grave_on_alert')
                observed=probe(lambda op,*args:selector.diagnostic(tip,new,op,*args),keys,a)
                need(observed==baseline and not attempts,'post_close_exact_probe')
                o=observation(True,observed)
                need(o['successor_checks']['artifact_sha256']==b['diagnostic_image_sha256'],'diagnostic_image')
                stable=submit('OBSERVE',dict(observation=o))
                ok('post_close_real_successor_probe',stable['phase']=='OBSERVED' and stable['successor_selected']
                   and len(observed)==len(baseline) and not attempts)
                ok('retired_public_entry_calls_zero',not attempts)
                deny('wrong_successor_identity',lambda:selector.successor(tip,old[0],'scalar_validate',key),'successor_profile')
                ok('successor_selected_without_authority',store.select_successor(new)==dict(entry=new,authority_granted=False,execution_permission=False))
                grave=submit('GRAVE',dict(observation=stable['observations'][-1]['receipt']))
                ok('three_profiles_graved',grave['phase']=='GRAVE' and grave['memorial']['retired']==old and
                   grave['memorial']['prior_retired']==b['prior_retired'] and grave['memorial']['read_only'] and
                   grave['memorial']['non_resurrection'] and not grave['memorial']['repository_deleted'] and
                   not grave['memorial']['old_authority_transferred'])
                for i,item in enumerate(old):
                    deny('grave_legacy_'+item['contract'],lambda item=item,i=i:selector.legacy(tip,item,'lease-'+str(i),item['operations'][0],key),'old_ingress_closed')
                    refuse('LEASE',dict(lease='grave-'+str(i),module=item),'old_ingress_closed')
                rejections.append('grave_new_leases')
                deny('diagnostic_after_grave',lambda:selector.diagnostic(tip,new,'immediate',keys),'diagnostic_not_available')
                final=probe(lambda op,*args:selector.successor(tip,new,op,*args),keys,a)
                ok('grave_successor_exact_all_roots',final==baseline and not attempts)
                # Current policy changes remain effective after profile death.
                with c.reader.pin() as rows:q=validate_history(domain,rows)
                c.submit(c.prepare(q['contexts'],[target]));p.synchronize(c.reader)
                deny('old_epoch_after_grave',lambda:selector.successor(tip,new,'batch_read',bundle),'stale_checkpoint_evidence')
                v=selector.successor(tip,new,'immediate',keys)
                ok('new_revocation_after_grave',len(v[2])==17 and len(v[1])==8 and not v[3])
                deny('revoked_scalar_after_grave',lambda:selector.successor(tip,new,'scalar_validate',key),'revoked_dependency')
                # Read-only replay and restart with externally retained tip.
                archive=r22.archive(store);memorial=store.memorial()
                reopened=core.Ledger(dbpath,b,ks,lambda:clock[0],expected_basis=root)
                need(reopened.view(expected_tip=tip)['state']==grave,'restart_state')
                rec=dict(mode='new',basis=b,policy=store.policy,keyprefix=prefix,
                         raw=archive,tip=tip,memorial=memorial,archive_sha256=sha(archive),rows=len(archive.splitlines()))
                ok('terminal_archive_replay_and_restart',r22.restore(rec)['state']==grave)
                for raw,sig in receipts:
                    need(reopened.submit(raw,sig)['status']=='REPLAYED','one_time_receipt')
                ok('receipt_replay_no_new_rows',r22.archive(reopened)==archive)
                # Copy a valid prefix, then verify exact current external tip.
                backup=tmp/'prefix.sqlite';shutil.copyfile(dbpath,backup)
                with closing(sqlite3.connect(backup)) as db:
                    db.execute('DROP TRIGGER no_delete_journal')
                    db.execute('DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)');db.commit()
                rolled=core.Ledger(backup,b,ks,lambda:clock[0],expected_basis=root)
                broken=ScopedSelector(rolled,auth,paths,p,c,old,new)
                deny('valid_prefix_rollback',lambda:broken.successor(tip,new,'immediate',keys),'external_checkpoint_mismatch')
                # A valid old profile can still be called directly by a
                # trusted process outside this selector after restoring the
                # test hooks. This is not global revocation or source death.
            finally:
                for (t,n),v in zip(methods,old_methods):setattr(t,n,v)
            ok('source_dependencies_retained',profile_identities(repo)[2]==source and not attempts and
               original=={k:sha(v.read_bytes()) for k,v in paths.items()})
            raw=CoordinatorRead(auth,paths,p,c).revalidate(safe)
            ok('raw_old_route_outside_selector_obstruction',not raw.inner.inner.inner.authority)
            # Preserve actual signed archive, not only a terminal label.
            out.mkdir(parents=True,exist_ok=True)
            files={'basis.json':core.seal(b)+b'\n','journal.jsonl':archive,
                   'memorial.json':core.seal(memorial)+b'\n',
                   'probe.json':seal(observed)+b'\n'}
            for name,raw in files.items():(out/name).write_bytes(raw)
            meta=dict(policy=store.policy,basis_sha256=root,terminal_tip=tip,archive_sha256=sha(archive),
                      keyprefix=prefix,rows=rec['rows'],member_sha256={n:sha(raw) for n,raw in files.items()})
            (out/'archive-identity.json').write_bytes(seal(meta)+b'\n')
    return dict(status='R42_SCOPED_PROFILE_GRAVE_PASS',prior_r41_exact=True,roots=25,histories=7,
        ancestor_rows=92,causal_nodes=99,generation=5,retired_profiles=3,successor_operations=5,
        post_close_probe_cases=len(baseline),checks=checks,rejections=rejections,
        lifecycle=meta,phases=['ACTIVE','FADE','QUARANTINE','ALERT','OBSERVED','GRAVE'],
        scoped_profile_grave=True,source_retirement=False,global_old_route_revocation=False,
        total_trust_reset_counterexample=prior['total_trust_reset_counterexample'],
        raw_old_route_obstruction=True,retired_module_count=0,retired_public_entry_calls=len(attempts),
        production_authority=False,formal_python_refinement=False,
        global_atomic_delivery=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:5]))).decode())
