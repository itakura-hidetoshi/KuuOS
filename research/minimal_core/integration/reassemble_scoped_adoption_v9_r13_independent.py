"""R13 independent finite scoped-adoption reconstruction and replay.

Expected digests are derived from the original record bindings, anchored
views and read scopes. No candidate transaction or candidate probe is
called by this oracle. Runtime replay is separately required in both modes.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,sys,shutil
from collections import Counter
from pathlib import Path
from . import reassemble_scoped_adoption_v9_r13 as candidate
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from . import reassemble_bound_organization_v9_r11_r2_independent as r11
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

TESTED='00c197887308aa5d374ce4fe97f4b4c72798d583'
TESTED_TREE='4fa3d2695f99d71ad414751c469c5aac2a797658'
SAVED='74363dff87edde2fd404be25c03693943b2186f8'
SAVED_TREE='3adbc7f1047b5d7464ab1b6a164c4aef689f00ba'
PARENT='b35ad17caabda29e238a65cdca29691a64c10f92'
PRE=CORE/'evidence/integration/reassembly-v9-r13-scoped-adoption'
RECEIPT='a3a47014b1e8cc9aff638d0be3b6c08aee859649'
INDEPENDENT='SCOPED_REASSEMBLY_V9_R13_INDEPENDENT_PASS'
TARGETS=((0,'coarse'),(2,'exact'),(5,'coarse'),(8,'exact'),(8,'exact'),(8,'exact'))
LIMITS=('global_revocation_certified','parallel_native_cycle_certified','external_atomicity_certified','full_integration','authority','production_authority','execution_permission')
EXTRA_LIMITS=('source_retirement','complete_runtime_dependency_proof','all_stage_operational_connections_certified','original_R31_full_run','actual_inflight_death_recovered','same_owner_thread_safety_certified','lean_executed')

def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):
    with Path(p).open('xb') as z:z.write(seal(x)+b'\n')

def verify_saved():
    need(f.object_tree(TESTED)==TESTED_TREE and f.object_tree(SAVED)==SAVED_TREE,'R13_fixed_trees')
    need(f.git('rev-parse',SAVED+'^').decode().strip()==TESTED and f.git('rev-parse',TESTED+'^').decode().strip()==PARENT,'R13_fixed_lineage')
    pins={
       CORE/'integration/reassemble_scoped_adoption_v9_r13.py':'aee33ad92c1509fd824341bdb882129ddce63319',
       CORE/'integration/probe_scoped_adoption_v9_r13.py':'1030c1d61e4948bf93cbaeec21ff7229cddf3636',
       f.REPO/'runtime/kuuos_minimal_core_reassembly_v9_r13.py':'d3cec8e2afd522bfc898dd6a5c6b1fa69d271830',
       f.REPO/'.github/workflows/minimal-core-memoryos-reassembly-v9-r13-scoped-adoption.yml':'1fe4ddc7b05e5c52c8a39e555bb64599d4cd4244',
    }
    need(all(blob(p)==oid for p,oid in pins.items()) and blob(PRE/'receipt.json')==RECEIPT,'R13_sources_and_receipt')
    receipt=read(PRE/'receipt.json');files=r12.inventory(PRE);files.pop('receipt.json')
    need(files==receipt['files'] and len(files)==153,'all_153_saved_hashes')
    need(receipt['tested_head']==TESTED and receipt['run_id']=='47928648361' and receipt['status']==candidate.STATUS,'R13_receipt_identity')
    need(receipt['normal_optimized_equal'] is True and receipt['timing_equality_claimed'] is False and receipt['deterministic_files']==31 and receipt['R12_replay_deterministic_files']==31,'R13_receipt_comparison')
    need(all(receipt[k] is False for k in LIMITS+EXTRA_LIMITS),'R13_retained_limits')
    need(r12.det(PRE/'normal')==r12.det(PRE/'optimized') and len(r12.det(PRE/'normal'))==31,'R13_saved_deterministic_bytes')
    need(r12.det(PRE/'prior-normal')==r12.det(PRE/'prior-optimized')==r12.det(r12.PRE/'normal') and len(r12.det(PRE/'prior-normal'))==31,'R12_saved_replay_bytes')
    print('PASS all 153 R13 saved hashes and fixed candidate identities',flush=True)
    return receipt

def expected():
    o=r11.oracle()
    refs=o['refs'];anc=o['anc'];ready=o['ready'];scans=o['scans'];views=o['views']
    need(len(refs)==920 and len(anc)==99 and len(ready)==len(scans)==6,'original_domains')
    need([r['index'] for r in refs]==list(range(920)) and len({r['binding_sha256'] for r in refs})==len({r['record_sha256'] for r in refs})==920,'original_binding_identities')
    initial_view=dict(root=0,mode='coarse',pin=views[0,'coarse']['view_pin'])
    origins=[dict(index=r['index'],binding_sha256=r['binding_sha256'],record_sha256=r['record_sha256'],inner=dict(origin=r['origin'],view=initial_view,revision=0,lineage=digest(['r32',r['origin']]))) for r in refs]
    old_digests=[digest(s) for s in origins]
    need(len(set(old_digests))==920,'initial_distinct_state_digests')
    transitions=[];reports=[];final=[];all_counts=Counter();eligibilities=[]
    for stage,(root,mode) in enumerate(TARGETS,1):
        i=stage-1;rd=ready[i];scan=scans[i];rev=rd['state']['revoked'];revset=set(rev)
        eligible=[r for r in refs if not anc[r['origin']].intersection(revset)]
        rejected=[dict(r,reason='HOLD:revoked_dependency') for r in refs if anc[r['origin']].intersection(revset)]
        allow={r['index'] for r in eligible};held={r['index'] for r in rejected}
        need(allow.isdisjoint(held) and allow|held==set(range(920)),'original_revocation_partition')
        pin=views[root,mode];target=dict(root=root,mode=mode,pin=pin['view_pin'])
        observation=dict(scope=scan['scope']['bundle'],contexts=scan['scope']['contexts'],revoked=rev,root=root,mode=mode,archive_readout_sha256=scan['readout_sha256'],archive_accepted=scan['archive_accepted'],synthetic_refusal_digest=scan['synthetic_refusal_digest'],synthetic_refusals=920,view_pin=target['pin'],view_accepted_indices=sorted(allow),view_held_indices=sorted(held),view_accepted_digest=digest(eligible),view_held_digest=digest(rejected),payload_sha256=pin['payload_sha256'] if allow else None,payload_rows=93 if allow else 0,reobserved=True,authority=False,execution_permission=False)
        # Each scope starts independently at the original root-0 coarse
        # state. Derive the canonical state image and digest for each row.
        rows=[];states=[];c=Counter()
        for j,old in enumerate(origins):
            inner=old['inner']
            if j in held:
                state=old;status='HOLD:revoked_dependency'
            elif target==initial_view:
                state=old;status='NO_CHANGE'
            else:
                lineage=digest(dict(parent=inner['lineage'],source=digest(inner),target=target,context=mode,revocation_epoch=digest(sorted(rev))))
                state=dict(old,inner=dict(origin=inner['origin'],view=target,revision=1,lineage=lineage))
                status='ADOPTED_LOCAL_VIEW'
            states.append(state);c[status]+=1
            rows.append(dict(index=j,source=old_digests[j],result=digest(state),status=status,revision=state['inner']['revision'],authority=False))
        need(len({digest(s) for s in states})==920,'final_distinct_state_digests')
        all_counts.update(c);eligibilities.append(len(allow));final.append(states)
        transitions.append(dict(stage=stage,rows=rows,authority=False))
        reports.append(dict(stage=stage,observation=observation,counts=dict(c),final_states_sha256=digest(states),consumed_ticket_refused=True,empty_scope_no_payload=(not allow),authority=False))
    need(eligibilities==[920,580,580,580,580,0] and dict(all_counts)=={'ADOPTED_LOCAL_VIEW':2320,'NO_CHANGE':920,'HOLD:revoked_dependency':2280},'local_partition')
    # R13 moves the first host transaction to the second actual scope.
    # Check the underlying transcript/policy relation independently.
    a,b=ready[:2]
    need(b['term_records'][:len(a['term_records'])]==a['term_records'] and len(b['term_records'])>len(a['term_records']),'forward_term')
    need(b['policy_history'][:len(a['policy_history'])]==a['policy_history'] and set(a['state']['revoked'])<set(b['state']['revoked']),'forward_revocation')
    need(final[0]==origins and a['state']['revoked']==[],'unchanged_old_scope')
    held=set(reports[1]['observation']['view_held_indices'])
    stale_rows=[dict(index=j,status='HOLD:revoked_dependency' if j in held else 'HOLD:revocation_epoch_changed',state_sha256=old_digests[j],authority=False) for j in range(920)]
    stale=dict(old_ticket_status='HOLD:scope_generation_changed',rows=stale_rows,counts=dict(Counter(x['status'] for x in stale_rows)),source_unchanged=True,no_payload_read=True,authority=False)
    fresh=dict(observation=reports[1]['observation'],rows=transitions[1]['rows'],counts=reports[1]['counts'],other_state_unchanged=True,authority=False)
    need(stale['counts']=={'HOLD:revoked_dependency':340,'HOLD:revocation_epoch_changed':580} and fresh['counts']=={'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340},'forward_partition')
    foreign=sorted([dict(target=i,source=g[(n+1)%len(g)],status='HOLD:foreign_or_consumed_ticket',state_unchanged=True,authority=False) for g in r12.GROUPS for n,i in enumerate(g)],key=lambda x:x['target'])
    probe=dict(status='SCOPED_R13_LOCAL_ADOPTION_PASS',workers=6,peak_live_workers=3,distinct_context_states=True,local_binding_checks=5520,counts=dict(all_counts),foreign_ticket_refusals=6,consumed_ticket_refusals=6,old_ticket_refusals=1,stale_proposal_checks=920,stale_counts=stale['counts'],fresh_transfer_checks=920,fresh_transfer_counts=fresh['counts'],empty_scope_no_payload=True,original_archive_unchanged=True)
    probe.update({k:False for k in LIMITS})
    return dict(transitions=transitions,reports=reports,stale=stale,fresh=fresh,foreign=foreign,probe=probe,ready=ready,scans=scans,eligibilities=eligibilities)

def reconcile(folder,o,previous):
    folder=Path(folder)
    for name,key in (('local-transitions.json','transitions'),('scope-reports.json','reports'),('stale-proposals.json','stale'),('fresh-transfer.json','fresh'),('foreign-tickets.json','foreign'),('probe-result.json','probe')):
        need(r12.canonical(folder/name)==o[key],'independent_exact:'+name)
    probe=o['probe'];res=r12.canonical(folder/'result.json')
    need(all(res[k]==v for k,v in probe.items() if k!='status') and res['status']==candidate.STATUS,'probe_result_binding')
    need(res['prior_relation']==previous and res['native_runtime_blobs']==2100 and all(res[k] is False for k in EXTRA_LIMITS),'prior_and_limits')
    pins={'runtime/kuuos_minimal_core_reassembly_v9.py':'716af346ec734defa72e6e9942c2d2b99824f1d7','runtime/kuuos_minimal_core_reassembly_v9_r9.py':'ec069374bf02bcfb4f3197d3474d5bb2a9496f00','runtime/kuuos_minimal_core_reassembly_v9_r10.py':'bea34a92fd1aed27ece17b57a8763c2f6260225d','runtime/kuuos_minimal_core_reassembly_v9_r11.py':'b3bfcad8c36ae336a7dc0baad5406899bab752d2','runtime/kuuos_minimal_core_reassembly_v9_r13.py':'d3cec8e2afd522bfc898dd6a5c6b1fa69d271830'}
    need(res['overlay_blobs']==pins and all(blob(f.REPO/p)==oid for p,oid in pins.items()),'fixed_runtime_overlays')
    need(set(res)==set(probe)|set(EXTRA_LIMITS)|{'prior_relation','native_runtime_blobs','overlay_blobs'},'result_field_inventory')
    ready,scans,mixed,*_=r12.expected_inputs()
    need(ready==o['ready'] and scans==o['scans'],'shared_original_scopes')
    resid=[]
    for i,(rd,s) in enumerate(zip(ready,scans,strict=True),1):
        d=folder/'workers'/str(i);boot,stop,hier,cost,t=(r12.canonical(d/n) for n in ('boot.json','stop.json','hierarchy.json','cost-planning.json','timing.json'))
        p=mixed[i];sel=boot['selection']
        need(boot['ready_sha256']==stop['ready_sha256']==digest(rd) and boot['representation']==stop['representation']=='indexed','worker_ready_identity')
        need(all(v['authority'] is False for v in (boot,stop,hier,cost)),'worker_nonpromotion')
        need(sel['accepted']==s['archive_accepted'] and sel['scope']==s['scope']['bundle'] and sel['choice']==p['choice']==cost['choice'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False,'worker_original_scope_and_plan')
        need(all(hier[k]==v for k,v in p['route'].items()) and hier['actual_calls']=={k:hier['calls'][k] for k in ('trace_opens','atlas_opens','fresh_calls')},'worker_planning_route')
        need(hier['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0) and hier['actual_restores']==cost['actual_restores']==dict(history_restores=0,trace_restores=0),'worker_planning_retired')
        stats=stop['stats'];need(stats['budget']==p['choice']['budget'] and 0<=stats['resident_bytes']<=stats['peak_resident_bytes']<=stats['budget'],'worker_residency')
        if i==6:need(stats['resident_bytes']==stats['budget']==0 and all(v==0 for v in stop['read_work'].values()),'empty_read_work')
        need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'measured_timing')
        resid.append(dict(stage=i,budget=stats['budget'],resident_bytes=stats['resident_bytes'],read_work=stop['read_work']))
    need(len(r12.inventory(folder))==37 and len(r12.det(folder))==31,'R13_file_domain')
    return dict(local_transition_checks=5520,stale_proposal_checks=920,fresh_transfer_checks=920,all_7360_rows_reconstructed=True,original_binding_identities=920,provenance_nodes=99,scope_reports=6,eligible=o['eligibilities'],held=[920-x for x in o['eligibilities']],counts=probe['counts'],stale_counts=probe['stale_counts'],fresh_transfer_counts=probe['fresh_transfer_counts'],foreign_ticket_refusals=6,consumed_ticket_refusals=6,old_ticket_refusals=1,final_state_digests=[x['final_states_sha256'] for x in o['reports']],local_transitions_sha256=digest(o['transitions']),stale_proposals_sha256=digest(o['stale']),fresh_transfer_sha256=digest(o['fresh']),residency=resid,authority=False,full_integration=False)

def check_prior_replay(normal,optimized):
    o=r12.expected_inputs();want=r12.reconcile(r12.PRE/'normal',o)
    need(r12.det(normal)==r12.det(optimized)==r12.det(r12.PRE/'normal') and len(r12.det(normal))==31,'R12_replay_deterministic')
    need(r12.reconcile(normal,o)==r12.reconcile(optimized,o)==want,'R12_replay_relation')
    return want

def verify():
    receipt=verify_saved();previous=candidate.verify_prior();o=expected()
    relation=reconcile(PRE/'normal',o,previous)
    need(reconcile(PRE/'optimized',o,previous)==relation,'R13_saved_mode_relation')
    need(check_prior_replay(PRE/'prior-normal',PRE/'prior-optimized')==previous['R12'],'R12_saved_replay')
    for k,v in read(PRE/'normal/result.json').items():need(receipt[k]==v,'receipt_binding:'+k)
    print('PASS independent original 920 identities, 99 provenance nodes, 5520 local transitions, 920 stale and 920 fresh rows',flush=True)
    return relation,previous

def compare(normal,optimized,prior_normal,prior_optimized,out):
    normal,optimized,prior_normal,prior_optimized,out=map(Path,(normal,optimized,prior_normal,prior_optimized,out))
    relation,previous=verify()
    need(r12.det(normal)==r12.det(optimized)==r12.det(PRE/'normal'),'R13_all_31_independent_outputs')
    o=expected();need(reconcile(normal,o,previous)==reconcile(optimized,o,previous)==relation,'R13_independent_relation')
    need(check_prior_replay(prior_normal,prior_optimized)==previous['R12'],'R12_independent_replay')
    out.mkdir(parents=True,exist_ok=False)
    for p,n in ((normal,'normal'),(optimized,'optimized'),(prior_normal,'prior-normal'),(prior_optimized,'prior-optimized')):shutil.copytree(p,out/n)
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=INDEPENDENT,sandbox_run='47928648361',sandbox_head=TESTED,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=153,deterministic_files=31,R12_replay_deterministic_files=31,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,relation=relation)
    summary.update({k:False for k in LIMITS+EXTRA_LIMITS})
    write(out/'independent-comparison.json',summary)
    print(INDEPENDENT,flush=True)
if __name__=='__main__':
    if sys.argv[1:]==['verify']:verify()
    elif len(sys.argv)==7 and sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('usage: verify or compare NORMAL OPTIMIZED PRIOR_NORMAL PRIOR_OPTIMIZED OUT')
