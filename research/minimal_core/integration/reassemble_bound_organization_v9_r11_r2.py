"""R11 R2: exact byte-input repair plus durable per-scope observations.

The R1 runtime adapter and all original acceptance/refusal conditions remain
unchanged. Retain the original failed probe, logs and fixed Git identities.
Reproduce the actual bytes-only hash TypeError, verify all four source
hashes, and replay the complete original fixture with two corrected calls.
Checkpoints only record completed worker stops; never fabricate a result.
"""
import ast,hashlib,json,sys
from pathlib import Path
from unittest.mock import patch
from . import reassemble_bound_organization_v9_r11 as original
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need

FAIL=CORE/'evidence/integration/reassembly-v9-r11-bound-organization-failure-47914613488-1'
FAILED='0c7cce24d55eb860c45c6d463781cf09853a8fd8'
FAILED_TREE='526476147838f17c7c40934678d7ab6a416d7bb0'
FAILED_SAVED='0a0b21a5f94711b246a114eac0587883ef13a49f'
FAILED_SAVED_TREE='6d7cf7df52e80f1af10ae5c04c84f395c4462616'
PROBE=CORE/'integration/probe_bound_organization_v9_r11_r2.py'
PROBE_R1='cccd03b0cd1773abc3316318fa39f0ded51cb548'
RUNNER_R1='df8c27e62caaefc652454028f9ecbfada6981ccb'
ADAPTER='b3bfcad8c36ae336a7dc0baad5406899bab752d2'
BASE_ADAPTER='716af346ec734defa72e6e9942c2d2b99824f1d7'
STATUS='SCOPED_REASSEMBLY_V9_R11_R2_BOUND_ORGANIZATION_PASS'
EDITS=json.loads("[[\"blob(Path(lc.__file__))\",\"blob(Path(lc.__file__).read_bytes())\"],[\"blob(Path(m.__file__))\",\"blob(Path(m.__file__).read_bytes())\"],[\"            prior_port=None;prior_ready=None;stale=None;rollback=None\",\"            prior_port=None;prior_ready=None;stale=None;rollback=None\\n            (out/'stage-evidence').mkdir(exist_ok=False)\"],[\"                    rev=tuple(rd['state']['revoked'])\",\"                    rev=tuple(rd['state']['revoked'])\\n                    stage_mode_reads={m:model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}\"],[\"                    need(initial_observation==final_observation,'same_stage_reobservation')\",\"                    need(initial_observation==final_observation,'same_stage_reobservation')\\n                    if not eligible:need({m:model.io.get(m+'.json_reads',0) for m in ('coarse','exact')}==stage_mode_reads,'whole_empty_stage_no_view_payload')\"],[\"                    print('PASS R11 live scope',i,'roots',len(scan['archive_accepted']),'eligible',len(eligible),flush=True)\",\"                    stage_scope=scan['scope']['bundle']\\n                    write(out/'stage-evidence'/f'{i}.json',dict(stage=stages[-1],transitions=transitions[-1],gates=[x for x in gate_records if x['stage']==i],observations={k:v for k,v in observations.items() if v['scope']==stage_scope},faults=[x for x in faults if x['stage']==i],rollback=rollback if i==1 else None,worker_stop_observed=True,authority=False))\\n                    print('PASS R11 live scope',i,'roots',len(scan['archive_accepted']),'eligible',len(eligible),flush=True)\"]]")
EVIDENCE={
 'preflight.log':('274ae834059f7875dc4dbbaf57a68d4bd52010b2','8f9bf412d9a37ad95e61be617a76d66c6b4e34515905b4520c7d3d1fa4fa2637',3100),
 'reassembly-v9-r11-bound-organization-normal.log':('194f4ef115402efcfe44a7d0fbe941ba9aeaaf48','5a2ac8ab97f6d5bf694e5b6183d4077f2de3b19a95e59674a017a8175a6707e2',3640),
 'tested-head.txt':('61d5307dffea006214fe941fc229da61b4ac8aa9','51935a222fe5dc93d59389d6d00dfac4dd74027e0fe450304ad8556b917f7733',41),
}
def read(p):return json.loads(Path(p).read_bytes())
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def verify_prior():
    need(blob(Path(original.__file__))==RUNNER_R1 and blob(original.PROBE)==PROBE_R1 and blob(f.REPO/original.ADAPTER)==ADAPTER,'R11_original_sources')
    need(f.object_tree(FAILED)==FAILED_TREE and f.object_tree(FAILED_SAVED)==FAILED_SAVED_TREE and f.git('rev-parse',FAILED_SAVED+'^').decode().strip()==FAILED and f.git('rev-parse',FAILED+'^').decode().strip()==original.SAVED,'R11_failed_history')
    need({p.name for p in FAIL.iterdir()}==set(EVIDENCE),'failure_ordinary_inventory')
    for name,(oid,sha,size) in EVIDENCE.items():
        p=FAIL/name;b=p.read_bytes()
        need(not p.is_symlink() and blob(p)==oid and h(b)==sha and len(b)==size,'failure_exact_bytes:'+name)
    need((FAIL/'tested-head.txt').read_text()==FAILED+'\n','failed_head')
    log=(FAIL/'reassembly-v9-r11-bound-organization-normal.log').read_text()
    need("TypeError: object of type 'PosixPath' has no len()" in log and 'need(blob(Path(lc.__file__))' in log and 'ValueError: R11_probe_failure' in log and 'PASS all 54 R10 independent files' in log and 'PASS R11 live scope' not in log,'R1_actual_failure_before_workers')
    text=original.PROBE.read_text()
    for before,after in EDITS:
        need(text.count(before)==1,'exact_probe_edit_site')
        text=text.replace(before,after,1)
    need(PROBE.read_text()==text,'only_declared_probe_edits')
    tree=ast.parse(PROBE.read_bytes(),filename=str(PROBE));compile(tree,str(PROBE),'exec')
    calls=[n for n in ast.walk(tree) if isinstance(n,ast.Call) and isinstance(n.func,ast.Name) and n.func.id=='blob']
    need(len(calls)==2 and all(len(n.args)==1 and isinstance(n.args[0],ast.Call) and isinstance(n.args[0].func,ast.Attribute) and n.args[0].func.attr=='read_bytes' for n in calls),'all_probe_blob_calls_are_bytes')
    # Evaluate the exact original pure hash definition, not a substitute.
    base=f.REPO/'runtime/kuuos_minimal_core_reassembly_v9.py'
    need(blob(base)==BASE_ADAPTER,'original_bytes_hash_source')
    defs=[n for n in ast.parse(base.read_bytes()).body if isinstance(n,ast.FunctionDef) and n.name=='blob']
    need(len(defs)==1,'bytes_hash_definition')
    env=dict(sha1=hashlib.sha1)
    exec(compile(ast.Module(body=defs,type_ignores=[]),str(base),'exec'),env)
    path=CORE/'r22/lifecycle_common.py'
    try:env['blob'](path)
    except TypeError as ex:need(str(ex)=="object of type 'PosixPath' has no len()",'same_original_type_error')
    else:raise ValueError('original_failure_not_reproduced')
    need(env['blob'](path.read_bytes())==blob(path)=='2724d61bf605936d6fed48715a5c9215791dc265','fixed_lifecycle_byte_hash')
    native={
      'runtime/kuuos_self_organization_cycle_v0_78.py':'143209ae860586c251a05681093d23886ae9a005',
      'runtime/kuuos_self_organization_types_v0_78.py':'2e1f28a6df730df1e30849ac8d6dd8c2ec3e1678',
      'runtime/kuuos_self_organization_supervisor_v0_78.py':'23104ccf8be935524f9b5bab6bf1bb6ba0cbe43b',
    }
    main=original.prior.MAIN_OBSERVED
    for name,oid in native.items():
        raw=f.git('show',main+':'+name)
        need(env['blob'](raw)==f.blob_bytes(raw)==oid,'fixed_native_byte_hash:'+name)
    relation=original.verify_prior()
    print('PASS R11 R1 three ordinary failure files, exact TypeError reproduced, all four source byte pins and R10 independent evidence',flush=True)
    return relation

def run(out):
    prior=verify_prior();out=Path(out)
    old_probe=original.PROBE
    with patch.object(original,'PROBE',PROBE):original.run(out)
    need(original.PROBE==old_probe,'runner_binding_restored')
    result=read(out/'result.json');z=read(out/'probe-result.json')
    need(result['status']==original.STATUS and result['original_R10_relation']==prior and result['overlay_blobs'][original.ADAPTER]==ADAPTER,'runtime_adapter_retained')
    need(z['stage_binding_checks']==5520 and z['original_native_cycles']==11 and z['additional_native_cycles']==2 and z['all_original_cycles_equal'] is True and z['empty_scope_no_payload'] is True,'original_probe_requirements')
    need(z['counts']=={'ADOPTED_LOCAL_VIEW':1740,'NO_CHANGE':1500,'HOLD:revoked_dependency':2280} and z['eligible']==[920,580,580,580,580,0],'original_partition')
    stages=read(out/'stages.json');transitions=read(out/'bound-transitions.json')
    gates=read(out/'gate-observations.json');observations=read(out/'joint-observations.json')
    faults=read(out/'refusals.json');native=read(out/'native-cycles.json')
    paths=out/'stage-evidence'
    need({p.name for p in paths.iterdir()}=={f'{i}.json' for i in range(1,7)},'six_completed_stage_receipts')
    reconstructed={};allg=[];allfaults=[]
    for i,(s,t) in enumerate(zip(stages,transitions,strict=True),1):
        ck=read(paths/f'{i}.json')
        need(ck['stage']==s and ck['transitions']==t and ck['worker_stop_observed'] is True and ck['authority'] is False,'checkpoint_exact_stage:'+str(i))
        need(ck['rollback']==(native['rollback'] if i==1 else None),'checkpoint_rollback')
        need(not set(reconstructed)&set(ck['observations']),'separate_stage_observations')
        reconstructed.update(ck['observations']);allg+=ck['gates'];allfaults+=ck['faults']
        need(all(x['stage']==i for x in ck['gates']+ck['faults']),'checkpoint_scope')
    need(reconstructed==observations and allg==gates and allfaults==faults,'complete_stage_checkpoint_reconciliation')
    write(out/'repair-reconciliation.json',dict(status=STATUS,failed_run=47914613488,failed_job=146960976495,failed_head=FAILED,failed_saved_head=FAILED_SAVED,failed_artifact_id=16103270416,failed_artifact_bytes=2145,failed_artifact_sha256='51f222b583a8acfcc9e4762637c300df71eb694797fcd7cb877f61537b73f510',failed_artifact_members=2,failed_ordinary_files=3,failed_ordinary_bytes=6781,failed_artifact_audit_scope='Downloaded actual ZIP; SHA-256 and CRC verified before submission; CI rechecks all three retained ordinary files, including two exact member bytes',failed_ordinary_hashes_verified=True,original_type_error_reproduced=True,corrected_byte_call_sites=2,verified_source_hashes=4,original_runtime_unchanged=True,completed_stage_checkpoints=6,whole_empty_stage_no_view_payload=True,all_original_native_cycles_equal=True,timing_equality_claimed=False,authority=False,full_integration=False,production_authority=False,execution_permission=False))
    verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
