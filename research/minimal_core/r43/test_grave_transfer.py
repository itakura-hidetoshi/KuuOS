"""R43 actual archived GRAVE and bounded R37 capability invalidation."""
from dataclasses import replace
from pathlib import Path
import json,shutil,sys,tempfile
from grave_transfer import GraveArchive,activate,TIP,RESULT,need,sha,seal
from scoped_selector import ScopedSelector,profile_identities
from test_scoped_selector import probe,capture
from read_kernel import ReadKernel
from coordinator_transfer import CoordinatorFence,CoordinatorRead
from stream_read import StreamRead
from shared_read import SharedRead
from immediate_observation import observe_now
from monotone_read import Projection,domain_for,validate_history
from terminal_read import AuthenticatedArchive,provision_research_copy,NEW_LABELS,core,r22

def reterm(x,before,after):
    # Only replace the explicitly identified evidence term field.
    if type(x) is dict:
        result={}
        for k,v in x.items():
            if k=='term':
                need(v==before,'unexpected_probe_term');result[k]=after
            else:result[k]=reterm(v,before,after)
        return result
    if type(x) is list:return [reterm(v,before,after) for v in x]
    return x

def run(repo,r21,r23,r42):
    archive=GraveArchive.load(r42);profile,archived_probe=archive.verify(repo,TIP)
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    keys=tuple(sorted(a.inventory()));checks=[];rejections=[]
    def ok(name,v):
        need(v,'test:'+name);checks.append(name)
    def deny(name,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+name+':'+str(v[:3]))
        rejections.append(name)
    def pin(c):
        with c.reader.pin() as rows:return tuple(rows)
    old,new,source=profile_identities(repo)
    ok('actual_independent_grave_replayed',profile==new and len(archived_probe)==58 and len(archive.journal.splitlines())==14)
    with tempfile.TemporaryDirectory(prefix='r43-fixture-') as tmp:
        tmp=Path(tmp)
        paths={k:provision_research_copy(tmp/(k+'.sqlite'),auth.records[k]) for k in NEW_LABELS}
        originals={k:sha(v.read_bytes()) for k,v in paths.items()}
        p=Projection.provision(tmp/'projection.sqlite',domain)
        genesis=tmp/'genesis.sqlite';shutil.copyfile(p.path,genesis)
        label='r22-independent-g3';key=label+'/memorial';safe='r18-initial/memorial';target=label+':0'
        with CoordinatorFence(domain) as fence:
            c=fence.controller();scalar=CoordinatorRead(auth,paths,p,c)
            shared=SharedRead(auth,paths,p,c);stream=StreamRead(auth,paths,p,c)
            raw_kernel=ReadKernel(auth,paths,p,c);term,state=c.checkpoint()
            baseline=probe(lambda op,*args:getattr(raw_kernel,op)(*args),keys,a)
            ok('archived_58_case_probe_exact',baseline==archived_probe)
            e=scalar.revalidate(key);bundle,_=stream.revalidate(keys)
            ok('old_raw_route_obstruction_reproduced',scalar.read(key,e)==a.restore(key) and len(stream.read(bundle)[0])==25)
            history=pin(c);roster=fence._group.membership_tip
            old_reader=c.reader
            q=validate_history(domain,history);req=c.prepare(q['contexts'],[target])
            # Actual terminal lifecycle restored into a disposable store,
            # only to reproduce the old selector's existing closed state.
            b=json.loads(archive.basis);meta=json.loads(archive.identity)
            store=core.Ledger(tmp/'grave.sqlite',b,r22.keys(meta['keyprefix']),lambda:1000,expected_basis=meta['basis_sha256'])
            rows=[json.loads(x) for x in archive.journal.splitlines()]
            with store.tx() as db:
                db.executemany('INSERT INTO journal VALUES(?,?,?,?,?,?)',
                    [(x['seq'],x['ref'],core.seal(x['body']),x['tag'],x['accepted_at'],x['acceptance_tag']) for x in rows])
            need(store.view(expected_tip=TIP)['state']['phase']=='GRAVE','restored_lifecycle')
            sel=ScopedSelector(store,auth,paths,p,c,old,new)
            deny('old_selector_already_graved',lambda:sel.legacy(TIP,old[0],'lease-0','scalar_validate',key),'old_ingress_closed')
            def activate_with(ar=archive,tip=TIP,te=term,st=state,**kw):
                return activate(repo,ar,tip,auth,paths,p,c,te,st,**kw)
            deny('wrong_external_tip',lambda:activate_with(tip='0'*64),'grave_tip_mismatch')
            for field in ('basis','journal','memorial','probe','identity'):
                ar=replace(archive,**{field:getattr(archive,field)+b' '})
                deny('tampered_'+field,lambda ar=ar:activate_with(ar=ar),'grave_member:')
            deny('stale_transfer_term',lambda:activate_with(te='0'*64),'stale_coordinator_tip')
            deny('stale_transfer_state',lambda:activate_with(st='0'*64),'stale_transfer_state')
            deny('interrupted_transfer',lambda:activate_with(fixture_interrupt=True),'injected_transfer_interruption')
            ok('failed_transfer_nonmutation',c.checkpoint()==(term,state) and scalar.read(key,e)==a.restore(key) and pin(c)==history)
            # A pinned old read refuses a nested transfer; no competing new
            # authority is issued.
            with c.reader.pin():
                deny('transfer_during_pin',activate_with,'fence_busy')
            successor,port=activate_with()
            fresh_term,fresh_state=successor.checkpoint()
            ok('existing_fence_exact_handover',fresh_term!=term and fresh_state==state and
                pin(successor)==history and fence._group.membership_tip==roster and
                port.archive_tip==TIP and port.profile_sha==profile['sha256'])
            ok('handover_archive_binding',fence.name=='r43:'+sha(seal([TIP,profile['sha256'],term,state])) and port.transfer_term==fresh_term)
            # These are the actual OLD objects captured before transfer, not
            # merely names removed from the selector.
            for name,fn in [
                ('captured_scalar_validate',lambda:scalar.revalidate(key)),
                ('captured_scalar_read',lambda:scalar.read(key,e)),
                ('captured_shared_validate',lambda:shared.revalidate(keys)),
                ('captured_shared_read',lambda:shared.read(bundle)),
                ('captured_stream_validate',lambda:stream.revalidate(keys)),
                ('captured_stream_read',lambda:stream.read(bundle)),
                ('captured_immediate',lambda:observe_now(stream,keys)),
                ('captured_kernel_validate',lambda:raw_kernel.scalar_validate(key)),
                ('captured_kernel_read',lambda:raw_kernel.batch_read(bundle)),
                ('captured_selector_successor',lambda:sel.successor(TIP,new,'scalar_validate',key)),
                ('captured_controller',c.checkpoint),
                ('captured_writer',lambda:c.submit(req))]:
                deny(name,fn,'inactive_coordinator')
            deny('captured_reader',lambda:p.synchronize(old_reader),'inactive_coordinator')
            deny('transfer_replay_old_capability',activate_with,'inactive_coordinator')
            deny('old_scalar_evidence_new_port',lambda:port.call('scalar_read',key,e),'stale_coordinator_evidence')
            deny('old_batch_evidence_new_port',lambda:port.call('batch_read',bundle),'stale_coordinator_evidence')
            deny('old_update_new_controller',lambda:successor.submit(req),'stale_coordinator_request')
            deny('non_read_operation',lambda:port.call('submit',req),'successor_operation')
            actual=probe(port.call,keys,a)
            ok('all_58_contracts_transported_exactly',actual==reterm(archived_probe,term,fresh_term))
            # R41 remains the implementation of every read; revocation
            # still changes both actual admissibility and evidence epoch.
            new_bundle,_=port.call('batch_validate',keys)
            successor.submit(successor.prepare(q['contexts'],[target]));p.synchronize(successor.reader)
            deny('new_revocation_invalidates_bundle',lambda:port.call('batch_read',new_bundle),'stale_checkpoint_evidence')
            deny('revoked_root',lambda:port.call('scalar_validate',key),'revoked_dependency')
            current=port.call('immediate',keys)
            ok('policy_continuity_17_8',len(current[2])==17 and len(current[1])==8 and not current[3])
            # The fixture owner can still obtain a new token and construct
            # old orchestration on it. The raw-code obstruction is retained.
            owner_route=CoordinatorRead(auth,paths,p,successor)
            ok('owner_reissue_obstruction_retained',owner_route.revalidate(safe)==port.call('scalar_validate',safe))
            ok('historical_grave_unchanged',store.view(expected_tip=TIP)['state']['phase']=='GRAVE' and
                r22.archive(store)==archive.journal and archive.verify(repo,TIP)[0]==profile)
            ok('original_source_and_journal_bytes_preserved',profile_identities(repo)[2]==source and
                originals=={k:sha(v.read_bytes()) for k,v in paths.items()})
            final_term=successor.checkpoint()[0]
        deny('closed_successor_port',lambda:port.call('scalar_validate',safe),'inactive_coordinator')
        # All trust reset remains a counterexample, not a recovery path.
        reset=tmp/'reset.sqlite';shutil.copyfile(genesis,reset)
        with CoordinatorFence(domain) as replacement:
            old=StreamRead(auth,paths,Projection(reset,domain),replacement.controller())
            accepted,refused=old.read(bundle)
            ok('total_trust_reset_retained',len(accepted)==25 and not refused)
    return dict(status='R43_SCOPED_GRAVE_TRANSFER_PASS',prior_r42_replayed=True,roots=25,histories=7,
        causal_nodes=99,archive_rows=14,retired_profiles=3,transported_cases=58,
        captured_endpoints_refused=13,checks=checks,rejections=rejections,
        lifecycle_tip=TIP,final_coordinator_term=final_term,existing_fence_reused=True,
        old_capability_invalidated=True,owner_reissue_obstruction=True,total_trust_reset_counterexample=True,
        source_retirement=False,global_old_route_revocation=False,production_authority=False,
        durable_fence_authority=False,formal_python_refinement=False,global_atomic_delivery=False,lean_executed=False)

if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:5]))).decode())
