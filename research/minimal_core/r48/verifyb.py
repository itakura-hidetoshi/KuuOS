import zipfile,json,hashlib
from collections import Counter
records=[]
for f in ('16973701232.zip','16973266658.zip'):
 z=zipfile.ZipFile(f)
 a=json.loads(z.read('resident.json'))
 for x in a['cycles']:
  mode=x['mode']
  d=json.loads(z.read('lineage-'+mode+'.json'))
  known={k for role in ('origin','fresh') for _,_,k,_,_ in x[role]['files']} | set(d['terminal'])
  created={k:p for t,p,op,k in d['events'] if op in ('create','exclusive')}
  events=[[k,p,t] for t,p,op,k in d['events'] if op=='open' and k in created and p!=created[k] and d['domain'][k] not in known]
  assert x['r48b']['events']==events
  assert len(events)==55 and len(set(k for k,p,t in events))==13
  counts=sorted(Counter((created[k],p) for k,p,t in events).values())
  assert counts==[21,34]
  t=json.loads(z.read('r65-inner-terminal-'+mode+'.json'));v=json.loads(z.read('r65-cycle-'+mode+'.json'))
  sup=t['supervisor_cpu_usec']+v['monitor_cpu_usec']
  assert sup<=5000000 and x['cpu']==v['total_cpu_usec']<=180000000
  records.append(dict(artifact=f,mode=mode,cpu_us=x['cpu'],supervisor_us=sup,slots=13,foreign_opens=55,counts=counts,read_status=x['r48b']['read_status'],lineage_sha256=x['lineage_sha256']))
print(json.dumps(records))
