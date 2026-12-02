#!/usr/bin/env python3
"""Qi v6.08 R2A independent fresh Lean and exact replay of actual sandbox MCP.
No merge authority. Preserve failed R1 and distinguish Lake/standalone parent.
"""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time
import zipfile
import qi_v608_r2a_sandbox as s

BASE=s.BASE
TREE=s.BASE_TREE
RUN=46813432634
JOB=143229076885
HEAD='1865c0d4a40bea398d697fddfeaf037e3d1ec862'
BRANCH='validation/qi-v608-r2a-20261202'
ART=15572756304
SIZE=204508358
ARCHIVE='519a647314f4eabae67ebcdcc14495c974585fea198626188f41e0bc93672c8c'
PARENT='6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1'
ANCESTOR='36901bdda0ee7e163e0f6d023ee8c1da81069afa727af29a4bf1b6503fd232e2'
OLEAN='33ce9d07aec74b9212001bab03ed0928a2c782e2a9bbb70bad6840d16b708b34'
DIRECT='4a29176a52954fda3632e152541ef5a232c3b5db0d4a580066139cbaaa098c6e'
PARENT_RECEIPT='d5159f13c756991f092c9565e76cffd688272c8325bb54c73b3e97f99fe966af'
R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
V607='3fa61d4c8761d2dbe93da6102704dc44fb09b87ab64aea841f1057c1d5ba48d0'
V608_R1='63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737'
GEOMETRY={"KUOS.DependentOriginationC60KuuAllPhysicalSourcePathsV5_263":{"olean_sha256":"779ab84bb997129748c44c581373839cc85adb8189f2c630bea5601043603040","source_blob":"de6a34aed00e8c305505e4de92624d43b04ac8ec","source_sha256":"82ab2c9a7d4f4a4d45cf55273ace869425d404c8dca0bf0ec4e49a6201793cc6"},"KUOS.DependentOriginationC60KuuOnlyOriginalIncidenceDescentV5_291":{"olean_sha256":"6e801199997b7085da6e26c126b7b41767d19e485776ce8e71d170a368aa2e27","source_blob":"8ae29010a1d779678b867aa529e3ed7b1767ef70","source_sha256":"6cd476975f7dec39c5e7370accc5ba560f24ed5355e4b98da7661c05a9d66657"},"KUOS.DependentOriginationC60PhysicalIncidenceHigherNerveV5_223":{"olean_sha256":"b3f68abc14a502691af4c0e02a1ee75116f02d7ab7fe0d86c16b9dabad60c97b","source_blob":"0a36496d5834c26c562defa7cec9e6f1d987bb30","source_sha256":"b55612fe6b3082df3419b98cd510d27b76a6c3d6c863f174793b89def99c2e72"},"KUOS.DependentOriginationGrayC60AllNinetyMixedBoundaryV5_196":{"olean_sha256":"771f174c8d89fd0aafbf99d758799f77098b0cb91b70a4e06536eca49b5f0290","source_blob":"eb60c471c4358736a62befbbd62488600de9e358","source_sha256":"70efb77a302bd8edf31fa77d8c0cd23cee20d45535c16e544ff26e0f98423fba"},"KUOS.DependentOriginationTruncatedIcosahedralFlagSquaresV5_154":{"olean_sha256":"c0eb70b2395cdd894dcd00d380f3d1f306e715f7bfeba61f22c5e98400e35591","source_blob":"3cb3afa06ff8f98efd5dc686fece4167f862949a","source_sha256":"74e3470a4c051680b0c7e0b93b5485dc031392fd3ab39a7fc9b4f0ada81f4035"},"Kuu.F112.Nerve":{"olean_sha256":"de477d0e283446e7ffe46ed35f5287eaf381dad41a2df624fdd4f9c770a307be","source_blob":"6f6f7d0cd925e971025f6fb9999afdba5c3359c4","source_sha256":"f76cb83b2623917fbee8b7f71251f22e140c14ba7bbaa639f874a80e14a8a7a4"},"Kuu.F112.Physical":{"olean_sha256":"2799e21482c76f07e93305fc28e0b9f5451c926e0f09001fea1bb19ec6e320ad","source_blob":"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39","source_sha256":"78b140d2950102c4cfb2404b221212efdebc6a6d96c57da5d833d78e668f335a"},"Kuu.F112.Zigzag":{"olean_sha256":"ae780cde1f2d5e50537dc80e64a7bd6920021ae5379c6111d99434c62ec7fa92","source_blob":"b6d8f1a82ca0f8dfe185be2dbbf74603a2a52ddc","source_sha256":"c9901557e52051787818b3b714a9f5261470ce9d2fff289cd6525c8dd88be30a"},"KuuOSFormal.HistoricalF36F40BridgeP4":{"olean_sha256":"324bc875d7400cf0ba3f138607c81654f05aac934adfb0b7e5fdc96c6e587be2","source_blob":"41ddca9ccf63f4a4c28950bd9b98ca38aab3a7ef","source_sha256":"27fbca8d28e870c217d51e47ee7f598c01eb9f71643797ad6dea88c34360ee74"}}
PARENT_NS='KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell.'
V606='33c694507b0d56781aa90f149f78a063d32acb296283c5778136a46aadbf4d9c'
V606_SANDBOX='ac1caafe8049b787f1dea17cd63c3eaa4d80321de61eb0715b8a4a10f91c49c6'
V605='133afc4b744b117496841195627f9f7a22e1932145e896fc924c53b68e7901ee'
V605_SANDBOX='af28353383f2480fdafb7dac9f8a11f6788fc7a6d8f3bf2ad2ac4662316e3ac9'
need,sha,blob,save=s.need,s.sha,s.blob,s.save

def main():
    p=argparse.ArgumentParser()
    for k in ('root','candidate','out'):
        p.add_argument('--'+k,required=True,type=Path)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    vh=os.environ['GITHUB_SHA']
    need(os.environ.get('GITHUB_ACTIONS')=='true' and int(os.environ['GITHUB_RUN_ID'])!=RUN,'SEPARATE_RUN_REQUIRED')
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),'PATH_SCOPE')
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    def git(*args,cwd=root):
        return subprocess.check_output(['git',*args],cwd=cwd)
    def canonical():
        need(git('rev-parse','HEAD').decode().strip()==BASE and git('rev-parse','HEAD^{tree}').decode().strip()==TREE,'BASE_TREE_DRIFT')
        need((root/'lean-toolchain').read_text().strip()==s.LEAN,'LEAN_PIN')
        need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_bytes())['packages'] if x['name']=='mathlib']==[s.MATHLIB],'MATHLIB_PIN')
        need(blob((root/s.PARENT).read_bytes())==s.PARENT_BLOB and sha((root/s.PARENT).read_bytes())==s.PARENT_SHA,'PARENT_SOURCE_DRIFT')
        subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    canonical()
    raw=candidate.read_bytes()
    names,thms=s.inventory(raw)
    need(git('rev-parse','HEAD',cwd=candidate.parent).decode().strip()==vh and git('show',vh+':'+s.SOURCE,cwd=candidate.parent)==raw,'CANDIDATE_COMMIT')
    art=c.api(f'actions/artifacts/{ART}')
    run=c.api(f'actions/runs/{RUN}')
    w=art['workflow_run']
    need(art['id']==ART and art['name']=='qi-v608-r2a-sandbox-46813432634-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==c.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v608-r2a-sandbox.yml','RUN_SCOPE')
    need(run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_REPO')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==HEAD and job['status']=='completed' and job['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Prefer verified cache for current canonical scope','Authenticate prior independent evidence and audit stable Lake-managed parent','Direct pinned Lean and actual MCP on new v6.08 source','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP:'+n)
    archive=out/'sandbox-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        members=z.namelist()
        need(len(members)==len(set(members)),'DUPLICATE_ARCHIVE_MEMBER')
        def get(n):
            info=z.getinfo(n)
            need(not info.is_dir() and 0<info.file_size<=128*1024*1024,'MEMBER_SIZE:'+n)
            return z.read(n)
        def obj(n):return json.loads(get(n))
        d=obj('validation/direct.json')
        r=obj('validation/sandbox.json')
        old_parent=obj('lake-parent.json')
        old_standalone=obj('v607-standalone-receipt.json')
        need(sha(get('validation/direct.json'))==DIRECT and sha(get('lake-parent.json'))==PARENT_RECEIPT,'RECEIPT_DIGESTS')
        need(d['status']=='QI_V608_R2A_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT and d['parent_receipt_sha256']==PARENT_RECEIPT and d['independent_ci'] is False and d['merge_authority'] is False,'DIRECT_BINDING')
        old_olean=get('validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN,'OLD_OLEAN')
        audited=s.audits(get('validation/direct.log').decode(),names)
        need(d['axioms']==audited,'DIRECT_AUDITS')
        need(r['status']=='QI_V608_R2A_SANDBOX_GREEN' and r['canonical_head']==BASE and r['canonical_tree']==TREE and r['validation_head']==HEAD and r['source_blob']==s.BLOB and r['source_sha256']==s.SOURCE_SHA and r['parent_olean_sha256']==PARENT and r['standalone_parent_olean_sha256']==s.PARENT_OLEAN_SHA and r['olean_sha256']==OLEAN and r['direct_receipt_sha256']==DIRECT and r['parent_receipt_sha256']==PARENT_RECEIPT and r['error_warning_sorryAx']==[0,0,0] and r['direct_audit_count']==len(names)==16 and r['mcp_theorem_count']==len(thms)==10 and r['direct_seconds']==d['direct_seconds'] and r['independent_ci'] is False and r['merge_authority'] is False,'SANDBOX_BINDING')
        need(r['scope']=='INCIDENCE_CORE_UNIFORM_TRANSPORT_PHYSICAL_SLICES' and r['historical_f125_concrete_transport']=='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS' and r['lineage_only'] is True,'MATHEMATICAL_SCOPE')
        need(old_parent['v605_r1_failure_archive_sha256']==R1==r['v605_r1_failure_archive_sha256'],'R1_BINDING')
        need(old_parent['v608_r1_failure_archive_sha256']==V608_R1==r['v608_r1_failure_archive_sha256'],'V608_R1_BINDING')
        need(old_parent['geometry_dependencies']==GEOMETRY==r['geometry_dependencies'],'GEOMETRY_BINDING')
        failure=get('v608-r1-failure-retained.zip')
        need(sha(failure)==V608_R1,'V608_R1_ARCHIVE')
        import io
        with zipfile.ZipFile(io.BytesIO(failure)) as fz:
            need(len(fz.namelist())==len(set(fz.namelist())),'V608_R1_DUPLICATE')
            log=fz.read('validation/direct.log')
            need(all(x in log for x in (b'Equiv.injective',b'isoWhiskerRight',b'pentagonalSlotIndex_bijective._native.native_decide.ax_1_1',b'pentagonalSlotIndex_next._native.native_decide.ax_1_5')),'V608_R1_DIAGNOSTICS')
        del failure
        previous=get('v607-independent-retained.zip')
        need(sha(previous)==V607==r['prior_independent_archive_sha256'],'V607_ARCHIVE')
        with zipfile.ZipFile(io.BytesIO(previous)) as pz:
            need(len(pz.namelist())==len(set(pz.namelist())),'V607_DUPLICATE')
            need(pz.read('validation/independent.json')==get('v607-standalone-receipt.json'),'V607_RECEIPT')
            need(sha(pz.read('validation/candidate.olean'))==s.PARENT_OLEAN_SHA,'PARENT_STANDALONE_OLEAN')
            prior_sandbox=pz.read('validation/sandbox-retained.zip')
            need(sha(prior_sandbox)=='eaf3f0cdefa788206e568df52fbcbd9d404325b56a40d053580c1bc2e81c7fad','V607_SANDBOX')
        del previous
        with zipfile.ZipFile(io.BytesIO(prior_sandbox)) as pz:
            prior=pz.read('v606-independent-retained.zip')
            need(sha(prior)==V606,'V606_ARCHIVE')
        del prior_sandbox
        with zipfile.ZipFile(io.BytesIO(prior)) as pz:
            prior_sandbox=pz.read('validation/sandbox-retained.zip')
            need(sha(prior_sandbox)==V606_SANDBOX,'V606_SANDBOX')
        del prior
        with zipfile.ZipFile(io.BytesIO(prior_sandbox)) as pz:
            older=pz.read('v605-independent-retained.zip')
            need(sha(older)==V605,'V605_ARCHIVE')
        del prior_sandbox
        with zipfile.ZipFile(io.BytesIO(older)) as pz:
            older_sandbox=pz.read('validation/sandbox-retained.zip')
            need(sha(older_sandbox)==V605_SANDBOX,'V605_SANDBOX')
        del older
        with zipfile.ZipFile(io.BytesIO(older_sandbox)) as pz:
            failure=pz.read('v605-r1-failure-retained.zip')
            need(sha(failure)==R1,'V605_R1_ARCHIVE')
            need(sha(pz.read('v604-independent-retained.zip'))=='cac551c38b594aad41da2d72f34eeb785b1146e6ad680f1d2d70cfb73a595da0','V604_ARCHIVE')
        del older_sandbox
        with zipfile.ZipFile(io.BytesIO(failure)) as fz:
            log=fz.read('validation/direct.log')
            need(len(re.findall(rb'\berror:',log))==2 and b'omega could not prove the goal' in log and b'congrArg Subtype.val h' in log,'V605_R1_DIAGNOSTICS')
        del failure
        need(old_standalone['status']=='QI_V607_R1_INDEPENDENT_LEAN_GREEN' and old_standalone['source_blob']==s.PARENT_BLOB and old_standalone['source_sha256']==s.PARENT_SHA and old_standalone['olean_sha256']==s.PARENT_OLEAN_SHA and old_standalone['direct_audit_count']==10 and old_standalone['fresh_independent_direct'] is True and old_standalone['olean_bytes_equal'] is True,'V607_STANDALONE')
        need(old_parent['status']=='QI_V607_LAKE_PARENT_AUDITED' and old_parent['canonical_head']==BASE and old_parent['canonical_tree']==TREE and old_parent['validation_head']==HEAD and old_parent['source_blob']==s.PARENT_BLOB and old_parent['source_sha256']==s.PARENT_SHA and old_parent['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and old_parent['lake_olean_sha256']==PARENT and old_parent['prerequisite_olean_sha256']==ANCESTOR and old_parent['prior_independent_archive_sha256']==V607 and old_parent['byte_equal_to_standalone'] is False and old_parent['audit_count']==10 and old_parent['error_warning_sorryAx']==[0,0,0] and old_parent['lineage_only'] is True,'LAKE_PARENT_BINDING')
        need(sha(get('lake-parent-audit.log'))==old_parent['audit_log_sha256'] and old_parent['axioms']==old_standalone['axioms'],'PARENT_AUDIT_BINDING')
        need(obj('validation/mcp-initialize.json')['result']['serverInfo']['version']==s.MCP_VERSION,'MCP_VERSION')
        for severity in ('error','warning'):
            s.diagnostics(obj('validation/mcp-diagnostics-'+severity+'.json'))
        mp={}
        need({x for x in members if x.startswith('validation/mcp-verify-')}=={f'validation/mcp-verify-{i:02d}.json' for i in range(len(thms))},'MCP_FILE_INVENTORY')
        for i,n in enumerate(thms):
            reply=s.structured(obj(f'validation/mcp-verify-{i:02d}.json'))
            mp[n]=s.normalize(reply.get('axioms'))
            need(reply.get('warnings')==[] and mp[n]==audited[n],'MCP_AUDIT:'+n)
        need(mp==r['mcp_axioms'],'MCP_RECEIPT_BINDING')
        stages=['before-direct','after-direct','before-mcp','mcp-initialized','mcp-diagnostics-error','mcp-diagnostics-warning']
        for i in range(len(thms)):
            stages.extend([f'mcp-before-{i:02d}',f'mcp-after-{i:02d}'])
        stages.append('final')
        need(len(stages)==27 and {x for x in members if x.startswith('validation/inputs-')}=={'validation/inputs-'+t+'.json' for t in stages},'INPUT_SNAPSHOT_INVENTORY')
        for t in stages:
            need(obj('validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT,'prerequisite_olean_sha256':ANCESTOR,'geometry_dependencies':GEOMETRY},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V608_R2A_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'v605_r1_failure_archive_sha256':R1,'v608_r1_failure_archive_sha256':V608_R1,'geometry_dependencies':GEOMETRY,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V608_R2A_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==old_parent['lean_version']==old_standalone['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6.olean'
    module='KUOS.Architecture.QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7'
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',module,*GEOMETRY],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-10000:],flush=True)
    need(proc.returncode==0,'PARENT_BUILD')
    need(parent.is_file() and sha(parent.read_bytes())==PARENT and ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'PARENT_DEPENDENCY_DIGESTS')
    parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV607\w+)\s*$',(root/s.PARENT).read_text())
    need(len(parent_names)==len(set(parent_names))==10 and set(parent_names)==set(old_parent['axioms']),'PARENT_NAMES')
    audit=out/'AuditLakeParentV607.lean'
    with audit.open('x') as f:
        f.write('import '+module+'\n'+'\n'.join('#print axioms '+PARENT_NS+n for n in parent_names)+'\n')
    with (out/'lake-parent-audit.log').open('x') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    log=(out/'lake-parent-audit.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',log),'FRESH_PARENT_DIAGNOSTIC')
    fresh_parent={}
    for full,_,raw_ax in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if not full.startswith(PARENT_NS+'selectedV607'): continue
        n=full.removeprefix(PARENT_NS)
        need(n in parent_names and n not in fresh_parent,'PARENT_NAME:'+n)
        fresh_parent[n]=s.normalize([v.strip() for v in raw_ax.split(',') if v.strip()])
    need(fresh_parent==old_parent['axioms']==old_standalone['axioms'],'FRESH_PARENT_AUDIT')
    save(out/'lake-parent-replay.json',{'canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'audit_count':len(fresh_parent),'axioms':fresh_parent,'lake_olean_sha256':PARENT,'prerequisite_olean_sha256':ANCESTOR,'prior_independent_archive_sha256':V607,'error_warning_sorryAx':[0,0,0]})
    def dependencies():
        canonical()
        need(parent.is_file() and sha(parent.read_bytes())==PARENT,'LAKE_PARENT_OLEAN_MISMATCH')
        need(ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'ANCESTOR_OLEAN_MISMATCH')
        observed={}
        for module in GEOMETRY:
            path=module.replace('.','/')
            source=root/('formal/'+path+'.lean')
            ole=root/('.lake/build/lib/lean/'+path+'.olean')
            need(source.is_file() and ole.is_file(),'GEOMETRY_MISSING:'+module)
            observed[module]={'source_blob':blob(source.read_bytes()),'source_sha256':sha(source.read_bytes()),'olean_sha256':sha(ole.read_bytes())}
        need(observed==GEOMETRY,'GEOMETRY_DRIFT')

    dependencies()
    target=root/s.SOURCE
    need(not target.exists(),'OVERWRITE_FORBIDDEN')
    with target.open('xb') as f:f.write(raw)
    fresh=out/'candidate.olean'
    need(not fresh.exists(),'FRESH_OUTPUT_REQUIRED')
    start=time.monotonic()
    with (out/'independent-direct.log').open('x') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true','-o',str(fresh),s.SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-start
    log=(out/'independent-direct.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and fresh.is_file(),'INDEPENDENT_LEAN_FAILED')
    rows=s.audits(log,names)
    need(rows==audited and all(rows[n]==mp[n] for n in thms),'INDEPENDENT_AXIOMS')
    need(sha(fresh.read_bytes())==OLEAN and fresh.read_bytes()==old_olean,'INDEPENDENT_OLEAN_MISMATCH')
    dependencies()
    need(target.read_bytes()==raw==candidate.read_bytes(),'FINAL_SOURCE_DRIFT')
    result={'status':'QI_V608_R2A_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE,'fresh_independent_direct':True,'direct_seconds':elapsed,'lean_version':version,'axioms':rows,'direct_audit_count':len(rows),'replayed_actual_mcp_audit_count':len(mp),'fresh_mcp_calls':0,'stable_input_snapshots_replayed':len(stages),'parent_audit_count':10,'lake_parent_olean_sha256':PARENT,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'prerequisite_olean_sha256':ANCESTOR,'olean_sha256':OLEAN,'olean_bytes_equal':True,'v605_r1_failure_archive_sha256':R1,'prior_independent_archive_sha256':V607,'v608_r1_failure_archive_sha256':V608_R1,'geometry_dependencies':GEOMETRY,'scope':'INCIDENCE_CORE_UNIFORM_TRANSPORT_PHYSICAL_SLICES','historical_f125_concrete_transport':'BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V608_R2A_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
