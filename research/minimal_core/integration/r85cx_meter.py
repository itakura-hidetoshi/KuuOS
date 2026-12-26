"""Same process, paired warm runs; the inherited scenario resets at each call."""
import sys,time,json,resource,os
from pathlib import Path
root=Path(__file__).parent
exec((root/'r85cu_trial.py').read_text().split('a=pair()')[0])
def sample():
    f=Path('/proc/self/stat').read_text().split(') ')[1].split()
    return [int(f[i]) for i in (11,12,21)]
def energy():
    try:
        return [int(p.read_text()) for p in sorted(Path('/sys/class/powercap').glob('intel-rapl:[0-9]/energy_uj'))] or None
    except OSError:return None
for i in range(48):
    stress=bool((i//2)%2)
    previous=None
    for impl in (['ct','cu'] if i%2==0 else ['cu','ct']):
        fn=adaptive if impl=='ct' else newLoop
        e0=energy()
        before=sample()
        t=time.process_time_ns()
        a=fn('auto','learn')
        dt=time.process_time_ns()-t
        after=sample()
        e1=energy()
        check(a['done']==a['issued']==a['replay'])
        fields='trace done replay wait wire actualWrites'.split()
        key=tuple(a[k] for k in fields)
        if previous is not None:check(key==previous)
        previous=key
        print(json.dumps(dict(pair=i,stress=stress,impl=impl,cpu=dt,before=before,after=after,
            hz=os.sysconf('SC_CLK_TCK'),peak=resource.getrusage(resource.RUSAGE_SELF).ru_maxrss,
            energy=[e0,e1] if e0 and e1 else None,**{k:a[k] for k in fields+['retune','peakRules','reuse']})),flush=True)
