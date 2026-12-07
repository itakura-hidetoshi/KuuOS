"""R10 R2: retain R1 and repair only the typed support check and timing boundary."""
import json,sys
from pathlib import Path
from unittest.mock import patch
from . import reassemble_adaptive_entry_v9_r10 as original
from . import reassembly_frontier as f
from research.minimal_core.memoryos.inputs import CORE,h,seal,blob,need
FAIL=CORE/'evidence/integration/reassembly-v9-r10-adaptive-entry-failure-47835548688-1'
FAIL_OUT=FAIL/'reassembly-v9-r10-adaptive-entry-normal'
FAILED='3cacef620adf446527cd1ac9726416860ce196a0'
FAILED_TREE='fc40c5aee3eeb5b610d100833a1a677da043001c'
FAILED_SAVED='225483bde892f86105bcc43734e78e27db5f8351'
FAILED_SAVED_TREE='8f86474468770f69aa5b0d21014bef74e0311ca3'
FAIL_TREE='db3573fdcaf729ede3f5cc187c8a9b734e8b2b83'
PROBE=CORE/'integration/probe_adaptive_entry_v9_r10_r2.py'
PROBE_PIN_R1='f4e628308f997ee161114c12290663ec2a54eb31'
RUNNER_PIN_R1='6801be6d6092b95130d4f50c49e03fdd4eb8855f'
ADAPTER_PIN='bea34a92fd1aed27ece17b57a8763c2f6260225d'
FAIL_GIT_INVENTORY='1a049a0324ef697f1c6e3090b36839ea4709e59acfd8bc35639a1d3d7eaf6d2d'
FAIL_SHA256_INVENTORY='2474f8fd81814b6ca0409675db98ba67b4f23d1c9394336a7be1e1e7d526a342'
ARTIFACT_SHA256='c2710f94f7940e8efba0802dbb45181fae8f8a254e234eff81fa30340830fc86'
OLD="    need(a['selected']=={'coarse':['abelian','trace'],'exact':['word']} and z['targets']==a['selected'],'original_supports')"
NEW="    selected=a['selected'];targets=z['targets']\n    need(selected=={'coarse':['abelian','trace'],'exact':['word']} and type(targets) is dict and set(targets)==set(selected),'original_support_domain')\n    need(all(type(selected[k]) is list and type(targets[k]) is tuple for k in selected),'original_support_types')\n    need(targets!=selected,'original_R1_type_failure_not_reproduced')\n    need(all(tuple(selected[k])==targets[k] for k in selected),'original_supports_ordered_equivalence')\n    write(out/'support-type-observation.json',dict(original_list_tuple_equality=False,selection_types={k:type(v).__name__ for k,v in selected.items()},native_types={k:type(v).__name__ for k,v in targets.items()},ordered_elements_equal=True,selection=selected,native_targets=targets,original_runtime_changed=False,authority=False))"
TIMING_NAMES=frozenset(('timing.json','plan-timing.json'))
STATUS='SCOPED_REASSEMBLY_V9_R10_R2_ADAPTIVE_ENTRY_PASS'
def read(p):return json.loads(Path(p).read_bytes())
def write(p,x):Path(p).write_bytes(seal(x)+b'\n')
def inventory(p):return {q.relative_to(p).as_posix():h(q.read_bytes()) for q in sorted(p.rglob('*')) if q.is_file()}
def deterministic(p):return {k:v for k,v in inventory(p).items() if Path(k).name not in TIMING_NAMES}
def verify_prior():
    need(blob(Path(original.__file__))==RUNNER_PIN_R1 and blob(original.PROBE)==PROBE_PIN_R1 and blob(f.REPO/original.ADAPTER)==ADAPTER_PIN,'original_R10_sources')
    old=original.PROBE.read_text()
    need(old.count(OLD)==1 and PROBE.read_text()==old.replace(OLD,NEW,1),'exact_single_probe_site_repair')
    compile(PROBE.read_bytes(),str(PROBE),'exec')
    need(f.object_tree(FAILED)==FAILED_TREE and f.object_tree(FAILED_SAVED)==FAILED_SAVED_TREE and f.git('rev-parse',FAILED_SAVED+'^').decode().strip()==FAILED and f.git('rev-parse',FAILED+'^').decode().strip()==original.SAVED,'R10_failed_history')
    rel=FAIL.relative_to(f.REPO).as_posix()
    need(f.git('rev-parse',FAILED_SAVED+':'+rel).decode().strip()==FAIL_TREE,'failure_subtree_pin')
    files=f.tree_map(FAILED_SAVED,rel)
    git_rows=[];sha_rows=[]
    for path,(mode,oid) in sorted(files.items()):
        q=f.REPO/path;b=q.read_bytes()
        need(q.is_file() and not q.is_symlink() and f.blob_bytes(b)==oid,'failure_ordinary_bytes:'+path)
        key=q.relative_to(FAIL).as_posix()
        git_rows.append([key,oid,len(b)]);sha_rows.append([key,h(b),len(b)])
    need(len(git_rows)==39 and h(seal(git_rows))==FAIL_GIT_INVENTORY and h(seal(sha_rows))==FAIL_SHA256_INVENTORY and sum(x[2] for x in git_rows)==1490729,'downloaded_ZIP_Git_all_member_hashes')
    need(set(inventory(FAIL))=={x[0] for x in git_rows} and (FAIL/'tested-head.txt').read_text()==FAILED+'\n','failure_inventory_and_head')
    log=(FAIL/'reassembly-v9-r10-adaptive-entry-normal.log').read_text()
    need('ValueError: original_supports' in log and 'ValueError: R10_route_failed:organization:1' in log,'exact_R1_failure')
    a=read(FAIL_OUT/'plan-observation.json');z=read(FAIL_OUT/'native_self_organization.json');s=read(FAIL_OUT/'support_audit.json')
    need(len(a['workers'])==6 and a['decisions']==13 and a['synthetic_refusals']==5520 and len(a['refusals'])==11 and a['routes']==dict(atlas_reuse=9,indexed_fresh=3,empty_dormant=1),'observed_R1_plan_results')
    cap=CORE/'recovery_capsules/20261207_restart_v1/evidence/r32'
    for name in ('native_self_organization.json','support_audit.json'):
        need((FAIL_OUT/name).read_bytes()==(cap/name).read_bytes(),'original_R1_organization_exact')
    need(s['selected']==z['targets']==dict(coarse=['abelian','trace'],exact=['word']) and len(z['receipts'])==11 and z['rollback']['status']=='ROLLED_BACK','saved_original_support_values')
    need(len(inventory(FAIL_OUT))==36 and len(deterministic(FAIL_OUT))==29,'failed_runtime_inventory')
    relation=original.verify_prior()
    print('PASS R1 all 39 ordinary hashes match downloaded artifact member inventory plus tested head; 29 deterministic outputs retained',flush=True)
    return relation
def run(out):
    prior=verify_prior();out=Path(out)
    # Reuse the original runner and all original runtime adapters. Only
    # the explicitly compared single probe site changes.
    old_probe=original.PROBE
    with patch.object(original,'PROBE',PROBE):
        original.run(out)
    need(original.PROBE==old_probe,'runner_binding_restored')
    r=read(out/'result.json');need(r['status']==original.STATUS and r['prior_relation']==prior and r['overlay_blobs'][original.ADAPTER]==ADAPTER_PIN,'original_runtime_retained')
    actual=deterministic(out);expected=deterministic(FAIL_OUT)
    need(len(expected)==29 and all(actual.get(k)==v for k,v in expected.items()),'all_R1_29_deterministic_outputs_reproduced')
    need(set(actual)-set(expected)=={'organization-observation.json','support-type-observation.json','result.json'},'exact_new_completed_observations')
    typed=read(out/'support-type-observation.json')
    need(typed==dict(original_list_tuple_equality=False,selection_types=dict(coarse='list',exact='list'),native_types=dict(coarse='tuple',exact='tuple'),ordered_elements_equal=True,selection=dict(coarse=['abelian','trace'],exact=['word']),native_targets=dict(coarse=['abelian','trace'],exact=['word']),original_runtime_changed=False,authority=False),'live_R1_failure_and_typed_repair')
    times=read(out/'plan-timing.json')
    decisions=read(out/'plan-decisions.json')
    need(len(times)==len(decisions)==13 and all(t['stage']==d['stage'] and t['label']==d['label'] and type(t['ns']) is int and t['ns']>0 for t,d in zip(times,decisions,strict=True)),'actual_plan_timings')
    for i in range(1,7):
        t=read(out/'workers'/str(i)/'timing.json')
        need(set(t)=={'cost_plan_ns'} and type(t['cost_plan_ns']) is int and t['cost_plan_ns']>0,'worker_timing_observation')
    need(len(inventory(out))==39 and len(actual)==32,'R2_output_inventory_before_receipt')
    write(out/'repair-reconciliation.json',dict(status=STATUS,failed_run=47835548688,failed_job=146685387299,failed_head=FAILED,failed_saved_head=FAILED_SAVED,failed_artifact_id=16066247219,failed_artifact_bytes=484769,failed_artifact_sha256=ARTIFACT_SHA256,failed_artifact_members=38,failed_ordinary_files=39,failed_ordinary_bytes=1490729,failed_ordinary_sha256_inventory=FAIL_SHA256_INVENTORY,failed_ordinary_hashes_verified=True,artifact_audit_scope='downloaded ZIP byte and CRC audit before submission; CI checks all 39 ordinary member bytes against fixed aggregate pins',original_candidate_runtime_unchanged=True,original_probe_sites_changed=1,failed_R1_deterministic_outputs_recomputed=29,failed_R1_typed_condition_reproduced=True,ordered_support_equivalence=True,measured_timing_files_per_mode=7,timing_equality_claimed=False,full_integration=False,production_authority=False,execution_permission=False,authority=False))
    need(len(inventory(out))==40 and len(deterministic(out))==33,'R2_final_inventory')
    verify_prior();print(STATUS,flush=True)
if __name__=='__main__':
    if len(sys.argv)!=2:raise ValueError('usage: verify or output directory')
    if sys.argv[1]=='verify':verify_prior()
    else:run(Path(sys.argv[1]))
