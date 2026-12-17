"""Compare the exact old-worker reuse counters, separate from costs and payloads."""
import sys,zipfile,json,hashlib
def need(c):
    if not c:raise ValueError('scope')
def inspect(f,head,driver,root):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
        r=json.loads(z.read('resident.json'))
        need(r['main']==root and r['head']==head and r['production']==False)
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
            plan=v['r51g']
            need(sum(t[0] for t in plan['pairs'])==plan['fast_hits'] and plan['all_hits']==v['decoded']['hits'])
            need(v['decoded']['periodic']==(plan['all_hits']+127)//128 and not plan['mutable_aliases_allowed'])
            out.append(dict(mode=m,planned=plan['fast_hits'],decode_hits=plan['all_hits'],periodic=v['decoded']['periodic'],
                path_open_samples=sum(l[-1] for l in profile['leaves'] if l[1]=='Path.open'),
                raw_decoder_samples=sum(l[-1] for l in profile['leaves'] if l[1]=='JSONDecoder.raw_decode'),counters_sha256=digest,hits=sum(e['hits'] for e in entries),misses=sum(e['misses'] for e in entries),
                checks=sum(e['checked'] for e in entries),cpu_ns=profile['cpu_ns'],ticks=profile['ticks'],
                key_samples=sum(l[-1] for l in profile['leaves'] if l[1] in ('fast_key','Scratch.__call__')),
                json_samples=sum(l[-1] for l in profile['leaves'] if l[1]=='JSONEncoder.iterencode')))
        return dict(boot=r['boot'],profile=r['diagnostic_profile'],rows=out)
old={p:inspect(p,'a0d02a77d5f5142088ffe55f7564518b8368d049','ee4f47cc57a92bb40f721e3cc664f55d2e4d7364','e6a5b589ae42eacca3c22edf954642d5bc7d3405') for p in ['17063308321.zip','17063935815.zip']}
new={p:inspect(p,'1bae02b83d3050b93d683acfd760473d55d6ee6f','eedc32be7ef9a34852c645e562097819018d8a4f','7307602f9e2adee60407073807814bd4dac6bda6') for p in sys.argv[1:]}
all_runs=list(old.values())+list(new.values())
need(len(all_runs)==len({v['boot'] for v in all_runs})==4)
same=len({v['profile'] for v in new.values()})==1
if same:need(len({q['counters_sha256'] for v in new.values() for q in v['rows']})==1)
print(json.dumps(dict(prior_v708=old,current_v709=new,cross_root_comparison='HOLD',current_counter_comparison='MATCH' if same else 'HOLD',causal_speedup='HOLD',payload_equality='NO_DATA'),sort_keys=True))
