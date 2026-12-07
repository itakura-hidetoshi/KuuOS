"""R14 independent finite native/view evidence reconciliation.

Use R11's independently checked original native receipts and R13's
original-record recurrence. Reconstruct gates from the finite support
relation and actual scope images, including the two transfer contexts.
The replayed R14 implementation is not the oracle. No arbitrary
concurrency, global revocation, or external atomicity claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,sys,shutil
from pathlib import Path
from . import reassemble_native_scoped_organization_v9_r14 as candidate
from . import reassemble_scoped_adoption_v9_r13_independent as r13
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from . import reassemble_bound_organization_v9_r11_r2_independent as r11
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

TESTED='f6bc03a41676e7a5b54e2a49ab99ed2c8df13233'
TESTED_TREE='71c87778ac2a875b824207c7ea7735628e64b62f'
SAVED='f06f056b041923e426e455aa4efb3737d97f0b60'
SAVED_TREE='dcf7d87878f73bae8401e8257a3015af53752225'
PARENT='e5e5ef9771f3cf5faed48192348eae5f113e6ed2'
PRE=CORE/'evidence/integration/reassembly-v9-r14-native-scoped-organization'
RECEIPT='bebaa6910fb02e170e32c3300af3eaf316b00066'
INDEPENDENT='SCOPED_REASSEMBLY_V9_R14_INDEPENDENT_PASS'
LIMITS=('external_atomicity_certified','global_revocation_certified','full_integration','authority','production_authority','execution_permission')
EXTRA_LIMITS=r13.EXTRA_LIMITS
PINS={
 'runtime/kuuos_minimal_core_reassembly_v9.py':'716af346ec734defa72e6e9942c2d2b99824f1d7',
 'runtime/kuuos_minimal_core_reassembly_v9_r9.py':'ec069374bf02bcfb4f3197d3474d5bb2a9496f00',
 'runtime/kuuos_minimal_core_reassembly_v9_r10.py':'bea34a92fd1aed27ece17b57a8763c2f6260225d',
 'runtime/kuuos_minimal_core_reassembly_v9_r11.py':'b3bfcad8c36ae336a7dc0baad5406899bab752d2',
 'runtime/kuuos_minimal_core_reassembly_v9_r13.py':'d3cec8e2afd522bfc898dd6a5c6b1fa69d271830',
 'runtime/kuuos_minimal_core_reassembly_v9_r14.py':'f0689b50b4436d1d9e4b3f04b8edb02aff4220e2',
}
def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):
    with Path(p).open('xb') as z:z.write(seal(x)+b'\n')

def verify_saved():
    need(f.object_tree(TESTED)==TESTED_TREE and f.object_tree(SAVED)==SAVED_TREE,'R14_fixed_trees')
    need(f.git('rev-parse',SAVED+'^').decode().strip()==TESTED and f.git('rev-parse',TESTED+'^').decode().strip()==PARENT,'R14_lineage')
    pins=dict(PINS,**{
      'research/minimal_core/integration/probe_native_scoped_organization_v9_r14.py':'bbab0e8fe13cba299eaa4460fd3d74a8c67ad450',
      'research/minimal_core/integration/reassemble_native_scoped_organization_v9_r14.py':'dd8f7907f5704645f63294a0d17ae53f1c4f7583',
      '.github/workflows/minimal-core-memoryos-reassembly-v9-r14-native-scoped-organization.yml':'4e5cd5b727f9fbcdbbf385b3329016edd6fbf737',
    })
    need(all(blob(f.REPO/p)==v for p,v in pins.items()) and blob(PRE/'receipt.json')==RECEIPT,'R14_source_and_receipt_pins')
    rec=read(PRE/'receipt.json');files=r12.inventory(PRE);files.pop('receipt.json')
    need(files==rec['files'] and len(files)==155,'all_155_saved_hashes')
    need(rec['tested_head']==TESTED and rec['run_id']=='47933894075' and rec['status']==candidate.STATUS,'R14_receipt_identity')
    need(rec['normal_optimized_equal'] is True and rec['timing_equality_claimed'] is False and rec['deterministic_files']==32 and rec['R13_replay_deterministic_files']==31,'R14_comparison')
    need(all(rec[k] is False for k in LIMITS+EXTRA_LIMITS),'R14_limits')
    need(r12.det(PRE/'normal')==r12.det(PRE/'optimized') and len(r12.det(PRE/'normal'))==32,'R14_saved_deterministic')
    need(r12.det(PRE/'prior-normal')==r12.det(PRE/'prior-optimized')==r12.det(r13.PRE/'normal'),'R13_saved_regression')
    print('PASS R14 all 155 saved hashes and fixed source/tree identities',flush=True)
    return rec

def gate_rows(receipts,stage,observation,table):
    """Independent finite gate derivation from fixed native receipt states."""
    out=[]
    def add(state,mode,support,reported=None):
        tab,witness=table(support,mode)
        if tab is None:result=dict(ok=False,witness=witness);oid=None
        else:
            need(mode==observation['mode'],'unexpected_gate_mode')
            oid=digest(observation)
            result=dict(ok=True,readout_count=93,classes=len(tab),support=support,mode=mode) if observation['view_accepted_indices'] else dict(ok=False,witness=dict(reason='NO_DATA:no_eligible_binding'))
        if reported is not None:need(result==reported,'native_finite_gate')
        out.append(dict(stage=stage,state=state,support=support,mode=mode,gate=result,joint_observation=oid,authority=False))
    for rec in receipts:
        need(digest({k:v for k,v in rec.items() if k!='receipt_sha256'})==rec['receipt_sha256'],'native_receipt_hash')
        need(all(rec[k] is False for k in ('authority_granted','host_state_write','writeback')) and len(rec['candidates'])==rec['candidate_count'],'native_receipt_boundary')
        for c in rec['candidates']:
            gate=c['gate'];support=gate['support'] if gate.get('ok') else gate['witness'].get('active')
            need(support is not None,'candidate_support')
            add(c['state_digest'],rec['mode'],support,gate)
        q=rec['reobservation']
        if q is None:add(rec['source_digest'],rec['mode'],rec['source_support'])
        else:
            gate=q['gate'];support=gate['support'] if gate.get('ok') else gate['witness'].get('active')
            need(support is not None,'reobservation_support')
            add(q['provisional_digest'],q['mode'],support,gate)
        if rec['status']=='ADOPTED':
            need(q is not None and q['gate']['ok'] is True and q['candidate_score']<=q['source_score'] and rec['final_revision']==rec['source_revision']+1,'native_adoption_guard')
        else:
            need(rec['source_digest']==rec['final_digest'] and rec['source_revision']==rec['final_revision'] and rec['source_support']==rec['final_support'],'native_nonadoption')
    return out

def expected():
    native=r11.oracle();views=r13.expected()
    need(native['ready']==views['ready'] and native['scans']==views['scans'],'original_scope_agreement')
    _,fixed=r11.verify_prior()
    # Full independent R11 oracle checks the fixed predecessor, not R14.
    previous=r11.reconcile(r11.PRE,fixed,native)
    need(previous['all_native_receipt_digests_recomputed'] is True and previous['all_gate_values_recomputed'] is True,'R11_reconstructed_native')
    old=r12.canonical(r11.PRE/'stages.json');n=r12.canonical(r11.PRE/'native-cycles.json')
    need(len(old)==6 and n['original_cycles']==native['cycles'] and len(n['original_cycles'])==11,'original_cycle_domain')
    stages=[];gates=[];joint={};cycles=[]
    for i,(a,b) in enumerate(zip(old,views['reports'],strict=True),1):
        obs=b['observation'];oid=digest(obs);joint[oid]=obs
        rs=a['native_cycles'];cycles.extend(rs)
        need(a['stage']==b['stage']==i and a['joint_observation']==oid and a['source_state']==rs[0]['source_digest'] and a['final_state']==rs[-1]['final_digest'],'original_native_and_view_scope')
        need(all(x['final_digest']==y['source_digest'] for x,y in zip(rs,rs[1:])),'cycle_chain')
        if i>1:need(old[i-2]['final_state']==a['source_state'],'stage_source_chain')
        stages.append(dict(stage=i,root=a['root'],mode=a['mode'],source_state=a['source_state'],final_state=a['final_state'],native_cycles=rs,joint_observation=oid,view_final_sha256=b['final_states_sha256'],counts=b['counts'],consumed_ticket_refused=True,authority=False))
        gates.extend(gate_rows(rs,i,obs,native['table']))
        if i==1:gates.extend(gate_rows([n['rollback']],i,obs,native['table']))
    need(len(cycles)==13 and cycles[:11]==native['cycles'] and cycles[-2]['status']=='NO_CHANGE' and cycles[-1]['status']=='HOLD','13_original_and_transfer_cycles')
    rb=n['rollback']
    need(rb['status']=='ROLLED_BACK' and rb['source_restored'] is True and rb['reobservation']['gate']['ok'] is False,'native_rollback_guard')
    rollback=dict(receipt=rb,status='HOLD:native_rollback',native_source_unchanged=True,view_source_unchanged=True,authority=False)
    need(len(gates)==37 and gates==r12.canonical(r11.PRE/'gate-observations.json') and joint==r12.canonical(r11.PRE/'joint-observations.json'),'original_37_gates_and_6_observations')
    # Old exact computation uses scope 1 and the root-2 exact view. All
    # other fields come from the original scope, not the fresh scope.
    first=views['reports'][0]['observation'];fresh=views['reports'][1]['observation']
    pin=native['views'][2,'exact']
    oldobs=dict(first,root=2,mode='exact',view_pin=pin['view_pin'],payload_sha256=pin['payload_sha256'])
    need(len(oldobs['view_accepted_indices'])==920 and len(fresh['view_accepted_indices'])==580 and digest(oldobs)!=digest(fresh),'distinct_transfer_contexts')
    rr=old[1]['native_cycles'];og=gate_rows(rr,2,oldobs,native['table']);fg=gate_rows(rr,2,fresh,native['table'])
    need(len(rr)==3 and len(og)==len(fg)==10 and fg==[g for g in gates if g['stage']==2],'all_transfer_gates')
    need(all({k:v for k,v in x.items() if k!='joint_observation'}=={k:v for k,v in y.items() if k!='joint_observation'} for x,y in zip(og,fg,strict=True)),'same_numeric_gates_distinct_scope')
    stale=views['stale'];new=views['fresh']
    transfer=dict(old_receipts=rr,fresh_receipts=rr,old_observations={digest(oldobs):oldobs},fresh_observations={digest(fresh):fresh},old_gates=og,fresh_gates=fg,old_ticket_status=stale['old_ticket_status'],old_source_unchanged=True,old_proposal_rows=stale['rows'],old_proposal_counts=stale['counts'],no_old_payload_read=True,fresh_rows=new['rows'],fresh_counts=new['counts'],fresh_native_final=old[1]['final_state'],other_state_unchanged=True,old_fixture_still_live=True,authority=False)
    probe=dict(status='SCOPED_R14_PARALLEL_NATIVE_VIEW_PASS',workers=6,peak_live_workers=3,original_native_cycles=11,additional_native_cycles=2,rollback_receipts=1,original_gate_observations=37,original_joint_observations=6,local_binding_checks=5520,counts=views['probe']['counts'],stale_native_ticket_refusals=1,stale_proposal_checks=920,stale_counts=stale['counts'],fresh_transfer_checks=920,fresh_transfer_counts=new['counts'],extra_transfer_native_receipts=6,foreign_native_ticket_refusals=6,consumed_native_ticket_refusals=6,empty_scope_no_payload=True,parallel_native_cycle_finite_fixture=True,original_archive_unchanged=True)
    probe.update({k:False for k in LIMITS})
    return dict(stages=stages,gates=gates,joint=joint,rollback=rollback,transitions=views['transitions'],transfer=transfer,probe=probe,native=native,views=views)

def reconcile(folder,o,previous):
    folder=Path(folder)
    for name,k in (('native-stages.json','stages'),('gate-observations.json','gates'),('joint-observations.json','joint'),('rollback.json','rollback'),('local-transitions.json','transitions'),('native-transfer.json','transfer'),('probe-result.json','probe')):
        need(r12.canonical(folder/name)==o[k],'independent_exact:'+name)
    z=o['probe'];res=r12.canonical(folder/'result.json')
    need(res['status']==candidate.STATUS and all(res[k]==v for k,v in z.items() if k!='status'),'result_probe_binding')
    need(res['prior_relation']==previous and res['native_runtime_blobs']==2100 and all(res[k] is False for k in EXTRA_LIMITS),'result_prior_limits')
    need(res['overlay_blobs']==PINS and set(res)==set(z)|set(EXTRA_LIMITS)|{'prior_relation','native_runtime_blobs','overlay_blobs'},'result_domain')
    native=o['native'];resid=[]
    for i,(rd,s) in enumerate(zip(native['ready'],native['scans'],strict=True),1):
        d=folder/'workers'/str(i);boot,stop,hier,cost,t=(r12.canonical(d/n) for n in ('boot.json','stop.json','hierarchy.json','cost-planning.json','timing.json'))
        p=native['plans'][i];sel=boot['selection']
        need(boot['ready_sha256']==stop['ready_sha256']==digest(rd) and boot['representation']==stop['representation']=='indexed','worker_identity')
        need(all(v['authority'] is False for v in (boot,stop,hier,cost)),'worker_nonpromotion')
        need(sel['accepted']==s['archive_accepted'] and sel['scope']==s['scope']['bundle'] and sel['choice']==p['choice']==cost['choice'] and sel['legacy_archive_collected'] is True and sel['cache_authority'] is False,'worker_original_plan')
        need(all(hier[k]==v for k,v in p['route'].items()) and hier['actual_calls']=={k:hier['calls'][k] for k in ('trace_opens','atlas_opens','fresh_calls')},'worker_route')
        need(hier['after_planning']==dict(trace_payload_bytes=0,atlas_payload_bytes=0) and hier['actual_restores']==cost['actual_restores']==dict(history_restores=0,trace_restores=0),'worker_retired_planning')
        stats=stop['stats'];need(stats['budget']==p['choice']['budget'] and 0<=stats['resident_bytes']<=stats['peak_resident_bytes']<=stats['budget'],'worker_residency')
        if i==6:need(stats['resident_bytes']==stats['budget']==0 and all(v==0 for v in stop['read_work'].values()),'empty_read_work')
        need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'measured_timing')
        resid.append(dict(stage=i,budget=stats['budget'],resident_bytes=stats['resident_bytes'],read_work=stop['read_work']))
    need(len(r12.inventory(folder))==38 and len(r12.det(folder))==32,'R14_file_domain')
    return dict(workers=6,original_binding_identities=920,provenance_nodes=99,native_cycle_receipts=20,original_and_transfer_stage_receipts=13,rollback_receipts=1,extra_transfer_native_receipts=6,native_gate_checks=57,original_gate_checks=37,extra_transfer_gate_checks=20,original_joint_observations=6,distinct_transfer_observations=True,local_binding_checks=5520,stale_proposal_checks=920,fresh_transfer_checks=920,all_7360_rows_reconciled=True,counts=z['counts'],stale_counts=z['stale_counts'],fresh_transfer_counts=z['fresh_transfer_counts'],native_stages_sha256=digest(o['stages']),gates_sha256=digest(o['gates']),joint_sha256=digest(o['joint']),rollback_sha256=digest(o['rollback']),transfer_sha256=digest(o['transfer']),local_transitions_sha256=digest(o['transitions']),residency=resid,authority=False,full_integration=False)

def check_prior(normal,optimized,previous):
    want=r13.expected();p=previous['prior']
    need(r12.det(normal)==r12.det(optimized)==r12.det(r13.PRE/'normal') and len(r12.det(normal))==31,'R13_regression_deterministic')
    need(r13.reconcile(normal,want,p)==r13.reconcile(optimized,want,p)==previous['R13'],'R13_regression_relation')

def verify():
    rec=verify_saved();previous=candidate.verify_prior();o=expected()
    rel=reconcile(PRE/'normal',o,previous)
    need(reconcile(PRE/'optimized',o,previous)==rel,'saved_modes_relation')
    check_prior(PRE/'prior-normal',PRE/'prior-optimized',previous)
    for k,v in read(PRE/'normal/result.json').items():need(rec[k]==v,'receipt_result_binding:'+k)
    print('PASS independent R14 20 native receipts, 57 gate values, 7360 local/stale/fresh rows',flush=True)
    return rel,previous

def compare(normal,optimized,prior_normal,prior_optimized,out):
    normal,optimized,prior_normal,prior_optimized,out=map(Path,(normal,optimized,prior_normal,prior_optimized,out))
    relation,previous=verify();o=expected()
    need(r12.det(normal)==r12.det(optimized)==r12.det(PRE/'normal'),'R14_all_32_replayed_bytes')
    need(reconcile(normal,o,previous)==reconcile(optimized,o,previous)==relation,'R14_replayed_relation')
    check_prior(prior_normal,prior_optimized,previous)
    out.mkdir(parents=True,exist_ok=False)
    for p,n in ((normal,'normal'),(optimized,'optimized'),(prior_normal,'prior-normal'),(prior_optimized,'prior-optimized')):shutil.copytree(p,out/n)
    write(out/'structural-reconciliation.json',relation)
    summary=dict(status=INDEPENDENT,sandbox_run='47933894075',sandbox_head=TESTED,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=155,deterministic_files=32,R13_replay_deterministic_files=31,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,parallel_native_cycle_finite_fixture=True,relation=relation)
    summary.update({k:False for k in LIMITS+EXTRA_LIMITS})
    write(out/'independent-comparison.json',summary)
    print(INDEPENDENT,flush=True)
if __name__=='__main__':
    if sys.argv[1:]==['verify']:verify()
    elif len(sys.argv)==7 and sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('usage: verify or compare NORMAL OPTIMIZED PRIOR_NORMAL PRIOR_OPTIMIZED OUT')
