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
                rows.append((r,t,1,r,a,b,r,b,a))
        rows.append((r,t,0,len(batch)))
        oriented=[(r,b,a) for r0,a,b in batch]
        assert sorted(oriented)==sorted(batch)
        for first,mid,last in product(batch,oriented if sys.argv[1]=='candidate' else batch,batch):
            v=first+mid+last
            es=list(zip(v,v[1:]+(r,)))
            ix=[min(i,j)*32+max(i,j) for i,j in es]
            signs=[(1 if i<j else -1)*int((e+t)%19==0) for (i,j),e in zip(es,ix)]
            bits=[int((e+3*t+r)%7<t%4) for e in ix]
            rows.append((r,t,sum(signs)%5,bits[0],bits[-1],*v,*bits))
rows.sort()
if len(sys.argv)>2:
    actual=sorted(tuple(map(int,l.split())) for l in Path(sys.argv[2]).read_text().splitlines())
    if actual!=rows:raise ValueError('K8 trace mismatch')
print(json.dumps(dict(rows=len(rows),paths=sum(len(q)==23 for q in rows),directed=sum(len(q)==9 for q in rows),empty=sum(len(q)==4 and not q[-1] for q in rows),sha256=hashlib.sha256(repr(rows).encode()).hexdigest()),sort_keys=True))
