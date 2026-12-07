"""R15 independent reconstruction of finite in-flight recovery evidence.

Reconstruct request bytes, stopped transcript prefixes, original native
source and all local-state digests from fixed R11/R13/R14 oracles.
Reconcile actual boundary/death observations, not simulated successful
responses. Independently replay unchanged R15 under both Python modes.
No host-crash, global revocation or external atomicity claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,sys,shutil
from pathlib import Path
from . import reassemble_inflight_recovery_v9_r15 as candidate
from . import reassemble_native_scoped_organization_v9_r14_independent as r14
from . import reassemble_scoped_adoption_v9_r13_independent as r13
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from . import reassemble_bound_organization_v9_r11_r2_independent as r11
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

TESTED='f51c0b81e38be984b0cd95e343d0f4b6cacb8d55'
TESTED_TREE='49f78572cd43169b20bae29f3ab06a4fcddbcb7c'
SAVED='afd1ce8f10aedb8ffda8427d5885cedf0744b800'
SAVED_TREE='84924d3e6e9dd400fb5e8a6518eb93b05b4bb400'
PARENT='dee6cc813c54dea1cab4c22ef0fee0157a2e1761'
PRE=CORE/'evidence/integration/reassembly-v9-r15-inflight-recovery'
RECEIPT='c088cbe241a53ece88d3eede228c94cf81441e5b'
INDEPENDENT='SCOPED_REASSEMBLY_V9_R15_INDEPENDENT_PASS'
CASES=('native_gate','final_reobservation')
LIMITS=candidate.LIMITS
EXTRA_LIMITS=tuple(k for k in r13.EXTRA_LIMITS if k!='actual_inflight_death_recovered')

def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):
    with Path(p).open('xb') as z:z.write(seal(x)+b'\n')

def verify_saved():
    need(f.object_tree(TESTED)==TESTED_TREE and f.object_tree(SAVED)==SAVED_TREE,'R15_fixed_trees')
    need(f.git('rev-parse',SAVED+'^').decode().strip()==TESTED and f.git('rev-parse',TESTED+'^').decode().strip()==PARENT,'R15_lineage')
    pins=dict(r14.PINS,**{
      'research/minimal_core/memoryos/inflight_worker_v9_r15.py':'56508839e642af0d3590822d77fb568e515b53d0',
      'research/minimal_core/integration/probe_inflight_recovery_v9_r15.py':'3a537d2baedcbbd63a29131f867331af382af704',
      'research/minimal_core/integration/reassemble_inflight_recovery_v9_r15.py':'899cdb093c6841897f45951e6d9da77506cf36d1',
      'research/minimal_core/r46/recovery_service.py':'bc32ecaf26f01ff159e78fe1a386da596df417d7',
      'research/minimal_core/memoryos/isolated_worker_v9_r12.py':'2b70cd4b9b399e8800450bc1fb918f123aab8004',
      '.github/workflows/minimal-core-memoryos-reassembly-v9-r15-inflight-recovery.yml':'21ecd9e5be88a2f3ecf1389312de780ed4fa3ff8',
    })
    need(all(blob(f.REPO/p)==v for p,v in pins.items()) and blob(PRE/'receipt.json')==RECEIPT,'R15_source_and_receipt_pins')
    rec=read(PRE/'receipt.json');files=r12.inventory(PRE);files.pop('receipt.json')
    need(files==rec['files'] and len(files)==141,'all_141_saved_hashes')
    need(rec['tested_head']==TESTED and rec['run_id']=='47938958772' and rec['status']==candidate.STATUS,'R15_receipt_identity')
    need(rec['normal_optimized_equal'] is True and rec['timing_equality_claimed'] is False and rec['deterministic_files']==26 and rec['R14_replay_deterministic_files']==32,'R15_comparison')
    need(all(rec[k] is False for k in LIMITS+EXTRA_LIMITS),'R15_limits')
    need(rec['actual_inflight_death_recovered'] is True and rec['actual_inflight_death_recovered_finite_fixture'] is True,'R15_scoped_death')
    need(r12.det(PRE/'normal')==r12.det(PRE/'optimized') and len(r12.det(PRE/'normal'))==26,'R15_saved_deterministic')
    need(r12.det(PRE/'prior-normal')==r12.det(PRE/'prior-optimized')==r12.det(r14.PRE/'normal'),'R14_saved_regression')
    print('PASS R15 all 141 saved hashes and fixed source/tree identities',flush=True)
    return rec

def expected():
    o=r14.expected();native=o['native'];views=o['views']
    old,new=native['ready'][:2]
    raw,_=r11.r10.r6.derive(native['ro'])
    lines=raw.splitlines()
    def prefix(rd):
        ix=[i for i,b in enumerate(lines) if h(b)==rd['transcript_tip']]
        need(len(ix)==1,'original_transcript_tip')
        return b''.join(x+b'\n' for x in lines[:ix[0]+1])
    first_raw=prefix(old);next_raw=prefix(new)
    need(next_raw.startswith(first_raw) and len(first_raw.splitlines())==2 and len(next_raw.splitlines())==4,'forward_original_transcript')
    need(new['policy_history'][:len(old['policy_history'])]==old['policy_history'] and new['term_records'][:len(old['term_records'])]==old['term_records'] and set(old['state']['revoked'])<set(new['state']['revoked']),'forward_scope')
    refs=native['refs'];need(len(refs)==920 and len(native['anc'])==99,'original_identity_domain')
    real=sorted(native['scans'][0]['archive_accepted'])
    keys=real+['r32-binding/'+x['record_sha256'] for x in refs]
    need(len(real)==25 and len(keys)==len(set(keys))==945,'original_request_domain')
    request=seal(dict(op='immediate',args=[keys]))
    marker=dict(operation='immediate',request_sha256=h(request),request_bytes=len(request),transcript_tip=old['transcript_tip'],received=True,response_not_started=True,authority=False)
    need(len(request)==73304 and h(request)=='258bfbfcbc7f697593fa83626ff715068e264ca9d47579160d12831e14038d8e','exact_original_wire_bytes')
    s=o['stages'][1];receipts=s['native_cycles']
    need(len(receipts)==3 and s['source_state']==o['stages'][0]['final_state'],'original_native_source')
    first_view=dict(root=0,mode='coarse',pin=native['views'][0,'coarse']['view_pin'])
    target=dict(root=2,mode='exact',pin=native['views'][2,'exact']['view_pin'])
    initial=[];staged=[];fresh_states=[]
    revoked=set(new['state']['revoked'])
    for i,x in enumerate(refs):
        q=dict(origin=x['origin'],view=first_view,revision=0,lineage=digest(['r32',x['origin']]))
        a=dict(index=i,binding_sha256=x['binding_sha256'],record_sha256=x['record_sha256'],inner=q)
        initial.append(a)
        def transition(rev):
            z=dict(q,view=target,revision=1,lineage=digest(dict(parent=q['lineage'],source=digest(q),target=target,context='exact',revocation_epoch=digest(sorted(rev)))))
            return dict(a,inner=z)
        b=transition(())
        staged.append(dict(index=i,status='ADOPTED_LOCAL_VIEW',source=digest(a),provisional=digest(b)))
        fresh_states.append(a if native['anc'][x['origin']]&revoked else transition(revoked))
    retained=dict(native_digest=s['source_state'],view_digest=digest(initial),binding_digests=[digest(x) for x in initial])
    final=dict(native_digest=s['final_state'],view_digest=digest(fresh_states),binding_digests=[digest(x) for x in fresh_states])
    need(retained['view_digest']==views['reports'][0]['final_states_sha256'] and final['view_digest']==views['reports'][1]['final_states_sha256'],'original_view_snapshot')
    need(len(set(retained['binding_digests']))==len(set(final['binding_digests']))==920,'all_920_distinct_states')
    need([x['source'] for x in views['fresh']['rows']]==retained['binding_digests'] and [x['result'] for x in views['fresh']['rows']]==final['binding_digests'],'fresh_digest_reconstruction')
    first_gate=next(g for g in o['transfer']['old_gates'] if g['gate']['ok'])
    need(first_gate['state']==receipts[0]['final_digest'],'first_native_eligible_gate')
    boundary0=dict(kind='native_gate',candidate_digest=first_gate['state'],support=first_gate['support'],source_revision=receipts[0]['source_revision'])
    boundary1=dict(kind='final_reobservation',staged_count=920,staged_digest=digest(staged),native_provisional_digest=s['final_state'])
    death=dict(incarnation=old['incarnations'],reserved_tip=old['transcript_tip'],term=old['state']['term'],exitcode=-9,group_nonrunning=True,ready_observed=True)
    interrupts={};recoveries={};cases=[]
    for i,name in enumerate(CASES):
        interrupts[name]=dict(case=name,source=retained,retained=retained,host_boundary=[boundary1 if i else boundary0],received=marker,actual_error=['error','Missing','NO_DATA:worker_unavailable'],premature_recovery=['error','Held','HOLD:worker_death_unconfirmed'],exitcode=-9,group_nonrunning=True,old_ticket_consumed=bool(i),staged_rows=staged if i else [],authority=False)
        recoveries[name]=dict(case=name,death=death,old_ready_sha256=digest(old),new_ready_sha256=digest(new),old_transcript_sha256=h(first_raw),new_transcript_sha256=h(next_raw),old_read_bundle_refusal=['error','Held','HOLD:stale_coordinator_evidence'],old_proposals=views['stale']['rows'] if i else [],old_receipts=receipts if i else [],fresh_receipts=receipts,fresh_observation=views['fresh']['observation'],fresh_rows=views['fresh']['rows'],fresh_state=final,fresh_counts=views['fresh']['counts'],explicit_recovery=True,stopped=True,authority=False)
        cases.append(dict(case=name,actual_inflight_received=True,old_pair_unchanged=True,old_binding_checks=920,old_proposal_checks=920*i,fresh_binding_checks=920,fresh_counts=views['fresh']['counts'],old_ticket_consumed=bool(i),explicit_recovery=True))
    probe=dict(status='SCOPED_R15_INFLIGHT_RECOVERY_PASS',cases=cases,actual_inflight_deaths=2,explicit_recoveries=2,old_binding_state_checks=1840,stale_proposal_checks=920,fresh_binding_checks=1840,staged_before_death=920,old_state_unchanged=True,original_archive_unchanged=True,actual_inflight_death_recovered_finite_fixture=True)
    probe.update({k:False for k in LIMITS})
    return dict(request=request,marker=marker,transcript=next_raw,interrupts=interrupts,recoveries=recoveries,probe=probe,native=native,retained=retained,final=final)

def reconcile(folder,o,previous):
    folder=Path(folder);native=o['native'];resid=[]
    for name in CASES:
        d=folder/name
        need(r12.canonical(d/'interruption.json')==o['interrupts'][name],'actual_boundary_and_retained_states:'+name)
        need(r12.canonical(d/'recovery.json')==o['recoveries'][name],'actual_recovery_and_all_rows:'+name)
        need((d/'transcript.jsonl').read_bytes()==o['transcript'],'exact_original_recovery_transcript:'+name)
        need((d/'workers/1/received-request.bin').read_bytes()==o['request'] and r12.canonical(d/'workers/1/request-boundary.json')==o['marker'],'actual_received_request_bytes:'+name)
        need(not (d/'workers/1/stop.json').exists(),'no_false_normal_stop')
        for i in (1,2):
            w=d/'workers'/str(i);rd=native['ready'][i-1];scan=native['scans'][i-1];p=native['plans'][i]
            boot,hier,cost,t=(r12.canonical(w/n) for n in ('boot.json','hierarchy.json','cost-planning.json','timing.json'))
            sel=boot['selection']
            need(boot['ready_sha256']==digest(rd) and boot['representation']=='indexed','worker_boot_identity')
            need(all(v['authority'] is False for v in (boot,hier,cost)),'worker_nonpromotion')
            need(sel['accepted']==scan['archive_accepted'] and sel['scope']==scan['scope']['bundle'] and sel['choice']==p['choice']==cost['choice'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False,'worker_original_scope')
            need(all(hier[k]==v for k,v in p['route'].items()) and hier['actual_calls']=={k:hier['calls'][k] for k in ('trace_opens','atlas_opens','fresh_calls')},'worker_original_route')
            need(hier['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0) and hier['actual_restores']==cost['actual_restores']==dict(history_restores=0,trace_restores=0),'worker_planning_retired')
            need(boot['stats']['resident_bytes']==0 and boot['stats']['budget']==p['choice']['budget'],'cold_worker')
            need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'measured_timing')
            if i==2:
                stop=r12.canonical(w/'stop.json');stats=stop['stats']
                need(stop['ready_sha256']==digest(rd) and stop['representation']=='indexed' and stop['authority'] is False,'recovered_worker_stop')
                need(stats['budget']==p['choice']['budget'] and 0<=stats['resident_bytes']<=stats['peak_resident_bytes']<=stats['budget'],'recovered_worker_residency')
                resid.append(dict(case=name,budget=stats['budget'],resident_bytes=stats['resident_bytes'],read_work=stop['read_work']))
    z=o['probe'];need(r12.canonical(folder/'probe-result.json')==z,'probe_exact')
    r=r12.canonical(folder/'result.json')
    need(r['status']==candidate.STATUS and all(r[k]==v for k,v in z.items() if k!='status'),'result_probe')
    need(r['prior_relation']==previous and r['native_runtime_blobs']==2100 and r['overlay_blobs']==r14.PINS and r['actual_inflight_death_recovered'] is True,'result_prior_and_runtime')
    need(all(r[k] is False for k in EXTRA_LIMITS) and set(r)==set(z)|set(EXTRA_LIMITS)|{'actual_inflight_death_recovered','prior_relation','native_runtime_blobs','overlay_blobs'},'result_limits_and_domain')
    need(len(r12.inventory(folder))==30 and len(r12.det(folder))==26,'R15_file_domain')
    return dict(cases=list(CASES),actual_inflight_deaths=2,explicit_recoveries=2,original_binding_identities=920,provenance_nodes=99,old_binding_state_checks=1840,staged_before_death=920,stale_proposal_checks=920,fresh_binding_checks=1840,all_5520_state_and_transition_rows_reconciled=True,request_bytes=len(o['request']),request_sha256=h(o['request']),transcript_sha256=h(o['transcript']),retained_view_sha256=o['retained']['view_digest'],fresh_view_sha256=o['final']['view_digest'],interruption_sha256={k:digest(v) for k,v in o['interrupts'].items()},recovery_sha256={k:digest(v) for k,v in o['recoveries'].items()},fresh_counts=z['cases'][0]['fresh_counts'],residency=resid,authority=False,full_integration=False)

def check_prior(normal,optimized,previous):
    o=r14.expected();p=previous['prior']
    need(r12.det(normal)==r12.det(optimized)==r12.det(r14.PRE/'normal') and len(r12.det(normal))==32,'R14_regression_deterministic')
    need(r14.reconcile(normal,o,p)==r14.reconcile(optimized,o,p)==previous['R14'],'R14_regression_relation')

def verify():
    rec=verify_saved();previous=candidate.verify_prior();o=expected()
    rel=reconcile(PRE/'normal',o,previous)
    need(reconcile(PRE/'optimized',o,previous)==rel,'saved_mode_relation')
    check_prior(PRE/'prior-normal',PRE/'prior-optimized',previous)
    for k,v in read(PRE/'normal/result.json').items():need(rec[k]==v,'receipt_binding:'+k)
    print('PASS independent R15 two actual request/death boundaries, exact transcript and all 5520 retained/staged/stale/fresh state rows',flush=True)
    return rel,previous

def compare(normal,optimized,prior_normal,prior_optimized,out):
    normal,optimized,prior_normal,prior_optimized,out=map(Path,(normal,optimized,prior_normal,prior_optimized,out))
    relation,previous=verify();o=expected()
    need(r12.det(normal)==r12.det(optimized)==r12.det(PRE/'normal'),'R15_all_26_replayed_bytes')
    need(reconcile(normal,o,previous)==reconcile(optimized,o,previous)==relation,'R15_replayed_relation')
    check_prior(prior_normal,prior_optimized,previous)
    out.mkdir(parents=True,exist_ok=False)
    for p,n in ((normal,'normal'),(optimized,'optimized'),(prior_normal,'prior-normal'),(prior_optimized,'prior-optimized')):shutil.copytree(p,out/n)
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=INDEPENDENT,sandbox_run='47938958772',sandbox_head=TESTED,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=141,deterministic_files=26,R14_replay_deterministic_files=32,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,actual_inflight_death_recovered=True,actual_inflight_death_recovered_finite_fixture=True,relation=relation)
    summary.update({k:False for k in LIMITS+EXTRA_LIMITS})
    write(out/'independent-comparison.json',summary)
    print(INDEPENDENT,flush=True)
if __name__=='__main__':
    if sys.argv[1:]==['verify']:verify()
    elif len(sys.argv)==7 and sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('usage: verify or compare NORMAL OPTIMIZED PRIOR_NORMAL PRIOR_OPTIMIZED OUT')
