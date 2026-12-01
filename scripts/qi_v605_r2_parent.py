#!/usr/bin/env python3
"""Authenticate v6.04 standalone evidence, then establish an audited stable Lake parent."""
import argparse, hashlib, json, os, re, subprocess, sys, zipfile
from pathlib import Path

BASE='a9dcb5c23677a41eb3f94fbf5ab317042f136d03'
TREE='462c4de0e5c7ffadbd0ff930aad743d6654ea979'
PARENT='formal/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeBudgetDescentV6_4.lean'
MODULE='KUOS.Architecture.QiWuxingGK5CHP77C60GaugeBudgetDescentV6_4'
PBLOB='4867eb22263c8a3f1918378d994111ea9c951276'
PSHA='243c63b09418dfe37fb33dfa7944a7fbc56edb8100b1884492c786bb56e435fc'
STANDALONE='030262684cfc33e839df44068b5d12e928ac3e3dba886e79763179df13ed0bc0'
ANCESTOR='0d06b9cc32215fa2b3b513f7cbaa0951107e1593c628492b03182928dc2a7236'
RUN=46756114711
JOB=143031988379
ART=15544568865
SIZE=24960344
RUNHEAD='a8b34bfca2dc4238253bb99a57b0dacd958c8d12'
ARCHIVE='cac551c38b594aad41da2d72f34eeb785b1146e6ad680f1d2d70cfb73a595da0'
NESTED='4f452f53729acd2dd3a499836348afe9da72a21d9020f72e398d80b1c19c2c89'
FAILURES={'retained-r1-inventory-failure.zip':'ed5f117bffe236d5cb16560301cee5f79cf373ac173cd0ac601b15f51d483aa6',
          'retained-r2-direct-lean-failure.zip':'b00b49c38b73b916720219c143a1a4c0fb88ad8a6daf72d6835302adeec327f3'}
NS='KUOS.Architecture.WuxingPentagonUnified.FivefoldP77FiniteRefinement.PentagonAdjoinedSixCell.'
ALLOWED={'Classical.choice','Quot.sound','propext'}

def need(ok, reason):
    if not ok:
        raise RuntimeError(reason)
def sha(data): return hashlib.sha256(data).hexdigest()
def save(path,obj):
    with path.open('x') as f: f.write(json.dumps(obj,sort_keys=True,indent=2)+'\n')

R1_RUN=46759992109
R1_JOB=143045748780
R1_ART=15546862421
R1_SIZE=25128702
R1_HEAD='03281666dfd5c6afb224b0e60b09a07283adef2f'
R1_ARCHIVE='e0d4acc0a797eebea8e84df3bf40167b9f1c58e46fbfb9b5d28a6705b43e70f3'
R1_SOURCE='496d84043e72bd9d6c7f4e4d1d7c38ed147c1801e071203b0e9034f36dda8598'
LAKE_PARENT='66bd2d76c03ade10aa3af3b2b747ef6e611c868da6e7fd7b3a375e3ee07c1112'

def retain_r1_failure(c, out):
    art=c.api(f'actions/artifacts/{R1_ART}')
    run=c.api(f'actions/runs/{R1_RUN}')
    need(art['id']==R1_ART and art['name']=='qi-v605-r1-sandbox-46759992109-1' and art['expired'] is False and art['size_in_bytes']==R1_SIZE and art['digest']=='sha256:'+R1_ARCHIVE,'R1_ARTIFACT_BINDING')
    need(art['workflow_run']['id']==R1_RUN and art['workflow_run']['head_sha']==R1_HEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'R1_ARTIFACT_RUN_BINDING')
    need(run['id']==R1_RUN and run['head_sha']==R1_HEAD and run['status']=='completed' and run['conclusion']=='failure' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'R1_RUN_BINDING')
    jobs=c.api(f'actions/runs/{R1_RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'R1_JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==R1_JOB and job['status']=='completed' and job['conclusion']=='failure','R1_JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for name, conclusion in (
        ('Authenticate prior independent evidence and audit stable Lake-managed parent','success'),
        ('Direct pinned Lean and actual MCP on new v6.05 source','failure'),
        ('Retain all evidence including failures','success')):
        need(steps[name]['status']=='completed' and steps[name]['conclusion']==conclusion,'R1_STEP_BINDING:'+name)
    archive=out/'v605-r1-failure-retained.zip'
    c.download_zip({'artifact_id':R1_ART,'artifact_digest':R1_ARCHIVE,'artifact_size':R1_SIZE},archive)
    need(sha(archive.read_bytes())==R1_ARCHIVE,'R1_ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'R1_DUPLICATE_ARCHIVE_NAME')
        direct=z.read('validation/direct.log').decode('utf-8')
        old_parent=json.loads(z.read('lake-parent.json'))
        old_inputs=json.loads(z.read('validation/inputs-before-direct.json'))
        need('validation/sandbox.json' not in z.namelist(),'R1_UNEXPECTED_GREEN')
    need(len(re.findall(r'\berror:',direct))==2 and 'omega could not prove the goal' in direct and 'congrArg Subtype.val h' in direct,'R1_FAILURE_SIGNATURE')
    need(old_parent['validation_head']==R1_HEAD and old_parent['canonical_head']==BASE and old_parent['canonical_tree']==TREE and old_parent['lake_olean_sha256']==LAKE_PARENT and old_parent['audit_count']==29,'R1_PARENT_BINDING')
    need(old_inputs['source_sha256']==old_inputs['candidate_sha256']==R1_SOURCE and old_inputs['parent_olean_sha256']==LAKE_PARENT,'R1_INPUT_BINDING')
    result={'run':R1_RUN,'job':R1_JOB,'artifact':R1_ART,'head':R1_HEAD,'archive_sha256':R1_ARCHIVE,'source_sha256':R1_SOURCE,'direct_log_sha256':sha(direct.encode()),'errors':2,'conclusion':'failure','reexecuted':False}
    save(out/'v605-r1-failure-retained.json',result)
    print('QI_V605_R1_FAILURE_RETAINED',json.dumps(result,sort_keys=True),flush=True)
    return result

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
    r1_failure=retain_r1_failure(c,out)
    art=c.api(f'actions/artifacts/{ART}')
    run=c.api(f'actions/runs/{RUN}')
    need(art['id']==ART and art['name']=='qi-v604-r3-independent-46756114711-1' and art['expired'] is False and art['size_in_bytes']==SIZE and art['digest']=='sha256:'+ARCHIVE,'ARTIFACT_BINDING')
    need(art['workflow_run']['id']==RUN and art['workflow_run']['head_sha']==RUNHEAD and art['workflow_run']['repository_id']==art['workflow_run']['head_repository_id']==c.REPO_ID,'ARTIFACT_RUN_BINDING')
    need(run['id']==RUN and run['head_sha']==RUNHEAD and run['status']=='completed' and run['conclusion']=='success' and run['run_attempt']==1 and run['repository']['id']==run['head_repository']['id']==c.REPO_ID,'RUN_BINDING')
    jobs=c.api(f'actions/runs/{RUN}/attempts/1/jobs?per_page=100')
    need(jobs['total_count']==len(jobs['jobs'])==1,'JOB_COUNT')
    job=jobs['jobs'][0]
    need(job['id']==JOB and job['status']=='completed' and job['conclusion']=='success','JOB_BINDING')
    steps={x['name']:x for x in job['steps']}
    for n in ('Bind candidate and frozen canonical input','Fresh independent Lean and exact replay of 20 actual MCP receipts and 47 stable input snapshots','Retain all evidence including failures'):
        need(steps[n]['status']=='completed' and steps[n]['conclusion']=='success','STEP_BINDING:'+n)
    archive=out/'v604-independent-retained.zip'
    c.download_zip({'artifact_id':ART,'artifact_digest':ARCHIVE,'artifact_size':SIZE},archive)
    need(sha(archive.read_bytes())==ARCHIVE,'ARCHIVE_SHA')
    with zipfile.ZipFile(archive) as z:
        need(len(z.namelist())==len(set(z.namelist())),'DUPLICATE_ARCHIVE_NAME')
        receipt_raw=z.read('validation/independent.json')
        receipt=json.loads(receipt_raw)
        need(sha(z.read('validation/candidate.olean'))==STANDALONE,'STANDALONE_OLEAN')
        nested=z.read('validation/sandbox-retained.zip')
    need(receipt['status']=='QI_V604_R3_INDEPENDENT_LEAN_GREEN' and receipt['canonical_head']=='5bf2bf96a21192c518c6d023bce890312e84f04d' and receipt['validation_head']==RUNHEAD,'RECEIPT_BINDING')
    need(receipt['source_blob']==PBLOB and receipt['source_sha256']==PSHA and receipt['olean_sha256']==STANDALONE and receipt['olean_bytes_equal'] is True and receipt['fresh_independent_direct'] is True,'SOURCE_RECEIPT')
    need(receipt['direct_audit_count']==29 and receipt['replayed_actual_mcp_audit_count']==20 and receipt['stable_input_snapshots_replayed']==47 and receipt['parent_audit_count']==31 and receipt['error_warning_sorryAx']==[0,0,0],'AUDIT_RECEIPT')
    need(receipt['lake_parent_olean_sha256']==ANCESTOR and receipt['retained_failure_archives']==FAILURES and receipt['sandbox_archive_sha256']==NESTED and sha(nested)==NESTED,'LINEAGE_RECEIPT')
    import io
    with zipfile.ZipFile(io.BytesIO(nested)) as z:
        need(len(z.namelist())==len(set(z.namelist())),'NESTED_DUPLICATE')
        for name,digest in FAILURES.items():
            need(sha(z.read(name))==digest,'FAILURE_DIGEST:'+name)
        need(sha(z.read('v603-independent-retained.zip'))=='8d2f80df745ea8ce267c1eaae44bb18799c3724313a669ae6163aa2ae0cdc5c6','HISTORICAL_PARENT_ARCHIVE')
    with (out/'v604-standalone-receipt.json').open('xb') as f: f.write(receipt_raw)
    print('QI_V605_V604_INDEPENDENT_RETAINED',ARCHIVE,flush=True)
    # Lake alone owns the installed module; never overwrite it with standalone bytes.
    with (out/'lake-parent-build.log').open('x') as f:
        proc=subprocess.run(['lake','build',MODULE],cwd=root,stdout=f,stderr=subprocess.STDOUT)
    print((out/'lake-parent-build.log').read_text()[-14000:],flush=True)
    need(proc.returncode==0,'LAKE_PARENT_BUILD')
    parent=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeBudgetDescentV6_4.olean'
    ancestor=root/'.lake/build/lib/lean/KUOS/Architecture/QiWuxingGK5CHP77C60GaugeSiteCoordinateV6_3.olean'
    need(parent.is_file() and ancestor.is_file() and sha(ancestor.read_bytes())==ANCESTOR,'ANCESTOR_OLEAN')
    ph=sha(parent.read_bytes())
    need(ph==LAKE_PARENT,'FIXED_LAKE_PARENT_OLEAN')
    names=re.findall(r'(?m)^#print axioms ([sS]electedV604\w+)\s*$',src.read_text())
    need(len(names)==len(set(names))==29 and set(names)==set(receipt['axioms']),'PARENT_INVENTORY')
    audit=out/'AuditLakeParentV604.lean'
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
    need(rows==receipt['axioms'] and len(rows)==29,'PARENT_AUDIT_REPLAY')
    need(sha(parent.read_bytes())==ph and sha(ancestor.read_bytes())==ANCESTOR and sha(src.read_bytes())==PSHA,'PARENT_INPUT_DRIFT')
    version=subprocess.check_output(['lean','--version'],cwd=root,text=True).strip()
    need(version==receipt['lean_version'],'LEAN_VERSION')
    subprocess.run(['git','diff','--exit-code',BASE,'--','formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'],cwd=root,check=True)
    result={'status':'QI_V604_LAKE_PARENT_AUDITED','canonical_head':BASE,'canonical_tree':TREE,'validation_head':a.validation_head,
            'source_blob':PBLOB,'source_sha256':PSHA,'standalone_olean_sha256':STANDALONE,'lake_olean_sha256':ph,
            'prerequisite_olean_sha256':ANCESTOR,'byte_equal_to_standalone':ph==STANDALONE,'audit_count':len(rows),'axioms':rows,
            'audit_log_sha256':sha(proc.stdout.encode()),'prior_independent_archive_sha256':ARCHIVE,
            'retained_failure_archives':FAILURES,'v605_r1_failure':r1_failure,'lean_version':version,'error_warning_sorryAx':[0,0,0],
            'proof_authority':False,'merge_authority':False}
    save(out/'lake-parent.json',result)
    print('QI_V604_LAKE_PARENT_AUDITED',json.dumps(result,sort_keys=True),flush=True)

if __name__=='__main__': main()
