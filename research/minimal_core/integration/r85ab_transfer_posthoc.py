"""Compare every comparison bit at migration and over a full subsequent expiry cycle."""
from pathlib import Path
from hashlib import shake_256
import sys,copy,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
from r85ab_guard import Guard

def check(g,c):
    if g.q!=c.q:raise ValueError('progress')
    for port in (0,1):
        if g.pick(port)!=c.pick(port):raise ValueError('decision')
        for slot in range(6):
            v=b=0
            for direct,signals in g.rows:
                x,y=direct[port],signals[slot]
                v=2*v+int(None not in (x,y))
                b=2*b+int(None not in (x,y) and x!=y)
            a=port*6+slot
            if (v,b)!=(c.valid[a],c.bad[a]):raise ValueError('state')
for n in range(512):
    q=Guard()
    raw=iter(shake_256(b'R85AB-posthoc-%d'%n).digest(32*8+6))
    def values(size):return [(None,0,1,1)[next(raw)%4] for _ in range(size)]
    for _ in range(16):q.add(values(2),values(6))
    q.q=[next(raw)%3-1 for _ in range(6)]
    for k,v in enumerate(q.q):
        if v>=0:q.clear(k)
    old=copy.deepcopy(q)
    c=old.migrate()
    if old.rows or old.q or hasattr(c,'rows'):raise ValueError('old log retained')
    check(q,c)
    for t in range(16):
        direct,signals=values(2),values(6)
        for k,v in enumerate(q.q):
            if v>=0:signals[k]=None
        q.add(direct,signals);c.add(direct,signals)
        check(q,c)
print(json.dumps(dict(fixtures=512,states=512*17,pair_masks=512*17*12)))
