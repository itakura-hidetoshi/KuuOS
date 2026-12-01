#!/usr/bin/env python3
"""Qi v6.03 R1B: fresh independent Lean; exact sandbox MCP replay.
The standalone parent and the Lake-managed parent have distinct digests.
Neither a sandbox receipt nor this script confers Governance/merge authority.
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

import qi_v603_r1b_lake_parent_sandbox as s

BASE="dae0e7107312dbc9f10a2cfcb7ed9b0526eeed8c"
TREE="f2ba309980effa4f8e9464ced7556998e3387668"
RUN=46658043655
JOB=142679726793
HEAD="15427fdf929e7a895eaee72516a656349488d3a7"
BRANCH="validation/qi-v603-r1b-20261201"
ART=15493717023
ARCHIVE_SHA="edf86711591b43fff256272bdf0db1b0baa7d4a8463867bb8692a69d91ac97b4"
SIZE=5565221
PARENT_SHA="4c9563efa7ab4ab0b5ead0ff9d13342b4f90b306e16ec05a539e7b3b8cfa9f49"
ANCESTOR_SHA="29f4faef7adf6b6296f6e4e1cb6dc60b45a7015503adac00786359682e6b2c41"
OLEAN_SHA="e100a0f096599784313c39620091ad2787bebe85cd54c2d5efbfc36c592a16f1"
DIRECT_SHA="424f0af6de31b913843311bdd79f7cf489d3c02201e6e267d72de74ce525b289"
PARENT_RECEIPT_SHA="7c79e856b809b95a87cbffeabd0efb74b6aa7416cee20fd1015ff7cf93556bb0"
PRIOR_DIRECT_SHA="14342035fa508a7bb3d65cd717267bd38585a4a725517a7cfd4899e3cd73cc84"
FAILURES={
    "retained-r1b-transport-failure.zip":"17c3788285dc23e9d2ce855193b8eeac7e00b6f038d519b73eb8f4fb4ca74fd5",
    "retained-r1b-input-drift-failure.zip":"3effa5eab612214dbc9efe0a0bc162f4700917876b342c3684d4153e48543fca",
}
need,sha,blob,save=s.need,s.sha,s.blob,s.save

def read_audits(log,names,prefix):
    need(not re.search(r'\b(?:error|warning):|\bsorryAx\b',log),'LEAN_DIAGNOSTIC')
    rows={}
    for full,_,raw in re.findall(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^\]]*)\])",log,re.S):
        if not full.startswith(s.NS):continue
        n=full.removeprefix(s.NS)
        if not n.lower().startswith(prefix.lower()):continue
        need(n in names and n not in rows,'AUDIT_DUPLICATE_OR_UNKNOWN:'+n)
        rows[n]=s.normalize([x.strip() for x in raw.split(',') if x.strip()])
    need(set(rows)==set(names),'AUDIT_MISSING:'+str(sorted(set(names)-set(rows))))
    return rows

def main():
    p=argparse.ArgumentParser()
    for k in ('root','candidate','out'):p.add_argument('--'+k,required=True,type=Path)
    a=p.parse_args()
    root,candidate,out=a.root.resolve(),a.candidate.resolve(),a.out.resolve()
    need(os.environ.get('GITHUB_ACTIONS')=='true' and int(os.environ['GITHUB_RUN_ID'])!=RUN,'SEPARATE_RUN_REQUIRED')
    need(not candidate.is_relative_to(root) and not out.is_relative_to(root),'PATH_SCOPE')
    out.mkdir(parents=True,exist_ok=False)
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as cache
    def git(*args,cwd=root):
        return subprocess.check_output(['git',*args],cwd=cwd)
    def canonical():
        need(git('rev-parse','HEAD').decode().strip()==BASE and git('rev-parse','HEAD^{tree}').decode().strip()==TREE,'BASE_TREE_DRIFT')
        need((root/'lean-toolchain').read_text().strip()==s.LEAN,'LEAN_PIN')
        need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_bytes())['packages'] if x['name']=='mathlib']==[s.MATHLIB],'MATHLIB_PIN')
        need(blob((root/s.PARENT).read_bytes())==s.PARENT_BLOB and sha((root/s.PARENT).read_bytes())==s.PARENT_SHA,'PARENT_SOURCE_DRIFT')
        subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    canonical()
    raw=candidate.read_bytes();names,thms=s.inventory(raw)
    vh=os.environ['GITHUB_SHA']
    need(git('rev-parse','HEAD',cwd=candidate.parent).decode().strip()==vh and git('show',vh+':'+s.SOURCE,cwd=candidate.parent)==raw,'CANDIDATE_COMMIT')
    art=cache.api('actions/artifacts/'+str(ART))
    run=cache.api('actions/runs/'+str(RUN))
    w=art['workflow_run']
    need(art['id']==ART and art['name']=='qi-v603-r1b-lake-parent-46658043655-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE_SHA,'ARTIFACT_ID')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==cache.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v603-r1b-lake-parent.yml','RUN_SCOPE')
    need(run['repository']['id']==run['head_repository']['id']==cache.REPO_ID,'RUN_REPO')
    jobs=cache.api('actions/runs/'+str(RUN)+'/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    j=jobs['jobs'][0]
    need(j['id']==JOB and j['head_sha']==HEAD and j['status']=='completed' and j['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in j['steps']}
    for n in ('Bind candidate and frozen canonical input','Verify exact prerequisite v6.01 olean (targeted fill if absent)','Verify standalone certified v6.02 artifact and retain both failed runs','Establish stable Lake-managed parent with exact 33-audit replay','Direct pinned Lean and actual MCP on new v6.03 source','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP:'+n)
    archive=out/'sandbox-retained.zip'
    cache.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE_SHA,'artifact_size':SIZE},archive)
    with zipfile.ZipFile(archive) as z:
        members=z.namelist()
        need(len(members)==len(set(members)),'DUPLICATE_ARCHIVE_MEMBER')
        def get(n):
            info=z.getinfo(n)
            need(not info.is_dir() and 0<info.file_size<=20*1024*1024,'MEMBER_SIZE:'+n)
            return z.read(n)
        def obj(n):return json.loads(get(n))
        d=obj('validation/direct.json');receipt=obj('validation/sandbox.json')
        parent_old=obj('lake-parent.json');standalone=obj('v602-standalone-receipt.json')
        need(sha(get('validation/direct.json'))==DIRECT_SHA and sha(get('lake-parent.json'))==PARENT_RECEIPT_SHA and sha(get('prior-direct.json'))==PRIOR_DIRECT_SHA,'RECEIPT_DIGESTS')
        need(d['status']=='QI_V603_R1B_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT_SHA and d['parent_receipt_sha256']==PARENT_RECEIPT_SHA and d['prior_direct_receipt_sha256']==PRIOR_DIRECT_SHA and d['independent_ci'] is False and d['merge_authority'] is False,'DIRECT_BINDING')
        old_olean=get('validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN_SHA,'OLD_OLEAN')
        audited=s.audits(get('validation/direct.log').decode(),names)
        need(d['axioms']==audited,'DIRECT_AUDITS')
        need(receipt['status']=='QI_V603_R1B_LAKE_PARENT_SANDBOX_GREEN' and receipt['canonical_head']==BASE and receipt['canonical_tree']==TREE and receipt['validation_head']==HEAD and receipt['source_blob']==s.BLOB and receipt['source_sha256']==s.SOURCE_SHA and receipt['parent_olean_sha256']==PARENT_SHA and receipt['standalone_parent_olean_sha256']==s.PARENT_OLEAN_SHA and receipt['olean_sha256']==OLEAN_SHA and receipt['direct_receipt_sha256']==DIRECT_SHA and receipt['parent_receipt_sha256']==PARENT_RECEIPT_SHA and receipt['prior_direct_receipt_sha256']==PRIOR_DIRECT_SHA and receipt['error_warning_sorryAx']==[0,0,0] and receipt['direct_audit_count']==len(names)==31 and receipt['mcp_theorem_count']==len(thms)==16 and receipt['direct_seconds']==d['direct_seconds'] and receipt['independent_ci'] is False and receipt['merge_authority'] is False,'SANDBOX_BINDING')
        for n,h in FAILURES.items():need(sha(get(n))==h,'FAILURE_EVIDENCE:'+n)
        need(sha(get('v602-independent.zip'))=='5eea97f880af57c103cbccd45b93f846a5265a7a48ba15649a945421f2633e0b','PARENT_INDEPENDENT_ARCHIVE')
        need(standalone['status']=='QI_V602_R2_INDEPENDENT_LEAN_GREEN' and standalone['source_blob']==s.PARENT_BLOB and standalone['source_sha256']==s.PARENT_SHA and standalone['olean_sha256']==s.PARENT_OLEAN_SHA and standalone['direct_audit_count']==33 and standalone['replayed_actual_mcp_audit_count']==20 and standalone['error_warning_sorryAx']==[0,0,0] and standalone['fresh_independent_direct'] is True and standalone['olean_bytes_equal'] is True,'STANDALONE_PARENT')
        need(parent_old['status']=='QI_V602_LAKE_PARENT_AUDITED' and parent_old['canonical_head']==BASE and parent_old['canonical_tree']==TREE and parent_old['validation_head']==HEAD and parent_old['source_blob']==s.PARENT_BLOB and parent_old['source_sha256']==s.PARENT_SHA and parent_old['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and parent_old['lake_olean_sha256']==PARENT_SHA and parent_old['byte_equal_to_standalone'] is False and parent_old['audit_count']==33 and parent_old['error_warning_sorryAx']==[0,0,0],'LAKE_PARENT_BINDING')
        parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV602\w+)\s*$',(root/s.PARENT).read_text())
        need(len(parent_names)==len(set(parent_names))==33,'PARENT_NAMES')
        plog=get('lake-parent-audit.log')
        need(sha(plog)==parent_old['audit_log_sha256'] and read_audits(plog.decode(),parent_names,'selectedV602')==parent_old['axioms']==standalone['axioms'],'PARENT_AUDIT_REPLAY')
        need(obj('validation/mcp-initialize.json')['result']['serverInfo']['version']==s.MCP_VERSION,'MCP_VERSION')
        for severity in ('error','warning'):s.diagnostics(obj('validation/mcp-diagnostics-'+severity+'.json'))
        mp={}
        expected_mcp={f'validation/mcp-verify-{i:02d}.json' for i in range(len(thms))}
        need({x for x in members if x.startswith('validation/mcp-verify-')}==expected_mcp,'MCP_FILE_INVENTORY')
        for i,n in enumerate(thms):
            reply=s.structured(obj(f'validation/mcp-verify-{i:02d}.json'))
            mp[n]=s.normalize(reply.get('axioms'))
            need(reply.get('warnings')==[] and mp[n]==audited[n],'MCP_AUDIT:'+n)
        need(mp==receipt['mcp_axioms'],'MCP_RECEIPT_BINDING')
        stages=['before-direct','after-direct','before-mcp','mcp-initialized','mcp-diagnostics-error','mcp-diagnostics-warning']
        for i in range(len(thms)):stages.extend([f'mcp-before-{i:02d}',f'mcp-after-{i:02d}'])
        stages.append('final')
        need(len(stages)==39 and {x for x in members if x.startswith('validation/inputs-')}=={'validation/inputs-'+t+'.json' for t in stages},'INPUT_SNAPSHOT_INVENTORY')
        for t in stages:
            need(obj('validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT_SHA,'prerequisite_olean_sha256':ANCESTOR_SHA},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V603_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE_SHA,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'failure_archives':FAILURES,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V603_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==parent_old['lean_version']==standalone['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeOuterReverseResidualV6_1.olean'
    with (out/'lake-parent-build.log').open('x') as f:
        pbuild=subprocess.run(['lake','build','KUOS.Architecture.QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2'],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-10000:],flush=True)
    need(pbuild.returncode==0,'PARENT_BUILD')
    def dependencies():
        canonical()
        need(parent.is_file() and sha(parent.read_bytes())==PARENT_SHA,'LAKE_PARENT_OLEAN_MISMATCH')
        need(ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR_SHA,'ANCESTOR_OLEAN_MISMATCH')
    dependencies()
    parent_audit=out/'AuditLakeParentV602.lean'
    parent_audit.write_text('import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2\n'+'\n'.join('#print axioms '+s.NS+n for n in parent_names)+'\n')
    with (out/'lake-parent-audit.log').open('x') as f:
        pa=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(parent_audit)],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    log=(out/'lake-parent-audit.log').read_text();print(log,flush=True)
    need(pa.returncode==0 and read_audits(log,parent_names,'selectedV602')==parent_old['axioms'],'FRESH_PARENT_AUDIT')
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
    log=(out/'independent-direct.log').read_text();print(log,flush=True)
    need(proc.returncode==0 and fresh.is_file(),'INDEPENDENT_LEAN_FAILED')
    rows=s.audits(log,names)
    need(rows==audited and all(rows[n]==mp[n] for n in thms),'INDEPENDENT_AXIOMS')
    need(sha(fresh.read_bytes())==OLEAN_SHA and fresh.read_bytes()==old_olean,'INDEPENDENT_OLEAN_MISMATCH')
    dependencies()
    need(target.read_bytes()==raw==candidate.read_bytes(),'FINAL_SOURCE_DRIFT')
    result={'status':'QI_V603_R1B_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE_SHA,'fresh_independent_direct':True,'direct_seconds':elapsed,'lean_version':version,'axioms':rows,'direct_audit_count':31,'replayed_actual_mcp_audit_count':16,'fresh_mcp_calls':0,'stable_input_snapshots_replayed':39,'parent_audit_count':33,'lake_parent_olean_sha256':PARENT_SHA,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'prerequisite_olean_sha256':ANCESTOR_SHA,'olean_sha256':OLEAN_SHA,'olean_bytes_equal':True,'retained_failure_archives':FAILURES,'error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V603_R1B_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
