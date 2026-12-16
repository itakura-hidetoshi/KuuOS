"""Same bytes, independent descriptor maps. No live authority."""
import hashlib,json,os,time,statistics,textwrap
from pathlib import Path
def build(v):
    s=Path(__file__).with_name('R51'+v+'Driver.py').read_text()
    code=s[s.index('    pread=os.pread'):s.index('    try:\n        for _ in range(2):need(direct')]
    ns=dict(os=os,channels={},proc_ticks={},owner=-1,g={'h':lambda x:hashlib.sha256(x).hexdigest()})
    exec(textwrap.dedent(code),ns)
    return ns
def run():
    a,b=map(build,'LM')
    pid=os.getpid()
    inputs={}
    class Replay:
        O_RDONLY=os.O_RDONLY
        O_CLOEXEC=os.O_CLOEXEC
        open=staticmethod(lambda path,flags:path.rsplit('/',1)[1])
        pread=staticmethod(lambda fd,n,i:inputs[fd][i:i+n])
    for x in (a,b):x.update(os=Replay,pread=Replay.pread)
    for i in range(1024):
        fields=[b'S']+[str((n*i)%311).encode() for n in range(1,40)]
        fields[19]=str(i//16).encode()
        inputs.update(stat=b'77 (a ) b) '+b' '.join(fields),cmdline=b'x'*[0,1,8191,8192,8193,17001][i%6],cgroup=b'0::/g%d\n'%i)
        if a['direct'](77)!=b['direct'](77) or a['proc_ticks']!=b['proc_ticks']:raise ValueError(i)
    for raw in (b'',b'0 (a) S',b'42 () S z '+b'0 '*30):
        inputs['stat']=raw
        def error(x):
            try:x['direct'](77)
            except (IndexError,ValueError) as e:return type(e)
            raise ValueError('accepted malformed stat')
        if error(a)!=error(b):raise ValueError('error mismatch')
    a,b=map(build,'LM')
    if a['direct'](pid)!=b['direct'](pid):raise ValueError('live identity')
    samples={'L':[],'M':[]}
    for i in range(8):
        for v,x in [('L',a),('M',b)][::1 if i%2 else -1]:
            fn=x['direct']
            t=time.thread_time_ns()
            for _ in range(3000):fn(pid)
            samples[v].append((time.thread_time_ns()-t)//3000)
    for fd in list(a['channels'].values())+b['channels'][pid]:os.close(fd)
    print(json.dumps(dict(equal=1024,rejections=3,ns=samples,median={v:statistics.median(t) for v,t in samples.items()})))
run()
