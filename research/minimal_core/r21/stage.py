"""R21 staging: retain R20's exact certified 19-file image, reconnect
only R17 and R18 research entrypoints, and derive a separately identified
second-generation lifecycle boundary from the unchanged R18 ledger.
"""
import argparse,hashlib,json,sys
from pathlib import Path
BASE=Path('research/minimal_core')
OLD_R20=BASE/'evidence/r20/r1-ci-47548361266-job-145762066883.json'
INDEPENDENT=BASE/'evidence/r20/independent-ci-47549142809-job-145764568192.json'
R18_SOURCE=BASE/'r18_r2/lifecycle_r2.py'
INPUTS={
 'r17/partial_evidence.py':'0a8dd9f0a9d1f6bccdfd79e0e81117bb431706a8',
 'r17/run_partial_evidence.py':'926d50e18ba93d14cacef16d553c9e3f6f60d779',
 'r18/recovery.py':'4cce98401537c66d48d67e5cdcb2bd527a9f1dc3',
 'r18_r2/lifecycle_r2.py':'831493cdcf1340bbadab4d596f66437d70a848d7',
 'r20/prepare_shadow.py':'c2746661093950f13230f9498795dbcea462c23f'}
def need(ok,reason):
    if not ok:raise ValueError(reason)
def sha(raw):return hashlib.sha256(raw).hexdigest()
def blob(raw):return hashlib.sha1(b'blob '+str(len(raw)).encode()+b'\0'+raw).hexdigest()
def fixed(repo,path,want):
    raw=(repo/path).read_bytes()
    need(blob(raw)==want,'source_identity:'+str(path));return raw
def replace(s,a,b):
    need(s.count(a)==1,'replacement_count:'+a)
    return s.replace(a,b)
def prepare(repo,out):
    a=json.loads(fixed(repo,OLD_R20,'c4e444b3c8b1069e946bf8a2ba9ef2e1e0f5661d'))
    b=json.loads(fixed(repo,INDEPENDENT,'6d5565743f8814a7b3d970ceeae98b79d498004e'))
    need(a['status']=='SANDBOX_SUCCESS_SCOPED_REFACTOR_ONLY' and b['status']=='INDEPENDENT_CI_SUCCESS_SCOPED_REFACTOR_ONLY' and
        b['prior_evidence_blob']=='c4e444b3c8b1069e946bf8a2ba9ef2e1e0f5661d' and a['tested_head']==b['tested_head'] and
        a['tested_tree']==b['tested_tree'] and a['recovery_manifest']==b['recovery_manifest'] and
        b['report']['total']==165 and all(b['checks'].values()) and all(b['report']['checks'].values()),'r20_independent_evidence')
    raw={k:fixed(repo,BASE/k,v) for k,v in INPUTS.items()}
    sys.path.insert(0,str(repo/BASE/'r20'))
    from prepare_shadow import prepare as old_prepare
    old_prepare(repo,out)
    manifest=json.loads((out/'recovery-manifest.json').read_bytes())
    need(manifest==a['recovery_manifest'],'r20_shadow_manifest_changed')
    shadow=repo/BASE/'r20_shadow'
    for x in manifest['shadow_sources']:need(sha((shadow/x['path']).read_bytes())==x['sha256'],'r20_source_changed')
    additions={}
    for path in ('r17/partial_evidence.py','r17/run_partial_evidence.py','r18/recovery.py','r18_r2/lifecycle_r2.py'):
        s=raw[path].decode()
        if path in ('r17/partial_evidence.py','r18/recovery.py'):
            s=replace(s,"sys.path.insert(0,str(ROOT/'r16'))","sys.path.insert(0,str(ROOT/'r20_shadow'))")
        additions[Path(path).name]=s
    # Historical R18 replay uses the exact old ledger bytes. The new ledger
    # differs only in scope, policy, aggregate post-close observation and
    # memorial inheritance. No canonical lifecycle stage is modified.
    new=raw['r18_r2/lifecycle_r2.py'].decode()
    new=replace(new,"r18-research-selector-v1","r21-research-selector-v1")
    new=replace(new,"isolated R18 research selector only","isolated R21 second-generation research selector only")
    new=replace(new,"h((Path(__file__).resolve().parent.parent/'r18'/'recovery.py').read_bytes())",
        "h(Path(__file__).with_name('recovery.py').read_bytes())")
    new=replace(new,"checks['expected_cases']==23","checks['expected_cases']==b['diagnostic_expected_cases']")
    new=replace(new,"checks['passed_cases']==23","checks['passed_cases']==b['diagnostic_expected_cases']")
    new=replace(new,"checks['artifact_sha256']==b['certified_generation_case_log_sha256']","checks['artifact_sha256']==b['diagnostic_image_sha256']")
    # Every accepted historical lease is scoped to current old_targets.
    # The ancestor memorial is carried, not treated as a source of authority.
    new=replace(new,"legacy_prefix_evidence=b['prefix_cases'],coverage=b['coverage'],old_schema_equivalence=b['old_schema_equivalence'],",
        "legacy_prefix_evidence=b['prefix_cases'],coverage=b['coverage'],old_schema_equivalence=b['old_schema_equivalence'],\n"
        "            ancestor_memorial=b['ancestor_memorial'],ancestor_history_branches=b['ancestor_history_branches'],\n"
        "            selected_ancestor=b['selected_ancestor'],diagnostic_image_sha256=b['diagnostic_image_sha256'],")
    additions['lifecycle_r21.py']=new
    for name,s in additions.items():
        p=shadow/name
        need(not p.exists(),'stage_collision:'+name);p.write_bytes(s.encode())
    need(all(sha((shadow/x['path']).read_bytes())==x['sha256'] for x in manifest['shadow_sources']),'r20_core_modified')
    result=dict(version='r21_stage_v1',status='RUNTIME_CHECK_PASSED',
        r20_manifest_sha256=sha((out/'recovery-manifest.json').read_bytes()),
        core_sources=manifest['shadow_sources'],adapter_sources=[dict(path=k,sha256=sha((shadow/k).read_bytes())) for k in sorted(additions)],
        original_input_blobs=INPUTS,old_r16_ingress_forbidden=True,tracked_sources_unchanged=True,
        canonical_grave_paths_added=0,production_authority=False)
    (out/'stage.json').write_text(json.dumps(result,sort_keys=True)+'\n')
    print(json.dumps(result,sort_keys=True),flush=True)
if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--repo',type=Path,required=True);p.add_argument('--out',type=Path,required=True);a=p.parse_args()
    prepare(a.repo.resolve(),a.out.resolve())
