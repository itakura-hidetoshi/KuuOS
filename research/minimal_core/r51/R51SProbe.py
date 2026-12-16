"""Calibrate pidfd before exit, after WNOWAIT and after consumption.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import os,sys,json,hashlib
from pathlib import Path
def need(c,msg):
    if not c:raise ValueError(msg)
s=Path(sys.argv[1]).read_bytes()
need(hashlib.sha1(b'blob '+str(len(s)).encode()+b'\0'+s).hexdigest()=='6750fe9f4d88793968a736c8fe67874ac6897e79','driver')
exec(compile(s[s.index(b'# Scoped lifetime'):s.index(b'proc_ticks={}')],'<calibration>','exec'))
rd,wr=os.pipe()
pid=os.fork()
if not pid:
    os.close(wr)
    os.read(rd,1)
    os._exit(7)
os.close(rd)
fd=os.pidfd_open(pid)
key=(pid,int(Path('/proc/%s/stat'%pid).read_bytes().rsplit(b')',1)[1].split()[19]))
def measure():
    retain(key,fd,os.getpid())
    return lifecycle()[0][-1]
meter=WaitMeter()
need(meter.waitpid(pid,os.WNOHANG)==(0,0),'empty')
a=measure()
os.close(wr)
r=os.waitid(os.P_PID,pid,os.WEXITED|os.WNOWAIT)
need(r.si_pid==pid and r.si_status==7,'peek')
b=measure()
need(meter.waitpid(pid,0)==(pid,7<<8),'reap')
try:meter.waitpid(pid,0)
except ChildProcessError:pass
else:raise ValueError('missing exception')
need(meter.data[:2]==[2,1] and meter.data[2]>0 and meter.data[3]==1,'account')
c=measure()
os.close(fd)
need([a,b,c]==[0,select.POLLIN,select.POLLIN|select.POLLHUP],'pidfd calibration')
print(json.dumps([a,b,c]))
