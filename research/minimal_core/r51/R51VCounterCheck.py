"""Compare the actual inner readers on one changing file. Keep the old
reader on the reference side and independent active descriptors."""
from pathlib import Path
import tempfile,io,os,types,textwrap,json
import _kuu_r51n as native
def need(ok,msg):
    if not ok:raise ValueError(msg)
def build(letter,p):
    source=Path(__file__).with_name('R51'+letter+'Driver.py').read_text()
    def initial(*args):raise ValueError('unexpected fallback')
    g={'table':initial,'counters':initial,'KEYS':('usage_usec','user_usec','system_usec')}
    env=dict(g=g,need=need,native=native,os=os,v=types.SimpleNamespace(io=io))
    exec(source[source.index('def parse_counters'):source.index('def cpu_rows')],env)
    exec(textwrap.dedent(source[source.index('    active={}'):source.index('    def close():',source.index('    active={}'))]),env)
    env['read_active'](p/'cgroup.procs')
    if letter=='U':
        def read():
            rows=g['table'](p/'cpu.stat')
            need(all(k in rows for k in g['KEYS']),'r37_missing_cpu_counter')
            return {k:rows[k] for k in g['KEYS']}
    else:
        env['cpu_paths'][p]=p/'cpu.stat'
        def read():return g['counters'](p)
    return read,env['active']
def outcome(fn):
    try:return fn()
    except (ValueError,FileNotFoundError) as e:return type(e).__name__,str(e)
with tempfile.TemporaryDirectory() as root:
    p=Path(root)
    (p/'cgroup.procs').write_bytes(b'1\n')
    f=p/'cpu.stat'
    a,aa=build('U',p);b,bb=build('V',p)
    for i in range(1024):
        body=f'usage_usec {3*i}\nuser_usec {i}\nsystem_usec {2*i}\n'.encode()
        f.write_bytes(body)
        need(a()==b()==dict(usage_usec=3*i,user_usec=i,system_usec=2*i),'live update')
    for raw in [body+b'usage_usec 0\n',b'',body+b'other -3\n',body+b'bad\n']:
        f.write_bytes(raw)
        x=outcome(a);need(x==outcome(b) and x[0]=='ValueError','malformed')
    f.rename(p/'retired')
    for reason in ['FileNotFoundError','ValueError']:
        x=outcome(a);need(x==outcome(b) and x[0]==reason,'replacement')
        f.write_bytes(body)
    for active in [aa,bb]:
        while active:active.popitem()[1][0].close()
print(json.dumps(dict(fresh=1024,malformed=4,missing=1,replaced=1)))
