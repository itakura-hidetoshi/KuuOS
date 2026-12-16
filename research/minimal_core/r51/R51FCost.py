"""CPU decomposition on digest-pinned R51 evidence, including killed cycles.
Last observed child counters are lower bounds. Unobserved tails stay in
the residual. Never add nested workers twice. No execution authority.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import sys,zipfile,json,hashlib
from collections import Counter
from copy import deepcopy
ROOT="37ce7a0a32d4ba4cff4b826d4202e1e32b2c9025"
F="871a5e1b714059056db91fd7f3251833aea6a6be"
PREV={'16979043857.zip':'5381c40ad8971bdf1dc52ebfe19fb147e9ebc179',
      '16979019952.zip':'5381c40ad8971bdf1dc52ebfe19fb147e9ebc179',
      '16980310086.zip':'8442e513c78d91a440014605cb7b1319f04ff8da',
      '16977917732.zip':'fc42afa04e09790a458175aec997cc06bb07a969'}
def check(ok,why):
    if not ok:raise ValueError(why)
def split(c):
    check(c['limits']==dict(cpu_usec=180000000,wall_ns=240000000000) and c['drained'] is True,'limits')
    check(c['cpu_after']==c['cgroup_cpu'] and not any(c['cpu_before'].values()),'boundary')
    total=c['total_cpu_usec'];monitor=c['monitor_cpu_usec'];cg=c['cgroup_cpu']['usage_usec']
    check(cg+monitor==total and 0<monitor<total,'sum')
    check((c['refusal']=='CPU_BUDGET' and total>180000000 and c['kill_issued']) or
          (c['refusal'] is None and total<=180000000 and not c['kill_issued']),'decision')
    last={};prev=None;stamp=-1;usage=mon=0
    for s in c['samples']:
        check(stamp<s['sample_ns'] and usage<=s['cgroup_cpu']['usage_usec']<=cg and mon<=s['monitor_cpu_usec']<=monitor,'monotonicity')
        stamp=s['sample_ns'];usage=s['cgroup_cpu']['usage_usec'];mon=s['monitor_cpu_usec']
        check(usage+mon==s['total_cpu_usec'],'sample sum')
        groups=s['descendant_groups']
        check(len(groups)<=1,'overlap')
        if not groups:prev=None
        for name,v in groups.items():
            check(name.startswith('kuuos-r37-') and v['inode']>0,'scope')
            key=(name,v['inode'])
            check(key==prev or all(k[0]!=name and k[1]!=v['inode'] for k in last),'identity')
            y=v['cpu']['usage_usec']
            check(y>=last.get(key,0),'child counter')
            last[key]=y;prev=key
    check(1<=len(last)<=2 and sum(last.values())<=cg,'partition')
    return dict(samples=len(c['samples']),child_lower_us=list(last.values()),outer_and_tails_us=cg-sum(last.values()),
        monitor_us=monitor,total_us=total,refusal=c['refusal'],system_us=c['cgroup_cpu']['system_usec'])
def mutations(c):
    edits=[('sum',lambda x:x.update(total_cpu_usec=0)),
           ('limits',lambda x:x['limits'].update(cpu_usec=181000000)),
           ('limits',lambda x:x.update(drained=False)),
           ('boundary',lambda x:x['cpu_before'].update(usage_usec=1)),
           ('decision',lambda x:x.update(refusal='unexpected')),
           ('sample sum',lambda x:x['samples'][0].update(total_cpu_usec=-1)),
           ('monotonicity',lambda x:x['samples'][1].update(sample_ns=x['samples'][0]['sample_ns'])),
           ('scope',lambda x:next(v for s in x['samples'] for v in s['descendant_groups'].values()).update(inode=0))]
    for key,edit in edits:
        x=deepcopy(c);edit(x)
        try:split(x)
        except ValueError as e:check(str(e)==key,'unexpected '+str(e))
        else:raise ValueError('accepted '+key)
    return len(edits)
def profile(record,boot):
    p=record['r51f']
    check(record['boot']==boot and p['pid']==record['pid'] and record['driver']=='6e6e07a615d63391fadac33f1b2eb5825b8c12c0','worker')
    check(p['ticks']==sum(r[-1] for r in p['leaves'])>0 and p['period_us']==25000 and p['cpu_ns']>0,'ticks')
    hits=Counter()
    for file,fn,line,site,n in p['leaves']:
        hits[file+' '+fn]+=n
    return dict(cpu_ns=p['cpu_ns'],ticks=p['ticks'],top=hits.most_common(12),frames=p['frames'][:15])
def report(f):
    with zipfile.ZipFile(f) as z:
        check(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
        def read(k):return json.loads(z.read(k+'.json'))
        r=read('resident')
        check(r['main']==ROOT and r['head']==PREV.get(f,F) and r['production'] is False,'root')
        rows=[]
        for row in r['cycles']:
            m=row['mode'];c=read('r65-cycle-'+m)
            check(c['boot']==r['boot'] and c['mode']==m and c['production_activation'] is False,'binding')
            b=split(c);b.update(mode=m,rejected=mutations(c))
            a=read('r50-access-'+m)
            check(a['namespace']==row['private_mount']!=row['parent_mount'],'mount')
            if 'r50' in row:check(a==row['r50']['access'],'access')
            ns=a['collector_cpu_ns'];b.update(collector_ns=ns,inclusive_ns=1000*b['total_us']+ns)
            if 'r65-inner-terminal-'+m+'.json' in z.namelist():
                t=read('r65-inner-terminal-'+m)
                check(t['boot']==r['boot'] and t['pid']==c['inner_pid'],'supervisor')
                b['supervisor_us']=t['supervisor_cpu_usec']+b['monitor_us']
                b['extended_supervisor_ns']=1000*b['supervisor_us']+ns
            b['reuse']={}
            for kind in ('old','fresh'):
                key='reuse-'+kind+'-'+m
                if key+'.json' not in z.namelist():continue
                x=read(key)
                check(x['boot']==r['boot'] and str(x['pid']) in row['trace']['by_process'],'pid')
                if r['head']==F:b[kind]=profile(x,r['boot'])
                else:check(x['driver']=='fd5faee12b05dc44afdb4a15b07f30ba9e8bdc12','driver')
                body={k:v for k,v in x.items() if k not in ('pid','boot','driver','r51f')}
                check(set(body)=={'decoded','digests','encoders','products','shared_seal','typed_seal'},'metrics')
                b['reuse'][kind]=hashlib.sha256(json.dumps(body,sort_keys=True).encode()).hexdigest()
            rows.append(b)
        check([x['mode'] for x in rows] in (['normal'],['normal','optimized']),'coverage')
        return dict(head=r['head'],boot=r['boot'],stopped=r['stopped'],rows=rows,closure='HOLD')
if __name__=='__main__':
    data={f:report(f) for f in sys.argv[1:]}
    check(len({v['boot'] for v in data.values()})==len(data),'distinct')
    for kind in ('old','fresh'):
        digests={row['reuse'][kind] for v in data.values() for row in v['rows'] if kind in row['reuse']}
        check(len(digests)==1,'reuse delta '+kind)
    print(json.dumps(data,sort_keys=True))
