"""Read-only audit of canonical publisher metadata, logs and optional full cache ZIP.

metadata: {run: raw run, jobs: {jobs: [...]}, artifacts: {artifacts: [...]}}.
binding: {commit: raw Git commit, root: raw Git tree}.
Without --cache-archive, no claim is made that the large cache ZIP or its leaf
membership was locally audited. Diagnostics ZIP is always audited.
"""
import argparse, hashlib, json, re, stat, tarfile, zipfile
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath

TREE='f0baa0e62b510d38c47a91c415c259fd613aab38'
SCOPE_DIGEST='ce507310aa7c69db9538a25f9030212effdf02266bc0fd2ba11106543156558c'
WORKFLOW='.github/workflows/lean-certified-project-cache-v1.yml'
JOB='Build and publish certified canonical Lean project'
STEPS=['Compile full strict Lean project','Verify exact source and pack certified overlay','Publish canonical project artifact']
STRICT=['lake','-KleanArgs=-DwarningAsError=true','-KleanArgs=-DsorryAsError=true','build','KuuOSFormal']
LEAF='lib/lean/KUOS/Architecture/QiC60StrictKuuContextualObstructionTransportV6_77.olean'
SENTINEL='lib/lean/KuuOSFormal.olean'
sha=lambda b:hashlib.sha256(b).hexdigest()
digest=lambda x:sha(json.dumps(x,sort_keys=True,ensure_ascii=False,separators=(',',':')).encode())
def file_sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def zip_bind(p,a):
    assert p.stat().st_size==a['size_in_bytes'] and a['digest']=='sha256:'+file_sha(p)
    assert not a['expired']
def log_observation(raw):
    text=raw.decode('utf-8')
    counts=re.findall(r'(?m)^Build completed successfully \((\d+) jobs\)\.$',text)
    assert counts,'No exact successful build marker'
    badpanics=[l for l in text.splitlines() if 'PANIC at ' in l and not re.search(r'PANIC at _private\.Lean\.LibrarySuggestions\.(SymbolFrequency|SineQuaNon)\.',l)]
    assert not badpanics
    diagnostics=re.findall(r'(?mi)^.*\b(error|warning):\s',text)
    assert not diagnostics and 'sorryAx' not in text,'Strict-log diagnostic requires review'
    return {'build_jobs':int(counts[-1]),'errors':diagnostics.count('error'),'warnings':diagnostics.count('warning'),'sorryAx':0,
            'v677_module_mentioned_in_log':'QiC60StrictKuuContextualObstructionTransportV6_77' in text,
            'leaf_binary_presence_from_log':'NOT_INFERRED'}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    for n in ('metadata','binding','scope','diagnostics-archive','job-log','out'):
        p.add_argument('--'+n,type=Path,required=True)
    p.add_argument('--cache-archive',type=Path)
    p.add_argument('--head',required=True)
    a=p.parse_args();assert not a.out.exists()
    m=json.loads(a.metadata.read_bytes());b=json.loads(a.binding.read_bytes());scope=json.loads(a.scope.read_bytes())
    assert b['commit']['sha']==a.head and b['commit']['tree']['sha']==TREE
    assert b['root']['sha']==TREE and b['root']['truncated'] is False
    assert digest(scope)==SCOPE_DIGEST
    root={x['path']:x for x in b['root']['tree']}
    for key in ('formal','lean','lakefile.toml','lake-manifest.json','lean-toolchain'):
        r=root[key];assert scope['entries'][key]==[r['mode'],r['type'],r['sha']]
    assert scope['strict_command']==STRICT and scope['repository']=='itakura-hidetoshi/KuuOS'
    run=m['run'];jobs=m['jobs']['jobs'];arts=m['artifacts']['artifacts']
    assert run['head_sha']==a.head and run['head_branch']=='main'
    assert run['path'].split('@',1)[0]==WORKFLOW and run['workflow_id']==430313810
    assert run['event'] in ('push','workflow_dispatch') and run['status']=='completed' and run['conclusion']=='success'
    js=[j for j in jobs if j['name']==JOB];assert len(js)==1;job=js[0]
    assert job['head_sha']==a.head and job['status']=='completed' and job['conclusion']=='success'
    steps={s['name']:s for s in job['steps']}
    assert all(steps[n]['status']=='completed' and steps[n]['conclusion']=='success' for n in STEPS)
    selected=[x for x in arts if x['name']=='kuuos-verified-lean-project-v1-'+SCOPE_DIGEST]
    diags=[x for x in arts if x['name']==f"certified-lean-main-diagnostics-{run['id']}-{run['run_attempt']}"]
    assert len(selected)==len(diags)==1;cache=selected[0];diag=diags[0]
    for art in (cache,diag):
        assert art['workflow_run']['head_sha']==a.head and art['workflow_run']['id']==run['id'] and not art['expired']
        assert art['workflow_run']['head_branch']=='main'
        assert datetime.fromisoformat(art['expires_at'].replace('Z','+00:00'))>datetime.now(timezone.utc)
        assert re.fullmatch(r'sha256:[0-9a-f]{64}',art['digest'])
    producer_log=a.job_log.read_text()
    assert 'KUUOS_VERIFIED_LEAN_PROJECT_PACKED '+SCOPE_DIGEST in producer_log
    assert cache['digest'][7:] in producer_log,'Producer upload digest not in raw job log'
    zip_bind(a.diagnostics_archive,diag)
    with zipfile.ZipFile(a.diagnostics_archive) as z:
        assert z.namelist()==['certified-strict.log'] and z.testzip() is None
        log=z.read('certified-strict.log');log_summary=log_observation(log)
    archive_result={'full_archive_byte_audit':False,'leaf_binary_presence':'NOT_OBSERVED','reason':'Full cache archive not supplied'}
    if a.cache_archive:
        zip_bind(a.cache_archive,cache)
        with zipfile.ZipFile(a.cache_archive) as z:
            assert len(z.infolist())==3 and set(z.namelist())=={'manifest.json','build.tar.gz','strict.log'}
            assert z.testzip() is None
            mf=json.loads(z.read('manifest.json'))
            assert mf['schema']=='kuuos.verified-main-lean-project-cache.v1'
            assert mf['scope']==scope and mf['scope_digest']==SCOPE_DIGEST
            assert mf['source_head']==a.head and mf['run_id']==run['id'] and mf['run_attempt']==run['run_attempt']
            assert mf['strict_command']==STRICT and mf['proof_authority'] is False
            assert z.read('strict.log')==log and mf['strict_log_sha256']==sha(log)
            assert z.getinfo('build.tar.gz').file_size==mf['archive_size']
            with z.open('build.tar.gz') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==mf['archive_sha256']
            seen=set();total=0;leaf=None;sentinel=False
            with z.open('build.tar.gz') as stream,tarfile.open(fileobj=stream,mode='r|gz') as t:
                for member in t:
                    name=member.name
                    assert name and not PurePosixPath(name).is_absolute() and '\\' not in name
                    assert all(x not in ('','.','..') for x in name.split('/'))
                    assert name not in seen and (member.isfile() or member.isdir()) and not(member.mode & 0o7000)
                    seen.add(name);total+=member.size
                    assert len(seen)<=150000 and total<=12*1024**3
                    if name in (LEAF,SENTINEL):
                        assert member.isfile()
                        f=t.extractfile(member);assert f is not None
                        h=hashlib.file_digest(f,'sha256').hexdigest()
                        if name==LEAF:leaf={'sha256':h,'bytes':member.size}
                        else:sentinel=True
            assert sentinel
            archive_result={'full_archive_byte_audit':True,'crc_entries':3,'manifest_sha256':sha(z.read('manifest.json')),
                'inner_archive_sha256':mf['archive_sha256'],'tar_member_count':len(seen),'tar_expanded_bytes':total,
                'canonical_root_olean_present':True,'leaf_binary_presence':'PRESENT' if leaf else 'ABSENT',
                'leaf_binary':leaf,'leaf_kernel_certification_from_this_audit':False}
    report={'status':'PASS','scope':'canonical KuuOSFormal cache publication; separate from v6.77 leaf certification',
        'source_head':a.head,'source_tree':TREE,'run':run['id'],'attempt':run['run_attempt'],'job':job['id'],
        'scope_digest':SCOPE_DIGEST,'artifact':cache,'producer_upload_digest_matches_metadata':True,
        'diagnostics':{'artifact':diag['id'],'bytes':diag['size_in_bytes'],'sha256':diag['digest'][7:],'crc_entries':1,
                       'strict_log_sha256':sha(log),**log_summary},'archive':archive_result,
        'proof_authority':False,'new_leaf_proof_inferred_from_cache':False,
        'required_steps':[{k:steps[n][k] for k in ('name','status','conclusion')} for n in STEPS],
        'metadata_sha256':file_sha(a.metadata),'binding_sha256':file_sha(a.binding),'job_log_sha256':file_sha(a.job_log),
        'auditor_sha256':file_sha(Path(__file__)),'observed_at_utc':datetime.now(timezone.utc).isoformat()}
    a.out.parent.mkdir(parents=True,exist_ok=True)
    with a.out.open('x') as f:json.dump(report,f,indent=2,sort_keys=True,ensure_ascii=False);f.write('\n')
    print(json.dumps({k:v for k,v in report.items() if k!='artifact'},sort_keys=True,ensure_ascii=False))

if __name__=='__main__':main()
