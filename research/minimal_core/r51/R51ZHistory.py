"""Compare the exact old-worker reuse counters, separate from costs and payloads."""
import sys,zipfile,json,hashlib
def need(c):
    if not c:raise ValueError('scope')
import statistics,copy
NAMES='open_close path_read builtin_read dumps encoder fast_key scratch loads'.split()
def fixed(x,phase,opt,boot):
    need((x['phase'],x['optimized'],x['boot'])==(phase,opt,boot))
    need(x['names']==NAMES and (x['missing'],x['mutations'],x['block'])==(3,2,128))
    need(x['input_sha256']=='ef97dded933d3be72b8d2d6cbfed922c7734990a0e6fd67408560dad01f844c0')
    need(x['key_sha256']=='82873a9e2eae34c8a8b0e8f4947d6595a68634e28e396dd155ded3395fb4010f')
    rows=x['rows']
    need(len(rows)==128 and 0<x['start']<x['end'])
    for i,(k,c,w) in enumerate(rows):
        turn,pos=divmod(i,8)
        need(k==(turn+(pos if turn<8 else 7-pos))%8)
        need(all(type(n)==int and n>0 for n in (c,w)))
    need(sum(c for k,c,w in rows)<=x['cpu'] and sum(w for k,c,w in rows)<=x['end']-x['start'])
    result={}
    for i,name in enumerate(NAMES):
        cells=[r for r in rows if r[0]==i]
        cpu=[c for _,c,w in cells]
        mid=statistics.median(cpu)
        result[name]=[mid,statistics.median(abs(t-mid) for t in cpu),statistics.median(w for _,c,w in cells)]
    return dict(block_medians=result,control_cpu_ns=x['cpu'],wall_ns=x['end']-x['start'])
def bracket(z,r):
    epochs=[]
    for v in r['cycles']:
        c=json.loads(z.read('r65-cycle-'+v['mode']+'.json'))
        need(c['boot']==r['boot'] and c['end_ns']-c['start_ns']==c['elapsed_ns'])
        epochs.extend([c['start_ns'],c['end_ns']])
    need(epochs==sorted(epochs) and len(epochs)>=2)
    result={}
    last=0
    for phase in ('before','after'):
        if phase=='after':last=epochs[-1]
        for opt in (0,1):
            name=phase+('-O' if opt else '')
            x=json.loads(z.read('control-work-'+name))
            need(last<x['start'])
            last=x['end']
            if phase=='before':need(last<epochs[0])
            result[name]=fixed(x,phase,opt,r['boot'])
            for field,val in [('phase','wrong'),('boot','wrong'),('block',127),('key_sha256',''),('cpu',1),
                              ('rows',x['rows'][:-1]),('rows',list(reversed(x['rows']))[:1]+x['rows'][1:])]:
                if field=='rows' and len(val)==128:val=[[9,1,1]]+val[1:]
                try:fixed(dict(x,**{field:val}),phase,opt,r['boot'])
                except ValueError:pass
                else:raise ValueError('accepted altered control')
    return dict(windows=result,mutations_refused=28,unit='128 calls, ns: CPU median, CPU MAD, wall median',causal_attribution='HOLD')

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
        return dict(boot=r['boot'],profile=r['diagnostic_profile'],rows=out,fixed=bracket(z,r) if head=='dc82ac327d78bbdae6fb41ece6f3f0f3e1ab51a8' else 'NO_DATA')
old={p:inspect(p,'1bae02b83d3050b93d683acfd760473d55d6ee6f','eedc32be7ef9a34852c645e562097819018d8a4f','7307602f9e2adee60407073807814bd4dac6bda6') for p in ['17065912587.zip','17066740672.zip']}
new={p:inspect(p,'dc82ac327d78bbdae6fb41ece6f3f0f3e1ab51a8','eaa5eaaf9a07cc11c79f0b8c44ff0a571d325e4a','5ca12d623310b21438e72fe207b6c13e60f161b6') for p in sys.argv[1:]}
all_runs=list(old.values())+list(new.values())
need(len(all_runs)==len({v['boot'] for v in all_runs})==4)
same=len({v['profile'] for v in all_runs})==1
if same:need(len({q['counters_sha256'] for v in all_runs for q in v['rows']})==1)
print(json.dumps(dict(prior_R51X=old,current_v710=new,same_root=False,current_counter_comparison='MATCH' if same else 'HOLD',causal_speedup='HOLD',payload_equality='NO_DATA'),sort_keys=True))
