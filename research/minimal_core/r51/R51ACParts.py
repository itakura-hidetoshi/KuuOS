"""Nested samples, never scaled or subtracted from resource gates."""
import json,sys,zipfile,statistics
def need(v):
    if not v:raise ValueError('inconsistent R51Z sample')
def state(t):
    n,total=t['thread_cpu']['sample']
    rows=t['zparts']
    need(len(rows)==7 and all(len(r)==2 and all(type(i)==int and i>=0 for i in r) for r in rows))
    count,body=rows[-1]
    need(0<count==(n+90)//128==rows[4][0] and 0<body<=total)
    need(0<rows[5][0]<=rows[0][0] and rows[5][1]>0)
    delta=body-sum(r[1] for r in rows[:-1])
    need(delta>=0)
    return dict(zip(['stat_read_parse','cgroup','cmdline','live','procs','pair','body'],[r.copy() for r in rows]),other_ns=delta,clock_calls=2*sum(r[0] for r in rows))
def drain(x):
    events,handle,close=x['z_cost'][0]
    _,calls,read=x['q_READ'][0]
    m,=x['collector_cost']
    need(len(x['z_cost'])==len(x['q_READ'])==1 and 0<=events<=m[3] and min(handle,close,read)>=0)
    delta=m[6]-read-handle-close
    need(delta>=0)
    return dict(events=events,handle_ns=handle,close_ns=close,read_ns=read,batch_other_ns=delta,poll_ns=m[5],added_clock_calls=3*events)
def audit(f):
    with zipfile.ZipFile(f) as z:
        read=lambda k:json.loads(z.read(k))
        r=read('resident.json')
        c=read('control-z')
        need(c['rejected']==32 and c['observed'][0]==8208 and [statistics.median(v) for v in c['blocks']]==c['median_ns'])
        benchmarks=[]
        for name in ('control-aa','control-aa-O'):
            a=read(name)
            need(a['equal']==1024 and a['rejected']==7 and len(a['ns'])==2)
            need(all(len(x)==16 and min(x)>0 for x in a['ns']))
            need(a['median']==[statistics.median(x) for x in a['ns']])
            benchmarks.append(a['median'])
        trials=[]
        need(z.read('control-dispatch').strip()==b'16512 7')
        for name in ('control-ab','control-ab-O'):
            a=read(name)
            need(a['fresh']==8320 and a['rejected']==64 and len(a['ns'])==2)
            need(all(len(x)==8 and min(x)>0 for x in a['ns']))
            need(a['median']==[statistics.median(x) for x in a['ns']])
            trials.append(a['median'])
        stat=[]
        need(z.read('control-count').strip()==b'131072 782 32768')
        grave=read('control-grave')
        need(grave['last']=='d6c109c79bc1f3219bd451ab552ff321a7497224' and len(grave['retired'])==9 and grave['production'] is False)
        for name in ('control-stat','control-stat-O'):
            a=read(name)
            need(a['equal']==2048 and a['fallback']==1405 and a['rejected']==2)
            need(len(a['ns'])==2 and all(len(x)==16 and min(x)>0 for x in a['ns']))
            need(a['median']==[statistics.median(x) for x in a['ns']])
            stat.append(a['median'])
        out=[]
        for x in r['cycles']:
            mode=x['mode']
            data=dict(mode=mode,collector=drain(x),state='NO_DATA')
            for k in ('r36-origin-','r37-fresh-'):
                name=k+mode+'.json'
                if name not in z.namelist():continue
                t=read(name)['cpu_ticks']
                data[k[:-1]]=state(t)
                if k=='r37-fresh-':data['state']=data[k[:-1]]
                t['zparts'][0][1]+=t['thread_cpu']['sample'][1]+1
                try:state(t)
                except ValueError:pass
                else:raise ValueError('tamper')
            x['z_cost'][0][1]+=x['collector_cost'][0][6]+1
            try:drain(x)
            except ValueError:pass
            else:raise ValueError('tamper')
            out.append(data)
        return dict(stat_ns=stat,outer_ns=trials,pair_ns=benchmarks,control_ns=c['median_ns'],rows=out,profile=r['diagnostic_profile'])
print(json.dumps({f:audit(f) for f in sys.argv[1:]},sort_keys=True))
