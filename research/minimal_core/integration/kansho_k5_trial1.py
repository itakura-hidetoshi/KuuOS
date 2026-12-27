"""K5 synthetic observer trial. No executor. Run with candidate or reference."""
from pathlib import Path
import runpy,sys,json,hashlib
from collections import Counter,defaultdict
from itertools import combinations
k=runpy.run_path(str(Path(__file__).with_name("kansho_k4.py")))
mix=k['mix']
require=k['require']
arms=('direct','shared','short','transfer','cold','warm','joint','stale8','hold8')
def scene(paths,r,seed,j,shift,ref):
    # Held-out seeds, renewal intervals and rates. A blind tag change can leave phase intact.
    def edge(a,b):
        i,jj=sorted((a,b))
        e=i*32+jj
        z=mix(seed,e,j*7919)
        live=z%100>=(9 if shift else 4)
        rate=(61 if (a+b)%3==0 else 6) if not shift else (48 if (a+b)%3==1 else 12)
        tag=int((z>>8)%100<rate)
        drift=int((z>>17)%100<(3 if shift else 1))
        return live,tag,drift if a<b else -drift
    data={}
    gauge=lambda v:mix(seed,v,j+17)%5
    for w in paths:
        es=list(zip(w,w[1:]))
        p=[edge(a,b) for a,b in es]
        if j%41==13 or not all(t[0] for t in p):continue
        phase=sum(t[2] for t in p)%5 if ref else sum(t[2]+gauge(b)-gauge(a) for (a,b),t in zip(es,p))%5
        data[w]=(phase,p[0][1],p[-1][1])
    return data

def grow(data,ref):
    # Full audit only. Generate local charts and a separating probe pool.
    charts=defaultdict(set)
    for w,(p,a,b) in data.items():
        for f in w[:-1]:charts[(a,b),f].add(w)
    values=set(data.values())
    if ref:
        pool={i for u,v in combinations(values,2) if u[0]==v[0] for i in (1,2) if u[i]!=v[i]}
    else:
        pool=set()
        for a,b in {o for o,f in charts}:
            for w in charts[(a,b),next(iter(data))[0]]:
                for y in values:
                    if data[w][0]==y[0]:
                        pool.update(i for i in (1,2) if data[w][i]!=y[i])
    masks=[m for m in range(4) if all(i in pool for i in (1,2) if m&(1<<(i-1)))]
    valid=[m for m in masks if len({k['key'](x,m) for x in values})==len(values)]
    require(bool(valid))
    chosen=min(valid,key=lambda m:(m.bit_count(),m))
    require(chosen==k['fit'](values,ref)[0])
    return len(charts),len(masks),chosen

def bank(data):
    tags={}
    for w,(_,a,b) in data.items():
        for e,v in ((w[1],a),(w[-2],b)):
            require(tags.setdefault(e,v)==v)
    return tags

def probe(edges,tag,ref):
    # Only the three aggregate predicates are queried. A prefix conflict suffices.
    if ref:
        vals=[]
        for e in edges:
            vals.append(tag[e])
            if len(set(vals))>1:return 'reader',len(vals)
        return 'settled',len(vals)
    first=tag[edges[0]]
    for i in range(1,len(edges)):
        if tag[edges[i]]!=first:return 'reader',i+1
    return 'settled',len(edges)

def plan(es,hist,prior=None,joint=False):
    # Candidate orders are drawn from live incident edges, same root only.
    if len(es)<2 or not hist:return es
    freq={i:(hist[i][1]+1)/(hist[i][0]+2) for i in es}
    asc=sorted(es,key=lambda i:(freq[i],i))
    orders=[es,asc,list(reversed(asc)),[asc[0],asc[-1]]+asc[1:-1]]
    if joint and prior and set(prior)==set(es):orders.append(prior)
    def score(xs):
        one=zero=1.;n=0.
        for j,e in enumerate(xs):
            n+=one+zero if j else 1.
            one*=freq[e];zero*=1-freq[e]
        # Estimated independent tags, traffic charged per requested tag.
        return (round(2*n+(3*int(xs!=prior) if joint else 0),9),tuple(xs))
    return min(orders,key=score)

def train(hist,tags):
    for e,v in tags.items():
        n,m=hist[e]
        hist[e]=(n+1,m+v)

def run(ref):
    adj=[set() for _ in range(32)]
    for a,b in k['k']['triangles' if ref else 'physical']():
        adj[a].add(b);adj[b].add(a)
    stats={a:Counter() for a in arms}
    events=Counter(); digest=hashlib.sha256()
    paired=[]
    for seed in range(8):
        by=Counter()
        for r in range(32):
            paths=k['circuits'](adj,r)
            hist=defaultdict(lambda:(0,0))
            for j in range(64):
                train(hist,bank(scene(paths,r,seed,j,False,ref)))
            # Reset support, decisions, and caches on transfer. Only edge frequencies cross.
            models={'transfer':hist,'warm':hist.copy(),'joint':hist.copy(),'cold':defaultdict(lambda:(0,0))}
            before={};order={};cached=None;old=None;prev=None
            t=0;j=0
            while t<4096:
                data=scene(paths,r,seed+101,j,True,ref)
                truth=k['state'](list(data.values()))
                k['lifecycle'](before,data,events)
                charts,n,mask=grow(data,ref)
                events['chartSum']+=charts;events['candidateSum']+=n;events['snapshots']+=1
                events['mask'+str(mask)]+=1
                tags=bank(data)
                es=sorted(tags)
                visible=tuple((w,x[0]) for w,x in data.items())
                if visible==prev and data!=before:events['silent']+=1
                before=data;prev=visible
                base='empty' if not data else 'obstruction' if any(x[0] for x in data.values()) else None
                # These orders use only present incidence and previous audit counts.
                opts=None
                stop=min(4096,t+7+mix(seed+41,r,j)%17)
                while t<stop:
                    audit=t%32==0
                    if audit:
                        for a in ('cold','warm','joint'):train(models[a],tags)
                    if opts is None or audit:
                        opts={a:plan(es,h,order.get(a),a=='joint') for a,h in models.items()}
                    if t%8==0:cached=truth;old=len(es)
                    for a in arms:
                        answer=base;reads=mem=msg=sw=0
                        if a in ('direct','shared'):
                            reads=2*len(data) if a=='direct' else len(es)
                            mem=0 if a=='direct' else len(es)
                            msg=reads;answer=truth
                        elif a in ('stale8','hold8'):
                            reads=len(es) if t%8==0 else 0
                            msg=reads;mem=old
                            answer=cached if t%8==0 or a=='stale8' else 'hold'
                        else:
                            seq=opts.get(a,es)
                            if a in models:
                                mem=2*len(models[a])
                            if audit and a in ('warm','cold','joint'):
                                reads=len(es);answer=truth
                            elif base is None:
                                answer,reads=probe(seq,tags,ref)
                            msg=reads
                            if reads:
                                sw=int(order.get(a)!=seq);order[a]=seq
                        if a not in ('hold8','stale8'):require(answer==truth)
                        z=stats[a]
                        z['ticks']+=1;z['reads']+=reads;z['memoryTicks']+=mem
                        z['messages']+=msg;z['changes']+=sw;z['hold']+=int(answer=='hold')
                        z['false']+=int(answer=='settled' and truth!='settled')
                        z['miss']+=int(answer!='settled' and truth=='settled')
                        z['error']+=int(answer!=truth)
                        by[a]+=reads
                    t+=1
                digest.update(repr((seed,r,j,sorted(data.items()),charts,n,mask,opts)).encode())
                j+=1
        paired.append(dict(by))
    valid=[a for a in arms if not stats[a]['error']]
    def costs(a):
        z=stats[a];return z['reads'],z['memoryTicks'],z['messages'],z['changes']
    def dominates(a,b):
        return all(x<=y for x,y in zip(costs(a),costs(b))) and costs(a)!=costs(b)
    front=[a for a in valid if not any(dominates(b,a) for b in valid)]
    best={}
    for weights in ((1,1,1,3),(100,1,100,1),(1,1,1,1000)):
        total={a:sum(x*y for x,y in zip(weights,costs(a))) for a in valid}
        best[str(weights)]=[a for a in valid if total[a]==min(total.values())]
        require(set(best[str(weights)])<=set(front))
    return dict(front=front,best=best,stats=stats,events=events,paired=paired,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
