"""R85CV. Finite alphabet synthesis versus exhaustive full codes."""
from itertools import product,combinations
from collections import Counter
import sys,json
def check(ok):
    if not ok: raise ValueError("certificate")
def synth(f,a):
    labels={}
    for y,z in zip(f,a):
        row=labels.setdefault(y,{})
        if z not in row:row[z]=len(row)
    return max(map(len,labels.values()),default=0), tuple(labels[y][z] for y,z in zip(f,a))
def oracle(f,a):
    pairs=[(i,j) for i,j in combinations(range(len(f)),2) if f[i]==f[j] and a[i]!=a[j]]
    for k in range(len(f)+1):
        for e in product(range(k),repeat=len(f)):
            if all(e[i]!=e[j] for i,j in pairs):return k,e
    raise ValueError
def certify(f,a):
    k,e=(synth if sys.argv[1]=='candidate' else oracle)(f,a)
    d={}
    for y,b,z in zip(f,e,a):
        check(0<=b<k)
        d[y,b]=z
    check(tuple(d[y,b] for y,b in zip(f,e))==a)
    return k
check(certify((),())==0)
out=Counter()
for f in product(range(2),repeat=4):
    for a in product(range(4),repeat=4):
        k=certify(f,a)
        out[str(k)]+=1
        out['bits'+str((k-1).bit_length())]+=1
        out['lessThanGlobal']+=k<len(set(a))
# A graph of three pairwise conflicts realized in distinct fibres.
# One contextual bit suffices while testing a single label fails.
f=(0,0,1,1,2,2)
a=(0,1,1,2,2,0)
check(certify(f,a)==2)
check(all(any((a[i]==b)==(a[i+1]==b) for i in [0,2,4]) for b in range(3)))
print(json.dumps(dict(alphabet=out,triangle=[1,2],empty=0),sort_keys=True))
