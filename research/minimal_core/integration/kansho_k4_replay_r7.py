import json,sys,runpy,hashlib
from pathlib import Path
k=runpy.run_path(str(Path(__file__).with_name('kansho_k2.py')))
adj=[set() for _ in range(32)]
for a,b in k['triangles' if sys.argv[1]=='reference' else 'physical']():
    adj[a].add(b);adj[b].add(a)
rows=[]
for r in range(32):
    for t in range(16):
        readings=set();batch=[]
        count=0
        for a in adj[r]:
            for b in adj[a]&adj[r]:
                walk=[(r,a),(a,b),(b,r)]
                ix=[min(i,j)*32+max(i,j) for i,j in walk]
                if t==1 or any((e+11*t)%17==3 for e in ix):continue
                signs=[(1 if i<j else -1)*int((e+t)%19==0) for (i,j),e in zip(walk,ix)]
                u,v=[int((e+3*t+r)%7<t%4) for e in (ix[0],ix[2])]
                for n in (1,2,3,5,8,13,32):
                    c=sum(signs)*n%5
                    readings.add((c,u,v));count+=1;batch.append((c,u,v))
                    rows.append((r,t,a,b,n,c,u,v,1 if c else 4 if u!=v else 5))
        passed=bool(count and len(readings)==1 and next(iter(readings))[0]==0)
        good=[m for m in range(4) if len({(p,a if m&1 else 0,b if m&2 else 0) for p,a,b in readings})==len(readings)]
        rows.append((r,t,count,int(passed),sum(good),len(good),sum(1<<m for m in good)))
        for i in range(3):
            retained=[x for x in batch if i==0 or x[i-1]==0]
            naive=bool(retained and len(set(retained))==1 and retained[0][0]==0)
            strict=passed and all(i==0 or x[i-1]==0 for x in readings)
            rows.append((r,t,i,len(retained),2*len(retained),int(naive),int(strict),count))
rows.sort()
if len(sys.argv)>2:
    actual=sorted(tuple(map(int,l.split())) for l in Path(sys.argv[2]).read_text().splitlines())
    if actual!=rows:raise ValueError('cross-language mismatch')
print(json.dumps(dict(rows=len(rows),paths=len(rows)-2048,accepted=sum(x[3] for x in rows if len(x)==7),
    scenarios=[dict(naive=sum(x[5] for x in rows if len(x)==8 and x[2]==i),guarded=sum(x[6] for x in rows if len(x)==8 and x[2]==i)) for i in range(3)],
    sha256=hashlib.sha256(repr(rows).encode()).hexdigest()),sort_keys=True))
