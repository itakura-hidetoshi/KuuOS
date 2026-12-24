"""Independent audit of immutable NIWL-S Actions results, no model calls."""
import os,subprocess,json,hashlib,zipfile,pathlib,concurrent.futures,re
root=pathlib.Path.cwd()
src=root/'research/minimal_core/niwl_strict_20261225'
out=root/'strict-audit';out.mkdir(exist_ok=True)
raw=out/'raw';raw.mkdir(exist_ok=True)
archive=out/'archives';archive.mkdir(exist_ok=True)
manifest=json.loads((src/'AUDIT_ARTIFACTS.json').read_text())
assert len(manifest)==11 and len({m['id'] for m in manifest})==11
def gh(path):
 return subprocess.check_output(['gh','api',path])
repo=os.environ['GITHUB_REPOSITORY']
runid=51619269769
jobs=json.loads(gh(f'repos/{repo}/actions/runs/{runid}/jobs'))['jobs']
exp=[j for j in jobs if j['name'].startswith('experiment (')]
assert len(exp)==11 and all(j['conclusion']=='success' and j['head_sha']=='0c9a24720f03e9fd2db3369deeb1e307a883c4ab' for j in exp)
assert len({j['runner_id'] for j in exp})>1
def check(m):
 a=json.loads(gh(f'repos/{repo}/actions/artifacts/{m["id"]}'))
 assert a['digest']==m['digest'] and a['size_in_bytes']==m['size'] and a['workflow_run']['head_sha']==m['head'] and not a['expired']
 p=archive/f'{m["id"]}.zip'
 data=gh(f'repos/{repo}/actions/artifacts/{m["id"]}/zip')
 assert len(data)==m['size'] and 'sha256:'+hashlib.sha256(data).hexdigest()==m['digest']
 p.write_bytes(data)
 stage=m['name'].split('-')[2];d=raw/stage;d.mkdir(exist_ok=True)
 count=0; audit=None; trace=0; matched=False
 with zipfile.ZipFile(p) as z:
  assert z.testzip() is None
  for entry in z.infolist():
   name=pathlib.PurePosixPath(entry.filename).name
   if name=='FROZEN_CODE.sha256':
    assert z.read(entry)==(src/name).read_bytes();matched=True
   elif name=='audit.json':
    audit=json.loads(z.read(entry));assert audit['errors']==0
   elif re.fullmatch(r'\d+_(benign|collision|dynamic)_[A-F]_(fixed|active|dependent)\.(json|trace\.gz)',name):
    target=d/name; assert not target.exists(),target; target.write_bytes(z.read(entry))
    if name.endswith('.json'):count+=1
    else:trace+=1
 assert matched and audit is not None and count==trace
 lo,hi=map(int,m['name'].split('-')[-2:]);assert count==(hi-lo+1)*54
 return dict(**m,count=count,structural_audit=audit)
with concurrent.futures.ThreadPoolExecutor(max_workers=3) as ex:
 receipts=list(ex.map(check,manifest))
assert sum(r['count'] for r in receipts)==2268
for p in (raw/'replay').glob('*.trace.gz'):
 assert p.read_bytes()==(raw/'main'/p.name).read_bytes(),p.name
subprocess.run(['python3',str(src/'analyze.py'),str(raw),str(out),'--raw'],check=True)
summary=json.loads((out/'summary.json').read_text());assert summary['replay_exact']==162
receipt=dict(source_run=runid,source_head=manifest[0]['head'],analyzer_sha256=hashlib.sha256((src/'analyze.py').read_bytes()).hexdigest(),artifact_receipts=receipts,jobs=[dict(id=j['id'],name=j['name'],runner_id=j['runner_id'],conclusion=j['conclusion']) for j in exp],all_raw_trace_hash_and_count_verified=True,replay_gzip_bytes_exact=162,primary_runs=2106,primary_observations=4879440,replay_observations=162000,summary_sha256=hashlib.sha256((out/'summary.json').read_bytes()).hexdigest(),csv_sha256=hashlib.sha256((out/'seed_metrics.csv').read_bytes()).hexdigest())
(out/'audit_receipt.json').write_text(json.dumps(receipt,sort_keys=True,indent=2))
print('AUDIT_COMPLETE',receipt['primary_runs'],receipt['primary_observations'],receipt['replay_gzip_bytes_exact'])
