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
def solve(u,v):
    # No pulse IDs or correspondences. Each side can miss one incidence per point.
    if ref:
        sets=[{j for j,(e,b) in enumerate(v) if d==e and max(a,b)<=min(a+1,b+1)} for d,a in u]
        return {p for p in product(*sets) if len(set(p))==3}
    return {p for p in P if all(u[i][0]==v[p[i]][0] and abs(u[i][1]-v[p[i]][1])<=1 for i in range(3))}
for t in T:
    def profile(seq):
        return [(len(g[i]),sum(i in g[a] for a in seq)) for i in t]
    def view(x,p):return [x[i] for i in p]
    balanced=profile(range(32))
    assert len(solve(balanced,balanced))==2
    trials=[]
    for n in range(32):
        pulses=[(n+7*i)%32 for i in range(10)]
        x=profile(pulses[1:])
        y=profile(pulses[:-1][::-1])
        trials.append((x,y))
    for l,r in product(P,repeat=2):
        truth=tuple(r.index(i) for i in l)
        candidates=set(P)
        first=None
        for n,(x,y) in enumerate(trials):
            u,v=view(x,l),view(y,r)
            a=solve(u,v)
            assert truth in a
            c['unique' if len(a)==1 else 'hold']+=1
            candidates&=a
            if len(candidates)==1 and first is None:first=n+1
        if first:
            assert candidates=={truth}
            c['resolved']+=1
            c['delay']+=first
        else:c['ambiguous']+=1
        assert len(solve(view(balanced,l),view(balanced,r)))==2
        c['balanced_hold']+=1
        assert len(solve(view(profile([]),l),view(profile([]),r)))==2
        c['total_loss_hold']+=1
    # Enumerate involutive binary transition data on the three incidence sheets.
    for a,b,d in product(range(2),repeat=3):
        link=[[0,a,b],[a,0,d],[b,d,0]]
        sections={z for z in product(range(2),repeat=3) if all(z[i]^link[i][j]==z[j] for i,j in product(range(3),repeat=2))}
        if a^b^d:
            assert not sections
            c['obstruct']+=1
        else:
            for i in range(3):
                ext={tuple(val^link[i][j] for j in range(3)) for val in range(2)}
                assert ext==sections and {z[i] for z in ext}=={0,1}
            c['glue']+=1
print(json.dumps(dict(sorted(c.items()))))
