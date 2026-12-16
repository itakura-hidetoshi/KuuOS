"""R51 post-run auditor. Inspect only digest-pinned service ZIPs after R50Verify.
No read-time equality or completeness is inferred from an asynchronously sampled FD.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import hashlib,sys,zipfile,json,re
from collections import Counter,defaultdict
from pathlib import Path

def need(ok,key):
    if not ok:raise ValueError(key)

def inspect(row,d,a,sup):
    need(a['namespace']==row['private_mount'] and not a['exit'],'namespace')
    cpu=a['collector_cpu_ns']
    need(type(cpu)==int and cpu>0 and sup*1000+cpu<=5_000_000_000 and row['cpu']*1000+cpu<=180_000_000_000,'budget')
    paths=d['domain']
    opened=defaultdict(set)
    live=set();born=Counter()
    for t,p,op,k in d['events']:
        key=paths[k]
        if op=='remove':live.discard(key)
        if op in ('create','exclusive'):
            if key not in live:born[key]+=1
            live.add(key)
            opened[key].add(p)
    need(len(born)==231 and sum(born.values())==250,'lifetimes')
    old={f[2]:(f[3],f[4]) for g in ['origin','fresh'] for f in row[g]['files']}
    for k,v in d['terminal'].items():
        if v[0]=='file':
            need(k not in old or old[k]==tuple(v[1:]),'snapshot disagreement')
            old[k]=tuple(v[1:])
    need(len(old)==22,'reference')
    access=defaultdict(set);access_pairs=set()
    for h,p,i,deleted,n in a['events']:
        access[h].add(i);access_pairs.add((h,p,i))
    need(len(access)==193 and all(born[h]==1 for h in access) and set(old)<=access.keys(),'baseline')
    samples=defaultdict(set);inos=defaultdict(set);close=set();unstable=Counter()
    inode_path={};versions=defaultdict(set)
    unbound=[]
    for h,i,p,mask,n,digest in a['samples']:
        if h not in born:
            need(re.fullmatch('[a-f0-9]{64}',h) and digest=='-' and mask==8 and str(p) in row['trace']['by_process'] and type(i)==int and i>0 and n>=0,'source')
            unbound.append([h,i,p,mask,n,digest])
            continue
        need(h in born and type(i)==int and i>0 and str(p) in row['trace']['by_process'],'source')
        need(mask in (1,8,9) and type(n)==int and 0<=n<=16777216,'shape')
        need(inode_path.setdefault(i,h)==h,'alias')
        need(h not in access or i in access[h],'access identity')
        if mask&1:need((h,p,i) in access_pairs,'access witness')
        if mask&8:close.add((h,i))
        inos[h].add(i)
        if digest=='-':
            unstable[h]+=1
            continue
        need(re.fullmatch('[0-9a-f]{64}',digest),'digest')
        if n==0:need(digest==hashlib.sha256(b'').hexdigest(),'empty')
        samples[h].add(i)
        versions[h,i].add((n,digest))
    need(all(len(inos[h])<=born[h] for h in born),'cardinality')
    need(all(e[1] not in inode_path for e in unbound),'unbound conflict')
    for h,v in old.items():
        need(any(v in versions[h,i] for i in samples[h]),'prior binding')
    total=Counter()
    for h,n in born.items():
        group='prior22' if h in old else 'access171' if h in access else 'other57'
        total[group+'_lifetimes']+=n
        total[group+'_stable_inodes']+=len(samples[h])
        total[group+'_unseen_or_unstable']+=n-len(samples[h])
        total[group+'_zero_only']+=sum(all(size==0 for size,_ in versions[h,i]) for i in samples[h])
        total[group+'_multiple_versions']+=sum(len(versions[h,i])>1 for i in samples[h])
        total[group+'_single_path_attribution']+=int(n==1 and len(samples[h])==1)
    return dict(mode=row['mode'],unbound=unbound,source_gate='HOLD' if unbound else 'PASS',samples=len(a['samples']),unstable=sum(unstable.values()),hashed_inodes=sum(map(len,samples.values())),
                paths_with_hash=sum(bool(x) for x in samples.values()),closed_inodes=len(close),counts=dict(total),
                collector_ns=cpu,supervisor_ns=sup*1000,extended_ns=sup*1000+cpu,cycle_plus_collector_ns=row['cpu']*1000+cpu,
                content_at_read='HOLD',full_history='HOLD')

def audit(file,head):
    with zipfile.ZipFile(file) as z:
        load=lambda name:json.loads(z.read(name+'.json'))
        a=load('resident')
        need(a['head']==head and a['main']=='822a15228b8fb6923aa01009ea72b4b68e381abb' and a['stopped'] and not a['production'],'pin')
        need(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
        need([x['mode'] for x in a['cycles']]==['normal','optimized'],'cycles')
        results=[]
        for row in a['cycles']:
            m=row['mode']
            d=load('lineage-'+m)
            need(hashlib.sha256(z.read('lineage-'+m+'.json')).hexdigest()==row['lineage_sha256'],'lineage')
            acc=load('r50-access-'+m)
            need(row['r50']['access']==acc,'collector binding')
            sup=load('r65-inner-terminal-'+m)['supervisor_cpu_usec']+load('r65-cycle-'+m)['monitor_cpu_usec']
            result=inspect(row,d,acc,sup)
            s=acc['samples'];ex=s[0]
            tests=[('namespace',dict(namespace='other')),('budget',dict(collector_cpu_ns=5000000001)),
              ('source',dict(samples=[['missing']+ex[1:]]+s)),('shape',dict(samples=[ex[:3]+[0]+ex[4:]]+s)),
              ('prior binding',dict(samples=[])),('digest',dict(samples=[ex[:-1]+['x']]+s))]
            for why,patch in tests:
                try:inspect(row,d,dict(acc,**patch),sup)
                except ValueError as e:need(str(e)==why,'unexpected '+str(e))
                else:raise ValueError('accepted '+why)
            result['mutations']=len(tests)
            results.append(result)
        return results
if __name__=='__main__':
    for f in sys.argv[2:]:
        print(json.dumps(audit(f,sys.argv[1]),sort_keys=True))
