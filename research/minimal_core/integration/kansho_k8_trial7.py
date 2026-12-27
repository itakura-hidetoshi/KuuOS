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
    g=k['graph'](ref);stats=defaultdict(Counter);digest=hashlib.sha256();by=[]
    for seed in range(8):
        arms=('fixed','auto','cold','clear','one')
        banks={a:{} for a in arms};per=Counter();ever=set()
        for j in range(-16,512):
            phase=('similar','across','forward','return')[max(j,0)//128]
            sd=seed if j<0 else seed+19000
            groups=world(g,sd,abs(j),'around' if phase in ('similar','return') else phase,ref)
            z=stats[phase] if j>=0 else Counter()
            if j>=0 and j%128==0:banks['clear'].clear()
            for i in range(256):
                u=mix(sd,i,abs(j)*313)
                if not groups:z['missing']+=1;continue
                a=groups[u%len(groups)];ii=(u>>5)%len(a)
                x,y=a[ii],a[(ii+1+(u>>16)%(len(a)-1))%len(a)]
                diff=x^y;mask=0
                if j>=0:
                    z['pairs']+=1;z['distinct']+=bool(diff)
                    for l,name in enumerate(arms):
                        bank=banks[name]
                        hit=bool(diff.intersection(bank)) if ref else any((q in x)!=(q in y) for q in bank)
                        if hit:mask|=1<<l
                        z[name]+=hit;per[name]+=hit
                    digest.update(bytes([mask,bool(diff)]))
                # Periodic inspection starts at one step. Only unresolved pairs
                # cause further probing. No new witness at the cap means HOLD.
                if j>=0 and i%16:continue
                for l,name in enumerate(arms):
                    if (name=='fixed' and j>=0) or (j<0 and name in ('cold','clear')):continue
                    bank=banks[name]
                    if j>=0 and mask>>l&1:continue
                    for d in range(1,2 if name=='one' else 4):
                        if name=='auto':z['probe'+str(d)]+=1
                        if ref:choices=[q for q in diff if len(q)==d+1]
                        else:choices=[q for q in x|y if len(q)==d+1 and (q in x)!=(q in y)]
                        if not choices:continue
                        q=min(choices)
                        if q not in bank:
                            if len(bank)==48:
                                del bank[next(iter(bank))]
                                if name=='auto':z['lost']+=1
                            if name=='auto':
                                z['again' if q in ever else 'new']+=1
                                z['bornAt'+str(d)]+=int(q not in ever);ever.add(q)
                            bank[q]=1
                        break
        by.append(per)
    return dict(stats=stats,by=by,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
