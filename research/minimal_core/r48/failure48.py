"""Offline diagnostics only. The failed run cannot satisfy the certification gate."""
from pathlib import Path
import hashlib, json, zipfile,runpy
p=runpy.run_path('R48ProbeCheck.py')
need=p['need']
def sha(b):return hashlib.sha256(b).hexdigest()
def zipped(id,digest):
 path=Path(str(id)+'.zip')
 need(sha(path.read_bytes())==digest,'digest')
 z=zipfile.ZipFile(path)
 need(not z.testzip() and len(z.namelist())==len(set(z.namelist())),'crc')
 return z
z=zipped(16972236796,'f36c95f8d2008ec08ddef1f998128b241a86e0088d48d85c4a1a361ec84a7c81')
r=json.loads(z.read('resident.json'))
need(not r['stopped'] and not r['production'] and r['main']=='ed5567ae9f4c3a20feb13e1f3262a9612581534e' and r['head']=='d53228a25ef8b1e208d55ae60163d3c0153c10e7','scope')
out=dict(status='FAILURE',authority=False,full_closure='HOLD',main=r['main'],head=r['head'],run=49737662862,job=153221740817,cycles=[],artifact=16972236796,sha256=sha(Path('16972236796.zip').read_bytes()),failure='cycle_resource_accounting',scope='Diagnostic partial observation only. Local same-task fd association; no raw byte proof, no cross-process descriptor transfer or full identity claim. No sandbox qualification.')
for x in r['cycles']:
 m=x['mode']; b=z.read('lineage-'+m+'.json')
 need(sha(b)==x['lineage_sha256'],'lineage')
 data=json.loads(b)
 t=json.loads(z.read('r65-inner-terminal-'+m+'.json'))
 v=json.loads(z.read('r65-cycle-'+m+'.json'))
 sup=t['supervisor_cpu_usec']+v['monitor_cpu_usec']
 need(sup>5000000 and x['cpu']==v['total_cpu_usec']<=180000000,'failure')
 out['cycles'].append(dict(mode=m,whole_cpu_us=x['cpu'],inner_supervisor_us=t['supervisor_cpu_usec'],monitor_us=v['monitor_cpu_usec'],supervisor_sum_us=sup,supervisor_limit_us=5000000,probe=p['validate'](x,data),negative_tests=p['reject'](x,data),lineage=x['lineage_sha256']))
out['earlier_failure']=dict(job=153218789942,artifact=16971650655,sha256=sha(Path('16971650655.zip').read_bytes()),failure='R62_unchanged_budget',supervisor_cpu_us=5383013,limit_us=5000000)
print(json.dumps(out,indent=2))
