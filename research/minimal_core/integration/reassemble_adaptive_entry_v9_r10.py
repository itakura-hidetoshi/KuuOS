"""R10 adaptive activation and original finite self-organization entry."""
import json,sys,tempfile,subprocess
from pathlib import Path
from . import reassemble_functional_entry_v9_r9_independent_r2 as prior
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need
PRE=CORE/'evidence/integration/reassembly-v9-r9-functional-entry-independent-r2'
SAVED='59884969e6eafead1e9cf20b950a3836dd9a6c1b'
SAVED_TREE='65a78432097304f4b00788209f5f4898afaa390e'
TESTED='4d35ab6aeef8b17e4f5a01edc209dbb8cc370cbc'
TESTED_TREE='2ca2ede01c9136b73337a447f2a7636f945dd2a7'
RECEIPT='575a6fab7c30db2a9be0dc5679a46119d0d7d067'
RESULT='240752c501af898bd6d924227408853fa267736cb3c48c97ad5b6c72a39c8436'
CATALOG=prior.candidate.CATALOG
CATALOG_PATH=prior.candidate.PRE/'catalog.json'
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9_r10.py'
PROBE=CORE/'integration/probe_adaptive_entry_v9_r10.py'
STATUS='SCOPED_REASSEMBLY_V9_R10_ADAPTIVE_ENTRY_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def verify_prior():
    need(blob(Path(prior.__file__))=='4e23a8f86f0e8de826a43ee6cf2063ac049499e2','R9_R2_source')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(TESTED)==TESTED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R9_R2_fixed_trees')
    old,fixed=prior.verify_prior();r=read(PRE/'receipt.json')
    actual=prior.inventory(PRE);actual.pop('receipt.json')
    need(blob(PRE/'receipt.json')==RECEIPT and actual==r['files'] and len(actual)==42 and actual['result.json']==RESULT and r['tested_head']==TESTED and r['status']==prior.STATUS,'all_42_R9_R2_files')
    expected=prior.deterministic(prior.PRE)
    need(len(expected)==26 and all(actual[k]==v for k,v in expected.items()),'R9_26_common_outputs')
    relation,matches=prior.reconcile(PRE,prior.source_oracle(),prior.r6.source_oracle())
    need(relation==r['relation']==read(PRE/'structural-reconciliation.json'),'R9_R2_exact_relation')
    need(read(PRE/'failed-r1-reconciliation.json')==prior.verify_failed_r1(),'original_failure_retained')
    need(r['failed_r1_reproduced'] is True and r['original_candidate_unchanged'] is True and all(r[k] is False for k in ('full_integration','production_authority','execution_permission','complete_runtime_dependency_proof','all_stage_operational_connections_certified','source_retirement','original_R33_R1_recovered','original_R33_R2_certified','original_r24_r25_authentication')),'R9_R2_limits')
    need(h(CATALOG_PATH.read_bytes())==CATALOG,'R8_catalog')
    print('PASS all 42 R9 R2 independent files, 26 common outputs and original failure evidence',flush=True)
    return relation
def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r10-main-runtime-') as tmp:
        t=Path(tmp)
        entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY,
                 'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005',
                 'runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678',
                 'runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
        n=runner.copy_runtime(f.REPO,t,commit=f.MAIN,tree=f.MAIN_TREE,entries=entries)
        need(n==2100,'fixed_main_runtime')
        overlays={}
        for p in (prior.candidate.prior.candidate.ADAPTER,prior.candidate.ADAPTER,ADAPTER):
            raw=(f.REPO/p).read_bytes();q=t/p;need(not q.exists(),'no_runtime_overwrite');q.write_bytes(raw);overlays[p]=f.blob_bytes(raw)
        probe=t/'r10_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        for route in ('plan','organization'):
            p=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),str(f.REPO),str(CATALOG_PATH),CATALOG,route,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=900)
            if p.returncode:
                sys.stdout.buffer.write(p.stdout);sys.stderr.buffer.write(p.stderr);raise ValueError('R10_route_failed:'+route+':'+str(p.returncode))
        need(all(blob(t/p)==v for p,v in overlays.items()),'overlays_unchanged')
    a=read(out/'plan-observation.json');z=read(out/'organization-observation.json');alias=read(out/'alias-observation.json')
    need(len(a['workers'])==6 and a['decisions']==13 and a['synthetic_refusals']==5520 and len(a['refusals'])==11 and a['all_planning_retired'] is True and a['actual_parent_planning_restores']==0,'plan_observations')
    need(z['support_candidates']==18 and z['receipts']==11 and z['original_bytes_equal'] is True and z['source_restored'] is True and z['rollback']=='ROLLED_BACK','organization_observations')
    need(alias['merge_status']=='HOLD_DISTINCT_TYPE_IDENTITY' and len(alias['root_hashes'])==25 and alias['alias_removed'] is False,'alias_obstruction_retained')
    result=dict(status=STATUS,stage_obligations=56,prior_relation=fixed,workers=6,decisions=13,routes=a['routes'],archive_reads=[x['accepted'] for x in a['workers']],synthetic_refusals=5520,plan_refusals=11,actual_parent_planning_restores=0,all_planning_retired=True,organization_candidates=18,organization_receipts=11,organization_stages=4,organization_original_bytes_equal=True,organization_rollback=True,alias_same_source_root_checks=25,alias_distinct_types_observed=True,alias_removed=False,retained_cost_objections=12,original_R31_full_run=False,new_920_binding_certification=False,native_runtime_blobs=2100,overlay_blobs=overlays,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,source_retirement=False,original_r24_r25_authentication=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,operational_successor_authorized=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='actual R41/R44 reads and revalidation around original V7 hierarchical planning, six fixed original worker fixtures; original finite R31 support and native v0.78 organization replay; actual module/type alias obstruction; no implicit activation or policy change')
    write(out/'result.json',result);verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
