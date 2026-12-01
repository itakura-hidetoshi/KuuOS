#!/usr/bin/env python3
"""Qi v6.04 R3: fresh independent Lean; exact sandbox MCP replay.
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

import qi_v604_r3_sandbox as s

BASE="5bf2bf96a21192c518c6d023bce890312e84f04d"
TREE="8b6f45e03d868fd28fefca660b84530f4c669a2e"
RUN=46744835909
JOB=142991567723
HEAD="40b0651f7257757e2e543d7c8e85774077d11f4c"
BRANCH="validation/qi-v604-r3-20261202"
ART=15540202367
ARCHIVE_SHA="4f452f53729acd2dd3a499836348afe9da72a21d9020f72e398d80b1c19c2c89"
SIZE=24655375
PARENT_SHA="0d06b9cc32215fa2b3b513f7cbaa0951107e1593c628492b03182928dc2a7236"
ANCESTOR_SHA="4c9563efa7ab4ab0b5ead0ff9d13342b4f90b306e16ec05a539e7b3b8cfa9f49"
OLEAN_SHA="030262684cfc33e839df44068b5d12e928ac3e3dba886e79763179df13ed0bc0"
DIRECT_SHA="4d92cffbcddfd4e989fcb63f678315da7dd3a252101d96ee6a4627e5a2a6e6e0"
PARENT_RECEIPT_SHA="a2e53321fccb29c108d309d1ae3ef804d31c1d598479569ae6ddf5898bcca439"
FAILURES={
    "retained-r1-inventory-failure.zip":"ed5f117bffe236d5cb16560301cee5f79cf373ac173cd0ac601b15f51d483aa6",
    "retained-r2-direct-lean-failure.zip":"b00b49c38b73b916720219c143a1a4c0fb88ad8a6daf72d6835302adeec327f3",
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
    need(art['id']==ART and art['name']=='qi-v604-r3-sandbox-46744835909-1' and not art['expired'] and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE_SHA,'ARTIFACT_ID')
    need(w['id']==RUN and w['head_sha']==HEAD and w['head_branch']==BRANCH and w['repository_id']==w['head_repository_id']==cache.REPO_ID,'ARTIFACT_SCOPE')
    need(run['id']==RUN and run['head_sha']==HEAD and run['head_branch']==BRANCH and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['path'].split('@',1)[0]=='.github/workflows/qi-v604-r3-sandbox.yml','RUN_SCOPE')
    need(run['repository']['id']==run['head_repository']['id']==cache.REPO_ID,'RUN_REPO')
    jobs=cache.api('actions/runs/'+str(RUN)+'/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_INVENTORY')
    j=jobs['jobs'][0]
    need(j['id']==JOB and j['head_sha']==HEAD and j['status']=='completed' and j['conclusion']=='success','JOB_SCOPE')
    steps={x['name']:x for x in j['steps']}
    for n in ('Bind candidate and frozen canonical input','Prefer verified cache for current canonical scope','Authenticate and retain R1 inventory failure','Authenticate and retain R2 Lean declaration diagnostics','Authenticate prior independent evidence and audit stable Lake-managed parent','Direct pinned Lean and actual MCP on new v6.04 source','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP:'+n)
    archive=out/'sandbox-retained.zip'
    cache.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE_SHA,'artifact_size':SIZE},archive)
    with zipfile.ZipFile(archive) as z:
        members=z.namelist()
        need(len(members)==len(set(members)),'DUPLICATE_ARCHIVE_MEMBER')
        def get(n):
            info=z.getinfo(n)
            need(not info.is_dir() and 0<info.file_size<=32*1024*1024,'MEMBER_SIZE:'+n)
            return z.read(n)
        def obj(n):return json.loads(get(n))
        d=obj('validation/direct.json');receipt=obj('validation/sandbox.json')
        parent_old=obj('lake-parent.json');standalone=obj('v603-standalone-receipt.json')
        need(sha(get('validation/direct.json'))==DIRECT_SHA and sha(get('lake-parent.json'))==PARENT_RECEIPT_SHA,'RECEIPT_DIGESTS')
        need(d['status']=='QI_V604_R3_DIRECT_LOCAL_ONLY' and d['base']==BASE and d['base_tree']==TREE and d['validation_head']==HEAD and d['source_blob']==s.BLOB and d['source_sha256']==s.SOURCE_SHA and d['parent_blob']==s.PARENT_BLOB and d['parent_olean_sha256']==PARENT_SHA and d['parent_receipt_sha256']==PARENT_RECEIPT_SHA and d['independent_ci'] is False and d['merge_authority'] is False,'DIRECT_BINDING')
        old_olean=get('validation/candidate.olean')
        need(d['olean_sha256']==sha(old_olean)==OLEAN_SHA,'OLD_OLEAN')
        audited=s.audits(get('validation/direct.log').decode(),names)
        need(d['axioms']==audited,'DIRECT_AUDITS')
        need(receipt['status']=='QI_V604_R3_SANDBOX_GREEN' and receipt['canonical_head']==BASE and receipt['canonical_tree']==TREE and receipt['validation_head']==HEAD and receipt['source_blob']==s.BLOB and receipt['source_sha256']==s.SOURCE_SHA and receipt['parent_olean_sha256']==PARENT_SHA and receipt['standalone_parent_olean_sha256']==s.PARENT_OLEAN_SHA and receipt['olean_sha256']==OLEAN_SHA and receipt['direct_receipt_sha256']==DIRECT_SHA and receipt['parent_receipt_sha256']==PARENT_RECEIPT_SHA and receipt['error_warning_sorryAx']==[0,0,0] and receipt['direct_audit_count']==len(names)==29 and receipt['mcp_theorem_count']==len(thms)==20 and receipt['direct_seconds']==d['direct_seconds'] and receipt['independent_ci'] is False and receipt['merge_authority'] is False,'SANDBOX_BINDING')
        for n,h in FAILURES.items():need(sha(get(n))==h,'FAILURE_EVIDENCE:'+n)
        need(obj('r1-failure-receipt.json')['status']=='QI_V604_R1_FAILURE_RETAINED','R1_RECEIPT')
        need(obj('r2-failure-receipt.json')['status']=='QI_V604_R2_FAILURE_RETAINED','R2_RECEIPT')
        import io
        with zipfile.ZipFile(io.BytesIO(get('retained-r2-direct-lean-failure.zip'))) as failed:
            need(sha(failed.read('retained-r1-inventory-failure.zip'))==FAILURES['retained-r1-inventory-failure.zip'],'R1_NESTED')
            failure_log=failed.read('validation/direct.log').decode()
            errors=re.findall(r'(?m)^formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeBudgetDescentV6_4\.lean:(\d+):(\d+): (error|warning): ([^\n]*)',failure_log)
            need([(x[0],x[1],x[2]) for x in errors]==[('28','0','error'),('118','0','error')],'R2_DIAGNOSTICS')
            need('selectedV604SiteFintype' in errors[0][3] and 'implicit_reducible' in errors[0][3] and 'selectedV604Fill_observed' in errors[1][3] and 'unused' in errors[1][3],'R2_DIAGNOSTIC_BINDING')
            need(obj('r2-failure-receipt.json')['diagnostics']==[list(x) for x in errors],'R2_DIAGNOSTIC_RECEIPT')
        need(sha(get('v603-independent-retained.zip'))=='8d2f80df745ea8ce267c1eaae44bb18799c3724313a669ae6163aa2ae0cdc5c6','PARENT_INDEPENDENT_ARCHIVE')
        need(standalone['status']=='QI_V603_R1B_INDEPENDENT_LEAN_GREEN' and standalone['source_blob']==s.PARENT_BLOB and standalone['source_sha256']==s.PARENT_SHA and standalone['olean_sha256']==s.PARENT_OLEAN_SHA and standalone['direct_audit_count']==31 and standalone['replayed_actual_mcp_audit_count']==16 and standalone['error_warning_sorryAx']==[0,0,0] and standalone['fresh_independent_direct'] is True and standalone['olean_bytes_equal'] is True,'STANDALONE_PARENT')
        need(parent_old['prerequisite_olean_sha256']==ANCESTOR_SHA and parent_old['prior_independent_archive_sha256']=='8d2f80df745ea8ce267c1eaae44bb18799c3724313a669ae6163aa2ae0cdc5c6','PARENT_LINEAGE')
        need(parent_old['status']=='QI_V603_LAKE_PARENT_AUDITED' and parent_old['canonical_head']==BASE and parent_old['canonical_tree']==TREE and parent_old['validation_head']==HEAD and parent_old['source_blob']==s.PARENT_BLOB and parent_old['source_sha256']==s.PARENT_SHA and parent_old['standalone_olean_sha256']==s.PARENT_OLEAN_SHA and parent_old['lake_olean_sha256']==PARENT_SHA and parent_old['byte_equal_to_standalone'] is False and parent_old['audit_count']==31 and parent_old['error_warning_sorryAx']==[0,0,0],'LAKE_PARENT_BINDING')
        parent_names=re.findall(r'(?m)^#print axioms ([sS]electedV603\w+)\s*$',(root/s.PARENT).read_text())
        need(len(parent_names)==len(set(parent_names))==31,'PARENT_NAMES')
        plog=get('lake-parent-audit.log')
        need(sha(plog)==parent_old['audit_log_sha256'] and read_audits(plog.decode(),parent_names,'selectedV603')==parent_old['axioms']==standalone['axioms'],'PARENT_AUDIT_REPLAY')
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
        need(len(stages)==47 and {x for x in members if x.startswith('validation/inputs-')}=={'validation/inputs-'+t+'.json' for t in stages},'INPUT_SNAPSHOT_INVENTORY')
        for t in stages:
            need(obj('validation/inputs-'+t+'.json')=={'stage':t,'source_sha256':s.SOURCE_SHA,'candidate_sha256':s.SOURCE_SHA,'parent_olean_sha256':PARENT_SHA,'prerequisite_olean_sha256':ANCESTOR_SHA},'SNAPSHOT_DRIFT:'+t)
    save(out/'sandbox-replay.json',{'status':'QI_V604_EXACT_SANDBOX_REPLAY','sandbox_run':RUN,'sandbox_job':JOB,'artifact':ART,'archive_sha256':ARCHIVE_SHA,'direct_audits':len(audited),'actual_mcp_receipts':len(mp),'stable_input_snapshots':len(stages),'failure_archives':FAILURES,'fresh_mcp_calls':0,'merge_authority':False})
    print('QI_V604_EXACT_SANDBOX_REPLAY',len(audited),len(mp),len(stages),flush=True)
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==d['lean_version']==parent_old['lean_version']==standalone['lean_version'] and 'version 4.30.0-rc2' in version,'LEAN_VERSION')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2.olean'
    with (out/'lake-parent-build.log').open('x') as f:
        pbuild=subprocess.run(['lake','build','KUOS.Architecture.QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3'],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-10000:],flush=True)
    need(pbuild.returncode==0,'PARENT_BUILD')
    def dependencies():
        canonical()
        need(parent.is_file() and sha(parent.read_bytes())==PARENT_SHA,'LAKE_PARENT_OLEAN_MISMATCH')
        need(ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR_SHA,'ANCESTOR_OLEAN_MISMATCH')
    dependencies()
    parent_audit=out/'AuditLakeParentV603.lean'
    parent_audit.write_text('import KUOS.Architecture.QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3\n'+'\n'.join('#print axioms '+s.NS+n for n in parent_names)+'\n')
    with (out/'lake-parent-audit.log').open('x') as f:
        pa=subprocess.run(['lake','env','lean','-DwarningAsError=true','-Dweak.sorryAsError=true',str(parent_audit)],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    log=(out/'lake-parent-audit.log').read_text();print(log,flush=True)
    need(pa.returncode==0 and read_audits(log,parent_names,'selectedV603')==parent_old['axioms'],'FRESH_PARENT_AUDIT')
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
    result={'status':'QI_V604_R3_INDEPENDENT_LEAN_GREEN','canonical_head':BASE,'canonical_tree':TREE,'validation_head':vh,'source_blob':s.BLOB,'source_sha256':s.SOURCE_SHA,'sandbox_run':RUN,'sandbox_job':JOB,'sandbox_artifact':ART,'sandbox_archive_sha256':ARCHIVE_SHA,'fresh_independent_direct':True,'direct_seconds':elapsed,'lean_version':version,'axioms':rows,'direct_audit_count':29,'replayed_actual_mcp_audit_count':20,'fresh_mcp_calls':0,'stable_input_snapshots_replayed':47,'parent_audit_count':31,'lake_parent_olean_sha256':PARENT_SHA,'standalone_parent_olean_sha256':s.PARENT_OLEAN_SHA,'prerequisite_olean_sha256':ANCESTOR_SHA,'olean_sha256':OLEAN_SHA,'olean_bytes_equal':True,'retained_failure_archives':FAILURES,'error_warning_sorryAx':[0,0,0],'governance_completed':False,'merge_authority':False}
    save(out/'independent.json',result)
    print('QI_V604_R3_INDEPENDENT_LEAN_GREEN',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__':main()
