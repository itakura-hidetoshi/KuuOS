"""Bounded model checks. Horizon means maximum continuation length."""
from itertools import permutations,product
from pathlib import Path
import sys,json
from collections import Counter
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
ref=sys.argv[1]=='reference'
stat=Counter()
def comp(f,g):return tuple(g[i] for i in f)
for n in range(1,6):
    for e in product(range(n),repeat=n):
        if comp(e,e)!=e:continue
        image=tuple(i for i in range(n) if i==e[i]) if ref else tuple(sorted(set(e)))
        p=tuple(image.index(i) for i in e)
        assert comp(p,image)==e and comp(image,p)==tuple(range(len(image)))
        stat['split'+str(n)]+=1
for n in (2,3,4):
    for a,b in product(permutations(range(n)),repeat=2):
        inv=tuple(b.index(i) for i in range(n))
        around=comp(comp(b,a),inv)
        left,right=comp(a,around),comp(around,a)
        if ref:
            assert left==tuple(inv[a[b[a[x]]]] for x in range(n))
            assert right==tuple(a[inv[a[b[x]]]] for x in range(n))
        stat['commuting'+str(n)]+=left==right
        stat['noncommuting'+str(n)]+=left!=right
        stat['allpoints'+str(n)]+=all(x!=y for x,y in zip(left,right))
A=(1,0,2)
B=(0,2,1)
L=comp(comp(A,B),comp(A,B))
R=comp(comp(B,A),comp(B,A))
def read(p,q,x,z):return z==q if x==p else z!=p if x==q else z==p
for f,u,v,x,label,swap in product(permutations(range(3)),(0,1),(1,2),range(3),(True,False),(False,True)):
    a,b=(f[u],f[A[u]]),(f[v],f[B[v]])
    if swap:a,b=b,a
    if ref:
        p,=set(a)&set(b)
        q,=set(b)-{p}
    else:
        p=a[0] if a[0] in b else a[1]
        q=b[1] if p==b[0] else b[0]
    ok=read(p,q,f[x],f[(L if label else R)[x]])==label
    assert ok!=swap
    stat['swapped' if swap else 'named']+=int(ok)
    stat['cases']+=1
# Exhaust every history up to length 14, including the inactive input duplicates
# in the reference. Then reconstruct complete finite response signatures.
S={(1,1,1,0)}
sizes=[1]
for j in range(14):
    S={move(x,i,g) for x in S for g in [exact(x)] for i in ('01' if ref or g else '0')}
    sizes.append(len(S))
def sig(x,d):
    g=exact(x)
    if d==0:return g
    a=sig(move(x,'0',g),d-1)
    b=sig(move(x,'1',g),d-1) if g or ref else a
    return (g,a,b)
levels=[]
for d in range(9):
    levels.append(len({sig(x,d) for x in S}))
assert levels==sorted(levels) and levels[-1]<=len(S)
print(json.dumps(dict(controls=stat,raw=sizes,classes=levels),sort_keys=True))
