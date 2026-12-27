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
for t in T:
    assert sorted(len(g[i]) for i in t)==[5,6,6]
    def test(p,q):
        # p is an unlabeled event, q is a local relabeling.
        return [(len(g[t[i]]), int(t[i] in g[p])) for i in q]
    h,k=[i for i in t if len(g[i])==6]
    good={p for p in range(32) if (h in g[p])!=(k in g[p])}
    assert good
    for l,r in product(P,repeat=2):
        truth=tuple(r.index(i) for i in l)
        base=match([len(g[t[i]]) for i in l],[len(g[t[i]]) for i in r])
        assert len(base)==2 and len(set(map(orient,base)))==2
        c['held']+=1
        found=False
        for p in range(32):
            x,y=test(p,l),test(p,r)
            a=match(x,y)
            assert truth in a
            if p in good:
                assert a=={truth}
                c['resolved']+=1
                if not found:
                    c['scans']+=p+1
                    found=True
                    z=list(y)
                    z[0]=(z[0][0],1-z[0][1])
                    assert not match(x,z)
                    c['conflict']+=1
            else:
                assert a==base
                c['symmetric']+=1
        assert found
        c['recovered']+=1
# Actual incidence cover. Section chooses one incident face per vertex.
D=[(j,i) for j,t in enumerate(T) for i in t]
for choice in range(3):
    for t in T:
        i=t[choice]
        for vals in product((0,1),repeat=3):
            section=dict(zip(t,vals))
            pair=all(section[a]==section[b] for a,b in product(t,repeat=2))
            fixed=all(section[a]==section[i] for a in t)
            assert pair==fixed
            c['descend' if pair else 'obstruct']+=1
assert len(D)==180
print(json.dumps(dict(sorted(c.items()))))
