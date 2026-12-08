"""Separate-runner R16 independent recovery reconciliation.
Original R16 actual host/worker test is replayed unchanged. This checker
reconstructs the paired-state and transition relation independently using
the certified R15 reference, not the R16 candidate oracle. No power-loss,
live-worker host-loss, external-anchor-loss or production authority claim.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0.
"""
import json,sys
from pathlib import Path
from collections import Counter
from . import reassemble_inflight_recovery_v9_r15_independent as r15
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

SAVED='7245456b0505cfa112e7538394001d10b39f2a33'
PRE=CORE/'evidence/integration/reassembly-v9-r16-host-checkpoint'
RECEIPT='e7ebf94eb51143c22352d7cbecbc9724f784715b'
def read(p):return json.loads(p.read_bytes())
def digest(v):return h(seal(v))
def reconcile(folder,o):
    reports=[];old_pin='3771127325376853aa4518431efe513d2efbd53eb404b42803e0905fae982d2a'
    new_pin='4bda1230421fc236df282a59919b7ffa6e428a46e6d498194ba96c65cd95d3ae'
    for i,name in enumerate(('before_anchor_accept','after_anchor_accept')):
        d=folder/name;obs=read(d/'host-death.json');z=read(d/'recovered.json')
        need(obs['genesis_pin']==old_pin and obs['candidate_pin']==new_pin,'original_checkpoint_pins')
        need(obs['host_observed_alive'] is True and obs['exitcode']==-9 and obs['worker_stopped_before_death'] is True and obs['acknowledgment_sent'] is False,'actual_host_loss_observation')
        accepted=new_pin if i else old_pin
        need(obs['accepted_sequence']==i and obs['retained_external_pin']==accepted and z['anchor']==accepted and z['sequence']==i,'external_acceptance')
        need(read(d/'anchor-genesis.json')==dict(authority=False,external_supervisor=True,parent=None,pin=old_pin,sequence=0),'genesis_anchor')
        need((d/'anchor-successor.json').exists()==bool(i),'successor_acceptance')
        if i:need(read(d/'anchor-successor.json')==dict(authority=False,external_supervisor=True,parent=old_pin,pin=new_pin,sequence=1),'successor_anchor')
        need({p.name for p in (d/'objects').iterdir()}=={old_pin+'.json',new_pin+'.json'},'object_domain')
        a,b=[read(d/'objects'/(p+'.json')) for p in (old_pin,new_pin)]
        for q,p in ((a,old_pin),(b,new_pin)):
            raw=(d/'objects'/(p+'.json')).read_bytes()
            need(seal(q)+b'\n'==raw and h(raw)==p,'immutable_checkpoint_bytes')
            need(q['schema']=='r16_paired_checkpoint_v1' and q['authority'] is False and q['execution_permission'] is False,'checkpoint_nonpromotion')
        need(a['sequence']==0 and a['parent'] is None and b['sequence']==1 and b['parent']==old_pin and a['scope']==b['scope'] and a['transcript_sha256']==b['transcript_sha256'],'checkpoint_lineage')
        want=o['retained'] if i==0 else o['final']
        for record,ref in ((a,o['retained']),(b,o['final'])):
            state=record['state'];views=state['views']
            need(digest(state['native'])==ref['native_digest'] and digest(views)==ref['view_digest'] and [digest(v) for v in views]==ref['binding_digests'],'independent_R15_pair')
            need(len(views)==920 and [v['index'] for v in views]==list(range(920)),'binding_domain')
        need(a['receipts']==[] and a['rows']==[] and b['receipts']==o['recoveries']['native_gate']['fresh_receipts'] and b['rows']==o['recoveries']['native_gate']['fresh_rows'],'prior_adoption_relation')
        need(z['restored_state']==(b if i else a)['state'] and z['final_state']==b['state'] and z['restored_native_digest']==want['native_digest'] and z['restored_view_sha256']==want['view_digest'],'restored_pair')
        need(z['authority'] is False and z['pending_ticket_restored'] is False and z['worker_stopped'] is True,'no_restored_ticket')
        fresh=z['fresh_observation'];need(fresh['scope']!=b['scope']['scope'] and fresh['authority'] is False and fresh['execution_permission'] is False and fresh['reobserved'] is True,'fresh_observation')
        allowed=set(fresh['view_accepted_indices']);held=set(fresh['view_held_indices'])
        need(len(allowed)==580 and len(held)==340 and not allowed&held and allowed|held==set(range(920)),'fresh_scope_partition')
        previous=z['restored_state']['views'];final=z['final_state']['views'];rows=z['fresh_rows']
        need(len(previous)==len(final)==len(rows)==920,'fresh_rows')
        expected=[]
        for k,(x,y) in enumerate(zip(previous,final,strict=True)):
            need((x['index'],x['binding_sha256'],x['record_sha256'],x['inner']['origin'])==(y['index'],y['binding_sha256'],y['record_sha256'],y['inner']['origin']),'binding_identity')
            status='HOLD:revoked_dependency' if k in held else 'NO_CHANGE' if i else 'ADOPTED_LOCAL_VIEW'
            need((x==y)==(status!='ADOPTED_LOCAL_VIEW'),'actual_local_transition')
            expected.append(dict(index=k,source=digest(x),result=digest(y),status=status,revision=y['inner']['revision'],authority=False))
        need(rows==expected and dict(Counter(r['status'] for r in rows))==z['fresh_counts'],'all_fresh_rows_independent')
        tip=digest(z['restored_state']['native'])
        for v in z['fresh_receipts']:
            need(v['source_digest']==tip and digest({k:x for k,x in v.items() if k!='receipt_sha256'})==v['receipt_sha256'],'native_receipt_chain')
            need(all(v[k] is False for k in ('authority_granted','host_state_write','writeback')),'native_nonpromotion')
            tip=v['final_digest']
        need(tip==digest(z['final_state']['native']) and z['fresh_receipts'][-1]['status']=='NO_CHANGE','native_final')
        if i:need(len(z['fresh_receipts'])==1 and z['restored_state']==z['final_state'],'no_double_adoption')
        else:need(z['fresh_receipts']==b['receipts'],'fresh_regeneration')
        refusals=read(d/'refusals.json')
        need(set(refusals)=={'no_external_pin','missing_object','candidate_as_genesis','old_as_successor','wrong_parent','tampered_object','symlink_object'},'refusal_domain')
        need(refusals['no_external_pin']==dict(kind='HistoricalMissing',reason='NO_DATA:external_checkpoint_pin') and refusals['missing_object']==dict(kind='HistoricalMissing',reason='NO_DATA:checkpoint_object'),'missing_refusal')
        for k,v in [('candidate_as_genesis','checkpoint_lineage'),('old_as_successor','checkpoint_lineage'),('wrong_parent','checkpoint_lineage'),('tampered_object','checkpoint_byte_pin'),('symlink_object','checkpoint_symlink')]:
            need(refusals[k]==dict(kind='HistoricalConflict',reason=v),'conflict_refusal:'+k)
        reports.append(dict(case=name,accepted_sequence=i,genesis_pin=old_pin,candidate_pin=new_pin,accepted_pin=accepted,
             restored_bindings=920,fresh_transitions=920,checkpoint_pair_bindings=1840,counts=z['fresh_counts'],
             fresh_rows_sha256=digest(rows),refusals=7,host_death_observed=True,worker_stopped_before_death=True))
    return dict(status='SCOPED_REASSEMBLY_V9_R16_INDEPENDENT_PASS',cases=reports,actual_host_deaths=2,fresh_host_recoveries=2,
         restored_bindings=1840,fresh_transitions=1840,checkpoint_pair_binding_checks=3680,checkpoint_refusals=14,
         deterministic_files=31,sandbox_evidence_files=135,R15_independent_files=144,R15_regression_files=26,
         accepted_state_not_reapplied=True,external_pin_required=True,worker_stopped_before_host_death=True,
         full_integration=False,authority=False,execution_permission=False,arbitrary_host_crash_recovery_certified=False,
         live_worker_host_loss_certified=False,power_loss_certified=False,external_anchor_loss_recovered=False,global_revocation_certified=False)
def run(normal,optimized,prior_normal,prior_optimized,out):
    rec=read(PRE/'receipt.json');files=r12.inventory(PRE);files.pop('receipt.json')
    need(blob(PRE/'receipt.json')==RECEIPT and files==rec['files'] and len(files)==135,'all_135_sandbox_hashes')
    need(rec['tested_head']=='e24f8cd5162c5d5667fcabf10adb9424788fa69f' and rec['run_id']=='47944698736','sandbox_identity')
    need(r12.det(normal)==r12.det(optimized)==r12.det(PRE/'normal')==r12.det(PRE/'optimized') and len(r12.det(normal))==31,'all_31_deterministic_R16')
    need(r12.det(prior_normal)==r12.det(prior_optimized)==r12.det(PRE/'prior-normal')==r12.det(PRE/'prior-optimized') and len(r12.det(prior_normal))==26,'all_26_deterministic_R15')
    relation,previous=r15.verify();o=r15.expected()
    need(r15.reconcile(prior_normal,o,previous)==r15.reconcile(prior_optimized,o,previous)==relation,'fresh_R15_independent')
    a=reconcile(normal,o)
    need(a==reconcile(optimized,o)==reconcile(PRE/'normal',o)==reconcile(PRE/'optimized',o),'independent_pair_relation')
    with out.open('xb') as f:f.write(seal(a)+b'\n')
    print(a['status'],flush=True)
if __name__=='__main__':run(*(Path(x) for x in sys.argv[1:]))
