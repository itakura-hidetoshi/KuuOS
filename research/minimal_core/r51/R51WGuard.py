"""Linux single pidfd zero-time select parity, including zombie and release."""
import errno,json,os,select,time
import _kuu_r51n as native
def need(x):
    if not x:raise ValueError('guard')
def old(fd):
    return not select.select([fd],[],[],0)[0]
r,w=os.pipe()
pid=os.fork()
if not pid:
    os.close(w)
    os.read(r,1)
    os._exit(0)
os.close(r)
fd=os.pidfd_open(pid)
order='ABBABAAB'
rows=[]
def check(expected):
    for _ in range(512):
        need(old(fd) is native.live(fd) is expected)
    ns=[]
    for key in order:
        fn=old if key=='A' else native.live
        start=time.thread_time_ns()
        for _ in range(4096):need(fn(fd) is expected)
        ns.append(time.thread_time_ns()-start)
    rows.append(ns)
try:
    check(True)
    os.close(w)
    w=None
    need(os.waitid(os.P_PID,pid,os.WEXITED|os.WNOWAIT).si_pid==pid)
    check(False)
finally:
    if w is not None:os.close(w)
    need(os.waitpid(pid,0)==(pid,0))
check(False)
os.close(fd)
for fn in (old,native.live):
    try:fn(fd)
    except OSError as e:need(e.errno==errno.EBADF)
    else:raise ValueError('invalid descriptor accepted')
    for bad in (-1,1024):
        try:fn(bad)
        except ValueError:pass
        else:raise ValueError('range')
print(json.dumps(dict(equal=1536,refused=6,ns=rows,block=4096,order=order)))
