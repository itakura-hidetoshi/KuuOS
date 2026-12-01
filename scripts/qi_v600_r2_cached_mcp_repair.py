#!/usr/bin/env python3
"""Qi v6.00 R2 transport repair: retain exact R1 direct Lean, run fresh MCP.
No change to the candidate, canonical proof inputs, public root or pins.
A local receipt is not independent CI or merge authority.
"""
import argparse
import copy
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import zipfile

import qi_v600_r1_cached_sandbox as r1

BASE=r1.BASE
R1_HEAD='6ec691423ab0455ff82593cf8516feed495577f6'
R1_RUN=46586240157
R1_JOB=142432718168
R1_ARTIFACT=15457630871
R1_BRANCH='validation/qi-v600-r1-20261201'
R1_ARCHIVE_SHA='83112a83f29817ddd86a097f286dfb6a8854bef105bbe518cd5c6b0ab05bfb17'
R1_ARCHIVE_SIZE=221726
R1_FILES={
    'candidate.olean':'c0267a6882a78b4d03dd0bb60455c4c4c269b88a1b8e022eaed98f009397f56a',
    'direct.json':'86c1f9683da4cc1ac24ddca70fbd55aed718dfb226ccc20bc48251898bae2c07',
    'dependencies.log':'5605a2705215b12848b8c16bb1005d4608e27f124d8ca2d4a7ef53c2e1df1b9c',
    'direct.log':'e3ed935c20dfe1f639f5e38eea2acf0a1f48e7263392dabcacaf2fb5f5b7379f',
    'mcp-diagnostics-error.json':'89c2ac174f87c34dcb6ba7d9a8a55d34e9ccd426913a25e29f4b5868e5b4df78',
    'mcp-initialize.json':'bd56b173b9e845551666c0969b633320b3cd31772f8c5163a8a750a33a4317e9',
}
need,sha,blob,save=r1.need,r1.sha,r1.blob,r1.save

def structured(response):
    # Same strict representation agreement as VerifyOS v0.14 R2.
    value=response.get('result')
    need(isinstance(value,dict) and value.get('isError') is False,'MCP_ERROR')
    content=value.get('content')
    need(isinstance(content,list) and all(isinstance(x,dict) for x in content),'MCP_CONTENT')
    texts=[x.get('text') for x in content if x.get('type')=='text']
    need(len(texts)==1 and isinstance(texts[0],str),'MCP_TEXT_RESULT')
    text_obj=json.loads(texts[0])
    need(isinstance(text_obj,dict),'MCP_TEXT_RESULT')
    obj=value.get('structuredContent')
    need(isinstance(obj,dict),'MCP_STRUCTURED_RESULT')
    if set(obj)=={'result'}:
        obj=obj['result']
    need(isinstance(obj,dict) and obj==text_obj,'MCP_REPRESENTATION_MISMATCH')
    return obj

def clean_diag(response):
    d=structured(response)
    need(d.get('success') is True and d.get('partial') is False
         and d.get('timed_out') is False and d.get('failed_dependencies')==[]
         and d.get('items')==[],'MCP_DIAGNOSTICS')
    return d

def normalize(values):
    need(isinstance(values,list) and all(isinstance(x,str) for x in values),'MCP_AXIOM_FORMAT')
    aliases={'Classical.choice.{u}':'Classical.choice','Quot.sound.{u}':'Quot.sound'}
    out=[aliases.get(x,x) for x in values]
    need(len(set(out))==len(out) and set(out)<=r1.ALLOWED,'MCP_AXIOM_NOT_ALLOWED')
    return sorted(out)

def audit_mcp(response,expected):
    d=structured(response)
    ax=normalize(d.get('axioms'))
    need(d.get('warnings')==[] and ax==expected,'MCP_AXIOM_MISMATCH')
    return ax

def transport_regression(raw):
    # Test the actual previously rejected clean result, not an invented Lean execution.
    need(sha(raw)==R1_FILES['mcp-diagnostics-error.json'],'R1_RAW_DIAGNOSTIC_HASH')
    prior=json.loads(raw)
    clean_diag(prior)
    synthetic=[]
    def altered(field,val):
        x=copy.deepcopy(prior);d=x['result']['structuredContent']['result']
        d[field]=val;x['result']['content'][0]['text']=json.dumps(d)
        return x
    synthetic += [altered('partial',True),altered('timed_out',True),
                  altered('success',False),altered('failed_dependencies',['x']),
                  altered('items',[{'severity':'error'}]),
                  altered('items',[{'severity':'warning'}])]
    x=copy.deepcopy(prior);x['result']['isError']=True;synthetic.append(x)
    x=copy.deepcopy(prior);x['result']['structuredContent']['result']['success']=False;synthetic.append(x)
    x=copy.deepcopy(prior);del x['result']['structuredContent'];synthetic.append(x)
    x=copy.deepcopy(prior);del x['result']['structuredContent']['result']['success'];x['result']['content'][0]['text']=json.dumps(x['result']['structuredContent']['result']);synthetic.append(x)
    for x in synthetic:
        try:clean_diag(x)
        except RuntimeError:pass
        else:raise RuntimeError('NEGATIVE_DIAGNOSTIC_ADMITTED')
    def fixture(axioms,warnings):
        obj={'axioms':axioms,'warnings':warnings}
        return {'result':{'isError':False,'structuredContent':{'result':obj},
               'content':[{'type':'text','text':json.dumps(obj)}]}}
    need(audit_mcp(fixture(['Quot.sound.{u}'],[]),['Quot.sound'])==['Quot.sound'],'MCP_FIXTURE')
    for x in [fixture(['sorryAx'],[]),fixture(['Fake.axiom'],[]),fixture(['Quot.sound'],['warning']),
              fixture(['Quot.sound','Quot.sound.{u}'],[]),fixture([],[])]:
        try:audit_mcp(x,['Quot.sound'])
        except RuntimeError:pass
        else:raise RuntimeError('NEGATIVE_AXIOM_ADMITTED')
    print('R2_TRANSPORT_REGRESSION',json.dumps({'prior_actual_response_replay':1,'synthetic_positive':1,'synthetic_negative':15,'new_lean_execution':False}),flush=True)

def retain_r1(root,out,raw,names,version):
    # Read the immutable runner artifact via the existing canonical safe downloader.
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    a=cache.api('actions/artifacts/'+str(R1_ARTIFACT))
    w=a['workflow_run']
    need(a['id']==R1_ARTIFACT and a['name']=='qi-v600-r1-sandbox-46586240157-1'
         and a['expired'] is False and a['size_in_bytes']==R1_ARCHIVE_SIZE
         and a['digest']=='sha256:'+R1_ARCHIVE_SHA
         and w['id']==R1_RUN and w['repository_id']==w['head_repository_id']==cache.REPO_ID
         and w['head_sha']==R1_HEAD and w['head_branch']==R1_BRANCH,'R1_ARTIFACT_IDENTITY')
    run=cache.api('actions/runs/'+str(R1_RUN))
    need(run['id']==R1_RUN and run['head_sha']==R1_HEAD and run['head_branch']==R1_BRANCH
         and run['run_attempt']==1 and run['status']=='completed' and run['conclusion']=='failure'
         and run['path'].split('@',1)[0]=='.github/workflows/qi-v600-r1-isolated-sandbox.yml'
         and run['repository']['id']==run['head_repository']['id']==cache.REPO_ID,'R1_RUN_IDENTITY')
    jobs=cache.api('actions/runs/'+str(R1_RUN)+'/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'R1_JOB_INVENTORY')
    j=jobs['jobs'][0]
    need(j['id']==R1_JOB and j['head_sha']==R1_HEAD and j['status']=='completed'
         and j['conclusion']=='failure','R1_JOB_IDENTITY')
    ss={s['name']:s for s in j['steps']}
    for step in ('Bind validation script and candidate bytes','Require exact certified archive and fixed proof scope',
                 'Restore only required pinned mathlib dependencies',
                 'Preserve current-run evidence, including incomplete or failed runs'):
        need(ss[step]['status']=='completed' and ss[step]['conclusion']=='success','R1_STEP:'+step)
    need(ss['Actual direct Lean then actual Lean MCP (new declarations only)']['conclusion']=='failure','R1_FAILURE_SCOPE')
    archive=out/'r1-source-bound-evidence.zip'
    cache.download_zip({'artifact_id':R1_ARTIFACT,'artifact_digest':R1_ARCHIVE_SHA,'artifact_size':R1_ARCHIVE_SIZE},archive)
    retained=out/'r1-retained';retained.mkdir()
    with zipfile.ZipFile(archive) as z:
        info=z.infolist()
        need(len(info)==len(R1_FILES) and {i.filename for i in info}==set(R1_FILES),'R1_ARCHIVE_INVENTORY')
        for i in info:
            need(not i.is_dir() and 0<i.file_size<=5*1024*1024,'R1_MEMBER_SIZE')
            content=z.read(i)
            need(sha(content)==R1_FILES[i.filename],'R1_MEMBER_HASH:'+i.filename)
            (retained/i.filename).write_bytes(content)
    direct=json.loads((retained/'direct.json').read_bytes())
    rows=r1.parse_audit((retained/'direct.log').read_text(),names)
    need(direct['status']=='LOCAL_DIRECT_ONLY' and direct['base_expected']==BASE
         and direct['source_blob']==blob(raw)==r1.CANDIDATE_BLOB
         and direct['source_sha256']==sha(raw)==r1.CANDIDATE_SHA
         and direct['lean_version']==version and direct['independent_ci'] is False
         and direct['axioms']==rows and direct['olean_sha256']==R1_FILES['candidate.olean'],'R1_DIRECT_BINDING')
    need('Build completed successfully (9151 jobs).' in (retained/'dependencies.log').read_text(),'R1_DEPENDENCY_BUILD')
    transport_regression((retained/'mcp-diagnostics-error.json').read_bytes())
    save(out/'r1-reuse.json',{'status':'EXACT_PRIOR_DIRECT_REUSED','source_head':R1_HEAD,
         'run_id':R1_RUN,'job_id':R1_JOB,'artifact_id':R1_ARTIFACT,'archive_sha256':R1_ARCHIVE_SHA,
         'members_sha256':R1_FILES,'fresh_direct_compile':False,'independent_ci':False})
    print('R1_DIRECT_REUSED',len(rows),R1_FILES['candidate.olean'],flush=True)
    return direct,rows

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--candidate',required=True,type=Path)
    p.add_argument('--root',required=True,type=Path)
    p.add_argument('--out',required=True,type=Path)
    a=p.parse_args();root=a.root.resolve();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    raw=a.candidate.read_bytes();names,thms=r1.inventory(raw);r1.check_pins(root)
    need(subprocess.check_output(['git','rev-parse','HEAD'],cwd=root,text=True).strip()==BASE,'CANONICAL_HEAD')
    need(all(shutil.which(x) for x in ('lake','lean','uvx')),'RUNTIME_MISSING')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need('version 4.30.0-rc2' in version,'LEAN_BINARY_PIN')
    direct,rows=retain_r1(root,out,raw,names,version)
    target=root/r1.SOURCE;need(not target.exists(),'OVERWRITE_FORBIDDEN')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99.olean'
    if not parent.is_file():
        with (out/'dependencies.log').open('w') as f:
            proc=subprocess.run(['bash','scripts/build_lean4.sh','--no-update','--no-cache','--target',
                'KUOS.Architecture.QiWuxingGK5CHP77C60GaugeOriginalSourceBridgeV5_99'],cwd=root,stdout=f,stderr=subprocess.STDOUT)
        need(proc.returncode==0,'MCP_DEPENDENCY_BUILD')
    else:(out/'dependencies.log').write_text('REUSE_VERIFIED_CANONICAL_PARENT_OLEAN\n')
    need(parent.is_file(),'PARENT_OLEAN_MISSING')
    parent_hash=sha(parent.read_bytes())
    target.write_bytes(raw)
    r1.check_pins(root);need(target.read_bytes()==raw,'MCP_SOURCE_BINDING')
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import (
        MCPClient,PROTOCOL_VERSION,call_tool,tool_map,DISABLED_DURING_PROBE,server_version)
    cmd=['uvx','--from','lean-lsp-mcp==0.30.0','lean-lsp-mcp','--transport','stdio']
    mcp_version=server_version(cmd[:-2],root)
    env={'LEAN_PROJECT_PATH':str(root),'LEAN_LOG_LEVEL':'NONE',
         'LEAN_MCP_DISABLED_TOOLS':DISABLED_DURING_PROBE,'LEAN_MCP_SCRATCH_SLOTS':'1'}
    client=MCPClient(cmd,cwd=root,env=env,timeout_seconds=240)
    mp={}
    try:
        init=client.request('initialize',{'protocolVersion':PROTOCOL_VERSION,'capabilities':{},
             'clientInfo':{'name':'Qi-v600-R2','version':'2'}});save(out/'mcp-initialize.json',init)
        need(init['result']['serverInfo']['version']=='0.30.0','MCP_VERSION')
        client.notify('notifications/initialized')
        tools=tool_map(client.request('tools/list'));need({'lean_verify','lean_diagnostic_messages'}<=set(tools),'MCP_TOOLS')
        for severity in ('error','warning'):
            response=call_tool(client,'lean_diagnostic_messages',{'file_path':r1.SOURCE,'timeout_s':180,'severity':severity})
            save(out/f'mcp-diagnostics-{severity}.json',response)
            print('R2_ACTUAL_MCP_DIAGNOSTICS',severity,json.dumps(structured(response),sort_keys=True),flush=True)
            clean_diag(response)
        for i,name in enumerate(thms):
            need(target.read_bytes()==raw and sha(parent.read_bytes())==parent_hash,'MCP_INPUT_DRIFT')
            response=call_tool(client,'lean_verify',{'file_path':r1.SOURCE,'theorem_name':r1.NS+name,'scan_source':False})
            save(out/f'mcp-verify-{i:02d}.json',response)
            mp[name]=audit_mcp(response,rows[name])
            print('R2_ACTUAL_MCP_AXIOMS',name,json.dumps(mp[name]),flush=True)
    finally:client.close()
    r1.check_pins(root);need(target.read_bytes()==raw and sha(parent.read_bytes())==parent_hash,'FINAL_INPUT_DRIFT')
    need(set(mp)==set(thms) and len(mp)==14,'MCP_INCOMPLETE')
    receipt={'status':'DIRECT_REUSED_AND_REAL_MCP_LOCAL_ONLY','base_expected':BASE,
       'source_head':os.environ['GITHUB_SHA'],'source_blob':r1.CANDIDATE_BLOB,'source_sha256':r1.CANDIDATE_SHA,
       'r1_run':R1_RUN,'r1_artifact':R1_ARTIFACT,'r1_archive_sha256':R1_ARCHIVE_SHA,
       'direct_receipt_sha256':R1_FILES['direct.json'],'direct_olean_sha256':R1_FILES['candidate.olean'],
       'direct_audit_count':18,'fresh_direct_compile':False,'mcp_version':mcp_version,
       'mcp_theorem_count':14,'mcp_axioms':mp,'parent_olean_sha256':parent_hash,
       'independent_ci':False,'merge_authority':False}
    save(out/'sandbox.json',receipt)
    print('QI_V600_R2_SANDBOX_GREEN',json.dumps(receipt,sort_keys=True),flush=True)

if __name__=='__main__':main()
