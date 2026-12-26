"""Count phase-locked solutions on Z/pZ and check long delays."""
import itertools, math, json, sys, statistics
from pathlib import Path
def require(x):
    if not x:raise ValueError('mismatch')
def count(r,d):
    p=len(r)
    g=math.gcd(p,d)
    n=1
    for i in range(g):
        a,b=0,1
        for j in range(p//g):
            f=r[(i+j*d)%p]
            a,b=f[a],f[b]
        n*=int(a==0)+int(b==1)
    return n
def brute(r,d):
    p=len(r)
    return sum(all(x[(i+d)%p]==f[x[i]] for i,f in enumerate(r)) for x in itertools.product(range(2),repeat=p))
maps=list(itertools.product(range(2),repeat=2))
cases=0
for p in range(1,6):
    for r in itertools.product(maps,repeat=p):
        for d in range(1,p+1):
            require(count(r,d)==brute(r,d))
            cases+=1
# Period 96, three interventions. Flips at phases 0,32 and reset at 17.
r=[(0,1)]*96
r[0]=r[32]=(1,0)
r[17]=(1,1)
long={}
for d in (997,1024,4096,65535,1000000):
    long[d]=count(r,d)
    for i in range(96):
        for b in (0,1):
            a=b
            for k in range(288):
                a=r[(i+k*d)%96][a]
                if k==95:first=a
            require(a==first)
out=dict(cases=cases,locked=long)
for arm in ('ct','cu'):
    t=json.loads(Path(arm+'.json').read_text())
    a=t['rows']
    require(len(a)==24 and all(x[2]==8060 for x in a))
    if arm=='ct':previous=a
    else:require(all(x[:3]==y[:3] for x,y in zip(previous,a)))
    out[arm]=dict(monitor=t['monitor'],rss=max(x[7] for x in a),joules=t['joules'],
        medians=[[statistics.median(x[j] for x in a[i::2]) for j in (3,4,5)] for i in range(2)])
print(json.dumps(out,sort_keys=True))
