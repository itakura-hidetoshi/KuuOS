"""Paired process replay with passive package meter. No permissions changed."""
import json,resource,subprocess,sys,time
from pathlib import Path
root=Path('/sys/class/powercap')
def snapshot():
    data={}
    for d in root.glob('*'):
        try:
            name=(d/'name').read_text().strip()
            if name.startswith('package-'):
                data[str(d.resolve())]=int((d/'energy_uj').read_text())
        except (ValueError,OSError):
            continue
    return data
def delta(a,b):
    if not a or a.keys()!=b.keys() or any(b[k]<=a[k] for k in a):
        return None
    return {k:b[k]-a[k] for k in a}
assert delta({}, {}) is None and delta({'p':5},{'p':2}) is None
assert delta({'p':5},{'p':8})=={'p':3}
def cpu():
    r=resource.getrusage(resource.RUSAGE_CHILDREN)
    return r.ru_utime+r.ru_stime
role=sys.argv[1]
order=['synth','replay','mutate','restart']
if role=='independent':order.reverse()
rows=[]
for arm in order:
    a=snapshot()
    c=cpu()
    t=time.monotonic_ns()
    x=subprocess.check_output([sys.executable,'-I','-B',str(Path(__file__).with_name('r85dg_k1.py')),role,arm,sys.argv[2]])
    elapsed=time.monotonic_ns()-t
    used=cpu()-c
    b=snapshot()
    q=json.loads(x)
    assert q['arm']==arm
    rows.append(dict(result=q,arm=arm,child_cpu_s=used,wall_ns=elapsed,package_uj=delta(a,b),
        root_present=root.is_dir(),before=a,after=b,rss_kib=q['rss'],learn_ns=q['learn_ns'],sha=q['sha']))
    Path(arm+'.json').rename(Path(role)/(arm+'.json'))
arms={r['arm']:r['result'] for r in rows}
assert all(a['summary'][1]==arms['synth']['summary'][1] for a in arms.values())
assert len({arms[x]['sha'] for x in ('synth','replay')})==1
assert arms['replay']['holds']==36 and arms['replay']['repairs']==36
assert arms['synth']['schedule']==arms['replay']['schedule']
assert all(x[4]>0 for x in arms['synth']['meta'])
assert arms['mutate']['sha']==arms['restart']['sha'] and arms['restart']['schedule']==arms['mutate']['schedule']
assert arms['restart']['repairs']==arms['restart']['holds']==36
assert all(arms['restart']['primitives'])
print(json.dumps({'meter':rows}))
