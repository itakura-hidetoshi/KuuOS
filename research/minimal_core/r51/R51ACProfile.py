"""Diagnostic separation of observer work; no promotion across profiles.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import json,zipfile,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from R51ACJoin import need,HEAD,ROOT
A={"/etc/gitconfig":"3a75c2f2a2c532ce0f66c163c48cdca7a1c426c052286b40039b880aedfb50a3","/etc/ld.so.cache":"e70987876889374de327e050a0fa554e5db6110271af39d19c84c1d4ce5e1f0b","/etc/locale.alias":"c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b","/etc/nsswitch.conf":"b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57","/etc/passwd":"b29cfe4dddfdef49437036a1c1d0bf7fd20c5f8f5d1c4dff15db0056b99f6eff","/etc/ssl/openssl.cnf":"529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"}
B={"/etc/gitconfig":"b1c52e2f4bd7cfa785b770e18ab28ab95c917c9fd4ec9f38ffb78c6647a275e3","/etc/ld.so.cache":"b6068d0301c8b1c9b1cde616fe33aff858dd3fe4bd72ebf0d196a4b7be9312d3","/etc/locale.alias":"c22cc401a22cb37b7f1c8766035bd4d599fa2d2da9d20bdd85be67711265d02b","/etc/nsswitch.conf":"b953df1d0016f515fc052ca6bb0ccd092b8d13c8789c51c4eaef2b0461574e57","/etc/passwd":"86951686373f0dfee9ac38c739c52d30c863d70ac5b31145aa24f066149dbbce","/etc/ssl/openssl.cnf":"529815b0dd4bd6608bafeeb3d410b0683374e61aef792b3e3f38b3767d26f747"}
def controls(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and json.loads(z.read('profile.json'))==B,'fixture profile')
        for name in ['Probe','Orphan']:
            need(z.read(name+'.json')==z.read(name+'-O.json'),'mode mismatch')
        need(json.loads(z.read('Probe.json'))==[0,1,17],'calibration')
        d=json.loads(z.read('Orphan.json'))
        for k,n in [('old',3),('fresh',0)]:
            need(d[k]['adopted']==d[k]['adopted_by_init']==n and d[k]['events']==[17]*3,'fixture')
        return d
def reconcile(data,waits,limit,positive):
    total,empty,ns,errors=data
    need(all(type(k)==int for k in data) and 0<ns<=limit*1000,'scope CPU')
    need(errors==0 and total==empty+positive and empty>0,'scope calls')
    need(empty==sum(w[4]=='empty' for w in waits),'empty join')
    need(total<=len(waits) and all(w[1]=='wait4' and w[4] in ('consumed','empty') for w in waits),'scope join')
    return dict(calls=total,empty=empty,thread_ns=ns,other_waits=len(waits)-total)
def negative(data,waits,limit,positive):
    for index,value in [(0,0),(1,-1),(2,0),(2,limit*1000+1),(3,1)]:
        copy=list(data);copy[index]=value
        try:reconcile(copy,waits,limit,positive)
        except ValueError:continue
        raise ValueError('mutation')
    try:reconcile(data,[w for w in waits if w[4]!='empty'],limit,positive)
    except ValueError:return 6
    raise ValueError('missing empties accepted')
def window(proc,pid):
    start,=[t for t,p,op in proc['birth'] if p==pid]
    stop,=[w[0] for w in proc['waits'] if w[2]==pid and w[4]=='consumed']
    w=[v for v in proc['waits'] if start<=v[0]<=stop]
    need(w and w[-1][2]==pid and all(v[4]=='empty' for v in w[:-1]),'worker window')
    return w
def inspect(f):
    with zipfile.ZipFile(f) as z:
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident');profile=r['diagnostic_profile']
        need(r['head']=={'17077805312.zip': '3891981dd4e8dc800ac42f6d7e5e95d2e48a26ba', '17077261127.zip': '3891981dd4e8dc800ac42f6d7e5e95d2e48a26ba'}[f] and r['main']==ROOT and r['production'] is False,'pin')
        pins={'A':A,'B':B}[profile]
        rows=[]
        for x in r['cycles']:
            m=x['mode']
            need(all(x['before'][k]==h for k,h in pins.items()),'before')
            c=read('r65-cycle-'+m)
            if c['refusal']=='CPU_BUDGET':
                outer,=x['outer_wait']
                need(outer[0]==c['observer_pid'],'outer link')
                seq=read('r51i-roles-'+m)['processes']
                outside=seq[str(outer[0])]['waits']
                o=(outer[1:],outside,c['monitor_cpu_usec'],1)
                part=dict(mode=m,refusal=c['refusal'],outer_wait=reconcile(*o),
                          rejected=negative(*o),inner_full='NO_DATA')
                if 'r36-origin-'+m+'.json' in z.namelist():
                    ticks=read('r36-origin-'+m)
                    need(ticks['pid']==c['inner_pid'] and ticks['boot']==r['boot'],'inner link')
                    counts=ticks['cpu_ticks']['thread_cpu']
                    waits=seq[str(ticks['pid'])]['waits']
                    pid=read('reuse-old-'+m)['pid']
                    stop,=[j for j,w in enumerate(waits) if w[2]==pid and w[4]=='consumed']
                    i=(counts['waitpid'],window(seq[str(ticks['pid'])],pid),c['total_cpu_usec'],1)
                    part.update(inner_old=reconcile(*i),sample_prefix=counts['sample'])
                    part['rejected']+=negative(*i)
                rows.append(part);continue
            if 'after' not in x:
                need(not r['stopped'] and x['collector_cost'][0][0]<0 and 'r50-access-'+m+'.json' not in z.namelist(),'incomplete')
            else:need(all(x['after'][k]==h for k,h in pins.items()),'after')
            ticks=read('r37-fresh-'+m)
            sup=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']
            counts=ticks['cpu_ticks']['thread_cpu']
            n,ns=counts['sample']
            need(n>0 and 0<ns<=1000*sup,'sample CPU')
            waits=read('r51i-roles-'+m)['processes'][str(ticks['pid'])]['waits']
            outer,=x['outer_wait']
            need(outer[0]==c['observer_pid'] and ticks['pid']==c['inner_pid'],'supervisor link')
            outside=read('r51i-roles-'+m)['processes'][str(outer[0])]['waits']
            proc=read('r51i-roles-'+m)['processes'][str(ticks['pid'])]
            old=window(proc,read('reuse-old-'+m)['pid'])
            new=window(proc,read('reuse-fresh-'+m)['pid'])
            need(old[-1][0]<new[0][0],'window order')
            prior=read('r36-origin-'+m)['cpu_ticks']['thread_cpu']['waitpid']
            reconcile(prior,old,sup,1)
            reconcile([a-b for a,b in zip(counts['waitpid'],prior,strict=True)],new,sup,1)
            extra=[v[0] for v in waits if v[4]=='empty' and not (old[0][0]<=v[0]<=old[-1][0] or new[0][0]<=v[0]<=new[-1][0])]
            need(len(waits)==len(old)+len(new)+len(extra)+7,'unscoped wait count')
            i=(counts['waitpid'],old+new,sup,2)
            o=(outer[1:],outside,c['monitor_cpu_usec'],1)
            rows.append(dict(after_profile="MATCH" if "after" in x else "NO_DATA",outside_empty_us=extra,inner_wait=reconcile(*i),outer_wait=reconcile(*o),
                rejected=negative(*i)+negative(*o),mode=m,inner_us=sup,monitor_us=c['monitor_cpu_usec'],
                sample_calls=n,sample_ns=ns,python_poll=counts['poll'],traced_wait_count=len(waits),
                empty=sum(w[4]=='empty' for w in waits),all_wait_cpu='NO_DATA'))
        return dict(profile=profile,boot=r['boot'],rows=rows,closure='HOLD')
fixtures={f:controls(f) for f in sys.argv[1:3]}
live={f:inspect(f) for f in sys.argv[3:]}
need(len({x['boot'] for x in live.values()})==len(live),'boot')
print(json.dumps(dict(fixtures=fixtures,live=live),sort_keys=True))
