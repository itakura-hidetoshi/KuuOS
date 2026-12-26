import json,sys,runpy,hashlib
from pathlib import Path
k=runpy.run_path(str(Path(__file__).with_name('kansho_k2.py')))
trial=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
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
                for n in (1,3,9):
                    c=sum(signs)*n%5
                    bits=''.join(str(int((e+3*t+r)%7<t%4)) for e in ix)*n
                    rows.append((r,t,n,c,u,v,*([r,a,b]*n),*map(int,bits)))
                count+=1
        rows.append((r,t,0,count))
rows.sort()
if len(sys.argv)>2:
    actual=sorted(tuple(map(int,l.split())) for l in Path(sys.argv[2]).read_text().splitlines())
    if actual!=rows:raise ValueError('K7 trace mismatch')
print(json.dumps(dict(rows=len(rows),paths=len(rows)-512,empty=sum(len(q)==4 and not q[-1] for q in rows),sha256=hashlib.sha256(repr(rows).encode()).hexdigest()),sort_keys=True))
