"""K7 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

from itertools import combinations_with_replacement
def required(data):
    by=defaultdict(list)
    for w,(mark,word) in data.items():by[mark].append((w,word))
    return {(a,b) for g in by.values() for (a,x),(b,y) in combinations_with_replacement(sorted(g),2) if a==b or x!=y}

def run(ref):
    g=k['graph'](ref);z=Counter();digest=hashlib.sha256()
    for r in range(32):
        for j in range(128):
            seed=7700+r
            def edge(a,b):
                idx=min(a,b)*32+max(a,b)
                x=mix(seed,idx,7919*j)
                return j%41!=13 and x%100>=9,int((x>>8)%100<(48 if (a+b)%3==1 else 12))
            def offered(a,b,t):
                return edge(a,b)[0] and mix(seed,min(a,b)*32+max(a,b),123*j+t)%100>=27
            def explore(t):
                if ref:
                    tri=[(r,a,b,r) for a in sorted(g[r]) for b in sorted(g[r]&g[a])]
                    return {w for w in tri if all(any(offered(a,b,h) for h in range(t+1)) for a,b in zip(w,w[1:]))}
                # Only query neighbor services of already reached faces.
                def neighbors(a):
                    return [b for b in g[a] if any(offered(a,b,h) for h in range(t+1))]
                return {(r,a,b,r) for a in neighbors(r) for b in neighbors(a) if r in neighbors(b)}
            def read(tri):
                paths=[(r,)+w[1:]*c for w in sorted(tri) for c in (1,3)]
                data=k['lib']['scene'](paths,r,seed,j,True,ref)
                require(len(data)==len(paths))
                return {w:(m,tuple(edge(a,b)[1] for a,b in zip(w,w[1:]))) for w,m in data.items()}
            # No complete target list is passed to the repair procedure.
            done=set();acked={};cost=Counter();samples={}
            for t in range(12):
                obs=read(explore(t))
                labels=defaultdict(set)
                for w,(m,_) in obs.items():labels[m[1:]].add(w)
                target_now=required(obs)
                for a,b in sorted(target_now-done):
                    cost['pairCalls']+=1;cost['pairItems']+=1+(a!=b)
                    u=sum((i+1)*x for i,x in enumerate(a))
                    v=sum((i+1)*x for i,x in enumerate(b))
                    if mix(seed,u*10000+v,j*31+t)%100>=25:done.add((a,b))
                for o,chart in sorted(labels.items()):
                    if acked.get(o)==chart:continue
                    cost['groupCalls']+=1;cost['groupItems']+=len(chart)
                    if mix(seed,70001+2*o[0]+o[1],j*31+t)%100>=25:acked[o]=set(chart)
                if t in (4,11):
                    samples[t]=(obs,done.copy(),list(acked.values()),cost.copy())
            full={(r,a,b,r) for a in g[r] for b in g[a]&g[r] if all(edge(u,v)[0] for u,v in [(r,a),(a,b),(b,r)])}
            target=read(full);need=required(target)
            if not target:z['noData']+=1;continue
            z['active']+=1
            for t,(obs,done,charts,cost) in samples.items():
                if ref:
                    served=all(any(a in c and b in c for c in charts) for a,b in need)
                else:
                    served=set().union(*charts)==set(target)
                tag=str(t+1)+'_'
                z[tag+'completeDiscovery']+=len(obs)==len(target)
                z[tag+'pairCover']+=done==need
                z[tag+'groupCover']+=served
                for key,val in cost.items():z[tag+key]+=val
                digest.update(repr((j,r,t,len(obs),len(done),served,sorted(cost.items()))).encode())
    return dict(stats=z,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
