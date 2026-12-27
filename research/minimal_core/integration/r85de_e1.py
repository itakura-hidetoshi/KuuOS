"""Anonymous local frame reconciliation, support and descent controls."""
from itertools import permutations,product,combinations
from collections import Counter
import json,sys
ref=sys.argv[1]=='independent'
P=list(permutations(range(3)))
if ref:P.reverse()
counts=Counter()
def op(p,k):
    return tuple(p[(p.index(i)+k)%3] for i in range(3))
def compose(f,g):return tuple(f[i] for i in g)
def detect(a,b,links):
    turns=set()
    for f in P:
        if any(f[i]!=j for i,j in links):continue
        if ref:
            fa=tuple(f[a[f.index(i)]] for i in range(3))
            turns.add(0 if fa==b else 1)
        else:
            for k,move in enumerate((b,compose(b,b))):
                if compose(f,a)==compose(move,f):turns.add(k)
    return turns
for p,q in product(P,repeat=2):
    for u,v in product((1,2),repeat=2):
        a,b=op(p,u),op(q,v)
        for n in range(4):
            for indices in combinations(range(3),n):
                links=[(p[i],q[i]) for i in indices]
                result=detect(a,b,links)
                assert result==({int(u!=v)} if n>=2 else {0,1})
                counts['sync'+str(n)]+=1
        assert not detect(a,b,[(0,0),(0,1)])
        counts['obstruction']+=1
# Cech descent of binary sections along a finite surjection, with permuted sheets
for f in product(range(3),repeat=5):
    if len(set(f))<3:continue
    for local in product(range(2),repeat=5):
        candidate=tuple(local[f.index(i)] for i in range(3))
        ok=all(local[i]==local[j] for i in range(5) for j in range(5) if f[i]==f[j])
        lifts=[s for s in product(range(2),repeat=3) if compose(s,f)==local]
        assert lifts==([candidate] if ok else [])
        counts['glue' if ok else 'nonmatching']+=1
# Support of atom and jump on a one-point extension for every ordered pair.
for l,r in permutations(range(5),2):
    def swap(a,b):return tuple(b if i==a else a if i==b else i for i in range(6))
    A,J=swap(l,r),swap(r,5)
    for f,s in [(A,{l,r}),(J,{r,5})]:
        assert {i for i in range(6) if i!=f[i]}==s
    T=compose(J,compose(A,J))
    assert compose(A,T)[l]!=compose(T,A)[l]
    counts['visible']+=1
# A partial ledger without any aggregate can be ambiguous.
for t in range(129):
    for seen in range(t+1):
        poss={t-seen-v for v in range(65) if 0<=t-seen-v<=64}
        if len(poss)>1:counts['hold']+=1
        else:counts['known']+=1
print(json.dumps(dict(sorted(counts.items())),sort_keys=True))
