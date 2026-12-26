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
    if ref:
        from functools import lru_cache
        @lru_cache(None)
        def walk(x,n):
            if n==0:return {(labels[x],)}
            return {(labels[x],)+w for y in graph[x] for w in walk(y,n-1)}
        lang={x:set().union(*(walk(x,n) for n in range(1,4))) for x in live}
    else:
        part={x:{(labels[x],)} for x in live}
        lang={x:set() for x in live}
        for _ in range(3):
            part={x:{(labels[x],)+w for y in graph[x] for w in part[y]} for x in live}
            for x in live:lang[x]|=part[x]
    groups=defaultdict(list)
    for x in sorted(live):groups[labels[x]].append(lang[x])
    return [groups[a] for a in sorted(groups) if len(groups[a])>=2]

def run(ref):
    g=k['graph'](ref);stats=defaultdict(Counter);by=[];digest=hashlib.sha256()
    for seed in range(8):
        banks={n:{} for n in ('frozen','warm','reset','one')};ever=set();per=Counter()
        for j in range(-16,256):
            phase=('similar','across','forward','return')[max(j,0)//64]
            sd=seed if j<0 else 13000+seed
            groups=world(g,sd,abs(j),'around' if phase in ('similar','return') else phase,ref)
            z=stats[phase] if j>=0 else Counter()
            if j>=0 and j%64==0:banks['reset'].clear()
            for i in range(64):
                if not groups:z['missing']+=1;continue
                u=mix(sd,i,abs(j)*313);a=groups[u%len(groups)];ii=(u>>5)%len(a)
                x,y=a[ii],a[(ii+1+(u>>16)%(len(a)-1))%len(a)]
                diff=x^y
                if j>=0:
                    z['pairs']+=1;z['distinct']+=bool(diff);mask=0
                    for l,(name,bank) in enumerate(banks.items()):
                        hit=bool(diff.intersection(bank)) if ref else any((q in x)!=(q in y) for q in bank)
                        require(not hit or diff);mask|=hit<<l
                        z[name]+=hit;per[name]+=hit
                    digest.update(bytes([mask,bool(diff)]))
                if diff and (j<0 or i%4==0):
                    q=min(diff,key=lambda w:(len(w),w))
                    z['depth'+str(len(q)-1)]+=1
                    for name,bank in banks.items():
                        if (name=='frozen' and j>=0) or (name=='one' and len(q)>2):continue
                        if q not in bank:
                            if len(bank)==48:
                                del bank[min(bank,key=lambda p:(bank[p],p))]
                                if name=='warm':z['retired']+=1
                            if name=='warm':
                                z['again' if q in ever else 'new']+=1;ever.add(q)
                        bank[q]=64*j+i
        by.append(per)
    return dict(stats=stats,by=by,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
