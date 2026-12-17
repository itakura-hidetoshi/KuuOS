"""Execute both bounded observers against identical, changing group fixtures."""
import os,sys,io,time,json,statistics,tempfile,contextlib,textwrap,types
from pathlib import Path
if len(sys.argv)>1:sys.path.insert(0,sys.argv[1])
import _kuu_r51n as native
def need(ok,why='differential'):
    if not ok:raise ValueError(why)
def fixture(letter,base,fn):
    s=Path(__file__).with_name('R51'+letter+'Driver.py').read_text()
    m=types.ModuleType('meter')
    m.need=need
    exec("""KEYS=('usage_usec','user_usec','system_usec')
def table(path):
    d={}
    for l in path.read_text().splitlines():
        k,v=l.split();need(k not in d and v.isdecimal(),'counter_domain');d[k]=int(v)
    return d
def counters(g):
    d=table(g/'cpu.stat');return {k:d[k] for k in KEYS}
def populated(g):
    v=table(g/'cgroup.events')['populated'];need(v in (0,1),'population');return v
""",vars(m))
    old=m.table,m.populated
    m.outer=lambda:fn(m)
    env=dict(original_r2_at=lambda _:m,WaitMeter=lambda:types.SimpleNamespace(owner=1,data=[]),Path=Path,native=native,os=os,v=types.SimpleNamespace(io=io),need=need)
    exec(s[s.index('def parse_counters'):s.index('zrows=')],env)
    block=textwrap.dedent(s[s.index('            def efficient_r2'):s.index('            v.r2_at=efficient_r2')])
    exec(block.replace('Path("/sys/fs/cgroup")','Path('+repr(str(base))+')'),env)
    try:
        with contextlib.redirect_stdout(io.StringIO()):return env['efficient_r2'](None).outer()
    finally:need(old==(m.table,m.populated))
def test(m):
    def write(p,i):
        (p/'cpu.stat').write_text(f'usage_usec {i}\nuser_usec {i}\nsystem_usec 0\n')
        (p/'cgroup.events').write_text(f'populated {i%2}\n')
    for p in (g,h):write(p,1)
    for i in range(130):
        for p in (g,h):
            write(p,i)
            need(m.counters(p)==dict(usage_usec=i,user_usec=i,system_usec=0))
            need(m.populated(p)==i%2)
    start=time.thread_time_ns()
    for i in range(256):
        m.counters(g);m.populated(g);m.counters(h);m.populated(h)
    ns=time.thread_time_ns()-start
    def reject(fn,msg):
        try:fn(h)
        except ValueError as e:need(str(e)==msg)
        else:raise ValueError('accepted')
    (h/'cgroup.events').write_text('populated 2\n')
    reject(m.populated,'population')
    (h/'cpu.stat').write_text('usage_usec 1\nusage_usec 2\n')
    reject(m.counters,'counter_domain')
    for name,fn in [('cpu.stat',m.counters),('cgroup.events',m.populated)]:
        (h/name).rename(h/('old-'+name));write(h,2)
        reject(fn,'cgroup identity')
    return ns
with tempfile.TemporaryDirectory() as root:
    base=Path(root);g=base/'kuuos-r65-test';h=g/'kuuos-r37-test';h.mkdir(parents=True)
    rows=[[],[]]
    for j in range(8):
        for k in (j%2,1-j%2):rows[k].append(fixture(('AA','AB')[k],base,test))
    print(json.dumps(dict(ns=rows,median=list(map(statistics.median,rows)),fresh=8320,rejected=64)))
