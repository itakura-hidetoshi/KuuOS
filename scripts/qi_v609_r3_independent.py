#!/usr/bin/env python3
"""Qi v6.09 R3 independent fresh Lean and exact replay of actual sandbox MCP.
No merge authority. Preserve failed R1 and distinguish Lake/standalone parent.
"""
import argparse
import json
import shutil
import tempfile
import os
from pathlib import Path
import re
import subprocess
import sys
import time
import zipfile
import qi_v609_r3_sandbox as s

BASE=s.BASE
TREE=s.BASE_TREE
RUN=46827608458
JOB=143276464047
HEAD='3a29249fe13b65fe14a4ba00e6937eda83aa5ca9'
BRANCH='validation/qi-v609-r3-20261202'
ART=15578312605
SIZE=410481561
ARCHIVE='81fd77fbf619e5d52d90b85d60b513709b2251b2bce9f9514f2c3cfdc52eed2f'
PARENT='d369c7276f3df0d582ed762015faf1ee831ceeb0fc007b091f9a0f664c3e97c2'
OLEAN='36a3e7f87e7a40f2acac222278b62f47d4eee09ab4d64c3d82165b157f6969f7'
DIRECT='3efc57aa04b81c7f5e5480a4dbb50184adefb906790d9b0557e31cd3b66891ce'
PARENT_RECEIPT='780e79f02967a06e92350375da0027814f7714c64641f246dc05bc4df12b7699'
V605_R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
V607_HIST='6289f321609ea1e426b9ecb6f9d32367d8721b3e068a6da46476765d898ce6a1'
V608='1289bdc53d93a6456d8f2f68fbfe1fdaef5f690befa39efed68555a66cfc81a7'
V608_R1='63e71b47e0d27d0b6a77090e68b8dabc0a81cd5584620f756838d6698c188737'
V609_R1='3adbd431d2112c3e2440dabc95609100fd7c8ac6ec32360ce3ad05c4a79f571b'
V609_R2='fa2ffcffb5c732c481d0eadfdd1b72b436afad03ac14a05d2a8e936b0f74e64b'
GEOMETRY={"Kuu.F112.NativeAxisTraces":{"olean_sha256":"242ed5cc69ca64f5a93e7521534c3905a8f9d82776683b554138bca8b77f43bb","source_blob":"8d1894c02f31d80e23fc7698096cc660ff632f9d","source_sha256":"a32e88f4af8dbdc7f08480ce7f3c7eab64be73fdfe73ddf402823d1d21a4dcd2"},"Kuu.F112.Physical":{"olean_sha256":"2799e21482c76f07e93305fc28e0b9f5451c926e0f09001fea1bb19ec6e320ad","source_blob":"26b68718d073ba5d9d69e9a4d7eb5f326ce9ab39","source_sha256":"78b140d2950102c4cfb2404b221212efdebc6a6d96c57da5d833d78e668f335a"},"Kuu.F112.PolygonBoundary":{"olean_sha256":"9fc56dabc0c3d8c3516c4591d7c847df577d4f7c03d563227eb000bc27dbdff2","source_blob":"d3b03bffb1d0262ecc45080383510f3795cfa964","source_sha256":"bb082f30c49323ea9a4ae5a95554897f4a92e5d37fe62eff7fcfa8b1bb1927b9"},"Kuu.F112.PolygonNativeBlocks":{"olean_sha256":"21748ee06ea355834dd5f570e3cfbf00bfe1e34ec287ff52cece6777379cb2d9","source_blob":"d280504da9c90be7fac66a535761ac4e69260abd","source_sha256":"ef73c8f72af58405b420439b4c9df7763739203431920f7d71e8a4e2f76b0f04"},"Kuu.F112.PolygonNativeF45Source":{"olean_sha256":"890bc2e661bcaef1eeebe6ef69f7a8f5bbfcf082b70d101b4805a386a8cb296f","source_blob":"f3bde81f1c72040b806467f108cf93dad2458c99","source_sha256":"e1434e5ef503ae3a2a8bcfc131c73f0f1a581ab0f4abce4bf9ce9b027077201e"},"Kuu.F112.PolygonNativeF54DepthRoutes":{"olean_sha256":"b9d94c9130d541b02d40d203442499119a17fa4a3f37fbe6cfcff446f3b7baec","source_blob":"629bf71faa7f800f21b07991cafe486d1ecb5276","source_sha256":"9a77100638574a8744fc62a0a30585431906cb2b68a28b224eef887dd0137d21"},"Kuu.F112.PolygonNativeF55P89StrictHorizontalCategory":{"olean_sha256":"d1eb9e24881f5b09f7e640c5f24ac532616e45a5ae0d31295177822f65b40ab6","source_blob":"8b3f62d582d408abc55cc21788d32dea7cb6186a","source_sha256":"78d1101cb3a132b1cd043193563de55afb4aed133b8cb7bbaddbe32ac757f7da"},"Kuu.F112.PolygonNativeF55P91FullWitnessRouteQuotient":{"olean_sha256":"45174690d57832489f3ed311dca21f9c52925703e8d7b91811492cbb02cd5624","source_blob":"714a12259bc0db677e8808285cc5ec04c46cba74","source_sha256":"7599701b0b08f687afa60aae33408ff9d3e3229286382dd755ca3af8aa33c697"},"Kuu.F112.PolygonNativeF55P93AssocFourCellCoherence":{"olean_sha256":"b91a7dd97b6a00fd1ea1bf19e48ff169bf8aeaf1299ecc159785cb3ec6234aef","source_blob":"7b86558938d42c2984ae3673b6a75268ba94bb60","source_sha256":"55104d32e9fbcb474ded529e3d16d879dc8ae3fe0e4a245982f4dee8d1511814"},"Kuu.F112.PolygonNativeF55P93FourQuotientStrictInterchange":{"olean_sha256":"8e9c8feddd0e48ffce0ffecd0f7b67e6b049271e8727ad273568765ae0928710","source_blob":"70461c7b2f54582f7c23155b8aa40e585dea7d99","source_sha256":"9964b7f1395f1c5b90e3dbdcb1c0ce313ff6604d712cd756986c9115353f85a0"},"Kuu.F112.PolygonNativeF55Presented":{"olean_sha256":"8a1b46a8dd0622d04ce847e76978ae91063a7c6a0dbddad6b22592186baba01a","source_blob":"40317a59e86a57dcde95af8a7a6bf63405ac22c8","source_sha256":"6b381e6a8bb4ce47ee3763e468f1767937aa01b5212bb4fcb37e222790dfb207"},"Kuu.F112.PolygonNativeF55Square":{"olean_sha256":"fbced45b4c30c987024d03def99eb0a46a93ef1f9040ad7cd92dbccf404783fa","source_blob":"039575f44d7092bed2f1c6e46f150dd345a7a7a2","source_sha256":"203e9fcd3c8c675b8f6a9e194264b81fbcd9d9d9ee330dff309129931553ecf2"}}
PARENT_NS='KUOS.Architecture.QiC60IncidenceV608Core.'
SCOPE='FACEWISE_ACTUAL_F45_F54_F55_P89_P93_LOCAL_CATEGORIES'
OBSTRUCTION='BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS'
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
    need(art['id']==ART and art['name']=='qi-v609-r3-sandbox-46827608458-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==c.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v609-r3-sandbox.yml','RUN_SCOPE')
    need(run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_REPO')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==HEAD and job['status']=='completed' and job['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Prefer verified cache for current canonical scope','Authenticate prior independent evidence and audit stable Lake-managed parent','Direct pinned Lean and actual MCP on new v6.09 source','Retain all evidence including failures'):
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
        old_standalone=obj('v608-standalone-receipt.json')
        need(sha(get('validation/direct.json'))==DIRECT and sha(get('lake-parent.json'))==PARENT_RECEIPT,'RECEIPT_DIGESTS')
        need(d['status']=='QI_V609_R3_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT and d['parent_receipt_sha256']==PARENT_RECEIPT and d['independent_ci'] is False and d['merge_authority'] is False,'DIRECT_BINDING')
        old_olean=get('validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN,'OLD_OLEAN')
        audited=s.audits(get('validation/direct.log').decode(),names)
        need(d['axioms']==audited,'DIRECT_AUDITS')
        need(r['status']=='QI_V609_R3_SANDBOX_GREEN' and r['canonical_head']==BASE and r['canonical_tree']==TREE and r['validation_head']==HEAD and r['source_blob']==s.BLOB and r['source_sha256']==s.SOURCE_SHA and r['parent_olean_sha256']==PARENT and r['standalone_parent_olean_sha256']==s.PARENT_OLEAN_SHA and r['olean_sha256']==OLEAN and r['direct_receipt_sha256']==DIRECT and r['parent_receipt_sha256']==PARENT_RECEIPT and r['error_warning_sorryAx']==[0,0,0] and r['direct_audit_count']==len(names)==30 and r['mcp_theorem_count']==len(thms)==10 and r['direct_seconds']==d['direct_seconds'] and r['independent_ci'] is False and r['merge_authority'] is False,'SANDBOX_BINDING')
        need(r['scope']==SCOPE and r['historical_f125_concrete_transport']==OBSTRUCTION and r['lineage_only'] is False and r['v607_lineage_only'] is True,'MATHEMATICAL_SCOPE')
        for key,value in (('v605_r1_failure_archive_sha256',V605_R1),('v608_r1_failure_archive_sha256',V608_R1),('v609_r1_failure_archive_sha256',V609_R1),('v609_r2_failure_archive_sha256',V609_R2),('prior_independent_archive_sha256',V608),('v607_historical_olean_sha256',V607_HIST)):
            need(old_parent[key]==value==r[key],'LINEAGE_BINDING:'+key)
        need(old_parent['geometry_dependencies']==GEOMETRY==r['geometry_dependencies'],'GEOMETRY_BINDING')
        need(old_parent['v607_lineage_only'] is True and old_parent['v607_lineage_state']==r['v607_lineage_state']=='ABSENT' and old_parent['v607_optional_current_olean_sha256'] is None and r['v607_optional_current_olean_sha256'] is None,'V607_HISTORICAL_OBSERVATION')
        # Retain just the complete outer archive. Stream nested members
        # into temporary siblings to avoid duplicate evidence and memory spikes.
        with tempfile.TemporaryDirectory(prefix='qi-v609-independent-replay-',dir=out.parent) as tmp:
            tmp=Path(tmp)
            def member(az,name,expected,size):
                info=az.getinfo(name)
                need(not info.is_dir() and info.file_size==size,'NESTED_SIZE:'+name)
                dst=tmp/name
                with az.open(name) as src,dst.open('xb') as f:
                    shutil.copyfileobj(src,f)
                need(sha(dst.read_bytes())==expected,'NESTED_DIGEST:'+name)
                return dst
            r2=member(z,'v609-r2-failure-retained.zip',V609_R2,410120503)
            with zipfile.ZipFile(r2) as fz:
                need(len(fz.namelist())==len(set(fz.namelist())),'V609_R2_DUPLICATE')
                log=fz.read('validation/direct.log')
                need(log.count(b'error: Expected type must not contain free variables')==4 and b'polygonSideCount (Polygon.pentagon' in log and b'polygonSideCount (Polygon.hexagon' in log,'V609_R2_DIAGNOSTICS')
                need('validation/sandbox.json' not in fz.namelist() and 'validation/direct.json' not in fz.namelist(),'V609_R2_NO_GREEN')
                r2p=json.loads(fz.read('lake-parent.json'))
                need(r2p['status']=='QI_V608_LAKE_PARENT_AUDITED' and r2p['validation_head']=='f9dcd69843b9e931e1b3659a0e99df13ce3c68cf' and r2p['audit_count']==16 and r2p['v607_lineage_state']=='ABSENT','V609_R2_PARENT')
                r1=member(fz,'v609-r1-failure-retained.zip',V609_R1,205025885)
                previous=member(fz,'v608-independent-retained.zip',V608,204874910)
            with zipfile.ZipFile(r1) as fz:
                need(len(fz.namelist())==len(set(fz.namelist())),'V609_R1_DUPLICATE')
                need('lake-parent.json' not in fz.namelist() and 'validation/direct.log' not in fz.namelist(),'V609_R1_NO_DIRECT')
                need(b'Build completed successfully (9230 jobs).' in fz.read('lake-parent-build.log'),'V609_R1_BUILD')
                need(sha(fz.read('v608-independent-retained.zip'))==V608,'V609_R1_PRIOR')
            r1.unlink()
            with zipfile.ZipFile(previous) as pz:
                need(len(pz.namelist())==len(set(pz.namelist())),'V608_DUPLICATE')
                need(pz.read('validation/independent.json')==get('v608-standalone-receipt.json'),'V608_RECEIPT')
                need(sha(pz.read('validation/candidate.olean'))==s.PARENT_OLEAN_SHA,'PARENT_STANDALONE_OLEAN')
                # Extract by exact member path, use a distinct local file.
                info=pz.getinfo('validation/sandbox-retained.zip')
                need(info.file_size==204508358,'V608_SANDBOX_SIZE')
                nested=tmp/'v608-sandbox.zip'
                with pz.open(info) as src,nested.open('xb') as dst:
                    shutil.copyfileobj(src,dst)
                need(sha(nested.read_bytes())=='519a647314f4eabae67ebcdcc14495c974585fea198626188f41e0bc93672c8c','V608_SANDBOX')
            with zipfile.ZipFile(nested) as pz:
                failure=member(pz,'v608-r1-failure-retained.zip',V608_R1,102159929)
                need(sha(pz.read('v607-independent-retained.zip'))=='3fa61d4c8761d2dbe93da6102704dc44fb09b87ab64aea841f1057c1d5ba48d0','V607_ARCHIVE')
            with zipfile.ZipFile(failure) as fz:
                log=fz.read('validation/direct.log')
                need(all(x in log for x in (b'Equiv.injective',b'isoWhiskerRight',b'pentagonalSlotIndex_bijective._native.native_decide.ax_1_1')),'V608_R1_DIAGNOSTICS')
        need(old_standalone['status']=='QI_V608_R2A_INDEPENDENT_LEAN_GREEN' and old_standalone['source_blob']==s.PARENT_BLOB and old_standalone['source_sha256']==s.PARENT_SHA and old_standalone['olean_sha256']==s.PARENT_OLEAN_SHA and old_standalone['direct_audit_count']==16 and old_standalone['fresh_independent_direct'] is True and old_standalone['olean_bytes_equal'] is True and old_standalone['historical_f125_concrete_transport']==OBSTRUCTION,'V608_STANDALONE')
        need(old_standalone['lake_parent_olean_sha256']==V607_HIST and old_standalone['v605_r1_failure_archive_sha256']==V605_R1 and old_standalone['v608_r1_failure_archive_sha256']==V608_R1,'V608_ANCESTRY')
        need(old_parent['status']=='QI_V608_LAKE_PARENT_AUDITED' and old_parent['canonical_head']==BASE and old_parent['canonical_tree']==TREE and old_parent['validation_head']==HEAD and old_parent['source_blob']==s.PARENT_BLOB and old_parent['source_sha256']==s.PARENT_SHA and old_parent['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and old_parent['lake_olean_sha256']==PARENT and old_parent['byte_equal_to_standalone'] is False and old_parent['audit_count']==16 and old_parent['error_warning_sorryAx']==[0,0,0] and old_parent['lineage_only'] is False,'LAKE_PARENT_BINDING')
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
            need(obj('validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT,'v607_optional_current_olean_sha256':None,'geometry_dependencies':GEOMETRY},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V609_R3_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'v605_r1_failure_archive_sha256':V605_R1,'v608_r1_failure_archive_sha256':V608_R1,'v609_r1_failure_archive_sha256':V609_R1,'v609_r2_failure_archive_sha256':V609_R2,'geometry_dependencies':GEOMETRY,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V609_R3_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==old_parent['lean_version']==old_standalone['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiC60GenuineIncidenceCoreV6_8.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeMinimumRecoveryObservationV6_7.olean'
    module='KUOS.Architecture.QiC60GenuineIncidenceCoreV6_8'
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',module,*GEOMETRY],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-10000:],flush=True)
    need(proc.returncode==0,'PARENT_BUILD')
    need(parent.is_file() and sha(parent.read_bytes())==PARENT,'PARENT_DEPENDENCY_DIGEST')
    current_optional=sha(ancestor.read_bytes()) if ancestor.is_file() else None
    current_state='ABSENT' if current_optional is None else ('MATCH' if current_optional==V607_HIST else 'DIFFERENT')
    save(out/'v607-lineage-observation.json',{'historical_olean_sha256':V607_HIST,'sandbox_optional_olean_sha256':None,'independent_optional_olean_sha256':current_optional,'state':current_state,'mathematical_dependency':False})
    parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV608\w+)\s*$',(root/s.PARENT).read_text())
    need(len(parent_names)==len(set(parent_names))==16 and set(parent_names)==set(old_parent['axioms']),'PARENT_NAMES')
    audit=out/'AuditLakeParentV608.lean'
    with audit.open('x') as f:
        f.write('import '+module+'\n'+'\n'.join('#print axioms '+PARENT_NS+n for n in parent_names)+'\n')
    with (out/'lake-parent-audit.log').open('x') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    log=(out/'lake-parent-audit.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',log),'FRESH_PARENT_DIAGNOSTIC')
    fresh_parent={}
    for full,_,raw_ax in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if not full.startswith(PARENT_NS+'selectedV608'): continue
        n=full.removeprefix(PARENT_NS)
        need(n in parent_names and n not in fresh_parent,'PARENT_NAME:'+n)
        fresh_parent[n]=s.normalize([v.strip() for v in raw_ax.split(',') if v.strip()])
    need(fresh_parent==old_parent['axioms']==old_standalone['axioms'],'FRESH_PARENT_AUDIT')
    save(out/'lake-parent-replay.json',{'canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'audit_count':len(fresh_parent),'axioms':fresh_parent,'lake_olean_sha256':PARENT,'v607_historical_olean_sha256':V607_HIST,'v607_optional_current_olean_sha256':current_optional,'prior_independent_archive_sha256':V608,'error_warning_sorryAx':[0,0,0]})
    def dependencies():
        canonical()
        need(parent.is_file() and sha(parent.read_bytes())==PARENT,'LAKE_PARENT_OLEAN_MISMATCH')
        need((sha(ancestor.read_bytes()) if ancestor.is_file() else None)==current_optional,'V607_OPTIONAL_OBSERVATION_DRIFT')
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
    result={'status':'QI_V609_R3_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE,'fresh_independent_direct':True,'direct_seconds':elapsed,'lean_version':version,'axioms':rows,'direct_audit_count':len(rows),'replayed_actual_mcp_audit_count':len(mp),'fresh_mcp_calls':0,'stable_input_snapshots_replayed':len(stages),'parent_audit_count':16,'lake_parent_olean_sha256':PARENT,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'v607_historical_olean_sha256':V607_HIST,'v607_optional_current_olean_sha256':current_optional,'v607_lineage_state':current_state,'v607_lineage_only':True,'olean_sha256':OLEAN,'olean_bytes_equal':True,'v605_r1_failure_archive_sha256':V605_R1,'prior_independent_archive_sha256':V608,'v608_r1_failure_archive_sha256':V608_R1,'v609_r1_failure_archive_sha256':V609_R1,'v609_r2_failure_archive_sha256':V609_R2,'geometry_dependencies':GEOMETRY,'scope':SCOPE,'historical_f125_concrete_transport':'BLOCKED_INHERITED_NATIVE_DECIDE_AXIOMS','error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V609_R3_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
