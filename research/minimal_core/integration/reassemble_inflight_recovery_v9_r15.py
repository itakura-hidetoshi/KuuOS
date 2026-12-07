"""R15 candidate: actual in-flight worker death and explicit scoped recovery."""
import json,sys,tempfile,subprocess
from pathlib import Path
from . import reassemble_native_scoped_organization_v9_r14_independent as prior
from . import reassemble_bound_organization_v9_r11 as base
from . import reassemble_concurrent_worker_v9_r12_independent as r12
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

SAVED='dee6cc813c54dea1cab4c22ef0fee0157a2e1761'
SAVED_TREE='2b1f1b260b6bac25a5f09bd8cb397b1f8d5a1742'
TESTED='cc35661995559812dc6e56727a9e1710b634840d'
INDEP=CORE/'evidence/integration/reassembly-v9-r14-native-scoped-organization-independent'
RECEIPT='75c7502290f643cd2711bbb52e531e55afe3d872'
PROBE=CORE/'integration/probe_inflight_recovery_v9_r15.py'
FAULT=CORE/'memoryos/inflight_worker_v9_r15.py'
STATUS='SCOPED_REASSEMBLY_V9_R15_INFLIGHT_RECOVERY_PASS'
LIMITS=('host_crash_recovery_certified','external_atomicity_certified','global_revocation_certified','full_integration','authority','production_authority','execution_permission')

def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):
    with Path(p).open('xb') as z:z.write(seal(v)+b'\n')

def verify_prior():
    need(f.object_tree(SAVED)==SAVED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R14_independent_lineage')
    need(blob(INDEP/'receipt.json')==RECEIPT and blob(Path(prior.__file__))=='fd1407aa928fcb6bd881ff55b905984637504b21','fixed_R14_independent_sources')
    rec=read(INDEP/'receipt.json');files=r12.inventory(INDEP);files.pop('receipt.json')
    need(files==rec['files'] and len(files)==158,'all_158_R14_independent_hashes')
    need(rec['status']==prior.INDEPENDENT and rec['tested_head']==TESTED and rec['run_id']=='47936717732' and rec['sandbox_evidence_files']==155,'R14_independent_receipt')
    need(all(rec[k] is False for k in prior.LIMITS+prior.EXTRA_LIMITS),'R14_preserved_limits')
    relation,previous=prior.verify();o=prior.expected()
    need(prior.reconcile(INDEP/'normal',o,previous)==prior.reconcile(INDEP/'optimized',o,previous)==relation==rec['relation']==read(INDEP/'structural-reconciliation.json'),'R14_exact_independent_relation')
    need(r12.det(INDEP/'normal')==r12.det(INDEP/'optimized')==r12.det(prior.PRE/'normal') and len(r12.det(INDEP/'normal'))==32,'R14_all_32_independent_outputs')
    prior.check_prior(INDEP/'prior-normal',INDEP/'prior-optimized',previous)
    need(relation['native_cycle_receipts']==20 and relation['native_gate_checks']==57 and relation['all_7360_rows_reconciled'] is True,'R14_retained_relation')
    need(rec['normal_optimized_sandbox_equal'] is True and rec['timing_equality_claimed'] is False,'R14_comparison')
    print('PASS all 158 R14 independent hashes, 155 sandbox hashes, 20 native receipts, 57 gates and 7360 rows',flush=True)
    return dict(R14=relation,prior=previous,R14_independent_files=158,R14_sandbox_files=155,R14_deterministic_files=32)

def check_result(z):
    need(z['status']=='SCOPED_R15_INFLIGHT_RECOVERY_PASS' and z['actual_inflight_deaths']==z['explicit_recoveries']==2,'R15_actual_deaths')
    need(z['old_binding_state_checks']==z['fresh_binding_checks']==1840 and z['stale_proposal_checks']==z['staged_before_death']==920,'R15_retained_states')
    need(z['old_state_unchanged'] is True and z['original_archive_unchanged'] is True and z['actual_inflight_death_recovered_finite_fixture'] is True,'R15_recovery')
    need([x['case'] for x in z['cases']]==['native_gate','final_reobservation'] and all(x['fresh_counts']=={'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340} for x in z['cases']),'R15_case_partition')
    need(all(z[k] is False for k in LIMITS),'R15_nonpromotion')

def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r15-main-runtime-') as tmp:
        t=Path(tmp)
        entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY,'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005','runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678','runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
        n=runner.copy_runtime(f.REPO,t,commit=base.prior.MAIN_OBSERVED,tree=base.prior.MAIN_OBSERVED_TREE,entries=entries)
        need(n==2100,'fixed_native_runtime')
        original=base.prior.candidate.original
        overlays={}
        for p in prior.PINS:
            raw=(f.REPO/p).read_bytes();q=t/p;need(not q.exists(),'no_runtime_overwrite');q.write_bytes(raw);overlays[p]=f.blob_bytes(raw)
        need(overlays==prior.PINS,'all_R14_runtime_pins')
        need(blob(PROBE)=='3a537d2baedcbbd63a29131f867331af382af704' and blob(FAULT)=='56508839e642af0d3590822d77fb568e515b53d0','fixed_R15_sources')
        need(blob(CORE/'r46/recovery_service.py')=='bc32ecaf26f01ff159e78fe1a386da596df417d7' and blob(CORE/'memoryos/isolated_worker_v9_r12.py')=='2b70cd4b9b399e8800450bc1fb918f123aab8004','original_recovery_and_launcher')
        probe=t/'r15_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        p=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),str(f.REPO),str(original.CATALOG_PATH),original.CATALOG,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=1800)
        sys.stdout.buffer.write(p.stdout);sys.stderr.buffer.write(p.stderr);need(p.returncode==0,'R15_probe_failure')
        need(all(blob(t/p)==v for p,v in overlays.items()),'runtime_overlays_unchanged')
    z=read(out/'probe-result.json');check_result(z)
    write(out/'result.json',dict(z,status=STATUS,prior_relation=fixed,native_runtime_blobs=n,overlay_blobs=overlays,source_retirement=False,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,original_R31_full_run=False,actual_inflight_death_recovered=True,same_owner_thread_safety_certified=False,lean_executed=False))
    verify_prior();print(STATUS,flush=True)

if __name__=='__main__':
    need(len(sys.argv)==2,'usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(sys.argv[1])
