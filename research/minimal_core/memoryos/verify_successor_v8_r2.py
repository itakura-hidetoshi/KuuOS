"""V8 R2: new g7 lifecycle and actual distinct R37 research credential.

No original R53 profile is impersonated. R55/R56 new-profile transport
and recovery are separate obligations; R1 evidence remains immutable.
"""
import json,sys,tempfile
from pathlib import Path
from unittest.mock import patch
from collections import Counter
from .inputs import HERE,CORE,blob,h,seal,need
from . import successor_profile as sp,verify_launch_bridge_v8 as v8
from . import verify_launch_bridge_v8_independent as v8i,verify_selective as v1
from . import verify_trace_index_v4 as v4
from coordinator_transfer import CoordinatorFence
from test_scoped_selector import capture
r53=sp.r53;r22=sp.r22;core=sp.core
PRE=HERE/'evidence/adaptive-v8-r1-independent'
MANIFEST_PIN='b508fb30f6bda4dc60f83a1cbeb7a674585bfff7'
R1_RECEIPT='f0b80ac7a57eb965c17706bc216ea3030563c2ca'
R1_RESULT='aa6970ed2c1cd8efd93add4286402044ed58886b31865bb9d300c79340a33703'
def read(p):return json.loads(Path(p).read_bytes())
def raw(x):return seal(x)+b'\n'
def write(p,x):Path(p).write_bytes(raw(x))
def verify_prior():
    v8i.verify_prior()
    need(blob(PRE/'receipt.json')==R1_RECEIPT,'v8_independent_receipt')
    rec=read(PRE/'receipt.json')
    need(rec['tested_head']=='fced08bff1dc142b4ea5a45ed3327393f1b1b4a3' and rec['status']=='SCOPED_ADAPTIVE_V8_R1_INDEPENDENT_PASS','v8_independent_identity')
    actual={str(p.relative_to(PRE)):h(p.read_bytes()) for p in PRE.rglob('*') if p.is_file() and p.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==278 and actual['result.json']==R1_RESULT,'v8_independent_bytes')
    for n in (53,54,55,56):v8.replay_hashes(n,PRE/'recovered'/f'r{n}'/'replay')
    entry=sp.identity(MANIFEST_PIN)
    return rec,entry
def run(out):
    out=Path(out);out.mkdir(parents=True,exist_ok=False)
    rec,new=verify_prior();checks=[];denials=[]
    def ok(label,value):need(value,'check:'+label);checks.append(label)
    def deny(label,fn,why):
        v4.refuse(fn,why);denials.append(label)
    b,pin,pins,inv=v1.inputs();repo=HERE.parents[2]
    r21=HERE/'data/r21';r42=HERE/'data/r42/normal-archive';r52=HERE/'evidence/adaptive-v2/r52-replay'
    old53=PRE/'recovered/r53/replay';old54=PRE/'recovered/r54/replay'
    v8.replay_hashes(52,r52)
    with tempfile.TemporaryDirectory(prefix='v8-r2-') as tmp:
        tmp=Path(tmp);r23=v1.make_directory(tmp/'r23',b,pin,pins,inv)
        inputs=(repo,r21,r23,r42)
        d,a,domain,profile,probe,transcripts,old,previous,source=v8.bridge.r55.setup(repo,r21,r23,r42,r52,old53,old54)
        baseline=d['comparisons.json']
        ok('new_profile_distinct',new['sha256']!=previous['sha256'] and new['path']!=previous['path'] and new['authority_granted'] is False and new['execution_permission'] is False)
        deny('wrong_manifest_pin',lambda:sp.identity('0'*40),'successor_manifest_pin')
        deny('missing_manifest',lambda:sp.identity(MANIFEST_PIN,tmp/'absent'),'NO_DATA:successor_manifest')
        changed=tmp/'tampered.json';changed.write_bytes(sp.MANIFEST.read_bytes()+b' ')
        deny('changed_manifest',lambda:sp.identity(MANIFEST_PIN,changed),'successor_manifest_pin')
        linked=tmp/'linked.json';linked.symlink_to(sp.MANIFEST)
        deny('symlink_manifest',lambda:sp.identity(MANIFEST_PIN,linked),'NO_DATA:successor_manifest')
        meta=read(old53/'archive-identity.json');mem=read(old53/'memorial.json')
        ancestor=dict(mode='new',basis=read(old53/'basis.json'),policy=meta['policy'],keyprefix=meta['keyprefix'],raw=(old53/'journal.jsonl').read_bytes(),tip=meta['terminal_tip'],memorial=mem,archive_sha256=meta['archive_sha256'],rows=meta['rows'])
        ok('actual_g6_ancestor',r22.restore(ancestor)['state']['phase']=='GRAVE' and mem['generation']==6 and ancestor['basis']['successor_entries']==[previous])
        auth=v8.bridge.r55.AuthenticatedArchive(repo,r21,r23)
        records={**auth.records,'r53-independent-g6':ancestor}
        component=dict(kind='reuse_hierarchical_execution_under_new_profile',source=[previous],target=new,prior_independent_result=R1_RESULT,prior_evidence_blob=R1_RECEIPT,old_authority_transferred=False,activation_granted=False)
        component['component_id']=h(seal(component))
        basis=r22.make_basis(tmp,7,mem['lineage_id'],ancestor,[previous],new,records,[component])
        diag=dict(launch_comparison=dict(cases=8,sha256=h(seal(baseline))))
        basis.update(diagnostic_expected_cases=8,diagnostic_image=diag,diagnostic_image_sha256=h(core.seal(diag)),old_schema_equivalence='R53-R56_V8_R1_SCOPED_DIFFERENTIAL_ONLY',coverage={'archive_replay_rows':sum(r['rows'] for r in records.values()),'historical_shadow_launches':40,'new_diagnostic_cases':8})
        basis['historical_evidence']['adaptive-v8-r1-independent']=dict(result_sha256=R1_RESULT,evidence_blob=R1_RECEIPT)
        root=h(core.seal(basis));clock=[700];prefix='adaptive v8 R2 fixture generation 7 '
        ks=r22.keys(prefix);path=tmp/'g7.sqlite';store=core.Ledger(path,basis,ks,lambda:clock[0],expected_basis=root)
        tip=root;submitted=[]
        def submit(op,data):
            nonlocal tip
            clock[0]+=1;wire=store.request(op,data,clock[0]+100);sig=core.tag(ks[core.ROLES[op]],wire)
            need(json.loads(wire)['parent']==tip,'retained_parent')
            q=store.submit(wire,sig);need(q['status']=='COMMITTED','lifecycle_commit:'+op)
            tip=q['tip'];submitted.append((wire,sig))
            return q['state']
        def reject_event(label,op,data,why):
            wire=store.request(op,data,clock[0]+100);sig=core.tag(ks[core.ROLES[op]],wire)
            deny(label,lambda:store.submit(wire,sig),why)
            need(store.view(expected_tip=tip)['tip']==tip,'refusal_mutation')
        gate=sp.Gate(store,MANIFEST_PIN,inputs,a,domain,profile,transcripts,probe,baseline,out/'workers')
        deny('before_close_diagnostic',lambda:gate.diagnostic(tip,new,'direct',1),'diagnostic_not_available')
        deny('before_selection',lambda:store.select_successor(new),'successor_not_selected')
        deny('wrong_ancestor_tip',lambda:gate.diagnostic(ancestor['tip'],new,'direct',1),'external_checkpoint_mismatch')
        prior_receipt=json.loads(ancestor['raw'].splitlines()[-1])
        deny('old_lifecycle_receipt',lambda:store.submit(core.seal(prior_receipt['body']),prior_receipt['tag']),'receipt_scope')
        reject_event('ancestor_lease','LEASE',dict(lease='ancestor',module=old[0]),'old_ingress_closed')
        submit('LEASE',dict(lease='old-common-lease',module=previous));submit('FADE',{})
        reject_event('new_lease_after_fade','LEASE',dict(lease='late',module=previous),'old_ingress_closed')
        reject_event('review_before_release','REVIEW',dict(basis=root),'dependency_or_quiescence_unresolved')
        # Only this retained fixture lease permits the old comparison case.
        with gate.state(tip) as s:
            need(s['phase']=='FADE' and s['leases']['old-common-lease']==previous,'leased_old_case')
            leased=r53.execute_case(inputs,a,domain,profile,*transcripts[20],'direct',False,probe)
        ok('leased_old_case_exact',leased==baseline[-1])
        submit('RELEASE',dict(lease='old-common-lease'))
        reject_event('review_before_harvest','REVIEW',dict(basis=root),'autophagy_not_complete')
        submit('HARVEST',dict(component=component))
        review=submit('REVIEW',dict(basis=root))
        approve=submit('APPROVE',dict(review=review['review']['receipt']))
        preclose=tip;closed=submit('CLOSE',dict(approval=approve['approval']['receipt']))
        ok('quarantine',closed['phase']=='QUARANTINE' and not closed['successor_selected'])
        deny('stale_lifecycle_tip',lambda:gate.diagnostic(preclose,new,'direct',1),'external_checkpoint_mismatch')
        deny('old_profile_diagnostic',lambda:gate.diagnostic(tip,previous,'direct',1),'successor_profile')
        deny('new_before_observation',lambda:store.select_successor(new),'successor_not_selected')
        with CoordinatorFence(domain,name='adaptive-v8-r2-fixture-owner') as fence:
            former=fence.controller();term,image=former.checkpoint();old_read=former.reader
            deny('before_grave_transfer',lambda:gate.activate(tip,former,term,image),'new_grave_not_selected')
            def observation(actual,stable):
                clock[0]+=1
                return dict(basis=root,old_ingress_closed=True,successor_entry=new,successor_checks=dict(expected_cases=8,passed_cases=len(actual) if stable else 0,summary_status='RUNTIME_CHECK_PASSED' if stable else 'BLOCKED',artifact_sha256=h(core.seal(dict(launch_comparison=dict(cases=len(actual),sha256=h(seal(actual))))))),source_bytes_retained=sp.identity(MANIFEST_PIN)==new,old_module_imports=0,old_search_paths=0,forbidden_import_attempts=0,post_close_at=clock[0])
            alert=submit('OBSERVE',dict(observation=observation([],False)))
            ok('alert_no_resurrection',alert['phase']=='ALERT' and not alert['successor_selected'])
            reject_event('alert_grave','GRAVE',dict(observation=alert['observations'][-1]['receipt']),'stable_observation_required')
            attempts=[]
            def forbidden(*a,**kw):attempts.append('retired');raise RuntimeError('retired_entry')
            # Logical launch profiles, not deletion of their shared sources.
            with patch.object(r53.common.CommonWorker,'__init__',forbidden):
                actual=[gate.diagnostic(tip,new,mode,inc) for inc in (1,20) for mode in sp.MODES]
                ok('eight_diagnostics_exact',actual==baseline and not attempts)
                observed=submit('OBSERVE',dict(observation=observation(actual,True)))
                ok('new_selected_without_authority',observed['phase']=='OBSERVED' and store.select_successor(new)==dict(entry=new,authority_granted=False,execution_permission=False))
                grave=submit('GRAVE',dict(observation=observed['observations'][-1]['receipt']))
                memorial=store.memorial();grave_tip=tip
                ok('g7_grave_inherited',grave['phase']=='GRAVE' and memorial['retired']==[previous] and memorial['prior_retired']==basis['prior_retired'] and memorial['ancestor_memorial']==mem and not memorial['old_authority_transferred'] and not memorial['repository_deleted'])
                reject_event('grave_old_lease','LEASE',dict(lease='resurrect',module=previous),'old_ingress_closed')
                deny('old_profile_select',lambda:store.select_successor(previous),'entry_not_in_successor_profile')
                deny('post_grave_diagnostic',lambda:gate.diagnostic(tip,new,'direct',1),'diagnostic_not_available')
                deny('old_grave_cannot_activate',lambda:gate.activate(ancestor['tip'],former,term,image),'external_checkpoint_mismatch')
                deny('before_transfer_launch',lambda:gate.launch(tip,former,term,new,'direct',1),'new_transfer_missing')
                deny('historical_transfer_term',lambda:gate.activate(tip,former,v8.bridge.r55.TERM,image),'stale_coordinator_tip')
                deny('wrong_state',lambda:gate.activate(tip,former,term,'0'*64),'stale_transfer_state')
                deny('interrupted_transfer',lambda:gate.activate(tip,former,term,image,fixture_interrupt=True),'injected_transfer_interruption')
                ok('failed_transfer_unchanged',former.checkpoint()==(term,image) and len(fence.records)==1)
                current=gate.activate(tip,former,term,image);newterm,state=current.checkpoint()
                ok('fresh_transfer_bound',newterm not in (term,v8.bridge.r55.TERM) and state==image and len(fence.records)==2 and fence.name==sp.transfer_name(new,tip,term,image))
                deny('former_checkpoint',former.checkpoint,'inactive_coordinator')
                def pin_old():
                    with old_read.pin():return True
                deny('former_read',pin_old,'inactive_coordinator')
                deny('former_launch',lambda:gate.launch(tip,former,newterm,new,'direct',1),'inactive_coordinator')
                deny('former_retransfer',lambda:gate.activate(tip,former,term,image),'inactive_coordinator')
                deny('stale_term',lambda:gate.launch(tip,current,term,new,'direct',1),'launch_term_mismatch')
                deny('old_r54_term',lambda:gate.launch(tip,current,v8.bridge.r55.TERM,new,'direct',1),'launch_term_mismatch')
                for i,entry in enumerate([previous]+old):
                    deny('retired_profile_'+str(i),lambda entry=entry:gate.launch(tip,current,newterm,entry,'direct',1),'launch_profile_retired_or_unknown')
                deny('unknown_mode',lambda:gate.launch(tip,current,newterm,new,'other',1),'launch_scope')
                deny('boolean_incarnation',lambda:gate.launch(tip,current,newterm,new,'direct',True),'launch_scope')
                deny('unbound_incarnation',lambda:gate.launch(tip,current,newterm,new,'direct',8),'launch_scope')
                accepted=[gate.launch(tip,current,newterm,new,mode,inc) for inc in (1,20) for mode in sp.MODES]
                ok('eight_credentialed_launches_exact',accepted==baseline and gate.calls==16 and not attempts)
                ok('retained_transfer_state',current.checkpoint()==(newterm,image) and len(fence.records)==2)
                transfer=[json.loads(x) for x in fence.records]
            deny('closed_legacy_identity',lambda:current.handover('adaptive-v8-r2-fixture-owner',newterm,image),'coordinator_identity')
        deny('closed_fence',lambda:gate.launch(tip,current,newterm,new,'direct',1),'inactive_coordinator')
        # Explicitly retain the raw-host obstruction; not an authorization.
        obstruction=r53.execute_case(inputs,a,domain,profile,*transcripts[20],'direct',False,probe)
        ok('raw_host_obstruction_retained',obstruction==baseline[-1])
        journal=r22.archive(store);reopened=core.Ledger(path,basis,ks,lambda:clock[0],expected_basis=root)
        ok('g7_restart',reopened.view(expected_tip=grave_tip)['state']==grave)
        for wire,sig in submitted:need(reopened.submit(wire,sig)['status']=='REPLAYED','receipt_replay')
        ok('no_replay_append',r22.archive(reopened)==journal)
        archive=dict(mode='new',basis=basis,policy=store.policy,keyprefix=prefix,raw=journal,tip=grave_tip,memorial=memorial,archive_sha256=h(journal),rows=len(journal.splitlines()))
        ok('g7_read_only_replay',r22.restore(archive)['state']==grave)
        write(out/'profile.json',new);write(out/'basis.json',basis);write(out/'memorial.json',memorial)
        (out/'journal.jsonl').write_bytes(journal)
        write(out/'archive-identity.json',dict(policy=store.policy,keyprefix=prefix,basis_sha256=root,terminal_tip=grave_tip,archive_sha256=h(journal),rows=archive['rows']))
        write(out/'transfer.json',transfer);write(out/'comparisons.json',dict(baseline=baseline,diagnostic=actual,credentialed=accepted,raw_host=obstruction,leased=leased))
    workers=sorted((out/'workers').iterdir());need(len(workers)==16,'worker_inventory')
    routes=[]
    for directory,expected in zip(workers,baseline*2,strict=True):
        boot=read(directory/'boot.json');stop=read(directory/'stop.json');route=read(directory/'hierarchy.json');plan=read(directory/'cost-planning.json')
        n=expected['allowed']
        need(boot['ready_sha256']==stop['ready_sha256']==expected['ready_sha256'] and len(boot['selection']['accepted'])==n,'worker_observation')
        need(route['route']==('atlas_reuse' if n else 'empty_dormant') and route['actual_calls']==dict(atlas_opens=int(bool(n)),trace_opens=int(bool(n)),fresh_calls=0) and route['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0),'worker_hierarchy')
        need(boot['authority'] is False and stop['authority'] is False and plan['authority'] is False and plan['choice']==boot['selection']['choice'],'worker_authority')
        routes.append(dict(worker=directory.name,roots=n,route=route['route'],actual_calls=route['actual_calls'],ready_sha256=expected['ready_sha256'],read_sha256=expected['read_sha256'],authority=False))
    need(Counter(x['route'] for x in routes)==Counter(atlas_reuse=8,empty_dormant=8),'worker_routes')
    verify_prior()
    result=dict(status='SCOPED_ADAPTIVE_V8_R2_NEW_PROFILE_PASS',profile=new,manifest_blob=MANIFEST_PIN,prior_r1_result=R1_RESULT,checks=checks,refusals=denials,actual_workers=routes,lifecycle_generation=7,ancestor_tip=ancestor['tip'],grave_tip=grave_tip,inherited_retired=len(basis['prior_retired']),newly_retired=1,transfer_tip=newterm,old_fixture_term=term,old_credential_revoked=True,raw_host_obstruction=True,retained_cost_objections=12,fixture_only=True,fixture_substitution_of_old_profile=False,operational_successor_authorized=False,r55_r56_new_profile_connected=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='distinct generation-7 research profile, actual R22 lifecycle and R37 fresh fixture transfer; isolated diagnostic and scoped stopped launches, no live or production authority')
    write(out/'result.json',result);print('SCOPED_ADAPTIVE_V8_R2_NEW_PROFILE_PASS',len(checks),len(denials),len(routes),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':verify_prior();print('PASS retained v8 R1 independent 278 files and new profile manifest')
    else:run(Path(sys.argv[1]))
