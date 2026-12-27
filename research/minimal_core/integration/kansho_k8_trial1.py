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
    if ref:
        lang={x:{(labels[x],labels[y],labels[z]) for y in graph[x] for z in graph[y]} for x in live}
    else:
        lang={x:{(labels[x],)} for x in live}
        for _ in range(2):
            lang={x:{(labels[x],)+w for y in graph[x] for w in lang[y]} for x in live}
    groups=defaultdict(list)
    for x in sorted(live):groups[labels[x]].append(lang[x])
    return groups

def run(ref):
    g=k['graph'](ref);stats=defaultdict(Counter);by=[];digest=hashlib.sha256()
    for seed in range(8):
        banks={n:{} for n in ('frozen','warm','cold','reset')};ever=set();per=Counter()
        for j in range(-16,512):
            phase=('similar','around','across','return')[max(j,0)//128]
            kind=phase if phase in ('around','across') else 'forward'
            sd=seed if j<0 else 11000+seed
            groups=world(g,sd,abs(j),kind,ref)
            z=stats[phase] if j>=0 else Counter()
            if j>=0 and j%128==0:banks['reset'].clear()
            if j>=0:
                for name,bank in banks.items():
                    if name!='frozen':
                        for q in list(bank):
                            if j-bank[q]>24:
                                del bank[q]
                                if name=='warm':z['expired']+=1
            for i in range(256):
                u=mix(sd,i,abs(j)*313)
                a=groups[u%4]
                if len(a)<2:z['missing']+=1;continue
                ii=(u>>5)%len(a)
                x,y=a[ii],a[(ii+1+(u>>16)%(len(a)-1))%len(a)]
                diff=x^y
                if j>=0:
                    z['pairs']+=1;z['distinct']+=bool(diff)
                    mask=0
                    for l,(name,bank) in enumerate(banks.items()):
                        hit=bool(diff.intersection(bank)) if ref else any((q in x)!=(q in y) for q in bank)
                        require(not hit or diff);mask|=hit<<l
                        z[name]+=hit;per[name]+=hit
                    digest.update(bytes([mask,bool(diff)]))
                # The search only inspects witnesses after the pre-update score.
                if (j<0 or i%16==0) and diff:
                    q=min(diff)
                    for name,bank in banks.items():
                        if (j<0 and name in ('cold','reset')) or (j>=0 and name=='frozen'):continue
                        if q not in bank:
                            if len(bank)==16:
                                del bank[min(bank,key=lambda p:(bank[p],p))]
                                if name=='warm':z['evict']+=1
                            if name=='warm':
                                z['again' if q in ever else 'born']+=1;ever.add(q)
                        bank[q]=j
        by.append(per)
    return dict(stats=stats,by=by,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
