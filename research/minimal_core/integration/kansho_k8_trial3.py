"""K8 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

from functools import lru_cache
from itertools import combinations
# Each zone offers two requests; next zone and link charge are revealed
# only after choosing action and which entries to retain.
def run(ref):
    stats={};digest=hashlib.sha256()
    for cap in (0,1,2,3):
        z=Counter()
        for seed in range(12):
            offers=[(i,(i+1)%4) for i in range(4)]
            penalty=2+seed%4
            def responses(mask,q):
                if ref:
                    ids=[i for i in range(4) if (mask>>i)&1 or i==q]
                    for n in range(min(cap,len(ids))+1):
                        for xs in combinations(ids,n):yield sum(1<<i for i in xs)
                else:
                    for m in range(16):
                        if m.bit_count()<=cap and not m&~(mask|(1<<q)):yield m
            def branches(zone,mask,q,new):
                hit=bool(mask&(1<<q))
                acquired=bool(new&~mask)
                # Read, keep, delete, acquire, communicate, act.
                for outage in (0,1):
                    nxt=(zone+1+(seed%2))%4 if outage else zone
                    send=0 if hit or acquired else (2+penalty*outage)
                    act=1 if hit or acquired else 2
                    cost=1+(mask&new).bit_count()+(mask&~new).bit_count()+5*acquired+send+act
                    yield nxt,cost
            @lru_cache(None)
            def robust(t,zone,mask):
                if not t:return 0
                return max(min(max(c+robust(t-1,y,m) for y,c in branches(zone,mask,q,m))
                               for m in responses(mask,q)) for q in offers[zone])
            @lru_cache(None)
            def wins(t,zone,mask,budget):
                if budget<0:return False
                if not t:return True
                return all(any(all(wins(t-1,y,m,budget-c) for y,c in branches(zone,mask,q,m))
                               for m in responses(mask,q)) for q in offers[zone])
            @lru_cache(None)
            def other(t,zone,mask,mode):
                if not t:return 0
                values=[]
                for q in offers[zone]:
                    options=list(responses(mask,q))
                    def bill(m):
                        return max(c+other(t-1,y,m,mode) for y,c in branches(zone,mask,q,m))
                    if mode=='greedy':
                        m=min(options,key=lambda m:(max(c for _,c in branches(zone,mask,q,m)),m))
                        v=bill(m)
                    elif mode=='preview':
                        v=max(min(c+other(t-1,y,m,mode) for m in options
                            for i,(y,c) in enumerate(branches(zone,mask,q,m)) if i==d) for d in (0,1))
                    else:v=bill(0)
                    values.append(v)
                return max(values)
            for t in (3,8,16):
                if ref:
                    lo,hi=-1,16*t
                    while hi-lo>1:
                        mid=(lo+hi)//2
                        if wins(t,seed%4,0,mid):hi=mid
                        else:lo=mid
                    v=hi
                else:v=robust(t,seed%4,0)
                alt={n:other(t,seed%4,0,n) for n in ('greedy','preview','rent')}
                require(alt['preview']<=v<=min(alt['greedy'],alt['rent']))
                z[str(t)+'_online']+=v
                for n,c in alt.items():z[str(t)+'_'+n]+=c
                digest.update(repr((cap,seed,t,v,alt)).encode())
        stats[cap]=z
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
