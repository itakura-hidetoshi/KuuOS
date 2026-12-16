"""Isolated fixture only. Observe direct wait vs adopted child release.
No subreaper installed. No signal targets outside our private fixture.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import os,sys,json,hashlib,signal,time
from pathlib import Path
def need(c,msg):
    if not c:raise ValueError(msg)
s=Path(sys.argv[1]).read_bytes()
need(hashlib.sha1(b'blob '+str(len(s)).encode()+b'\0'+s).hexdigest()=='2f264bdb8e0badb027c5e11b9b6d75c519c3e10e','driver')
exec(compile(s[s.index(b'# Scoped lifetime'):s.index(b'proc_ticks={}')],'<calibration>','exec'))
def exercise(orphan):
    rd,wr=os.pipe()
    gate,release=os.pipe()
    owner=os.fork()
    if not owner:
        os.close(rd);os.close(release)
        children=[]
        for n in range(3):
            pid=os.fork()
            if not pid:
                os.close(wr)
                os.read(gate,1)
                os._exit(0)
            children.append(pid)
        os.write(wr,json.dumps(children).encode());os.close(wr)
        if orphan:os.read(gate,1)
        for pid in children:need(os.waitpid(pid,0)==(pid,0),'status')
        os._exit(0)
    os.close(wr);os.close(gate)
    kids=json.loads(os.read(rd,4096));os.close(rd)
    need(len(set(kids))==3,'fixture')
    def identity(p):
        v=Path('/proc/%d/stat'%p).read_bytes().rsplit(b')',1)[1].split()
        return int(v[19]),int(v[1])
    for p in kids:
        fd=os.pidfd_open(p)
        start,pp=identity(p)
        need(pp==owner,'original')
        retain((p,start),fd,pp);os.close(fd)
    if orphan:
        os.kill(owner,signal.SIGKILL)
        need(os.waitpid(owner,0)==(owner,signal.SIGKILL),'dead')
        for key,fd in kept.items():
            start,pp=identity(key[0])
            need(key[1]==start and pp!=owner and pp>0,'adoption')
            retain(key,fd,pp)
            signal.pidfd_send_signal(fd,signal.SIGKILL)
    os.close(release)
    if not orphan:need(os.waitpid(owner,0)==(owner,0),'normal')
    limit=time.monotonic()+5
    while time.monotonic()<limit:
        poll=select.poll()
        for fd in kept.values():poll.register(fd,select.POLLIN)
        if all(v==17 for v in dict(poll.poll(0)).values()) and len(poll.poll(0))==3:break
        time.sleep(.01)
    rows=lifecycle()
    need(len(rows)==3 and all(len(x[2])==1+orphan for x in rows),'history')
    return dict(events=[x[3] for x in rows],adopted=sum(len(x[2])>1 for x in rows),
                adopted_by_init=sum(x[2][-1]==1 for x in rows),outside_wait='NO_DATA')
print(json.dumps(dict(fresh=exercise(False),old=exercise(True)),sort_keys=True))
