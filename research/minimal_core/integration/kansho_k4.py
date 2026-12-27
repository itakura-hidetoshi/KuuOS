"""K4 synthetic on-line comparison. No action interface or training labels outside probes."""
import sys,runpy,json,hashlib
from collections import Counter
from pathlib import Path
from itertools import combinations
k=runpy.run_path(str(Path(__file__).with_name("kansho_k2.py")))
mix=k['mix']
def require(b):
    if not b: raise RuntimeError('K4 check failed')
def key(c,m):
    return (c[0], c[1] if m&1 else None, c[2] if m&2 else None)
def fit(obs,ref):
    # Exact decoder restricted to training support. Ties use first mask only for execution.
    def works(m):
        if ref:
            return all(a==b or key(a,m)!=key(b,m) for a,b in combinations(obs,2))
        return len({key(c,m) for c in obs})==len(obs)
    masks=[m for m in range(4) if works(m)]
    cost=min(m.bit_count() for m in masks)
    best=[m for m in masks if m.bit_count()==cost]
    return best[0],{key(c,best[0]):c for c in obs},len(best)
def state(rows):
    if not rows:return 'empty'
    if any(x is not None and x[0] for x in rows):return 'obstruction'
    if None in rows:return 'hold'
    if len(set(rows))>1:return 'reader'
    return 'settled'
def circuits(adj,r):
    # Include both orientations. Longer paths revisit the root and keep that history.
    tri=sorted((r,a,b,r) for a in adj[r] for b in adj[a] if r in adj[b])
    return tri+[x+tri[(i+1)%len(tri)][1:] for i,x in enumerate(tri)]
def snapshot(paths,seed,r,t,ref):
    # Live/phase/tag packets renew every 16 ticks then every 5, starting at tick 64.
    epoch=t//16 if t<64 else 4+(t-64)//5
    def env(a,b):
        e=min(a,b)*32+max(a,b)
        z=mix(seed,e,epoch)
        live=epoch not in (2,10) and z%100>=(4 if epoch<4 else 15)
        tag=(z>>9)%100 < (10 if epoch<4 else 41)
        bias=int((z>>17)%100 < (1 if epoch<4 else 6))
        return live,int(tag),bias if a<b else -bias
    data={}
    for w in paths:
        packet=[env(a,b) for a,b in zip(w,w[1:])]
        if not all(a[0] for a in packet):continue
        gauge=lambda f:mix(seed,f,epoch+101)%5
        if ref: phase=sum(a[2] for a in packet)%5
        else:
            val=gauge(r)
            for a,b,p in zip(w,w[1:],packet):val=(val+gauge(b)-gauge(a)+p[2])%5
            phase=(val-gauge(r))%5
        data[w]=(phase,packet[0][1],packet[-1][1])
    return data
def lifecycle(old,new,stats):
    a={v[1:] for v in old.values()};b={v[1:] for v in new.values()}
    stats['birth']+=len(b-a);stats['death']+=len(a-b)
    shared=old.keys()&new.keys()
    for x,y,field in [(old,new,'split'),(new,old,'merge')]:
        d={}
        for w in shared:d.setdefault(x[w][1:],set()).add(y[w][1:])
        stats[field]+=sum(len(v)>1 for v in d.values())
    stats['routesBorn']+=len(new.keys()-old.keys())
    stats['routesLost']+=len(old.keys()-new.keys())
    stats['ties']+=int(fit(set(new.values()),False)[2]>1)
def run(ref):
    adj=[set() for _ in range(32)]
    for a,b in k['triangles' if ref else 'physical']():
        adj[a].add(b);adj[b].add(a)
    arms=('fixed','full','past','review','lag1','historyNotified','lagFenced')
    events=Counter();stats=[{arm:Counter() for arm in arms} for _ in range(2)]
    digest=hashlib.sha256()
    for r in range(32):
        paths=circuits(adj,r)
        require(len(paths)==(20 if r<12 else 24))
        for seed in range(16):
            old={}; history={a:set() for a in arms}; rule={}; unready={arm:None for arm in arms}
            for t in range(128):
                fresh=t%16==0 if t<64 else (t-64)%5==0
                if fresh:
                    data=snapshot(paths,seed,r,t,ref)
                    lifecycle(old,data,events)
                    old=data
                    digest.update(repr((r,seed,t,sorted(data.items()))).encode())
                truth=list(data.values());n=len(truth)
                for arm in arms:
                    s=stats[int(t>=64)][arm]
                    # Explicit version invalidation only for review. Past gets periodic probes.
                    probe=arm=='full' or arm in ('review','historyNotified') and fresh or arm=='past' and t%8==0 or arm in ('lag1','lagFenced') and (t==0 or (t%16==1 if t<64 else (t-64)%5==1))
                    switch=0
                    if probe:
                        examples=set(truth)
                        if arm in ('past','historyNotified'):
                            history[arm].update(examples);examples=history[arm]
                        if arm!='full':
                            m,decoder,ties=fit(examples,ref)
                            switch=int(arm in rule and rule[arm][0]!=m)
                            rule[arm]=m,decoder
                        read=truth;cost=2*n
                    elif arm=='lagFenced' and fresh:
                        # Epoch invalidation is immediate. New tags arrive one tick later.
                        read=[None]*n;cost=0
                    elif arm=='fixed':
                        read=[(c[0],0,0) for c in truth];cost=0
                    else:
                        m,decoder=rule[arm]
                        read=[decoder.get(key(c,m)) for c in truth];cost=m.bit_count()*n
                    result=state(read);target=state(truth)
                    if arm in ('review','full','historyNotified'):require(read==truth)
                    if arm=='lagFenced':require(read==truth or all(x is None for x in read))
                    if fresh:
                        if unready[arm] is not None:stats[int((t-1)>=64)][arm]['censored']+=1
                        unready[arm]=t if n else None
                    if unready[arm] is not None and read==truth:
                        s['recovered']+=1;s['lag']+=t-unready[arm];unready[arm]=None
                    s.update(dict(ticks=1,paths=n,tagReads=cost,switch=switch,probe=int(probe and bool(n)),
                        falseSettled=int(result=='settled' and target!='settled'),
                        missed=int(target=='settled' and result!='settled'),hold=int(result in ('hold','empty')),
                        wrongRows=sum(x!=y and x is not None for x,y in zip(read,truth)),
                        unknownRows=read.count(None),statusError=int(result!=target)))
                    digest.update(repr((result,read,cost)).encode())
            for arm in arms:
                if unready[arm] is not None:stats[1][arm]['censored']+=1
    return dict(events=events,stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
