"""R13 sandbox with the entire independently certified R12 prefix retained."""
import json,sys,tempfile,subprocess
from pathlib import Path
from . import reassemble_concurrent_worker_v9_r12_independent as prior
from . import reassemble_bound_organization_v9_r11 as base
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

SAVED='b35ad17caabda29e238a65cdca29691a64c10f92'
SAVED_TREE='4a1ad3975cdd28a637b8a5abde057b513e6667e8'
TESTED='231b8940b401ee4ef6b560744a9620c680b068db'
INDEP=CORE/'evidence/integration/reassembly-v9-r12-concurrent-worker-independent'
RECEIPT='eafdc06416482c287da9f8260bb70dc06d2960ac'
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9_r13.py'
PROBE=CORE/'integration/probe_scoped_adoption_v9_r13.py'
STATUS='SCOPED_REASSEMBLY_V9_R13_LOCAL_ADOPTION_PASS'

def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):
    with Path(p).open('xb') as z:z.write(seal(v)+b'\n')
def verify_prior():
    need(f.object_tree(SAVED)==SAVED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R12_independent_lineage')
    need(blob(INDEP/'receipt.json')==RECEIPT and blob(Path(prior.__file__))=='9ee7933b4016156c100701982c66e55b774d15a1','fixed_R12_independent_sources')
    r=read(INDEP/'receipt.json');files=prior.inventory(INDEP);files.pop('receipt.json')
    need(files==r['files'] and len(files)==136,'all_136_R12_independent_hashes')
    need(r['status']==prior.INDEPENDENT and r['tested_head']==TESTED and r['run_id']=='47926580753' and r['sandbox_evidence_files']==133,'R12_independent_receipt')
    need(all(r[k] is False for k in prior.LIMITS),'R12_preserved_limits')
    relation,previous=prior.verify()
    o=prior.expected_inputs()
    need(prior.det(INDEP/'normal')==prior.det(INDEP/'optimized')==prior.det(prior.PRE/'normal') and len(prior.det(INDEP/'normal'))==31,'all_R12_31_independent_outputs')
    need(prior.reconcile(INDEP/'normal',o)==prior.reconcile(INDEP/'optimized',o)==relation==r['relation']==read(INDEP/'structural-reconciliation.json'),'R12_independent_relation')
    need(prior.prior_replay(INDEP/'prior-reconciled')==previous and previous['stage_binding_checks']==5520 and previous['gate_observations']==37,'R11_retained_relation')
    need(r['prior_deterministic_files']==39 and r['normal_optimized_sandbox_equal'] is True and r['timing_equality_claimed'] is False,'R11_R12_independent_comparison')
    print('PASS all 136 R12 independent hashes, 133 sandbox hashes, 31 R12 and 39 R11 outputs',flush=True)
    return dict(R12=relation,R11=previous,R12_saved_files=136,R12_sandbox_files=133,R12_deterministic_files=31,R11_deterministic_files=39)

def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r13-main-runtime-') as tmp:
        t=Path(tmp)
        entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY,'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005','runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678','runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
        n=runner.copy_runtime(f.REPO,t,commit=base.prior.MAIN_OBSERVED,tree=base.prior.MAIN_OBSERVED_TREE,entries=entries)
        need(n==2100,'fixed_native_runtime')
        original=base.prior.candidate.original
        overlays={}
        for p in ('runtime/kuuos_minimal_core_reassembly_v9.py','runtime/kuuos_minimal_core_reassembly_v9_r9.py',original.ADAPTER,base.ADAPTER,ADAPTER):
            raw=(f.REPO/p).read_bytes();q=t/p;need(not q.exists(),'no_runtime_overwrite');q.write_bytes(raw);overlays[p]=f.blob_bytes(raw)
        need(overlays[ADAPTER]=='d3cec8e2afd522bfc898dd6a5c6b1fa69d271830' and blob(PROBE)=='1030c1d61e4948bf93cbaeec21ff7229cddf3636','fixed_R13_sources')
        probe=t/'r13_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        p=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),str(f.REPO),str(original.CATALOG_PATH),original.CATALOG,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=1800)
        sys.stdout.buffer.write(p.stdout);sys.stderr.buffer.write(p.stderr);need(p.returncode==0,'R13_probe_failure')
        need(all(blob(t/p)==v for p,v in overlays.items()),'runtime_overlays_unchanged')
    z=read(out/'probe-result.json')
    need(z['status']=='SCOPED_R13_LOCAL_ADOPTION_PASS' and z['workers']==6 and z['local_binding_checks']==5520 and z['stale_proposal_checks']==920 and z['fresh_transfer_checks']==920,'R13_scope')
    need(z['counts']=={'ADOPTED_LOCAL_VIEW':2320,'NO_CHANGE':920,'HOLD:revoked_dependency':2280} and z['stale_counts']=={'HOLD:revocation_epoch_changed':580,'HOLD:revoked_dependency':340} and z['fresh_transfer_counts']=={'ADOPTED_LOCAL_VIEW':580,'HOLD:revoked_dependency':340},'R13_partitions')
    need(z['foreign_ticket_refusals']==z['consumed_ticket_refusals']==6 and z['old_ticket_refusals']==1 and z['empty_scope_no_payload'] is True,'R13_refusals')
    need(all(z[k] is False for k in ('global_revocation_certified','parallel_native_cycle_certified','external_atomicity_certified','full_integration','authority','production_authority','execution_permission')),'R13_nonpromotion')
    write(out/'result.json',dict(z,status=STATUS,prior_relation=fixed,native_runtime_blobs=n,overlay_blobs=overlays,source_retirement=False,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,original_R31_full_run=False,actual_inflight_death_recovered=False,same_owner_thread_safety_certified=False,lean_executed=False))
    verify_prior();print(STATUS,flush=True)

if __name__=='__main__':
    need(len(sys.argv)==2,'usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(sys.argv[1])
