"""Run on a dedicated Linux package meter. Do not substitute time for energy."""
import json,sys,subprocess,time,resource
from pathlib import Path
from tempfile import TemporaryDirectory
from statistics import median
root=Path('/sys/class/powercap')
def sample():
    out={}
    for d in root.glob('*'):
        try:
            if not (d/'name').read_text().startswith('package-'):continue
            out[str(d.resolve())]=int((d/'energy_uj').read_text())
        except (ValueError,OSError):continue
    return out
def measure(fn):
    x=sample()
    start=time.monotonic_ns()
    result=fn()
    sec=(time.monotonic_ns()-start)/1e9
    y=sample()
    if not x or x.keys()!=y.keys() or any(y[k]<=x[k] for k in x):raise ValueError("meter lost or counter wrapped")
    return sec,sum(y[k]-x[k] for k in x),result
def run(arm,role):
    with TemporaryDirectory() as td:
        return json.loads(subprocess.check_output([sys.executable,'-I','-B',str(Path(__file__).resolve().with_name('r85de_k1.py')),role,arm],cwd=td))
def test():
    assert median([1,7,3])==3
    if not sample():
        print(json.dumps(dict(energy='NO_DATA',net=None)))
        return
    rows=[]
    for i in range(6):
        order=['fixed','prior','dynamic','replay','partial','relearn']
        if i%2:order.reverse()
        for a in order:
            s0,e0,_=measure(lambda:time.sleep(3))
            s,e,r=measure(lambda:run(a,sys.argv[1]))
            s1,e1,_=measure(lambda:time.sleep(3))
            assert r['summary'][0]==98304
            rows.append(dict(rep=i,arm=a,wall=s,package_uj=e,idle_before_uw=e0/s0,idle_after_uw=e1/s1,
                incremental_uj=e-s*(e0/s0+e1/s1)/2,hits=r['summary'][2],peak_kib=r['rss'],sha=r['sha']))
    print(json.dumps(dict(rows=rows,net='HOLD pending dedicated-host and error checks')))
if __name__=='__main__':test()
