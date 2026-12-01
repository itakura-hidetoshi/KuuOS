#!/usr/bin/env python3
"""Qi v6.05 R2 independent fresh Lean and exact replay of actual sandbox MCP.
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
import qi_v605_r2_sandbox as s

BASE=s.BASE
TREE=s.BASE_TREE
RUN=46762448306
JOB=143054291266
HEAD='aa0f40b6536e5751145bf2d7a125b1c3614d3dec'
BRANCH='validation/qi-v605-r2-20261202'
ART=15548049626
SIZE=50361088
ARCHIVE='af28353383f2480fdafb7dac9f8a11f6788fc7a6d8f3bf2ad2ac4662316e3ac9'
PARENT='66bd2d76c03ade10aa3af3b2b747ef6e611c868da6e7fd7b3a375e3ee07c1112'
ANCESTOR='0d06b9cc32215fa2b3b513f7cbaa0951107e1593c628492b03182928dc2a7236'
OLEAN='ff6b2d03cd8ef20476d2e886cb66cafd35f369bd1d36f5ee1336c32736eb2052'
DIRECT='f8d84c1b16d0fa974fb8ea128a1cd7a340d432ff5912325e1bca4b40cddea5a6'
PARENT_RECEIPT='730586ef591888e097dbe3e0f6152d751a6828baa8a1c373d94b895cb446b979'
R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
V604='cac551c38b594aad41da2d72f34eeb785b1146e6ad680f1d2d70cfb73a595da0'
need,sha,blob,save=s.need,s.sha,s.blob,s.save

def main():
    p=argparse.ArgumentParser()
    for k in ('root','candidate','out','parent-receipt'):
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
    need(art['id']==ART and art['name']=='qi-v605-r2-sandbox-46762448306-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==c.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v605-r2-sandbox.yml','RUN_SCOPE')
    need(run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_REPO')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['head_sha']==HEAD and job['status']=='completed' and job['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Prefer verified cache for current canonical scope','Authenticate prior independent evidence and audit stable Lake-managed parent','Direct pinned Lean and actual MCP on new v6.05 source','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP:'+n)
    archive=out/'sandbox-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        members=z.namelist()
        need(len(members)==len(set(members)),'DUPLICATE_ARCHIVE_MEMBER')
        def get(n):
            info=z.getinfo(n)
            need(not info.is_dir() and 0<info.file_size<=64*1024*1024,'MEMBER_SIZE:'+n)
            return z.read(n)
        def obj(n):return json.loads(get(n))
        d=obj('validation/direct.json')
        r=obj('validation/sandbox.json')
        old_parent=obj('lake-parent.json')
        old_standalone=obj('v604-standalone-receipt.json')
        need(sha(get('validation/direct.json'))==DIRECT and sha(get('lake-parent.json'))==PARENT_RECEIPT,'RECEIPT_DIGESTS')
        need(d['status']=='QI_V605_R2_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT and d['parent_receipt_sha256']==PARENT_RECEIPT and d['independent_ci'] is False and d['merge_authority'] is False,'DIRECT_BINDING')
        old_olean=get('validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN,'OLD_OLEAN')
        audited=s.audits(get('validation/direct.log').decode(),names)
        need(d['axioms']==audited,'DIRECT_AUDITS')
        need(r['status']=='QI_V605_R2_SANDBOX_GREEN' and r['canonical_head']==BASE and r['canonical_tree']==TREE and r['validation_head']==HEAD and r['source_blob']==s.BLOB and r['source_sha256']==s.SOURCE_SHA and r['parent_olean_sha256']==PARENT and r['standalone_parent_olean_sha256']==s.PARENT_OLEAN_SHA and r['olean_sha256']==OLEAN and r['direct_receipt_sha256']==DIRECT and r['parent_receipt_sha256']==PARENT_RECEIPT and r['error_warning_sorryAx']==[0,0,0] and r['direct_audit_count']==len(names)==24 and r['mcp_theorem_count']==len(thms)==15 and r['direct_seconds']==d['direct_seconds'] and r['independent_ci'] is False and r['merge_authority'] is False,'SANDBOX_BINDING')
        need(sha(get('v605-r1-failure-retained.zip'))==R1==r['v605_r1_failure_archive_sha256'],'R1_ARCHIVE')
        fail=obj('v605-r1-failure-retained.json')
        need(fail==old_parent['v605_r1_failure'] and fail['archive_sha256']==R1 and fail['reexecuted'] is False and fail['errors']==2 and fail['conclusion']=='failure','R1_RECEIPT')
        import io
        with zipfile.ZipFile(io.BytesIO(get('v605-r1-failure-retained.zip'))) as failed:
            log=failed.read('validation/direct.log')
            need(sha(log)==fail['direct_log_sha256'] and len(re.findall(rb'\berror:',log))==2 and b'omega could not prove the goal' in log and b'congrArg Subtype.val h' in log,'R1_DIAGNOSTIC_REPLAY')
        need(sha(get('v604-independent-retained.zip'))==V604,'V604_ARCHIVE')
        need(old_standalone['status']=='QI_V604_R3_INDEPENDENT_LEAN_GREEN' and old_standalone['source_blob']==s.PARENT_BLOB and old_standalone['source_sha256']==s.PARENT_SHA and old_standalone['olean_sha256']==s.PARENT_OLEAN_SHA and old_standalone['direct_audit_count']==29 and old_standalone['fresh_independent_direct'] is True and old_standalone['olean_bytes_equal'] is True,'V604_STANDALONE')
        need(old_parent['status']=='QI_V604_LAKE_PARENT_AUDITED' and old_parent['canonical_head']==BASE and old_parent['canonical_tree']==TREE and old_parent['validation_head']==HEAD and old_parent['source_blob']==s.PARENT_BLOB and old_parent['source_sha256']==s.PARENT_SHA and old_parent['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and old_parent['lake_olean_sha256']==PARENT and old_parent['prerequisite_olean_sha256']==ANCESTOR and old_parent['prior_independent_archive_sha256']==V604 and old_parent['byte_equal_to_standalone'] is False and old_parent['audit_count']==29 and old_parent['error_warning_sorryAx']==[0,0,0],'LAKE_PARENT_BINDING')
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
        need(len(stages)==37 and {x for x in members if x.startswith('validation/inputs-')}=={'validation/inputs-'+t+'.json' for t in stages},'INPUT_SNAPSHOT_INVENTORY')
        for t in stages:
            need(obj('validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT,'prerequisite_olean_sha256':ANCESTOR},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V605_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'r1_failure_archive_sha256':R1,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V605_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    new_parent=json.loads(a.parent_receipt.read_bytes())
    need(new_parent['validation_head']==vh and new_parent['status']==old_parent['status'] and new_parent['axioms']==old_parent['axioms'] and new_parent['audit_count']==29 and new_parent['error_warning_sorryAx']==[0,0,0] and new_parent['v605_r1_failure']==fail,'FRESH_PARENT_AUDIT')
    for k in ('canonical_head','canonical_tree','source_blob','source_sha256','standalone_olean_sha256','lake_olean_sha256','prerequisite_olean_sha256','prior_independent_archive_sha256','lean_version'):
        need(new_parent[k]==old_parent[k],'FRESH_PARENT_BINDING:'+k)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==old_parent['lean_version']==new_parent['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeBudgetDescentV6_4.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3.olean'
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
    result={'status':'QI_V605_R2_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE,'fresh_independent_direct':True,'direct_seconds':elapsed,'lean_version':version,'axioms':rows,'direct_audit_count':len(rows),'replayed_actual_mcp_audit_count':len(mp),'fresh_mcp_calls':0,'stable_input_snapshots_replayed':len(stages),'parent_audit_count':29,'lake_parent_olean_sha256':PARENT,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'prerequisite_olean_sha256':ANCESTOR,'olean_sha256':OLEAN,'olean_bytes_equal':True,'v605_r1_failure_archive_sha256':R1,'error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V605_R2_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
