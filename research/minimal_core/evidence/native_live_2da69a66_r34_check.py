"""R34 additional trace audit. Requires separately checked cycle, runner and resource receipts.
Usage: python3 -B boundary34.py <verified R31 ZIP> <R34 ZIP> ...
Copyright Hidetoshi Itakura / 板倉英俊
"""
import copy, hashlib, json, re, sys, zipfile
from pathlib import Path

def require(ok,key):
    if not ok:
        raise ValueError(key)

def read(path):
    with zipfile.ZipFile(path) as z:
        require(z.testzip() is None and len(set(z.namelist()))==len(z.namelist()),'archive')
        return json.loads(z.read('resident.json'))

def sig(x):
    return hashlib.sha256(json.dumps(x,sort_keys=True,separators=(',',':')).encode()).hexdigest()

def check(x,ref):
    t=x['trace']
    require(x['mode']==ref['mode'] and x['opened']==ref['opened'] and len(x['opened'])==2012,'inputs')
    require(t['host_and_fixed']==dict(ref['trace']['host_and_fixed'],**{'$TEMP/driver.py':'12a637537c6e939a1d1942ccd7c9a5f74b968a92c490e558fcf47ea6322383c2'}) and len(t['host_and_fixed'])==210,'platform')
    require(t['unknown']==[] and not t['unparsed'] and t['pinned_open_count']==2012 and t['inputs_digest']==sig(x['opened']),'trace')
    require(x['private_mount']!=x['parent_mount'] and re.fullmatch(r'mnt:\[\d+\]',x['private_mount']),'namespace')
    require(x['ipc']=={k+':AF_UNIX':n for k,n in [('accept4',65),('bind',3),('connect',65),('socket',73),('socketpair',16)]},'ipc')
    require(t['counts']['temporary']==101918 and t['counts']['evidence']==9267 and len(t['extras']['temporary'])==304,'transient')
    require(t['extras']['directory']==['$TEMP/current-root','$TEMP/r64-evidence','/proc'],'directory')
    keys=['/etc/'+k for k in ['gitconfig','ld.so.cache','locale.alias','nsswitch.conf','passwd','ssl/openssl.cnf']]
    keys+=['$REPO/.git/config','$REPO/.git/worktrees/r65-r2-fixed/HEAD','$REPO/.git/worktrees/r65-r2-fixed/commondir']
    require(x['metadata']==sorted(keys),'metadata')
    keys.append('$TEMP/current-root/.git')
    require(all(x['before'][k]==x['after'][k] and re.fullmatch('[0-9a-f]{64}',x['before'][k]) for k in keys),'drift')
    paths=set(x['virtual'])
    expected={'/dev/null','/dev/urandom','/proc/filesystems','/proc/sys/kernel/random/boot_id','/sys/fs/cgroup','/sys/fs/cgroup/cpu.stat'}
    expected.update('/proc/PID/'+k for k in ('cgroup','cmdline','fd','mountinfo','stat','status'))
    expected.update('/sys/fs/cgroup/GROUP/'+k for k in ('cgroup.events','cgroup.kill','cgroup.procs','cpu.stat'))
    dynamic=paths-expected
    require(expected<=paths and len(dynamic)==2 and sum(bool(re.fullmatch('/sys/fs/cgroup/kuuos-r65-[0-9a-f]{32}',k)) for k in dynamic)==1 and sum(bool(re.fullmatch('/sys/devices/[^.]+.*?/block/[^/]+/[^/]+|/sys/devices/[^/]+/.*/nvme/nvme[0-9]+/nvme[0-9]+n[0-9]+/nvme[0-9]+n[0-9]+p[0-9]+',k)) for k in dynamic)==1,'virtual')
    for prefix in ['proc','sys','dev']:
        require(sum(v for k,v in x['virtual'].items() if k.startswith('/'+prefix+'/'))==t['counts'][prefix],'counts')
    return sig({k:x['before'][k] for k in keys})

def test(x,ref):
    for key,edit in [('ipc',lambda y:y['ipc'].update({'socket:AF_INET':1})),('virtual',lambda y:y['virtual'].update({'/proc/new':1})),('namespace',lambda y:y.update(private_mount=y['parent_mount'])),('drift',lambda y:y['after'].update({'/etc/passwd':'0'*64})),('platform',lambda y:y['trace']['host_and_fixed'].popitem()),('inputs',lambda y:y['opened'].popitem()),('metadata',lambda y:y['metadata'].pop()),('transient',lambda y:y['trace']['counts'].update(temporary=0)),('counts',lambda y:y['virtual'].update({'/dev/null':-1}))]:
        y=copy.deepcopy(x)
        edit(y)
        try: check(y,ref)
        except ValueError as e:
            require(str(e)==key,'unexpected failure')
        else: raise ValueError('mutation accepted '+key)

if __name__=='__main__':
    ref=read(sys.argv[1])
    signatures=set()
    for p in sys.argv[2:]:
        a=read(p)
        require(a['stopped'] is True and a['production'] is False and a['main']==ref['main'] and a['head']=='5f47d8995baeb8e74ef54bab8e262b10037ccd2f' and len(a['cycles'])==2,'scope')
        for x,r in zip(a['cycles'],ref['cycles'],strict=True):
            h=check(x,r)
            test(x,r)
            signatures.add(h)
            print(Path(p).name,x['mode'],h,'9 rejected','stopped',a['stopped'])
    require(len(signatures)==1,'pair')
