"""Paired reads against held procfs descriptors. Diagnostic timing only."""
import sys,os,json,statistics,time
sys.path.insert(0,sys.argv[1])
import _kuu_r51n as native
a,b=[os.open('/proc/self/'+n,os.O_RDONLY|os.O_CLOEXEC) for n in ('cgroup','cmdline')]
def need(ok):
    if not ok:raise ValueError('proc comparison')
cg,cmd=native.proc(a),native.proc(b)
need(cg and cmd)
def separate():
    x=native.proc(a)
    y=native.proc(b)
    return x==cg and y==cmd
def paired():return native.pair(a,b,cg,cmd) is None
times=[[],[]]
for j in range(16):
    for k in (j%2,1-j%2):
        fn=(separate,paired)[k]
        start=time.thread_time_ns()
        for i in range(256):need(fn())
        times[k].append(time.thread_time_ns()-start)
    need(native.pair(a,b,cg+b'x',cmd)==(cg,None))
    need(native.pair(a,b,cg,cmd+b'x')==(cg,cmd))
for fd in (a,b):os.close(fd)
print(json.dumps(dict(equal=4096,changed=32,ns=times,median=list(map(statistics.median,times)))))
