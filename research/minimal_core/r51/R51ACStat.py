"""Load the exact previous extension separately for differential testing."""
import sys,os,json,importlib.util,statistics,time
from pathlib import Path
if len(sys.argv)>2:sys.path.insert(0,sys.argv[2])
import _kuu_r51n as current
spec=importlib.util.spec_from_file_location('_kuu_r51n',sys.argv[1])
old=importlib.util.module_from_spec(spec)
spec.loader.exec_module(old)
def need(x):
    if not x:raise ValueError('stat differential')
need(not hasattr(old,'read_stat'))
fd=os.memfd_create('stat')
def baseline():
    b=old.proc(fd)
    v=old.stat_fields(b)
    return b if v is None else v
def fast():return current.read_stat(fd)
fallback=0
for i in range(2048):
    data=b'13 (worker ) name) S '+b'1 '*18+str(i).encode()+b' 0 0\n'
    data=[data,b'',data[:-8],data.replace(b' S ',b'\tS '),b'bad',data+b'x'*8192,data.replace(b'1 ',b'9'*23+b' '),data.replace(b'1 ',b'\xff ')][i%8]
    os.ftruncate(fd,0);os.pwrite(fd,data,0)
    a=baseline();b=fast()
    need(a==b and type(a)==type(b) and os.lseek(fd,0,1)==0)
    if type(a)==bytes:need(a==data);fallback+=1
need(0<fallback<2048)
os.close(fd)
for f in [baseline,fast]:
    try:f()
    except OSError as e:need(e.errno==9)
    else:raise ValueError('closed')
fd=os.open('/proc/self/stat',os.O_RDONLY)
times=[[],[]]
for i in range(16):
    for k in (i%2,1-i%2):
        fn=(baseline,fast)[k];t=time.thread_time_ns()
        for j in range(256):v=fn()
        times[k].append(time.thread_time_ns()-t)
        need(type(v)==tuple and v[0]==os.getppid() and v[-1]>0)
os.close(fd)
print(json.dumps(dict(equal=2048,fallback=fallback,rejected=2,ns=times,median=list(map(statistics.median,times)))))
