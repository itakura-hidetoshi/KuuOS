"""Compare the exact old-worker reuse counters, separate from costs and payloads."""
import sys,zipfile,json,hashlib
def need(c):
    if not c:raise ValueError('scope')
def inspect(f,head,driver):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
        r=json.loads(z.read('resident.json'))
        need(r['main']=='e6a5b589ae42eacca3c22edf954642d5bc7d3405' and r['head']==head and r['production']==False)
        out=[]
        for row in r['cycles']:
            m=row['mode']
            v=json.loads(z.read('reuse-old-'+m+'.json'))
            need(v['boot']==r['boot'] and v['driver']==driver)
            counters={k:v[k] for k in ('decoded','digests','encoders','products','shared_seal','typed_seal')}
            digest=hashlib.sha256(json.dumps(counters,sort_keys=True).encode()).hexdigest()
            entries=counters['encoders']+[counters['shared_seal'],counters['typed_seal']]
            need(all(x['checked']==(x['hits']+127)//128 and x['hits']>0 for x in entries))
            profile=v['r51f']
            need(profile['ticks']==sum(l[-1] for l in profile['leaves']) and profile['period_us']==25000)
            out.append(dict(mode=m,counters_sha256=digest,hits=sum(e['hits'] for e in entries),misses=sum(e['misses'] for e in entries),
                checks=sum(e['checked'] for e in entries),cpu_ns=profile['cpu_ns'],ticks=profile['ticks'],
                key_samples=sum(l[-1] for l in profile['leaves'] if l[1] in ('fast_key','Scratch.__call__')),
                json_samples=sum(l[-1] for l in profile['leaves'] if l[1]=='JSONEncoder.iterencode')))
        return dict(boot=r['boot'],profile=r['diagnostic_profile'],rows=out)
old={p:inspect(p,'f55c07277399b2e8e429f43a4d63e3f6e1071826','1b0ba00e017b09b6f401028dc0e072fe8d4ce200') for p in ['17056987975.zip','17057223042.zip']}
new={p:inspect(p,'893794d0786c4ad271421ca0735b43fbe41ff1e3','68b7e99000dac224ef054b8d2da9658f383ee9d8') for p in sys.argv[1:]}
all_runs=list(old.values())+list(new.values())
need(len(all_runs)==len({v['boot'] for v in all_runs})==4)
same=len({v['profile'] for v in all_runs})==1
if same:need(len({q['counters_sha256'] for v in all_runs for q in v['rows']})==1)
print(json.dumps(dict(prior=old,current=new,counter_comparison='MATCH' if same else 'HOLD',causal_speedup='HOLD',payload_equality='NO_DATA'),sort_keys=True))
