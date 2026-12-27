from itertools import permutations,product
import json
def test(v):
    if not v:raise ValueError
A=(1,0,2)
B=(0,2,1)
def run(w,i):
    for c in w:i=(A if c.upper()=='A' else B)[i]
    return i
pairs=[]
for prefix,suffix in product(permutations(range(3)),repeat=2):
    x=prefix[0]
    a,b=[suffix[run(w,x)] for w in ('ABAb','BAbA')]
    test(a!=b)
    pairs.append((a,b))
test(set(pairs)==set(permutations(range(3),2)))
def score(mask):return sum(mask[a]!=mask[b] for a,b in pairs)
best=max(score(d) for d in product(range(2),repeat=3))
# One labelled reference in each context. No orientation can be inferred
# from the unordered pair alone after an unobserved frame change.
recovered=sum(sum(int((x==a)==label) for x,label in ((a,True),(b,False))) for a,b in pairs)
blind=max(sum((d[a]==1)+(d[b]==0) for a,b in pairs) for d in product(range(2),repeat=3))
test((best,recovered,blind)==(24,72,36))
print(json.dumps(dict(contexts=len(pairs),fixed_separated=best,blind_correct=blind,calibrated_correct=recovered)))
