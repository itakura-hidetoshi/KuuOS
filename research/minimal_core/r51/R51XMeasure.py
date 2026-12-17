"""Same-input timing and epoll evidence. No conversion of sample times to totals."""
import sys,statistics,json,zipfile,hashlib
from collections import Counter
def need(x):
    if not x:raise ValueError('evidence')
def pair(k,d):
    if k=='proc':
        need((d['equal'],d['rejections'],d['group_equal'],d['identity_rejections'])==(1024,3,7,2))
        need((d['memo_cases'],d['hash_calls'])==(10,7))
        raw=[d['ns'][n] for n in 'ST']
    else:
        need((d['equal'],d['canonical'],d['order'])==(2060,2048,'RSSRSRRS') and len(d['cpu_ns'])==8)
        raw=[[t for t,p in zip(d['cpu_ns'],d['order']) if p==n] for n in 'RS']
    need(all(min(v)>0 for v in raw))
    return list(map(statistics.median,raw))
def run(f):
    with zipfile.ZipFile(f) as z:
        need(not z.testzip() and len(z.namelist())==len(set(z.namelist())))
        read=lambda n:json.loads(z.read(n))
        r=read('resident.json')
        need(r['head']=='1bae02b83d3050b93d683acfd760473d55d6ee6f' and r['main']=='7307602f9e2adee60407073807814bd4dac6bda6' and not r['production'])
        for n in ['OLD','NEW']:need(z.read('control-end-'+n)==b'dual=1 drained=3\n')
        paired={k+o:pair(k,read('control-'+name+o)) for k,name in [('proc','diff'),('table','counters')] for o in ['', '-O']}
        out=[]
        for x in r['cycles']:
            m=x['mode']
            (dual,final),=x['s_epoll']
            meter,=x['collector_cost']
            c=read('r65-cycle-'+m+'.json')
            need(c['boot']==r['boot'] and c['poll_interval_ms']==20 and c['limits']==dict(cpu_usec=180000000,wall_ns=240000000000))
            need(c['total_cpu_usec']==c['cgroup_cpu']['usage_usec']+c['monitor_cpu_usec'])
            if 'r50-access-'+m+'.json' not in z.namelist():
                need(not r['stopped'] and c['kill_issued'] and c['drained'] and c['refusal']=='CPU_BUDGET' and c['total_cpu_usec']>180000000)
                need(meter[0]==-119 and meter[3]==x['q_READ'][0][0] and dual==final==0)
                need(x['r_ROUTES'][0][5]==meter[3] and not x['r_DENY'] and x['q_ORIGIN'][-1][0]<meter[3])
                need(x['collector_refusal']==['R51P_PATH 1 112 0 1 1 1 0 112 0 1 8'])
                sent,recv=[Counter((size,h) for pid,size,h in x['wire'][n]) for n in ('sendto','recvfrom')]
                out.append(dict(mode=m,dual=dual,final=final,events=meter[3],wakes=meter[1],objects='NO_DATA',
                    paired_payloads=sum((sent&recv).values()),unmatched=sum((sent-recv).values())+sum((recv-sent).values()),
                    base_supervisor_ns='NO_DATA',excess_ns='NO_DATA',collector_ns='NO_DATA',cycle_ns='NO_DATA',
                    refusal=c['refusal'],wall_ns=c['elapsed_ns'],cycle_excluding_collector_us=c['total_cpu_usec'],
                    path_rejection='registered route, existing slot, prefix mismatch',terminal_actor='NO_DATA'))
                continue
            need(dual in (0,1) and final==1 and meter[0]==0 and meter[1]>0 and meter[3]>=meter[2]>0)
            acc=read('r50-access-'+m+'.json')
            need(acc['counts']==meter[1:4] and x['q_READ'][0][0]==meter[3] and len(acc['objects'])==len(acc['journal']))
            sup=excess='NO_DATA'
            if 'r65-inner-terminal-'+m+'.json' in z.namelist():
                i=read('r65-inner-terminal-'+m+'.json')
                need(i['boot']==r['boot'] and i['pid']==c['inner_pid'])
                sup=(i['supervisor_cpu_usec']+c['monitor_cpu_usec'])*1000
                excess=max(0,sup+acc['collector_cpu_ns']-5000000000)
            sent,recv=[Counter((size,h) for pid,size,h in x['wire'][n]) for n in ('sendto','recvfrom')]
            matched=sum((sent&recv).values())
            if c['refusal'] is None:need(sent==recv and matched==129 and acc['exit']==0)
            else:need(not r['stopped'] and c['kill_issued'])
            out.append(dict(mode=m,dual=dual,final=final,events=meter[3],wakes=meter[1],objects=len(acc['objects']),
                paired_payloads=matched,unmatched=sum((sent-recv).values())+sum((recv-sent).values()),base_supervisor_ns=sup,
                excess_ns=excess,collector_ns=acc['collector_cpu_ns'],cycle_ns=c['total_cpu_usec']*1000+acc['collector_cpu_ns'],
                refusal=c['refusal'],wall_ns=c['elapsed_ns']))
        return dict(profile=r['diagnostic_profile'],boot=r['boot'],paired=paired,rows=out,closure='HOLD')
rows={f:run(f) for f in sys.argv[1:]}
need(len(rows)==len({x['boot'] for x in rows.values()})==2)
print(json.dumps(rows,sort_keys=True))
