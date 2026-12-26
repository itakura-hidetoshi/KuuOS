"""Follow-up after trial 1. Each method retains at most sixteen queries. Separate held-out seeds."""
from pathlib import Path
from collections import Counter,defaultdict
import json,runpy,sys,hashlib
k6=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))
lib=k6['lib'];require=lib['require'];mix=lib['mix']
# Exchange counts projected to lengths, no assertion of an inhabited tree.
def orbit(split,retain,ref):
    def step(state):
        level,hit=state
        if ref:
            next_level=([0,0,1] if not retain else [0,1,2])[level] if hit else [1,2,2][level]
        else:
            next_level=min(2,max(0,level+(1 if not hit else (0 if retain else -1))))
        return next_level,split[level]
    s=(0,False)
    seen=[]
    if ref:
        for j in range(19):
            seen.append(s);s=step(s)
        p=next(i for i in range(1,7) if seen[6:12]==seen[6+i:12+i])
        start=next(i for i in range(7) if seen[i:12]==seen[i+p:12+p])
        seen=seen[:start+p]
    else:
        while s not in seen:
            seen.append(s);s=step(s)
        start=seen.index(s);p=len(seen)-start
    fork=any(a[1]==b[1] and step(a)[1]!=step(b)[1] for a in seen for b in seen)
    return p,start,fork,all(z[1] for z in seen[start:])

def run(ref):
    g=k6['graph'](ref)
    stats=Counter();digest=hashlib.sha256()
    for r in range(32):
        paths=k6['k']['circuits'](g,r)
        tri=paths[:len(paths)//2]
        longer=[w+tri[(i+2)%len(tri)][1:] for i,w in enumerate(paths[len(tri):])]
        for j in range(128):
            seed=4444+r
            groups=k6['batch'](paths+longer,r,seed,j,True,ref)
            for pair in k6['pairs'](groups,seed,j):
                if pair is None:stats['noPair']+=1;continue
                a,b=pair
                q=k6['new_test'](a,b,ref)
                split=tuple((q is not None and q[0]<=n) if ref else a[:n]!=b[:n] for n in (1,3,9))
                require(not split[0] and split[-1]==(a!=b))
                stats['pairs']+=1;stats['distinct']+=a!=b;stats['depth3']+=split[1]
                for keep in (False,True):
                    p,t,f,stable=orbit(split,keep,ref)
                    if keep:require(p==1 and stable==(a!=b))
                    label='retain' if keep else 'elastic'
                    stats[label+'Period'+str(p)]+=1
                    stats[label+'Fork']+=f
                    stats[label+'StableHit']+=stable
                    stats[label+'TransientMax']=max(t,stats[label+'TransientMax'])
                    digest.update(bytes([p,t,f,stable]))
    return dict(stats=stats,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
