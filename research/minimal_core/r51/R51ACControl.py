"""Same input probe cost, exception propagation and unchanged control sources."""
import time,json,statistics
from pathlib import Path
def need(ok):
    if not ok:raise ValueError('probe')
here=Path(__file__).parent
old,new=[(here/('R51'+x+'Driver.py')).read_text() for x in ('X','AC')]
for a,b in [('def plan_tree','def extend(undo,pinned)'),('@contextmanager\ndef collect_waits','# R51F. Single'),('# Scoped lifetime','proc_ticks={}'),('    active={}','    def close():')]:
    def part(s):return s[s.index(a):s.index(b,s.index(a))]
    need(part(old)==part(new))
exec(new[new.index('zrows='):new.index('def cpu_rows'):])
def parse(x):
    if x!=b'123':raise ValueError('changed')
    return int(x)
cost=[[],[]]
for i in range(16):
    for k in (i%2,1-i%2):
        a=time.thread_time_ns()
        v=[zcall(0,parse,b'123') if k else parse(b'123') for _ in range(512)]
        cost[k].append(time.thread_time_ns()-a)
        need(v==[123]*512)
        try:zcall(0,parse,b'bad') if k else parse(b'bad')
        except ValueError as e:need(str(e)=='changed')
        else:raise ValueError('accepted')
need(zrows[0][0]==16*513 and zrows[0][1]>0)
print(json.dumps(dict(median_ns=list(map(statistics.median,cost)),blocks=cost,observed=zrows[0],rejected=32)))
