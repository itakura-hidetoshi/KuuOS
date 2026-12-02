#!/usr/bin/env python3
"""Authenticate v6.06 independent evidence and audit the exact Lake-managed parent."""
import argparse, hashlib, io, json, os, re, subprocess, sys, zipfile
from pathlib import Path
BASE='5c1fbac191546e588434b236703130ef7d5e5fd7'
TREE='cf5b21995c3324416009d7fa45922b5a91ed1198'
PARENT='formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6.lean'
MODULE='KUOS.Architecture.QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6'
PBLOB='51433522c84df16cdee52d5d518c8555b0cc5370'
PSHA='c3196566d45924f2555a49cfdb41100a9eba3b1992ad8349a3fea424400b3133'
STANDALONE='14c2dff8bf885ce02fd4b7c83713aacff383b32f85cdc586a042c365cab60b82'
ANCESTOR='5e1bcd2c7a55ee95dcdb54878c15c84085f80965768ab5678792d5c192a79cc5'
RUN=46800578881
JOB=143185676257
ART=15566381552
SIZE=101295825
RUNHEAD='72470c61058975a3a2d7d62322f5504e612aeff1'
ARCHIVE='33c694507b0d56781aa90f149f78a063d32acb296283c5778136a46aadbf4d9c'
NESTED='ac1caafe8049b787f1dea17cd63c3eaa4d80321de61eb0715b8a4a10f91c49c6'
R1='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
NS='KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell.'
ALLOWED={'Classical.choice','Quot.sound','propext'}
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
    art=c.api(f'actions/artifacts/{ART}'); run=c.api(f'actions/runs/{RUN}')
    need(art['id']==ART and art['name']=='qi-v606-r1-independent-46800578881-1' and art['expired'] is False and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(art['workflow_run']['id']==RUN and art['workflow_run']['head_sha']==RUNHEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'ARTIFACT_RUN_BINDING')
    need(run['id']==RUN and run['head_sha']==RUNHEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_BINDING')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['status']=='completed' and job['conclusion']=='success','JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 16 actual MCP receipts and 39 stable input snapshots','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP_BINDING:'+n)
    archive=out/'v606-independent-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_NAME')
        receipt_raw=z.read('validation/independent.json'); receipt=json.loads(receipt_raw)
        need(sha(z.read('validation/candidate.olean'))==STANDALONE,'STANDALONE_OLEAN')
        nested=z.read('validation/sandbox-retained.zip')
    need(receipt['status']=='QI_V606_R1_INDEPENDENT_LEAN_GREEN' and receipt['canonical_head']=='284ccefa48a0edf0a7ed6efe8642ceb99e20da0a' and receipt['validation_head']==RUNHEAD,'RECEIPT_BINDING')
    need(receipt['source_blob']==PBLOB and receipt['source_sha256']==PSHA and receipt['olean_sha256']==STANDALONE and receipt['olean_bytes_equal'] is True and receipt['fresh_independent_direct'] is True,'SOURCE_RECEIPT')
    need(receipt['direct_audit_count']==22 and receipt['replayed_actual_mcp_audit_count']==16 and receipt['stable_input_snapshots_replayed']==39 and receipt['parent_audit_count']==24 and receipt['error_warning_sorryAx']==[0,0,0],'AUDIT_RECEIPT')
    need(receipt['lake_parent_olean_sha256']==ANCESTOR and receipt['v605_r1_failure_archive_sha256']==R1 and receipt['sandbox_archive_sha256']==NESTED and sha(nested)==NESTED,'LINEAGE_RECEIPT')
    with zipfile.ZipFile(io.BytesIO(nested)) as z:
        need(len(z.namelist())==len(set(z.namelist())),'NESTED_DUPLICATE')
        previous=z.read('v605-independent-retained.zip')
        need(sha(previous)=='133afc4b744b117496841195627f9f7a22e1932145e896fc924c53b68e7901ee','V605_ARCHIVE')
    with zipfile.ZipFile(io.BytesIO(previous)) as z:
        old=z.read('validation/sandbox-retained.zip')
        need(sha(old)=='af28353383f2480fdafb7dac9f8a11f6788fc7a6d8f3bf2ad2ac4662316e3ac9','V605_SANDBOX')
    with zipfile.ZipFile(io.BytesIO(old)) as z:
        need(sha(z.read('v605-r1-failure-retained.zip'))==R1,'R1_FAILURE_ARCHIVE')
        need(sha(z.read('v604-independent-retained.zip'))=='cac551c38b594aad41da2d72f34eeb785b1146e6ad680f1d2d70cfb73a595da0','V604_ARCHIVE')
    del nested, previous, old
    with (out/'v606-standalone-receipt.json').open('xb') as f: f.write(receipt_raw)
    print('QI_V607_V606_INDEPENDENT_RETAINED',ARCHIVE,flush=True)
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',MODULE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-14000:],flush=True)
    need(proc.returncode==0,'LAKE_PARENT_BUILD')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeObservationFiberDecompositionV6_6.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeResidualFiberCardinalityV6_5.olean'
    need(parent.is_file() and ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'ANCESTOR_OLEAN')
    ph=sha(parent.read_bytes())
    names=re.findall(r'(?m)^#print axioms ([sS]electedV606\w+)\s*$',src.read_text())
    need(len(names)==len(set(names))==22 and set(names)==set(receipt['axioms']),'PARENT_INVENTORY')
    audit=out/'AuditLakeParentV606.lean'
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
    need(rows==receipt['axioms'] and len(rows)==22,'PARENT_AUDIT_REPLAY')
    need(sha(parent.read_bytes())==ph and sha(ancestor.read_bytes())==ANCESTOR and sha(src.read_bytes())==PSHA,'PARENT_INPUT_DRIFT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==receipt['lean_version'],'LEAN_VERSION')
    subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    result={'status':'QI_V606_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':TREE,'validation_head':a.validation_head,
            'source_blob':PBLOB,'source_sha256':PSHA,'standalone_olean_sha256':STANDALONE,'lake_olean_sha256':ph,
            'prerequisite_olean_sha256':ANCESTOR,'byte_equal_to_standalone':ph==STANDALONE,'audit_count':len(rows),'axioms':rows,
            'audit_log_sha256':sha(proc.stdout.encode()),'prior_independent_archive_sha256':ARCHIVE,'v605_r1_failure_archive_sha256':R1,
            'lean_version':version,'error_warning_sorryAx':[0,0,0],'proof_authority':False,'merge_authority':False}
    save(out/'lake-parent.json',result)
    print('QI_V606_LAKE_PARENT_AUDITED',json.dumps(result,sort_keys=True),flush=True)
if __name__=='__main__': main()
