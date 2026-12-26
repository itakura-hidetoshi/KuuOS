"""Supplement to CK. Local exhaustive check, outside the two-runner workflow."""
from itertools import product
from collections import Counter
import json
z=Counter()
# Four states, three binary readings. Incomparable observation sets only.
for rows in product(range(8),repeat=4):
    partitions=[{(x,y) for x in range(4) for y in range(4) if not ((rows[x]^rows[y])&m)} for m in range(8)]
    for b,c in product(range(8),repeat=2):
        if (b&c) in (b,c):continue
        left,right,common=[partitions[i] for i in (b,c,b|c)]
        if (left & right)!=common:raise ValueError(rows)
        if (left<=right)!=(left==common):raise ValueError('left')
        if (right<=left)!=(right==common):raise ValueError('right')
        z['both' if left==right else 'leftOnly' if left<=right else 'rightOnly' if right<=left else 'neither']+=1
# One old and one new majority with no common voter. Every adjacent
# pair of panels is safe but surviving grants can still disagree.
old={0,1,2}
new={1,2,3}
q0={0,1}
q1={1,2}
q2={2,3}
if not(len(q0&old)>=2 and len(q2&new)>=2 and len(q1&old)>=2 and len(q1&new)>=2 and not q0&q2):raise ValueError('witness')
print(json.dumps(dict(union=z,old=sorted(old),new=sorted(new),oldGrant=sorted(q0),jointSet=sorted(q1),newGrant=sorted(q2)),sort_keys=True))
