"""Partial join. An event TID does not prove identity at notification generation."""
from pathlib import Path
import sys,json,zipfile,hashlib,copy
def need(ok,reason):
    if not ok:raise ValueError(reason)
def join(x,r,a):
    (shell,launcher,mid),=x['q_SETUP']
    need(shell>0 and launcher>0 and shell!=launcher and mid>0,'launcher')
    (count,samples,ns),=x['q_READ']
    meter,=x['collector_cost']
    need(count==meter[3] and 0<samples and 0<ns<=meter[6],'read')
    owner=int(x['private_mount'][5:-1])
    need(x['private_mount']==f'mnt:[{owner}]' and x['parent_mount']!=x['private_mount'],'namespace')
    roles=r['processes']
    parents={child:int(tid) for tid,q in roles.items() for _,child,_ in q['birth']}
    prev=stamp=stable=unknown=edges=0
    mismatch=[];seen={}
    for idx,ino,root,held,tid,t0,target,t1,observer,mask,sec,nsec in x['q_ORIGIN']:
        now=10**9*sec+nsec
        need(prev<idx<=count and stamp<=now and 0<=nsec<10**9,'order')
        prev=idx;stamp=now
        need(ino>0 and root==mid and observer==owner and mask in (1,8,9) and tid>0,'binding')
        known=bool(t0 and t0==t1 and target)
        edges+=tid in parents
        stable+=known and target==owner
        unknown+=not known
        if root!=held:
            need(idx==count and meter[0]<0 and a is None and not mismatch,'admission')
            mismatch.append(dict(sequence=idx,inode=ino,held=held,tid=tid,parent=parents.get(tid,'NO_DATA'),
                in_trace=str(tid) in roles,task_ns=target if known else 'NO_DATA',tick=t0 if known else 'NO_DATA',
                mask=mask,creator='NO_DATA',previous=seen.get(ino,'NO_DATA')))
        else:
            need(ino not in seen,'duplicate')
            seen[ino]=[idx,tid]
    need(seen or mismatch,'empty')
    bound='NO_DATA'
    if a is not None:
        need(set(seen)==set(map(int,a['objects'])) and a['namespace']==x['private_mount'],'inode set')
        creators={ev[2]:ev[1] for ev in a['journal']}
        need(len(creators)==len(a['journal'])==len(seen),'birth')
        bound=sum(creators[token]==seen[int(i)][1] for i,token in a['objects'].items())
    return dict(mode=x['mode'],launcher=launcher,shell=shell,mount=mid,namespace=owner,notifications=count,
        observations=len(x['q_ORIGIN']),same_namespace_at_lookup=stable,no_data=unknown,
        other_namespace_at_lookup=len(x['q_ORIGIN'])-stable-unknown,trace_parent_edges=edges,
        creator_matches_first_event_tid=bound,foreign=mismatch,read_samples=samples,
        sampled_read_ns=ns,sampled_batch_other_ns=meter[6]-ns,closure='HOLD')
def audit(p):
    with zipfile.ZipFile(p) as z:
        read=lambda n:json.loads(z.read(n+'.json'))
        data=read('resident')
        need(data['head']=='eb7bf886d217032db8697efa9901e0aa2705a48b' and data['main']=='b999f5ac604b0d6789c19e047d57604cbcb88818' and not data['production'],'pins')
        out=[]
        for x in data['cycles']:
            m=x['mode']
            raw=z.read('r51i-roles-'+m+'.json')
            need(hashlib.sha256(raw).hexdigest()==x['role_digest'],'roles')
            roles=json.loads(raw)
            k='r50-access-'+m
            a=read(k) if k+'.json' in z.namelist() else None
            row=join(x,roles,a)
            cycle=read('r65-cycle-'+m)
            need(cycle['observer_mount_namespace']==x['private_mount'] and cycle['boot']==data['boot'],'supervisor')
            foreign,=row['foreign']
            need(foreign['tid']==cycle['inner_pid'] and foreign['parent']==cycle['observer_pid'] and
                 foreign['task_ns'] not in ('NO_DATA',row['namespace']) and foreign['sequence']==1,'inner')
            row['inner_tid_match']=True
            row['monitor_us']=cycle['monitor_cpu_usec']
            row['inner_us']='NO_DATA'
            if 'r65-inner-terminal-'+m+'.json' in z.namelist():
                inner=read('r65-inner-terminal-'+m)
                need(inner['pid']==cycle['inner_pid'] and inner['boot']==data['boot'],'terminal')
                row['inner_us']=inner['supervisor_cpu_usec']
            for key,i in [('q_READ',0),('q_SETUP',2),('q_ORIGIN',8),('q_ORIGIN',0)]:
                y=copy.deepcopy(x);y[key][0][i]=0
                try:join(y,roles,a)
                except ValueError:pass
                else:raise ValueError('tamper')
            row['rejected']=4
            out.append(row)
        return dict(rows=out,boot=data['boot'],profile=data['diagnostic_profile'])
out={p:audit(p) for p in sys.argv[1:]}
need(len({r['boot'] for r in out.values()})==len(out)==2,'distinct')
print(json.dumps(out,sort_keys=True))
