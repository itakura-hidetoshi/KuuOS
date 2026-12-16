"""Additional deterministic regression tests on the pinned decoder only.
Copyright Hidetoshi Itakura / 板倉英俊.
"""
import sys,runpy,contextlib,io,json,hashlib,random
from pathlib import Path
f=Path(__file__).with_name('R51K2Control.py')
with contextlib.redirect_stdout(io.StringIO()):
    ns=runpy.run_path(str(f))
need=ns['need'];key=ns['key'];Decode=ns['Decode']
rng=random.Random(5107)
def node(depth):
    if not depth or rng.randrange(4)==0:
        return rng.choice([True,False,None,-0.0,0,1.0,2**150,'漢字','\0','💠','a/b',-21.2])
    if rng.randrange(2):return [node(depth-1) for _ in range(rng.randrange(5))]
    return {'k'+str(i):node(depth-1) for i in rng.sample(range(10),rng.randrange(5))}
def mutable(x):
    if type(x) not in (dict,list):return []
    return [x]+[k for child in (x.values() if type(x)==dict else x) for k in mutable(child)]
d=Decode();plans=containers=0;h=hashlib.sha256()
for i in range(160):
    o={'a':[node(4),node(4)],'n':i,'pad':'K'*8192}
    b=json.dumps(o,ensure_ascii=bool(i%2)).encode()
    ordered=key(json.loads(b))
    x=d.loads(b);y=d.loads(b)
    plans+=int(b in d.plans)
    need(key(x)==key(y)==ordered,'initial')
    refs=mutable(x)+mutable(y)
    need(len(set(map(id,refs)))==len(refs),'alias')
    containers+=len(refs)
    for t in reversed(mutable(x)):t.clear()
    need(key(d.loads(b))==key(y)==ordered,'after first result mutation')
    for t in reversed(mutable(y)):t.clear()
    need(key(d.loads(b))==ordered,'after hit mutation')
    h.update(ordered)
need(len(d.table)==128 and 0<plans<=128,'bound')
d.audit()
print(json.dumps(dict(cases=160,mutation_rounds=320,containers=containers,planned=plans,uncached=160-len(d.table),fingerprint=h.hexdigest()),sort_keys=True))
