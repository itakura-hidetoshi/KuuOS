"""K8 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

# Local directed contexts (last face, current face). No modification of the C60 graph.
def world(g,seed,j,kind,ref):
    def key(a,b):return mix(seed,min(a,b)*32+max(a,b),j*37)
    ports={a:[b for b in sorted(g[a]) if key(a,b)%100>=11] for a in range(32)}
    labels={(a,b):2*(len(g[b])-5)+((key(a,b)>>8)&1) for a in ports for b in ports[a]}
    def permitted(a,b,c):
        if kind=='free':return True
        if c==a:return False
        if kind=='around':return c in g[a]
        if kind=='across':return c not in g[a]
        return True
    graph={(a,b):[(b,c) for c in ports[b] if permitted(a,b,c)] for a,b in labels}
    # Enabled includes incoming-only nodes. No accepting dead nodes with no incidences.
    live={x for x in graph if graph[x]}|{y for path in graph.values() for y in path}
    # Observed arities are the vocabulary. Never assume a list of token values.
    labels={x:len(graph[x]) for x in live}
    arcs={(labels[x],labels[y]) for x in live for y in graph[x]}
    if ref:
        from itertools import product
        alphabet=sorted(set(labels.values()))
        naive={w for w in product(alphabet,repeat=3) if w[:2] in arcs and w[1:] in arcs}
        exact={(labels[x],labels[y],labels[z]) for x in live for y in graph[x] for z in graph[y]}
    else:
        naive={(u,v,w) for u,v in arcs for b,w in arcs if v==b}
        pred=defaultdict(set)
        for x in live:
            for y in graph[x]:pred[y].add(labels[x])
        exact={(u,labels[v],labels[w]) for v in live for u in pred[v] for w in graph[v]}
    require(exact<=naive)
    return naive,exact

def run(ref):
    g=k['graph'](ref);stats=defaultdict(Counter);digest=hashlib.sha256()
    for seed in range(16):
        for j in range(64):
            for mode in ('free','around','across','forward'):
                a,e=world(g,15000+seed,j,mode,ref)
                z=stats[mode];z['worlds']+=1;z['bad']+=a!=e
                z['attempts']+=len(a);z['grounded']+=len(e)
                z['phantoms']+=len(a-e)
                digest.update(repr((mode,sorted(a),sorted(e))).encode())
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
