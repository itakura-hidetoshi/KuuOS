"""R48B additional trace audit. Requires separately checked cycle, runner and resource receipts.
Usage: python3 -B boundary42.py <verified R31 ZIP> <R48B ZIP> ...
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
    require(t['host_and_fixed']==dict(ref['trace']['host_and_fixed'],**{'$TEMP/driver.py':'e631d6f15e0e15108eaaea4faaf996babedd9bc5f9ce4d4385e2918d4b2a5d89'}) and len(t['host_and_fixed'])==210,'platform')
    require(t['unknown']==[] and not t['unparsed'] and t['pinned_open_count']==2012 and t['inputs_digest']==sig(x['opened']),'trace')
    require(x['private_mount']!=x['parent_mount'] and re.fullmatch(r'mnt:\[\d+\]',x['private_mount']),'namespace')
    require(x['ipc']=={k+':AF_UNIX':n for k,n in [('accept4',65),('bind',3),('connect',65),('socket',73),('socketpair',16)]},'ipc')
    require(t['counts']['temporary']==101940 and t['counts']['evidence']==9288 and len(t['extras']['temporary'])==304,'transient')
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
    from collections import Counter
    wire=x['wire']
    send,recv=[Counter((size,h) for pid,size,h in wire[op] if pid in t['by_process'] and size>0 and re.fullmatch('[a-f0-9]{64}',h)) for op in ('sendto','recvfrom')]
    require(sum(send.values())==129 and send==recv and all(len(v)==129 for v in wire.values()),'payload')
    services=x['services']
    require(len(set(services.values()))==3 and all(pid in t['by_process'] for pid in services.values()),'identity')
    require(len(x['journal_pairs'])==10,'pairs')
    for op,i in [('sendto',1),('recvfrom',0)]:
        records=Counter((size,h) for pid,size,h in wire[op] if pid==services['fresh'])
        require(not (Counter(tuple(p[i]) for p in x['journal_pairs'])-records),'endpoint')
    supervisor=str(x['origin']['pid'])
    require(x['fresh']['pid']==x['origin']['pid'] and x['fresh']['boot']==x['origin']['boot'],'supervisor')
    def seq(op,p):
        return [(n,h) for pid,n,h in wire[op] if pid==p]
    tx=lambda p:seq('sendto',p)
    rx=lambda p:seq('recvfrom',p)
    clients={pid for pid,n,h in wire['sendto']}-set(services.values())-{supervisor}
    require(len(clients)==3 and len(tx(supervisor))==len(rx(supervisor))==2,'topology')
    for i,(kind,count) in enumerate([('old',27),('new',3),('fresh',33)]):
        proc=services[kind]
        group=[p for p in clients if len(tx(p))==count]
        require(len(group)==1,'sender')
        peer=group[0]
        stop=tx(supervisor)[i-1:i] if i else []
        last=rx(supervisor)[i-1:i] if i else []
        require(tx(peer)+stop==rx(proc) and rx(peer)+last==tx(proc),'sequence')
        require(len(rx(peer))==count-int(kind=='old'),'reply count')
        if kind=='fresh':
            pairs=iter(zip(tx(peer),rx(peer),strict=True))
            for request,reply in x['journal_pairs']:
                require(any(a==tuple(request) and b==tuple(reply) for a,b in pairs),'journal order')
    files=x['origin']['files']+x['fresh']['files']
    require(Counter(f[0] for f in files)=={'old':8,'new':2,'fresh':7} and len(set(f[2] for f in files))==17,'files')
    for kind,name,key,size,h in files:
        require(key in t['extras']['temporary'] and x['creators'].get(key)==[services[kind]],'creator')
        if kind=='fresh' and name=='r60-requests.jsonl':require(h==x['requests_digest'],'request log')
    require(len(x['creators'])==231 and set(x['creators'])<=set(t['extras']['temporary']),'temp domain')
    return sig({k:x['before'][k] for k in keys})

def test(x,ref):
    for key,edit in [('sequence',lambda y:y['wire']['recvfrom'].reverse()),('journal order',lambda y:y['journal_pairs'].reverse()),('supervisor',lambda y:y['fresh'].update(pid=-1)),('payload',lambda y:y['wire']['recvfrom'].pop()),('identity',lambda y:y['services'].update(fresh=y['services']['old'])),('pairs',lambda y:y['journal_pairs'].pop()),('endpoint',lambda y:y['journal_pairs'][0][0].__setitem__(1,'0'*64)),('files',lambda y:y['fresh']['files'].pop()),('creator',lambda y:y['creators'].pop(y['origin']['files'][0][2])),('request log',lambda y:y.update(requests_digest='0'*64)),('ipc',lambda y:y['ipc'].update({'socket:AF_INET':1})),('virtual',lambda y:y['virtual'].update({'/proc/new':1})),('namespace',lambda y:y.update(private_mount=y['parent_mount'])),('drift',lambda y:y['after'].update({'/etc/passwd':'0'*64})),('platform',lambda y:y['trace']['host_and_fixed'].popitem()),('inputs',lambda y:y['opened'].popitem()),('metadata',lambda y:y['metadata'].pop()),('transient',lambda y:y['trace']['counts'].update(temporary=0)),('counts',lambda y:y['virtual'].update({'/dev/null':-1}))]:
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
        require(a['stopped'] is True and a['production'] is False and a['main']=='822a15228b8fb6923aa01009ea72b4b68e381abb' and ref['main']=='2da69a66b6ba5082432a3c6edfd27b054c7585ea' and a['head']=='0042ba619a2c3d371b8dd835d3aed098b3ff40d0' and len(a['cycles'])==2,'scope')
        for x,r in zip(a['cycles'],ref['cycles'],strict=True):
            h=check(x,r)
            test(x,r)
            signatures.add(h)
            print(Path(p).name,x['mode'],h,'19 rejected','stopped',a['stopped'])
    require(len(signatures)==1,'pair')

