"""Supplementary finite checks for the dart incidence and frame conventions.
Direct transcription of Kuu/F112/Physical.lean at 710b940096c8.
The Lean proofs, not these Python tests, determine theorem status.
"""
from itertools import product, combinations
from collections import Counter
import json

I = range(5)
vertices = ["N","S"] + [(v,i) for v in "UL" for i in I]
edges, triangles, charts = {}, [], {"N":[], "S":[]}
for i in I:
    j, k = (i+1)%5, (i-1)%5
    u, l = ("U",i), ("L",i)
    edges.update({("N",i):("N",u), ("S",i):("S",l),
                  ("U",i):(u,("U",j)), ("L",i):(l,("L",j)),
                  ("A",i):(u,l), ("X",i):(("U",j),l)})
    triangles.extend([(("N",i),("U",i),("N",j)), (("S",i),("L",i),("S",j)),
                      (("U",i),("X",i),("A",i)), (("X",i),("L",i),("A",j))])
    for pole in "NS":
        charts[pole].append(((pole,i),0))
    charts[u] = [(("N",i),1),(("U",i),0),(("A",i),0),(("X",k),0),(("U",k),1)]
    charts[l] = [(("S",i),1),(("L",i),0),(("X",i),1),(("A",i),1),(("L",k),1)]

darts = set(product(edges,range(2)))
assert len(darts)==60 and set(charts)==set(vertices)
assert Counter(d for c in charts.values() for d in c)==Counter(darts)
assert all(edges[e][t]==v for v,c in charts.items() for e,t in c)
faces = list(map(frozenset,charts.values()))+[frozenset(product(t,range(2))) for t in triangles]
pairs = [a&b for a,b in combinations(faces,2) if a&b]
actual = {frozenset([(e,0),(e,1)]) for e in edges}
actual.update(frozenset([c[i],c[(i+1)%5]]) for c in charts.values() for i in I)
assert len(pairs)==len(actual)==90 and set(pairs)==actual
assert all(sum(d in f for f in faces)==3 for d in darts)
assert len(set(faces)|actual|{frozenset([d]) for d in darts})==182
for v,c in charts.items():
    for g,h,p in product(I,repeat=3):
        assert c[(p+g)%5]==c[((p+g-h)%5+h)%5]
    for a,b in product(c,repeat=2):
        assert sum(c[(c.index(a)+p)%5]==b for p in I)==1
checks=0
for f in product(I,repeat=5):
    for g,h in product(I,repeat=2):
        assert all(f[(p+g)%5]==f[((p+g-h)%5+h)%5] for p in I)
        checks+=1
print(json.dumps(dict(sites=182,darts=len(darts),faces=len(faces),pairwise_nonempty_overlaps=len(pairs),
    ordered_torsor_pairs=12*25, local_functions=5**5,frame_function_pairs=checks)))
