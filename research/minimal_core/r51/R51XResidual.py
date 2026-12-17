"""R51P conditional cost decomposition. No change of authority."""
import json,zipfile,sys,statistics
def need(ok):
    if not ok:raise ValueError('scope or arithmetic')
def require_missing(ok,msg):need(ok)
def load(p):
    with zipfile.ZipFile(p) as z:
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['main']=='7307602f9e2adee60407073807814bd4dac6bda6' and r['head']=={'17065912587.zip': '1bae02b83d3050b93d683acfd760473d55d6ee6f', '17066740672.zip': '1bae02b83d3050b93d683acfd760473d55d6ee6f'}[p] and r['production'] is False)
        digest=z.read('control-native').decode().strip()
        need(len(digest)==64 and int(digest,16)>0)
        diff={}
        for name in ['control-diff','control-diff-O']:
            a=json.loads(z.read(name))
            need(a['group_equal']==7 and a['identity_rejections']==2 and a['equal']==1024 and a['rejections']==3)
            diff[name]={}
            for v in 'ST':
                xs=a['ns'][v]
                need(len(xs)==8 and min(xs)>0 and statistics.median(xs)==a['median'][v])
                diff[name][v]=a['median'][v]
        if r['stopped']:
            cur=read('current')
            need(cur['tree']=='b3f4a0b63891b3e1d09a6844edcca24644a1af9d' and cur['main']==r['main'] and cur['harness']==r['head'])
        rows=[]
        for x in r['cycles']:
            need(x['trace']['host_and_fixed']['$TEMP/py-source/lib/python3.12/lib-dynload/_kuu_r51n.so']==digest)
            m=x['mode']
            c=read('r65-cycle-'+m)
            need(c['boot']==r['boot'] and c['mode']==m and c['poll_interval_ms']==20 and c['elapsed_ns']<=240000000000)
            if 'r50-access-'+m+'.json' not in z.namelist():
                require_missing(not r['stopped'] and x['collector_cost'][0][0]<0 and
                    (x['collector_refusal'],c['refusal'],c['total_cpu_usec'],c['kill_issued'],'r65-inner-terminal-'+m+'.json' in z.namelist())==
                    {}.get((p,m)) and 'r50' not in x and x['private_mount']!=x['parent_mount'],'unexpected missing evidence')
                rows.append(dict(mode=m,refusal=c['refusal'],wall_ns=c['elapsed_ns'],cycle_excluding_collector_us=c['total_cpu_usec'],collector_ns='NO_DATA',supervisor_ns='NO_DATA',cycle_ns='NO_DATA'))
                continue
            a=read('r50-access-'+m)
            t=a['collector_cpu_ns']
            need(0<a['emit_cpu_ns']+a['journal_ns']<=t)
            o=c['monitor_cpu_usec']*1000
            y=dict(mode=m,outer_ns=o,collector_ns=t,cycle_ns=c['total_cpu_usec']*1000+t,wall_ns=c['elapsed_ns'],refusal=c['refusal'])
            if c['refusal']=='CPU_BUDGET':
                need(c['kill_issued'] and c['total_cpu_usec']>180000000)
                y['origin_checkpoint']='NO_DATA'
                if 'r36-origin-'+m+'.json' in z.namelist():
                    start=read('r36-origin-'+m)
                    need(start['boot']==r['boot'] and start['mode']==m)
                    partial=start['cpu_ticks']['thread_cpu']
                    need(partial['sample'][0]==partial['waitpid'][0]>0)
                    y['origin_checkpoint']=dict(sample=partial['sample'],waitpid=partial['waitpid'])
                y['collector_other_ns']=t-x['collector_cost'][0][8]-a['emit_cpu_ns']-a['journal_ns']
                need(y['collector_other_ns']>=0)
                y['supervisor_ns']='NO_DATA'
            else:
                need(c['refusal'] is None)
                i=read('r65-inner-terminal-'+m)['supervisor_cpu_usec']*1000
                n,s=read('r37-fresh-'+m)['cpu_ticks']['thread_cpu']['sample']
                need(n>0 and 0<s<=i)
                y.update(inner_ns=i,sample_ns=s,calls=n,supervisor_ns=i+o+t,excluding_sample_ns=i+o+t-s,
                         excess_ns=max(0,i+o+t-5000000000))
                old=read('r36-origin-'+m)['cpu_ticks']['thread_cpu']
                both=read('r37-fresh-'+m)['cpu_ticks']['thread_cpu']
                # Counters are cumulative across the two checkpoints. Partition
                # by observation window, without assigning the cost to a PID.
                def partition(pre,post):
                    count,ns=pre['sample']
                    total,duration=post['sample']
                    wait=pre['waitpid'][2]
                    waits=post['waitpid'][2]
                    need(0<count<total==n and 0<ns<duration==s)
                    need(0<wait<waits and duration+waits<=i)
                    need(count==pre['waitpid'][0] and total==post['waitpid'][0])
                    return [[count,ns,wait],[total-count,duration-ns,waits-wait]]
                windows=partition(old,both)
                import copy
                for name,index in [('sample',0),('sample',1),('waitpid',2)]:
                    changed=copy.deepcopy(old)
                    changed[name][index]=both[name][index]+1
                    try:partition(changed,both)
                    except ValueError:pass
                    else:raise ValueError('decreasing counter accepted')
                meter,=x['collector_cost']
                need(meter[0]==0 and meter[1:4]==a['counts'] and meter[9]==a['emit_cpu_ns'])
                # Sampled poll and batch timers are deliberately outside the sum.
                other=t-meter[8]-meter[9]-a['journal_ns']
                need(other>=0)
                parts=dict(outer=o,inner_sample=s,inner_waitpid=both['waitpid'][2],
                    inner_other=i-s-both['waitpid'][2],content=meter[8],emit=meter[9],
                    journal=a['journal_ns'],collector_other=other)
                need(sum(parts.values())==y['supervisor_ns'] and min(parts.values())>=0)
                y.update(parts_ns=parts,windows_calls_sample_ns_wait_ns=windows,
                         decreasing_counter_rejections=3,guard_live_ns='NO_DATA',
                         unscaled_sample=dict(wakes=meter[4],poll_ns=meter[5],batch_ns=meter[6]))
            rows.append(y)
        need(rows)
        return dict(native=digest,boot=r['boot'],profile=r['diagnostic_profile'],rows=rows,median_ns=diff)
out={p:load(p) for p in sys.argv[1:]}
need(len(out)==len({v['boot'] for v in out.values()})==2)
print(json.dumps(dict(runners=out,profile_match=len({r['profile'] for r in out.values()})==1,
                      grave='HOLD',closure='HOLD'),sort_keys=True))
