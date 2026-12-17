"""Warm microbenchmarks. Inclusive of call overhead, no external device."""
from pathlib import Path
import sys,time,statistics,json,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85u_value import Memory,freeze,resume,step,rebuild,choose,invariant
for i in range(4096):
    raw=hashlib.shake_256(f'R85U-v1-{i}'.encode()).digest(48)
    m=Memory()
    for x in raw[:40]:m.update(int(x%8<5))
    if m.alarm==40:break
else:raise ValueError('no fixture')
key=['U','stable',i]
blob,tag=freeze(m,key)
t,c,n,a,z,q=resume(blob,tag,key)
k=rebuild(t,c)
u=sum(k)
old,new=k,q
for x in raw[40:]:
    old=step(old,int(x%8<5))
    new=step(new,int(x%8<5))
ops=dict(empty=lambda:None,read=lambda:int(raw[40]%8<5),restore=lambda:rebuild(t,c),
    K=lambda:step(k,1),Q=lambda:step(q,1),choice=lambda:choose(old,new,u,z),
    invariant8=lambda:invariant(k,q,u,z,8),freeze=lambda:freeze(m,key),
    resume=lambda:resume(blob,tag,key))
def measure(fn):
    start=time.process_time_ns()
    for _ in range(10000):fn()
    return time.process_time_ns()-start
print(json.dumps(dict(index=i,median_ns={name:statistics.median(measure(fn) for _ in range(5))/10000
    for name,fn in ops.items()})))
