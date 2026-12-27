"""C60 face graph. The observer gets two lists of local signatures, no point map."""
from itertools import combinations,permutations,product
from pathlib import Path
from collections import Counter
import runpy,json,sys
ref=sys.argv[1]=='independent'
g=runpy.run_path(str(Path(__file__).with_name('kansho_k6_trial1.py')))['graph'](ref)
T=[t for t in combinations(range(32),3) if all(j in g[i] for i,j in combinations(t,2))]
assert len(T)==60
P=list(permutations(range(3)))
def match(x,y):
    if ref:
        sets=[{j for j,s in enumerate(y) if s==t} for t in x]
        return {a for a in product(*sets) if len(set(a))==3}
    return {a for a in P if all(x[i]==y[a[i]] for i in range(3))}
def orient(a):return (a[1]-a[0])%3
c=Counter()
from random import Random
def solve(x,y):
    # Simultaneously test point and window bijections. No shared IDs or order.
    out=set()
    for p in P:
        if any(x[0][i][0]!=y[0][p[i]][0] for i in range(3)):continue
        opts=[]
        for a in x:
            opts.append([k for k,b in enumerate(y)
                if all(abs(a[i][1]-b[p[i]][1])<=1 for i in range(3))])
        if ref:
            out.update((p,u) for u in permutations(range(len(x))) if all(k in opts[i] for i,k in enumerate(u)))
        else:
            out.update((p,u) for u in product(*opts) if len(set(u))==len(x))
    return out
for k,t in enumerate(T):
    def observe(batch,order,perm,side):
        rows=[]
        for j in order:
            seq=batch[j][1:] if side==0 else batch[j][:-1][::-1]
            rows.append([(len(g[t[i]]),sum(t[i] in g[a] for a in seq)) for i in perm])
        return rows
    for u,(l,r) in enumerate(product(P,repeat=2)):
        target=tuple(r.index(i) for i in l)
        rng=Random(1019+71*k+u)
        left=rng.sample(range(4),4)
        right=rng.sample(range(4),4)
        windows=tuple(right.index(i) for i in left)
        truth=(target,windows)
        blank=[[] for _ in range(4)]
        assert len(solve(observe(blank,left,l,0),observe(blank,right,r,1)))==48
        c['blank_hold']+=1
        # Four unlabeled windows. Reobserve each under new actions, independently shuffle observations.
        result=None
        for n in range(8):
            batch=[[rng.randrange(32) for _ in range(26)] for j in range(4)]
            opts=solve(observe(batch,left,l,0),observe(batch,right,r,1))
            assert truth in opts
            result=opts if result is None else result & opts
            if not n:
                c['first_single' if len(opts)==1 else 'first_hold']+=1
            if len(result)==1:
                assert result=={truth}
                c['both']+=1
                c['rounds']+=n+1
                break
        else:c['hold']+=1
        c['points']+=int(len({p for p,w in result})==1)
        c['windows']+=int(len({w for p,w in result})==1)
print(json.dumps(dict(sorted(c.items()))))
