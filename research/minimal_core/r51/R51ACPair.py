"""Exact direct() differential on fixed, mutable and invalid descriptors."""
import os,sys,hashlib,time,json,statistics,textwrap
from pathlib import Path
if len(sys.argv)>1:sys.path.insert(0,sys.argv[1])
import _kuu_r51n as native
def need(ok):
    if not ok:raise ValueError('pair differential')
fds=[os.memfd_create('test') for _ in range(3)]
def write(i,data):
    fd=fds[i];os.ftruncate(fd,0);os.pwrite(fd,data,0)
def load(letter):
    s=Path(__file__).with_name('R51'+letter+'Driver.py').read_text()
    env=dict(os=os,native=native,owner=-1,channels={1:fds},memo={},proc_ticks={},take=False,g={'h':lambda b:hashlib.sha256(b).hexdigest()})
    exec(textwrap.dedent(s[s.index('    def read(pid,fds,index):'):s.index('    try:\n        for _ in range(2):need(direct')]),env)
    return env['direct']
fs=list(map(load,['AB','AC']))
def stat(i):return b'1 (fixture) S '+b'1 '*18+str(i).encode()+b' 0 0\n'
def check():
    a,b=[fn(1) for fn in fs]
    need(a==b and fs[0].__globals__['proc_ticks']==fs[1].__globals__['proc_ticks'] and fs[0].__globals__['memo']==fs[1].__globals__['memo'])
    return a
for i in range(512):
    write(0,stat(i//32))
    cg=b'0::/group'+bytes([65+i%3])+b'\n'
    data=bytes([i%256])*[0,1,8191,8192,8193,16384,16385,256][i%8]
    write(1,cg);write(2,data)
    for trial in range(2):
        a=check()
        need(a['start_ticks']==i//32 and a['cgroup']==cg.decode().strip() and a['argv_sha256']==hashlib.sha256(data).hexdigest())
        data=data[::-1]+b'!';write(2,data)
write(1,b'0::/ok\n');write(2,b'abc');check()
saved=fds[2];fds[2]=999999
for cg,error in [(b'\xff',UnicodeDecodeError),(b'0::/ok\n',OSError)]:
    write(1,cg)
    for fn in fs:
        try:fn(1)
        except error:pass
        else:raise ValueError('did not reject')
fds[2]=saved
for args,err in [((fds[1],fds[2],None,b""),TypeError),((999999,saved,b'',b''),OSError),((fds[1],),TypeError)]:
    try:native.pair(*args)
    except err:pass
    else:raise ValueError('accepted')
check()
cost=[[],[]]
for i in range(16):
    for k in (i%2,1-i%2):
        fn=fs[k];start=time.thread_time_ns()
        for j in range(1024):fn(1)
        cost[k].append(time.thread_time_ns()-start)
check()
for fd in fds:
    need(os.lseek(fd,0,1)==0);os.close(fd)
print(json.dumps(dict(equal=1024,rejected=7,ns=cost,median=list(map(statistics.median,cost)))))
