#!/usr/bin/env python3
"""Qi v6.10: authenticate independent v6.09, retain history once, audit actual Lake dependencies."""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, tempfile, zipfile
from pathlib import Path
BASE='8edd6426158b060d7743da10cd6a3ab4afe4117a'
TREE='2c820f60fe57d4475a65e0daccd6f764faca7ff9'
PARENT='formal/KUOS/Architecture/QiC60FacewiseHigherAssemblyV6_9.lean'
MODULE='KUOS.Architecture.QiC60FacewiseHigherAssemblyV6_9'
PBLOB='3ebb23e37487857d16fea380b3edbb32b4655d8a'
PSHA='2d769fcafc6ee486c7d521e0409e8fe5eb1c366b12ada057a9c8827cf7292ef1'
STANDALONE='36a3e7f87e7a40f2acac222278b62f47d4eee09ab4d64c3d82165b157f6969f7'
RUN=46828839832
JOB=143280570128
ART=15577729678
SIZE=410741248
RUNHEAD='9ddfe085f820e532803f46af2fd1f0c41c29db78'
ARCHIVE='1e61de5319d991e27128ca64e7637249bad71ed50855c9ab721b8b6d3705afd7'
NESTED='81fd77fbf619e5d52d90b85d60b513709b2251b2bce9f9514f2c3cfdc52eed2f'
R2='fa2ffcffb5c732c481d0eadfdd1b72b436afad03ac14a05d2a8e936b0f74e64b'
R1='3adbd431d2112c3e2440dabc95609100fd7c8ac6ec32360ce3ad05c4a79f571b'
OLD608='1289bdc53d93a6456d8f2f68fbfe1fdaef5f690befa39efed68555a66cfc81a7'
OLD608_R1='63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737'
OLD605_R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
OLD607_HIST='6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1'
NS='KUOS.Architecture.QiC60FacewiseV609.'
GEOMETRY={"Kuu.F112.Physical":"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39","Kuu.F112.PolygonBoundary":"d3b03bffb1d0262ecc45080383510f3795cfa964","Kuu.F112.PolygonNativeBlocks":"d280504da9c90be7fac66a535761ac4e69260abd","Kuu.F112.NativeAxisTraces":"8d1894c02f31d80e23fc7698096cc660ff632f9d","Kuu.F112.PolygonNativeF45Source":"f3bde81f1c72040b806467f108cf93dad2458c99","Kuu.F112.PolygonNativeF54DepthRoutes":"629bf71faa7f800f21b07991cafe486d1ecb5276","Kuu.F112.PolygonNativeF55Square":"039575f44d7092bed2f1c6e46f150dd345a7a7a2","Kuu.F112.PolygonNativeF55Presented":"40317a59e86a57dcde95af8a7a6bf63405ac22c8","Kuu.F112.PolygonNativeF55P89StrictHorizontalCategory":"8b3f62d582d408abc55cc21788d32dea7cb6186a","Kuu.F112.PolygonNativeF55P91FullWitnessRouteQuotient":"714a12259bc0db677e8808285cc5ec04c46cba74","Kuu.F112.PolygonNativeF55P93AssocFourCellCoherence":"7b86558938d42c2984ae3673b6a75268ba94bb60","Kuu.F112.PolygonNativeF55P93FourQuotientStrictInterchange":"70461c7b2f54582f7c23155b8aa40e585dea7d99","Kuu.F112.PolygonSource":"68534c0cc933827c5266539791dd994d517740b0","Kuu.F112.PolygonRawLoop":"2284228470adedba8fdcb3f5bae513c05ee6e993","Kuu.F112.FaceRewrite":"adb74230b78a4c1a412a3f3beadf44d9e8b83897","Kuu.F112.Localization":"e6880da49a6d3f63a5ba2d3a19b1f5a036bf2874","Kuu.F112.Zigzag":"b6d8f1a82ca0f8dfe185be2dbbf74603a2a52ddc","Kuu.F112.PolygonNativeC60PhysicalGaugeAtlas":"14cd46eea79c1f06663c24ab4bae5877206aa669","KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8":"00851c28b36558c0946dea78e7a0e5c8062d0ba8","Kuu.F112.NativeBlocks":"892960b1b61bcc5e91caed25c335de881d5860c3","Kuu.F112.Overlap":"d8dfd87c5003c80999af0f5f3634c284bbcb30b6","Kuu.F112.KernelEquivalence":"6ef03706e8a81d3c380896246ccf0e18e191b89d"}
ALLOWED={'Classical.choice','Quot.sound','propext'}
def need(ok,reason):
    if not ok: raise RuntimeError(reason)
def sha(data): return hashlib.sha256(data).hexdigest()
def file_sha(path):
    with path.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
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
    # Preserve the failed R2 archive once, including R1 and v6.09.
    r2art=15581559641
    r2run=46834774537
    r2head='efaf805fb591789f0e052f0147c81ac9c48e4a35'
    r2digest='c15a755b7c7967917e3e1dce2f5b4d57a7277c7337b9cd61170a78099a08dfa2'
    r2size=411186440
    ar2=c.api(f'actions/artifacts/{r2art}'); rr2=c.api(f'actions/runs/{r2run}')
    need(ar2['id']==r2art and ar2['name']=='qi-v610-r2-sandbox-46834774537-1' and ar2['expired'] is False and ar2['digest']=='sha256:'+r2digest and ar2['size_in_bytes']==r2size,'V610_R2_ARTIFACT')
    need(ar2['workflow_run']['id']==r2run and ar2['workflow_run']['head_sha']==r2head and ar2['workflow_run']['repository_id']==ar2['workflow_run']['head_repository_id']==c.REPO_ID,'V610_R2_SCOPE')
    need(rr2['id']==r2run and rr2['head_sha']==r2head and rr2['head_branch']=='validation/qi-v610-r2-20261202' and rr2['status']=='completed' and rr2['conclusion']=='failure' and rr2['run_attempt']==1 and rr2['repository']['id']==rr2['head_repository']['id']==c.REPO_ID,'V610_R2_RUN')
    jr2=c.api(f'actions/runs/{r2run}/attempts/1/jobs?per_page=100')
    need(jr2['total_count']==len(jr2['jobs'])==1 and jr2['jobs'][0]['id']==143300407304 and jr2['jobs'][0]['head_sha']==r2head and jr2['jobs'][0]['status']=='completed' and jr2['jobs'][0]['conclusion']=='failure','V610_R2_JOB')
    sr2={x['name']:x for x in jr2['jobs'][0]['steps']}
    need(sr2['Authenticate prior independent evidence and audit stable Lake-managed parent']['conclusion']=='success' and sr2['Direct pinned Lean and actual MCP on new v6.10 source']['conclusion']=='failure' and sr2['Retain all evidence including failures']['conclusion']=='success','V610_R2_STEPS')
    r2archive=out/'v610-r2-failure-retained.zip'
    c.download_zip({'artifact_id':r2art,'artifact_digest':r2digest,'artifact_size':r2size},r2archive)
    need(file_sha(r2archive)==r2digest,'V610_R2_ARCHIVE')
    temporary=tempfile.TemporaryDirectory(prefix='qi-v610-r3-prior-',dir=out.parent)
    replay=Path(temporary.name)
    with zipfile.ZipFile(r2archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'V610_R2_DUPLICATE')
        log=z.read('validation/direct.log')
        need(log.count(b'error:')==1 and b'Tactic \x60rewrite\x60 failed' in log and b'Localization.Construction.wInv b' in log and b'154:6:' in log,'V610_R2_DIAGNOSTICS')
        need('validation/direct.json' not in z.namelist() and 'validation/sandbox.json' not in z.namelist(),'V610_R2_NO_GREEN')
        fp2=json.loads(z.read('lake-parent.json'))
        need(fp2['status']=='QI_V609_LAKE_PARENT_AUDITED' and fp2['validation_head']==r2head and fp2['canonical_head']==BASE and fp2['canonical_tree']==TREE and fp2['source_blob']==PBLOB and fp2['audit_count']==30 and fp2['error_warning_sorryAx']==[0,0,0] and fp2['prior_independent_archive_sha256']==ARCHIVE,'V610_R2_PARENT')
        need(fp2['v610_r1_failure_archive_sha256']=='c4f6dea5486347c4a6756bfbaec371dd7b78aa3422e4ee61999143b00d0b0ea6' and len(fp2['geometry_dependencies'])==22,'V610_R2_R1_BINDING')
        info=z.getinfo('v610-r1-failure-retained.zip')
        need(info.file_size==410963148,'V610_R2_R1_SIZE')
        with z.open(info) as f,(replay/'v610-r1-failure-retained.zip').open('xb') as g:
            shutil.copyfileobj(f,g)
    save(out/'v610-r2-failure-job.json',jr2)
    print('QI_V610_R2_FAILURE_RETAINED',r2digest,flush=True)
    # Preserve the failed R1 archive once; reuse its authenticated nested v6.09
    # independent archive without duplicate download or evidence upload.
    failed_art=15581791677
    failed_run=46833876743
    failed_head='897e35827218ba75bc30cbf7761b2c4e2ae562b5'
    failed_digest='c4f6dea5486347c4a6756bfbaec371dd7b78aa3422e4ee61999143b00d0b0ea6'
    failed_size=410963148
    fa=c.api(f'actions/artifacts/{failed_art}'); fr=c.api(f'actions/runs/{failed_run}')
    need(fa['id']==failed_art and fa['name']=='qi-v610-r1-sandbox-46833876743-1' and fa['expired'] is False and fa['digest']=='sha256:'+failed_digest and fa['size_in_bytes']==failed_size,'V610_R1_ARTIFACT')
    need(fa['workflow_run']['id']==failed_run and fa['workflow_run']['head_sha']==failed_head and fa['workflow_run']['repository_id']==fa['workflow_run']['head_repository_id']==c.REPO_ID,'V610_R1_ARTIFACT_SCOPE')
    need(fr['id']==failed_run and fr['head_sha']==failed_head and fr['head_branch']=='validation/qi-v610-r1-20261202' and fr['status']=='completed' and fr['conclusion']=='failure' and fr['run_attempt']==1 and fr['repository']['id']==fr['head_repository']['id']==c.REPO_ID,'V610_R1_RUN')
    fj=c.api(f'actions/runs/{failed_run}/attempts/1/jobs?per_page=100')
    need(fj['total_count']==len(fj['jobs'])==1 and fj['jobs'][0]['id']==143297372283 and fj['jobs'][0]['head_sha']==failed_head and fj['jobs'][0]['status']=='completed' and fj['jobs'][0]['conclusion']=='failure','V610_R1_JOB')
    fs={x['name']:x for x in fj['jobs'][0]['steps']}
    need(fs['Authenticate prior independent evidence and audit stable Lake-managed parent']['conclusion']=='success' and fs['Direct pinned Lean and actual MCP on new v6.10 source']['conclusion']=='failure' and fs['Retain all evidence including failures']['conclusion']=='success','V610_R1_STEPS')
    failed_archive=replay/'v610-r1-failure-retained.zip'
    need(failed_archive.stat().st_size==failed_size and file_sha(failed_archive)==failed_digest,'V610_R1_ARCHIVE')
    with zipfile.ZipFile(failed_archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'V610_R1_DUPLICATE')
        log=z.read('validation/direct.log')
        need(log.count(b'error: Ambiguous term')==4 and b'Kuu.F112.Physical.Zigzag' in log and b'CategoryTheory.Zigzag' in log,'V610_R1_DIAGNOSTICS')
        need('validation/direct.json' not in z.namelist() and 'validation/sandbox.json' not in z.namelist(),'V610_R1_NO_GREEN')
        fp=json.loads(z.read('lake-parent.json'))
        need(fp['status']=='QI_V609_LAKE_PARENT_AUDITED' and fp['validation_head']==failed_head and fp['canonical_head']==BASE and fp['canonical_tree']==TREE and fp['source_blob']==PBLOB and fp['source_sha256']==PSHA and fp['audit_count']==30 and fp['error_warning_sorryAx']==[0,0,0] and fp['prior_independent_archive_sha256']==ARCHIVE,'V610_R1_PARENT')
        need(fp['lake_olean_sha256']=='76d238fe99ee68ed6e3e65fbb607eca1740cb08639a4664e374942056d1bdcdf' and len(fp['geometry_dependencies'])==22,'V610_R1_PARENT_DEPENDENCIES')
        info=z.getinfo('v609-independent-retained.zip')
        need(info.file_size==SIZE,'V610_R1_PRIOR_SIZE')
        with z.open(info) as f,(replay/'v609-independent-retained.zip').open('xb') as g:
            shutil.copyfileobj(f,g)
    save(out/'v610-r1-failure-job.json',fj)
    print('QI_V610_R1_FAILURE_RETAINED',failed_digest,flush=True)
    art=c.api(f'actions/artifacts/{ART}'); run=c.api(f'actions/runs/{RUN}')
    need(art['id']==ART and art['name']=='qi-v609-r3-independent-46828839832-1' and art['expired'] is False and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(art['workflow_run']['id']==RUN and art['workflow_run']['head_sha']==RUNHEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'ARTIFACT_RUN_BINDING')
    need(run['id']==RUN and run['head_sha']==RUNHEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_BINDING')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==RUNHEAD and job['status']=='completed' and job['conclusion']=='success','JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 10 actual MCP receipts and 27 stable input snapshots','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP_BINDING:'+n)
    archive=replay/'v609-independent-retained.zip'
    need(archive.stat().st_size==SIZE,'V609_NESTED_SIZE')
    need(file_sha(archive)==ARCHIVE,'ARCHIVE_SHA')
    def unique(z): need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_NAME')
    with tempfile.TemporaryDirectory(prefix='qi-v610-replay-',dir=out.parent) as tmp:
        tmp=Path(tmp)
        def extract(z,name,local,digest,size):
            info=z.getinfo(name)
            need(not info.is_dir() and info.file_size==size,'NESTED_SIZE:'+name)
            dst=tmp/local
            with z.open(info) as f,dst.open('xb') as g: shutil.copyfileobj(f,g)
            need(file_sha(dst)==digest,'NESTED_DIGEST:'+name)
            return dst
        with zipfile.ZipFile(archive) as z:
            unique(z)
            receipt_raw=z.read('validation/independent.json'); receipt=json.loads(receipt_raw)
            need(sha(z.read('validation/candidate.olean'))==STANDALONE,'STANDALONE_OLEAN')
            nested=extract(z,'validation/sandbox-retained.zip','v609-sandbox.zip',NESTED,410481561)
        need(receipt['status']=='QI_V609_R3_INDEPENDENT_LEAN_GREEN' and receipt['canonical_head']=='15b0a0e2d58e43e3591ed9561de02ac591d081cc' and receipt['canonical_tree']=='970d0684b642c5319d57bac4b81c99b8ad69c45b' and receipt['validation_head']==RUNHEAD,'RECEIPT_BINDING')
        need(receipt['source_blob']==PBLOB and receipt['source_sha256']==PSHA and receipt['olean_sha256']==STANDALONE and receipt['olean_bytes_equal'] is True and receipt['fresh_independent_direct'] is True,'SOURCE_RECEIPT')
        need(receipt['direct_audit_count']==30 and receipt['replayed_actual_mcp_audit_count']==10 and receipt['stable_input_snapshots_replayed']==27 and receipt['parent_audit_count']==16 and receipt['error_warning_sorryAx']==[0,0,0],'AUDIT_RECEIPT')
        need(receipt['sandbox_archive_sha256']==NESTED and receipt['historical_f125_concrete_transport']=='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','SCOPE')
        for key,val in (('prior_independent_archive_sha256',OLD608),('v609_r1_failure_archive_sha256',R1),('v609_r2_failure_archive_sha256',R2),('v608_r1_failure_archive_sha256',OLD608_R1),('v605_r1_failure_archive_sha256',OLD605_R1),('v607_historical_olean_sha256',OLD607_HIST)):
            need(receipt[key]==val,'LINEAGE_RECEIPT:'+key)
        with zipfile.ZipFile(nested) as z:
            unique(z)
            r2=extract(z,'v609-r2-failure-retained.zip','v609-r2.zip',R2,410120503)
            need(json.loads(z.read('validation/sandbox.json'))['status']=='QI_V609_R3_SANDBOX_GREEN','SANDBOX_RECEIPT')
        nested.unlink()
        with zipfile.ZipFile(r2) as z:
            unique(z)
            log=z.read('validation/direct.log')
            need(log.count(b'error: Expected type must not contain free variables')==4,'R2_DIAGNOSTICS')
            r1=extract(z,'v609-r1-failure-retained.zip','v609-r1.zip',R1,205025885)
            prior=extract(z,'v608-independent-retained.zip','v608-independent.zip',OLD608,204874910)
        r2.unlink()
        with zipfile.ZipFile(r1) as z:
            unique(z)
            need('validation/direct.log' not in z.namelist() and b'Build completed successfully (9230 jobs).' in z.read('lake-parent-build.log'),'R1_BOUNDARY')
        r1.unlink()
        with zipfile.ZipFile(prior) as z:
            unique(z)
            v608r=json.loads(z.read('validation/independent.json'))
            need(v608r['status']=='QI_V608_R2A_INDEPENDENT_LEAN_GREEN' and v608r['v605_r1_failure_archive_sha256']==OLD605_R1 and v608r['v608_r1_failure_archive_sha256']==OLD608_R1,'V608_RECEIPT')
            need(v608r['historical_f125_concrete_transport']=='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','V608_OBSTRUCTION')
    temporary.cleanup()
    with (out/'v609-standalone-receipt.json').open('xb') as f: f.write(receipt_raw)
    print('QI_V610_V609_INDEPENDENT_RETAINED',ARCHIVE,flush=True)
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',MODULE,*GEOMETRY],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-12000:],flush=True)
    need(proc.returncode==0,'LAKE_PARENT_BUILD')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiC60FacewiseHigherAssemblyV6_9.olean'
    need(parent.is_file(),'MATH_PARENT_OLEAN')
    ph=file_sha(parent)
    # v6.07 is not a mathematical dependency; record its historical receipt
    # and any optional current file separately.
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.olean'
    observed=file_sha(ancestor) if ancestor.is_file() else None
    state='ABSENT' if observed is None else ('MATCH' if observed==OLD607_HIST else 'DIFFERENT')
    names=re.findall(r'(?m)^#print axioms (selectedV609\w+)\s*$',src.read_text())
    need(len(names)==len(set(names))==30 and set(names)==set(receipt['axioms']),'PARENT_INVENTORY')
    audit=out/'AuditLakeParentV609.lean'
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
    need(rows==receipt['axioms'] and len(rows)==30,'PARENT_AUDIT_REPLAY')
    need(file_sha(parent)==ph and (file_sha(ancestor) if ancestor.is_file() else None)==observed and file_sha(src)==PSHA,'PARENT_INPUT_DRIFT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==receipt['lean_version'],'LEAN_VERSION')
    geometry={}
    for module,expected in GEOMETRY.items():
        path=module.replace('.','/')
        lean=root/('formal/'+path+'.lean')
        ole=root/('.lake/build/lib/lean/'+path+'.olean')
        need(lean.is_file() and blob(lean.read_bytes())==expected and ole.is_file(),'GEOMETRY_INPUT:'+module)
        geometry[module]={'source_blob':expected,'source_sha256':file_sha(lean),'olean_sha256':file_sha(ole)}
    subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    result={'status':'QI_V609_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':TREE,'validation_head':a.validation_head,
            'source_blob':PBLOB,'source_sha256':PSHA,'standalone_olean_sha256':STANDALONE,'lake_olean_sha256':ph,
            'v607_historical_olean_sha256':OLD607_HIST,'v607_optional_current_olean_sha256':observed,'v607_lineage_state':state,'v607_lineage_only':True,
            'v609_r1_failure_archive_sha256':R1,'v609_r2_failure_archive_sha256':R2,'v610_r1_failure_archive_sha256':failed_digest,'v610_r2_failure_archive_sha256':r2digest,
            'byte_equal_to_standalone':ph==STANDALONE,'audit_count':len(rows),'axioms':rows,
            'audit_log_sha256':sha(proc.stdout.encode()),'prior_independent_archive_sha256':ARCHIVE,
            'v608_r1_failure_archive_sha256':OLD608_R1,'v605_r1_failure_archive_sha256':OLD605_R1,
            'lean_version':version,'error_warning_sorryAx':[0,0,0],'proof_authority':False,'merge_authority':False,
            'geometry_dependencies':geometry,'lineage_only':False}
    save(out/'lake-parent.json',result)
    print('QI_V610_GEOMETRY_DEPENDENCIES',json.dumps(geometry,sort_keys=True),flush=True)
    print('QI_V609_LAKE_PARENT_AUDITED',json.dumps(result,sort_keys=True),flush=True)
if __name__=='__main__': main()
