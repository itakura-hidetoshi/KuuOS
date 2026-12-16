"""R51N conditional cost decomposition. No change of authority."""
import json,zipfile,sys,statistics
def need(ok):
    if not ok:raise ValueError('scope or arithmetic')
def load(p):
    with zipfile.ZipFile(p) as z:
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['main']=='4bd1f907a2f52fa7e5fe64aea035eb6c45ae227b' and r['head']=={'16998501445.zip': '97620fce2af50031b468b29048dc5e91e54c6870'}[p] and r['production'] is False)
        digest=z.read('control-native').decode().strip()
        need(len(digest)==64 and int(digest,16)>0)
        diff={}
        for name in ['control-diff','control-diff-O']:
            a=json.loads(z.read(name))
            need(a['group_equal']==7 and a['identity_rejections']==2 and a['equal']==1024 and a['rejections']==3)
            diff[name]={}
            for v in 'MN':
                xs=a['ns'][v]
                need(len(xs)==8 and min(xs)>0 and statistics.median(xs)==a['median'][v])
                diff[name][v]=a['median'][v]
        rows=[]
        for x in r['cycles']:
            need(x['trace']['host_and_fixed']['$TEMP/py-source/lib/python3.12/lib-dynload/_kuu_r51n.so']==digest)
            m=x['mode']
            c=read('r65-cycle-'+m)
            need(c['boot']==r['boot'] and c['mode']==m and c['poll_interval_ms']==20 and c['elapsed_ns']<=240000000000)
            a=read('r50-access-'+m)
            t=a['collector_cpu_ns']
            need(0<a['emit_cpu_ns']+a['journal_ns']<=t)
            o=c['monitor_cpu_usec']*1000
            y=dict(mode=m,outer_ns=o,collector_ns=t,cycle_ns=c['total_cpu_usec']*1000+t,wall_ns=c['elapsed_ns'],refusal=c['refusal'])
            if c['refusal']=='CPU_BUDGET':
                need(c['kill_issued'] and c['total_cpu_usec']>180000000)
                y['supervisor_ns']='NO_DATA'
            else:
                need(c['refusal'] is None)
                i=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']*1000
                n,s=read('r37-fresh-'+m)['cpu_ticks']['thread_cpu']['sample']
                need(n>0 and 0<s<=i)
                y.update(inner_ns=i,sample_ns=s,calls=n,supervisor_ns=i+o+t,excluding_sample_ns=i+o+t-s,
                         excess_ns=max(0,i+o+t-5000000000))
            rows.append(y)
        need(rows)
        return dict(native=digest,boot=r['boot'],profile=r['diagnostic_profile'],rows=rows,median_ns=diff)
out={p:load(p) for p in sys.argv[1:]}
need(len(out)==len({v['boot'] for v in out.values()})==1)
print(json.dumps(dict(runners=out,profile_match='NO_DATA',
                      grave='HOLD',closure='HOLD'),sort_keys=True))
