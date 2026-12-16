"""Verify the limited R50 access claim independently of the online summaries.
Expects digest-pinned ZIPs with successful original checks. No mapping of
a notification to a particular open or to any content. Hidetoshi Itakura.
"""
from collections import Counter,defaultdict
from copy import deepcopy
from hashlib import sha256
import json,sys,zipfile

def need(x,why):
    if not x:raise ValueError(why)

def derive(d,row):
    domain=d['domain']
    known=set(d['terminal'])
    for g in ('origin','fresh'):
        known.update(e[2] for e in row[g]['files'])
    live={}; births=Counter();selected=[];parents={}
    for t,p,op,k in d['events']:
        if op=='remove':del live[k]
        elif op=='mkdir':live[k]=None
        elif op in ('create','exclusive'):
            if k not in live:
                births[k]+=1;live[k]=p
            else:need(op=='create' and live[k]==p,'recreate')
        else:
            need(op=='open' and k in live,'kind')
            if live[k] not in (None,p) and domain[k] not in known:
                selected.append([k,p,t])
                parents[k]=live[k]
    need(selected==row['r48b']['events'] and len(selected)==55,'schedule')
    target={(k,p) for k,p,_ in selected}
    need(len(target)==len(parents)==13 and all(births[k]==1 for k,p in target),'single generation')
    need(sorted(Counter((parents[k],p) for k,p,t in selected).values())==[21,34],'pairs')
    return target,domain

def validate(row,target,domain):
    r=row['r50'];a=r['access']
    need(a['namespace']==row['private_mount']!=row['parent_mount'],'namespace')
    need(a['exit']==0 and a['collector_cpu_ns']>0,'collector')
    need(r['universal']==r['contents']=='HOLD','scope')
    need(r['targets']==[list(t) for t in sorted(target)],'targets')
    births=Counter();ops=Counter()
    for stamp,task,op,ret,fds,shared,clo in r['descriptors']:
        need(str(task) in row['trace']['by_process'],'task')
        ops[op]+=1
        if op in ('clone','clone3','fork','vfork'):births[ret]+=1
    need(all(births[p]==1 for k,p in target),'lineage')
    witnesses=[];deleted_only=0;volume=0
    for k,p in sorted(target):
        matches=[e for e in a['events'] if e[0]==domain[k] and e[1]==p]
        need(bool(matches),'missing')
        inos={e[2] for e in matches}
        need(len(inos)==1 and all(type(e[2])==int and e[2]>0 and type(e[4])==int and e[4]>0 for e in matches),'inode')
        witnesses.append([k,p,sorted(inos)])
        deleted_only+=int(all(e[3] for e in matches))
        volume+=sum(e[4] for e in matches)
    need(len({w[2][0] for w in witnesses})==13,'alias')
    need(witnesses==r['witnesses'],'projection')
    return dict(witnesses=len(witnesses),notifications=volume,deleted_only=deleted_only,operations=dict(ops),
        collector_cpu_ns=a['collector_cpu_ns'],worker_cpu_us=row['cpu'])

def negative(row,target,domain):
    k,p=min(target)
    def lost(r):
        ev=r['access']['events']
        ev[:]=[e for e in ev if (e[0],e[1])!=(domain[k],p)]
    def no_parent(r):
        r['descriptors']=[e for e in r['descriptors'] if e[3]!=p]
    cases=[('namespace',lambda r:r['access'].update(namespace='other')),
           ('collector',lambda r:r['access'].update(exit=1)),
           ('scope',lambda r:r.update(universal='PASS')),
           ('targets',lambda r:r['targets'].pop()),
           ('missing',lost),('lineage',no_parent),
           ('inode',lambda r:r['access']['events'].append([domain[k],p,-1,False,1])),
           ('projection',lambda r:r['witnesses'].pop())]
    for error,mut in cases:
        obs=deepcopy(row['r50']);mut(obs)
        try:validate(dict(row,r50=obs),target,domain)
        except ValueError as e:need(str(e)==error,error+' wrong rejection '+str(e))
        else:raise ValueError('accepted '+error)
    return len(cases)

def global_profile(row,d):
    a=row['r50']['access']['events']
    domain=d['domain']
    direct={(domain[k],p) for _,p,op,k in d['events'] if op in ('open','create','exclusive')}
    tasks={int(k) for k in row['trace']['by_process']}
    parent={}
    for _,p,op,child,*_ in row['r50']['descriptors']:
        if op in ('clone','clone3','vfork','fork'):
            need(child in tasks and p in tasks and child not in parent,'parent')
            parent[child]=p
    roots=tasks-set(parent)
    need(len(roots)==1 and len(tasks)==22,'root')
    for tid in tasks:
        seen=set()
        while tid in parent:
            need(tid not in seen,'cycle')
            seen.add(tid)
            tid=parent[tid]
        need(tid in roots,'disconnected')
    mapping=defaultdict(set)
    for h,p,ino,deleted,n in a:
        need((h,p) in direct and p in tasks and not deleted and n>0 and ino>0,'access join')
        mapping[h].add(ino)
    need(all(len(v)==1 for v in mapping.values()) and len({e[2] for e in a})==len(mapping),'access aliases')
    return dict(tasks=len(tasks),parent_edges=len(parent),path_tid_pairs=len({(e[0],e[1]) for e in a}),
                access_paths=len(mapping),access_notifications=sum(e[4] for e in a),
                observation_scope='path and task co-occurrence; no fd or call bijection')
def verify(file,head):
    with zipfile.ZipFile(file) as z:
        need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())),'archive')
        read=lambda n:json.loads(z.read(n+'.json'))
        a=read('resident')
        need(a['stopped'] is True and a['production'] is False and a['head']==head and a['main']=='37ce7a0a32d4ba4cff4b826d4202e1e32b2c9025','identity')
        need([x['mode'] for x in a['cycles']]==['normal','optimized'],'modes')
        results=[]
        for row in a['cycles']:
            m=row['mode'];raw=z.read('lineage-'+m+'.json')
            need(sha256(raw).hexdigest()==row['lineage_sha256'],'digest')
            need(read('r50-access-'+m)==row['r50']['access'],'access')
            target,domain=derive(json.loads(raw),row)
            data=validate(row,target,domain)
            data.update(global_profile(row,json.loads(raw)))
            t=read('r65-inner-terminal-'+m);v=read('r65-cycle-'+m)
            sup=t['supervisor_cpu_usec']+v['monitor_cpu_usec']
            need(0<sup<=5000000 and row['cpu']==v['total_cpu_usec']<=180000000,'budget')
            data.update(mode=m,negative=negative(row,target,domain),supervisor_cpu_us=sup,
                        supervisor_plus_collector_ns=sup*1000+data['collector_cpu_ns'])
            results.append(data)
        return results
if __name__=='__main__':
    for f in sys.argv[2:]:print(json.dumps(verify(f,sys.argv[1]),sort_keys=True))
