"""Audit the entire bank after learning. Do not feed results into held-out scores."""
from ladder_v10 import reach,move,exact
import json
from pathlib import Path
from functools import lru_cache
z,m,s=[json.loads(Path(p+'.json').read_text()) for p in ('bank12','extended14','short13')]
X=list(map(reach,z['names']))
gate=lru_cache(120000)(exact)
@lru_cache(None)
def read(i,w):
    x=X[i]
    for b in w:x=move(x,b,gate(x))
    return gate(x)
old=set(z['Q'])
names=z['names']
pair=[(i,j) for k in ('train','test') for i,j,*_ in s[k]]
assert len(set(pair))==790==sum(1 for i,v in enumerate(z['codes']) for u in z['codes'][:i] if v==u)
codes=[int(u,16) | (int(v,16)<<363) for u,v in zip(m['train'],m['test'])]
def refine(n,repair):
    qs=m['q'][:n]
    diff={p:{w for w,a in zip(qs,codes) if a>>i&1} for i,p in enumerate(pair)}
    def tally():
        # Each class has one least-index history among bank state indices.
        return len(X)-len({j for (i,j),v in diff.items() if not v})
    def scan():
        out=[]
        for (i,j),u in diff.items():
            if u or j>=len(z['edges']):continue
            for b,(x,y) in enumerate(zip(z['edges'][i],z['edges'][j])):
                if x==y:continue
                c=diff[tuple(sorted((x,y)))]
                if c:
                    w=min(c,key=lambda q:(len(q),q))
                    out.append((len(w),str(b)+w,i,j))
        return sorted(out)
    rows=[]
    start=tally()
    prev=scan()
    while repair and prev:
        _,w,i,j=prev[0]
        assert w not in old and w not in qs and w[1:] in qs
        assert not diff[i,j] and read(i,w)!=read(j,w)
        oldsize=tally()
        for (x,y),u in diff.items():
            if read(x,w)!=read(y,w):u.add(w)
        assert tally()>oldsize
        rows.append([names[i],names[j],w,len(prev),tally()])
        qs.append(w)
        prev=scan()
    return dict(start=start,finish=tally(),collisions=len(prev),rounds=rows)
out={str(n):refine(n,False) for n in [0,83,111]}
out['repair']=refine(111,True)
print('REPAIR',[(k,v['start'],v['finish'],v['collisions'],len(v['rounds'])) for k,v in out.items()])
Path('close14.json').write_text(json.dumps(out,sort_keys=True)+'\n')
