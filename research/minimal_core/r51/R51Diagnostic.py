"""Diagnostic evidence only, never a certification. Retain failed budget and path checks.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import hashlib,sys,zipfile,json,re
from collections import Counter,defaultdict
def require(c,msg):
    if not c:raise ValueError(msg)
def review(file,root,head):
    with zipfile.ZipFile(file) as z:
        require(len(set(z.namelist()))==len(z.namelist()) and z.testzip() is None,'CRC')
        read=lambda n:json.loads(z.read(n+'.json'))
        a=read('resident')
        require(a['stopped'] is True and a['production'] is False and a['head']==head and a['main']==root,'scope')
        require([x['mode'] for x in a['cycles']]==['normal','optimized'],'modes')
        results=[]
        for x in a['cycles']:
            m=x['mode'];raw=z.read('lineage-'+m+'.json')
            require(hashlib.sha256(raw).hexdigest()==x['lineage_sha256'],'lineage')
            d=json.loads(raw);acc=read('r50-access-'+m)
            require(acc==x['r50']['access'] and acc['namespace']==x['private_mount'] and acc['exit']==0,'collector binding')
            paths=d['domain'];born=Counter();live=set();direct=set()
            for _,p,op,k in d['events']:
                h=paths[k]
                if op=='remove':live.discard(h)
                if op in ('open','create','exclusive'):direct.add((h,p))
                if op in ('create','exclusive') and h not in live:
                    born[h]+=1;live.add(h)
            require(len(born)==231 and sum(born.values())==250,'scope')
            seen=defaultdict(set);versions=defaultdict(set);reverse={}
            for h,i,p,mask,n,v in acc['samples']:
                require(h in born and i>0 and str(p) in x['trace']['by_process'] and mask in (1,8,9),'source')
                require(reverse.setdefault(i,h)==h,'alias')
                if v=='-':continue
                require(re.fullmatch('[0-9a-f]{64}',v) and 0<=n<=16777216,'digest')
                if not n:require(v==hashlib.sha256(b'').hexdigest(),'empty')
                seen[h].add(i);versions[i].add((n,v))
            require(all(len(seen[h])<=born[h] for h in born),'extra')
            accessed=set();deleted=0;deleted_only=defaultdict(set)
            for h,p,i,flag,n in acc['events']:
                require(type(flag) is bool and (h,p) in direct and i in seen[h] and n>0,'access membership')
                deleted+=int(flag);deleted_only[h,p].add(flag);accessed.add(h)
            old={f[2]:(f[3],f[4]) for role in ('origin','fresh') for f in x[role]['files']}
            for h,v in d['terminal'].items():
                if v[0]=='file':
                    require(h not in old or old[h]==tuple(v[1:]),'old mismatch')
                    old[h]=tuple(v[1:])
            require(len(accessed-set(old))==171 and len(old)==22 and all(any(v in versions[i] for i in seen[h]) for h,v in old.items()),'snapshot')
            t=read('r65-inner-terminal-'+m);v=read('r65-cycle-'+m)
            sup=t['supervisor_cpu_usec']+v['monitor_cpu_usec'];cp=acc['collector_cpu_ns']
            require(v['total_cpu_usec']==x['cpu'],'CPU identity')
            labels=Counter()
            for h in born:
                g='prior22' if h in old else 'access171' if h in accessed else 'other57'
                labels[g+'_stable']+=len(seen[h])
                labels[g+'_unresolved']+=born[h]-len(seen[h])
                labels[g+'_multiversion']+=sum(len(versions[i])>1 for i in seen[h])
                labels[g+'_only_empty']+=sum(all(n==0 for n,digest in versions[i]) for i in seen[h])
            results.append(dict(mode=m,cycle_us=x['cpu'],supervisor_us=sup,collector_ns=cp,
                extended_ns=sup*1000+cp,extended_budget_pass=sup*1000+cp<=5000000000 and x['cpu']*1000+cp<=180000000000,
                access_groups=len(acc['events']),deleted_groups=deleted,deleted_only_pairs=sum(v=={True} for v in deleted_only.values()),
                prior_no_deletion_gate_pass=not deleted,stable_inodes=len(versions),path_counts_match=all(len(seen[h])==born[h] for h in born),
                unordered_reused_inodes=sum(c for c in born.values() if c>1),groups=dict(labels),
                unstable_samples=sum(s[-1]=='-' for s in acc['samples']),diagnostic_only=True,full_closure='HOLD'))
        return results
if __name__=='__main__':
    for f in sys.argv[3:]:print(json.dumps(review(f,sys.argv[1],sys.argv[2]),sort_keys=True))
