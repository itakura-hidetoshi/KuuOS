"""Finite controls for local incidence, lift compatibility and memory."""
from itertools import permutations,product
from collections import Counter
import sys,json
ref=sys.argv[1]=='reference'
s=Counter()
for n in (3,4,5):
 for x,y,z in permutations(range(n),3):
    def swap(i,j):
        if ref:
            p,=[f for f in permutations(range(n)) if f[i]==j and f[j]==i and all(f[k]==k for k in range(n) if k not in (i,j))]
            return p
        return tuple(j if t==i else i if t==j else t for t in range(n))
    a,b=swap(x,y),swap(y,z)
    assert a[b[a[b[x]]]]!=b[a[b[a[x]]]]
    s['motions']+=1
# The first observed moving edge is local slot 0. No hidden global label in decode.
def decode(u,v,i,j):
    p,=set(u)&set(v)
    q,=set(v)-{p}
    if ref:
        r,=set(u)-{p}
        return {p:q,q:r,r:p}[i]==j
    return (j==q if i==p else j!=p if i==q else j==p)
for f,i,j,swap,rev1,rev2 in product(permutations(range(3)),range(3),(1,2),range(2),range(2),range(2)):
    u,v=(f[0],f[1]),(f[1],f[2])
    if rev1:u=u[::-1]
    if rev2:v=v[::-1]
    if swap:u,v=v,u
    label=decode(u,v,f[i],f[(i+j)%3])
    assert label==((j==1)!=bool(swap))
    s['relative']+=1
    s['absolute']+=label==(j==1)
# q is a quotient of the auxiliary four-point set only in this finite control.
q=(0,0,1,1)
for p in product(range(2),repeat=4):
 for t in product(range(4),repeat=4):
    if tuple(p[k] for k in t)!=q:continue
    s['lifts']+=1
    ok=t[0]==t[1] and t[2]==t[3]
    if ref:
        sections=[a for a in product(range(4),repeat=2) if tuple(a[k] for k in q)==t]
    else:sections=[(t[0],t[2])] if ok else []
    assert len(sections)==int(ok)
    if sections:
        assert tuple(p[k] for k in sections[0])==(0,1)
        s['glued']+=1
# Safe negative candidate for depth 42, including the earlier witness.
from pathlib import Path
exec(Path(__file__).with_name('r85cx_37.py').read_text().split('left=')[0])
a,b,w='1101110110101011010111011011011011011010111011100 1011010110101110111110011011011011011010111011100 000000001101101011011101110111000000111100'.split()
for query in [w,'11111001110110111011101110010']:
    x,y=map(reach,(a,b))
    for t in query:
        g=slow(x)
        check(g==slow(y))
        x,y=move(x,t,g),move(y,t,g)
    check(slow(x)!=slow(y))
    s['gap'+str(len(query))]+=1
print(json.dumps(dict(controls=s),sort_keys=True))
