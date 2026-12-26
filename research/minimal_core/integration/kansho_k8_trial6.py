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
    lang={x:{(labels[x],labels[y],labels[z]) for y in graph[x] for z in graph[y]} for x in live}
    return graph,labels,lang

def run(ref):
    g=k['graph'](ref);stats=defaultdict(Counter);digest=hashlib.sha256()
    for seed in range(8):
        for j in range(64):
            for mode in ('around','across','forward'):
                graph,labels,lang=world(g,17000+seed,j,mode,ref)
                z=stats[mode];z['worlds']+=1
                need={(x,y) for x in lang for y in lang if x==y or (x<y and labels[x]==labels[y] and lang[x]!=lang[y])}
                # Binary arrow fields on the required pairs. Restriction is projection.
                # A chart projects both endpoints simultaneously.
                for model in ('intact','point','drop'):
                    chart=defaultdict(set)
                    for x in lang:
                        if model=='drop' and mix(seed,x[0]*32+x[1],j)%100<4:continue
                        chart[labels[x] if model!='point' else x].add(x)
                    if ref:
                        covered=set()
                        for local in chart.values():
                            covered.update((x,y) for x in local for y in local if (x,y) in need)
                    else:
                        ix={x:i for i,c in chart.items() for x in c}
                        covered={(x,y) for x,y in need if x in ix and ix.get(y)==ix[x]}
                    holes=need-covered
                    z[model+'Lost']+=len(holes);z[model+'Faithful']+=not holes
                    z[model+'AllPoints']+=all(x!=y for x,y in holes)
                    # A missing coordinate gives distinct fields 0 and delta with equal restrictions.
                    if holes:
                        h=min(holes)
                        require(not any(h[0] in c and h[1] in c for c in chart.values()))
                    if model=='intact':require(not holes)
                    digest.update(repr((mode,model,len(need),len(holes))).encode())
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
