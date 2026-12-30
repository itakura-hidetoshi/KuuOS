"""Secondary controls. No cross-project theorem transport is assumed."""
from hashlib import sha256
from pathlib import Path
import json
import re
import sys
from replay_v2 import local_graph, rooted, fit, compare, measure, features, dominate


def text_graph(path):
    src = Path(path).read_bytes()
    assert sha256(src).hexdigest()=='877ef1241b16941ff4cb8c29e120a861e7025b9541dab4c2c20d77dc67cd80b3'
    lines = src.decode().split('#print axioms')[0]
    items = re.split(r'^theorem (p4Q2PZ37BKO_\w+)\b',lines,flags=re.M)
    heads=set(items[1::2])
    return {x:set(re.findall(r'\bp4Q2PZ37BKO_\w+',body))&heads
            for x,body in zip(items[1::2],items[2::2])}


def local_order(g, root, phi, mask):
    # Test schedule only. No globally distinguished local chart.
    adj = sorted(g[root])
    assert len(adj)==5
    order = [root]
    for i in range(5):
        order.append(adj[(i+phi)%5])
    for x in order[1:6]:
        for y in sorted(g[x],reverse=bool(mask & (1 << (order.index(x)-1)))):
            if y not in order:
                order.append(y)
    order.extend(sorted(set(g)-set(order),reverse=bool(mask&32)))
    assert set(order)==set(g) and len(order)==32
    return order


def trial(path):
    g=local_graph(path)
    chosen = fit([(rooted(g,i),31+i) for i in range(12)])
    out=dict(method=chosen,base=0,learned=0,protected=0,decline=0,checks=0,local_decline=0,local_total=0,local_late=0)
    for root in range(12):
        q=rooted(g,root)
        values=features(q)[chosen[1:]]
        for n in range(320):
            order=local_order(g,root,n%5,n%64)
            alt=sorted(order,key=lambda x:values[x],reverse=chosen[0]=='-')
            a,b=measure(q,order),measure(q,alt)
            ok=dominate(a,b,0)
            # Exploratory scope: the root plus its first two chart neighbors. Keep other losses visible.
            scope=set(order[:3])
            local=dominate({x:a[x] for x in scope},b,0)
            out['local_decline']+=int(not local)
            out['local_total']+=len(b if local else a)
            out['local_late']+=sum(b.get(x,33)>k for x,k in a.items() if local and x not in scope)
            out['checks']+=1
            out['base']+=len(a)
            out['learned']+=len(b)
            out['protected']+=len(b if ok else a)
            out['decline']+=int(not ok)
    return out


if __name__=='__main__':
    out=trial(sys.argv[1])
    if len(sys.argv)>2:
        q=text_graph(sys.argv[2])
        assert len(q)==9 and sum(map(len,q.values()))==6
        out['text_only']=compare([(q,i) for i in range(64)],out['method'])
    print(json.dumps(out,sort_keys=True,indent=2))
