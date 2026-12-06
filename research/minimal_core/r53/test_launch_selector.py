"""R53 scope-specific lifecycle handover of four old launch profiles."""
from pathlib import Path
from contextlib import closing
import json,sqlite3,sys,tempfile,shutil
from launch_selector import (Selector,certified_inputs,identities,execute_case,
    MODES,TIP,GraveArchive,r22,core,need,seal,sha,common,PIN,RESULT)
from terminal_read import AuthenticatedArchive
from monotone_read import domain_for
from test_scoped_selector import capture

def run(repo,r21,r23,r42,r52,out):
    auth=AuthenticatedArchive(repo,r21,r23);a=auth.archive;domain=domain_for(a)
    archive=GraveArchive.load(r42);profile,probe=archive.verify(repo,TIP);profile=profile['sha256']
    data,last,ev=certified_inputs(repo,r52,domain,profile)
    lines=data['continuation.jsonl'].splitlines()
    transcripts={1:(b'\n'.join(lines[:2])+b'\n',sha(lines[1])),20:(data['continuation.jsonl'],last['transcript_tip'])}
    inputs=(repo,r21,r23,r42)
    checks=[];rejections=[]
    def ok(n,v):need(v,'test:'+n);checks.append(n)
    def deny(n,fn,why):
        v=capture(fn);need(v[0]=='error' and why in v[2],'wrong_refusal:'+n+':'+str(v[:3]));rejections.append(n)
    old,new,source=identities(repo)
    meta=json.loads(archive.identity);mem=json.loads(archive.memorial)
    ancestor=dict(mode='new',basis=json.loads(archive.basis),policy=meta['policy'],keyprefix=meta['keyprefix'],
        raw=archive.journal,tip=meta['terminal_tip'],memorial=mem,archive_sha256=meta['archive_sha256'],rows=meta['rows'])
    ok('actual_R42_ancestor_and_R52_inputs',r22.restore(ancestor)['state']['phase']=='GRAVE' and
       mem['generation']==5 and len(data)==5 and len(lines)==28 and last['incarnations']==20)
    with tempfile.TemporaryDirectory(prefix='r53-fixture-') as tmp:
        tmp=Path(tmp)
        baseline=[]
        for inc in (1,20):
            raw,tip=transcripts[inc]
            for mode in MODES:baseline.append(execute_case(inputs,a,domain,profile,raw,tip,mode,True,probe))
        ok('eight_legacy_baselines',len(baseline)==8 and [v['allowed'] for v in baseline]==[25]*4+[0]*4)
        diag=dict(launch_comparison=dict(cases=len(baseline),sha256=sha(seal(baseline))))
        component=dict(kind='common_service_ingress',source=old,target=new,
            prior_independent_result=RESULT,prior_evidence_blob=PIN,retained_dependency_sources=source,
            old_authority_transferred=False,activation_granted=False)
        component['component_id']=sha(seal(component))
        records={**auth.records,'r42-independent-g5':ancestor}
        b=r22.make_basis(tmp,6,mem['lineage_id'],ancestor,old,new,records,[component])
        b.update(diagnostic_image=diag,diagnostic_expected_cases=8,diagnostic_image_sha256=sha(core.seal(diag)),
                 old_schema_equivalence='R52_SCOPED_20_PLUS_8_AND_R53_8_ONLY',
                 coverage={'archive_replay_rows':sum(x['rows'] for x in records.values()),
                           'R52_common_boots':20,'R52_legacy_comparisons':8,'R53_post_close_cases':8})
        b['historical_evidence']['r52-independent']=dict(result_sha256=RESULT,evidence_blob=PIN,
            artifact_sha256=ev['independent']['artifact']['sha256'])
        root=sha(core.seal(b));clock=[600];prefix='r53 stopped-service fixture generation 6 '
        ks=r22.keys(prefix);dbpath=tmp/'selector.sqlite'
        store=core.Ledger(dbpath,b,ks,lambda:clock[0],expected_basis=root)
        tip=root;receipts=[]
        def submit(op,d):
            nonlocal tip
            clock[0]+=1;raw=store.request(op,d,clock[0]+100)
            need(json.loads(raw)['parent']==tip,'retained_tip_before_submit')
            sig=core.tag(ks[core.ROLES[op]],raw);res=store.submit(raw,sig)
            need(res['status']=='COMMITTED','commit')
            tip=res['tip'];receipts.append((raw,sig));return res['state']
        def refuse(name,op,d,why):
            raw=store.request(op,d,clock[0]+100);sig=core.tag(ks[core.ROLES[op]],raw)
            deny(name,lambda:store.submit(raw,sig),why)
            need(store.view(expected_tip=tip)['tip']==tip,'refusal_changed_tip')
        selector=Selector(store,old,new,inputs,a,domain,profile,transcripts,probe)
        deny('successor_before_close',lambda:selector.successor(tip,new,'direct',20),'successor_not_selected')
        deny('old_without_lease',lambda:selector.legacy(tip,old[0],'absent','sequential',1),'old_lease_binding')
        for i,p in enumerate(old):submit('LEASE',dict(lease='lease-'+str(i),module=p))
        deny('wrong_lease_mode',lambda:selector.legacy(tip,old[0],'lease-0','batch',1),'profile_contract')
        deny('wrong_lease_identity',lambda:selector.legacy(tip,old[1],'lease-0','batch',1),'old_lease_binding')
        submit('FADE',{})
        refuse('new_lease_after_fade','LEASE',dict(lease='late',module=old[0]),'old_ingress_closed')
        ok('leased_old_case_can_finish',selector.legacy(tip,old[3],'lease-3','direct',20)==baseline[-1])
        refuse('review_with_leases','REVIEW',dict(basis=root),'dependency_or_quiescence_unresolved')
        for i in range(4):submit('RELEASE',dict(lease='lease-'+str(i)))
        deny('released_lease',lambda:selector.legacy(tip,old[0],'lease-0','sequential',1),'old_lease_binding')
        refuse('review_without_harvest','REVIEW',dict(basis=root),'autophagy_not_complete')
        submit('HARVEST',dict(component=component));review=submit('REVIEW',dict(basis=root))
        approval=submit('APPROVE',dict(review=review['review']['receipt']))
        prev=tip;closed=submit('CLOSE',dict(approval=approval['approval']['receipt']))
        ok('closed_quarantine',closed['phase']=='QUARANTINE' and not closed['successor_selected'])
        deny('stale_lifecycle_tip',lambda:selector.diagnostic(prev,new,'direct',20),'external_checkpoint_mismatch')
        deny('successor_before_observation',lambda:selector.successor(tip,new,'direct',20),'successor_not_selected')
        for i,p in enumerate(old):
            deny('closed_'+p['mode'],lambda i=i,p=p:selector.legacy(tip,p,'lease-'+str(i),p['mode'],20),'old_ingress_closed')
        methods=[(common.batch.BatchWorker,'__init__'),(common.seed.SeedWorker,'__init__'),(common.direct.DirectWorker,'__init__')]
        saved=[getattr(cls,n) for cls,n in methods];attempts=[]
        def forbidden(*args,**kwargs):
            attempts.append('old_worker_entry');raise RuntimeError('old_worker_entry')
        def observation(stable,actual):
            clock[0]+=1
            return dict(basis=root,old_ingress_closed=True,successor_entry=new,
                successor_checks=dict(expected_cases=8,passed_cases=len(actual) if stable else 0,
                    summary_status='RUNTIME_CHECK_PASSED' if stable else 'BLOCKED',
                    artifact_sha256=sha(core.seal(dict(launch_comparison=dict(cases=len(actual),sha256=sha(seal(actual))))))),
                source_bytes_retained=identities(repo)[2]==source,
                old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,post_close_at=clock[0])
        try:
            for cls,n in methods:setattr(cls,n,forbidden)
            # Explicit negative observation, not a fabricated successful case.
            alert=submit('OBSERVE',dict(observation=observation(False,[])))
            ok('alert_preserves_closure',alert['phase']=='ALERT' and not alert['successor_selected'])
            deny('alert_no_successor',lambda:selector.successor(tip,new,'direct',20),'successor_not_selected')
            refuse('alert_no_grave','GRAVE',dict(observation=alert['observations'][-1]['receipt']),'stable_observation_required')
            refuse('alert_no_old_lease','LEASE',dict(lease='resurrect',module=old[0]),'old_ingress_closed')
            deny('wrong_diagnostic_profile',lambda:selector.diagnostic(tip,old[0],'direct',20),'successor_profile')
            deny('unbound_case',lambda:selector.diagnostic(tip,new,'direct',99),'launch_scope')
            actual=[selector.diagnostic(tip,new,mode,inc) for inc in (1,20) for mode in MODES]
            need(actual==baseline and not attempts,'post_close_exact')
            stable=submit('OBSERVE',dict(observation=observation(True,actual)))
            ok('eight_post_close_cases_exact',stable['phase']=='OBSERVED' and stable['successor_selected'])
            need(store.select_successor(new)==dict(entry=new,authority_granted=False,execution_permission=False),'no_authority')
            grave=submit('GRAVE',dict(observation=stable['observations'][-1]['receipt']))
            ok('four_profiles_graved',grave['phase']=='GRAVE' and grave['memorial']['retired']==old and
               grave['memorial']['prior_retired']==b['prior_retired'] and grave['memorial']['read_only'] and
               grave['memorial']['non_resurrection'] and not grave['memorial']['repository_deleted'] and
               not grave['memorial']['old_authority_transferred'])
            for i,p in enumerate(old):
                deny('grave_'+p['mode'],lambda i=i,p=p:selector.legacy(tip,p,'lease-'+str(i),p['mode'],20),'old_ingress_closed')
                refuse('grave_lease_'+p['mode'],'LEASE',dict(lease='grave-'+str(i),module=p),'old_ingress_closed')
            deny('grave_diagnostic_closed',lambda:selector.diagnostic(tip,new,'direct',20),'diagnostic_not_available')
            final=[selector.successor(tip,new,mode,20) for mode in MODES]
            ok('four_post_grave_cases_exact',final==baseline[4:] and not attempts)
        finally:
            for (cls,n),v in zip(methods,saved):setattr(cls,n,v)
        ok('zero_retired_entry_calls_and_sources_retained',not attempts and identities(repo)[2]==source)
        # This deliberately confirms the scoped, not global, boundary.
        unrestricted=execute_case(inputs,a,domain,profile,*transcripts[20],'direct',True,probe)
        ok('trusted_owner_raw_old_route_obstruction',unrestricted==baseline[-1])
        raw=r22.archive(store);memorial=store.memorial()
        reopened=core.Ledger(dbpath,b,ks,lambda:clock[0],expected_basis=root)
        need(reopened.view(expected_tip=tip)['state']==grave,'restart_state')
        rec=dict(mode='new',basis=b,policy=store.policy,keyprefix=prefix,raw=raw,tip=tip,memorial=memorial,
                 archive_sha256=sha(raw),rows=len(raw.splitlines()))
        ok('terminal_replay_and_restart',r22.restore(rec)['state']==grave)
        for env in receipts:need(reopened.submit(*env)['status']=='REPLAYED','one_time_receipt')
        ok('receipt_replay_no_append',r22.archive(reopened)==raw)
        rollback=tmp/'rollback.sqlite';shutil.copyfile(dbpath,rollback)
        with closing(sqlite3.connect(rollback)) as db:
            db.execute('DROP TRIGGER no_delete_journal')
            db.execute('DELETE FROM journal WHERE seq=(SELECT MAX(seq) FROM journal)');db.commit()
        rolled=core.Ledger(rollback,b,ks,lambda:clock[0],expected_basis=root)
        deny('valid_prefix_rollback',lambda:rolled.view(expected_tip=tip),'external_checkpoint_mismatch')
        out.mkdir(parents=True,exist_ok=True)
        payloads={'basis.json':core.seal(b)+b'\n','journal.jsonl':raw,'memorial.json':core.seal(memorial)+b'\n',
                  'comparison.json':seal(dict(baseline=baseline,post_close=actual,post_grave=final))+b'\n'}
        for name,raw in payloads.items():(out/name).write_bytes(raw)
        archive_identity=dict(policy=store.policy,basis_sha256=root,terminal_tip=tip,
            archive_sha256=rec['archive_sha256'],keyprefix=prefix,rows=rec['rows'],
            member_sha256={n:sha(v) for n,v in payloads.items()})
        (out/'archive-identity.json').write_bytes(seal(archive_identity)+b'\n')
    return dict(status='R53_SCOPED_LAUNCH_GRAVE_PASS',prior_r52_certified_inputs=True,
        roots=25,histories=7,journal_rows=92,causal_nodes=99,lifecycle_generation=6,
        retired_profiles=4,retired_modules=0,successor_modes=list(MODES),post_close_cases=8,
        post_grave_cases=4,retired_entry_calls=len(attempts),checks=checks,rejections=rejections,
        lifecycle=archive_identity,scoped_profile_grave=True,prior_nested_runtime_replayed=False,
        raw_old_route_obstruction=True,total_trust_reset_counterexample=True,source_retirement=False,
        global_old_route_revocation=False,production_authority=False,execution_permission=False,
        formal_python_refinement=False,lean_executed=False)
if __name__=='__main__':
    print(seal(run(*map(Path,sys.argv[1:7]))).decode())
