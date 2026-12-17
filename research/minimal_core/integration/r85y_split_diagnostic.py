"""Post-hoc local decomposition of mixed populations and common prefixes."""
from pathlib import Path
import sys,json,hashlib
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85y_review import Observer,Monitor,like
def first(seed,i,e):
    data=hashlib.shake_256(f'R85Y-v1-{seed}'.encode()).digest(384)
    observer=Observer('P')
    monitor=Monitor()
    for t in range(1,49):
        _,m,_=observer.plan(t)
        row=data[t*8-8:t*8]
        a,b=row[i-1 if i else 3]%2,row[(i+1)%4]%2
        change=t>=25 and (e=='switch' or e=='pulse' and t<=32 or e=='split' and i%2==0)
        y=(b if change else a)^int(row[i+4]%4==0)
        l,r=a if m&1 else None,b if m&2 else None
        observer.learn(t,l,r,y)
        if monitor.advance(t,like(l,y),like(r,y)):return t
    return 0

parent=json.load(open(sys.argv[1]))
rows={e:[0]*49 for e in ('stable','switch','pulse','split')}
groups=[[0]*49 for _ in range(2)]
for seed in range(256):
    for i in range(4):
        times={e:first(seed,i,e) for e in rows}
        for e,t in times.items():rows[e][t]+=1
        if times['split']!=times['stable' if i%2 else 'switch']:raise ValueError('split')
        if len({t if 0<t<25 else 0 for t in times.values()})!=1:raise ValueError('prefix')
        if len({times[e] if 0<times[e]<=32 else 0 for e in ('switch','pulse')})!=1:raise ValueError('pulse')
        groups[i%2][times['split']]+=1
for e,h in rows.items():
    if h!=parent[e]['hist']:raise ValueError('hist')
print(json.dumps(groups))
