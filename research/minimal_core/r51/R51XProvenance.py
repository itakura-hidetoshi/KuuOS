"""Scope: rejection lookup, not event-time PID attribution."""
import hashlib,sys,json,zipfile,statistics,copy
def need(ok):
    if not ok:raise ValueError('provenance')
def terminal(x,roles):
    meter,=x['collector_cost']
    if meter[0]==0:
        need(x['u_end']==[] and not x['collector_refusal'])
        return dict(rejection='NOT_OBSERVED')
    row,=x['u_end']
    need(len(row)==17 and all(type(k)==int for k in row))
    code,n,count,pid,a,ns,b,mask,ok,ino,mid,links,final,ready,bits,t,u=row
    need(code==meter[0]==-119 and n==count==meter[3]==x['q_READ'][0][0])
    need(pid>0 and mask==int(x['collector_refusal'][0].split()[-1]) and ok==1 and ino>0 and links in (0,1))
    need(ready in (0,1) and (ready==0)==(bits==0) and final==x['s_epoll'][0][1] and final in (0,1))
    outer,owner,no,inner,target,ni=x['r_ROUTES'][0]
    need(no+ni==n and no==0 and mid==inner!=outer and x['r_DENY']==[])
    first,=[v for v in x['q_ORIGIN'] if v[1]==ino]
    need(first[0]<n and first[3]==mid and first[-2]*10**9+first[-1]<=t<=u and t>=x['r_PIN'][0][-1])
    stable=a==b>0 and ns>0
    return dict(raw=row,first_object_event=first,lookup='STABLE_BRACKET' if stable else 'NO_DATA',
                same_observed_generation=(first[4]==pid and a==first[5]==first[7]) if stable and first[5]==first[7]>0 else 'NO_DATA',
                lookup_matches_inner=(ns==target) if stable else 'NO_DATA',
                numeric_tid_in_trace=str(pid) in roles,exit_ready_at_poll=bool(bits&1),
                lookup_interval_ns=u-t,event_time_actor='HOLD',kill_order='NO_DATA')
def audit(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()))
        read=lambda k:json.loads(z.read(k))
        r=read('resident.json')
        need(r['head']=='1bae02b83d3050b93d683acfd760473d55d6ee6f' and r['main']=='7307602f9e2adee60407073807814bd4dac6bda6' and not r['production'])
        bench={};scan={};guard={};copies={}
        for opt in ('','-O'):
            copytest=read('control-copy'+opt)
            need([row[0] for row in copytest['rows']]==[1,8,64])
            need((copytest['equal'],copytest['mutated'],copytest['rejected'],copytest['order'])==(384,384,6,'ABBABAAB'))
            need(all(len(v)==8 and all(type(t)==int and t>0 for t in v) for _,v in copytest['rows']))
            copies[opt or 'normal']=[[statistics.median(t for k,t in zip(copytest['order'],v) if k==n) for n in 'AB'] for _,v in copytest['rows']]
            need(read('control-stress'+opt)==dict(cases=160,mutation_rounds=320,containers=4382,planned=128,uncached=32,fingerprint='b30f9f2c6b9d548e117b1f1a133dc5427310e40fc32f18154a590eccf0c07559'))
            test=read('control-guard'+opt)
            need((test['equal'],test['refused'],test['block'],test['order'])==(1536,6,4096,'ABBABAAB'))
            need(len(test['ns'])==3 and all(len(x)==8 and all(type(t)==int and t>0 for t in x) for x in test['ns']))
            guard[opt or 'normal']=[[statistics.median(t for k,t in zip(test['order'],x) if k==n) for n in 'AB'] for x in test['ns']]
            q=read('control-scan'+opt)
            need((q['equal'],q['rejected'],q['fallback'],q['order'],q['block'])==(257,2,1,'ABBABAAB',512))
            need(len(q['ns'])==8 and min(q['ns'])>0)
            scan[opt or 'normal']=[statistics.median(v for k,v in zip(q['order'],q['ns']) if k==n) for n in 'AB']
            d=read('control-keys'+opt)
            need(d['exact']==448 and d['cycle_refused'] and d['oracle']==dict(typed_distinctions=9,unsupported_refused=6,alias_independent=True,protocol=4,keys_never_unpickled=True))
            need(len(d['times'])==3)
            bench[opt or 'normal']=[]
            for q in d['times']:
                need(q['order']=='ABBABAAB' and len(q['cpu_ns'])==8 and min(q['cpu_ns'])>0)
                bench[opt or 'normal'].append([statistics.median(v for k,v in zip(q['order'],q['cpu_ns']) if k==n) for n in 'AB'])
        out=[]
        for x in r['cycles']:
            raw=z.read('r51i-roles-'+x['mode']+'.json')
            need(hashlib.sha256(raw).hexdigest()==x['role_digest'])
            roles=json.loads(raw)['processes']
            one=terminal(x,roles)
            if x['u_end']:
                for idx in [0,1,2,3,7,8,9,10,12,13,15,16]:
                    y=copy.deepcopy(x);y['u_end'][0][idx]=-999
                    try:terminal(y,roles)
                    except ValueError:pass
                    else:raise ValueError('mutation')
                one['tamper_rejections']=12
            out.append(one)
        return dict(boot=r['boot'],benchmark_ns=bench,scan_ns=scan,guard_ns=guard,copy_ns=copies,rows=out,grave='HOLD')
reports={p:audit(p) for p in sys.argv[1:]}
need(len(reports)==len({v['boot'] for v in reports.values()})==2)
print(json.dumps(reports,sort_keys=True))
