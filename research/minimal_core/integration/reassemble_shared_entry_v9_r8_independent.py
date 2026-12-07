"""R8 independent exact Git-tree catalog and original native/MemoryOS oracle."""
import json,os,sys,tempfile,subprocess,shutil
from pathlib import Path
from collections import Counter
from . import reassemble_shared_entry_v9_r8 as candidate
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,blob,h,seal,need
PRE=CORE/'evidence/integration/reassembly-v9-r8-shared-entry'
CANDIDATE='1b6f49901eca2dee470e8a78adedc37b853e06a8'
CANDIDATE_TREE='280c6cac80410a41efcda0991861b81b05b685de'
SAVED='8b403383e8868dbe7684eef4c09a185b8d73fe81'
SAVED_TREE='1ebbafc98fdecae80411debf4eaaadabc0cf5faa'
SOURCE='7c715383af9ccf42a61715f38fc3956152e38439'
ADAPTER='716af346ec734defa72e6e9942c2d2b99824f1d7'
TEST='45ec5bc57fe971d74235baddccc305b47fccb730'
RECEIPT='d5a147e377c3a9e48ac4971ce2232fa236b763a9'
RESULT='71318e2e4d56926622fe9651fe6190a464eb707455c53236964f077ef204f6db'
CATALOG='5957b3ad8bf7da7b9eaca921330680114d74072231ffbd8c1ac4d1563d128e5a'
STATUS='SCOPED_REASSEMBLY_V9_R8_INDEPENDENT_PASS'
PROBE=CORE/'integration/probe_shared_entry_v9_r8_independent.py'
def read(p):return json.loads(Path(p).read_bytes())
def digest(x):return h(seal(x))
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def inventory(p):return candidate.prior.inventory(p)
def canonical(p):
    raw=Path(p).read_bytes();x=json.loads(raw)
    need(seal(x)+b'\n'==raw,'canonical:'+Path(p).name);return x
def verify_prior():
    need(blob(Path(candidate.__file__))==SOURCE and blob(f.REPO/candidate.ADAPTER)==ADAPTER and blob(f.REPO/candidate.TEST)==TEST,'fixed_R8_sources')
    need(blob(PRE/'receipt.json')==RECEIPT and f.object_tree(SAVED)==SAVED_TREE and f.object_tree(CANDIDATE)==CANDIDATE_TREE and f.git('rev-parse',SAVED+'^').decode().strip()==CANDIDATE and f.git('rev-parse',CANDIDATE+'^').decode().strip()==candidate.SAVED,'R8_fixed_trees')
    rec=read(PRE/'receipt.json');actual=inventory(PRE);actual.pop('receipt.json')
    need(actual==rec['files'] and len(actual)==6 and actual['result.json']==RESULT and actual['catalog.json']==CATALOG,'R8_all_six_hashes')
    need(rec['tested_head']==CANDIDATE and rec['run_id']=='47824818375' and rec['normal_optimized_deterministic_equal'] is True and rec['timing_equality_claimed'] is False and rec['full_integration'] is False and rec['production_authority'] is False,'R8_receipt_scope')
    need((PRE/'preflight.log').read_text().count('PASS R1-R7 all 383 independent evidence hashes and 56-stage original frontier')==2,'both_preflight_modes')
    fixed=candidate.verify_prior()
    print('PASS six R8 sandbox hashes and all fixed R1-R7 predecessor evidence',flush=True)
    return rec,fixed

def source_tree():
    # Enumerate the fixed parent, then read actual Git objects in one
    # batch. This oracle is independent of the builder's working-tree scan.
    inv=read(CORE/'integration/r1-r56-reassembly-inventory-20261206.json')
    required={x['path'] for x in inv['historical_workflows']}
    expected={}
    for row in f.git('ls-tree','-r','-z',candidate.SAVED,'research/minimal_core','.github/workflows').split(b'\0'):
        if not row:continue
        head,path=row.split(b'\t',1);mode,kind,oid=head.decode().split();path=path.decode()
        if not (path.startswith('research/minimal_core/') or path in required or path.startswith('.github/workflows/minimal-core-')):continue
        need(kind=='blob' and mode in ('100644','100755') and path not in expected,'git_tree_member')
        expected[path]=(mode,oid)
    need(len(expected)==3464 and sum(p.startswith('research/minimal_core/') for p in expected)==3339 and required<=set(expected),'fixed_catalog_domain')
    for x in inv['original_inventory']+inv['historical_workflows']+inv['recovered_this_turn']:
        need(expected[x['path']][1]==x['blob'],'original_member:'+x['path'])
    oids=sorted({v[1] for v in expected.values()});need(len(oids)==1830,'distinct_git_blobs')
    proc=subprocess.run(['git','--no-replace-objects','-C',str(f.REPO),'cat-file','--batch'],input=b''.join(x.encode()+b'\n' for x in oids),stdout=subprocess.PIPE,stderr=subprocess.PIPE,env={**os.environ,'GIT_NO_LAZY_FETCH':'1','GIT_TERMINAL_PROMPT':'0'},timeout=300)
    need(proc.returncode==0,'git_object_batch')
    data=proc.stdout;pos=0;objects={}
    for oid in oids:
        end=data.index(b'\n',pos);header=data[pos:end].decode().split()
        need(len(header)==3 and header[:2]==[oid,'blob'],'git_object_header')
        size=int(header[2]);start=end+1;raw=data[start:start+size];pos=start+size+1
        need(len(raw)==size and data[pos-1:pos]==b'\n' and f.blob_bytes(raw)==oid,'git_object_bytes:'+oid)
        objects[oid]=[h(raw),oid,size]
    need(pos==len(data) and len({v[0] for v in objects.values()})==len(objects),'git_objects_exact')
    # Check path identity separately, including the retained checkout bytes.
    expanded=[]
    for p,(mode,oid) in sorted(expected.items()):
        q=f.REPO/p;raw=q.read_bytes();want=objects[oid]
        need(q.resolve()==q and not q.is_symlink() and [h(raw),f.blob_bytes(raw),len(raw)]==want,'checkout_member:'+p)
        expanded.append([p,mode,*want])
    return expected,objects,expanded

def reconcile(folder,fixed,oracle):
    folder=Path(folder);frontier,receipts,r7=fixed;expected,objects,expanded=oracle
    m=canonical(folder/'catalog.json');a=canonical(folder/'catalog-audit.json');e=canonical(folder/'entry-result.json');r=canonical(folder/'result.json')
    need(h((folder/'catalog.json').read_bytes())==CATALOG,'catalog_sha256')
    need(m['schema']=='kuuos_reassembly_v9_r8_catalog_v1' and m['source_anchor']==candidate.SAVED and m['source_tree']==candidate.SAVED_TREE and m['main_anchor']==f.MAIN and m['main_tree']==f.MAIN_TREE,'fixed_catalog_anchors')
    need(m['stages']==frontier['stages'] and m['remaining_obstructions']==frontier['remaining_obstructions'] and m['independent_receipts']==receipts,'exact_56_obligations')
    need(all(m[k] is False for k in ('full_integration','production_authority','execution_permission')),'catalog_limits')
    obj=sorted(objects.values())
    need(m['objects']==obj and len(m['files'])==len(expected) and [[p,mode,*obj[i]] for p,mode,i in m['files']]==expanded,'lossless_index_expansion')
    need({i for _,_,i in m['files']}==set(range(len(obj))),'all_objects_referenced')
    paths={x[0]:x[1:] for x in expanded}
    for stage in m['stages']:
        required=set(stage['tracked_paths'])|{x['path'] for x in stage['workflows']}
        need(required<=set(paths) and stage['integration_status']=='HOLD' and stage['authority'] is False,'stage_domain')
        for wf in stage['workflows']:need(paths[wf['path']][2]==wf['blob'],'workflow_pin')
        if stage['primary_source'] is not None:
            p=stage['primary_source'];need(paths[p['path']][2]==p['blob'],'primary_pin')
    recovered=[]
    for n,name,want in [(27,'context_image.json','0c96c904ad2a7a0331445f23bc3527c10fa4109ce410fdd3e734eb25a452e7dd'),(29,'r29_segments.jsonl','15677f5cc35e6c870a2678d93c48b9aa5d2292731b4c47975f6f0b809fda6d13'),(30,'shared_atlas.json','5eae70f36d48b587fb386536a4ea0b3542a7ca4f683fa643550d1839a826f7ae')]:
        p=[x[0] for x in expanded if x[0].endswith('/'+name) and x[2]==want]
        need(len(p)==2,'recovered_output_aliases')
        recovered.append(dict(stage=n,name=name,sha256=want,paths=p,exact_original_bytes=True,full_original_run_certified=False,authority=False))
    need(m['recovered_exact_outputs']==recovered,'exact_recovery_not_full_replay')
    logical=sum(x[4] for x in expanded);unique=sum(x[2] for x in obj)
    catalog_bytes=len((folder/'catalog.json').read_bytes());metadata=len(seal(dict(m,files=expanded,objects=[]))+b'\n')
    audit=dict(retained_files=len(expanded),retained_research_files=3339,retained_workflows=125,distinct_content_objects=len(obj),duplicate_path_members=len(expanded)-len(obj),logical_source_bytes=logical,unique_content_bytes=unique,duplicate_logical_bytes=logical-unique,catalog_bytes=catalog_bytes,expanded_metadata_bytes=metadata,catalog_sha256=CATALOG,all_original_paths_preserved=True,payload_copies_created=0,exact_outputs=recovered,authority=False)
    need(a==audit==r['catalog'] and (logical,unique,catalog_bytes,metadata)==(48634772,26089530,726111,894356),'independent_size_accounting')
    need(canonical(folder/'frontier-reconciliation.json')==dict(stages=frontier['stages'],remaining_obstructions=frontier['remaining_obstructions'],independent_receipts=receipts,r7_relation=r7,authority=False),'frontier_exact')
    need(r['status']==candidate.STATUS and r['stage_obligations']==56 and r['original_inventory']==344 and r['historical_workflows']==82 and r['independent_evidence_files']==383 and r['native_runtime_blobs']==2100 and r['native_commits']==38 and r['native_stores']==6 and r['historical_roots']==25 and r['entry_refusals']==34 and r['original_obstructions']==11,'R8_summary_counts')
    need(all(r[k] is False for k in ('full_integration','production_authority','execution_permission','lean_executed','source_retirement','all_stage_operational_connections_certified','full_R6_scope_launch_authorized','actual_inflight_death_recovered','global_old_route_revocation','operational_successor_authorized','original_R33_R1_recovered','original_R33_R2_certified','original_r24_r25_authentication')) and r['selective_activation'] is True and r['exact_reactivation'] is True,'R8_scope')
    need(e['status']=='SCOPED_R8_NATIVE_AND_MEMORY_ENTRY_PASS' and e['commits']==38 and e['stage_obligations']==56 and e['original_obstructions']==11 and e['exact_reactivation'] is True and all(e[k] is False for k in ('authority','full_integration','execution_permission')),'entry_scope')
    names=['DecisionOS','PlanOS','ActOS','ObserveOS','VerifyOS','LearnOS']
    faults=['missing_catalog_pin','changed_catalog','unknown_stage','boolean_stage','unknown_member','cross_stage','synthetic_not_root']+[name+'_'+kind+'_tip' for name in names for kind in ('missing','history','source','stale')]+['missing_distinct_alias','corrupt_distinct_alias','symlink_alias']
    need(e['refusals']==faults and len(faults)==34,'exact_refusal_inventory')
    need([v['os'] for v in e['native']]==names and [v['commits'] for v in e['native']]==[9,7,6,6,5,5],'native_counts')
    single=e['selective_single_root'];last=e['history_before_retirement']
    need(single['root_requests']==single['root_decodes']==1 and single['object_decodes']==13 and single['template_decodes']==14 and single['compact_bytes']==82034 and last['peak_resident_bytes']<=last['budget']==16384,'selective_scope')
    return dict(catalog=a,entry=e)

def entry_probe(catalog,out,expected):
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as runner
    with tempfile.TemporaryDirectory(prefix='r8-independent-main-') as t:
        t=Path(t);n=runner.copy_runtime(f.REPO,t,commit=f.MAIN,tree=f.MAIN_TREE,entries={'runtime/kuuos_minimal_core_v0_1.py':f.MAIN_ENTRY})
        need(n==2100,'main_runtime_count')
        p=t/candidate.ADAPTER;need(not p.exists(),'no_native_overwrite')
        p.write_bytes((f.REPO/candidate.ADAPTER).read_bytes());need(blob(p)==ADAPTER,'overlay_source')
        q=t/'r8_independent_probe.py';q.write_bytes(PROBE.read_bytes())
        script='import sys,runpy;sys.path.insert(0,sys.argv[1]);sys.path.insert(0,sys.argv[2]);sys.argv=sys.argv[3:];runpy.run_path(sys.argv[0],run_name="__main__")'
        proc=subprocess.run([sys.executable,'-I','-B',*(['-O'] if sys.flags.optimize else []),'-c',script,str(f.REPO),str(t),str(q),str(f.REPO),str(catalog),CATALOG,str(out)],stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=900)
        if proc.returncode:
            sys.stdout.buffer.write(proc.stdout);sys.stderr.buffer.write(proc.stderr);raise ValueError('independent_entry_probe_failure:'+str(proc.returncode))
        need(blob(p)==ADAPTER,'overlay_unchanged')
    x=canonical(out);e=expected['entry'];m=read(catalog)
    need(x['status']=='SCOPED_R8_INDEPENDENT_ENTRY_PROBE_PASS' and x['member_count']==3464 and x['all_member_identities_distinct'] is True and x['original_native']==e['native'] and x['native_commits']==38,'actual_entry_and_original_native')
    need({k:v['sha256'] for k,v in x['roots'].items()}==e['roots'] and len(x['roots'])==25 and len(x['root_runs'])==2 and x['root_runs'][0]==x['root_runs'][1],'original_memory_and_reactivation')
    need(len(x['stage_observations'])==len(x['stage_cross_scope_refusals'])==56 and all(v['integration_status']=='HOLD' and v['authority'] is False for v in x['stage_observations']),'stage_probe_scope')
    need(all(x[k] is False for k in ('authority','full_integration','execution_permission')),'probe_authority')
    # Independently bind actual member and stage observations to the
    # externally pinned catalog, including every alias identity.
    ids={};rows=[]
    for path,mode,i in m['files']:
        want,oid,size=m['objects'][i];identity=digest([CATALOG,path,mode,oid,want])
        ids[path]=identity;rows.append([path,want,oid,size,identity])
    need(x['member_observations_sha256']==digest(rows) and len(set(ids.values()))==3464,'all_member_observation_identity')
    for v,stage in zip(x['stage_observations'],m['stages'],strict=True):
        paths=set(stage['tracked_paths'])|{w['path'] for w in stage['workflows']}
        if stage['primary_source'] is not None:paths.add(stage['primary_source']['path'])
        need(v==dict(stage=stage['stage'],members=len(paths),members_sha256=digest([[p,ids[p]] for p in sorted(paths)]),integration_status='HOLD',authority=False),'all_stage_member_observations')
    need(x['stage_member_checks']==sum(v['members'] for v in x['stage_observations']),'stage_member_total')
    return x

def compare(normal,optimized,out):
    normal,optimized,out=map(Path,(normal,optimized,out));rec,fixed=verify_prior()
    expected=dict(rec['files']);expected.pop('preflight.log')
    need(len(expected)==5 and inventory(normal)==inventory(optimized)==expected,'all_five_recomputed_outputs')
    oracle=source_tree();a=reconcile(normal,fixed,oracle)
    need(reconcile(optimized,fixed,oracle)==reconcile(PRE,fixed,oracle)==a,'structural_reconciliation')
    need(not out.exists(),'independent_evidence_exists');shutil.copytree(normal,out)
    x=entry_probe(normal/'catalog.json',out/'independent-entry-probe.json',a)
    summary=dict(status=STATUS,sandbox_head=CANDIDATE,sandbox_saved_head=SAVED,sandbox_receipt_blob=RECEIPT,sandbox_evidence_files=6,deterministic_files=5,normal_optimized_sandbox_equal=True,timing_equality_claimed=False,result_sha256=RESULT,catalog_sha256=CATALOG,catalog=a['catalog'],stage_obligations=56,original_obstructions=11,independent_predecessor_files=383,git_object_bytes_checked=1830,all_catalog_paths_retrieved=3464,all_stage_member_checks=x['stage_member_checks'],stage_cross_scope_refusals=56,native_stores=6,native_commits=38,native_original_hashes_equal=True,entry_refusals=34,historical_roots=25,root_reactivation_checks=50,exact_original_roots_equal=True,source_retirement=False,all_stage_operational_connections_certified=False,full_R6_scope_launch_authorized=False,actual_inflight_death_recovered=False,global_old_route_revocation=False,operational_successor_authorized=False,original_R33_R1_recovered=False,original_R33_R2_certified=False,original_r24_r25_authentication=False,full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)
    write(out/'independent-comparison.json',summary);print(json.dumps(summary,sort_keys=True),flush=True)
if __name__=='__main__':
    if sys.argv[1]=='verify':
        _,fixed=verify_prior();reconcile(PRE,fixed,source_tree());print('PASS independent exact 3464 paths and 1830 Git object bytes, 56 stage obligations',flush=True)
    elif sys.argv[1]=='compare':compare(*sys.argv[2:])
    else:raise ValueError('unknown_command')
