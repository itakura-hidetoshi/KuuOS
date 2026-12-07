"""Fixed 56-stage preservation frontier and native constructor comparison.

No path omitted by preference. Historical source and current main are
separate Git identities. The successful frontier audit is not integration,
authorization, an exhaustive dependency proof, or general refinement.
"""
from pathlib import Path
from collections import Counter
from hashlib import sha256,sha1
import copy,json,os,subprocess,sys,tempfile

CORE=Path(__file__).resolve().parent.parent
REPO=CORE.parents[1]
HERE=CORE/'integration'
BASE='56aaf80208c4fd810f8668864ebcd80687315ccb'
BASE_TREE='7aca3597f96d698193697985c25c2c983a850712'
BASE_SUBTREE='fa2ac8683884f09aeeb46084a4dc7a14fbc1c782'
MAIN='dce57c3ac431a4d6b27ebcad2e156bc770198515'
MAIN_TREE='66ad849656591a8b396ddf22c6d30a584d8ba5da'
HIST='20bff292bf132a629ebcb754409552e14dbb9aa6'
HIST_TREE='5a2ece3fc3c556c5e0387e015ef69db4539d5d07'
INVENTORY='r1-r56-reassembly-inventory-20261206.json'
INV_PIN='4adcc9f10d172f940ffd0740ce0a79804b4bfe18'
INDEX='r1-r56-workflow-index-20261206.json'
INDEX_PIN='b1e422526afda8cd93563cb16c72e913716548d8'
R3_RUNNER='230d318528c427d47277375b4249393b7dd38979'
R3_ADAPTER='2bb836f8c4970adc56c27d18b465452046af6093'
MAIN_ENTRY='0fa39454998d055c64fcc9c661933f90fa850f48'
MAIN_TEST='631ef1738d353e8b397f25c48664ac8961c20180'
R3_RECEIPT='56e86bf4ac08fd1cad42c2da9b38d404fe2e718c'
R3_RESULT='677e8b07a782d8e70c615882de13d0c386178789366afdbce3795eed733fb1a8'
R3_STORE=CORE/'memoryos/evidence/adaptive-v8-r3-independent'
def need(ok,reason):
    if not ok:raise ValueError(reason)
def h(b):return sha256(b).hexdigest()
def blob_bytes(b):return sha1(b'blob '+str(len(b)).encode()+b'\0'+b).hexdigest()
def blob(p):return blob_bytes(Path(p).read_bytes())
def seal(x):return json.dumps(x,sort_keys=True,separators=(',',':'),ensure_ascii=False,allow_nan=False).encode()
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def read(p):return json.loads(Path(p).read_bytes())
def git(*args):
    return subprocess.check_output(['git','--no-replace-objects','-C',str(REPO),*args],env={**os.environ,'GIT_NO_LAZY_FETCH':'1','GIT_TERMINAL_PROMPT':'0'})
def object_tree(ref):return git('rev-parse',ref+'^{tree}').decode().strip()
def tree_map(ref,path):
    result={}
    for row in git('ls-tree','-r','-z',ref,path).split(b'\0'):
        if not row:continue
        prefix,p=row.split(b'\t',1);mode,kind,oid=prefix.decode().split();p=p.decode()
        need(kind=='blob' and mode in ('100644','100755') and p not in result,'tree_entry:'+p)
        result[p]=(mode,oid)
    return result
def validate(inv,index,reference=None):
    need([x['stage'] for x in inv['stages']]==list(range(1,57)),'all_56_stages_required')
    need([x['stage'] for x in index['stages']]==list(range(1,57)),'workflow_stage_domain')
    need(all(x['integrated'] is False and x['allow_omit'] is False and x['destination_status']=='REASSEMBLY_REQUIRED' for x in inv['stages']),'no_integration_promotion')
    need([x['stage'] for x in inv['stages'] if x['primary_source'] is None]==[24,25],'missing_originals_preserved')
    need(len(inv['remaining_obstructions'])==11,'all_obstructions_required')
    originals={x['path']:x['blob'] for x in inv['original_inventory']};workflows={x['path']:x['blob'] for x in inv['historical_workflows']}
    assigned=[x for s in index['stages'] for x in s['workflows']]
    need(len(originals)==len(inv['original_inventory'])==344 and len(workflows)==len(inv['historical_workflows'])==82,'original_inventory')
    need(len(assigned)==82 and {x['path']:x['blob'] for x in assigned}==workflows and not index['unassigned'],'workflow_inventory')
    need(index['inventory']['blob']==INV_PIN,'workflow_source_binding')
    if reference is not None:need(inv==reference[0] and index==reference[1],'pinned_mapping_changed')
    return originals,workflows
def verify_retention():
    need(object_tree(BASE)==BASE_TREE and object_tree(MAIN)==MAIN_TREE and object_tree(HIST)==HIST_TREE,'fixed_git_trees')
    inv=read(HERE/INVENTORY);idx=read(HERE/INDEX)
    need(blob(HERE/INVENTORY)==INV_PIN and blob(HERE/INDEX)==INDEX_PIN,'inventory_pin')
    originals,workflows=validate(inv,idx)
    recovered={x['path']:x['blob'] for x in inv['recovered_this_turn']}
    need(len(recovered)==10,'recovery_inventory')
    for p,oid in {**originals,**workflows,**recovered}.items():
        f=REPO/p;need(f.is_file() and not f.is_symlink() and blob(f)==oid,'retained_blob:'+p)
    parent=tree_map(BASE,'research/minimal_core')
    # Re-hash the complete retained research subtree from actual ordinary
    # checkout bytes, not just its indexed primary files.
    total=0
    for p,(mode,oid) in parent.items():
        f=REPO/p;need(f.is_file() and not f.is_symlink(),'retained_file:'+p)
        b=f.read_bytes();need(blob_bytes(b)==oid,'retained_parent_byte:'+p);total+=len(b)
    for x in inv['stages']:
        for p in x['tracked_paths']:need(p in parent,'stage_path:'+p)
        if x['primary_source'] is not None:
            s=x['primary_source'];need(parent[s['path']][1]==s['blob'],'stage_primary:'+str(x['stage']))
    need(blob(R3_STORE/'receipt.json')==R3_RECEIPT,'R3_independent_receipt')
    rec=read(R3_STORE/'receipt.json')
    need(rec['status']=='SCOPED_ADAPTIVE_V8_R3_INDEPENDENT_PASS' and rec['tested_head']=='85ff51a0f556a687e676879da3910c56e77e6be3','R3_independent_identity')
    actual={str(x.relative_to(R3_STORE)):h(x.read_bytes()) for x in R3_STORE.rglob('*') if x.is_file() and x.name!='receipt.json'}
    need(actual==rec['files'] and len(actual)==153 and actual['result.json']==R3_RESULT,'R3_independent_bytes')
    need(rec['r55_r56_new_profile_connected'] is True and rec['full_integration'] is False and rec['pending_request_recovery_blocked'] is True,'R3_scope')
    stage_rows=[]
    associations={x['stage']:x['workflows'] for x in idx['stages']}
    for x in inv['stages']:
        stage_rows.append(dict(stage=x['stage'],group=x['group'],role=x['role'],primary_source=x['primary_source'],source_status=x['observation_status'],tracked_paths=x['tracked_paths'],workflows=associations[x['stage']],obligations=x['mandatory_equivalence_and_obstruction_checks'],integration_status='HOLD',authority=False))
    # Each original omission, changed source identity, or unauthorized
    # promotion is independently denied against the pinned original map.
    faults=[]
    def deny(label,change,why):
        v,w=copy.deepcopy(inv),copy.deepcopy(idx);change(v,w)
        try:validate(v,w,(inv,idx))
        except ValueError as e:need(why in str(e),'wrong_refusal:'+label);faults.append(label)
        else:raise ValueError('fault_accepted:'+label)
    deny('omitted_stage',lambda v,w:v['stages'].pop(23),'all_56_stages_required')
    deny('duplicate_stage',lambda v,w:v['stages'].__setitem__(24,copy.deepcopy(v['stages'][23])),'all_56_stages_required')
    deny('promoted_stage',lambda v,w:v['stages'][0].__setitem__('integrated',True),'no_integration_promotion')
    deny('omittable_stage',lambda v,w:v['stages'][23].__setitem__('allow_omit',True),'no_integration_promotion')
    deny('invented_original',lambda v,w:v['stages'][23].__setitem__('primary_source',v['stages'][22]['primary_source']),'missing_originals_preserved')
    deny('erased_obstruction',lambda v,w:v['remaining_obstructions'].pop(),'all_obstructions_required')
    deny('changed_source_pin',lambda v,w:v['stages'][0]['primary_source'].__setitem__('blob','0'*40),'pinned_mapping_changed')
    deny('dropped_workflow',lambda v,w:next(s['workflows'] for s in w['stages'] if s['workflows']).pop(),'workflow_inventory')
    old=tree_map(HIST,'runtime');now=tree_map(MAIN,'runtime')
    changed=[dict(path=p,historical=old[p][1],main=now[p][1]) for p in sorted(old.keys()&now.keys()) if old[p]!=now[p]]
    removed=[dict(path=p,historical=old[p][1]) for p in sorted(old.keys()-now.keys())]
    added=[dict(path=p,main=now[p][1]) for p in sorted(now.keys()-old.keys())]
    need(now['runtime/kuuos_minimal_core_v0_1.py'][1]==MAIN_ENTRY and git('rev-parse',MAIN+':tests/test_kuuos_minimal_core_v0_1.py').decode().strip()==MAIN_TEST,'main_v01_identity')
    return dict(status='HOLD_FULL_INTEGRATION',source_anchor=BASE,source_tree=BASE_TREE,main_anchor=MAIN,main_tree=MAIN_TREE,original_files=len(originals),historical_workflows=len(workflows),recovered_entries=len(recovered),retained_parent_files=len(parent),retained_parent_bytes=total,stage_count=56,stages=stage_rows,remaining_obstructions=inv['remaining_obstructions'],r3_independent_evidence_files=len(actual),r3_result=R3_RESULT,refusals=faults,original_runtime_files=len(old),main_runtime_files=len(now),runtime_delta=dict(changed=changed,removed=removed,added=added),full_integration=False,production_authority=False,execution_permission=False,lean_executed=False)

def native_probe(version,out):
    need(version in ('historical','main'),'native_probe_version')
    commit,tree=(HIST,HIST_TREE) if version=='historical' else (MAIN,MAIN_TREE)
    need(blob(CORE/'r3/run_original_integration.py')==R3_RUNNER and blob(CORE/'r3/typed_handoff_adapter.py')==R3_ADAPTER,'r3_native_probe_source')
    sys.path.insert(0,str(CORE/'r3'))
    import run_original_integration as r3
    need(not any(x=='runtime' or x.startswith('runtime.') for x in sys.modules),'runtime_imported_early')
    spec=tree_map(commit,'runtime')
    # For current main use its own fixed tree identities, NOT the
    # historical entry digest as an assumed current equivalence.
    entries=r3.ENTRY_BLOBS if version=='historical' else {k:spec[k][1] for k in r3.ENTRY_BLOBS}
    with tempfile.TemporaryDirectory(prefix='reassembly-native-') as t:
        root=Path(t);count=r3.copy_runtime(REPO,root,commit=commit,tree=tree,entries=entries)
        sys.dont_write_bytecode=True;sys.path.insert(0,str(root))
        results=r3.run_fixtures(root/'fixtures')
        need(len(results)==24 and all(x['status']==(r3.PASS if x['case']=='positive' else r3.BLOCKED) and x['admission_status']==r3.NO_DATA and not x['authority_granted'] for x in results),'native_constructor_cases')
        loaded={}
        for name,module in tuple(sys.modules.items()):
            f=getattr(module,'__file__',None)
            if not (name=='runtime' or name.startswith('runtime.')) or not f:continue
            f=Path(f).resolve();need(f.is_relative_to(root),'foreign_runtime_import')
            rel=str(f.relative_to(root));need(rel in spec and blob(f)==spec[rel][1],'runtime_loaded_blob')
            loaded[rel]=spec[rel][1]
        write(out,dict(version=version,commit=commit,tree=tree,runtime_blobs_verified=count,loaded_runtime_blobs=loaded,results=results,authority=False))
    print('PASS native constructor probe',version,24,flush=True)

if __name__=='__main__':
    if sys.argv[1]=='native':native_probe(sys.argv[2],Path(sys.argv[3]))
    elif sys.argv[1]=='verify':print('PASS retained 56-stage inventory and parent bytes',verify_retention()['retained_parent_files'])
    else:raise ValueError('unknown_command')
