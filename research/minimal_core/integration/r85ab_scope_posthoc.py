"""Local structural diagnostic. Not part of the preregistered CI."""
import json,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ab_guard import world,transport
evidence=json.load(open(sys.argv[1]))['transport']
total=eligible=unreachable=0
for n in range(64):
    rows=world('transport',n)
    for i in range(4):
        allowed={(i+1)%4,(i-1)%4}
        sources=[set() for _ in range(6)]
        for t in range(25,65):
            for j,p in enumerate(transport('transport',n,i,rows,t)):
                if p:sources[j].add(p[1])
        if any(len(s)!=1 for s in sources):raise ValueError('identity')
        ok=sum(bool(s&allowed) for s in sources)
        if ok!=2:raise ValueError('topology')
        eligible+=ok
        unreachable+=6-ok
        total+=6
for a in 'QDM':
    blocks,z,_=evidence[a]
    if z[-1]!=total or sum(b[8] for b in blocks)!=eligible or blocks[-1][13]!=8*unreachable:
        raise ValueError(a)
print(json.dumps(dict(total=total,eligible=eligible,unreachable=unreachable)))
