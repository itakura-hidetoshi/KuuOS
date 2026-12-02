#!/usr/bin/env python3
"""Authenticate v6.07 independent evidence and audit the exact Lake-managed parent."""
import argparse, hashlib, io, json, os, re, subprocess, sys, zipfile
from pathlib import Path
BASE='64c719cc1d46dd58d87593885c521c062b9ad1dc'
TREE='8354c290856c80038306ae0d1ca831581ba90932'
PARENT='formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.lean'
MODULE='KUOS.Architecture.QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7'
PBLOB='264337c9c0a61590e266d078988c5e81b29d99e8'
PSHA='83a97af1a5eba520b7963ada200bf8cd82b5cc93fa82d171b43bd7b24ec01471'
STANDALONE='816e8bac4921641e8e4f969341d0c4ef1b977750bb6c2619c7679d22fd498850'
ANCESTOR='36901bdda0ee7e163e0f6d023ee8c1da81069afa727af29a4bf1b6503fd232e2'
RUN=46804720716
JOB=143199735145
ART=15567952976
SIZE=101890948
RUNHEAD='3121b533baee4f47041284cd5fe3db90329f2218'
ARCHIVE='3fa61d4c8761d2dbe93da6102704dc44fb09b87ab64aea841f1057c1d5ba48d0'
NESTED='eaf3f0cdefa788206e568df52fbcbd9d404325b56a40d053580c1bc2e81c7fad'
R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
NS='KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell.'
ALLOWED={'Classical.choice','Quot.sound','propext'}
GEOMETRY={"Kuu.F112.Physical":"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39","Kuu.F112.Zigzag":"b6d8f1a82ca0f8dfe185be2dbbf74603a2a52ddc","Kuu.F112.Nerve":"6f6f7d0cd925e971025f6fb9999afdba5c3359c4","KuuOSFormal.HistoricalF36F40BridgeP4":"41ddca9ccf63f4a4c28950bd9b98ca38aab3a7ef","KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223":"0a36496d5834c26c562defa7cec9e6f1d987bb30","KUOS.DependentOriginationC60KuuOnlyOriginalIncidenceDescentV5_291":"8ae29010a1d779678b867aa529e3ed7b1767ef70","KUOS.DependentOriginationTruncatedIcosahedralFlagSquaresV5_154":"3cb3afa06ff8f98efd5dc686fece4167f862949a","KUOS.DependentOriginationGrayC60AllNinetyMixedBoundaryV5_196":"eb60c471c4358736a62befbbd62488600de9e358","KUOS.DependentOriginationC60KuuAllPhysicalSourcePathsV5_263":"de6a34aed00e8c305505e4de92624d43b04ac8ec"}
def need(ok, reason):
    if not ok: raise RuntimeError(reason)
def sha(data): return hashlib.sha256(data).hexdigest()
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
    need(git('hash-object',PARENT)==PBLOB and sha(src.read_bytes())==PSHA,'PARENT_SOURCE')
    need((root/'lean-toolchain').read_text().strip()=='leanprover/lean4:v4.30.0-rc2','LEAN_PIN')
    need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_text())['packages'] if x['name']=='mathlib']==['5450b53e5ddc75d46418fabb605edbf36bd0beb6'],'MATHLIB_PIN')
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    # Preserve the exact failed R1 candidate and its diagnostic evidence.
    failure_id=15570968718
    failure_sha='63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737'
    failure_run=46812054040
    failure_head='74e4c03cf5c07a6f858e04728b8de13964e069f4'
    f=c.api(f'actions/artifacts/{failure_id}')
    fr=c.api(f'actions/runs/{failure_run}')
    need(f['id']==failure_id and f['name']=='qi-v608-r1-sandbox-46812054040-1' and f['expired'] is False and f['digest']=='sha256:'+failure_sha and f['size_in_bytes']==102159929,'R1_FAILURE_ARTIFACT')
    need(f['workflow_run']['id']==failure_run and f['workflow_run']['head_sha']==failure_head and f['workflow_run']['repository_id']==f['workflow_run']['head_repository_id']==c.REPO_ID,'R1_FAILURE_ARTIFACT_RUN')
    need(fr['id']==failure_run and fr['head_sha']==failure_head and fr['status']=='completed' and fr['conclusion']=='failure' and fr['run_attempt']==1 and fr['repository']['id']==fr['head_repository']['id']==c.REPO_ID,'R1_FAILURE_RUN')
    fj=c.api(f'actions/runs/{failure_run}/attempts/1/jobs?per_page=100')
    need(fj['total_count']==len(fj['jobs'])==1 and fj['jobs'][0]['id']==143224462237 and fj['jobs'][0]['status']=='completed' and fj['jobs'][0]['conclusion']=='failure','R1_FAILURE_JOB')
    fs={x['name']:x for x in fj['jobs'][0]['steps']}
    need(fs['Direct pinned Lean and actual MCP on new v6.08 source']['conclusion']=='failure' and fs['Retain all evidence including failures']['conclusion']=='success','R1_FAILURE_STEPS')
    failure_archive=out/'v608-r1-failure-retained.zip'
    c.download_zip({'artifact_id':failure_id,'artifact_digest':failure_sha,'artifact_size':102159929},failure_archive)
    need(sha(failure_archive.read_bytes())==failure_sha,'R1_FAILURE_SHA')
    with zipfile.ZipFile(failure_archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'R1_FAILURE_DUPLICATE')
        diagnostic=z.read('validation/direct.log').decode()
        need(all(x in diagnostic for x in ('Equiv.injective','isoWhiskerRight','pentagonalSlotIndex_bijective._native.native_decide.ax_1_1','pentagonalSlotIndex_next._native.native_decide.ax_1_5')),'R1_FAILURE_DIAGNOSTIC')
    print('QI_V608_R1_FAILURE_RETAINED',failure_sha,flush=True)
    art=c.api(f'actions/artifacts/{ART}'); run=c.api(f'actions/runs/{RUN}')
    need(art['id']==ART and art['name']=='qi-v607-r1-independent-46804720716-1' and art['expired'] is False and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(art['workflow_run']['id']==RUN and art['workflow_run']['head_sha']==RUNHEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'ARTIFACT_RUN_BINDING')
    need(run['id']==RUN and run['head_sha']==RUNHEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_BINDING')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['status']=='completed' and job['conclusion']=='success','JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 8 actual MCP receipts and 23 stable input snapshots','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP_BINDING:'+n)
    archive=out/'v607-independent-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_NAME')
        receipt_raw=z.read('validation/independent.json'); receipt=json.loads(receipt_raw)
        need(sha(z.read('validation/candidate.olean'))==STANDALONE,'STANDALONE_OLEAN')
        nested=z.read('validation/sandbox-retained.zip')
    need(receipt['status']=='QI_V607_R1_INDEPENDENT_LEAN_GREEN' and receipt['canonical_head']=='5c1fbac191546e588434b236703130ef7d5e5fd7' and receipt['validation_head']==RUNHEAD,'RECEIPT_BINDING')
    need(receipt['source_blob']==PBLOB and receipt['source_sha256']==PSHA and receipt['olean_sha256']==STANDALONE and receipt['olean_bytes_equal'] is True and receipt['fresh_independent_direct'] is True,'SOURCE_RECEIPT')
    need(receipt['direct_audit_count']==10 and receipt['replayed_actual_mcp_audit_count']==8 and receipt['stable_input_snapshots_replayed']==23 and receipt['parent_audit_count']==22 and receipt['error_warning_sorryAx']==[0,0,0],'AUDIT_RECEIPT')
    need(receipt['lake_parent_olean_sha256']==ANCESTOR and receipt['v605_r1_failure_archive_sha256']==R1 and receipt['sandbox_archive_sha256']==NESTED and sha(nested)==NESTED,'LINEAGE_RECEIPT')
    with zipfile.ZipFile(io.BytesIO(nested)) as z:
        need(len(z.namelist())==len(set(z.namelist())),'NESTED_DUPLICATE')
        v606=z.read('v606-independent-retained.zip')
        need(sha(v606)=='33c694507b0d56781aa90f149f78a063d32acb296283c5778136a46aadbf4d9c','V606_ARCHIVE')
    with zipfile.ZipFile(io.BytesIO(v606)) as z:
        v606_sandbox=z.read('validation/sandbox-retained.zip')
        need(sha(v606_sandbox)=='ac1caafe8049b787f1dea17cd63c3eaa4d80321de61eb0715b8a4a10f91c49c6','V606_SANDBOX')
    with zipfile.ZipFile(io.BytesIO(v606_sandbox)) as z:
        previous=z.read('v605-independent-retained.zip')
        need(sha(previous)=='133afc4b744b117496841195627f9f7a22e1932145e896fc924c53b68e7901ee','V605_ARCHIVE')
    del v606, v606_sandbox
    with zipfile.ZipFile(io.BytesIO(previous)) as z:
        old=z.read('validation/sandbox-retained.zip')
        need(sha(old)=='af28353383f2480fdafb7dac9f8a11f6788fc7a6d8f3bf2ad2ac4662316e3ac9','V605_SANDBOX')
    with zipfile.ZipFile(io.BytesIO(old)) as z:
        need(sha(z.read('v605-r1-failure-retained.zip'))==R1,'R1_FAILURE_ARCHIVE')
        need(sha(z.read('v604-independent-retained.zip'))=='cac551c38b594aad41da2d72f34eeb785b1146e6ad680f1d2d70cfb73a595da0','V604_ARCHIVE')
    del nested, previous, old
    with (out/'v607-standalone-receipt.json').open('xb') as f: f.write(receipt_raw)
    print('QI_V608_V607_INDEPENDENT_RETAINED',ARCHIVE,flush=True)
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',MODULE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-14000:],flush=True)
    need(proc.returncode==0,'LAKE_PARENT_BUILD')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6.olean'
    need(parent.is_file() and ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'ANCESTOR_OLEAN')
    ph=sha(parent.read_bytes())
    names=re.findall(r'(?m)^#print axioms ([sS]electedV607\w+)\s*$',src.read_text())
    need(len(names)==len(set(names))==10 and set(names)==set(receipt['axioms']),'PARENT_INVENTORY')
    audit=out/'AuditLakeParentV607.lean'
    with audit.open('x') as f:
        f.write('import '+MODULE+'\n'+'\n'.join('#print axioms '+NS+n for n in names)+'\n')
    proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    with (out/'lake-parent-audit.log').open('x') as f: f.write(proc.stdout)
    print(proc.stdout,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',proc.stdout),'PARENT_AUDIT_DIAGNOSTIC')
    rows={}
    aliases={'Classical.choice.{u}':'Classical.choice','Quot.sound.{u}':'Quot.sound'}
    for full,_,raw in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",proc.stdout,re.S):
        if not full.startswith(NS): continue
        n=full.removeprefix(NS)
        need(n in names and n not in rows,'PARENT_AUDIT_NAME:'+n)
        ax=[aliases.get(x.strip(),x.strip()) for x in raw.split(',') if x.strip()]
        need(len(ax)==len(set(ax)) and set(ax)<=ALLOWED,'PARENT_AXIOMS:'+n)
        rows[n]=sorted(ax)
    need(rows==receipt['axioms'] and len(rows)==10,'PARENT_AUDIT_REPLAY')
    need(sha(parent.read_bytes())==ph and sha(ancestor.read_bytes())==ANCESTOR and sha(src.read_bytes())==PSHA,'PARENT_INPUT_DRIFT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==receipt['lean_version'],'LEAN_VERSION')
    subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    result={'status':'QI_V607_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':TREE,'validation_head':a.validation_head,
            'source_blob':PBLOB,'source_sha256':PSHA,'standalone_olean_sha256':STANDALONE,'lake_olean_sha256':ph,
            'prerequisite_olean_sha256':ANCESTOR,'byte_equal_to_standalone':ph==STANDALONE,'audit_count':len(rows),'axioms':rows,
            'audit_log_sha256':sha(proc.stdout.encode()),'prior_independent_archive_sha256':ARCHIVE,'v605_r1_failure_archive_sha256':R1,
            'lean_version':version,'error_warning_sorryAx':[0,0,0],'proof_authority':False,'merge_authority':False}
    # v6.07 is a lineage checkpoint, not a logical import of v6.08.
    # Build the actual source modules using the verified canonical cache.
    with (out/'geometry-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',*GEOMETRY],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'geometry-build.log').read_text()[-12000:],flush=True)
    need(proc.returncode==0,'GEOMETRY_BUILD')
    geometry={}
    for module,expected in GEOMETRY.items():
        path=module.replace('.','/')
        lean=root/('formal/'+path+'.lean')
        ole=root/('.lake/build/lib/lean/'+path+'.olean')
        need(git('hash-object',str(lean))==expected and ole.is_file(),'GEOMETRY_INPUT:'+module)
        geometry[module]={'source_blob':expected,'source_sha256':sha(lean.read_bytes()),'olean_sha256':sha(ole.read_bytes())}
    result['v608_r1_failure_archive_sha256']=failure_sha
    result['geometry_dependencies']=geometry
    result['lineage_only']=True
    save(out/'lake-parent.json',result)
    print('QI_V608_GEOMETRY_DEPENDENCIES',json.dumps(geometry,sort_keys=True),flush=True)
    print('QI_V607_LAKE_PARENT_AUDITED',json.dumps(result,sort_keys=True),flush=True)
if __name__=='__main__': main()
