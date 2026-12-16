"""Same bytes, independent descriptor maps. No live authority."""
import _kuu_r51n as native
import tempfile
import hashlib,json,os,time,statistics,textwrap
from pathlib import Path
def build(v):
    s=Path(__file__).with_name('R51'+v+'Driver.py').read_text()
    code=s[s.index('    pread=os.pread' if v=='M' else '    # Native field reads'):s.index('    try:\n        for _ in range(2):need(direct')]
    ns=dict(native=native,os=os,channels={},proc_ticks={},owner=-1,g={'h':lambda x:hashlib.sha256(x).hexdigest()})
    exec(textwrap.dedent(code),ns)
    return ns
def run():
    a,b=map(build,'MN')
    pid=os.getpid()
    inputs={}
    with tempfile.TemporaryDirectory() as td:
        base=Path(td)
        for k in ('stat','cgroup','cmdline'):
            (base/k).touch()
        for x in (a,b):
            x['channels'][77]=[os.open(base/k,os.O_RDONLY) for k in ('stat','cgroup','cmdline')]
        def refresh():
            for k,raw in inputs.items():(base/k).write_bytes(raw)
        for i in range(1024):
            fields=[b'S']+[str((n*i)%311).encode() for n in range(1,40)]
            fields[19]=str(i//16).encode()
            inputs.update(stat=b'77 (a ) b) '+b' '.join(fields),cmdline=b'x'*[0,1,8191,8192,8193,17001][i%6],cgroup=b'0::/g%d\n'%i)
            refresh()
            if a['direct'](77)!=b['direct'](77) or a['proc_ticks']!=b['proc_ticks']:raise ValueError(i)
        for raw in (b'',b'0 (a) S',b'42 () S z '+b'0 '*30):
            inputs['stat']=raw
            refresh()
            def error(x):
                try:x['direct'](77)
                except (IndexError,ValueError) as e:return type(e)
                raise ValueError('accepted malformed stat')
            if error(a)!=error(b):raise ValueError('error mismatch')
        for x in (a,b):
            for fd in x['channels'][77]:os.close(fd)
        p=base/'cpu.stat'
        p.touch()
        with p.open('rb',buffering=0) as f:
            for size in (0,1,4095,8192,8193,24000,2):
                data=os.urandom(size)
                p.write_bytes(data)
                f.seek(0)
                if f.readall()!=native.group(f.fileno(),os.fsencode(p)):raise ValueError('group')
            p.unlink()
            p.touch()
            try:native.group(f.fileno(),os.fsencode(p))
            except ValueError:pass
            else:raise ValueError('replacement accepted')
            p.unlink()
            try:native.group(f.fileno(),os.fsencode(p))
            except FileNotFoundError:pass
            else:raise ValueError('missing accepted')
    a,b=map(build,'MN')
    if a['direct'](pid)!=b['direct'](pid):raise ValueError('live identity')
    samples={'M':[],'N':[]}
    for i in range(8):
        for v,x in [('M',a),('N',b)][::1 if i%2 else -1]:
            fn=x['direct']
            t=time.thread_time_ns()
            for _ in range(3000):fn(pid)
            samples[v].append((time.thread_time_ns()-t)//3000)
    for fd in a['channels'][pid]+b['channels'][pid]:os.close(fd)
    print(json.dumps(dict(group_equal=7,identity_rejections=2,equal=1024,rejections=3,ns=samples,median={v:statistics.median(t) for v,t in samples.items()})))
run()
