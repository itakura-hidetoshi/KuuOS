"""R14 candidate: parallel native organization with paired scoped adoption."""
import json,sys,tempfile,subprocess
from pathlib import Path
from . import reassemble_scoped_adoption_v9_r13_independent as prior
from . import reassemble_bound_organization_v9_r11 as base
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

SAVED='e5e5ef9771f3cf5faed48192348eae5f113e6ed2'
SAVED_TREE='7d00639a73a4c371a8f5db2bba1b25218cd70dea'
TESTED='aa958430d11b30b3dfcef843a86bde5f4ee36450'
INDEP=CORE/'evidence/integration/reassembly-v9-r13-scoped-adoption-independent'
RECEIPT='bfdb31c4f6eab49195a1c26361f9b2c3448ae344'
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9_r14.py'
PROBE=CORE/'integration/probe_native_scoped_organization_v9_r14.py'
STATUS='SCOPED_REASSEMBLY_V9_R14_PARALLEL_NATIVE_VIEW_PASS'
LIMITS=('external_atomicity_certified','global_revocation_certified','full_integration','authority','production_authority','execution_permission')

def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):
    with Path(p).open('xb') as z:z.write(seal(v)+b'\n')

def verify_prior():
    need(f.object_tree(SAVED)==SAVED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R13_independent_lineage')
    need(blob(INDEP/'receipt.json')==RECEIPT and blob(Path(prior.__file__))=='f5bbee51e4cb396ea7df5a087e63f30d03248523','fixed_R13_independent_sources')
    rec=read(INDEP/'receipt.json');files=r12.inventory(INDEP);files.pop('receipt.json')
    need(files==rec['files'] and len(files)==156,'all_156_R13_independent_hashes')
    need(rec['status']==prior.INDEPENDENT and rec['tested_head']==TESTED and rec['run_id']=='47931396555' and rec['sandbox_evidence_files']==153,'R13_independent_receipt')
    need(all(rec[k] is False for k in prior.LIMITS+prior.EXTRA_LIMITS),'R13_preserved_limits')
    relation,previous=prior.verify();o=prior.expected()
    need(prior.reconcile(INDEP/'normal',o,previous)==prior.reconcile(INDEP/'optimized',o,previous)==relation==rec['relation']==read(INDEP/'structural-reconciliation.json'),'R13_exact_independent_relation')
    need(r12.det(INDEP/'normal')==r12.det(INDEP/'optimized')==r12.det(prior.PRE/'normal') and len(r12.det(INDEP/'normal'))==31,'R13_all_31_independent_outputs')
    need(prior.check_prior_replay(INDEP/'prior-normal',INDEP/'prior-optimized')==previous['R12'],'R12_independent_replay')
    need(relation['all_7360_rows_reconstructed'] is True and relation['local_transition_checks']==5520 and relation['stale_proposal_checks']==relation['fresh_transfer_checks']==920,'R13_retained_rows')
    need(rec['normal_optimized_sandbox_equal'] is True and rec['timing_equality_claimed'] is False,'R13_comparison')
    print('PASS all 156 R13 independent hashes, 153 sandbox hashes, 7360 rows and predecessor relations',flush=True)
    return dict(R13=relation,prior=previous,R13_independent_files=156,R13_sandbox_files=153,R13_deterministic_files=31)

def check_result(z):
    need(z['status']=='SCOPED_R14_PARALLEL_NATIVE_VIEW_PASS' and z['workers']==6 and z['peak_live_workers']==3,'R14_workers')
    need(z['original_native_cycles']==11 and z['additional_native_cycles']==2 and z['rollback_receipts']==1 and z['original_gate_observations']==37 and z['original_joint_observations']==6,'R14_native_relation')
    need(z['local_binding_checks']==5520 and z['counts']=={'ADOPTED_LOCAL_VIEW':2320,'NO_CHANGE':920,'HOLD:revoked_dependency':2280},'R14_local_transitions')
    need(z['stale_native_ticket_refusals']==1 and z['stale_proposal_checks']==z['fresh_transfer_checks']==920 and z['extra_transfer_native_receipts']==6,'R14_transfer')
    need(z['stale_counts']=={'HOLD:revocation_epoch_changed':580,'HOLD:revoked_dependency':340} and z['fresh_transfer_counts']=={'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340},'R14_transfer_partition')
    need(z['foreign_native_ticket_refusals']==z['consumed_native_ticket_refusals']==6 and z['empty_scope_no_payload'] is True and z['parallel_native_cycle_finite_fixture'] is True and z['original_archive_unchanged'] is True,'R14_boundaries')
    need(all(z[k] is False for k in LIMITS),'R14_nonpromotion')

def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r14-main-runtime-') as tmp:
        t=Path(tmp)
        entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY,'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005','runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678','runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
        n=runner.copy_runtime(f.REPO,t,commit=base.prior.MAIN_OBSERVED,tree=base.prior.MAIN_OBSERVED_TREE,entries=entries)
        need(n==2100,'fixed_native_runtime')
        original=base.prior.candidate.original
        overlays={}
        for p in ('runtime/kuuos_minimal_core_reassembly_v9.py','runtime/kuuos_minimal_core_reassembly_v9_r9.py',original.ADAPTER,base.ADAPTER,prior.candidate.ADAPTER,ADAPTER):
            raw=(f.REPO/p).read_bytes();q=t/p;need(not q.exists(),'no_runtime_overwrite');q.write_bytes(raw);overlays[p]=f.blob_bytes(raw)
        need(overlays[ADAPTER]=='f0689b50b4436d1d9e4b3f04b8edb02aff4220e2' and blob(PROBE)=='bbab0e8fe13cba299eaa4460fd3d74a8c67ad450','fixed_R14_sources')
        need(blob(CORE/'integration/probe_scoped_adoption_v9_r13.py')=='1030c1d61e4948bf93cbaeec21ff7229cddf3636','fixed_R13_probe')
        probe=t/'r14_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        p=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),str(f.REPO),str(original.CATALOG_PATH),original.CATALOG,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=1800)
        sys.stdout.buffer.write(p.stdout);sys.stderr.buffer.write(p.stderr);need(p.returncode==0,'R14_probe_failure')
        need(all(blob(t/p)==v for p,v in overlays.items()),'runtime_overlays_unchanged')
    z=read(out/'probe-result.json');check_result(z)
    write(out/'result.json',dict(z,status=STATUS,prior_relation=fixed,native_runtime_blobs=n,overlay_blobs=overlays,source_retirement=False,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,original_R31_full_run=False,actual_inflight_death_recovered=False,same_owner_thread_safety_certified=False,lean_executed=False))
    verify_prior();print(STATUS,flush=True)

if __name__=='__main__':
    need(len(sys.argv)==2,'usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(sys.argv[1])
