"""Replay the real fallback as well as the canonical ASCII subset."""
import _kuu_r51n as native
from pathlib import Path
import json,time
def need(ok,msg):
    if not ok:raise ValueError(msg)
src=Path(__file__).with_name('R51SDriver.py').read_text()
exec(src[src.index('def parse_counters'):src.index('def cpu_rows')])
def prior(raw,msg):
    d={}
    for line in raw.decode().splitlines():
        k,v=line.split()
        need(k not in d and v.isdecimal(),msg)
        d[k]=int(v)
    return d
def observe(fn,raw):
    try:return list(fn(raw,'domain').items())
    except (ValueError,UnicodeError) as e:return type(e).__name__,str(e)
cases=[b'',b'x 2\nx 3\n',b'x -1\n',b'x 0\n\n',b'x 1 2\n',b'bad',b'x 1\r\n',b'\xfe 3',b'x 99999999999999999999999\n',b'y 002',b'a 1\nZ0 2\n','字 ３'.encode()]
for k in range(2048):
    cases.append(('usage_usec %d\nuser_usec %d\nsystem_usec %d\nnr_periods 0\nnr_throttled 0\nthrottled_usec 0\n'%(3*k,k,2*k)).encode())
for raw in cases:need(observe(prior,raw)==observe(parse_counters,raw),'counter delta')
need(all(native.counters(x) is not None for x in cases[12:]),'coverage')
def run(fn):
    t=time.thread_time_ns()
    for _ in range(4):
        for raw in cases[12:]:fn(raw,'domain')
    return time.thread_time_ns()-t
print(json.dumps(dict(equal=len(cases),canonical=2048,order='RSSRSRRS',cpu_ns=[run(prior if n=='R' else parse_counters) for n in 'RSSRSRRS'])))
