"""R16 candidate: actual stopped-worker host death with external pin recovery."""
import json,sys,tempfile,subprocess
from pathlib import Path
from . import reassemble_inflight_recovery_v9_r15_independent as prior
from . import reassemble_bound_organization_v9_r11 as base
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

SAVED='1230bf33ed74ba7802e0dc4ec54018ba12ad22a6'
SAVED_TREE='7733516c4d6f46565999b9673251ada370d85b3e'
TESTED='322aaf82fa4031efa64128ebf95e98f27a5feae7'
INDEP=CORE/'evidence/integration/reassembly-v9-r15-inflight-recovery-independent'
RECEIPT='7503482377a22e3a55b423c6a3015a9dad43098b'
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9_r16.py'
PROBE=CORE/'integration/probe_host_checkpoint_v9_r16.py'
STATUS='SCOPED_REASSEMBLY_V9_R16_HOST_CHECKPOINT_RECOVERY_PASS'
LIMITS=('arbitrary_host_crash_recovery_certified','live_worker_host_loss_certified','external_anchor_loss_recovered','power_loss_certified','external_atomicity_certified','global_revocation_certified','full_integration','authority','production_authority','execution_permission')
EXTRA_LIMITS=prior.EXTRA_LIMITS

def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):
    with Path(p).open('xb') as z:z.write(seal(v)+b'\n')

def verify_prior():
    need(f.object_tree(SAVED)==SAVED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R15_independent_lineage')
    need(blob(INDEP/'receipt.json')==RECEIPT and blob(Path(prior.__file__))=='47dc0739c54fa29688b346f5b2322c84ef910293','fixed_R15_independent_sources')
    rec=read(INDEP/'receipt.json');files=r12.inventory(INDEP);files.pop('receipt.json')
    need(files==rec['files'] and len(files)==144,'all_144_R15_independent_hashes')
    need(rec['status']==prior.INDEPENDENT and rec['tested_head']==TESTED and rec['run_id']=='47941140624' and rec['sandbox_evidence_files']==141,'R15_independent_receipt')
    need(all(rec[k] is False for k in prior.LIMITS+prior.EXTRA_LIMITS),'R15_preserved_limits')
    relation,previous=prior.verify();o=prior.expected()
    need(prior.reconcile(INDEP/'normal',o,previous)==prior.reconcile(INDEP/'optimized',o,previous)==relation==rec['relation']==read(INDEP/'structural-reconciliation.json'),'R15_exact_independent_relation')
    need(r12.det(INDEP/'normal')==r12.det(INDEP/'optimized')==r12.det(prior.PRE/'normal') and len(r12.det(INDEP/'normal'))==26,'R15_all_26_independent_outputs')
    prior.check_prior(INDEP/'prior-normal',INDEP/'prior-optimized',previous)
    need(relation['all_5520_state_and_transition_rows_reconciled'] is True and relation['actual_inflight_deaths']==relation['explicit_recoveries']==2,'R15_retained_relation')
    need(rec['normal_optimized_sandbox_equal'] is True and rec['timing_equality_claimed'] is False and rec['actual_inflight_death_recovered_finite_fixture'] is True,'R15_comparison')
    print('PASS all 144 R15 independent hashes, 141 sandbox hashes, 5520 state rows and two actual worker-death recoveries',flush=True)
    return dict(R15=relation,prior=previous,R15_independent_files=144,R15_sandbox_files=141,R15_deterministic_files=26)

def check_result(z):
    need(z['status']=='SCOPED_R16_HOST_CHECKPOINT_RECOVERY_PASS' and z['actual_host_deaths']==z['fresh_host_recoveries']==2,'R16_actual_host_deaths')
    need(z['restored_binding_checks']==z['fresh_binding_checks']==1840 and z['checkpoint_refusals']==14,'R16_state_domain')
    need(all(z[k] is True for k in ('accepted_state_not_reapplied','external_pin_required','worker_stopped_before_host_death','host_crash_recovery_finite_fixture')),'R16_scope')
    need([x['case'] for x in z['cases']]==['before_anchor_accept','after_anchor_accept'] and [x['accepted_sequence'] for x in z['cases']]==[0,1] and [x['fresh_counts'] for x in z['cases']]==[{'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340},{'NO_CHANGE':580,'HOLD:revoked_dependency':340}],'R16_publication_boundary')
    need(all(z[k] is False for k in LIMITS),'R16_nonpromotion')

def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r16-main-runtime-') as tmp:
        t=Path(tmp)
        entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY,'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005','runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678','runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
        n=runner.copy_runtime(f.REPO,t,commit=base.prior.MAIN_OBSERVED,tree=base.prior.MAIN_OBSERVED_TREE,entries=entries)
        need(n==2100,'fixed_native_runtime')
        original=base.prior.candidate.original
        pins=dict(prior.r14.PINS,**{ADAPTER:'6b303bd11fc80d44c106da664204677c442d54d4'})
        overlays={}
        for p in pins:
            raw=(f.REPO/p).read_bytes();q=t/p;need(not q.exists(),'no_runtime_overwrite');q.write_bytes(raw);overlays[p]=f.blob_bytes(raw)
        need(overlays==pins and blob(PROBE)=='94bb0446609ab455c1f854374beb9490b6133759','fixed_R16_sources')
        probe=t/'r16_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        p=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),'supervise',str(f.REPO),str(original.CATALOG_PATH),original.CATALOG,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=1800)
        sys.stdout.buffer.write(p.stdout);sys.stderr.buffer.write(p.stderr);need(p.returncode==0,'R16_probe_failure')
        need(all(blob(t/p)==v for p,v in overlays.items()),'runtime_overlays_unchanged')
    z=read(out/'probe-result.json');check_result(z)
    write(out/'result.json',dict(z,status=STATUS,prior_relation=fixed,native_runtime_blobs=n,overlay_blobs=overlays,actual_inflight_death_recovered=True,actual_inflight_death_recovered_finite_fixture=True,source_retirement=False,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,original_R31_full_run=False,same_owner_thread_safety_certified=False,lean_executed=False))
    verify_prior();print(STATUS,flush=True)

if __name__=='__main__':
    need(len(sys.argv)==2,'usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(sys.argv[1])
