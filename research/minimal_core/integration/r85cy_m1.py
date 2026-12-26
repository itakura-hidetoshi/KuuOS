"""Separate CT/CU processes, retained monitor across reset episodes."""
from pathlib import Path
import os,sys,time,resource,json,math,itertools
from collections import Counter
root=Path(__file__).parent
arm=sys.argv[2]
exec((root/'r85cu_trial.py').read_text().split('a=pair()')[0])
if arm=='ct':
    exec((root/'r85ct_trial.py').read_text().split('stress=False')[0])
# Bound includes estimation and rule installation, not only the TTL write.
patch('                        gap0=t-last','                        begin=time.process_time_ns()\n                        gap0=t-last')
key='key' if arm=='cu' else 'skip'
end='                    seenAt['+key+']=t'
patch(end,"                        z['update_ns']+=time.process_time_ns()-begin\n"+end)
exec(compile(src,'timed','exec'))
def ticks():
    a=Path('/proc/self/stat').read_text().split(') ')[1].split()
    return (int(a[11])+int(a[12]))*10**9//os.sysconf('SC_CLK_TCK')
rules={}
stats=Counter()
def monitor(x,a,e):
    key=(x,e)
    if key not in rules:
        rules[key]=True if x>1200000000+e else False if x+e<=1200000000 else None
        stats['learn']+=1
    else:stats['reuse']+=1
    b=rules[key]
    if abs(a-x)>e:
        del rules[key]
        stats['invalidate']+=1
        return None
    if b is None:stats['precise']+=1
    else:check(b==(a>1200000000))
    return a>1200000000
loop("ideal")
samples=[]
for i in range(24):
    stress=bool(i%2)
    t=ticks()
    start=time.process_time_ns()
    z=loop('auto','learn')
    a=time.process_time_ns()-start
    x=ticks()-t
    b=monitor(x,a,20000000)
    check(monitor(x+80000000,a,20000000) is None or abs(x+80000000-a)<=20000000)
    check(monitor(x,a,20000000)==b)
    rows.clear()
    samples.append([i,z['trace'],z['done'],z['retune'],z['update_ns'],a,x,resource.getrusage(resource.RUSAGE_SELF).ru_maxrss])
print(json.dumps(dict(arm=arm,rows=samples,monitor=stats,joules=None)))
