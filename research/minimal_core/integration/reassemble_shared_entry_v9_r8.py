"""R8 whole-retained-tree catalog, exact recovery, fixed-main native entry."""
import json,sys,tempfile,subprocess
from pathlib import Path
from collections import Counter
from . import reassemble_launch_boundary_v9_r7_independent as prior
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,blob,h,seal,need
PRE=CORE/'evidence/integration/reassembly-v9-r7-launch-boundary-independent'
SAVED='a2c93d8b84412da7375aff92a42f45e666a131d8'
SAVED_TREE='10eeb3c40d0b8a992ee4e5f0f51dff7cd358cf5b'
TESTED='8b2a854a9e3e6e9a1dcda053467f9c8e8a24ead4'
TESTED_TREE='d0276a36efef5da9c91599ea04a8f614351e24d7'
RECEIPT='649e25953ad63e03f1e919ec22b89402d83cc55c'
RESULT='3e67c3394e87052c2fcfa0ddcf2716fe6d5136debdd90bdfdb8157f1368c826a'
ADAPTER='runtime/kuuos_minimal_core_reassembly_v9.py'
TEST='research/minimal_core/integration/test_reassembly_entry_v9_r8.py'
STATUS='SCOPED_REASSEMBLY_V9_R8_SHARED_ENTRY_PASS'
INDEPENDENT=[
 ('reassembly-v9-r1-independent','e7b0ae8889d62d03b7c86ea561409775b23d6060','47792715433',35,'SCOPED_REASSEMBLY_V9_R1_INDEPENDENT_PASS'),
 ('reassembly-v9-r2-recompute-independent','e8c69c4485197cbabeefb1f5589c7290415094fc','47795916827',12,'SCOPED_R27_R29_R30_RECOMPUTATION_INDEPENDENT_PASS'),
 ('reassembly-v9-r3-closed-and-r31-independent','e07939daeb501ea2a7536398269ed29dd6dcfce5','47798407362',67,'SCOPED_REASSEMBLY_V9_R3_INDEPENDENT_PASS'),
 ('reassembly-v9-r4d-c60-and-bound-views-independent','71c61bd7136e66fdee9224f0624b673050523bc5','47810223750',16,'SCOPED_REASSEMBLY_V9_R4D_INDEPENDENT_PASS'),
 ('reassembly-v9-r5-read-boundary-independent','8aa40c972c9706c0eb060bb9d75188fae695b695','47812083205',9,'SCOPED_REASSEMBLY_V9_R5_INDEPENDENT_PASS'),
 ('reassembly-v9-r6-runtime-boundary-independent','672ecd87ebd52777c6eead62bd9bb24a2ead0654','47817155709',58,'SCOPED_REASSEMBLY_V9_R6_INDEPENDENT_PASS'),
 ('reassembly-v9-r7-launch-boundary-independent',RECEIPT,'47822498284',186,prior.STATUS),
]
def read(p):return json.loads(Path(p).read_bytes())
def write(p,v):Path(p).write_bytes(seal(v)+b'\n')
def verify_prior():
    need(blob(Path(prior.__file__))=='8907c3cc6e57f4865a9d3f763c136e3fbbaa72ef','R7_independent_source')
    need(f.object_tree(SAVED)==SAVED_TREE and f.object_tree(TESTED)==TESTED_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==TESTED,'R7_independent_tree')
    rec,relation=prior.verify_prior()
    actual=prior.inventory(PRE);actual.pop('receipt.json');r=read(PRE/'receipt.json')
    need(blob(PRE/'receipt.json')==RECEIPT and actual==r['files'] and len(actual)==186 and actual['result.json']==RESULT and r['tested_head']==TESTED,'R7_independent_all_bytes')
    expected=prior.deterministic(prior.PRE)
    need(len(expected)==140 and all(actual[k]==v for k,v in expected.items()),'R7_140_common_outputs')
    need(prior.check_folders((PRE,),relation)==[r['relation']] and r['relation']==read(PRE/'structural-reconciliation.json'),'R7_independent_relations')
    receipts=[]
    for name,pin,run,count,status in INDEPENDENT:
        p=CORE/'evidence/integration'/name;need(blob(p/'receipt.json')==pin,'receipt_pin:'+name)
        e=read(p/'receipt.json');a=prior.inventory(p);a.pop('receipt.json')
        need(a==e['files'] and len(a)==count and e['run_id']==run and e['status']==status and e['full_integration'] is False and e['production_authority'] is False and e['execution_permission'] is False,'all_independent_bytes:'+name)
        receipts.append(dict(directory=name,receipt_blob=pin,run_id=run,files=count,result_sha256=a['result.json'],status=status,authority=False))
    need(sum(x['files'] for x in receipts)==383,'independent_inventory_total')
    frontier=f.verify_retention()
    need(frontier['stage_count']==56 and frontier['original_files']==344 and frontier['historical_workflows']==82 and frontier['retained_parent_files']==2541 and len(frontier['remaining_obstructions'])==11,'all_preservation_obligations')
    print('PASS R1-R7 all 383 independent evidence hashes and 56-stage original frontier',flush=True)
    return frontier,receipts,r['relation']
def build_catalog(out,frontier,receipts):
    original=f.tree_map(SAVED,'research/minimal_core');workflows=f.tree_map(SAVED,'.github/workflows')
    inv=read(CORE/'integration/r1-r56-reassembly-inventory-20261206.json')
    required={x['path'] for x in inv['historical_workflows']}
    selected={p:v for p,v in workflows.items() if p in required or p.startswith('.github/workflows/minimal-core-')}
    need(required<=set(selected),'all_original_workflows')
    tree={**original,**selected};need(set(f.tree_map(f.BASE,'research/minimal_core'))<=set(original),'whole_original_subtree')
    values={};rows=[]
    for p,(mode,oid) in sorted(tree.items()):
        path=f.REPO/p
        need(path.is_file() and not path.is_symlink(),'ordinary_source:'+p)
        raw=path.read_bytes();want=h(raw)
        need(f.blob_bytes(raw)==oid,'fixed_tree_member:'+p)
        value=(want,oid,len(raw))
        if want in values:need(values[want]==value,'content_identity_conflict')
        else:values[want]=value
        rows.append((p,mode,want))
    objects=[values[k] for k in sorted(values)];ids={v[0]:i for i,v in enumerate(objects)}
    files=[[p,mode,ids[want]] for p,mode,want in rows]
    expanded=[[p,mode,*values[want]] for p,mode,want in rows]
    need([[p,mode,*objects[i]] for p,mode,i in files]==expanded,'lossless_index_expansion')
    pathset=set(tree)
    for stage in frontier['stages']:
        need(set(stage['tracked_paths'])|{x['path'] for x in stage['workflows']}<=pathset,'stage_path_inventory')
        if stage['primary_source'] is not None:need(stage['primary_source']['path'] in pathset,'stage_source')
    recover=[]
    for stage,name,want in [(27,'context_image.json','0c96c904ad2a7a0331445f23bc3527c10fa4109ce410fdd3e734eb25a452e7dd'),(29,'r29_segments.jsonl','15677f5cc35e6c870a2678d93c48b9aa5d2292731b4c47975f6f0b809fda6d13'),(30,'shared_atlas.json','5eae70f36d48b587fb386536a4ea0b3542a7ca4f683fa643550d1839a826f7ae')]:
        paths=[p for p,_,s in rows if s==want and p.endswith('/'+name)]
        need(bool(paths),'recovered_original_output:'+name)
        recover.append(dict(stage=stage,name=name,sha256=want,paths=paths,exact_original_bytes=True,full_original_run_certified=False,authority=False))
    manifest=dict(schema='kuuos_reassembly_v9_r8_catalog_v1',source_anchor=SAVED,source_tree=SAVED_TREE,main_anchor=f.MAIN,main_tree=f.MAIN_TREE,stages=frontier['stages'],remaining_obstructions=frontier['remaining_obstructions'],independent_receipts=receipts,recovered_exact_outputs=recover,files=files,objects=objects,full_integration=False,production_authority=False,execution_permission=False)
    raw=seal(manifest)+b'\n';(out/'catalog.json').write_bytes(raw)
    naive=seal(dict(manifest,files=expanded,objects=[]))+b'\n'
    logical=sum(values[w][2] for _,_,w in rows);distinct=sum(v[2] for v in objects)
    report=dict(retained_files=len(files),retained_research_files=len(original),retained_workflows=len(selected),distinct_content_objects=len(objects),duplicate_path_members=len(files)-len(objects),logical_source_bytes=logical,unique_content_bytes=distinct,duplicate_logical_bytes=logical-distinct,catalog_bytes=len(raw),expanded_metadata_bytes=len(naive),catalog_sha256=h(raw),all_original_paths_preserved=True,payload_copies_created=0,exact_outputs=recover,authority=False)
    write(out/'catalog-audit.json',report)
    return report
def run(out):
    frontier,receipts,relation=verify_prior();out=Path(out);out.mkdir(parents=True,exist_ok=False)
    catalog=build_catalog(out,frontier,receipts)
    # Use the actual canonical main runtime, not the older research branch
    # copy. Overlay only the new adapter in an isolated fixture directory.
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r8-main-native-') as t:
        t=Path(t);n=runner.copy_runtime(f.REPO,t,commit=f.MAIN,tree=f.MAIN_TREE,entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY})
        need(n==2100,'main_runtime_inventory')
        p=t/ADAPTER;need(not p.exists(),'no_main_overwrite')
        raw=(f.REPO/ADAPTER).read_bytes();p.write_bytes(raw)
        test=t/'r8_entry_test.py';test.write_bytes((f.REPO/TEST).read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        opts=['-O'] if sys.flags.optimize else []
        q=subprocess.run([sys.executable,'-I','-B',*opts,'-c',script,str(f.REPO),str(t),str(test),str(f.REPO),str(out/'catalog.json'),catalog['catalog_sha256'],str(out/'entry-result.json')],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=900)
        if q.returncode:
            sys.stdout.buffer.write(q.stdout);sys.stderr.buffer.write(q.stderr);raise ValueError('entry_fixture_failure:'+str(q.returncode))
        e=read(out/'entry-result.json');need(e['status']=='SCOPED_R8_NATIVE_AND_MEMORY_ENTRY_PASS' and e['commits']==38 and len(e['roots'])==25 and e['exact_reactivation'] is True,'main_entry_result')
        need(f.blob_bytes(p.read_bytes())==f.blob_bytes(raw),'adapter_unchanged')
    write(out/'frontier-reconciliation.json',dict(stages=frontier['stages'],remaining_obstructions=frontier['remaining_obstructions'],independent_receipts=receipts,r7_relation=relation,authority=False))
    report=dict(status=STATUS,stage_obligations=56,original_inventory=344,historical_workflows=82,original_obstructions=11,independent_evidence_files=383,catalog=catalog,native_runtime_blobs=n,native_commits=e['commits'],native_stores=len(e['native']),historical_roots=len(e['roots']),entry_refusals=len(e['refusals']),selective_activation=True,exact_reactivation=True,source_retirement=False,all_stage_operational_connections_certified=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,operational_successor_authorized=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False,scope='fixed whole retained research tree and workflow catalog; actual six native main store commits and original selective historical root recovery through one additive runtime entry; no automatic authority or complete operational integration')
    write(out/'result.json',report);verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
