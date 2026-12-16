"""R51Q secondary audit: numeric joins only. Child /tmp ID is absent from live receipts."""
import json,zipfile,sys,hashlib,os,subprocess
from pathlib import Path
def need(ok):
    if not ok:raise ValueError('namespace relation')
def join(f):
    with zipfile.ZipFile(f) as z:
        need(z.testzip() is None and len(z.namelist())==len(set(z.namelist())))
        def read(n):return json.loads(z.read(n+'.json'))
        r=read('resident')
        need(r['head']=='eb7bf886d217032db8697efa9901e0aa2705a48b' and r['main']=='b999f5ac604b0d6789c19e047d57604cbcb88818' and not r['stopped'])
        x,=r['cycles']
        need(x['mode']=='normal')
        c,b,a,i=[read('r65-'+k+'-normal') for k in ('cycle','mount-before','mount-after','inner')]
        need(all(t['boot']==r['boot'] and t['production_activation'] is False for t in [c,b,a,i]))
        seq,ino,mid,held,tid,t0,ns,t1,observer,mask,sec,nsec=x['q_ORIGIN'][0]
        need(seq==len(x['q_ORIGIN'])==1 and mask==8 and t0==t1>0 and mid!=held and ns!=observer)
        need(x['q_SETUP'][0][2]==mid and x['collector_cost'][0][0]<0 and x['q_READ'][0][0]==1)
        need(b['self_namespaces']==a['self_namespaces'] and b['parent_namespaces']==a['parent_namespaces'])
        need(f'mnt:[{ns}]'==i['mount_namespace']==a['self_namespaces']['mnt'])
        need(f'mnt:[{observer}]'==x['private_mount']==c['observer_mount_namespace']==a['parent_namespaces']['mnt'])
        need(tid==i['pid']==a['pid']==b['pid']==c['inner_pid'])
        need(i['ppid']==a['ppid']==b['ppid']==c['observer_pid'])
        need(a['root_inode']==i['root_inode']==b['expected_outer_inode'] and a['new_cgroup2_mount'] and a['old_mount_detached'])
        return dict(boot=r['boot'],inner=tid,parent=i['ppid'],outer_ns=observer,inner_ns=ns,outer_mid=mid,event_mid=held,
            inner_tmp_mid='NO_DATA',foreign_mount_creator='NO_DATA',closure='HOLD')
def mid(fd):
    return int(next(x.split()[1] for x in Path('/proc/self/fdinfo/'+str(fd)).read_text().splitlines() if x.startswith('mnt_id:')))
def ns():return os.stat('/proc/self/ns/mnt').st_ino
def tmp():return int(next(x.split()[0] for x in Path('/proc/self/mountinfo').read_text().splitlines() if x.split()[4]=='/tmp'))
if sys.argv[1]=='child':
    fd=int(sys.argv[2])
    with open('/tmp/control','rb') as f:
        need(os.path.samestat(os.fstat(fd),os.fstat(f.fileno())))
        print(json.dumps([ns(),mid(fd),mid(f.fileno()),tmp()]))
elif sys.argv[1]=='control':
    need(ns()!=os.stat('/proc/1/ns/mnt').st_ino)
    subprocess.run(['/usr/bin/mount','-n','-t','tmpfs','-o','size=8M,nodev,noexec,nosuid','tmpfs','/tmp'],check=True)
    with open('/tmp/control','xb') as f:
        fd=f.fileno()
        def run(prefix):
            return json.loads(subprocess.check_output(prefix+[sys.executable,'-I','-B',__file__,'child',str(fd)],pass_fds=(fd,)))
        same=run([])
        other=run(['/usr/bin/unshare','--mount','--cgroup','--net','--propagation','private','--'])
        need(same==[ns(),tmp(),tmp(),tmp()] and other[0]!=ns() and other[1]==tmp()!=other[2] and other[2]==other[3])
        print(json.dumps(dict(same=same,nested=other,same_inode=True,live_equivalence='HOLD')))
else:
    rows=[join(f) for f in sys.argv[1:]]
    need(len(set(r['boot'] for r in rows))==len(rows)==2)
    print(json.dumps(rows,sort_keys=True))
