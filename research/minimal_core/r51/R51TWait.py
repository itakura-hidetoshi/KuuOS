"""Exercise scoped wait accounting on test children. Hidetoshi Itakura."""
from contextlib import contextmanager
from pathlib import Path
import os,hashlib,sys,json,resource
def check(c):
    if not c:raise ValueError('wait control')
s=Path(sys.argv[1]).read_bytes()
check(hashlib.sha1(b'blob '+str(len(s)).encode()+b'\0'+s).hexdigest()=='1b0ba00e017b09b6f401028dc0e072fe8d4ce200')
exec(compile(s[s.index(b'@contextmanager\ndef collect_waits'):s.index(b'# R51F. Single')],'<wait>','exec'))
def total():
    r=resource.getrusage(resource.RUSAGE_CHILDREN)
    return round(1e6*(r.ru_utime+r.ru_stime))
saved=os.waitpid;d={};before=total()
with collect_waits(d):
    rd,wr=os.pipe()
    pid=os.fork()
    if not pid:
        os.close(wr)
        os.read(rd,1)
        sum(i*i for i in range(200000))
        os._exit(7)
    os.close(rd)
    check(os.waitpid(pid,os.WNOHANG)==(0,0))
    os.close(wr)
    check(os.waitpid(pid,0)==(pid,7<<8))
    try:os.waitpid(pid,os.WNOHANG)
    except ChildProcessError:pass
    else:raise ValueError('missing exception')
check(saved is os.waitpid and len(d['wait4'])==1)
p,st,u,sy=d['wait4'][0]
check((p,st)==(pid,7<<8) and u+sy>0 and abs(total()-before-u-sy)<=3)
try:
    with collect_waits({}):raise RuntimeError('fixture')
except RuntimeError:pass
check(saved is os.waitpid)
print(json.dumps(dict(nonblocking=True,status=7,reap=True,restored=True,accounted=True),sort_keys=True))
