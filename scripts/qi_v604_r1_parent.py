#!/usr/bin/env python3
"""Authenticate v6.03 standalone evidence, then establish an audited stable Lake parent."""
import argparse, hashlib, json, os, re, subprocess, sys, zipfile
from pathlib import Path

BASE='5bf2bf96a21192c518c6d023bce890312e84f04d'
TREE='8b6f45e03d868fd28fefca660b84530f4c669a2e'
PARENT='formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3.lean'
MODULE='KUOS.Architecture.QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3'
PBLOB='f930f0de8383d2bc44adaa85a6296e525cfc74ef'
PSHA='de8d4785444cf2758cd4bc0e91cd9ba533e558f9c17e2382a130324ad425c0ce'
STANDALONE='e100a0f096599784313c39620091ad2787bebe85cd54c2d5efbfc36c592a16f1'
ANCESTOR='4c9563efa7ab4ab0b5ead0ff9d13342b4f90b306e16ec05a539e7b3b8cfa9f49'
RUN=46659618814
JOB=142685308821
ART=15493573895
SIZE=5952644
RUNHEAD='2b721bfd144f27d2baaac512a3ebb4bd6973f476'
ARCHIVE='8d2f80df745ea8ce267c1eaae44bb18799c3724313a669ae6163aa2ae0cdc5c6'
NESTED='edf86711591b43fff256272bdf0db1b0baa7d4a8463867bb8692a69d91ac97b4'
FAILURES={'retained-r1b-transport-failure.zip':'17c3788285dc23e9d2ce855193b8eeac7e00b6f038d519b73eb8f4fb4ca74fd5',
          'retained-r1b-input-drift-failure.zip':'3effa5eab612214dbc9efe0a0bc162f4700917876b342c3684d4153e48543fca'}
NS='KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell.'
ALLOWED={'Classical.choice','Quot.sound','propext'}

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)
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
    def git(*args):
        return subprocess.check_output(['git',*args],cwd=root,text=True).strip()
    need(git('rev-parse','HEAD')==BASE and git('rev-parse','HEAD^{tree}')==TREE,'BASE_BINDING')
    src=root/PARENT
    need(git('hash-object',PARENT)==PBLOB and sha(src.read_bytes())==PSHA,'PARENT_SOURCE')
    need((root/'lean-toolchain').read_text().strip()=='leanprover/lean4:v4.30.0-rc2','LEAN_PIN')
    need([x['rev'] for x in json.loads((root/'lake-manifest.json').read_text())['packages'] if x['name']=='mathlib']==['5450b53e5ddc75d46418fabb605edbf36bd0beb6'],'MATHLIB_PIN')
    sys.path.insert(0,str(root))
    from scripts import ci_verified_lean_project_cache_v1 as c
    art=c.api(f'actions/artifacts/{ART}')
    run=c.api(f'actions/runs/{RUN}')
    need(art['id']==ART and art['name']=='qi-v603-r1b-independent-46659618814-1' and art['expired'] is False and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(art['workflow_run']['id']==RUN and art['workflow_run']['head_sha']==RUNHEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'ARTIFACT_RUN_BINDING')
    need(run['id']==RUN and run['head_sha']==RUNHEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_BINDING')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['status']=='completed' and job['conclusion']=='success','JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 16 actual MCP receipts and 39 stable input snapshots','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP_BINDING:'+n)
    archive=out/'v603-independent-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_NAME')
        receipt_raw=z.read('validation/independent.json')
        receipt=json.loads(receipt_raw)
        need(sha(z.read('validation/candidate.olean'))==STANDALONE,'STANDALONE_OLEAN')
        nested=z.read('validation/sandbox-retained.zip')
    need(receipt['status']=='QI_V603_R1B_INDEPENDENT_LEAN_GREEN' and receipt['canonical_head']=='dae0e7107312dbc9f10a2cfcb7ed9b0526eeed8c' and receipt['validation_head']==RUNHEAD,'RECEIPT_BINDING')
    need(receipt['source_blob']==PBLOB and receipt['source_sha256']==PSHA and receipt['olean_sha256']==STANDALONE and receipt['olean_bytes_equal'] is True and receipt['fresh_independent_direct'] is True,'SOURCE_RECEIPT')
    need(receipt['direct_audit_count']==31 and receipt['replayed_actual_mcp_audit_count']==16 and receipt['stable_input_snapshots_replayed']==39 and receipt['parent_audit_count']==33 and receipt['error_warning_sorryAx']==[0,0,0],'AUDIT_RECEIPT')
    need(receipt['lake_parent_olean_sha256']==ANCESTOR and receipt['retained_failure_archives']==FAILURES and receipt['sandbox_archive_sha256']==NESTED and sha(nested)==NESTED,'LINEAGE_RECEIPT')
    import io
    with zipfile.ZipFile(io.BytesIO(nested)) as z:
        need(len(z.namelist())==len(set(z.namelist())),'NESTED_DUPLICATE')
        for name,digest in FAILURES.items():
            need(sha(z.read(name))==digest,'FAILURE_DIGEST:'+name)
    with (out/'v603-standalone-receipt.json').open('xb') as f: f.write(receipt_raw)
    print('QI_V604_V603_INDEPENDENT_RETAINED',ARCHIVE,flush=True)
    # Lake alone owns the installed module; never overwrite it with standalone bytes.
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',MODULE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-14000:],flush=True)
    need(proc.returncode==0,'LAKE_PARENT_BUILD')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeAllSiteReverseRunV6_2.olean'
    need(parent.is_file() and ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'ANCESTOR_OLEAN')
    ph=sha(parent.read_bytes())
    names=re.findall(r'(?m)^#print axioms ([sS]electedV603\w+)\s*$',src.read_text())
    need(len(names)==len(set(names))==31 and set(names)==set(receipt['axioms']),'PARENT_INVENTORY')
    audit=out/'AuditLakeParentV603.lean'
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
    need(rows==receipt['axioms'] and len(rows)==31,'PARENT_AUDIT_REPLAY')
    need(sha(parent.read_bytes())==ph and sha(ancestor.read_bytes())==ANCESTOR and sha(src.read_bytes())==PSHA,'PARENT_INPUT_DRIFT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==receipt['lean_version'],'LEAN_VERSION')
    subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    result={'status':'QI_V603_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':TREE,'validation_head':a.validation_head,
            'source_blob':PBLOB,'source_sha256':PSHA,'standalone_olean_sha256':STANDALONE,'lake_olean_sha256':ph,
            'prerequisite_olean_sha256':ANCESTOR,'byte_equal_to_standalone':ph==STANDALONE,'audit_count':len(rows),'axioms':rows,
            'audit_log_sha256':sha(proc.stdout.encode()),'prior_independent_archive_sha256':ARCHIVE,
            'retained_failure_archives':FAILURES,'lean_version':version,'error_warning_sorryAx':[0,0,0],
            'proof_authority':False,'merge_authority':False}
    save(out/'lake-parent.json',result)
    print('QI_V603_LAKE_PARENT_AUDITED',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__': main()
