"""Linux-only isolated process measurements, no external dependencies."""
from pathlib import Path
import json,sys,subprocess,time,resource,itertools,statistics,os
root=Path(__file__).parent
if len(sys.argv)==1:
    records=[]
    for i in range(12):
        for impl in (['ct','cu'] if i%2==0 else ['cu','ct']):
            r=subprocess.check_output([sys.executable,'-I','-B',__file__,'candidate',impl,str((i//2)%2)])
            row=json.loads(r)
            records.append(row)
            if len(records)%2==0:
                for k in ['trace','done','issued','wait','wire','replay','actualWrites']:
                    if row[k]!=records[-2][k]:raise ValueError(k)
    print(json.dumps(records,sort_keys=True))
    sys.exit()
exec((root/'r85cu_trial.py').read_text().split('a=pair()')[0])
stress=bool(int(sys.argv[3]))
impl=sys.argv[2]
fn=adaptive if impl=='ct' else newLoop
def energy():
    try:
        return {str(p):int(p.read_text()) for p in Path('/sys/class/powercap').glob('intel-rapl:[0-9]/energy_uj')} or None
    except OSError:return None
def sample():
    stat=Path('/proc/self/stat').read_text().split(') ')[1].split()
    return [int(stat[i]) for i in (7,9,11,12,20,21)]
e0=energy()
m0=sample()
t=time.process_time_ns()
a=fn('auto','learn')
dt=time.process_time_ns()-t
m1=sample()
e1=energy()
check(a['done']==a['issued']==a['replay'])
result={k:a[k] for k in ['trace','done','issued','wait','wire','replay','actualWrites','peakRules','retune','reuse','revoked']}
result.update(impl=impl,stress=stress,cpu_ns=dt,peak_kib=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
    before=m0,after=m1,package_uj=[e0,e1] if e0 and e1 else "NO_DATA",ticks=16*1536)
print(json.dumps(result))
