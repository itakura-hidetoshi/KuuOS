from itertools import product
import json,sys,runpy,hashlib
from pathlib import Path
k=runpy.run_path(str(Path(__file__).with_name('kansho_k2.py')))
trial=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
adj=[set() for _ in range(32)]
for a,b in k['triangles' if sys.argv[1]=='reference' else 'physical']():
    adj[a].add(b);adj[b].add(a)
rows=[]
for r in range(32):
    for t in range(4):
        readings=set();batch=[]
        count=0
        for a in adj[r]:
            for b in adj[a]&adj[r]:
                walk=[(r,a),(a,b),(b,r)]
                ix=[min(i,j)*32+max(i,j) for i,j in walk]
                if t==1 or any((e+11*t)%17==3 for e in ix):continue
                batch.append((r,a,b))
        rows.append((r,t,len(batch)))
        for a,b,u,v in product(batch,batch,(0,1),(0,1)):
            z=tuple(w if d else (r,w[2],w[1]) for w,d in ((a,u),(b,v)))
            def bit(w):return w[1]<w[2]
            good=tuple(int(bit(w)==bit(p)) for w,p in zip((a,b),z))
            bad=(1-good[0],good[1])
            assert good==(u,v) and bad!=(u,v)
            rows.append((r,t,u,v,*a,*b,*z[0],*z[1],*good,*bad))
rows.sort()
if len(sys.argv)>2:
    actual=sorted(tuple(map(int,l.split())) for l in Path(sys.argv[2]).read_text().splitlines())
    if actual!=rows:raise ValueError('trace mismatch')
print(json.dumps(dict(rows=len(rows),paired=sum(len(q)==20 for q in rows),sha256=hashlib.sha256(repr(rows).encode()).hexdigest()),sort_keys=True))
