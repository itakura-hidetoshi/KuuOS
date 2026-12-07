"""R11 sandbox candidate, fixed R10 independent evidence and live bound gates."""
import json,sys,tempfile,subprocess
from pathlib import Path
from . import reassemble_adaptive_entry_v9_r10_r2_independent as prior
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need
PRE=CORE/'evidence/integration/reassembly-v9-r10-adaptive-entry-r2-independent'
SAVED='de0673496f5430dc123c2b6081ccdf76077d9c80'
SAVED_TREE='bb1bd5383a73cc38ae85ddc0084062b76621cd73'
TESTED='d49eb2374ea39d11889316a2ec40d4406bc7cdf7'
TESTED_TREE='443409d2c870afc5b67aafd1ec2ae0abcfd0dbd0'
RECEIPT='04298cea818faba95f436a2336f9a766396d94a6'
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9_r11.py'
PROBE=CORE/'integration/probe_bound_organization_v9_r11.py'
STATUS='SCOPED_REASSEMBLY_V9_R11_BOUND_ORGANIZATION_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def verify_prior():
    need(blob(Path(prior.__file__))=='a0fd329eef84930c70bd32fa1d27dc188e21892a','R10_independent_source')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(TESTED)==TESTED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R10_independent_fixed_trees')
    rec,fixed=prior.verify_prior();r=read(PRE/'receipt.json');a=prior.candidate.inventory(PRE);a.pop('receipt.json')
    need(blob(PRE/'receipt.json')==RECEIPT and a==r['files'] and len(a)==54 and a['result.json']==prior.RESULT and r['tested_head']==TESTED and r['status']==prior.STATUS and r['run_id']=='47912416862','all_54_R10_independent_hashes')
    expected=prior.deterministic(prior.PRE)
    need(len(expected)==33 and all(a[k]==v for k,v in expected.items()),'R10_33_common_outputs')
    need(prior.reconcile(PRE,fixed,prior.build_oracle())==r['relation']==read(PRE/'structural-reconciliation.json'),'R10_exact_relation')
    need(prior.main_comparison()==r['fixed_main_comparison']==read(PRE/'fixed-main-comparison.json'),'fixed_main_runtime_identity')
    for name,oid in [('startup-failure-observation.json','3392fec1ffdb1a4a5a2740c8f05b67eda5fc82af'),('retry-path-failure-observation.json','c94bc2b738e1fbf1d6b4391d17b8d205884ac4aa')]:
        need(blob(PRE/name)==oid,'preserved_startup_path_failure')
    need(all(r[k] is False for k in ('full_integration','production_authority','execution_permission','source_retirement','complete_runtime_dependency_proof','all_stage_operational_connections_certified','new_920_binding_certification','original_R31_full_run','original_r24_r25_authentication','original_R33_R1_recovered','original_R33_R2_certified')),'R10_scope')
    print('PASS all 54 R10 independent files, 33 common outputs, retained startup failures and fixed main identity',flush=True)
    return r['relation']
def run(out):
    fixed=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r11-main-runtime-') as tmp:
        t=Path(tmp)
        entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY,'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005','runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678','runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b'}
        n=runner.copy_runtime(f.REPO,t,commit=prior.MAIN_OBSERVED,tree=prior.MAIN_OBSERVED_TREE,entries=entries)
        need(n==2100,'actual_fixed_new_main_runtime')
        original=prior.candidate.original
        overlays={}
        for p in ('runtime/kuuos_minimal_core_reassembly_v9.py','runtime/kuuos_minimal_core_reassembly_v9_r9.py',original.ADAPTER,ADAPTER):
            raw=(f.REPO/p).read_bytes();q=t/p;need(not q.exists(),'no_runtime_overwrite');q.write_bytes(raw);overlays[p]=f.blob_bytes(raw)
        probe=t/'r11_probe.py';probe.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        p=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(probe),str(f.REPO),str(original.CATALOG_PATH),original.CATALOG,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=1800)
        sys.stdout.buffer.write(p.stdout);sys.stderr.buffer.write(p.stderr);need(p.returncode==0,'R11_probe_failure')
        need(all(blob(t/p)==v for p,v in overlays.items()),'runtime_overlays_unchanged')
    z=read(out/'probe-result.json')
    need(z['status']=='SCOPED_R11_LIVE_BOUND_ORGANIZATION_PASS' and z['stage_binding_checks']==5520 and z['original_native_cycles']==11 and z['eligible']==[920,580,580,580,580,0] and z['empty_scope_no_payload'] is True,'R11_probe_scope')
    result=dict(z,status=STATUS,stage_obligations=56,original_R10_relation=fixed,native_runtime_blobs=n,fixed_main=prior.MAIN_OBSERVED,fixed_main_tree=prior.MAIN_OBSERVED_TREE,overlay_blobs=overlays,source_retirement=False,complete_runtime_dependency_proof=False,all_stage_operational_connections_certified=False,production_authority=False,original_r24_r25_authentication=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,full_R6_scope_launch_authorized=False,operational_successor_authorized=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,lean_executed=False,scope='six actual original read-worker fixture scopes; original 920 binding identities and finite native candidate gate connected to fresh actual read and view observations; local view transactions only; no new credential or full integration')
    write(out/'result.json',result);verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
