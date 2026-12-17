"""Evidence for mount routes, not a complete syscall timeline."""
import json,hashlib,zipfile,copy,sys
def need(x,m):
    if not x:raise ValueError(m)
def verify(x,c,b,a,i,roles,reg,access):
    pid,ppid,tick,ns,mid,dev,ino,ready=reg
    need(x['r_REGISTER']==[reg] and min(reg)>0,'declaration')
    need(b['self_namespaces']==a['self_namespaces'] and b['parent_namespaces']==a['parent_namespaces'],'remount')
    need(a['self_namespaces']['mnt']==i['mount_namespace']==f'mnt:[{ns}]','inner')
    need(pid==c['inner_pid']==b['pid']==a['pid']==i['pid'] and ppid==c['observer_pid']==a['ppid']==b['ppid']==i['ppid'],'parent')
    need(c['observer_mount_namespace']==a['parent_namespaces']['mnt']==x['private_mount']!=x['parent_mount'],'outer')
    need(sum(child==pid for _,child,_ in roles[str(ppid)]['birth'])==1,'edge')
    (outer,owner,no,inner,owner2,ni),=x['r_ROUTES']
    (shell,creator,setup),=x['q_SETUP']
    need(outer==setup!=mid and x['private_mount']==f'mnt:[{owner}]' and ns!=owner and shell!=creator,'setup')
    (count,samples,read_ns),=x['q_READ']
    meter,=x['collector_cost']
    need(meter[3]==count and samples>0 and 0<read_ns<=meter[6],'read')
    pin,=x['r_PIN']
    need(pin[:-1]==reg and ready<=pin[-1] and inner==mid and ns==owner2 and not x['r_DENY'],'pin')
    need(count==no+ni and ni>0,'accounting')
    first=last=last_time=0
    seen={};unknown=other=linked=0
    for idx,obj,root,held,tid,t0,target,t1,observer,mask,sec,nsec in x['q_ORIGIN']:
        now=sec*10**9+nsec
        need(last<idx<=count and last_time<=now and 0<=nsec<10**9,'order')
        last,last_time=idx,now
        need(obj>0 and obj not in seen and observer==owner and held in (inner,outer) and root==outer and mask in (1,8,9),'origin')
        if held==inner and not first:
            need(t0==t1==tick and tid==pid and target==ns and now>=pin[-1],'first')
            first=idx
        if not (t0 and t0==t1 and target):unknown+=1
        elif target!=(ns if held==inner else owner):other+=1
        linked+=str(tid) in roles
        seen[obj]=tid
    need(first>0,'empty')
    bound='NO_DATA'
    if access is not None:
        need(meter[0]==0 and set(seen)==set(map(int,access['objects'])) and access['namespace']==x['private_mount'],'set')
        creators={e[2]:e[1] for e in access['journal']}
        need(len(creators)==len(seen)==len(access['journal']),'birth')
        bound=sum(creators[h]==seen[int(k)] for k,h in access['objects'].items())
    else:need(meter[0]<0,'incomplete')
    return dict(mode=x['mode'],inner_pid=pid,parent=ppid,outer_namespace=owner,inner_namespace=ns,
       outer_mount=outer,inner_mount=mid,outer_events=no,inner_events=ni,first_inner=first,
       registration_to_pin_ns=pin[-1]-ready,observed_objects=len(seen),trace_tid=linked,
       namespace_unavailable=unknown,other_namespace_lookup=other,creator_matches_first_event_tid=bound,
       sampled_reads=samples,sampled_read_ns=read_ns,sampled_batch_other_ns=meter[6]-read_ns,
       event_time_identity='HOLD',full_closure='HOLD')
def run(f):
    with zipfile.ZipFile(f) as z:
        need(not z.testzip() and len(z.namelist())==len(set(z.namelist())),'archive')
        read=lambda k:json.loads(z.read(k+'.json'))
        r=read('resident')
        need(r['head']=='a0d02a77d5f5142088ffe55f7564518b8368d049' and r['main']=='e6a5b589ae42eacca3c22edf954642d5bc7d3405' and r['production'] is False,'root')
        out=[]
        for x in r['cycles']:
            mode=x['mode']
            reg=list(map(int,z.read('r51r-'+mode+'.pin').split()))
            c,b,a,i=[read('r65-'+k+'-'+mode) for k in ('cycle','mount-before','mount-after','inner')]
            need(all(d['boot']==r['boot'] and not d['production_activation'] for d in [c,b,a,i]),'boot')
            name='r50-access-'+mode
            access=read(name) if name+'.json' in z.namelist() else None
            raw=z.read('r51i-roles-'+mode+'.json')
            need(hashlib.sha256(raw).hexdigest()==x['role_digest'],'roles')
            args=c,b,a,i,json.loads(raw)['processes'],reg,access
            row=verify(x,*args)
            for key,j in [('q_READ',0),('q_SETUP',2),('q_ORIGIN',3),('q_ORIGIN',8),('r_REGISTER',2),('r_PIN',4),('r_ROUTES',5)]:
                y=copy.deepcopy(x);y[key][0][j]=0
                try:verify(y,*args)
                except ValueError:pass
                else:raise ValueError('tamper')
            row['rejected']=7
            out.append(row)
        return dict(rows=out,profile=r['diagnostic_profile'],boot=r['boot'])
data={f:run(f) for f in sys.argv[1:]}
need(len(data)==len({r['boot'] for r in data.values()})==2,'independence')
print(json.dumps(data,sort_keys=True))
