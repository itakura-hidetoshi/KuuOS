#!/usr/bin/env python3
"""Qi v6.07 R1 independent fresh Lean and exact replay of actual sandbox MCP.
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
import qi_v607_r1_sandbox as s

BASE=s.BASE
TREE=s.BASE_TREE
RUN=46803288084
JOB=143194878538
HEAD='ee0c85cca2f1ce2853a20bf500daaaa4b6f599c7'
BRANCH='validation/qi-v607-r1-20261202'
ART=15568261054
SIZE=101605578
ARCHIVE='eaf3f0cdefa788206e568df52fbcbd9d404325b56a40d053580c1bc2e81c7fad'
PARENT='36901bdda0ee7e163e0f6d023ee8c1da81069afa727af29a4bf1b6503fd232e2'
ANCESTOR='5e1bcd2c7a55ee95dcdb54878c15c84085f80965768ab5678792d5c192a79cc5'
OLEAN='816e8bac4921641e8e4f969341d0c4ef1b977750bb6c2619c7679d22fd498850'
DIRECT='b43969d15d56f11edb60912ec9d8063fe6412c38e252f0c7941134a08d0b9652'
PARENT_RECEIPT='f8bf102da2c69ed25da055bbdd1673af3dadd994c901aef620975d5e2a62dba3'
R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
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
    need(art['id']==ART and art['name']=='qi-v607-r1-sandbox-46803288084-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==c.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v607-r1-sandbox.yml','RUN_SCOPE')
    need(run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_REPO')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==HEAD and job['status']=='completed' and job['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Prefer verified cache for current canonical scope','Authenticate prior independent evidence and audit stable Lake-managed parent','Direct pinned Lean and actual MCP on new v6.07 source','Retain all evidence including failures'):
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
        old_standalone=obj('v606-standalone-receipt.json')
        need(sha(get('validation/direct.json'))==DIRECT and sha(get('lake-parent.json'))==PARENT_RECEIPT,'RECEIPT_DIGESTS')
        need(d['status']=='QI_V607_R1_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT and d['parent_receipt_sha256']==PARENT_RECEIPT and d['independent_ci'] is False and d['merge_authority'] is False,'DIRECT_BINDING')
        old_olean=get('validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN,'OLD_OLEAN')
        audited=s.audits(get('validation/direct.log').decode(),names)
        need(d['axioms']==audited,'DIRECT_AUDITS')
        need(r['status']=='QI_V607_R1_SANDBOX_GREEN' and r['canonical_head']==BASE and r['canonical_tree']==TREE and r['validation_head']==HEAD and r['source_blob']==s.BLOB and r['source_sha256']==s.SOURCE_SHA and r['parent_olean_sha256']==PARENT and r['standalone_parent_olean_sha256']==s.PARENT_OLEAN_SHA and r['olean_sha256']==OLEAN and r['direct_receipt_sha256']==DIRECT and r['parent_receipt_sha256']==PARENT_RECEIPT and r['error_warning_sorryAx']==[0,0,0] and r['direct_audit_count']==len(names)==10 and r['mcp_theorem_count']==len(thms)==8 and r['direct_seconds']==d['direct_seconds'] and r['independent_ci'] is False and r['merge_authority'] is False,'SANDBOX_BINDING')
        need(old_parent['v605_r1_failure_archive_sha256']==R1==r['v605_r1_failure_archive_sha256'],'R1_BINDING')
        prior=get('v606-independent-retained.zip')
        need(sha(prior)==V606==r['prior_independent_archive_sha256'],'V606_ARCHIVE')
        import io
        with zipfile.ZipFile(io.BytesIO(prior)) as pz:
            need(len(pz.namelist())==len(set(pz.namelist())),'PRIOR_DUPLICATE')
            need(pz.read('validation/independent.json')==get('v606-standalone-receipt.json'),'PRIOR_RECEIPT')
            need(sha(pz.read('validation/candidate.olean'))==s.PARENT_OLEAN_SHA,'PARENT_STANDALONE_OLEAN')
            prior_sandbox=pz.read('validation/sandbox-retained.zip')
            need(sha(prior_sandbox)==V606_SANDBOX,'PRIOR_SANDBOX')
        with zipfile.ZipFile(io.BytesIO(prior_sandbox)) as pz:
            older=pz.read('v605-independent-retained.zip')
            need(sha(older)==V605,'V605_ARCHIVE')
        with zipfile.ZipFile(io.BytesIO(older)) as pz:
            older_sandbox=pz.read('validation/sandbox-retained.zip')
            need(sha(older_sandbox)==V605_SANDBOX,'V605_SANDBOX')
        with zipfile.ZipFile(io.BytesIO(older_sandbox)) as pz:
            failure=pz.read('v605-r1-failure-retained.zip')
            need(sha(failure)==R1,'R1_ARCHIVE')
            need(sha(pz.read('v604-independent-retained.zip'))=='cac551c38b594aad41da2d72f34eeb785b1146e6ad680f1d2d70cfb73a595da0','V604_ARCHIVE')
        with zipfile.ZipFile(io.BytesIO(failure)) as fz:
            log=fz.read('validation/direct.log')
            need(len(re.findall(rb'\berror:',log))==2 and b'omega could not prove the goal' in log and b'congrArg Subtype.val h' in log,'R1_DIAGNOSTICS')
        del prior, prior_sandbox, older, older_sandbox, failure
        need(old_standalone['status']=='QI_V606_R1_INDEPENDENT_LEAN_GREEN' and old_standalone['source_blob']==s.PARENT_BLOB and old_standalone['source_sha256']==s.PARENT_SHA and old_standalone['olean_sha256']==s.PARENT_OLEAN_SHA and old_standalone['direct_audit_count']==22 and old_standalone['fresh_independent_direct'] is True and old_standalone['olean_bytes_equal'] is True,'V606_STANDALONE')
        need(old_parent['status']=='QI_V606_LAKE_PARENT_AUDITED' and old_parent['canonical_head']==BASE and old_parent['canonical_tree']==TREE and old_parent['validation_head']==HEAD and old_parent['source_blob']==s.PARENT_BLOB and old_parent['source_sha256']==s.PARENT_SHA and old_parent['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and old_parent['lake_olean_sha256']==PARENT and old_parent['prerequisite_olean_sha256']==ANCESTOR and old_parent['prior_independent_archive_sha256']==V606 and old_parent['byte_equal_to_standalone'] is False and old_parent['audit_count']==22 and old_parent['error_warning_sorryAx']==[0,0,0],'LAKE_PARENT_BINDING')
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
        need(len(stages)==23 and {x for x in members if x.startswith('validation/inputs-')}=={'validation/inputs-'+t+'.json' for t in stages},'INPUT_SNAPSHOT_INVENTORY')
        for t in stages:
            need(obj('validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT,'prerequisite_olean_sha256':ANCESTOR},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V607_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'r1_failure_archive_sha256':R1,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V607_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==old_parent['lean_version']==old_standalone['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeResidualFiberCardinalityV6_5.olean'
    module='KUOS.Architecture.QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6'
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',module],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-10000:],flush=True)
    need(proc.returncode==0,'PARENT_BUILD')
    need(parent.is_file() and sha(parent.read_bytes())==PARENT and ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'PARENT_DEPENDENCY_DIGESTS')
    parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV606\w+)\s*$',(root/s.PARENT).read_text())
    need(len(parent_names)==len(set(parent_names))==22 and set(parent_names)==set(old_parent['axioms']),'PARENT_NAMES')
    audit=out/'AuditLakeParentV606.lean'
    with audit.open('x') as f:
        f.write('import '+module+'\n'+'\n'.join('#print axioms '+s.NS+n for n in parent_names)+'\n')
    with (out/'lake-parent-audit.log').open('x') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(audit)],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    log=(out/'lake-parent-audit.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and not re.search(r'\b(?:error|warning):|\bsorryAx\b',log),'FRESH_PARENT_DIAGNOSTIC')
    fresh_parent={}
    for full,_,raw_ax in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if not full.startswith(s.NS+'selectedV606'): continue
        n=full.removeprefix(s.NS)
        need(n in parent_names and n not in fresh_parent,'PARENT_NAME:'+n)
        fresh_parent[n]=s.normalize([v.strip() for v in raw_ax.split(',') if v.strip()])
    need(fresh_parent==old_parent['axioms']==old_standalone['axioms'],'FRESH_PARENT_AUDIT')
    save(out/'lake-parent-replay.json',{'canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'audit_count':len(fresh_parent),'axioms':fresh_parent,'lake_olean_sha256':PARENT,'prerequisite_olean_sha256':ANCESTOR,'prior_independent_archive_sha256':V606,'error_warning_sorryAx':[0,0,0]})
    def dependencies():
        canonical()
        need(parent.is_file() and sha(parent.read_bytes())==PARENT,'LAKE_PARENT_OLEAN_MISMATCH')
        need(ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'ANCESTOR_OLEAN_MISMATCH')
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
    result={'status':'QI_V607_R1_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE,'fresh_independent_direct':True,'direct_seconds':elapsed,'lean_version':version,'axioms':rows,'direct_audit_count':len(rows),'replayed_actual_mcp_audit_count':len(mp),'fresh_mcp_calls':0,'stable_input_snapshots_replayed':len(stages),'parent_audit_count':22,'lake_parent_olean_sha256':PARENT,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'prerequisite_olean_sha256':ANCESTOR,'olean_sha256':OLEAN,'olean_bytes_equal':True,'v605_r1_failure_archive_sha256':R1,'prior_independent_archive_sha256':V606,'error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V607_R1_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
