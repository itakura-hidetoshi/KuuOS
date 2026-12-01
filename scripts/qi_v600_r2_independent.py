#!/usr/bin/env python3
"""Separate runner independent fresh Lean compilation of Qi v6.00.
Revalidate exact successful sandbox and failed R1 artifacts, never transfer
whole-workflow success from the failed R1. No canonical mutation or merge.
"""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
import zipfile

import qi_v600_r1_cached_sandbox as r1
import qi_v600_r2_cached_mcp_repair as r2

need,sha,blob,save=r1.need,r1.sha,r1.blob,r1.save
BASE=r1.BASE
HEAD='717f795cfb611003e47849a9141714cc5cb2595b'
RUN=46587598318
JOB=142437188159
ARTIFACT=15457459134
ARCHIVE_SHA='3822e2157cb854703ec8e04b26d562c0cd1afeaaaa005331709b1cd62f92e49e'
ARCHIVE_SIZE=605979
PARENT_SHA='72644613bdd2f36098a4e570dc9f6000e7a500df8f7c7b12fadde7421b5029bf'
BRANCH='validation/qi-v600-r1-20261201'

def read_json(path):
    return json.loads(path.read_bytes())

def retain_sandbox(root,out,raw,names,thms):
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    a=cache.api('actions/artifacts/'+str(ARTIFACT))
    w=a['workflow_run']
    need(a['id']==ARTIFACT and a['name']=='qi-v600-r2-sandbox-46587598318-1'
         and a['expired'] is False and a['size_in_bytes']==ARCHIVE_SIZE
         and a['digest']=='sha256:'+ARCHIVE_SHA and w['id']==RUN
         and w['repository_id']==w['head_repository_id']==cache.REPO_ID
         and w['head_sha']==HEAD and w['head_branch']==BRANCH,'R2_ARTIFACT_IDENTITY')
    run=cache.api('actions/runs/'+str(RUN))
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH
         and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='success'
         and run['path'].split('@',1)[0]=='.github/workflows/qi-v600-r2-cached-mcp-repair.yml'
         and run['repository']['id']==run['head_repository']['id']==cache.REPO_ID,'R2_RUN_IDENTITY')
    jobs=cache.api('actions/runs/'+str(RUN)+'/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'R2_JOB_INVENTORY')
    j=jobs['jobs'][0]
    need(j['id']==JOB and j['head_sha']==HEAD and j['status']=='completed'
         and j['conclusion']=='success','R2_JOB_IDENTITY')
    ss={s['name']:s for s in j['steps']}
    for step in ('Bind exact R1 source and both validation scripts',
                 'Require exact certified archive and fixed proof scope',
                 'Verify exact R1 direct artifacts and run fresh actual Lean MCP (14 theorems)',
                 'Preserve current-run evidence, including incomplete or failed runs'):
        need(ss[step]['status']=='completed' and ss[step]['conclusion']=='success','R2_STEP:'+step)
    archive=out/'r2-source-bound-evidence.zip'
    cache.download_zip({'artifact_id':ARTIFACT,'artifact_digest':ARCHIVE_SHA,'artifact_size':ARCHIVE_SIZE},archive)
    retained=out/'r2-retained';retained.mkdir()
    expected={'r1-source-bound-evidence.zip','r1-reuse.json','dependencies.log','mcp-initialize.json',
              'mcp-diagnostics-error.json','mcp-diagnostics-warning.json','sandbox.json'}
    expected|={'r1-retained/'+x for x in r2.R1_FILES}
    expected|={f'mcp-verify-{i:02d}.json' for i in range(len(thms))}
    with zipfile.ZipFile(archive) as z:
        info=z.infolist()
        need(len(info)==len(expected) and {i.filename for i in info}==expected,'R2_ARCHIVE_INVENTORY')
        for i in info:
            need(not i.is_dir() and 0<i.file_size<=5*1024*1024,'R2_MEMBER_SIZE')
            dest=retained/i.filename;dest.parent.mkdir(parents=True,exist_ok=True)
            dest.write_bytes(z.read(i))
    nested=retained/'r1-source-bound-evidence.zip'
    need(nested.stat().st_size==r2.R1_ARCHIVE_SIZE and sha(nested.read_bytes())==r2.R1_ARCHIVE_SHA,'NESTED_R1_ARCHIVE')
    with zipfile.ZipFile(nested) as z:
        need(len(z.infolist())==len(r2.R1_FILES) and set(z.namelist())==set(r2.R1_FILES),'R1_INVENTORY')
        for name,digest in r2.R1_FILES.items():
            need(sha(z.read(name))==digest and (retained/'r1-retained'/name).read_bytes()==z.read(name),'R1_MEMBER:'+name)
    prior=read_json(retained/'r1-retained/direct.json')
    audits=r1.parse_audit((retained/'r1-retained/direct.log').read_text(),names)
    need(prior['status']=='LOCAL_DIRECT_ONLY' and prior['base_expected']==BASE
         and prior['source_blob']==blob(raw)==r1.CANDIDATE_BLOB
         and prior['source_sha256']==sha(raw)==r1.CANDIDATE_SHA
         and prior['axioms']==audits and prior['olean_sha256']==r2.R1_FILES['candidate.olean']
         and prior['independent_ci'] is False,'R1_DIRECT_BINDING')
    reuse=read_json(retained/'r1-reuse.json')
    need(reuse['status']=='EXACT_PRIOR_DIRECT_REUSED' and reuse['source_head']==r2.R1_HEAD
         and reuse['run_id']==r2.R1_RUN and reuse['job_id']==r2.R1_JOB
         and reuse['artifact_id']==r2.R1_ARTIFACT and reuse['archive_sha256']==r2.R1_ARCHIVE_SHA
         and reuse['members_sha256']==r2.R1_FILES and reuse['fresh_direct_compile'] is False
         and reuse['independent_ci'] is False,'R1_REUSE_BINDING')
    r2.transport_regression((retained/'r1-retained/mcp-diagnostics-error.json').read_bytes())
    sandbox=read_json(retained/'sandbox.json')
    need(sandbox['status']=='DIRECT_REUSED_AND_REAL_MCP_LOCAL_ONLY' and sandbox['base_expected']==BASE
         and sandbox['source_head']==HEAD and sandbox['source_blob']==r1.CANDIDATE_BLOB
         and sandbox['source_sha256']==r1.CANDIDATE_SHA and sandbox['r1_run']==r2.R1_RUN
         and sandbox['r1_artifact']==r2.R1_ARTIFACT and sandbox['r1_archive_sha256']==r2.R1_ARCHIVE_SHA
         and sandbox['direct_receipt_sha256']==r2.R1_FILES['direct.json']
         and sandbox['direct_olean_sha256']==r2.R1_FILES['candidate.olean']
         and sandbox['direct_audit_count']==len(names)==18 and sandbox['fresh_direct_compile'] is False
         and sandbox['mcp_theorem_count']==len(thms)==14 and sandbox['parent_olean_sha256']==PARENT_SHA
         and sandbox['independent_ci'] is False and sandbox['merge_authority'] is False,'R2_RECEIPT_BINDING')
    need(read_json(retained/'mcp-initialize.json')['result']['serverInfo']['version']=='0.30.0','R2_MCP_VERSION')
    for severity in ('error','warning'):
        r2.clean_diag(read_json(retained/f'mcp-diagnostics-{severity}.json'))
    mp={}
    for i,name in enumerate(thms):
        mp[name]=r2.audit_mcp(read_json(retained/f'mcp-verify-{i:02d}.json'),audits[name])
    need(mp==sandbox['mcp_axioms'],'R2_MCP_BINDING')
    save(out/'sandbox-replay.json',{'status':'EXACT_R2_SANDBOX_REPLAY','run':RUN,'job':JOB,
       'artifact':ARTIFACT,'archive_sha256':ARCHIVE_SHA,'raw_mcp_audits':len(mp),
       'r1_member_sha256':r2.R1_FILES,'raw_r2_member_sha256':{p:sha((retained/p).read_bytes()) for p in sorted(expected)},
       'fresh_mcp_calls':0,'independent_ci':False})
    print('QI_V600_R2_EXACT_SANDBOX_REPLAY',len(audits),len(mp),flush=True)
    return prior,audits,mp

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--root',required=True,type=Path);p.add_argument('--candidate',required=True,type=Path)
    p.add_argument('--out',required=True,type=Path)
    a=p.parse_args();root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    raw=a.candidate.read_bytes();names,thms=r1.inventory(raw);r1.check_pins(root)
    need(subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()==BASE,'CANONICAL_HEAD')
    need(int(os.environ['GITHUB_RUN_ID']) not in (RUN,r2.R1_RUN),'SEPARATE_RUN_REQUIRED')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need('version 4.30.0-rc2' in version,'LEAN_BINARY_PIN')
    prior,audits,mp=retain_sandbox(root,out,raw,names,thms)
    need(prior['lean_version']==version,'LEAN_VERSION_MISMATCH')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99.olean'
    if not parent.is_file():
        with (out/'dependencies.log').open('w') as f:
            proc=subprocess.run(['bash','scripts/build_lean4.sh','--no-update','--no-cache','--target',
                 'KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99'],cwd=root,stdout=f,stderr=subprocess.STDOUT)
        need(proc.returncode==0,'INDEPENDENT_PARENT_BUILD')
    else:(out/'dependencies.log').write_text('REUSE_VERIFIED_CANONICAL_PARENT_OLEAN\n')
    need(parent.is_file() and sha(parent.read_bytes())==PARENT_SHA,'PARENT_OLEAN_IDENTITY')
    target=root/r1.SOURCE;need(not target.exists(),'OVERWRITE_FORBIDDEN')
    target.write_bytes(raw)
    fresh=out/'candidate.olean'
    need(not fresh.exists(),'FRESH_OUTPUT_REQUIRED')
    start=time.monotonic()
    with (out/'independent-direct.log').open('w') as f:
        proc=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',
                    '-o',str(fresh),r1.SOURCE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    elapsed=time.monotonic()-start
    log=(out/'independent-direct.log').read_text()
    print(log,flush=True)
    need(proc.returncode==0 and fresh.is_file(),'INDEPENDENT_DIRECT_LEAN_FAILED')
    rows=r1.parse_audit(log,names)
    need(rows==audits and all(rows[n]==mp[n] for n in thms),'INDEPENDENT_AXIOM_MISMATCH')
    new_sha=sha(fresh.read_bytes())
    need(new_sha==prior['olean_sha256']==r2.R1_FILES['candidate.olean']
         and fresh.read_bytes()==(out/'r2-retained/r1-retained/candidate.olean').read_bytes(),'INDEPENDENT_OLEAN_MISMATCH')
    r1.check_pins(root)
    need(target.read_bytes()==raw and a.candidate.read_bytes()==raw
         and sha(parent.read_bytes())==PARENT_SHA,'FINAL_INPUT_DRIFT')
    result={'status':'QI_V600_R2_INDEPENDENT_LEAN_GREEN','source_head':os.environ['GITHUB_SHA'],
       'canonical_head':BASE,'source_blob':blob(raw),'source_sha256':sha(raw),
       'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ARTIFACT,
       'sandbox_archive_sha256':ARCHIVE_SHA,'lean_version':version,
       'fresh_independent_direct':True,'direct_seconds':elapsed,'axioms':rows,
       'direct_audit_count':len(rows),'replayed_actual_mcp_audit_count':len(mp),
       'fresh_mcp_calls':0,'olean_sha256':new_sha,'olean_bytes_equal':True,
       'parent_olean_sha256':PARENT_SHA,'error_warning_sorryAx':[0,0,0],
       'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V600_R2_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
