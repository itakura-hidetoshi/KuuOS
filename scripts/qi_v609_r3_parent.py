#!/usr/bin/env python3
"""Qi v6.09: authenticate independent v6.08 and bind actual Lake dependencies."""
import argparse, hashlib, io, json, os, re, shutil, subprocess, sys, tempfile, zipfile
from pathlib import Path
BASE='15b0a0e2d58e43e3591ed9561de02ac591d081cc'
TREE='970d0684b642c5319d57bac4b81c99b8ad69c45b'
PARENT='formal/KUOS/Architecture/QiC60GenuineIncidenceCoreV6_8.lean'
MODULE='KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8'
PBLOB='00851c28b36558c0946dea78e7a0e5c8062d0ba8'
PSHA='a0be994814dd6121a082ff794e66a5e50a8d238c3ea2dea23e2d3b08c17cb53c'
STANDALONE='33ce9d07aec74b9212001bab03ed0928a2c782e2a9bbb70bad6840d16b708b34'
ANCESTOR='6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1'
RUN=46816883646
JOB=143240626157
ART=15573483680
SIZE=204874910
RUNHEAD='f90a00a7e0953a7cd3068ffef4e5e58f1ffef977'
ARCHIVE='1289bdc53d93a6456d8f2f68fbfe1fdaef5f690befa39efed68555a66cfc81a7'
NESTED='519a647314f4eabae67ebcdcc14495c974585fea198626188f41e0bc93672c8c'
FAILURE='63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737'
OLD605='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
NS='KUOS.Architecture.QiC60IncidenceV608Core.'
GEOMETRY={"Kuu.F112.Physical":"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39","Kuu.F112.PolygonBoundary":"d3b03bffb1d0262ecc45080383510f3795cfa964","Kuu.F112.PolygonNativeBlocks":"d280504da9c90be7fac66a535761ac4e69260abd","Kuu.F112.NativeAxisTraces":"8d1894c02f31d80e23fc7698096cc660ff632f9d","Kuu.F112.PolygonNativeF45Source":"f3bde81f1c72040b806467f108cf93dad2458c99","Kuu.F112.PolygonNativeF54DepthRoutes":"629bf71faa7f800f21b07991cafe486d1ecb5276","Kuu.F112.PolygonNativeF55Square":"039575f44d7092bed2f1c6e46f150dd345a7a7a2","Kuu.F112.PolygonNativeF55Presented":"40317a59e86a57dcde95af8a7a6bf63405ac22c8","Kuu.F112.PolygonNativeF55P89StrictHorizontalCategory":"8b3f62d582d408abc55cc21788d32dea7cb6186a","Kuu.F112.PolygonNativeF55P91FullWitnessRouteQuotient":"714a12259bc0db677e8808285cc5ec04c46cba74","Kuu.F112.PolygonNativeF55P93AssocFourCellCoherence":"7b86558938d42c2984ae3673b6a75268ba94bb60","Kuu.F112.PolygonNativeF55P93FourQuotientStrictInterchange":"70461c7b2f54582f7c23155b8aa40e585dea7d99"}
ALLOWED={'Classical.choice','Quot.sound','propext'}
def need(ok,reason):
    if not ok: raise RuntimeError(reason)
def sha(data): return hashlib.sha256(data).hexdigest()
def blob(data): return hashlib.sha1(b'blob '+str(len(data)).encode()+b'\0'+data).hexdigest()
def save(path,obj):
    with path.open('x') as f: f.write(json.dumps(obj,sort_keys=True,indent=2)+'\n')
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--root',type=Path,required=True)
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--validation-head',required=True)
    a=p.parse_args(); root=a.root.resolve(); out=a.out.resolve()
    need(out.is_dir() and not out.is_relative_to(root),'OUTPUT_SCOPE')
    need(os.environ.get('GITHUB_ACTIONS')=='true' and os.environ.get('GITHUB_SHA')==a.validation_head,'RUN_BINDING')
    def git(*args): return subprocess.check_output(['git',*args],cwd=root,text=True).strip()
    need(git('rev-parse','HEAD')==BASE and git('rev-parse','HEAD^{tree}')==TREE,'BASE_BINDING')
    src=root/PARENT
    need(blob(src.read_bytes())==PBLOB and sha(src.read_bytes())==PSHA,'PARENT_SOURCE')
    need((root/'lean-toolchain').read_text().strip()=='leanprover/lean4:v4.30.0-rc2','LEAN_PIN')
    need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_text())['packages'] if x['name']=='mathlib']==['5450b53e5ddc75d46418fabb605edbf36bd0beb6'],'MATHLIB_PIN')
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    # Authenticate and retain R2 exactly once. Its nested R1 and v6.08
    # archives are verified and extracted into a temporary sibling, not
    # duplicated in the evidence upload.
    r2art=15577697594
    r2run=46826384986
    r2head='f9dcd69843b9e931e1b3659a0e99df13ce3c68cf'
    r2digest='fa2ffcffb5c732c481d0eadfdd1b72b436afad03ac14a05d2a8e936b0f74e64b'
    r2size=410120503
    ar2=c.api(f'actions/artifacts/{r2art}')
    rr2=c.api(f'actions/runs/{r2run}')
    need(ar2['id']==r2art and ar2['name']=='qi-v609-r2-sandbox-46826384986-1' and ar2['expired'] is False and ar2['digest']=='sha256:'+r2digest and ar2['size_in_bytes']==r2size,'V609_R2_ARTIFACT')
    need(ar2['workflow_run']['id']==r2run and ar2['workflow_run']['head_sha']==r2head and ar2['workflow_run']['repository_id']==ar2['workflow_run']['head_repository_id']==c.REPO_ID,'V609_R2_ARTIFACT_SCOPE')
    need(rr2['id']==r2run and rr2['head_sha']==r2head and rr2['status']=='completed' and rr2['conclusion']=='failure' and rr2['run_attempt']==1 and rr2['repository']['id']==rr2['head_repository']['id']==c.REPO_ID,'V609_R2_RUN')
    jr2=c.api(f'actions/runs/{r2run}/attempts/1/jobs?per_page=100')
    need(jr2['total_count']==len(jr2['jobs'])==1 and jr2['jobs'][0]['id']==143272392369 and jr2['jobs'][0]['head_sha']==r2head and jr2['jobs'][0]['status']=='completed' and jr2['jobs'][0]['conclusion']=='failure','V609_R2_JOB')
    sr2={x['name']:x for x in jr2['jobs'][0]['steps']}
    need(sr2['Authenticate prior independent evidence and audit stable Lake-managed parent']['conclusion']=='success' and sr2['Direct pinned Lean and actual MCP on new v6.09 source']['conclusion']=='failure' and sr2['Retain all evidence including failures']['conclusion']=='success','V609_R2_STEPS')
    r2archive=out/'v609-r2-failure-retained.zip'
    c.download_zip({'artifact_id':r2art,'artifact_digest':r2digest,'artifact_size':r2size},r2archive)
    need(sha(r2archive.read_bytes())==r2digest,'V609_R2_ARCHIVE')
    temporary=tempfile.TemporaryDirectory(prefix='qi-v609-r3-replay-',dir=out.parent)
    replay_dir=Path(temporary.name)
    with zipfile.ZipFile(r2archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'V609_R2_DUPLICATE')
        log=z.read('validation/direct.log')
        need(log.count(b'error: Expected type must not contain free variables')==4 and b'polygonSideCount (Polygon.pentagon' in log and b'polygonSideCount (Polygon.hexagon' in log,'V609_R2_DIAGNOSTIC')
        need('validation/sandbox.json' not in z.namelist() and 'validation/direct.json' not in z.namelist(),'V609_R2_NO_GREEN')
        r2parent=json.loads(z.read('lake-parent.json'))
        need(r2parent['status']=='QI_V608_LAKE_PARENT_AUDITED' and r2parent['validation_head']==r2head and r2parent['audit_count']==16 and r2parent['v607_lineage_state']=='ABSENT' and r2parent['v607_optional_current_olean_sha256'] is None,'V609_R2_PARENT')
        for name in ('v609-r1-failure-retained.zip','v608-independent-retained.zip'):
            with z.open(name) as src_zip, (replay_dir/name).open('xb') as dst_zip:
                shutil.copyfileobj(src_zip,dst_zip)
    save(out/'v609-r2-failure-job.json',jr2)
    print('QI_V609_R2_FAILURE_RETAINED',r2digest,flush=True)
    # R1 was stopped by a lineage-only Lake-file assertion, before candidate Lean.
    failed_art=15576116031
    failed_run=46821670337
    failed_head='3d55c20a17dbea5f802887dbdaf65c6993cb0cd7'
    failed_digest='3adbd431d2112c3e2440dabc95609100fd7c8ac6ec32360ce3ad05c4a79f571b'
    f=c.api(f'actions/artifacts/{failed_art}')
    fr=c.api(f'actions/runs/{failed_run}')
    need(f['id']==failed_art and f['name']=='qi-v609-r1-sandbox-46821670337-1' and f['expired'] is False and f['digest']=='sha256:'+failed_digest and f['size_in_bytes']==205025885,'V609_R1_ARTIFACT')
    need(f['workflow_run']['id']==failed_run and f['workflow_run']['head_sha']==failed_head and f['workflow_run']['repository_id']==f['workflow_run']['head_repository_id']==c.REPO_ID,'V609_R1_ARTIFACT_SCOPE')
    need(fr['id']==failed_run and fr['head_sha']==failed_head and fr['status']=='completed' and fr['conclusion']=='failure' and fr['run_attempt']==1 and fr['repository']['id']==fr['head_repository']['id']==c.REPO_ID,'V609_R1_RUN')
    fj=c.api(f'actions/runs/{failed_run}/attempts/1/jobs?per_page=100')
    need(fj['total_count']==len(fj['jobs'])==1 and fj['jobs'][0]['id']==143256654400 and fj['jobs'][0]['status']=='completed' and fj['jobs'][0]['conclusion']=='failure','V609_R1_JOB')
    fs={x['name']:x for x in fj['jobs'][0]['steps']}
    need(fs['Authenticate prior independent evidence and audit stable Lake-managed parent']['conclusion']=='failure' and fs['Direct pinned Lean and actual MCP on new v6.09 source']['conclusion']=='skipped' and fs['Retain all evidence including failures']['conclusion']=='success','V609_R1_STEP_BOUNDARY')
    failed_archive=replay_dir/'v609-r1-failure-retained.zip'
    need(failed_archive.stat().st_size==205025885,'V609_R1_SIZE')
    need(sha(failed_archive.read_bytes())==failed_digest,'V609_R1_ARCHIVE')
    with zipfile.ZipFile(failed_archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'V609_R1_DUPLICATE')
        need('lake-parent.json' not in z.namelist() and 'validation/direct.log' not in z.namelist(),'V609_R1_NO_DIRECT')
        need(b'Build completed successfully (9230 jobs).' in z.read('lake-parent-build.log'),'V609_R1_BUILD')
        need(sha(z.read('v608-independent-retained.zip'))==ARCHIVE,'V609_R1_PRIOR_ARCHIVE')
    save(out/'v609-r1-failure-job.json',fj)
    print('QI_V609_R1_FAILURE_RETAINED',failed_digest,flush=True)
    art=c.api(f'actions/artifacts/{ART}'); run=c.api(f'actions/runs/{RUN}')
    need(art['id']==ART and art['name']=='qi-v608-r2a-independent-46816883646-1' and art['expired'] is False and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(art['workflow_run']['id']==RUN and art['workflow_run']['head_sha']==RUNHEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'ARTIFACT_RUN_BINDING')
    need(run['id']==RUN and run['head_sha']==RUNHEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_BINDING')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==RUNHEAD and job['status']=='completed' and job['conclusion']=='success','JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 10 actual MCP receipts and 27 stable input snapshots','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP_BINDING:'+n)
    archive=replay_dir/'v608-independent-retained.zip'
    need(archive.stat().st_size==SIZE,'V608_ARCHIVE_SIZE')
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_NAME')
        receipt_raw=z.read('validation/independent.json'); receipt=json.loads(receipt_raw)
        need(sha(z.read('validation/candidate.olean'))==STANDALONE,'STANDALONE_OLEAN')
        nested=z.read('validation/sandbox-retained.zip')
    need(receipt['status']=='QI_V608_R2A_INDEPENDENT_LEAN_GREEN' and receipt['canonical_head']=='64c719cc1d46dd58d87593885c521c062b9ad1dc' and receipt['canonical_tree']=='8354c290856c80038306ae0d1ca831581ba90932' and receipt['validation_head']==RUNHEAD,'RECEIPT_BINDING')
    need(receipt['source_blob']==PBLOB and receipt['source_sha256']==PSHA and receipt['olean_sha256']==STANDALONE and receipt['olean_bytes_equal'] is True and receipt['fresh_independent_direct'] is True,'SOURCE_RECEIPT')
    need(receipt['direct_audit_count']==16 and receipt['replayed_actual_mcp_audit_count']==10 and receipt['stable_input_snapshots_replayed']==27 and receipt['parent_audit_count']==10 and receipt['error_warning_sorryAx']==[0,0,0],'AUDIT_RECEIPT')
    need(receipt['lake_parent_olean_sha256']==ANCESTOR and receipt['v605_r1_failure_archive_sha256']==OLD605 and receipt['v608_r1_failure_archive_sha256']==FAILURE and receipt['sandbox_archive_sha256']==NESTED and sha(nested)==NESTED,'LINEAGE_RECEIPT')
    need(receipt['historical_f125_concrete_transport']=='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','HISTORICAL_OBSTRUCTION')
    with zipfile.ZipFile(io.BytesIO(nested)) as z:
        need(len(z.namelist())==len(set(z.namelist())),'NESTED_DUPLICATE')
        failure=z.read('v608-r1-failure-retained.zip')
        need(sha(failure)==FAILURE,'R1_FAILURE_ARCHIVE')
        need(sha(z.read('v607-independent-retained.zip'))=='3fa61d4c8761d2dbe93da6102704dc44fb09b87ab64aea841f1057c1d5ba48d0','V607_ARCHIVE')
    with zipfile.ZipFile(io.BytesIO(failure)) as z:
        diag=z.read('validation/direct.log')
        need(all(x in diag for x in (b'Equiv.injective',b'isoWhiskerRight',b'pentagonalSlotIndex_bijective._native.native_decide.ax_1_1')),'R1_DIAGNOSTIC')
    del nested,failure
    temporary.cleanup()
    with (out/'v608-standalone-receipt.json').open('xb') as f: f.write(receipt_raw)
    print('QI_V609_V608_INDEPENDENT_RETAINED',ARCHIVE,flush=True)
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',MODULE,*GEOMETRY],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-14000:],flush=True)
    need(proc.returncode==0,'LAKE_PARENT_BUILD')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiC60GenuineIncidenceCoreV6_8.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.olean'
    need(parent.is_file(),'MATH_PARENT_OLEAN')
    # v6.07 is historical evidence only. Authenticate its historical bytes
    # through the independent v6.08 archive above, without requiring a
    # non-imported module to be materialized in a later Lake build.
    # Record rather than conflate the current optional file and old digest.
    ancestor_observed=sha(ancestor.read_bytes()) if ancestor.is_file() else None
    ancestor_state='ABSENT' if ancestor_observed is None else ('MATCH' if ancestor_observed==ANCESTOR else 'DIFFERENT')
    save(out/'v607-lineage-only-observation.json',{'historical_olean_sha256':ANCESTOR,'current_optional_olean_sha256':ancestor_observed,'state':ancestor_state,'mathematical_dependency':False})
    print('QI_V609_V607_LINEAGE_ONLY',ancestor_state,ancestor_observed,flush=True)
    ph=sha(parent.read_bytes())
    names=re.findall(r'(?m)^#print axioms ([sS]electedV608\w+)\s*$',src.read_text())
    need(len(names)==len(set(names))==16 and set(names)==set(receipt['axioms']),'PARENT_INVENTORY')
    audit=out/'AuditLakeParentV608.lean'
    with audit.open('x') as f:
        f.write('import '+MODULE+'\n'+'\n'.join('#print axioms '+NS+n for n in names)+'\n')
    proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    with (out/'lake-parent-audit.log').open('x') as f: f.write(proc.stdout)
    print(proc.stdout,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',proc.stdout),'PARENT_AUDIT_DIAGNOSTIC')
    rows={}
    for full,_,raw in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",proc.stdout,re.S):
        if not full.startswith(NS): continue
        n=full.removeprefix(NS)
        need(n in names and n not in rows,'PARENT_AUDIT_NAME:'+n)
        ax=[x.strip() for x in raw.split(',') if x.strip()]
        need(len(ax)==len(set(ax)) and set(ax)<=ALLOWED,'PARENT_AXIOMS:'+n)
        rows[n]=sorted(ax)
    need(rows==receipt['axioms'] and len(rows)==16,'PARENT_AUDIT_REPLAY')
    need(sha(parent.read_bytes())==ph and (sha(ancestor.read_bytes()) if ancestor.is_file() else None)==ancestor_observed and sha(src.read_bytes())==PSHA,'PARENT_INPUT_DRIFT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==receipt['lean_version'],'LEAN_VERSION')
    geometry={}
    for module,expected in GEOMETRY.items():
        path=module.replace('.','/')
        lean=root/('formal/'+path+'.lean')
        ole=root/('.lake/build/lib/lean/'+path+'.olean')
        need(lean.is_file() and blob(lean.read_bytes())==expected and ole.is_file(),'GEOMETRY_INPUT:'+module)
        geometry[module]={'source_blob':expected,'source_sha256':sha(lean.read_bytes()),'olean_sha256':sha(ole.read_bytes())}
    subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    result={'status':'QI_V608_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':TREE,'validation_head':a.validation_head,
            'source_blob':PBLOB,'source_sha256':PSHA,'standalone_olean_sha256':STANDALONE,'lake_olean_sha256':ph,
            'v607_historical_olean_sha256':ANCESTOR,'v607_optional_current_olean_sha256':ancestor_observed,'v607_lineage_state':ancestor_state,'v609_r1_failure_archive_sha256':failed_digest,'v609_r2_failure_archive_sha256':r2digest,'byte_equal_to_standalone':ph==STANDALONE,'audit_count':len(rows),'axioms':rows,
            'audit_log_sha256':sha(proc.stdout.encode()),'prior_independent_archive_sha256':ARCHIVE,'v605_r1_failure_archive_sha256':OLD605,
            'v608_r1_failure_archive_sha256':FAILURE,'lean_version':version,'error_warning_sorryAx':[0,0,0],'proof_authority':False,'merge_authority':False,
            'geometry_dependencies':geometry,'lineage_only':False,'v607_lineage_only':True}
    save(out/'lake-parent.json',result)
    print('QI_V609_GEOMETRY_DEPENDENCIES',json.dumps(geometry,sort_keys=True),flush=True)
    print('QI_V608_LAKE_PARENT_AUDITED',json.dumps(result,sort_keys=True),flush=True)
if __name__=='__main__': main()
