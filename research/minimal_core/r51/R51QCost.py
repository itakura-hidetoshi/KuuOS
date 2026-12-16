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
G="df4f236c58f2d590491c908f4cf354a89cc3d660"
G2="27ab1beaac7190d50e072dfb291e9b867c3f571b"
ROOT2="b999f5ac604b0d6789c19e047d57604cbcb88818"
H="eb7bf886d217032db8697efa9901e0aa2705a48b"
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
def profile(record,boot,driver):
    p=record['r51f']
    check(record['boot']==boot and p['pid']==record['pid'] and record['driver']==driver,'worker')
    check(p['ticks']==sum(r[-1] for r in p['leaves'])>0 and p['period_us']==25000 and p['cpu_ns']>0,'ticks')
    hits=Counter()
    for file,fn,line,site,n in p['leaves']:
        hits[file+' '+fn]+=n
    return dict(cpu_ns=p['cpu_ns'],ticks=p['ticks'],top=hits.most_common(12),frames=p['frames'][:15])
def paired(x):
    g=x['r51g'];dec=x['decoded']
    check(g['mutable_aliases_allowed'] is False and dec['replayed'] is True,'isolation')
    check(type(x['waited_children_us']) is int and x['waited_children_us']>=0,'child')
    check(0<g['entries']==len(g['pairs'])<=dec['entries']<=128 and 0<g['estimate']<=16777216,'entries')
    check(0<g['fast_hits']<=g['all_hits']==dec['hits'] and sum(t[0] for t in g['pairs'])==g['fast_hits'],'hits')
    for hits,size,n in g['pairs']:
        check(all(type(k) is int for k in (hits,size,n)) and hits>=0 and size>=512,'domain')
        check(n==min(128,max(2,131072//size)),'pair count')
    blocks=g['abba_ns']
    check(len(blocks)==4 and all(type(t)==int and t>0 for t in blocks),'timing')
    old=blocks[0]+blocks[3];new=blocks[1]+blocks[2]
    check(old+new<=x['r51f']['cpu_ns'],'window')
    return dict(entries=g['entries'],fast=g['fast_hits'],hits=dec['hits'],estimate=g['estimate'],
        paired_baseline_ns=old,paired_candidate_ns=new,abba_ns=blocks,operations_per_method=12*sum(t[2] for t in g['pairs']))
def unresolved_g(x):
    g=x['r51g']
    check(len(g['pairs'])==g['entries'] and sum(t[0] for t in g['pairs'])==g['fast_hits'],'old hits')
    zero=sum(min(t[-2:])==0 for t in g['pairs'])
    check(zero and all(min(t[-2:])>=0 for t in g['pairs']),'old resolution')
    return dict(unresolved=zero,entries=g['entries'],speed='HOLD')
def tamper(x):
    tests=[('child',lambda a:a.update(waited_children_us=-1)),
        ('hits',lambda a:a['r51g'].update(fast_hits=0)),
        ('entries',lambda a:a['r51g'].update(estimate=16777217)),
        ('isolation',lambda a:a['r51g'].update(mutable_aliases_allowed=True)),
        ('domain',lambda a:a['r51g']['pairs'][0].__setitem__(1,-1)),
        ('timing',lambda a:a['r51g']['abba_ns'].__setitem__(0,0)),
        ('window',lambda a:a['r51g']['abba_ns'].__setitem__(0,10**18)),
        ('pair count',lambda a:a['r51g']['pairs'][0].__setitem__(2,1))]
    for why,edit in tests:
        y=deepcopy(x);edit(y)
        try:paired(y)
        except ValueError as e:check(str(e)==why,'unexpected')
        else:raise ValueError('mutation')
    return len(tests)
def report(f):
    H={'17050525487.zip': 'eb7bf886d217032db8697efa9901e0aa2705a48b', '17050097291.zip': 'eb7bf886d217032db8697efa9901e0aa2705a48b'}[f]
    with zipfile.ZipFile(f) as z:
        check(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
        def read(k):return json.loads(z.read(k+'.json'))
        r=read('resident')
        expected=PREV.get(f,F if f in ('16980353595.zip','16980139498.zip') else G if f=='16982775767.zip' else G2 if f in ('16982607627.zip','16982308604.zip') else H)
        check(r['main']==(ROOT2 if expected==H else "17a5c477b5875279f765ec75b4cc42fe840cce36" if expected==G2 else ROOT) and r['head']==expected and r['production'] is False,'root')
        if expected==H:
            check(z.read('control-wait')==z.read('control-wait-O'),'wait control')
            check(json.loads(z.read('control-wait'))==dict(nonblocking=True,status=7,reap=True,restored=True,accounted=True),'wait fixture')
        if expected in (G2,H):
            check(z.read('control-stress')==z.read('control-stress-O'),'stress')
            check(json.loads(z.read('control-stress'))==dict(cases=160,containers=4382,mutation_rounds=320,planned=128,uncached=32,
                fingerprint="b30f9f2c6b9d548e117b1f1a133dc5427310e40fc32f18154a590eccf0c07559"),'stress fixture')
        if expected in (G,G2,H):
            check(z.read('control-normal')==z.read('control-optimized'),'control delta')
            check(json.loads(z.read('control-normal'))==dict(depth=True,duplicate=True,fast=265,invalid=3,mutations=144,plans=25,thread=True),'fixture')
        rows=[]
        for row in r['cycles']:
            m=row['mode'];c=read('r65-cycle-'+m)
            check(c['boot']==r['boot'] and c['mode']==m and c['production_activation'] is False,'binding')
            b=split(c);b.update(mode=m,rejected=mutations(c))
            if 'r50-access-'+m+'.json' not in z.namelist():
                check(not r['stopped'] and row['collector_cost'][0][0]<0 and
                    (row['collector_refusal'],c['refusal'],c['total_cpu_usec'],c['kill_issued'],'r65-inner-terminal-'+m+'.json' in z.namelist())==
                    {('17050525487.zip', 'normal'): (['R51P_PATH 1 23 0 0 0 1 0 23 1 1 8'], 'CPU_BUDGET', 180047163, True, False), ('17050097291.zip', 'normal'): (['R51P_PATH 1 23 0 0 0 1 0 23 1 1 8'], None, 168854316, False, True)}.get((f,m)) and 'r50' not in row and row['private_mount']!=row['parent_mount'],'unexpected missing evidence')
                b.update(collector_ns='NO_DATA',inclusive_ns='NO_DATA')
            else:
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
                if r['head']==G:
                    b[kind]=profile(x,r['boot'],'532664b62586d52983fe72db08589ea965a2eafb')
                    b[kind]['invalid_timing']=unresolved_g(x)
                elif r['head'] in (G2,H):
                    b[kind]=profile(x,r['boot'],'4be9f52276d6725b45c43677140e7d0c809b2223' if expected==H else '97a7dd507b80d05b320b768cfaffe835a71620d2')
                    b[kind]['paired']=paired(x)
                    b[kind]['mutations']=tamper(x)
                    b[kind]['waited_children_us']=x['waited_children_us']
                elif r['head']==F:b[kind]=profile(x,r['boot'],'6e6e07a615d63391fadac33f1b2eb5825b8c12c0')
                else:check(x['driver']=='fd5faee12b05dc44afdb4a15b07f30ba9e8bdc12','driver')
                body={k:v for k,v in x.items() if k not in ('pid','boot','driver','r51f','r51g','waited_children_us','wait4')}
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
        if kind=='fresh' and not digests:
            check(len(data)==2 and all(not v['stopped'] and len(v['rows'])==1 and v['rows'][0]['mode']=='normal' and v['rows'][0]['total_us']>180000000 for v in data.values()),'incomplete')
            for v in data.values():v['fresh_comparison']='NO_DATA'
            continue
        check(len(digests)==1,'reuse delta '+kind)
    print(json.dumps(data,sort_keys=True))
